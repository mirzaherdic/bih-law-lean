#!/usr/bin/env python3
"""Ingests the higher education and adult education bylaws of Srednjobosanski kanton (MH-3192).

  python3 scripts/corpus/sbk_higher_education.py [--offline] [--only SLUG]

Nine acts from Službene novine Srednjobosanskog kantona (the whole issues on the Government's site, the Bosnian edition
of each; `pages` are those of the Bosnian text, 0-based first and end): accreditation (5/25) and its authentic
interpretation (12/25), the cost of accreditation (8/25), the register (5/26), diplomas (5/25, with 6/26 applied by
amend.py), scientific fields (5/25, with its nomenclature as Prilog 1), academic titles (8/25), the adult education
standards (2/19) and the procedure for organisers (2/25). Two acts of 2013, 9/13 and 11/13, from the Ministry's copies
(Croatian), because the issues from 7/13 to the end of 2013 are not posted.

The reading is sbk_education_acts.py's: lines joined into paragraphs, the act cut from its title to the signature, lines
broken at a page end rejoined. `fixes` are (old, new) pairs replaced once each in the joined text: titles the page breaks
over two lines, list items and table rows the text layer runs together. `division`: the act divides words at line ends, so
every line-end hyphen is removed except those in `compounds`. What each act prints that was left out or kept is in
sbk_higher_education_notes.json.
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
import sbk_spatial as spatial  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

READ = "2027-01-01"
JURISDICTION = spatial.JURISDICTION
MINISTRY = "https://mozks-ksb.ba/wp-content/uploads/"
DOCUMENTS = spatial.SITE + "/media/documents/"

# Each source: URL, file in raw/, SHA-256 of the file read, date of the issue (masthead; None: not known).
SOURCES = {
    "5/25": (DOCUMENTS + "sluzbene%205-25.pdf", "sn-sbk-05-2025.pdf",
             "12484fdf23608b39a308598783e1ef0d2a2fb6ec8603b6d83484e4b795dfaa7c", "2025-04-22"),
    "8/25": (DOCUMENTS + "sluzbene%208-25.pdf", "sn-sbk-08-2025.pdf",
             "95daa7a7eab0274f1abaf9ee0451d6eb77c26bc0df3028e6f2eac8620e07dd3b", "2025-07-11"),
    "2/25": (DOCUMENTS + "novine%202-25.pdf", "sn-sbk-02-2025.pdf",
             "9d9ae02f00631561c3d8d6a78c44a4a751b80a11c49a101aaf661959b13baf12", "2025-01-31"),
    "12/25": (DOCUMENTS + "novine%2012%20slz.pdf", "sn-sbk-12-2025.pdf",
              "b2a1c5c925106008bd0670f3eca4e1bda79f2455b814ffa6c85e33a05ca499e4", "2025-11-26"),
    "5/26": (DOCUMENTS + "NOVINE%205-26.pdf", "sn-sbk-05-2026.pdf",
             "27b4eb235178b8910a756e01ed4828b3abd3e620f952e8ba01769ddf974313ee", "2026-04-10"),
    "6/26": (DOCUMENTS + "NOVINE%206-26.pdf", "sn-sbk-06-2026.pdf",
             "66ed7338e03cd4b15ade6ba615fa2167ade54e459579e42ae5b85ffb329921d1", "2026-05-05"),
    "2/19": (DOCUMENTS + "sluzbene/2019/Sluzbene%20novine%20SBK%20br.2_.pdf", "sn-sbk-02-2019.pdf",
             "f84085ba0e062989d0e198395580eddf15a0c5f0c8d0b08826b9dfa1ba1481ec", "2019-02-28"),
    "9/13": (MINISTRY + "2019/11/Pravilnik-o-sastavu-i-radu-povjerenstva-mati%C4%8Dara.pdf", "ministarstvo-09-2013.pdf",
             "7d00a18af65387bf378a8722873e4e406ee82ea437d2d96d73c351a57bb44529", None),
    "11/13": (MINISTRY + "2019/11/Standardi-i-normativi-za-obavljanje-djelatnosti-visokog-obrazovanja-na-podrucju-KSB"
              ".pdf", "ministarstvo-11-2013.pdf",
              "cdceea1b4de309e10272fd0012c1de3b37ec951d6637f909429e7f7138a8221d", None),
}

SPACED = "P R A V I L N I K"
KVAL = "KVALIFIKACIJE"

ACTS = {
    "pravilnik-o-postupku-akreditacije-visokoskolskih-ustanova-i-studijskih-programa-prvog-i-drugog-ciklusa-studija": {
        "title": "Pravilnik o postupku akreditacije visokoškolskih ustanova i studijskih programa prvog i drugog ciklusa "
                 "studija",
        "issue": "5/25", "pages": (328, 339), "after": None, "start": SPACED, "expected": 60,
        "compounds": ["naučno-istraživačkog"],
        "fixes": [
            ("stručnjaka. š) Rješenje", "stručnjaka.\nš) Rješenje"),
            ("IZVJEŠTAJ\nO SAMOEVALUACIJI\n", "IZVJEŠTAJ O SAMOEVALUACIJI\n"),
            ("STUDIJSKIH\nPROGRAMA\n", "STUDIJSKIH PROGRAMA\n"),
            ("IZDAVANJE\nRJEŠENJA O AKREDITACIJI\n", "IZDAVANJE RJEŠENJA O AKREDITACIJI\n"),
            ("1. Uvod 1.1. Historija organizacija visokoškolske ustanove 1.2. Opis provedenih aktivnosti na provođenju "
             "definisanih projekata unapređenja 1.3. ",
             "1. Uvod\n1.1. Historija organizacija visokoškolske ustanove\n1.2. Opis provedenih aktivnosti na provođenju "
             "definisanih projekata unapređenja\n1.3. "),
            ("samoevaluacije 2.1. Tim za samoevaluaciju 2.2. Postupak samoevaluacije 3.Stanje",
             "samoevaluacije\n2.1. Tim za samoevaluaciju\n2.2. Postupak samoevaluacije\n3.Stanje"),
            ("5. Prilozi B) –", "5. Prilozi\nB) –"),
            ("1. Uvod 1.1. Historija organizacija studijskog programa 1.2. Opis provedenih aktivnosti na provođenju "
             "definisanih projekata unapređenja 1.3. ",
             "1. Uvod\n1.1. Historija organizacija studijskog programa\n1.2. Opis provedenih aktivnosti na provođenju "
             "definisanih projekata unapređenja\n1.3. "),
            ("samoevaluacije 2.1. Tim za samoevaluaciju 2.2. Postupak", "samoevaluacije\n2.1. Tim za samoevaluaciju\n2.2. "
             "Postupak"),
            (" programe II. period", " programe\nII. period"), (" programa III. period", " programa\nIII. period"),
            (" ciklusa IV. period", " ciklusa\nIV. period"),
            ("\n(4 ) Ako", "\n(4) Ako"),
            ("Obrascu\n3. za", "Obrascu 3. za"), ("47/12) –\nFRASCATI", "47/12) – FRASCATI"),
            ("obrazovanja\n(ESG).", "obrazovanja (ESG)."),
        ],
    },
    "odluka-o-visini-troskova-akreditacije-visokoskolskih-ustanova-i-studijskih-programa": {
        "title": "Odluka o visini troškova akreditacije visokoškolskih ustanova i studijskih programa prvog i drugog "
                 "ciklusa i integrisanog studija",
        # another decision of the same day ends on the first page: start after its date
        "issue": "8/25", "pages": (281, 285), "after": "29. maj 2025.", "start": "O D L U K U", "expected": 12,
        "compounds": [], "latin": True,
        "fixes": [],
    },
    "pravilnik-o-registru-visokoskolskih-ustanova-i-studijskih-programa": {
        "title": "Pravilnik o registru visokoškolskih ustanova i studijskih programa",
        "issue": "5/26", "pages": (152, 158), "after": None, "start": "PRAVILNIK", "expected": 33, "compounds": [],
        "fixes": [
            ("oznake, (b) omog", "oznake,\n(b) omog"), ("uvjerenja, (c) Pristup", "uvjerenja,\n(c) Pristup"),
            ("operateri), (d) sig", "operateri),\n(d) sig"), ("formate\n(CSV/XLSX)", "formate (CSV/XLSX)"),
            ("LICENCE,\nAKREDITACIJA:", "LICENCE, AKREDITACIJA:"), ("počinje s:\n001, te", "počinje s: 001, te"),
            ("članu 13.\nPravilnika, i", "članu 13. Pravilnika, i"),
            ("BRISANJE IZ\nREGISTRA\n", "BRISANJE IZ REGISTRA\n"),
            ("ZAMJENA\nREGISTARSKOG BROJA\n", "ZAMJENA REGISTARSKOG BROJA\n"),
            ("kantona) Uvođenjem", "kantona)\nUvođenjem"),
        ],
        "rows": ("(1) Naziv,", "(2) Sjedište,"), "line_paragraphs": ("čl. 3",),
    },
    "pravilnik-o-sastavu-i-radu-povjerenstva-maticara": {
        "title": "Pravilnik o sastavu i radu povjerenstva matičara",
        "issue": "9/13", "pages": (0, 99), "after": None, "start": SPACED, "expected": 14, "compounds": [],
        "fixes": [("pravila studija) Nastavni", "pravila studija)\nNastavni")],
    },
    "pravilnik-o-sadrzaju-diplome-i-dodatka-diplomi-koje-izdaju-visokoskolske-ustanove": {
        "title": "Pravilnik o sadržaju diplome i dodatka diplomi koje izdaju visokoškolske ustanove na području "
                 "Srednjobosanskog kantona",
        "issue": "5/25", "pages": (316, 319), "after": None, "start": "PRAVILNIK", "expected": 25, "compounds": [],
        "fixes": [
            (f"VLASNIKA\n{KVAL}\n", f"VLASNIKA {KVAL}\n"), (f"TRAJANJU\n{KVAL}\n", f"TRAJANJU {KVAL}\n"),
            ("godinama i broj\nECTS:", "godinama i broj ECTS:"),
            ("PROGRAMU I\nPOSTIGNUTIM", "PROGRAMU I POSTIGNUTIM"), ("OBRAZOVANJU U\nBOSNI", "OBRAZOVANJU U BOSNI"),
            ("OBAVEZNOG\nSADRŽAJA\n", "OBAVEZNOG SADRŽAJA\n"),
        ],
        "line_paragraphs": ("čl. 2", "čl. 3"),
        "amendment": {"issue": "6/26", "pages": (55, 56), "after": "519", "start": SPACED},
    },
    "pravilnik-o-naucnim-podrucjima-poljima-i-granama": {
        "title": "Pravilnik o naučnim područjima, poljima i granama",
        "issue": "5/25", "pages": (368, 370), "after": None, "start": SPACED, "expected": 8, "compounds": [],
        "fixes": [("PODRUČJA,\nPOLJA I GRANA\n", "PODRUČJA, POLJA I GRANA\n")],
        "nomenclature": (370, 374),
    },
    "pravilnik-o-sticanju-i-koristenju-akademskih-titula-naucnih-i-strucnih-zvanja-na-visokoskolskim-ustanovama": {
        "title": "Pravilnik o sticanju i korištenju akademskih titula, naučnih i stručnih zvanja na visokoškolskim "
                 "ustanovama na području Srednjobosanskog kantona",
        "issue": "8/25", "pages": (339, 342), "after": None, "start": "PRAVILNIK", "expected": 15, "compounds": [],
        "division": True,
        "fixes": [("samo prvi ciklus. (3)\n", "samo prvi ciklus.\n"),   # an empty "(3)", see the notes
                  ("NAUČNA I\nSTRUČNA ZVANJA\n", "NAUČNA I STRUČNA ZVANJA\n"), ("TITULA I\nZVANJA\n", "TITULA I ZVANJA\n"),
                  ("TITULA,\nSTRUČNIH I NAUČNIH ZVANJA\n", "TITULA, STRUČNIH I NAUČNIH ZVANJA\n")],
    },
    "standardi-i-normativi-za-obrazovanje-odraslih-osoba": {
        "title": "Standardi i normativi za obrazovanje odraslih osoba",
        "issue": "2/19", "pages": (84, 88), "after": "198", "start": "S T A N D A R D E I N O R M A T I V E",
        "expected": 24, "compounds": ["materijalno-tehnički", "materijalno-tehničkim", "tehničko-higijenske"],
        "fixes": [
            ("MATERIJALNI\nSTANDARDI\n", "MATERIJALNI STANDARDI\n"),
            ("ANDRAGOŠKO\nVIJEĆE I ANDRAGOŠKI RADNICI\n", "ANDRAGOŠKO VIJEĆE I ANDRAGOŠKI RADNICI\n"),
            ("U PROGRAM\nOBRAZOVANJA ODRASLIH OSOBA I BROJ\nPOLAZNIKA U OBRAZOVNOJ GRUPI\n",
             "U PROGRAM OBRAZOVANJA ODRASLIH OSOBA I BROJ POLAZNIKA U OBRAZOVNOJ GRUPI\n"),
            ("članom 21.\nZakona, s", "članom 21. Zakona, s"),
            ("IZVOĐENJE\nPROGRAMA FORMALNOG OBRAZOVANJA\n", "IZVOĐENJE PROGRAMA FORMALNOG OBRAZOVANJA\n"),
            ("IZVOĐENJA\nFORMALNOG OBRAZOVANJA ODRASLIH OSOBA\n", "IZVOĐENJA FORMALNOG OBRAZOVANJA ODRASLIH OSOBA\n"),
            ("ZAVRŠAVANJA\nPROGRAMA OBRAZOVANJA ODRASLIH OSOBA\n", "ZAVRŠAVANJA PROGRAMA OBRAZOVANJA ODRASLIH OSOBA\n"),
            ("[Obrazovanje u dopisno-konsultativnoj nastavi (e-learning)]",
             "(Obrazovanje u dopisno-konsultativnoj nastavi (e-learning))"),
        ],
    },
    "pravilnik-o-postupku-utvrdjivanja-zadovoljenosti-uslova-za-rad-organizatora-obrazovanja-odraslih-osoba": {
        "title": "Pravilnik o postupku utvrđivanja zadovoljenosti uslova za rad organizatora obrazovanja odraslih osoba",
        "issue": "2/25", "pages": (401, 404), "after": "225", "start": SPACED, "expected": 11, "compounds": [],
        "fixes": [],
    },
    "standardi-i-normativi-za-obavljanje-djelatnosti-visokoga-obrazovanja-na-podrucju-kantona": {
        "title": "Standardi i normativi za obavljanje djelatnosti visokoga obrazovanja na području Kantona Središnja Bosna",
        "issue": "11/13", "pages": (0, 99), "after": None, "start": "S T A N D A R D E I N O R M A T I V E",
        "expected": 37, "compounds": ["administrativno-operativnim", "web-stranice", "zdravstveno-higijenskih"],
        "fixes": [
            ("ASISTENATA,\nASISTENATA, SURADNIKA", "ASISTENATA, ASISTENATA, SURADNIKA"),
            # čl. 13
            ("Redni broj Skupina Prva i druga godina studija Ostale godine studija\n1. Medicinski i tehnički studiji 90 60\n"
             "2. Prirodno-matematički i biotehnički studiji 75 50\n3. Društveni i humanistički studiji 120 90\n"
             "4. Studiji umjetnosti do 50 do 35",
             "Redni broj | Skupina | Prva i druga godina studija | Ostale godine studija\n"
             "1. | Medicinski i tehnički studiji | 90 | 60\n2. | Prirodno-matematički i biotehnički studiji | 75 | 50\n"
             "3. | Društveni i humanistički studiji | 120 | 90\n4. | Studiji umjetnosti | do 50 | do 35"),
            ("Redni broj Vrsta – struktura vježbi odnosno rada na seminaru Broj studenata\n1. Za nastavne",
             "Redni broj | Vrsta – struktura vježbi odnosno rada na seminaru | Broj studenata\n1. | Za nastavne"),
            ("akademijama 3 2.\nZa", "akademijama | 3\n2. | Za"), ("znanosti 7 3.\nZa", "znanosti | 7\n3. | Za"),
            ("predmeta 10 4.\nZa", "predmeta | 10\n4. | Za"), ("rada 15 5.\nZa", "rada | 15\n5. | Za"),
            ("rada 20\n6. Za auditorne, seminarske i terenske vježbe 25\n7. Za vježbe iz tjelesne kulture 30 Napomena:",
             "rada | 20\n6. | Za auditorne, seminarske i terenske vježbe | 25\n7. | Za vježbe iz tjelesne kulture | 30\n"
             "Napomena:"),
            # čl. 14
            ("Redni broj Oblast studija – znanosti Optimalna površina prostora, po jednom studentu\n"
             "1. Umjetničke znanosti 15 m2\n2. Medicinske znanosti 15 m2\n3. Tehničke znanosti 15 m2\n"
             "4. Prirodno-matematičke znanosti 10 m2\n5. Biotehničke znanosti 12 m2\n6. Humanističke znanosti 8 m2\n"
             "7. Društvene znanosti 6 m2",
             "Redni broj | Oblast studija – znanosti | Optimalna površina prostora, po jednom studentu\n"
             "1. | Umjetničke znanosti | 15 m2\n2. | Medicinske znanosti | 15 m2\n3. | Tehničke znanosti | 15 m2\n"
             "4. | Prirodno-matematičke znanosti | 10 m2\n5. | Biotehničke znanosti | 12 m2\n"
             "6. | Humanističke znanosti | 8 m2\n7. | Društvene znanosti | 6 m2"),
            # čl. 23, 24
            ("Redni broj Vrste poslova Broj sati\n1. Poslovi pripreme i izvođenja nastave 16 (40%)\n"
             "2. Znanstveno-istraživački odnosno umjetnički poslovi 16 (40%)\n3. Ostali poslovi 8 (20%) Ukupno 40 (100%)",
             "Redni broj | Vrste poslova | Broj sati\n1. | Poslovi pripreme i izvođenja nastave | 16 (40%)\n"
             "2. | Znanstveno-istraživački odnosno umjetnički poslovi | 16 (40%)\n3. | Ostali poslovi | 8 (20%)\n"
             "Ukupno | 40 (100%)"),
            ("Redni broj Opis poslova Broj sati Viši asistent, asistent i lektor Laborant\n1. Vježbe 10 20\n"
             "2. Pripreme 10 14\n3. Konzultacije 10 4 4.\nPovjerenstva, znanstveno-nastavno vijeće, radna tijela 2 2\n"
             "5. Znanstvenoistraživačka djelatnost 8 - Ukupno 40 40 Napomena:",
             "Redni broj | Opis poslova | Broj sati: Viši asistent, asistent i lektor | Broj sati: Laborant\n"
             "1. | Vježbe | 10 | 20\n2. | Pripreme | 10 | 14\n3. | Konzultacije | 10 | 4\n"
             "4. | Povjerenstva, znanstveno-nastavno vijeće, radna tijela | 2 | 2\n"
             "5. | Znanstvenoistraživačka djelatnost | 8 | -\nUkupno | 40 | 40\nNapomena:"),
            # čl. 25, 26
            ("Broj studenata Broj knjižničara (VSS) Broj knjižničara (SSS) Do 250 studenata 1 - Od 251 studenta do 500 "
             "studenata 1 1 Od 501 studenta do 1.000 studenata 2 1 Više od 1.000 studenata 2 2",
             "Broj studenata | Broj knjižničara (VSS) | Broj knjižničara (SSS)\nDo 250 studenata | 1 | -\n"
             "Od 251 studenta do 500 studenata | 1 | 1\nOd 501 studenta do 1.000 studenata | 2 | 1\n"
             "Više od 1.000 studenata | 2 | 2"),
            ("Broj studenata Šef studentske službe (VSS) Broj referenata (SSS) Do 350 studenata 1 - Od 351 studenta do 800 "
             "studenata 1 1 Od 801 studenta do 1.300 studenata 1 2 Više od 1.300 studenata 1 3",
             "Broj studenata | Šef studentske službe (VSS) | Broj referenata (SSS)\nDo 350 studenata | 1 | -\n"
             "Od 351 studenta do 800 studenata | 1 | 1\nOd 801 studenta do 1.300 studenata | 1 | 2\n"
             "Više od 1.300 studenata | 1 | 3"),
            # čl. 29
            ("Grupacija Norma, po jednom djelatniku Fakultet na kojem je više od 40% eksperimentalnih i laboratorijskih "
             "vježbi 700 m2 Ostali fakulteti i visoke škole 900 m2",
             "Grupacija | Norma, po jednom djelatniku\nFakultet na kojem je više od 40% eksperimentalnih i laboratorijskih "
             "vježbi | 700 m2\nOstali fakulteti i visoke škole | 900 m2"),
        ],
    },
    "autenticno-tumacenje-clana-29-stava-7-i-clana-31-stava-1-pravilnika-o-postupku-akreditacije": {
        "title": "Autentično tumačenje odredbi člana 29. stava (7) i člana 31. stava (1) Pravilnika o postupku akreditacije "
                 "visokoškolskih ustanova i studijskih programa prvog i drugog ciklusa",
        "issue": "12/25", "pages": (51, 52), "after": "1271", "start": "A U T E N T I Č N O T U M A Č E NJ E",
        "expected": 3, "compounds": [], "fixes": [], "points": True,
    },
}

NOTES = json.loads((HERE / "sbk_higher_education_notes.json").read_text(encoding="utf8"))
# The running header of the gazette, where the text layer leaves it inside an act.
HEADER = re.compile(r"^(SREDNJOBOSANSKOG KANTONA )?\d+\. \w+ \d{4}\. godine( Broj \d+ \S stranica \d+)?$|^SLUŽBENE NOVINE$"
                    r"|^Broj \d+ \S [Ss]tranica \d+$")
FIRST = re.compile(r"^(DIO |POGLAVLJE |I\. |I\.$|Član(ak)? 1\.$)")
CYRILLIC = str.maketrans("јЈ", "jJ")   # the decision 8/25 prints the Cyrillic letter in Latin words (čl. 3)


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    url, name, digest, _ = SOURCES[number]
    raw = usk.fetch(url, folder / "raw" / name, offline)
    if hashlib.sha256(raw).hexdigest() != digest:
        raise SystemExit(f"{number}: the file is not the one read ({digest})")
    return raw


def act_lines(raw: bytes, act: dict) -> tuple[list[str], list[tuple[str, str]]]:
    """The act's joined lines from its title to its signature, without the running headers."""
    lines, hyphens = usk.joined_lines(spatial.some_pages(raw, *act["pages"]), breaks=spatial.BREAKS)
    at = lines.index(act["after"]) if act["after"] else 0
    first = lines.index(act["start"], at)
    end = next((i for i in range(first, len(lines)) if usk.SIGNATURE.match(lines[i])), None)
    if end is None:
        raise SystemExit(f"{act['start']}: no signature")
    kept: list[str] = []
    for i, line in enumerate(lines[first:end], first):
        if HEADER.match(line) or line == "SREDNJOBOSANSKOG KANTONA" and HEADER.match(lines[i + 1]):
            continue
        kept.append(line)
    return kept, hyphens


