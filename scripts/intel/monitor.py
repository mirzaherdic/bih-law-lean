#!/usr/bin/env python3
"""Daily competitive-intelligence monitor for legal formalization (MH-661).

Deterministic: no agent session, no LLM. It reads three public sources, compares them with a
state file from the previous run and writes a short markdown report of the meaningful changes
only, each with its link:

- Lexifina (GitHub organisation `lexifina`): new repositories (a new jurisdiction; `lean-*` is a
  new Lean formalisation; `bosnia-*` is BiH) and new commits in watched repositories or paths
  (the `Logic` library vendored here, the BiH law repositories, the BA tax models).
- Lean Law Map (`lszoszk/lean-law-map`, `log.json` and `spotted.json`): new entries (a new
  country is flagged), changes to BiH entries, to this project's own entry and to followed
  entries (counters, dates and stars ignored), technique changes of any entry, new techniques
  in the map's vocabulary, newly spotted repositories.
- GitHub search: BiH queries and Lean legal queries; only repositories not seen before by any
  source, Lean results only when their name or description reads as legal.

Deduplication: one set of repositories seen (across all sources), per-entry fingerprints of the
meaningful fields, and the last commit seen per watched path. A source without state (first
run, or a source added later) records a baseline and reports only its BiH items, as the current
landscape. A source that fails keeps its old state and is reported after two failures in a row.

Usage:
  python3 -I scripts/intel/monitor.py --state STATE.json [--report REPORT.md]
      [--config scripts/intel/config.json] [--today YYYY-MM-DD]

Reads GITHUB_TOKEN or GH_TOKEN from the environment if set (higher API limits). Writes the
report only when there is something to report; prints one summary line. Fetched text is
untrusted data: it is only parsed as JSON and quoted (truncated, mentions defused) in the report.
"""

from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
import re
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
API = "https://api.github.com"
SECTIONS = [
    ("bih", "BiH"),
    ("new", "New countries and projects"),
    ("method", "Methodology"),
    ("problems", "Monitor problems"),
]
STATE_VERSION = 1


# ---------------------------------------------------------------- fetching


class Fetcher:
    """GET JSON over HTTPS; GitHub API pagination; small retry on rate limits and 5xx."""

    def __init__(self, token: str | None = None, search_pause: float = 2.5):
        self.token = token
        self.search_pause = search_pause
        self._last_search = 0.0

    def get(self, url: str) -> tuple[object, str | None]:
        """Return (parsed JSON, URL of the next page or None)."""
        if "/search/" in url and self.search_pause:
            wait = self._last_search + self.search_pause - time.monotonic()
            if wait > 0:
                time.sleep(wait)
            self._last_search = time.monotonic()
        headers = {"User-Agent": "bih-law-intel-monitor", "Accept": "application/vnd.github+json"}
        if self.token and url.startswith(API):
            headers["Authorization"] = f"Bearer {self.token}"
        for attempt in range(4):
            req = urllib.request.Request(url, headers=headers)
            try:
                with urllib.request.urlopen(req, timeout=60) as resp:
                    body = resp.read()
                    link = resp.headers.get("Link", "")
                break
            except urllib.error.HTTPError as err:
                if err.code in (403, 429, 500, 502, 503, 504) and attempt < 3:
                    time.sleep(10 * (attempt + 1))
                    continue
                raise
            except urllib.error.URLError:
                if attempt < 3:
                    time.sleep(10 * (attempt + 1))
                    continue
                raise
        nxt = None
        for part in link.split(","):
            m = re.match(r'\s*<([^>]+)>;\s*rel="next"', part)
            if m:
                nxt = m.group(1)
        return json.loads(body.decode("utf-8")), nxt

    def api(self, path: str, params: dict | None = None, pages: int = 1) -> list | dict:
        url = API + path + ("?" + urllib.parse.urlencode(params) if params else "")
        data, nxt = self.get(url)
        if not isinstance(data, list):
            return data
        out = list(data)
        while nxt and pages > 1:
            pages -= 1
            more, nxt = self.get(nxt)
            out.extend(more)
        return out


# ---------------------------------------------------------------- helpers


def clean(text: object, limit: int = 160) -> str:
    """One line of untrusted text, safe to quote in a GitHub comment."""
    s = " ".join(str(text or "").split())
    if len(s) > limit:
        s = s[: limit - 1].rstrip() + "…"
    # No @mentions (GitHub notifies them), no HTML, no link syntax from outside.
    return (s.replace("@", "@​").replace("<", "&lt;").replace(">", "&gt;")
            .replace("[", "(").replace("]", ")"))


