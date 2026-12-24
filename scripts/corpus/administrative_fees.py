#!/usr/bin/env python3
"""Ingests the laws on administrative fees of the Federation of BiH and of Županija Zapadnohercegovačka (MH-1395).

  python3 scripts/corpus/administrative_fees.py [--act fbih|zzh] [--offline] [--dump] [--compare]

  * fbih: Zakon o federalnim upravnim pristojbama i Tarifi federalnih upravnih pristojbi, 6/98 with 8/00 and 43/13 applied
          (45/10 and 98/17 change the tariff only). Base text: the Tax Administration's PDF of 6/98.
  * zzh:  Zakon o upravnim pristojbama s Tarifom upravnih pristojbi Županije Zapadnohercegovačke, 8/14 with 25/19 and 23/25
          applied (29/21 changes the tariff only). One scan with a recognised text layer; FIXES sets the misread words to
          those of the rendered page.

The articles only: the tariffs are not ingested. Edits: scripts/corpus/amendments/<jurisdiction>-<slug>.json, every word an edit
inserts is looked for in the amending laws. --compare prints where the FBiH text differs from the Tax Administration's own
consolidation. --offline uses the originals in raw/. Sources: corpus/sources/fbih.md and canton-zapadnohercegovacki.md, "(MH-1395)".
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
import unicodedata
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fbih_register  # noqa: E402
import pdf_text  # noqa: E402
from administrative_fees_notes import ACTS  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402

ARTICLE = re.compile(r"^(?:Član|Članak) (\d+)\.$")
PART = re.compile(r"^(?:POGLAVLJE )?[IVX]+(?:\.| ?-) ?[A-ZČĆŽŠĐ]*")
CAPS = re.compile(r"^[A-ZČĆŽŠĐ ,]+$")
SECTION = re.compile(r"^\d\. [A-ZČĆŽŠĐ ]{6,}$")
RUNNING = re.compile(r"STRANICA \d+|^SRIJEDA 16\. TRAVNJA|^ŽUPANIJE ZAPADNOHERCEGOVAČKE$|^NARODNE NOVINE$")


def folder(act: dict) -> Path:
    return ROOT / "corpus" / act["jurisdiction"] / act["slug"]


def read(act: dict, name: str, offline: bool) -> bytes:
    url, sha = act["files"][name]
    path = folder(act) / "raw" / name
    if not (offline and path.exists()):
        with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": USER_AGENT}), timeout=60) as r:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(r.read())
    data = path.read_bytes()
    if (digest := hashlib.sha256(data).hexdigest()) != sha:
        raise SystemExit(f"{name}: SHA-256 {digest}, not {sha}: the file changed")
    return data


def lines_of(name: str, raw: bytes) -> list[str]:
    lines = pdf_text.pdf_lines(raw, ARTICLE) if name.endswith(".pdf") else fbih_register.text_lines(raw)
    return [" ".join(t.split()) for t in lines if t.strip()]


def fixed(act: dict, text: str) -> str:
    for old, new, *count in act["fixes"]:
        if text.count(old) != (count[0] if count else 1):
            raise SystemExit(f"{act['key']}: fix met {text.count(old)} times: {old!r}")
        text = text.replace(old, new)
    return text


def split(act: dict, lines: list[str]) -> list[dict]:
    """The articles from the first division title to the signatures."""
    start = lines.index(act["first"])
    lines = lines[start:next(i for i in range(start, len(lines)) if lines[i].startswith(act["last"]))]
    if act["key"] == "zzh":
        lines = [t for t in lines if not RUNNING.search(t)]
    articles: list[dict] = []
    part = section = ""
    title = heading = False     # inside a division title; inside an article's title
    for t in fixed(act, "\n".join(lines)).split("\n"):
        paragraphs = articles[-1]["paragraphs"] if articles else []
        if m := ARTICLE.match(t):
            articles.append({"article": f"čl. {m[1]}", "part": part} | ({"section": section} if section else {})
                            | {"paragraphs": []})
            title, heading = False, act["key"] == "zzh"
        elif heading:
            articles[-1]["heading"] = (articles[-1].get("heading", "") + " " + t).strip()
            heading = not t.endswith(")")
        elif PART.match(t) and CAPS.match(re.sub(r"[.\-]", "", t)):
            part, section, title = t, "", True
        elif SECTION.match(t):
            section, title = t, False
        elif title and CAPS.match(t):
            part += " " + t
        elif title or not articles:
            raise SystemExit(f"{act['key']}: under a division title: {t[:80]!r}")
        elif not paragraphs or re.match(r"^\(\d+\) ", t) and act["key"] == "zzh" and not re.search(r"stavka$", paragraphs[-1]):
            paragraphs.append(t)
        elif re.match(r"^\d+\. ", t) and paragraphs[0].startswith("1. "):
            paragraphs.append(t)        # FBiH: a paragraph numbered "1."
        elif re.match(r"^(?:\d+\. |[a-z]\) |- )", t):
            paragraphs[-1] += "\n" + t
        else:
            paragraphs[-1] += " " + t
    for a in articles:                  # numbered paragraphs in order
        numbers = [int(m[1]) for p in a["paragraphs"] if (m := re.match(r"^\(?(\d+)[.)]", p))]
        if numbers and numbers != list(range(1, len(a["paragraphs"]) + 1)):
            raise SystemExit(f"{a['article']}: paragraphs numbered {numbers}")
    return articles


def fold(text: str) -> str:
    """Lower case without diacritics; đ as dj, as the register's pages of 1998 and 2000 write it."""
    text = unicodedata.normalize("NFKC", text).lower().replace("đ", "dj")
    return "".join(c for c in unicodedata.normalize("NFD", text) if not unicodedata.combining(c))


