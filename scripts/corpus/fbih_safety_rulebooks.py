#!/usr/bin/env python3
"""Ingests the FBiH rulebooks made under the Zakon o zaštiti na radu (MH-1087), with the annexes of 42/25 and the exam programmes (MH-1093).

  python3 scripts/corpus/fbih_safety_rulebooks.py [risk|periodic|organisations|employer|exam|officer|ppe …] [--offline]

Sources: PDFs of the gazette pages with a text layer, kept by the Kanton Sarajevo ministry of the interior, the employers' association
(UPFBiH), the FBiH chamber of crafts and feb.ba; the Federal Ministry of Labour's site does not answer. The gazette prints each act in
three texts; the Bosnian one is taken. 78/23 is applied to the two rulebooks on examinations by amend.py from
scripts/corpus/amendments/fbih-<slug>.json, each text an edit puts in being looked up in the amending act. The annexes of 42/25
(Prilozi 1–3) and the exam programmes as 78/23 replaces them (entry "Program") come from transcriptions of the Federal Ministry of Labour's
scans (scripts/corpus/transcribed/); the forms are left out. --offline reads the files in raw/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
from fbih_register_bylaws import squeeze  # noqa: E402
from fbih_register_bylaws_2 import check_edits, folder, lines_of, raw_file  # noqa: E402
from fbih_register_bylaws_3 import fixed, marked  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

UP = "https://helpdesk.upfbih.ba/assets/zakonska_regulativa/"
UDOCS = "https://pravnapomoc.upfbih.ba/udocs/"
MUP = "https://mup.ks.gov.ba/sites/default/files/"
DATED = "the act list of Službene novine FBiH (sluzbenilist.ba)"
LAW = "Zakon o zaštiti na radu (79/20; corpus/fbih/zakon-o-zastiti-na-radu, MH-1078)"
LISTS = ("Later amendments: {} in the act lists of Službene novine FBiH 2020–2026 (gazette_toc.py --gazette fbih, 2026-12-23); issues 2022/004 "
         "and 005 list no act and are not covered.")
NEXT_DAY = "in force on the day after publication"
UPFBIH = "the gazette pages on the site of the employers' association UPFBiH (not an official site), Bosnian text (the gazette prints three)"
FMRSP = "https://api.fmrsp.gov.ba/files/"   # the Federal Ministry of Labour's files, linked from fmrsp.gov.ba/zakon-o-zastiti-na-radu
TRANSCRIBED = HERE / "transcribed"
FIRST = {"issue": "23/21", "date": "2021-03-24", "source": DATED}
EXAMS = {"issue": "83/21", "date": "2021-10-15", "source": DATED}
AMENDED = ("78/23 (11. 10. 2023) applied, from the gazette pages on the site of the Kanton Sarajevo ministry of the interior (mup.ks.gov.ba). Its own "
           "final article is not applied.")
PROGRAMME = ("The entry 'Program' is the examination programme, part of the act (čl. {}), as 78/23 replaces it: transcribed from the scan on the "
             "site of the Federal Ministry of Labour and Social Policy (78/23, {}, Bosnian text) and compared with an OCR reading of the scan and with "
             "the programme on the Ministry's website (MH-1093). The programme of 83/21 it replaced and the forms (Obrasci 1–3) are not ingested. "
             "The programme still lists the rulebook on protective equipment of Službeni list SFRJ 35/69 (item 39), which 42/25 čl. 15 repealed.")

# start: the opening words of the preamble; end: the first words after the text taken
ACTS = {
    "risk": {
        "slug": "pravila-o-procjeni-rizika", "name": "Pravila o procjeni rizika", "issues": "23/21", "published": FIRST, "articles": 21,
        "url": UP + "Pravila20o20procjeni20rizika20FBiH.pdf", "start": "Na osnovu člana 23. stav (4)", "end": "\nBroj 03-02/3-2895/20",
        "parts": ["DIO PRVI – OSNOVNE ODREDBE", "DIO DRUGI – AKT O PROCJENI RIZIKA", "DIO TREĆI – SADRŽAJ AKTA O PROCJENI RIZIKA",
                  "DIO ČETVRTI – PRIJELAZNE I ZAVRŠNE ODREDBE"],
        "fixes": [("tehničkotehnološkom", "tehničko-tehnološkom")],
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy with the Minister of Health under čl. 23 st. 4 of the {LAW}. (MH-1087)",
                  f"Source: {UPFBIH}. Published 23/21 (24. 3. 2021), {NEXT_DAY} (čl. 21). Compared word for word with the copy of "
                  "basic.com.ba: the same words.",
                  LISTS.format("none"),
                  "Obrazac 1 (the risk matrix, part of the act under čl. 15 st. 1) is an entry after the articles: its three printed tables, one "
                  "row per line, cells joined by ' | '."],
    },
    "periodic": {
        "slug": "pravilnik-o-periodicnim-pregledima-i-ispitivanjima-iz-oblasti-zastite-na-radu",
        "name": "Pravilnik o načinu, postupku i rokovima vršenja periodičnih pregleda i ispitivanja iz oblasti zaštite na radu",
        "issues": "23/21", "published": FIRST, "articles": 28,
        "url": UP + "Pravilnik20o20naC48Dinu2C20postupku20i20rokovima20vrC5A1enja20periodiC48Dnih20pregleda20i20ispitivanja20iz20oblasti20"
                    "zaC5A1tite20na20radu20FBiH.pdf",
        "start": "Na osnovu člana 67. stav (3)", "end": "\nBroj 03-02/3-2896/20",
        "parts": ["DIO PRVI - OSNOVNE ODREDBE",
                  "DIO DRUGI - PERIODIČNI PREGLEDI I ISPITIVANJA SREDSTAVA ZA RAD I SREDSTAVA I OPREME LIČNE ZAŠTITE",
                  "DIO TREĆI - PERIODIČNI PREGLEDI I ISPITIVANJA FIZIČKIH, HEMIJSKIH I BIOLOŠKIH ŠTETNOSTI I MIKROKLIME U RADNIM I POMOĆNIM "
                  "PROSTORIJAMA", "DIO ČETVRTI - PRIJELAZNE I ZAVRŠNE ODREDBE"],
        "fixes": [],
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy under čl. 67 st. 3 of the {LAW}. It replaces the rulebook of "
                  "Službeni list SRBiH 2/91 (čl. 27). (MH-1087)",
                  f"Source: {UPFBIH}. Published 23/21 (24. 3. 2021), {NEXT_DAY} (čl. 28). Compared word for word with the copy of "
                  "basic.com.ba: the same words.",
                  LISTS.format("none"),
                  "Printed as they are: 'od od stava (1)' (čl. 7 st. 3), 'krajnji rok trajanja lične zaštite opreme' (čl. 11), 'koncentarciji "
                  "štetenih plinova', 'pristutnost štetnih organizama' (čl. 23), 'uobičajna' (čl. 10)."],
    },
    "organisations": {
        "slug": "pravilnik-o-uvjetima-za-ovlastene-organizacije-iz-oblasti-zastite-na-radu",
        "name": "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
        "issues": "23/21", "published": FIRST, "articles": 26,
        "url": UP + "Pravilnik20o20uvjetima20koje20moraju20ispunjavati20ovlaC5A1tene20organizacije20za20obavljanje20struC48Dnih20poslova20iz20"
                    "oblasti20zaC5A1tite20na20radu.pdf",
        "start": "Na osnovu člana 65. stav (4)", "end": "\nBroj 03-02/3-2897/20",
        "parts": ["DIO PRVI - OSNOVNE ODREDBE", "DIO DRUGI - STRUČNI POSLOVI IZ OBLASTI ZAŠTITE NA RADU", "DIO TREĆI - ORGANIZACIJSKI UVJETI",
                  "DIO ČETVRTI - KADROVSKI UVJETI", "DIO PETI - TEHNIČKI UVJETI", "DIO ŠESTI - POSTUPAK IZDAVANJA I ODUZIMANJA DOZVOLE",
                  "DIO SEDMI - PRIJELAZNE I ZAVRŠNE ODREDBE"],
        "fixes": [],
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy under čl. 65 st. 4 and čl. 66 st. 3 of the {LAW}. It replaces the "
                  "rulebook of Službeni list SRBiH 2/91 on staff and equipment (čl. 25). (MH-1087)",
                  f"Source: {UPFBIH}. Published 23/21 (24. 3. 2021), {NEXT_DAY} (čl. 26). Compared word for word with the copy of "
                  "basic.com.ba, which cuts two article titles short: no other difference.",
                  LISTS.format("none"), "Not ingested: the forms of the register (Obrasci 1–3).",
                  "Printed as they are: 'osim ukoliko nije oslobođen' (čl. 12 st. 1), 'osiguravanju mogućnost' (čl. 13 st. 2), 'ispunjavaju' for "
                  "'ispunjavanju' (čl. 18 st. 2)."],
    },
    "employer": {
        "slug": "pravilnik-o-obavljanju-poslova-zastite-na-radu-kod-poslodavca",
        "name": "Pravilnik o načinu i uvjetima obavljanja poslova zaštite na radu kod poslodavca",
        "issues": "34/21", "published": {"issue": "34/21", "date": "2021-04-30", "source": DATED}, "articles": 10,
        "url": "https://feb.ba/wp-content/uploads/2022/06/Pravilnik-o-nacinu-i-uvjetima-obavljanja-poslova-zastite-na-radu-kod-poslodavca.pdf",
        "start": "Na osnovu člana 33. stav (5)", "end": "\nBroj 03-02/3-2900/20",
        "parts": ["POGLAVLJE I. OSNOVNE ODREDBE", "POGLAVLJE II. NAČIN I UVJETI OBAVLJANJA POSLOVA ZAŠTITE NA RADU KOD POSLODAVCA",
                  "POGLAVLJE III. ZAVRŠNE ODREDBE"],
        "fixes": [],
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy under čl. 33 st. 5 of the {LAW}. (MH-1087)",
                  "Source: gazette pages 11 and 12 of 34/21 on feb.ba (not an official site), Bosnian text (the gazette prints three). Published "
                  f"34/21 (30. 4. 2021), {NEXT_DAY} (čl. 10). Compared word for word with the gazette pages on fts.ba and the copy of "
                  "basic.com.ba: the same words.",
                  LISTS.format("none")],
    },
    "exam": {
        "slug": "pravilnik-o-strucnom-ispitu-za-strucne-poslove-iz-oblasti-zastite-na-radu",
        "name": "Pravilnik o sadržaju, programu, načinu i troškovima polaganja stručnog ispita radnika koji obavljaju stručne poslove iz oblasti "
                "zaštite na radu",
        "issues": "83/21, 78/23", "published": EXAMS, "articles": 17,
        "url": UDOCS + "Pravilnik20o20sadrC5BEaju2C20programu2C20naC48Dinu20i20troC5A1kovima20polaganja20struC48Dnog20ispita20radnika20koji20"
                       "obavljaju20struC48Dne20poslove20iz20oblasti20zaC5A1tite20na20radu.pdf",
        "start": "Na osnovu člana 66. stav (3)", "end": "\nBroj 03-02/3-2898/20",
        "parts": ["DIO PRVI – OSNOVNE ODREDBE", "DIO DRUGI – PRIJAVA ZA POLAGANJE STRUČNOG ISPITA",
                  "DIO TREĆI – SADRŽAJ, NAČIN I TROŠKOVI POLAGANJA STRUČNOG ISPITA", "DIO ČETVRTI – PRIJELAZNE I ZAVRŠNE ODREDBE"],
        "fixes": [],
        "amendment": {"issue": "78/23", "name": "78-23.pdf", "start": "Na osnovu člana 66. stav (3)", "end": "\nBroj 03-02/3-2898/20",
                      "url": MUP + "2023-11/Pravilnik%20o%20izmjenama%20i%20dopun%20Pravilnika%20o%20sadr%C5%BEaju%20%2C%20programu%20itd%2078-23.pdf"},
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy under čl. 66 st. 3 of the {LAW}. (MH-1087)",
                  f"Source: {UPFBIH}. Published 83/21 (15. 10. 2021), {NEXT_DAY} (čl. 17). {AMENDED}",
                  LISTS.format("only 78/23"), PROGRAMME.format(7, "pp. 26–28")],
        "scan": FMRSP + "5bf25349-3551-47e7-bfe5-68b7a9a9acd7",
        "programme": "fbih-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-strucnom-ispitu-za-strucne-poslove-78-23.txt",
    },
    "officer": {
        "slug": "pravilnik-o-uvjetima-i-strucnom-ispitu-za-radnike-za-zastitu-na-radu",
        "name": "Pravilnik o uvjetima koje moraju ispunjavati radnici za zaštitu na radu, programu, sadržaju, načinu i troškovima polaganja "
                "stručnog ispita",
        "issues": "83/21, 78/23", "published": EXAMS, "articles": 21,
        "url": "https://www.okfbih.com/images/preuzimanja/Pravilnik-o-uvjetima.pdf",
        "start": "Na osnovu člana 34. stav (6)", "end": "\nBroj 03-02/3-2899/20",
        "parts": ["DIO DRUGI – UVJETI KOJE MORAJU ISPUNJAVATI RADNICI ZA ZAŠTITU NA RADU",
                  "DIO TREĆI – STRUČNI ISPIT ZA OBAVLJANJE POSLOVA RADNIKA ZA ZAŠTITU", "DIO ČETVRTI – PRIJELAZNE I ZAVRŠNE ODREDBE"],
        "fixes": [],
        "amendment": {"issue": "78/23", "name": "78-23.pdf", "start": "Na temelju članka 34. stavak (6)", "end": "\nBroj 03-02/3-2899/20",
                      "url": MUP + "2023-11/Pravilnik%20o%20izmjeni%20id%20op%20pravilnika%20o%20uvjetima%20za%20za%C5%A1titu%20na%20radu%2C%20"
                                   "programu%20itd%2078-23.pdf"},
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy under čl. 34 st. 6 of the {LAW}. (MH-1087)",
                  "Source: the gazette pages on the site of the FBiH chamber of crafts (okfbih.com), Bosnian text (the gazette prints three); the "
                  f"copy of UPFBiH has the same words. Published 83/21 (15. 10. 2021), {NEXT_DAY} (čl. 21). {AMENDED} Those pages print the "
                  "Croatian and Serbian texts of the amendment; the Bosnian one (p. 31) was read in the Federal Ministry's scan (MH-1093).",
                  LISTS.format("only 78/23"), PROGRAMME.format(11, "pp. 31–32"),
                  "The gazette prints no title of part one ('DIO PRVI') before čl. 1."],
        "scan": FMRSP + "a8ff7330-34ba-40a9-94b3-002df4bcc662",
        "programme": "fbih-pravilnik-o-izmjeni-pravilnika-o-uvjetima-za-radnike-za-zastitu-na-radu-78-23.txt",
    },
    "ppe": {
        "slug": "pravilnik-o-upotrebi-sredstava-i-opreme-licne-zastite-na-radu",
        "name": "Pravilnik o upotrebi sredstava i opreme lične zaštite na radu",
        "issues": "42/25", "published": {"issue": "42/25", "date": "2025-06-09", "source": DATED}, "articles": 16,
        "url": MUP + "2025-06/Pravilnik%20o%20sredstvima%20za%C5%A1tite%20na%20radu.pdf",
        "start": "Na osnovu člana 91. stav (2)", "end": "\nBroj 03-02/3-379/25",
        "parts": ["DIO PRVI – OSNOVNE ODREDBE", "DIO DRUGI – OBAVEZE POSLODAVCA", "DIO TREĆI – SAVJETOVANJE I OBAVJEŠTAVANJE",
                  "DIO ČETVRTI – PRIJELAZNE I ZAVRŠNE ODREDBE"],
        "fixes": [("sigurnosnotehničkim", "sigurnosno-tehničkim")],
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy under čl. 91 st. 2 of the {LAW}. It replaces the rulebook of "
                  "Službeni list SFRJ 35/69 (čl. 15) and partly transposes Directive 89/656/EEC (čl. 2). (MH-1087)",
                  "Source: the gazette pages on the site of the Kanton Sarajevo ministry of the interior (mup.ks.gov.ba), Bosnian text (the gazette "
                  f"prints three). Published 42/25 (9. 6. 2025), {NEXT_DAY} (čl. 16).",
                  LISTS.format("none"),
                  "Prilozi 1–3 (čl. 9 st. 2), which the gazette prints as page images (pp. 88–112), were transcribed from the scan on the site of the "
                  "Federal Ministry of Labour and Social Policy and compared word by word with OCR readings of that scan and of the images in the "
                  "mup.ks.gov.ba copy (MH-1093). They are printed as unnumbered tables: one paragraph per table (Prilog 1), kind of protection (Prilog 2) "
                  "or risk (Prilog 3), one line per row, cells joined by ' | '; a line that opens with '| ' has no text of its own in the first "
                  "column. Prilog 1 is a form with empty cells. Misprints kept: the head of the transcription lists them.",
                  "Printed as they are: 'Sredstava i oprema' as a nominative (čl. 4 and others), 'u Bosni Hercegovini' (čl. 6 st. 1 b); čl. 8 st. 3 "
                  "cites 'stava (1) tačka a)', but the points are in st. 2."],
        "scan": FMRSP + "69f5eb84-6591-4a45-8346-c92628032750",
        "annexes": "fbih-pravilnik-o-upotrebi-sredstava-i-opreme-licne-zastite-na-radu-42-25-prilozi.txt",
    },
}
MATRIX = """1. Kategorije vjerovatnosti (povreda na radu, oštećenje zdravlja ili oboljenje radnika u vezi sa radom prouzrokovano štetnostima i opasnostima na radnom mjestu i mjestu rada u radnoj okolini)
1. | Beznačajna | Vrlo mala vjerovatnoća nastanka, samo u izuzetnim situacijama
2. | Mala vjerovatnoća | Mogućnost postoji, malo vjerovatno
3. | Srednja vjerovatnoća | Mogućnost postoji, pod određenim okolnostima, vjerovatno moguće
4. | Velika vjerovatnoća | Povećana mogućnost nastanka, vrlo vjerovatno očekivano
5. | Izuzetno velika vjerovatnoća | Gotovo sigurno, velika mogućnost nastanka
2. Kategorije težine posljedica (povreda na radu, oštećenje zdravlja ili oboljenje radnika)
1. | Vrlo laka | Zanemarljivo oštećenje zdravlja. Ne povlači bolovanje, odsustvo sa posla
2. | Laka | Lako i privremeno reverzibilno oštećenje zdravlja koje može zahtijevati ljekarsku pomoć i privremenu nesposobnost za rad
3. | Srednje teška | Značajno oštećenje zdravlja koje zahtjeva duže liječenje i koje može izazvati trajno smanjenje radne sposobnosti
4. | Teška | Trajno i/ili progresivno oštećenje zdravlja, izaziva trajnu nesposobnost za rad
5. | Vrlo teška (smrtno) | Jako oštećenje zdravlja sa hendikepom - smrt ili više povrijeđenih bez obzira na težinu povrede
3. Nivoi rizika
1. | Beznačajan | Rizik je zanemarljiv, mjere zaštite nisu potrebne
2. | Rizik je prihvatljiv | Zaštitu poboljšati ako je moguće
3. | Srednje veliki rizik | Potrebne mjere za poboljšanje zaštite, pratiti zdravstveno stanje
4. | Veliki rizik | Rizik je velik, odmah poduzeti mjere za poboljšanje zaštite, kontrola zdravstvenog stanja, upozoriti radnike na opasnost
5. | Vrlo veliki rizik | Rizik je vrlo velik (neprihvatljiv), odmah zaustaviti proces rada, hitno poduzeti mjere"""
MATRIX_TITLE = "Matrica procjene rizika prema općim kriterijima nivoa rizika (vjerovatnost, posljedica)"
HEADER = re.compile(r"\s*(?:Broj \d+ - Stranica \d+ SLUŽBENE NOVINE FEDERACIJE BiH \w+, \d+\. \d+\. \d{4}\.|"
                    r"\w+, \d+\. \d+\. \d{4}\. SLUŽBENE NOVINE FEDERACIJE BiH Broj \d+ - Stranica \d+)\s*")
ITEM = re.compile(r"(?:\d+\.|[a-z]\)|-) ")


def section(raw: bytes, start: str, end: str) -> str:
    """The act's text in one language, from the preamble to the number of the signature."""
    text = "\n".join(lines_of(raw, "act.pdf"))
    if text.count("\n" + start) + text.startswith(start) != 1:
        raise SystemExit(f"{start!r}: not once in the file")
    text = text[text.index(start):]
    return HEADER.sub(" ", text[:text.index(end)]).strip()