def undivided(lines: list[str], hyphens: list[tuple[str, str]]) -> list[str]:
    for a, b in hyphens:
        lines = [line.replace(f"{a}-{b}", a + b) for line in lines]
    return lines


def points(lines: list[str]) -> list[dict]:
    """Parts numbered "I.", "II." on a line of their own, each an entry "čl. I"."""
    entries: list[dict] = []
    for line in lines:
        if re.match(r"^[IVX]+\.$", line):
            entries.append({"article": "čl. " + line[:-1], "paragraphs": []})
        else:
            entries[-1]["paragraphs"].append(line)
    return entries


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    lines, hyphens = act_lines(raw, act)
    lines = lines[next(i for i, line in enumerate(lines) if FIRST.match(line)):]
    if act.get("division"):
        lines, hyphens = undivided(lines, hyphens), []
    lines, _, joined = usk.rejoin(lines, hyphens, (), breaks=spatial.BREAKS)
    text = "\n".join(lines)
    if act.get("latin"):
        text = text.translate(CYRILLIC)
    for old, new in act["fixes"]:
        if old not in text:
            raise SystemExit(f"{act['title']}: {old!r} not found")
        text = text.replace(old, new, 1)
    kept = sorted({f"{a}-{b}" for a, b in hyphens if f"{a}-{b}" in text})
    if kept != sorted(act["compounds"]):
        raise SystemExit(f"{act['title']}: line-end hyphens {kept}, listed {sorted(act['compounds'])}")
    lines = text.split("\n")
    if act.get("points"):
        return points(lines), {"joined": joined, "kept": kept}
    articles = usk.unmask(split_articles(usk.mask(lines, True)))
    usk.table_rows(articles, act.get("rows", ()))
    for a in articles:
        if a["article"] in act.get("line_paragraphs", ()):
            a["paragraphs"] = [line for p in a["paragraphs"] for line in p.split("\n")]
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"joined": joined, "kept": kept}


