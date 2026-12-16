#!/usr/bin/env python3
"""Ingests the FBiH Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba (MH-280).

  python3 scripts/corpus/fbih_employment.py [--offline] [--compare]

Source: the consolidation of 41/01, 22/05 and 9/08 posted by the Federal Administration for Inspection Affairs
(fuzip.gov.ba, PDF with a text layer, headed 'Sl. novine FBiH br. 9/2008'), the same body whose consolidation of the
Uredba o postupku prijema u radni odnos u javnom sektoru is in corpus/ (labour_bylaws.py). No official consolidated
text was found; the amending laws 22/05 and 9/08 are not free (Službene novine FBiH needs a subscription) and were not
read. The base text 41/01 is posted by the Federal Employment Institute (fzzz.ba) as a gazette page; --compare prints
the articles whose text differs between the two, i.e. what the consolidation says 22/05 and 9/08 changed.

The Government of FBiH cites the law as 55/00, 41/01, 22/05 i 9/08 (Prijedlog zakona o posredovanju u zapošljavanju i
socijalnoj sigurnosti nezaposlenih osoba, 71st session, 16. 7. 2026, a new law not yet adopted: no such act in the act
lists of Službene novine FBiH to 95/26; the lists 2001-2026 show only 41/01, 22/05 and 9/08 under this title).

fetch_act.py's splitter is used in-process (paragraphs numbered '1.'), after these corrections, written to meta.json
notes:
  - the text stops before 'Samostalni članovi Zakona o izmjenama i dopunama …' (22/05 čl. 17–20, the amending law's
    own transitional and final articles, printed after čl. 64); they are not part of the act's text;
  - čl. 61 st. 2: the line break inside 'iz čl. 59. i 60.' is joined, so '59.' is not read as a paragraph number.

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
SLUG = "zakon-o-posredovanju-u-zaposljavanju-i-socijalnoj-sigurnosti-nezaposlenih-osoba"
FOLDER = ROOT / "corpus" / "fbih" / SLUG
TITLE = "Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba"
GAZETTE = "Službene novine Federacije BiH 41/01, 22/05, 9/08"
URL = ("https://fuzip.gov.ba/wp-content/uploads/2022/10/Zakon_o_posredovanju_u_zaposljavanju_i_socijalnoj_sigurnosti_"
       "nezaposlenih_osoba_sl_novine_fbih_br_9_08.pdf")
RAW = "Zakon_o_posredovanju_9_08.pdf"
BASE_URL = ("https://fzzz.ba/ckFinderFiles/files/Regulativa/"
            "zakon-o-posredovanju-u-zapoljavanju-i-socijalnoj-sigurnosti-nezaposlenih-osoba.pdf")
BASE_RAW = "zakon-o-posredovanju-41-01.pdf"
STOP = "Samostalni članovi Zakona o izmjenama i dopunama"
JOIN = "2. Komisija, odnosno arbitar"

NOTES = [
    "Not an official consolidated text: the consolidation of 41/01, 22/05 and 9/08 posted by the Federal "
    "Administration for Inspection Affairs (Federalna uprava za inspekcijske poslove, fuzip.gov.ba; PDF with a text "
    "layer headed 'Sl. novine FBiH br. 9/2008'). The amending laws 22/05 and 9/08 were not read (Službene novine FBiH "
    "needs a subscription; not found on fbihvlada.gov.ba, parlamentfbih.gov.ba or fzzz.ba, 2026-12-14). The base text "
    "41/01 (gazette page posted by the Federal Employment Institute, fzzz.ba) was compared article by article: the "
    "articles whose wording differs (čl. 3, 5, 8, 13 '(brisano)', 29, 30, 31, 33, 34, 35, 38, 44, 47, 52) and the "
    "inserted ones (čl. 3a, 3b, 4a-4d, 30a) are taken from the consolidation as it prints them, unchecked; čl. 23 "
    "differs only in 'ekonomsko-strukturalnih' (41/01: 'ekonomskostrukturalnih'), čl. 20, 51, 62, 64 only in the "
    "quotation marks and čl. 53, 60 only in a line-end hyphen of the 41/01 page "
    "(scripts/corpus/fbih_employment.py --compare). Articles not listed read as in 41/01. (MH-280)",
    "The Government of FBiH cites the law as 'br. 55/00, 41/01, 22/05 i 9/08' (Prijedlog zakona o posredovanju u "
    "zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba, 71st session, 16. 7. 2026, which would replace it); "
    "the 41/01 text is a complete law ending in its own entry into force, and 55/00 was not read (the free act "
    "lists of Službene novine FBiH start in 2001). The act lists 2001-2026 (to 95/26, gazette_toc.py; issues "
    "2012/072, 2018/090, 2019/059, 2019/061, 2022/004-005 unchecked) show under this title only 41/01, 22/05 "
    "('Zakon o izmjenama i dopunama') and 9/08 ('Zakon o izmjeni', one change).",
    "Left out: the amending law 22/05's own articles printed after čl. 64 under 'Samostalni članovi Zakona o izmjenama "
    "i dopunama Zakona o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba (\"Sl. novine FBiH\", "
    "br. 22/2005)': čl. 17 (the Federal Institute forms the advisory commission of čl. 4a within 60 days), čl. 18 "
    "(unpaid contributions may be settled by contract), čl. 19 (pending claims decided under the amended law) and "
    "čl. 20 (entry into force on the eighth day after publication).",
    "čl. 61 st. 2: the line break inside 'iz čl. 59. i 60. ovog zakona' was joined (the splitter would read '59.' as "
    "a paragraph number). Kept as published: '1.Nezaposlenom' (čl. 3 st. 1, no space after the number).",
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


def lines(raw: bytes) -> list[str]:
    out = fetch_act.lines_of(raw, "act.pdf", "application/pdf")
    if STOP in "\n".join(out):
        out = out[:next(i for i, line in enumerate(out) if line.startswith(STOP))]
    joined = []
    for line in out:
        if joined and joined[-1].startswith(JOIN) and not joined[-1].endswith("zakona."):
            joined[-1] = joined[-1] + " " + line
        else:
            joined.append(line)
    if sum(line.startswith(JOIN) for line in joined) != 1:
        raise SystemExit(f"expected one line starting with {JOIN!r}")
    return joined


def compare(new: list[dict], base: list[dict]) -> None:
    def norm(a: dict) -> str:
        return " ".join(" ".join(a["paragraphs"]).split()).replace(" ", "").lower()
    old = {a["article"]: a for a in base}
    for a in new:
        if a["article"] not in old:
            print(f"{a['article']}: inserted")
        elif norm(a) != norm(old[a["article"]]):
            print(f"{a['article']}: differs")


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--offline", action="store_true")
    ap.add_argument("--compare", action="store_true", help="list the articles that differ from the 41/01 text")
    args = ap.parse_args()
    raw = get(URL, FOLDER / "raw" / RAW, args.offline)
    articles = fetch_act.split_articles(lines(raw), numbered_paragraphs=True)
    if args.compare:
        base_raw = get(BASE_URL, FOLDER / "raw" / BASE_RAW, args.offline)
        base_lines = [line for line in fetch_act.lines_of(base_raw, "base.pdf", "application/pdf")]
        start = next(i for i, line in enumerate(base_lines) if line.startswith("I - OSNOVNE ODREDBE"))
        compare(articles, fetch_act.split_articles(base_lines[start:], numbered_paragraphs=True))
        return
    meta_path = FOLDER / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
    meta = {
        "title": TITLE,
        "jurisdiction": "fbih",
        "rank": "law",
        "gazette": GAZETTE,
        "source_urls": [URL, BASE_URL],
        "fetched_at": old.get("fetched_at") if args.offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": fetch_act.count_articles(articles),
        "notes": NOTES,
    }
    for key in ("norms_partial", "published", "validity"):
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
