"""The four RS bylaws under the Zakon o visokom obrazovanju 67/20 that the University of Bijeljina posts as the
Ministry's own copies (MH-3166): data and annex reader of education_bylaws.py, which builds them (no command line here).

Each PDF is a Word-made copy with a Cyrillic text layer: a cover page, the act from its enacting sentence to the
signature, then its annexes. The act is read by labour_bylaws.build. The annexes are ruled tables and forms: every glyph
goes to the cell whose rules enclose it (rs_medical_devices_list.rules), cells that stand side by side make one
paragraph, joined by " | ", and the text outside the tables gives one paragraph per printed line, a wrapped sentence
joined (annex_paragraphs).
The nomenclature of fields of education (64/21, Prilog 1) is written one code to a paragraph (nomenclature).
"""
import io
import json
import re
import sys
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws as lb  # noqa: E402
import pdf_text  # noqa: E402
import rs_higher_education as rhe  # noqa: E402  (dates, check_hash)
import rs_medical_devices_list as ruled  # noqa: E402  (rules)
from pdf_text import pypdf  # noqa: E402

UBN = "https://ubn.rs.ba/Akreditacija/Zakonski_okvir/Visoko_obrazovanje/RS/"
PAGE = "https://ubn.rs.ba/zakonski-okvir"
LAW = "Zakon o visokom obrazovanju (RS; corpus/rs/zakon-o-visokom-obrazovanju)"
TOC = ("issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py "
       "--gazette rs --from 2021 --to 2026, read 2027-01-01, MH-3166)")
SEARCHED = ("the act lists of Službeni glasnik Republike Srpske 2021–2026, to issue 126/26 (gazette_toc.py --gazette rs, read "
            "2027-01-01, MH-3166; patterns 'OBLASTIMA OBRAZOVANJA', 'OBAVLJANJE DJELATNOSTI VISOK', 'REGIST.*VISOKOSKOLSK', "
            "'EVIDENCIJ.*VISOKOSKOLSK', 'VISOKOSKOLSKA USTANOVA', 'VISOKOM OBRAZOVANJU'; issues listing no act and not "
            "conclusive from their PDF: 2021/003, 2022/116, 2024/074, 104)")
FINAL = "Овај правилник ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске“."
ANNEXES = ("Annexes, entries after the articles: read cell by cell from the rules of the tables "
           "(rs_ministry_higher_education_bylaws.py). Cells printed side by side make one paragraph, joined by ' | ' (an option printed "
           "under another beside the same label too); empty cells are left out, a blank to fill in is '___'; other text is "
           "one paragraph per printed line, a wrapped sentence joined. ")

AREAS = "pravilnik-o-oblastima-obrazovanja"
LICENCE = "pravilnik-o-postupku-utvrdjivanja-ispunjenosti-uslova-za-obavljanje-djelatnosti-visokog-obrazovanja"
REGISTER = "pravilnik-o-sadrzaju-nacinu-i-postupku-upisa-u-registar-visokoskolskih-ustanova"
RECORDS = "pravilnik-o-sadrzaju-i-nacinu-vodjenja-evidencija-koje-vodi-visokoskolska-ustanova"

# 88/21: words the Ministry's copy types without the space between them (spaced() adds spaces only).
GLUED = [(a.replace("|", ""), a.replace("|", " ")) for a in (
    "се|садржај", "књиге|студената", "правилника|за", "студијске|програме", "високошколске|установе", "евиденција|из",
    "трећег|циклуса", "на|високошколску", "из|матичне", "књиге|под", "тврдокоричене|свеске", "а|на средини",
    "адресу|чланице", "односно|умјетничку", "и|сједиште установе", "признатим|ECTS", "година|студијског", "циклуса|води",
    "академско|звање|завршених", "академско|звање", "Академско|звање", "установи|са", "другог|циклуса", "научно|звање",
    "Садржај|књиге", "евиденције|из", "члана|води", "начину|вођења", "евиденција|које", "ВИСОКОШКОЛСКИМ|ИСПРАВАМА",
    "50 cm|· 30|cm")]
