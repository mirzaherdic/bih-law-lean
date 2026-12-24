#!/usr/bin/env python3
"""Ingests the rulebook on leasing the capacities of health care institutions, Službene novine FBiH 28/12 (MH-1505).

  python3 scripts/corpus/fbih_health_lease.py [--offline] [--dump]

Source: gazette pp. 22-23 posted by the Ministry of Health of Kanton Sarajevo, with the whole Bosnian text and the
Croatian one up to čl. 8 st. 2, where the file ends. Every run compares čl. 1-7 of the two (the same paragraphs, list
items and numbers) and čl. 8 as far as the Croatian text goes. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402
from fbih_forests import fetch  # noqa: E402
from fbih_pharmacy_rulebooks import dump, fix_once, logical, shape, split  # noqa: E402
from fetch_act import ROOT, check_sequence, count_articles  # noqa: E402

URL = ("https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/Pravilnik%2520o%2520uvjetima%2520i%2520postupku%2520"
       "davanja%2520u%2520zakup%2520slnfbih%252028-12.pdf")
PAGE = "https://mz.ks.gov.ba/node/7663"
SLUG = "pravilnik-o-blizim-uvjetima-i-postupku-davanja-u-zakup-kapaciteta-zdravstvenih-ustanova"
TITLE = ("Pravilnik o bližim uvjetima i postupku davanja u zakup kapaciteta zdravstvenih ustanova, kao i vrsti kapaciteta "
         "zdravstvenih ustanova koji se mogu dati u zakup")
FIRST = "I - OPĆE ODREDBE"
# Lines as pdf_text gives them, set back to the page's (old, new); each must occur exactly once.
FIXES = [
    ("zakupljenog prostora, Petak, 30. 3. 2012. SLUŽBENE NOVINE FEDERACIJE BiH Broj 28 - Strana 23\n", "zakupljenog prostora,\n"),
    ("zakupljene prostorije i medicinskotehničku", "zakupljene prostorije i medicinsko-tehničku"),
]
NOTES = [
    "Rulebook of the Federal Minister of Health under čl. 134 st. 4 with čl. 236 st. 1 alineja 21 of the Zakon o zdravstvenoj "
    "zaštiti (46/10), no. 01-37-1933/12 of 22. 3. 2012, Službene novine Federacije BiH 28/12 of 30. 3. 2012 (act 570, pp. 22-23), "
    "in force on the eighth day after publication (čl. 13), 7. 4. 2012. The Zakon o apotekarskoj djelatnosti (40/10) čl. 54 "
    "st. 2 applies the health care rules accordingly to the lease of a pharmacy.",
    "Text: gazette pages with a Unicode text layer posted by the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba, node 7663), "
    "as published (scripts/corpus/fbih_health_lease.py). The Bosnian text is taken. The file ends in čl. 8 st. 2 of the Croatian "
    "text; the script checks on every run that čl. 1 to 7 of the two have the same paragraphs, list items and numbers. "
    "Čl. 9 to 13 were read in the Bosnian text only; the third (Serbian) text is not in the file.",
    "Amendments: none found in the act lists of Službene novine FBiH 2010–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih "
    "--match ZAKUP --match KAPACITET; read 2026-12-24, MH-1505; issues whose page lists no act and whose PDF was not conclusive "
    "are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005). The lists give titles only, so a repeal inside "
    "another act would not show.",
    "Corrected: the hyphen of 'medicinsko-tehničku' (čl. 11), printed at a line end. Kept as printed: 'do najmanje 50.000 KM' "
    "(čl. 8 st. 1, also in the Croatian text), 'donosi odluku kojom utvrđuje višak prostora …, odnosno viška nezdravstvenog "
    "prostora' (čl. 4 st. 4).",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items ('–') follow after line breaks.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDF in raw/ instead of downloading it")
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "fbih" / SLUG
    raw_path = folder / "raw" / "28-12.pdf"
    if not args.offline:
        raw, _, _ = fetch(URL)
        raw_path.parent.mkdir(parents=True, exist_ok=True)
        raw_path.write_bytes(raw)
    text = fix_once("\n".join(pdf_text.pdf_lines(raw_path.read_bytes())), FIXES)
    text = text.replace("(u daljem tekstu:\nFederacija)", "(u daljem tekstu: Federacija)")
    blocks = text.split("\n" + FIRST + "\n")
    if len(blocks) != 3:
        raise SystemExit(f"{len(blocks) - 1} language versions, expected two")
    bosnian = blocks[1].split("\nBroj 01-37-1933/12")[0]
    articles = split(logical([FIRST] + bosnian.split("\n")))
    croatian = split(logical([FIRST] + blocks[2].strip().split("\n")))
    if [a["article"] for a in croatian] != [f"čl. {n}" for n in range(1, 9)]:
        raise SystemExit("the Croatian text does not end in čl. 8")
    different = [a["article"] for a, b in zip(articles[:7], croatian) if shape(a) != shape(b)]
    if different or shape(croatian[7])[1] != shape(articles[7])[1][:len(shape(croatian[7])[1])]:
        raise SystemExit(f"the Croatian text differs: {different or 'čl. 8'}")
    if check_sequence(articles) or len(articles) != 13:
        raise SystemExit("irregular article sequence")
    if args.dump:
        dump(articles)
        return 0
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "bylaw", "gazette": "Službene novine Federacije BiH 28/12",
        "source_urls": [URL, PAGE],
        "fetched_at": old["fetched_at"] if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "paragraphs_by_position": True, "notes": NOTES,
        "published": {"issue": "28/12", "date": "2012-03-30",
                      "source": "act list of Službene novine FBiH 28/12 on sluzbenilist.ba (gazette_toc.py, MH-1505)"},
    }
    for key in ("validity", "norms_partial"):
        if key in old:
            meta[key] = old[key]
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
