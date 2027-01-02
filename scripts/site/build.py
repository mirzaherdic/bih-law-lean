#!/usr/bin/env python3
"""Builds the public findings website from findings/findings.json (MH-656).

    python3 scripts/site/build.py [--out _site] [--snapshot-date YYYY-MM-DD] [--commit SHA]

Writes a static site (no server, no build tool) in two languages from the same data: `index.html` in English and
`bs/index.html` in Bosnian (MH-2644; words of the page in text.py, of the findings in `findings/translations/bs/`, see
translations.py). Each holds every finding of findings.json as one card. With them go
`style.css`, `app.js` (search and filters in the browser), `language.js` (the switch keeps filters and the finding), `findings.json` (the data as published) and `.nojekyll`.
Nothing is added to or taken from the findings: each card is printed from its record, and
an act's domain is its recorded metadata (scripts/corpus/legal_domains.py, MH-955), and an act without one stops the
build. scripts/site/test_site.py checks that the page holds exactly the ids of findings.json. The snapshot date and commit
default to the last commit (`git log -1`); proof and corpus links point at files of that commit on GitHub.
.github/workflows/pages.yml runs this on every push to main and deploys the result to GitHub Pages.
"""
import argparse
import html
import json
import shutil
import subprocess
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "scripts" / "corpus"))
from check_findings import PROOF_PREDICATE  # noqa: E402
from legal_domains import Registry  # noqa: E402
import translations as tr  # noqa: E402
from text import TEXT  # noqa: E402

SITE = "https://mirzaherdic.github.io/bih-law-lean/"
REPO = "https://github.com/mirzaherdic/bih-law-lean"
STATUS_ORDER = ["certified", "candidate", "rejected"]
LANGUAGES = ("en", "bs")


def esc(s) -> str:
    return html.escape(str(s), quote=True)


def where(j: str, t: dict) -> str:
    if j in t["jurisdiction"]:
        return t["jurisdiction"][j]
    name = j.removeprefix("canton:")
    if t["lang"] == "bs":
        return f"{name} kanton" if name.endswith("ki") else f"Kanton {name}"
    return f"Canton {name}"


def jurisdiction_order(j: str) -> tuple:
    keys = list(TEXT["en"]["jurisdiction"])
    return (keys.index(j) if j in keys else len(keys), j)


def citation(s: str, t: dict) -> str:
    """An article or gazette reference; the few that carry an English note have it in the page's language."""
    for english, own in t["citation"]:
        s = s.replace(english, own)
    return s


def localized(f: dict, t: dict, translation: dict | None) -> dict:
    """The finding with its prose in the page's language. A field without a current translation is None: the Bosnian
    page then says so and never shows the English (scripts/site/translations.py)."""
    if t["lang"] == "en":
        return f
    have = tr.current(f, translation)
    f = {**f, "title": have.get("title"), "explanation": have.get("explanation")}
    if f.get("rejected_reason"):
        f["rejected_reason"] = have.get("rejected_reason")
    if f.get("defect"):
        defect = dict(f["defect"])
        for name in tr.fields({"title": "", "explanation": "", "defect": defect}):
            if name.startswith("defect."):
                _, key, i = name.split(".")
                if isinstance(f["defect"][key], list):
                    defect[key] = [have.get(f"defect.{key}.{n}", t["pending"]) if isinstance(v, str) else v
                                   for n, v in enumerate(f["defect"][key])]
                else:
                    defect[key] = have.get(name, t["pending"])
        f["defect"] = defect
    if f.get("open_terms"):
        f["open_terms"] = [{**term, **{k: have.get(f"open_terms.{i}.{k}", t["pending"]) for k in ("decided_by", "why")}}
                           for i, term in enumerate(f["open_terms"])]
    return f


def git(*args: str) -> str:
    try:
        return subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True, check=True).stdout.strip()
    except (OSError, subprocess.CalledProcessError):
        return ""


