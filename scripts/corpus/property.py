#!/usr/bin/env python3
"""Ingests the property and inheritance laws (roadmap phase 4, inheritance and property sweep, stage 1; MH-135).

  python3 scripts/corpus/property.py [--offline] [--only KEY]

  brcko-property     Zakon o vlasništvu i drugim stvarnim pravima (Brčko District): the official consolidated text
                     established by the Assembly's Legislative Commission (Službeni glasnik Brčko distrikta BiH 8/24),
                     PDF from the Assembly's register (skupstinabd.ba).
  brcko-inheritance  Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine (36/17), PDF from the same register.
  brcko-land-register Zakon o registru zemljišta i prava na zemljištu (Brčko District, 11/01), Win2PDF PDF from the same
                     register (win2pdf.py), with 1/03, 14/03, 19/07 and 2/08 applied by amend.py and čl. 161–224 emptied as
                     repealed by the Zakon o premjeru i katastru nekretnina u Brčko distriktu BiH 2/12, čl. 90 (MH-392).
  brcko-district-property Zakon o upisu stvarnih prava na nekretninama u vlasništvu Brčko distrikta BiH (26/04), same
                     register (MH-392).
  fbih-property      Zakon o stvarnim pravima (FBiH, 66/13) from the Government of FBiH's old register, with the Zakon o
                     izmjenama 100/13 applied by amend.py; sub-title labels from the register's Croatian page.
  fbih-inheritance   Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine (80/14), Government register.
  fbih-land-register Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine (19/03), Government register, with 54/04 and
                     61/22 (the newer register) applied by amend.py.

Not ingested here (corpus/sources/, 'Property and inheritance laws (MH-135)'): the RS Zakon o stvarnim pravima (MH-389,
scripts/corpus/rs_property.py), the RS Zakon o nasljeđivanju (MH-390,
scripts/corpus/rs_inheritance.py) and the older RS land register laws (MH-391: the RS
Zakon o premjeru i katastru Republike Srpske is built by rs_cadastre.py; the Zakon o zemljišnim knjigama Republike Srpske by
rs_land_register.py, MH-402; the two older cadastre laws are filed as MH-403): each
needs a consolidation by hand of its own. The Brčko cadastre law (2/12) governs geodetic work and the cadastre, not rights,
and is not ingested (MH-392). The build is procurement.py's (build_act): the page is cut between "start" and
"end", split into articles, repaired by the act's "fix", and each amending act's edits
(scripts/corpus/amendments/<jurisdiction>-<slug>.json) are applied.
"""
import argparse
import html
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from tax import brcko_page, brcko_url  # noqa: E402
import procurement  # noqa: E402
from health_insurance import read_joined  # noqa: E402
import fbih_register  # noqa: E402
import fetch_act  # noqa: E402
import labour_bylaws  # noqa: E402

BRCKO_PROPERTY = "Zakon o vlasnis--tvu i dr.stvarnim pravima"
BRCKO_INHERITANCE = "Zakon o nasljedjivanju Brc--ko distrikta BiH"
BRCKO_LAND_REGISTER = "Zakon o registru zemljis--ta i prava na zemljis--tu"
BRCKO_CADASTRE = "Zakon o premjeru i katastru nekretnina u Brc--ko distriktu BiH"
BRCKO_DISTRICT_PROPERTY = "Zakon o upisu stvarnih prava"
FBIH_REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"

COURT = "Constitutional Court of FBiH, Presuda U-22/16 of 6 March 2019 (Službene novine Federacije BiH 32/19, 15 May 2019; MH-238): "
COURT_SOURCE = (
    " The Court left the provisions applicable for at most six months from publication so that the Parliament could align "
    "them; no aligning law was published (act lists to 99/26), so under čl. IV.C.12 b) of the FBiH Constitution they are no "
    "longer applied, and scripts/corpus/amendments/ removes them. The operative part is read on the Court's "
    "page of the judgment (ustavnisudfbih.ba, pid=592; the Internet Archive's copy, 2026-12-23, as the site did not answer) "
    "and is in amending_acts.jsonl; the Government's bills to carry it out (2019 and January 2026) quote the same "
    "provisions, and are not law. A deleted paragraph leaves its number empty."
)
BILLS = "https://parlamentfbih.gov.ba/v2/userfiles/file/Materijali%20u%20proceduri_2019/"
BILLS_2026 = "https://fbihvlada.gov.ba/uploads/documents/"

