#!/usr/bin/env python3
"""Ingests the FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene
djelatnosti u zdravstvenim ustanovama, Službene novine FBiH 5/20 (MH-495), in its Bosnian text (MH-524).

  python3 scripts/corpus/fbih_health_facilities.py [--offline]

The Federal Minister of Health's rulebook under čl. 55 st. (4) of the Zakon o zdravstvenoj zaštiti (46/10, 75/13).
The issue MH-495 asked for the rulebook of 26/12 with its amendments (23/13, 90/13, 15/14, 82/14, 83/15, as the USK
Zakon o uvjetima za rad Kantonalne bolnice 12/17 čl. 6 cites it); the act lists of Službene novine FBiH show two
further amendments (58/18, 89/18) and a new rulebook of the same title in 5/20 (22. 1. 2020), whose čl. 221 repeals
26/12 with all eight acts. The act in force is 5/20 as amended by the Pravilnik o izmjenama i dopunama in 1/26
(9. 1. 2026), applied with amend.py (edit list scripts/corpus/amendments/fbih-<slug>.json) from its only copy found,
the Bosnian text posted by the Komora doktora stomatologije FBiH (MH-516: a typed copy with the gazette number, the
Ministry's number and the minister's signature, not the gazette pages): every text an edit puts in must occur in that
copy, and the copy's SHA-256 is checked, so a changed upload stops the run.

Text of 5/20 (MH-524): the Bosnian text of the gazette pages 44-73, which the Ministry of Health of Sarajevo Canton
posts as a 30-page scan with no text layer (mz.ks.gov.ba, node 7664). Its pages are mixed raster images (a JPEG
background and CCITT masks), rendered with scripts/corpus/g4.py --place and transcribed by hand into
scripts/corpus/transcribed/fbih-pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-5-20.txt. This recipe:
  1. checks that the scan is the file transcribed (SHA-256) and has no text layer, and reads the transcription
     (one line per paragraph, list item, heading, title or division title; '#' comments and '=== str. N' page
     markers skipped) up to the signature;
  2. checks it against the two texts with a text layer in uip-zzh.com's copy of the gazette pages 73-102 (Uprava za
     inspekcijske poslove Županije Zapadnohercegovačke, 'Legislativa'): the end of the Bosnian text printed on p. 73
     (from čl. 218 st. (3) to the signature) must be the end of the transcription, character for character (spaces,
     quotation marks and case aside), and the Croatian text of the whole act (pp. 73-102) must have the same
     articles, the same paragraphs in each, the same paragraph and list item labels and the same numbers in each
     paragraph, apart from the differences the Bosnian pages print (STRUCTURE_DIFFERENCES);
  3. splits the transcription into articles with fetch_act.py's splitter after taking out the division titles
     (divisions: chapters 'POGLAVLJE', sections 'Odjeljak A.', subsections 'Pododjeljak A.1.' with the title on the
     next line, joined in "part", and the lettered sub-titles over articles as "section"), applies 1/26 and writes
     meta.json, articles.jsonl and amending_acts.jsonl.

The Croatian text is read as MH-495 read it: from its preamble ('Na temelju članka 55. …') to its signature, titles
joined to the first line of the text split off (SPLIT_TITLE), and the sentences the text layer breaks at a column or
page end joined (JOIN).

--offline re-reads the originals already downloaded to raw/.
"""
import argparse
import datetime as dt
import hashlib
import io
import json
import re
import unicodedata
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import pypdf  # noqa: E402  (vendored; pdf_text puts it on sys.path)

ROOT = HERE.parent.parent
SLUG = "pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-osnivanje-i-obavljanje-zdravstvene-djelatnosti-u-zdravstvenim-ustanovama"
FOLDER = ROOT / "corpus" / "fbih" / SLUG
TITLE = ("Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti "
         "u zdravstvenim ustanovama")
GAZETTE = "Službene novine Federacije BiH 5/20, 1/26"
URL = "https://uip-zzh.com/Datoteke/Legislativa/5_20251117_1012_pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-5-20.pdf"
RAW = "5_20251117_1012_pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-za-5-20.pdf"
# The Bosnian text: the Ministry of Health of Sarajevo Canton's scan of the gazette pages 44-73 (page 'Pravilnik o
# bližim uvjetima prostora, opreme i kadra …', mz.ks.gov.ba/node/7664; Konica Minolta MRC scan of 5. 2. 2020).
SCAN_URL = ("https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
            "pravilnik_prostor_kadar_i_oprema_za_zdr._ustanove_sl._nov._fbih_5-20.pdf")
