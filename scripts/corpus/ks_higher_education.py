#!/usr/bin/env python3
"""Ingests the acts of Kanton Sarajevo that carry out its law on higher education (36/22), and the law on the temporary
co-financing of State institutions of culture and education (MH-3009); the rulebooks on student records, public documents,
the register of student organisations and the co-financing procedure (MH-3176).

  python3 scripts/corpus/ks_higher_education.py [--offline] [--only KEY]

- NORMS (41/26): the glyphs are filled outlines without a text layer, read with zzh_reader.py and the table
  outline_glyphs/ks-sluzbene-novine-41-26.json (about 40 seconds); its six tables, in smaller type, are TABLES,
  transcribed from renderings. The decision that adopts the Norms has two articles of its own: they are in the notes.
- TITLES (46/23 with 3/24 and 41/24), REGISTERS (46/23), ACCREDITATION (48/23): gazette pages with a text layer whose
  fonts give č, Č, ž, Ž, đ as ĉ, Ĉ, ţ, Ţ, Ċ or Ď (LETTERS). The amending rulebooks 3/24 and 41/24 are scans: their
  words are in transcribed/, their edits in amendments/. 26/24 and 21/25 were not found (notes).
- COFINANCING (17/24): a scan, transcribed from renderings (transcribed/).
- RECORDS and DOCUMENTS (46/23): text layer as above; DOCUMENTS with 3/24, a scan (transcribed/, amendments/). Their forms are left out (notes).
- STUDENTS (47/14): text layer in the old Latin YU font, word gaps from 0.08 em; its three forms are images, transcribed (STUDENT_FORMS).
- PROCEDURES (2026): the Ministry's signed copy, a scan, transcribed. It was not published in the gazette.

--offline uses the files already in raw/.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402
import zzh_reader  # noqa: E402
from yu_font import SIMPLE  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

CANTON = "canton-sarajevo"
NAME = "Službene novine Kantona Sarajevo"
READ = "2026-12-29"   # the acts of MH-3176: 2027-01-01
YU = str.maketrans({c: t for c, t in SIMPLE.items() if c not in "wqx"})   # nj, lj, dž are spelled with two letters
LETTERS = ("ĉĈţŢĊĎż", "čČžŽđđž")
RUNNING = re.compile(r"^S L U Ž B E N E N O V I N E$|KANTONA SARAJEVO.*Strana \d+$|Strana \d+ KANTONA SARAJEVO")
UNSA = "https://unsa.ba/sites/default/files/dodatak/"
MON = "https://mon.ks.gov.ba/sites/mon.ks.gov.ba/files/"

FILES = {   # raw name: (address, SHA-256)
    "41-26": (UNSA + "2026-10/Normativi%20i%20standardi%20-%2015.%2010.%202026..pdf",
              "dc46ec1c963943d9111aaf7e8d620624c5079086c0f7a18ae2b012d1a8e0c7ce"),
    "46-23-titles": (UNSA + "2024-01/Pravilnik%20o%20sticanju%20i%20koristenju%20akademskih%20titula.pdf",
                     "0a5ac0b59a2ba9b635fa01ba1a711149d38695f419d706431d3824c96b2ad59b"),
    "3-24": (MON + "2024-02/Pravilnik%20o%20dopuni%20Pravilnika%20o%20stjecanju%20i%20koristenju%20akademskih%20titula%202024_0.pdf",
             "35c8dad5ca1163173d1302d4d0e2235cdd922c972ee2648c05249279365f3c8c"),
    "41-24": (UNSA + "2025-05/nove%20akademske%20titule%20sl%2041_24.pdf",
              "344ded5316d8a85a0d357decca3c9e1f43c8d3d7807bb1c73f25bf963e18eb45"),
    "46-23-registers": (UNSA + "2024-01/Pravilnik%20o%20postupku%20osnivanja.pdf",
                        "b422c67e80875b553039b2bde4f6228e0687c7d8e673e42ad7980c5aecbff82a"),
    "48-23": ("https://sdo.ius.edu.ba/sites/default/files/docs/doc_1.pdf",
              "c3745b75aff3f9d737e443c82dd5956c4050dab323211f17104aed2d8c62edc9"),
    "17-24": ("https://mks.ks.gov.ba/sites/mks.ks.gov.ba/files/2024-05/Zakon%20o%20privremenom%20preuzimanju%20sufinansiranja%20"
              "institucija%20kulture%20i%20obrazovanja%20%C4%8Diji%20je%20osniva%C4%8D%20Bosna%20i%20Hercegovina.pdf",
              "0495a38b928a0438370a29bb85e46a46fe02272eb5fb1a5a64950addb9ae51e8"),
    "46-23-records": (UNSA + "2024-01/Pravilnik%20maticne%20knjige%20i%20evidencije.pdf",
                      "7c477b9ec92c5f8c81848c63a88155cf483a75c4194a5bc6d436802995cfd146"),
    "46-23-documents": (UNSA + "2024-01/Pravilnik%20o%20sadrzaju%20javnih%20isprava.pdf",
                        "aab7eb87981977a006d4d8702a092f916a88ae44a1852b4ae34ad87018cefeef"),
    "3-24-documents": (MON + "2024-02/Pravilnik%20o%20dopunama%20Pravilnika%20o%20sadrzaju%20javnih%20isprava%202024_0.pdf",
                       "cbe08436debe1d612a3102d663f671eeb14649a544b282c91f156837868ad99d"),
    "47-14": (MON + "2022-12/Pravilnik%20o%20registru%20student.org_.KS_.pdf",
              "12f7ab8a0c34f6502d15667eb9c2340e13cb41a8e6d9770e1749c879854a97b1"),
    "procedures": (MON + "2026-03/pravilnik-o-internim-procedurama-sufinansiranja-institucija-iz-oblasti-kulture-i-obrazovanja-ciji-je-osnivac-"
                   "bosna-i-hercegovina.pdf", "ae5c495b6f55ccfeb6a8d3aa91d46f8f00c7334612465c59ed4ffcec84a3c7b3"),
}

PRACTICE = "auditorne vježbe, računske vježbe i sl., | 25"
TABLES = {   # (article, paragraph): the table under it, transcribed from renderings of the page
    ("čl. 6", 1): [
        "Redni broj | Grupacija | Broj studenata za nastavnu liniju | Broj studenata za nastavnu liniju za vanredni studij",
        "1. | Umjetnosti | 50 | -", "2. | Humanističkih nauka | 100 | 50",
        "3. | Prirodno-matematičkih i biotehničkih nauka | 100 | 50", "4. | Medicinskih nauka | 100 | -",
        "5. | Tehničkih nauka | 100 | 50", "6. | Društvenih nauka | 100 | 50"],
    ("čl. 7", 1): [
        "Redni broj | Vrsta-struktura vježbi, odnosno rada u seminaru za: | Broj studenata",
        "1. | Umjetnost:", "a) individualna nastava, | 1",
        "b) stručni predmeti u zavisnosti od specifičnosti studijskog programa, | 2-10", "c) " + PRACTICE, "d) seminari. | 25",
        "2. | Humanističke nauke:", "a) nastavni predmeti metodike nastave, | 5",
        "b) nastavni predmeti stranog jezika kao glavnog predmeta, | 10", "c) " + PRACTICE, "d) seminari. | 25",
        "3. | Prirodno-matematičke i biotehničke nauke:",
        "a) nastavni predmeti sa složenijim nastavnim procesom sa više od 50% eksperimentalnog, grafičkog i laboratorijskog rada, | 10",
        "b) nastavni predmeti do 50% eksperimentalnog, grafičkog i laboratorijskog rada, laboratorijske vježbe, | 15",
        "c) " + PRACTICE, "d) seminari. | 25",
        "4. | Medicinske nauke:", "a) posebne kliničke vježbe, | 5", "b) kliničke vježbe, | 10",
        "c) nastavni predmeti sa složenijim nastavnim procesom sa više od 50% eksperimentalnog i laboratorijskog rada, | 10",
        "d) nastavni predmeti do 50% eksperimentalnog i laboratorijskog rada, laboratorijske vježbe, predklinički nastavni predmeti, | 15",
        "e) " + PRACTICE, "f) seminari. | 25",
        "5. | Tehničke nauke:",
        "a) posebni nastavni predmeti na studijima tehničkih nauka, nastavni predmeti sa složenijim nastavnim procesom sa više od 50% "
        "eksperimentalnog, grafičkog i laboratorijskog rada, | 10",
        "b) nastavne predmete do 50% eksperimentalnog, grafičkog i laboratorijskog rada i laboratorijske vježbe, | 20",
        "c) " + PRACTICE, "d) seminari. | 25",
        "6. | Društvene nauke:", "a) predmeti iz oblasti kinezologije, | 15", "b) " + PRACTICE, "c) seminari. | 25"],
    ("čl. 21", 1): [
        "Broj studenata | Broj ostalih zaposlenika u studentskoj službi uključujući šefa, odnosno rukovodioca službe",
        "do 350 studenata | 1", "od 351 do 800 studenata | 2", "od 801 do 1.300 studenata | 3", "od 1.301 i više studenata | 4"],
    ("čl. 22", 3): [
        "Broj korisnika | Broj bibliotekara | Broj knjižničara i ostalih zaposlenika u biblioteci",
        "do 500 korisnika | 1 | -", "od 501 do 1.000 korisnika | 1 | 1", "od 1.001 do 1.500 korisnika | 2 | 1",
        "od 1.501 i više korisnika | 2 | 2"],
    ("čl. 23", 3): [
        "Grupacija | Norma po jednom radniku (m² tlocrtne površine)", "Članice iz grupacije umjetnosti | 500 m²",
        "Članice na kojima je više od 50% eksperimentalnih i laboratorijskih vježbi | 700 m²",
        "Ostale članice visokoškolske ustanove | 900 m²"],
    ("čl. 25", 2): [
        "Redni broj | Oblast | Optimalna površina po jednom studentu", "1. | Umjetnost | 25-30 m²", "2. | Medicinske nauke | 17 m²",
        "3. | Tehničke nauke | 15 m²", "4. | Prirodno-matematičke i biotehničke nauke", "a) matematika, | 8 m²",
        "b) teorijska fizika i geografija, | 10 m²", "c) hemija, biologija, eksperimentalna fizika i informatika, | 12 m²",
        "d) biotehničke nauke. | 15 m²", "5. | Humanističke nauke | 7 m²", "6. | Društvene nauke | 7 m²"],
}
TABLE_AFTER = {   # the end of the line above each table; everything up to the next numbered paragraph is the table
    "po grupacijama nauka kako slijedi:", "cjeloživotnog obrazovanja, i to:", "prema sljedećoj tabeli:",
    "po jednom izvršiocu kako slijedi:", "oblast studija utvrđuje se kako slijedi:", "ciklusa, kako slijedi:"}
DIVIDED = ("vredno-vanje", "multidis-ciplinarnom", "intelek-tualnog")   # words divided at a line end; every other hyphen there is a compound's

REGISTER_FORM = [
    "Obrazac –Reg-VŠU", "Registar akreditovanih visokoškolskih ustanova na području Kantona Sarajevo",
    "a) | Broj knjige: | Redni broj: | Datum upisa:", "b) VISOKOŠKOLSKA USTANOVA | Napomene", "Naziv", "Članica",
    "c) SJEDIŠTE I ADRESA", "Visokoškolska ustanova", "Članica",
    "d) Naziv osnivača i status visokoškolske ustanove (javna ustanova/ustanova)",
    "e) Broj i datum akta nadležnog organa o davanju saglasnosti na elaborat o društveno-ekonomskoj opravdanosti osnivanja (Vlada; Skupština)",
    "f) Broj i datum rješenja Ministarstva o ispunjavanju uslova za početak rada",
    "g) Statusne promjene (akt Vlade i Skupštine o statusnoj promjeni i Rješenje Ministarstva o statusnoj promjeni)",
    "h) Akreditacija visokoškolske ustanove (akt Ministarstva) | Dodjela: | Odbijanje: | Uslovna: | Oduzimanje:",
    "i) Broj i datum akta nadležnog organa o prestanku/zabrani rada visokoškolskoj ustanovi", "j) Napomena",
]

STUDENT_FORMS = [   # the images on pages 3 to 5 of the issue; letterhead, addresses and signature lines left out
    {"article": "Obrazac UPISA", "heading": "OBRAZAC UPISA u Registar studentskih organizacija na području Kantona Sarajevo", "paragraphs": [
        "Naziv studentske organizacije:", "Skraćeni naziv studentske organizacije:", "Sjedište (grad/općina, ulica, kontakt telefon):",
        "Oblik studentske organizacije (studentsko vijeće, studentski parlament, unija studenata):",
        "Djelatnosti i ciljevi studentske organizacije:", "Osoba/e ovlaštena/e za zastupanje (ime, prezime, adresa stanovanja i funkcija):",
        "Prilozi:\na) Rješenje o upisu u Registra udruženja i fondacija izdat od strane Ministarstva pravde i uprave Kantona Sarajevo\n"
        "b) Statut organizacije;\nc) Odluka nadležnog organa udruženja o imenovanju osobe/a za zastupanje studentske organizacije;\n"
        "d) Kopija lične karte osobe/a ovlaštene/ih za zastupanje."]},
    {"article": "Obrazac PROMJENE", "heading": "OBRAZAC PROMJENE u Registru studentskih organizacija na području Kantona Sarajevo", "paragraphs": [
        "Naziv studentske organizacije:", "Novi naziv studentske organizacije:", "Skraćeni naziv studentske organizacije:",
        "Novi skraćeni naziv studentske organizacije:", "Sjedište (grad/općina, ulica, kontakt telefon):",
        "Novo sjedište (grad/općina, ulica, kontakt telefon):", "Djelatnosti i ciljevi studentske organizacije:",
        "Nove djelatnosti i ciljevi studentske organizacije:", "Osoba/e ovlaštena/e za zastupanje (ime, prezime, adresa stanovanja i funkcija):",
        "Nova/e osoba/e ovlaštena/e za zastupanje (ime, prezime, adresa stanovanja i funkcija):",
        "Zahtjev za upis promjena u Registru podnosi se na Obrascu promjene sa priloženim dokazima u zavisnosti od toga o kojoj je promjeni riječ.",
        "Prilozi:\na) Odluka/e nadležnog tijela studentske organizacije o promjeni;\n"
        "b) Zapisnik sa sjednice o radu tijela studentske organizacije koje je donijelo odluku o promjeni;\n"
        "c) Kopija lične karte osobe/a ovlaštene/ih za zastupanje;\nd) Ostala relevantna dokumentacija."]},
    {"article": "Obrazac R-SO", "heading": "Registar studentskih organizacija na području Kantona Sarajevo", "paragraphs": [
        "a) Redni broj: ___ Datum upisa: ___ | b) Registarski broj: ___", "c) STUDENTSKA ORGANIZACIJA | Napomene", "Naziv", "Skraćeni naziv", "Adresa",
        "d) Broj i datum rješenja o upisu u Registar", "e) Ciljevi i djelatnost studentske organizacije",
        "f) Ovlaštena osoba za zastupanje studentske organizacije", "g) Statusne promjene",
        "h) Broj i datum akta o prestanku rada studentske organizacije", "i) Broj i datum rješenja o brisanju studentske organizacije iz Registra",
        "j) Napomene"]},
]

LISTS = ("the act lists of every issue of Službene novine Kantona Sarajevo from {} to 51/26 (scripts/corpus/gazette_toc.py --gazette ks; the issues "
         "whose page lists no act are in corpus/sources/canton-sarajevo--education.md)")
MINISTER = "Made by the Minister for Science, Higher Education and Youth of Kanton Sarajevo"

ACTS = {
    "norms": {
        "slug": "normativi-i-standardi-za-obavljanje-djelatnosti-visokog-obrazovanja-na-podrucju-kantona-sarajevo",
        "title": "Normativi i standardi za obavljanje djelatnosti visokog obrazovanja na području Kantona Sarajevo",
        "issues": ["41/26"], "date": "2026-10-15", "printed": "Četvrtak, 15. 10. 2026.", "files": ["41-26"], "articles": 36,
        "notes": [
            "Adopted by the Government of Kanton Sarajevo with the Odluka o donošenju normativa i standarda za obavljanje djelatnosti visokog obrazovanja na "
            "području Kantona Sarajevo, Broj 02-04-40828-5/26 of 1. 10. 2026 (the Norms themselves: Broj 02-04-40828-5.1/26), published on 15. 10. 2026, pp. 12–23. "
            "The decision's two articles are not entries here: 'Član 1. Ovom odlukom donose se Normativi i standardi za obavljanje djelatnosti visokog obrazovanja na "
            "području Kantona Sarajevo, koji čine sastavni dio ove odluke.' and 'Član 2. Ova odluka stupa na snagu danom donošenja, a objavit će se u \"Službenim "
            "novinama Kantona Sarajevo.\"' By that article they are in force from the day of adoption, 1. 10. 2026, two weeks before publication. The Norms have no "
            "provision of their own on entry into force; čl. 36 repeals the Standardi i normativi of 17/19 when they enter into force.",
            "Kept as printed: 'ustavama' and 'ustonavama' for 'ustanovama' (čl. 13), 'raspoložim sredstvima' (čl. 33), 'računarske učinioce' (čl. 28), 'Bosne i "
            "Hercegovini' (čl. 3), 'Broj i struktura nenastavnog osoblje' (čl. 20), two paragraphs of čl. 22 that both begin 'Precizan broj bibliotečkog osoblja', and "
            "references to 'tabela iz stava (1) ovog člana' where the table stands in st. (3) (čl. 22 st. (6), čl. 23 st. (4)). čl. 23 st. (3) says the number of "
            "cleaners is not set 'brojem iz stava (1) ovog člana', which is about IT staff.",
            "Amendment check (2026-12-29, MH-3009): the act lists of issues 41/26 to 51/26 name no act amending or correcting the Norms.",
            "Text as read (scripts/corpus/ks_higher_education.py): the PDF of the University of Sarajevo draws every glyph as an outline and has no text layer; the "
            "glyphs were identified with a hand-made table (scripts/corpus/outline_glyphs/ks-sluzbene-novine-41-26.json) and the reading compared with renderings of the "
            "pages. The six tables (čl. 6, 7, 21, 22, 23, 25) were transcribed by hand from renderings: one line per row, cells joined by ' | ', a merged row number once. "
            "Words divided at a line end, joined: vrednovanje, multidisciplinarnom, intelektualnog."],
    },
    "titles": {
        "slug": "pravilnik-o-stjecanju-i-koristenju-akademskih-titula-strucnih-i-naucnih-umjetnickih-zvanja-na-visokoskolskim-ustanovama",
        "title": ("Pravilnik o stjecanju i korištenju akademskih titula, stručnih i naučnih/umjetničkih zvanja na visokoškolskim ustanovama na području "
                  "Kantona Sarajevo"),
        "issues": ["46/23", "3/24", "41/24"], "date": "2023-11-02", "printed": "Četvrtak, 2. 11. 2023.", "articles": 15,
        "files": ["46-23-titles", "3-24", "41-24"], "words": "pravilnik-o-stjecanju-i-koristenju-akademskih-titula-izmjene", "last": "PODRUČJU KANTONA SARAJEVO", "number": "Broj 27/03-34-29990-5/23",
        "joins": [('Kantona Sarajevo", br.\n50/16 i 5/18)', 'Kantona Sarajevo", br. 50/16 i 5/18)')],
        "notes": [
            MINISTER + " under čl. 102 st. (2) of the Zakon o visokom obrazovanju (36/22); Broj 27/03-34-29990-5/23 of 26. 10. 2023, in force from 3. 11. 2023 (čl. 15); "
            "čl. 4 to 7 applied from 1. 10. 2024 (čl. 14).",
            "INCOMPLETE: the amending rulebook in 26/24 of 4. 7. 2024 was not found in any open source, so čl. 10 st. (3), which it added (41/24 adds its paragraph after "
            "'stava (3)'), is missing from this text; čl. 10 goes from (2) to (4). Whether 26/24 changed anything else is not known; its title speaks of one addition "
            "('Pravilnik o dopuni'). What was searched: corpus/sources/canton-sarajevo--education.md, MH-3009.",
            "Amendments applied: 3/24 (25. 1. 2024; Broj 27/03-34-29990-7/23 of 15. 1. 2024: čl. 10 st. (2)), in force the day after publication, and 41/24 (17. 10. 2024; Broj "
            "27/03-34-34885-1/24 of 1. 10. 2024: čl. 10 st. (4)). Both count the unnumbered text of čl. 10 as st. (1); it is printed without a number and stays so.",
            "The Spisak (the list of titles by institution and study programme, the annex of čl. 10) is not in the corpus: in 46/23 it is mostly images over some 50 "
            "pages. The list of 46/23 was changed in 3/24 and 26/24, replaced for use from 1. 10. 2024 by the list of 41/24, and again by the Spisak in 43/25 (30. 10. 2025), "
            "corrected in 5/26 (5. 2. 2026), which the Ministry publishes under čl. 11 without amending the rulebook.",
            "Kept as printed: 'nastavom planu i programu' (čl. 4, 5 and 7; 'nastavnom' in čl. 5 st. (1) and 6), 'stručng', 'sudijskim programom' (čl. 3), 'sadržane se u "
            "Spisku' (čl. 10), 'uvedni' (čl. 11), 'studijskih progama' (čl. 14), 'sticanje' beside 'stjecanje', 'Baccalaureus'.",
            "Amendment check (2026-12-29, MH-3009): " + LISTS.format("46/23") + ", titles with 'AKADEMSKIH TITULA': 3/24, 26/24, 41/24, 43/25, 5/26 and no repeal."],
    },
    "registers": {
        "slug": "pravilnik-o-postupku-osnivanja-i-utvrdjivanja-uslova-za-upis-u-registar-akreditovanih-visokoskolskih-ustanova-i-studijskih-programa",
        "title": ("Pravilnik o postupku osnivanja i utvrđivanja uslova za upis u Registar akreditovanih visokoškolskih ustanova na području Kantona Sarajevo i "
                  "Registar akreditovanih studijskih programa visokoškolskih ustanova na području Kantona Sarajevo"),
        "issues": ["46/23"], "date": "2023-11-02", "printed": "Četvrtak, 2. 11. 2023.", "articles": 32, "files": ["46-23-registers"],
        "last": "KANTONA SARAJEVO", "number": "Broj 27-03-34-29992-12/23",
        "joins": [("umjetničko- istraživačkog", "umjetničko-istraživačkog")],
        "notes": [
            MINISTER + " under čl. 41 st. (5) and 79 st. (3) of the Zakon o visokom obrazovanju (36/22); Broj 27-03-34-29992-12/23 of 25. 10. 2023, in force from "
            "3. 11. 2023 (čl. 32). It repealed the rulebook of 36/14 (čl. 31).",
            "The form of the Register of institutions (čl. 26 st. (2), 'Prilog 1. - Reg-VŠU') is the entry 'Prilog 1', transcribed from the images printed after the signature: "
            "one paragraph per row, cells joined by ' | ', empty cells and cover page left out. The form 'SK-Izvještaj', which čl. 13 st. (10) also calls 'Prilog br.1', "
            "is not printed in the gazette pages.",
            "Kept as printed: čl. 25 st. (1) refers to the data of 'člana 30. stav (1)', which are in čl. 26 st. (1); čl. 8 st. (3) to the bank guarantee 'iz stava (1)', which is "
            "in st. (2) c); čl. 9 c) speaks of a merger in the study for founding an institution; 'planiram' (čl. 7), 'visokoškoske' (čl. 12), 'komsiji' (čl. 13), "
            "'eleborata' (čl. 16), 'pravlinikom' (čl. 17, 22), 'imenovinom/resursa', 'raad' (čl. 17), 'relavantnom' (čl. 21, 23), 'odluka nadležnih' (čl. 21); lists that go "
            "from p) to r) and from v) to z).",
            "Amendment check (2026-12-29, MH-3009): " + LISTS.format("46/23") + ", titles with 'REGISTAR AKREDITOVANIH' and 'POSTUPKU OSNIVANJA': no amendment, correction or repeal."],
    },
    "accreditation": {
        "slug": "pravilnik-o-akreditaciji-visokoskolskih-ustanova-i-studijskih-programa",
        "title": "Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa",
        "issues": ["48/23"], "date": "2023-11-16", "printed": "Četvrtak, 16. 11. 2023.", "articles": 39, "files": ["48-23"],
        "starts": ("I. ",), "last": "STUDIJSKIH PROGRAMA", "number": "Broj 27/03-02-29994-4/23",
        "joins": [("dokumentacije iz st.\n(1) i (2)", "dokumentacije iz st. (1) i (2)", 2)],
        "notes": [
            MINISTER + " under čl. 79 st. (3) of the Zakon o visokom obrazovanju (36/22); Broj 27/03-02-29994-4/23 of 27. 10. 2023, in force from 17. 11. 2023 "
            "(čl. 39). It repealed the rulebook of 21/19 (čl. 38).",
            "NOT CURRENT: this is the wording as published in 48/23. The Pravilnik o izmjeni i dopunama in 21/25 of 29. 5. 2025 amended it (one change and several additions, by "
            "its title) and was not found in any open source, so it is not known which articles changed. Cite a provision for the time after 29. 5. 2025 only with that "
            "reservation. What was searched: corpus/sources/canton-sarajevo--education.md, MH-3009.",
            "Kept as printed: 'tesktu' (čl. 4), 'unapjređenja' (čl. 5), 'samoeveluaciju' and 'visokoškolske ustanova' (čl. 9), 'koju je utvrdila Agenciju' (čl. 12, 19), "
            "'kreiranja plana' (čl. 22), 'koji ispunjavanju kriterije' (čl. 22), 'iz stava (2) ovog pravilnika' (čl. 31 st. (4)), 'akcionog plana ovog člana' (čl. 32), 'na području "
            "Kantona Sarajevu', 'Minstarstvu' (čl. 36).",
            "Source: the gazette pages 8 ff. posted by the International University of Sarajevo; the address the University of Sarajevo gives for its copy no longer serves it, and "
            "the Ministry's copy (mon.ks.gov.ba, 2024-01) is an image without text.",
            "Amendment check (2026-12-29, MH-3009): " + LISTS.format("48/23") + ", titles with 'AKREDITACIJ': 21/25 and no repeal."],
    },
    "cofinancing": {
        "slug": "zakon-o-privremenom-preuzimanju-sufinansiranja-institucija-kulture-i-obrazovanja-ciji-je-osnivac-bosna-i-hercegovina",
        "title": "Zakon o privremenom preuzimanju sufinansiranja institucija kulture i obrazovanja čiji je osnivač Bosna i Hercegovina", "rank": "law",
        "issues": ["17/24"], "date": "2024-05-03", "printed": "Petak, 3. 5. 2024. godine", "articles": 9, "files": ["17-24"],
        "scan": "zakon-o-privremenom-preuzimanju-sufinansiranja-institucija-kulture-i-obrazovanja-17-24", "number": "Broj 01-02-26538/24",
        "notes": [
            "Passed by the Skupština Kantona Sarajevo on 26. 4. 2024, Broj 01-02-26538/24, published on 3. 5. 2024 (pp. 1 and 2), in force on the eighth day from publication, 11. 5. "
            "2024 (čl. 9). It applies until Bosnia and Herzegovina begins to exercise the rights and duties of founder over the seven institutions (čl. 2 st. (2)).",
            "Kept as printed: čl. 4 has the items a), a), b); 'insitucije' (čl. 2), 'sufinanasiranja', 'podrazumjeva' (čl. 4), 'namjenjenim' (čl. 5); čl. 5 st. (2) cites 'člana 2. tač. c) "
            "do g)' without the paragraph; čl. 6 st. (1) obliges the institutions to report to the Government and the Assembly.",
            "Source: a scan of the gazette pages posted by the Ministry of Culture and Sport, transcribed by hand from renderings (scripts/corpus/transcribed/) and compared word by "
            "word with the text layer of the Government's bill (skupstina.ks.gov.ba): apart from reading errors of that layer, the only difference is the bill's items a), b), c) "
            "in čl. 4.",
            "Amendment check (2026-12-29, MH-3009): " + LISTS.format("17/24") + ", titles with 'SUFINANSIRANJ': no amendment, correction or repeal."],
    },
    "records": {
        "slug": "pravilnik-o-sadrzaju-i-izgledu-nacinu-vodjenja-maticnih-knjiga-i-evidencije-o-izdatim-diplomama",
        "title": "Pravilnik o sadržaju i izgledu, načinu vođenja matičnih knjiga i evidencije o izdatim diplomama",
        "issues": ["46/23"], "date": "2023-11-02", "printed": "Četvrtak, 2. 11. 2023.", "articles": 52, "files": ["46-23-records"],
        "starts": ("I - ",), "last": "DIPLOMAMA", "number": "Broj 27/03-34-29992-9/23",
        "joins": [("VŠO- NO - ", "VŠO-NO - "), ("uvjere-nja", "uvjerenja"), ("aka-demskom", "akademskom")],
        "notes": [
            MINISTER + " under čl. 75 st. (2) of the Zakon o visokom obrazovanju (36/22); Broj 27/03-34-29992-9/23 of 20. 10. 2023, in force from 3. 11. 2023, "
            "applied from the academic year 2024/2025 (čl. 52). It repeals no earlier rulebook; for students of the pre-Bologna system čl. 51 points to the rulebook "
            "of the Socialist Republic (Službeni list SR BiH 26/91, R BiH 17/93).",
            "The forms named in čl. 4 to 46 (prilog 1 to 18, VŠO-ST to VŠO-NO-D) are not entries here: those that are printed follow the signature as images "
            "of ruled pages. What each register contains is in the articles themselves.",
            "Kept as printed: 'ušešće' (čl. 3, 11), 'učešče' (čl. 7), 'opaćina' (čl. 17), 'na daljin - DL' (čl. 21), 'cjdoživotnog' (čl. 30), 'specijalističog' (čl. 41), 'VŠO-R- "
            "prilog 10.' (čl. 28), a closing bracket without an opening one (čl. 45); lists that go from p) to r); čl. 38, on the dual study, speaks of the 'prvi ciklus studija'; "
            "čl. 30 i) lists the registers of incoming students among the records of documents issued. The title of čl. 25 has no brackets.",
            "Amendment check (2027-01-01, MH-3176): " + LISTS.format("46/23") + ", titles with 'DIPLOM' and 'MATIČN': no amendment, correction or repeal."],
    },
    "documents": {
        "slug": "pravilnik-o-sadrzaju-javnih-isprava", "title": "Pravilnik o sadržaju javnih isprava",
        "issues": ["46/23", "3/24"], "date": "2023-11-02", "printed": "Četvrtak, 2. 11. 2023.", "articles": 20, "files": ["46-23-documents", "3-24-documents"],
        "last": "JAVNIH ISPRAVA", "number": "Broj 27/03-34-29987-5/23", "words": "pravilnik-o-sadrzaju-javnih-isprava-dopune",
        "joins": [],
        "notes": [
            MINISTER + " under čl. 76 st. (3) of the Zakon o visokom obrazovanju (36/22); Broj 27/03-34-29987-5/23 of 24. 10. 2023, in force from 3. 11. 2023 (čl. 20). "
            "It repealed the rulebook of 49/19 (čl. 19). The documents are those issued by institutions of higher education in the canton (čl. 1).",
            "Amendment applied: 3/24 (25. 1. 2024), which prints the same number, Broj 27/03-34-29987-5/23, with the date 15. 1. 2024: čl. 15 st. (5) and (6), in force the day after "
            "publication. Its text was transcribed from the Ministry's scan of a printout of the gazette's web page.",
            "The forms (Obrazac 1 to 15.1, 37 pages of images) are not entries here; the articles give the size of each document and the number of its form.",
            "Kept as printed: 'istaknutnog' (čl. 6), 'prizanavanja' (čl. 12), 'cerifikatu' (čl. 13), 'predbolonjskom', an unclosed bracket in čl. 18, 'a štampa Obrascu 7.2.' (čl. 4); "
            "čl. 3 st. (8) prints the diploma of the dual study at 21 cm x 29,7 cm on the form 'iz stava (3)', which is 25 cm x 35 cm; čl. 5 st. (5) to (7) "
            "give one size for the second, integrated and third cycle.",
            "Amendment check (2027-01-01, MH-3176): " + LISTS.format("46/23") + ", titles with 'JAVNIH ISPRAVA': 3/24 and no repeal."],
    },
    "students": {
        "slug": "pravilnik-o-registru-studentskih-organizacija-na-podrucju-kantona-sarajevo",
        "title": "Pravilnik o registru studentskih organizacija na području Kantona Sarajevo",
        "issues": ["47/14"], "date": "2014-11-27", "printed": "Četvrtak, 27. novembra 2014. godine", "articles": 12, "files": ["47-14"], "yu": True,
        "last": "PODRUČJU KANTONA SARAJEVO", "number": "Broj 11-05-38-28970-1/14",
        "joins": [(f"{a}-{b}", a + b) for a, b in (
            ("zadovolja", "vanju"), ("licenci", "ranim"), ("područ", "ju"), ("Sara", "jevo"), ("obav", "lja"), ("osno", "vano"), ("orga", "nizacione"),
            ("odnos", "no"), ("organi", "zacija"), ("nedo", "statke"), ("napome", "nama"), ("Hercego", "vina"))]
        + [("rada/ zabrani", "rada/zabrani"), ("Četvrtak, 27. novembra 2014. godine\nSARAJEVO ISSN 1512-7052\n", "")],
        "notes": [
            "Made by the Minister for Education, Science and Youth of Kanton Sarajevo under čl. 12 of the Zakon o studentskom organizovanju (11/10); Broj 11-05-38-28970-1/14 of "
            "18. 11. 2014, in force from the day it was made (čl. 12), nine days before publication on 27. 11. 2014 (pp. 1–5). The ministry's tasks are now those of the Ministry for Science, Higher "
            "Education and Youth, which publishes the rulebook in its list of regulations. čl. 179 of the Zakon o visokom obrazovanju (36/22) does not name it among the bylaws it repealed.",
            "The forms (Obrazac upisa, Obrazac promjene, Obrazac R-SO) are entries after the articles, transcribed from images the PDF stores upside down; letterhead and signature lines are left "
            "out. The instruction printed on the cover of the register repeats čl. 6 st. (5) to (8) and is left out.",
            "Kept as printed: 'ogranizacije' (title of čl. 3), 'Registra udruženja' in the form of entry; that form lists four annexes, čl. 4 st. (4) five (the aims of the organisation, c)).",
            "Text as extracted: the text layer uses the old Latin YU font (CC-TimesRoman; scripts/corpus/yu_fonts.py), decoded; word gaps from 0.08 em. Words divided at a line end are joined; "
            "the issue's masthead, printed between čl. 5 st. (1) and (2), is left out.",
            "Amendment check (2027-01-01, MH-3176): " + LISTS.format("47/14") + ", titles with 'STUDENTSK': no amendment, correction or repeal. The lists of the second half of 2014 and of "
            "several issues of 2015 are not conclusive."],
    },
    "procedures": {
        "slug": "pravilnik-o-internim-procedurama-sufinansiranja-institucija-iz-oblasti-kulture-i-obrazovanja-ciji-je-osnivac-bosna-i-hercegovina",
        "title": "Pravilnik o internim procedurama sufinansiranja institucija iz oblasti kulture i obrazovanja čiji je osnivač Bosna i Hercegovina",
        "gazette": "not in the gazette: website of the Ministry for Science, Higher Education and Youth of Kanton Sarajevo, broj 27-11-1010/26 of 12. 3. 2026",
        "articles": 10, "files": ["procedures"], "scan": "pravilnik-o-internim-procedurama-sufinansiranja-institucija-2026", "number": "Broj: 27-11-1010/26",
        "notes": [
            MINISTER + " under čl. 5 st. (2) of the Zakon o privremenom preuzimanju sufinansiranja institucija kulture i obrazovanja čiji je osnivač Bosna i Hercegovina (17/24); Broj "
            "27-11-1010/26 of 12. 3. 2026. By čl. 10 it is in force from the day after its publication on the Ministry's website; the day of posting is not known (the file is in the folder 2026-03).",
            "NOT A GAZETTE ACT: the act lists of Službene novine Kantona Sarajevo of 2026 name no such rulebook, and čl. 10 asks only for publication on the website.",
            "It covers one of the seven institutions of the law, the National and University Library (čl. 4).",
            "Kept as printed: 'nauku,visoko' (čl. 2), 'Korištenja' (title of čl. 8), 'izvještavanje ministarstva' (čl. 9), 'dodjeljenih' beside 'dodijeljena'; the enacting clause cites the FBiH law on "
            "the organisation of administration as '35/5'.",
            "Source: a scan of the signed and stamped copy, two pages, transcribed by hand from renderings (scripts/corpus/transcribed/)."],
    },
}


def read(name: str, folder: Path, offline: bool) -> bytes:
    url, sha = FILES[name]
    raw = usk.fetch(url, folder / "raw" / f"{name}.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{name}: the file is not the one read on {READ}")
    return raw


def transcription(name: str) -> list[str]:
    lines = (HERE / "transcribed" / f"{CANTON}-{name}.txt").read_text(encoding="utf8").splitlines()
    return [line for line in lines if line and not line.startswith(("#", "=== "))]


def put_right(text: str, joins: list) -> str:
    for before, after, *times in joins:
        if text.count(before) != (times or [1])[0]:
            raise SystemExit(f"{before!r} found {text.count(before)} times")
        text = text.replace(before, after)
    return text


def layer_lines(raw: bytes, act: dict) -> list[str]:
    """The act's lines between its title and its number, from a page with a text layer."""
    if act.get("yu"):
        pages = pdf_text.page_lines(raw, 0.08)
        for _, _, lines in pages:
            for line in lines:
                line.text = line.text.translate(YU)
    else:
        pages = usk.translated(pdf_text.page_lines(raw), LETTERS)
    pages = [(bottom, top, [line for line in lines if not RUNNING.search(line.text)]) for bottom, top, lines in pages]
    lines, hyphens = usk.joined_lines(pages)
    lines, _, _ = usk.rejoin(lines, hyphens)
    end = lines.index(act["number"])
    title = max(i for i, line in enumerate(lines[:end]) if line == "PRAVILNIK")
    first = lines.index("Član 1.", title)
    start = max(i for i, line in enumerate(lines[:first]) if line.endswith(act["last"])) + 1
    text = put_right("\n".join(lines[start:end]), act["joins"])
    if re.search("[ĉĈţŢĊĎż]|[a-zčćžšđ]- [a-zčćžšđ]", re.sub(r"[a-z]- i ", "", text)):
        raise SystemExit("a letter not put back or a hyphen at a line end undecided")
    return text.split("\n")


