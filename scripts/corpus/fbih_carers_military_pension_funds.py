#!/usr/bin/env python3
"""Ingests four FBiH laws of the pensions domain (MH-3036): parent carers 75/21, the two laws on pensions earned under the
state law on service in the armed forces, 25/22 and 81/23, and voluntary pension funds 104/16.

  python3 scripts/corpus/fbih_carers_military_pension_funds.py [--offline] [--only carers|adjustment|equalisation|funds]

75/21 and 81/23 are read in the texts the Parliament publishes as adopted. 25/22 is read on the Government's page and compared
with the Parliament's text on every run. 104/16 is read in the Government's old register of laws and compared, word for word, with
the gazette pages the Securities Commission posts; čl. 85 takes the gazette's paragraph numbers. Python 3 standard library only.
"""
import argparse
import difflib
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_register  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_"
GOVERNMENT = "https://fbihvlada.gov.ba/"
JUDGMENT = ("https://parlamentfbih.gov.ba/v2/userfiles/file/Materijali%20u%20proceduri_2023/"
            "Presuda_-US_FBiH-19-22-vanredno-uskladjivanje-penzija(1).pdf")
QUOTES = str.maketrans("«»„“”–", '"""""-')
LISTS = ("Act lists of Službene novine FBiH {} to 101/26 on sluzbenilist.ba (gazette_toc.py --gazette fbih, read 2026-12-29): {} "
         "Not conclusive (no act listed): {}.")
TOC = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-3036)"


def words(text: str) -> list[str]:
    return re.findall(r"\w+|[^\w\s]", text.translate(QUOTES))


def differences(mine: str, other: str) -> list[tuple[str, str]]:
    a, b = words(mine), words(other)
    return [(" ".join(a[i:j]), " ".join(b[k:m])) for op, i, j, k, m in
            difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes() if op != "equal"]


def expect(act: dict, mine: str, other: str) -> None:
    if (found := differences(mine, other)) != act["differs"]:
        raise SystemExit(f"{act['slug']}: the second text differs: {found}")


def correct(act: dict, text: str) -> str:
    for old, new in act.get("corrections", []):
        if text.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} occurs {text.count(old)} times")
        text = text.replace(old, new)
    return text


def second(act: dict, offline: bool) -> list[str]:
    path = labour_bylaws.folder(act) / "raw" / "second.pdf"
    if not offline:
        path.write_bytes(labour_bylaws.fetch(act["second"]))
    return labour_bylaws.text_lines({**act, "url": act["second"]}, path.read_bytes())


def between(lines: list[str], start: str, end: str) -> str:
    i = next(k for k, x in enumerate(lines) if x.startswith(start))
    return "\n".join(lines[i:next(k for k, x in enumerate(lines) if k > i and x.startswith(end))])