SCAN_RAW = "mz-ks-pravilnik_prostor_kadar_i_oprema_5-20.pdf"
# The file the transcription was made from (fetched 2026-12-17): a different file needs a new reading.
SCAN_SHA256 = "985b7cb80e79ac7d6ff913c5e2f8b52e67e79ba654a9e37ea36696af0782d239"
SCAN_PAGES = 30
TRANSCRIPTION = HERE / "transcribed" / "fbih-pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-5-20.txt"
BOSNIAN_START = "Na osnovu člana 55. stav (4) Zakona o zdravstvenoj zaštiti"
SIGNATURE = "Broj 05-02-5887-1/19"
# Where the Bosnian pages differ from the Croatian text in the structure compared (check_structure): (article,
# paragraph from 1, what differs, reason). Everything else must agree.
STRUCTURE_DIFFERENCES = [
    ("čl. 150", 1, "label", "the Bosnian text prints the article's only paragraph without '(1)' (p. 62); the Croatian "
                            "numbers it"),
]
# The amending act 1/26 (MH-516): the Bosnian text posted by the Komora doktora stomatologije FBiH with its notice of
# 12. 1. 2026 ('Novine u važećim pravilnicima u oblasti stomatologije'), a smallpdf export of a typed copy.
AMENDMENT = {
    "act": "1/26",
    "title": "Pravilnik o izmjenama i dopunama Pravilnika o bližim uvjetima prostora, opreme i kadra za osnivanje i "
             "obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    "number": "02-02-7225-2/25",
    "url": "https://stomatoloskakomora.ba/wp-content/uploads/2026/01/PRAVILNIK-ustanove-izmjena-2026.pdf",
    "raw": "1-26-stomatoloskakomora.pdf",
    "sha256": "1ad52d0ddaf5172ae3f1e3fa008fb2426d5c61f3c1320d06d1d6596cafb0cc7d",
}
EDITS = HERE / "amendments" / f"fbih-{SLUG}.json"
# The final articles of 1/26 (its own provisions, not written into 5/20), for amending_acts.jsonl: each must occur
# in the copy; validity.py reads the dates' words in them.
AMENDING_ARTICLES = [
    ("čl. 20", ["Izuzetno od člana 21. ovog pravilnika, u pogledu početka primjene ovog pravilnika:\n"
                "a) za ordinacije koje obavljaju minimalne invazivne i nehirurške zahvate primjenom hijaluronskih "
                "punila i botulinom toksina tipa A, primjena pravilnika počinje stupanjem istog na snagu;\n"
                "b) za slučaj da dom zdravlja ispuni uvjete u pogledu organizacije centra za promociju zdravlja i "
                "prevenciju bolesti i uvjete u pogledu timova porodične medicine u skladu s odredbama ovog "
                "pravilnika, primjena pravilnika može započeti i tokom 2026. godine i\n"
                "c) za uvjet koji se odnosi na završenu dodatnu edukaciju iz okupacione terapije za medicinsku "
                "sestru/tehničara VSS, kao člana tima centra za unapređenje mentalnog zdravlja djece i omladine iz "
                "člana 76. Pravilnika, primjena pravilnika počinje 01.07.2027. godine."]),
    ("čl. 21", ["Ovaj pravilnik stupa na snagu osmog dana od dana objavljivanja u \"Službenim novinama Federacije "
                "BiH\", a počet će se primjenjivati 01.01.2027. godine."]),
]
START = ("Na temelju članka 55. stavak (4) Zakona o zdravstvenoj zaštiti (\"Službene novine Federacije BiH\", "
         "br. 46/10 i 75/13), federalni ministar zdravstva donosi")   # the Croatian text
