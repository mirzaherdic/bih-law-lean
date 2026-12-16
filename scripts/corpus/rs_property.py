#!/usr/bin/env python3
"""Ingests the RS Zakon o stvarnim pravima (roadmap phase 4, inheritance and property sweep, stage 1; MH-389, the RS law
left over from MH-135).

  python3 scripts/corpus/rs_property.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the other RS laws are,
by rs_education.build: the National Assembly's adopted Latin text of 124/08 (narodnaskupstinars.net, a legacy .doc in a
ZIP) is split and compared word by word with a second official copy, and the amending laws and the decisions of the
Constitutional Court of RS are applied by amend.py from scripts/corpus/amendments/rs-zakon-o-stvarnim-pravima.json.

No gazette page of any of these acts was found on a free official site. The copy 124/08 is compared with is the Ministry of
Justice of RS's Cyrillic PDF of the adopted law (vladars.net, read from the Wayback Machine): the same adopted text in the
other script, not a gazette page. It checks the reading of the .doc and gives back the paragraph numbers ('(2)') the .doc
keeps as Word list numbering (rs_education.restore_labels); it cannot show where the gazette's wording differs.

  zakon-o-stvarnim-pravima   Zakon o stvarnim pravima 124/08, 3/09 (Ispravka, not read), 58/09, 95/11, 60/15,
                             18/16 (U-27/14), 107/19, 1/21 (U-5/20), 119/21 (U-105/20), 21/26.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's Latin text and the Ministry's Cyrillic copy.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
MINISTRY = ("https://web.archive.org/web/20120523211946id_/http://www.vladars.net:80/sr-sp-cyrl/vlada/ministarstva/mpr/"
            "Documents/zakon%20o%20stvarnim%20pravima.pdf")
COURT = "https://www.ustavnisud.org/database/pdf/"

# The words of čl. 357 as the gazette prints them, where the adopted text has "dana 01.07.2009. godine": 58/09 čl. 1 replaces
# "riječi: „1. jula 2009. godine“", and decision U-105/20 quotes čl. 357 (124/08) "u dijelu koji glasi „... a počeće se
# primjenjivati dana 1. jula 2009. godine“". Applied after the comparison with the Ministry's copy, which has the adopted
# wording.
GAZETTE_357 = ("dana 01.07.2009. godine", "dana 1. jula 2009. godine")

GREEK_IOTA = "Ι"   # U+0399, typed for the Roman numeral I in three chapter titles of the .doc and the Ministry's copy


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Division titles. Each part ('PRVI DIO' …) is printed on a line of its own, with no title, above its chapters ('I
    OSNOVNE ODREDBE', 'II PREDMET …'); the splitter joins the part with its first chapter ('PRVI DIO - I OSNOVNE
    ODREDBE') and nests the later chapters under it ('… / II PREDMET …'). Here 'part' is the part and the chapter ('PRVI
    DIO / II PREDMET I SADRŽAJ STVARNIH PRAVA'); ČETVRTI DIO has no chapters and keeps its title ('ČETVRTI DIO -
    DRŽAVINA'). Run before the comparison with the Ministry's copy, so that each title is read once."""
    nested = set()
    for a in articles:
        m = re.match(r"^((?:PRVI|DRUGI|TREĆI|PETI) DIO) - ([IVXΙ]+ [^/]+?)(?: / (.+))?$", a.get("part", ""))
        if m:
            a["part"] = f"{m.group(1)} / {m.group(3) or m.group(2)}"
            nested.add(m.group(1))
    if len(nested) != 4:
        raise SystemExit(f"{act['slug']}: division titles not as expected: {sorted(nested)}")
    return ["Division titles: the parts ('PRVI DIO', 'DRUGI DIO', 'TREĆI DIO', 'PETI DIO') are printed with no title of "
            "their own, above chapters numbered I, II, …; 'part' is the part and its chapter ('DRUGI DIO / III PRAVO "
            "SVOJINE NAD NEPOKRETNOSTIMA'), and 'ČETVRTI DIO - DRŽAVINA', which has no chapters, keeps its title "
            "(rs_property.py, fix). TREĆI DIO numbers its first chapter 'III ZALOŽNO PRAVO' and the next 'II "
            "SLUŽBENOSTI', 'III REALNI TERETI', 'IV PRAVO GRAĐENjA'; kept as printed in both copies."]