def titled(line: str) -> tuple[str, str]:
    """'(Title (with a note)) Text' as title and text; the pages draw both on one paragraph."""
    depth = 0
    for i, char in enumerate(line):
        depth += (char == "(") - (char == ")")
        if depth == 0:
            return line[:i + 1], line[i + 1:].strip()
    raise SystemExit(f"title not closed: {line[:80]}")


def split(text: str, act: dict) -> list[dict]:
    head, body = re.split(r"(?=\n@part |\nČlan 1\.\n)", text, maxsplit=1)
    preamble, title = re.split(r"\n(?=PRAVIL(?:NIK|A)\n)", head, maxsplit=1)
    if squeeze(title).lower() != squeeze(act["name"]).lower():
        raise SystemExit(f"title not as expected: {title}")
    articles = [{"article": "preambula", "paragraphs": [preamble]}]
    part, heading_next = "", False
    for line in filter(None, (part_line.strip() for part_line in body.split("\n"))):
        if line.startswith("@part "):
            part = line[6:]
        elif found := re.fullmatch(r"Član (\d+)\.", line):
            articles.append({"article": f"čl. {found[1]}"} | ({"part": part} if part else {}) | {"heading": "", "paragraphs": []})
            heading_next = True
        elif heading_next:
            articles[-1]["heading"], rest = titled(line)
            articles[-1]["paragraphs"] += [rest] if rest else []
            heading_next = False
        elif re.match(r"\(\d+\) ", line) or not articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"].append(line)
        else:
            articles[-1]["paragraphs"][-1] += ("\n" if ITEM.match(line) else " ") + line
    return articles


