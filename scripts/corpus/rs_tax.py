#!/usr/bin/env python3
"""Ingests the RS tax laws (roadmap phase 4, tax sweep, stage 1; MH-289, the RS part left over from MH-73).

  python3 scripts/corpus/rs_tax.py [--offline] [--only SLUG] [--compare]

No official consolidated text of these laws exists on an official site (the gazette's e-RP database is paid), so each
act is built as the RS Zakon o radu is (labour.py, MH-256), by rs_education.build: the National Assembly's adopted
text (narodnaskupstinars.net, DOCX in a ZIP) is split, compared word by word with the gazette page of the original act
and corrected to its wording, and the amending laws are applied by amend.py from
scripts/corpus/amendments/rs-<slug>.json, every inserted text looked up in the amending law's adopted text and gazette
page.

The gazette pages are read from the Wayback Machine's copies of the PDFs the Ministry for European Integration and
International Cooperation (vladars.net, folder mper/PAO/Documents) and the Ministry of Finance (mf/Documents,
mf/PAO/PublishingImages) posted; vladars.net itself is unreachable from the runner. The Tax Administration of RS (poreskaupravars.org) posts gazette copies of these laws too, but as scans with
no text layer (JBIG2 images), which this recipe cannot read; they are listed in corpus/SOURCES.md.

  zakon-o-poreskom-postupku-republike-srpske  Zakon o poreskom postupku Republike Srpske 78/20, 37/22.
  zakon-o-porezu-na-dobit                     Zakon o porezu na dobit 94/15, 1/17, 58/19, 48/24, 114/25.

The Zakon o porezu na dohodak (60/15, its correction 5/16 and nine amending laws) is left for an issue of its own.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
# The Ministry for European Integration and International Cooperation (mper) posted gazette pages of laws; vladars.net
# is unreachable, so they are read from the Wayback Machine (timestamp, file name).
MPER = "https://web.archive.org/web/{}id_/https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/"

# The issue's masthead, printed inside the law's čl. 2/3 on the gazette page: from its first line to the end of the line
# listing the issue's bank accounts.
# The Ministry of Finance (mf) posted gazette pages of the profit and income tax laws (Wayback Machine).
MF = "https://web.archive.org/web/{}id_/http://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/"
MASTHEAD = ("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Жиро рачуни:")
# (article, adopted text, gazette text[, count]): the Assembly's adopted text of 78/20 differs from the gazette page in
# these words (typing slips, "u cilju"/"s ciljem", one wording in čl. 1); the text follows the gazette.
RS_GAZETTE_78_20 = [
    ("čl. 1", ", kao i drugi načini prestanka", " i drugi načini prestanka"),
    ("čl. 19", "elektronsom obliku", "elektronskom obliku"),
    ("čl. 23", "snimi preduzimenje radnje", "snimi preduzimanje radnje"),
    ("čl. 26", "osnovica utvđena", "osnovica utvrđena"),
    ("čl. 27", "5) metoda procentualne", "5) metod procentualne"),
    ("čl. 27", "6) metoda jedinica", "6) metod jedinica"),
    ("čl. 28", "Jedinstveni sistem uplatioca doprinosa", "Jedinstveni sistem uplatilaca doprinosa"),
    ("čl. 28", "druga dokumeta propisana", "druga dokumenta propisana"),
    ("čl. 36", "uprava uspostalja i vodi", "uprava uspostavlja i vodi"),
    ("čl. 36", "prijava za registaciju", "prijava za registraciju"),
    ("čl. 46", "svoj indentifikacioni broj", "svoj identifikacioni broj"),
    ("čl. 57", "obveznik ostujeti", "obveznik osujeti"),
    ("čl. 61", "isteka 30 dana dana od", "isteka 30 dana od"),
    ("čl. 71", "izuzumu iz predmeta", "izuzmu iz predmeta", 2),
    ("čl. 72", "u cilju njihove zapljene", "s ciljem njihove zapljene"),
    ("čl. 89", "15) preduzime i druge", "15) preduzme i druge"),
    ("čl. 101", "(3) U cilju sprovođenja", "(3) S ciljem sprovođenja"),
    ("čl. 105", "uprave zadršava izvršenje", "uprave zadržava izvršenje"),
    ("čl. 106", "(1) Drugostopeni", "(1) Drugostepeni"),
    ("čl. 112", "kaziniće se", "kazniće se", 2),
    # line breaks inside a paragraph in the DOCX (soft breaks); the gazette prints running text
    ("čl. 21", "pokreće,\ndopunjava", "pokreće, dopunjava"),
    ("čl. 43", "do visine\nvrijednosti", "do visine vrijednosti"),
    ("čl. 68", "i utvrđuju\nse u visini", "i utvrđuju se u visini"),
    ("čl. 110", "da uplatilac\ndoprinosa", "da uplatilac doprinosa"),
    ("čl. 120", "Poreske uprave,\nili utvrđena", "Poreske uprave, ili utvrđena"),
]

NOTES_ZPP = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text "
    "is the Zakon o poreskom postupku Republike Srpske as published in Službeni glasnik Republike Srpske 78/20 (5 August "
    "2020; in force on the eighth day after publication, čl. 125; it repealed the earlier law 102/11 … 44/16, čl. 124), "
    "with the Zakon o izmjenama i dopunama Zakona o poreskom postupku Republike Srpske (37/22, 28 April 2022; in force "
    "on the eighth day after publication, its čl. 5) applied by hand (MH-289), as recorded edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-poreskom-postupku-republike-srpske.json and rebuilt by "
    "scripts/corpus/rs_tax.py.",
    "Sources. The words are the National Assembly's adopted Latin text of each law (narodnaskupstinars.net, law pages "
    "'Zakon o poreskom postupku Republike Srpske', gazette 78/20, and 'Zakon o izmjenama i dopunama Zakona o poreskom "
    "postupku Republike Srpske', gazette 37/22; DOCX in a ZIP). The adopted text of 78/20 is numbered 02/1-021-577/20 "
    "and dated 22 July 2020; the gazette prints the law as 02/1-021-677/20 of the same date. The adopted text of 37/22 "
    "leaves its number blank ('Broj: 02/1-021- /22'); the gazette prints 02/1-021-405/22.",
    "Checked against the gazette pages: the pages of issue 78/20 and 37/22 (Cyrillic, text layer) that the Ministry for "
    "European Integration and International Cooperation posted (vladars.net, mper/PAO/Documents, 'Zakon o poreskom "
    "postupku broj 078 20 .pdf' and 'Izmjene zakona o poreskom postupku 037 22 .pdf'), read from the Wayback Machine's "
    "snapshots of 6 January 2026 (vladars.net does not answer the runner). After transliteration, ignoring "
    "whitespace, hyphens, case and punctuation, the adopted text of 78/20 differs from the gazette page in 20 places, "
    "each corrected to the gazette's wording (rs_tax.py RS_GAZETTE_78_20): typing slips ('elektronsom', 'preduzimenje', "
    "'utvđena', 'dokumeta', 'uspostalja', 'registaciju', 'indentifikacioni', 'ostujeti', 'izuzumu' twice, 'preduzime', "
    "'zadršava', 'Drugostopeni', 'kaziniće' twice), 'dana dana' in čl. 61 st. 1, 'metoda' for the gazette's 'metod' in "
    "čl. 27 st. 1 t. 5) and 6), 'uplatioca' for 'uplatilaca' in čl. 28 st. 3, 'u cilju' for 's ciljem' in čl. 72 st. 1 "
    "and čl. 101 st. 3, and ', kao i drugi načini' for ' i drugi načini' in čl. 1. After them the texts are the same "
    "word for word, every paragraph and item number and every article title included. Punctuation was not compared "
    "except where a correction changes it (čl. 1). The adopted text of 37/22 and its gazette page are the same word for "
    "word. 'python3 scripts/corpus/rs_tax.py --compare' prints every word difference, including extraction artefacts.",
    "The Tax Administration of RS (poreskaupravars.org) posts the same gazette pages of 78/20 and 37/22, as scans "
    "without a text layer ('Zakon-o-poreskom-postupku-78-20.pdf', 'Zakon-i-izmjenama-i-dopunama-zakona-o-poreskom-"
    "postupku-37-22.pdf', uploaded May 2026); they were not read. Its file 'broj 1-26 Zakon o izmjenama i dopunama' "
    "(May 2026), listed next to them, holds pages of Službeni glasnik 1/26 with the amending laws on the registration "
    "of business entities and on inspections, not an amendment of this law.",
    "Other amendments: the National Assembly's list of adopted laws (filters 'poreskom postupku' and 'poresk', checked "
    "2026-12-14) shows 78/20 and 37/22 and no later act amending this law; the Tax Administration's media library "
    "(WordPress API search 'postupk' and 'zakon') lists none either. In February 2026 the Ministry of Finance put a "
    "pre-draft of a new Zakon o poreskom postupku to public consultation (vladars.net, 'Prednacrt Zakona o poreskom "
    "postupku na uvidu javnosti'); it is not adopted as far as the Assembly's list shows. Laws of another title that "
    "amend this one, and decisions of the Constitutional Court of RS on it, were not searched for.",
    "How 37/22 was read: čl. 1 deletes čl. 14 st. 5, the last paragraph; čl. 2 replaces the title of čl. 38 ('Odjava "
    "obveznika doprinosa' becomes 'Odjava poreskog obveznika i obveznika doprinosa'); čl. 3 inserts 'glavnog duga po "
    "osnovu' after 'utvrđivanje i naplatu' in čl. 81 st. 2; čl. 4 inserts čl. 120a, which has no title. In čl. 120a the "
    "gazette prints '112/07 - П речишћени текст' (a stray space and capital); the adopted text's '112/07 – prečišćeni "
    "tekst' is kept.",
    "Kept as published: the article titles stand above 'Član N.' and are recorded as 'heading' (the title of čl. 34, "
    "wrapped after a comma in the DOCX, is joined: 'Poslovne jedinice, predstavništva, glavna mjesta poslovanja'); the "
    "chapter titles ('GLAVA I - OSNOVNE ODREDBE') as 'part' and the numbered sections of chapter VIII ('1. Redovna "
    "naplata poreskih obaveza') as 'section'. Five paragraphs that the DOCX breaks inside a sentence (čl. 21 st. 2, "
    "čl. 43 st. 1, čl. 68 st. 1, čl. 110 st. 1, čl. 120) are joined, as the gazette prints them. Articles whose "
    "paragraphs the source does not number have one paragraph each.",
]

# (article, adopted text, gazette text[, count]): the Assembly's adopted text of the Zakon o porezu na dobit 94/15
# differs from the gazette page in these words ("korištenje"/"korišćenje", "ovlašteni"/"ovlašćeni", "s"/"sa", the place
# of "se", two typing slips); the text follows the gazette.
RS_GAZETTE_94_15 = [
    ("čl. 2", "za korištenje novca", "za korišćenje novca"),
    ("čl. 4", "ovlašteni", "ovlašćeni"),
    ("čl. 4", "na tržišnoj osnovi", "na tržišnom osnovu", 2),
    ("čl. 7", "usklađivanja vrijedosti imovine", "usklađivanja vrijednosti imovine"),
    ("čl. 9", "u vezi s djelatnošću", "u vezi sa djelatnošću"),
    ("čl. 13", "rezervisanja se mogu odbiti", "rezervisanja mogu se odbiti"),
    ("čl. 13", "budu iskorištena", "budu iskorišćena"),
    ("čl. 14", "iznosu iskorištenog zajma", "iznosu iskorišćenog zajma"),
    ("čl. 19", "popust se priznaje", "popust priznaje se"),
    ("čl. 21", "u vezi s prodajom", "u vezi sa prodajom"),
    ("čl. 24", "godine se priznaju", "godine priznaju se"),
    ("čl. 25", "iskorištenih i neiskorištenih", "iskorišćenih i neiskorišćenih"),
    ("čl. 26", "da na korištenje", "da na korišćenje"),
    ("čl. 40", "svojine se ne priznaju", "svojine ne priznaju se"),
    ("čl. 41", "ima ovlaštenje da", "ima ovlašćenje da"),
    ("čl. 41", "bez ovlaštenja da", "bez ovlašćenja da"),
    ("čl. 41", "korištenje od pravnog lica", "korišćenje od pravnog lica"),
    ("čl. 43", "prava za korištenje", "prava za korišćenje"),
    ("čl. 43", "od iskorištavanja", "od iskorišćavanja"),
    ("čl. 46", "zajmovima korištenim", "zajmovima korišćenim"),
    ("čl. 58", "i udijela u dobiti", "i udjela u dobiti"),
    ("čl. 64", "Ovaj zakon se objavljuje", "Ovaj zakon objavljuje se"),
]

NOTES_DOBIT = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text "
    "is the Zakon o porezu na dobit as published in Službeni glasnik Republike Srpske 94/15 (16 November 2015; in force "
    "on 1 January 2016, čl. 64), with its four amending laws applied by hand (MH-289), as recorded edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-porezu-na-dobit.json and rebuilt by scripts/corpus/rs_tax.py: 1/17 (Zakon o "
    "izmjenama i dopunama Zakona o porezu na dobit, promulgated 5 January 2017, in force 1 January 2017 as its čl. 22 "
    "says), 58/19 (Zakon o izmjenama i dopunama …, 9 July 2019, in force on the eighth day after publication, its čl. 8 "
    "from 1 January 2019), 48/24 (Zakon o izmjeni i dopuni …, in force on the eighth day after publication) and 114/25 "
    "(Zakon o izmjenama i dopunama …, in force 1 January 2026). Each amending law cites the ones before it ('br. 94/15, "
    "1/17, 58/19 i 48/24').",
    "Sources. The words are the National Assembly's adopted texts (narodnaskupstinars.net, law pages 'Zakon o porezu na "
    "dobit', gazette 94/15, and the four amending laws; DOCX in a ZIP; the 1/17 file holds the law in Cyrillic and then "
    "in Latin, and the Latin text is read; the 58/19 file leaves its number blank). The gazette pages of 94/15 and 1/17 "
    "(vladars.net, mf/Documents, 'Закон о порезу на добит СГ 94-15.pdf' and 'Закон о измјенама и допунама Закона о "
    "порезу на добит, СГ 1-17.pdf') and of 58/19 (mf/PAO/PublishingImages, '… СГ РС 58_19.pdf'), posted by the Ministry "
    "of Finance with a text layer, are read from the Wayback Machine (snapshots of 4 March 2017 and 15 October 2019; "
    "vladars.net does not answer the runner).",
    "Checked against the 94/15 gazette page: after transliteration, ignoring whitespace, hyphens, case and punctuation, "
    "the adopted text differs from the gazette in the words below, corrected to the gazette's wording by 23 corrections "
    "(rs_tax.py RS_GAZETTE_94_15 and one for čl. 36): 'korištenje', 'iskorišten-', 'ovlašten-' where the gazette prints 'korišćenje', 'iskorišćen-', "
    "'ovlašćen-' (čl. 2, 4, 13, 14, 25, 26, 41, 43, 46), 'tržišnoj osnovi' for 'tržišnom osnovu' (čl. 4), 's' for 'sa' "
    "(čl. 9, 21), the place of 'se' (čl. 13, 19, 24, 36, 40, 64), 'vrijedosti' and 'udijela' (čl. 7, 58), and čl. 36, "
    "which the adopted text prints as two unnumbered sentences and the gazette as paragraphs '(1)' and '(2)'. The DOCX prints sections 1 and 2 of "
    "chapter III without their numbers and wraps the titles of sections 4 and 6; they are read as the gazette prints "
    "them ('1. Usklađivanje prihoda', '6. Transakcije između povezanih lica (Pravila o transfernim cijenama)'). After "
    "that the texts are the same word for word. 'python3 scripts/corpus/rs_tax.py --compare' prints every word "
    "difference.",
    "Checked against the gazette pages of 1/17 and 58/19: the adopted texts are compared with them word by word and "
    "differ in 'dodaje se' / 'dodaju se' (1/17 čl. 4 and 16), 'kapitani' and 'preske' (1/17 čl. 9) and 'dodaje riječ' / "
    "'dodaje se riječ' (58/19 čl. 2); the edits follow the gazette. Every text an edit inserts was also looked up with "
    "its punctuation, which found eight commas the 1/17 gazette prints differently from the adopted text (in its čl. 1, "
    "5, 6, 9, 10 and 13; e.g. 'u Republici Srpskoj, Federaciji BiH', 'osnovice, i to primjenom'); the edits follow the "
    "gazette (rs_tax.py, gazette_wording of 1/17). 48/24 and 114/25 were checked against their adopted texts only: the "
    "Tax Administration of RS posts their gazette pages ('Zakon.pdf' of June 2024, 'Dobit.pdf' of December 2025) as "
    "scans without a text layer, which were not read, and no other copy was found.",
    "How the amending laws were read. 1/17 čl. 12 replaces 'strano pravno lice' by 'nerezident' 'u odgovarajućem "
    "padežu' in čl. 37 st. 3 'kao i u cijelom tekstu Zakona': each case form of the phrase is replaced by the same case "
    "of 'nerezident' ('stranog pravnog lica' → 'nerezidenta', 'stranom pravnom licu' → 'nerezidentu', 'stranim pravnim "
    "licem' → 'nerezidentom', 'stranih pravnih lica' → 'nerezidenata', 'stranim pravnim licima' → 'nerezidentima'), 39 "
    "places in the text, and the titles of chapters V and VI ('OPOREZIVANjE NEREZIDENATA …', '… KOJE NEREZIDENT "
    "OSTVARI …'; the edit list counts a chapter title once for each of its articles). Only the words the law names are changed: a word that agreed with 'lice' is kept as printed (čl. 40 "
    "st. 1 'Nerezident koje obavlja', čl. 1 'nerezidenata koja ostvaruju'), and the definition čl. 2 t. 2 reads "
    "'nerezident je pravno lice koje ima sjedište u inostranstvu' next to the new definition of čl. 3a st. 2. The "
    "replacement is applied after the other edits of 1/17, since its čl. 14 replaces 'stranog pravnog lica' in čl. 43 "
    "st. 2 t. 3 by other words ('u pravnom licu'). 1/17 čl. 3 deletes čl. 7 t. 3) and renumbers t. 4)-7); čl. 4 and "
    "58/19 čl. 2 add the word 'i' and a new last point, and the list's closing full stop moves to the new point; čl. 11 "
    "deletes čl. 27 and 114/25 čl. 9 deletes čl. 23 (each kept as '(brisano)'); čl. 15 takes the number '(1)' off čl. "
    "44 st. 1 and deletes st. 2, so čl. 44 has one unnumbered paragraph. 58/19 čl. 8 replaces the title of section 4 "
    "('4. Umanjenje poreske osnovice za ulaganja u proizvodnju') and čl. 26; 58/19 čl. 4 and čl. 9 renumber the "
    "paragraphs of čl. 12a and čl. 37 after the new ones. 114/25 čl. 14 deletes čl. 46 t. 3) (the point 1/17 čl. 17 "
    "had reworded) and renumbers t. 4), added by 48/24, as t. 3); the point before it keeps the comma 48/24 put there. "
    "114/25 čl. 1 adds t. 9) and 10) to čl. 2 after a comma; the 'i' that ends t. 7) stays. Where an amending law "
    "words its own text in ijekavian forms the base text does not use ('dâ na korištenje' in the new čl. 26 st. 7, "
    "'tržišnoj osnovi' in the new čl. 4 st. 1 t. 4)), the amending law's words are kept.",
    "Other amendments: the National Assembly's list of adopted laws (filters 'porezu na dobit' and 'porez', checked "
    "2026-12-14) shows these four amending laws and no later one; 94/15 repealed the earlier Zakon o porezu na dobit "
    "(91/06 …). Laws of another title that amend this one, and decisions of the Constitutional Court of RS on it, were "
    "not searched for.",
    "Kept as published: chapter titles ('GLAVA III - PORESKA OSNOVICA') are recorded as 'part' and the numbered "
    "sections of chapter III as 'section'; the articles have no titles. 'OPOREZIVANjE' and 'OTKLANjANjE' are spelled "
    "with 'nj' as in the adopted text. Articles whose paragraphs the source does not number have one paragraph each.",
]

ACTS = [
    {
        "slug": "zakon-o-poreskom-postupku-republike-srpske",
        "title": "Zakon o poreskom postupku Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 78/20, 37/22",
        "published": {"issue": "78/20", "date": "2020-08-05",
                      "source": "the masthead of Službeni glasnik Republike Srpske 78/20 on its gazette page ('Сриједа, "
                                "5. август 2020. године')"},
        "base": {"act": "78/20", "url": ASSEMBLY + "Pr%20zak%20o%20poreskom%20posupku%20RS%20-%20lat_la.zip",
                 "file": "Pr_zak_o_poreskom_posupku_RS_-_lat_la.zip"},
        "title_above": True,
        # The title of čl. 34 is wrapped after a comma, which titles_above reads as the end of čl. 33.
        "line_fixes": [("Poslovne jedinice, predstavništva,", "Poslovne jedinice, predstavništva, glavna mjesta poslovanja"),
                       ("glavna mjesta poslovanja", None)],
        "gazette_pages": {
            "78/20": {"url": MPER.format("20260106203721") + "Zakon%20o%20poreskom%20postupku%20broj%20078%2020%20.pdf",
                      "file": "Zakon_o_poreskom_postupku_broj_078_20.pdf",
                      "start": "ЗАКОН\nО ПОРЕСКОМ ПОСТУПКУ РЕПУБЛИКЕ СРПСКЕ", "end": "Број: 02/1-021-677/20",
                      "drop": [MASTHEAD]},
            "37/22": {"url": MPER.format("20260106203706") + "Izmjene%20zakona%20o%20poreskom%20postupku%20037%2022%20.pdf",
                      "file": "Izmjene_zakona_o_poreskom_postupku_037_22.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ПОРЕСКОМ", "end": "Број: 02/1-021-405/22"},
        },
        "amendments": [
            {"act": "37/22", "url": ASSEMBLY + "lat%20Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20poreskom%20postupku%20RS_la.zip",
             "file": "lat_Zakon_o_izmj_i_dop_Zakona_o_poreskom_postupku_RS_la.zip", "end": "Broj: 02/1-021- /22",
             "compare": True},
        ],
        "corrections": [{"op": "replace", "article": c[0], "old": c[1], "new": c[2], "count": (c[3:] or (1,))[0]}
                        for c in RS_GAZETTE_78_20],
        "notes": NOTES_ZPP,
        "recipe": "rs_tax.py",
        "other_urls": [
            "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=poreskom%20postupku",
            "https://poreskaupravars.org/wp-content/uploads/2026/05/Zakon-o-poreskom-postupku-78-20.pdf",
            "https://poreskaupravars.org/wp-content/uploads/2026/05/Zakon-i-izmjenama-i-dopunama-zakona-o-poreskom-postupku-37-22.pdf",
        ],
    },
    {
        "slug": "zakon-o-porezu-na-dobit",
        "title": "Zakon o porezu na dobit",
        "gazette": "Službeni glasnik Republike Srpske 94/15, 1/17, 58/19, 48/24, 114/25",
        "published": {"issue": "94/15", "date": "2015-11-16",
                      "source": "the masthead of Službeni glasnik Republike Srpske 94/15 on its gazette page ('Понедјељак, "
                                "16. новембар 2015. године')"},
        "base": {"act": "94/15", "url": ASSEMBLY + "Zakon_o_porezu_na_dobit_8.zip", "file": "Zakon_o_porezu_na_dobit_8.zip"},
        # The DOCX prints sections 1 and 2 of chapter III without their numbers (Word list numbering) and wraps the titles
        # of sections 4 and 6 over two lines; the gazette prints "1. Усклађивање прихода", … on one line each.
        "line_fixes": [("Usklađivanje prihoda", "1. Usklađivanje prihoda"),
                       ("Usklađivanje rashoda", "2. Usklađivanje rashoda"),
                       ("4. Umanjenje poreske osnovice za ulaganje u proizvodnju i",
                        "4. Umanjenje poreske osnovice za ulaganje u proizvodnju i zapošljavanje"),
                       ("zapošljavanje", None),
                       ("6. Transakcije između povezanih lica",
                        "6. Transakcije između povezanih lica (Pravila o transfernim cijenama)"),
                       ("(Pravila o transfernim cijenama)", None)],
        "gazette_pages": {
            "94/15": {"url": MF.format("20170304192247") + "Documents/%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D0%BF%D0%BE"
                                                           "%D1%80%D0%B5%D0%B7%D1%83%20%D0%BD%D0%B0%20%D0%B4%D0%BE%D0%B1%D0%B8"
                                                           "%D1%82%20%D0%A1%D0%93%2094-15.pdf",
                      "file": "Zakon_o_porezu_na_dobit_SG_94-15.pdf",
                      "start": "ЗАКОН\nО ПОРЕЗУ НА ДОБИТ", "end": "Број: 02/1-021-1317/15",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Hypo-Alpe-Adria Bank")]},
            "1/17": {"url": MF.format("20170304192252") + "Documents/%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D0%B8%D0%B7"
                                                          "%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%B8%20%D0%B4%D0%BE"
                                                          "%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD"
                                                          "%D0%B0%20%D0%BE%20%D0%BF%D0%BE%D1%80%D0%B5%D0%B7%D1%83%20%D0%BD%D0%B0"
                                                          "%20%D0%B4%D0%BE%D0%B1%D0%B8%D1%82,%20%D0%A1%D0%93%201-17.pdf",
                     "file": "Zakon_o_izmjenama_i_dopunama_Zakona_o_porezu_na_dobit_SG_1-17.pdf",
                     "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ПОРЕЗУ НА", "end": "Број: 02/1-021-1575/16"},
            "58/19": {"url": MF.format("20191015184615") + "PAO/PublishingImages/Pages/default/%D0%97%D0%B0%D0%BA%D0%BE%D0%BD"
                                                           "%20%D0%BE%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0"
                                                           "%20%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%97"
                                                           "%D0%B0%D0%BA%D0%BE%D0%BD%D0%B0%20%D0%BE%20%D0%BF%D0%BE%D1%80%D0%B5%D0"
                                                           "%B7%D1%83%20%D0%BD%D0%B0%20%D0%B4%D0%BE%D0%B1%D0%B8%D1%82%20%D0%A1%D0"
                                                           "%93%20%D0%A0%D0%A1%2058_19.pdf",
                      "file": "Zakon_o_izmjenama_i_dopunama_Zakona_o_porezu_na_dobit_SG_RS_58_19.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О\nПОРЕЗУ НА ДОБИТ", "end": "Број: 02/1-021-644/19"},
        },
        "amendments": [
            {"act": "1/17", "url": ASSEMBLY + "Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20porezu%20na%20dobit_la.zip",
             "file": "Zakon_o_izmj_i_dop_Zakona_o_porezu_na_dobit_la.zip", "end": "Broj: 02/1-021-1575/16", "compare": True,
             # the file holds the law in Cyrillic and then in Latin; the Latin text is read
             "start": "ZAKON\nO IZMJENAMA I DOPUNAMA ZAKONA O POREZU NA DOBIT",
             "gazette_wording": [("„zaliha“ dodaje se riječ", "„zaliha“ dodaju se riječ"),
                                 ("(3) Kapitani dobici", "(3) Kapitalni dobici"),
                                 ("utvrđivanja preske osnovice, ukoliko", "utvrđivanja poreske osnovice ukoliko"),
                                 # commas the gazette prints and the adopted text does not, or the reverse
                                 ("u Republici Srpskoj Federaciji BiH", "u Republici Srpskoj, Federaciji BiH"),
                                 ("iz izvora u Republici Srpskoj i\n5)", "iz izvora u Republici Srpskoj, i\n5)"),
                                 ("osnovice i to primjenom proporcionalne", "osnovice, i to primjenom proporcionalne"),
                                 ("osnovice i to primjenom degresivne", "osnovice, i to primjenom degresivne"),
                                 ("iz stava 3. ovog člana rashodi koji", "iz stava 3. ovog člana, rashodi koji"),
                                 ("nematerijalna sredstva osim gudvila (engl. goodwill) čiji",
                                  "nematerijalna sredstva, osim gudvila (engl. goodwill), čiji"),
                                 ("tekućeg poreskog perioda, umanjuje", "tekućeg poreskog perioda umanjuje"),
                                 ("(2) Izuzetno, od stava 1. ovog člana godišnja", "(2) Izuzetno od stava 1. ovog člana, godišnja"),
                                 ("Poslije stava 1. dodaje se novi st. 2. i 3.", "Poslije stava 1. dodaju se novi st. 2. i 3.")]},
            {"act": "58/19", "url": ASSEMBLY + "Zak%20izmj%20dop%20Zak%20porezu%20na%20dobit_la.zip",
             "file": "Zak_izmj_dop_Zak_porezu_na_dobit_la.zip", "end": "Broj:02/1-021- /19", "compare": True,
             "gazette_wording": [("tačka se briše i dodaje riječ", "tačka se briše i dodaje se riječ")]},
            # No text copy of the 48/24 and 114/25 gazette pages was found (the Tax Administration's are scans).
            {"act": "48/24", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zakona_o_porezu_na_dobit_hp_la.zip",
             "file": "lat_zakon_o_izmj_i_dop_zakona_o_porezu_na_dobit_hp_la.zip", "end": "Broj: 02/1-021-573/24"},
            {"act": "114/25", "url": ASSEMBLY + "la/Zak%20o%20izmj%20i%20dop%20Zak%20o%20porezu%20na%20dobit.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_porezu_na_dobit.zip", "end": "Broj: 02/1-021-1632/25"},
        ],
        "corrections": [{"op": "replace", "article": c[0], "old": c[1], "new": c[2], "count": (c[3:] or (1,))[0]}
                        for c in RS_GAZETTE_94_15]
                       # čl. 36: the adopted text prints two unnumbered sentences ("se plaća"), the gazette two paragraphs
                       + [{"op": "replace_article", "article": "čl. 36", "expect": "Porez na dobit se plaća po stopi",
                           "paragraphs": ["(1) Porez na dobit plaća se po stopi od 10% na poresku osnovicu za tu poresku godinu.",
                                          "(2) Porez po odbitku utvrđuje se po stopi i na način koji je propisan odredbama u "
                                          "glavi VI ovog zakona."]}],
        "notes": NOTES_DOBIT,
        "recipe": "rs_tax.py",
        "other_urls": [
            "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=porezu%20na%20dobit",
            "https://poreskaupravars.org/wp-content/uploads/2024/06/Zakon.pdf",
            "https://poreskaupravars.org/wp-content/uploads/2025/12/Dobit.pdf",
        ],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="build one act")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    for act in ACTS:
        if not args.only or act["slug"] == args.only:
            rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
