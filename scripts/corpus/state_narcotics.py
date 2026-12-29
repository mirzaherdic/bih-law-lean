#!/usr/bin/env python3
"""Ingests the state law on narcotic drugs 8/06, its List and three bylaws (MH-3087).

  python3 scripts/corpus/state_narcotics.py [--offline] [--only SLUG]        --offline: use the originals in raw/

- The law: the Bosnian edition of the gazette pages of 8/06 the Agency for Medicinal Products posts (ZakonOD-bo.pdf), in the Latin YU font. The page
  sets the lines of a paragraph 9 points apart and paragraphs 10 or more, so the spacing gives the paragraphs (paragraph_lines).
- The List as it stands: each table from the last decision that printed it again (58/26, 56/26: act pages of sluzbenilist.ba, every cell and note
  looked up in the free PDF of the issue), and the three tables nobody printed again from the page images of 8/06
  (scripts/corpus/transcribed/state-lista-opojnih-droga-8-06.txt).
- The border crossings 58/07 with 55/15 applied (amend.py), the rulebook 28/12 and the safety conditions 69/13.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import functools
import html
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402
import yu_font  # noqa: E402

LAW = "zakon-o-sprecavanju-i-suzbijanju-zloupotrebe-opojnih-droga"
LIST = "lista-opojnih-droga-psihotropnih-tvari-biljaka-iz-kojih-se-moze-dobiti-opojna-droga-i-prekursora"
BORDER = "odluka-o-odredjivanju-medjunarodnih-granicnih-prijelaza-za-prekogranicni-promet-tvari-i-biljaka-iz-liste-opojnih-droga"
STORAGE = "pravilnik-o-cuvanju-i-unistavanju-oduzete-opojne-droge-psihotropnih-tvari-biljaka-iz-kojih-se-moze-dobiti-opojna-droga-i-prekursora"
SAFETY = "sigurnosni-uslovi-za-izdavanje-dozvole-za-proizvodnju-i-promet-opojnih-droga-i-psihotropnih-tvari"

ALMBIH = "https://almbih.gov.ba/wp-content/uploads/2023/09/"
PAGES = ALMBIH + "ZakonOD-bo.pdf"
CROSSINGS = ALMBIH + "granicni_prelazi.pdf"
AKT = {"51/11": "A5DotZzS2cI=", "6/26": "LmKy0L55o3Q=", "56/26": "Xy4oDjohz4nh78h772k1Q=", "58/26": "BWhSA8RjiKk=", "55/15": "w0D12ELtymI=",
       "28/12": "5WEYsmOlgztz5k76kjn45hVQ=", "69/13": "ohz4nh78h77W08gztz5k76kjn45h5NWyMU="}
DATES = {"8/06": "2006-02-07", "58/07": "2007-08-06", "28/12": "2012-04-10", "69/13": "2013-09-09"}
HEALTH, CRIMINAL = "Health care and health insurance", "Criminal law and procedure"

HEADER = re.compile(r"S L U Ž B E N I G L A S N I K B i H")
LABEL = re.compile(r"(\(\d+\)|\d{1,2}[.)]|[a-zčćžšđ]\)|-)\s")
CITED = re.compile(r"(?:^|\s)\(?(član\w*|čl\.|stav\w*|st\.|tačk\w*|tač\.)$")   # a line that ends so is continued by the number cited
# Words the typesetter spaced out, which the text layer gives in pieces, and how often.
SPACED = {"or gan": ("organ", 16), "Or gan": ("Organ", 3), "med i cin": ("medicin", 8), "ca rine": ("carine", 3), "da tum": ("datum", 3),
          "hu mane": ("humane", 1), "Can na bis": ("Cannabis", 1), "stu pa ": ("stupa ", 1), "Član14.": ("Član 14.", 1)}

TITLES = {
    "I": "TABELA I: ZABRANJENE TVARI I BILJKE", "II": "TABELA II: TVARI I BILJKE POD STROGOM KONTROLOM", "III": "TABELA III: TVARI I BILJKE POD KONTROLOM",
    "IV": "TABELA IV: PREKURSORI (TVARI KOJE SE MOGU UPOTRIJEBITI U DOBIVANJU OPOJNE DROGE)",
}
# The tables printed again: entry, heading, issue, number of the table on the act page, columns, rows.
TABLES = {
    "Tabela I.1": ("1. LISTA OPOJNIH DROGA*", "58/26", 0, 3, 22),
    "Tabela I.2": ("2. LISTA PSIHOTROPNIH TVARI*", "56/26", 1, 5, 36),
    "Tabela II.1": ("1. LISTA OPOJNIH DROGA*", "58/26", 1, 3, 122),
    "Tabela II.2": ("2. LISTA PSIHOTROPNIH TVARI*", "56/26", 3, 5, 62),
    "Tabela III.2": ("2. LISTA PSIHOTROPNIH TVARI*", "56/26", 4, 4, 78),
    "Tabela IV": ("LISTA KONTROLIRANIH PREKURSORA*", "56/26", 5, 6, 54),
}
ORDER = ["Tabela I.1", "Tabela I.2", "Tabela I.3", "Tabela I.4", "Tabela II.1", "Tabela II.2", "Tabela III.1", "Tabela III.2", "Tabela IV"]
MISSING_ROW = {"Tabela I.2": 19}   # 56/26 prints no row 19 in any of its editions
# Where the act page was typed differently from the gazette: (page, printed).
PRINTED = {"69/13": [("(2) Agencija će procjenu potreba", "(4) Agencija će procjenu potreba")]}
TRANSCRIBED = HERE / "transcribed" / "state-lista-opojnih-droga-8-06.txt"

CHECKED = ("Amendments: the act lists of Službeni glasnik BiH 1997–2026 (gazette_toc.py --gazette bih, words opojn-, psihotrop-, prekursor-, droga, narkoti-; to "
           "89/26, read 2026-12-29) show {}. Issues whose page lists no act are named in corpus/sources/state--health.md (MH-3087).")
OFFICIAL = ("Text: the act page of sluzbenilist.ba, every line found in the free PDF of the issue (dashes, quotation marks and spaces apart). The page says "
            "'Ovaj akt nije unešen na bosanskom jeziku' and still carries the Bosnian text.")

ACTS = {
    LAW: {
        "title": "Zakon o sprečavanju i suzbijanju zloupotrebe opojnih droga", "rank": "law", "gazette": "Službeni glasnik BiH 8/06", "issue": "8/06",
        "articles": 103, "urls": [PAGES], "domains": [HEALTH, CRIMINAL],
        "notes": [
            "Adopted by the Parliamentary Assembly of BiH on 28. 11. 2005 (PSBiH broj 247/05); in force on the eighth day after publication (čl. 103), 15. 2. 2006.",
            "Text: the Bosnian edition on the pages of Službeni glasnik BiH 8/06 (pages 589 to 603) that the Agency for Medicinal Products and Medical "
            "Devices of BiH posts (ZakonOD-bo.pdf), in the old Latin YU font, decoded letter by letter. Paragraphs follow the line spacing. The words the typesetter "
            "spaced out ('or gan', 'med i cine', 'ca rine', 'da tum', 'hu mane', 'Can na bis', 'stu pa') and 'Član14.' were joined or spaced as words.",
            "Other copies differ: the copy of the Federal Ministry of Health (fmoh.gov.ba; the same file on FAOLEX) is typed in Latin letters after the Serbian edition and "
            "prints čl. 72 and 73 as 'Član 71.' and 'Član 72.'; the gazette page numbers them 72 and 73, and so does the UN translation E/NL.2006/8.",
            CHECKED.format("no amendment of the law, only decisions on working groups for a new text (92/09, 4/13, 95/13, 59/25)"),
            "Kept as printed: the 1988 convention dated '1998' (čl. 1). References that do not fit the article cited: čl. 63 st. 2 c) 'član 22., stav (3)' (the exemption is in "
            "čl. 23); čl. 74 st. 2 'stavu (4)' for the time limits of st. 3; čl. 79 st. 5 to 7 (each cites a paragraph before the one meant); čl. 83 st. 3 'tačke 1) do 7) i 10)' of a list with five points; čl. 85 "
            "st. 1 t. 4 'član 25. stav (6)' for the poppy straw of čl. 26 st. 6; čl. 86 t. 3 'član 42. stav (6)' for the duty in st. 9; čl. 90 t. 3 'člana 37. st. (1) "
            "i (2)' for the medicines of čl. 40 st. 1 and 2.",
        ]},
    LIST: {
        "title": "Lista opojnih droga, psihotropnih tvari, biljaka iz kojih se može dobiti opojna droga i prekursora", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH 8/06, 103/08, 51/11, 6/26, 56/26, 58/26", "issue": "8/06", "articles": 3,
        "urls": [PAGES, ALMBIH + "Dopuna_liste_opojnih103-08.pdf"]
                + [u for i in ("51/11", "6/26", "56/26", "58/26") for u in (rules.AKT + AKT[i], rules.issue_url(i))],
        "domains": [HEALTH, CRIMINAL],
        "notes": [
            "The first List under čl. 95 of the law 8/06 (corpus/state/" + LAW + "), adopted by the Parliamentary Assembly with the law (PS BiH broj 248/05, 28. 11. 2005) "
            "and in force with it, 15. 2. 2006 (point III); later changes are the Council of Ministers' (čl. 16).",
            "The List has points I to III, entered as 'čl. I' to 'čl. III'; its tables, printed under point I, are the entries 'Tabela I.1' (table I, list 1) to 'Tabela IV'. "
            "A table row is one paragraph, its cells divided by ' | ', the row number first; the printed heading of the first column stands over number and name.",
            "The text as it stands, put together table by table from the last decision that printed the table again: I.1 and II.1 from 58/26; I.2, II.2, III.2 and "
            "IV from 56/26 (act pages of sluzbenilist.ba, every cell and note found in the free PDF of the issue); I.3, I.4 and III.1, which no decision changed, from "
            "the page images of 8/06 (almbih.gov.ba, transcribed by hand). The titles of the tables are those of 8/06.",
            "Changes, each in force on adoption by its own words: 103/08 (VM broj 207/08, 23. 10. 2008) added benzylpiperazine and chlorophenylpiperazine to I.2, "
            "formamide and N-methylformamide to IV; 51/11 (11. 5. 2011) mephedrone to I.2; 6/26 (VM broj 198/25, 29. 12. 2025) moved cannabis, its resin, extracts and "
            "tinctures from I.1 (no. 13) to II.1; 56/26 (15. 4. 2026) added 2 substances to I.1, 6 to I.2, 24 to II.1, 44 to II.2, 7 to III.2 and 29 "
            "entries to IV; 58/26 (VM broj 127/26, 17. 6. 2026) moved remifentanil from I.1 (no. 22) to II.1. They were published on 29. 12. 2008, 27. 6. 2011, "
            "27. 1. 2026, 7. 8. 2026 and 14. 8. 2026.",
            "Mescaline: 56/26 prints I.2 without a row 19, between MDMA (18) and methcathinone (20), in all its language editions. It was no. 13 in 8/06 and no. 15 in "
            "51/11, and no decision deletes it. The table is entered as printed, without the row. N-ethyl-MDA stands in it twice (no. 17 "
            "and 25), though no decision adds it again. In the other tables the rows of 8/06 and the changes add up to the rows printed.",
            "The hemp plant is still on list I.3 although 6/26 moved cannabis, its resin, extracts and tinctures to table II. List I.4 allows hemp with at most 0,2 % THC.",
            "Left out: the line under the tables of 56/26 and 58/26 'Ova lista stupa na snagu istovremeno sa stupanjem na snagu Odluke …', which is about those decisions. "
            "In I.2 the further isomers under no. 36 stand in its last cell, one per line; in III.1 the condition printed once for rows 1 to 8 is repeated in each.",
            "Kept as printed: 'ACETILFENTANI' (I.1 no. 3), 'MRACEMORFAN' (II.1 no. 113; 58/26 čl. 3 has 'RACEMORFAN'), 'DIFEKOKSIN' (II.1 no. 27), 'piran-l-ol' with the "
            "letter l (I.2), MAPA twice in table IV (no. 24 and 35), no CN or CAS number for formamide and N-methylformamide, 'predstavlajti' (III.1 no. 12).",
            CHECKED.format("the List in 8/06 and the changes 103/08, 51/11, 6/26, 56/26 and 58/26"),
        ]},
    BORDER: {
        "title": "Odluka o određivanju međunarodnih graničnih prijelaza za prekogranični promet tvari i biljaka iz Tabele II, III i IV Popisa opojnih droga, psihotropnih "
                 "tvari, biljaka iz kojih se može dobiti opojna droga i prekursora", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH 58/07, 55/15", "issue": "58/07", "articles": 5, "position": True,
        "urls": [CROSSINGS, rules.AKT + AKT["55/15"], rules.issue_url("55/15")], "domains": [HEALTH, "Public finance"],
        "notes": [
            "Decision of the Council of Ministers of BiH under čl. 48 of the law 8/06 (corpus/state/" + LAW + "), VM broj 61/07 of 7. 6. 2007; in force on adoption (čl. 5).",
            "Text: the page of Službeni glasnik BiH 58/07 (6. 8. 2007) that the Agency for Medicinal Products posts (granicni_prelazi.pdf), Bosnian edition.",
            "The paragraphs carry no numbers and are cited by position.",
            "55/15 (VM broj 64/15, 17. 6. 2015; published 13. 7. 2015, in force the next day) added the crossings Vardište and Šamac to čl. 2 a). Its čl. 2 deletes a word in "
            "čl. 3 after 'prije planiranog prometa'. The Bosnian and Croatian editions of 55/15 name the word 'tvari', the Serbian 'супстанци'; the Bosnian edition of 58/07 "
            "has 'supstanci' there, which was deleted.",
            "The mix of 'supstanci' and 'tvari' is the gazette's.",
            CHECKED.format("the decision in 58/07 and one amendment, 55/15"),
        ]},
    STORAGE: {
        "title": "Pravilnik o čuvanju i uništavanju oduzete opojne droge, psihotropnih tvari, biljaka iz kojih se može dobiti opojna droga i prekursora", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH 28/12", "issue": "28/12", "articles": 21, "domains": [HEALTH, CRIMINAL],
        "notes": [
            "Bylaw of the Council of Ministers of BiH under čl. 81 of the law 8/06 (corpus/state/" + LAW + "), VM broj 19/12 of 7. 2. 2012; in force on the eighth day after "
            "publication (čl. 21), 18. 4. 2012.",
            OFFICIAL,
            CHECKED.format("no amendment, only decisions on working groups to change it (22/16, 14/21, 25/23)"),
            "Kept as printed: 'tvari' beside 'supstanci' (čl. 4, 11, 19), 'procijenu' (čl. 15 st. 6), 'iz člana 15. stav 3.' (čl. 17 st. 2).",
        ]},
    SAFETY: {
        "title": "Sigurnosni uslovi za izdavanje dozvole za proizvodnju i promet opojnih droga i psihotropnih tvari", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH 69/13", "issue": "69/13", "articles": 9, "domains": [HEALTH],
        "notes": [
            "Bylaw of the director of the Agency for Medicinal Products and Medical Devices of BiH under čl. 30 of the law 8/06 (corpus/state/" + LAW + "), Broj "
            "10-07.56-5282-1/13 of 26. 8. 2013; in force on adoption (čl. 9), published 9. 9. 2013.",
            OFFICIAL,
            CHECKED.format("no amendment"),
            "The page numbers the last paragraph of čl. 6 '(2)', the PDF '(4)'; the PDF is followed.",
            "Kept as printed: čl. 3 st. 4 cites the time limits of 'članu 5. stav (3)', which are in čl. 6 st. 3; no full stop at the end of "
            "čl. 1 st. 3 and in the lists of čl. 4; a Cyrillic 'о' in 'о načinu' (čl. 5).",
        ]},
}


def paragraph_lines(raw: bytes, decode=lambda text: text, gap: float = 9.6) -> list[str]:
    """The pages' text, one line per paragraph, list item or title: lines closer than gap points belong together. At the top of a column a label, a
    heading or a short line before it starts a new one."""
    out: list[str] = []
    prev = None
    for _, _, page in pdf_text.page_lines(raw):
        for line in page:
            text = re.sub(r"\s+", " ", decode(line.text)).strip()
            if not text or HEADER.search(text):
                continue
            right = line.x0 > 240
            if prev and prev[1] == right and prev[0].y > line.y:
                new = prev[0].y - line.y >= gap
            else:
                new = (prev is None or bool(LABEL.match(text) and not CITED.search(out[-1])) or bool(fetch_act.ARTICLE.match(text))
                       or prev[0].x1 < (476.1 if prev[1] else 230.9) - 4)
            if new:
                out.append(text)
            elif out[-1].endswith(" -"):
                out[-1] = out[-1][:-2] + text
            else:
                out[-1] += ("" if re.search(r"[^\W\d_]-$", out[-1]) else " ") + text
            prev = (line, right)
    return out


def check_numbers(articles: list[dict], count: int, name: str) -> list[dict]:
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, count + 1)]:
        raise SystemExit(f"{name}: unexpected articles {[a['article'] for a in articles]}")
    return articles


def law(folder: Path, offline: bool) -> list[dict]:
    lines = paragraph_lines(rules.raw(folder, "ZakonOD-bo.pdf", PAGES, offline), yu_font.decode)
    start = lines.index("POGLAVLJE I. OPĆE ODREDBE")
    lines = lines[start:next(i for i, line in enumerate(lines) if i > start and line.startswith("PSBiH broj"))]
    for old, (new, count) in SPACED.items():
        found = sum(len(re.findall(r"\b" + re.escape(old), line)) for line in lines)
        if found != count:
            raise SystemExit(f"law: {old!r} found {found} times, not {count}")
        lines = [re.sub(r"\b" + re.escape(old), new, line) for line in lines]
    return check_numbers(fetch_act.split_articles(lines), 103, "law")


def clean(fragment: str) -> str:
    text = html.unescape(re.sub(r"<[^>]+>", "", re.sub(r"<br ?/?>|</p>", " ", fragment)))
    return re.sub(r"\s+", " ", text.replace("\u00ad", "")).strip()


@functools.lru_cache(maxsize=None)
def original(folder: Path, name: str, url: str, offline: bool) -> bytes:
    return rules.raw(folder, name, url, offline)


def printed_table(folder: Path, name: str, offline: bool) -> list[str]:
    """A table and its notes from the act page of the decision that printed it again, every cell looked up in the PDF of the issue."""
    heading, issue, number, columns, rows = TABLES[name]
    stem = issue.replace("/", "-")
    page = original(folder, f"akt-{stem}.html", rules.AKT + AKT[issue], offline).decode("utf8")
    pdf = rules.printed(original(folder, f"{stem}.pdf", rules.issue_url(issue), offline))
    tables = list(re.finditer(r"<table.*?</table>", page, re.S))
    out, seen = [], []
    for row in re.findall(r"<tr.*?</tr>", tables[number][0], re.S):
        cells = [clean(cell) for cell in re.findall(r"<td.*?</td>", row, re.S)]
        for cell in cells:
            if rules.squeeze(cell) not in pdf:
                raise SystemExit(f"{name}: not in the PDF of {issue}: {cell!r}")
        if len(cells) == columns and (m := re.match(r"(\d+)\.\s*", cells[0])):
            seen.append(int(m[1]))
            out.append(" | ".join([m[0].strip(), cells[0][m.end():], *cells[1:]]))
        elif len(cells) == columns and not out:
            out.append(" | ".join(cells))
        elif len(cells) == 1 and seen:
            out[-1] += "\n" + cells[0]      # a further isomer in the last cell of the row
        elif len(cells) != 1:
            raise SystemExit(f"{name}: unexpected row {cells}")
    if seen != [n for n in range(1, seen[-1] + 1) if n != MISSING_ROW.get(name)] or len(seen) != rows:
        raise SystemExit(f"{name}: rows {seen}")
    end = tables[number + 1].start() if number + 1 < len(tables) else len(page)
    after = "<html><body>" + page[tables[number].end():end] + "</body></html>"
    notes = [clean(line) for line in fetch_act.lines_of(after.encode("utf8"), "akt.html", "text/html; charset=utf-8")]
    notes = notes[:next(i for i, n in enumerate(notes) if n.startswith("Ova lista stupa"))]
    if notes[-1] == "I":   # the number of the point left out
        notes.pop()
    for note in notes:
        if rules.squeeze(note) not in pdf:
            raise SystemExit(f"{name}: note not in the PDF of {issue}: {note!r}")
    return out + notes


def transcribed_tables() -> dict[str, tuple[str, list[str]]]:
    out: dict[str, tuple[str, list[str]]] = {}
    name = ""
    for line in TRANSCRIBED.read_text(encoding="utf8").splitlines():
        if line.startswith("==="):
            name, _, heading = line[4:].partition(": ")
            out[name] = (heading, [])
        elif not line.startswith("#"):
            rows = out[name][1]
            cells = [cell.strip() for cell in line.split("|")]
            if cells[-1] == "^":
                cells[-1] = rows[-1].split(" | ")[-1]
            rows.append(" | ".join(cells))
    return out


def the_list(folder: Path, offline: bool) -> list[dict]:
    pages = paragraph_lines(rules.raw(folder, "ZakonOD-bo.pdf", PAGES, offline), yu_font.decode)
    start = max(i for i, line in enumerate(pages) if line.startswith("Na osnovu") and "utvrdila je" in line)
    pages = pages[start:]
    points = {n: pages[pages.index(n + ".") + 1].replace("stu pa ", "stupa ") for n in ("II", "III")}
    if not points["II"].startswith("Stupanjem na snagu ove Liste") or not points["III"].startswith("Ova Lista stupa na snagu"):
        raise SystemExit(f"list: {points}")
    old = transcribed_tables()
    tables = []
    for name in ORDER:
        heading, rows = old[name] if name in old else (TABLES[name][0], printed_table(folder, name, offline))
        tables.append({"article": name, "part": TITLES[name.split()[1].split(".")[0]], "heading": heading, "paragraphs": rows})
    titles = [line for part in dict.fromkeys(t["part"] for t in tables) for line in [part, *(t["heading"] for t in tables if t["part"] == part)]]
    return [{"article": "čl. I", "paragraphs": ["\n".join(titles)]}, *tables,
            {"article": "čl. II", "paragraphs": [points["II"]]}, {"article": "čl. III", "paragraphs": [points["III"]]}]


def border(folder: Path, offline: bool) -> tuple[list[dict], list[str]]:
    raw = rules.raw(folder, "granicni_prelazi.pdf", CROSSINGS, offline)
    lines = [re.sub(r"\s+", " ", line.text).strip() for _, _, page in pdf_text.page_lines(raw) for line in page]
    start = lines.index("Član 1.")
    lines = lines[start:next(i for i, line in enumerate(lines) if i > start and line.startswith("VM broj"))]
    joined: list[str] = []
    for line in lines:   # a line continues the one before unless it is a heading, a list item or follows one
        if not joined or fetch_act.ARTICLE.match(line) or re.match(r"([a-c]|\d)\) ", line) or fetch_act.ARTICLE.match(joined[-1]):
            joined.append(line)
        else:
            joined[-1] += " " + line
    articles = check_numbers(fetch_act.split_articles(joined, line_paragraphs=True, list_item=re.compile(r"([a-c]|\d)\) ")), 5, "border")
    edits = json.loads((HERE / "amendments" / f"state-{BORDER}.json").read_text(encoding="utf8"))
    rules.check_edits(edits, {"55/15": rules.squeeze(" ".join(act_lines(folder, "55/15", offline)))})
    return articles, amend.apply(articles, edits)


def act_lines(folder: Path, issue: str, offline: bool) -> list[str]:
    """The lines of an act page from the enacting words to its number, each found in the PDF of the issue."""
    stem = issue.replace("/", "-")
    lines = fetch_act.lines_of(rules.raw(folder, f"akt-{stem}.html", rules.AKT + AKT[issue], offline), "akt.html", "text/html")
    start = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    lines = lines[start:next(i for i, line in enumerate(lines) if i > start and re.match(r"(VM b|B)roj \d", line))]
    for typed, printed in PRINTED.get(issue, []):
        if sum(line.count(typed) for line in lines) != 1:
            raise SystemExit(f"{issue}: {typed!r} is not on the page once")
        lines = [line.replace(typed, printed) for line in lines]
    pdf = rules.printed(rules.raw(folder, f"{stem}.pdf", rules.issue_url(issue), offline))
    if missing := [line for line in lines if rules.squeeze(line) not in pdf]:
        raise SystemExit(f"{issue}: not in the issue's PDF: {missing}")
    return lines


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    log: list[str] = []
    if slug == LAW:
        entries = law(folder, offline)
    elif slug == LIST:
        entries = the_list(folder, offline)
    elif slug == BORDER:
        entries, log = border(folder, offline)
    else:
        entries = check_numbers(rules.split(act_lines(folder, spec["issue"], offline)), spec["articles"], slug)
    if fetch_act.count_articles(entries) != spec["articles"]:
        raise SystemExit(f"{slug}: {fetch_act.count_articles(entries)} articles")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    issue = spec["issue"]
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": spec["rank"], "gazette": spec["gazette"],
        "source_urls": spec.get("urls") or [rules.AKT + AKT[issue], rules.issue_url(issue)],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": spec["articles"],
        "published": {"issue": issue, "date": DATES[issue], "source": f"act list of Službeni glasnik BiH {issue} on sluzbenilist.ba (gazette_toc.py, MH-3087)"},
        "notes": spec["notes"] + ([f"Amendments applied (scripts/corpus/amendments/state-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    if spec.get("position"):
        meta["paragraphs_by_position"] = True
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    (folder / "domains.json").write_text(json.dumps({"domains": spec["domains"], "reviewed_in": "MH-3087"}, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/state/{slug}: {len(entries)} entries, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS), action="append", help="build this act only")
    args = parser.parse_args()
    for slug in args.only or ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
