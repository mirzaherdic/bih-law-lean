#!/usr/bin/env python3
"""Ingests the RS tax laws (roadmap phase 4, tax sweep, stage 1; MH-289, the RS part left over from MH-73; MH-292).

  python3 scripts/corpus/rs_tax.py [--offline] [--only SLUG] [--compare]

No official consolidated text of these laws exists on an official site (the gazette's e-RP database is paid), so each
act is built as the RS Zakon o radu is (labour.py, MH-256), by rs_education.build: the National Assembly's adopted
text (narodnaskupstinars.net, DOCX in a ZIP) is split, compared word by word with the gazette page of the original act,
then with case and punctuation too ("strict", MH-362), and corrected to its wording, and the amending laws are applied by amend.py from
scripts/corpus/amendments/rs-<slug>.json, every inserted text looked up in the amending law's adopted text and gazette
page.

The gazette pages are read from the Wayback Machine's copies of the PDFs the Ministry for European Integration and
International Cooperation (vladars.net, folder mper/PAO/Documents) and the Ministry of Finance (mf/Documents,
mf/PAO/PublishingImages) posted; vladars.net itself is unreachable from the runner. The Tax Administration of RS (poreskaupravars.org) posts gazette copies of these laws too, but as scans with
no text layer (JBIG2 images), which this recipe cannot read; they are listed in corpus/sources/rs.md.

  zakon-o-poreskom-postupku-republike-srpske  Zakon o poreskom postupku Republike Srpske 78/20, 37/22.
  zakon-o-porezu-na-dobit                     Zakon o porezu na dobit 94/15, 1/17, 58/19, 48/24, 114/25.
  zakon-o-porezu-na-dohodak                   Zakon o porezu na dohodak 60/15, ispravka 5/16, 66/18, 105/19, 123/20,
                                              49/21, 119/21, 56/22, 112/23, 110/24, 114/25 (MH-292).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.
"""
import argparse
import sys
import urllib.parse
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