def repo_key(url_or_name: str) -> str | None:
    """'https://github.com/Owner/Repo(.git)(/...)' or 'Owner/Repo' -> 'owner/repo'."""
    s = (url_or_name or "").strip()
    m = re.match(r"(?:https?://github\.com/)?([A-Za-z0-9_.-]+)/([A-Za-z0-9_.-]+)", s)
    if not m or (s.startswith("http") and "github.com/" not in s):
        return None
    name = m.group(2)
    if name.endswith(".git"):
        name = name[:-4]
    return f"{m.group(1)}/{name}".lower()


def fingerprint(value: object) -> str:
    return hashlib.sha1(json.dumps(value, sort_keys=True, ensure_ascii=False).encode()).hexdigest()[:12]


def item(section: str, text: str, sort: str = "") -> dict:
    return {"section": section, "text": text, "sort": sort or text}


def dotted(entry: dict, path: str):
    cur: object = entry
    for part in path.split("."):
        if not isinstance(cur, dict):
            return None
        cur = cur.get(part)
    return cur


# ---------------------------------------------------------------- Lexifina


def lexifina(fetch: Fetcher, cfg: dict, state: dict, seen: dict, today: str, bih_re) -> list[dict]:
    lc = cfg["lexifina"]
    org = lc["org"]
    items: list[dict] = []
    known = state.get("repos")
    baseline = known is None
    known = dict(known or {})
    repos = fetch.api(f"/orgs/{org}/repos", {"per_page": 100, "type": "public", "sort": "created"}, pages=50)
    low: list[str] = []
    for r in sorted(repos, key=lambda r: r["name"]):
        name = r["name"]
        full = f"{org}/{name}".lower()
        seen.setdefault(full, today)
        if name in known:
            continue
        known[name] = (r.get("created_at") or "")[:10]
        desc = clean(r.get("description"))
        is_bih = bool(bih_re.search(f"{name} {r.get('description') or ''}"))
        link = f"[{org}/{name}]({r['html_url']})"
        if baseline:
            if is_bih:
                items.append(item("bih", f"Lexifina publishes {link}: {desc}"))
            continue
        if is_bih:
            items.append(item("bih", f"**New Lexifina BiH repository** {link}: {desc}"))
        elif any(name.endswith(s) for s in lc.get("low_interest_suffixes", [])):
            low.append(name)
        elif name.startswith("lean-"):
            items.append(item("new", f"**New Lexifina Lean formalisation** {link}: {desc}", "0" + name))
        else:
            items.append(item("new", f"New Lexifina repository {link}: {desc}", "1" + name))
    if low:
        items.append(item("new", f"Lexifina added {len(low)} repositories of scanned law waiting for OCR: "
                          + ", ".join(low[:15]) + (" …" if len(low) > 15 else ""), "2"))
    state["repos"] = known

    watch_state = dict(state.get("watch") or {})
    for w in lc.get("watch", []):
        repo, path = w["repo"], w.get("path")
        key = repo + (":" + path if path else "")
        params = {"per_page": 30}
        if path:
            params["path"] = path
        try:
            commits = fetch.api(f"/repos/{repo}/commits", params)
        except urllib.error.HTTPError as err:
            if err.code == 409:  # empty repository
                commits = []
            else:
                raise
        if not commits:
            continue
        head = commits[0]["sha"]
        prev = watch_state.get(key)
        watch_state[key] = head
        if not prev or prev == head:
            continue
        shas = [c["sha"] for c in commits]
        new = commits[: shas.index(prev)] if prev in shas else commits
        count = f"{len(new)}" if prev in shas else f"{len(new)}+"
        msgs = "; ".join(clean((c.get("commit") or {}).get("message", "").split("\n")[0], 90) for c in new[:3])
        where = f"{repo}/{path}" if path else repo
        url = f"https://github.com/{repo}/compare/{prev[:12]}...{head[:12]}"
        section = "bih" if w.get("bih") else "method"
        items.append(item(section, f"[{where}](https://github.com/{repo}) has {count} "
                          f"new commit(s) ({clean(w.get('why'), 120)}). Latest: {msgs}. [Compare]({url})", "3" + key))
    state["watch"] = watch_state
    return items


