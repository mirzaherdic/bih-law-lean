#!/usr/bin/env python3
"""Ingests the FBiH Zakon o zaštiti stanovništva od zaraznih bolesti (MH-283).

  python3 scripts/corpus/fbih_infectious.py [--offline]

Source: the Federal Ministry of Health (Federalno ministarstvo zdravstva, fmoh.gov.ba, 'Zakoni i strategije' →
'Zakon o zaštiti stanovništva od zaraznih bolesti'), which administers the law, posts it as a PDF with a text layer
headed '(„Službene novine Federacije BiH, br. 29/05)': the President's decree and the law as published, not the
gazette page itself. The act lists of Službene novine FBiH 2001–2026 (gazette_toc.py, --match "ZARAZNIH") show the
law in 29/05 and no act amending it, so the 29/05 text is the text in force.

fetch_act.py's splitter is used in-process, one paragraph per line (paragraphs are not numbered in this act; it
cites them as 'stav 1. ovog člana'), after these corrections, all written to meta.json notes:
  - the PDF's fonts map č, Č, ž, Ž and đ to wrong code points ('ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ'; 'Ċ' also for 'Đ', and
    in this text only in lower-case positions), the bullet to the Symbol font's private-use U+F0B7 and, once
    ('SUN\\ERASTA', čl. 8), 'Đ' to a backslash as in the old YU fonts;
  - the section title before čl. 23 is printed on the line of 'Član 23.' and is split off;
  - čl. 62: the line break inside 'iz člana 8. ovog Zakona' is joined, so '8.' is not read as a list item;
  - the signatures after čl. 74 are dropped;
then on the split articles:
  - lists whose items the splitter reads as paragraphs are joined into the paragraph that introduces them: the
    table of diseases in čl. 8 (one line per printed table line, as the PDF lays it out), 'A. opće mjere,' …
    in čl. 9, the item '1 epidemiološko …' (printed without a dot) in čl. 13 and the repealed acts in čl. 72;
  - the titles '9. Karantin, kućna izolacija i zdravstveni nadzor' and 'a - Karantin', 'b - Kućna izolacija',
    'c - Zdravstveni nadzor', read as last paragraphs of čl. 45, 46 and 47, become the sections of čl. 46–48.

--offline re-splits the original already downloaded to raw/.
"""
import argparse
import datetime as dt
import json
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402

ROOT = HERE.parent.parent
SLUG = "zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti"
FOLDER = ROOT / "corpus" / "fbih" / SLUG
TITLE = "Zakon o zaštiti stanovništva od zaraznih bolesti"
GAZETTE = "Službene novine Federacije BiH 29/05"
URL = "https://fmoh.gov.ba/uploads/files/Zakon_o_zastiti_stanovnistva_od_zaraznih_bolesti__29-05.pdf"
PAGE = "https://fmoh.gov.ba/zakoni/9/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti"
RAW = "Zakon_o_zastiti_stanovnistva_od_zaraznih_bolesti__29-05.pdf"

TRANSLATE = ("ţŢĉĈĊ\\", "žŽčČđ•Đ")
REPLACE = [
    ("6. Dezinfekcija, dezinsekcija i deratizacija Član 23.", "6. Dezinfekcija, dezinsekcija i deratizacija\nČlan 23."),
    ("Predsjedavajući Doma naroda Parlamenta Federacije BiH", ""),
    ("Slavko Matić, s.r.", ""),
    ("Predsjedavajući Predstavničkog doma Parlamenta Federacije BiH", ""),
    ("Muhamed Ibrahimović, s.r.", ""),
]
JOIN = ["Zdravstvena ustanova u kojoj je izoliran"]
# article: (first paragraph joined into, first paragraph after the list, its opening words); paragraphs 1-based
LISTS = {
    "čl. 8": (1, 160, "Ako se pojavi opasnost od drugih zaraznih bolesti"),
    "čl. 9": (1, 5, "Opće i posebne mjere iz stava 1."),
    "čl. 13": (1, 3, "Ispitivanja krvi iz tač. 7."),
    "čl. 72": (1, 5, None),
}
SECTION = "9. Karantin, kućna izolacija i zdravstveni nadzor"
SUBTITLES = {"čl. 45": (["9. Karantin, kućna izolacija i zdravstveni nadzor", "a - Karantin"], "čl. 46"),
             "čl. 46": (["b - Kućna izolacija"], "čl. 47"),
             "čl. 47": (["c - Zdravstveni nadzor"], "čl. 48")}