def words(text: str) -> set[str]:
    return set(re.findall(r"\w+", fold(text)))


def apply_edits(act: dict, articles: list[dict], offline: bool) -> int:
    edits = json.loads((HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
    known = {gazette: words("\n".join(lines_of(name, read(act, name, offline))[slice(*cut)]))
             for gazette, (name, cut) in act["amending"].items()}
    for e in edits:
        article = e["article"] if isinstance(e["article"], dict) else {}
        new = words("\n".join([e.get("new", ""), e.get("text", ""), *e.get("paragraphs", []), *article.get("paragraphs", [])]))
        if missing := new - known[e["by"].split()[0]] - words(e.get("old", "")) - set(act["read_on_page"]):
            raise SystemExit(f"{e['by']}: words not in the amending law: {missing}")
    try:
        amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(f"{act['key']}: {e}")
    return len(edits)


def compare(act: dict, articles: list[dict], offline: bool) -> None:
    for name, base in act.get("witnesses", {}).items():
        text = " ".join(lines_of(name, read(act, name, offline)))
        mine = " ".join(p for a in (base_articles(act, offline) if base else articles) for p in a["paragraphs"])
        a, b = (re.findall(r"\w+", fold(t)) for t in (mine, text))
        print(f"== {name}: against the {'text of 6/98' if base else 'text with the amendments'}")
        for op, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
            if op != "equal" and m - k < 40:
                print(f"  {op}: {' '.join(a[max(0, i - 3):i])} [{' '.join(a[i:j])}] / [{' '.join(b[k:m])}]")


def base_articles(act: dict, offline: bool) -> list[dict]:
    return split(act, lines_of(act["base"], read(act, act["base"], offline)))


def build(act: dict, args: argparse.Namespace) -> None:
    articles = base_articles(act, args.offline)
    if len(articles) != act["base_articles"]:
        raise SystemExit(f"{act['key']}: {len(articles)} articles in the first text")
    edits = apply_edits(act, articles, args.offline)
    if problems := check_sequence(articles):
        raise SystemExit(f"{act['key']}: {problems[:5]}")
    if args.compare:
        return compare(act, articles, args.offline)
    if args.dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']} | {a.get('section')}] {a.get('heading', '')}"]
                            + [f"¶ {p}" for p in a["paragraphs"]]))
        return None
    meta = {"title": act["title"], "jurisdiction": act["jurisdiction"], "rank": "law", "gazette": act["gazette"],
            "source_urls": [url for url, _ in act["files"].values()],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False,
            "published": act["published"]}
    if act.get("paragraphs_by_position"):
        meta["paragraphs_by_position"] = True
    meta |= {"articles": count_articles(articles), "notes": act["notes"] + [f"Edits applied: {edits}."]}
    order = ("article", "part", "section", "heading", "paragraphs")
    with (folder(act) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if k in a}, ensure_ascii=False) + "\n")
    (folder(act) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['jurisdiction']}/{act['slug']}: {count_articles(articles)} articles, {edits} edits")
    return None


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--act", choices=sorted(ACTS), help="one act only")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles, write nothing")
    parser.add_argument("--compare", action="store_true", help="print the differences from the other copies, write nothing")
    args = parser.parse_args()
    for key in [args.act] if args.act else list(ACTS):
        build({"key": key} | ACTS[key], args)
    return 0


if __name__ == "__main__":
    sys.exit(main())