ITEMS_ON_ONE_LINE = re.compile(r"(?<=,) ?(?=\d{1,2}\)\s?[а-яђјљњћџ])")


def spaced(text: str) -> str:
    """The missing word spaces of 88/21, after GLUED, after an item label and after a comma, colon or stop."""
    out = text
    for old, new in GLUED:
        out = re.sub(r"(?<!\w)" + re.escape(old) + r"(?!\w)", new, out)
    out = re.sub(r"^(\d{1,2}\))(?=\w)", r"\1 ", out)
    out = re.sub(r"(?<=[^\W\d_])([,:])(?=[\w„])", r"\1 ", out)
    out = re.sub(r"(?<=[“m],)(?=[^\W\d_])", " ", out)
    out = re.sub(r"(?<=\d\.)(?=овог)", " ", out)
    out = re.sub(r"(?<=\w)– ", " – ", out)
    if re.sub(r"\s", "", out) != re.sub(r"\s", "", text):
        raise SystemExit(f"spaced() changed more than spaces: {text!r}")
    return out


def records_lines(raw: bytes) -> list[str]:
    """88/21: list items the paragraph joiner ran together ('2) …, 3)опште …', no space after the label) on lines of
    their own, and the missing word spaces."""
    lines = lb.text_lines({}, raw)
    return [spaced(part) for line in lines for part in ITEMS_ON_ONE_LINE.split(line)]


SUPERSCRIPT = str.maketrans("0123456789", "⁰¹²³⁴⁵⁶⁷⁸⁹")


def text_of(pieces) -> str:
    """The printed lines of a cell joined by a space (a word hyphenated at a line end is joined)."""
    out = ""
    for line in pdf_text.to_lines(pieces):
        part = re.sub(pdf_text.MARK_OPEN + r"\s*(\d+)\s*" + pdf_text.MARK_CLOSE, lambda m: m[1].translate(SUPERSCRIPT), line.text)
        part = pdf_text.unmark(part)
        out = out[:-1] + part if re.search(r"[а-яђјљњћџ]-$", out) else f"{out} {part}".strip()
    return tidy(out)


def tidy(text: str) -> str:
    text = re.sub(r"_{2,}", "___", text)
    return re.sub(r"\s+", " ", re.sub(r"☐\s*", "☐ ", text)).strip()


def page_cells(reader, interpreter, page) -> tuple[list, list]:
    """([(top, left, bottom, right, text)], [(y, line text)]): the filled cells of a page, y growing downwards, and
    the lines outside them."""
    vertical, horizontal = ruled.rules(reader, page)
    eps, cells, outside = ruled.EPS, {}, []
    for p in interpreter.page(page):
        x, y = (p.x0 + p.x1) / 2, p.y + 0.3 * p.size
        left = [v[0] for v in vertical if v[1] - eps <= y <= v[2] + eps and v[0] <= x]
        right = [v[0] for v in vertical if v[1] - eps <= y <= v[2] + eps and v[0] > x]
        above = [h[0] for h in horizontal if h[1] - eps <= x <= h[2] + eps and h[0] > y]
        below = [h[0] for h in horizontal if h[1] - eps <= x <= h[2] + eps and h[0] <= y]
        if left and right and above and below:
            key = (round(-min(above)), round(max(left)), round(-max(below)), round(min(right)))
            cells.setdefault(key, []).append(p)
        else:
            outside.append(p)
    found = [(*key, text_of(pieces)) for key, pieces in sorted(cells.items())]
    return [c for c in found if c[4]], [(-line.y, text_of_line(line)) for line in pdf_text.to_lines(outside)]


def text_of_line(line) -> str:
    return tidy(re.sub(pdf_text.MARK_OPEN + r"\s*(\d+)\s*" + pdf_text.MARK_CLOSE,
                       lambda m: m[1].translate(SUPERSCRIPT) + " ", line.text).replace(pdf_text.MARK_OPEN, "")
                .replace(pdf_text.MARK_CLOSE, ""))


