#!/usr/bin/env python3
"""Ingests the Zenica-Doboj laws on social protection and on the supplementary rights of veterans (MH-3048).

  python3 scripts/corpus/zdk_social_protection_veterans.py [--offline] [--only social|veterans] [--dump] [--joins]

  social    Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, the official consolidated text
            in Službene novine ZDK 4/25 (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24), which numbers the articles anew
  veterans  Zakon o dopunskim pravima branilaca i članova njihovih porodica, Službene novine ZDK 15/24, as published

Each issue is checked by SHA-256 and read from its text layer by the place of the lines on the page. A line starts a paragraph or
an item by its label or, in an article that numbers no paragraph, by its first-line indent. The issues divide one word at a
line end (DIVIDED); every other hyphen there stays (--joins lists them). The letters of the articles are compared with those of the pages.
--offline uses the files in the acts' raw/ folders; --dump prints the articles and writes nothing.
Notes: zdk_social_protection_veterans_notes.py.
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

import pdf_text  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from zdk_social_protection_veterans_notes import NOTES  # noqa: E402

JURISDICTION = "canton-zenicko-dobojski"
LISTING = "https://zdk.ba/preuzimanja/sluzbene-novine"
URL = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId={}"
GAZETTE = "Službene novine Zeničko-dobojskog kantona"
ISSUES = {   # issue: (fileId, name, SHA-256)
    "4/25": (7785, "slzdk-04-2025-bs", "f69728c2117345866b88c7c4167fb5e4dc2a0eb115f23c177cc234e56966441f"),
    "15/24": (7755, "slzdk-15-2024-bs", "4806076f0f91ac358aca1d24e50e65d5ab8e3742504aaf85cd8b418bbf55533a"),
}
ACTS = {
    "social": {
        "slug": "zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom",
        "title": "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
        "gazette": "4/25 – prečišćeni tekst (13/07, 13/11, 14/12, 3/15, 2/16, 3/17, 16/22, 8/24)",
        "issue": "4/25", "start": "DIO PRVI – OSNOVNE ODREDBE", "end": "Broj: 01-02-2443-2/25",
        "last": 148, "gaps": {90, 98}, "lettered": {18: "a", 78: "a", 90: "a", 98: "abcdefg"},
        "published": {"issue": "13/07", "date": "2007-07-26",
                      "source": "the masthead of 13/07 ('Godina XII - Broj 13 ZENICA, Četvrtak, 26.07.2007.')"},
        "consolidation": {
            "status": "official", "by": "Assembly of the Zenica-Doboj Canton (its Legislative Commission, Zakonodavno-pravna komisija)",
            "by_bs": "Zakonodavno-pravna komisija Skupštine Zeničko-dobojskog kantona", "label": "-Prečišćeni tekst-",
            "evidence": "Zakonodavno-pravna komisija Skupštine Zeničko-dobojskog kantona, na 35. sjednici održanoj dana, 24.02.2025. "
                        "godine, utvrdila je Prečišćeni tekst"},
        "left": (51, 298), "titles": False,
    },
    "veterans": {
        "slug": "zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica",
        "title": "Zakon o dopunskim pravima branilaca i članova njihovih porodica", "gazette": "15/24",
        "issue": "15/24", "start": "DIO PRVI - OPĆE ODREDBE", "end": "Broj: 01-02-13716/24", "last": 65, "gaps": set(), "lettered": {},
        "published": {"issue": "15/24", "date": "2024-08-08",
                      "source": "the issue's masthead ('Godina XXIX - Broj 15 ZENICA, četvrtak, 08.08.2024.god.')"},
        "consolidation": {"status": "as_published", "by": f"{GAZETTE} 15/24", "by_bs": f"{GAZETTE} 15/24",
                          "evidence": "As published in 15/24"},
        "left": (51, 297), "titles": True,
    },
}
RUNNING = re.compile(r"SLUŽBENE NOVINE ZENIČKO")
ARTICLE = re.compile(r"^Član (\d+[a-z]?)\.$")
LABEL = re.compile(r"^(?:[a-z]|\d{1,2})\)$")
ITEM = re.compile(r"^(?:[a-z]|\d{1,2})\) ")
CITED = re.compile(r"^[a-z]\) i [a-z]\) ")   # 'tačka b), c),' / 'd) i e) ovog zakona'
DIVIDED = ("samozastu-panja",)   # 4/25, čl. 80
PARAGRAPH = re.compile(r"^\(\d{1,2}\) ")


class Row:
    def __init__(self, page: int, column: int, left: float, line):
        self.page, self.column, self.x, self.y = page, column, line.x0 - left, line.y
        self.bold = "Bold" in line.font_start
        self.text = " ".join(line.text.split())


def fetch(issue: str, slug: str, offline: bool) -> bytes:
    ident, name, sha = ISSUES[issue]
    path = ROOT / "corpus" / JURISDICTION / slug / "raw" / f"{name}.pdf"
    if not path.exists():
        if offline:
            raise SystemExit(f"{path}: not there")
        path.parent.mkdir(parents=True, exist_ok=True)
        request = urllib.request.Request(URL.format(ident), headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(request, timeout=120) as answer:
            path.write_bytes(answer.read())
    raw = path.read_bytes()
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{path}: not the file read")
    return raw


def rows(act: dict, raw: bytes) -> list[Row]:
    """The act's lines in reading order, each hanging label put back before the line on its baseline."""
    out: list[Row] = []
    for number, (_, _, lines) in enumerate(pdf_text.page_lines(raw)):
        found = [Row(number, int(line.x0 > act["left"][1] - 6), act["left"][int(line.x0 > act["left"][1] - 6)], line)
                 for line in lines if not RUNNING.search(line.text)]
        labels = [r for r in found if LABEL.match(r.text)]
        kept = [r for r in found if not LABEL.match(r.text)]
        for label in labels:
            beside = [r for r in kept if r.column == label.column and abs(r.y - label.y) < 1.5 and r.x > label.x]
            if len(beside) != 1 or ITEM.match(beside[0].text):
                if out and not any(r.text.startswith(act["end"]) for r in out):
                    raise SystemExit(f"page {number}: the label {label.text} at {label.y:.0f} stands beside {len(beside)} lines")
                continue
            beside[0].text = f"{label.text} {beside[0].text}"
        out += sorted(kept, key=lambda r: (r.column, -r.y, r.x))
    first = next(i for i, r in enumerate(out) if r.text == act["start"])
    last = next(i for i in range(first, len(out)) if out[i].text.startswith(act["end"]))
    return out[first:last]


