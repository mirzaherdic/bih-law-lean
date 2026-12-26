#!/usr/bin/env python3
"""Builds the RS education laws (roadmap phase 4, education sweep, stage 1): the National Assembly's adopted text of
each law, checked word by word against its gazette page, with its amending laws applied by amend.py.

  python3 scripts/corpus/rs_education.py [--offline] [--only SLUG] [--compare]

No official consolidated text of these laws exists (the gazette's own e-RP database is paid), so for each act this
recipe:
  1. splits the Assembly's adopted text (DOCX or legacy .doc in a ZIP, narodnaskupstinars.net) with fetch_act.py's
     splitter (word_numbering: the paragraph and item numbers of a DOCX are Word list numbering; title_above: article
     titles stand above "Član N."); a legacy .doc loses Word's list numbers, which "labels_from_gazette" restores
     from the gazette page (restore_labels);
  2. compares it word by word with the gazette page of the original act (Cyrillic, transliterated; whitespace,
     hyphens, case and punctuation ignored) and applies CORRECTIONS where the gazette's wording differs; any other
     difference stops the run; with "strict" (MH-342; set for every act built here since MH-361) it compares again
     keeping case and the marks . , ; : ( ) / (strict_words), and any difference left stops the run too;
  3. checks every text an amending law inserts against the Assembly's adopted text of the amending law and its
     gazette page (where one was found), then applies the edits in scripts/corpus/amendments/rs-<slug>.json with amend.py;
  4. writes corpus/rs/<slug>/{meta.json,articles.jsonl} ("consolidated": false).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.

MH-240: Zakon o visokom obrazovanju (67/20, 107/24). MH-241: Zakon o osnovnom vaspitanju i obrazovanju (81/22, 59/26).
MH-242/MH-249: Zakon o srednjem obrazovanju i vaspitanju (41/18, 35/20, 92/20, 55/23, 59/26). Its first amendment is
a decree with force of law (35/20) with no Assembly text; the only copy found, the gazette pages, is drawn as vector
outlines, so its edits are transcribed ("transcribed": not looked up by check_insertions). Where an amending law's
adopted text words something differently from its gazette page, "gazette_wording" lists the gazette's wording, which
the edits follow ("gazette_wording_all": the same difference throughout the law, with its count); with "compare", the whole amending law is compared with its gazette page word by word; with "strict"
(MH-372) it is compared again keeping case and the marks . , ; : ( ) / (strict_words), and every text the law inserts
must also be found case-sensitively in the gazette page (case_squeeze; "strict_through": only the part of the gazette
page up to that string, where the copy stops inside the amending law, RS Agency law 4/17). An act without
"amendments" has no edit list. MH-302 (the RS Zakon o registraciji poslovnih subjekata, entry in company.py): a gazette page
whose letters sit on shifted code points ("decode": "shifted_cyrillic", shifted_cyrillic.py), and corrections to the
gazette's wording made on the lines before the labels are restored ("text_fixes"). MH-310 (RS Zakon o koncesijama, entry in
procurement.py): a gazette page that is a scan, read from its transcription ("transcription"); its "keep" (text lines
pdf_text.py dropped as a running footer) is gone since MH-311 made that heuristic look only at the page's edge.
MH-393 (RS Zakon o penzijskom i invalidskom osiguranju, entry in rs_pension.py): an amending law with no adopted text, whose
inserted text is looked up in its gazette page alone ("gazette_only"); articles a Constitutional Court decision annulled as a
whole, kept without paragraphs and recorded in meta.json 'repealed' ("annulled"). MH-404 (RS Zakon o stvarnim pravima, entry in
rs_property.py): gazette pages in an old YU font, read as Latin ("decode": "yu_font", yu_font.py), several gazette pages
in one PDF (fetched once per run), and an amending law compared letter by letter with a gazette page whose text layer
spaces words into syllables ("compare_spaced"). MH-413 (RS Zakon o premjeru i katastru
nepokretnosti, entry in rs_cadastre.py): a gazette page in a YU Cyrillic font read as Cyrillic ("decode": "yu_cyrillic"),
and an act the gazette prints in Cyrillic and the Assembly adopted in Latin ("cyrillic"): the checked Latin text is written
in Cyrillic, must give the Latin text back and be the Cyrillic page word for word, untransliterated; the edit list is
Cyrillic and is applied to the Latin text too, in Latin letters, as a check. MH-433 (RS Zakon o sportu Republike Srpske, entry
in rs_sport.py): an act extracted only in part, its "norms_partial" note written to meta.json. MH-471 (RS Zakon o
poljoprivrednom zemljištu, entry in rs_agricultural_land.py): superscript digits on a YU-font gazette page read as '²'
("superscripts"), and the words of a division title written in Cyrillic whatever "latin_words" holds (cyrillic_part).
MH-584 (RS Krivični zakonik, entry in rs_criminal_code.py): an excerpt, only the chapters named in "chapters" kept after the
whole text was compared, recorded in meta.json 'excerpt' (corpus/README.md "Excerpts"). MH-303 (RS Zakon o privrednim društvima, entry in
company.py): an "outline" function that takes the division and section titles off the lines and gives each article its part
and section (titles numbered "9.2.1."); edits marked "relabel".
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles, lines_of, split_articles  # noqa: E402
from rs_zoup import latin  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
# JU Gimnazija Prnjavor (a public secondary school) posts the gazette pages of the secondary education law and its
# amending acts under "Propisi" (gimnazijaprnjavor.com/propisi).
PRNJAVOR = "https://gimnazijaprnjavor.com/uploads/documents/"

# Where the Assembly's adopted text of an amending law words its text differently from the gazette page:
# (adopted wording, gazette wording), each found exactly once; the edits follow the gazette.
GAZETTE_WORDING_92_20 = [
    # čl. 4: the gazette says that two paragraphs are added; the adopted text, one (it quotes both)
    ("časova praktične nastave.“\nPoslije stava 4. dodaje se novi stav 5. koji glasi:",
     "časova praktične nastave.“\nPoslije stava 4. dodaju se novi st. 5. i 6, koji glase:"),
    ("seksualnog zlostavljanja i iskorištavanja djeteta,\n4) pravo izbora",
     "seksualnog zlostavljanja i iskorišćavanja djeteta,\n4) pravo izbora"),
    ("partnerstvo i saradnju u cilju sprovođenja", "partnerstvo i saradnju s ciljem sprovođenja"),
    ("nastavni proces se organizuje u cilju realizacije", "nastavni proces se organizuje s ciljem realizacije"),
    ("(3) Javni poziv se objavljuje u decembru", "(3) Javni poziv objavljuje se u decembru"),
    ("(8) Pomoćnik direktora se imenuje na mandat", "(8) Pomoćnik direktora imenuje se na mandat"),
    ("(član 119a. stav 11).\n4) Pravilnik", "(član 119a. stav 11),\n4) Pravilnik"),
    # commas the gazette does not print (čl. 4: čl. 44 st. 5; čl. 17: čl. 119a st. 1 and 10)
    ("nastave kod poslodavca, praktična nastava se izvodi", "nastave kod poslodavca praktična nastava se izvodi"),
    ("i vaspitanju u Republici, nastavnici mogu", "i vaspitanju u Republici nastavnici mogu"),
    ("isplaćene nastavniku u Republici, u prethodnom", "isplaćene nastavniku u Republici u prethodnom"),
]
GAZETTE_WORDING_55_23 = [
    ("stručne posjete, društveno-koristan rad,", "stručne posjete, društveno koristan rad,"),
    ("(6) Društveno-koristan rad u zajednici", "(6) Društveno koristan rad u zajednici"),
    ("prati karijerni razvoj učenika, s ciljem", "prati karijerni razvoj učenika s ciljem"),
    ("sklonosti djeteta sa ciljem prelaska", "sklonosti djeteta s ciljem prelaska"),
    ("iz djelokruga svoga rada", "iz djelokruga svog rada"),
    ("ovog stava od ovlaštenog prevodioca", "ovog stava od ovlašćenog prevodioca"),
    ("(7) Radi unapređenja kvaliteta rada u školi se vrše provjere", "(7) Radi unapređenja kvaliteta rada u školi, vrše se provjere"),
    ("po osnovu korištenja robe i usluga", "po osnovu korišćenja robe i usluga"),
    ("javnog konkursa koje raspisuje MUP", "javnog konkursa koji raspisuje MUP"),
    ("(u daljem tekstu: Tim), s ciljem", "(u daljem tekstu: Tim) s ciljem"),
]

NOTES_OSNOVNO = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid), so the "
    "text is the original act (Službeni glasnik Republike Srpske 81/22, 25 August 2022, in force on the eighth day "
    "after publication, čl. 207) with the Zakon o izmjenama i dopunama Zakona o osnovnom vaspitanju i obrazovanju "
    "(59/26, 26 June 2026, in force on the eighth day after publication, 7 articles) applied by hand (MH-241), as "
    "recorded edit by edit in scripts/corpus/amendments/rs-zakon-o-osnovnom-vaspitanju-i-obrazovanju.json and rebuilt "
    "by scripts/corpus/rs_education.py.",
    "Which act: the issue that asked for this text named the earlier law (44/17, amended 31/18 and 84/19). 81/22 čl. "
    "206 repealed that law ('Zakon o osnovnom obrazovanju i vaspitanju', 'br. 44/17, 31/18, 84/19, 35/20 i 63/20'), "
    "and 59/26, the amending law the National Assembly's list shows last, amends 81/22 (its čl. 1 cites 'broj 81/22'). "
    "So the law in force is 81/22 with 59/26, and 44/17 is not ingested.",
    "No other amendment: 59/26 čl. 1 cites the act as 'broj 81/22' alone, and so does a Government decision of 18 June "
    "2026 in the same gazette issue 59/26 (copy on pravosudje.ba). The National Assembly's list of adopted laws "
    "(full-text filters 'osnovnom vaspitanju', 'vaspitanju' and 'osnovno'; the newest laws, up to gazette 78/26 of 21 "
    "August 2026; checked 2026-12-13) shows no other law amending this act; '100/25', which a ministry document cites "
    "next to 59/26, is the new Zakon o predškolskom vaspitanju i obrazovanju. Before promulgation, the Council for the "
    "Protection of Vital Interest of the Constitutional Court of Republika Srpska found the Bosniak caucus's "
    "vital-interest request 'nije prihvatljiv' (decision UV-3/22, Službeni glasnik 80/22, as the promulgation decree "
    "in 81/22 says); no decision annulling a provision was found (the court's search form does not answer automated "
    "requests, so this rests on the citations above, which name none).",
    "Sources. The text is the Assembly's adopted Latin text of each law (narodnaskupstinars.net, law pages 'Zakon o "
    "osnovnom obrazovanju i vaspitanju', gazette 81/22, dated 30.08.2022, whose title swaps the words, and 'Zakon o "
    "izmjenama i dopunama Zakona o osnovnom vaspitanju i obrazovanju', gazette 59/26; the act's own title and the "
    "gazette read 'o osnovnom vaspitanju i obrazovanju'). The 59/26 file sits in the site's 'javna_rasprava' folder "
    "but is the adopted text (Broj: 02/1-021-797/26, 17 June 2026, signed by the Assembly's President). The 81/22 file "
    "is a legacy Word .doc: paragraph numbers typed into the text are kept, but Word's automatic list numbers (items "
    "'1)', sub-items '1.', and the paragraph numbers '(1)' of some articles, e.g. čl. 171, 183, 195) are not part of "
    "its text; they were taken from the gazette page, line by line (rs_education.restore_labels), and every number "
    "the .doc does carry agreed with the gazette.",
    "Checked against the 81/22 gazette page: the issue's pages (Cyrillic edition, text layer) as posted by JU OŠ "
    "'Branko Radičević' Banja Luka, read from the Wayback Machine's snapshot of 7 October 2025 (the school's link is "
    "dead now; the gazette's own site needs a login). After transliteration, ignoring whitespace, hyphens, case and "
    "punctuation, the texts are the same word for word, every paragraph and item number included; no correction "
    "was needed. "
    "Compared again with case and the punctuation marks . , ; : ( ) / "
    "(rs_education.py 'strict', strict_words; MH-361; quotation marks, hyphens and dashes are not compared): "
    "the texts are the same; no correction was needed. "
    "'python3 scripts/corpus/rs_education.py --compare' prints every word difference, including extraction artefacts.",
    "59/26 was checked against its adopted text only: no copy of its gazette page was found (pravosudje.ba posts only "
    "the issue's page 16, with another act; slglasnik.org needs a login). How 59/26 was read: čl. 3 replaces in čl. "
    "123 st. 11 'broj: „10“ … brojem: „5“, a broj: „5“ … brojem: „3“', read as the fees of the commission's chair "
    "(10% → 5%) and member (5% → 3%) and applied as two edits, the chair's first, so the new 5% is not changed again; "
    "čl. 123 st. 7 now reads '30% do 60% najniže neto plate'. The new čl. 198a, 201a and 205a (no titles, in GLAVA "
    "XIX) say 'ovog zakona' meaning the amending law 59/26 (its entry into force), kept as published.",
    "Language as published: ijekavian throughout. Articles have no titles; the chapter titles 'GLAVA …' are recorded "
    "as 'part' (GLAVA XI's title is printed over two lines, joined by a space). Articles whose paragraphs the source "
    "does not number (čl. 1, 3, 4, 5, 7, 13, 16, 37, 69, 83, 94, 102, 106–108, 110, 112, 117, 120, 143–145, 148, 151, "
    "159–161, 164, 168, 169, 172, 178, 184, 196, 198a, 199–201, 201a, 202–205, 205a, 206, 207) have one paragraph each.",
]

NOTES_SREDNJE = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid), so the "
    "text is the original act (Službeni glasnik Republike Srpske 41/18; adopted 22 February 2018, Broj: "
    "02/1-021-137/18, in force on the eighth day after publication, čl. 179) with its four amending acts applied by "
    "hand, in order (MH-249), as recorded edit by edit in scripts/corpus/amendments/rs-zakon-o-srednjem-obrazovanju-i-"
    "vaspitanju.json and rebuilt by scripts/corpus/rs_education.py: the Uredba sa zakonskom snagom o izmjeni i "
    "dopunama Zakona o srednjem obrazovanju i vaspitanju (35/20, 10 April 2020, Broj: 01-020-1186/20, adopted by the "
    "President of the Republic during the state of emergency, in force on the day after publication, 10 articles; "
    "confirmed by the National Assembly, Odluka o potvrđivanju, 53/20), and the Zakon o izmjenama i dopunama Zakona o "
    "srednjem obrazovanju i vaspitanju of 92/20 (18 September 2020, Broj: 02/1-021-576/20, 27 articles), 55/23 (22 June "
    "2023, Broj: 02/1-021-633/23, 50 articles) and 59/26 (26 June 2026, Broj: 02/1-021-798/26, 7 articles), each in "
    "force on the eighth day after publication. Each cites the act with all the earlier ones ('41/18 i 35/20', "
    "'41/18, 35/20 i 92/20', '41/18, 35/20, 92/20 i 55/23').",
    "Sources of the amending acts. 35/20: the gazette pages (issue 35/20, pp. 4-5, act 639) posted by JU Gimnazija "
    "Prnjavor, a public secondary school (gimnazijaprnjavor.com, 'Propisi'); no other copy was found (not on the "
    "National Assembly's, the Ministry of Education and Culture's, the President's or the Pedagogical Institute's "
    "site; the gazette needs a login). The PDF has no text layer: its glyphs are vector outlines, so the decree was "
    "read from renderings of the pages (as scripts/corpus/render_outlines.py makes them) and transcribed, transliterated "
    "to Latin, into the edit list; nothing of it was machine-extracted or machine-checked. 92/20, "
    "55/23, 59/26: the Assembly's adopted Latin texts (narodnaskupstinars.net, law pages 'Zakon o izmjenama i dopunama "
    "Zakona o srednjem obrazovanju i vaspitanju', gazette 92/20, 55/23 and 59/26; the 59/26 file sits in the site's "
    "'javna_rasprava' folder but is the adopted text, signed 17 June 2026). Every text these laws insert was found in "
    "their adopted texts.",
    "Checked against the gazette pages of 92/20 and 55/23 (copies of the issues' pages posted by JU Gimnazija "
    "Prnjavor). 92/20 (text layer): compared word by word with the adopted text; the gazette differs in 'iskorišćavanja' "
    "(čl. 5, čl. 45 st. 1 t. 3), 's ciljem' for 'u cilju' (čl. 5, čl. 45 st. 2; čl. 6, čl. 49 st. 12), 'Javni poziv "
    "objavljuje se' (čl. 17, čl. 119a st. 3), 'Pomoćnik direktora imenuje se' (čl. 20, čl. 135 st. 8), three commas "
    "(čl. 44 st. 5, čl. 119a st. 1 and 10), a comma ending čl. 173a t. 3, and in čl. 4, which in the gazette adds "
    "'novi st. 5. i 6' to čl. 44 (the adopted text says 'novi stav 5.' and quotes both); every inserted text was "
    "found, punctuation included, in the gazette page. Compared again keeping case and the marks . , ; : ( ) / "
    "(rs_education option 'strict' for amending laws, MH-381), 92/20's own wording differs only in the gazette's house "
    "style, each written as the gazette prints it (gazette_wording, gazette_wording_all): a full stop after the "
    "quotation mark that closes a quoted text (25 times), a comma before 'koji/koja glasi (glase)' after the number of a "
    "new paragraph, item or article (16 times), no comma after the citation of the act (čl. 1), and in čl. 4 the new "
    "st. 5 and 6 of čl. 44 quoted together; every inserted text was found in the gazette page with its case too, and "
    "no text of the act changed. 55/23 (vector outlines, no text layer): read from renderings "
    "against the adopted text; the gazette differs in 'društveno koristan' (no hyphen, čl. 50 st. 2 and 6), 'učenika "
    "s ciljem' and '(u daljem tekstu: Tim) s ciljem' (no comma, čl. 61a st. 1 and 2), 'javnog konkursa koji "
    "raspisuje MUP' (čl. 66 st. 2), 's ciljem prelaska' (čl. 94a st. 2 t. 5), 'svog rada' (čl. 119a st. 6 t. 8), "
    "'ovlašćenog prevodioca' (čl. 146 st. 3 t. 3), 'u školi, vrše se provjere' (čl. 155 st. 7) and 'korišćenja robe' "
    "(čl. 158 st. 3 t. 2), and in amending sentences that insert nothing. The edits follow the gazette in each case "
    "(rs_education.GAZETTE_WORDING_92_20 and _55_23). No gazette page of 59/26 was found (slglasnik.org needs a "
    "login); it was checked against its adopted text only.",
    "How the amendments were read. 35/20 čl. 1 inserts čl. 4 t. 4 (nastava na daljinu) and renumbers t. 4-24 to "
    "5-25; 55/23 čl. 1 then replaces t. 12 (since 35/20 the definition of the individualni obrazovni program, which "
    "is thereby removed) with the definition of karijerno vođenje i savjetovanje, and adds t. 26 after t. 25, keeping "
    "the final period. 35/20 čl. 6 and 7 put '(1)' before the single paragraph of čl. 66 and čl. 74; 55/23 čl. 38 "
    "and 46 do the same for čl. 134 and čl. 170. Where a law renumbers paragraphs or items, the numbers '(N)' and "
    "'N)' are changed (35/20 čl. 8: čl. 80 st. 3-10 become 4-11 and then st. 10 becomes 12). Whole articles that a "
    "law replaces ('mijenja se i glasi': čl. 45 and 112 by 92/20; čl. 44, 45, 46, 50, 116 and 158 by 55/23) are "
    "replaced paragraph by paragraph (amend.py replace_article). Deleted paragraphs are removed, not kept as "
    "'(brisano)' (čl. 27 st. 5 by 92/20, čl. 85 st. 2, 112 st. 11, 126 st. 2 by 55/23). 55/23 čl. 9 adds 'Unija "
    "poslodavaca i Zanatsko-preduzetnička komora,' after 'Privredna komora' in čl. 43 st. 3; it was put after the "
    "comma that follows those words, so the list reads 'Privredna komora, Unija poslodavaca i Zanatsko-"
    "preduzetnička komora, srednja stručna škola'. 55/23 čl. 30 deletes 'ukoliko ne iziskuje dodatne troškove "
    "prevoza' in čl. 107 st. 1 t. 2; the comma before those words went with them. 55/23 čl. 14 adds čl. 47 st. 3 t. "
    "4 after t. 3, which still ends with a period, kept as published.",
    "59/26 čl. 3 replaces in čl. 112 st. 7 the words '80% najniže neto plate' by '30% do 60% najniže neto plate', "
    "but st. 7 reads 'u iznosu od 80% najniže plate nakon oporezivanja' (92/20 čl. 16, gazette page checked; 55/23 čl. "
    "31 replaced 'najniže plate nakon oporezivanja' by 'najniže neto plate' in st. 10 only, as its gazette page "
    "confirms). The quoted words are not in the text; only the rate the amendment changes was replaced, so st. 7 now "
    "reads '30% do 60% najniže plate nakon oporezivanja'. The same article's st. 9 ('40' -> '20') and st. 10 ('10' -> "
    "'5', then '5' -> '3', the chair's fee first, so the new 5% is not changed again) were applied as written.",
    "Two articles numbered 173a, kept as published: 92/20 čl. 26 added a čl. 173a (deadlines for bylaws; its t. 2 "
    "replaced by 55/23 čl. 48, which also added čl. 173b, 173v and 173g after it), and 59/26 čl. 5 adds another "
    "'Član 173a.' 'Poslije člana 173.' (harmonisation of bylaws within 30 days). The 59/26 article was put directly "
    "after čl. 173, so articles.jsonl has two entries 'čl. 173a', the 59/26 one first; amend.py edits naming 'čl. "
    "173a' reach the first, and check_norms.py accepts norms of either. Cross-references that the amending laws did "
    "not update are kept as published, e.g. čl. 173 t. 10 and 11 cite 'član 80. stav 10' for the bylaws on final "
    "and matura exams, which 35/20 renumbered to st. 12 (st. 10 is now the director's exam commissions), and čl. 175 "
    "and 176 cite the bylaws of 'čl. 172, 173. i 174.' only. The new čl. 171a, 173a (59/26) and 176a say 'ovog "
    "zakona' meaning the amending law 59/26 (its entry into force), and čl. 174a says 'ove uredbe' (35/20), kept as "
    "published.",
    "No other amendment: the National Assembly's list of adopted laws (full-text filters 'srednjem obrazovanju', "
    "'srednjem vaspitanju', 'srednje'; checked 2026-12-14) shows 41/18, 92/20 (22.09.2020), 55/23 (26.06.2023) and "
    "59/26 (26.06.2026) for this act; its other entries (74/08, 106/09, 33/14) are the earlier law that čl. 178 "
    "repealed; 35/20 is a decree and is on the Assembly's list of decisions (its confirmation, 53/20). 59/26 cites "
    "the act as '41/18, 35/20, 92/20 i 55/23', and JU Gimnazija Prnjavor's list of regulations (2023) shows the same "
    "acts. The Constitutional Court of Republika Srpska did not accept an initiative to review the 2020 decrees, "
    "this one included (rješenje of 23 June 2021, ustavnisud.org); no decision annulling a provision of this act was "
    "found (the court's search form does not answer automated requests).",
    "Sources of the original act. The text is the Assembly's adopted Latin text (narodnaskupstinars.net, law page "
    "'Zakon o srednjem obrazovanju i vaspitanju', gazette 41/18, dated 25.05.2018), a legacy Word .doc whose paragraph "
    "numbers '(1)' and item numbers '1)' are typed into its text (none had to be restored). It was checked word by "
    "word against the Cyrillic text the Ministry of Education and Culture posted as 'Zakon o srednjem obrazovanju "
    "verzija za sl glasnik NS' (by its name the National Assembly's version for the gazette; 71 pages; vladars.net, "
    "Wayback Machine snapshot of 12 July 2018): after transliteration, ignoring whitespace, hyphens, case and "
    "punctuation, the texts are the same word for word, every paragraph and item number included (the only "
    "differences are 7 compounds such as 'obrazovno-vaspitnog' that the PDF breaks at a line end). That copy is not "
    "the gazette page itself (JU Gimnazija Prnjavor posts the 41/18 issue too, but its text layer lacks most "
    "Cyrillic letters). "
    "Compared again with case and the punctuation marks . , ; : ( ) / "
    "(rs_education.py 'strict', strict_words; MH-361; quotation marks, hyphens and dashes are not compared): "
    "the texts are the same; no correction was needed. "
    "'python3 scripts/corpus/rs_education.py --compare' prints every word difference.",
    "Language as published: ijekavian; text inserted by 35/20 and the later laws keeps their wording. Articles have "
    "no titles; the chapter titles 'GLAVA …' are recorded as 'part'. Articles whose paragraphs the source does not "
    "number (čl. 1, 3–6, 11, 14, 30, 36, 53, 92, 101, 140, 148, 160, 162, 169, 171a, 173, both 173a, 173b, 173v, "
    "173g, 174, 174a, 175–179) have one paragraph each.",
    "Adoption days of the amending laws, read on the Assembly's adopted texts (MH-559): 92/20 'Broj: "
    "02/1-021-576/20 … Datum: 18. jun 2020. godine' (its čl. 26 inserts the first čl. 173a, its čl. 27 only fixes "
    "its entry into force); 59/26 'Broj: 02/1-021-798/26 … Datum: 17. jun 2026. godine' (seven articles: čl. 1–3 "
    "change čl. 104 st. 7, čl. 111 st. 2 and 4 and čl. 112 st. 7, 9 and 10, čl. 4–6 insert čl. 171a, the second "
    "čl. 173a and čl. 176a, čl. 7 only fixes its entry into force).",
]

def gazette_corrections(rows: list[tuple]) -> list[dict]:
    """(article, paragraph number or title field, the adopted text's words, the gazette's words) as amend.py 'replace'
    edits: the corrections the strict comparison asks for (MH-361), each found once in its paragraph or title."""
    return [{"op": "replace", "article": a, ("field" if isinstance(where, str) else "paragraph"): where, "old": old,
             "new": new} for a, where, old, new in rows]


# (article, paragraph or title field, adopted text, gazette): where the strict comparison (case and punctuation) finds
# the adopted text of 67/20 worded otherwise than the gazette page (MH-361): commas the gazette prints as semicolons
# at the ends of list items, commas added or left out, capitals; the text follows the gazette. Čl. 130 st. 2 t. 7)
# ends with a colon in the gazette, a misprint for the semicolon of the other items, kept as printed.

STRICT_67_20 = [
    ("čl. 1", "heading", "Predmet zakona", "Predmet Zakona"),
    ("čl. 10", 8, "imenovan, ako:", "imenovan ako:"),
    ("čl. 81", 1, "perioda,\n2)", "perioda;\n2)"),
    ("čl. 81", 1, "zakona,\n3)", "zakona;\n3)"),
    ("čl. 81", 1, "zakona,\n4)", "zakona;\n4)"),
    ("čl. 81", 1, "ekvivalent,\n5)", "ekvivalent;\n5)"),
    ("čl. 81", 1, "ekvivalent,\n6)", "ekvivalent;\n6)"),
    ("čl. 82", 1, "perioda,\n2)", "perioda;\n2)"),
    ("čl. 82", 1, "umjetnosti,\n3)", "umjetnosti;\n3)"),
    ("čl. 83", 1, "prezentacijama,\n2)", "prezentacijama;\n2)"),
    ("čl. 83", 1, "ekvivalent,\n3)", "ekvivalent;\n3)"),
    ("čl. 83", 1, "stvaralaštva,\n4)", "stvaralaštva;\n4)"),
    ("čl. 84", 1, "recenzijom,\n2)", "recenzijom;\n2)"),
    ("čl. 85", 1, "perioda,\n2)", "perioda;\n2)"),
    ("čl. 85", 1, "perioda,\n3)", "perioda;\n3)"),
    ("čl. 85", 1, "prezentacijama,\n4)", "prezentacijama;\n4)"),
    ("čl. 130", 2, "dokumentacije,\n2)", "dokumentacije;\n2)"),
    ("čl. 130", 2, "propisima,\n3)", "propisima;\n3)"),
    ("čl. 130", 2, "statutom,\n4)", "statutom;\n4)"),
    ("čl. 130", 2, "ustanove,\n5)", "ustanove;\n5)"),
    ("čl. 130", 2, "saradnika,\n6)", "saradnika;\n6)"),
    ("čl. 130", 2, "zvanje,\n7)", "zvanje;\n7)"),
    ("čl. 130", 2, "saradnika,\n8)", "saradnika:\n8)"),
    ("čl. 130", 2, "upisa,\n9)", "upisa;\n9)"),
    ("čl. 130", 2, "ustanove,\n10)", "ustanove;\n10)"),
    ("čl. 130", 2, "ustanove,\n11)", "ustanove;\n11)"),
    ("čl. 130", 2, "priznavanja,\n12)", "priznavanja;\n12)"),
    ("čl. 130", 2, "odredi,\n13)", "odredi;\n13)"),
    ("čl. 130", 2, "propisima ovlašćen,", "propisima ovlašćen."),
    ("čl. 131", 1, "ustanova, ako:", "ustanova ako:"),
    ("čl. 133", "heading", "Imenovanje savjeta", "Imenovanje Savjeta"),
    ("čl. 149", 2, "važećeg Zakona.", "važećeg zakona."),
]

NOTES_PREDSKOLSKO = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid), so the "
    "text is the original act (Službeni glasnik Republike Srpske 100/25, 18 November 2025, adopted 6 November 2025, Broj: "
    "02/1-021-1360/25, in force on the eighth day after publication, čl. 116) with the Zakon o izmjenama i dopunama Zakona "
    "o predškolskom vaspitanju i obrazovanju (59/26, 26 June 2026, adopted 17 June 2026, Broj: 02/1-021-796/26, in force on "
    "the eighth day after publication, čl. 7; 7 articles) applied by hand (MH-423), as recorded edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-predskolskom-vaspitanju-i-obrazovanju.json and rebuilt by "
    "scripts/corpus/rs_education.py.",
    "Which act: 100/25 čl. 115 repealed the earlier law ('Zakon o predškolskom vaspitanju i obrazovanju', 'br. 79/15, 63/20 "
    "i 64/22'), which is not ingested. No other amendment: 59/26 čl. 1 cites the act as 'broj 100/25' alone, and the "
    "National Assembly's list of adopted laws (full-text filters 'predškolskom' and 'predskolskom', checked 2026-12-16) "
    "shows 59/26 as the only amending law after 100/25 (the others it lists, 1/12, 63/20 and 64/22, amend the earlier "
    "laws). Decisions of the Constitutional Court of Republika Srpska on this act were not searched for.",
    "Sources. The text is the Assembly's adopted Latin text of each law (narodnaskupstinars.net, law pages 'Zakon o "
    "predškolskom vaspitanju i obrazovanju', gazette 100/25, dated 18.11.2025, and 'Zakon o izmjenama i dopunama Zakona o "
    "predškolskom vaspitanju i obrazovanju', gazette 59/26, dated 26.06.2026; the 59/26 file sits in the site's "
    "'javna_rasprava' folder but is the adopted text, signed by the Assembly's President). The 100/25 file is a legacy "
    "Word .doc: paragraph and item numbers typed into the text are kept, but Word's automatic list numbers (the paragraph "
    "numbers '(1)' of some articles, e.g. čl. 3, 22, 42, 47, the first paragraph number of čl. 18, 21, 36, 61, 78, 81, 102, "
    "112, and the items '1)' of čl. 33, 36, 60, 61, 84, 87, 93, 111, 112) are not part of its text; they were taken from the "
    "gazette page, line by line (rs_education.restore_labels), and every number the .doc does carry agreed with the "
    "gazette.",
    "Checked against the 100/25 gazette page: the issue's pages (Cyrillic edition, text layer, act 2277 with its "
    "promulgation decree) as posted by Savez sindikata Republike Srpske (savezsindikatars.org; the file moved from "
    "/wp-content/uploads/2025/11/ to /2026/07/; the gazette's own site needs a login, and the Ministry of Education and "
    "Culture's copy on vladars.rs is unreachable and not in the Wayback Machine). The page's text layer runs the words of "
    "three lines together ('2)рачуновођеможеобављати…', čl. 61 st. 2 t. 2; čl. 19 st. 7; čl. 103 st. 2); the spaces and the "
    "line break before the item were put back ('layer_fixes', whitespace only). After transliteration, ignoring "
    "whitespace, hyphens, case and punctuation, the adopted text differs from the gazette in three words, each corrected "
    "to the gazette: čl. 40 st. 3 'pri tom' → 'pri tome', čl. 42 st. 1 'djetata' (a typo) → 'djeteta', čl. 104 st. 5 "
    "'utrošku sredstva' → 'utrošku sredstava'. Compared again with case and the punctuation marks . , ; : ( ) / "
    "(rs_education.py 'strict', strict_words; quotation marks, hyphens and dashes are not compared): the gazette prints two "
    "commas the adopted text does not (čl. 21 st. 4 'programu rada, vraća ga', čl. 66 st. 6 'radnog odnosa, prestaje mu'), "
    "both added. 'python3 scripts/corpus/rs_education.py --compare' prints every word difference, including extraction "
    "artefacts.",
    "59/26 was checked against its adopted text only: no copy of its gazette page was found (the trade union's pages of "
    "issue 59/26 hold other acts, the Zakon o izmjeni i dopunama Zakona o radu among them). How 59/26 was read: čl. 1 to 4 replace 'godinu dana' with 'šest "
    "mjeseci' in čl. 65 st. 3, čl. 66 st. 1, čl. 67 st. 2 and čl. 69 st. 1 (each paragraph has the words once). The new čl. "
    "112a and 114a (no titles, in GLAVA XI) say 'ovog zakona' meaning the amending law 59/26 (its entry into force), kept "
    "as published.",
    "Language as published: ijekavian throughout. Articles have no titles; the chapter titles 'GLAVA …' are recorded as "
    "'part'. Articles whose paragraphs the source does not number (čl. 1, 4, 5, 6, 11, 23, 24, 25, 39, 44, 48, 64, 71, 91, "
    "95, 97, 107, 112a, 115, 116) have one paragraph each.",
]

ACTS = [
    {
        "slug": "zakon-o-visokom-obrazovanju",
        "title": "Zakon o visokom obrazovanju",
        "gazette": "Službeni glasnik Republike Srpske 67/20, 107/24",
        "strict": True,   # compared with the gazette page with case and punctuation too (rs_education.strict_words, MH-361)
        "published": {"issue": "67/20", "date": "2020-07-10",
                      "source": "issue date as recorded in MH-240 (notes: Službeni glasnik Republike Srpske 67/20, 10 July 2020)"},
        "base": {"act": "67/20", "url": ASSEMBLY + "Zakon%20o%20visokom%20obrazovanju%20...lat__la.zip",
                 "file": "Zakon_o_visokom_obrazovanju_lat_la.zip"},
        "title_above": True,
        # The gazette pages: the act's text runs from `start` to `end`; `drop` removes the issue's masthead, which
        # the PDF draws inside čl. 4.
        "gazette_pages": {
            "67/20": {"url": "https://www.pravni.ues.rs.ba/Download/1._Zakon_o_vis_obrazovanju_67_20.pdf",
                      "file": "1_Zakon_o_vis_obrazovanju_67_20.pdf",
                      "start": "ЗАКОН\nО ВИСОКОМ ОБРАЗОВАЊУ", "end": "Број: 02/1-021-600/20",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\n", "\nЖиро рачуни:")]},
            "107/24": {"url": "https://unibl.org/uploads/files/strane/zakoni_i_interni_propisi/Sl.glasnik.107.24.pdf",
                       "file": "Sl.glasnik.107.24.pdf",
                       "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ВИСОКОМ", "end": "Број: 02/1-021-1409/24",
                       # the page's running header, which the text layer puts inside čl. 12 (MH-381)
                       "remove": ["12.12.2024. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 107 23\n"]},
        },
        "amendments": [
            {"act": "107/24", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zak_o_visokom_obrazovanju_hp_la.zip",
             "file": "lat_zakon_o_izmj_i_dop_zak_o_visokom_obrazovanju_hp_la.zip", "end": "Broj: 02/1-021-1409/24",
             "compare": True, "strict": True,
             # the gazette's wording of the amending sentence of čl. 25 (compared since MH-381)
             "gazette_wording": [("„disertacije“ dodaje se zapeta", "„disertacije“ dodaju se zapeta"),
                                 # the last two: the strict comparison (MH-381)
                                 ("67/20), u članu", "67/20) u članu"),
                                 ("stavu 5. koji postaje stav 6. riječi: „stava 4.“",
                                  "stavu 5, koji postaje stav 6, riječi: „stava 4.“")],
             # the gazette's house style, found by the strict comparison (MH-381): "dodaje se novi stav 3, koji glasi:"
             "gazette_wording_all": [(". koji glas", ", koji glas", 8)]},
        ],
        # Where the Assembly's adopted text of 67/20 words a provision differently from the gazette page, the gazette
        # is followed (amend.py edits, applied before the amendments).
        "corrections": [
            {"op": "replace", "article": "čl. 6", "paragraph": 2, "old": "1) slobody istraživanja",
             "new": "1) slobodu istraživanja"},
            {"op": "replace", "article": "*", "word": True, "old": "ESTS", "new": "ECTS", "count": 29},
            {"op": "replace", "article": "čl. 15", "paragraph": 5, "old": "Vodičem za korištenje",
             "new": "Vodičem za korišćenje"},
            {"op": "replace", "article": "čl. 70", "paragraph": 2, "old": "Vodičem za korištenje",
             "new": "Vodičem za korišćenje"},
            {"op": "replace", "article": "čl. 32", "paragraph": 2, "old": "(2) U cilju komercijalizacije",
             "new": "(2) S ciljem komercijalizacije"},
            {"op": "replace", "article": "čl. 130", "paragraph": 1, "old": "donesenih u cilju izvršenja",
             "new": "donesenih s ciljem izvršenja"},
            {"op": "replace", "article": "čl. 34", "paragraph": 6, "old": "iskorištavanja djeteta",
             "new": "iskorišćavanja djeteta"},
            {"op": "replace", "article": "čl. 66", "paragraph": 1, "old": "iskorištavanja djeteta",
             "new": "iskorišćavanja djeteta"},
            {"op": "replace", "article": "čl. 86", "old": "od čl. 81. do čl. 85.", "new": "od člana 81. do člana 85."},
            {"op": "replace", "article": "čl. 130", "paragraph": 2, "old": "propisima ovlašten,",
             "new": "propisima ovlašćen,"},
        ] + gazette_corrections(STRICT_67_20),
        "notes": [
            "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid), so "
            "the text is the original act (Službeni glasnik Republike Srpske 67/20, 10 July 2020, in force on the eighth "
            "day after publication) with the Zakon o izmjenama i dopunama Zakona o visokom obrazovanju (107/24, 12 "
            "December 2024, in force on the eighth day after publication, 30 articles) applied by hand (MH-240), as "
            "recorded edit by edit in scripts/corpus/amendments/rs-zakon-o-visokom-obrazovanju.json and rebuilt by "
            "scripts/corpus/rs_education.py.",
            "No other amendment: the National Assembly's list of adopted laws (full-text filter 'visokom obrazovanju', "
            "checked 2026-12-13) shows 107/24 as the only amending law after 67/20 (the earlier entries amend the "
            "previous Zakon o visokom obrazovanju, 73/10 … 40/20, which 67/20 čl. 151 repealed); 107/24 čl. 1 cites the "
            "act as 'broj 67/20' alone, and a commercial consolidation (paragraf.ba, used only to look for amendments) "
            "lists '67/2020 i 107/2024'. No decision of the Constitutional Court of Republika Srpska or of BiH on this act "
            "was found (the RS court's search form did not answer automated requests; the BiH court's decision U-21/23, "
            "Službeni glasnik BiH 9/24, concerns the RS Zakon o obezbjeđenju kvaliteta u visokom obrazovanju, not this act).",
            "Sources. The text is the Assembly's adopted Latin text of each law (narodnaskupstinars.net, law pages "
            "'Zakon o visokom obrazovanju', gazette 67/20, and 'Zakon o izmjenama i dopunama Zakona o visokom "
            "obrazovanju', gazette 107/24). Its paragraph numbers '(1)', item numbers '1)' and sub-item numbers '1.' are "
            "Word list numbering in the DOCX, written into the text by fetch_act.py --word-numbering; they run without a "
            "gap in every article and match the provisions 107/24 cites (e.g. čl. 81 st. 1 t. 1 podt. 2). Both laws were "
            "checked word by word against their gazette pages (Cyrillic edition, text layer): 67/20 as posted by the "
            "Faculty of Law of the University of East Sarajevo (pravni.ues.rs.ba), 107/24 as posted by the University of "
            "Banja Luka (unibl.org); both are copies of the gazette issue's pages, the gazette's own site needs a login.",
            "Checked against the 67/20 gazette page: after transliteration, ignoring whitespace, hyphens, case and "
            "punctuation, the texts differ only in the words corrected here to the gazette's wording: 'slobody' → "
            "'slobodu' (čl. 6 st. 2 t. 1), 'korištenje' → 'korišćenje' (čl. 15 st. 5, 70 st. 2), 'U cilju' / 'u cilju' → "
            "'S ciljem' / 's ciljem' (čl. 32 st. 2, 130 st. 1), 'iskorištavanja' → 'iskorišćavanja' (čl. 34 st. 6, 66 "
            "st. 1), 'od čl. 81. do čl. 85.' → 'od člana 81. do člana 85.' (čl. 86), 'ovlašten' → 'ovlašćen' (čl. 130 st. "
            "2 t. 13) and 'ESTS' → 'ECTS' (29 times, čl. 15, 16, 22–25, 75, 81, 83–85). The gazette prints the abbreviation "
            "'ECTS' (defined in čl. 15 st. 1) in Latin letters in 14 places and in the other 29 with Cyrillic letters that "
            "look the same ('ЕСТS', 'EСТS', 'ЕCТS', 'ECТS': Cyrillic Е, С, Т mixed with Latin letters); the Assembly's "
            "Latin text transliterated those to 'ESTS'; read as 'ECTS'. "
            "Compared again with case and the punctuation marks . , ; : ( ) / "
            "(rs_education.py 'strict', "
            "strict_words; MH-361; quotation marks, hyphens and dashes are not compared): the "
            "adopted text differs in 32 places, each corrected to the gazette's wording (STRICT_67_20 in rs_education.py): "
            "items of lists the gazette ends with ';' where the adopted text has ',' (čl. 81–85 st. 1, 130 st. 2; 25), "
            "commas the gazette leaves out (čl. 10 st. 8, 131 st. 1), a full stop ending čl. 130 st. 2 t. 13), and "
            "capitals (titles of čl. 1 'Predmet Zakona' and čl. 133 'Imenovanje Savjeta'; čl. 149 st. 2 'važećeg "
            "zakona'). Kept as printed: čl. 130 st. 2 t. 7) ends with a colon in the gazette, likely a misprint for the "
            "semicolon of the other items. The PDF's 'fi' ligature ('Qualiﬁ cations', čl. 14) is read as 'fi'. "
            "Hyphenated compounds ('naučno-nastavna', 'umjetničko-nastavna') keep the Assembly's "
            "hyphen: the gazette breaks these words at its line ends, where a hyphen cannot be told from a line-end "
            "hyphen. 'python3 scripts/corpus/rs_education.py --compare' prints every word difference.",
            "Checked against the 107/24 gazette page: every paragraph, item and word that 107/24 inserts appears in both "
            "the Assembly's adopted text and the gazette page (in čl. 18, the new čl. 75, the gazette prints 'ECTS' twice "
            "with Cyrillic look-alike letters, read as 'ECTS'). The adopted text and the gazette page differ only in 'dodaje se zapeta' / "
            "'додају се запета' in the amending sentence of čl. 25 and in the gazette's punctuation: compared word by word "
            "and again keeping case and the marks . , ; : ( ) / (rs_education options 'compare' and 'strict' for amending "
            "laws, MH-381; the page's running header, which the text layer puts inside čl. 12, is removed), the amending "
            "law's own wording differs in a comma before 'koji glasi (glase)' after the number of a new paragraph (8 times), "
            "commas around 'koji postaje stav 6' (čl. 12) and no comma after the citation of the act (čl. 1), each written "
            "as the gazette prints it (gazette_wording, gazette_wording_all). Every inserted text was found in the gazette "
            "page with its case too; no text of the act changed.",
            "How 107/24 was read: čl. 7, 20 and 23 put the number '(1)' before the single paragraph of čl. 41, 81 and 100 "
            "and then add paragraphs. Where 107/24 renumbers paragraphs ('Dosadašnji st. 3, 4, 5. i 6. postaju st. 4, 5, "
            "6. i 7.'; čl. 40, 62, 64, 69, 74 and 103 of the act) the numbers '(N)' are changed. čl. 18 replaces the "
            "whole of čl. 75; its title 'Uslovi za upis naredne godine studija' stays. čl. 20 changes 'naučnim časopisima "
            "i zbornicima' in podtačka 2 of t. 1), 2) and 3) of čl. 81 st. 1 and deletes 'u nastavi' in podtačka 1 of "
            "t. 2) and 3); each edit finds its podtačka by the words around the change. čl. 11 (čl. 61 st. 2) and čl. 25 "
            "(čl. 104 st. 4) make two additions each; they are recorded as two edits.",
            "Cross-references to renumbered paragraphs are changed only where 107/24 says so (čl. 62 st. 6, 103 st. 6, 123 "
            "st. 1, 5 and 6). Two are left pointing at a paragraph that now says something else, kept as published: čl. 131 "
            "st. 1 t. 8) fines a failure to submit the estimate of funds 'u skladu sa članom 69. stav 5.', but that "
            "estimate is now čl. 69 st. 4 (st. 5 is the report on enrolled students), and čl. 135 cites 'standarda za "
            "akreditaciju … iz člana 40. stav 3.', but 107/24 deleted that paragraph and čl. 40 st. 3 is now 'Javne "
            "isprave mogu izdavati samo akreditovane visokoškolske ustanove.'",
            "Language as published: ijekavian throughout. Kept as published: the article titles stand above 'Član N.' "
            "and are recorded as 'heading'; seven are printed over two lines and are joined by a space (čl. 33, 41, 81, 82, "
            "83, 85, 125). Articles whose paragraphs the source does not number (čl. 1, 3, 4, 12, 22, 23, 43, 44, 82, 83, 85, 86, "
            "88, 89, 93, 117, 133, 135–137, 141–143, 146–148, 151, 152) have one paragraph each.",
        ],
    },
    {
        "slug": "zakon-o-osnovnom-vaspitanju-i-obrazovanju",
        "title": "Zakon o osnovnom vaspitanju i obrazovanju",
        "gazette": "Službeni glasnik Republike Srpske 81/22, 59/26",
        "strict": True,   # compared with the gazette page with case and punctuation too (rs_education.strict_words, MH-361)
        "base": {"act": "81/22", "url": ASSEMBLY + "lat%20Zakon%20o%20osnovnom%20vaspitanju%20i%20obrazovanju_la.zip",
                 "file": "lat_Zakon_o_osnovnom_vaspitanju_i_obrazovanju_la.zip"},
        # The adopted text is a legacy .doc: its Word list numbers ("1)", some "(2)") are not in the text and are
        # taken from the gazette page (restore_labels).
        "labels_from_gazette": True,
        "gazette_pages": {
            # Copy of the 81/22 issue's pages posted by JU OŠ "Branko Radičević" Banja Luka, read from the Wayback
            # Machine (the school's file is gone).
            "81/22": {"url": "https://web.archive.org/web/20251007150542id_/https://www.brankoradicevic.com/uploads/"
                             "5/9/1/8/5918968/zakon-o-osnovnom-obrazovanju-2022.pdf",
                      "file": "zakon-o-osnovnom-obrazovanju-2022.pdf",
                      "start": "ЗАКОН\nО ОСНОВНОМ ВАСПИТАЊУ И ОБРАЗОВАЊУ", "end": "Број: 02/1-021-673/22",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\n", "\nЖиро рачуни:")]},
        },
        "amendments": [
            # No gazette page of 59/26 was found; the inserted text is checked against the adopted text only.
            {"act": "59/26", "url": "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
                                    "javna_rasprava/Zak%20o%20izmj%20i%20dop%20Zak%20o%20osnovnom%20vaspit_0.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_osnovnom_vaspit_0.zip", "end": "Broj: 02/1-021-797/26"},
        ],
        "corrections": [],
        "notes": NOTES_OSNOVNO,
    },
    {
        "slug": "zakon-o-srednjem-obrazovanju-i-vaspitanju",
        "title": "Zakon o srednjem obrazovanju i vaspitanju",
        "gazette": "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26",
        "strict": True,   # compared with the gazette page with case and punctuation too (rs_education.strict_words, MH-361)
        "base": {"act": "41/18", "url": ASSEMBLY + "Zakon%20o%20srednjem%20obrazovanju%20i%20vaspitanju_la.zip",
                 "file": "Zakon_o_srednjem_obrazovanju_i_vaspitanju_la.zip"},
        # No copy of the 41/18 gazette page was found. The check is against the Cyrillic text the Ministry of
        # Education and Culture posted as the version sent to the gazette ("verzija za Sl. glasnik"), read from
        # the Wayback Machine (vladars.net is unreachable).
        "gazette_pages": {
            "41/18": {"url": "https://web.archive.org/web/20180712193529id_/http://www.vladars.net:80/sr-SP-Cyrl/"
                             "Vlada/Ministarstva/mpk/Documents/Zakon%20o%20srednjem%20obrazovanju%20verzija%20za%20"
                             "sl%20glasnik%20NS.pdf",
                      "file": "Zakon_o_srednjem_obrazovanju_verzija_za_sl_glasnik_NS.pdf",
                      "start": "ЗАКОН\nО СРЕДЊЕМ ОБРАЗОВАЊУ И ВАСПИТАЊУ", "end": "Број: 02/1-021-137/18"},
            # Copy of the 92/20 issue's pages (text layer) posted by JU Gimnazija Prnjavor; `drop` removes the
            # issue's masthead (inside the law's čl. 5) and a running header.
            "92/20": {"url": PRNJAVOR + "15-11-23-0806210.pdf", "file": "gimnazija_prnjavor_92-20.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О СРЕДЊЕМ", "end": "Број: 02/1-021-576/20",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Жиро рачуни:"),
                               ("18.9.2020. СЛУЖБЕНИ ГЛАСНИК", "Број 92 3")]},
        },
        # The amending acts in order. 35/20 is a decree with force of law: no Assembly text exists, and the only copy
        # found (the gazette pages, posted by JU Gimnazija Prnjavor) is drawn as vector outlines with no text layer,
        # so its edits were transcribed from renderings (render_outlines.py) and are not machine-checked. The
        # adopted texts of 92/20 and 55/23 differ from their gazette pages in a few words ("gazette_wording":
        # adopted wording -> gazette wording, put in before the check); the edits follow the gazette. 92/20 is
        # compared word by word with its gazette page (copy of the issue's pages, JU Gimnazija Prnjavor); the 55/23
        # copy there is drawn as outlines too and was compared by reading renderings ("outline_copy").
        "amendments": [
            {"act": "35/20", "url": PRNJAVOR + "15-11-23-0805190.pdf", "file": "gimnazija_prnjavor_35-20.pdf",
             "transcribed": True},
            {"act": "92/20", "url": ASSEMBLY + "Pr%20%20zak%20izmj%20%20i%20dop%20%20Zak%20srednjem%20obraz%20i%20vasp"
                                               "%20LAT_la.zip",
             "file": "Pr_zak_izmj_i_dop_Zak_srednjem_obraz_i_vasp_LAT_la.zip", "end": "Broj: 02/1-021-576/20",
             "gazette_wording": GAZETTE_WORDING_92_20 + [
                 # the strict comparison (MH-381): no comma after the citation, and the new st. 5 and 6 of čl. 44 quoted
                 # together, as the gazette's "dodaju se novi st. 5. i 6" (above) says
                 ("35/20), u članu", "35/20) u članu"),
                 ("odgovarajućim normativima.“\n„(6) Za učenika", "odgovarajućim normativima.\n(6) Za učenika")],
             "compare": True, "strict": True,
             # the gazette's house style, found by the strict comparison (MH-381): a full stop after the quotation mark
             # that closes a quoted text, and "dodaje se novi stav 6, koji glasi:", "nova tačka 13), koja glasi:"
             "gazette_wording_all": [('.“\n', '.“.\n', 25), (". koji glas", ", koji glas", 13),
                                     (") koja glas", "), koja glas", 3)]},
            {"act": "55/23", "url": ASSEMBLY + "Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20srednjem%20vaspitanju"
                                               "%20i%20obrazovanju_la.zip",
             "file": "Zakon_o_izmjenama_i_dopunama_Zakona_o_srednjem_vaspitanju_i_obrazovanju_la.zip",
             "end": "Broj: 02/1-021-633/23", "gazette_wording": GAZETTE_WORDING_55_23,
             "outline_copy": {"url": PRNJAVOR + "15-11-23-0807220.pdf", "file": "gimnazija_prnjavor_55-23.pdf"}},
            # No gazette page of 59/26 was found; the inserted text is checked against the adopted text only.
            {"act": "59/26", "url": "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
                                    "javna_rasprava/Zak%20o%20izmj%20i%20dop%20Zak%20o%20srednjem%20obrazov.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_srednjem_obrazov.zip", "end": "Broj: 02/1-021-798/26"},
        ],
        "corrections": [],
        "notes": NOTES_SREDNJE,
    },
    {
        "slug": "zakon-o-predskolskom-vaspitanju-i-obrazovanju",
        "title": "Zakon o predškolskom vaspitanju i obrazovanju",
        "gazette": "Službeni glasnik Republike Srpske 100/25, 59/26",
        "strict": True,   # compared with the gazette page with case and punctuation too (rs_education.strict_words, MH-361)
        "published": {"issue": "100/25", "date": "2025-11-18",
                      "source": "masthead of Službeni glasnik Republike Srpske 100/25 ('Уторак, 18. новембар 2025. године')"},
        "base": {"act": "100/25", "url": ASSEMBLY + "la/lat_zakon_o_predskolskom_vaspitanju_i_obrazovanju.zip",
                 "file": "lat_zakon_o_predskolskom_vaspitanju_i_obrazovanju.zip"},
        # The adopted text is a legacy .doc: its Word list numbers ("(1)", "1)") are not in the text and are taken from
        # the gazette page (restore_labels; MH-423).
        "labels_from_gazette": True,
        "gazette_pages": {
            # Copy of the 100/25 issue's pages (text layer) posted by Savez sindikata Republike Srpske (the RS trade union
            # confederation), moved from /2025/11/ to /2026/07/ (MH-418 found the old link dead); `drop` removes the
            # issue's masthead (inside čl. 5).
            "100/25": {"url": "https://savezsindikatars.org/wp-content/uploads/2026/07/zakon-o-predskolskom-25.pdf",
                       "file": "zakon-o-predskolskom-25.pdf",
                       "start": "З А К О Н\nО ПРЕДШКОЛСКОМ ВАСПИТАЊУ И ОБРАЗОВАЊУ", "end": "Број: 02/1-021-1360/25",
                       "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "552-030-00026976-18")],
                       "layer_fixes": [("правни факултет, 2)рачуновођеможеобављатилицесазавршенимпрвим циклусом",
                                        "правни факултет,\n2) рачуновође може обављати лице са завршеним првим циклусом"),
                                       ("(7)Услучајуизстава6.овогчлана,привреднодруштво,",
                                        "(7) У случају из става 6. овог члана, привредно друштво,"),
                                       ("(2)Угрупудиректнихииндиректнихтрошковаисхране",
                                        "(2) У групу директних и индиректних трошкова исхране")]},
        },
        "amendments": [
            # No gazette page of 59/26 was found; the inserted text is checked against the adopted text only.
            {"act": "59/26", "url": "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
                                    "javna_rasprava/Zak%20o%20izmj%20i%20dop%20Zak%20o%20predskol%20vaspit.zip",
             "file": "Zak_o_izmj_i_dop_Zak_o_predskol_vaspit.zip", "end": "Broj: 02/1-021- 796/26"},
        ],
        # where the adopted text words 100/25 otherwise than the gazette page; the text follows the gazette
        "corrections": gazette_corrections([
            ("čl. 21", 4, "programu rada vraća ga", "programu rada, vraća ga"),
            ("čl. 40", 3, "poštujući pri tom princip", "poštujući pri tome princip"),
            ("čl. 42", 1, "i djetata sa smetnjama", "i djeteta sa smetnjama"),
            ("čl. 66", 6, "radnog odnosa prestaje mu", "radnog odnosa, prestaje mu"),
            ("čl. 104", 5, "utrošku sredstva u skladu", "utrošku sredstava u skladu"),
        ]),
        "notes": NOTES_PREDSKOLSKO,
    },
]


def folder(act: dict) -> Path:
    return ROOT / "corpus" / "rs" / act["slug"]


_fetched: dict[tuple[Path, str], bytes] = {}   # one download per file and run (MH-404: six gazette pages in one PDF)


def fetch(act: dict, source: dict, offline: bool) -> bytes:
    path = folder(act) / "raw" / source["file"]
    if offline:
        return path.read_bytes()
    if (path, source["url"]) in _fetched:
        return _fetched[path, source["url"]]
    request = urllib.request.Request(source["url"], headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    _fetched[path, source["url"]] = raw
    return raw


def gazette_text(act: dict, key: str, offline: bool) -> str:
    """The act's text on its gazette page, Cyrillic, without the issue's masthead. Lines "Члан N." are protected
    from pdf_text.py's header detection, which drops some of them at the top of a column (81/22)."""
    from pdf_text import pdf_lines  # noqa: PLC0415
    page = act["gazette_pages"][key]
    if page.get("transcription"):   # a scan without a text layer, transcribed from a rendering (RS 111/21, MH-310)
        fetch(act, page, offline)   # kept in raw/
        text = page["transcription"]
    elif page.get("decode") == "shifted_cyrillic":   # letters on shifted code points (RS 67/13, MH-302)
        from shifted_cyrillic import gazette_lines  # noqa: PLC0415
        text = "\n".join(gazette_lines(fetch(act, page, offline)))
    elif page.get("decode") == "yu_font":   # Cyrillic letters drawn on ASCII code points, read as Latin (RS 34/06, MH-403; RS 124/08, MH-404)
        from yu_font import gazette_lines  # noqa: PLC0415
        text = "\n".join(gazette_lines(fetch(act, page, offline)))
    elif page.get("decode") == "yu_cyrillic":   # the same, read as the Cyrillic it prints (RS 34/06, MH-413)
        from yu_font import cyrillic_paragraphs  # noqa: PLC0415
        text = "\n".join(t for t, _ in cyrillic_paragraphs(fetch(act, page, offline)))
    else:
        # "syllable_spaces": spaces at every hyphenation point dropped (pdf_text.syllable_space; RS 134/11, MH-405)
        text = "\n".join(pdf_lines(fetch(act, page, offline), ARTICLE, page.get("syllable_spaces", False)))
    # "end": None when the copy stops before the act's end (RS Zakon o porezu na dohodak 60/15: the Ministry of
    # Finance's PDF holds the pages up to čl. 73; "through" names the last article it prints, MH-292)
    text = text[text.index(page["start"]):text.index(page["end"]) if page["end"] is not None else len(text)]
    # strings removed, each found exactly once: a running header the text layer puts inside a paragraph (RS 132/22, MH-341)
    for stray in page.get("remove", []):
        if text.count(stray) != 1:
            raise SystemExit(f"{act['slug']}: gazette {key}: {stray!r} found {text.count(stray)} times")
        text = text.replace(stray, "")
    for start, end in page.get("drop", []):
        i = text.index(start)
        j = text.index("\n", text.index(end, i) + len(end))
        text = text[:i] + text[j:]
    # "superscripts": a digit set as a superscript, which pdf_text.py marks with private-use characters ('м\ue0002\ue001'),
    # read as the superscript sign it prints ('м²'; RS Zakon o poljoprivrednom zemljištu 14/10, MH-471)
    if page.get("superscripts"):
        text = re.sub("\ue000([23])\ue001", lambda m: {"2": "²", "3": "³"}[m.group(1)], text)
    # (as extracted, as printed): words the text layer runs together, with the line break before an item lost
    # ("2)рачуновођеможеобављати…", RS 100/25 čl. 61 st. 2, MH-423); each found exactly once, and the repair may only add
    # whitespace (every other character stays as extracted).
    for extracted, printed in page.get("layer_fixes", []):
        if text.count(extracted) != 1 or re.sub(r"\s", "", extracted) != re.sub(r"\s", "", printed):
            raise SystemExit(f"{act['slug']}: gazette layer fix {extracted!r}: found {text.count(extracted)} times, "
                             "or it changes more than whitespace")
        text = text.replace(extracted, printed)
    # "lookalikes": Latin letters typed for their Cyrillic look-alikes, inside a Cyrillic word ('употребa') or as a
    # one-letter or two-letter word in lower case between Cyrillic words ('je', 'a', 'o'), read as the Cyrillic letters
    # (lookalikes(); RS Zakon o uređenju prostora i građenju 40/13, MH-490). Units in Latin letters ('m', 'kg', 'ha') hold
    # letters that have no look-alike and are not touched.
    if page.get("lookalikes"):
        text = lookalikes(text)[0]
        text = re.sub(r"(?<!\w)[aeojpcxy]{1,2}(?!\w)", lambda m: "".join(LOOKALIKES[c] for c in m.group(0)), text)
    # (as printed, as read): misprinted article headings ("Члана 267.") read as headings; each found exactly once.
    for printed, read in page.get("misprints", []):
        if text.count(printed) != 1:
            raise SystemExit(f"{act['slug']}: gazette misprint {printed!r} found {text.count(printed)} times")
        text = text.replace(printed, read)
    return text


