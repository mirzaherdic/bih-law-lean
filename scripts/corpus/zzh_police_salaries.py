#!/usr/bin/env python3
"""Ingests the Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke (phase 5; MH-797).

  python3 scripts/corpus/zzh_police_salaries.py [--offline] [--dump]

Narodne novine Županije Zapadnohercegovačke 14/26 of 10. 6. 2026, item 520. Only the law's first page (p. 846: čl. 1 and
čl. 2 st. (1) to the middle of item i)) was found of the gazette text, at the end of the file in which the canton's
inspection authority posts the law before it. THE TEXT WRITTEN HERE IS THE GOVERNMENT'S BILL of 20. 5. 2026, which the
Assembly adopted with three amendments whose words were not found (NOTES; corpus/sources/canton-zapadnohercegovacki.md,
"ŽZH: police salaries law (MH-797)"). The bill has a text layer in the Ministry of Finance's copy; the Assembly's own
copy, a scan, was read beside it page by page. The recipe compares the gazette's page with the bill word for word and
stops at a difference.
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
import zzh_gazette  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
SLUG = "zakon-o-placama-i-naknadama-policijskih-sluzbenika-zupanije-zapadnohercegovacke"
TITLE = "Zakon o plaćama i naknadama policijskih službenika Županije Zapadnohercegovačke"
BILL = {"url": "https://mfzzh.gov.ba/wp-content/uploads/2026/10/prijedlog-zakona-place-policijski-sluzbenici-2026.pdf",
        "file": "prijedlog-zakona-2026-05-20.pdf",
        "sha256": "ccf55e5b5b60aa0f01e980c7a51246a264e467812bf1bbfa90d6969f3979b86e"}
GAZETTE = {"url": "https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1411_nas-zakon-o-placama-14-26.pdf",
           "file": "nn-zzh-14-2026-str-831-846.pdf",
           "sha256": "ea7c7f4e197df220736ee31aee8d504ec381866f83a7704366fd7c94c40baee1"}
SCAN_URL = ("https://www.skupstina-zzh.ba/Documents/2026/7070/"
            "Prijedlog%20Zakona%20o%20placama%20i%20naknadama%20policijskih%20sluzbenika%20ZZH.pdf")
PRESS_URL = "https://www.skupstina-zzh.ba/Opsirnije.aspx?id=7077"
ARTICLES = 38
GAZETTE_END = "vremena utvrđen Zakonom koji regulira policijske"

ARTICLE = re.compile(r"^Članak (\d+)\.$")
LABEL = re.compile(r"^(\(\d+\)|[a-z]\))\s*(?=\S)")
# Lines pdf_text breaks inside a sentence: the start of the wrapped line -> the end of the line before it.
WRAPPED = {"8. ovoga Zakona i boda": "iz članka", "(1) ovoga Zakona,": "iz članka 7. stavka",
           "u visini od 50%": "godišnjeg odmora"}
ROWS = re.compile(r"([IVX]+)\. (\D+?) (\d,\d\d)(?: |$)")

NOTES = [
    "**This is the text of the Government's bill, not the gazette text.** The Assembly of Županija Zapadnohercegovačka adopted "
    "the law at its 26th session on 10. 6. 2026 and published it the same day in Narodne novine ŽZH 14/26 (item 520, from "
    "p. 846). The Assembly's press release (skupstina-zzh.ba/Opsirnije.aspx?id=7077) reports that three amendments by the "
    "president of the HDZ BiH club, Ivan Leko, were accepted by the Government and adopted unanimously, and that three by the member "
    "Tomislav Bandić were rejected. The words of the three adopted amendments were not found, so the provisions they changed are "
    "not known: any provision below except those read in the gazette may differ from the law in force, and article numbers "
    "may have moved. No finding may be certified on this text before the gazette pages are read.",
    "Read in the gazette (14/26 p. 846) and identical word for word with the bill: the title, čl. 1 and čl. 2 st. (1) items "
    "a) to h), and item i) to the words 'Zakonom koji regulira policijske', where the page ends. The page is the last of the "
    "file in which the canton's Uprava za inspekcijske poslove (uip-zzh.com, 'Legislativa') posts the preceding law, item "
    "519; the following pages were not found on any free official site.",
    "The day of application is the most doubtful point. The bill's čl. 35 says that the law applies from 12. 12. 2026, or "
    "earlier 'sukladno pisanom sporazumu ugovornih strana', and its čl. 36 e) and 37 build on it. In the companion law "
    "adopted at the same session (Zakon o plaćama i naknadama korisnika Proračuna, item 519) the bill's article with the "
    "same exception (its čl. 57: application to schools from 3. 10. 2026 and 16. 2. 2027) is gone from the gazette text, which "
    "applies from 1. 6. 2026 (its čl. 60); the press release calls the amendments adopted to it 'tehničke prirode'. Whether the amendments to this law did the "
    "same is not known; 12. 12. 2026 must not be used as a known date of application.",
    "Source of the text: the bill the Government established at its 98th session on 20. 5. 2026, in the Ministry of Finance's copy "
    "(mfzzh.gov.ba, a text layer), split by scripts/corpus/zzh_police_salaries.py; the copy sent to the Assembly (received 26. 5. "
    "2026; skupstina-zzh.ba/Documents/2026/7070/, a scan, the bill on pp. 3 to 13 of the file) was read beside it article by "
    "article: no difference found. Left out: the heading 'PRIJEDLOG', the enacting clause and the signature block. The table of "
    "čl. 9 (three columns) is written one row per line, cells joined by ' | '.",
    "Printed so in the bill: čl. 2 st. (1) item a) '( u daljnjem tekstu : Županije )' (the gazette without the inner spaces); "
    "item f) ends with a closing quotation mark that nothing opens (the gazette too); čl. 7 st. (2) has no full stop; čl. 8 st. (2) 'slijedeću' beside "
    "'sljedeću' in st. (1); čl. 12 st. (5) and čl. 33 st. (1) item b) no space after a comma; čl. 16 st. (2) '1.000,00KM', st. "
    "(4) 'uvjeta i postupka … uvjete i postupka'; čl. 20 st. (4) 'financijsku pomoću'; čl. 25 'povoljnije po policijskog "
    "službenika'; čl. 30 st. (1) 'ostvaruje se' with a plural subject; čl. 31 'Ministrstva'; čl. 33 st. (1) item c) 'iz članak 12.'. A "
    "space was put after '(1)' in čl. 28.",
    "Seniority is written twice: čl. 6 st. (1) raises the basic salary by 0,5% for each started year of insurance service, up to "
    "20%, and čl. 7 st. (3) raises the salary (basic salary, supplement and allowances) by 0,5% for each started year of service, "
    "up to 20%; čl. 10 speaks of the part for seniority 'iz članka 7. stavka (3)'.",
    "Dates: published 10. 6. 2026 (masthead). By the bill's čl. 38 in force on the eighth day after publication, 18. 6. "
    "2026 (the bill's words; not read in the gazette).",
    "Amendment check (2026-12-22, MH-797): no amending law in the Assembly's session invitations and press releases after 10. "
    "6. 2026 (ids to 8110; the invitation to the 3rd session of the new Assembly posted on 16. 12. 2026 is the last), nor in the media libraries of "
    "the Ministry of Internal Affairs and the Ministry of Finance. The gazette's own archive needs a login and was not read.",
]


def fetch(source: dict, offline: bool) -> bytes:
    path = ROOT / "corpus" / JURISDICTION / SLUG / "raw" / source["file"]
    if not (offline and path.exists()):
        req = urllib.request.Request(source["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=60) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != source["sha256"]:
        raise SystemExit(f"{source['file']}: SHA-256 {digest}, not {source['sha256']}: the posted file changed")
    return data


def unwrap(lines: list[str]) -> list[str]:
    out, used = [], set()
    for line in lines:
        start = next((w for w in WRAPPED if line.startswith(w)), None)
        if start and out[-1].endswith(WRAPPED[start]):
            out[-1] += " " + line
            used.add(start)
        else:
            out.append(line)
    if used != set(WRAPPED):
        raise SystemExit(f"wrapped lines not found: {set(WRAPPED) - used}")
    return out


def table(lines: list[str]) -> list[str]:
    """The rows of čl. 9, from the run of cells the text layer gives."""
    i = next(k for k, line in enumerate(lines) if line.startswith("Platni razredi Činovi"))
    j = next(k for k in range(i, len(lines)) if ARTICLE.match(lines[k]))
    cells = " ".join(lines[i:j])
    rows = ROWS.findall(cells)
    rest = ROWS.sub("", cells).split()
    if len(rows) != 10 or rest != "Platni razredi Činovi Koeficijent".split():
        raise SystemExit(f"table of čl. 9 not as expected: {rows} {rest}")
    text = ["Platni razredi | Činovi | Koeficijent"] + [f"{a}. | {b} | {c}" for a, b, c in rows]
    return lines[:i] + ["\n".join(["TABLE"] + text)] + lines[j:]


def parse(lines: list[str]) -> list[dict]:
    start = next(i for i, line in enumerate(lines) if line.startswith("POGLAVLJE I."))
    end = next(i for i, line in enumerate(lines) if line.startswith("Bosna i Hercegovina Federacija"))
    articles, part, heading = [], "", False
    for line in table(unwrap(lines[start:end])):
        m = ARTICLE.match(line)
        if line.startswith("POGLAVLJE "):
            part, heading = line, False
        elif line == "NAKNADAMA" and part.endswith(" I"):
            part += " " + line
        elif m:
            articles.append({"article": f"čl. {m.group(1)}", "part": part, "paragraphs": []})
            heading = True
        elif heading:
            if not (line.startswith("(") and line.endswith(")")):
                raise SystemExit(f"{articles[-1]['article']}: no title: {line!r}")
            articles[-1]["heading"], heading = line, False
        else:
            paragraphs = articles[-1]["paragraphs"]
            label = LABEL.match(line)
            text = f"{label.group(1)} {line[label.end():]}" if label else line
            if line.startswith("TABLE\n"):
                paragraphs[-1] += "\n" + line.partition("\n")[2]
            elif label and not label.group(1).startswith("("):
                paragraphs[-1] += "\n" + text
            elif label or not paragraphs:
                paragraphs.append(text)
            else:
                raise SystemExit(f"{articles[-1]['article']}: line without a label: {line!r}")
    return articles


def words(text: str) -> list[str]:
    return re.findall(r"\w+|[^\w\s]", text)


def compare(raw: bytes, articles: list[dict]) -> int:
    """The gazette's page against the bill, word for word; returns the number of words and signs compared."""
    rows = zzh_gazette.rows(raw)
    title = max(i for i, r in enumerate(rows) if r.text.startswith("POLICIJSKIH SLUŽBENIKA ŽUPANIJE"))
    printed = words(" ".join(f"{r.label} {r.text}" for r in rows[title + 2:]))
    bill, part = [], None
    for a in articles[:2]:
        if a["part"] != part:
            part = a["part"]
            bill += words(part)
        bill += words(f"Članak {a['article'][4:]}. {a['heading']} " + " ".join(a["paragraphs"]))
    if printed != bill[:len(printed)] or not rows[-1].text.endswith(GAZETTE_END):
        raise SystemExit("the gazette's p. 846 and the bill differ")
    return len(printed)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files already in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles and write nothing")
    args = parser.parse_args()
    articles = parse(pdf_text.pdf_lines(fetch(BILL, args.offline)))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != ARTICLES:
        raise SystemExit(f"{count_articles(articles)} articles; {problems}")
    compared = compare(fetch(GAZETTE, args.offline), articles)
    if args.dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']}] {a['heading']}"] + a["paragraphs"]))
        return 0
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    meta = {
        "title": TITLE, "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 14/26",
        "source_urls": [BILL["url"], SCAN_URL, GAZETTE["url"], PRESS_URL],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": ARTICLES,
        "notes": NOTES,
        "published": {"issue": "14/26", "date": "2026-06-10",
                      "source": "the masthead of the issue's pages ('STRANICA 832 - BROJ 14 SRIJEDA 10. LIPNJA 2026.')"},
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {ARTICLES} articles; {compared} words and signs of 14/26 p. 846 as in the bill")
    return 0


if __name__ == "__main__":
    sys.exit(main())