def join(a: str, b: str, joins: list[str]) -> str:
    if a.endswith("-") and not a.endswith(" -"):
        word = a.rsplit(" ", 1)[-1] + b.split(" ", 1)[0]
        if word in DIVIDED:
            return a[:-1] + b
        joins.append(word)
        return a + b
    if re.search(r"\w–$", a):   # 'nišana–' / 'nadgrobnog'
        return a + b
    return f"{a} {b}"


def split(act: dict, found: list[Row]) -> tuple[list[dict], list[str], list[str]]:
    articles: list[dict] = []
    joins: list[str] = []
    unnumbered: list[str] = []
    part = ["", "", ""]
    title = None
    previous = None
    for r in found:
        text = r.text
        level = 0 if re.match(r"^(DIO|PRIJELAZNE) ", text) else 1 if re.match(r"^POGLAVLJE ", text) else 2 if re.match(r"^Odjeljak ", text) else None
        if r.bold and (m := ARTICLE.match(text)):
            articles.append({"article": f"čl. {m[1]}", "part": " / ".join(filter(None, part)), "heading": "", "paragraphs": []})
            title = None
        elif r.bold and level is not None:
            part[level:] = [text] + [""] * (2 - level)
            title = level
        elif r.bold and title is not None:
            part[title] = join(part[title], text, joins)
        elif r.bold and act["titles"] and not articles[-1]["paragraphs"]:
            a = articles[-1]
            a["heading"] = join(a["heading"], text, joins).strip()
        elif r.bold:
            raise SystemExit(f"bold line inside {articles[-1]['article']}: {text}")
        else:
            paragraphs = articles[-1]["paragraphs"]
            numbered = bool(paragraphs) and bool(PARAGRAPH.match(paragraphs[0]))
            cites = previous is not None and re.search(r"\bstav[a-z]*$", previous.text)   # čl. 92 of 4/25: 'člana 87. stav' / '(1) tačka g)' (MH-3283)
            if PARAGRAPH.match(text) and r.x < 4 and not cites or not paragraphs:
                paragraphs.append(text)
            elif re.match(r"^\d\. [A-Z]", text) and r.x > 20 and re.search(r"[:;.]$", previous.text):   # čl. 142 of 4/25
                paragraphs[-1] += "\n" + text
            elif ITEM.match(text) and r.x > 8 and not CITED.match(text) and not re.search(r"\b(tačk[aei]|stav|član[au]?)$", previous.text):
                paragraphs[-1] += "\n" + text
            elif (not numbered and 8 < r.x < 20 and previous.x < 4 and previous.text.endswith((".", ":", ";"))
                  or numbered and re.search(r"[.:]$", previous.text) and previous.page == r.page and previous.column == r.column
                  and previous.y - r.y > 13):
                unnumbered.append(f"{articles[-1]['article']} '{text[:50]}'")
                paragraphs.append(text)
            else:
                paragraphs[-1] = join(paragraphs[-1], text, joins)
        previous = r
    for a in articles:
        if not a["part"]:
            del a["part"]
        if not a["heading"]:
            del a["heading"]
    return articles, joins, unnumbered