def fix_after(act: dict, articles: list[dict]) -> list[str]:
    """After the comparison with the Ministry's copy, which has the same adopted wording: the Greek iota in three
    chapter numerals, and the date in čl. 357 as the gazette prints it."""
    greek = sorted({a["part"].split(" / ")[-1] for a in articles if GREEK_IOTA in a.get("part", "")})
    for a in articles:
        if GREEK_IOTA in a.get("part", ""):
            a["part"] = a["part"].replace(GREEK_IOTA, "I")
    if len(greek) != 3:
        raise SystemExit(f"{act['slug']}: Greek iota in {greek}")
    article = next(a for a in articles if a["article"] == "čl. 357")
    if article["paragraphs"][0].count(GAZETTE_357[0]) != 1:
        raise SystemExit(f"{act['slug']}: čl. 357 does not read {GAZETTE_357[0]!r}")
    article["paragraphs"][0] = article["paragraphs"][0].replace(*GAZETTE_357)
    return [
        "Three chapter numerals the .doc and the Ministry's copy type with the Greek capital iota ('Ι OSNOVNE "
        "ODREDBE', 'Ι SVOJINA', 'ΙΙΙ PRAVO SVOJINE NAD NEPOKRETNOSTIMA') are written with the Latin I (rs_property.py, "
        "fix_after).",
        "čl. 357: the adopted text (both copies) reads 'počeće se primjenjivati dana 01.07.2009. godine'; written as the "
        "gazette prints it, 'dana 1. jula 2009. godine': these are the words 58/09 čl. 1 replaces ('riječi: „1. jula "
        "2009. godine“') and that decision U-105/20 quotes from 124/08 ('„... a počeće se primjenjivati dana 1. jula "
        "2009. godine“'). No other wording of the gazette could be checked.",
    ]


NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o stvarnim pravima adopted by the National Assembly of Republika Srpska on 25 November 2008 (Broj: "
    "01-1877/08) and published in Službeni glasnik Republike Srpske 124/08 (27 December 2008, from the act list), in "
    "force on the eighth day after publication (čl. 357), with the amending laws and the decisions of the Constitutional "
    "Court of RS listed below applied by hand (MH-389), edit by edit as recorded in "
    "scripts/corpus/amendments/rs-zakon-o-stvarnim-pravima.json and rebuilt by scripts/corpus/rs_property.py. On the start "
    "of its application the laws listed in čl. 355 st. 1 (among them the Zakon o osnovnim svojinsko-pravnim odnosima, "
    "Službeni list SFRJ 6/80, 36/90) stopped applying in Republika Srpska; on its entry into force the Zakon o uzurpaciji "
    "(70/06) ceased to be valid (čl. 355 st. 2).",
    "Sources. The words of 124/08 are the National Assembly's adopted Latin text (narodnaskupstinars.net, a legacy .doc "
    "in a ZIP). No gazette page of 124/08 or of any amending law was found on a free official site: the Wayback Machine's "
    "copies of the Government of RS's ministry pages (vladars.net, CDX search for 'stvarn' in PDF names, 2026-12-16) hold "
    "only the Ministry of Justice's Cyrillic PDF of the adopted 124/08 and its copy of the adopted 58/09 (Assembly "
    "texts, with the Assembly's number and date, not gazette pages); FAOLEX holds the same Cyrillic PDF, byte for byte, "
    "and the adopted 60/15 (not used). The Latin text was compared word by word with the Ministry's Cyrillic copy after "
    "transliteration (rs_education.build): the same words, title, division titles and article titles included, once the "
    "paragraph numbers the .doc keeps as Word list numbering were taken from the copy. So the reading of the .doc is "
    "checked, but the gazette's wording is not: the adopted text of RS laws differs from the gazette in places (corpus/"
    "SOURCES.md, 'Republika Srpska'), and only čl. 357 could be put in the gazette's wording (below).",
    "Amendments and decisions, in the order applied (dates of publication from the act lists of Službeni glasnik Republike "
    "Srpske on online.slglasnik.org; 21/26 čl. 1 cites the act as '124/08, 3/09, 58/09, 95/11, 60/15, 18/16 – Odluka "
    "Ustavnog suda Republike Srpske, 107/19, 1/21 – Odluka Ustavnog suda Republike Srpske i 119/21 – Odluka Ustavnog suda "
    "Republike Srpske'): Ispravka 3/09 (22 January 2009; listed under the heading of the Health Insurance Fund of RS, a "
    "slip of the list): **its text was not found on a free official site and is not applied**, so the words it corrects "
    "are unknown. Zakon o izmjenama Zakona o stvarnim pravima 58/09 (30 June 2009; adopted 11 June 2009, Broj: 01-960/09; "
    "text printed on the Assembly's page of the law, which links no file). Zakon o izmjenama i dopunama Zakona o stvarnim "
    "pravima 95/11 (21 September 2011; .doc in a ZIP). Zakon o izmjenama i dopunama Zakona o stvarnim pravima 60/15 (30 "
    "July 2015; adopted 16 July 2015, Broj: 02/1-021-898/15; text on the Assembly's page). Odluka Ustavnog suda U-27/14 "
    "(18/16, 10 March 2016). Zakon o izmjenama i dopunama Zakona o stvarnim pravima 107/19 (19 December 2019; adopted 6 "
    "December 2019, Broj: 02/1-021-1237/19; DOCX). Odluka U-5/20 (1/21, 12 January 2021). Odluka U-105/20 (119/21, 29 "
    "December 2021). Zakon o izmjeni Zakona o stvarnim pravima 21/26 (13 March 2026; adopted 24 December 2025, Broj: "
    "02/1-021-1667/25; .doc). Each amending law is in force on the eighth day after publication (its last article).",
    "How 95/11 was read. The Assembly's .doc holds two texts of this law: first one dated 13 September 2011 with its "
    "number left blank ('Broj: 01- /11'), then one dated 2 June 2011 (Broj: 01-887/11; the Assembly's page dates the law "
    "02.06.2011). 95/11 is of 21 September 2011, so the first, later text is taken as the one published; that is an "
    "inference, as no gazette page was read (decision U-27/14 quotes 95/11 čl. 2–4, which read alike in both). The two "
    "differ in the new čl. 330a st. 1 ('u društvenoj, odnosno državnoj svojini'), čl. 346 ('ovog Zakona'; st. 2 and 3 "
    "'pred nadležnim sudom' / 'postupak za upis' where the June text has the organ uprave nadležan za imovinsko-pravne "
    "poslove) and čl. 349a (st. 2 only in the September text). čl. 1 replaces 'zemljišnu knjigu' by 'javnu evidenciju' in "
    "čl. 21 st. 2 'kao i u cijelom tekstu Zakona u odgovarajućem padežu': every 'zemljišna knjiga' in any case form, in "
    "the text and the article titles, becomes 'javna evidencija' in the same form (98 places: zemljišnu knjigu 27, "
    "zemljišnoj knjizi 32, zemljišne knjige 27, zemljišnim knjigama 7, zemljišnih knjiga 3, zemljišna knjiga 1), except the "
    "title of the Zakon o zemljišnim knjigama Republike Srpske cited in čl. 349 st. 1; adjectives ('zemljišnoknjižni sud', "
    "'zemljišnoknjižne uloške') and 'vanknjižno' are not changed. čl. 5, 8 and 12 delete the articles and their titles "
    "('Naslovi članova i čl. … brišu se'): čl. 327, 328, 331–333 and 350–354 read '(brisano)' with no title. čl. 10 quotes "
    "the new čl. 348 st. 2 with its full stop after the closing quotation mark ('…ovog zakona“.'); the paragraph ends with it.",
    "How 60/15 was read. čl. 1 replaces in čl. 346 st. 1–3 the words 'u roku od tri godine od dana stupanja na snagu ovog "
    "zakona', which the 95/11 text read here prints 'ovog Zakona': replaced there. čl. 3 inserts čl. 348a with no title. "
    "čl. 4 adds čl. 356 st. 3 quoted between '' marks (dropped).",
    "Decisions of the Constitutional Court of RS (read on ustavnisud.org, /database/pdf/). Under čl. 120 of the "
    "Constitution of Republika Srpska a provision found not in conformity 'prestaje da važi danom objavljivanja odluke "
    "Ustavnog suda'; none of the three decisions sets another date. U-27/14 of 24 February 2016 (18/16): 95/11 čl. 2 as "
    "far as it concerns the amended čl. 324 st. 2, and čl. 4 as far as it concerns the amended čl. 326 st. 2, are not in "
    "conformity with the Constitution (the initiative was not accepted for the other paragraphs and for čl. 3): the two "
    "paragraphs are removed, and čl. 324 and 326 keep their other paragraphs with their numbers. 107/19 čl. 1 st. 1 ('u "
    "članu 324. stav 2. briše se') and čl. 3 st. 2 ('Stav 2. briše se', čl. 326) then delete paragraphs already gone: no "
    "edit. U-5/20 of 23 December 2020 (1/21): 107/19 čl. 1 st. 1 and 2 and čl. 7 st. 2 are not in conformity: the čl. 324 "
    "st. 3 and čl. 356 st. 3 they inserted are removed. The renumbering in čl. 1 st. 3 and čl. 7 st. 3 ('Dosadašnji stav "
    "3. postaje stav 4.') was not challenged and stands, so čl. 324 reads (1), (4) and čl. 356 an unnumbered paragraph, "
    "(2), (4); čl. 325a and čl. 326 st. 1 (107/19) cite 'člana 324. st. 1. i 4.'. U-105/20 of 22 December 2021 (119/21): "
    "58/09 čl. 1 (the start of application moved to '1. januara 2010. godine') is not in conformity; the initiative on "
    "čl. 357 'u dijelu koji glasi „... a počeće se primjenjivati dana 1. jula 2009. godine“' was not accepted, the Court "
    "finding that this part had ceased to be valid when 58/09 entered into force. Read so, neither date stands, and the "
    "words ', a počeće se primjenjivati dana 1. januara 2010. godine' are removed: čl. 357 now says only when the law "
    "enters into force. That is this ingest's reading of the decision, not words of the Court.",
    "No decision of the Constitutional Court after 21/26, and no amending act after it, was searched for (the act lists "
    "were read only for the issues named here). The Constitutional Court's search page answered 'Održavanje sajta' "
    "(2026-12-16); the decisions were identified from the citation in 21/26 čl. 1 and the act lists of 18/16, 1/21 and 119/21, and read "
    "as PDFs.",
    "Kept as published: language ijekavian; the Latin text writes Cyrillic 'Њ' in capitals as 'Nj' ('IV PRAVO "
    "GRAĐENjA'); čl. 349 st. 1 '…, Zakonom o zemljišnim knjigama Republike Srpske …' (instrumental, among genitives); "
    "under 'IV PRAVO GRAĐENjA' čl. 286–292 have no numbered section (the first is '2. Sticanje prava građenja'); čl. 307 "
    "and čl. 343 print no title; čl. 355a quotes the gazette's name with primes (′Službeni glasnik Republike Srpske′); "
    "čl. 356 st. 3 (60/15, now st. 4) 'do donošenja posebnog Zakona'. Article titles printed above 'Član N.' are "
    "'heading', numbered titles ('1. Susvojina') 'section'; the titles of čl. 335 and 336, which the .doc breaks after a "
    "comma, are joined as the Ministry's copy prints them.",
]