# ---------------------------------------------------------------- Lean Law Map


def strip_entry(entry: dict, mc: dict) -> dict:
    keep = mc.get("keep_subfields", {})
    out = {}
    for k, v in entry.items():
        if k in mc.get("ignore_fields", []):
            continue
        if k in keep and isinstance(v, dict):
            v = {s: v[s] for s in keep[k] if s in v}
        elif k in keep and isinstance(v, list):
            v = [{s: x.get(s) for s in keep[k]} if isinstance(x, dict) else x for x in v]
        out[k] = v
    return out


def jurisdiction_key(j: object) -> str:
    s = str(j or "").strip().lower()
    return re.split(r"\s*[(–—,;:]\s*|\s+-\s+", s)[0].strip()


def technique_ids(entry: dict) -> list[str]:
    return sorted({t.get("id") for t in entry.get("techniques") or [] if isinstance(t, dict) and t.get("id")})


def lean_law_map(fetch: Fetcher, cfg: dict, state: dict, seen: dict, today: str, bih_re) -> list[dict]:
    mc = cfg["lean_law_map"]
    log, _ = fetch.get(mc["log_url"])
    spotted, _ = fetch.get(mc["spotted_url"])
    site = mc["site"]
    self_keys = {s.lower() for s in cfg.get("self_repos", [])}
    follow_re = re.compile(mc.get("follow_pattern") or r"(?!x)x")
    items: list[dict] = []
    old = state.get("entries")
    baseline = old is None
    old = old or {}
    juris = set(state.get("jurisdictions") or [])
    new_state: dict = {}

    for e in sorted(log.get("entries", []), key=lambda e: str(e.get("id"))):
        eid = str(e.get("id"))
        meaningful = strip_entry(e, mc)
        rec = {
            "h": {k: fingerprint(v) for k, v in meaningful.items()},
            "t": technique_ids(e),
            "n": {p: dotted(e, p) for p in mc.get("numbers", []) if dotted(e, p) is not None},
        }
        new_state[eid] = rec
        rkey = repo_key((e.get("repo") or {}).get("url", ""))
        is_self = rkey in self_keys
        text = " ".join(str(e.get(k) or "") for k in ("id", "title", "jurisdiction", "who")) + " " + (rkey or "")
        is_bih = bool(bih_re.search(text)) or is_self
        if rkey:
            seen.setdefault(rkey, today)
        title = clean(e.get("title"), 140)
        repo_link = f" [repo]({e['repo']['url']})" if rkey else ""
        jk = jurisdiction_key(e.get("jurisdiction"))
        prev = old.get(eid)
        if prev is None:
            if baseline:
                if is_bih and not is_self:
                    items.append(item("bih", f"Lean Law Map lists **{title}** ({clean(e.get('jurisdiction'), 60)})"
                                      f"{repo_link}"))
                juris.add(jk)
                continue
            route = dotted(e, "approach.route") or ""
            level = dotted(e, "approach.bommarito_level") or ""
            tech = ", ".join(rec["t"]) or "none listed"
            tag = "**new country** " if jk and jk not in juris and jk not in ("n/a", "general") else ""
            juris.add(jk)
            line = (f"Lean Law Map new entry, {tag}{clean(e.get('jurisdiction'), 60)}: **{title}**{repo_link}"
                    f" (route {clean(route, 4)}, {clean(level, 4)}; techniques: {tech}). [Map]({site})")
            items.append(item("bih" if is_bih else "new", line, ("0" if tag else "1") + eid))
            continue
        juris.add(jk)
        changed = sorted(set(rec["h"]) ^ set(prev.get("h", {}))
                         | {k for k in rec["h"] if k in prev.get("h", {}) and prev["h"][k] != rec["h"][k]})
        if not changed:
            continue
        added = sorted(set(rec["t"]) - set(prev.get("t", [])))
        removed = sorted(set(prev.get("t", [])) - set(rec["t"]))
        tech_note = ""
        if added or removed:
            tech_note = " Techniques " + ", ".join(
                [f"+{t}" for t in added] + [f"−{t}" for t in removed]) + "."
        if is_bih or follow_re.search(eid):
            nums = []
            for p, v in rec["n"].items():
                pv = prev.get("n", {}).get(p)
                if pv != v:
                    nums.append(f"{p} {clean(pv, 60)} → {clean(v, 60)}")
            who = "This project's own entry" if is_self else f"Entry **{title}**"
            line = (f"{who} on Lean Law Map changed: {', '.join(changed)}." + tech_note
                    + (" " + "; ".join(nums) + "." if nums else "") + f"{repo_link} [Map]({site})")
            items.append(item("bih" if is_bih else "method", line, "4" + eid))
        elif tech_note:
            items.append(item("method", f"**{title}** ({clean(e.get('jurisdiction'), 60)}) on Lean Law Map:"
                              f"{tech_note}{repo_link}", "5" + eid))

    vocab_old = state.get("vocabulary")
    vocab = {t.get("id"): t for t in log.get("techniques", []) if isinstance(t, dict) and t.get("id")}
    if vocab_old is not None:
        for tid in sorted(set(vocab) - set(vocab_old)):
            t = vocab[tid]
            items.append(item("method", f"Lean Law Map adds the technique `{clean(tid, 40)}` "
                              f"({clean(t.get('family'), 60)}): {clean(t.get('name'), 80)}: {clean(t.get('what'), 200)}",
                              "6" + tid))

    spotted_old = state.get("spotted")
    spotted_now = []
    for r in (spotted or {}).get("repos", []):
        key = repo_key(r.get("name", "")) or repo_key(r.get("url", ""))
        if not key:
            continue
        spotted_now.append(key)
        if spotted_old is None or key in spotted_old or key in seen or key in self_keys:
            seen.setdefault(key, today)
            continue
        seen[key] = today
        is_bih = bool(bih_re.search(f"{r.get('name')} {r.get('description') or ''}"))
        url = r.get("url") or f"https://github.com/{key}"
        items.append(item("bih" if is_bih else "new", f"Lean Law Map spotted [{clean(r.get('name'), 80)}]({url})"
                          f" (created {clean(r.get('created'), 12)}, {clean(r.get('language'), 20)}): "
                          f"{clean(r.get('description')) or 'no description'}", "7" + key))

    state["entries"] = new_state
    state["jurisdictions"] = sorted(j for j in juris if j)
    state["vocabulary"] = sorted(vocab)
    state["spotted"] = sorted(set(spotted_now) | set(spotted_old or []))
    state["updated"] = log.get("updated")
    return items