def as_latin(text: str) -> str:
    """Latin script; 'ECTS' typed with Cyrillic look-alike letters (the gazette mixes 'Е', 'С', 'Т' with Latin
    letters: 'ЕСТS', 'EСТS', …) is read as 'ECTS'."""
    return latin(re.sub(r"(?<!\w)[ЕE][СC][ТT][СSЅ](?!\w)", "ECTS", text))


def words(text: str) -> list[str]:
    return re.findall(r"\w+", as_latin(text).casefold())


def strict_words(text: str) -> list[str]:
    """Words keeping their case, and the punctuation marks . , ; : ( ) / as tokens of their own (the 'strict' comparison,
    MH-342). A word in capitals is folded: the transliteration writes Cyrillic 'Љ', 'Њ' in capitals as 'Lj', 'Nj'
    ('LjUDSKIM'), the Latin text 'LJ'. The PDF's 'fi' ligature is read as 'fi' (RS 67/20 'Qualiﬁ cations', MH-361;
    RS 94/15 'ﬁ rst', MH-362)."""
    return [t.casefold() if t.replace("j", "J").isupper() else t
            for t in re.findall(r"\w+|[.,;:()/]", as_latin(text).replace("ﬁ", "fi"))]



def case_squeeze(text: str) -> str:
    """squeeze() keeping case (the strict lookup of inserted text, MH-372); a word in capitals is folded, as in
    strict_words(), and so is a word that turns to capitals after its first letter ('LjUDSKA' from Cyrillic 'ЉУДСКА')."""
    text = as_latin(text).replace("ﬁ", "fi")
    text = re.sub(r"\w+", lambda m: m.group(0).casefold() if m.group(0).replace("j", "J").isupper() else m.group(0), text)
    return re.sub(r"[\s\-–—­„“”\"']", "", text)