def rows(cells: list) -> list[tuple[float, str]]:
    """Cells into rows: a cell, and the cells to its right that lie within its height."""
    out, rest = [], list(cells)
    while rest:
        first = rest.pop(0)
        row = [c for c in rest if c[1] >= first[3] - 2 and c[0] >= first[0] - 2 and c[2] <= first[2] + 2]
        rest = [c for c in rest if c not in row]
        out.append((first[0], " | ".join(c[4] for c in [first] + sorted(row, key=lambda c: (c[1] > first[3] + 2 and c[1], c[0])))))
    return out


def annex_paragraphs(raw: bytes, first: int, last: int) -> list[str]:
    """The paragraphs of the pages first to last (from 0): rows and outside lines in their order down the page."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    out = []
    for number in range(first, last + 1):
        cells, outside = page_cells(reader, interpreter, reader.pages[number])
        # a page number alone on its line is no text of the annex
        found = [(y, text, False) for y, text in rows(cells)]
        found += [(y, text, True) for y, text in outside if not re.fullmatch(r"\d{1,2}", text)]
        full = False   # the line before is running text printed over the whole width, continued by this one
        for _, text, line in sorted(found, key=lambda item: item[0]):
            if line and full and text[0] not in "⁰¹²³⁴⁵⁶⁷⁸⁹":
                out[-1] += " " + text
            else:
                out.append(text)
            full = line and len(text) > 60 and " " in text and not text.endswith((".", ")", "установе"))
    return out


AREA_X, FIELD_X, DISCIPLINE_X = (30, 52), (179, 207), (349, 385)


def nomenclature(raw: bytes) -> list[str]:
    """64/21, Prilog 1: the table of six columns (code and name of the area, of the field, of the discipline), one
    paragraph per code, each area before its fields and each field before its disciplines. The part of a name that a page
    break carries to the next page has no code beside it and is joined to the name."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader)
    out, last, header = [], {}, None
    for page in list(reader.pages)[3:]:
        cells, _ = page_cells(reader, interpreter, page)
        if header is None:
            header = [c[4] for c in cells[:3]]
            cells = cells[3:]
        for top, left, _, _, text in cells:
            for codes, names in (AREA_X, FIELD_X, DISCIPLINE_X):
                if abs(left - names) > 2:
                    continue
                code = [c[4] for c in cells if abs(c[1] - codes) <= 2 and abs(c[0] - top) <= 1]
                if code:
                    last[names] = len(out)
                    out.append(f"{code[0]} | {text}")
                else:
                    out[last[names]] += " " + text
    codes = [p.split(" | ")[0] for p in out]
    parents = [c for c in codes if len(c) > 1 and (c[:1] if len(c) == 2 else c[:2]) not in codes]
    if len(set(codes)) != len(codes) or parents:
        raise SystemExit(f"{AREAS}: codes printed twice or without their field: {parents}")
    return [" | ".join(header)] + out


def add_annexes(act: dict) -> None:
    """The entries of act["annexes"] after the articles: {"entry", "pages", "heading",
    "left_out": the lines the heading stands for, "layout": printed lines and the same words in their reading order}."""
    base = lb.folder(act)
    raw = (base / "raw" / "source.pdf").read_bytes()
    rhe.check_hash(base / "raw" / "source.pdf", act["sha256"])
    with (base / "articles.jsonl").open("a", encoding="utf8") as f:
        for spec in act["annexes"]:
            if act["slug"] == AREAS:
                paragraphs, heading = nomenclature(raw), spec["heading"]
            else:
                paragraphs = [spaced(p) if act["slug"] == RECORDS else p for p in annex_paragraphs(raw, *spec["pages"])]
                for old, new in spec.get("layout", []):
                    at = [i for i in range(len(paragraphs)) if paragraphs[i:i + len(old)] == old]
                    if len(at) != 1:
                        raise SystemExit(f"{act['slug']} {spec['entry']}: layout {old!r} found {len(at)} times")
                    if sorted(" ".join(old).split()) != sorted(" ".join(new).replace("|", "").split()):
                        raise SystemExit(f"{act['slug']} {spec['entry']}: layout changes the words {old!r}")
                    paragraphs[at[0]:at[0] + len(old)] = new
                heading = spec["heading"]
                for line in spec["left_out"]:   # the annex's number and the title that is its heading
                    paragraphs.remove(line)
            f.write(json.dumps({"article": spec["entry"], "heading": heading, "paragraphs": paragraphs},
                               ensure_ascii=False) + "\n")


