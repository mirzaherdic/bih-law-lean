#!/usr/bin/env python3
"""Ingests the Uredba sa zakonskom snagom o ustanovama (Službeni list RBiH 6/92, 8/93), cited as the 'Zakon o ustanovama' (MH-1185).

  python3 scripts/corpus/fbih_institutions.py [--offline] [--compare]

The text is the consolidation posted by the Federal Administration for Inspection Affairs, a scan read by machine: FIXES
are its misread letters, each corrected only where the second copy (the Kanton Sarajevo Ministry of Justice's retyped
6/92 with 8/93 after it) prints the corrected words. --compare prints every other difference in words between the two.
Python 3 standard library, plus the vendored pypdf.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import labour_bylaws  # noqa: E402
from fbih_institutions_notes import CONSOLIDATION, NOTES  # noqa: E402

FOLDER = Path(__file__).resolve().parents[2] / "corpus" / "fbih" / "uredba-sa-zakonskom-snagom-o-ustanovama"
TITLE = "Uredba sa zakonskom snagom o ustanovama"
URL = ("https://fuzip.gov.ba/wp-content/uploads/2022/10/"
       "Uredba_sa_zakonskom_snagom_o_ustanovama_sl_list_rbih_broj_6_92_8_93-2.pdf")
COPY = "https://mp.ks.gov.ba/sites/mp.ks.gov.ba/files/2024-09/uredba_sa_zakonskom_snagom_o_ustanovama_1.pdf"
FIXES = [   # (as the scan was read, corrected, times)
    ("Repubiike", "Republike", 2), ("predstavIjati", "predstavljati", 1), ("nastaia", "nastala", 1),
    ("obavllanje", "obavljanje", 1), ("posiova", "poslova", 1), ("daijem", "daljem", 1), ("odlućuje", "odlučuje", 1),
    ("pojeninim", "pojedinim", 1), ("Direklor", "Direktor", 1), ("i rpje vremena", "i prije vremena", 1),
    ("nadzornog odora", "nadzornog odbora", 1), ("javrii", "javni", 1), ("propisam organ", "propisani organ", 1),
    ("svojstvo pranog lica", "svojstvo pravnog lica", 1), ("ovlaštetnog", "ovlaštenog", 1), ("određemm", "određenim", 1),
    ("ovog ćlana", "ovog člana", 1), ("privremeni organ upravljanju", "privremeni organ upravljanja", 1),
    ("smatruće", "smatraće", 1), ("opšine", "opštine", 1), ("člana 58. slav 2.", "člana 58. stav 2.", 1),
    ("od dana sturapja pa snagu", "od dana stupanja na snagu", 1),
    ("U toku postupka odlučivanju", "U toku postupka odlučivanja", 1),
]
CAPITALS = [("OSNIVANjE", "OSNIVANJE"), ("UDRUŽIVANjE", "UDRUŽIVANJE"), ("UPRAVLjANjA", "UPRAVLJANJA"), ("RUKOVOĐENjA", "RUKOVOĐENJA")]


def pdf_lines(url: str, name: str, offline: bool) -> list[str]:
    path = FOLDER / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(url))
    return labour_bylaws.text_lines({}, path.read_bytes())


def text(offline: bool) -> list[str]:
    lines = pdf_lines(URL, "source.pdf", offline)
    whole = "\n".join(lines[lines.index("I - OSNOVNE ODREDBE"):])
    for old, new, times in FIXES + [(a, b, 1) for a, b in CAPITALS]:
        if whole.count(old) != times:
            raise SystemExit(f"{old!r} is in the text {whole.count(old)} times, not {times}")
        whole = whole.replace(old, new)
    whole = whole.replace("U PRAVNOM\nPROMETU USTANOVE", "U PRAVNOM PROMETU USTANOVE")
    return re.sub(r"(?m)^(Član \d+a?)$", r"\1.", whole).split("\n")


def compare() -> None:
    copy = "\n".join(pdf_lines(COPY, "copy.pdf", True))
    def words(t: str) -> list[str]:
        return re.findall(r"\w+", t)
    for old, new, _ in FIXES:
        near = new.split()[-1] if new not in copy else new
        print(f"fix {old!r} -> {new!r}: " + ("in the copy" if new in copy else f"copy has {near!r}: {near in copy}"))
    a, b = words("\n".join(text(True))), words(copy[copy.index("I – OSNOVNE ODREDBE"):])
    for op, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if op != "equal":
            print(f"{op}: text {' '.join(a[max(0, i - 4):j + 1])!r} | copy {' '.join(b[max(0, k - 4):m + 1])!r}")


def build(offline: bool) -> None:
    articles = fetch_act.split_articles(text(offline), line_paragraphs=True, list_item=re.compile(r"\d\. |- "))
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit(f"irregular article sequence: {problems}")
    path = FOLDER / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    fetched = old.get("fetched_at") if offline else None
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "law",
        "gazette": "Službeni list Republike Bosne i Hercegovine 6/92, 8/93, 13/94",
        "source_urls": [URL, COPY],
        "fetched_at": fetched or dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True, "consolidation": CONSOLIDATION,
        "articles": fetch_act.count_articles(articles), "notes": NOTES, "paragraphs_by_position": True,
    }
    FOLDER.mkdir(parents=True, exist_ok=True)
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        f.writelines(json.dumps(a, ensure_ascii=False) + "\n" for a in articles)
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.name}: {meta['articles']} articles")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="print the differences from the second copy (in raw/)")
    args = parser.parse_args()
    if args.compare:
        compare()
        return
    if not args.offline:
        pdf_lines(COPY, "copy.pdf", False)
    build(args.offline)


if __name__ == "__main__":
    main()