def read_pdf(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    return correct(act, "\n".join(lines)).split("\n"), []


def read_page(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """A page of one of the Government's registers, compared with a second text of the law; a Cyrillic 'ј' typed in a Latin word is
    written with the Latin letter."""
    page = "\n".join(fbih_register.text_lines(labour_bylaws.source(act, offline))).replace("\u0458", "j")
    lines = correct(act, page).split("\n")
    expect(act, between(lines, act["start"], act["end"]), between(second(act, offline), act["start"], act.get("second_end", act["end"])).replace("\u0458", "j"))
    return lines, []


ACTS = {
    "carers": {
        "slug": "zakon-o-roditeljima-njegovateljima-u-federaciji-bosne-i-hercegovine", "jurisdiction": "fbih",
        "title": "Zakon o roditeljima njegovateljima u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 75/21",
        "url": PARLIAMENT + "2021/Zakon%20o%20roditeljima%20njegovateljima%20(B).pdf",
        "read": read_pdf, "start": "DIO PRVI", "end": "PREDSJEDAVAJUĆI", "amendments": [],
        "corrections": [("73/14 i 19/17\n- Odluka US)", "73/14 i 19/17 - Odluka US)")],
        "published": {"issue": "75/21", "date": "2021-09-22", "source": TOC},
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 75/21 (22. 9. 2021), in force on the eighth day after publication, "
            "30. 9. 2021, applied from three months later (čl. 30). MH-3036.",
            "Text: the Bosnian text the Parliament publishes as adopted (parlamentfbih.gov.ba, PDF with a text layer), not the gazette page, which was not found on a "
            "free official site; the Government's register of 2021 names the law without a link. Compare the gazette page before a finding rests on a single word.",
            LISTS.format("75/21", "no amending or repealing act; the minister's instruction on documents 6/22 (čl. 9 st. 6) and rulebook on the register 8/22 (čl. 21 st. 3), "
                         "not ingested.", "4/22 and 5/22"),
            "Amendments in procedure, not law: draft of the Government of 4. 9. 2025, and a bill no. 02-02-1718/25 of 22. 7. 2026 (parlamentfbih.gov.ba/v2/bs/propis.php?id=1528, "
            "a scan, not read); the Parliament's page shows no adopted text and the act lists no publication by 28. 12. 2026.",
            "Kept as printed: 'meidicnsko' (čl. 2 st. 1), 'nazaposlen' (čl. 8 st. 1), 'prinicipima' (čl. 11 st. 3), 'jedinstvanu' (čl. 24 st. 1), 'odrebama' (čl. 25 st. 1 b), 'o lica' "
            "(čl. 28 st. 1 d), and the repeated 'donijeti propis … donijeti propis' of čl. 29 st. 1. Čl. 2 st. 1 (disability 'uzrokovanog bolešću ili poremećajem u razvoju', or the "
            "loss of one basic need) and čl. 6 st. 1 (100% damage and the first-group allowance) describe the parent carer differently; the Government's draft of 2025 says so too.",
        ],
    },
    "adjustment": {
        "slug": "zakon-o-vanrednom-uskladjivanju-penzija-ostvarenih-po-zakonu-o-sluzbi-u-oruzanim-snagama-bosne-i-hercegovine", "jurisdiction": "fbih",
        "title": "Zakon o vanrednom usklađivanju penzija ostvarenih po Zakonu o službi u Oružanim snagama Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 25/22",
        "url": GOVERNMENT + "bs/16-zakon-o-vanrednom-uskladivanju-penzija-ostvarenih-po-zakonu-o-sluzbi-u-oruzanim-snagama-bosne-i-hercegovine",
        "second": PARLIAMENT + "2022/Zakon%20o%20vanrednom%20uskladj_penzija.pdf", "also": [JUDGMENT],
        "read": read_page, "start": "Član 1.", "end": "Predsjedavajući", "second_end": "PREDSJEDAVAJUĆI", "amendments": [],
        "differs": [("Federacije BiH", "FBIH")],
        "published": {"issue": "25/22", "date": "2022-03-31", "source": TOC},
        "validity": {
            "in_force": {"date": "2022-04-08", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 7",
                         "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja"},
            "applies_from": {"date": "2022-04-08", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 7",
                             "words": "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja"},
            "ends": {"unknown": "the Constitutional Court of the Federation found the whole law unconstitutional (U-19/22 of 5. 4. 2023); the day its judgment took "
                                "effect was not found, as the act lists print 'PRESUDU' without number or law",
                     "decided_by": "the issue of Službene novine Federacije BiH of 2023 that published judgment U-19/22 (Constitution of the Federation, čl. IV.C.12)"},
            "issue": "MH-3036"},
        "notes": [
            "NOT APPLIED since the judgment U-19/22 of 5. 4. 2023 of the Constitutional Court of the Federation of BiH, which found the whole law unconstitutional, as the shortened and the urgent "
            "procedure of its adoption broke the rules of procedure of both houses; it did not review the content. Operative part (the Court's Bosnian page, MH-1152): 'Utvrđuje se da Zakon o vanrednom "
            "usklađivanju penzija ostvarenih po Zakonu o službi u Oružanim snagama Bosne i Hercegovine (\"Službene novine Federacije BiH\", broj: 25/22) nije u skladu sa Ustavom Federacije Bosne i Hercegovine, jer "
            "postupak njegovog donošenja nije proveden u skladu sa Poslovnikom Predstavničkog doma …'. The Croatian copy the Parliament posts was read (a scan with a poor text layer). It sets no transitional "
            "rule. The law 81/23 regulates the matter since 21. 10. 2023. Never cite this law as law in force; the text is kept for earlier facts.",
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 25/22 (31. 3. 2022), in force on the eighth day after publication (čl. 7). MH-3036.",
            "Text: the Government of FBiH's register of laws of 2022 (a page with the text as published, not the gazette page). The script compares the Parliament's adopted text on every run: the same words but "
            "for 'Službene novine FBIH' in čl. 3 st. 2, where the Government's page has 'Službene novine Federacije BiH'.",
            LISTS.format("25/22", "no act amends or repeals it.", "none"),
            "Kept as printed: 'Fonda PIO/MIO Federacije BiH' (čl. 1; čl. 5 has the Institute's name), 'profesionalna vojna lica koji' (čl. 2), 'br. 13/18' (čl. 3 st. 2), 'Službene novine FBIH' (čl. 3 st. 4).",
        ],
    },
    "equalisation": {
        "slug": "zakon-o-ujednacavanju-penzija-ostvarenih-po-zakonu-o-sluzbi-u-oruzanim-snagama-bosne-i-hercegovine", "jurisdiction": "fbih",
        "title": "Zakon o ujednačavanju penzija ostvarenih po Zakonu o službi u Oružanim snagama Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 81/23",
        "url": PARLIAMENT + "2023/Zakon_ujednacavanje_penzija%20bos.pdf",
        "read": read_pdf, "start": "Član 1.", "end": "PREDSJEDAVAJUĆA", "amendments": [],
        "published": {"issue": "81/23", "date": "2023-10-20", "source": TOC},
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 81/23 (20. 10. 2023), in force on the day after publication, 21. 10. 2023, applied from 1. 1. 2024 (čl. 7). It "
            "followed the judgment U-19/22, which found the law 25/22 on the same pensions unconstitutional; it does not name 25/22. MH-3036.",
            "Text: the Bosnian text the Parliament publishes as adopted (PDF with a text layer), not the gazette page. The Government's register of 2023 has a page for the law in three "
            "languages, but each holds only the decree of promulgation.",
            LISTS.format("81/23", "no act amends or repeals it.", "none"),
            "Kept as printed: 'ostvaraju' (čl. 2). The state law on service in the armed forces (Službeni glasnik BiH 88/05 to 38/18), whose chapter V gives these pensions, is not in the corpus.",
        ],
    },
    "funds": {
        "slug": "zakon-o-dobrovoljnim-penzijskim-fondovima", "jurisdiction": "fbih",
        "title": "Zakon o dobrovoljnim penzijskim fondovima",
        "gazette": "Službene novine Federacije BiH 104/16",
        "url": GOVERNMENT + "bosanski/zakoni/2016/zakoni/31.html",
        "second": "https://www.komvp.gov.ba/dokument/146",
        "read": read_page, "reader": "fbih_register", "start": "POGLAVLJE I. OSNOVNE", "end": "PREDSJEDAVAJUĆA", "second_end": "Predsjedavajući",
        "keep": ("ne objavi prinos",), "amendments": [], "differs": [],
        "corrections": [("(4) Penzijski doprinos za penzijski program ne može se bez", "(5) Penzijski doprinos za penzijski program ne može se bez"),
                        ("(5) Članstvo u", "(6) Članstvo u")],
        "published": {"issue": "104/16", "date": "2016-12-30", "source": TOC},
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 104/16 (30. 12. 2016), in force on the eighth day after publication, 7. 1. 2017, applied six months later (čl. 129). MH-3036.",
            "Text: the Government of FBiH's old register of laws (Bosnian page). On every run the script compares it word for word with the Bosnian text of the gazette pages of 104/16 that the Securities Commission of the "
            "Federation posts (komvp.gov.ba, which labels the file 104/17). Only čl. 85 differed: the gazette numbers its last two paragraphs (5) and (6), the register (4) and (5); the gazette's numbers are used.",
            "Quirks of numbering, as in the gazette: čl. 43 has no st. (4); čl. 85 has two paragraphs (3) and no (4); in čl. 122 st. 1 the offence 'ne objavi prinos dobrovoljnog penzijskog fonda …', between points e) and f), "
            "has no letter; čl. 94 has a single paragraph numbered (1).",
            "Kept as printed: 'saglasnot' (čl. 31 g), 'određenog penzijskog dobrovoljnog penzijskog programa' (čl. 3 h), 'u pojedine vrijednosni papiri' (čl. 45 st. 3 b), 'iz stava (1) tačka i) ovog zakona' (čl. 46 st. 6), "
            "'ovog članka' and 'tačke 1. ovog stava' (čl. 47), 'ostale elementima' (čl. 96), 'član prave' for 'član uprave' (čl. 127), 'ne izvijestiti' (čl. 126 g). In čl. 45 the register types the Cyrillic 'ј' in Latin words "
            "('dobrovolјnog'); it is written 'j' here.",
            "The gazette's Croatian text has the same articles, paragraphs and points (its čl. 85 numbers the last two paragraphs (4) and (5)); the numbers it cites differ in one place, čl. 110 st. 5 (Bosnian 'iz stava (1)', Croatian 'iz stavka (2)'). Compare the three official "
            "texts before a finding rests on that paragraph.",
            LISTS.format("104/16", "no amending or repealing act; 17 rulebooks of the Securities Commission in 97/17 (15. 12. 2017), not ingested.", "90/18, 59/19, 61/19, 4/22 and 5/22"),
        ],
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for name, act in ACTS.items():
        if args.only in (None, name):
            urls = [act["url"]] + ([act["second"]] if act.get("second") else [])
            procurement.build_act({**act, "urls": urls}, args.offline)
            if act.get("validity"):
                path = labour_bylaws.folder(act) / "meta.json"
                meta = {**json.loads(path.read_text(encoding="utf8")), "validity": act["validity"]}
                path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