NOTES = [
    "Text: the Federal Ministry of Health (Federalno ministarstvo zdravstva, fmoh.gov.ba), which administers the law, "
    "posts it on its page 'Zakon o zaštiti stanovništva od zaraznih bolesti' as a PDF with a text layer headed "
    "'(„Službene novine Federacije BiH, br. 29/05)', with the President's decree of 11 May 2005 (Broj 01-02-171/05). "
    "Not the gazette page: the act texts and issue PDFs of Službene novine FBiH need a subscription and were not "
    "read. No other official text was found (fbihvlada.gov.ba's law register starts in 2019). (MH-283)",
    "Amendments: the act lists of Službene novine FBiH 2001–2026 (to 97/26; gazette_toc.py --match \"ZARAZNIH\"; issues "
    "2012/072, 2018/090, 2019/059, 2019/061, 2022/004–005 unchecked) list this law in 29/05 (18. 5. 2005) and no act "
    "amending it; the Ministry's page lists none either. Read as in force as published in 29/05.",
    "Joined by scripts/corpus/fbih_infectious.py after splitting (the splitter reads list items that begin with a "
    "capital letter or carry no dot as paragraphs): čl. 8, the table of diseases (R.B, ŠIFRA, BOLEST and the Latin "
    "name, items 1–84), one entry per line as the PDF's text layer lays the table out, with the sentence introducing "
    "it in paragraph 1; čl. 9, items 'A. opće mjere,', 'B. posebne mjere,', 'C. ostale mjere.' in paragraph 1; "
    "čl. 13, item '1 epidemiološko izviđanje i osmatranje terena;' (printed without a dot after the number) in "
    "paragraph 1; čl. 72, the three repealed acts in paragraph 1.",
    "Section titles printed after čl. 45, 46 and 47 ('9. Karantin, kućna izolacija i zdravstveni nadzor', "
    "'a - Karantin', 'b - Kućna izolacija', 'c - Zdravstveni nadzor') were read by the splitter as paragraphs of "
    "those articles; they are the sections of čl. 46, 47 and 48.",
    "Kept as published: 'STANOVNIŠVA' in the title of chapter IV, 'unutrašnih' (čl. 62), 'prizvodnju' and "
    "'dizanterija' (čl. 36), 'betahemalitički' (čl. 34, 36), 'Ovim Zakonom' and other capitalised 'Zakon'.",
]


def get(url: str, path: Path, offline: bool) -> bytes:
    if offline:
        return path.read_bytes()
    req = urllib.request.Request(url, headers={"User-Agent": fetch_act.USER_AGENT})
    with urllib.request.urlopen(req, timeout=60) as r:
        data = r.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return data


def fix(articles: list[dict]) -> list[dict]:
    by_id = {a["article"]: a for a in articles}
    for article, (first, after, words) in LISTS.items():
        paragraphs = by_id[article]["paragraphs"]
        if words is None:
            if len(paragraphs) != after - 1:
                raise SystemExit(f"{article}: expected {after - 1} paragraphs, got {len(paragraphs)}")
        elif len(paragraphs) < after or not paragraphs[after - 1].startswith(words):
            raise SystemExit(f"{article}: paragraph {after} does not start with {words!r}")
        paragraphs[first - 1:after - 1] = ["\n".join(paragraphs[first - 1:after - 1])]
    for article, (titles, target) in SUBTITLES.items():
        paragraphs = by_id[article]["paragraphs"]
        if paragraphs[-len(titles):] != titles:
            raise SystemExit(f"{article}: does not end with {titles!r}")
        del paragraphs[-len(titles):]
        by_id[target]["section"] = f"{SECTION} / {titles[-1]}"
    return articles


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--offline", action="store_true")
    args = ap.parse_args()
    raw = get(URL, FOLDER / "raw" / RAW, args.offline)
    lines, fix_notes = fetch_act.prepare(fetch_act.lines_of(raw, RAW, "application/pdf"), TRANSLATE, REPLACE,
                                         join=JOIN)
    articles = fix(fetch_act.split_articles(lines, line_paragraphs=True))
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit("irregular article sequence: " + "; ".join(problems))
    meta_path = FOLDER / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
    meta = {
        "title": TITLE,
        "jurisdiction": "fbih",
        "rank": "law",
        "gazette": GAZETTE,
        "source_urls": [URL, PAGE],
        "fetched_at": old.get("fetched_at") if args.offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": fetch_act.count_articles(articles),
        "published": {"issue": "29/05", "date": "2005-05-18",
                      "source": "act list of Službene novine FBiH 29/05 on sluzbenilist.ba (gazette_toc.py)"},
        "notes": NOTES + fix_notes,
    }
    for key in ("norms_partial",):
        if old.get(key):
            meta[key] = old[key]
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")


if __name__ == "__main__":
    main()