def set_validity(act: dict) -> None:
    path = lb.folder(act) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["validity"] = dict(rhe.dates(act["in_force"], f"čl. {meta['articles']}", FINAL),
                            ends={"unrepealed": SEARCHED + " list no act repealing it"}, issue="MH-3166")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def bylaw(slug: str, title: str, issue: str, date: str, in_force: str, law: str, file: str, sha256: str, start: str,
          end: str, notes: list[str], annexes: list[dict], **extra) -> dict:
    return {"jurisdiction": "rs", "slug": slug, "title": title, "gazette": f"Službeni glasnik Republike Srpske {issue}",
            "law": f"{LAW} {law}", "url": UBN + urllib.parse.quote(file), "sha256": sha256, "start": start, "end": end,
            "published": {"issue": issue, "date": date, "source": TOC}, "in_force": in_force, "annexes": annexes,
            "post": [add_annexes, set_validity],
            "notes": [
                f"Bylaw of the RS Minister for Scientific-Technological Development, Higher Education and Information Society "
                f"under {LAW} {law}. " + notes[0],
                f"Text: the Ministry's own copy (a cover page, the act, its number and date, its annexes) as posted by the "
                f"University of Bijeljina on its page 'Законски оквир' ({PAGE}, file '{file}', read 2027-01-01), with a "
                f"Cyrillic text layer (pdf_text.py). It is not a gazette page, and no gazette page was found (the gazette "
                f"needs a login), so the text was not checked against the gazette. The cover page is left out.",
                *notes[1:],
                "Amendments: " + SEARCHED + " list this act and no act amending or repealing it."], **extra}


DECLARATION = (["Лице овлашћено за заступање на", "Мјесто:", "високошколској установи", "Датум:"],
               ["Мјесто:", "Датум:", "Лице овлашћено за заступање на високошколској установи"])


def study(entry: str, pages: tuple[int, int], heading: str) -> dict:
    """An annex of 102/21, a form for the study on the justification (елаборат)."""
    return {"entry": entry, "pages": pages, "heading": heading, "left_out": [entry.replace("Prilog", "ПРИЛОГ"), heading],
            "layout": [DECLARATION]}


def request(number: int, page: int, form: str, title: list[str], subject: str) -> dict:
    """An annex of 71/21, a request to the Register on one page."""
    return {"entry": f"Prilog {number}", "pages": (page, page), "heading": f"Образац {form}. {' '.join(title)}",
            "left_out": [f"ПРИЛОГ {number}.", f"Образац {form}.", *title],
            "layout": [(["Редни", f"Подаци о {subject}", "број"], [f"Редни број | Подаци о {subject}"])]}


def book(number: int, pages: tuple[int, int], heading: str) -> dict:
    """An annex of 88/21, the pages of a register book; its cover lines stay paragraphs."""
    return {"entry": f"Prilog {number}", "pages": pages, "heading": heading, "left_out": [f"ПРИЛОГ {number}"]}