# ---------------------------------------------------------------- GitHub search


def github_search(fetch: Fetcher, cfg: dict, state: dict, seen: dict, today: str, bih_re) -> list[dict]:
    gc = cfg["github_search"]
    self_keys = {s.lower() for s in cfg.get("self_repos", [])}
    legal_re = re.compile(gc["legal_pattern"])
    # A BiH repository may say only "law"; a Lean one must say more ("law" is also physics).
    bih_legal_re = re.compile(gc.get("bih_legal_pattern") or gc["legal_pattern"])
    baseline = not state.get("baselined")
    days = gc["baseline_window_days"] if baseline else gc["window_days"]
    since = (dt.date.fromisoformat(today) - dt.timedelta(days=days)).isoformat()
    bih: list[dict] = []
    other: list[tuple[int, str, str]] = []
    queries = [(q, True) for q in gc.get("bih_queries", [])] + \
              [(f"{q} created:>={since}", False) for q in gc.get("lean_queries", [])]
    for q, is_bih_query in queries:
        res = fetch.api("/search/repositories", {"q": q, "per_page": 100, "sort": "updated"})
        for r in res.get("items", []):
            key = r["full_name"].lower()
            if r.get("fork") or key in self_keys or key.startswith(cfg["lexifina"]["org"] + "/"):
                continue
            if key in seen:
                continue
            blob = f"{r['full_name']} {r.get('description') or ''} {' '.join(r.get('topics') or [])}"
            is_bih = bool(bih_re.search(blob))
            if not (bih_legal_re if is_bih else legal_re).search(blob):
                continue  # only legal repositories count
            seen[key] = today
            desc = clean(r.get("description")) or "no description"
            line = (f"[{r['full_name']}]({r['html_url']}) ({(r.get('created_at') or '')[:10]}, "
                    f"{clean(r.get('language'), 20) or 'no language'}, ★{r.get('stargazers_count', 0)}): {desc}")
            if is_bih:
                bih.append(item("bih", ("GitHub: " if baseline else "**New on GitHub (BiH)** ") + line, key))
            elif not baseline:
                other.append((-int(r.get("stargazers_count") or 0), key, line))
    items = bih
    other.sort()
    cap = gc.get("max_listed", 20)
    for _, key, line in other[:cap]:
        items.append(item("new", "New on GitHub: " + line, "8" + key))
    if len(other) > cap:
        items.append(item("new", f"… and {len(other) - cap} more new Lean legal repositories on GitHub "
                          f"([search](https://github.com/search?type=repositories&q="
                          f"{urllib.parse.quote('law language:Lean created:>=' + since)}))", "9"))
    state["baselined"] = True
    return items


