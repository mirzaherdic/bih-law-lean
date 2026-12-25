#!/usr/bin/env python3
"""Ingests the FBiH programme of basic and additional training of foster carers for 2026 (MH-1573).

  python3 scripts/corpus/fbih_foster_training_programme.py [--check]

The Federal Ministry's file is a scan with no text layer, transcribed by hand in transcribed/fbih-program-edukacija-hranitelja-2026.txt; this script
splits the transcription into the programme's points 1 to 29. --check downloads the file and compares its SHA-256 with the one transcribed.
For the programme of a later year: transcribe it to a file of its own and add a new act; the programme of 2026 stays.
Python 3 standard library only.
"""
import argparse
import hashlib
import json
import re
import ssl
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
TEXT = HERE / "transcribed" / "fbih-program-edukacija-hranitelja-2026.txt"
SLUG = "program-osnovnih-i-dodatnih-edukacija-hranitelja-u-federaciji-bosne-i-hercegovine-za-2026-godinu"
ACT = HERE.parent.parent / "corpus" / "fbih" / SLUG
TITLE = "Program osnovnih i dodatnih edukacija hranitelja u Federaciji Bosne i Hercegovine za 2026. godinu"
URL = "https://api.fmrsp.gov.ba/files/c5a6a56b-f073-4b32-879c-90398e71ac7b"
SHA256 = "daf300978fe7be5068ab202a7b2d112c1ed5b0b0ffc0191a87fbda379ddf1dfa"
INTERMEDIATE = "http://crt.sectigo.com/SectigoPublicServerAuthenticationCADVR36.crt"  # the server does not send it (MH-1547)
FETCHED = "2026-12-24T23:00:00Z"
NOTES = [
    "Issued by the Federal Minister of Labour and Social Policy under čl. 48 st. 2 of the foster care law 19/17 (yearly by 1 March, čl. 58 st. 4), broj 05-31/11-671/26 "
    "of 20. 2. 2026. Not published in the gazette: point 29 has it published on the Ministry's website, whose list gives the file the date 25. 2. 2026. Applied from "
    "that publication to 28. 2. 2027 (point 28.1). (MH-1573)",
    "Text: a scan of the signed programme on the Ministry's website, transcribed by hand (scripts/corpus/transcribed/fbih-program-edukacija-hranitelja-2026.txt); "
    "pages 13-24 of the file are a second scan of pages 1-12, compared line by line. Cover, number, date and signature are left out. SHA-256 " + SHA256 + ".",
    "Structure: no articles. Each of the numbered points 1 to 29 is an entry 'čl. N', its title the 'heading', its chapter the 'part'. Its sub-points, printed "
    "'4.1.', '4.2.', …, are its paragraphs in order, so 'čl. 4 st. 3 tač. a' is tačka 4.3 alineja a), as the programme cites it.",
    "Misprints kept: point 6 cites 'tačke 5.1.', but point 5 has no sub-points; point 13.1 announces three modules ('tri modula') and lists five, and point 20.4 also "
    "counts three (the programme for 2025 listed three); point 13.1 names st. 2 of čl. 50 of the law for the additional training, which st. 4 of that article "
    "provides for; point 23.4 'zbir aritmetičkih svih pojedinačnih ocjena'; 'biološkoj porodica' (7 g), 'intelegencija' (12.1 f), "
    "'Osnovne edukacije o hraniteljstva' (27.1); numbers with a space inside ('4. 3.', '13. 1.').",
    "Annexes (point 26) not ingested: the list of certified educators (names of persons) and the forms B-01 and B-03 to B-07, blanks to fill in; form B-02, the "
    "training plan, is not among the Ministry's files. On 2026-12-24 no programme for 2027 was posted.",
]
PART = re.compile(r"[IVX]+\. [A-ZČĆŠĐŽ ]+")
SUB = re.compile(r"(\d+)\. ?(\d+)\. ")
HEAD = re.compile(r"(\d+)\. (\D.*)")


def check() -> None:
    with urllib.request.urlopen(INTERMEDIATE, timeout=60) as r:
        pem = ssl.DER_cert_to_PEM_cert(r.read())
    context = ssl.create_default_context()
    context.load_verify_locations(cadata=pem)
    with urllib.request.urlopen(URL, timeout=120, context=context) as r:
        found = hashlib.sha256(r.read()).hexdigest()
    if found != SHA256:
        raise SystemExit(f"the Ministry's file has changed: SHA-256 {found}")
    print("the Ministry's file is the one transcribed")


def split(text: str) -> list[dict]:
    lines = [x.strip() for x in text.split("\n") if x.strip() and not x.startswith(("#", "==="))]
    if lines[1].lower() != TITLE.lower():
        raise SystemExit(f"title not as expected: {lines[1]}")
    entries, part = [{"article": "preambula", "paragraphs": [lines[0]]}], ""
    for line in lines[2:lines.index("Broj: 05-31/11-671/26")]:
        here = entries[-1]
        number = len(entries) - 1
        if PART.fullmatch(line):
            part = line
        elif m := SUB.match(line):
            if (int(m[1]), int(m[2])) != (number, len(here["paragraphs"]) + 1):
                raise SystemExit(f"sub-point out of order: {line[:60]}")
            here["paragraphs"].append(line)
        elif re.match(r"[a-z]\) ", line):
            here["paragraphs"][-1] += "\n" + line
        elif m := HEAD.fullmatch(line):
            if int(m[1]) != number + 1:
                raise SystemExit(f"point out of order: {line[:60]}")
            entries.append({"article": f"čl. {m[1]}", "part": part, "heading": m[2], "paragraphs": []})
        else:
            if here["paragraphs"]:
                raise SystemExit(f"unexpected line: {line[:60]}")
            here["paragraphs"].append(line)
    if len(entries) != 30:
        raise SystemExit(f"{len(entries) - 1} points instead of 29")
    return entries


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--check", action="store_true", help="download the Ministry's file and compare its SHA-256")
    if parser.parse_args().check:
        check()
    entries = split(TEXT.read_text(encoding="utf8"))
    ACT.mkdir(exist_ok=True)
    (ACT / "articles.jsonl").write_text("".join(json.dumps(e, ensure_ascii=False) + "\n" for e in entries), encoding="utf8")
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "bylaw",
        "gazette": "not in the gazette: website of the Federal Ministry of Labour and Social Policy, broj 05-31/11-671/26 of 20. 2. 2026",
        "source_urls": [URL, "https://fmrsp.gov.ba/zakon-o-hraniteljstvu-u-federaciji-bih--podzakonski-akti"], "fetched_at": FETCHED,
        "consolidated": False, "articles": len(entries) - 1, "paragraphs_by_position": True, "notes": NOTES,
    }
    (ACT / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{SLUG}: {len(entries) - 1} points")
    return 0


if __name__ == "__main__":
    sys.exit(main())