def squeeze(text: str) -> str:
    """Latin, lower case, without whitespace, hyphens, dashes, quotation marks and the PDF's 'fi' ligature."""
    return re.sub(r"[\s\-–—­„“”\"']", "", as_latin(text).replace("ﬁ", "fi")).casefold()


LATIN_DIGRAPHS = {"nj": "њ", "Nj": "Њ", "NJ": "Њ", "lj": "љ", "Lj": "Љ", "LJ": "Љ", "dž": "џ", "Dž": "Џ", "DŽ": "Џ"}
LATIN_LETTERS = dict(zip("abcčćdđefghijklmnoprsštuvzžABCČĆDĐEFGHIJKLMNOPRSŠTUVZŽ",
                         "абцчћдђефгхијклмнопрсштувзжАБЦЧЋДЂЕФГХИЈКЛМНОПРСШТУВЗЖ"))
ROMAN = re.compile(r"^([IVXL]+) (?:- )?")


def cyrillic(text: str, keep: frozenset = frozenset()) -> str:
    """Serbian Latin in Cyrillic letters: nj, lj, dž as њ, љ, џ (an act whose gazette page prints no 'нј', 'лј' or 'дж';
    the comparison with the Cyrillic page checks it), other characters kept. RS 34/06, MH-413. keep: words the Cyrillic
    edition prints in Latin ('clausula intabulandi', RS Zakon o stvarnim pravima; act option "latin_words", MH-412)."""
    if keep:
        return re.sub(r"\w+", lambda m: m.group(0) if m.group(0) in keep else cyrillic(m.group(0)), text)
    text = re.sub(r"nj|Nj|NJ|lj|Lj|LJ|dž|Dž|DŽ", lambda m: LATIN_DIGRAPHS[m.group(0)], text)
    if re.search(r"[qwxyQWXY]", text):
        raise SystemExit(f"no Cyrillic letter for {text!r}")
    return "".join(LATIN_LETTERS.get(c, c) for c in text)