def corpus_dirs() -> dict:
    """(jurisdiction, act title) and act title -> corpus directory relative to the repository."""
    out = {}
    for meta in sorted((ROOT / "corpus").glob("*/*/meta.json")):
        try:
            m = json.loads(meta.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            continue
        rel = meta.parent.relative_to(ROOT).as_posix()
        if m.get("title"):
            out[(m.get("jurisdiction"), m["title"])] = rel
            out.setdefault((None, m["title"]), rel)
    return out


def module_path(module: str) -> str:
    return module.replace(".", "/") + ".lean"


def blob(ref: str, path: str) -> str:
    return f"{REPO}/blob/{ref}/{path}"


def tree(ref: str, path: str) -> str:
    return f"{REPO}/tree/{ref}/{path}"


def norm_ref(f: dict, i: int, t: dict) -> str:
    n = f["norms"][i - 1]
    return f"[{i}] {n['act']}, {citation(n['article'], t)}"


def defect_html(f: dict, t: dict) -> str:
    defect = f.get("defect")
    if not defect or f["kind"] not in t["defect"]:
        return ""
    rows = []
    for key, label in t["defect"][f["kind"]]:
        if key not in defect:
            continue
        v = defect[key]
        if key.endswith("_norm"):
            v = norm_ref(f, v, t)
        elif key.endswith("_norms"):
            v = "; ".join(norm_ref(f, i, t) for i in v)
        elif isinstance(v, list):
            v = "; ".join(v)
        rows.append(f"<dt>{esc(label)}</dt><dd>{esc(v)}</dd>")
    return f'<h4>{t["claim"]}</h4><dl class="defect">{"".join(rows)}</dl>'


def proof_html(f: dict, ref: str, t: dict) -> str:
    """What has been proved, with links to the Lean modules at the snapshot commit."""
    lean = f.get("lean") or {}

    def link(module: str, theorem: str) -> str:
        path = module_path(module)
        if (ROOT / path).exists():
            return f'<a href="{esc(blob(ref, path))}"><code>{esc(theorem)}</code></a>'
        return f"<code>{esc(theorem)}</code>"

    if f["status"] == "rejected":
        if lean.get("module"):
            return t["p_rejected_lean"].format(first=link(lean["module"], lean["theorem"]))
        return t["p_rejected"]
    if f["kind"] not in PROOF_PREDICATE:
        return t["p_no_predicate"]
    if not lean.get("module"):
        return t["p_none"]
    first = link(lean["module"], lean["theorem"])
    cross = lean.get("cross_check")
    if cross:
        return t["p_cross"].format(first=first, second=link(cross["module"], cross["theorem"]), issue=esc(cross.get("issue", "")))
    if f["status"] == "certified":
        return t["p_one"].format(first=first)
    second = "BihLaw.Findings." + f["id"].replace("BIH-", "Bih") + "CrossCheck"
    if (ROOT / module_path(second)).exists():
        return t["p_unconfirmed"].format(first=first, second=link(second, second))
    return t["p_waiting"].format(first=first)


def status_label(f: dict, t: dict) -> str:
    if f["status"] == "candidate" and (f.get("lean") or {}).get("module"):
        return t["proved_once"]
    return t["status"][f["status"]]


def norm_html(i: int, n: dict, ref: str, dirs: dict, t: dict) -> str:
    src = f'<a href="{esc(n["url"])}" rel="noopener">{t["source"]}</a>' if n.get("url") else ""
    d = dirs.get((n["jurisdiction"], n["act"])) or dirs.get((None, n["act"]))
    text = f'<a href="{esc(tree(ref, d))}">{t["corpus"]}</a>' if d else ""
    links = " · ".join(x for x in (src, text) if x)
    return (f'<li><div class="cite"><span class="num">[{i}]</span> <strong>{esc(citation(n["article"], t))}</strong>, '
            f'{esc(n["act"])} <span class="muted">({esc(where(n["jurisdiction"], t))}, {esc(t["rank"].get(n["rank"], n["rank"]))})</span></div>'
            f'<div class="gazette muted">{esc(citation(n["gazette"], t))}{" · " + links if links else ""}</div>'
            f'<blockquote lang="bs">{esc(n["quote"])}</blockquote></li>')


def card(f: dict, ref: str, dirs: dict, registry: Registry, t: dict = TEXT["en"],
         translation: dict | None = None) -> tuple[str, dict]:
    f = localized(f, t, translation)

    def prose(text: str | None) -> str:
        return esc(text) if text else f'<span class="pending">{t["pending"]}</span>'

    juris = sorted({n["jurisdiction"] for n in f["norms"]}, key=jurisdiction_order)
    domains = sorted({registry.main_domain(n) for n in f["norms"]}, key=registry.order.index)
    kind_name, kind_def = t["kind"].get(f["kind"], (f["kind"], ""))
    facets = {"jurisdiction": juris, "domain": domains, "kind": [f["kind"]], "status": [f["status"]],
              "scope": [f["scope"]]}
    attrs = " ".join(f'data-{k}="{esc("|".join(v))}"' for k, v in facets.items())
    tags = [f'<span class="badge status-{esc(f["status"])}">{esc(status_label(f, t))}</span>',
            f'<span class="tag" title="{esc(kind_def)}">{esc(kind_name)}</span>',
            f'<span class="tag">{esc(t["scope"].get(f["scope"], f["scope"]))}</span>']
    tags += [f'<span class="tag tag-j">{esc(where(j, t))}</span>' for j in juris]
    tags += [f'<span class="tag tag-d">{esc(t["domain"].get(d, d))}</span>' for d in domains]
    acts = sorted({n["act"] for n in f["norms"]})
    by_act: dict = {}
    for n in f["norms"]:
        arts = by_act.setdefault(n["act"], [])
        if n["article"] not in arts:
            arts.append(n["article"])
    articles = "; ".join(f'{act}: {", ".join(citation(x, t) for x in arts)}' for act, arts in by_act.items())
    reason = (f'<p class="reason"><strong>{t["why_rejected"]}</strong> {prose(f["rejected_reason"])}</p>'
              if f["status"] == "rejected" and "rejected_reason" in f else "")
    open_terms = ""
    if f.get("open_terms"):
        items = "".join(f'<li><q lang="bs">{esc(o["term"])}</q> ({esc(o["article"])}): {t["decided_by"]} '
                        f'{esc(o["decided_by"])}. {esc(o["why"])}</li>' for o in f["open_terms"])
        open_terms = (f"<h4>{t['open_terms']}</h4><p>{t['open_intro']}</p>"
                      f"<ul>{items}</ul>")
    review = ""
    if f.get("legal_review"):
        r = f["legal_review"]
        review = (f'<p class="review"><strong>{t["review"]}</strong> {esc(t["verdict"].get(r["verdict"], r["verdict"]))} ({esc(r["reviewer"])}, '
                  f'{esc(r["date"])}): {esc(r["note"])}</p>')
    explanation = f'<h4>{t["explanation"]}</h4><p class="explanation">{prose(f["explanation"])}</p>'
    norms = "".join(norm_html(i, n, ref, dirs, t) for i, n in enumerate(f["norms"], 1))
    out = (f'<article class="finding" id="{esc(f["id"])}" {attrs} data-found="{esc(f["found_at"])}">'
           f'<header><a class="fid" href="#{esc(f["id"])}">{esc(f["id"])}</a> {" ".join(tags)}</header>'
           f'<h3>{esc(f["title"] or t["pending_title"])}</h3>'
           f'<p class="articles"><strong>{t["provisions"]}</strong> {esc(articles)}</p>'
           f'<p class="proof"><strong>{t["proof"]}</strong> {proof_html(f, ref, t)}</p>'
           f'{reason}{review}'
           f'<details><summary>{t["details"]}</summary>'
           f'<h4>{t["quoted"]}</h4><ol class="norms">{norms}</ol>'
           f'{defect_html(f, t)}{explanation}{open_terms}'
           f'<p class="muted small">{t["found"].format(issue=esc(f["found_in"]), date=esc(f["found_at"]), acts=esc("; ".join(acts)))}</p>'
           f'</details></article>')
    return out, facets


def options(name: str, label: str, counts: Counter, order: list, names, t: dict) -> str:
    keys = sorted(counts, key=lambda k: (order.index(k) if k in order else len(order), k))
    opts = "".join(f'<option value="{esc(k)}">{esc(names(k))} ({counts[k]})</option>' for k in keys)
    return (f'<label class="filter"><span>{esc(label)}</span><select name="{name}" data-facet="{name}">'
            f'<option value="">{t["all"]}</option>{opts}</select></label>')


ICON = ("data:image/svg+xml,%3Csvg xmlns=%22http://www.w3.org/2000/svg%22 viewBox=%220 0 16 16%22%3E%3Crect "
        "width=%2216%22 height=%2216%22 rx=%223%22 fill=%22%2394651f%22/%3E%3C/svg%3E")


def render(findings: list[dict], snapshot: str, commit: str, language: str = "en",
           translated: dict[str, dict] | None = None) -> str:
    t = TEXT[language]
    translated = translated or {}
    ref = commit or "main"
    dirs = corpus_dirs()
    registry = Registry()
    order = sorted(findings, key=lambda f: (STATUS_ORDER.index(f["status"]) if f["status"] in STATUS_ORDER else 9,
                                            f["id"]))
    cards, counts = [], {k: Counter() for k in ("jurisdiction", "domain", "kind", "status", "scope")}
    for f in order:
        c, facets = card(f, ref, dirs, registry, t, translated.get(f["id"]))
        cards.append(c)
        for k, vs in facets.items():
            counts[k].update(vs)
    st, total = counts["status"], len(findings)
    filters = "".join([
        options("status", t["f_status"], counts["status"], STATUS_ORDER, lambda k: t["status"].get(k, k), t),
        options("jurisdiction", t["f_jurisdiction"], counts["jurisdiction"], list(t["jurisdiction"]), lambda k: where(k, t), t),
        options("domain", t["f_domain"], counts["domain"], registry.order, lambda k: t["domain"].get(k, k), t),
        options("kind", t["f_kind"], counts["kind"], list(t["kind"]), lambda k: t["kind"].get(k, (k,))[0], t),
        options("scope", t["f_scope"], counts["scope"], list(t["scope"]), lambda k: t["scope"].get(k, k), t),
    ])
    commit_html = (f' ({t["commit"]} <a href="{esc(REPO)}/commit/{esc(commit)}"><code>{esc(commit[:10])}</code></a>)'
                   if commit else "")
    date = f'<time datetime="{esc(snapshot)}">{esc(snapshot)}</time>'
    summary = t["snapshot"].format(date=date, commit=commit_html, total=total, **{k: st[k] for k in STATUS_ORDER})
    number = (lambda n: f"{n:,}") if language == "en" else (lambda n: f"{n:,}".replace(",", "."))
    metrics = "\n".join(f'<div class="metric"><span>{t["m_" + k]}</span><strong>{number(n)}</strong></div>'
                        for k, n in [("total", total)] + [(k, st[k]) for k in STATUS_ORDER])
    data = t["assets"] + "findings.json"
    method = esc(blob(ref, "docs/method.md"))
    own = f'<span aria-current="true">{t["own_name"]}</span>'
    other = (f'<a id="other-language" href="{t["to_other"]}" lang="{t["other"]}" hreflang="{t["other"]}">{t["other_name"]}</a>')
    switch = " | ".join([own, other] if language == "en" else [other, own])
    alternates = "\n".join(f'<link rel="alternate" hreflang="{code}" href="{SITE}{path}">'
                           for code, path in (("en", ""), ("bs", "bs/"), ("x-default", "")))
    return f"""<!doctype html>
<html lang="{t['lang']}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{t['title']}</title>
<meta name="description" content="{esc(t['description'])}">
{alternates}
<link rel="icon" href="{ICON}">
<link rel="stylesheet" href="{t['assets']}style.css">
<script src="{t['assets']}language.js" data-other="{t['to_other']}"></script>
</head>
<body data-count-all="{esc(t['count_all'])}" data-count-match="{esc(t['count_match'])}">
<a class="skip" href="#results">{t['skip']}</a>
<header class="site">
<div class="wrap">
<nav class="site-nav" aria-label="{t['nav']}"><strong>● bih-law-lean</strong><span><a href="#results">{t['nav_findings']}</a><a href="{method}">{t['nav_method']}</a><a href="{data}">JSON</a><a href="{esc(REPO)}">GitHub</a></span>
<span class="language" role="group" aria-label="{t['switch']}">{switch}</span></nav>
<h1>{t['h1']}</h1>
<p class="lede">{t['lede']}</p>
<section class="metrics" aria-label="{t['stats']}">
{metrics}
</section>
<p class="snapshot">{summary} <a href="{data}" download>{t['download']}</a> ·
<a href="{esc(REPO)}">{t['repository']}</a> · <a href="{method}">{t['nav_method']}</a></p>
<div class="disclaimer" role="note">{t['disclaimer']}</div>
</div>
</header>
<main class="wrap">
<form class="controls" id="controls" role="search" onsubmit="return false">
<label class="search"><span>{t['search']}</span>
<input type="search" name="q" id="q" placeholder="{esc(t['placeholder'])}" autocomplete="off"></label>
<div class="filters">{filters}
<label class="filter"><span>{t['sort']}</span><select name="sort" id="sort">
<option value="status">{t['sort_status']}</option><option value="id">{t['sort_id']}</option>
<option value="new">{t['sort_new']}</option></select></label>
</div>
<div class="bar"><p id="count" aria-live="polite">{t['count_all'].format(total=total)}</p>
<button type="reset" id="reset">{t['clear']}</button></div>
</form>
<p class="nojs muted">{t['nojs']}</p>
<section id="results" aria-label="{t['results']}" data-total="{total}">
{chr(10).join(cards)}
</section>
<p id="empty" class="empty" hidden>{t['empty']} <button type="button" id="reset2">{t['clear']}</button></p>
</main>
<footer class="site"><div class="wrap">
<p>{t['disclaimer']}</p>
<p>{t['generated'].format(date=esc(snapshot))}</p>
</div></footer>
<script src="{t['assets']}app.js"></script>
</body>
</html>
"""


def build(out: Path, snapshot: str, commit: str, findings_path: Path = ROOT / "findings" / "findings.json") -> int:
    raw = findings_path.read_bytes()
    findings = json.loads(raw)
    (out / "bs").mkdir(parents=True, exist_ok=True)
    (out / "index.html").write_text(render(findings, snapshot, commit), encoding="utf-8")
    (out / "bs" / "index.html").write_text(render(findings, snapshot, commit, "bs", tr.load()), encoding="utf-8")
    for name in ("style.css", "app.js", "language.js"):
        shutil.copyfile(HERE / "static" / name, out / name)
    (out / "findings.json").write_bytes(raw)
    (out / ".nojekyll").write_text("", encoding="utf-8")
    return len(findings)


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--out", default=str(ROOT / "_site"))
    ap.add_argument("--snapshot-date", help="default: the date of the last commit")
    ap.add_argument("--commit", help="default: the last commit")
    a = ap.parse_args()
    commit = a.commit if a.commit is not None else git("rev-parse", "HEAD")
    snapshot = a.snapshot_date or git("log", "-1", "--format=%cs") or "unknown"
    n = build(Path(a.out), snapshot, commit)
    print(f"{a.out}: {n} findings, snapshot {snapshot}, commit {commit[:10] or '-'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
