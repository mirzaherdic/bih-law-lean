#!/usr/bin/env python3
"""Ingests the Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj (roadmap phase 5; MH-794).

  python3 scripts/corpus/zzh_vocational.py [--offline] [--dump]

Narodne novine Županije Zapadnohercegovačke 2/25 of 23. 1. 2025 (item 47), as published; source and amendment check in
corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: vocational education law (MH-794)". The Ministry of Education posts
the issue's pages 100–113 with a text layer. Pages are read by zzh_gazette.rows, which puts the labels hanging in the
margin back in front of their line. This recipe assembles the lines itself, because the issue indents a paragraph's
number ('(1)', first-line indent), so that '(2) i (6) ovog članka' at the column's left edge is a citation wrapped to a
new line (zzh_gazette.build takes the numbers at the edge for paragraphs):

  * bold 'Članak N.' starts an article, the bold lines under it are its title, other bold lines the chapter's title;
  * '(N)' at the first-line indent (14 pt right of the column's edge) starts a paragraph, 'a)' … 'z)', 'aa)' … 'dd)' an
    item; every other line continues the one before. No short line that ends a sentence is followed by a line without
    a label (--dump lists such places under "ends"), so no unnumbered paragraph is lost;
  * a hyphen at a line end is kept for the compounds in HYPHENS (each read in its sentence); an unlisted one stops the run.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import zzh_gazette  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
SLUG = "zakon-o-srednjem-strukovnom-obrazovanju-i-obuci-u-zupaniji-zapadnohercegovackoj"
TITLE = "Zakon o srednjem strukovnom obrazovanju i obuci u Županiji Zapadnohercegovačkoj"
URL = ("https://mozkszzh.gov.ba/wp-content/uploads/2025/05/"
       "Zakon-o-srednjem-strukovnoj-obrazovanju-i-obuci-u-ZZH.pdf")
SHA256 = "9645c1e032ba65ffdce89880b9e52befe2764fee5ab4d8a3e60943eed619ca4c"
FILE = "nn-zzh-2-2025-srednje-strukovno.pdf"
MASTHEAD = "STRANICA 100 - BROJ 2 ČETVRTAK 23. SIJEČNJA 2025."
ARTICLES = 58

ITEM = re.compile(r"^([a-zčćđšž]{1,2}\))\s*(\S.*)$")
# Line-end hyphens, all in compounds (the act divides no word at a line end).
HYPHENS = ("tehničko-tehnološka", "odgojno-obrazovnog", "odgojno-obrazovne")
# Dashes printed at the start of a wrapped line inside a sentence ('stručno' / '- teorijski dio'), not list labels
# (zzh_gazette.rows reads every dash as '-'): article -> the dash as printed.
DASHES = {"čl. 20": "-", "čl. 36": "–"}

NOTES = [
    "The law as the Assembly of Županija Zapadnohercegovačka adopted it at its 20th session on 23. 1. 2025 (Broj: "
    "01-02-1-XX-89/25) and published it in 2/25 (item 47); no amending act found (amendment check below). In force on the eighth day after publication (31. 1. 2025), "
    "applied from the beginning of the school year 2025/2026 (čl. 58), i.e. 1 September 2025 (čl. 18 st. (1)); from then "
    "the earlier Zakon o srednjem strukovnom obrazovanju i obuci 22/13 (not ingested) ceased to be in force (čl. 57).",
    "Source: the gazette pages 100 to 113 as the canton's Ministry of Education, Science, Culture and Sport posts them in "
    "its WordPress media library (mozkszzh.gov.ba), with a text layer: the end of the 2025 budget law, this law, and the "
    "start of the Zakon o udrugama. Read 2026-12-22. The gazette's own archive (skupstina-zzh.ba) needs a subscriber's "
    "login.",
    "Text as read (scripts/corpus/zzh_vocational.py): the running header, the enacting clause and the signature left out; "
    "printed lines joined; the labels hanging in the margin put back in front of their line. A '(N)' at the column's left "
    "edge is a citation wrapped to a new line (čl. 16 st. (9) and (10), čl. 52 st. (2) and (3)), not a paragraph number. "
    "The words were compared with a second reading of the file (pdf_text.paragraphs): no difference but the hyphens. "
    "Line-end hyphens, all kept as the hyphen of a compound: odgojno-obrazovnog (čl. 14), tehničko-tehnološka (čl. 23), "
    "odgojno-obrazovne (čl. 38).",
    "Printed as published: 'POGLAVLJE IX. PRIJELAZNE I ZAVRŠNE ODEDBE'; čl. 3 st. (1) item a) 'integralni su dio', item "
    "dd) 'samo promidžbu'; čl. 7 st. (3) 'iz stavka (2) ovog mora' (the word 'članka' missing); čl. 23 st. (4) 'kod "
    "poslovnog subjekata'; čl. 26 st. (3) item s) 'praktična nastave'; čl. 29 st. (7) 'iz stavaka (2) i (4)'; čl. 31 st. "
    "(6) cites st. (4) for the insurance st. (5) regulates; čl. 50 item b) 'ovog Zakonu'; čl. 52 st. (3) item i) with its "
    "label twice ('i) i)Pravilnik'). The lists skip q, š, đ and the like ('p)', 'r)'), and čl. 3 st. (1) goes on after "
    "z) with aa) to dd).",
    "Amendment check (2026-12-22, MH-794): the Ministry's media library lists no amending law; the Assembly's session "
    "invitations and press releases from the adoption (20th session, 23. 1. 2025) to the invitation to the session of 23. "
    "12. 2026 name no law on vocational education after it (two press release pages, ids 7001 and 8087, returned no "
    "text; the invitations to the same sessions were read). The gazette's own lists need a login and were not read.",
]


def fetch(offline: bool) -> bytes:
    path = ROOT / "corpus" / JURISDICTION / SLUG / "raw" / FILE
    if not (offline and path.exists()):
        req = urllib.request.Request(URL, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"{FILE}: SHA-256 {digest}, not {SHA256}: the Ministry's file changed")
    return data


def join(line: str, text: str, log: list[str]) -> str:
    if re.search(r"\w-$", line):
        word = re.search(r"([\w-]+-)$", line).group(1) + re.match(r"\w+", text).group(0)
        if word not in HYPHENS:
            raise SystemExit(f"line-end hyphen to read on the page: {word!r} in {line[-60:]!r}")
        log.append(word)
        return line + text
    if re.search(r"\w/$", line):   # 'općinsko/' / 'gradsko': the issue breaks the line after the slash
        log.append(line.split()[-1] + text.split()[0])
        return line + text
    return line + " " + text


def assemble(rows: list, edges: dict) -> tuple[list[dict], dict]:
    articles: list[dict] = []
    log = {"joined": [], "cited": [], "dashes": [], "ends": []}
    part, titles, state = "", [], "part"
    previous = None
    for r in rows:
        text = " ".join(r.text.split())
        left, right = edges[(r.page, 0 if (r.label_x or r.x0) < 290 else 1)]
        if r.bold:
            m = zzh_gazette.ARTICLE.match(text)
            if m:
                if titles:
                    part, titles = " ".join(titles), []
                articles.append({"article": f"čl. {m.group(1)}{m.group(2)}", "part": part, "paragraphs": []})
                state = "heading"
            elif state == "heading":
                a = articles[-1]
                a["heading"] = join(a["heading"], text, log["joined"]) if "heading" in a else text
            else:
                titles.append(text)
                state = "part"
            previous = None
            continue
        if not articles:
            raise SystemExit(f"text before the first article: {text!r}")
        a, state = articles[-1], "body"
        paragraphs = a["paragraphs"]
        label = r.label
        if not label:
            m = ITEM.match(text)
            if m:
                label, text = m.group(1), m.group(2)
        if label == "-":
            log["dashes"].append(f"{a['article']}: {text[:30]}")
            text, label = f"{DASHES[a['article']]} {text}", ""
        if re.match(r"^\(\d+\)$", label) and not 10 < r.label_x - left < 18:
            log["cited"].append(f"{a['article']}: {label} {text[:30]}")
            text, label = f"{label} {text}", ""
        if re.match(r"^\(\d+\)$", label):
            paragraphs.append(f"{label} {text}")
        elif label:
            if not paragraphs:
                raise SystemExit(f"{a['article']}: item before a paragraph: {text!r}")
            paragraphs[-1] += f"\n{label} {text}"
        elif not paragraphs:
            paragraphs.append(text)
        else:
            if previous is not None and re.search(r"[.:;]$", previous.text) and previous.x1 < right - 15:
                log["ends"].append(f"{a['article']} p.{r.page} x={r.x0:.0f}/{left:.0f}: {text[:60]}")
            head, sep, tail = paragraphs[-1].rpartition("\n")
            paragraphs[-1] = head + sep + join(tail, text, log["joined"])
        previous = r
    return articles, log


def build(offline: bool, dump: bool) -> int:
    rows = zzh_gazette.rows(fetch(offline))
    start = next(i for i, r in enumerate(rows) if r.bold and r.text == "ZAKON"
                 and rows[i + 1].text == "O SREDNJEM STRUKOVNOM")
    if not rows[start + 3].text == "ZAPADNOHERCEGOVAČKOJ":
        raise SystemExit("title not as expected")
    signature = next(i for i in range(start, len(rows)) if rows[i].text.startswith("Broj: 01-02-1-XX-89/25"))
    end = max(i for i in range(start, signature) if rows[i].text.startswith("Bosna i Hercegovina"))
    cut = rows[start + 4:end]
    articles, log = assemble(cut, zzh_gazette.column_edges(cut))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != ARTICLES:
        raise SystemExit(f"{count_articles(articles)} articles; {problems}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']}] {a.get('heading')}"] + a["paragraphs"]))
        print(json.dumps(log, ensure_ascii=False, indent=1))
        return 0
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    meta = {
        "title": TITLE, "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 2/25",
        "source_urls": [URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES,
        "published": {"issue": "2/25", "date": "2025-01-23",
                      "source": f"the masthead of the issue's pages ('{MASTHEAD}')"},
    }
    old = folder / "meta.json"
    if old.exists():
        before = json.loads(old.read_text(encoding="utf8"))
        meta.update({k: before[k] for k in ("norms_partial", "validity") if k in before})
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {count_articles(articles)} articles")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--dump", action="store_true", help="print the articles and the assembly's decisions")
    args = parser.parse_args()
    return build(args.offline, args.dump)


if __name__ == "__main__":
    sys.exit(main())