def outline_lines(raw: bytes) -> list[str]:
    """The Norms' lines, joined from the printed ones. A paragraph number starts a line only at the column's edge, a lettered
    item only at the indent of items: elsewhere '(8) ovog člana', '(SSS)' and '(virtual exchange)' continue the text."""
    zzh_reader.HEADER_Y = 699.0   # the gazette's running header is printed above it
    table = zzh_reader.load(HERE / "outline_glyphs" / "ks-sluzbene-novine-41-26.json", raw)
    out: list[str] = []
    heading = in_table = False
    printed = zzh_reader.printed_lines(raw, table)
    start = next(i for i, line in enumerate(printed) if line["text"].startswith("DIO PRVI"))
    for line in printed[start:]:
        text, indent = line["text"], line["x0"] - line["left"]
        if text.startswith("Broj 02-04-40828-5.1/26"):
            break
        numbered = re.match(r"\(\d+\) ", text) and indent < 10
        article = re.fullmatch(r"Član \d+\.", text)
        if in_table and not numbered and not article:
            continue
        in_table = False
        if article or numbered or re.match(r"(DIO|POGLAVLJE) ", text) or re.match(r"[a-zčćžšđ]\) ", text):
            out.append(text)
        elif text.startswith("(") and re.fullmatch(r"Član \d+\.", out[-1]):
            out.append(text)
            heading = True
        elif not heading and out[-1].startswith("(") and out[-1].endswith(")") and re.fullmatch(r"Član \d+\.", out[-2]):
            out.append(text)   # the text of an article without numbered paragraphs
        else:
            out[-1] += ("" if out[-1].endswith("-") else " ") + text
        if heading and text.endswith(")"):
            heading = False
        in_table = any(out[-1].endswith(end) for end in TABLE_AFTER)
    return put_right("\n".join(out), [(word, word.replace("-", "")) for word in DIVIDED]).split("\n")


