#!/usr/bin/env python3
"""Ingests the state law on administrative disputes, Zakon o upravnim sporovima Bosne i Hercegovine (MH-1778).

  python3 scripts/corpus/state_administrative_disputes.py [--offline]        --offline: split the originals in raw/

Službeni glasnik BiH 19/02 with 88/07, 83/08 and 74/10 applied by amend.py. The base text is the copy of the state Ministry
of Justice (Internet Archive); the amending laws are the copies of the Prosecutor's Office of BiH, whose copy of 19/02 is
not used: it prints čl. 79 twice and leaves out čl. 80 st. 1 and 2. The Parliamentary Assembly's unofficial
consolidation (2016) has the same words but wrong paragraph breaks (meta.json notes). The build is procurement.py's (build_act).
Python 3 standard library and the vendored pypdf.
"""
import argparse
import json
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

LIBRARY = "https://web.archive.org/web/20220120183850id_/http://www.mpr.gov.ba/biblioteka/zakoni/bs/"
PROSECUTOR = "https://www.tuzilastvobih.gov.ba/files/docs/"
JOINS = [("Poglavlja IV. Postupak, čl. 19. -", "40. ovog zakona.")]   # čl. 68 st. 2: broken across the line
SPLIT_WORD = ("primjed- bama", "primjedbama")   # čl. 83 tač. 4
SUBTITLES = [("čl. 40", "V.1. Zahtjev za ponavljanje postupka", 41, 48),
             ("čl. 48", "V. 2. Zahtjev za preispitivanje sudske odluke", 49, 54),
             ("čl. 54", "V. 3. Zahtjev za zaštitu zakonitosti", 55, 60)]   # the article a title is printed after, and its reach
_text_lines = labour_bylaws.text_lines


def text_lines(act: dict, raw: bytes) -> list[str]:
    lines = _text_lines(act, raw)
    if not any(line.startswith("I - OSNOVNE ODREDBE") for line in lines):
        return lines   # an amending law
    for first, second in JOINS:
        i = lines.index(second)
        if not lines[i - 1].endswith(first):
            raise SystemExit(f"the line break after {first!r} is gone")
        lines[i - 1:i + 1] = [f"{lines[i - 1]} {second}"]
    if sum(line.count(SPLIT_WORD[0]) for line in lines) != 1:
        raise SystemExit(f"{SPLIT_WORD[0]!r} not found once")
    return [line.replace(*SPLIT_WORD) for line in lines]


labour_bylaws.text_lines = text_lines