BRCKO_PROPERTY_NOTES = [
    "Law of the Assembly of Brčko District, Službeni glasnik Brčko distrikta BiH 11/01 (in force 14 October "
    "2001), amended by 8/03, 40/04, 19/07, 26/21 and 44/22 (čl. 211 of the consolidated text gives the dates each "
    "entered into force: 7 June 2003, 16 November 2004, 17 July 2007, 13 November 2021, 20 December 2022). It "
    "governs the acquisition, content, protection and end of real rights, possession and the rights of foreign "
    "persons in the District (čl. 1); on its entry into force the laws listed in čl. 210 (among them the Zakon o "
    "osnovnim svojinsko-pravnim odnosima, Službeni list SFRJ 6/80, 36/90, and the Zakon o prometu nepokretnosti) "
    "stopped applying in the District.",
    "Text: the official consolidated text ('prečišćeni tekst') established by the Legislative Commission of the "
    "Assembly at its 75th session on 7 February 2024 (broj 01.3-02-524/24) and published as Službeni glasnik "
    "Brčko distrikta BiH 8/24; PDF with a text layer from the Assembly's register (skupstinabd.ba, folder 'Zakon "
    "o vlasništvu i dr.stvarnim pravima', file '003 8-24 …'). The Commission's enacting clause and signature "
    "above the title are left out. The folder also holds the base law 11/01 and the five amending acts, which "
    "8/24 includes; they were not compared with it.",
    "Amendments: the register's folder (checked 2026-12-16) holds no act after 8/24; the Brčko gazette's act "
    "lists are not on a free official site, so that is the only check.",
    "Kept as published: čl. 136 numbers its paragraphs (1), (3), (4) (no (2)); part XII has one numbered section "
    "title, '3. Sticanje' (čl. 179–185), and none numbered 1 or 2; the articles have no titles; typing slips "
    "'Relani' and 'pripatke' (čl. 168 st. 3), 'opterćene' (čl. 172), 'vlasnišvu' (čl. 211).",
]
BRCKO_INHERITANCE_NOTES = [
    "Law of the Assembly of Brčko District, adopted at its 16th regular session on 27 September 2017 (broj "
    "01-02-227/17), Službeni glasnik Brčko distrikta BiH 36/17 (register file '001 36-17'; the issue's date was "
    "not read). In force on the eighth day after publication and applied six months after its entry into force "
    "(čl. 280). On the start of its application the Zakon o nasljeđivanju, Službeni list SR BiH 7/80, 15/80, "
    "stopped applying (čl. 278 st. 1), and so did čl. 88–141 of the Zakon o vanparničnom postupku Brčko distrikta "
    "5/01 (čl. 279). It covers the inheritance law, the procedure in inheritance matters and notaries as court "
    "commissioners.",
    "Text: the Assembly's PDF of the law as adopted (skupstinabd.ba, laws register, folder 'Zakon o nasljeđivanju "
    "Brčko distrikta BiH'), with a text layer. The enacting clause above the title, the Assembly's letterhead the "
    "PDF repeats on its second page (dropped: 'BOSNA I HERCEGOVINA …' to the address line, inside čl. 2) and the "
    "signature are left out. No other copy was found to check it against. Not consolidated: it has no amending "
    "act.",
    "The register's folder (checked 2026-12-16) holds this law only and no amending act; the Brčko gazette's act "
    "lists are not on a free official site, so that is the only check.",
    "Kept as published: paragraph numbers printed without a space before the text ('(2)Stranci su …'); čl. "
    "273–280 have no titles; čl. 95 prints the certificate form of the international will (Convention of 26 "
    "October 1973) with blank lines ('____') and the notes under them, kept line by line.",
]
FBIH_PROPERTY_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 66/13 (28 August 2013, from "
    "the act list); in force on the eighth day after publication and applied six months after its entry into "
    "force (čl. 374). It governs the acquisition, use, disposal, protection and end of ownership and other real "
    "rights and of possession (čl. 1); čl. 371 lists the laws it repeals (among them the Zakon o osnovama "
    "vlasničkih odnosa, Službeni list R BiH 37/95, and the Zakon o prometu nepokretnosti).",
    "Text: the Government of FBiH's old register of laws "
    "(fbihvlada.gov.ba/bosanski/zakoni/2013/zakoni/26bos.html, Bosnian; scripts/corpus/fbih_register.py), its "
    "copy of the law as published, not a gazette page. The register's Croatian page (26hrv.html) was used only "
    "for the labels of 31 sub-titles (below).",
    "Not an official consolidated text: 66/13 with the Zakon o izmjenama Zakona o stvarnim pravima, Službene "
    "novine Federacije BiH 100/13 (18 December 2013; register 2013/zakoni/40bos.html; in force on the day after "
    "publication, its čl. 4), applied by scripts/corpus/property.py (amend.py, 3 edits). 100/13 ties the end of "
    "the earlier rules to the start of the law's application instead of its entry into force: 'Danom stupanja na "
    "snagu' becomes 'Početkom primjene' in čl. 370 st. 1, 'Stupanjem na snagu' becomes 'Početkom primjene' in čl. "
    "371 st. 1, and 'dana stupanja na snagu' becomes 'dana početka primjene' in čl. 372.",
    "The act lists of Službene novine FBiH 2002–2026 on sluzbenilist.ba (gazette_toc.py --match 'STVARNIM "
    "PRAVIMA' --match NASLJE --match 'ZEMLJISNIM KNJIGAMA', read 2026-12-16, MH-135) list 66/13 and 100/13 and no "
    "other act amending this law (the other hits are a 2016 working body to analyse the law, 48/16). The lists print the "
    "Constitutional Court's judgments without the law's name; U-22/16 (last note) was found by MH-238. Issues whose page lists no act and whose PDF was not conclusive are not covered: 2012/072, "
    "2018/090, 2019/059, 061, 2022/004, 005.",
    "Kept as published: 'na može se steći' (čl. 61 st. 1, for 'ne'); 'Glava I.' with a full stop (Dio treći); čl. "
    "41 and čl. 272 have no title; čl. 346 st. 3 '… zemljištu Federacije Bosne i Hercegovine. (\"Službene novine "
    "…\" br.25/03).'.",
    COURT + "čl. 53 st. 2 and, in st. 3, the words 'u kojem slučaju ta isprava mora biti notarski obrađena'; čl. 82 "
    "st. 2; čl. 147 st. 5; čl. 190 st. 1 in the words 'u formi notarski obrađene isprave'; čl. 278 st. 2 in the words 'mora biti u "
    "obliku notarski obrađene isprave i'; and čl. 305 st. 2 are not in conformity with the FBiH Constitution." + COURT_SOURCE,
    "Constitutional Court of FBiH, U-69/14 of 23. 3. 2016 (Narodne novine Hercegbosanske županije 7/16 of 3. 11. "
    "2016, read 2026-12-26, MH-1822): čl. 363 st. 1 and 3 do not breach the right to local self-government of Livno; "
    "no provision changed.",
]
FBIH_INHERITANCE_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 80/14 (1 October 2014, from "
    "the act list); in force on the eighth day after publication and applied three months after its entry into "
    "force (čl. 277). On the start of its application čl. 91–145 of the Zakon o vanparničnom postupku (2/98, "
    "39/04, 73/05) stopped applying (čl. 276); čl. 270 keeps the Zakon o nasljeđivanju, Službeni list SRBiH 7/80, "
    "15/80, for the validity of wills and contracts made before. It covers the inheritance law, the procedure in "
    "inheritance matters and notaries as court commissioners.",
    "Text: the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2014/zakoni/43.htm, "
    "Bosnian; scripts/corpus/fbih_register.py), its copy of the law as published, not a gazette page. The "
    "register also has a Croatian version (43h.htm), not used. No amending act (below); one judgment of the Constitutional Court applied (last note).",
    "The act lists of Službene novine FBiH 2002–2026 on sluzbenilist.ba (gazette_toc.py --match 'STVARNIM "
    "PRAVIMA' --match NASLJE --match 'ZEMLJISNIM KNJIGAMA', read 2026-12-16, MH-135) list the law (80/14) and no "
    "act amending it; the other hits are the Pravilnik o načinu vođenja registra testamenata i drugih "
    "nasljednopravnih poslova (23/15), an instruction on it (18/16) and a notice of the Notary Chamber (27/16). "
    "Issues whose page lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, "
    "2019/059, 061, 2022/004, 005.",
    "Kept as published: some articles print no title (čl. 22, 48, 59, 64, 83, 85, 87, 91–94, 112, 124, 159, 164, "
    "170, 269–277); 'Nasjedno' (čl. 5 st. 4), 'nasjednik' (čl. 48 st. 4); čl. 37 prints its title on two lines, "
    "joined with a space ('Povreda nužnog dijela Pokloni i raspolaganja …'); čl. 91 prints the certificate form "
    "of the international will (Convention of 26 October 1973) with blank lines, kept line by line.",
    COURT + "čl. 128 in the words 'u formi notarski obrađene isprave'; čl. 130 st. 1 in the words 'koji mora biti u formi "
    "notarski obrađene isprave'; čl. 131 st. 3 in the words 'učinjen u formi notarski obrađene isprave i'; čl. 136 st. 2 and, in "
    "st. 3, the words 'u istoj formi'; čl. 147 st. 1; čl. 167 st. 3; čl. 176 st. 2; and čl. 237 st. 6 in its first sentence are "
    "not in conformity with the FBiH Constitution. After the removal čl. 128 reads 'Ugovor o nasljeđivanju se zaključuje.', and "
    "čl. 124, 234 and 270 still mention the notarial form, which the judgment did not name." + COURT_SOURCE,
]
FBIH_LAND_REGISTER_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 19/03 (13 May 2003, from the "
    "act list); in force on the eighth day after publication and applied six months after its entry into force "
    "(čl. 95). The High Representative had imposed a law of the same title by decision, 58/02 (19 November 2002); "
    "19/03 is the Parliament's law, and the amending acts cite the law as '19/03' only. It governs keeping, "
    "maintaining and establishing land registers and the registration of real property and rights in them (čl. "
    "1).",
    "Text: the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/11bos.htm, "
    "Bosnian), its copy of the law as published, not a gazette page; the Croatian page (11hrv.htm) was used only "
    "for the title of čl. 78, whose 'P' the Bosnian page drops ('ravo na izvode …').",
    "Not an official consolidated text: 19/03 with two amending acts applied by scripts/corpus/property.py "
    "(amend.py, 3 edits): the Zakon o izmjenama i dopunama Zakona o zemljišnim knjigama Federacije Bosne i "
    "Hercegovine, 54/04 (16 October 2004; register 2004/zakoni/37bos.htm; in force on the day after publication, "
    "its čl. 3), and the Zakon o dopuni Zakona o zemljišnim knjigama Federacije Bosne i Hercegovine, 61/22 (3 "
    "August 2022; House of Representatives 26 July 2022, House of Peoples 28 July 2022; the Government's newer "
    "register, item 33 of 2022, /bs/33-zakon-o-dopuni-…; in force on the eighth day after publication, its čl. "
    "2).",
    "Readings: 54/04 čl. 1 replaces 'godinu dana' 'in the second line' of čl. 84 st. 1, the only place the words "
    "stand there ('u roku od godinu dana' becomes 'u roku od dvije godine'). 54/04 čl. 2 replaces the full stop "
    "at the end of the first sentence of čl. 93 with a comma and adds its words, so the sentence ends '… ovog "
    "Zakona.' (capital 'Z' as printed). 61/22 čl. 1 adds st. (3) to čl. 88, taken as quoted, with the full stop "
    "inside the closing quotation mark.",
    "The act lists of Službene novine FBiH 2002–2026 on sluzbenilist.ba (gazette_toc.py --match 'STVARNIM "
    "PRAVIMA' --match NASLJE --match 'ZEMLJISNIM KNJIGAMA', read 2026-12-16, MH-135) list 58/02, 19/03, 54/04 and "
    "61/22 and no other act amending this law. Issues whose page lists no act and whose PDF was not conclusive "
    "are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005.",
    "Kept as published: words split at a line end with a hyphen and a space ('zemljišno- knjižni', 'zem- ljišta', "
    "'re- ferent', 'utvrđiva- njem'), as the register prints them: whether each is one word or a compound with a "
    "hyphen was not decided here.",
    COURT + "čl. 41 st. 2 (the consent to an entry must be certified by a notary, unless the contract itself needs a "
    "notarial deed) is not in conformity with the FBiH Constitution. The judgment cites the law as '58/02, 19/03 and 54/04'." + COURT_SOURCE,
]
# Zakon o premjeru i katastru nekretnina u Brčko distriktu BiH 2/12, čl. 90, as printed (register file '000 02-12 …').
LAND_REGISTER_REPEAL = ("Početkom primjene ovog zakona stavljaju se van snage članovi od 161 do 224 Zakona o registru zemljišta i "
                        "prava na zemljištu (Službeni glasnik Brčko distrikta BiH, brojevi: 11/01, 1/03, 14/03, 19/07 i 2/08).")
