#!/usr/bin/env python3
"""Ingests the rulebooks of the RS Minister of Justice under the law on the confiscation of property derived from crime
(Službeni glasnik Republike Srpske 65/18): on the identity card (100/18), on the record and the registers (21/19) and on
the management of confiscated property (91/20) (MH-2893).

  python3 scripts/corpus/rs_confiscated_property_bylaws.py [--offline] [--only SLUG]

All three are in the media library of the Agency that manages confiscated property (auoirs.net), not on its page of bylaws.
100/18 and 91/20 are gazette issues with a Cyrillic text layer. 21/19 is an XPS copy of the gazette's pages 15 to 22 whose Cyrillic
letters are outlines: xps_text.py reads them with a table of its glyph shapes (outline_glyphs/), and a shape without a label stops
the run. The build is procurement.py's (build_act). Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import xps_text  # noqa: E402
from rs_confiscation_corruption import HEADER, cyrillic as cyrillic_words  # noqa: E402

UPLOADS = "https://auoirs.net/wp-content/uploads/"
TABLE = HERE / "outline_glyphs" / "rs-pravilnik-o-zapisniku-i-evidencijama-21-19.json"
PARENT = "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela (corpus/rs/zakon-o-oduzimanju-imovine-koja-je-proistekla-izvrsenjem-krivicnog-djela)"
LISTS = ("The gazette's act lists 2018-2026 (online.slglasnik.org, gazette_toc.py, 2026-12-29, to issue 124/2026) show no act amending or repealing it. Issues "
         "whose list was not conclusive: 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: 74, 104.")
SPACED = re.compile(r"д о н о с и$|^П РА В И Л Н И К$")   # words set with wide letter spacing
FORM = re.compile(r"Образац (\d+) – ")


def cyrillic(line: str) -> str:
    """Also the words 'о' and 'а' typed as Latin letters ('У евиденцију o трајно одузетој', ', a ради уписа')."""
    return re.sub(r"(?<!\S)[oa](?= [Ѐ-ӿ])", lambda m: {"o": "о", "a": "а"}[m[0]], cyrillic_words(line))


def gazette_lines(raw: bytes, number: str, signature: str, joins: tuple = ()) -> list[str]:
    """The lines of one act of a gazette issue with a text layer, from its preamble under `number` to its signature.
    joins: openings of lines that continue the line above although they do not start with a small letter."""
    lines = [HEADER.sub("", line) for line in labour_bylaws.text_lines({}, raw)]
    start = lines.index(number) + 1
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(signature))
    out: list[str] = []
    used = set()
    for line in map(cyrillic, lines[start:end]):
        opening = next((j for j in joins if line.startswith(j)), None)
        if out and re.search(r"[^\W\d_]-$", out[-1]) and (opening or re.match("[а-яђјљњћџ]", line)):
            out[-1] = out[-1][:-1] + line   # a word divided over a column's end
        elif opening:
            out[-1] += " " + line
        else:
            out.append(line)
        used.add(opening)
    if set(joins) - used:
        raise SystemExit(f"{number}: no line opens with {sorted(set(joins) - used)}")
    return labour_bylaws.join_continuations(out)[0]


def body(raw: bytes) -> list[str]:
    """21/19: paragraphs, list items and headings of the act, from its preamble to its signature. A line set 18 units in starts a
    paragraph or an item, a centred one is a heading, any other continues the text above."""
    out: list[str] = []
    before = ""
    started = False
    for number, items in enumerate(xps_text.read(raw, TABLE)[:6], start=1):
        for column in xps_text.columns([g for g in items if g["y1"] > 105 and not (number == 6 and g["y1"] > 600)]):
            lines = xps_text.lines(column)
            left = min(line["x0"] for line in lines)
            for line in lines:
                if line["text"].startswith("Број: 08.020/020-3694/18"):
                    return out
                if not started:   # another act's form stands above
                    started = line["text"] == "383"
                    continue
                indent = line["x0"] - left
                kind = "text" if indent < 1.5 else "start" if abs(indent - 17.8) < 1.2 else "heading"
                text = SPACED.sub(lambda m: m[0].replace(" ", ""), cyrillic(line["text"]))
                if kind == "start" or kind == "heading" and (before != "heading" or re.match(r"Члан \d", text) or out[-1] == "ПРАВИЛНИК"
                                                              or re.match(r"Члан \d", out[-1]) or out[-1].isupper() != text.isupper()):
                    out.append(text)
                else:
                    out[-1] = xps_text.join([out[-1], text])
                before = kind
    raise SystemExit("21/19: no signature")


def forms(raw: bytes) -> list[str]:
    """21/19: the thirteen forms, each its title and, per numbered column of the table, the column's heading."""
    out = []
    for number, items in list(enumerate(xps_text.read(raw, TABLE), start=1))[5:]:
        items = [g for g in items if g["y1"] > (625 if number == 6 else 105)]
        # the text layer's lines cannot hold a table's cells: titles and the rows of column numbers first
        titles = [y for y in sorted({round(g["y1"], 1) for g in items if g["ch"] == "О"})
                  if any(FORM.match(line["text"]) for line in near(items, y))]
        for i, y in enumerate(titles):
            title = next(line["text"] for line in near(items, y) if FORM.match(line["text"]))
            below = [g for g in items if y + 5 < g["y0"] and g["y1"] < (titles[i + 1] - 10 if i + 1 < len(titles) else 2000) and g["ch"] != " "]
            last = max(g["y1"] for g in below if g["ch"].isdigit())
            numbers = [g for g in below if g["y1"] > last - 4 and g["y0"] > last - 12]
            cells = [g for g in below if g["y1"] < last - 10]
            groups: list[list[dict]] = []
            spaces = [g for g in items if g["ch"] == " " and y + 5 < g["y0"] and g["y1"] < last - 10]
            for g in sorted(cells + spaces, key=lambda g: g["x0"]):   # a column's cell keeps clear of the next one's
                if groups and g["x0"] - max(h["x1"] for h in groups[-1]) < 2.5:
                    groups[-1].append(g)
                else:
                    groups.append([g])
            groups = [group for group in groups if any(g["ch"] != " " for g in group)]
            count = int(re.findall(r"\d+", "".join(g["ch"] for g in sorted(numbers, key=lambda g: g["x0"])).replace(".", " "))[-1])
            if count != len(groups):
                raise SystemExit(f"{title}: {count} numbered columns, {len(groups)} headings")
            heads = [cyrillic(xps_text.join([line["text"] for line in xps_text.lines(group)])) for group in groups]
            out.append("\n".join([title] + [f"{n}. {head}" for n, head in enumerate(heads, start=1)]))
    if [int(FORM.match(f)[1]) for f in out] != list(range(1, 14)):
        raise SystemExit(f"21/19: forms {[f.splitlines()[0] for f in out]}")
    return out


