#!/usr/bin/env python3
"""Ingests the bylaws on state aid of the state and of the Federation of BiH (MH-2206).

  python3 scripts/corpus/state_aid_bylaws.py [--offline] [--only KEY] [--compare]

  state  64/13  decision of the Council of Ministers on notices of state aid: act page of sluzbenilist.ba; its two forms, images
                there, are the text of the State Aid Council's Word file (read against the images)
         4/17   rules of procedure of the State Aid Council: act page, every line looked for in the gazette page
  fbih   104/13, 41/15, 27/18 (purpose and criteria), 27/18 (services of general economic interest): gazette pages posted by the
         State Aid Council (szdp.gov.ba, read from the Wayback Machine)
         22/25  de minimis aid: gazette pages posted by the Federal Ministry of Finance

The Bosnian text is taken. --compare prints where the numbers and list labels of an article differ from the Croatian version of the
same decree. The build is procurement.py's (build_act). Python 3 standard library and the vendored pypdf. --offline: the originals in raw/.
"""
import argparse
import html
import io
import json
import re
import sys
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

AKT = "https://www.sluzbenilist.ba/page/akt/"
SZDP = "https://web.archive.org/web/{}id_/{}szdp.gov.ba/data/dokumenti/{}"
FMF = "https://fmf.gov.ba/Content/Open/"
LOOKALIKES = str.maketrans("аеорсхјіАЕОРСХЈІВМНКТ", "aeopcxjiAEOPCXJIBMHKT")   # Cyrillic letters typed inside Latin words
NUMBERED = re.compile(r"\((\d{1,2})\) ")


def raw(act: dict, name: str, url: str, offline: bool) -> bytes:
    path = procurement.folder(act) / "raw" / name
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(labour_bylaws.fetch(url))
    return path.read_bytes()


def squeeze(text: str) -> str:
    return re.sub(r'[\s"„“”\-–—]', "", text).casefold()


# --- state -----------------------------------------------------------------------------------------------------------

def forms(data: bytes) -> list[dict]:
    """The two forms of 64/13: one paragraph per table row, its lines on lines of their own."""
    xml = zipfile.ZipFile(io.BytesIO(data)).read("word/document.xml").decode("utf8")
    tables = re.findall(r"<w:tbl>.*?</w:tbl>", xml, re.S)
    if len(tables) != 2:
        raise SystemExit(f"the forms' file has {len(tables)} tables, not 2")
    out = []
    for number, (title, table) in enumerate(zip(("Obrazac za podnošenje obavijesti", "Obrazac za praćenje državne pomoći"), tables), 1):
        rows = []
        for row in re.findall(r"<w:tr[ >].*?</w:tr>", table, re.S):
            lines = []
            for p in re.findall(r"<w:p[ >].*?</w:p>", row, re.S):
                text = html.unescape(re.sub(r"<[^>]+>", "", re.sub(r"<w:(tab|br)/>", " ", p)))
                text = re.sub(r"\s+", " ", re.sub(r"[\uf000-\uf0ff]", "□", text)).strip()
                if text:
                    lines.append(text)
            rows.append("\n".join(lines))
        out.append({"article": f"Prilog {number}", "heading": title, "paragraphs": rows})
    if [len(a["paragraphs"]) for a in out] != [21, 18]:
        raise SystemExit(f"rows of the forms: {[len(a['paragraphs']) for a in out]}")
    return out


def last_line(act: dict, lines: list[str]) -> int:
    return next(i for i, line in enumerate(lines) if line.startswith(act["end"]))


def mixed_note(words: list[str]) -> list[str]:
    return ["Cyrillic letters typed inside Latin words of the text were read as Latin: " + ", ".join(w.translate(LOOKALIKES) for w in words) + "."] if words else []