BRCKO_LAND_REGISTER_NOTES = [
    "Law of the Assembly of Brčko District, adopted at its 23rd session held on 6 and 11 July 2001 (broj "
    "0-02-022-285/01), Službeni glasnik Brčko distrikta BiH 11/01 (the issue's date was not read; the Zakon o "
    "vlasništvu i drugim stvarnim pravima of the same issue entered into force on 14 October 2001 by čl. 211 of its "
    "consolidated text 8/24). In force eight days after publication (čl. 274: '8 (osam) dana od dana objavljivanja'). "
    "It governs the land register (zemljišna knjiga) kept by the Basic Court, registrations and the land register "
    "procedure (Prvi dio), the cadastral survey and cadastre (Drugi dio) and the establishment of the electronic "
    "Registar prava na zemljištu (Treći dio) (čl. 1); on its entry into force the Zakon o premjeru i katastru nekretnina "
    "(Službeni list SRBiH 22/84, Službeni list RS 19/96) stopped applying in the District except for the maintenance of "
    "the real-estate cadastre (čl. 273). Title as in the body of 11/01 and in 1/03, 19/07, 2/08; the cover, the table "
    "of contents and 14/03 print 'Zakon o registru zemljišta i prava na zemljištima Brčko Distrikta Bosne i Hercegovine'.",
    "Text: the Assembly's PDF of 11/01 (skupstinabd.ba, laws register, folder 'Zakon o registru zemljišta i prava na "
    "zemljištu', file '000 11-01 …'), printed with Win2PDF in Courier: č, ć, đ, š, ž and their capitals are drawn as "
    "outlines and read by scripts/corpus/win2pdf.py, whose table for this font was built from this file (MH-392; every "
    "class of outline looked at in its words). The table of contents, the enacting clause above 'Član 1', the Assembly's "
    "stamp (Cyrillic lettering not read), the signature and Win2PDF's notice are left out.",
    "Not an official consolidated text: the register's folder (checked 2026-12-16) holds 11/01 and the four amending acts, "
    "and no consolidation; the Brčko gazette's act lists are not on a free official site, so the folder is the only "
    "amendment check. Applied by scripts/corpus/property.py (amend.py): the Zakon o izmjenama i dopunama Zakona o registru "
    "zemljišta i prava na zemljištu 1/03 (53rd session, 29 November 2002, broj 0-02-022-304/02; in force on the eighth "
    "day after publication, its čl. 2; new čl. 229), the Zakon o izmjenama i dopunama 14/03 (extraordinary session, 10 "
    "July 2003, broj 0-02-022-215/03; the register's PDF, Win2PDF, holds čl. 1–4 and no article on entry into force; "
    "the title 'A.', čl. 2 st. 2, new čl. 5 and 6: the 'knjiga položenih ugovora'), the Zakon o izmjenama 19/07 (in force "
    "on the eighth day, its čl. 17; the PDF prints no number, date or signature, and its first heading 'Ćlan 1') and the "
    "Zakon o izmjenama 2/08 (in force on the eighth day, its čl. 3; no number, date or signature either).",
    "Repealed articles: the Zakon o premjeru i katastru nekretnina u Brčko distriktu BiH, Službeni glasnik Brčko "
    "distrikta BiH 2/12 (register folder 'Zakon o premjeru i katastru nekretnina u Brčko distriktu BiH', file '000 02-12 "
    "…'), čl. 90: 'Početkom primjene ovog zakona stavljaju se van snage članovi od 161 do 224 Zakona o registru "
    "zemljišta i prava na zemljištu …'; čl. 91: in force on the eighth day after publication, 'a primjenjivat će se od 1. "
    "7. 2012. godine'. Čl. 161–224 are the whole Drugi dio (cadastre); they are kept with their titles and no text "
    "(amend.py 'repeal', edit '2/12 čl. 90'), and meta.json 'repealed' records each with the words of 2/12 čl. 90 in "
    "'footnote' (here the repealing article's words, not a footnote of the source; \"kind\": \"act\"). 19/07 čl. 2–16 had amended čl. "
    "168–224 before the repeal; those edits are applied first and so checked, then emptied. The later amending acts of "
    "2/12 (31/13, 37/15, 48/18, 19/23) do not touch čl. 90 (their čl. 89a postpones only Glava V of 2/12); the "
    "Appellate Court's judgment 7/24 in the same folder concerns 19/23 čl. 1 (2/12 čl. 32 st. 7). 2/12 itself governs "
    "geodetic work and the cadastre (its čl. 1), not the registration of rights, and is not ingested (MH-392).",
    "Readings: 14/03 čl. 1 renames the title 'A. Zemljišne knjige', printed in capitals ('A. ZEMLJIŠNE KNJIGE'), to 'A. "
    "Zemljišne knjige i knjiga položenih ugovora', written as the amendment quotes it. 14/03 čl. 2 adds 'novi stav 2' to "
    "čl. 2, whose existing paragraph has no number; it is left without one. 19/07 quotes 'gradonačelnik' in lower case; "
    "where the paragraph starts with 'Gradonačelnik' (čl. 171 st. 2, 205 st. 1 and 2, 218 st. 1, 224 st. 3) the new words "
    "are capitalised as the start of the sentence. 19/07 čl. 5 adds words after 'Skupština' in čl. 185 st. 3 and deletes "
    "'the rest of the text' ('ostatak teksta'), read as the words after 'Skupština' up to the closing full stop, which "
    "stays. 19/07 čl. 15 replaces 'predložit će gradonačelniku da donese' in čl. 219 st. 1, where the text reads "
    "'predložiće gradonačelniku da donese': applied to those words. 19/07 čl. 16 deletes 'Odjeljenje za javni registar' "
    "'u daljnjem tekstu' of čl. 224 st. 3 after the first replacement ('ako Odjeljenje za javni registar utvrdi' becomes "
    "'ako utvrdi'). 2/08 čl. 2 quotes 'gradonačelnik Brčko distrikta Bosne i Hercegovine (u daljnjem tekstu: "
    "gradonačelnik)', where čl. 167 st. 2 reads '… Brčko Distrikta … (u daljem tekstu: gradonačelnik)': applied to the "
    "text's words. 1/03 čl. 1 prints the second sentence of the new čl. 229 st. 2 ('Jedan član se imenuje …') on a line "
    "of its own, joined to st. 2 with a space as the lines of the base text are (below). 2/08 deletes the definition of "
    "'gradonačelnik' in čl. 167 st. 2; the word stays in other articles (čl. 229 st. 2 and 3 as worded by 1/03).",
    "Kept as published: quotation marks typed as two commas (',,Službenom glasniku …,,'); spaces before commas ('Osnovnog "
    "suda , u'); 'teritorijiu' (čl. 225 st. 1), 'Zakona o izvršnom postupku..' (čl. 268), 'dosudjuje' (čl. 57); čl. 2 "
    "and other articles without numbered paragraphs; articles have no titles; lettered sub-titles printed 'a.' with a "
    "full stop. The headings of čl. 42 and čl. 66 are printed 'član 42', 'član 66' (the bold lower-case č) and read as "
    "the headings they are.",
]
BRCKO_DISTRICT_PROPERTY_NOTES = [
    "Law of the Assembly of Brčko District, adopted at its 96th session on 22 July 2004 (broj 0-02-022-233/04), "
    "Službeni glasnik Brčko distrikta BiH 26/04 (the issue's date was not read); in force on the eighth day after "
    "publication (čl. 5). It orders the Basic Court to register ex officio the District's ownership of real property "
    "registered as social, state or other non-private ownership (čl. 2) and to delete the registered rights of "
    "management, use and disposal on it (čl. 3); čl. 4 applies both to the cadastre.",
    "Text: the Assembly's PDF of the law as adopted (skupstinabd.ba, laws register, folder 'Zakon o upisu stvarnih "
    "prava', file '000 26-04 …'), with a text layer. The title printed above the enacting clause, the enacting clause, "
    "the Assembly's letterhead, the number, date and signature are left out. The folder (checked 2026-12-16) holds this "
    "law only and no amending act; the Brčko gazette's act lists are not on a free official site, so that is the only "
    "check. Not consolidated.",
    "Kept as published: «…» quotation marks (čl. 5); 'Brčko distrikta' without 'BiH' in čl. 2.",
]
ITEM = re.compile(r"^(\d{1,2}\)|\d{1,2}\.|[a-zčćđšž]{1,3}\)|-|–|•)\s?")


