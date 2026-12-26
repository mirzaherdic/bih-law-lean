#!/usr/bin/env python3
"""Ingests the FBiH Zakon o stomatološkoj djelatnosti, Službene novine FBiH 37/12 (MH-2281).

  python3 scripts/corpus/fbih_dentistry.py [--offline] [--dump]

Source: gazette pages posted by the Federal Ministry of Health, with the Serbian (Cyrillic), Bosnian and Croatian texts of the
law among them. The Bosnian text is taken. Every run compares it with the other two: the same articles, paragraphs, list
items and numbers. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402
from fbih_forests import fetch  # noqa: E402
from fbih_health_records import logical, shape, split  # noqa: E402
from fbih_pharmacy_rulebooks import dump, fix_once  # noqa: E402
from fetch_act import ARTICLE, ROOT, check_sequence, count_articles  # noqa: E402

URL = "https://fmoh.gov.ba/uploads/files/Zakon_o_stomatoloskoj_djelatnosti_37_12.pdf"
SLUG = "zakon-o-stomatoloskoj-djelatnosti"
# Lines as pdf_text gives them, set back to the page's (old, new); each must occur exactly once in the Bosnian text.
FIXES: list[tuple[str, str]] = [
    ("dentalnoforenzičkih ispitivanja;", "dentalno-forenzičkih ispitivanja;"),
    ("dentalnoforenzičkih ispitivanja.", "dentalno-forenzičkih ispitivanja."),
    ("stomatološkomedicinskih sredstava", "stomatološko-medicinskih sredstava"),
    ("doktori stomatologijespecijalisti na način", "doktori stomatologije-specijalisti na način"),
]
VERSIONS = {"bs": ("I. OSNOVNE ODREDBE", "\nPredsjedavajuća Doma"), "hr": ("I. TEMELJNE ODREDBE", "\nPredsjedateljica Doma"),
            "sr": ("I - ОСНОВНЕ ОДРЕДБЕ", "\nПредсједавајућа Дома")}
NOTES = [
    "Law of the Parliament of the Federation of BiH (House of Representatives 28. 12. 2011, House of Peoples 7. 3. 2012; promulgated by decree "
    "01-02-420/12 of 13. 4. 2012), Službene novine Federacije BiH 37/12 of 3. 5. 2012, in force on the eighth day after publication (čl. 69), "
    "11. 5. 2012.",
    "Text: gazette pages with a Unicode text layer posted by the Federal Ministry of Health, as published (scripts/corpus/fbih_dentistry.py). "
    "The Bosnian text is taken; the script checks on every run that the Croatian and the Serbian text of the same pages have the same articles, "
    "paragraphs, list items and numbers. The decree of promulgation and the signatures are left out.",
    "Amendments: none found in the act lists of Službene novine FBiH 2012–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
    "STOMATOLO --match DENTALN; read 2026-12-26, MH-2281; issues whose page lists no act and whose PDF was not conclusive are not covered: "
    "2012/072, 2018/090, 2019/059, 061, 2022/004, 005). The lists give titles only, so a change inside another act would not show.",
    "Corrected: the hyphens of 'dentalno-forenzičkih' (čl. 9, 15), 'stomatološko-medicinskih' (čl. 16) and 'stomatologije-specijalisti' (čl. 29), "
    "printed at line ends. Kept as printed: the colon after 'zakona' in čl. 10 st. 1 tač. 1, 'stomatologije- specijalisti' (čl. 16), 'unapređuju "
    "oblasti' (čl. 50), 'da se … dokvalifikuju' (čl. 67).",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); list items ('1)', '-', cited as 'alineja') follow after line "
    "breaks. The titles printed between articles are in `section`.",
]


def sections(articles: list[dict]) -> list[dict]:
    """Moves a title printed between two articles from the end of the first to the `section` of those after it."""
    section = ""
    part = articles[0]["part"]
    out = []
    for a in articles:
        if a["part"] != part:
            part, section = a["part"], ""
        last = a["paragraphs"][-1]
        title = last if len(a["paragraphs"]) > 1 and "\n" not in last and last[-1] not in ".;:" else ""
        out.append({"article": a["article"], "part": a["part"], **({"section": section} if section else {}),
                    "paragraphs": a["paragraphs"][:-1] if title else a["paragraphs"]})
        section = title or section
    return out


def read(text: str) -> dict[str, list[dict]]:
    out = {}
    for key, (first, last) in VERSIONS.items():
        if text.count(f"\n{first}\n") != 1:
            raise SystemExit(f"{key}: the first part title is not there once")
        start = text.index(f"\n{first}\n") + 1
        block = text[start:text.index(last, start)]
        block = fix_once(block, FIXES) if key == "bs" else re.sub(r"(?m)^([IVX]+) ?[-–] ?(?=\S)", r"\1. ", block)
        out[key] = sections(split(logical(block.split("\n"))))
    return out


def check(read_: dict[str, list[dict]]) -> None:
    problems = []
    for key in ("hr", "sr"):
        if [a["article"] for a in read_[key]] != [a["article"] for a in read_["bs"]]:
            problems.append(f"{key}: other articles")
        for a, b in zip(read_["bs"], read_[key]):
            if shape(a) != shape(b) or ("section" in a) != ("section" in b):
                problems.append(f"{key} {a['article']}: {shape(a)} / {shape(b)} {a.get('section')} / {b.get('section')}")
    if problems:
        raise SystemExit("\n".join(problems))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDF in raw/ instead of downloading it")
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "fbih" / SLUG
    raw_path = folder / "raw" / "37-12.pdf"
    if not args.offline:
        raw, _, _ = fetch(URL)
        raw_path.parent.mkdir(parents=True, exist_ok=True)
        raw_path.write_bytes(raw)
    versions = read("\n".join(pdf_text.pdf_lines(raw_path.read_bytes(), ARTICLE)))
    articles = versions["bs"]
    if args.dump:
        dump(articles)
    check(versions)
    if check_sequence(articles) or len(articles) != 69:
        raise SystemExit("irregular article sequence")
    if args.dump:
        return 0
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": "Zakon o stomatološkoj djelatnosti", "jurisdiction": "fbih", "rank": "law",
        "gazette": "Službene novine Federacije BiH 37/12", "source_urls": [URL],
        "fetched_at": old["fetched_at"] if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "paragraphs_by_position": True, "notes": NOTES,
        "published": {"issue": "37/12", "date": "2012-05-03",
                      "source": "act list of Službene novine FBiH 37/12 on sluzbenilist.ba (gazette_toc.py, MH-2281)"},
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
