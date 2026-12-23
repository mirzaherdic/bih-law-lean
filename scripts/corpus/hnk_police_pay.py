#!/usr/bin/env python3
"""Ingests the decree of the Government of Hercegovačko-neretvanski kanton on police pay (MH-1179).

  python3 scripts/corpus/hnk_police_pay.py [--offline]

Narodne novine HNŽ 13/08, with 1/09, 6/23, 7/23 and 5/25 applied by amend.py. The Ministry of Internal Affairs posts scans of the
gazette pages with no text layer; they were transcribed by eye (scripts/corpus/transcribed/, a table row is a line with ' | '). The
recipe refuses a file whose SHA-256 is not that of the page transcribed, and checks that the text each edit writes stands in the
transcription of the amending decree it names. --offline uses the files in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from usk_education import fetch  # noqa: E402

JURISDICTION = "canton-hercegovacko-neretvanski"
SLUG = "uredba-o-utvrdjivanju-osnovice-placa-platnih-razreda-i-koeficijenata-cinova-za-policijske-sluzbenike"
TITLE = ("Uredba o utvrđivanju osnovice plaća, platnih razreda i koeficijenata činova za policijske službenike Ministarstva "
         "unutarnjih poslova Hercegovačko-neretvanske županije")
STORE = ("https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/"
         "org_cmnfsvlee00ec012soqo06q84/assets/")
FILES = [
    ("13-08-1-09.pdf", "20260409_12_19-asset-639113339543728016.pdf", "8d28fd2bf69ae03b2c67391cd58d25421246cf6dc2f96d196331e7d1b83bac6b"),
    ("6-23.pdf", "20260409_12_19-asset-639113339543723461.pdf", "be6f38749b3fbdea617ee99b32137d5515601e2f26d4d3124859dcd004c07d42"),
    ("7-23.pdf", "20260409_12_19-asset-639113339543720658.pdf", "8b8131cdbd09f1923efac634208e6138d2dffa2db841a4a4986ed9dfe3599e65"),
    ("5-25.pdf", "20260409_12_19-asset-639113339543717067.pdf", "640b748d22a7b48c438681b431c542dadb802826d0a053b17d5451ea70b02df3"),
    ("13-08-1-09-bs.pdf", "20260409_12_24-asset-639113342572914159.pdf", "6e9bcb8628ba484ced26bf8291ec09f0c6e63c21e063f3a4c45f9eb7a238a0f8"),
]
PREFIX = f"{JURISDICTION}-uredba-o-"
BASE = PREFIX + "utvrdjivanju-osnovice-placa-policijskih-sluzbenika-13-08.txt"
AMENDING = {
    "1/09": PREFIX + "izmjeni-uredbe-o-placama-policijskih-sluzbenika-1-09.txt",
    "6/23": PREFIX + "izmjeni-i-dopuni-uredbe-o-placama-policijskih-sluzbenika-6-23.txt",
    "7/23": PREFIX + "izmjeni-uredbe-o-placama-policijskih-sluzbenika-7-23.txt",
    "5/25": PREFIX + "izmjenama-uredbe-o-placama-policijskih-sluzbenika-5-25.txt",
}
NOTES = [
    "No consolidated text: 13/08 (31. 12. 2008, item 465, p. 10; Government, 25th session, 18. 12. 2008, Broj: 01-1-02-2620/08; in force "
    "on the day it was adopted, čl. 6) with four amending decrees applied by amend.py: 1/09 (16. 2. 2009, item 3, p. 67; 27. 1. 2009, "
    "Broj: 01-1-02-128/09), 6/23 (6. 6. 2023, item 274, p. 161; 30. 3. 2023, Broj: 01-1-02-867/23), 7/23 (7. 7. 2023, item 373, p. 11; "
    "25. 4. 2023, Broj: 01-1-02-1181/23) and 5/25 (13. 3. 2025, item 164, p. 1; 19. 2. 2025, Broj: 01-1-02-338/25). Each entered into force on "
    "the day it was adopted, before it was published. 1/09, 6/23 and 5/25 replace čl. 3 and 5, 7/23 replaces čl. 5; čl. 1, 2, 4 and 6 are "
    "those of 2008.",
    "Legal basis: čl. 95 of the canton's Zakon o policijskim službenicima (9/07) and čl. 16 st. 1, čl. 17 st. 1 of the Zakon o Vladi HNŽ (3/07, "
    "5/09; not in corpus/).",
    "Language: the Croatian edition (Narodne novine HNŽ), the only one posted for 6/23, 7/23 and 5/25. The Bosnian edition of 13/08 and 1/09 "
    "(Službene novine HNK) was read beside it: the same numbers and rules, with 'penzijskog staža' for 'mirovinskog staža' (čl. 2 st. 4), "
    "without 'Ministarstva' in čl. 2 st. 3, and with 'deset (10) koeficijenata činova' for 'deset (10) platnih razreda' in čl. 3 of 13/08.",
    "Čl. 5 as 5/25 wrote it speaks of the coefficients 'iz članka 1. ove Uredbe': čl. 1 of the amending decree, which holds the new čl. 3. In "
    "this text čl. 1 has no coefficients; read čl. 3. The earlier čl. 5 of 1/09 ('iz prethodnog članka') and 6/23 ('iz članka 1. ove "
    "Uredbe') had the same slip; 7/23 had 'iz članka 3. ove Uredbe'. The former čl. 5 of 13/08, replaced by 1/09, ended the application of "
    "the earlier decree of the same title (4/08 and 7/08, not found).",
    "5/25 čl. 3 applies it to pay from February 2025, a month before its publication; čl. 5 says the same.",
    "Čl. 2 st. 1 names only the coefficient as a factor ('množenjem koeficijenta čina platnog razreda'); st. 2 gives the base. Printed so and "
    "kept: 'koeficijenta činova' (čl. 1); '1 .Policijskim' (čl. 4) is written '1. Policijskim'. The title in 1/09, 6/23 and 7/23 leaves out "
    "'osnovice' and 'činova'.",
    "Paragraphs are printed '1.' … and cited as 'stavak 1.' (čl. 4 st. 2). The table of čl. 3 is lines of its paragraph, one per row, the cells "
    "joined by ' | '.",
    "Čl. 4 st. 2 announces a separate bylaw on allowances. It was looked for again on 2026-12-23 (MH-1179) in the Ministry's tables 'Uredbe', "
    "'Zakoni' and 'Pravilnici' and by a web search: not found.",
    "Source: scans of the gazette pages on the Ministry's site (https://mup.hnzk.ba/bs/legislative, table 'Uredbe'), one JPEG per page, no text "
    "layer; transcribed by eye. Enacting clauses and signatures left out.",
    "Amendment check (2026-12-23): the Ministry lists '13/08, 1/09, 6/23, 7/23, 5/25'. The canton's gazette has no free archive, so a later decree "
    "would not be seen. A civil servants' union reports (nsdsnhnzk.com, 17. 3. 2025) an agreement of the Government and the unions to "
    "raise the pay base by 5% from 1 October (2025); no act that does so was found, and čl. 2 st. 2 is given as published in 2008.",
]


def lines_of(name: str) -> list[str]:
    return [x for x in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines() if x and not x.startswith("===")]


def paragraphs(lines: list[str]) -> list[str]:
    """The lines of an article as paragraphs: a table row joins the paragraph before it."""
    out: list[str] = []
    for line in lines:
        if " | " in line:
            out[-1] += "\n" + line
        else:
            out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    for line in lines:
        m = re.fullmatch(r"Članak (\d+)\.", line)
        if m:
            articles.append({"article": f"čl. {m[1]}", "paragraphs": []})
        elif articles:
            articles[-1]["paragraphs"].append(line)
    return [{**a, "paragraphs": paragraphs(a["paragraphs"])} for a in articles]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    for name, remote, sha in FILES:
        if hashlib.sha256(fetch(STORE + remote, folder / "raw" / name, args.offline)).hexdigest() != sha:
            raise SystemExit(f"{name} is not the file read (SHA-256)")
    articles = split(lines_of(BASE))
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    for edit in edits:
        source = "\n".join(lines_of(AMENDING[edit["by"].split()[0]]))
        for text in edit["paragraphs"]:
            if text not in source:
                raise SystemExit(f"{edit['by']}: not in the transcription: {text[:80]!r}")
    log = amend.apply(articles, edits)
    meta = {
        "title": TITLE, "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": "Narodne novine Hercegovačko-neretvanske županije 13/08, 1/09, 6/23, 7/23, 5/25",
        "source_urls": [STORE + remote for _, remote, _ in FILES],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "published": {"issue": "13/08", "date": "2008-12-31",
                      "source": "the gazette page's running header: 'Broj 13 - Strana 10 NARODNE NOVINE 31. prosinac 2008.'"},
        "consolidated": False, "articles": len(articles),
        "notes": NOTES + ["Edits applied: " + "; ".join(log) + "."],
    }
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{JURISDICTION}/{SLUG}: {len(articles)} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