def rejoin(act: dict, articles: list[dict]) -> list[str]:
    """Lines inside a numbered paragraph that are not list items continue the line above: the page breaks the
    paragraph there (the register's <br> where the gazette wraps a line; a line break of the PDF). They are joined with
    a space ("pravo" + "." with none). act["keep_lines"] names articles whose lines stay as printed (a form)."""
    joins = []
    for a in articles:
        if a["article"] in act.get("keep_lines", []):
            continue
        for k, text in enumerate(a["paragraphs"]):
            lines = text.split("\n")
            out = [lines[0]]
            for line in lines[1:]:
                if ITEM.match(line):
                    out.append(line)
                else:
                    joins.append(f"{a['article']} {out[-1][-20:]!r} + {line[:20]!r}")
                    out[-1] += ("" if line[0] in ".,;" else " ") + line
            a["paragraphs"][k] = "\n".join(out)
    if not joins:
        return []
    return [f"Lines that the source breaks inside a paragraph and that start no list item joined to the line above with "
            f"a space ({len(joins)}×): " + "; ".join(joins) + "."]


FORM_END = ["DATUM", "14. POTPIS i, eventualno ___________________ PEČAT* (Dopuniti ako je potrebno)"]


def certificate_form(act: dict, articles: list[dict]) -> list[str]:
    """The form of the international will's certificate (čl. 95, the form of the Convention of 26 October 1973): the
    splitter takes its last lines for a title, "DATUM" for a part and "14. POTPIS …" for a numbered section over
    čl. 96–128. They are put back at the end of čl. 95 and the part and section of the articles after it restored."""
    i = next(k for k, a in enumerate(articles) if a["article"] == "čl. 95")
    form = articles[i]
    if not form["paragraphs"][-1].endswith("\n13."):
        raise SystemExit(f"{act['slug']}: čl. 95 does not end with the form's item 13")
    form["paragraphs"][-1] += "\n" + "\n".join(FORM_END)
    false_part = form["part"].split(" / ")[0] + " / DATUM"   # "DIO PRVI - NASLJEDNO PRAVO / DATUM"
    chapter = form["part"].rsplit(" / ", 1)[0]               # "DIO PRVI - … / POGLAVLJE III - …"
    moved = []
    for a in articles[i + 1:]:
        part = a.get("part", "")
        if part == false_part:
            a["part"] = form["part"]
        elif part.startswith(false_part + " / "):
            a["part"] = chapter + part[len(false_part):]
        else:
            break
        if a.get("section") == FORM_END[1]:
            del a["section"]
        moved.append(a["article"])
    if not moved:
        raise SystemExit(f"{act['slug']}: no article under the 'DATUM' part")
    return [f"čl. 95 prints the form of the certificate (Convention of 26 October 1973) line by line, kept as lines of its "
            f"paragraph; its last lines {FORM_END!r}, which the splitter took for a part and a section title, are put back "
            f"at its end, and {moved[0]}–{moved[-1][4:]} keep the part they are in."] + rejoin(act, articles)


