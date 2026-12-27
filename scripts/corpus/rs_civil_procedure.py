"""Builds the RS Zakon o parničnom postupku (58/03 with 85/03, 74/05, 63/07, 49/09, 61/13, 27/24 and 29/26 applied; MH-2616).

  python3 scripts/corpus/civil_procedure.py --only rs-civil [--offline] [--titles] [--base]

The law and its amending laws to 61/13 are read on the gazette's pages, one PDF posted by the Republic Administration for Geodetic
and Property Affairs (YU Cyrillic font to 49/09, yu_font.py). 27/24 and 29/26 are the National Assembly's adopted texts (Latin),
put in Cyrillic letters here. The edits are in scripts/corpus/amendments/rs-zakon-o-parnicnom-postupku.json. Imported by
civil_procedure.py. Python 3 standard library only (and the vendored pypdf).
"""
import functools
import json
import re

import fetch_act
import labour_bylaws
import procurement
import rs_education
import yu_font

ROMAN = re.compile(r"\b[IVX]*X[IVX]*")   # "Glave XXIXb."
HEADING = re.compile(r"Члан (\d+)\.$")
MASTHEAD = [   # what a page prints around the text: running headers, and an issue's masthead set inside an article
    re.compile(r"\s*\d\d\.\d\d\.\d{4}\. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број \d+ \d+(?= |$)"),
    re.compile(r"\s*(?<!\S)\d+ СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број \d+ \d\d\.\d\d\.\d{4}\."),
    re.compile(r"\s*ЈП Службени гласник Републике Српске, Бања Лука, .*$")]
ISSUES = [("Четвртак, 17. јул 2003. године", "РЕПУБЛИКЕ СРПСКЕ"), ("СЛУЖБЕНИ ГЛАСНИК", "Hypo-Alpe-Adria Bank")]
# The page's layout only: titles set on one line with the text before them, or over two lines.
LINE_FIXES = [
    (" Надлежност у споровима о утврђивању или оспоравању\nочинства или материнства",
     "\nНадлежност у споровима о утврђивању или оспоравању очинства или материнства"),
    (" д) Одређивање мјесне надлежности од стране вишег суда", "\nд) Одређивање мјесне надлежности од стране вишег суда"),
    ("3. Достављање преко овлашћеног правног лица\nили овлашћеног", "3. Достављање преко овлашћеног правног лица или овлашћеног"),
]
LEVELS = [("dio", re.compile(r"Дио ")), ("book", re.compile(r"[АБ]\. ")), ("chapter", re.compile(r"Глава ")),
          ("section", re.compile(r"\d\. [А-ЯЂЈЉЊЋЏ]")), ("letter", re.compile(r"([а-шђјљњћџ]\) |Опште одредбе$)"))]
NAMES = [name for name, _ in LEVELS]


@functools.lru_cache(maxsize=None)
def pdf_lines(raw: bytes) -> tuple[str, ...]:
    out = []
    for text, _ in yu_font.cyrillic_paragraphs(raw):
        for pattern in MASTHEAD:
            text = pattern.sub("", text)
        if text.strip():
            out.append(text.strip())
    for first, last in ISSUES:
        a = next(i for i, x in enumerate(out) if x == first and any(y.startswith(last) for y in out[i:i + 24]))
        b = next(i for i in range(a + 1, len(out)) if out[i].startswith(last))
        if last.startswith("Hypo"):   # the bank's account number follows; then čl. 33a goes on
            out[a - 1] += " " + out[b + 2]
            b += 2
        del out[a:b + 1]
    return tuple(out)


def reader(raw: bytes) -> list[str]:
    if raw[:4] == b"%PDF":
        return list(pdf_lines(raw))
    lines = [x.strip() for x in fetch_act.lines_of(raw, "adopted.zip", "", word_numbering=True) if x.strip()]
    return ["".join(x if ROMAN.fullmatch(x) else rs_education.cyrillic(x) for x in re.split(f"({ROMAN.pattern})", line)) for line in lines]


def is_title(line: str) -> bool:
    return not re.search(r"[.;:,”]$", line) and not re.match(r"(\d+[.)]|-|–) ?[а-шђјљњћџ]", line)