def state_page(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    if act.get("gazette_page"):
        printed = squeeze("".join(labour_bylaws.text_lines(act, raw(act, "gazette.pdf", act["gazette_page"], offline))).translate(LOOKALIKES))
        first = next(i for i, line in enumerate(lines) if line.startswith(act["start"]))
        last = next(i for i, line in enumerate(lines) if line.startswith(act["end"]))
        missing = [line for line in lines[first:last] if squeeze(line.translate(LOOKALIKES)) not in printed]
        if missing != act.get("not_on_page", []):
            raise SystemExit(f"not in the gazette page: {missing}")
    mixed = sorted({w for line in lines[:last_line(act, lines)] for w in re.findall(r"\w+", line) if w != w.translate(LOOKALIKES)})
    return [line.translate(LOOKALIKES) for line in lines], mixed_note(mixed)


# --- Federation ------------------------------------------------------------------------------------------------------

def once(lines: list[str], start: str) -> int:
    at = [i for i, line in enumerate(lines) if line.startswith(start)]
    if len(at) != 1:
        raise SystemExit(f"{start!r} opens {len(at)} lines")
    return at[0]


def gazette_page(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = labour_bylaws.text_lines(act, labour_bylaws.source(act, offline))
    first = next(i for i, line in enumerate(lines) if line.startswith(act["start"]))
    last = next(i for i, line in enumerate(lines) if i > first and line.startswith(act["end"]))
    lines, tail = lines[first:last], lines[last:]
    mixed = sorted({w for line in lines for w in re.findall(r"\w+", line) if w != w.translate(LOOKALIKES)})
    lines = [line.translate(LOOKALIKES) for line in lines]
    left = sorted({w for line in lines for w in re.findall(r"\w*[\u0400-\u04ff]\w*", line)})
    if left:
        raise SystemExit(f"Cyrillic left in the Bosnian text: {left}")
    for start in act.get("joins", []):   # a line the page or column breaks; "…|" is a whole line, and may be found more than once
        found = [i for i, line in enumerate(lines) if line == start[:-1]] if start.endswith("|") else [once(lines, start)]
        if not found:
            raise SystemExit(f"no line {start!r}")
        for at in reversed(found):
            lines[at - 1:at + 1] = [lines[at - 1] + " " + lines[at]]
    for start, second in act.get("splits", []):   # a paragraph printed on the line of the one above it
        at = once(lines, start)
        head, found, rest = lines[at].partition(" " + second)
        if not found:
            raise SystemExit(f"{second!r} is not inside the line {start!r}")
        lines[at:at + 1] = [head, second + rest]
    for start, text in act.get("images", []):   # a formula printed as an image, below the line
        lines.insert(once(lines, start) + 1, text)
    for wrong, right in act.get("words", []):   # hyphens at the end of a printed line
        if sum(line.count(wrong) for line in lines) != 1:
            raise SystemExit(f"{wrong!r} is not found exactly once")
        lines = [line.replace(wrong, right) for line in lines]
    out: list[str] = []
    titles = list(act.get("titles", []))
    for i, line in enumerate(lines):
        if i and re.fullmatch(r"Član \d+\.", lines[i - 1]):   # the title, where the page's text runs on after it
            m = re.match(r"(\(\D(?:[^()]|\([^()]*\))*\)) (.+)", line)
            title = m[1] if m else next((t for t in titles if line.startswith(t + " ")), None)
            if title:
                if not m:
                    titles.remove(title)
                out += [title, line[len(title) + 1:]]
                continue
        out.append(line)
    if titles:
        raise SystemExit(f"titles not found: {titles}")
    return out + tail[:1], mixed_note(mixed)


def bracket_paragraphs(act: dict, articles: list[dict]) -> list[str]:
    """Paragraphs printed '3) …' after '(2) …' in an article: one entry each, the number as printed."""
    done = []
    for a in articles:
        out: list[str] = []
        for text in a["paragraphs"]:
            m = NUMBERED.match(text)
            number = int(m[1]) if m else None
            for i, line in enumerate(text.split("\n")):
                if i and number and a["article"] in act["bracket"] and line.startswith(f"{number + 1}) "):
                    out.append(line)
                    number += 1
                elif i:
                    out[-1] += "\n" + line
                else:
                    out.append(line)
        if len(out) != len(a["paragraphs"]):
            done.append(a["article"])
        a["paragraphs"] = out
    if done != act["bracket"]:
        raise SystemExit(f"paragraphs printed 'N)': {done}")
    return [f"Paragraphs printed '3)', '4)', … without the opening bracket, kept as printed, one entry each: {', '.join(done)}."] if done else []


def criteria(act: dict, articles: list[dict]) -> list[str]:
    """27/18: paragraphs printed 'N)', and the headings: the Roman part stays above its numbered chapters, and a section '4.2.' replaces '4.1.'."""
    roman = ""
    for a in articles:
        if m := re.match(r"([IVX]+\. .+?)(?: (?=\d+\. )|$)", a["part"]):
            roman = m[1]
        else:
            a["part"] = f"{roman} {a['part']}"
        if a.get("section"):
            a["section"] = a["section"].split(" / ")[-1]
    return bracket_paragraphs(act, articles)


def report_items(act: dict, articles: list[dict]) -> list[str]:
    """41/15 čl. 3 st. 3: its items '(1)', '(2)' are lines of st. 3, and st. 4 is an entry of its own."""
    a = next(a for a in articles if a["article"] == "čl. 3")
    whole = "\n".join(a["paragraphs"])
    parts = re.split(r"\n(?=\((?:2\) Organ|3\)|4\)|5\)))", whole)
    if len(parts) != 5 or "\n(1) program" not in parts[2] or "\n(2) pojedinačna" not in parts[2]:
        raise SystemExit(f"čl. 3: {len(parts)} paragraphs")
    a["paragraphs"] = parts
    return []


def fbih(slug: str, title: str, gazette: str, date: str, url: str, start: str, end: str, notes: list[str], **more) -> dict:
    checked = ("Amending acts looked for in the act lists of Službene novine FBiH 2012 to 2026 (gazette_toc.py --gazette fbih --match 'DRZAVN\\w* (POMO|POTPOR)' "
               "--match 'DE MINIMIS' --match 'MALE VRIJEDNOSTI' --match 'OPCEG EKONOMSKOG', 2026-12-26): none for this decree. Issues whose list was not conclusive: 2012: 72; "
               "2018: 90; 2019: 59, 61; 2022: 4, 5.")
    return {"jurisdiction": "fbih", "slug": slug, "title": title, "gazette": f"Službene novine Federacije BiH {gazette}", "rank": "bylaw", "url": url,
            "published": {"issue": gazette, "date": date, "source": f"act list of Službene novine FBiH {gazette} on sluzbenilist.ba (gazette_toc.py, MH-2206)"},
            "read": gazette_page, "start": start, "end": end, "amendments": [], "notes": notes + [checked],
            "layout": {"title_below": True}, **more}


CRITERIA_TITLES = [
    "Pojmovi", "Konverzija", "Prihvatljivi troškovi za otvaranje novih radnih mjesta", "Posebni uslovi za dodjelu regionalne državne pomoći za operativno poslovanje",
    "Intenzitet regionalne državne pomoći za operativno poslovanje", "Uslovi za dodjelu državne pomoći za urbani razvoj", "Povjeravanje ovlaštenja kod rizičnog finansiranja",
    "Opći uslov za dodjelu državne pomoći za istraživanje, razvoj i inovacije", "Inovativni klaster", "Odstupanje od pravila o kumulaciji državne pomoći",
    "Metodologija utvrđivanja veze ulaganja i zaštite okoliša", "Državna pomoć za restrukturiranje u sektoru proizvodnje čelika", "Privredni subjekti u sektoru proizvodnje čelika",
]
CRITERIA_TWICE = "Primjena pravila o državnoj pomoći za usluge od općeg ekonomskog interesa"   # čl. 122 and 128
CRITERIA_JOINS = [
    "REGIONALNOG RAZVOJA", "državne pomoći sve dok BDP", "premašivati amortizaciju", "PRIVREDNIM SUBJEKTIMA", "RESTRUKTURIRANJE PRIVREDNIH", "kako je prikazan u finansijskim",
    "KAPITALA", "EUR;|", "EUR.|", "INOVACIJE", "ili u simuliranim uslovima", "zajedničkog cilja na temelju", "d) ove uredbe može se dodijeliti", "ZAPOSLENIKA KOJI SE TEŽE", "ZAPOSLENIKA SA INVALIDITETOM",
    "pomoći na 25% osnovnog", "instalirani kapacitet iznosi manje", "2020. godine.", "PROUZROKOVANE PRIRODNIM", "INFRASTRUKTURU|", "POSEBNIM SEKTORIMA)", "ČELIKA", "SEKTORU VAĐENJA UGLJA",
    "odgovarajući dio fiksnih troškova", "USLUGA", "fizičko izdvajanje u slučaju pristupnih", "prijeloma i pripreme", "POMOĆI", "(4) i člana 80. ove uredbe.|",
]
FORMS_NOT_INGESTED = "Not ingested: "

ACTS = {
    "state-notices": {
        "jurisdiction": "state", "rank": "bylaw",
        "slug": "odluka-o-postupcima-i-obrascima-za-podnosenje-obavijesti-o-drzavnoj-pomoci-i-pracenje-drzavne-pomoci",
        "title": "Odluka o postupcima i obrascima za podnošenje obavijesti o državnoj pomoći i praćenje državne pomoći",
        "gazette": "Službeni glasnik BiH 64/13", "url": AKT + "R0DwXjmmVEE=",
        "published": {"issue": "64/13", "date": "2013-08-19", "source": "act list of Službeni glasnik BiH 64/13 on sluzbenilist.ba (gazette_toc.py, MH-2206)"},
        "read": state_page, "start": "Član 1.", "end": "VM broj 186/13", "amendments": [],
        "forms": SZDP.format("20220620105326", "http://", "doc/BOS_obrasci_za_podnosenje_obavje%C5%A1tenja_i_pracenje_drza%20vne_pomoci-2.docx"),
        "notes": [
            "Decision of the Council of Ministers of BiH (VM broj 186/13 of 5. 6. 2013) under čl. 24 st. 2 of the Zakon o sistemu državne pomoći u BiH (10/12), Službeni glasnik BiH 64/13 of "
            "19. 8. 2013; in force on the eighth day after publication in the four official gazettes (čl. 5).",
            "Text: act page of sluzbenilist.ba, which says 'Ovaj akt nije unešen na bosanskom jeziku' above a text in Bosnian that writes 'davatelj'; kept as it stands. The enacting clause and the signature are left out.",
            "'Prilog 1' and 'Prilog 2' (čl. 1: 'Prilog broj 1.', 'Prilog broj 2.') are printed as images on the act page, without a number. Their text is the State Aid Council's Word file of the same forms "
            "(szdp.gov.ba, Wayback Machine), read against the four images in MH-2206: the same words. One paragraph per row of the form, its lines on lines of their own; '□' is a box to tick; bullets and dashes are not in the text.",
            "Written before the amendment 39/20 of the law. čl. 4 st. 1 gives the grantor up to 90 days from the entry into force of the decision on recovery; čl. 18 st. 3 of the law in its present wording gives them "
            "before such a decision. čl. 4 st. 2 and 3 on the ten years are now in the law itself (čl. 18a).",
            "Amending acts looked for in the act lists of Službeni glasnik BiH 2013 to 2026 (gazette_toc.py --match 'DRZAVN\\w* (POMO|POTPOR)', 2026-12-26): none. The issues not conclusive are those listed in the meta.json of the law.",
        ],
    },
    "state-rules": {
        "jurisdiction": "state", "rank": "bylaw", "slug": "poslovnik-o-radu-vijeca-za-drzavnu-pomoc-bosne-i-hercegovine",
        "title": "Poslovnik o radu Vijeća za državnu pomoć Bosne i Hercegovine", "gazette": "Službeni glasnik BiH 4/17", "url": AKT + "7lvyL98PFNg=",
        "published": {"issue": "4/17", "date": "2017-01-20", "source": "running header of the gazette page ('Broj 4 - Strana 18 … Petak, 20. 1. 2017.'); the act list of sluzbenilist.ba gives 17. 1. 2017"},
        "read": state_page, "start": "DIO PRVI", "end": "Broj 01-02-3-235-2/16", "amendments": [], "gazette_page": SZDP.format("20220620105349", "http://", "pdf/Poslovnik%20o%20radu%20BOS%20-%20izmjene.pdf"),
        "notes": [
            "Rules of procedure of the State Aid Council (Broj 01-02-3-235-2/16 of 8. 11. 2016) under čl. 11 of the Zakon o sistemu državne pomoći u BiH (10/12), Službeni glasnik BiH 4/17; also in Službene novine FBiH 7/17. "
            "They replaced the rules 26/13, 19/14 (čl. 21).",
            "In force on the day of adoption, 8. 11. 2016 (čl. 22), more than two months before publication on 20. 1. 2017.",
            "Text: act page of sluzbenilist.ba; every line was found in the gazette page posted by the Council (szdp.gov.ba, Wayback Machine). The enacting clause and the signature are left out.",
            "čl. 18 prints st. 1 to 3 and then st. 6 to 8: there is no st. 4 or 5 in either source.",
            "Later acts looked for in the act lists of Službeni glasnik BiH 2017 to 2026 (gazette_toc.py --match 'DRZAVN\\w* (POMO|POTPOR)', 2026-12-26): none. The issues not conclusive are those listed in the meta.json of the law.",
        ],
    },
    "fbih-notification": fbih(
        "uredba-o-nacinu-i-procedurama-prijavljivanja-drzavne-pomoci-u-federaciji-bosne-i-hercegovine",
        "Uredba o načinu i procedurama prijavljivanja državne pomoći u Federaciji Bosne i Hercegovine", "104/13", "2013-12-30",
        SZDP.format("20220124111742", "http://www.", "pdf/Uredba%20o%20nacinu%20i%20procedurama%20prijavljivanja%20DP%20u%20FBiH%20-%20BOS.pdf"), "Član 1.", "V. broj 1561/2013", [
            "Decree of the Government of FBiH (V. broj 1561/2013 of 24. 12. 2013) under čl. 4, 13, 14 and 24 of the state Zakon o sistemu državne pomoći u BiH, Službene novine FBiH 104/13 of 30. 12. 2013; in force on "
            "the eighth day after publication, but applied from 1. 1. 2014 (čl. 11), so from a day before it was in force. It names no decree that it replaces.",
            "Text: gazette page (Bosnian version) posted by the State Aid Council (szdp.gov.ba, Wayback Machine), text layer. The Federal Ministry of Finance posts a scan of the same issue (fmf.gov.ba/Content/Open/100488); its "
            "Serbian version, čl. 1 to 11, was read against this text: the same articles, paragraphs and time limits (čl. 6: 20 days, čl. 7: 15 days, čl. 9: 30 days).",
            FORMS_NOT_INGESTED + "Prilog 1, the form for the application (čl. 4), six pages printed as images. The ministry's present form is an Excel file (fmf.gov.ba/Content/Open/101210).",
            "čl. 5 st. 1 refers to the decree on purpose and criteria 99/13, which the one in 27/18 (čl. 139) replaced.",
        ]),
    "fbih-report": fbih(
        "uredba-o-metodologiji-izrade-godisnjeg-izvjestaja-o-dodijeljenoj-drzavnoj-pomoci-u-federaciji-bosne-i-hercegovine",
        "Uredba o metodologiji izrade godišnjeg izvještaja o dodijeljenoj državnoj pomoći u Federaciji Bosne i Hercegovine", "41/15", "2015-05-29",
        SZDP.format("20220124110741", "http://www.", "pdf/Uredba%20o%20metodologiji%20izrade%20godisnjeg%20izvjestaja%20o%20dodijeljenoj%20drzavnoj%20pomoci%20u%20FBiH.pdf"), "Član 1.", "V. broj 554/2015", [
            "Decree of the Government of FBiH (V. broj 554/2015 of 22. 5. 2015) under čl. 4 and 13 of the state Zakon o sistemu državne pomoći u BiH, Službene novine FBiH 41/15 of 29. 5. 2015; in force on the day after "
            "publication (čl. 13). It repealed the decree on the list of state aid programmes, 48/12 and 24/14 (čl. 12).",
            "Text: gazette pages (Bosnian version) posted by the State Aid Council (szdp.gov.ba, Wayback Machine) and, the same file, by the Federal Ministry of Finance (fmf.gov.ba/Content/Open/100501), text layer.",
            FORMS_NOT_INGESTED + "Prilog 1, the form for monitoring and ex post control, printed as an image: a table of twenty columns, those listed in čl. 4.",
            "Kept as printed: čl. 3 st. 3 numbers its two items '(1)' and '(2)' like paragraphs (the Croatian and Serbian versions '1)' and '2)'), here they are lines of st. 3.",
        ], fix=report_items),
    "fbih-criteria": fbih(
        "uredba-o-namjeni-kriterijima-i-uslovima-za-dodjelu-drzavne-pomoci-u-federaciji-bosne-i-hercegovine",
        "Uredba o namjeni, kriterijima i uslovima za dodjelu državne pomoći u Federaciji Bosne i Hercegovine", "27/18", "2018-04-11",
        SZDP.format("20220120102906", "http://www.", "pdf/Uredba%20o%20namjeni%20i%20kriterijima%20-%20bos.pdf"), "I. OSNOVNE ODREDBE", "V. broj 366/2018", [
            "Decree of the Government of FBiH (V. broj 366/2018 of 29. 3. 2018) under čl. 24 of the state Zakon o sistemu državne pomoći u BiH, Službene novine FBiH 27/18 of 11. 4. 2018; in force on the eighth day after "
            "publication (čl. 140). It repealed the decree of the same title, 99/13 (čl. 139).",
            "Text: gazette pages (Bosnian version) posted by the State Aid Council (szdp.gov.ba, Wayback Machine), text layer. The numbers and list labels of every article were compared with the Croatian version (--compare; "
            "the same but for čl. 26 to 30 and 49, where its text layer is out of order; čl. 26 to 28 and 49 agree with the Serbian version, čl. 29 and 30 were read on their own). A hyphen lost or left where a printed line breaks is set right in five words.",
            "The formula of čl. 30 st. 1 is an image on the page, a fraction over 2; it was read from the image and is written on one line. It is the only image inside the text of the decree.",
            "Kept as printed: 'ove odluke' in čl. 5 st. 2 and čl. 101 st. 2 for this decree, 'Glavu 1' in čl. 101 st. 2 for its chapter II.1, 'SA SANACIJU' in the title of chapter II.4.",
        ], titles=CRITERIA_TITLES + [CRITERIA_TWICE, CRITERIA_TWICE], joins=CRITERIA_JOINS, croatian=SZDP.format("20220630172532", "http://", "pdf/Uredba%20o%20namjeni%20i%20kriterijima%20-%20hrv%20.pdf"),
        layout={"title_below": True, "numbered_subtitles": True}, bracket=["čl. 10"], fix=criteria,
        images=[("(1) S ciljem procijene negativnih", "DP = (EBIT + Amortizacija - (Tekuća imovina - Tekuće obaveze)) / 2")],
        words=[("pilotlinije", "pilot-linije"), ("uzletnosletne", "uzletno-sletne"), ("radiotelevizijskog", "radio-televizijskog"), ("naučnoistraživačke", "naučno-istraživačke"), ("vremen-ski", "vremenski")]),
    "fbih-services": fbih(
        "uredba-o-uslovima-za-dodjelu-drzavne-pomoci-u-obliku-naknade-za-usluge-od-opceg-ekonomskog-interesa",
        "Uredba o uslovima za dodjelu državne pomoći u obliku naknade za obavljanje i izvršenje javnih usluga privrednim subjektima kojima je povjereno obavljanje usluga od općeg ekonomskog interesa",
        "27/18", "2018-04-11", SZDP.format("20220124104010", "http://www.", "pdf/Uredba%20o%20uslugama%20od%20opceg%20ekonomskog%20interesa%20-%20bos%20.pdf"), "I. Opće odredbe", "V. broj 361/2018", [
            "Decree of the Government of FBiH (V. broj 361/2018 of 29. 3. 2018) under čl. 24 of the state Zakon o sistemu državne pomoći u BiH, Službene novine FBiH 27/18 of 11. 4. 2018; in force on the eighth day after "
            "publication (čl. 18). It names no decree that it replaces.",
            "Text: gazette pages (Bosnian version) posted by the State Aid Council (szdp.gov.ba, Wayback Machine), text layer. The numbers and list labels of every article were compared with the Croatian version (--compare).",
            "References to the state law that do not fit it, kept as printed: 'člana 1. stava (1) tačka g)' for the undertakings (čl. 1 st. 2; the law defines them in čl. 2 tač. d) and 'člana 6. stava (1) tačke c)' for "
            "services of general economic interest (čl. 8 st. 2; the law has them in čl. 6 st. 3 since 39/20).",
        ], titles=["Dvojno knjigovodstvo", "Transparentnost", "Stupanje na snagu"],
        joins=["ekonomskog interesa u sektorima", "(ISR) u cjelokupnom", "Vijeće) u roku od 30 dana", "Zakona.", "10 godina nakon završetka"],
        croatian=SZDP.format("20220630172530", "http://", "pdf/Uredba%20o%20uslugama%20od%20opceg%20ekonomskog%20interesa%20-%20hrv%20.pdf")),
    "fbih-de-minimis": fbih(
        "uredba-o-uslovima-i-postupku-dodjele-pomoci-male-vrijednosti-de-minimis-pomoci",
        "Uredba o uslovima i postupku dodjele pomoći male vrijednosti - de minimis pomoći", "22/25", "2025-03-26", FMF + "102515", "I. OPĆE ODREDBE", "V. broj 369/2025", [
            "Decree of the Government of FBiH (V. broj 369/2025 of 13. 3. 2025) under čl. 6a st. 2 of the state Zakon o sistemu državne pomoći u BiH (10/12, 39/20), Službene novine FBiH 22/25 of 26. 3. 2025 (act 495); in "
            "force on the eighth day after publication (čl. 22). It repealed the de minimis decree 27/18 (čl. 21) and takes over in part Regulation (EU) 2023/2831 (čl. 2).",
            "Text: gazette pages (Bosnian version) posted by the Federal Ministry of Finance (fmf.gov.ba/Content/Read/drzavna-pomoc), text layer. The numbers and list labels of every article were compared with the Croatian "
            "version in the same file (--compare).",
            "The law asks for the Council's approval of these decrees (čl. 6a st. 2); the enacting clause names none.",
            FORMS_NOT_INGESTED + "Prilog I (declaration, čl. 18), Prilog II (notice, čl. 17) and Prilog III (register, čl. 19), forms printed as images; the ministry posts them as Word files (fmf.gov.ba/Content/Open/102519, 102520, 102521).",
        ], joins=["107. i 108. Ugovora", "Vijeće).", "BiH) ne smije premašiti", "d) ovog člana definiraju", "MINIMIS POMOĆIMA", "subjekta koji je korisnik pomoći, o iznosu", "- de minimis pomoći (\"Službene", "27/18)."],
        splits=[("f) pomoći koje se uslovljavaju", "(2) Ako određeni")], croatian="same file"),
}


def add_forms(act: dict, offline: bool) -> None:
    path = procurement.folder(act) / "articles.jsonl"
    entries = forms(raw(act, "forms.docx", act["forms"], offline))
    with path.open("a", encoding="utf8") as f:
        for entry in entries:
            f.write(json.dumps(entry, ensure_ascii=False) + "\n")


def signature(lines: list[str], word: str) -> dict[str, list[str]]:
    """Per article, the numbers and list labels in their order."""
    out: dict[str, list[str]] = {}
    key = ""
    for line in lines:
        if m := re.fullmatch(rf"{word} (\d+)\.", line):
            key = m[1]
            out[key] = []
        elif key:
            out[key] += re.findall(r"\d+|\b[a-zčćđšž]\)", line)
    return out


def compare(act: dict, offline: bool) -> None:
    ours, _ = gazette_page(act, True)
    ours = ours[:next(i for i, line in enumerate(ours) if line.startswith(act["end"]))]
    same = act["croatian"] == "same file"
    data = labour_bylaws.source(act, True) if same else raw(act, "hr.pdf", act["croatian"], offline)
    lines = [line.translate(LOOKALIKES) for line in labour_bylaws.text_lines(act, data)]
    first = next(i for i, line in enumerate(lines) if line == "Članak 1.")
    last = next(i for i, line in enumerate(lines) if i > first and line.startswith(act["end"]))
    a, b = signature(ours, "Član"), signature(lines[first:last], "Članak")
    print(f"{act['slug']}: {len(a)} articles, Croatian {len(b)}")
    for key in sorted(a.keys() | b.keys(), key=int):
        if a.get(key) != b.get(key):
            print(f"  {key}: {' '.join(a.get(key, []))}\n   hr: {' '.join(b.get(key, []))}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--compare", action="store_true", help="compare with the Croatian version after building")
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only and key != args.only:
            continue
        act["also"] = [act[k] for k in ("forms", "gazette_page", "croatian") if act.get(k, "").startswith("http")]
        procurement.build_act(act, args.offline)
        if act.get("forms"):
            add_forms(act, args.offline)
        if args.compare and act.get("croatian"):
            compare(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
