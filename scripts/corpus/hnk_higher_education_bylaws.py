#!/usr/bin/env python3
"""Ingests Hercegovačko-neretvanski kanton's bylaws on higher education and the education inspectors' identity card (MH-3193).

  python3 scripts/corpus/hnk_higher_education_bylaws.py [--offline] [--compare] [--only WORD]

All are posted by the canton's Ministry of Education, Science, Culture and Sport in its register 'Propisi' (monkshnk.gov.ba;
corpus/sources/canton-hercegovacko-neretvanski--education.md, "HNK: higher education bylaws (MH-3193)") as gazette pages of both
editions. The Bosnian edition is the text here. Six acts have a text layer, read by usk_education.joined_lines; what it gives
differently from the page is put right by FIXES and by the tables and forms written out below, whose words are compared with it. The
rulebook on the inspectors' card (6/05) is a scan, transcribed by hand and compared with its OCR layer. The Pravilnik on accreditation (4/14)
carries its supplement 8/24, applied by amend.py. --compare lists the articles whose numbers differ from the Croatian edition's.
--offline uses the files in the acts' raw/ folders. Python 3 standard library.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-hercegovacko-neretvanski"
STORAGE = "https://www.monkshnk.gov.ba/storage/propisi/"
REGISTER = "https://www.monkshnk.gov.ba/hr/propisi"
GAZETTE = "Službene novine Hercegovačko-neretvanskog kantona"
ACCREDITATION = "pravilnik-o-akreditaciji-visokoskolskih-ustanova-i-studijskih-programa"
CARD = "pravilnik-o-obliku-i-sadrzaju-iskaznice-glavnog-prosvjetnog-inspektora-i-prosvjetnog-inspektora"
TRANSCRIPTION = HERE / "transcribed" / f"{JURISDICTION}-pravilnik-o-obliku-i-sadrzaju-iskaznice-prosvjetnog-inspektora-6-05.txt"
EDITS = HERE / "amendments" / f"{JURISDICTION}-{ACCREDITATION}.json"
LONGEST_SLIP = 4   # letters in a row that the OCR of 6/05 misreads

HEADING = re.compile(r"(?:Član|Članak) ?(\d+) ?\.?")
POINT = re.compile(r"(IV|I{1,3})(?: (.+))?")   # the decision's points: 'I Utvrđuju se …'
PART = re.compile(r"[IVX]+(?:\.| [-–])? [A-ZČĆĐŠŽ]{2}")
TITLE = re.compile(r"\( ?[^()]+\)")
GROUP = re.compile(r"• (Grupa [a-d]\) [^-].*)")
NUMBERED = re.compile(r"\(\d+\) ")
ITEM = re.compile(r"(-|•|[a-zčćđšž]\)|[A-D]\. |\d+\. |\d\.\d\. )")
CONTINUED = re.compile(r"[a-zčćđšž](?!\))|\(\d+\) (?:dan|i )")
SIGNATURE = ("Bosna i Hercegovina", "Broj:")


def table(*rows: str) -> list[str]:
    return list(rows)


SCHOOL = table("Prosjek ocjena | Bodovi", "4,8 | 30", "4,6 | 20")
STUDY = table("Prosjek ocjena | Bodovi", "9,25 – 9,99 ili 4,5 – 4,99 | 50", "8,6 – 9,24 ili 4,0 – 4,49 | 40",
              "7,95 - 8,59 ili 3,5 – 3,99 | 30", "7,3 – 7,94 ili 3,0 – 3,49 | 20")
DISABLED = "Uvjerenje općinske - gradske službe/ organa nadležnog za boračko-invalidsku zaštitu, koje ne može biti starije od šest (6) mjeseci"
RECORDS = "Uvjerenje općinske – gradske službe/ organa za pitanja vojne evidencije"
STATUS = table(
    "Kriterij | Bodovi | Dokaz",
    "-za studenta sa utvrđenim tjelesnim oštećenjem od 70% i više | 50 | Rješenje nadležnog tijela o utvrđenom stepenu tjelesnog oštećenja",
    "- za studenta sa utvrđenim tjelesnim oštećenjem od 30% do 70% | 40 | Rješenje nadležnog tijela o utvrđenom stepenu tjelesnog oštećenja",
    "-za studenta koji je roditelj | 30 | Rodni list djeteta",
    "-za studenta kojem su brat ili sestra predškolske dobi ili u sistemu redovnog osnovnoškolskog, srednjoškolskog i visokog obrazovanja (za "
    "svakog brata/sestru) | 5 | Rodni list i potvrda odgojno-obrazovne ustanove",
    "-za studenta kojem su oba roditelja nezaposlena | 30 | Potvrda Zavoda za zapošljavanje",
    "-za studenta čiji je jedan roditelj nezaposlen | 10 | Potvrda Zavoda za zapošljavanje",
    "-za studenta koji je korisnik socijalne pomoći ili korisnik narodne kuhinje | 30 | Potvrda nadležne ustanove",
    "-za studenta kojeg izdržava samohrani roditelj (jedan roditelj umro, nestao, nepoznat), a da taj roditelj nije iz kategorije, umrlog "
    "demobilisanog borca RVI | 15 | Izvod iz odgovarajućih matičnih knjiga",
    f"-student dijete dobitnika ratnog priznanja I, II, III grupe | 10 | {RECORDS}",
    f"-student dijete RVI I,II,III grupe | 15 | {DISABLED}",
    f"-student dijete RVI IV, V i VI grupe | 10 | {DISABLED}",
    f"-student dijete RVI VII, VIII, IX i X grupe | 5 | {DISABLED}",
    f"-student dijete demobilisanog borca | 5 | {RECORDS}",
    "- student studira na visokoškolskoj ustanovi čije je sjedište izvan grada/općine u kojoj ima prebivalište | 5 | Uvjerenje o prebivalištu "
    "Potvrda visokoškolske ustanove")
# (the table's first line, the line after it, rows, words the text layer leaves out)
TABLES = {"pravilnik-o-dodjeli-stipendija": [
    ("Prosjek ocjena Bodovi", "b) Uspjeh na studiju", SCHOOL, []),
    ("Prosjek ocjena Bodovi", "Član 17.", STUDY, []),
    ("Kriterij Bodovi Dokaz", "Član 18.", STATUS, ["10"]),   # the points at the foot of p. 113, taken for a page number
]}

LINE = "Naziv akta: ___ | Broj: ___ | datum: ___"
GENERAL = ["Naziv | ___", "Skraćeni naziv | ___", "Adresa sjedišta | ___", "Telefon | ___", "Telefaks | ___", "E-adresa | ___",
           "Web stranica | ___"]
HEAD = ["Ime i prezime | ___", "Funkcija | ___"]
REGISTRY = [
    {"article": "Obrazac", "heading": "REGISTAR VISOKOŠKOLSKIH USTANOVA", "paragraphs": [
        "REGISTAR VISOKOŠKOLSKIH USTANOVA | Broj-------- | Vođen od ___ do ___",
        "UPUTSTVO ZA POPUNJAVANJE REGISTRA",
        "1. Upis podataka u Registar obavlja ovlaštena osoba.",
        "2. Podaci se upisuju nebrisivom-documental tintom ili hemijskom olovkom.",
        "3. Ispravak upisa u Registru vrši se na taj način što se pogrešno upisani tekst precrta crvenom olovkom tako da ostane čitak, a u "
        "slobodnom prostoru iznad ili ispod precrtanog teksta upiše ispravan tekst. Ispravak teksta ovjerava potpisom ovlaštena službena osoba "
        "upisujući i datum izvršenog ispravka uz ispravljeni tekst, a u nedostatku prostora u rubrici „napomena“.",
        "4. Na prednjoj strani Registra (etiketi) upisuje se I, a po završetku vođenja knjige, upisuje se rimski broj II, III ….. i datum od "
        "kada se vodi Registar.",
        "5. U podatke o ovjeri Registra upisuje se djelovodni broj i datum iz djelovodnika Ministarstva.",
        "6. Na stranicama redni broj je različit i samo je jedan za visokoškolsku ustanovu.",
        "7. U rubriku naziv akta upisati naziv akta koji je dostavila visokoškolska ustanova ako taj akt odgovara po sadržaju (broj, datum i "
        "naziv ustanove koja je izdala akt).",
        "8. Podatke o akreditaciji upisati po redoslijedu njihovog nastanka.",
        "9. U rubrici „napomena „ upisati posebnosti i podatke koji ne mogu stati u ostale rubrike.",
        "10. U rubrici datum upisati datume upisa ustanove u Registar i datum promjena u Registru.",
        "11. Nije dozvoljeno kidanje-trganje stranica iz Registra.",
        "PODACI O OVJERI REGISTRA | Dj. Broj: ___ | Datum ___",
        "REGISTAR VISOKOŠKOLSKIH USTANOVA",
        "PODACI O ODGOVORNIM OSOBAMA I OSOBAMA KOJE VODE REGISTAR, VRIJEME VOĐENJA I POTPIS",
        "PODACI O ODGOVORNIM OSOBAMA",
        "Redni broj | Ministar (Ime i prezime) | Datum početka mandata | Datum prestanka mandata | Potpis",
        "PODACI O OSOBAMA KOJE VODE REGISTAR",
        "Redni broj | Osoba zadužena za vođenje Registra (ime i prezime) | Datum od kada je osoba počela voditi Registra | Datum kada je osoba "
        "prestala voditi Registar | Potpis",
        "Redni broj: ___ | Strana 1",
        "1. RJEŠENJE O UPISU U REGISTAR", LINE, "2. RJEŠENJE O UPISU U SUDSKI REGISTAR", LINE,
        "3. OPĆI PODACI O VISOKOŠKOLSKOJ USTANOVI:", *GENERAL, "Rješenje, broj i datum upisa u sudski registar | ___",
        "Visokoškolska ustanova je: | a) javna b) privatna c) privatna-javna (zaokružiti a, b ili c)",
        "PODACI O PROMJENAMA KOJE TREBA UPISATI U REGISTAR MINISTARSTVA ___",
        "Redni broj: ___ | Strana 2", "4. ORGANIZACIJSKE JEDINICE: ___",
        "5. NAZIV, BROJ I DATUM IZDAVANJA AKTA O OSNIVANJU VISOKOŠKOLSKE USTANOVE", LINE,
        "6. RJEŠENJE O ISPUNJENOSTI USLOVA ZA POČETAK RADA VISOKOŠKOLSKE USTANOVE", LINE,
        "Redni broj: ___ | Strana 3", "7. DOZVOLA ZA RAD – LICENCA", LINE,
        "8. SAGLASNOST O STUDIJU IZVAN SJEDIŠTA VISOKOŠKOLSKE USTANOVE", LINE,
        "9. SAGLASNOST ZA ORGANIZOVANJE STUDIJA NA PODRUČJU HERCEGOVAČKO-NERETVANSKOG KANTONA VISOKOŠKOLSKOJ USTANOVI SA SJEDIŠTEM IZVAN "
        "KANTONA", LINE,
        "10. ŠIFRA I NAZIV DJELATNOSTI:", "Šifra djelatnosti | Naziv djelatnosti", "11. NAUČNA PODRUČJA: ___",
        "Redni broj: ___ | Strana 4", "12. STUDIJSKI PROGRAMI ECTS ___", "Redni broj: ___ | Strana 5", "Redni broj: ___ | Strana 6",
        "13. RJEŠENJE-POTVRDA O AKREDITACIJI VISOKOŠKOLSKE USTANOVE, ODNOSNO STUDIJSKOG PROGRAMA", LINE,
        "Redni broj: ___ | Strana 7", "14. STATUSNE PROMJENE", LINE,
        "Redni broj: ___ | Strana 8", "15. RJEŠENJE O ODUZIMANJU LICENCE", LINE,
        "16. PRAVOMOĆNO RJEŠENJE O TRAJNOJ ZABRANI RADA VISOKOŠKOLSKE USTANOVE, ORGANIZACIONE JEDINICE ILI IZVOĐENJA STUDIJSKOG PROGRAMA",
        LINE, "17. BRISANJE VISOKOŠKOLSKE USTANOVE IZ REGISTRA", LINE, "18. NAPOMENE: ___",
        "Redni broj: ___ | Strana 9", "19. DATUM UPISA PODATAKA U REGISTAR: ___"]},
    {"article": "Obrazac UVUR-1", "heading": "OBRAZAC ZA UPIS VISOKOŠKOLSKE USTANOVE U REGISTAR", "paragraphs": [
        "OPĆI PODACI O VISOKOŠKOLSKOJ USTANOVI:", *GENERAL, "Rješenje, broj i datum upisa u sudski registar | ___",
        "Visokoškolska ustanova je | a) javna b) privatna c) privatna-javna (zaokružiti a, b ili c)",
        "PODACI O RUKOVODIOCU VISOKOŠKOLSKE USTANOVE:", *HEAD, "Naučno-nastavno zvanje | ___", "Trajanje mandata | ___",
        "PODACI O OSNIVANJU VISOKOŠKOLSKE USTANOVE - NAZIV I ADRESA OSNIVAČA:", "Naziv | Adresa",
        "ŠIFRA I NAZIV DJELATNOSTI:", "Šifra djelatnosti | Naziv djelatnosti", "ORGANIZACIJSKE JEDINICE: ___", "NAUČNA PODRUČJA: ___",
        "NAZIV, BROJ I DATUM IZDAVANJA AKTA O OSNIVANJU VISOKOŠKOLSKE USTANOVE", LINE,
        "RJEŠENJE O ISPUNJENOSTI USLOVA ZA POČETAK RADA VISOKOŠKOLSKE USTANOVE", LINE, "DOZVOLA ZA RAD – LICENCA", LINE,
        "SAGLASNOST O STUDIJU IZVAN SJEDIŠTA VISOKOŠKOLSKE USTANOVE", LINE,
        "SAGLASNOST ZA ORGANIZOVANJE STUDIJA NA PODRUČJU HERCEGOVAČKO-NERETVANSKOG KANTONA VISOKOŠKOLSKOJ USTANOVI SA SJEDIŠTEM IZVAN KANTONA",
        LINE, "RJEŠENJE-POTVRDA O AKREDITACIJI VISOKOŠKOLSKE USTANOVE, ODNOSNO STUDIJSKOG PROGRAMA", LINE,
        "ORGANIZACIJSKE JEDINICE : ___", "NAUČNA PODRUČJA : ___", "Osoba za kontakt: | MP | Potpis rukovodioca",
        "Ime i prezime: ___", "Telefon: ___", "Mjesto i datum: ___",
        "PRILOZI: 1. Rješenje o upisu u sudski registar\n2. Akt o osnivanju\n3. Statut\n4. Popis studijskih programa s ECTS bodovima", "Obrazac UVUR-1"]},
    {"article": "Obrazac UPPVUR-2", "heading": "OBRAZAC ZA UPIS PROMJENE PODATAKA VISOKOŠKOLSKE USTANOVE U REGISTRU", "paragraphs": [
        "OPĆI PODACI O VISOKOŠKOLSKOJ USTANOVI:", *GENERAL, "Rješenje, broj i datum upisa u Registar Ministarstva | ___",
        "PODACI O RUKOVODIOCU VISOKOŠKOLSKE USTANOVE:", *HEAD, "Znanstveno-nastavno zvanje | ___", "Trajanje mandata | ___",
        "PODACI O PROMJENAMA KOJE TREBA UPISATI U REGISTAR MINISTARSTVA ___", "Mjesto i datum: ___ | MP | Potpis rukovodioca", "PRILOZI:", "Obrazac UPPVUR-2"]},
]

BACK = ("Nositelj ove iskaznice ovlašten je temeljem Zakona o prosvjetnoj inspekciji (Sl. novine HNK br. 4/04) obavljati nadzor i poduzimati mjere u "
        "okviru svoje nadležnosti.Inspektor ima pravo pregledati poslovne prostorije, službene i druge akte, saslušati pojedine osobe, utvrditi "
        "identitet osobe, po potrebi kopirati, kao i obavljati radnje u skladu s Zakonom. Inspektori obavljaju nadzor uvidom u pojedinačne i opće "
        "akte, uslove načina rada u ustanovama na prostoru Kantona. Inspektori obavljaju inspekcijski nadzor u skladu sa Zakonom o prosvjetnoj "
        "inspekciji, zakona koji reguliše oblast odgoja i obrazovanja, i drugim propisima.")


def card(number: int, holder: str) -> dict:
    return {"article": f"Obrazac broj {number}", "heading": f"ISKAZNICA {holder}", "paragraphs": [
        "BOSNA I HERCEGOVINA | Federacija Bosne i Hercegovine | Hercegovačko-neretvanski kanton | Ministarstvo obrazovanja, nauke, kulture i "
        "sporta", "grb | 25x30", "___ Ime i prezime", "___ Serijski broj | ___ Potpis", "___ Ev. broj | M.P.",
        "___ Datum i mjesto izdavanja | ___ Potpis ovlaštene osobe", BACK]}


CARDS = [
    card(1, "Glavnog prosvjetnog inspektora"), card(2, "prosvjetnog inspektora"),
    {"article": "Obrazac broj 3", "heading": "KNJIGA EVIDENCIJE O IZDANIM I ZAMIJENJENIM ISKAZNICAMA PROSVJETNIH INSPEKTORA", "paragraphs": [
        "Format A-3", "Bosna i Hercegovina | Federacija Bosne i Hercegovine | HERCEGOVAČKO-NERETVANSKI KANTON | Ministarstvo obrazovanja, nauke, "
        "kulture i sporta"]},
    {"article": "Obrazac broj 4", "paragraphs": [
        "Format A-3", "Red. broj | Ime i prezime prosvjetnog inspektora | Broj i datum rješenja i postavljanju-imenovanju | Serijski broj "
        "iskaznice | Datum izdavanja iskaznice | Datum kada je izgubljena ili oštećena iskaznica | Datum izdavanja nove iskaznice i serijski broj "
        "| Datum vraćanja iskaznice | Napomena", "1. | 2. | 3. | 4. | 5. | 6. | 7. | 8. | 9."]},
]

CHECKED = (
    "Amendment check (2027-01-01, MH-3193): the Ministry's register 'Propisi' (43 entries, read whole) lists {found}; the Assembly's yearly lists of "
    "acts to 2024 (which since 2006 hold no ministerial rulebook) and web searches show none either. The gazette has no free archive, so its "
    "later issues could not be searched.")
SOURCE = "Source: the gazette pages posted in the register of the canton's Ministry of Education, Science, Culture and Sport ({register}): {files}. "
LAYER = ("Text layer, read by scripts/corpus/hnk_higher_education_bylaws.py and compared with renderings of every page; the numbers of every "
         "article were compared with those of the Croatian edition (Narodne novine HNŽ, {other}){differ}. ")
POSITION = "The act numbers no paragraph and cites them by position ('{cite}')."

ACTS = {
    "uredba-o-kriterijima-standardima-i-normativima-u-visokom-obrazovanju-u-hercegovacko-neretvanskom-kantonu": {
        "title": "Uredba o kriterijima, standardima i normativima u visokom obrazovanju u Hercegovačko-neretvanskom kantonu",
        "issue": "7/12", "date": "2012-07-17", "first": "I. OPĆE ODREDBE", "by_position": True,
        "file": ("01K8N04WGAX93Q49YRNEFK2VA9", "f1c8d3f4369c63cb1d841994f29c6b034d5735fb118921b1404cdc25e3d529c3"),
        "other": "01K8N06ESXD4DJ2T6Q07XAVM0Q",
        "fixes": [("koriste se uskladu", "koriste se u skladu"), ("7 m² B. Za", "7 m²\nB. Za"), ("7 m² C. ", "7 m²\nC. "), ("7 m² D. ", "7 m²\nD. "),
                  ("nedovoljan 1 Uspjeh", "nedovoljan 1\nUspjeh"), ("nedovoljan (5) Općim", "nedovoljan (5)\nOpćim"),
                  *((f"→ {a} {b}", f"→ {a} | {b}") for a, b in (   # the two columns of the grading tables of čl. 25
                      ("A", "A → izvrstan"), ("B", "B → vrlo dobar"), ("C", "C → dobar 3"), ("D", "D→ dovoljan"), ("F, FX", "FX,F → nedovoljan"),
                      ("A", "A → odličan"), ("B", "B → iznad"), ("C", "C → prosječan"), ("D", "D → općenito"), ("E", "E → zadovoljava"),
                      ("F, FX", "F, FX → nedovoljan")))],
        "notes": [
            "As published in 7/12 of 17. 7. 2012 (item 308, pp. 80–83; Government, 24th session, 5. 7. 2012, Broj: 01-1-02-1330/12), made under čl. 18 of "
            "the Zakon o visokom obrazovanju (4/12). In force on the day of publication (čl. 28). Čl. 27 ends all earlier rules on the subject "
            "without naming them.",
            POSITION.format(cite="iz stava 1. ovog člana") + " Čl. 16 prints '1.', '1.1.' …: its two numbered headings are its two entries.",
            "Kept as printed: 'normativima u visiom obrazovanju' (čl. 28), 'biblioteksrkih' (čl. 15), 'druge oblike ustanove izvode' (čl. 14), 'prostorije i "
            "opremu, biblioteke,' (čl. 11), 'prostori moraju … uslove higijensko-tehničke klimatizacije' (čl. 3), 'dovoljan (2) )' "
            "(čl. 25), 'Hercegovačko-neretvanske "
            "županije' (čl. 27, 28). Čl. 25 has no title; its two grading tables have two columns (local grades to ECTS and back), separated here by ' | '. In čl. 18 the page breaks the line before 'Pravilnikom-pravila studija.'; it is joined here.",
        ], "found": "no act amending or replacing it"},
    "pravilnik-o-radu-komisije-maticara": {
        "title": "Pravilnik o radu komisije matičara", "issue": "1/13", "date": "2013-02-22", "first": "Član 1.", "by_position": True,
        "file": ("01K94Q7GTHN1YVMVV5MZ6VE1PK", "36d227b9aeb95b186d4e8eaede6183a5096277960fec13f830fcd08600a66004"),
        "other": "01K94Q8HTWZAHSD34P43W6QNMM", "fixes": [],
        "drop": ["22. februar, 2013. Broj 1 - Strana 55", "SLUŽBENE NOVINE", "Hercegovačko-neretvanskog kantona"],
        "notes": [
            "As published in 1/13 of 22. 2. 2013 (item 61, pp. 54–56; the Ministry, 4. 12. 2012, Broj: 05-01-40-3249/12), made under čl. 15 and 129 of the "
            "Zakon o visokom obrazovanju (4/12). In force on the eighth day from publication (čl. 18): 2. 3. 2013.",
            "No paragraph is numbered; they are read by position.",
            "Kept as printed: 'izviještaja' (čl. 9), 'osnivač/i imenuje/u' (čl. 2), '( Dostava izvještaja' (title of čl. 15), 'člancima' (čl. 11).",
        ], "found": "no act amending or replacing it"},
    "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-visokoskolskih-ustanova-u-hercegovacko-neretvanskom-kantonu": {
        "title": "Pravilnik o sadržaju i načinu vođenja Registra visokoškolskih ustanova u Hercegovačko-neretvanskom kantonu",
        "issue": "1/13", "date": "2013-02-22", "first": "I OPŠTE ODREDBE", "by_position": True, "forms": REGISTRY,
        "file": ("01K94NF6SWTHK7YYK1G32J1JKE", "7892a9c7e049abb8665cdb87e362a9dd96c7027e81016d42df4ab6e4930af570"),
        "other": "01K94NGD2ZG995JEESF2J05BFB",
        "fixes": [("nebrisivom\n- documental tintom", "nebrisivom - documental tintom")],
        "notes": [
            "As published in 1/13 of 22. 2. 2013 (item 62, pp. 56–75; the Ministry, 11. 10. 2012, Broj: 05-03-02-2791/12), made under čl. 38 of the Zakon o "
            "visokom obrazovanju (4/12). In force on the day of publication (čl. 16).",
            POSITION.format(cite="navedena u stavu 1. ovog člana"),
            "The forms, pp. 59–75, are written out from the pages, one paragraph per printed line or table row, '___' for blanks, a block of blank "
            "lines once, and their words compared with the text layer: 'Obrazac' is the book of the Register (it has no number; label, "
            "instructions, pages 1 to 9), 'Obrazac UVUR-1' the application for entry and 'Obrazac UPPVUR-2' the one for a change. The Ministry's "
            "letterhead, an image, is left out. Where the book repeats the lines 'Naziv akta, Broj, datum' under one title, they are given once.",
            "Kept as printed: 'na prednjoj strani Registar', 'sudskog registara' (čl. 12), 'voditi Registra' and '„napomena „' in the forms, "
            "'Znanstveno-nastavno zvanje' in UPPVUR-2 where UVUR-1 has 'Naučno-nastavno'. The form's instructions allow 'hemijska olovka', čl. 10 "
            "'documental hemijska olovka'. Articles 5 to 16 are printed without a full stop.",
        ], "found": "no act amending or replacing it"},
    ACCREDITATION: {
        "title": "Pravilnik o akreditaciji visokoškolskih ustanova i studijskih programa", "issue": "4/14", "date": "2014-04-28",
        "gazette": "4/14, 8/24", "first": "I - OPĆE ODREDBE", "by_position": False,
        "file": ("01K94PAJE5584D3KXN2AQ9SR5Q", "783c57de27e6caf58465f5a5c6a10c73840baaaabd0efe39fe6c8db3d374f338"),
        "other": "01K94PBWF8SEGETSCBQWH0M16C",
        "supplement": ("01K94PV819A469MA6E3TV5SF9K", "496b47663564eba85e55c3450932bdc3ad783f64cc4657675939288c1c1a5a97"),
        "fixes": [("Ministarstvo); c)Agencija i", "Ministarstvo);\nc) Agencija i")],
        "notes": [
            "No consolidated text: the rulebook of 4/14 of 28. 4. 2014 (item 193, pp. 215–220; the minister, 28. 4. 2014, Broj: 05-01-40-799/14; made under "
            "čl. 27 and 129 of the Zakon o visokom obrazovanju, 4/12; in force on the day of publication, čl. 24) with the Pravilnik o dopunama 8/24 of "
            "15. 5. 2024 (p. 166, no item number on the page; the minister, 13. 5. 2024, Broj: 03-02-1139 /24; in force on the day of publication, "
            "its čl. 2) applied by scripts/corpus/amend.py: it only adds čl. 10 st. (3) to (5).",
            "Kept as printed: čl. 5 and 22 have one unnumbered paragraph; 'samostalno ili po službenoj dužnosti' (čl. 20 st. (3)), 'preuzimanja rješenja' "
            "(čl. 22), 'akcioni' beside 'akcijski plan' (čl. 20, 21), 'obrascu iz stava (2)' (čl. 12 st. (3)).",
        ], "found": "8/24 alone as its amendment"},
    "odluka-o-troskovima-provodjenja-postupka-institucionalne-akreditacije-i-akreditacije-studijskih-programa": {
        "title": "Odluka o troškovima provođenja postupka institucionalne akreditacije i akreditacije studijskih programa",
        "issue": "9/14", "date": "2014-11-26", "first": "I Utvrđuju", "by_position": True, "points": True,
        "file": ("01K8N116PTJH5THY3N65MR4GZS", "d4d36abea1f82bc02d4bf4a25f9fb4caa96321289998d8b7b6bc406397422268"),
        "other": "01K8N12NNWDT02E8B7NS0E95G2", "fixes": [],
        "notes": [
            "As published in 9/14 of 26. 11. 2014 (item 652, p. 50; Government, 71st session, 4. 11. 2014, Broj: 01-1-02-2025/14), made under čl. 11 st. (3) of "
            "the Pravilnik o akreditaciji (4/14). In force on the day it was adopted (point IV), before its publication.",
            "The decision has points I to IV, not articles ('Sredstva iz tačke I. ove Odluke'): the entries are 'čl. I' to 'čl. IV'.",
            "Kept as printed: 'kojime' (point II), '722 612- prihodi' (point III).",
        ], "found": "no act amending or replacing it"},
    "pravilnik-o-dodjeli-stipendija": {
        "title": "Pravilnik o dodjeli stipendija", "issue": "15/24", "date": "2024-09-30", "first": "I. OPĆE ODREDBE", "by_position": False,
        "file": ("01K8MZB3DTY84648WCBC95QT6R", "644a56182cb833a171e39d0e35ebbbdc7445953086989003a50b9b7d539b5c5e"),
        "other": "01K8MZ5BFXA4EB680BF3SRZZFT", "fixes": [("(studenti\n1. godine)", "(studenti 1. godine)")],
        "differ": "; the Croatian one prints no '(1)' in čl. 2 and is otherwise the same",
        "notes": [
            "As published in 15/24 of 30. 9. 2024 (item 660, pp. 111–115; the minister, 14. 8. 2024, Broj: 01-02-1844/24), made under the laws on the cantonal "
            "ministries and on the organisation of the administration. In force on the day after publication (čl. 25): 1. 10. 2024. Čl. 24 repealed "
            "the Pravilnik o dodjeljivanju stipendija i subvencioniranju smještaja u studentski dom (10/17).",
            "The tables of čl. 16 and 17 are written out from the pages, cells joined by ' | ', and their words compared with the text layer; the 10 "
            "points for the child of a holder of a war decoration stand at the foot of p. 113, where the reader takes them for a page number. "
            "The line '• Grupa a) …' to '• Grupa d) …' above čl. 16 to 19 is their heading.",
            "Kept as printed: one paragraph numbered (1) in čl. 2 and 3; 'umrlog demobilisanog borca RVI' (čl. 17), 'rodno značenje' (čl. 1), 'iz "
            "stava 3.' (čl. 14), 'od dana stupanja na snagu' (čl. 20), 'i sl..' (čl. 15). Čl. 17 st. (1) gives the supplement without points to a "
            "student without both parents.",
            "The Ministry's call for the academic year 2026/27 (monkshnk.gov.ba, 'Vijesti', read 2027-01-01) still cites the rulebook as 15/24 alone.",
        ], "found": "no act amending or replacing it"},
    CARD: {
        "title": "Pravilnik o obliku i sadržaju iskaznice glavnog prosvjetnog inspektora i prosvjetnog inspektora", "issue": "6/05",
        "date": "2005-12-22", "by_position": True, "forms": CARDS,
        "file": ("01K94S2N806N99JDKFHRZAKMKQ", "69575f43f92a838293c59f38bb6ed0794a268af5fe09b4e83fd282a56ddbf834"),
        "other": "01K94S0TM63KV3WB76EMZ92VAX",
        "notes": [
            "As published in 6/05 of 22. 12. 2005 (item 155, pp. 91–95; the minister, 11. 11. 2005, Broj: 05-01-40-1969/05), made under čl. 5 of the Zakon o "
            "prosvjetnoj inspekciji (4/04). In force on the day after publication (čl. 10): 23. 12. 2005.",
            "The pages are a scan with a poor OCR layer: transcribed by hand from renderings (scripts/corpus/transcribed/" + TRANSCRIPTION.name + "), "
            "compared with the OCR layer letter for letter, diacritics folded, and read beside the scan of the Croatian edition (the same "
            "articles, paragraphs and numbers). The forms are written out from the pages, '___' for blanks.",
            POSITION.format(cite="iz stava 1. ovog člana") + " Čl. 3 st. 3 says 'iz stava 1.' of the forms that st. 2 lists.",
            "Kept as printed: 'čine' (čl. 7 st. 2), 'nadležnosti.Inspektor' and 'zakona koji reguliše' on the card, 'rješenja i postavljanju' in form 4.",
        ], "found": "no act amending or replacing it, and 9/22 left čl. 5 of the law, its basis, as it was"},
}


def fetch(slug: str, stored: str, digest: str | None, offline: bool) -> bytes:
    data = usk.fetch(f"{STORAGE}{stored}.pdf", ROOT / "corpus" / JURISDICTION / slug / "raw" / f"{stored}.pdf", offline)
    if digest and hashlib.sha256(data).hexdigest() != digest:
        raise SystemExit(f"{slug}: {stored}.pdf is not the file read in MH-3193 (SHA-256)")
    return data


def words(lines: list[str]) -> list[str]:
    return sorted(re.findall(r"\w+", " ".join(lines).replace("_", " ")))


def act_lines(slug: str, act: dict, data: bytes) -> list[str]:
    """The act's lines from its first title or article to the signature, with the fixes made and the tables put in."""
    lines = usk.joined_lines(data)[0]
    start = next(i for i, ln in enumerate(lines) if ln.startswith(act["first"]))
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(SIGNATURE))
    if act.get("forms"):
        ours = words([a["heading"] for a in act["forms"]] + [p for a in act["forms"] for p in a["paragraphs"]])
        theirs = words(lines[next(i for i, ln in enumerate(lines) if ln.startswith("REGISTAR VISOKOŠKOLSKIH")):])
        if set(ours) != set(theirs):
            raise SystemExit(f"{slug}: words of the forms: {sorted(set(ours) ^ set(theirs))}")
    lines = [ln for ln in lines[start:end] if ln not in act.get("drop", ())]
    for first, after, rows, missing in TABLES.get(slug, ()):
        i = next(k for k, ln in enumerate(lines) if ln.startswith(first))
        j = next(k for k in range(i, len(lines)) if lines[k].startswith(after))
        if words(rows) != sorted(words(lines[i:j]) + missing):
            raise SystemExit(f"{slug}: the table before {after!r} differs from the text layer")
        lines[i:j] = ["| " + row for row in rows]
    text = "\n".join(lines)
    for old, new in act["fixes"]:
        if text.count(old) != 1:
            raise SystemExit(f"{slug}: {old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text.split("\n")


def split(lines: list[str], by_position: bool, points: bool = False) -> list[dict]:
    articles: list[dict] = []
    part = None
    fresh = False   # directly under an article's number
    for line in lines:
        point = POINT.fullmatch(line) if points else None
        heading = None if points else HEADING.fullmatch(line)
        if heading or point:
            articles.append({"article": f"čl. {(heading or point)[1]}", **({"part": part} if part else {}), "paragraphs": []})
            fresh = True
            if heading or not point[2]:
                continue
            line = point[2]
        elif not points and PART.match(line) and line == line.upper():
            part = line
            fresh = False
            continue
        elif not articles or (part and not fresh and articles[-1].get("part") != part):
            part += " " + line   # a title over two lines
            continue
        a = articles[-1]
        title = fresh and (TITLE.fullmatch(line) or GROUP.fullmatch(line))
        fresh = False
        if title:
            a.pop("paragraphs")
            a.update(heading=title[1] if title.re is GROUP else line, paragraphs=[])
            continue
        entries = a["paragraphs"]
        row = line.startswith("| ")
        if row and line[2:] == STATUS[0]:
            entries.append(line[2:])   # the table of čl. 17 stands after its numbered paragraphs
        elif row:
            entries[-1] += "\n" + line[2:]
        elif entries and CONTINUED.match(line):
            entries[-1] += " " + line
        elif entries and ITEM.match(line) and not re.match(r"2\. Nastavne grupe", line):
            entries[-1] += "\n" + line
        elif entries and not by_position and not NUMBERED.match(line):
            entries[-1] += " " + line
        else:
            entries.append(line)
    return articles


def fold(text: str) -> str:
    text = unicodedata.normalize("NFD", text.lower().replace("đ", "d"))
    return re.sub(r"[^a-z]", "", "".join(c for c in text if not unicodedata.combining(c)))


def transcribed(data: bytes) -> list[str]:
    lines = [ln for ln in TRANSCRIPTION.read_text(encoding="utf8").splitlines() if ln.strip() and not ln.startswith(("#", "=== str. "))]
    raw = "".join(pdf_text.pdf_lines(data))
    ocr = fold(raw[raw.index("Ovim Pravilnikom"):raw.index("Hercegovacko-neretvanskog kantona\"") if "Hercegovacko-neretvanskog kantona\"" in raw
                   else raw.index("Pravilnik stupa na snagu")])
    ours = fold("".join(lines)[len("Član 1."):])[:len(ocr) + 200]
    for op, a, b, c, d in difflib.SequenceMatcher(None, ours, ocr, autojunk=False).get_opcodes():
        if op != "equal" and max(b - a, d - c) > LONGEST_SLIP and b < len(ours):
            raise SystemExit(f"6/05: transcription and OCR layer differ: {ours[max(0, a - 20):b + 20]!r} / {ocr[max(0, c - 20):d + 20]!r}")
    return lines


def compare(slug: str, act: dict, articles: list[dict], offline: bool) -> None:
    lines = usk.joined_lines(fetch(slug, act["other"], None, offline))[0]
    heading = POINT if act.get("points") else HEADING
    other: dict[str, list[str]] = {}
    for line in lines:
        match = heading.fullmatch(line)
        if match and f"čl. {match[1]}" not in other:
            key = f"čl. {match[1]}"
            other[key] = [match[2] or ""] if act.get("points") else []
        elif other and line.startswith(SIGNATURE):
            break
        elif other:
            other[key].append(line)
    for a in articles:
        if a["article"].startswith("Obrazac"):
            continue
        ours, theirs = (sorted(re.findall(r"\d+", " ".join(x))) for x in (a["paragraphs"], other.get(a["article"], [])))
        if ours != theirs:
            print(f"{slug[:40]} {a['article']}: {ours} / {theirs}")


def build(slug: str, act: dict, offline: bool, show: bool) -> None:
    folder = ROOT / "corpus" / JURISDICTION / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    data = fetch(slug, *act["file"], offline)
    lines = transcribed(data) if slug == CARD else act_lines(slug, act, data)
    articles = split(lines, act["by_position"], act.get("points", False))
    if show and slug != CARD:
        compare(slug, act, articles, offline)
    files = [act["file"]]
    notes = list(act["notes"])
    if "supplement" in act:
        files.append(act["supplement"])
        supplement = " ".join(usk.joined_lines(fetch(slug, *act["supplement"], offline))[0])
        edits = json.loads(EDITS.read_text(encoding="utf8"))
        for e in edits:   # the inserted text is the supplement's, word for word
            if re.sub(r"\s", "", e["text"]) not in re.sub(r"\s", "", supplement):
                raise SystemExit(f"{slug}: {e['text'][:40]!r} is not in 8/24")
        notes.insert(1, "Edits applied: " + "; ".join(amend.apply(articles, edits)) + ".")
    articles += act.get("forms", [])
    problems = check_sequence([a for a in articles if not a["article"].startswith("Obrazac")])
    if problems:
        raise SystemExit(f"{slug}: {problems}")
    source = SOURCE.format(register=REGISTER, files="; ".join(f"{STORAGE}{n}.pdf (SHA-256 {d})" for n, d in files))
    if slug != CARD:
        source += LAYER.format(other=f"{STORAGE}{act['other']}.pdf", differ=act.get("differ", ": no difference"))
    notes[1:1] = [source.strip()]
    notes.append(CHECKED.format(found=act["found"]))
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw", "gazette": f"{GAZETTE} {act.get('gazette', act['issue'])}",
        "published": {"issue": act["issue"], "date": act["date"], "source": "the running header of the issue's pages"},
        "source_urls": [f"{STORAGE}{n}.pdf" for n, _ in files],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": notes,
        **({"paragraphs_by_position": True} if act["by_position"] else {}),
    }
    target = folder / "meta.json"
    if target.exists():
        previous = json.loads(target.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    target.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in the acts' raw/ folders")
    parser.add_argument("--compare", action="store_true", help="list the articles whose numbers differ from the Croatian edition's")
    parser.add_argument("--only", help="build only the acts whose folder name contains this")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        if args.only and args.only not in slug:
            continue
        build(slug, act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