def take_titles(lines: list[str]) -> tuple[list[str], dict[str, dict]]:
    """The lines without the titles, and each article's part, section and heading. A title with no number or letter stands over
    the one article after it (its heading)."""
    out: list[str] = []
    titles: dict[str, dict] = {}
    now: dict[str, str] = {}
    for line in lines:
        found = HEADING.match(line)
        if not found:
            out.append(line)
            continue
        above: list[str] = []
        while out and not HEADING.match(out[-1]) and is_title(out[-1]):
            above.insert(0, out.pop())
        heading, level = "", ""
        for title in above:
            own = next((name for name, pattern in LEVELS if pattern.match(title)), "")
            if own:
                now = {name: value for name, value in now.items() if NAMES.index(name) < NAMES.index(own)}
                now[own] = title
            elif title.upper() == title and level:   # "Глава I" / "ОСНОВНИ ПРИНЦИПИ"
                now[level] += " " + title
                continue
            elif title is above[-1]:
                heading = title
            else:
                raise SystemExit(f"Члан {found.group(1)}.: title of no known level: {title!r}")
            level = own
        entry = {"part": " / ".join(now[name] for name in NAMES[:3] if name in now),
                 "section": " / ".join(now[name] for name in NAMES[3:] if name in now), "heading": heading}
        titles["čl. " + found.group(1)] = {k: v for k, v in entry.items() if v}
        out.append(line)
    return out, titles


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    lines = reader(labour_bylaws.source(act, offline))
    lines = lines[lines.index("Дио први"):]
    lines = lines[:lines.index("Овај закон ступа на снагу 1. августа 2003. године.") + 1]
    page = "\n".join(lines)
    for old, new in LINE_FIXES:
        if page.count(old) != 1:
            raise SystemExit(f"{act['slug']}: {old!r} is {page.count(old)} times in the page")
        page = page.replace(old, new)
    lines, act["titles"] = take_titles(page.split("\n"))
    act["start"] = "(текст закона)"   # a mark of our own
    return [act["start"]] + lines, []


def set_titles(act: dict, articles: list[dict]) -> list[str]:
    for k, article in enumerate(articles):
        if set(article) != {"article", "paragraphs"}:
            raise SystemExit(f"{article['article']}: the splitter read a title: {article}")
        articles[k] = {"article": article["article"], **act["titles"][article["article"]], "paragraphs": article["paragraphs"]}
    return []


def finish(act: dict) -> None:
    """What build_act does not write: paragraphs cited by position, and one address for a file that holds several laws."""
    path = procurement.folder(act) / "meta.json"
    meta = json.loads(path.read_text(encoding="utf8"))
    meta["source_urls"] = list(dict.fromkeys(meta["source_urls"]))
    meta["paragraphs_by_position"] = True
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


PDF = ("https://web.archive.org/web/20230314105602id_/https://www.rgurs.org/uploads/laws/28_1.%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20"
       "%D0%BF%D0%B0%D1%80%D0%BD%D0%B8%D1%87%D0%BD%D0%BE%D0%BC%20%D0%BF%D0%BE%D1%81%D1%82%D1%83%D0%BF%D0%BA%D1%83%20%D1%81%D0%B0%20"
       "%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0.pdf")
ADOPTED = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
PAGE = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
AMENDED = PAGE + "zakon-o-izmjenama-i-dopunama-zakona-o-parnicnom-postupku"
ADDED = PAGE + "zakon-o-dopuni-zakona-o-parnicnom-postupku"
COURT = "https://www.ustavnisud.org/database/pdf/U-101_20.pdf"


def printed(issue: str, cited: str) -> dict:
    """An amending law in the PDF, from its enacting words, which name the issues before it, to its last article."""
    return {"act": issue, "file": issue.replace("/", "-") + ".pdf", "url": PDF, "end": "Овај закон ступа на снагу",
            "start": f"У Закону о парничном поступку (“Службени гласник Републике Српске”, {cited})"}


ACT = {
    "jurisdiction": "rs",
    "slug": "zakon-o-parnicnom-postupku",
    "title": "Закон о парничном поступку",
    "gazette": "Službeni glasnik Republike Srpske 58/03, 85/03, 74/05, 63/07, 49/09, 61/13, 109/21, 27/24, 29/26",
    "url": PDF,
    "published": {"issue": "58/03", "date": "2003-07-17",
                  "source": "the masthead of Službeni glasnik Republike Srpske 58/03 on its gazette page ('Четвртак, 17. јул 2003. године')"},
    "layout": {"line_paragraphs": True},   # the law numbers no paragraph and cites them by position
    "reader": reader,
    "read": read,
    "fix": set_titles,
    "finish": finish,
    "amendments": [
        printed("85/03", "број 58/03"), printed("74/05", "бр. 58/03 и 85/03"), printed("63/07", "бр. 58/03, 85/03 и 74/05"),
        printed("49/09", "бр. 58/03, 85/03, 74/05 и 63/07"), printed("61/13", "бр. 58/03, 85/03, 74/05, 63/07 и 49/09"),
        {"act": "27/24", "file": "27-24.zip", "url": ADOPTED + "lat_zakon_o_izmj_i_dop_zakona_o_parnicnom_postupku_la.zip"},
        {"act": "29/26", "file": "29-26.zip", "url": ADOPTED + "la/lat%20Zakon%20o%20dop%20Zakona%20o%20parnicnom%20postupku.zip"}],
    "also": [AMENDED, ADDED, AMENDED + "-0", AMENDED + "-1", AMENDED + "-2", ADDED + "-0", COURT],
}
