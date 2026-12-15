#!/usr/bin/env python3
"""Ingests the banking and AML laws (roadmap phase 4, banking and AML sweep, stage 1; MH-117).

  python3 scripts/corpus/banking.py [--offline] [--only KEY]

  state-aml       Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti (state, 13/24): the act page
                  of Službeni glasnik BiH on sluzbenilist.ba; no amending act.
  fbih-banks      Zakon o bankama (FBiH, 27/17): the Government of FBiH's old register of laws (fbih_register.py), with
                  the Zakon o izmjenama i dopunama Zakona o bankama 22/25 and the Zakon o dopuni Zakona o bankama 59/26 (the
                  Government's new register, /bs/…) applied by amend.py.
  fbih-agency     Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (75/17): the Government's old register;
                  no amending act.
  brcko-banks     Zakon o bankama u Brčko distriktu Bosne i Hercegovine (5/03): the Assembly's PDF from its register,
                  with 19/07 and 3/22 (same folder) applied by amend.py.

Not ingested here (corpus/SOURCES.md, 'Banking and AML laws (MH-117)', and the follow-up issues): the RS Zakon o bankama
Republike Srpske and Zakon o Agenciji za bankarstvo Republike Srpske (rs_banking.py, MH-318: Assembly texts checked against
gazette pages, as the RS tax laws are), the state Zakon o Centralnoj banci Bosne i Hercegovine (1/97 and six amending acts, on the Central
Bank's site) and the Brčko Zakon o sprečavanju pranja novca 14/03 (its PDF's text layer drops č, ć, š, ž, đ).

The build is procurement.py's (build_act): the page is cut between "start" and "end", split into articles, and each
amending act's edits (scripts/corpus/amendments/<jurisdiction>-<slug>.json) are applied, every inserted text looked up
in the amending act's page. --offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import fbih_register  # noqa: E402
import procurement  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
FBIH_REGISTER = fbih_register.BASE
FBIH_NEW = "https://fbihvlada.gov.ba/bs/"
BRCKO_BANKS = "Zakon o bankama Brc--ko Distrikta BiH"
TOC = "act list of the issue on sluzbenilist.ba (gazette_toc.py, MH-117)"

CYRILLIC_J = ("'lј' and 'nј' are written with the Cyrillic 'ј' (U+0458) in many words of the page ('upravlјanje', "
              "'dalјem', 'slјedeće'), as published; kept, as in the Zakon o javnim nabavkama (59/22).")

STATE_AML_NOTES = [
    "Law of the Parliamentary Assembly of BiH (House of Representatives 21 December 2023, House of Peoples 16 February "
    "2024, broj 01,02-02-1-2665/23), Službeni glasnik BiH 13/24; in force on the eighth day after publication (čl. 105). "
    "It repealed the Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti 47/14, 46/16 (čl. 104). "
    "A state law: it binds the obliged entities of the whole country (čl. 5); the entities and Brčko District have no AML "
    "law of their own in force, except the Brčko Zakon o sprečavanju pranja novca 14/03, still in the Brčko Assembly's "
    "register (not ingested, see corpus/SOURCES.md).",
    "Text: the act page of Službeni glasnik BiH 13/24 on sluzbenilist.ba (free HTML, Bosnian edition). The page's "
    "hidden note 'Ovaj akt nije unešen na bosanskom jeziku.' is part of the page template (display: none), not of the "
    "act.",
    "Amendments: the act lists of Službeni glasnik BiH 2024–2026 (gazette_toc.py --match PRANJ, read 2026-12-15, MH-117) "
    "list no act amending this law; they list its implementing Pravilnik 8/26 (a bylaw, MH-118) and a decision of the "
    "Council of Ministers setting up a working group to draft amendments (82/26). Issues whose page lists no act and "
    "whose PDF was not conclusive are not covered: 2024/001, 030, 045, 076; 2025/019, 027, 055, 061, 080; 2026/001, 005.",
]

FBIH_BANKS_NOTES = [
    "Law of the Parliament of FBiH, Službene novine Federacije BiH 27/17; in force on the eighth day after publication "
    "(čl. 254).",
    "Text: the Government of FBiH's register of laws (fbihvlada.gov.ba, 'Hronološki registar zakona' 2017, "
    "/bosanski/zakoni/2017/zakoni/12b.html, Bosnian; Croatian 12hr.html), the Government's copy of the text as "
    "published, not a gazette page. " + CYRILLIC_J,
    "Not an official consolidated text: 27/17 with the Zakon o izmjenama i dopunama Zakona o bankama, Službene novine "
    "Federacije BiH 22/25 (Parliament of FBiH: House of Representatives 26 February 2025, House of Peoples 20 March "
    "2025; ukaz of 25 March 2025; in force on the eighth day after publication, čl. 23; čl. 22 gives banks six months to "
    "comply) and the Zakon o dopuni Zakona o bankama, Službene novine Federacije BiH 59/26 (5 August 2026; House of "
    "Representatives 11 and 12 March 2026, House of Peoples 19 May 2026; ukaz of 31 July 2026; in force the day after "
    "publication, čl. 2) applied by scripts/corpus/banking.py (amend.py). Both are taken from the Government's new "
    "register (fbihvlada.gov.ba/bs/, 'Hronološki registar zakona' 2025 item 18 and 2026 item 19, the latter without "
    "its gazette number); the issue "
    "numbers and dates are from the act lists of Službene novine FBiH (gazette_toc.py: 22/25 of 26 March 2025, 59/26 of "
    "5 August 2026, both with the ukaz). 59/26 itself cites the law as '27/17 i 22/25'.",
    "22/25 čl. 2 (partial transposition of Directive 2019/878, and how directives are cited), čl. 22 and čl. 23 are "
    "provisions of the amending act itself, not edits of the law, and are not in the text.",
    "Readings of 22/25: the paragraphs and points it renumbers ('Dosadašnji st. (5) do (9) postaju st. (6) do (10)', čl. "
    "27; čl. 70, 81, 144; points of čl. 81 st. 1 and čl. 138 st. 1) are relabelled; references to them that it does not "
    "change are kept as printed, so they now point one paragraph short: čl. 27 st. (3) and (6) cite 'stava (9)' (now "
    "st. (10)), st. (8) 'stava (6)' (now (7)), st. (9) 'st. (1), (2), (4) i (5)' (the old (5) is now (6)); the penal "
    "provision čl. 240 cites 'članom 27. stav (5)', 'stav (6)' and 'članom 70. stav (8)' (now (6), (7) and (9)). Whether "
    "these mean the old or the renumbered paragraphs is a reading for the norm extraction. čl. 10 prints the new "
    "paragraph of čl. 81 as '13) Okolišni …'; written '(13)' as the article numbers its paragraphs. čl. 12 replaces "
    "'priznatog' in čl. 90 st. (3) points b), c) and d): four words (d has two). čl. 1: 'U podtački 3)' is read as "
    "sub-point 3) of point z), which the sentence before amends (point k) "
    "also ends at a sub-point 3)); the new sub-point '4) roditelji tog lica' continues z)'s list of close family "
    "members.",
    "Readings of 59/26: čl. 1 inserts point s) 'izdavanje elektronskog novca,' in čl. 74 st. (1) and relabels "
    "the old s) as t).",
    "Amendments: the Government's registers (old register 2017–2018, new register 2019–2026, read 2026-12-15) list no "
    "other law amending this act; nor do the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py --match "
    "'O BANKAMA', MH-117; issues 2022/004–005 unchecked: no act listed, PDF not conclusive).",
    "Kept as published: 27/17 čl. 2 point z) cited point u) for 'povezana lica' although the persons in a special "
    "relationship are point v); 22/25 čl. 1 corrected that to 'iz tačke v)'.",
]

FBIH_AGENCY_NOTES = [
    "Law of the Parliament of FBiH, Službene novine Federacije BiH 75/17; in force on the eighth day after publication "
    "(čl. 54). It repealed the earlier Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (čl. 53).",
    "Text: the Government of FBiH's register of laws (fbihvlada.gov.ba, 'Hronološki registar zakona' 2017, "
    "/bosanski/zakoni/2017/zakoni/18.html, Bosnian; Croatian 18h.html), not a gazette page. Some article titles are "
    "typed with Cyrillic letters that look like Latin ones ('(Prеdmеt Zаkоnа)', čl. 1 and others), as published; kept.",
    "Amendments: the Government's registers 2017–2026 (old register to 2018, new register 2019–2026, read 2026-12-15) "
    "and the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py --match 'AGENCIJI ZA BANKARSTVO', MH-117; "
    "2022/004–005 unchecked) list no law amending this act.",
]

BRCKO_BANKS_NOTES = [
    "Law of the Assembly of Brčko District (60th session, 11 March 2003), Službeni glasnik Brčko distrikta BiH 5/03. It "
    "governs banks doing business in the District; licensing and supervision are left to the entity banking agencies and "
    "the entity laws on banks apply in the cases it names (čl. 1, 2).",
    "Text: the Assembly's register (skupstinabd.ba, folder 'Zakon o bankama Brčko Distrikta BiH'), the PDF of 5/03 (text "
    "layer); not an official consolidated text: the Zakon o izmjenama Zakona o bankama u Brčko distriktu Bosne i "
    "Hercegovine 19/07 and the Zakon o izmjeni Zakona o bankama u Brčko distriktu Bosne i Hercegovine 3/22 (26 January "
    "2022), PDFs of the same folder, applied by scripts/corpus/banking.py (amend.py). The folder holds no other act.",
    "Reading of 19/07: čl. 1 replaces 'Uprava prihoda' 'u različitim padežima' with 'Direkcija za finansije' 'u "
    "odgovarajućim padežima' in čl. 14 st. 3, 5, 6, 7, 8 and 9 (paragraphs counted by position): 'na Upravu prihoda' "
    "became 'na Direkciju za finansije', 'Upravi prihoda' 'Direkciji za finansije'; čl. 2 does the same for 'Porezna "
    "uprava' in čl. 15 st. 5 and 6 ('Poreznu upravu', 'Porezne uprave', 'Porezna uprava'). 3/22 then replaced čl. 14 as "
    "a whole ('član 14 mijenja se i glasi'), so of 19/07 čl. 1 nothing remains.",
    "Paragraphs are not numbered; each line of the PDF that is not a list item is one paragraph, as the law cites them by "
    "position ('stava 1 ovog člana').",
]

ACTS = {
    "state-aml": {
        "jurisdiction": "state",
        "slug": "zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
        "title": "Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
        "gazette": "Službeni glasnik BiH 13/24",
        "published": {"issue": "13/24", "date": "2024-02-19", "source": TOC},
        "url": SL + "2ekHY3XoeXY=",
        "start": "O SPREČAVANJU PRANJA NOVCA I FINANSIRANJA TERORISTIČKIH AKTIVNOSTI",
        "end": "Broj 01,02-02-1-2665/23",
        "heading_from_paragraph": ["čl. 79"],
        "amendments": [],
        "notes": STATE_AML_NOTES,
    },
    "fbih-banks": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-bankama",
        "title": "Zakon o bankama",
        "gazette": "Službene novine Federacije BiH 27/17, 22/25, 59/26",
        "published": {"issue": "27/17", "date": "2017-04-12", "source": TOC},
        "url": FBIH_REGISTER + "2017/zakoni/12b.html",
        "reader": "fbih_register",
        "start": "ZAKON O BANKAMA",
        "end_line": "Predsjedavajuća",
        "amendments": [
            {"act": "22/25", "file": "22-25.html", "url": FBIH_NEW + "18-zakon-o-izmjenma-i-dopunama-zakona-o-bankama"},
            {"act": "59/26", "file": "59-26.html", "url": FBIH_NEW + "19-zakon-o-dopuni-zakona-o-bankama"},
        ],
        "also": [FBIH_REGISTER + "2017/zakoni/12hr.html"],
        "notes": FBIH_BANKS_NOTES,
    },
    "fbih-agency": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine",
        "title": "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 75/17",
        "published": {"issue": "75/17", "date": "2017-10-04", "source": TOC},
        "url": FBIH_REGISTER + "2017/zakoni/18.html",
        "reader": "fbih_register",
        "start": "ZAKON",
        "end_line": "Predsjedavajući",
        "amendments": [],
        "also": [FBIH_REGISTER + "2017/zakoni/18h.html"],
        "notes": FBIH_AGENCY_NOTES,
    },
    "brcko-banks": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-bankama-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Zakon o bankama u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 5/03, 19/07, 3/22",
        "url": brcko_url(BRCKO_BANKS, "000 05-03 Zakon o bankama u Brc--ko Distriktu.pdf"),
        "start": "U skladu s članom 23 Statuta",
        "end": "Б о с н а",
        "layout": {"line_paragraphs": True},
        "amendments": [
            {"act": "19/07", "file": "19-07.pdf",
             "url": brcko_url(BRCKO_BANKS, "000 19-07 Zakon o izmjenama zakona o bankama.pdf")},
            {"act": "3/22", "file": "3-22.pdf",
             "url": brcko_url(BRCKO_BANKS, "001 B 03-22 Zakon o izmjeni Zakona o bankama u Brc--ko distriktu Bosne i "
                                           "Hercegovine BOS.pdf")},
        ],
        "also": [brcko_page(BRCKO_BANKS)],
        "notes": BRCKO_BANKS_NOTES,
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
