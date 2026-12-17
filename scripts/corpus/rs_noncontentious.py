#!/usr/bin/env python3
"""Ingests the RS Zakon o vanparničnom postupku (MH-440: the parent law of the Ministry of Justice's rulebook on the
register of wills, Službeni glasnik Republike Srpske 6/26, made under its čl. 207 st. 3; found in MH-434).

  python3 scripts/corpus/rs_noncontentious.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the other RS laws
are, by rs_education.build: the National Assembly's adopted Latin text (narodnaskupstinars.net, legacy .doc in a ZIP) is
split, its paragraph, item and section numbers (Word list numbering in the .doc) are put back from the copy it is
checked against, it is compared word by word, then with case and punctuation too ("strict"), with that copy, and the
amending laws are applied by amend.py from scripts/corpus/amendments/rs-zakon-o-vanparnicnom-postupku.json, every
inserted text looked up in the amending law's adopted text.

No gazette page of 36/09 was found on a free official site. The copy the text is checked against is the Ministry of
Justice of RS's Cyrillic PDF of the law ('zakon o vanparnicnom postupku.pdf' under vladars.net/…/mpr/Documents/,
captured by the Wayback Machine; vladars.net does not answer from the runner): the law as adopted on 8 April 2009, with
no masthead, so not a gazette page. No copy of the amending laws' gazette pages was found either.

  zakon-o-vanparnicnom-postupku   Zakon o vanparničnom postupku 36/09, 91/16, 16/23, 27/24.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the Ministry's copy, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
MPR = "http://www.vladars.net:80/sr-sp-cyrl/vlada/ministarstva/mpr/Documents/zakon%20o%20vanparnicnom%20postupku.pdf"
WAYBACK = "https://web.archive.org/web/20120523200918id_/"

NOTES = [
    "Law of the National Assembly of Republika Srpska, adopted on 8 April 2009 (Broj: 01- 637/09), Službeni glasnik "
    "Republike Srpske 36/09 (7 May 2009, from the act list). In force on the eighth day after publication (čl. 242); on its "
    "entry into force the Zakon o vanparničnom postupku taken over from Službeni list SR BiH 10/89 stopped applying and the "
    "Zakon o izmjenama i dopunama Zakona o vanparničnom postupku, Službeni glasnik Republike Srpske 74/05, ceased to be in "
    "force (čl. 241). Its čl. 207 st. 3 is the basis of the Ministry of Justice's Pravilnik on the register of wills "
    "(6/26, corpus/rs/pravilnik-o-vodjenju-upisnika-o-sacinjenim-pohranjenim-opozvanim-i-proglasenim-testamentima).",
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "36/09 with the Zakon o izmjenama i dopunama Zakona o vanparničnom postupku 91/16 (28 October 2016; adopted 13 October "
    "2016, Broj: 02/1-021-1175/16; 15 articles; in force on the eighth day after publication, its čl. 15), the Zakon o "
    "izmjenama Zakona o vanparničnom postupku 16/23 (20 February 2023; adopted 8 February 2023, Broj: 02/1-021-97/23; in "
    "force on the eighth day after publication, its čl. 3) and the Zakon o izmjenama i dopunama Zakona o vanparničnom "
    "postupku 27/24 (26 March 2024; adopted 14 March 2024, Broj: 02/1-021-279/24; in force on the eighth day after "
    "publication, its čl. 18) applied by hand (MH-440), as recorded edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-vanparnicnom-postupku.json and rebuilt by scripts/corpus/rs_noncontentious.py. "
    "Publication dates are those of the act lists (gazette_toc.py); the Assembly's law pages date 16/23 '23.02.2023.' and "
    "27/24 '02.04.2024.'. 91/16 cites the act as 'broj 36/09', 16/23 as 'br. 36/09 i 91/16', 27/24 as 'br. 36/09, 91/16 i "
    "16/23', and the rulebook 6/26 as '36/09, 91/16, 16/23 и 27/24'.",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2009–2026 (gazette_toc.py --gazette rs --from 2009 --to "
    "2026 --match VANPARNI, read 2026-12-17, MH-440; 2,179 issues) list the law (36/09), 91/16, 16/23 and 27/24 and no other "
    "act of that title. Issues whose page lists no act and whose PDF was not conclusive are not covered: 2010/045, 048, 051, "
    "130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104. Decisions of the Constitutional Court are listed by number only, so such a search does not find them; none was "
    "found citing this law (a web search, the citations of the amending laws and of the rulebook 6/26, which name no "
    "decision), but another decision on it would not be found this way. The Assembly's list also holds a Zakon o izmjenama "
    "i dopunama Zakona o vanparničnom postupku 74/05: it amended the law of 1989 and is repealed by čl. 241.",
    "Sources. The words are the National Assembly's adopted Latin text of each law (narodnaskupstinars.net, list 'Usvojeni "
    "zakoni': 36/09 as a legacy Word .doc, 'Zakon_o_vanparnicnom_postupku_0.zip', law page dated 08.04.2009; 91/16 as a "
    "legacy .doc, 'Zakon o izmj i dop Zakona o van postupku_la.zip'; 16/23 as a DOCX; 27/24 as a legacy .doc). The .doc of "
    "36/09 keeps the paragraph numbers '(1)' and the section numbers ('1.', '1.1.') as Word list numbering, outside its "
    "text: they are put back from the Ministry's copy (rs_education.restore_labels) and then checked word for word.",
    "Checked against: no gazette page of 36/09, 91/16, 16/23 or 27/24 was found on a free official site. The base text was "
    "compared with the Ministry of Justice of RS's Cyrillic PDF of the law (vladars.net, 'mpr/Documents/zakon o "
    "vanparnicnom postupku.pdf', 49 pages, text layer; Wayback Machine capture of 23 May 2012, the same file (digest) as the "
    "captures of December 2012, July 2022 and February 2024), which prints the law as adopted (title, articles and the "
    "Assembly's signature, no gazette masthead): after transliteration the two are the same word for word and, keeping case "
    "and the marks . , ; : ( ) /, token for token (rs_education 'strict'), every division and section title, paragraph "
    "number and list label included. The only difference the check ignores is a hyphen: čl. 31 'zemljišno-knjižnu' "
    "(Ministry: 'земљишнокњижну'), a phrase 91/16 replaced. Courts post typed copies of the law on the High Judicial and "
    "Prosecutorial Council's portal (vstvfo-api/vijest/download/18127: 36/09; download/17285: 36/09 with 91/16, both headed "
    "'(Objavljen u \"Sl. glasniku RS\", br. 36 od 7. maja 2009…)'); they are not gazette pages, and an editor has worked on "
    "them ('sprovodi' for 'provodi', 'svojih' for 'svoji'), so they are not the text. Compared word by word with 17285, "
    "every article 91/16 replaced, inserted or changed here (čl. 31, 73a–73k, 94, 123, 126, 145, 146, 148, 151a, 153, 155, "
    "156, 196, 207) reads the same, apart from that editing and the later changes of 16/23 and 27/24 (MH-440). The "
    "amending laws were read in their adopted texts only.",
    "How the amending laws were read. 91/16 čl. 1 replaces 'zemljišnoknjižnu kancelariju mjesno nadležnog suda' by 'organ "
    "nadležan za vođenje evidencije o stvarnim pravima' in čl. 31 'kao i u cijelom tekstu Zakona u odgovarajućem padežu': "
    "the act has the phrase in čl. 31 (with a space before the full stop, dropped with it), and in the dative in čl. 42 and "
    "čl. 132 st. 2 ('organu nadležnom za vođenje evidencije o stvarnim pravima', a case form the amending law does not "
    "print); 'zemljišno-knjižnim podacima' (čl. 105 st. 2) and 'zemljišno-knjižni … podaci' (čl. 173 st. 2) name the "
    "register's data, not the office, and are kept. 91/16 čl. 5 replaces čl. 126 st. 2, adds st. 3, deletes 'Stav 4.' and "
    "renumbers st. 3 as 4: read as the original st. 4 (the renunciation before any court or a consul, which the new st. 3 "
    "restates), so the article keeps five paragraphs. 91/16 čl. 2 numbers the new articles 73a, 73b, 73v, 73g, 73d, 73đ, "
    "73e, 73ž, 73z, 73i, 73j, 73k (Cyrillic alphabet order), 27/24 čl. 7 likewise 90a–90k; their section numbers (3a. "
    "in glava II; 3a., 3b., 3v., 3g. in glava III; 6a. in glava IV) are as printed. 16/23 čl. 1 removes the '(1)' of čl. "
    "151a and deletes its st. 2; čl. 2 deletes čl. 154 (recorded as '(brisano)'). 27/24 čl. 13 adds a st. 2 '(2) …' to "
    "čl. 122 without numbering its first paragraph, kept as printed. 27/24 čl. 16 adds a comma after čl. 151a tač. v) and "
    "a new tač. g) printed without a final full stop: the full stop that ended tač. v) now ends tač. g).",
    "Characters: the adopted text of 91/16 types 'lj' and 'nj' with a Cyrillic 'ј' in 36 places ('zemlјišnoknjižnu'); the "
    "inserted texts are written with the Latin 'j' (the lookups transliterate). The adopted text of 27/24 types a zero-width "
    "non-joiner inside 'd‌jeteta' and 'd‌jelimične' (six times), dropped in the act and before the lookups.",
    "Language as published: ijekavian, with the adopted text's typing slips kept (e.g. 'Republike Sepske' čl. 2 st. 2, "
    "'dostavo' čl. 13 st. 3, 'varaćanje' čl. 29 st. 1 and čl. 89 st. 2, 'duševo' čl. 44 st. 1, 'zahtvjev' čl. 137, "
    "'Srspke' čl. 142 st. 1, 'potvdu' čl. 209), and the ekavian 'gde' of 91/16 (čl. 73ž). Division titles 'I - OSNOVNE "
    "ODREDBE' … 'VI PRELAZNE I ZAVRŠNE ODREDBE' are recorded as 'part', the numbered titles ('1. Oduzimanje i vraćanje "
    "poslovne sposobnosti') as 'section', and the sub-titles '1.1.' … '1.7.' of glava IV as 'section' after their title "
    "('1. Raspravljanje zaostavštine / 1.1. Prethodne radnje'). The articles have no titles of their own. The .doc breaks "
    "five sentences with a hard line break (čl. 102 st. 1 t. a), g), d), đ), čl. 145 st. 2), joined as the Ministry's copy "
    "prints them. Articles whose paragraphs the source does not number have one paragraph each, except where a list "
    "follows its lead-in on the lines below.",
]

ACTS = [
    {
        "slug": "zakon-o-vanparnicnom-postupku",
        "strict": True,
        "title": "Zakon o vanparničnom postupku",
        "gazette": "Službeni glasnik Republike Srpske 36/09, 91/16, 16/23, 27/24",
        "published": {"issue": "36/09", "date": "2009-05-07",
                      "source": "act list of Službeni glasnik Republike Srpske 36/2009 on online.slglasnik.org (gazette_toc.py, MH-440)"},
        "base": {"act": "36/09", "url": ASSEMBLY + "Zakon_o_vanparnicnom_postupku_0.zip",
                 "file": "Zakon_o_vanparnicnom_postupku_0.zip"},
        "labels_from_gazette": True,
        "numbered_subtitles": True,   # "1.1. Prethodne radnje" … "1.7. …" under "1. Raspravljanje zaostavštine" (IV)
        "base_copy": "the Ministry of Justice of RS's Cyrillic copy of the law as adopted",
        "line_fixes": [("Broj: 01- 637/09 PREDSJEDNIK", None), ("Datum: 08. april 2009. godine NARODNE SKUPŠTINE", None),
                       ("Mr Igor Radojičić", None), ("47", None)],
        # sentences the .doc breaks with a hard line break inside čl. 102 st. 1 t. a), g), d), đ) and čl. 145 st. 2; the
        # Ministry's copy prints each on one line
        "join_lines": ["ime jednog roditelja, zanimanje, datum rođenja i", "zanimanje, prebivalište odnosno boravište",
                       "prebivalište odnosno boravište ostalih", "i posebno približna vrijednost",
                       "ostavinski predmet povjeriti notaru sa"],
        "gazette_pages": {
            "36/09": {"url": WAYBACK + MPR, "file": "MPR_zakon_o_vanparnicnom_postupku.pdf",
                      "start": "ЗАКОН\nО ВАНПАРНИЧНОМ ПОСТУПКУ", "end": "Број: 01- 637/09"},
        },
        "amendments": [
            {"act": "91/16", "url": ASSEMBLY + "Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20van%20postupku_la.zip",
             "file": "Zakon_o_izmj_i_dop_Zakona_o_van_postupku_la.zip", "end": "Broj: 02/1-021-1175/16"},
            {"act": "16/23", "url": ASSEMBLY + "Zak%20o%20izmj%20Zakona%20o%20vanparnicnom%20postupku_la.zip",
             "file": "Zak_o_izmj_Zakona_o_vanparnicnom_postupku_la.zip", "end": "Broj: 02/1-021-97/23"},
            # the adopted text types a zero-width non-joiner inside "d‌jeteta" / "d‌jelimične" (six times, a typesetting
            # mark that keeps "dj" from being read as "đ"); the act and the lookups read the word without it
            {"act": "27/24", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zakona_o_vanparnicnom_postupku_la.zip",
             "file": "lat_zakon_o_izmj_i_dop_zakona_o_vanparnicnom_postupku_la.zip", "end": "Broj:02/1-021-279/24",
             "gazette_wording_all": [("\u200c", "", 6)]},
        ],
        "corrections": [],
        "notes": NOTES,
        "recipe": "rs_noncontentious.py",
        "other_urls": [LIST + "zakon-o-vanparnicnom-postupku",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-vanparnicnom-postupku-0",
                       LIST + "zakon-o-izmjenama-zakona-o-vanparnicnom-postupku",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-vanparnicnom-postupku-1"],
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