def nomenclature(raw: bytes, pages: tuple[int, int]) -> dict:
    """Prilog broj 1 of the rulebook on scientific fields: a table "Polje | Grana" under each area, in two columns a page.
    The cells are read by their position: a field ('1.1. Matematika') stands left, its branches ('1.1.1. …') right, each
    with the lines that continue it below. A branch belongs to the field whose number it starts with."""
    areas: list[list[str]] = []       # the lines of each area's title
    current: list[str] | None = None  # the cell being read
    fields: dict[str, list] = {}      # field number: [its lines, [the lines of each branch]]
    notes: dict[str, list[str]] = {}  # field number: the lines of a note printed under it
    last = ""                         # the number of the field read last
    for page in spatial.some_pages(raw, *pages):
        for line in page[2]:
            text = line.text.strip()
            if line.y > 790 or text == "OBR":   # the running header and a stray text object
                continue
            if text.startswith("IIII"):
                return prilog(areas, fields, notes)
            if text in ("Polje Grana", "Prilog broj 1") or text.startswith("Nomenklatura naučnih") or text == "područja":
                continue
            if text.startswith("Naučno područje – "):
                current = [text]
                areas.append(current)
            elif text.startswith("*"):
                current = [text]
                notes[last] = current
            elif re.match(r"^\d+\.\d+\.\s?\d+", text):
                number = ".".join(re.findall(r"\d+", text)[:2])
                current = [text]
                fields[number][1].append(current)
            elif re.match(r"^\d+\.\d+\.", text):
                last = ".".join(re.findall(r"\d+", text)[:2])
                current = [text]
                fields[last] = [current, []]
            else:
                current.append(text)
    raise SystemExit("Prilog 1: the end of the table not found")