# "(Title) Text …" on the line after an article heading: the title of an article without numbered paragraphs.
SPLIT_TITLE = re.compile(r"^(\([^()]+\)) ([A-ZČĆŽŠĐ].*)$")
REPLACE: list[tuple[str, str]] = []
# Sentences the text layer breaks at a column or page end, read on the pages: the ranges 'čl. 2.-' / '17.' (čl. 78
# st. (1)) and 'čl. 136.-' / '148.' (čl. 150 st. (1)), whose second number would start a list item; čl. 215 st. (1) ('… u smislu članka 57.
# st.' / '(2) i (3) Zakona …', which would start a paragraph), and the lines inside a paragraph or list item whose
# sentence goes on in the next column (čl. 11, 23, 36 st. (1), 43 st. (1), 51 st. (6), 119 st. (1), 134 st. (2), 135
# st. (1), 137 st. (2), 150 (the delivery room's equipment), 151 item b), 155 item v), 187, 215 st. (2) item e)).
JOIN = ["(1) Zahtjev za utvrđivanje ispunjenosti uvjeta prostora, opreme i kadra za osnivanje",
        "(Telekomunikacijski uređaji) Zdravstvene ustanove, s obzirom na",
        "(Stručni kadar) Za osnivanje doma zdravlja potrebno je imati uposlen",
        "(1) Za djelatnost polivalentnih patronažnih sestara-tehničara",
        "(1) Ordinacija za ginekološke preglede i liječenje ima sljedeću opremu",
        "(6) U stomatološkoj ordinaciji u kojoj se obavlja inhalacijska sedacij",
        "(1) Za djelatnost ortodontsko-tehničkog laboratorija osigurava se slje",
        "- koji ne zahtijevaju posebnu intraoperacijsku skrb i poslijeoperacijs",
        "(1) Ukoliko poliklinika pruža uslugu po načelu dnevne bolnice mora ima",
        "(2) Uvjeti prostora, kadra i opreme za kantonalnu bolnicu uređuju se k",
        "b) Odjel urologije treba imati na raspolaganju operacijsku salu sa opr",
        "v) na bolničkim odjelima u kojima je osnovan telemedicinski pristupni ",
        "(Oprema za preradu, čuvanje i distribuciju krvi i krvnih sastojaka) Za",
        "e) dokazi o uspostavljenom sustavu upravljanja medicinskim otpadom suk",
        "Rađaona mora imati sljedeću opremu: instrumentarij za ginekološki",
        "(1) Za osnivanje i rad ustanova za palijativnu njegu mora ispunjavati",
        "(1) Opća bolnica se može oformiti i obavljati zdravstvenu djelatnost"]
CHAPTER = re.compile(r"^POGLAVLJE [IVX]+\. ")
SECTION = re.compile(r"^Odjeljak [A-Z]\. ")
SUBSECTION = re.compile(r"^Pododjeljak [A-Z]\.\d+\.$")
SUBTITLE = re.compile(r"^[a-z]\) [A-ZČĆŽŠĐ][^:]*[^.,;:]$")