# ---------------------------------------------------------------- run

SOURCES = [("lexifina", lexifina), ("lean_law_map", lean_law_map), ("github_search", github_search)]


def run(fetch: Fetcher, cfg: dict, state: dict, today: str) -> tuple[list[dict], dict, dict]:
    """Return (items, new state, per-source info)."""
    state = json.loads(json.dumps(state or {}))
    if state.get("version") not in (None, STATE_VERSION):
        raise SystemExit(f"state version {state.get('version')} not supported")
    state["version"] = STATE_VERSION
    seen = state.setdefault("repos_seen", {})
    for s in cfg.get("self_repos", []):
        seen.setdefault(s.lower(), today)
    failures = state.setdefault("failures", {})
    bih_re = re.compile(cfg["bih_pattern"])
    items: list[dict] = []
    info = {}
    for name, fn in SOURCES:
        src = json.loads(json.dumps(state.get(name) or {}))
        seen_before = dict(seen)
        was_baseline = not state.get(name)
        try:
            got = fn(fetch, cfg, src, seen, today, bih_re)
        except Exception as err:  # noqa: BLE001 - one source failing must not stop the others
            seen.clear()
            seen.update(seen_before)
            failures[name] = failures.get(name, 0) + 1
            info[name] = f"failed ({type(err).__name__}: {err})"
            if failures[name] >= 2:
                items.append(item("problems", f"Source `{name}` failed {failures[name]} runs in a row: "
                                  f"{clean(f'{type(err).__name__}: {err}', 200)}"))
            continue
        failures[name] = 0
        state[name] = src
        if was_baseline:
            got = [dict(i, baseline=True) for i in got]
        items.extend(got)
        info[name] = ("baseline" if was_baseline else "ok") + f", {len(got)} item(s)"
    state["checked"] = today
    return items, state, info


def render(items: list[dict], today: str, cfg: dict) -> str:
    if not items:
        return ""
    lines = [f"## Competitive intelligence, {today}", ""]
    if any(i.get("baseline") for i in items):
        lines += ["First run of at least one source: its state was recorded as the baseline, and only its BiH "
                  "items are listed below, as the current landscape. Later reports list changes only.", ""]
    for key, title in SECTIONS:
        sec = sorted((i for i in items if i["section"] == key), key=lambda i: i["sort"])
        if not sec:
            continue
        lines += [f"### {title}", ""]
        lines += [f"- {i['text']}" for i in sec]
        lines.append("")
    lines.append(f"<sub>`scripts/intel/monitor.py` (MH-661): Lexifina, "
                 f"[Lean Law Map]({cfg['lean_law_map']['site']}), GitHub search. Changes only; "
                 f"counters and dates are ignored.</sub>")
    return "\n".join(lines) + "\n"


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--state", required=True, type=Path)
    ap.add_argument("--report", type=Path)
    ap.add_argument("--config", type=Path, default=HERE / "config.json")
    ap.add_argument("--today", default=dt.datetime.now(dt.timezone.utc).date().isoformat())
    args = ap.parse_args(argv)
    cfg = json.loads(args.config.read_text(encoding="utf-8"))
    state = json.loads(args.state.read_text(encoding="utf-8")) if args.state.exists() else {}
    fetch = Fetcher(os.environ.get("GITHUB_TOKEN") or os.environ.get("GH_TOKEN"))
    items, new_state, info = run(fetch, cfg, state, args.today)
    args.state.parent.mkdir(parents=True, exist_ok=True)
    args.state.write_text(json.dumps(new_state, ensure_ascii=False, indent=1, sort_keys=True) + "\n",
                          encoding="utf-8")
    report = render(items, args.today, cfg)
    if report and args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(report, encoding="utf-8")
    print(f"{len(items)} item(s); " + "; ".join(f"{k}: {v}" for k, v in info.items()))
    if all(v.startswith("failed") for v in info.values()):
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