def near(items: list[dict], y: float) -> list[dict]:
    return xps_text.lines([g for g in items if abs(g["y1"] - y) < 4])


def add_forms(act: dict, articles: list[dict]) -> list[str]:
    raw = (procurement.folder(act) / "raw" / "source.html").read_bytes()   # labour_bylaws.source names what is no .pdf so
    articles.append({"article": "Prilog 1", "heading": "ПРИЛОГ", "paragraphs": forms(raw)})
    return ["The annex ('ПРИЛОГ', printed without a number) is the entry 'Prilog 1': one paragraph per form (Образац 1 to 13), its title and the "
            "headings of the table's columns under the numbers printed below them. The tables are otherwise empty."]


def add_register(act: dict, articles: list[dict]) -> list[str]:
    articles.append({"article": "Prilog 3", "heading": "РЕГИСТАР ЛЕГИТИМАЦИЈА У АГЕНЦИЈИ ЗА УПРАВЉАЊЕ ОДУЗЕТОМ ИМОВИНОМ", "paragraphs": [
        "Редни број регистра", "Датум издавања", "Презиме и име запосленог у Агенцији којем је издата легитимација",
        "Радно мјесто на које је распоређен", "Датум враћања легитимације", "Подаци о оглашавању легитимације неважећом",
        "Подаци комисије о уништењу легитимације", "НАПОМЕНЕ"]})
    return ["Annexes 1 and 2 are drawings of the card and its case, without text of their own in the source's text layer: left out. Annex 3 (the form of the "
            "register) is the entry 'Prilog 3', one paragraph per column heading."]


def act(slug: str, title: str, issue: str, date: str, url: str, reader, articles_from: str, notes: list[str], **more) -> dict:
    return {"jurisdiction": "rs", "rank": "bylaw", "slug": slug, "title": title, "gazette": f"Službeni glasnik Republike Srpske {issue}",
            "published": {"issue": issue, "date": date, "source": f"act list of Službeni glasnik Republike Srpske {issue} on online.slglasnik.org "
                          "(gazette_toc.py, MH-2893)"},
            "url": UPLOADS + url, "reader": reader, "start": articles_from, "end": None, "amendments": [], "notes": notes + [LISTS], **more}