ACTS = [
    {
        "slug": "zakon-o-stvarnim-pravima",
        "title": "Zakon o stvarnim pravima",
        "gazette": "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog "
                   "suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
        "published": {"issue": "124/08", "date": "2008-12-27",
                      "source": "act list of Službeni glasnik Republike Srpske 124/2008 on online.slglasnik.org "
                                "(gazette_toc.py, MH-389); U-105/20 also says '124/08 od 27. decembra 2008. godine'"},
        "base": {"act": "124/08", "url": ASSEMBLY + "Zakon_o_stvarnim_pravima_0.zip", "file": "Zakon_o_stvarnim_pravima_0.zip"},
        "title_above": True,
        "labels_from_gazette": True,
        "base_copy": "the Ministry of Justice's Cyrillic copy of the adopted text (not a gazette page)",
        "label_skip_titles": True,   # an article title is never numbered ("Prividne službenosti" over čl. 212 st. 1)
        # the titles of čl. 335 and čl. 336, which the .doc breaks after a comma; the Ministry's copy prints each on one line
        "join_lines": ["Posebni dijelovi nastali prenamjenom,", "Pripaci posebnog dijela nastali prenamjenom,"],
        "gazette_pages": {
            "124/08": {"url": MINISTRY, "file": "MPR_zakon_o_stvarnim_pravima.pdf",
                       "start": "ЗАКОН\nО СТВАРНИМ ПРАВИМА", "end": "Број: 01-1877/08"},
        },
        "fix": fix,
        "fix_after": fix_after,
        "amendments": [
            # 58/09 and 60/15: the Assembly's pages link no file but print the law's text on the page
            {"act": "58/09", "url": LIST + "zakon-o-izmjenama-zakona-o-stvarnim-pravima", "file": "58-09.html",
             "start": "Član 1.\nU Zakonu o stvarnim pravima", "end": "Broj: 01-960/09"},
            # the .doc holds two texts: the one the Assembly adopted on 13 September 2011 (number left blank), first, and
            # the one of 2 June 2011 (01-887/11); 95/11 is of 21 September 2011, so the first is read (notes)
            {"act": "95/11", "url": ASSEMBLY + "Izmjene_i_dopune_Zakona_o_stvarnim_pravima_0.zip",
             "file": "Izmjene_i_dopune_Zakona_o_stvarnim_pravima_0.zip", "end": "Broj: 01- /11"},
            {"act": "60/15", "url": LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-stvarnim-pravima-0", "file": "60-15.html",
             "start": "Član 1.\nU Zakonu o stvarnim pravima", "end": "Broj: 02/1-021-898/15"},
            {"act": "107/19", "url": ASSEMBLY + "Zak%20izmj%20dop%20Zak%20o%20stvarnim%20pravima_la.zip",
             "file": "Zak_izmj_dop_Zak_o_stvarnim_pravima_la.zip", "end": "Broj: 02/1-021-1237/19"},
            {"act": "21/26", "url": ASSEMBLY + "la/Zakon%20o%20izmj%20Zakona%20o%20stvarnim%20pravima.zip",
             "file": "Zakon_o_izmj_Zakona_o_stvarnim_pravima.zip", "end": "Broj: 02/1-021-1667/25"},
        ],
        "corrections": [],
        "notes": NOTES,
        "recipe": "rs_property.py",
        "other_urls": [LIST + "zakon-o-stvarnim-pravima", LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-stvarnim-pravima",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-stvarnim-pravima-1",
                       LIST + "zakon-o-izmjeni-zakona-o-stvarnim-pravima",
                       COURT + "U-27_14.pdf", COURT + "U-5_20.pdf", COURT + "U-105_20.pdf"],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the Ministry's copy")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