def cyrillic_part(part: str, keep: frozenset = frozenset()) -> str:
    """A division title in Cyrillic, its Roman numeral kept Latin (the gazette sets it in a Latin font) and followed by
    ' - ', as the gazette prints it ('I - ОСНОВНЕ ОДРЕДБЕ'); each level of 'A / B'. The words after the numeral are all
    Cyrillic: keep does not apply to them (the conjunction 'I' in 'IX - ПРЕЛАЗНЕ И ЗАВРШНЕ ОДРЕДБЕ' where keep holds the
    numeral 'I', RS Zakon o poljoprivrednom zemljištu, MH-471)."""
    out = []
    for level in part.split(" / "):
        m = ROMAN.match(level)
        out.append(f"{m.group(1)} - {cyrillic(level[m.end():])}" if m else cyrillic(level, keep))
    return " / ".join(out)


def cyrillic_articles(articles: list[dict], keep: frozenset = frozenset()) -> list[dict]:
    """The articles in Cyrillic: paragraphs, titles and division and section titles ('article' stays Latin)."""
    out = []
    for a in articles:
        b = dict(a, paragraphs=[cyrillic(p, keep) for p in a["paragraphs"]])
        for key in ("heading", "section"):
            if a.get(key):
                b[key] = cyrillic(a[key], keep)
        if a.get("part"):
            b["part"] = cyrillic_part(a["part"], keep)
        out.append(b)
    return out