# FBiH Zakon o stvarnim pravima: the register's Bosnian page prints 31 sub-titles as HTML lists (<ol start="2"
# type="1"><li>Ograničenje …</li></ol>), whose number or letter is not in the text; some lists carry no start or type at
# all. The Croatian page of the same law (26hrv.html) prints them as text ("2. Zajedničko vlasništvo", "a) Upravnik",
# "c) Razvrgnuće suvlasništva"). The labels below are the Croatian page's, in the order of the Bosnian lists.
FBIH_PROPERTY_LABELS = [
    ("1.", "Suvlasništvo"), ("a)", "Upravnik"), ("b)", "Zaštita suvlasništva"), ("c)", "Razvrgnuće suvlasništva"),
    ("2.", "Zajedničko vlasništvo"), ("1.", "Sticanje prava vlasništva na nekretninama"),
    ("2.", "Ograničenje prava vlasništva na nekretninama"), ("1.", "Sticanje prava vlasništva"),
    ("2.", "Izgubljena stvar"), ("1.", "Zaštita prava vlasništva"), ("2.", "Prestanak prava vlasništva"),
    ("1.", "Pojam založnog prava"), ("2.", "Osnivanje založnog prava"), ("a)", "Dobrovoljno založno pravo"),
    ("b)", "Osnivanje sudskog i zakonskog založnog prava"), ("c)", "Osnivanje podzaložnog prava"),
    ("d)", "Zaštita povjerenja vjerovnika"), ("3.", "Prava i obaveze vjerovnika"), ("4.", "Namirenje založnog vjerovnika"),
    ("5.", "Zaštita založnog prava"), ("6.", "Prestanak založnog prava"), ("1.", "Općenito"), ("a)", "Opće odredbe"),
    ("a)", "Općenito"), ("1.", "Općenito"), ("2.", "Teret u korist vlasnika nekretnine"), ("1.", "Općenito"),
    ("2.", "Sticanje prava građenja"), ("1.", "Opće odredbe"), ("2.", "Sticanje posjeda"), ("3.", "Svojstva posjeda"),
]


