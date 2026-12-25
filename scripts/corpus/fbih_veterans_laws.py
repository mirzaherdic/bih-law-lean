#!/usr/bin/env python3
"""Ingests two FBiH laws beside the law on the rights of veterans (fbih_veterans.py): the law on the rights of
demobilised veterans, 54/19 to 59/26, and the law on the control of legality of veterans' rights, 82/09 to 103/21 (MH-1609).

  python3 scripts/corpus/fbih_veterans_laws.py [--offline] [--only demobilised|control]

54/19 is read from gazette pages with a text layer; 82/09 from the federal veterans' ministry's copy. The amending acts are
applied from the edit lists in amendments/: 29/22, 81/23 and 59/26 are checked against the texts the Parliament publishes as
adopted, 60/24, 11/10 and 103/21 against transcriptions of the gazette scans in transcribed/. The ministry's files come from
the Internet Archive's copies of fmbi.gov.ba. Python 3 standard library only.
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
from fbih_veterans import archived  # noqa: E402

PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/Usvojeni%20materijali_"
DEMOB = "zakon-o-pravima-demobiliziranih-branilaca-i-clanova-njihovih-porodica"
CONTROL = "zakon-o-provodjenju-kontrole-zakonitosti-koristenja-prava-iz-oblasti-branilacko-invalidske-zastite"
# Hyphens the PDFs lose at a line end, and lines they break inside a sentence: (old, new, count).
DEMOB_TEXT = [
    ("klimatsko liječenjeliječenje", "klimatsko liječenje-liječenje", 1),
    ("branilačkoinvalidsk", "branilačko-invalidsk", 2),
    ("odbrambenooslobodilačkog", "odbrambeno-oslobodilačkog", 1),
    ("(u daljem tekstu:\nFederalno ministarstvo)", "(u daljem tekstu: Federalno ministarstvo)", 1),
    ("starih i\niznemoglih", "starih i iznemoglih", 1),
    ("DEMOBILIZIRANIH BRANILACA I\nČLANOVA NJIHOVIH PORODICA\nČlan 4.", "DEMOBILIZIRANIH BRANILACA I ČLANOVA NJIHOVIH PORODICA\nČlan 4.", 1),
]
CONTROL_TEXT = [
    ("odbrambenooslobodilačkog", "odbrambeno-oslobodilačkog", 1),
    ("penzijskoinvalidskog", "penzijsko-invalidskog", 1),
    ("vojne obaveze\n- grupama", "vojne obaveze - grupama", 1),
    ("odredbi člana 5.\nZakona", "odredbi člana 5. Zakona", 1),
    ("POSTUPAK REVIZIJE\nUVJERENJA", "POSTUPAK REVIZIJE UVJERENJA", 1),
]
ACTS = {
    "demobilised": {
        "slug": DEMOB, "jurisdiction": "fbih", "rank": "law",
        "title": "Zakon o pravima demobiliziranih branilaca i članova njihovih porodica",
        "gazette": "Službene novine Federacije BiH 54/19, 29/22, 81/23, 60/24, 59/26",
        "url": archived("20240714122632", "2024/02/Zakon-o-pravima-demobiliziranih-branilaca-i-clanova-njihovih-porodica-Sl.-nov.-54-19.pdf"),
        "also": [PARLIAMENT + "2019/ZAKON%20O%20DEMOBILISANI_BRANIOCI-BOS.pdf"],
        "text": DEMOB_TEXT, "start": "I - OSNOVNE ODREDBE", "until": "Predsjedavajući Predstavničkog doma",
        "published": {"issue": "54/19", "date": "2019-07-31", "source": "act list of Službene novine FBiH (sluzbenilist.ba)"},
        "amendments": [
            {"act": "29/22", "file": "29-22.pdf", "url": PARLIAMENT + "2022/Zakon-izm-dop-demobilisani-branioci.pdf"},
            {"act": "81/23", "file": "81-23.pdf", "url": PARLIAMENT + "2023/Zakon_prava_demob_boraca_bos.pdf"},
            {"act": "60/24", "file": "60-24.pdf", "scan": True,
             "url": archived("20250403102352", "2024/09/Zakon-o-izmjeni-Zakona-o-dem.-br.-i-cl.-njihovih-porodica-60-24-1.pdf")},
            {"act": "59/26", "file": "59-26.pdf", "url": PARLIAMENT + "2026/Zakon_borci.pdf"},
        ],
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 54/19 (31. 7. 2019, Bosnian text), in force on the eighth day after "
            "publication, applied from 1. 7. 2019 (čl. 55), with the amending laws 29/22 (14. 4. 2022), 81/23 (20. 10. 2023), 60/24 (2. 8. 2024, act 1291, applied from "
            "1. 7. 2024) and 59/26 (5. 8. 2026). MH-1609.",
            "59/26 is in force since 6. 8. 2026 but applies only from 1. 1. 2027 (its čl. 6). The text here includes it: čl. 4 item r), the words '2024. godine, usklađene za "
            "sva pripadajuća povećanja' in čl. 19, 21 and 26, and čl. 50a to 50j. Until 31. 12. 2026 čl. 19 st. 1 to 5, 21 st. 1 and 26 st. 1 b) read 'prethodne godine' "
            "(81/23) in their place, and there is no borački dodatak.",
            "Act lists of Službene novine FBiH 2009 to 100/26 read on 2026-12-25 (gazette_toc.py; 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 list no act): no other act amends or "
            "repeals the law, and no judgment of the Constitutional Court of the Federation on it is listed by title. An earlier law of the same title (61/06, 27/08, 32/08) "
            "was ended by a law in 9/10.",
            "Base text: gazette pages with a text layer (the federal veterans' ministry's file, Internet Archive), compared word for word with the text the Parliament publishes "
            "as adopted; where they differ the gazette's words are kept. Hyphens lost at line ends ('liječenje-liječenje', 'branilačko-invalidsku') are restored.",
            "29/22, 81/23 and 59/26 were read in the texts the Parliament publishes as adopted, not on their gazette pages (the ministry's scans of 29/22 and 81/23 are listed by the Internet "
            "Archive but could not be opened). 60/24 is transcribed from the gazette scan.",
            "Changes whose directive does not fit the text to the letter: 29/22 čl. 1 adds 'stav (2)' to čl. 3, whose first paragraph carries no number; it is kept unnumbered. "
            "29/22 čl. 5 prints a full stop after the words added inside the sentence of čl. 23 st. 2, and 59/26 čl. 2 one after the words added in čl. 19 st. 2 to 5; both are left out where "
            "the sentence goes on.",
            "Printed in the source and kept: 'u roku od 90 od dana' (čl. 31 st. 3), '50.000.00 KM' and '20.000.00 KM' (čl. 52), 'lica iz člana 2. i 3.' (čl. 48 st. 1), "
            "'ispunjavanju uvjete' (čl. 24). Čl. 25 st. 5 has a second, unnumbered part. Čl. 50a to 50j are printed 'Član 50.a' and cited so in the law.",
            "References the amendments left behind: čl. 27 st. 2 still measures the need against 'iznos sredstava iz stava (1)', whose fixed yearly sum 81/23 deleted; čl. 25 st. 3 "
            "names 'lica iz člana 19.'.",
            "The amount of the novčana egzistencijalna naknada is set by the Government's decisions (čl. 22 st. 4, čl. 27 st. 3), not here.",
        ],
    },
    "control": {
        "slug": CONTROL, "jurisdiction": "fbih", "rank": "law",
        "title": "Zakon o provođenju kontrole zakonitosti korištenja prava iz oblasti branilačko-invalidske zaštite",
        "gazette": "Službene novine Federacije BiH 82/09, 11/10, 103/21",
        "url": archived("20220806195244", "2020/05/zakon_o_provodjenju_kontrole.pdf"),
        "also": [archived("20240518071454", "2024/02/1.Zakon-o-pr.kontrole-zak.koristenj-aprava-iz-oblasti-br.-inv.zasite-Sl.novine-FBiH-broj-82-iz-2009.pdf")],
        "text": CONTROL_TEXT, "start": "I. OSNOVNE ODREDBE", "until": "Predsjedavajući Doma naroda",
        "published": {"issue": "82/09", "date": "2009-12-29", "source": "the gazette page itself (Broj 82 - Strana 4, 29.12.2009.)"},
        "amendments": [
            {"act": "11/10", "file": "11-10.pdf", "scan": True, "url": archived("20240716212546", "2024/02/Ispravka-ZKZ-Sl.novine-FBiH-broj-11-od-10.03.2010.pdf")},
            {"act": "103/21", "file": "103-21.pdf", "scan": True,
             "url": archived("20240705210100", "2023/02/Zakon-o-izmjenama-i-dopunama-ZKZ-Sl.novine-FBiH-broj-103-iz-2021..pdf")},
        ],
        "notes": [
            "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 82/09 (29. 12. 2009, Bosnian text), in force on 30. 12. 2009 (čl. 20), with the correction "
            "11/10 (10. 3. 2010, p. 174) and the amending law 103/21 (22. 12. 2021, pp. 20-21, in force on 23. 12. 2021). MH-1609.",
            "Act lists of Službene novine FBiH 2009 to 100/26 read on 2026-12-25 (gazette_toc.py; 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22 list no act): no other act amends or "
            "repeals the law, and no judgment of the Constitutional Court of the Federation on it is listed by title.",
            "Base text: the federal veterans' ministry's copy (fmbi.gov.ba, Internet Archive), which holds the law of 2009 without the correction. The Internet Archive's gazette "
            "scan breaks off on its first page: only čl. 1 and the start of čl. 2 st. 1 were compared with the gazette (same words); compare the gazette page before a finding quotes another article.",
            "11/10 and 103/21 are scans without text and are transcribed in scripts/corpus/transcribed/.",
            "103/21 čl. 4 cites the words of čl. 7 st. 2 and 3 as 'po bilo kom osnovu', without the comma of st. 3; the copy has 'po bilo kojem osnovu'. The same words are meant and are replaced or deleted. "
            "In čl. 7 st. 2 the replacement leaves 'ukinuti rješenje kojim je bilo priznato neko od prava iz stava 1. ovog člana osim penzija …'; in st. 3 the comma before the deleted words goes too.",
            "Kept as printed: 'obrazcu' (čl. 6), 'predsjednici Federacije' (čl. 11), numbered single paragraphs (čl. 17). Čl. 6 st. 4 to 6 cite paragraphs without brackets.",
            "Čl. 7 st. 1 still names 'osnovno osiguranje', which 103/21 čl. 2 deleted from čl. 2 st. 5. Čl. 1 item c) names the earlier law on demobilised veterans (61/06, 27/08, 32/08), "
            "which a law in 9/10 ended; the law 54/19 is not named.",
            "Constitutional Court of FBiH (MH-1480, read 2026-12-25): U-33/11 of 21. 2. 2012 (Službene novine "
            "Zeničko-dobojskog kantona 4/12) found čl. 7 st. 9 of 82/09 in conformity. U-7/12 of 20. 11. "
            "2012 struck the words 'ili su izdata u upravnom postupku samo na osnovu izjava svjedoka …' of čl. "
            "9, and U-17/12 (24/13) the second sentence of čl. 5 st. 2 on statements of the party and other "
            "persons and the words of čl. 7 st. 2 and 3 on deciding without summoning the holder of the right; "
            "103/21 čl. 3 to 5 has since deleted them, so no provision changed. U-7/12 and U-17/12 themselves "
            "were not read; they are known from the Court's own list of judgments not carried out (letter "
            "S-16-1/20 of 25. 2. 2020, parlamentfbih.gov.ba, 'odg_aner_5_sjednica.pdf').",
        ],
    },
}


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    start = lines.index(act["start"])
    lines = lines[start:next(i for i, line in enumerate(lines) if i > start and line.startswith(act["until"]))]
    text = "\n".join(lines)
    for old, new, count in act["text"]:
        if text.count(old) != count:
            raise SystemExit(f"{act['slug']}: {old!r} found {text.count(old)} times, not {count}")
        text = text.replace(old, new)
    # A title in brackets printed on the line of the text below it: "(Predmet) Ovim zakonom …".
    text = re.sub(r"(?m)^(Član \d+\.\n)(\((?!\d)[^()]*(?:\([^()]*\)[^()]*)*\)) (?=\S)", r"\1\2\n", text)
    return text.split("\n"), []


def fix(act: dict, articles: list[dict]) -> list[str]:
    """The lettered titles of part II are one level; the splitter puts every one after the first under 'a) …'."""
    for a in articles:
        if " / " in a.get("section", ""):
            a["section"] = a["section"].split(" / ", 1)[1]
    return []


def build(act: dict, offline: bool) -> None:
    folder = labour_bylaws.folder(act)
    if not offline:
        (folder / "raw").mkdir(parents=True, exist_ok=True)
    amendments = [dict(a) for a in act["amendments"]]
    for a in amendments:
        if a.get("scan"):
            a["transcription"] = (HERE / "transcribed" / f"fbih-{act['slug']}-{a['act'].replace('/', '-')}.txt").read_text(encoding="utf8")
    procurement.build_act({**act, "amendments": amendments, "read": read, "fix": fix}, offline)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for name, act in ACTS.items():
        if args.only in (None, name):
            build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