def latin_edits(edits: list[dict]) -> list[dict]:
    """An edit list's Cyrillic words in Latin letters (the same edits applied to the Latin text, the check of the
    conversion): every string but 'by', 'article' and 'op'."""
    def walk(value, key=""):
        if key in ("by", "article", "op") and isinstance(value, str):
            return value
        if isinstance(value, str):
            return latin(value)
        if isinstance(value, list):
            return [walk(v) for v in value]
        if isinstance(value, dict):
            return {k: walk(v, k) for k, v in value.items()}
        return value
    out = [walk(e) for e in edits]
    # a division title is written 'V - ЛЕГАЛИЗАЦИЈА' in the Cyrillic text and 'V LEGALIZACIJA' in the Latin one
    # (cyrillic_part): an edit that names one ('delete_title', RS 84/19, MH-490) names it in each form
    for e in out:
        if e.get("field") == "part":
            for key in ("expect", "text", "old", "new"):
                if isinstance(e.get(key), str):
                    e[key] = " / ".join(ROMAN.sub(lambda m: m.group(1) + " ", level, count=1) for level in e[key].split(" / "))
    return out


def cyrillic_tokens(text: str) -> list[str]:
    """Words keeping their letters and case, untransliterated, and the marks . , ; : ( ) / and quotation marks as tokens
    of their own (the comparison with a Cyrillic gazette page, MH-413). 'Član' is the heading act_words() writes."""
    return re.findall(r"\w+|[.,;:()/„“”\"]", text.replace("Član ", "Члан "))


