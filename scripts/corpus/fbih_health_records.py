#!/usr/bin/env python3
"""Ingests the FBiH Zakon o evidencijama u oblasti zdravstva, Službene novine FBiH 37/12 (MH-2168).

  python3 scripts/corpus/fbih_health_records.py [--offline] [--dump]

Source: gazette pages posted by the Federal Ministry of Health, with the Bosnian, Croatian and Serbian texts one after
another. The Bosnian text is taken. Every run compares it with the other two: the same articles, paragraphs, list items
and numbers, but for the differences in KNOWN, each read in the text. Python 3 standard library and the vendored pypdf.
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
from fbih_health_records_notes import KNOWN, NOTES  # noqa: E402
from fbih_pharmacy_rulebooks import dump, fix_once  # noqa: E402
from fetch_act import ARTICLE, ROOT, check_sequence, count_articles  # noqa: E402

URL = "https://fmoh.gov.ba/uploads/files/Zakon_o_evidencijama_oblasti_zdravstva_37_12.pdf"
SLUG = "zakon-o-evidencijama-u-oblasti-zdravstva"
# Lines as pdf_text gives them, set back to the page's (old, new); each must occur exactly once in the Bosnian text.
FIXES: list[tuple[str, str]] = [
    ("specijalističkokonsultativnu", "specijalističko-konsultativnu"),
    ("i na socijalnozdravstvene ustanove, kao i ustanove za izdržavanje kazne zatvora, koje su u okviru svoje registrirane djelatnosti dužne "
     "organizirati pružanje zdravstvene zaštite za lica smještena u ovim ustanovama.\nEvidenciju iz stava 1. ovog člana dužne su voditi zdravstvene "
     "ustanove i nosioci privatne prakse, socijalnozdravstvene",
     "i na socijalno-zdravstvene ustanove, kao i ustanove za izdržavanje kazne zatvora, koje su u okviru svoje registrirane djelatnosti dužne "
     "organizirati pružanje zdravstvene zaštite za lica smještena u ovim ustanovama.\nEvidenciju iz stava 1. ovog člana dužne su voditi zdravstvene "
     "ustanove i nosioci privatne prakse, socijalno-zdravstvene"),
    ("i na socijalnozdravstvene ustanove", "i na socijalno-zdravstvene ustanove"),
    ("prakse, a socijalnozdravstvene", "prakse, a socijalno-zdravstvene"),
    ("zdravstvenoinspekcijskog nadzora sa", "zdravstveno-inspekcijskog nadzora sa"),
]
VERSIONS = {"bs": ("I. OSNOVNE ODREDBE", "\nPredsjedavajuća Doma"), "hr": ("I. TEMELJNE ODREDBE", "\nPredsjedateljica Doma"),
            "sr": ("I. ОСНОВНЕ ОДРЕДБЕ", "\nПредсједавајућа Дома")}
HEADING = re.compile(r"(?:Član|Članak|Члан) (\d+)\.")
PART = re.compile(r"[IVX]+\. \S.*")
ITEM = re.compile(r"\"?[-–] ?\S|\d{1,2}[.)] ?[^\W\d]|\w\) ?\S")


def logical(lines: list[str]) -> list[str]:
    """Joins a line that goes on in the next line, column or page of the gazette."""
    out: list[str] = []
    for line in lines:
        before = out[-1] if out else ""
        if before and not HEADING.fullmatch(line) and not HEADING.fullmatch(before) and (
                before.isupper() and line.isupper() and not PART.fullmatch(line)
                or not before.isupper() and not PART.fullmatch(line) and (
                    re.search(r"(?: br\.| бр\.|(?:tekstu|тексту):|\d\.,|\b(?:stavka|stava|става|do|до))$", before)
                    or not ITEM.match(line) and before[-1] not in ".;:,)\"")):
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = ""
    for line in lines:
        if PART.fullmatch(line) and line.isupper():
            part = line
        elif m := HEADING.fullmatch(line):
            articles.append({"article": f"čl. {m[1]}", "part": part, "paragraphs": []})
        elif ITEM.match(line) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def shape(article: dict) -> tuple[list[int], list[str]]:
    text = re.sub(r"(?<=\d)\.(?=\d{3},)", "", "\n".join(article["paragraphs"]))   # '1.000,00' and '1000,00'
    return [p.count("\n") for p in article["paragraphs"]], re.findall(r"\d+", text)


def read(text: str) -> dict[str, list[dict]]:
    out = {}
    for key, (first, last) in VERSIONS.items():
        if text.count(f"\n{first}\n") != 1:
            raise SystemExit(f"{key}: the first part title is not there once")
        start = text.index(f"\n{first}\n") + 1
        block = text[start:text.index(last, start)]
        out[key] = split(logical((fix_once(block, FIXES) if key == "bs" else block).split("\n")))
    return out


def check(read_: dict[str, list[dict]]) -> None:
    problems, seen = [], set()
    for key in ("hr", "sr"):
        if [a["article"] for a in read_[key]] != [a["article"] for a in read_["bs"]]:
            problems.append(f"{key}: other articles")
        for a, b in zip(read_["bs"], read_[key]):
            if shape(a) != shape(b):
                seen.add((key, a["article"]))
                if (key, a["article"]) not in KNOWN:
                    problems.append(f"{key} {a['article']}: {shape(a)} / {shape(b)}")
    problems += [f"{k}: in KNOWN, but no difference" for k in KNOWN if k not in seen]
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
    if check_sequence(articles) or len(articles) != 77:
        raise SystemExit("irregular article sequence")
    if args.dump:
        return 0
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": "Zakon o evidencijama u oblasti zdravstva", "jurisdiction": "fbih", "rank": "law",
        "gazette": "Službene novine Federacije BiH 37/12", "source_urls": [URL],
        "fetched_at": old["fetched_at"] if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "paragraphs_by_position": True, "notes": NOTES,
        "published": {"issue": "37/12", "date": "2012-05-03",
                      "source": "act list of Službene novine FBiH 37/12 on sluzbenilist.ba (gazette_toc.py, MH-2168)"},
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
