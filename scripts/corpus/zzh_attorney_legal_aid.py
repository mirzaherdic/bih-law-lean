#!/usr/bin/env python3
"""Ingests two laws of Županija Zapadnohercegovačka (MH-994), each its first text with the amending laws applied:

  python3 scripts/corpus/zzh_attorney_legal_aid.py [--act attorney|legal-aid] [--offline] [--dump]

  * attorney:  Zakon o pravobraniteljstvu u Županiji Zapadnohercegovačkoj, 13/07 with 17/11, 21/17, 20/19;
  * legal-aid: Zakon o Županijskom zavodu za pravnu pomoć, 5/08 with 4/09, 20/13, 10/17, 26/24.

Source: for each law one PDF of the canton's Ministry of Justice and Administration, the gazette pages scanned, with a
recognised text layer (SHA-256, pages and amendment check: corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: laws on the
attorney's office and the legal aid institute (MH-994)"). pdf_text.py gives the lines; FIXES sets the words the
recognition misread to those of the rendered page (each fix is met once). The edits are in scripts/corpus/amendments/;
every word an edit inserts is looked for in the text layer of the amending laws, or named in READ_ON_PAGE.

The laws number no paragraph of their own and cite them by position; the amending laws number the ones they write.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import hashlib  # noqa: E402

import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles  # noqa: E402
from zzh_attorney_legal_aid_notes import ACTS  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
RUNNING = re.compile(r"^(?:.*STRANICA ?\d+ ?- ?BROJ ?\d+.*|ŽUPANIJ ?E ZAPADN.*|(?:PETAK|PONEDJELJAK), .* NARODNE NOVINE"
                     r"|PETAK, 5\. LISTOPADA 2007\.|PONEDJELJAK, 31\. OŽUJKA 2008\.|O?HERCEGOVAČKE ?\*?|ft)$")
PART = re.compile(r"^[IVX]+\.? [A-ZČĆĐŠŽ]{4}")
SECTION = re.compile(r"^\d\. (?:Imenovanje pravobranitelja|Prestanak službe pravo|Prava i dužnosti|Plaća$|Naknada plaće|Ostale)")
ITEM = re.compile(r"^(?:\d{1,2}\. |- )")


def fetch(act: dict, folder: Path, offline: bool) -> bytes:
    path = folder / "raw" / act["file"]
    if not (offline and path.exists()):
        req = urllib.request.Request(act["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=60) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    if (digest := hashlib.sha256(data).hexdigest()) != act["sha256"]:
        raise SystemExit(f"{act['file']}: SHA-256 {digest}, not {act['sha256']}: the file changed")
    return data


def base_articles(act: dict, lines: list[str]) -> list[dict]:
    start = next(i for i, t in enumerate(lines) if t == act["first_line"])
    end = next(i for i in range(start, len(lines)) if lines[i] == "Bosna i Hercegovina")
    text = "\n".join(t for t in lines[start:end] if not RUNNING.match(t)) + "\n"
    for old, new in act["fixes"]:
        if text.count(old) != 1:
            raise SystemExit(f"fix met {text.count(old)} times: {old!r}")
        text = text.replace(old, new)
    articles: list[dict] = []
    part = section = ""
    title = False        # the line before was a division title, which may go on
    for t in text.split("\n")[:-1]:
        if m := re.match(r"^Članak (\d+)\.$", t):
            articles.append({"article": f"čl. {m.group(1)}", "part": part} | ({"section": section} if section else {})
                            | {"paragraphs": []})
            title = False
        elif PART.match(t):
            part, section, title = t, "", True
        elif SECTION.match(t):
            section, title = t, False
        elif title:
            part += " " + t
        else:
            paragraphs = articles[-1]["paragraphs"]
            if paragraphs and ITEM.match(t):
                paragraphs[-1] += "\n" + t
            elif paragraphs and (t[0].islower() or t[0].isdigit() or not re.search(r"[.:”]$", paragraphs[-1])):
                paragraphs[-1] += " " + t       # a paragraph cut by the end of a column or page
            else:
                paragraphs.append(t)
    return articles


def words(text: str) -> set[str]:
    return set(re.findall(r"\w+", text))


def check_edits(act: dict, edits: list[dict], law: str) -> None:
    """Every word an edit inserts is in the amending laws, in the words it replaces or in READ_ON_PAGE."""
    known = words(law) | words(" ".join(act["read_on_page"]))
    for e in edits:
        article = e.get("article") if isinstance(e.get("article"), dict) else {}
        new = [e.get("new", ""), e.get("text", ""), *e.get("paragraphs", []), *article.get("paragraphs", [])]
        if missing := words("\n".join(new)) - known - words(e.get("old", "")):
            raise SystemExit(f"{e['by']}: words not in the amending laws: {missing}")


def build(act: dict, offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    lines = [" ".join(t.split()) for t in pdf_text.pdf_lines(fetch(act, folder, offline), ARTICLE)]
    articles = base_articles(act, lines)
    if len(articles) != act["base_articles"]:
        raise SystemExit(f"{len(articles)} articles in the first text")
    edits_file = HERE / "amendments" / f"{JURISDICTION}-{act['slug']}.json"
    edits = json.loads(edits_file.read_text(encoding="utf8")) if edits_file.exists() else []
    first_amending = next(i for i, t in enumerate(lines) if act["amending_from"] in t)
    check_edits(act, edits, "\n".join(lines[first_amending:]))
    amend.apply(articles, edits)
    repealed = act.get("repealed", {})
    if problems := [p for p in check_sequence(articles) if p not in {f"{a} has no text" for a in repealed}]:
        raise SystemExit(f"{problems}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']} | {a.get('section')}]"] + [f"¶ {p}" for p in a["paragraphs"]]))
        return
    meta = {"title": act["title"], "jurisdiction": JURISDICTION, "rank": "law", "gazette": act["gazette"],
            "source_urls": [act["url"]], "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "paragraphs_by_position": True, "articles": count_articles(articles),
            "notes": act["notes"], "published": act["published"]}
    if repealed:
        meta["repealed"] = repealed
    order = ("article", "part", "section", "heading", "paragraphs")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if k in a}, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--act", choices=sorted(ACTS), help="one act only")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles")
    args = parser.parse_args()
    for name in [args.act] if args.act else list(ACTS):
        build(ACTS[name], args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