def cyrillic_differences(articles: list[dict], title: str, gazette: str, title_below: bool = False) -> list[str]:
    """Token differences (cyrillic_tokens) between Cyrillic articles and the Cyrillic gazette page; a difference that
    vanishes without whitespace (a word the PDF splits at a line end) is left out."""
    ours, where = act_words(articles, title.upper(), cyrillic_tokens, title_below)
    theirs = cyrillic_tokens(gazette)
    out = []
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        a, b = " ".join(ours[i1:i2]), " ".join(theirs[j1:j2])
        if op != "equal" and re.sub(r"\s", "", a) != re.sub(r"\s", "", b):
            out.append(f"{where[min(i1, len(where) - 1)]}: {a or '∅'} | gazette: {b or '∅'}")
    return out


def letter_mismatches(cyrillic_text: list[dict], latin_text: list[dict]) -> list[str]:
    """Where the Cyrillic articles, back in Latin letters (rs_zoup.latin), are not the Latin articles letter for letter
    ('NJ', 'LJ', 'DŽ' in capitals read as 'Nj', 'Lj', 'Dž', as latin() writes them; a division title's ' - ' after its
    numeral left out)."""
    def norm(text: str) -> str:
        return text.replace("NJ", "Nj").replace("LJ", "Lj").replace("DŽ", "Dž")

    out = []
    if len(cyrillic_text) != len(latin_text):
        return [f"{len(cyrillic_text)} articles against {len(latin_text)}"]
    for c, l in zip(cyrillic_text, latin_text):
        if c["article"] != l["article"] or len(c["paragraphs"]) != len(l["paragraphs"]):
            out.append(f"{c['article']}: not {l['article']} or another number of paragraphs")
            continue
        pairs = list(zip(c["paragraphs"], l["paragraphs"])) + [(c.get(k, ""), l.get(k, "")) for k in ("heading", "section")]
        pairs.append((" / ".join(ROMAN.sub(r"\1 ", x) for x in c.get("part", "").split(" / ")), l.get("part", "")))
        out += [f"{c['article']}: {latin(x)[:60]!r} | {y[:60]!r}" for x, y in pairs if latin(x) != norm(y)]
    return out


def cyrillic_squeeze(text: str) -> str:
    """The text without whitespace, hyphens, dashes and quotation marks, letters and case kept (MH-413)."""
    return re.sub(r"[\s\-–—­„“”\"']", "", text)


LOOKALIKES = dict(zip("aeojpcxyAEOJPCXYTMHKB", "аеојрсхуАЕОЈРСХУТМНКВ"))


def lookalikes(text: str) -> tuple[str, list[str]]:
    """The text with Latin letters typed for their Cyrillic look-alikes inside a Cyrillic word read as the Cyrillic
    letters ('којe' on the RS 107/19 page, 'рјешавањa' in the Assembly's Cyrillic 21/26; MH-412), and the words so read."""
    found = []

    def fix(m: re.Match) -> str:
        if not re.search(r"[A-Za-z]", m.group(0)):
            return m.group(0)
        found.append(m.group(0))
        return "".join(LOOKALIKES.get(c, c) for c in m.group(0))
    return re.sub(r"\w*[а-яА-ЯђјљњћџЂЈЉЊЋЏ]\w*", fix, text), found


def act_words(articles: list[dict], title: str, tokens=words, title_below: bool = False) -> tuple[list[str], list[str]]:
    """The act's words in reading order (title, division titles, section titles, article titles, headings, text)
    and, for each word, the article it belongs to. A division title ("DIO / glava") and a section title ("4. … / 1) …")
    are read where they change, each level once. title_below: the article's title is read after its heading "Član N."
    (MH-390)."""
    out, where, parts = tokens(title), [""] * len(tokens(title)), set()
    section: list[str] = []
    part: list[str] = []
    for a in articles:
        text = ""
        if a.get("part") and a["part"] not in parts:
            # a division title of several levels ("PRVI DIO / II PREDMET …") is read where it changes, each level once
            # (MH-389)
            parts.add(a["part"])
            levels = a["part"].split(" / ")
            k = 0
            while k < min(len(levels), len(part)) and levels[k] == part[k]:
                k += 1
            text = " ".join(levels[k:]) + " "
            part = levels
            section = []
        levels = a.get("section", "").split(" / ") if a.get("section") else []
        k = 0
        while k < min(len(levels), len(section)) and levels[k] == section[k]:
            k += 1
        text += " ".join(levels[k:]) + " "
        section = levels
        number = a["article"].removeprefix("čl. ")
        text += (f"Član {number}. {a.get('heading', '')} " if title_below else f"{a.get('heading', '')} Član {number}. ") \
            + " ".join(a["paragraphs"])
        w = tokens(text)
        out += w
        where += [a["article"]] * len(w)
    return out, where


def spaced_differences(articles: list[dict], title: str, gazette: str, strict: bool = False) -> list[str]:
    """Differences from a gazette page whose text layer spaces words into syllables ('за ко ном', RS 6/12, MH-391), so
    words do not line up: both texts are cut at the article headings ('Član N', in the act's order) and each piece is
    compared letter by letter, without whitespace (strict: keeping case and the marks of strict_words(), which still
    decides per spaced piece whether a word in capitals is folded). A difference is printed with the letters before it,
    under the article whose text (or the titles after it) holds it."""
    tokens = strict_words if strict else words
    ours, _ = act_words(articles, title.upper() if strict else title, tokens)
    theirs = tokens(gazette)

    def cuts(toks: list[str]) -> list[int]:
        out, k = [0], 0
        for a in articles:
            number = a["article"].removeprefix("čl. ")
            while k + 1 < len(toks) and not (toks[k].casefold() == "član" and toks[k + 1] == number):
                k += 1
            out.append(k)
        return out + [len(toks)]

    mine, other = cuts(ours), cuts(theirs)
    names = ["title"] + [a["article"] for a in articles]
    out = []
    for n, name in enumerate(names):
        x, y = "".join(ours[mine[n]:mine[n + 1]]), "".join(theirs[other[n]:other[n + 1]])
        if x == y:
            continue
        for op, k1, k2, l1, l2 in difflib.SequenceMatcher(None, x, y, autojunk=False).get_opcodes():
            if op != "equal":
                out.append(f"{name}: …{x[max(0, k1 - 30):k1]}[{x[k1:k2]}] | gazette: [{y[l1:l2]}]")
    return out


def differences(articles: list[dict], title: str, gazette: str, everything: bool = False,
                strict: bool = False, spaced: bool = False, title_below: bool = False) -> list[str]:
    """Word differences between the articles and the gazette page; unless everything, those that vanish without
    whitespace and hyphens (words the PDF splits or joins at line ends) are left out. strict: case and the punctuation
    marks of strict_words() count too (a word the PDF splits at a line end is still left out). spaced: the gazette's
    text layer spaces words into syllables (spaced_differences())."""
    if spaced:
        return spaced_differences(articles, title, gazette, strict)
    tokens = strict_words if strict else words
    ours, where = act_words(articles, title.upper() if strict else title, tokens, title_below)   # the gazette prints titles in capitals
    theirs = tokens(gazette)
    out = []
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        if op == "equal":
            continue
        a, b = " ".join(ours[i1:i2]), " ".join(theirs[j1:j2])
        if not everything and (re.sub(r"\s", "", a) == re.sub(r"\s", "", b) if strict else squeeze(a) == squeeze(b)):
            continue
        out.append(f"{where[min(i1, len(where) - 1)]}: {a or '∅'} | gazette: {b or '∅'}")
    return out


def law_differences(adopted: str, gazette: str, strict: bool = False) -> list[str]:
    """Word differences between an amending law's adopted text and its gazette page (as differences(); strict: case
    and the punctuation marks of strict_words() count too, MH-372)."""
    tokens = strict_words if strict else words
    ours, theirs = tokens(adopted), tokens(gazette)
    out = []
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        a, b = " ".join(ours[i1:i2]), " ".join(theirs[j1:j2])
        if op != "equal" and (re.sub(r"\s", "", a) != re.sub(r"\s", "", b) if strict else squeeze(a) != squeeze(b)):
            out.append(f"… {' '.join(ours[max(0, i1 - 5):i1])}: {a or '∅'} | gazette: {b or '∅'}")
    return out


def spaced_law_differences(adopted: str, gazette: str) -> list[str]:
    """Differences between an amending law's adopted text and a gazette page whose text layer spaces words into syllables
    ('За ко на', RS 95/11, MH-404): both are compared letter by letter, without whitespace, hyphens, quotation marks and
    the marks . , ; : ( ) / (punctuation is not compared). A difference is printed with the letters before it."""
    x, y = (re.sub(r"[.,;:()/]", "", squeeze(t)) for t in (adopted, gazette))
    return [f"…{x[max(0, i1 - 30):i1]}[{x[i1:i2]}] | gazette: [{y[j1:j2]}]"
            for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, x, y, autojunk=False).get_opcodes() if op != "equal"]


LABEL = re.compile(r"^(\(\d+\)|\d+\)|\d+\.|[a-zа-шђјљњћџ]\))\s+")
DASHED = re.compile(r"^(\(\d+\)|\d+\)|\d+\.|[a-zа-шђјљњћџ]\)|-)\s+")
HEADING = re.compile(r"^Član \d+[a-z]?\.$")


def restore_labels(lines: list[str], gazette: str, skip_titles: bool = False, dashes: bool = False,
                   loose: bool = False, title_below: bool = False) -> tuple[list[str], int]:
    """Puts the paragraph and item numbers ("(2)", "1)", "1.", "a)") that a legacy .doc keeps as Word list numbering,
    outside its text, back in front of the lines: each line of the act is matched, in order, with a numbered line of
    the gazette page that starts with the same words (Latin, whitespace and hyphens ignored; within the next 40
    numbered lines), and an unnumbered line takes that line's number. A number the line already has must be the
    gazette's. Returns the lines and the count of numbers put back; differences() then checks every word and number
    against the gazette page.

    skip_titles: a line right above "Član N." (an article title, title_above) or right below "GLAVA IX" (a chapter title)
    is never numbered, so that a short title is not matched with a list item of the same words further on (RS Zakon o
    bankama Republike Srpske, "Osnivački kapital", MH-318).
    dashes: indents ("- ") are put back too, as the gazette prints them (a .doc keeps them as list bullets).
    loose: lines are matched without punctuation (the adopted text and the gazette often differ in commas).
    title_below: a line right below "Član N." (the article's title, title_below) is never numbered, so that a title is not
    matched with the article's first paragraph when that starts with the same words (RS Zakon o premjeru i katastru
    nepokretnosti, "Kontrola tehničke dokumentacije", MH-403)."""
    pattern = DASHED if dashes else LABEL
    key = (lambda t: re.sub(r"\W", "", squeeze(t))) if loose else squeeze
    numbered = [(latin(m.group(1)), key(line[m.end():]))
                for line in gazette.split("\n") for m in [pattern.match(line)] if m]
    out, at, restored = [], 0, 0
    for k, line in enumerate(lines):
        if not line.strip() or HEADING.match(line) or (title_below and k > 0 and HEADING.match(lines[k - 1])):
            out.append(line)
            continue
        if skip_titles and ((k + 1 < len(lines) and HEADING.match(lines[k + 1]))
                            or (k > 0 and re.match(r"^GLAVA [IVXL]+$", lines[k - 1]))):
            # a numbered section title right above an article that has no title of its own ("4. Stvarne službenosti na
            # građevinskom zemljištu" over čl. 343, RS Zakon o stvarnim pravima, MH-389) takes the gazette line it equals,
            # so that the paragraph below is not matched with it
            own = pattern.match(line)
            if own:
                same = [j for j in range(at, min(at + 40, len(numbered)))
                        if numbered[j] == (latin(own.group(1)), key(line[own.end():]))]
                at = same[0] + 1 if same else at
            out.append(line)
            continue
        own = pattern.match(line)
        text = key(line[own.end():] if own else line)
        hit = None
        for k in range(at, min(at + 40, len(numbered))):
            theirs = numbered[k][1]
            n = min(len(text), len(theirs), 80)
            if (n >= 15 and text[:n] == theirs[:n]) or (len(text) >= 3 and text == theirs):
                hit = k
                break
        if hit is None:
            out.append(line)
            continue
        at = hit + 1
        label = numbered[hit][0]
        if own and own.group(1) != label:
            raise SystemExit(f"number {own.group(1)!r} where the gazette has {label!r}: {line[:60]!r}")
        out.append(line if own else f"{label} {line}")
        restored += 0 if own else 1
    return out, restored