def read_register(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The register's page with each HTML list item of act["labels"] written as a line "<label> <title>" (the label
    checked against the item's text), then read as fbih_register.text_lines reads a page; act["splits"] are article
    titles (or "Član N." lines) printed with more text on their line, taken onto a line of their own."""
    raw = labour_bylaws.source(act, offline)
    page = fbih_register.decode(raw)
    labels = iter(act.get("labels", []))
    count = 0

    def label(m: re.Match) -> str:
        nonlocal count
        out = []
        for item in re.findall(r"<li[^>]*>(.*?)</li>", m.group(2), re.S):
            text = re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "", item))).strip()
            mark, title = next(labels)
            if text != title:
                raise SystemExit(f"{act['slug']}: list item {text!r}, expected {title!r}")
            out.append(f"<p>{mark} {text}</p>")
            count += 1
        return "".join(out)

    page = re.sub(r"<ol([^>]*)>(.*?)</ol>", label, page, flags=re.S)
    if count != len(act.get("labels", [])):
        raise SystemExit(f"{act['slug']}: {count} list items, {len(act.get('labels', []))} labels")
    lines = fbih_register.text_lines(page.encode("utf-8").replace(b"windows-1250", b"utf-8"))
    lines, notes = fetch_act.prepare(lines, act.get("translate"), act.get("replace", []))
    for title in act.get("splits", []):   # an article title printed on the line of the first paragraph
        hits = [k for k, line in enumerate(lines) if line.startswith(title + " ")]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: split {title!r} matches {len(hits)} lines")
        lines[hits[0]:hits[0] + 1] = [title, lines[hits[0]][len(title) + 1:]]
    if act.get("splits"):
        notes.append("Article titles printed on the line of the first paragraph taken onto a line of their own: "
                     + "; ".join(repr(t) for t in act["splits"]) + ".")
    if not count:
        return lines, notes
    return lines, notes + [
        f"The register's Bosnian page prints {count} sub-titles as HTML lists whose number or letter is not part of the "
        "text (some lists carry no number at all); each is written with the label the register's Croatian page of the "
        "same law prints as text ('2. Zajedničko vlasništvo', 'a) Upravnik'), in order (property.py, "
        "FBIH_PROPERTY_LABELS)."]


def read_win2pdf(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """A Brčko PDF printed with Win2PDF (scripts/corpus/win2pdf.py reads the letters it draws as outlines); the
    corrections of act["replace"] (whole lines) are applied and noted."""
    lines = procurement.win2pdf_lines(labour_bylaws.source(act, offline))
    return fetch_act.prepare(lines, act.get("translate"), act.get("replace", []))


# Brčko Zakon o registru zemljišta i prava na zemljištu 11/01: the division titles in the order printed, each with its
# level: 0 DIO (its second line joined with " - "), 1 "A."/"B.", 2 GLAVA, 3 a numbered title ("1. Opšte odredbe", bold
# italic or bold), 4 a lettered title ("a. Vrsta upisa", italic), 5 an unnumbered title in bold ("Popisni list",
# "Posebne odredbe o vlasništvu"). Titles printed on two lines are given as their lines. "part" is levels 0-2, "section"
# levels 3-5, outermost first (corpus/README.md).
LAND_REGISTER_TITLES = [
    (0, ["PRVI DIO"]), (1, ["A. ZEMLJIŠNE KNJIGE"]), (2, ["GLAVA I. OPŠTE ODREDBE"]),
    (2, ["GLAVA II. SASTAV ZEMLJIŠNE KNJIGE"]), (3, ["1. Opšte odredbe"]), (3, ["2. Glavna knjiga"]),
    (4, ["a. Sastav glavne knjige"]), (4, ["b. Sadržaj zemljišnoknjižnog uloška"]), (5, ["Popisni list"]),
    (5, ["Vlasnički list"]), (5, ["Teretni list"]), (3, ["3. Zbirka isprava"]),
    (3, ["4. Zbirka katastarskih planova i pomoćni popisi"]),
    (2, ["GLAVA III. KNJIŽNI UPISI"]), (3, ["1. Opšte odredbe"]), (4, ["a. Vrsta upisa"]),
    (4, ["b. Predmet uknjižbe i predbilješke"]), (5, ["Posebne odredbe o vlasništvu"]),
    (5, ["Posebne odredbe za služnosti i stvarne terete"]), (5, ["Posebne odredbe za pravo građenja"]),
    (5, ["Posebne odredbe za založno pravo (hipoteku)"]), (4, ["c. Predmet zabilješke"]), (4, ["d. Knjižni prethodnik"]),
    (4, ["e. Isprave"]), (4, ["f. Prvenstveni red"]), (3, ["2. Uknjižba"]), (3, ["3. Predbilješka"]),
    (4, ["a. Dozvoljenost predbilješke"]), (4, ["b. Opravdanje predbilješke"]), (3, ["4. Zabilješka"]),
    (4, ["a. Zabilješka ličnih odnosa"]), (4, ["b. Zabilješka prvenstvenoga reda"]),
    (4, ["c. Zabilježba izvršnosti hipoteke, otkaza hipoteke i hipotekarne tužbe"]), (4, ["d. Zabilješka spora"]),
    (4, ["e. Zabilješka tužbe radi pobijanja dužnikovih pravnih radnji"]),
    (4, ["f. Zabilješka imenovanja ili opoziva upravnika"]), (4, ["g. Zabilješka odbijanja izvršenja"]),
    (4, ["h. Zabilješka dodjele"]),
    (1, ["B. POSTUPAK U ZEMLJIŠNOKNJIŽNIM STVARIMA"]), (2, ["GLAVA I. OPŠTE ODREDBE"]),
    (2, ["GLAVA II. PRIJEDLOG ZA UPIS"]), (3, ["1. Ovlašteno lice"]), (3, ["2. Podnošenje prijedloga"]),
    (3, ["3. Sadržaj prijedloga"]), (3, ["4. Prilozi"]), (2, ["GLAVA III. ODLUČIVANJE"]),
    (2, ["GLAVA IV. PROVEDBA UPISA"]), (2, ["GLAVA V. DOSTAVLJANJE"]), (2, ["GLAVA VI. PRAVNI LIJEKOVI"]),
    (2, ["GLAVA VII. BRISOVNA TUŽBA"]), (2, ["GLAVA VIII. POSTUPAK SA ZAJEDNIČKIM HIPOTEKAMA"]),
    (3, ["1. Određivanje glavnog uloška"]), (3, ["2. Prijava i upis zajedničkih hipoteka"]),
    (3, ["3. Upisi promjena u glavnom ulošku"]), (3, ["4. Tužba za opravdanje"]), (3, ["5. Zemljišnoknjižni izvaci"]),
    (2, ["GLAVA IX. AMORTIZACIJA I BRISANJE STARIH", "HIPOTEKARNIH POTRAŽIVANJA"]),
    (2, ["GLAVA X. OTPISIVANJE I PRIPISIVANJE"]), (3, ["1. Promjena sastava zemljišnoknjižnoga tijela"]),
    (3, ["2. Otpis s prijenosom tereta (teretni otpis)"]), (3, ["3. Besteretni otpis"]),
    (4, ["a. Besteretni otpis na prijedlog vlasnika"]), (4, ["b. Besteretni otpis dijelova male vrijednosti"]),
    (4, ["c. Besteretni otpis na osnovu odluke nadležnog organa"]), (3, ["4. Postupak otpisivanja i pripisivanja"]),
    (0, ["DRUGI DIO", "KATASTAR"]), (2, ["GLAVA I. KATASTARSKI PREMJER"]),
    (2, ["GLAVA II. KATASTARSKE TERITORIJALNE JEDINICE"]), (2, ["GLAVA III. KATASTARSKO KLASIRANJE I BONITIRANJE ZEMLJIŠTA"]),
    (2, ["GLAVA IV. ODRŽAVANJE I OBNOVA PREMJERA"]), (2, ["GLAVA V. PREMJERAVANJE ZEMLJIŠTA ZA POSEBNE POTREBE"]),
    (2, ["GLAVA VI. NADZOR"]),
    (0, ["TREĆI DIO", "REGISTAR PRAVA NA ZEMLJIŠTU"]), (2, ["GLAVA I. OSNIVANJE REGISTRA PRAVA NA ZEMLJIŠTU"]),
    (2, ["GLAVA II. IZLAGANJE NA JAVNI UVID PODATAKA O NEKRETNINAMA I", "UTVRĐIVANJE PRAVA NA NEKRETNINAMA"]),
    (2, ["GLAVA III. IZRADA REGISTRA"]), (2, ["GLAVA IV. POSTUPAK UPISA I ODRŽAVANJE REGISTRA"]),
    (0, ["ČETVRTI DIO", "PRELAZNE I ZAVRŠNE ODREDBE"]),
]


def read_land_register(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The Win2PDF text with its division titles taken out, in the order of LAND_REGISTER_TITLES (each matched as whole
    lines, after the enacting clause), and the titles each article stands under kept in act["titles"] for
    land_register_titles: the splitter takes the lettered titles for list items and knows no unnumbered sub-titles."""
    lines, notes = read_win2pdf(act, offline)
    start = lines.index("Z A K O N")
    out, stack, where, k = lines[:start], [], {}, 0
    i = start
    while i < len(lines):
        if k < len(LAND_REGISTER_TITLES):
            level, title = LAND_REGISTER_TITLES[k]
            if lines[i:i + len(title)] == title:
                text = (" - " if level == 0 else " ").join(title)
                stack = [t for t in stack if t[0] < level] + [(level, text)]
                i, k = i + len(title), k + 1
                continue
        m = re.match(r"Član (\d+)$", lines[i])
        if m:
            where[f"čl. {m.group(1)}"] = list(stack)
        out.append(lines[i])
        i += 1
    if k != len(LAND_REGISTER_TITLES):
        raise SystemExit(f"{act['slug']}: title {LAND_REGISTER_TITLES[k][1]!r} not found in order")
    act["titles"] = where
    return out, notes


def land_register_titles(act: dict, articles: list[dict]) -> list[str]:
    """Sets "part" (DIO / A.-B. / GLAVA) and "section" (numbered / lettered / unnumbered title) from read_land_register."""
    for a in articles:
        stack = act["titles"][a["article"]]
        part = " / ".join(t for level, t in stack if level <= 2)
        section = " / ".join(t for level, t in stack if level >= 3)
        a.pop("part", None)
        a.pop("section", None)
        entry = {"article": a.pop("article")}
        if part:
            entry["part"] = part
        if section:
            entry["section"] = section
        entry.update(a)
        a.clear()
        a.update(entry)
    return [f"Division titles ({len(LAND_REGISTER_TITLES)}) taken out of the text in the order printed and set on each "
            "article (property.py, LAND_REGISTER_TITLES): 'part' is DIO (its second line joined with ' - ': 'DRUGI DIO - "
            "KATASTAR'), 'A.'/'B.' and GLAVA; 'section' is the numbered title ('1. Opšte odredbe', bold italic or bold), "
            "the lettered one ('a. Vrsta upisa', italic) and the unnumbered one in bold ('Popisni list', 'Posebne odredbe "
            "o vlasništvu'). The text prints the lettered titles 'a.' with a full stop, kept so."] + rejoin(act, articles)


def check_repeal(act: dict) -> None:
    """The words recorded for the repealed articles (meta.json 'repealed') are in the repealing act as downloaded."""
    raw = procurement.folder(act) / "raw" / "2-12.pdf"
    text = labour_bylaws.squeeze("\n".join(labour_bylaws.text_lines(act, raw.read_bytes())))
    if labour_bylaws.squeeze(LAND_REGISTER_REPEAL) not in text:
        raise SystemExit(f"{act['slug']}: 2/12 čl. 90 not found in raw/2-12.pdf as recorded")


def fbih_property(act: dict, articles: list[dict]) -> list[str]:
    """The splitter joins "Dio prvi" and the part's title line with a space ("Dio prvi OPĆE ODREDBE …"); written with
    " - " as the other titles ("Glava I - POJAM", corpus/README.md)."""
    fixed = set()
    for a in articles:
        part = re.sub(r"^(Dio (?:prvi|drugi|treći|četvrti|peti)) (?=[A-ZČĆŠĐŽ]{2})", r"\1 - ", a.get("part", ""))
        if part != a.get("part", ""):
            fixed.add(part.split(" / ")[0])
            a["part"] = part
    return ([f"Part titles printed on two lines ('Dio prvi' / 'OPĆE ODREDBE …') joined with ' - ': "
             + "; ".join(sorted(fixed)) + "."] if fixed else []) + rejoin(act, articles)


FBIH_DIO1 = "DIO PRVI - NASLJEDNO PRAVO"
FBIH_GLAVA2 = FBIH_DIO1 + " / II. NASLJEĐIVANJE NA OSNOVU ZAKONA"
FBIH_GLAVA3 = FBIH_DIO1 + " / III. NASLJEĐIVANJE NA OSNOVU TESTAMENTA"
FBIH_NUZNI = "1. NUŽNI NASLJEDNICI I NUŽNI I RASPOLOŽIVI DIO OSTAVINE"
FBIH_URACUNAVANJE = "C. URAČUNAVANJE POKLONA I LEGATA U NASLJEDNI DIO"


def fbih_inheritance(act: dict, articles: list[dict]) -> list[str]:
    """The FBiH inheritance law nests DIO › glava "II. …" › odjeljak "A. …" › a title in capitals "1. NASLJEDNI REDOVI" ›
    a sub-title "a) Prvi nasljedni red". The splitter reads "1. NASLJEDNI REDOVI" as part of the title "A. …", drops
    "B. NUŽNI NASLJEDNICI" and starts a new outermost part at "1. NUŽNI …", and from "C. URAČUNAVANJE …" on puts that
    title above "DIO PRVI"; it also takes the last lines of the certificate form in čl. 91 ("PEČAT", "(Dopuniti ako je
    potrebno)") for a part and for the title of čl. 92. Here "part" is set to DIO / glava / odjeljak, as printed, and the
    numbered titles in capitals go to "section", above the lettered sub-titles (a lettered sub-title follows the one
    before it, not under it)."""
    def place(a: dict) -> tuple[str, str | None]:
        part, section = a.get("part", ""), a.get("section")
        if part == FBIH_GLAVA2 + " / A. ZAKONSKI NASLJEDNICI 1. NASLJEDNI REDOVI":
            if section and section[0].isdigit():
                return FBIH_GLAVA2 + " / A. ZAKONSKI NASLJEDNICI", section
            return FBIH_GLAVA2 + " / A. ZAKONSKI NASLJEDNICI", "1. NASLJEDNI REDOVI" + (" / " + section if section else "")
        if part == FBIH_NUZNI or part.startswith(FBIH_NUZNI + " / "):
            title = part[len(FBIH_NUZNI) + 3:] or FBIH_NUZNI
            return FBIH_GLAVA2 + " / B. NUŽNI NASLJEDNICI", title + (" / " + section if section else "")
        if part == FBIH_URACUNAVANJE:
            return FBIH_GLAVA2 + " / " + FBIH_URACUNAVANJE, section
        if part.startswith(FBIH_URACUNAVANJE + " / PEČAT / "):
            return FBIH_GLAVA3 + part[len(FBIH_URACUNAVANJE + " / PEČAT"):], section
        if part == FBIH_URACUNAVANJE + " / PEČAT":
            return FBIH_GLAVA3 + " / C. MEĐUNARODNI TESTAMENT", section
        if part.startswith(FBIH_URACUNAVANJE + " / "):
            return FBIH_DIO1 + part[len(FBIH_URACUNAVANJE):], section
        return part, section

    def siblings(section: str | None) -> str | None:   # "a) Prvi nasljedni red / b) Drugi …": b) follows a), not under it
        if not section:
            return section
        out: list[str] = []
        for title in section.split(" / "):
            if out and re.match(r"[a-z]\) ", title) and re.match(r"[a-z]\) ", out[-1]):
                out[-1] = title
            else:
                out.append(title)
        return " / ".join(out)

    changed = []
    for a in articles:
        part, section = place(a)
        section = siblings(section)
        if (part, section) != (a.get("part"), a.get("section")):
            a["part"] = part
            if section:
                a["section"] = section
            else:
                a.pop("section", None)
            changed.append(a["article"])
    form = next(a for a in articles if a["article"] == "čl. 91")
    after = next(a for a in articles if a["article"] == "čl. 92")
    if not form["paragraphs"][-1].endswith("\nPOTPIS i eventualno") or after.get("heading") != "(Dopuniti ako je potrebno)":
        raise SystemExit(f"{act['slug']}: the certificate form does not end as expected")
    form["paragraphs"][-1] += "\nPEČAT\n(Dopuniti ako je potrebno)"
    del after["heading"]
    return [f"Division titles placed as printed (the splitter misread the nesting; property.py, fbih_inheritance): "
            f"'part' is DIO / glava ('II. …') / odjeljak ('A. …'), and the numbered titles in capitals ('1. NASLJEDNI "
            f"REDOVI', '1. NUŽNI NASLJEDNICI …') are 'section', above the lettered sub-titles ('b) Drugi nasljedni red' "
            f"follows 'a) Prvi nasljedni red', not under it); {len(changed)} articles "
            f"({changed[0]}–{changed[-1][4:]}). The last lines of the certificate form in čl. 91, 'PEČAT' and '(Dopuniti "
            f"ako je potrebno)', which the splitter took for a part and for the title of čl. 92, are put back at the end of "
            f"čl. 91; čl. 92 prints no title."] + rejoin(act, articles)


ACTS = {
    "brcko-property": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-vlasnistvu-i-drugim-stvarnim-pravima",
        "title": "Zakon o vlasništvu i drugim stvarnim pravima",
        "gazette": "Službeni glasnik Brčko distrikta BiH 8/24 (prečišćeni tekst; 11/01, 8/03, 40/04, 19/07, 26/21, 44/22)",
        "url": brcko_url(BRCKO_PROPERTY,
                         "003 8-24 Zakon o vlasnis--tvu i drugim stvarnim pravima - prec--is--c-eni tekst B.pdf"),
        "start": "I. OPŠTE ODREDBE",
        "consolidated": True,
        "read": read_joined,
        "joins": ["Distrikt).", "Skupština) donesenom", "28/77),"],
        "fix": rejoin,
        "amendments": [],
        "also": [brcko_page(BRCKO_PROPERTY)],
        "notes": BRCKO_PROPERTY_NOTES,
    },
    "brcko-inheritance": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-nasljedjivanju-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 36/17",
        "url": brcko_url(BRCKO_INHERITANCE, "001 36-17 Zakon o nasljedjivanju Brc+ko distrikta BiH  B.pdf"),
        "start": "DIO PRVI",
        "end": "Broj: 01-02-227/17",
        "drop": [("BOSNA I HERCEGOVINA БОСНА", "Član 3")],
        "read": read_joined,
        "joins": ["Brčko distrikt) ostvaruje"],
        "splits": ["(Forma ugovora o nasljeđivanju)", "(Neprenosivost prava)", "(Poseban slučaj ništavosti ugovora)",
                   "(Pozivanje izvršioca testamenta)"],
        "fix": certificate_form,
        "keep_lines": ["čl. 95"],
        "amendments": [],
        "also": [brcko_page(BRCKO_INHERITANCE)],
        "notes": BRCKO_INHERITANCE_NOTES,
    },
    "brcko-land-register": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-registru-zemljista-i-prava-na-zemljistu",
        "title": "Zakon o registru zemljišta i prava na zemljištu",
        "gazette": "Službeni glasnik Brčko distrikta BiH 11/01, 1/03, 14/03, 19/07, 2/08 (čl. 161–224 repealed by 2/12)",
        "url": brcko_url(BRCKO_LAND_REGISTER, "000 11-01 Zakon o registru zemljis--ta i prava na zemljis--tu.pdf"),
        "reader": "win2pdf",
        "read": read_land_register,
        "start": "Z A K O N",
        "drop": [("Z A K O N", "Član 1")],
        "end": "\ufffd",
        "replace": [("član 42", "Član 42"), ("član 66", "Član 66")],
        "fix": land_register_titles,
        "amendments": [
            {"act": "1/03", "file": "1-03.pdf",
             "url": brcko_url(BRCKO_LAND_REGISTER, "000 1-03 Zakon o izmj. i dop. Zakona o reg zemljis--ta.pdf")},
            {"act": "14/03", "file": "14-03.pdf",
             "url": brcko_url(BRCKO_LAND_REGISTER, "000 14-03 Zakon o izmj. i dop. Zakona o reg zemljis--ta.pdf")},
            {"act": "19/07", "file": "19-07.pdf",
             "url": brcko_url(BRCKO_LAND_REGISTER, "000 19-07 Zakon o izmjenama Zakona o registru zemljis--ta.pdf")},
            {"act": "2/08", "file": "2-08.pdf",
             "url": brcko_url(BRCKO_LAND_REGISTER, "000 2-08 Zakon o izmjenama zakona o registru zemljis--ta.pdf")},
            {"act": "2/12", "file": "2-12.pdf",
             "url": brcko_url(BRCKO_CADASTRE,
                              "000 02-12 Zakon o premjeru i katastru nekretnina u Brc--ko distriktu BiH.pdf")},
        ],
        "also": [brcko_page(BRCKO_LAND_REGISTER), brcko_page(BRCKO_CADASTRE)],
        "after": check_repeal,
        "repealed": {f"čl. {n}": {"by": "2/12 čl. 90 (Zakon o premjeru i katastru nekretnina u Brčko distriktu BiH, applied "
                                         "from 1 July 2012 by its čl. 91)",
                                  "footnote": LAND_REGISTER_REPEAL, "kind": "act"} for n in range(161, 225)},
        "notes": BRCKO_LAND_REGISTER_NOTES,
    },
    "brcko-district-property": {
        "jurisdiction": "brcko",
        "slug": "zakon-o-upisu-stvarnih-prava-na-nekretninama-u-vlasnistvu-brcko-distrikta-bosne-i-hercegovine",
        "title": "Zakon o upisu stvarnih prava na nekretninama u vlasništvu Brčko distrikta Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH 26/04",
        "url": brcko_url(BRCKO_DISTRICT_PROPERTY, "000 26-04 Zakon o upisu stvarnih prava na nekretninama u vlasnis--tvu "
                         "Brc--ko distrikta BiH.pdf"),
        "start": "Član 1",
        "end": "Б о с н а",
        "read": read_joined,
        "amendments": [],
        "also": [brcko_page(BRCKO_DISTRICT_PROPERTY)],
        "notes": BRCKO_DISTRICT_PROPERTY_NOTES,
    },
    "fbih-property": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-stvarnim-pravima",
        "title": "Zakon o stvarnim pravima",
        "gazette": "Službene novine Federacije BiH 66/13, 100/13, 32/19 (presuda Ustavnog suda FBiH)",
        "url": FBIH_REGISTER + "2013/zakoni/26bos.html",
        "published": {"issue": "66/13", "date": "2013-08-28",
                      "source": "act list of Službene novine FBiH 66/13 on sluzbenilist.ba (gazette_toc.py, MH-135)"},
        "reader": "fbih_register",
        "read": read_register,
        "labels": FBIH_PROPERTY_LABELS,
        "splits": ["Razvrgnuće uspostavom etažnog vlasništva"],
        "fix": fbih_property,
        "start": "Dio prvi",
        "end_line": "Predsjedavajući",
        "layout": {"title_below": True},
        "amendments": [
            {"act": "100/13", "file": "100-13.html", "url": FBIH_REGISTER + "2013/zakoni/40bos.html"},
        ],
        "also": [FBIH_REGISTER + "2013/zakoni/26hrv.html", FBIH_REGISTER + "2013/zakoni/40hrv.html",
                 BILLS + "Zakon%20o%20izmjenama%20zakona%20o%20stvarnim%20pravima_bos.pdf",
                 BILLS_2026 + "prijedlog-zakona-o-stvarnim-pravima-h_1769775791.pdf"],
        "notes": FBIH_PROPERTY_NOTES,
    },
    "fbih-inheritance": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-nasljedjivanju-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o nasljeđivanju u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 80/14, 32/19 (presuda Ustavnog suda FBiH)",
        "url": FBIH_REGISTER + "2014/zakoni/43.htm",
        "published": {"issue": "80/14", "date": "2014-10-01",
                      "source": "act list of Službene novine FBiH 80/14 on sluzbenilist.ba (gazette_toc.py, MH-135)"},
        "reader": "fbih_register",
        "start": "DIO PRVI",
        "end_line": "Predsjedavajući",
        "layout": {"title_above": True},
        "fix": fbih_inheritance,
        "keep_lines": ["čl. 91"],
        "amendments": [],
        "court_edits": True,
        "also": [FBIH_REGISTER + "2014/zakoni/43h.htm",
                 BILLS + "Zakon%20o%20izmjenama%20zakona%20o%20nasljedjivanju_bos.pdf"],
        "notes": FBIH_INHERITANCE_NOTES,
    },
    "fbih-land-register": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-zemljisnim-knjigama-federacije-bosne-i-hercegovine",
        "title": "Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 19/03, 54/04, 32/19 (presuda Ustavnog suda FBiH), 61/22",
        "url": FBIH_REGISTER + "2003/zakoni/11bos.htm",
        "published": {"issue": "19/03", "date": "2003-05-13",
                      "source": "act list of Službene novine FBiH 19/03 on sluzbenilist.ba (gazette_toc.py, MH-135)"},
        "reader": "fbih_register",
        "start": "I - OPĆE ODREDBE",
        "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
        "read": read_register,
        "splits": ["Član 69."],
        "replace": [("ravo na izvode zemljišnoknjižnih uložaka", "Pravo na izvode zemljišnoknjižnih uložaka")],
        "layout": {"title_below": True},
        "fix": rejoin,
        "amendments": [
            {"act": "54/04", "file": "54-04.html", "url": FBIH_REGISTER + "2004/zakoni/37bos.htm"},
            {"act": "61/22", "file": "61-22.html",
             "url": "https://fbihvlada.gov.ba/bs/33-zakon-o-dopuni-zakona-o-zemljisnim-knjigama-federacije-bosne-i-hercegovine"},
        ],
        "also": [FBIH_REGISTER + "2003/zakoni/11hrv.htm", FBIH_REGISTER + "2004/zakoni/37hrv.htm",
                 BILLS + "Zakon%20o%20izmjenama%20zakona%20o%20zemljisnim%20knjigama%20FBiH_bos.pdf",
                 BILLS_2026 + "prijedlog-zakona-zemljisne-knjige-h_1769781463.pdf",
                 "https://fbihvlada.gov.ba/bs/hronoloski-registar-zakona-objavljenih-u-sluzbenim-novinama-federacije-bih-u-2022-godini"],
        "notes": FBIH_LAND_REGISTER_NOTES,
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
            if act.get("after"):
                act["after"](act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