def letters(text: str) -> str:
    return re.sub(r"[\s|\u00ad-]", "", text)


def check(act: dict, found: list[Row], articles: list[dict]) -> None:
    kept, parts = "", ["", "", ""]
    for a in articles:
        now = a.get("part", "").split(" / ")
        for i, title in enumerate(now):
            if title not in parts:
                kept += title
        parts = now
        kept += a["article"].replace("čl.", "Član") + "." + a.get("heading", "") + "".join(a["paragraphs"])
    ours, page = letters(kept), letters("".join(r.text for r in found))
    if sorted(ours) != sorted(page):
        raise SystemExit(f"{len(ours)} letters kept, {len(page)} on the pages")
    if ours != page:
        k = next(i for i, (x, y) in enumerate(zip(ours, page)) if x != y)
        raise SystemExit(f"the order differs at …{ours[k - 30:k + 30]} / {page[k - 30:k + 30]}")
    for a in articles:
        numbers = [int(m[1]) for p in a["paragraphs"] if (m := re.match(r"^\((\d+)\) ", p))]
        if numbers != list(range(1, len(numbers) + 1)):
            raise SystemExit(f"{a['article']}: paragraphs {numbers}")
        for p in a["paragraphs"]:
            labels = "".join(re.findall(r"^([a-z])\) ", p, re.M))
            if labels not in ("abcdefghijklmnopqrstuvwxyz"[:len(labels)], "abcdefghijklmnoprstuvz"[:len(labels)]):
                raise SystemExit(f"{a['article']}: items {labels}")


def build(key: str, args) -> None:
    act = ACTS[key]
    found = rows(act, fetch(act["issue"], act["slug"], args.offline))
    articles, joins, unnumbered = split(act, found)
    if args.joins:
        print(*sorted(set(joins)), sep="\n")
        return
    check(act, found, articles)
    printed = [f"čl. {n}{letter}" for n in range(1, act["last"] + 1)
               for letter in ([] if n in act["gaps"] else [""]) + list(act["lettered"].get(n, ""))]
    if [a["article"] for a in articles] != printed:
        raise SystemExit(f"{key}: the articles are not those expected")
    if args.dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('heading', '')}", *a["paragraphs"], sep="\n")
        print("UNNUMBERED", *unnumbered, sep="\n  ")
        return
    ident, name, sha = ISSUES[act["issue"]]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "law", "gazette": f"{GAZETTE} {act['gazette']}",
        "published": act["published"],
        "source_urls": [URL.format(ident), LISTING],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True, "consolidation": act["consolidation"],
        "articles": count_articles(articles),
        "source_files": {act["issue"]: {"name": name, "sha256": sha}},
        "notes": NOTES[key] + [
            "Text as extracted (scripts/corpus/zdk_social_protection_veterans.py): the text layer of the Bosnian edition; running heads, "
            "the enacting clause, the title and the signature are left out. Compounds broken at a line end after their own hyphen, "
            "which stays: " + ", ".join(sorted(set(joins))) + "."],
    }
    folder = ROOT / "corpus" / JURISDICTION / act["slug"]
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{JURISDICTION}/{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--dump", action="store_true", help="print the articles, write nothing")
    parser.add_argument("--joins", action="store_true", help="list the words broken at a line end")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args)
    return 0


if __name__ == "__main__":
    sys.exit(main())