NOTES = [
    "Text: the **Bosnian** version of the gazette pages of Službene novine Federacije BiH 5/20 (22. 1. 2020, pp. 44-73), "
    "transcribed by hand (MH-524; scripts/corpus/transcribed/fbih-pravilnik-o-blizim-uvjetima-prostora-opreme-i-kadra-"
    "5-20.txt) from the scan the Ministry of Health of Sarajevo Canton posts on its page of the rulebook (" + SCAN_URL
    + ", 30 pages, no text layer; read 2026-12-17). Its pages are mixed raster images (a JPEG background and CCITT masks; "
    "some list dashes are only in the background), rendered with scripts/corpus/g4.py --place. The transcription was "
    "made by editing the Croatian text of the same issue line by line to what the pages print, so it keeps the "
    "Croatian text's lines (one per paragraph, list item, heading, title or division title); every build checks it "
    "against the Croatian text (same articles, paragraphs, labels and numbers) and against the end of the Bosnian text "
    "that uip-zzh.com's copy prints with a text layer on p. 73 (below). Adopted by the Federal Minister of Health under "
    "čl. 55 st. (4) of the Zakon o zdravstvenoj zaštiti (46/10, 75/13); in force on the eighth day after publication "
    "(čl. 222), 30. 1. 2020. Signed 'Broj 05-02-5887-1/19, 14. januara 2020. godine, Sarajevo, Doc. dr. Vjekoslav "
    "Mandić, s. r.' (the Bosnian text prints no 'Ministar').",
    "Earlier text (MH-495 to MH-516): the Croatian version from uip-zzh.com (Uprava za inspekcijske poslove Županije "
    "Zapadnohercegovačke, 'Legislativa', file uploaded 17. 11. 2025, " + URL + "): gazette pages 73-102 with a text "
    "layer, holding the end of the Bosnian text (čl. 219-222 and the signature), the whole Croatian text and the start "
    "of a judgment of the Constitutional Court of the Federation. It is still read, to check the transcription.",
    "Lines: where the Bosnian pages break the text otherwise than the Croatian, the Croatian lines are kept (paragraph "
    "and list item units unchanged): čl. 84 st. (2) prints 'najmanje jedan doktor medicine specijalista …' after 'tim u "
    "sastavu:' as an indented paragraph of its own; čl. 87 prints its two lines as one paragraph ('… na 20 bolesnika. "
    "Socijalni radnik …'); in čl. 151 '- Centar za medicinu spavanja -' and '- Specijalizirani laboratorij za "
    "poremećaje disanja tokom spavanja -' are dash lines of their own followed by a paragraph 'Za obavljanje …', and "
    "'Na raspolaganju: …' runs on inside item p); the chapter titles III and IV run over three printed lines. "
    "Differences of substance from the Croatian text, read on the pages: čl. 28 prints the Croatian st. (3) and (4) "
    "the other way round ('(3) U službi porodične medicine … holter …', '(4) Čekaonica ima sljedeću opremu …'); čl. 150 "
    "has no '(1)'; wording such as čl. 44 'medicinska sestra-babica/medicinska sestra-tehničar', čl. 66 st. (2) without "
    "'za završenom edukacijom iz terapije boli', čl. 84 st. (1) c) 'psiholog ili socijalni radnik', čl. 128 st. (5) "
    "'osigurava radni tim', čl. 205 st. (1) 'diplomiranu/višu medicinsku sestru-tehničara', čl. 207 st. (3) 'za osobe "
    "ovisne o', 'krvnih sastojaka' for the Croatian 'krvnih pripravaka' in čl. 134, 181 and part of 187.",
    "Printed as in the gazette (kept): the heading of čl. 155 is 'Članak 155.'; misprints 'edukcije' (čl. 20), "
    "'vakutajner'/'vakutejnera' (čl. 28), 'koja, u pravilu, imaju' (čl. 32), 'terenska odjeće', 'pregaču /mantil' and "
    "an unclosed '(i prevoz …' (čl. 36), 'nazofaringealnetubuse' (čl. 51), 'perrektalno', 'lineranu' (čl. 61), "
    "'madicinska' (čl. 66), 'subspecijalisitčkog', 'stomatošku' (čl. 89), 'stalak za infuzije,' at the end of čl. 95 "
    "st. (1), 'pneomoftiziologije' (čl. 108), 'temokauter' (čl. 116), 'sestra- tehničar' (čl. 117), 'jedna stomatološki "
    "sestra-tehničar' (čl. 118), 'medicinsko- tehničku' (čl. 150, 170), 'laparatomije' and 'bor' for 'pribor' (čl. 150), "
    "'komjuterskom', 'renaimatologije', 'sestra-tehni-čar' and 'djelat-nosti' with hyphens inside the line "
    "(čl. 151, 155), 'računarki terminal' (čl. 191), 'komiasije' (čl. 216), 'zdravstve djelatnosti' (čl. 218), 'čl. "
    "2.-17' (čl. 173); mixed forms as printed ('sto'/'stol', 'računar'/'računalo', 'biohemije'/'biokemije', "
    "'konsultativn-'/'konzultativna', 'gravitacionog'/'gravitacijskog'). 'm²' is written 'm2', 'O₂' 'O2', and "
    "temperatures with a raised 0 as the Croatian text layer gives them ('+40C'). Read as 'e': 'palijativnc' (čl. 87, a "
    "broken letter). Words hyphenated at a line end are joined; a hyphen at a line end is kept where the word is a "
    "compound the text also prints with its hyphen inside a line or of the same kind ('sestra-tehničar', "
    "'sanitarno-tehnički', 'administrativno-finansijskih', 'prostorno-komunikacijski', 'sestara-tehničara-služba').",
    "Repeal: čl. 221 repeals the Pravilnik of the same title in 26/12 with its amendments 23/13, 90/13, 15/14, 82/14, "
    "83/15, 58/18 and 89/18 (each in the act lists of Službene novine FBiH, gazette_toc.py). That earlier rulebook is "
    "the one the USK Zakon o uvjetima za rad Kantonalne bolnice (12/17, čl. 6) cites; its 26/12 gazette pages (all "
    "three versions, pp. 37-104) are on the Federal Ministry of Health's page of the Zakon o zdravstvenoj zaštiti "
    "(fmoh.gov.ba/uploads/files/Pravilnik_uvjetima_za_zdravstvene_ustanove.pdf), not ingested.",
    "**Amended by the Pravilnik o izmjenama i dopunama Pravilnika o bližim uvjetima prostora, opreme i kadra za "
    "osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama, Službene novine Federacije BiH 1/26** "
    "(9. 1. 2026; broj 02-02-7225-2/25 of 6. 1. 2026, Minister Dr. Nediljko Rimac), applied by amend.py (MH-516; edits "
    "in scripts/corpus/amendments/fbih-" + SLUG + ".json, their checks of the text replaced read in Bosnian since "
    "MH-524). It replaces čl. 29, 32, 33, 40, 44, 59, 66, 76 (with the sub-title 'r)' above it), 217 and 218 and čl. 34 "
    "st. (2) and (3), deletes čl. 89 st. (7) (the old st. (8) becomes st. (7)), inserts čl. 76a (with the sub-title "
    "'s) Centar za promociju zdravlja i prevenciju bolesti'), 118a, 218a and 220a, and adds st. (3) to čl. 155 and 157. "
    "Its čl. 19 (health institutions align their work within 12 months of its entry into force), čl. 20 (exceptions "
    "to its day of application) and čl. 21 (in force on the eighth day after publication, applied from 1. 1. 2027) are "
    "its own provisions, not written into this act: čl. 20 and 21 are in amending_acts.jsonl, and validity gives the "
    "dates of the provisions it wrote.",
    "Text of 1/26: only its Bosnian text was found, posted by the Komora doktora stomatologije Federacije BiH (the "
    "dental chamber, a professional body under the Zakon o stomatološkoj djelatnosti) with its notice of 12. 1. 2026 "
    "(" + AMENDMENT["url"] + ", read 2026-12-17): a typed copy exported with smallpdf (text layer), headed 'Službene "
    "novine Federacije BiH, broj 1/26', with the Ministry's number, date and the minister's signature ('s. r.'), not "
    "the gazette pages (corpus/sources/fbih.md, MH-516). With the Bosnian text of 5/20 (MH-524) the whole act is in one "
    "language. The chamber's notice says the two rulebooks were published on 6. 1. 2026 and enter into force on the day "
    "of publication; the act lists date 1/26 9. 1. 2026, and the copy's čl. 21 says the eighth day after publication: "
    "the copy's words are used.",
    "Printed as in the copy of 1/26 (kept): 'mijenjanju se i glase' (čl. 9, the instruction, not written in), "
    "'zdravstve djelatnosti' (čl. 218 st. (1), as 5/20 printed it), 'sepružaju' and 'opremom,a' (čl. 76 st. (1)), "
    "'za završenim prvim ciklusom' (čl. 66 st. (1)), 'subspecijalisitčkog' (čl. 118a st. (3)), 'iz tačke (1) ovog člana' "
    "for the paragraph (čl. 118a st. (5)), 'specjalističke' (čl. 218a title). Two line breaks inside a sentence are "
    "joined ('čl.' / '215. i 216.', čl. 217 st. (1); 'sestra/tehničar' / 'SSS.', čl. 44); čl. 118a st. (4) has an "
    "unnumbered second paragraph ('Priznavanje kompetencija …'), kept in st. (4) after a line break; the copy's "
    "quotation marks around the new text are left out.",
    "Amendments: the act lists of Službene novine FBiH 2020-2026 (to 98/26, 2026 read again in MH-516; gazette_toc.py "
    "--match \"BLIZIM UVJETIMA PROSTORA\" and \"PROSTORA, OPREME I KADRA\"; issues 2022/004, 005 not conclusive) list "
    "one act amending 5/20, the Pravilnik o izmjenama i dopunama in 1/26 (applied, above). The Federal Ministry of "
    "Health's list of regulations (updated 20. 7. 2023) cites the rulebook as 5/20.",
    "Article titles: each article has a title in parentheses, on a line of its own under the heading.",
]