def transcription(name: str) -> list[str]:
    """The lines of a transcription, without its comments and page marks."""
    text = (TRANSCRIBED / name).read_text(encoding="utf8")
    return [line for line in text.splitlines() if line and not line.startswith(("#", "=== str. "))]


def annexes(name: str) -> list[dict]:
    """Prilozi 1–3 of 42/25: '@p' opens a paragraph, whose lines are the rows of its table."""
    entries = []
    for line in transcription(name):
        if found := re.fullmatch(r"Prilog broj (\d) – (.+)", line):
            entries.append({"article": f"Prilog {found[1]}", "heading": found[2], "paragraphs": []})
        elif line == "@p":
            entries[-1]["paragraphs"].append("")
        else:
            entries[-1]["paragraphs"][-1] += ("\n" if entries[-1]["paragraphs"][-1] else "") + line
    if [e["article"] for e in entries] != ["Prilog 1", "Prilog 2", "Prilog 3"]:
        raise SystemExit("the annexes are not Prilog 1–3")
    return entries


def programme(lines: list[str]) -> dict:
    """The exam programme printed after the amending act: its title, 49 numbered items and the recommended literature."""
    first, last = lines.index("OPĆI I POSEBNI DIO"), lines.index("PREPORUČENA LITERATURA:")
    items = lines[first + 1:last]
    if [item.split(" ", 1)[0] for item in items] != [f"{n}." for n in range(1, 50)]:
        raise SystemExit("the programme's items are not 1.–49.")
    return {"article": "Program", "heading": lines[first - 1], "paragraphs": ["\n".join(lines[first:last]), "\n".join(lines[last:])]}


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    slug, amendment = act["slug"], act.get("amendment")
    raw = raw_file(slug, act["issues"].split(",")[0].replace("/", "-") + ".pdf", act["url"], offline)
    text = fixed(section(raw, act["start"], act["end"]), act["fixes"])
    articles = split(marked(text, [("part", title) for title in act["parts"]]), act)
    if key == "risk":
        page = squeeze(" ".join(lines_of(raw, "act.pdf")))
        missing = [cell for row in MATRIX.split("\n") for cell in row.split(" | ") if squeeze(cell) not in page]
        if missing or squeeze(MATRIX_TITLE) not in page:
            raise SystemExit(f"Obrazac 1: not on the page: {missing}")
        articles.append({"article": "Obrazac 1", "heading": MATRIX_TITLE, "paragraphs": MATRIX.split("\n")})
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["articles"]:
        raise SystemExit(f"irregular sequence: {problems} ({count_articles(articles)})")
    log = []
    if amendment:
        edits = json.loads((HERE / "amendments" / f"fbih-{slug}.json").read_text(encoding="utf8"))
        amending = section(raw_file(slug, amendment["name"], amendment["url"], offline), amendment["start"], amendment["end"])
        check_edits(edits, {amendment["issue"]: squeeze(amending)})
        lines = transcription(act["programme"])   # the Bosnian text of the whole amending act
        check_edits(edits, {amendment["issue"]: squeeze(" ".join(lines))})
        log = amend.apply(articles, edits) + [f"{amendment['issue']}: replace Program"]
        articles.append(programme(lines))
    if "annexes" in act:
        articles += annexes(act["annexes"])
    meta = {
        "title": act["name"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": f"Službene novine Federacije BiH {act['issues']}",
        "published": act["published"],
        "source_urls": [urllib.parse.quote(u, safe=":/%") for u in [act["url"]] + ([amendment["url"]] if amendment else [])
                        + ([act["scan"]] if "scan" in act else [])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + ([f"Amendments applied (edits in scripts/corpus/amendments/fbih-{slug}.json): " + "; ".join(log) + "."]
                                 if log else []),
    }
    with (folder(slug) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder(slug) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{slug}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="ACT", choices=[*ACTS, []], help="risk, periodic, … (default: all)")
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
