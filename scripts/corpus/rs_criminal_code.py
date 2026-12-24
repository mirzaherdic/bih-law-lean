#!/usr/bin/env python3
"""Ingests chapters of the RS Krivični zakonik Republike Srpske (64/17 with its amendments; MH-584, for candidate BIH-0318:
which criminal offences of violence against a child fall outside the groups of the RS Zakon o srednjem obrazovanju i
vaspitanju čl. 102 st. 4).

  python3 scripts/corpus/rs_criminal_code.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid). The act is built by rs_education.build: the
National Assembly's adopted Latin text of 64/17 (narodnaskupstinars.net, a legacy .doc in a ZIP) is split, its paragraph
and item numbers (Word list numbering, lost in the .doc) are put back from the Prosecutor's Office of BiH's Cyrillic copy
of the code ('/Службени гласник Републике Српске број 64/17/', a typed copy, not the gazette's pages: no copy of the
gazette pages was found), and the text is compared with that copy word by word, then with case and punctuation too.
Only the chapters named in CHAPTERS are kept ("chapters", rs_education.build): the definitions (GLAVA XI) and the
chapters on offences against life and body, sexual integrity, sexual abuse and exploitation of a child, marriage and
family, and official duty. The amending laws' edits on those chapters are applied from
scripts/corpus/amendments/rs-krivicni-zakonik-republike-srpske.json; every amending law was read, and those whose edits
all fall in other chapters are listed in the notes.

  krivicni-zakonik-republike-srpske   64/17, 104/18 (CC decision), 15/21, 89/21, 73/23, 105/24 (CC decision), 19/25,
                                      31/25, 85/25 (CC decision), 92/25, 25/26, 78/26

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the Prosecutor's Office copy, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
TUZILASTVO = "https://tuzilastvobih.gov.ba/files/docs/"
COURT = "https://www.ustavnisud.org/"

CHAPTERS = ["GLAVA XI", "GLAVA XII", "GLAVA XIV", "GLAVA XV", "GLAVA XVI", "GLAVA XXV"]

NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid), so the text "
    "is the original act (Službeni glasnik Republike Srpske 64/17, 10 July 2017; adopted 15 June 2017, Broj: 02/1-021- "
    "641/17; in force on the eighth day after publication, čl. 416) with the amendments to the ingested chapters applied "
    "by hand (MH-584), as recorded edit by edit in scripts/corpus/amendments/rs-krivicni-zakonik-republike-srpske.json and "
    "rebuilt by scripts/corpus/rs_criminal_code.py.",
    "An excerpt (meta.json 'excerpt'): only GLAVA XI (čl. 123, the meaning of terms), GLAVA XII (offences against life and "
    "body, čl. 124-138), GLAVA XIV (against sexual integrity, čl. 165-171), GLAVA XV (sexual abuse and exploitation of a "
    "child, čl. 172-180), GLAVA XVI (against marriage and family, čl. 181-193) and GLAVA XXV (against official duty, čl. "
    "315-330) are ingested, read for candidate BIH-0318; the general part (čl. 1-122) and the other chapters of the special "
    "part are not. scripts/lint does not report a reference to an article left out (it is not ingested, so it cannot be "
    "checked). The whole adopted text of 64/17 (416 articles) was compared with the copy below before the other chapters "
    "were set aside.",
    "Amending acts, all read in full. The code is cited in 78/26 as 'br. 64/17, 104/18 – Odluka Ustavnog suda Republike "
    "Srpske, 15/21, 89/21, 73/23, 105/24 – Odluka Ustavnog suda Republike Srpske, 19/25, 31/25, 85/25 – Odluka Ustavnog "
    "suda Republike Srpske, 92/25 i 25/26'; the act lists of Službeni glasnik Republike Srpske 2017-2026 "
    "(scripts/corpus/gazette_toc.py --gazette rs --match KRIVICN, read 2026-12-18) list the same laws and no other law "
    "titled after the code. Applied (their edits on the ingested chapters): the Zakon o izmjenama i dopunama Krivičnog "
    "zakonika Republike Srpske 15/21 (23 February 2021, Broj: 02/1-021-119/21; čl. 6 for čl. 125 st. 1 and čl. 172 st. 4, "
    "čl. 34 for čl. 124 st. 1, 129 st. 4 and 167 st. 2, čl. 39 for čl. 173, čl. 40 for čl. 190, čl. 56-58 for čl. 316, "
    "319 and 320, čl. 59 inserting čl. 330a), the Zakon o izmjenama i dopunama 73/23 (18 August 2023, Broj: "
    "02/1-021-812/23; čl. 5 replacing čl. 170, čl. 6 inserting čl. 170a, čl. 7 for čl. 186, čl. 10 for čl. 330), the Zakon "
    "o izmjenama i dopunama 31/25 (4 April 2025, Broj: 02/1-021-444/25; čl. 2 for čl. 123 st. 1 tač. 21) and the decision "
    "of the Constitutional Court of Republika Srpska U-73/23 of 27 November 2024 (105/24) on čl. 190 st. 6. Not applied, "
    "their edits all falling in chapters not ingested: 15/21's other articles (the general part, čl. 144-146 and 152 of "
    "GLAVA XIII, chapters XX-XXIII, XXVIII and XXXI), 73/23 čl. 1-4, 8, 9 and 11 (čl. 46a, 50, 59, the new čl. 156a and "
    "GLAVA XVIIa, čl. 225, 340), 31/25 čl. 1, 3 and 4 (čl. 5, 139, 359), the Zakon o dopuni 89/21 (čl. 280a), the Zakon o "
    "dopuni 19/25 (čl. 278a), the Zakon o izmjeni i dopuni 25/26 (čl. 46a, 46b) and the Zakon o dopunama 78/26 (čl. 359a, "
    "359b). 92/25 is the Zakon o prestanku važenja zakona (Broj: 02/1-021-1286/25, 18 October 2025), whose čl. 1 repeals "
    "the Zakon o dopuni Krivičnog zakonika Republike Srpske 19/25 among five other laws; the Assembly's list gives it "
    "under that title, not under the code's. The two other decisions of the Constitutional Court: U-69/17 (104/18) found "
    "čl. 2 st. 2 in part and čl. 56 st. 2 tač. 2 unconstitutional, and U-77/24 (85/25, of 24 September 2025) čl. 46a st. "
    "3; neither touches an ingested chapter.",
    "How the amendments were read. 15/21 čl. 6 replaces 'kazna dugotrajnog zatvora' with 'kazna doživotnog zatvora' 'kao i "
    "u cijelom tekstu Zakonika u odgovarajućem padežu': in the ingested chapters čl. 125 st. 1 and čl. 172 st. 4 ('kaznom "
    "dugotrajnog zatvora'); an 'absent' check confirms that no other form is left. 15/21 čl. 39 also renumbers čl. 173's "
    "last paragraph, printed '(5)' after '(3)' in 64/17, to '(4)'. 15/21 čl. 40 adds the words on persons in an "
    "emotional or intimate relationship 'poslije riječi: „domaćinstvu“' in čl. 190 st. 6, which prints 'domaćinstvu' "
    "twice: they were added after the second, at the end of the paragraph (after the first, inside the clause 'bez obzira "
    "na srodstvo', they would break it), and the decision U-73/23 later annulled them. 15/21 čl. 57 quotes the words of "
    "čl. 319 st. 3 as 'kazniće se zatvorom do tri godine', where 64/17 prints 'kazniće se kaznom zatvora do tri godine': "
    "the replacement 'kazniće se kaznom zatvora od šest mjeseci do pet godina' was made on the printed words. 15/21 čl. 59 "
    "prints the title of the new čl. 330a over two lines, joined here by a space.",
    "The decision U-73/23 (105/24): 'Utvrđuje se da član 190. stav 6. Krivičnog zakonika Republike Srpske („Službeni "
    "glasnik Republike Srpske“ br. 64/17, 15/21, 89/21 i 73/23) u dijelu koji glasi „lica koja su međusobno bila ili su "
    "još u emotivnoj ili intimnoj vezi, nezavisno od toga da li učinilac dijeli ili je dijelio domaćinstvo sa žrtvom“ nije "
    "u saglasnosti sa Ustavom Republike Srpske.' (read in Cyrillic on ustavnisud.org, decision page odluka=1680, "
    "transliterated here). Exactly those words were removed; the 'te' that 15/21 put before them is not in the words "
    "quoted, so the paragraph now ends 'u istom porodičnom domaćinstvu, te.' as the text stands after the decision.",
    "Constitutional Court of BiH, U-20/26 of 20 November 2026 (ustavnisud.ba; MH-1152, read 2026-12-24): čl. "
    "359b, added by 78/26, is not in conformity with the Constitution of BiH. The article is outside this "
    "excerpt, so no provision here changed.",
    "Sources. The text is the National Assembly's adopted Latin text of each law (narodnaskupstinars.net, law pages "
    "'Krivični zakonik Republike Srpske' and 'Zakon o izmjenama i dopunama Krivičnog zakonika Republike Srpske' for 15/21 "
    "and 73/23; the 31/25 file, whose name ends '_la', holds the Cyrillic adopted text, and its one applied edit is written "
    "here in Latin letters). The 64/17 file is a legacy Word .doc: paragraph and item numbers kept as Word list numbering "
    "are not in its text, and were taken from the copy below, line by line (rs_education.restore_labels); the .doc prints "
    "'Član183.' without its space, and the last item of čl. 414 lost its number. The base text was compared with the "
    "Prosecutor's Office of BiH's copy of the code (tuzilastvobih.gov.ba, 'Krivicni_zakonik_Republike_Srpske_64_17_s.pdf', "
    "Cyrillic, text layer, headed '/Службени гласник Републике Српске број 64/17/'), a typed copy of the gazette text, not "
    "the gazette's pages (no copy of those was found; the gazette's PDF editions need a login). After transliteration it "
    "is the same word for word, ignoring whitespace, hyphens, case and punctuation, and again keeping case and the marks . "
    ", ; : ( ) / (rs_education 'strict'), every restored number included; no correction was needed. The gazette prints "
    "the code in Cyrillic; this text keeps the Assembly's Latin script. No gazette page of an amending law was found: "
    "every inserted text was looked up in the amending law's adopted text only.",
    "Language as published: ijekavian. Every article has a title ('heading'); 'part' joins 'OPŠTI DIO' or 'POSEBNI DIO' "
    "with the chapter ('GLAVA XII - …'), the .doc's capitals kept as printed ('ZNAČENjE', 'ZLOSTAVLjANjA').",
]

CORRECTIONS = rs_education.gazette_corrections([
])

ACTS = [
    {
        "slug": "krivicni-zakonik-republike-srpske",
        "title": "Krivični zakonik Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 "
                   "(Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26",
        "recipe": "rs_criminal_code.py",
        "strict": True,
        "title_above": True,
        "labels_from_gazette": True,
        # the article heading the .doc prints without its space ("Član183."), and the last item of čl. 414, whose number
        # the .doc lost and restore_labels does not put back (with label_skip_titles, the line above "Član 415." is
        # taken for an article title)
        "line_fixes": [("Član183.", "Član 183."),
                       ("Pravilnik o vođenju kaznene evidencije iz člana 92. stav 1. ovog zakonika.",
                        "2) Pravilnik o vođenju kaznene evidencije iz člana 92. stav 1. ovog zakonika.")],
        "label_skip_titles": True,
        "base_copy": "the Prosecutor's Office of BiH's Cyrillic copy of 64/17",
        "base": {"act": "64/17", "url": ASSEMBLY + "usvojeni_zakoni/Krivicni%20zakonik%20Republike%20Srpske_la.zip",
                 "file": "Krivicni_zakonik_Republike_Srpske_la.zip"},
        "gazette_pages": {
            "64/17": {"url": TUZILASTVO + "Krivicni_zakonik_Republike_Srpske_64_17_s.pdf",
                      "file": "Krivicni_zakonik_Republike_Srpske_64_17_s.pdf",
                      "start": "КРИВИЧНИ ЗАКОНИК\nРЕПУБЛИКЕ СРПСКЕ", "end": "Број: 02/1-021- 641/17"},
        },
        "chapters": CHAPTERS,
        "published": {"issue": "64/17", "date": "2017-07-10",
                      "source": "act list of Službeni glasnik Republike Srpske 64/2017 on online.slglasnik.org "
                                "(gazette_toc.py, MH-584: '064/2017 [10. јул 2017.]')"},
        "norms_partial": (
            "MH-584: norms extracted only for the provisions read for candidate BIH-0318: čl. 123 st. 1 tač. 7 (dijete kao "
            "žrtva krivičnog djela; čl. 123 defines no 'maloljetno lice'), and every paragraph of the offences of GLAVA XII "
            "on bodily harm (čl. 131, 132) and of GLAVA XVI on children and the family (čl. 187 neglect and abuse of a "
            "child, čl. 190 domestic violence). The rest of the excerpt (the other items of čl. 123, the other offences of "
            "the six chapters) is not extracted."),

        "other_urls": [LIST + "krivicni-zakonik-republike-srpske", ASSEMBLY + "usvojeni_zakoni/Zakon.%20o%20dopuni%20Krivicnog%20zakonika_la.zip",
                       ASSEMBLY + "usvojeni_zakoni/lat_zakon_o_dop_krivicnog_zakonika_rs_hp_la.zip",
                       ASSEMBLY + "usvojeni_zakoni/la/zakon_o_prestanku_vazenja_zakona.zip",
                       ASSEMBLY + "usvojeni_zakoni/la/Zakon%20o%20izmj%20i%20dop%20Krivicnog%20zakonika%20RS.zip",
                       ASSEMBLY + "javna_rasprava/Zak%20o%20dop%20Krivicnog%20zakonika%20RS.zip",
                       COURT + "database/pdf/U-69_17.pdf",
                       COURT + "Odluke.aspx?cat=13&subcat=39&lang=cir&odluka=1680&odldet=5023",
                       COURT + "Odluke.aspx?cat=13&subcat=39&lang=cir&odluka=1762&odldet=5269"],
        "amendments": [
            # the National Assembly's adopted texts (Latin; 31/25 Cyrillic, though its file name ends '_la')
            {"act": "15/21", "url": ASSEMBLY + "usvojeni_zakoni/Zakon%20o%20izmj%20i%20dop%20Krivicnog%20zakonika%20RS_la.zip",
             "file": "Zakon_o_izmj_i_dop_Krivicnog_zakonika_RS_la_15_21.zip", "end": "Broj: 02/1-021-119/21"},
            {"act": "73/23",
             "url": ASSEMBLY + "usvojeni_zakoni/lat%20Zakon%20o%20izmj%20i%20dop%20Krivicnog%20zakonika%20RS_la.zip",
             "file": "lat_Zakon_o_izmj_i_dop_Krivicnog_zakonika_RS_la.zip", "end": "Broj: 02/1-021-812/23"},
            {"act": "31/25", "url": ASSEMBLY + "usvojeni_zakoni/zakon_o_izmj_i_dop_krivicnog_zakonika_rs_la.zip",
             "file": "zakon_o_izmj_i_dop_krivicnog_zakonika_rs_la.zip", "end": "Број: 02/1-021-444/25"},
        ],
        "corrections": CORRECTIONS,
        "notes": NOTES,
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the copy of 64/17")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