PUBLISHED_1_26 = {"issue": "1/26", "date": "2026-01-09",
                  "source": "act list of Službene novine FBiH 1/26 on sluzbenilist.ba (gazette_toc.py, read 2026-12-17, "
                            "MH-495, again in MH-516)"}
IN_FORCE_1_26 = {"date": "2026-01-17", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 21",
                 "words": "Ovaj pravilnik stupa na snagu osmog dana od dana objavljivanja u \"Službenim novinama "
                          "Federacije BiH\""}
ENTRY = "Ovaj pravilnik stupa na snagu osmog dana od dana objavljivanja u \"Službenim novinama Federacije BiH\"."
VALIDITY = {
    "in_force": {"date": "2020-01-30", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 222",
                 "words": ENTRY},
    "applies_from": {"date": "2020-01-30", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 222",
                     "words": ENTRY,
                     "note": "the act names no other day of application: applied from its entry into force"},
    "ends": {"unrepealed": "the act lists of Službene novine FBiH 2020–2026 (gazette_toc.py --gazette fbih --match "
                           "'BLIZIM UVJETIMA PROSTORA' --match 'PROSTORA, OPREME I KADRA', read 2026-12-17, MH-495; "
                           "issues 2022/004, 005 not conclusive; 2026 read again to 98/26 in MH-516) list the rulebook "
                           "(5/20), the Pravilnik o izmjenama i dopunama in 1/26 and no act repealing it."},
    "provisions": [
        {"provisions": ["čl. 29", "čl. 32", "čl. 33", "čl. 34 st. 2", "čl. 34 st. 3", "čl. 40", "čl. 44", "čl. 59",
                        "čl. 66", "čl. 76 st. 1", "čl. 76 st. 2 tač. a", "čl. 76 st. 2 tač. b", "čl. 76 st. 2 tač. c",
                        "čl. 76a", "čl. 217", "čl. 218", "čl. 218a", "čl. 220a"],
         "by": "1/26", "published": PUBLISHED_1_26, "in_force": IN_FORCE_1_26,
         "applies_from": {"date": "2027-01-01", "evidence": "text", "article": "čl. 21",
                          "words": "a počet će se primjenjivati 01.01.2027. godine"},
         "note": "1/26 čl. 1-3, 5-8, 15, 16 replace čl. 29, 32, 33, 40, 44, 59, 66, 217, 218; čl. 4 replaces čl. 34 st. "
                 "(2) and (3); čl. 9 replaces čl. 76 (and its sub-title); čl. 10, 17, 18 insert čl. 76a, 218a, 220a. "
                 "čl. 20 b): where a dom zdravlja meets the conditions for the centre for health promotion (čl. 76a) and "
                 "for family medicine teams (čl. 29), application 'može započeti i tokom 2026. godine', a day the act "
                 "does not fix: recorded with the general day, 1. 1. 2027. 1/26 čl. 11 deletes čl. 89 st. (7); the old "
                 "st. (8) became st. (7): renumbering is the only change to it, and it keeps the act's dates."},
        {"provisions": ["čl. 118a", "čl. 155 st. 3", "čl. 157 st. 3"],
         "by": "1/26", "published": PUBLISHED_1_26, "in_force": IN_FORCE_1_26,
         "applies_from": {"date": "2026-01-17", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 20",
                          "words": "a) za ordinacije koje obavljaju minimalne invazivne i nehirurške zahvate primjenom "
                                   "hijaluronskih punila i botulinom toksina tipa A, primjena pravilnika počinje "
                                   "stupanjem istog na snagu;"},
         "note": "1/26 čl. 12 inserts čl. 118a (the surgery for minimally invasive procedures with hyaluronic fillers "
                 "and botulinum toxin type A); čl. 13 and 14 add čl. 155 st. (3) and čl. 157 st. (3), which require a "
                 "general or special hospital offering those procedures to meet čl. 118a: read as provisions 'for "
                 "ordinacije koje obavljaju' them, applied from entry into force under čl. 20 a)."},
        {"provisions": ["čl. 76 st. 2 tač. d"],
         "by": "1/26", "published": PUBLISHED_1_26, "in_force": IN_FORCE_1_26,
         "applies_from": {"date": "2027-07-01", "evidence": "text", "article": "čl. 20",
                          "words": "primjena pravilnika počinje 01.07.2027. godine"},
         "note": "1/26 čl. 9 writes čl. 76 st. (2) tač. d) (a nurse with the first cycle of higher education and "
                 "additional training in occupational therapy in mental health); under čl. 20 c) the condition of "
                 "that training applies from 1. 7. 2027; the rest of the item with the general day of 1/26 is not "
                 "separable here, so the item is recorded with 1. 7. 2027."},
    ],
    "note": "The provisions written by the Pravilnik o izmjenama i dopunama, Službene novine FBiH 1/26 (9. 1. 2026), "
            "have their own dates (provisions; its čl. 20 and 21 in amending_acts.jsonl, from the dental chamber's "
            "copy, MH-516). The act's own dates are those of 5/20.",
    "issue": "MH-516",
}