INSTITUTION, PROGRAMME = "високошколској установи", "студијском програму"
ACTS = [
    bylaw(AREAS, "Правилник о областима образовања", "64/21", "2021-07-09", "2021-07-17", "čl. 31 st. 4",
          "1.Pravilnik_o_oblastima_obrazovanja.pdf", "6b750c3f5d08664313297e3ea00e406a91ff517e0ec0f1e8c0dd17515cec24d4",
          "На основу члана 31. став 4.", "Број: 19.040/020-1601/21",
          ["Adopted on 24 June 2021 (број 19.040/020-1601/21); in force 17. 7. 2021 (čl. 7). It repealed the rulebook of the "
           "same title, 70/14 and 104/17 (čl. 6).",
           "Prilog 1 (the nomenclature of čl. 4) is a table of six columns: code and name of the area of education, of the "
           "field, of the discipline, with merged cells for areas and fields. It is written here one code to a paragraph, 'code "
           "| name', each area (one digit) before its fields (two digits) and each field before its disciplines (three or "
           "four digits), after the header row. Three names a page break cuts (3, 431, 719) are joined.",
           "Kept as published: 'обазовања' (čl. 4), 'технолигија' (code 5; čl. 2 has 'технологија'), 'едикација' (code 7114), "
           "'комуникологија' (code 3113)."],
          [{"entry": "Prilog 1", "heading": "НОМЕНКЛАТУРА ПОЉА ОБРАЗОВАЊА И ДИСЦИПЛИНА ОБРАЗОВАЊА УНУТАР ОБЛАСТИ ОБРАЗОВАЊА"}]),
    bylaw(REGISTER, "Правилник о садржају, начину и поступку уписа у Регистар високошколских установа", "71/21", "2021-08-04",
          "2021-08-12", "čl. 39 st. 3", "3.Pravilnik_o_sadržaju_načinu_i_postupku_upisa_u_registar_visokoškolskih_ustanova.pdf",
          "af93bb6a5a81446e1e8e0e531a8bb9ae5f2fee0c81d50dbf61867d0513118a2e", "На основу члана 39. став 3.",
          "Број: 19.040/020-1602/21",
          ["Adopted on 23 July 2021 (број 19.040/020-1602/21); in force 12. 8. 2021 (čl. 18). It repealed the rulebook on the "
           "Register of higher education institutions and the Register of teachers and associates, 120/12 and 52/15 (čl. 17).",
           ANNEXES + "Prilog 1 to 4 are the request forms (Образац 1, 2, 1.1 and 2.1) of čl. 12.",
           "Kept as published: čl. 7 st. 2 and čl. 11 st. 2 still speak of teachers and associates and their Register, which the "
           "repealed rulebook governed and this one does not; čl. 11 st. 2 refers to the data of 'чл. 5, 10, 11. и 12'."],
          [request(1, 6, "1", ["ЗАХТЈЕВ ЗА УПИС У", "РЕГИСТАР ВИСОКОШКОЛСКИХ УСТАНОВА"], INSTITUTION),
           request(2, 7, "2", ["ЗАХТЈЕВ ЗА УПИС СТУДИЈСКИХ ПРОГРАМА У", "РЕГИСТАР ВИСОКОШКОЛСКИХ УСТАНОВА"], PROGRAMME),
           request(3, 8, "1.1", ["ЗАХТЈЕВ ЗА УПИС ПРОМЈЕНE ПОДАТАКА У", "РЕГИСТРУ ВИСОКОШКОЛСКИХ УСТАНОВА"], INSTITUTION),
           request(4, 9, "2.1", ["ЗАХТЈЕВ ЗА УПИС ПРОМЈЕНЕ ПОДАТАКА", "У РЕГИСТРУ ВИСОКОШКОЛСКИХ УСТАНОВА"], PROGRAMME)]),
    bylaw(RECORDS, "Правилник о садржају и начину вођења евиденција које води високошколска установа", "88/21", "2021-10-06",
          "2021-10-14", "čl. 112 st. 4", "6.Pravilnik_o_sadražaju_i_načinu_vođenja_evidencija_koje_vode_visokoškolske_ustanove.pdf",
          "3b72516142a369073b05e6d3ce960296f9c57359197a7faae14dca61c4aa3596", "На основу члана 112. став 4.",
          "Број: 19.040/020-2287-3/21",
          ["Adopted on 22 September 2021 (број 19.040/020-2287-3/21); in force 14. 10. 2021 (čl. 13). It repealed the "
           "rulebook of the same title, 79/11 and 48/14 (čl. 12).",
           "Spacing: the copy leaves out the space between many words ('сесадржај', 'правилниказа студијскепрограме'), after "
           "commas and after item labels ('3)опште'), and prints some items on the line of the one before. The spaces are "
           "added and each item is set on a line of its own (rs_ministry_higher_education_bylaws.spaced, records_lines), which checks "
           "that nothing but spaces changes.",
           ANNEXES + "Prilog 1 to 5 are the pages of the student registers of the three cycles (čl. 6 to 8), of the record of "
           "diplomas issued (čl. 10) and of the record of recognised foreign documents (čl. 11).",
           "Kept as published: 'свеске свеске' (čl. 7 st. 1, čl. 8 st. 1), 'годину студију' (čl. 6 st. 5 tač. 8), 'научна, "
           "односно умјетничка област' in a list of accusatives (čl. 8 st. 4 tač. 5). The enacting sentence cites čl. 82 st. 2 "
           "of the Zakon o republičkoj upravi 115/18 where the Minister's other rulebooks of 2021 cite čl. 76 st. 2."],
          [book(1, (7, 11), "МАТИЧНА КЊИГА СТУДЕНАТА за академске/струковне* студије првог циклуса"),
           book(2, (12, 15), "МАТИЧНА КЊИГА СТУДЕНАТА за академске/струковне* студије другог циклуса"),
           book(3, (16, 19), "МАТИЧНА КЊИГА СТУДЕНАТА за академске студије трећег циклуса"),
           book(4, (20, 21), "ЕВИДЕНЦИЈА О ИЗДАТИМ ДИПЛОМАМА И ДОДАЦИМА ДИПЛОМА"),
           book(5, (22, 24), "ЕВИДЕНЦИЈА О ПРИЗНАТИМ СТРАНИМ ВИСОКОШКОЛСКИМ ИСПРАВАМА РАДИ НАСТАВКА ОБРАЗОВАЊА")],
          reader=records_lines),
    bylaw(LICENCE, "Правилник о поступку утврђивања испуњености услова за обављање дјелатности високог образовања", "102/21",
          "2021-11-11", "2021-11-19", "čl. 35 st. 6",
          "2.Pravilnik_o_postupku_utvrđivanja_ispunjenosti_uslova_za_obavljanje_djelatnosti_visokog_obrazovanja.pdf",
          "a4739a714ba52230f0c7b096230163706e5231b0a997d5a2d9a2a43a1ed26bc2", "На основу члана 35. став 6.",
          "Број: 19.040/020-2290/21",
          ["Adopted on 19 October 2021 (број 19.040/020-2290/21); in force 19. 11. 2021 (čl. 7). It names no earlier rulebook "
           "it repeals.",
           ANNEXES + "Prilog 1 and 2 are the forms of the study on the justification (елаборат) of čl. 2 st. 3 and čl. 6 st. 3, "
           "with the applicant's declaration (čl. 2 st. 4); their footnotes follow the text of the page they are on, marks "
           "written as superscript figures.",
           "Kept as published: 'студијског програм' and 'замљама' in the annexes."],
          [study("Prilog 1", (9, 16), "Образац елабората о оправданости оснивања високошколске установе"),
           study("Prilog 2", (17, 23), "Образац елабората о оправданости извођења новог студијског програма")],
          corrections=[("техничкотехнолошке", "техничко-технолошке",
                        "čl. 2 st. 2: the compound is broken at a line end, where pdf_text.py drops the hyphen; čl. 6 st. 2 "
                        "prints 'техничко-технолошке'")]),
]