def added_text(edit: dict) -> list[str]:
    """The words an edit puts into the act, to be found in the amending law. "added" names them where the difference of
    old and new cannot (words inserted before text that starts like them: 'u oblasti' after an insertion ending '…
    projekta' that begins 'u inženjersko-…', RS 90/23 čl. 8, MH-391)."""
    if "added" in edit:
        return [edit["added"]]
    if edit["op"] in ("insert_paragraph", "replace_paragraph"):
        return [edit["text"]]
    if edit["op"] == "replace_article":
        return list(edit["paragraphs"])
    if edit["op"] == "insert_article":
        new = edit["article"]
        return [t for t in [new.get("heading", "")] if t] + new["paragraphs"]
    if edit["op"] == "set_title":   # the title the amending act adds: the last level of "1. … / 1.1 …"
        return [edit["text"].split(" / ")[-1]]
    if edit["op"] == "replace":
        old, new = edit["old"], edit["new"]
        i = 0
        while i < min(len(old), len(new)) and old[i] == new[i]:
            i += 1
        j = 0
        while j < min(len(old), len(new)) - i and old[-1 - j] == new[-1 - j]:
            j += 1
        # a punctuation mark the amending law states in words ("dodaje se zapeta i riječi: …") is not looked up
        return [new[i:len(new) - j].strip(" .,;\n")]   # a point inserted between two others ends with a comma and a line break
    return []


def check_insertions(edits: list[dict], sources: dict[str, list[str]], transcribed: frozenset = frozenset(),
                     strict: dict[str, str] | None = None, gazette_only: frozenset = frozenset()) -> list[str]:
    """Every inserted paragraph and every word added by a replacement must appear in each text of its amending law
    (sources: act -> [adopted text, gazette text]). Paragraph numbers '(N) ', additions shorter than four
    letters (a renumbering, a deleted word) and the '(brisano)' of a deleted article are not looked up. Edits of a
    transcribed act (no machine-readable text) are not looked up. strict (act -> gazette text, MH-372): each text
    of that act must also be in that gazette text with its case (case_squeeze); a text not found there at all (in a
    part of the law the gazette copy does not print) is not reported again. gazette_only: acts whose one source is
    their gazette page (no adopted text was found; RS PIO 111/21, MH-393)."""
    problems = []
    squeezed = {act: [squeeze(t) for t in texts] for act, texts in sources.items()}
    cased = {act: (case_squeeze(text), squeeze(text)) for act, text in (strict or {}).items()}
    for edit in edits:
        act = edit["by"].split()[0]
        # "inflected": a case form of words the amending law names in one form ("riječi: 'strano pravno lice'
        # zamjenjuju se riječju: 'nerezident' u odgovarajućem padežu", RS profit tax 1/17 čl. 12), not printed in it
        # "relabel": points the amending law relabels or reorders ("tačka g) postaje tačka v), a tačka v) postaje tačka
        # g)", RS company law 100/11 čl. 18), whose text is the act's own (MH-303)
        if act in transcribed or edit.get("inflected") or edit.get("relabel"):
            continue
        for text in added_text(edit):
            bare = re.sub(r"^\(\d+\)\s*", "", text)
            # a deleted article ("Član 122. briše se."), also in a Cyrillic act ("(брисано)", MH-409)
            if len(re.sub(r"\W", "", bare)) < 4 or as_latin(bare) == "(brisano)":
                continue
            names = ("gazette page",) if act in gazette_only else ("adopted text", "gazette page")
            for name, source in zip(names, squeezed[act]):
                if squeeze(bare) not in source:
                    problems.append(f"{edit['by']}: not in the {name} of {act}: {text[:70]!r}")
            if act in cased and squeeze(bare) in cased[act][1] and case_squeeze(bare) not in cased[act][0]:
                problems.append(f"{edit['by']}: in the gazette page of {act} only with another case: {text[:70]!r}")
    return problems


def apply_text_fixes(lines: list[str], fixes: list[tuple[str, str, str]], slug: str) -> list[dict]:
    """Replaces, in place, the words of each fix (article, old, new) in the one line of that article that holds them;
    returns them as correction entries (for the count in meta.json)."""
    starts = [(i, f"čl. {m.group(1)}") for i, line in enumerate(lines) for m in [re.match(r"^Član (\d+[a-z]?)\.$", line)] if m]
    done = []
    for article, old, new in fixes:
        span = [(i, j) for (i, a), (j, _) in zip(starts, starts[1:] + [(len(lines), "")]) if a == article]
        if not span:
            raise SystemExit(f"{slug}: text fix: no {article}")
        hits = [k for k in range(*span[0]) if old in lines[k]]
        if len(hits) != 1 or lines[hits[0]].count(old) != 1:
            raise SystemExit(f"{slug}: text fix {old!r} in {article}: found {len(hits)} lines")
        lines[hits[0]] = lines[hits[0]].replace(old, new)
        done.append({"op": "replace", "article": article, "old": old, "new": new})
    return done


def excerpt_sequence(articles: list[dict], starts: set[str]) -> list[str]:
    """check_sequence for an excerpt ("chapters"): each kept chapter, from its first article (starts), must number its
    articles without a gap, as check_sequence asks of a whole act from čl. 1."""
    problems, group = [], []
    for a in articles + [None]:
        if (a is None or a["article"] in starts) and group:
            base = int(re.match(r"čl\. (\d+)", group[0]["article"]).group(1)) - 1
            shifted = [dict(g, article=re.sub(r"\d+", lambda m: str(int(m.group()) - base), g["article"], count=1))
                       for g in group]
            problems += [re.sub(r"čl\. (\d+)", lambda m: f"čl. {int(m.group(1)) + base}", p) for p in check_sequence(shifted)]
            group = []
        if a is not None:
            group.append(a)
    return problems