def get(url: str, path: Path, offline: bool) -> bytes:
    if offline:
        return path.read_bytes()
    req = urllib.request.Request(url, headers={"User-Agent": fetch_act.USER_AGENT})
    with urllib.request.urlopen(req, timeout=120) as r:
        data = r.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(data)
    return data


def split_titles(lines: list[str]) -> tuple[list[str], int]:
    """The title '(…)' joined to the first line of an article's text is put on a line of its own."""
    out: list[str] = []
    count = 0
    for i, line in enumerate(lines):
        m = SPLIT_TITLE.match(line)
        if m and i and fetch_act.ARTICLE.match(lines[i - 1]):
            out += [m.group(1), m.group(2)]
            count += 1
        else:
            out.append(line)
    return out, count


def divisions(lines: list[str]) -> tuple[list[str], dict[str, tuple[str, str]]]:
    """Division title lines taken out of the text; for each article heading ('Član 27.') its part (chapter /
    section / subsection, outermost first) and its lettered sub-title (corpus/README.md "section")."""
    out: list[str] = []
    found: dict[str, tuple[str, str]] = {}
    chapter = section = subsection = subtitle = ""
    i = 0
    while i < len(lines):
        line = lines[i]
        if CHAPTER.match(line):
            title = line
            while i + 1 < len(lines) and lines[i + 1].isupper() and not SECTION.match(lines[i + 1]):
                i += 1
                title += " " + lines[i]
            chapter, section, subsection, subtitle = title, "", "", ""
        elif SECTION.match(line):
            section, subsection, subtitle = line, "", ""
        elif SUBSECTION.match(line):
            i += 1
            subsection, subtitle = f"{line} {lines[i]}", ""
        elif SUBTITLE.match(line) and i + 1 < len(lines) and fetch_act.ARTICLE.match(lines[i + 1]):
            subtitle = line
        else:
            m = fetch_act.ARTICLE.match(line)
            if m:
                found["čl. " + m.group(3) + m.group(4)] = (" / ".join(filter(None, [chapter, section, subsection])),
                                                           subtitle)
            out.append(line)
        i += 1
    return out, found