# (article, adopted text, gazette text): the strict comparison with the gazette page of 78/20 (case and the marks
# . , ; : ( ) /, rs_education.strict_words; MH-362) found these differences, which the word comparison let through;
# the text follows the gazette.
RS_STRICT_78_20 = [
    ('čl. 4', 'uprava, ako', 'uprava ako'),
    ('čl. 4', 'obaveznika, ako', 'obaveznika ako'),
    ('čl. 10', 'rukovodi direktor koga', 'rukovodi direktor, koga'),
    ('čl. 14', 'organu, obavještava', 'organu obavještava'),
    ('čl. 28', 'registraciju, ako', 'registraciju ako'),
    ('čl. 28', 'aktom, ako', 'aktom ako'),
    ('čl. 30', 'lica, ako', 'lica ako'),
    ('čl. 31', 'društava, ako', 'društava ako'),
    ('čl. 35', 'dužnosti, ako', 'dužnosti ako'),
    ('čl. 37', 'doprinosa, ako', 'doprinosa ako'),
    ('čl. 44', 'obveznika, ako', 'obveznika ako'),
    ('čl. 44', 'lica, ako', 'lica ako'),
    ('čl. 44', 'naplate, ako', 'naplate ako'),
    ('čl. 46', 'pečata, ako', 'pečata ako'),
    ('čl. 58', 'imovine, ako', 'imovine ako'),
    ('čl. 62', 'organa, ako', 'organa ako'),
    ('čl. 90', 'uprave, ako', 'uprave ako'),
    ('čl. 94', 'obveznika, ako', 'obveznika ako'),
    ('čl. 95', 'da, ako', 'da ako'),
    ('čl. 96', 'obveznika, ako', 'obveznika ako'),
    ('čl. 100', 'kontrolu, ako', 'kontrolu ako'),
    ('čl. 100', 'vrijeme, ako', 'vrijeme ako'),
    ('čl. 101', 'kontrole, ako', 'kontrole ako'),
    ('čl. 106', 'organ, povodom', 'organ povodom'),
    ('čl. 112', 'pravno lice ili drugi subjekt, ako:\n1) se', 'pravno lice ili drugi subjekt ako:\n1) se'),
    ('čl. 112', 'pravno lice ili drugi subjekt, ako:\n1) ne', 'pravno lice ili drugi subjekt ako:\n1) ne'),
    ('čl. 116', 'banka, ako', 'banka ako'),
    ('čl. 117', 'lice, ako', 'lice ako'),
    ('čl. 118', 'lica, ako', 'lica ako'),
    ('čl. 120', 'određeni Zakonom koji', 'određeni zakonom koji'),
    ('čl. 122', 'zakona, ako', 'zakona ako'),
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
    "word for word, every paragraph and item number and every article title included. Then compared again keeping case "
    "and the marks . , ; : ( ) / (rs_education option 'strict', MH-362): 31 more differences, each corrected to the "
    "gazette's wording (rs_tax.py RS_STRICT_78_20): 29 commas the gazette leaves out (most before 'ako': 'Poreska uprava, "
    "ako' → 'Poreska uprava ako'), one it adds (čl. 10 st. 4 'direktor, koga') and 'Zakonom' → 'zakonom' (čl. 120). "
    "After them the texts are the same token for token, case and these marks included. The adopted text of 37/22 and its gazette page are the same word for "
    "word, and, compared again keeping case and the marks . , ; : ( ) / (rs_education option 'strict' for amending laws, "
    "MH-372), differ only in the full stop the gazette prints after the quoted new title of čl. 38 (37/22 čl. 2), written "
    "as the gazette prints it; every inserted text was found in the gazette page with its case too. 'python3 scripts/corpus/rs_tax.py --compare' prints every word difference, including extraction artefacts.",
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

# (article, adopted text, gazette text): the strict comparison with the gazette page of 94/15 (case and the marks
# . , ; : ( ) /, rs_education.strict_words; MH-362) found these differences, which the word comparison let through;
# the text follows the gazette.
RS_STRICT_94_15 = [
    ('čl. 12', 'ovog člana amortizacija', 'ovog člana, amortizacija'),
    ('čl. 25', 'Republici Srpskoj uzimaju', 'Republici Srpskoj, uzimaju'),
    ('čl. 30', 'u oporezivanju u', 'u oporezivanju, u'),
    ('čl. 30', 'ovog člana postoji', 'ovog člana, postoji'),
    ('čl. 32', 'ruke“, ukoliko', 'ruke“ ukoliko'),
    ('čl. 33', 'ruke“, može', 'ruke“ može'),
    ('čl. 34', 'ministar, dužan', 'ministar dužan'),
    ('čl. 42', 'poslovanja, dužan', 'poslovanja dužan'),
    ('čl. 50', 'drugo lice odbija', 'drugo lice, odbija'),
    ('čl. 51', 'na dobit u', 'na dobit, u'),
    ('čl. 51', 'ovog člana ne', 'ovog člana, ne'),
    ('čl. 52', 'odbitku, ugovorili', 'odbitku ugovorili'),
    ('čl. 52', 'oporezivanja, potrebne', 'oporezivanja potrebne'),
    ('čl. 54', 'dobiti, ukoliko', 'dobiti ukoliko'),
    ('čl. 58', 'lice, ako', 'lice ako'),
    ('čl. 61', 'će, u', 'će u'),
    ('čl. 61', 'zakona, donijeti', 'zakona donijeti'),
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
    "that the texts are the same word for word. Then compared again keeping case and the marks . , ; : ( ) / "
    "(rs_education option 'strict', MH-362; the PDF's 'ﬁ' ligature read as 'fi'): 17 more differences, all commas, each "
    "corrected to the gazette's wording (rs_tax.py RS_STRICT_94_15; 8 the gazette adds, e.g. čl. 30 st. 2 and čl. 51 st. 2 "
    "'…, u smislu stava 1. ovog člana, …', 9 it leaves out, e.g. čl. 61 'Ministar će u roku od 90 dana … donijeti'). After "
    "them the texts are the same token for token. 'python3 scripts/corpus/rs_tax.py --compare' prints every word "
    "difference.",
    "Checked against the gazette pages of 1/17 and 58/19: the adopted texts are compared with them word by word and "
    "differ in 'dodaje se' / 'dodaju se' (1/17 čl. 4 and 16), 'kapitani' and 'preske' (1/17 čl. 9) and 'dodaje riječ' / "
    "'dodaje se riječ' (58/19 čl. 2); the edits follow the gazette. Every text an edit inserts was also looked up with "
    "its punctuation, which found eight commas the 1/17 gazette prints differently from the adopted text (in its čl. 1, "
    "5, 6, 9, 10 and 13; e.g. 'u Republici Srpskoj, Federaciji BiH', 'osnovice, i to primjenom'); the edits follow the "
    "gazette (rs_tax.py, gazette_wording of 1/17). Compared again keeping case and the marks . , ; : ( ) / (rs_education "
    "option 'strict' for amending laws, MH-372), the amending laws' own wording differs in the gazette's house style, "
    "each written as the gazette prints it (gazette_wording, gazette_wording_all): a full stop after the quotation mark "
    "that closes a quoted text ('… godini.”.', 1/17 14 times, 58/19 5 times), a comma before 'koji/koja glasi (glase)' "
    "after the number of a new paragraph, point or article (1/17 7 times, 58/19 4 times), a colon after 'riječima' and a "
    "comma before 'koji stupa na snagu' (58/19 čl. 2 and 13). One difference is in inserted text: the new čl. 52 st. 2 "
    "(1/17 čl. 19) reads 'dužan je da pribavi potvrdu o rezidetnosti' in the gazette, where the adopted text has "
    "'Potvrdu'; the text follows the gazette (lower case; 'rezidetnosti' as both print it). Every other inserted text was "
    "found in the gazette pages with its case. 48/24 and 114/25 were checked against their adopted texts only: the "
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

# (article, adopted text, gazette text[, count]): the Assembly's adopted text of the Zakon o porezu na dohodak 60/15 (a
# .doc saved after adoption, file name "Prijedlog_zakona_…") differs from the gazette page in these words; the text
# follows the gazette.
RS_GAZETTE_60_15 = [
    ("čl. 1", "Ovim zakonom uređuje se oporezivanje", "Ovim zakonom uređuju se oporezivanje"),
    ("čl. 4", "skladu sa posebni odredbama", "skladu sa posebnim odredbama"),
    ("čl. 5", "poreski period se računa prema", "poreski period računa se prema"),
    ("čl. 6", "ovog zakona, je fizičko lice", "ovog zakona, jeste fizičko lice"),
    ("čl. 6", "efektivna ekonomska veze sa", "efektivna ekonomska veza sa"),
    ("čl. 6", "ili vanbračna zajednice sa", "ili vanbračna zajednica sa"),
    ("čl. 6", "u svakom trenutnku ukoliko", "u svakom trenutku ukoliko"),
    ("čl. 6", "koja nije namjenjena za", "koja nije namijenjena za"),
    ("čl. 6", "njegov zahtjev, u kojem slučaju je obavezan", "njegov zahtjev i tada je obavezan"),
    ("čl. 6", "preduzećima BiH koje se nalaze", "preduzećima BiH koji se nalaze"),
    ("čl. 8", "radnog odnosa isplaćene do minimalnog", "radnog odnosa isplaćenu do minimalnog"),
    ("čl. 8", "3) nadoknadu trošova iz", "3) nadoknadu troškova iz"),
    ("čl. 8", "stava 1. tačke 5) ovog", "stava 1. tačka 5) ovog"),
    ("čl. 8", "14) prihodi od prodaje", "14) prihode od prodaje"),
    ("čl. 8", "pokretnih stvari korištenih u", "pokretnih stvari korišćenih u"),
    ("čl. 10", "jedinica likalne samouprave", "jedinica lokalne samouprave"),
    ("čl. 10", "osnovice iz st. 1. i 2. t", "osnovice iz stava 1. i stava 2. t"),
    ("čl. 10", "kojim se propisuje postupak i", "kojim se propisuju postupak i"),
    ("čl. 11", "4) korištenje službenog vozila", "4) korišćenje službenog vozila"),
    ("čl. 12", "Doprinosi plaćaeni u skladu", "Doprinosi plaćeni u skladu"),
    ("čl. 12", "se kao razhodi prilikom", "se kao rashodi prilikom"),
    ("čl. 14", "samostalne djelatnosti ostvaren u", "samostalne djelatnosti nije ostvaren u"),
    ("čl. 17", "toplog obroka, nadoknadu putnih troškova", "toplog obroka, nadoknada putnih troškova"),
    ("čl. 17", "čemu se sačinjava zapisnik i", "čemu se sačinjavaju zapisnik i"),
    ("čl. 17", "povezanih lica i\n7) donacije", "povezanih lica,\n7) donacije"),
    ("čl. 17", "8) i svi drugi", "8) svi drugi"),
    ("čl. 18", "kao rashod mortizacija stalnih", "kao rashod amortizacija stalnih"),
    ("čl. 18", "rashodi amortizacije sredstva sa kojima", "rashodi amortizacije sredstava sa kojima"),
    ("čl. 18", "nadležnog organa, s kojima se", "nadležnog organa, kojima se"),
    ("čl. 18", "obavezno se sačinjava zapisnik i", "obavezno se sačinjavaju zapisnik i"),
    ("čl. 19", "se rashodi koji je imalo", "se rashodi koje je imalo"),
    ("čl. 20", "odnosno gubitak se može prenijeti", "odnosno gubitak može se prenijeti"),
    ("čl. 21", "ovog zakona, je fizičko lice", "ovog zakona, jeste fizičko lice"),
    ("čl. 21", "svaki od slijedećih uslova", "svaki od sljedećih uslova"),
    ("čl. 25", "fizičko lice po prvi put", "fizičko lice prvi put"),
    ("čl. 27", "na obračunskoj osnovi;", "na obračunskom osnovu;"),
    ("čl. 27", "Princip prostog knjigovodsva (princip", "Princip prostog knjigovodstva (princip"),
    ("čl. 27", "kojim se propisuje sadržaj i", "kojim se propisuju sadržaj i"),
    ("čl. 27", "knjiga i evidecija, kao i", "knjiga i evidencija, kao i"),
    ("čl. 29", "po sljedećim osnovama:", "po sljedećim osnovima:", 3),
    ("čl. 33", "dao na korištenje društvu", "dao na korišćenje društvu"),
    ("čl. 33", "ovog člana se uključuje u dohodak", "ovog člana uključuje se u dohodak"),
    ("čl. 34", "cijenom zakupa se smatra ugovorena", "cijenom zakupa smatra se ugovorena"),
    ("čl. 36", "nabavne vrijednosti, kojeg obveznik", "nabavne vrijednosti, koji obveznik"),
    ("čl. 39", "nabavnom cijenom se smatra cijena po", "nabavnom cijenom smatra se cijena po"),
    ("čl. 39", "iz člana 37. ovog zakona", "iz člana 36. ovog zakona"),
    ("čl. 39", "u kojoj je to pravo", "u kojoj su to pravo"),
    ("čl. 39", "ili imovina stečena, a koju", "ili imovina stečeni, a koju"),
    ("čl. 39", "dokumentuje odgovarajućem izvještajem", "dokumentuje odgovarajućim izvještajem"),
    ("čl. 39", "nabavnom cijenom se smatra njihova", "nabavnom cijenom smatra se njihova"),
    ("čl. 40", "neto dobitak se dodaje na", "neto dobitak dodaje se na"),
    ("čl. 41", "kapitalni gubitak se oduzima od", "kapitalni gubitak oduzima se od"),
    ("čl. 45", "Kvalifikovani investitor je obavezan prijaviti", "Kvalifikovani investitor obavezan je prijaviti"),
    ("čl. 46", "6. stav 3. i člana", "6. stav 2. i člana", 3),
    ("čl. 46", "kojima se uređuje poreski postupak", "kojima se uređuju poreski postupak"),
    ("čl. 47", "6. stav 3. i člana", "6. stav 2. i člana"),
    ("čl. 47", "Izuzetno od stav 1. tačka", "Izuzetno od stava 1. tačka"),
    ("čl. 47", "kvalifikovani investitor je dužan prijaviti", "kvalifikovani investitor dužan je prijaviti"),
    ("čl. 47", "t. 1, 2. i 3. ovog člana", "t. 1, 3. i 4. ovog člana"),
    ("čl. 48", "Kvalifikovani investitor je dužan da otvori", "Kvalifikovani investitor dužan je da otvori"),
    ("čl. 52", "i delegata, prevodioca, estradnih", "i delegata, prevodilaca, estradnih"),
    ("čl. 54", "sa tržinom cijenompruženih dobara", "sa tržišnom cijenom pruženih dobara"),
    ("čl. 54", "(5) Posebne veze iz stava", "(5) Posebnim vezama iz stava"),
    ("čl. 55", "poreskih propisa primjeniće se", "poreskih propisa primijeniće se"),
    ("čl. 59", "člana 52. stav 1. tačka 8", "člana 52. tačka 8"),
    ("čl. 60", "podnese Poreskoj uprave poresku", "podnese Poreskoj upravi poresku"),
    ("čl. 60", "Zaposleni za koje poslodavac plaća", "Zaposleni za koga poslodavac plaća"),
    ("čl. 61", "poreza po odbitu ne obračuna", "poreza po odbitku ne obračuna"),
    ("čl. 63", "kojim se propisuje oblik i", "kojim se propisuju oblik i"),
    ("čl. 64", "prihoda, izuzev nerezidenata iz člana", "prihoda, izuzev nerezidenta iz člana"),
    ("čl. 64", "Dohodak iz stanih izvora", "Dohodak iz stranih izvora"),
    ("čl. 66", "odnosno organizacija koja ima", "odnosno organizacije koja ima"),
    ("čl. 67", "u inostranstvu se umanjuje od poreza", "u inostranstvu umanjuje se od poreza"),
    ("čl. 71", "Ministar finansija će u roku", "Ministar finansija u roku"),
    ("čl. 71", "ovog zakona donijeti:", "ovog zakona donijeće:"),
    ("čl. 71", "na oporezivanje svjetskog dohotka (član 46", "na oporezivanje dohotka iz stranih izvora (član 46"),
    ("čl. 72", "iz člana 70. ovog zakona", "iz člana 71. ovog zakona"),
]

# (article, adopted text, gazette text): the strict comparison with the gazette page of 60/15 (case and the marks
# . , ; : ( ) /, rs_education.strict_words; MH-362) found these differences, which the word comparison let through;
# the text follows the gazette.
RS_STRICT_60_15 = [
    ('čl. 6', 'člana, prestaje', 'člana prestaje'),
    ('čl. 8', 'poslovne banke\n13', 'poslovne banke,\n13'),
    ('čl. 9', 'organizacija, oslobođeni', 'organizacija oslobođeni'),
    ('čl. 9', 'država, za', 'država za'),
    ('čl. 10', 'stambenog pitanja i', 'stambenog pitanja, i'),
    ('čl. 10', 'iz Budžeta Republike', 'iz budžeta Republike'),
    ('čl. 10', 'zakona, godišnje', 'zakona godišnje'),
    ('čl. 10', ': Ministar)', ': ministar)'),
    ('čl. 14', ', inžEnjeri,', ', inženjeri,'),
    ('čl. 14', 'gotovom novcu već', 'gotovom novcu, već'),
    ('čl. 14', 'člana, predstavlja', 'člana predstavlja'),
    ('čl. 17', 'poreskoj godini 4', 'poreskoj godini, 4'),
    ('čl. 17', 'nadležnog organa o', 'nadležnog organa, o'),
    ('čl. 18', 'sredstva, i', 'sredstva i'),
    ('čl. 18', 'Republici Srpskoj mogu', 'Republici Srpskoj, mogu'),
    ('čl. 18', 'katastrofa, popisom', 'katastrofa popisom'),
    ('čl. 19', 'člana, utvrđuje', 'člana utvrđuje'),
    ('čl. 19', 'svoj rad kao', 'svoj rad, kao'),
    ('čl. 19', 'člana, ulaze', 'člana ulaze'),
    ('čl. 25', 'zahtjevu, iz', 'zahtjevu iz'),
    ('čl. 26', 'opoziva, mali', 'opoziva mali'),
    ('čl. 27', 'donosi Pravilnik kojim', 'donosi pravilnik kojim'),
    ('čl. 30', 'donosi Pravilnik kojim', 'donosi pravilnik kojim'),
    ('čl. 33', 'odnosno, ortačkoj', 'odnosno ortačkoj'),
    ('čl. 33', 'iznos kamate, ako je', 'iznos kamate ako je'),
    ('čl. 33', 'razliku kamate, ako je', 'razliku kamate ako je'),
    ('čl. 34', 'člana, cijenom', 'člana cijenom'),
    ('čl. 38', 'pravo, prodajnom', 'pravo prodajnom'),
    ('čl. 39', 'izgradio, nabavnom', 'izgradio nabavnom'),
    ('čl. 39', 'člana, smatra', 'člana smatra'),
    ('čl. 39', 'izgradnji, nabavnu', 'izgradnji nabavnu'),
    ('čl. 39', 'člana, čini', 'člana čini'),
    ('čl. 39', 'berzi, smatra', 'berzi smatra'),
    ('čl. 40', 'obveznika, nabavljena', 'obveznika nabavljena'),
    ('čl. 40', 'obveznika, ukoliko', 'obveznika ukoliko'),
    ('čl. 42', 'investitoru, isplaćen', 'investitoru isplaćen'),
    ('čl. 43', 'privredna društva kao', 'privredna društva, kao'),
    ('čl. 43', 'Republika Srpska izuzev', 'Republika Srpska, izuzev'),
    ('čl. 44', 'apsolutnom iznosu i', 'apsolutnom iznosu, i'),
    ('čl. 44', '000.000 KM, godišnji porez iznosi 250', '000.000 KM godišnji porez iznosi 250'),
    ('čl. 44', '000 KM\n3', '000 KM,\n3'),
    ('čl. 44', '000 KM\n4', '000 KM,\n4'),
    ('čl. 44', '000 KM\n5', '000 KM,\n5'),
    ('čl. 44', '000.000 KM, godišnji porez iznosi 800', '000.000 KM godišnji porez iznosi 800'),
    ('čl. 45', 'tekuće godine za', 'tekuće godine, za'),
    ('čl. 46', 'člana, kvalifikovani', 'člana kvalifikovani'),
    ('čl. 46', 'obaveze, Poreska', 'obaveze Poreska'),
    ('čl. 46', 'rješenja, poreskom', 'rješenja poreskom'),
    ('čl. 47', 'izdati Opomenu u', 'izdati opomenu u'),
    ('čl. 47', 'prestaje, kvalifikovani', 'prestaje kvalifikovani'),
    ('čl. 50', 'kvalifikovane investitore oni', 'kvalifikovane investitore, oni'),
    ('čl. 51', 'kom osnovu osim', 'kom osnovu, osim'),
    ('čl. 52', 'isplatioca)\n6', 'isplatioca),\n6'),
    ('čl. 56', 'ruke“, može', 'ruke“ može'),
    ('čl. 57', 'cijenama, koriste', 'cijenama koriste'),
    ('čl. 59', 'primanja;\n2) ostalog dohotka;\n3', 'primanja,\n2) ostalog dohotka,\n3'),
    ('čl. 60', 'zakona, dužan', 'zakona dužan'),
    ('čl. 60', 'zakona, prilikom', 'zakona prilikom'),
    ('čl. 61', 'zakona, isplatilac', 'zakona isplatilac'),
    ('čl. 62', 'kartica, u', 'kartica u'),
    ('čl. 64', 'kapitala, ostvaren', 'kapitala ostvaren'),
    ('čl. 64', 'imovine, plaća', 'imovine plaća'),
    ('čl. 64', 'ovog zakona koji', 'ovog zakona, koji'),
    ('čl. 65', 'zakona, plaćaju', 'zakona plaćaju'),
    ('čl. 71', 'dohodak, (', 'dohodak ('),
    ('čl. 71', '6.)', '6)'),
    ('čl. 71', 'stav 3.),', 'stav 3),'),
    ('čl. 71', '63.)', '63)'),
]

NOTES_DOHODAK = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text "
    "is the Zakon o porezu na dohodak as published in Službeni glasnik Republike Srpske 60/15 (30 July 2015; in force on "
    "1 September 2015, čl. 74; it repealed the earlier law 91/06 … 107/13, čl. 73), with its correction 5/16 and nine "
    "amending laws applied by hand (MH-292), as recorded edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-porezu-na-dohodak.json and rebuilt by scripts/corpus/rs_tax.py: the Ispravka "
    "of 5/16 (28 January 2016), and the Zakon o izmjenama i dopunama (dopuni, izmjeni, dopunama) Zakona o porezu na "
    "dohodak of 66/18 (17 July 2018, in force 1 September 2018), 105/19 (10 December 2019, in force on the eighth day "
    "after publication), 123/20 (14 December 2020, in force 1 January 2021), 49/21 (27 May 2021, in force 1 July 2021), "
    "119/21 (in force 1 January 2022), 56/22 (in force on the eighth day after publication), 112/23 (in force 1 January "
    "2024), 110/24 (in force 1 January 2025) and 114/25 (in force 1 January 2026). Each amending law cites the act with "
    "all the earlier ones ('br. 60/15, 5/16, 66/18, … 112/23 i 110/24').",
    "Sources. The words are the National Assembly's adopted Latin texts (narodnaskupstinars.net, list of adopted laws "
    "filtered 'porezu na dohodak'; DOCX or legacy .doc in a ZIP). The 60/15 file is named 'Prijedlog_zakona_o_porezu_na_"
    "dohodak' but holds the adopted text (Broj: 02/1-021-895/15, 16 July 2015, signed by the President of the National "
    "Assembly), and so does the 123/20 file 'Prijedlog zakona o izmj i dop …' (Broj: 02/1-021-1053/20, 2 December "
    "2020). The list shows 114/25 twice (dated 15.01.2025 and 15.01.2026); both ZIPs hold the same .doc (MD5 "
    "2739e8044ff69c28167538d2b4f3c9a8, Broj: 02/1-021-1630/25, 17 December 2025) and differ only in the time it was "
    "stored. The correction 5/16 (by the Assembly's Secretary General, 'na osnovu člana 189. stav 3. Poslovnika') is "
    "not on the list; it is read from its gazette page. The paragraph and item numbers of the .doc files are typed into "
    "their text; none had to be restored.",
    "Checked against the 60/15 gazette page: the pages of issue 60/15 (Cyrillic, text layer) that the Ministry of Finance "
    "posted (vladars.net, mf/Documents, 'Закон о порезу на доходак СГ РС 60-15.pdf'), read from the Wayback Machine's "
    "snapshot of 10 September 2016 (vladars.net does not answer the runner). The PDF ends with čl. 73: the page with "
    "čl. 74 and the signature is not in it, so čl. 74 rests on the adopted text alone. After transliteration, ignoring "
    "whitespace, hyphens, case and punctuation, the adopted text differs from the gazette page in the 77 places of "
    "rs_tax.py RS_GAZETTE_60_15, each corrected to the gazette's wording: typing slips ('trenutnku', 'trošova', "
    "'likalne', 'plaćaeni', 'razhodi', 'mortizacija', 'knjigovodsva', 'evidecija', 'tržinom cijenompruženih', 'odbitu', "
    "'stanih', …), the place of 'se' ('se računa' / 'računa se' and 8 more) and of 'je' (3), 'je' / 'jeste', "
    "'korištenje' / 'korišćenje', 'propisuje' / 'propisuju', 'osnovama' / 'osnovima', 'obračunskoj osnovi' / "
    "'obračunskom osnovu', and words that change the meaning: čl. 6 st. 5 'i tada je obavezan' (adopted 'u kojem "
    "slučaju je obavezan'), čl. 14 'nije ostvaren' (the article 110/24 later replaced), čl. 18 st. 11 'kojima se' "
    "(adopted 's kojima se'), čl. 39 st. 1 'člana 36.' (adopted '37.'), čl. 46 and 47 'člana 6. stav 2.' (adopted "
    "'stav 3.', four times), čl. 47 st. 5 't. 1, 3. i 4.' (adopted '1, 2. i 3.'), čl. 59 st. 1 'člana 52. tačka 8)' "
    "(adopted 'stav 1. tačka 8'), čl. 71 'donijeće', 'dohotka iz stranih izvora' "
    "(adopted 'svjetskog dohotka') and čl. 72 'člana 71.' (adopted '70.'). Two chapter titles were read as the gazette "
    "prints them: 'GLAVA III - PORESKA OSLOBAĐANJA' (the adopted text omits 'GLAVA') and 'GLAVA IX' (the adopted text "
    "prints 'GLAVA IH', the gazette 'ГЛАВА IХ' with a Cyrillic 'Х'). After that the texts are the same word for word, "
    "every paragraph and item number included. Then compared again keeping case and the marks . , ; : ( ) / "
    "(rs_education option 'strict', MH-362; before it punctuation was compared only where a correction changed it, čl. 17 "
    "st. 3 t. 6)): 68 more differences, each corrected to the gazette's wording (rs_tax.py RS_STRICT_60_15): 62 in "
    "punctuation (commas the gazette adds or leaves out, the item ends of čl. 44 and 59, and '(član 27. stav 6)', "
    "'(član 30. stav 3)', '(član 63)' in čl. 71 without the adopted text's full stop) and 6 in case: 'budžeta Republike' "
    "(čl. 10 st. 5), '(u daljem tekstu: ministar)' (čl. 10 st. 7), 'inženjeri' for the adopted 'inžEnjeri' (čl. 14), "
    "'donosi pravilnik' (čl. 27 st. 6, čl. 30 st. 3) and 'izdati opomenu' (čl. 47). After them the texts of čl. 1 to 73 "
    "are the same token for token. 'python3 scripts/corpus/rs_tax.py --compare' prints every word "
    "difference.",
    "Checked against the gazette pages of the amending acts: 5/16, 66/18 (mf/Documents, snapshot of 13 October 2019), "
    "105/19, 123/20 and 49/21 (mf/PAO/PublishingImages, snapshots of 20 and 21 January 2022), posted by the Ministry of "
    "Finance with a text layer. The adopted texts of 66/18, 105/19, 123/20 and 49/21 were compared with them word by "
    "word and differ in 66/18 čl. 7 ('objavljuje se'), 123/20 čl. 4 ('prodajnom cijenom smatra se', in the new čl. 38 st. "
    "2) and nothing else; every inserted text was also looked up with its punctuation, which found one comma the 105/19 "
    "gazette does not print ('Republike Srpske do 1.200 KM', new čl. 10 st. 1). The edits follow the gazette (rs_tax.py, "
    "gazette_wording). Compared again keeping case and the marks . , ; : ( ) / (rs_education option 'strict' for amending "
    "laws, MH-372), the amending laws' own wording differs in the gazette's house style, each written as the gazette "
    "prints it (gazette_wording, gazette_wording_all): a full stop after the quotation mark that closes a quoted text "
    "(66/18 4 times, 105/19 twice, 123/20 3 times), a comma before 'koji glasi' (105/19 once), commas around 'koji postaje "
    "stav 3' and 'koji postaje stav 4' (105/19 čl. 2) and no comma after the citation of the act (66/18 and 105/19 čl. "
    "1); 49/21 is the same token for token. Every inserted text was found in the gazette pages with its case too; no text "
    "of the act changed. 5/16 has no adopted text (its text is read from the gazette page) and its one edit inserts only "
    "a number. 119/21, 56/22, 112/23, 110/24 and 114/25 were checked against their adopted texts only: the "
    "Ministry of Finance's PDF of 119/21 survives in the Wayback Machine only cut off after 1 MB (snapshot of 29 November "
    "2022; images, no text), and the Tax Administration of RS posts the gazette pages of the later acts ('dohodak.pdf' of "
    "December 2023, 'Dohodak.pdf' of December 2025, …) as scans without a text layer, which were not read.",
    "How the amending acts were read. 5/16 replaces '64.' by '59.' in čl. 65 ('iz člana 59. stav 1. t. 1. do 5.'). "
    "105/19 čl. 1 puts a new st. 1 at the head of čl. 8 (voluntary pension contributions up to 1.200 KM), so the old st. "
    "1-3 are st. 2-4 and the later amending laws cite them so; deleting 'osim penzija … do 1.200 KM godišnje,' from st. "
    "4 t. 1) leaves '1) penzije,'. 66/18 čl. 2 replaced čl. 10, and 105/19 čl. 2 replaced its st. 1 again. 66/18 čl. 5 "
    "and 119/21 čl. 4 delete čl. 69 and čl. 12 (each kept as '(brisano)'). 66/18 čl. 6 adds chapter 'GLAVA XIIa "
    "KAZNENE ODREDBE' with čl. 70a-70c; the chapter is recorded as their 'part' ('GLAVA XIIa - KAZNENE ODREDBE'). Where a "
    "law adds points after the last one 'after a comma' (123/20 čl. 1: čl. 8 st. 4 t. 15-17; 114/25 čl. 2: čl. 8 st. 2 t. "
    "13), the list's closing full stop moves to the new last point; the 'i' before the old last point is replaced by a "
    "comma where the law says so (123/20 čl. 1, 114/25 čl. 2 and 4) and so the lists of čl. 8 st. 2 and 4 end without "
    "'i', as published. Renumberings ('Dosadašnje t. od 5) do 17) postaju tačke od 6) do 18)', 112/23 čl. 2; čl. 52 t. "
    "8-9 and 10 by 112/23 čl. 6 and 114/25 čl. 4; čl. 39 st. 3-9 by 123/20 čl. 5) change the numbers only; "
    "cross-references the laws did not update are kept as published (e.g. čl. 39 st. 8 'iz stava 5. ovog člana'; čl. 59 "
    "st. 1 t. 5) still excepts 'dohodak iz člana 52. tačka 8.', the point on unexplained assets that 112/23 renumbered "
    "9), so it now names the pupils' practical-training pay 112/23 inserted as t. 8)). 56/22 "
    "replaces '4,5 KM' in čl. 8 st. 2 t. 11) by words that end with a comma, before 'dnevno po zaposlenom'; kept as "
    "printed ('… zavoda za statistiku, dnevno po zaposlenom,').",
    "114/25 čl. 9 says 'Poslije člana 70. dodaje se novi član 71a.'; after čl. 70 stand čl. 70a-70c (66/18) and then "
    "čl. 71, so an article numbered 71a there would precede čl. 70a. It was put after čl. 71, where its number places it "
    "and whose subject (bylaws the minister makes within 90 days) it shares. 112/23 čl. 5 numbers its new articles 27a, "
    "27b and 27v (the Cyrillic order а, б, в), kept as printed. The new čl. 71a, 72a and 72b say 'ovog zakona' meaning "
    "the amending law that added them (114/25, 119/21, 112/23), kept as published.",
    "Other amendments: the National Assembly's list of adopted laws (filter 'porezu na dohodak', checked 2026-12-15) "
    "shows these ten acts and the earlier law (91/06, 120/08, 107/13), which čl. 73 repealed. The Tax Administration's "
    "media library (WordPress API search 'dohod') lists the same acts and, in June 2022, scans titled 'Zakon o izmjenama "
    "i dopunama Zakona o doprinosima i porezu na dohodak' (not read; no law of that title is on the Assembly's list). "
    "Laws of another title that amend this one, and decisions of the Constitutional Court of RS on it, were not searched "
    "for.",
    "Kept as published: chapter titles ('GLAVA I - OSNOVNE ODREDBE') are recorded as 'part'; the articles have no "
    "titles. Text an amending law inserts keeps its wording ('korištenja ličnog odbitka' in čl. 70a, 'propisuju rokove' "
    "in čl. 52a st. 4, 'Ovaj član primjenjuju se' in čl. 61a st. 5). Articles whose paragraphs the source does not number "
    "have one paragraph each.",
]

# The Ministry of Finance's gazette pages of the income tax law and its amending acts (Wayback Machine): (key, timestamp,
# folder under mf/, file name as posted).
MF_DOHODAK = {
    "60/15": ("20160910005853", "Documents/", "Закон о порезу на доходак СГ РС 60-15.pdf"),
    "5/16": ("20220120112506", "PAO/PublishingImages/Pages/default/", "Исправка Закона о порезу на доходак, СГ РС 5_16.pdf"),
    "66/18": ("20191013222735", "Documents/", "Закон о измјенама и допунама Закона о порезу на доходак СГ РС 66_18.pdf"),
    "105/19": ("20220120104345", "PAO/PublishingImages/Pages/default/",
               "Закон о измјенама и допуни Закона о порезу на доходак СГ РС 105-19.pdf"),
    "123/20": ("20220120230129", "PAO/PublishingImages/Pages/default/",
               "Закон о измјенама и допунама Закона о порезу на доходак СГ РС 123-20.pdf"),
    "49/21": ("20220121031955", "PAO/PublishingImages/Pages/default/",
              "Закон о измјенама Закона о порезу на доходак СГ РС 49-21.pdf"),
}


def mf_page(key: str, **fields) -> dict:
    timestamp, where, name = MF_DOHODAK[key]
    return {"url": MF.format(timestamp) + where + urllib.parse.quote(name, safe=","),
            "file": "SG_" + key.replace("/", "-") + "_" + name.split(" СГ")[0].replace(",", "").replace(" ", "_") + ".pdf",
            **fields}


ACTS = [
    {
        "slug": "zakon-o-poreskom-postupku-republike-srpske",
        "strict": True,   # compared with case and punctuation too (MH-362)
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
             "compare": True, "strict": True,
             # the strict comparison (MH-372): a full stop after the quoted title, as the gazette prints it
             "gazette_wording": [("doprinosa“\nČlan 3.", "doprinosa“.\nČlan 3.")]},
        ],
        "corrections": [{"op": "replace", "article": c[0], "old": c[1], "new": c[2], "count": (c[3:] or (1,))[0]}
                        for c in RS_GAZETTE_78_20 + RS_STRICT_78_20],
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
        "strict": True,   # compared with case and punctuation too (MH-362)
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
             "file": "Zakon_o_izmj_i_dop_Zakona_o_porezu_na_dobit_la.zip", "end": "Broj: 02/1-021-1575/16", "compare": True, "strict": True,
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
                                 ("Poslije stava 1. dodaje se novi st. 2. i 3.", "Poslije stava 1. dodaju se novi st. 2. i 3."),
                                 # the strict comparison (case and punctuation, MH-372): the new čl. 52 st. 2 in lower case
                                 ("pribavi Potvrdu o rezidetnosti", "pribavi potvrdu o rezidetnosti")],
             # the gazette's house style, found by the strict comparison (MH-372): a full stop after the quotation mark
             # that closes a quoted text ("… godini.”."), and "novi član 12a, koji glasi:"
             "gazette_wording_all": [('.“\n', '.“.\n', 14), (". koji glas", ", koji glas", 6),
                                     (") koja glasi", "), koja glasi", 1)]},
            {"act": "58/19", "url": ASSEMBLY + "Zak%20izmj%20dop%20Zak%20porezu%20na%20dobit_la.zip",
             "file": "Zak_izmj_dop_Zak_porezu_na_dobit_la.zip", "end": "Broj:02/1-021- /19", "compare": True, "strict": True,
             "gazette_wording": [("tačka se briše i dodaje riječ", "tačka se briše i dodaje se riječ"),
                                 # the last two: the strict comparison (MH-372)
                                 ("mijenjaju se riječima „u opremu", "mijenjaju se riječima: „u opremu"),
                                 ("osim člana 8. ovog zakona koji stupa", "osim člana 8. ovog zakona, koji stupa")],
             # the gazette's house style, found by the strict comparison (MH-372), as in 1/17
             "gazette_wording_all": [('.“\n', '.“.\n', 5), (". koji glas", ", koji glas", 3),
                                     (") koja glasi", "), koja glasi", 1)]},
            # No text copy of the 48/24 and 114/25 gazette pages was found (the Tax Administration's are scans).
            {"act": "48/24", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zakona_o_porezu_na_dobit_hp_la.zip",
             "file": "lat_zakon_o_izmj_i_dop_zakona_o_porezu_na_dobit_hp_la.zip", "end": "Broj: 02/1-021-573/24"},
            {"act": "114/25", "url": ASSEMBLY + "la/Zak%20o%20izmj%20i%20dop%20Zak%20o%20porezu%20na%20dobit.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_porezu_na_dobit.zip", "end": "Broj: 02/1-021-1632/25"},
        ],
        "corrections": [{"op": "replace", "article": c[0], "old": c[1], "new": c[2], "count": (c[3:] or (1,))[0]}
                        for c in RS_GAZETTE_94_15 + RS_STRICT_94_15]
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
    {
        "slug": "zakon-o-porezu-na-dohodak",
        "strict": True,   # compared with case and punctuation too (MH-362)
        "title": "Zakon o porezu na dohodak",
        "gazette": "Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, "
                   "110/24, 114/25",
        "published": {"issue": "60/15", "date": "2015-07-30",
                      "source": "the masthead of Službeni glasnik Republike Srpske 60/15 on its gazette page ('Четвртак, "
                                "30. јул 2015. године')"},
        "base": {"act": "60/15", "url": ASSEMBLY + "Prijedlog_zakona_o_porezu_na_dohodak_0.zip",
                 "file": "Prijedlog_zakona_o_porezu_na_dohodak_0.zip"},
        "gazette_pages": {
            # The PDF ends with čl. 73: the page with čl. 74 and the signature is not in it.
            "60/15": mf_page("60/15", start="ЗАКОН\nО ПОРЕЗУ НА ДОХОДАК\nГЛАВА I", end=None, through="čl. 73",
                             # the gazette numbers chapter IX with a Cyrillic "Х" after the Latin "I"
                             misprints=[("ГЛАВА IХ", "ГЛАВА IX")],
                             drop=[("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Hypo-Alpe-Adria Bank")]),
            "66/18": mf_page("66/18", start="ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О\nПОРЕЗУ НА ДОХОДАК",
                             end="Број: 02/1-021-728/18",
                             drop=[("32 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 66", "17.7.2018.")]),
            "105/19": mf_page("105/19", start="ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНИ ЗАКОНА О ПОРЕЗУ НА", end="Број: 02/1-021-1194/19"),
            "123/20": mf_page("123/20", start="ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ПОРЕЗУ\nНА ДОХОДАК",
                              end="Број: 02/1-021-1053/20",
                              drop=[("14.12.2020. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 123 15", "Број 123 15")]),
            "49/21": mf_page("49/21", start="ЗАКОН\nО ИЗМЈЕНАМА ЗАКОНА О ПОРЕЗУ НА ДОХОДАК", end="Број: 02/1-021-423/21"),
        },
        "amendments": [
            # The correction 5/16 (by the Assembly's Secretary General) is not on the Assembly's list of laws: its text
            # is read from its gazette page.
            mf_page("5/16", act="5/16", end="Број: 02/2-97-1/16"),
            {"act": "66/18", "url": ASSEMBLY + "Zak%20izmj%20dop%20Zak%20porez%20dohodak_la.zip",
             "file": "Zak_izmj_dop_Zak_porez_dohodak_la.zip", "end": "Broj: 02/1-021-728/18", "compare": True, "strict": True,
             "gazette_wording": [("Ovaj zakon se objavljuje u", "Ovaj zakon objavljuje se u"),
                                 ("5/16), u članu", "5/16) u članu")],   # strict comparison (MH-372)
             # the gazette's house style, found by the strict comparison (MH-372): a full stop after the closing quotation mark
             "gazette_wording_all": [('.“\n', '.“.\n', 4)]},
            {"act": "105/19", "url": ASSEMBLY + "Zak%20izmj%20dop%20Zak%20porezu%20na%20dohodak_la.zip",
             "file": "Zak_izmj_dop_Zak_porezu_na_dohodak_la.zip", "end": "Broj: 02/1-021-1194/19", "compare": True, "strict": True,
             "gazette_wording": [("osiguranje Republike Srpske, do 1.200 KM", "osiguranje Republike Srpske do 1.200 KM"),
                                 # the last three: the strict comparison (MH-372)
                                 ("66/18), u članu", "66/18) u članu"),
                                 ("stavu 2. koji postaje stav 3. riječi", "stavu 2, koji postaje stav 3, riječi"),
                                 ("stavu 3. koji postaje stav 4. u tački", "stavu 3, koji postaje stav 4, u tački")],
             # the gazette's house style, found by the strict comparison (MH-372): a full stop after the closing quotation mark
             "gazette_wording_all": [('.“\n', '.“.\n', 2), (". koji glas", ", koji glas", 1)]},
            {"act": "123/20", "url": ASSEMBLY + "Prijedlog%20zakona%20o%20izmj%20i%20dop%20Zakona%20o%20porezu%20na%20dohodak"
                                                "%20latinica_la.zip",
             "file": "Prijedlog_zakona_o_izmj_i_dop_Zakona_o_porezu_na_dohodak_latinica_la.zip",
             "end": "Broj: 02/1-021-1053/20", "compare": True, "strict": True,
             "gazette_wording": [("prodajnom cijenom se smatra tržišna", "prodajnom cijenom smatra se tržišna")],
             # the gazette's house style, found by the strict comparison (MH-372): a full stop after the closing quotation mark
             "gazette_wording_all": [('.“\n', '.“.\n', 3)]},
            {"act": "49/21", "url": ASSEMBLY + "Zakon%20o%20izmj%20Zakona%20o%20porezu%20na%20dohodak_la.zip",
             "file": "Zakon_o_izmj_Zakona_o_porezu_na_dohodak_la.zip", "end": "Broj: 02/1-021-423/21", "compare": True, "strict": True},
            # No text copy of the gazette pages of 119/21 (the Ministry of Finance's PDF survives only cut off after
            # 1 MB, in the Wayback Machine, with no text layer), 56/22, 112/23, 110/24 and 114/25 was found.
            {"act": "119/21", "url": ASSEMBLY + "lat%20Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20porezu%20na%20dohodak_la.zip",
             "file": "lat_Zakon_o_izmj_i_dop_Zakona_o_porezu_na_dohodak_la.zip", "end": "Broj: 02/1-021- 1063 /21"},
            {"act": "56/22", "url": ASSEMBLY + "lat%20Zakon%20o%20izmj%20Zakona%20o%20porezu%20na%20dohodak%2C%20hp_la.zip",
             "file": "lat_Zakon_o_izmj_Zakona_o_porezu_na_dohodak_hp_la.zip", "end": "Broj: 02/1-021-574/22"},
            {"act": "112/23", "url": ASSEMBLY + "lat_zakon_o_dop_zakona_o_porezu_na_dohodak_hp_la.zip",
             "file": "lat_zakon_o_dop_zakona_o_porezu_na_dohodak_hp_la.zip", "end": "Broj: 02/1-021-1449/23"},
            {"act": "110/24", "url": ASSEMBLY + "lat_zak_o_porezu_na_dohodak_hp_la.zip",
             "file": "lat_zak_o_porezu_na_dohodak_hp_la.zip", "end": "Broj: 02/1-021-1498/24"},
            # The Assembly lists 114/25 twice (dated 15.01.2025 and 15.01.2026); both ZIPs hold the same .doc (same
            # MD5), stored in the archives a quarter of an hour apart.
            {"act": "114/25", "url": ASSEMBLY + "la/Zak%20o%20izmj%20i%20dop%20Zak%20o%20porezu%20na%20dohodak.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_porezu_na_dohodak.zip", "end": "Broj: 02/1-021-1630/25"},
        ],
        "corrections": [{"op": "replace", "article": c[0], "old": c[1], "new": c[2], "count": (c[3:] or (1,))[0]}
                        for c in RS_GAZETTE_60_15 + RS_STRICT_60_15]
                       # chapter titles: the DOCX prints "III PORESKA OSLOBAĐANJA" without "GLAVA" and "GLAVA IH" for IX
                       + [{"op": "replace", "article": "*", "field": "part", "old": "III PORESKA OSLOBAĐANJA",
                           "new": "GLAVA III - PORESKA OSLOBAĐANJA", "count": 3},
                          {"op": "replace", "article": "*", "field": "part", "old": "GLAVA IH DOHODAK IZ STRANIH IZVORA",
                           "new": "GLAVA IX - DOHODAK IZ STRANIH IZVORA", "count": 9}],
        "notes": NOTES_DOHODAK,
        "recipe": "rs_tax.py",
        "other_urls": [
            "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni?combine=porezu%20na%20dohodak",
            ASSEMBLY + "la/Zak%20o%20izmj%20i%20dop%20Zak%20o%20porezu%20na%20dohodak_1.zip",
            "https://poreskaupravars.org/wp-content/uploads/2026/05/Ispravka-Zakona-o-porezu-na-dohodak-05-16.pdf",
            "https://poreskaupravars.org/wp-content/uploads/2023/12/dohodak.pdf",
            "https://poreskaupravars.org/wp-content/uploads/2025/12/Dohodak.pdf",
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