ACTS = [
    act("pravilnik-o-sadrzaju-i-izgledu-legitimacije-za-zaposlene-u-agenciji-za-upravljanje-oduzetom-imovinom",
        "Pravilnik o sadržaju i izgledu legitimacije za zaposlene u Agenciji za upravljanje oduzetom imovinom", "100/18", "2018-10-30",
        "2020/03/broj-100.pdf", lambda raw: gazette_lines(raw, "1924", "Број: 08.040/020-2532/18", ("СКА”", "УПРАВЉАЊЕ ОДУЗЕТОМ ИМОВИНОМ”", "“Име”", "ПРАВДЕ, АГЕНЦИЈА", "ИМОВИНОМ” и")),
        "На основу члана 7.", [
            f"Issued by the Minister of Justice on the Agency's proposal under čl. 7 st. 4 of the {PARENT}, on 17 October 2018 (Broj: 08.040/020-2532/18); in "
            "force on the eighth day after publication (čl. 10).",
            "Source: the gazette issue 100/18, a PDF with a Cyrillic text layer in the media library of the Agency for the Management of Confiscated Property "
            "(auoirs.net).",
            "Latin letters typed among Cyrillic ones are written as the Cyrillic letters they stand for."],
        layout={"preamble_start": "На основу"}, fix=add_register),
    act("pravilnik-o-sadrzini-i-nacinu-sacinjavanja-zapisnika-i-sadrzini-i-nacinu-vodjenja-evidencija-o-poslovima-agencije-za-upravljanje-oduzetom-imovinom",
        "Pravilnik o sadržini i načinu sačinjavanja zapisnika i sadržini i načinu vođenja evidencija o poslovima Agencije za upravljanje oduzetom imovinom",
        "21/19", "2019-03-14", "2021/06/Pravilnik.xps", body, "На основу члана 50.", [
            f"Issued by the Minister of Justice on the Agency's proposal under čl. 50 st. 2 of the {PARENT}, on 18 February 2019 (Broj: 08.020/020-3694/18); in "
            "force on the eighth day after publication (čl. 21). It repealed the rulebook on the same subject 101/10 (čl. 20).",
            "Source: pages 15 to 22 of the gazette issue 21/19 as an XPS file in the media library of the Agency for the Management of Confiscated Property "
            "(auoirs.net; two PDF copies made from it stand beside it). Digits, punctuation and spaces are text; the Cyrillic letters are outlines, read by "
            "scripts/corpus/xps_text.py with a table of the file's glyph shapes, each labelled from a drawing.",
            "Kept as printed: 'у хуманитарне срхе' (čl. 4 st. 1 tač. 10), 'Евиденција о привременој одузетој имовини' (čl. 4 st. 2, čl. 12 st. 3), 'о трајној "
            "одузетој имовини' (čl. 5 st. 2), 'кривичним дјелима' (čl. 9 st. 2; 'дјелом' elsewhere), 'подаци и престанку мјере' and 'број и датим одлуке' "
            "(čl. 14 st. 2 tač. 10), 'налазе се Прилогу Правилника' (čl. 19), 'имовном' (čl. 20). Blanks to fill in (čl. 18 st. 2) are '_____'.",
            "Latin letters typed among Cyrillic ones are written as the Cyrillic letters they stand for."],
        layout={"preamble_start": "На основу", "title_above": True}, fix=add_forms),
    act("pravilnik-o-nacinu-obavljanja-poslova-upravljanja-oduzetom-imovinom",
        "Pravilnik o načinu obavljanja poslova upravljanja oduzetom imovinom", "91/20", "2020-09-16",
        "2020/09/%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA-%D0%BE-%D0%BD%D0%B0%D1%87%D0%B8%D0%BD%D1%83-%D0%BE%D0%B1%D0%B0%D0%B2%D1%99%D0%B0%D1%9A%D0%B0-"
        "%D0%BF%D0%BE%D1%81%D0%BB%D0%BE%D0%B2%D0%B0-%D1%83%D0%BF%D1%80%D0%B0%D0%B2%D1%99%D0%B0%D1%9A%D0%B0-%D0%BE%D0%B4%D1%83%D0%B7%D0%B5%D1%82%D0%BE%D0%BC-"
        "%D0%B8%D0%BC%D0%BE%D0%B2%D0%B8%D0%BD%D0%BE%D0%BC.pdf",
        lambda raw: gazette_lines(raw, "1773", "Број: 08.020/020-3668/18", ("Закона о републичкој управи", "“НЕ ОТВАРАТИ", "РЕДНИ БРОЈ __”", "1, 2. и 4. овог правилника.")),
        "На основу члана 49.", [
            f"Issued by the Minister of Justice on the Agency's proposal under čl. 49 st. 4 of the {PARENT}, on 27 August 2020 (Broj: 08.020/020-3668/18; the "
            "preamble prints 'августа 2020. године' without the day); in force on the eighth day after publication (čl. 122).",
            "Source: the gazette issue 91/20, a PDF with a Cyrillic text layer in the media library of the Agency for the Management of Confiscated Property "
            "(auoirs.net).",
            "Kept as printed: čl. 79 numbers no st. 6 (its last paragraph is '(7)'); čl. 68 st. 3 cites 'става 3. овог члана' and čl. 120 st. 6 'става 6. овог "
            "члана', each itself; 'привремно' (čl. 94, čl. 97 st. 8), no full stop at the end of čl. 97 st. 8; 'рјешења од привременом одузимању' (čl. 119 st. 1 tač. 1); 'рока "
            "тајања' (čl. 29 st. 5 tač. 3); 'и на име јемства' twice (čl. 121 st. 1).",
            "Latin letters typed among Cyrillic ones are written as the Cyrillic letters they stand for."],
        layout={"preamble_start": "На основу"}),
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS])
    args = parser.parse_args()
    for a in ACTS:
        if args.only in (None, a["slug"]):
            procurement.build_act(a, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