def subtitles(act: dict, articles: list[dict]) -> list[str]:
    """The titles 'V.1.', 'V. 2.', 'V. 3.' of chapter V, printed after an article, go to the part of the articles under them."""
    by_id = {a["article"]: a for a in articles}
    for after, title, first, last in SUBTITLES:
        if by_id[after]["paragraphs"].pop() != title:
            raise SystemExit(f"{after}: does not end with {title!r}")
        for n in range(first, last + 1):
            by_id[f"čl. {n}"]["part"] += f" / {title}"
    return []


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-upravnim-sporovima-bosne-i-hercegovine",
    "title": "Zakon o upravnim sporovima Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 19/02, 88/07, 83/08, 74/10",
    "url": LIBRARY + "Zakon%20o%20upravnom%20sporu%2019-02.pdf",
    "published": {"issue": "19/02", "date": "2002-07-25",
                  "source": "act list of Službeni glasnik BiH 19/02 on sluzbenilist.ba (gazette_toc.py, MH-1778)"},
    "start": "I - OSNOVNE ODREDBE",
    "layout": {"line_paragraphs": True},
    "amendments": [
        {"act": "88/07", "file": "88-07.pdf", "url": PROSECUTOR + "Zakon_o_upravnim_sporovima_BiH_izmjene_88_07_bos.pdf"},
        {"act": "83/08", "file": "83-08.pdf", "url": PROSECUTOR + "Zakon_o_upravnim_sporovima_BiH_-_dop_83_08_-_bos.pdf"},
        {"act": "74/10", "file": "74-10.pdf", "url": PROSECUTOR + "Zakon_o_upravnim_sporovima_BiH_izmjene_74_10_bos.pdf"}],
    "also": ["https://www.parlament.ba/law/DownloadDocument?lawDocumentId=6a19c6b3-e09a-480a-9a84-915eb2365857&langTag=bs",
             "https://www.parlament.ba/law/LawDetails?lawId=1083",
             PROSECUTOR + "zakon_o_upravnim_sporovima_19_02_-_bos.pdf",
             PROSECUTOR + "zakoni/zakon_o_upravnim_sporovima_19_02_-_hrv.pdf",
             PROSECUTOR + "zakoni/zakon_o_upravnim_sporovima_19_02_-_srp.pdf"],
    "fix": subtitles,
    "notes": [
        "Law of the Parliamentary Assembly of BiH, Službeni glasnik BiH 19/02 (25. 7. 2002), amended by 88/07 (20. 11. 2007), "
        "83/08 (14. 10. 2008) and 74/10 (7. 9. 2010), each in force on the eighth day after publication.",
        "The text is the project's own consolidation, since no official one exists. It was compared word by word with the "
        "Parliamentary Assembly's 'Neslužbeni prečišćeni tekst' (april 2016., parlament.ba, law 1083, for internal use): the same "
        "words, but for the bracket '(Izborna komisija)' in čl. 76, where the Assembly leaves out 'Centralna'. The Assembly strikes "
        "through the same two paragraphs of čl. 20. Its text is not used because it breaks čl. 20, 34, 43 and 59 into one paragraph more "
        "than the Croatian and Serbian copies (below).",
        "Base text 19/02: the copy of the Ministry of Justice of BiH (mpr.gov.ba does not answer from the runner; read from the "
        "Internet Archive), compared word by word with the Bosnian copy of the Prosecutor's Office of BiH, and by the number "
        "and openings of paragraphs with its Croatian and Serbian copies. No gazette page was read. The amending laws are the "
        "Prosecutor's Office's copies, the same word for word as those of the Ministry.",
        "The Prosecutor's Bosnian copy of 19/02 is not used as text: it prints the paragraph of čl. 79 twice, leaves out st. 1 "
        "and 2 of čl. 80, and breaks čl. 20, 34, 43 and 59 into one paragraph more than the other copies, which would shift the "
        "paragraphs that 83/08, 74/10 and čl. 28, 34 and 37 cite.",
        "The act numbers no paragraph and cites them by position. The numbers '(2)', '(3)' and '(4)' that 88/07 prints before the "
        "paragraphs it inserts in čl. 55 and 85 are left out here, so that every paragraph is read alike.",
        "čl. 20: 83/08 čl. 3 inserted a new st. 7 after st. 6; 74/10 čl. 1 then deleted st. 4 and 5 (persons in the armies of the "
        "entities) with no clause on renumbering. The two are taken out, so st. 4 here (persons deprived of liberty) was st. 6 and "
        "st. 5 (actions on international protection) was st. 7.",
        "čl. 4: a comma was put after the words 88/07 čl. 1 inserts, which stand in a list. čl. 76 to 78: 88/07 čl. 9 orders only "
        "the word 'Centralna' before 'Izborna komisija'; the capital 'I' stays.",
        "čl. 85 st. 4 was written by 88/07: 'člana 1. ovog zakona' and 'stupanja na snagu ovog Zakona' there mean 88/07 (its "
        "čl. 1 names the agreement), not this law.",
        "References that do not fit, kept as printed: čl. 19 st. 4 and 5 except from 'stav 1.', though the time limit they depart "
        "from is in st. 2. čl. 73 st. 3 speaks of the 'rješenje iz stava 1.', which is in st. 2. čl. 55 "
        "st. 3 names the 'Apelaciono upravno vijeće', a body the law names nowhere else (elsewhere 'Apelaciono odjeljenje').",
        "Kept as printed: 'ništavosnt' (čl. 35 st. 2), 'orginalu' (čl. 22 st. 1), 'Apelacino odjeljene' (čl. 57 st. 2). Repaired: "
        "the line break inside čl. 68 st. 2 and the divided word 'primjed- bama' (čl. 83 st. 1 tač. 4).",
        "Amending acts looked for in the act lists of Službeni glasnik BiH 2002 to 2026 (gazette_toc.py --gazette bih --match "
        "'UPRAVNIM SPOR', 2026-12-25, MH-1778): 88/07, 83/08 and 74/10 only. Issues whose list was not conclusive: 2007: 17, 25; "
        "2013: 16; 2014: 91; 2015: 15, 47, 49, 64, 66; 2016: 27, 50, 73; 2017: 31, 61, 63, 65; 2018: 73; 2019: 18, 31, 47, 49, 51, "
        "57, 58, 67, 71; 2020: 3, 5, 9, 11, 19, 37, 42, 50; 2021: 37, 55, 72; 2022: 2, 7, 9, 20, 32, 34, 36, 48, 52, 58, 61, 63, 88; "
        "2023: 33, 67, 69, 73, 89; 2024: 1, 30, 45, 76; 2025: 19, 27, 55, 61, 80; 2026: 1, 5.",
    ],
}


def positions() -> None:
    """meta.json says that paragraphs are cited by position (corpus/README.md)."""
    path = procurement.folder(ACT) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    positions()
    return 0


if __name__ == "__main__":
    sys.exit(main())