def prilog(areas: list, fields: dict[str, list], notes: dict[str, list]) -> dict:
    paragraphs = []
    for n, area in enumerate(areas, 1):
        rows = [" ".join(area), "Polje | Grana"]
        mine = [k for k in fields if k.split(".")[0] == str(n)]
        if [int(k.split(".")[1]) for k in mine] != list(range(1, len(mine) + 1)):
            raise SystemExit(f"Prilog 1: fields of area {n}: {mine}")
        for key in mine:
            field, branches = fields[key]
            cell = "; ".join(" ".join(b) for b in branches).replace("markera, 4.4.3.", "markera; 4.4.3.")
            found = [int(re.findall(r"\d+", m)[2]) for m in re.findall(r"(?:^|; )(\d+\.\d+\.\s?\d+)", cell)]
            if found != list(range(1, len(found) + 1)):
                raise SystemExit(f"Prilog 1: branches of {key}: {found}")
            rows.append(" ".join(field) + " | " + (cell or "-"))
            if key in notes:
                rows.append(" ".join(notes[key]))
        paragraphs.append("\n".join(rows))
    return {"article": "Prilog 1", "heading": "Nomenklatura naučnih polja i grana unutar naučnih područja",
            "paragraphs": paragraphs}


def build(slug: str, offline: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(raw, act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    if "nomenclature" in act:
        articles.append(nomenclature(raw, act["nomenclature"]))
    issues, log = [act["issue"]], []
    if "amendment" in act:
        amendment = act["amendment"]
        issues.append(amendment["issue"])
        lines, _ = act_lines(fetch(amendment["issue"], folder, offline), amendment)
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        usk.check_inserted(edits, {amendment["issue"]: " ".join(" ".join(lines).split())})
        log = amend.apply(articles, edits)
    url, _, _, date = SOURCES[act["issue"]]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": f"{spatial.GAZETTE_NAME} {', '.join(issues)}",
        **({"published": {"issue": act["issue"], "date": date, "source": f"the masthead of the issue, {url}"}} if date else {}),
        "source_urls": [SOURCES[n][0] for n in issues],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            ("Source: the whole issue" + ("s" if len(issues) > 1 else "") + " on the Government's site (sbk-ksb.gov.ba), the "
             "Bosnian edition: " if date else "Source: the Ministry's copy (mozks-ksb.ba): ")
            + "; ".join(f"{n}, SHA-256 {SOURCES[n][2]}" for n in issues) + f". Read {READ}.",
            "Text as extracted (scripts/corpus/sbk_higher_education.py): lines joined into paragraphs, the enacting clause "
            "above the title and the signature left out."
            + (" Lines rejoined where the layout step broke a paragraph: " + "; ".join(report["joined"]) + "."
               if report["joined"] else "")
            + (" Line-end hyphens, each a compound's, kept: " + ", ".join(report["kept"]) + "." if report["kept"] else "")
            + (" Words divided at line ends joined." if act.get("division") else ""),
            NOTES["amendment check"],
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("consolidation", "norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} entries, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    parser.add_argument("--only", choices=ACTS, help="build one act")
    args = parser.parse_args()
    for slug in [args.only] if args.only else ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