def with_tables(articles: list[dict]) -> None:
    for (number, paragraph), rows in TABLES.items():
        article = next(a for a in articles if a["article"] == number)
        text = article["paragraphs"][paragraph - 1]
        if not text.startswith(f"({paragraph}) ") or not text.endswith(":"):
            raise SystemExit(f"{number} st. {paragraph}: no table announced: {text[-60:]!r}")
        article["paragraphs"][paragraph - 1] = "\n".join([text, *rows])


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    folder = ROOT / "corpus" / CANTON / act["slug"]
    raws = [read(name, folder, offline) for name in act["files"]]
    if key == "norms":
        lines = outline_lines(raws[0])
    elif "scan" in act:
        lines = transcription(act["scan"])
        first = next(i for i, line in enumerate(lines) if line.startswith(("DIO ", "Član ")))
        lines = lines[first:lines.index(act["number"])]
    else:
        lines = layer_lines(raws[0], act)
    articles = usk.unmask(split_articles(usk.mask(lines, numbered=True)))
    moved = zdk.split_headings(articles)
    for article in articles:   # 'I. UVODNI DIO' is a division of its own, not one that holds the divisions after it
        article.update({"part": article["part"].removeprefix("I. UVODNI DIO / ")} if "part" in article else {})
    if key == "registers":
        zdk.split_unnumbered([a for a in articles if a["article"] == "čl. 25"])   # its last sentence has no number
    if key == "records":   # the one title printed without brackets
        article = next(a for a in articles if a["article"] == "čl. 25")
        if "heading" not in article:
            article["heading"], article["paragraphs"] = article["paragraphs"][0], article["paragraphs"][1:]
    zdk.check_words(lines, articles, act)
    if check_sequence(articles) or count_articles(articles) != act["articles"]:
        raise SystemExit(f"{key}: {count_articles(articles)} articles, {check_sequence(articles)}")
    if any("heading" not in a for a in articles):
        raise SystemExit(f"{key}: no title: {[a['article'] for a in articles if 'heading' not in a]}")
    notes = list(act["notes"])
    if key == "norms":
        with_tables(articles)
    if key in ("titles", "documents"):
        edits = json.loads((HERE / "amendments" / f"{CANTON}-{act['slug']}.json").read_text(encoding="utf8"))
        words = transcription(act["words"])
        if [edit["text"] for edit in edits] != words:
            raise SystemExit("the edits are not the words of the amending rulebooks")
        notes.append("Edits applied: " + "; ".join(amend.apply(articles, edits)) + ".")
    if key == "registers":
        articles.append({"article": "Prilog 1", "heading": "Reg-VŠU", "paragraphs": REGISTER_FORM})
    if key == "students":
        articles += STUDENT_FORMS
    if key in ("titles", "registers", "accreditation", "records", "documents"):
        notes.append("Text as extracted (scripts/corpus/ks_higher_education.py): the fonts' ĉ, Ĉ, ţ, Ţ, Ċ and Ď read as č, Č, ž, Ž and đ; running headers, enacting "
                     f"clause, title and signature left out. Titles printed over two lines, moved to the heading: {', '.join(moved) or 'none'}.")
    meta = {
        "title": act["title"], "jurisdiction": CANTON, "rank": act.get("rank", "bylaw"), "gazette": act.get("gazette") or f"{NAME} {', '.join(act['issues'])}",
        **({"published": {"issue": act["issues"][0], "date": act["date"], "source": f"the gazette page itself ('{act['printed']}')"}} if "issues" in act else {}),
        "source_urls": [FILES[name][0] for name in act["files"]],
        "source_files": {f"{name}.pdf": FILES[name][1] for name in act["files"]},
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": notes,
    }
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{act['slug']}: {meta['articles']} articles, {len(articles)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS), help="build one act")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
