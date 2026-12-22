#!/usr/bin/env python3
"""Ingests the state Zakon o putnim ispravama Bosne i Hercegovine as amended (MH-890).

  python3 scripts/corpus/state_travel_documents.py [--offline]

No consolidated text is published, so the law (Službeni glasnik BiH 4/97) is read from the PDF of the Agency for
Identification Documents (IDDEEA) and its amending acts are applied by amend.py with the edits in
scripts/corpus/amendments/state-<slug>.json; labour_bylaws checks every inserted text against the amending act. The build
is procurement.py's (build_act), as for the identity card law (state_identity_card.py). Python 3 standard library and the
vendored pypdf.
"""
import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import procurement  # noqa: E402
from state_travel_documents_notes import NOTES  # noqa: E402

IDDEEA = "https://www.iddeea.gov.ba/wp-content/uploads/WEB/ZAKONODAVSTVO/ZAKONI/1/"

# Words the PDF's text layer breaks or runs together, each once; and a sentence the copy prints twice in čl. 24.
REPAIRS = [
    ("čl. 10", "korisnikazajedničkog", "korisnika zajedničkog"),
    ("čl. 18", "boraviš ta", "boravišta"),
    ("čl. 23", "slijedeć im", "slijedećim"),
    ("čl. 23", "obmanjujuć im", "obmanjujućim"),
    ("čl. 24", "nadležni organ entiteta. žalba ne odlaže izvršenje rješenja.", "nadležni organ entiteta."),
]


# Section titles the copy prints at the end of the article before them: recorded as the part of the articles that follow.
PARTS = [("čl. 15", "Postupak izdavanja putnih isprava"), ("čl. 25", "Centralna evidencija"),
         ("čl. 29", "Prelazne i završne odredbe")]


def fix(act: dict, articles: list[dict]) -> list[str]:
    by = {a["article"]: a for a in articles}
    for article, title in PARTS:
        if by[article]["paragraphs"].pop() != title:
            raise SystemExit(f"{act['slug']}: {article} does not end with {title!r}")
    part = None
    for entry in articles:
        if part:
            entry["part"] = part
        part = dict(PARTS).get(entry["article"], part)
    first, second = by["čl. 7"]["paragraphs"]  # one item, broken by the page before a quotation mark
    by["čl. 7"]["paragraphs"] = [first + " " + second]
    for article, old, new in REPAIRS:
        if sum(p.count(old) for p in by[article]["paragraphs"]) != 1:
            raise SystemExit(f"{act['slug']}: {article}: {old!r} not found once")
        by[article]["paragraphs"] = [p.replace(old, new) for p in by[article]["paragraphs"]]
    if by["čl. 13"]["paragraphs"].pop(0) != "Nadležnosti za izdavanje putnih isprava:":
        raise SystemExit(f"{act['slug']}: čl. 13 has no title")
    paragraphs = by["čl. 13"].pop("paragraphs")
    by["čl. 13"].update(heading="Nadležnosti za izdavanje putnih isprava", paragraphs=paragraphs)
    return ["Repaired in the copy's text layer: " + "; ".join(f"{a} {o!r} → {n!r}" for a, o, n in REPAIRS[:4]) + ". čl. 24 st. 2 "
            "tač. b): the copy prints 'žalba ne odlaže izvršenje rješenja.' at the end of the item and again as st. 3; the Croatian "
            "edition has the sentence only as st. 3, so it is left out of the item.",
            "The line 'Nadležnosti za izdavanje putnih isprava:' printed under 'Član 13.' is recorded as the article's heading: 33/08 "
            "čl. 9 counts the paragraphs from the next line."]


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-putnim-ispravama-bosne-i-hercegovine",
    "title": "Zakon o putnim ispravama Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13",
    "url": IDDEEA + "zakon_o_putnim_ispravama_bosne_i_hercegovine_4_97_bos.pdf",
    "published": {"issue": "4/97", "date": "1997-12-23",
                  "source": "act list of Službeni glasnik BiH 4/97 on sluzbenilist.ba (gazette_toc.py, MH-890)"},
    "consolidated": False,
    "start": "Član 1.",
    "end_line": "PS BiH broj 10/97",
    "layout": {"line_paragraphs": True, "list_item": re.compile(r"\d+\. \S")},
    "fix": fix,
    "amendments": [
        {"act": "1/99", "file": "1-99.pdf", "url": IDDEEA + "zakon_o_izmjeni_zakona_o_putnim_ispravama_bih_1_99_bos.pdf"},
        {"act": "9/99", "file": "9-99.pdf", "url": IDDEEA + "zakon_o_izmjeni_zakona_o_putnim_ispravama_bih_9_99_bos.pdf"},
        {"act": "27/00", "file": "27-00.pdf",
         "url": IDDEEA + "odluka_o_izmjenama_i_dopunama_zakona_o_putnim_ispravama_bih_27_00_bos.pdf"},
        {"act": "47/04", "file": "47-04.pdf",
         "url": IDDEEA + "zakon_o_izmjenama_i_dopunama_zakona_o_putnim_ispravama_bih_47_04_bos.pdf"},
        {"act": "53/07", "file": "53-07.pdf",
         "url": IDDEEA + "odluka_kojom_se_donosi_zakon_o_izmjenama_i_dopunama_zakona_o_putnim_ispravama_bih_53_07_bos.pdf"},
        {"act": "33/08", "file": "33-08.pdf",
         "url": IDDEEA + "zakon_o_izmjenama_i_dopunama_zakona_o_putnim_ispravama_bih_33_08_bos.pdf"},
        {"act": "60/13", "file": "60-13.pdf",
         "url": IDDEEA + "zakon%20o%20izmjenama%20i%20dopunama%20zakona%20o%20putnim%20ispravama%20bih_60-13_bos.pdf"},
    ],
    "also": [
        "https://www.iddeea.gov.ba/bs/zakoni-vezani-za-rad-agencije/",
        IDDEEA + "odluka_o_izmjeni_i_dopuni_zakona_o_putnim_ispravama_bih_32_00_bos.pdf",
        IDDEEA + "zakon_o_izmjeni_i_dopuni_zakona_o_putnim_ispravama_bih_19_01_bos.pdf",
        "https://www.iddeea.gov.ba/wp-content/uploads/IDDEEA/PROPISI/ZAKONI/Zakoni%20vezani%20za%20rad%20Agencije/"
        "1.%20Zakon%20o%20putnim%20ispravama%20BiH%20(Slu%c5%bebeni%20glasnik%20BiH,%20broj/"
        "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20putnim%20ispravama%20BiH%20(19_01).pdf",
        IDDEEA + "zakon_o_usvajanju_zakona_o_izmjenama_i_dopunama_zakona_o_putnim_ispravama_bih_15_08_bos.pdf",
        IDDEEA + "ispravka_zakona_o_izmjenama_i_dopunama_zakona_o_putnim_ispravama_bih_39_08_bos.pdf",
        IDDEEA + "zakon_o_putnim_ispravama_bosne_i_hercegovine_4_97_hrv.pdf",
        IDDEEA + "zakon_o_izmjenama_i_dopunama_zakona_o_putnim_ispravama_bih_33_08_hrv.pdf",
    ],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    args = parser.parse_args()
    procurement.build_act(ACT, args.offline)
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=1) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