def build(act: dict, offline: bool, compare: bool) -> None:
    base = folder(act)
    raw = fetch(act, act["base"], offline)
    gazette = gazette_text(act, act["base"]["act"], offline)
    lines = lines_of(raw, act["base"]["file"], "", word_numbering=True)
    # (line as extracted, line as the gazette prints it): misprinted article headings ("Člana 177.") that the
    # splitter would not see; each must match exactly one line. New None: the line is dropped (its text was joined to
    # the line above by another fix: an article title the DOCX wraps after a comma, RS Zakon o poreskom postupku).
    for old, new in act.get("line_fixes", []):
        hits = [i for i, line in enumerate(lines) if line == old]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: line fix {old!r} matches {len(hits)} lines")
        lines[hits[0]] = new
    lines = [line for line in lines if line is not None]
    # line ends after which the source breaks a sentence or title with a hard line break (RS Zakon o obaveznom
    # zdravstvenom osiguranju, MH-341): each must end exactly one line, which is joined to the next with a space.
    for end in act.get("join_lines", []):
        hits = [i for i, line in enumerate(lines[:-1]) if line.endswith(end)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: line join {end!r} matches {len(hits)} lines")
        lines[hits[0]:hits[0] + 2] = [lines[hits[0]].rstrip() + " " + lines[hits[0] + 1].lstrip()]
    # (article, words as extracted, words as the gazette prints them): corrections to the gazette's wording made before
    # the labels are restored, where a difference near a paragraph's start would keep restore_labels from finding its
    # gazette line (RS Zakon o registraciji poslovnih subjekata, MH-302); each must hit exactly one line of the article.
    text_fixes = apply_text_fixes(lines, act.get("text_fixes", []), act["slug"])
    # (old, new, count[, articles left out]): the same correction over the whole text, before the labels (RS Zakon o
    # bankama Republike Srpske: "konsolidovanoj osnovi" for the gazette's "konsolidovanom osnovu", MH-318).
    article_of, current = [], ""
    for line in lines:
        m = re.match(r"^Član (\d+[a-z]?)\.$", line)
        current = f"čl. {m.group(1)}" if m else current
        article_of.append(current)
    for old, new, count, *rest in act.get("text_fixes_all", []):
        keep = set(rest[0]) if rest else set()
        hits = sum(line.count(old) for line, a in zip(lines, article_of) if a not in keep)
        if hits != count:
            raise SystemExit(f"{act['slug']}: text fix {old!r}: {hits} hits, not {count}")
        lines = [line if a in keep else line.replace(old, new) for line, a in zip(lines, article_of)]
        text_fixes.append({"op": "replace", "article": "*", "old": old, "new": new, "count": count})
    restored = 0
    if act.get("labels_from_gazette"):
        lines, restored = restore_labels(lines, gazette, act.get("label_skip_titles", False), act.get("label_dashes", False),
                                         act.get("label_loose", False), act.get("title_below", False))
    outline = None
    if act.get("outline"):   # the act's own reading of its division and section titles (RS company law, MH-303)
        lines, outline = act["outline"](lines)
    # title_below: each article's title is the line under "Član N." (RS Zakon o nasljeđivanju, MH-390)
    articles = split_articles(lines, title_above=act.get("title_above", False), title_below=act.get("title_below", False),
                              numbered_subtitles=act.get("numbered_subtitles", False))
    if outline is not None:
        if len(outline) != len(articles):
            raise SystemExit(f"{act['slug']}: outline names {len(outline)} articles, the split found {len(articles)}")
        for article, (part, section) in zip(articles, outline):
            article.pop("part", None)
            article.pop("section", None)
            rest = {k: article.pop(k) for k in list(article) if k != "article"}
            article.update({"part": part} if part else {})
            article.update({"section": section} if section else {})
            article.update(rest)
    # repairs of the split text (RS Zakon o stvarnim pravima, MH-389), each returning notes for meta.json: "fix" before
    # the comparison with the gazette page (division titles the splitter nests wrongly), "fix_after" after it and before
    # the amendments (a wording the copy compared with does not have)
    fixed = act["fix"](act, articles) if act.get("fix") else []

    below = act.get("title_below", False)
    through = act["gazette_pages"][act["base"]["act"]].get("through")
    printed = (lambda arts: arts[:amend.find(arts, through) + 1]) if through else (lambda arts: arts)
    # "spaced": a gazette page whose text layer spaces words into syllables (RS 6/12, MH-391)
    spaced = act.get("spaced", False)
    if compare:
        print("\n".join(differences(printed(articles), act["title"], gazette, everything=True, spaced=spaced,
                                         title_below=below)))
    corrections = [dict(e, by=f"{act['base']['act']} gazette") for e in act["corrections"]]
    amend.apply(articles, corrections)
    left = differences(printed(articles), act["title"], gazette, spaced=spaced, title_below=below)
    if left:
        raise SystemExit(f"{act['slug']}: the adopted text differs from the gazette page:\n  " + "\n  ".join(left))
    # "strict": compared again with case and punctuation (RS Zakon o zdravstvenoj zaštiti, MH-342)
    left = (differences(printed(articles), act["title"], gazette, strict=True, spaced=spaced, title_below=below)
            if act.get("strict") else [])
    if left:
        raise SystemExit(f"{act['slug']}: the adopted text differs from the gazette page in case or punctuation:\n  "
                         + "\n  ".join(left))

    fixed += act["fix_after"](act, articles) if act.get("fix_after") else []

    # "chapters": only the articles of these chapters ("GLAVA XII", as the division titles in 'part' print them) are kept,
    # an excerpt of a long code (RS Krivični zakonik, MH-584). The whole text was compared above; the edit list holds
    # the amendments of the kept articles only. meta.json 'excerpt' names the chapters and the article numbers left out,
    # which scripts/lint reads as not ingested (a reference to one is not reported), and the sequence check below allows
    # the gap before the first article of each kept chapter.
    excerpt, chapter_starts = None, set()
    if act.get("chapters"):
        def chapter(a: dict) -> str:
            found = [m.group(0) for level in a.get("part", "").split(" / ") for m in [re.match(r"GLAVA [IVXLC]+\b", level)] if m]
            return found[-1] if found else ""
        missing = set(act["chapters"]) - {chapter(a) for a in articles}
        if missing:
            raise SystemExit(f"{act['slug']}: chapters not found: {sorted(missing)}")
        kept = [a for a in articles if chapter(a) in act["chapters"]]
        left_out, titles = [], []
        for a in articles:
            m = re.match(r"čl\. (\d+)$", a["article"])
            keep = chapter(a) in act["chapters"]
            if keep and (not titles or titles[-1] != a["part"]):
                titles.append(a["part"])
                chapter_starts.add(a["article"])
            if m and not keep:
                n = int(m.group(1))
                if left_out and left_out[-1][1] == n - 1:
                    left_out[-1][1] = n
                else:
                    left_out.append([n, n])
        excerpt = {"chapters": titles, "left_out": left_out,
                   "note": act.get("excerpt_note", "Only these chapters are ingested; the articles numbered in "
                                   "'left_out' (from, to; with any lettered article inserted after them) are not.")}
        articles[:] = kept

    # "cyrillic": the gazette prints the act in Cyrillic (a YU Cyrillic font, "decode": "yu_cyrillic"), the adopted text is
    # Latin. The checked text is written in Cyrillic (cyrillic_articles), must give the Latin text back letter for letter,
    # and must be the gazette page's Cyrillic word for word, untransliterated, keeping case, the marks . , ; : ( ) / and
    # quotation marks; every division, section and article title must be printed on the page as it stands. The edit list
    # is then Cyrillic, and is applied to the Latin text too, in Latin letters, to check the result (RS 34/06, MH-413).
    latin_base = None
    if act.get("cyrillic"):
        latin_base = json.loads(json.dumps(articles))
        articles = cyrillic_articles(articles, frozenset(act.get("latin_words", ())))
        # "script_fixes" (article, as written in Cyrillic, as printed, count): a unit the page prints in the other script
        # where the conversion cannot tell ('8 m' in Latin letters where the page prints '8 м' elsewhere, 'кW' with a
        # Cyrillic 'к'; MH-490): found count times in the article, and only the script changes (latin() gives the
        # same letters), which letter_mismatches checks
        for ident, old, new, count in act.get("script_fixes", []):
            a = next(a for a in articles if a["article"] == ident)
            hits = sum(p.count(old) for p in a["paragraphs"])
            if hits != count or latin(old) != latin(new):
                raise SystemExit(f"{act['slug']}: script fix {ident} {old!r}: {hits} hits, not {count}, or not the same letters")
            a["paragraphs"] = [p.replace(old, new) for p in a["paragraphs"]]
        left = letter_mismatches(articles, latin_base)
        left += cyrillic_differences(printed(articles), act["title"], gazette, title_below=below)
        flat = re.sub(r"(\w)- (?=\w)", r"\1", " ".join(gazette.split()))   # words the page divides at a line end
        left += [f"{a['article']}: {key} {a[key]!r} not printed on the gazette page" for a in printed(articles)
                 for key in ("part", "section", "heading") if a.get(key)
                 and not all(" ".join(level.split()) in flat
                         # "division_dash" False: the page prints some division titles without the dash ('Дио други' and its
                         # title on two lines, 'VI КАЗНЕНЕ ОДРЕДБЕ'), so dashes are left out of both (MH-303)
                         or key == "part" and not act.get("division_dash", True)
                         and level.replace(" - ", " ") in flat.replace(" - ", " ")
                         for level in a[key].split(" / "))]
        if left:
            raise SystemExit(f"{act['slug']}: the Cyrillic text differs from the Latin text or the gazette page:\n  "
                             + "\n  ".join(left))

    edit_list = HERE / "amendments" / f"rs-{act['slug']}.json"
    edits = json.loads(edit_list.read_text(encoding="utf8")) if act["amendments"] else []
    sources, transcribed = {}, frozenset(a["act"] for a in act["amendments"] if a.get("transcribed"))
    strict = {}   # act -> the gazette text its inserted texts are looked up in case-sensitively (MH-372)
    gazette_only = frozenset(a["act"] for a in act["amendments"] if a.get("gazette_only"))
    for amendment in act["amendments"]:
        if amendment.get("gazette_only"):
            # no adopted text was found: the inserted text is looked up in the gazette page alone (RS Zakon o
            # penzijskom i invalidskom osiguranju 111/21, whose Assembly page attaches another law; MH-393)
            page = gazette_text(act, amendment["act"], offline)
            sources[amendment["act"]] = [page]
            continue
        if amendment.get("transcribed"):
            fetch(act, amendment, offline)   # kept in raw/: drawn as outlines, its text is transcribed in the edit list
            continue
        if amendment.get("outline_copy"):
            fetch(act, amendment["outline_copy"], offline)
        page = None
        adopted = "\n".join(lines_of(fetch(act, amendment, offline), amendment["file"], "", word_numbering=True))
        adopted = adopted[:adopted.index(amendment["end"])]
        if amendment.get("start"):   # a file that holds the law twice, Cyrillic then Latin (RS profit tax 1/17)
            adopted = adopted[adopted.index(amendment["start"]):]
        for old, new in amendment.get("gazette_wording", []):
            if adopted.count(old) != 1:
                raise SystemExit(f"{act['slug']}: {amendment['act']}: {old!r} found {adopted.count(old)} times")
            adopted = adopted.replace(old, new)
        # (old, new, count): the same difference over the whole amending law, the gazette's house style ("dodaje se novi
        # stav 7, koji glasi:" where the adopted text has "stav 7. koji glasi:"; the strict comparison, MH-372)
        for old, new, count in amendment.get("gazette_wording_all", []):
            if adopted.count(old) != count:
                raise SystemExit(f"{act['slug']}: {amendment['act']}: {old!r} found {adopted.count(old)} times, not {count}")
            adopted = adopted.replace(old, new)
        sources[amendment["act"]] = [adopted]
        if amendment["act"] in act["gazette_pages"]:
            page = gazette_text(act, amendment["act"], offline)
            # "compare_spaced": the page spaces words into syllables, so it is compared letter by letter (MH-404)
            left = (law_differences(adopted, page) if amendment.get("compare") else
                    spaced_law_differences(adopted, page) if amendment.get("compare_spaced") else [])
            if left:
                raise SystemExit(f"{act['slug']}: the adopted text of {amendment['act']} differs from its gazette page:\n  "
                                 + "\n  ".join(left))
            sources[amendment["act"]].append(page)
        elif amendment.get("strict_page"):
            # a gazette page that prints the amending law only in part (it is not used for the lookups above; RS Agency
            # law 4/17, whose copy is the end of the bank law's PDF): "strict_through" ends the adopted text where the
            # page ends (MH-372)
            page = gazette_text(act, amendment["strict_page"], offline)
        if amendment.get("strict"):
            if page is None:
                raise SystemExit(f"{act['slug']}: {amendment['act']}: 'strict' needs a gazette page")
            through = amendment.get("strict_through")
            if through and through not in adopted:   # cut at its first occurrence (the 4/17 .doc holds the law twice)
                raise SystemExit(f"{act['slug']}: {amendment['act']}: strict_through {through!r} not found")
            part = adopted[:adopted.index(through) + len(through)] if through else adopted
            left = law_differences(part, page, strict=True)
            if left:
                raise SystemExit(f"{act['slug']}: the adopted text of {amendment['act']} differs from its gazette page in "
                                 "case or punctuation:\n  " + "\n  ".join(left))
            strict[amendment["act"]] = page
    problems = check_insertions(edits, sources, transcribed, strict, gazette_only)
    if latin_base is not None:   # every Cyrillic text inserted is on the gazette page of its law, letter for letter
        # (or, for a law whose gazette page was not found, in its Cyrillic adopted text, "cyrillic_text"; RS 21/26,
        # MH-412). Latin look-alike letters inside the source's Cyrillic words are read as Cyrillic (lookalikes); the
        # case forms an amendment asks for but does not print ("inflected") are not looked up, as in check_insertions.
        cyrillic_adopted = {a["act"] for a in act["amendments"] if a.get("cyrillic_text")}
        for edit in edits:
            key = edit["by"].split()[0]
            page = act["gazette_pages"].get(key) or key in cyrillic_adopted
            source = cyrillic_squeeze(lookalikes(sources[key][-1])[0]) if page and key in sources else ""
            for text in added_text(edit) if page and not (edit.get("inflected") or edit.get("relabel")) else []:
                bare = re.sub(r"^\(\d+\)\s*", "", text)
                if len(re.sub(r"\W", "", bare)) >= 4 and latin(bare) != "(brisano)" and cyrillic_squeeze(bare) not in source:
                    problems.append(f"{edit['by']}: not on the Cyrillic gazette page as written: {text[:70]!r}")
    if problems:
        raise SystemExit(f"{act['slug']}: inserted text not found:\n  " + "\n  ".join(problems))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(f"{act['slug']}: {e}")
    if latin_base is not None:
        try:
            amend.apply(latin_base, latin_edits(edits))
        except amend.EditError as e:
            raise SystemExit(f"{act['slug']}: the edit list in Latin letters: {e}")
        left = letter_mismatches(articles, latin_base)
        if left:
            raise SystemExit(f"{act['slug']}: the amended Cyrillic text differs from the amended Latin text:\n  "
                             + "\n  ".join(left))
    # articles a Constitutional Court decision annulled whole (RS PIO čl. 95 and 166, MH-393): their paragraphs are
    # deleted by edits named after the decision, and meta.json 'repealed' records them with the decision's operative
    # sentence, so scripts/lint reads them as deleted
    annulled = {a["article"]: a for a in act.get("annulled", [])}
    for ident in annulled:
        if [a for a in articles if a["article"] == ident and not a["paragraphs"]] == []:
            raise SystemExit(f"{act['slug']}: annulled {ident} is missing or still has text")
    sequence = [p for p in (excerpt_sequence(articles, chapter_starts) if excerpt else check_sequence(articles))
                if p.removesuffix(" has no text") not in annulled]
    if sequence:
        raise SystemExit(f"{act['slug']}: irregular article sequence after the amendments: {sequence}")

    checked = ("in the amending law's adopted text and gazette page"
               if all(a["act"] in act["gazette_pages"] for a in act["amendments"])
               else "in the amending law's adopted text, and in its gazette page where one was found"
               if any(a["act"] in act["gazette_pages"] for a in act["amendments"]) or not act.get("base_copy")
               else "in the amending law's adopted text (no gazette page of an amending law was found)")
    recipe = act.get("recipe", "rs_education.py")   # the script that holds the act's entry (labour.py: RS Zakon o radu)
    if gazette_only:
        checked += (f" ({', '.join(sorted(gazette_only))}: in {'its' if len(gazette_only) == 1 else 'their'} gazette page "
                    "only, no adopted text being found)")
    if transcribed:
        checked += f" (the edits of {', '.join(sorted(transcribed))} were transcribed from the gazette page and not looked up)"
    if strict:
        whole = [a for a in strict if not next(m for m in act["amendments"] if m["act"] == a).get("strict_through")]
        part = [a for a in strict if a not in whole]
        said = []
        if whole:
            said.append(f"the adopted text{'s' if len(whole) > 1 else ''} of {', '.join(whole)} "
                        f"{'were' if len(whole) > 1 else 'was'} also compared with {'their gazette pages' if len(whole) > 1 else 'its gazette page'} "
                        "keeping case and the marks . , ; : ( ) /, and every inserted text found there "
                        "case-sensitively")
        if part:
            said.append(f"the part of {', '.join(part)} that {'its' if len(part) == 1 else 'their'} gazette copy prints was "
                        "compared with it keeping case and the marks . , ; : ( ) /, and the inserted texts in that part "
                        "found there case-sensitively")
        checked += "; " + " and ".join(said) + " (rs_education 'strict', MH-372)"
    meta = {
        "title": act["title"],
        "jurisdiction": "rs",
        "rank": "law",
        "gazette": act["gazette"],
        "source_urls": list(dict.fromkeys([act["base"]["url"]] + [a["url"] for a in act["amendments"] if "url" in a]
                        + [p["url"] for p in act["gazette_pages"].values()]
                        + [a["outline_copy"]["url"] for a in act["amendments"] if a.get("outline_copy")]
                        + act.get("other_urls", []))),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": act["notes"] + fixed + [
            # "base_copy": what the base text was compared with when that is not a gazette page (RS Zakon o stvarnim
            # pravima: the Ministry of Justice's Cyrillic copy of the adopted text, MH-389)
            (f"{restored} paragraph and item numbers taken from {act.get('base_copy', 'the gazette page')}, " if restored else "")
            + (f"{len(corrections) + len(text_fixes)} corrections to "
               + (f"the wording of {act['base_copy']}" if act.get("base_copy") else "the gazette's wording")
               + f" and {len(log)} edits of the amending laws "
               f"applied by scripts/corpus/{recipe} (amend.py); every inserted text was found {checked}."
               if act["amendments"] else
               f"{len(corrections) + len(text_fixes)} corrections to the wording of the copy it was checked against, and no amending law, "
               f"applied by scripts/corpus/{recipe}.")],
    }
    if act.get("published"):   # first publication (issue and date), read by scripts/lint (MH-259)
        meta["published"] = act["published"]
    if act.get("norms_partial"):   # only some provisions extracted (corpus/README.md "Partial extraction"; MH-433)
        meta["norms_partial"] = act["norms_partial"]
    if excerpt:
        meta["excerpt"] = excerpt
    if annulled:
        meta["repealed"] = {ident: {k: a[k] for k in ("by", "footnote", "kind") if k in a} for ident, a in annulled.items()}
    base.mkdir(parents=True, exist_ok=True)
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(base / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles after {restored} restored numbers, "
          f"{len(corrections) + len(text_fixes)} corrections and {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="build one act")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    for act in ACTS:
        if not args.only or act["slug"] == args.only:
            build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
