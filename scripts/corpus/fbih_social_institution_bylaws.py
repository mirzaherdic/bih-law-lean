#!/usr/bin/env python3
"""Ingests three bylaws under the FBiH law on federal institutions of social protection, 64/22 (MH-1565).

  python3 scripts/corpus/fbih_social_institution_bylaws.py [--offline]

* 95/22, decree on proving the conditions for appointment, and 50/24, decree on the pay of the boards: the Government's
  own pages (fbihvlada.gov.ba), read from the Wayback Machine because the site asks for a browser. Both language
  versions are fetched, and the script checks that they have the same lines, list labels and numbers.
* 96/23, rulebook on minimum standards: the gazette pages posted by the Federal Ministry of Labour and Social Policy
  (three language versions; the Bosnian one is taken, its numbers are compared with the Serbian one). The staffing
  tables of čl. 78-97 are read cell by cell with the lists below: a line that they do not explain stops the script.

Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import html
import json
import re
import sys
import time
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402
from fbih_disability_support import fetch_ministry  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles  # noqa: E402

LAW = "Zakon o ustanovama socijalne zaštite Federacije BiH (64/22)"
GOVERNMENT = "https://fbihvlada.gov.ba/"
LISTS = ("Amendments: none found in the act lists of Službene novine FBiH 2022-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, "
         "titles with SOCIJALN and USTANOV, read 2026-12-24, MH-1565; not conclusive: 2022/004 and 005, before the act). The lists give "
         "titles only, so a change made inside another act would not show.")
GOVERNMENT_TEXT = (
    "Text: the Government's page of the decree (fbihvlada.gov.ba), read from the Wayback Machine because the site itself answers automated "
    "requests with a browser check; not the gazette page. The Bosnian text is taken; the script checks on every run that the Croatian page "
    "has the same lines, labels and numbers.")
ACTS = [
    {"slug": "uredba-o-postupku-dokazivanja-ispunjenosti-opstih-i-posebnih-uslova-za-imenovanje-u-federalnim-ustanovama-socijalne-zastite",
     "title": "Uredba o postupku dokazivanja ispunjenosti opštih i posebnih uslova za imenovanje u tijela uprave, nadzora i rukovodstva u "
              "federalnim ustanovama socijalne zaštite",
     "issue": "95/22", "date": "2022-11-30", "articles": 33,
     "pages": {"bs": ("20251125051111", "bs/26-uredba-o-postupku-dokazivanja-ispunjenosti-opstih-i-posebnih-uslova-za-imenovanje-u-tijela-"
                                       "uprave-nadzora-i-rukovodstva-u-federalnim-ustanovama-socijalne-zastite"),
               "hr": ("20251125051119", "hr/26-uredba-o-postupku-dokazivanja-ispunjenosti-opcih-i-posebnih-uvjeta-za-imenovanje-u-tijela-"
                                       "uprave-nadzora-i-rukovodstva-u-federalnim-ustanovama-socijalne-skrbi")},
     "notes": [
         "Decree of the Government of the Federation of BiH, V. no. 1721/2022 of 24. 11. 2022, Službene novine Federacije BiH 95/22 of "
         f"30. 11. 2022, under čl. 47 st. 3, 55 st. 3, 62 st. 4 and 89 st. 12 of the {LAW}. In force on the day after publication "
         "(čl. 33), 1. 12. 2022.",
         GOVERNMENT_TEXT, LISTS,
         "Left out: the application forms 01, 02 and 03 (čl. 11), part of the decree. The page carries them as images cut off after their "
         "heading, so the text of the candidate's statement (čl. 14 st. 2) was not read.",
         "Kept as printed: čl. 14 st. 1 item c) cites 'članom 13. stav (1)', though čl. 13 has one unnumbered paragraph; the short form "
         "'federalni ministar' is introduced twice (čl. 21 st. 6, čl. 22 st. 6); 'funkcionisanja' beside 'opće' and 'opšte'."]},
    {"slug": "uredba-o-nacinu-i-uslovima-za-isplatu-novcane-naknade-za-rad-nadzornog-i-upravnih-odbora-ustanova-socijalne-zastite",
     "title": "Uredba o načinu i uslovima za isplatu novčane naknade za rad predsjednicima i članovima Nadzornog i upravnih odbora ustanova "
              "socijalne zaštite Federacije Bosne i Hercegovine",
     "issue": "50/24", "date": "2024-07-03", "articles": 14,
     "pages": {lang: (stamp, lang + "/10-uredba-o-nacinu-i-uslovima-za-isplatu-novcane-naknade-za-rad-predsjednicima-i-clanovima-nadzornog-"
                                    "i-upravnih-odbora-ustanova-socijalne-zastite-federacije-bosne-i-hercegovine")
               for lang, stamp in (("bs", "20251124164717"), ("hr", "20251124190743"))},
     "notes": [
         "Decree of the Government of the Federation of BiH, V. no. 1046/2024 of 25. 6. 2024, Službene novine Federacije BiH 50/24 of "
         f"3. 7. 2024, under čl. 50 st. 2 and 58 st. 2 of the {LAW}. In force on the eighth day after publication (čl. 14), 11. 7. 2024. "
         "It ended the Odluka 82/19 on the directors' pay and the boards' remuneration (čl. 13).",
         GOVERNMENT_TEXT,
         LISTS + " Seen there and not read: Odluka o utvrđivanju visine novčane naknade za rad predsjedniku i članovima Nadzornog odbora u "
         "ustanovama socijalne zaštite FBiH, 90/25 (21. 11. 2025); check it before relying on the amounts of čl. 6.",
         "Left out: the form of the extract from the minutes (čl. 10 st. 4), an image on the page; its content is listed in čl. 10 st. 3.",
         "Kept as printed, in both language versions: čl. 6 st. 1 and 2 take the percentages of 'osnovice iz člana 4. ove uredbe', though "
         "the base is defined in čl. 5 (čl. 4 is on how the boards work); 'u upravnim nadzornim odborima' (čl. 13)."]},
]
RULEBOOK = {
    "slug": "pravilnik-o-minimalnim-standardima-za-pruzanje-usluga-socijalnog-zbrinjavanja-i-socijalne-podrske-u-ustanovama-socijalne-zastite",
    "title": "Pravilnik o minimalnim standardima za pružanje usluga socijalnog zbrinjavanja i socijalne podrške u ustanovama socijalne zaštite "
             "Federacije Bosne i Hercegovine",
    "issue": "96/23", "date": "2023-12-13", "articles": 102,
    "url": "https://api.fmrsp.gov.ba/files/2304b50d-13b5-465a-85be-aeab30b03d1f",
    "notes": [
        "Rulebook of the Federal Minister of Labour and Social Policy, no. 05-02/3-2992/23 of 6. 12. 2023, Službene novine Federacije BiH "
        f"96/23 of 13. 12. 2023 (act 2115), under čl. 6 st. 5 of the {LAW}. In force on the day after publication (čl. 102), 14. 12. 2023.",
        "Text: gazette pages with a Unicode text layer posted by the Federal Ministry of Labour and Social Policy (Croatian, Serbian and "
        "Bosnian text, all whole). The Bosnian text is taken; the script checks on every run that the Serbian text has the same numbers in "
        "the same order.",
        LISTS,
        "Tables (čl. 78-97): each row follows its paragraph on a line of its own, cells joined by ' | '. A cell printed once for several "
        "rows (the mark, the kind of work) stands in the first of them only; two ratios printed in one cell follow each other in it.",
        "Corrected: Cyrillic letters 'а' the text layer has inside Latin words; the hyphens, lost at a line end, of "
        "'informaciono-dokumentacioni', 'edukacijsko-rehabilitacijskih', 'pomoćno-tehničke', 'pomoćno-tehničkih', 'edukator-rehabilitator' "
        "and 'finansijsko-računovodstveni'.",
        "Kept as printed: the fourth chapter is numbered 'III.' like the third; 'Muzički instuktor', 'Radni-okupacioni instruktor', "
        "'izveštaja', 'pravnilnika', 'primijenjuju'.",
        "References that look wrong as printed: čl. 12 st. 2 makes an exception 'od stava (2) ovoga člana' where st. 1 has the rule; čl. 19 "
        "st. 3 and 4 cite item f) of st. 1, which is in st. 2; čl. 100 st. 1 and 2 and čl. 101 st. 1 count 90 days from the plans 'iz člana 99. stav (2)', "
        "which are in čl. 98 st. 2; čl. 90 (V.2.14.4) refers the educators to čl. 4 item a) (health), every other table to item c)."]}

# The words of the tables, as printed after the repairs.
TABLE_HEAD = ["Oznaka", "Vrsta posla", "Naziv radnog mjesta", "Propisani minimalni standard"]
WORK = ["Normativno-pravni poslovi", "Poslovi nabavke i skladištenja", "Poslovi nabavke", "Ekonomsko-finansijski poslovi",
        "Opći finansijsko-računovodstveni poslovi", "Opći poslovi", "Poslovi informisanja", "Poslovi procjenjivanja", "Poslovi planiranja",
        "Poslovi praćenja i evaluiranja", "Poslovi izvještavanja", "Poslovi rada s javnošću", "Poslovi interne revizije",
        "Poslovi finansijskog knjigovodstva", "Poslovi robno-materijalnog knjigovodstva", "Poslovi vođenja evidencija",
        "Poslovi prikupljanja, čuvanja i izrade dokumentacije", "Stručni socijalni rad i individualno planiranje", "Stručni socijalni rad",
        "Psihosocijalna podrška i psihosocijalno savjetovanje", "Psihosocijalna rehabilitacija", "Okupaciona terapija",
        "Odgoj i osposobljavanje", "Pomoć pri uključivanju u programe odgoja i obrazovanja", "Fizikalna terapija", "Zdravstvena njega",
        "Fizioterapijske vježbe i tretmani", "Opća njega", "Rekreativno-kreativne vježbe i aktivnosti",
        *(f"Podrška korisnicima u samostalnom življenju ({n} stepen podrške)" for n in ("I", "II", "III", "IV")),
        "Podrška korisnicima u samostalnom življenju", "Poslovi organizovanja ishrane", "Poslovi održavanja čistoće prostorija",
        "Poslovi zaštite", "Poslovi osiguranja", "Poslovi prevoza", "Ostali pomoćno-tehnički poslovi"]
POSTS = ["Stručni saradnik za normativno-pravne poslove", "Stručni saradnik za nabavke", "Stručni saradnik za ekonomsko-finansijske poslove",
         "Stručni saradnik za opće poslove", "Stručni saradnik za analitičke poslove", "Interni revizor", "Finansijski knjigovođa",
         "Robno-materijalni knjigovođa", "Administrativno-tehnički sekretar", "Socijalni radnik", "Psiholog", "Logoped",
         "Edukator-rehabilitator", "Pedagog ili socijalni pedagog", "Okupacioni terapeut", "Odgojitelj", "Socijalni pedagog", "Fizioterapeutski "
         "tehničar", "Fizioterapeut", "Medicinska sestra - tehničar", "Njegovatelj", "Radno-okupacioni instruktor", "Radni-okupacioni instruktor",
         "Radni instruktor", "Sportski instruktor", "Likovni instruktor", "Muzički instuktor", "Asistent u organizovanom stanovanju",
         "Kuhar", "Pomoćni radnik u kuhinji", "Čistačica", "Pralja", "Ekonom", "Skladištar", "Referent zaštite na radu i protivpožarne zaštite",
         "Portir", "Vozač", "Kućni majstor"]
STANDARD = re.compile(
    r"[1½¼] po ustanovi|Prema vrijednosti godišnjih planova nabavki|Prema propisima o zaštiti na radu i protivpožarnoj zaštiti"
    r"|Prema standardima iz člana 4\. tačka [ac]\) ovoga Pravilnika|1 na grupu do \d+ korisnika(?: u (?:polu|cjelo)dnevnom boravku)?"
    r"|1 na \d+ korisnika kojima je potreban II? stepen podrške|[34] po jednoj stambenoj jedinici"
    r"|1 na (?:jednu stambenu jedinicu|dvije stambene jedinice|četiri stambene jedinice)|\d na \d+ korisnika|1 na površinu od 600 m2")
MARK = re.compile(r"V\.\d\.\d+\.\d+(?= )")
REPAIRS = [("informacionodokumentacioni", "informaciono-dokumentacioni", 1), ("edukacijskorehabilitacijskih", "edukacijsko-rehabilitacijskih", 1),
           ("pomoćnotehničke", "pomoćno-tehničke", 2), ("pomoćnotehničkih", "pomoćno-tehničkih", 1),
           ("Edukatorrehabilitator", "Edukator-rehabilitator", 5), ("finansijskoračunovodstveni", "finansijsko-računovodstveni", 1)]
HEADING = re.compile(r"Član (\d+)\.")
CHAPTER = re.compile(r"[IVX]+\. [A-ZČĆŽŠĐ, ]+")
SECTION = re.compile(r"V\.\d\. Posebni minimalni standardi .+")
PARAGRAPH = re.compile(r"\(\d+\) ")
ITEM = re.compile(r"(?:lj|nj|dž|[a-zčćžšđ])\) ")


def table(lines: list[str]) -> list[str]:
    """The rows of a table, from its lines in reading order; stops on anything the lists above do not name."""
    text = " ".join(lines) + " "
    head = [h for h in TABLE_HEAD if h != "Oznaka" or text.startswith("Oznaka")]
    if not text.startswith(" ".join(head) + " "):
        raise SystemExit(f"table without its header: {text[:120]!r}")
    text = text[len(" ".join(head)) + 1:]
    rows, cells = [" | ".join(head)], []

    def word(names: list[str]) -> str:
        found = max((n for n in names if text.startswith(n + " ")), key=len, default="")
        if found:
            cells.append(found)
        return found

    while text:
        cells = []
        if m := MARK.match(text):
            cells.append(m[0])
            text = text[m.end() + 1:]
        text = text[len(found) + 1:] if (found := word(WORK)) else text
        if m and not found or not m and found and head[0] == "Oznaka":
            raise SystemExit(f"table row misread before {text[:80]!r}")
        post = word(POSTS)
        if not post:
            raise SystemExit(f"table: no post in {text[:80]!r}")
        text = text[len(post) + 1:]
        ratios = []
        while (m := STANDARD.match(text)) and text[m.end()] == " ":
            ratios.append(m[0])
            text = text[m.end() + 1:]
        if not ratios:
            raise SystemExit(f"table: no standard for {post} in {text[:80]!r}")
        rows.append(" | ".join([*cells, " ".join(ratios)]))
    return rows


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = section = ""
    k = 0
    while k < len(lines):
        line = lines[k]
        k += 1
        if CHAPTER.fullmatch(line):
            part, section = line, ""
            while not HEADING.fullmatch(lines[k]):   # a title set in two lines
                part += " " + lines[k]
                k += 1
        elif SECTION.fullmatch(line):
            section = line
        elif m := HEADING.fullmatch(line):
            title = re.fullmatch(r"(\((?!\d+\))[^()]+\))(?: (.+))?", lines[k])
            if not title:
                raise SystemExit(f"čl. {m[1]}: no title in {lines[k][:60]!r}")
            k += 1
            articles.append({"article": f"čl. {m[1]}", **({"part": part} if part else {}), **({"section": section} if section else {}),
                             "heading": title[1], "paragraphs": [title[2]] if title[2] else []})
        elif line.startswith(("Oznaka Vrsta posla", "Vrsta posla Naziv")):
            rows = [line]
            while not (HEADING.fullmatch(lines[k]) or PARAGRAPH.match(lines[k]) or SECTION.fullmatch(lines[k]) or CHAPTER.fullmatch(lines[k])):
                rows.append(lines[k])
                k += 1
            articles[-1]["paragraphs"][-1] += "\n" + "\n".join(table(rows))
        elif not articles[-1]["paragraphs"] or PARAGRAPH.match(line) and not articles[-1]["paragraphs"][-1].endswith(" st."):
            articles[-1]["paragraphs"].append(line)
        elif ITEM.match(line):
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:   # a paragraph or item continued in the next column or page
            articles[-1]["paragraphs"][-1] += " " + line
    return articles


def fetch_page(stamp: str, page: str) -> bytes:
    """A page of the Government's site from the Wayback Machine, which is offline for moments at a time."""
    for _ in range(6):
        try:
            request = urllib.request.Request(f"https://web.archive.org/web/{stamp}id_/{GOVERNMENT}{page}", headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(request, timeout=90) as response:
                data = response.read()
            if b"V. broj" in data:
                return data
        except OSError as error:
            print(error, file=sys.stderr)
        time.sleep(8)
    raise SystemExit(f"{page}: not served by the Wayback Machine")


def page_lines(data: bytes) -> list[str]:
    text = re.sub(r"<(script|style).*?</\1>", "", data.decode("utf8"), flags=re.S)
    text = html.unescape(re.sub(r"<[^>]+>", "", re.sub(r"<(?:br|/p|/div|/h\d|/li|/td|/tr)[^>]*>", "\n", text)))
    lines = [line for raw in text.split("\n") if (line := re.sub(r"\s+", " ", raw).strip())]
    first = next(i for i, line in enumerate(lines) if re.fullmatch(r"Član(?:ak)? 1\.", line))
    if CHAPTER.fullmatch(lines[first - 1]):
        first -= 1
    return lines[first:next(i for i, line in enumerate(lines) if line.startswith("V. broj "))]


def skeleton(lines: list[str]) -> list[tuple]:
    label = re.compile(r"\(\d+\)|[a-z]\)")
    return [(m[0] if (m := label.match(line)) else "", re.findall(r"\d+", line)) for line in lines]


def decree(act: dict, raw: Path, offline: bool) -> list[dict]:
    lines = {}
    for lang, (stamp, page) in act["pages"].items():
        path = raw / f"{act['issue'].replace('/', '-')}-{lang}.html"
        if not offline:
            path.write_bytes(fetch_page(stamp, page))
        lines[lang] = page_lines(path.read_bytes())
    if skeleton(lines["bs"]) != skeleton(lines["hr"]):
        raise SystemExit(f"{act['issue']}: the two language versions differ in lines, labels or numbers")
    return split(lines["bs"])


def rulebook(act: dict, raw: Path, offline: bool) -> list[dict]:
    path = raw / "96-23.pdf"
    if not offline:
        path.write_bytes(fetch_ministry(act["url"]))
    text = "\n".join(pdf_text.pdf_lines(path.read_bytes()))
    serbian = text[text.index("\nЧлан 1.\n"):text.index("\nБрој 05-02/3-2992/23")]
    text = text[text.index("\nI. OSNOVNE ODREDBE\nČlan 1.\n") + 1:]
    text = text[:text.index("\nBroj 05-02/3-2992/23")]
    if re.findall(r"\d+", serbian) != re.findall(r"\d+", text):
        raise SystemExit("96/23: the Bosnian and Serbian texts differ in numbers")
    text = text.replace("а", "a")
    if stray := re.findall(r"\S*[\u0400-\u04ff]\S*", text):
        raise SystemExit(f"96/23: Cyrillic letters left: {stray[:5]}")
    for old, new, times in REPAIRS:
        if text.count(old) != times:
            raise SystemExit(f"{old!r} occurs {text.count(old)} times, expected {times}")
        text = text.replace(old, new)
    text = re.sub(r"(?<=[^\n]) (Član \d+\.)(?=\n\()", r"\n\1", text)   # set on the line of the section title above it
    return split(text.split("\n"))


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the originals in raw/ instead of downloading them")
    offline = parser.parse_args().offline
    for act in [*ACTS, RULEBOOK]:
        folder = ROOT / "corpus" / "fbih" / act["slug"]
        raw = folder / "raw"
        raw.mkdir(parents=True, exist_ok=True)
        articles = rulebook(act, raw, offline) if act is RULEBOOK else decree(act, raw, offline)
        if check_sequence(articles) or len(articles) != act["articles"]:
            raise SystemExit(f"{act['issue']}: irregular article sequence, {len(articles)} articles")
        path = folder / "meta.json"
        old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
        urls = [act["url"]] if act is RULEBOOK else [
            u for stamp, page in act["pages"].values() for u in (GOVERNMENT + page, f"https://web.archive.org/web/{stamp}/{GOVERNMENT}{page}")]
        meta = {
            "title": act["title"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": f"Službene novine Federacije BiH {act['issue']}",
            "source_urls": urls,
            "fetched_at": old["fetched_at"] if offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "articles": count_articles(articles), "notes": act["notes"],
            "published": {"issue": act["issue"], "date": act["date"],
                          "source": f"act list of Službene novine FBiH {act['issue']} on sluzbenilist.ba (gazette_toc.py, MH-1565)"},
        }
        for key in ("validity", "norms_partial"):
            if key in old:
                meta[key] = old[key]
        (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
        path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