def scan_checked(offline: bool) -> None:
    """The scan is the file transcribed and carries no text (so nothing in it could be read instead)."""
    raw = get(SCAN_URL, FOLDER / "raw" / SCAN_RAW, offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SCAN_SHA256:
        raise SystemExit(f"5/20 scan: the file changed (SHA-256 {digest}); read it again before using the transcription")
    reader = pypdf.PdfReader(io.BytesIO(raw))
    if len(reader.pages) != SCAN_PAGES or any(page.extract_text().strip() for page in reader.pages):
        raise SystemExit("5/20 scan: expected 30 pages with no text layer")


def transcription() -> list[str]:
    """The transcribed lines from the Bosnian preamble to the signature (comments and page markers skipped)."""
    lines = [line for line in TRANSCRIPTION.read_text(encoding="utf8").splitlines()
             if line.strip() and not line.startswith("#") and not line.startswith("=== str. ")]
    if not lines[0].startswith(BOSNIAN_START) or SIGNATURE not in lines:
        raise SystemExit(f"{TRANSCRIPTION.name}: must run from the preamble to the signature")
    return lines


def check_bosnian_tail(raw_hr: bytes, lines: list[str]) -> int:
    """The Bosnian text the uip-zzh copy prints on p. 73 (before the Croatian preamble) must end the transcription;
    returns the number of characters compared."""
    printed = []
    for line in fetch_act.lines_of(raw_hr, RAW, "application/pdf"):
        if line.startswith("Na temelju članka 55."):
            break
        printed.append(line)
    tail = squeeze("".join(printed))
    if len(tail) < 1000 or not squeeze("".join(lines)).endswith(tail):
        raise SystemExit("the end of the transcription differs from the Bosnian text printed on p. 73 of the uip-zzh copy")
    return len(tail)


LABEL = re.compile(r"^(\(\d+\)|[a-zčćžšđ]{1,2}\)|- )")


def shape(article: dict) -> list[tuple[str, list[str], list[str]]]:
    """Per paragraph: its label, the labels of its lines, and its numbers after its label ('m²' read as 'm2')."""
    out = []
    for p in article["paragraphs"]:
        lines = p.split("\n")
        labels = [m.group(1) if (m := LABEL.match(line)) else "" for line in lines]
        out.append((labels[0], labels[1:], re.findall(r"\d+", p[len(labels[0]):].replace("m²", "m2"))))
    return out


def check_structure(croatian: list[dict], bosnian: list[dict]) -> list[str]:
    """Articles, paragraphs, labels and numbers of the transcription against the Croatian text; returns the
    differences STRUCTURE_DIFFERENCES does not list (and any it lists that do not occur)."""
    problems = []
    expected = {(art, n, what) for art, n, what, _ in STRUCTURE_DIFFERENCES}
    seen = set()
    if [a["article"] for a in croatian] != [a["article"] for a in bosnian]:
        return ["the articles differ: " + str(sorted({a["article"] for a in croatian}
                                                    ^ {a["article"] for a in bosnian}))]
    for hr, bs in zip(croatian, bosnian):
        art = hr["article"]
        if art == "preambula":
            continue
        a, b = shape(hr), shape(bs)
        if len(a) != len(b):
            problems.append(f"{art}: {len(a)} paragraphs in the Croatian text, {len(b)} in the transcription")
            continue
        for n, (x, y) in enumerate(zip(a, b), 1):
            for what, i in (("label", 0), ("items", 1), ("numbers", 2)):
                if x[i] != y[i]:
                    if (art, n, what) in expected:
                        seen.add((art, n, what))
                    else:
                        problems.append(f"{art} paragraph {n}: {what} {x[i]} in the Croatian text, {y[i]} transcribed")
    problems += [f"listed difference not found: {d}" for d in sorted(expected - seen)]
    return problems


def structured(lines: list[str], preamble_start: str) -> list[dict]:
    """Articles with their part and lettered sub-title (divisions) set."""
    lines, structure = divisions(lines)
    articles = fetch_act.split_articles(lines, numbered_paragraphs=False, preamble_start=preamble_start)
    for a in articles:
        if a["article"] == "preambula":
            continue
        part, subtitle = structure[a["article"]]
        a.pop("part", None)
        a.pop("section", None)
        rest = {k: a.pop(k) for k in list(a) if k != "article"}
        if part:
            a["part"] = part
        if subtitle:
            a["section"] = subtitle
        a.update(rest)
    return articles


def squeeze(text: str) -> str:
    """Text compared without spaces, quotation marks or case (a copy's line breaks and quotes are not the act's)."""
    text = unicodedata.normalize("NFC", text)
    return "".join(c for c in text if not c.isspace() and c not in "„“”\"").casefold()


def written(edit: dict) -> list[str]:
    """The texts an edit writes into the act; each must occur in the amending act's copy."""
    if edit["op"] == "replace":
        return edit.get("inserts", [edit["new"]])
    if edit["op"] in ("replace_paragraph", "insert_paragraph"):
        return [edit["text"]]
    if edit["op"] == "replace_article":
        return edit["paragraphs"]
    if edit["op"] == "insert_article":
        a = edit["article"]
        return [a.get("section", ""), a.get("heading", "")] + a["paragraphs"]
    return []


def apply_1_26(articles: list[dict], offline: bool) -> tuple[list[str], list[dict]]:
    """Applies 1/26 from its edit list after checking each written text against the copy; returns amend.py's log
    and the rows of amending_acts.jsonl (1/26 čl. 20 and 21)."""
    raw = get(AMENDMENT["url"], FOLDER / "raw" / AMENDMENT["raw"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != AMENDMENT["sha256"]:
        raise SystemExit(f"1/26: the copy changed (SHA-256 {digest}); read it again before applying")
    copy = squeeze("\n".join(pdf_text.pdf_lines(raw)))
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    missing = [f"{e['by']}: {t[:70]!r}" for e in edits for t in written(e) if t and squeeze(t) not in copy]
    rows = []
    for article, paragraphs in AMENDING_ARTICLES:
        missing += [f"1/26 {article}: {t[:70]!r}" for t in paragraphs if squeeze(t) not in copy]
        rows.append({"act": AMENDMENT["act"], "title": AMENDMENT["title"], "number": AMENDMENT["number"],
                     "article": article, "paragraphs": paragraphs,
                     "source": AMENDMENT["url"] + " (the dental chamber's copy, text layer; MH-516)", "issue": "MH-516"})
    if missing:
        raise SystemExit("not in the copy of 1/26:\n" + "\n".join(missing))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(f"1/26: {e}")
    return log, rows


def main() -> None:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--offline", action="store_true")
    args = ap.parse_args()
    raw = get(URL, FOLDER / "raw" / RAW, args.offline)
    lines, _ = fetch_act.prepare(fetch_act.lines_of(raw, RAW, "application/pdf"), None, REPLACE, start=START, join=JOIN)
    lines, _ = split_titles(lines)
    croatian = structured(lines, "Na temelju članka 55.")
    scan_checked(args.offline)
    bosnian_lines = transcription()
    compared = check_bosnian_tail(raw, bosnian_lines)
    articles = structured(bosnian_lines[:bosnian_lines.index(SIGNATURE)], "Na osnovu člana 55.")
    problems = check_structure(croatian, articles)
    if problems:
        raise SystemExit("the transcription and the Croatian text differ:\n" + "\n".join(problems))
    applied, amending_rows = apply_1_26(articles, args.offline)
    problems = fetch_act.check_sequence(articles)
    if problems:
        raise SystemExit("irregular article sequence: " + "; ".join(problems))
    untitled = [a["article"] for a in articles if "heading" not in a and a["article"] != "preambula"]
    if untitled:
        raise SystemExit(f"articles without a title: {untitled}")
    meta_path = FOLDER / "meta.json"
    old = json.loads(meta_path.read_text(encoding="utf8")) if meta_path.exists() else {}
    meta = {
        "title": TITLE,
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "gazette": GAZETTE,
        "source_urls": [SCAN_URL, URL, AMENDMENT["url"]],
        "fetched_at": old.get("fetched_at") if args.offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": fetch_act.count_articles(articles),
        "published": {"issue": "5/20", "date": "2020-01-22",
                      "source": "act list of Službene novine FBiH 5/20 on sluzbenilist.ba (gazette_toc.py) and the "
                                "gazette pages' running headers"},
        "notes": NOTES + [f"Checks of the transcription (scripts/corpus/fbih_health_facilities.py, every build): the "
                          f"Bosnian text on p. 73 of the uip-zzh copy ({compared} characters, čl. 218 st. (3) to the "
                          "signature) is the end of the transcription; the Croatian text has the same articles, "
                          "paragraphs, paragraph and list item labels and numbers in each paragraph, except: "
                          + "; ".join(f"{art} st. {n} ({what}): {why}" for art, n, what, why in STRUCTURE_DIFFERENCES)
                          + ".", f"1/26 applied: {len(applied)} edits."],
    }
    meta["validity"] = VALIDITY
    for key in ("norms_partial",):
        if old.get(key):
            meta[key] = old[key]
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta_path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    with (FOLDER / "amending_acts.jsonl").open("w", encoding="utf8") as f:
        for row in amending_rows:
            f.write(json.dumps(row, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")


if __name__ == "__main__":
    main()
