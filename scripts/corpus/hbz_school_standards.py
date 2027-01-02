#!/usr/bin/env python3
"""Ingests the school standards of Kanton 10: the pedagogical standard of primary schools, the rulebooks on teachers' weekly
workload and on the number of pupils in a class (MH-3194), the rulebooks on the qualifications of school staff (MH-3510).

  python3 scripts/corpus/hbz_school_standards.py [--offline] [--only SLUG] [--dump]

The gazette issues of the free archive, all with a text layer. Half of these acts are tables, which the layer gives cell by cell,
so each act has a transcription in scripts/corpus/transcribed/ made from the layer and read against the page images:
  # title, ## title, …   division, section, and sections inside it
  Članak N.              article
  a line                 opens a paragraph (or a titled table)
  two spaces and a line  the next line of that paragraph: a list item or a table row, cells divided by " | "
check_words() then compares the transcription with the pages: every letter and digit, in the same order, article by article; in the
articles named in "cells" the layer runs across the cells of a table, so there the same letters and digits in any order.
The amending acts ("amendments": the first and last page in the issue and the line its title starts with) are applied by amend.py;
the words each edit adds are looked up on the pages.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import hbz_employment as hbz  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from hbz_school_standards_notes import NOTES  # noqa: E402

ARCHIVE = "https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/"
ISSUES = {
    "9/02": {"url": ARCHIVE + "2002/NN_09_2002.pdf", "date": "2002-10-22",
             "dated_by": "the running header, '22. listopada 2002.' and 'Broj 9'",
             "sha256": "6ff76b3258288e085f43d6af45275e85cac49dd62ffa7252bb73a01619268144"},
    "12/03": {"url": ARCHIVE + "2003/NN_12_2003.pdf", "date": "2003-11-06",
              "dated_by": "the running header, '06. studenog 2003.' and 'Broj 12'",
              "sha256": "416384de73ebde03e094c254f24fee12b3cdda1af7cb04b53a418d6080c410a1"},
    "7/06": {"url": ARCHIVE + "2006/NN_07_2006.pdf", "date": "2006-08-02",
             "dated_by": "the running header, '2. kolovoza 2006.' and 'Broj 7'",
             "sha256": "84b4695d7b752e277e71ffe781ce85a88fe463b56df125854936f3e103922022"},
    "1/12": {"url": ARCHIVE + "2012/BROJ%201%202012.pdf", "date": "2012-03-07",
             "dated_by": "the title page, 'BROJ 1' and '07. OŽUJKA 2012.'",
             "sha256": "4c30a4dc4d604595802837deaea5df343b9f0a4c57292d531d0a3111723ddf28"},
    "3/12": {"url": ARCHIVE + "2012/BROJ_3_2012.pdf", "date": "2012-06-14",
             "dated_by": "the title page, 'BROJ 3' and '14. LIPNJA 2012.'",
             "sha256": "4ec1de1d4d2aee15a066275cae8c240a4372a975eec6f245f5a8e7d00d1c6c32"},
    "1/14": {"url": ARCHIVE + "2014/BROJ_1_2014.pdf", "date": "2014-01-13",
             "dated_by": "the title page, 'BROJ 1' and '13. SIJEČNJA 2014.'",
             "sha256": "6cb0261335ce397cdf35a80c56c80b348a3b14da6797ca393546f463c26a5370"},
    "6/19": {"url": ARCHIVE + "2019/Narodne%20novine%20broj%206%20.pdf", "date": "2019-09-02",
             "dated_by": "the title page, 'BROJ 6' and '2. rujna 2019.'",
             "sha256": "a3a37a72bab4f509f8cc34c6e54fc4f2d376445129031e803c8d1d8961636c79"},
    "2/20": {"url": ARCHIVE + "2020/Narodne%20novine%20br%202.pdf", "date": "2020-04-15",
             "dated_by": "the title page, 'BROJ 2' and '15. travnja 2020.'",
             "sha256": "4cb3b08be719945ef7a0270794b27466b046ca947a42f1e5dd0b5d158f944f4a"},
    "5/20": {"url": ARCHIVE + "2020/Narodne%20novine%20br%205.pdf", "date": "2020-08-10",
             "dated_by": "the title page, 'BROJ 5' and '10. kolovoza 2020.'",
             "sha256": "a4a13b1c2bd32c06762d8b30db5ff6e2fd7a9d68082c8f768ada2cfb85a308ad"},
    "5/21": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2022/05/Narodne-novine-broj-5.pdf", "date": "2021-07-26",
             "dated_by": "the title page, 'BROJ 5' and '26. srpanj 2021.'; the running header misprints 'Broj 4'",
             "sha256": "ed4b8bc70543e91ea037b9edf0a2994d262d2ebb1dfceaaed6504e3307da467b"},
    "1/24": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2024/01/narodne-novine-1.pdf", "date": "2024-01-23",
             "dated_by": "the running header, '23. siječnja 2024.' and 'Broj 1'",
             "sha256": "ddb3988c3e488225e001a010ec33a1a17b6bb0b785af1eb99a5aa1ac1aea8698"},
}
NORM = ("Pravilnik o normi neposrednog odgojno-obrazovnog rada po nastavnim predmetima i načinu utvrđivanja broja izvršitelja na "
        "odgojno-obrazovnim poslovima u osnovnoj školi")
# "pages": the act's pages in the file; "start": the act's title on them, after which the first division or article begins
ACTS = {
    "odluka-o-pedagoskim-standardima-osnovnog-skolstva": {
        "title": "Odluka o pedagoškim standardima osnovnog školstva u Hercegbosanskoj županiji", "issue": "9/02", "pages": (3, 9),
        "start": "o pedagoškim standardima osnovnog školstva u", "by_position": True,
        "numbers": [*range(1, 13), *range(14, 35)], "text": "canton-10-odluka-o-pedagoskim-standardima-9-02.txt"},
    "pravilnik-o-normi-neposrednog-odgojno-obrazovnog-rada-u-osnovnoj-skoli": {
        "title": NORM, "issue": "7/06", "pages": (18, 24), "start": "o normi neposrednog odgojno-obrazovnog rada",
        "by_position": True, "numbers": range(1, 18), "cells": [9, 13], "amendments": {"1/24": (76, 77, "PRAVILNIK O IZMJENI")},
        "text": "canton-10-pravilnik-o-normi-osnovna-skola-7-06.txt"},
    "pravilnik-o-normi-neposrednog-odgojno-obrazovnog-rada-u-osnovnoj-skoli-12-03": {
        "title": NORM, "issue": "12/03", "pages": (14, 17), "start": "o normi neposrednog odgojno-obrazovnog",
        "by_position": True, "numbers": range(1, 20), "cells": [9], "text": "canton-10-pravilnik-o-normi-osnovna-skola-12-03.txt"},
    "pravilnik-o-normi-rada-nastavnika-i-drugih-djelatnika-u-srednjoskolskoj-ustanovi": {
        "title": "Pravilnik o normi rada nastavnika i drugih djelatnika u srednjoškolskoj ustanovi", "issue": "7/06",
        "pages": (24, 29), "start": "o normi rada nastavnika i drugih djelatnika u", "by_position": True, "numbers": range(1, 21),
        "cells": [3], "text": "canton-10-pravilnik-o-normi-srednja-skola-7-06.txt"},
    "pravilnik-o-broju-ucenika-u-razrednom-odjelu-u-srednjim-skolama": {
        "title": "Pravilnik o broju učenika u razrednom odjelu u srednjim školama", "issue": "5/21", "pages": (57, 59),
        "start": "o broju učenika u razrednom odjelu u srednjim", "numbers": range(1, 14),
        # a Word object inserted on p. 322: of its text only the table of čl. 4 is visible
        "hidden": ("Na temelju članka 51. Zakona o upravi", "nastavni planovi i programi.", "4", "19 učenika"),
        "text": "canton-10-pravilnik-o-broju-ucenika-srednja-skola-5-21.txt"},
    "pravilnik-o-broju-ucenika-u-razrednom-odjelu-u-osnovnoj-skoli": {
        "title": "Pravilnik o broju učenika u razrednom odjelu u osnovnoj školi", "issue": "5/21", "pages": (59, 60),
        "start": "o broju učenika u razrednom odjelu u", "numbers": range(1, 11),
        # the same on p. 324: the table of čl. 6
        "hidden": ("učenika se ne smanjuje.", 'novinama Hercegbosanske županije".', "6", "19 učenika"),
        "text": "canton-10-pravilnik-o-broju-ucenika-osnovna-skola-5-21.txt"},
    "pravilnik-o-strucnoj-i-pedagoskoj-spremi-ucitelja-i-strucnih-suradnika-u-osnovnom-skolstvu": {
        "title": "Pravilnik o stručnoj i pedagoškoj spremi učitelja i stručnih suradnika u osnovnom školstvu", "issue": "1/12",
        "pages": (18, 24), "start": "o stručnoj i pedagoškoj spremi učitelja i", "by_position": True, "numbers": range(1, 13),
        "amendments": {"3/12": (22, 23, "o izmjenama Pravilnika o stručnoj"),
                       "1/14": (131, 135, "o izmjenama i dopunama Pravilnika o stručnoj"),
                       "6/19": (38, 39, "o dopuni Pravilnika o stručnoj i pedagoškoj"),
                       "2/20": (24, 24, "o dopuni Pravilnika o stručnoj i pedagoškoj")},
        "text": "canton-10-pravilnik-o-strucnoj-spremi-osnovna-skola-1-12.txt"},
    "pravilnik-o-strucnoj-spremi-i-pedagosko-psiholoskom-obrazovanju-nastavnika-u-srednjem-skolstvu": {
        "title": "Pravilnik o stručnoj spremi i pedagoško-psihološkom obrazovanju nastavnika u srednjem školstvu", "issue": "1/12",
        "pages": (24, 42), "start": "o stručnoj spremi i pedagoško-psihološkom", "by_position": True, "numbers": range(1, 20),
        "amendments": {"1/14": (130, 131, "o izmjenama i dopunama Pravilnika o stručnoj"),
                       "6/19": (38, 38, "o dopuni Pravilnika o stručnoj spremi i"),
                       "5/20": (6, 6, "o dopuni Pravilnika o stručnoj spremi i")},
        "text": "canton-10-pravilnik-o-strucnoj-spremi-srednja-skola-1-12.txt"},
}
ARTICLE = re.compile(r"^Članak (\d+)\.$")
HEADER = re.compile(r"NARODNE NOVINE|^HERCEGBOSANSKE ŽUPANIJE$|^Str\. ?\d+ ?-|^\d+\. \w+ \d{4}\.(?: godine)?$")
letters = lambda text: re.sub(r"[\W_]+", "", text)  # noqa: E731


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(ISSUES[number]["url"], folder / "raw" / f"NN-{number.replace('/', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[number]["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {ISSUES[number]['sha256']}")
    return raw


def page_text(raw: bytes, pages: tuple[int, int], start: str) -> list[str]:
    """The lines from the act's title to its signature block, left column first."""
    out = []
    for _, _, lines in pdf_text.page_lines(only(raw, pages), skip_white=True):
        lines = [line for line in lines if line.text.strip() and not (line.y > 740 and HEADER.search(line.text.strip()))]
        for right in (False, True):
            out += [hbz.squeeze(line.text) for line in lines if (line.x0 >= 297) == right]
    first = next(i for i, text in enumerate(out) if text.startswith(start))
    last = next(i for i in range(first, len(out)) if out[i] == "Federacija Bosne i Hercegovine")
    return out[first:last - (out[last - 1] == "Bosna i Hercegovina")]


def only(raw: bytes, pages: tuple[int, int]) -> bytes:
    """A file of the act's pages alone: the issues run to hundreds of pages."""
    import io
    from pypdf import PdfReader, PdfWriter
    reader, writer, out = PdfReader(io.BytesIO(raw)), PdfWriter(), io.BytesIO()
    for index in range(pages[0] - 1, pages[1]):
        writer.add_page(reader.pages[index])
    writer.write(out)
    return out.getvalue()


def transcribed(name: str) -> list[dict]:
    articles, titles = [], []
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        article, title = ARTICLE.match(line), re.match(r"^(#+) (.+)$", line)
        if title:
            level = len(title[1])
            titles = titles[:level - 1] + [""] * (level - 1 - len(titles)) + [title[2]]
        elif article:
            entry = {"article": f"čl. {article[1]}"}
            if titles:
                entry["part"] = titles[0]
            if titles[1:]:
                entry["section"] = " / ".join(titles[1:])
            articles.append({**entry, "paragraphs": []})
        elif line.startswith("  "):
            articles[-1]["paragraphs"][-1] += "\n" + line[2:]
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def check_words(lines: list[str], act: dict) -> None:
    """Every letter and digit of the act's pages is in the transcription, in the same order, article by article."""
    text = "\n".join(lines)
    if "hidden" in act:
        begin, end, _, table_end = act["hidden"]
        start = text.rindex(begin)
        cut = text.index(end, start) + len(end)
        text = text[:start] + "\n" + text[cut:]
        row = re.search(r" ?Broj učenika u odjelu s\s+teškoćama.*?" + re.escape(table_end), text, re.S)
        table, text = row[0], text[:row.start()] + "\n" + text[row.end():]
    split = lambda body: re.split(r"(?m)^Članak (\d+)\.$", body)  # noqa: E731
    printed = split(text)
    written = split((HERE / "transcribed" / act["text"]).read_text(encoding="utf8"))
    if "hidden" in act:
        index = printed.index(act["hidden"][2]) + 1
        printed[index] += table
        cells = [int(act["hidden"][2])]
    else:
        cells = act.get("cells", [])
    title, head = letters(act["title"].split(" ", 1)[1]).lower(), letters(printed[0]).lower()
    if not head.startswith(title) or head[len(title):] != letters(written[0]).lower():
        raise SystemExit(f"{act['title']}: title {printed[0]!r}")
    if printed[1::2] != written[1::2]:
        raise SystemExit(f"{act['title']}: articles {printed[1::2]} on the pages")
    for number, page, mine in zip(printed[1::2], printed[2::2], written[2::2]):
        page, mine = letters(page), letters(mine)
        if page != mine and not (int(number) in cells and Counter(page) == Counter(mine)):
            at = next((i for i, (a, b) in enumerate(zip(page, mine)) if a != b), min(len(page), len(mine)))
            raise SystemExit(f"{act['title']} čl. {number}: pages {page[at - 20:at + 40]!r}, transcription {mine[at - 20:at + 40]!r}")


def added(edit: dict) -> str:
    """The words of the amending act in an edit: nothing for a deletion."""
    return "".join(edit["paragraphs"]) if "paragraphs" in edit else edit.get("added", edit["new"])


def build(slug: str, offline: bool, dump: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / "canton-10" / slug
    check_words(page_text(fetch(act["issue"], folder, offline), act["pages"], act["start"]), act)
    articles = transcribed(act["text"])
    if [a["article"] for a in articles] != [f"čl. {n}" for n in act["numbers"]]:
        raise SystemExit(f"{act['title']}: articles {[a['article'] for a in articles]}")
    log = []
    if "amendments" in act:
        edits = json.loads((HERE / "amendments" / f"canton-10-{slug}.json").read_text(encoding="utf8"))
        for number, (first, last, start) in act["amendments"].items():
            page = letters("".join(page_text(fetch(number, folder, offline), (first, last), start)))
            for edit in edits:
                if edit["by"].split()[0] == number and letters(added(edit)) not in page:
                    raise SystemExit(f"{edit['by']}: text differs from the page")
        log = amend.apply(articles, edits)
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('section', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        return
    numbers = [act["issue"], *act.get("amendments", {})]
    issue = ISSUES[act["issue"]]
    meta = {
        "title": act["title"], "jurisdiction": "canton-10", "rank": "bylaw",
        "gazette": f"{hbz.GAZETTE_NAME} " + ", ".join(numbers),
        "published": {"issue": act["issue"], "date": issue["date"], "source": f"{issue['url']} ({issue['dated_by']})"},
        "source_urls": [ISSUES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [
            "Source: the free gazette archive of vladahbz.com: "
            + "; ".join(f"{n} of {ISSUES[n]['date']} (SHA-256 {ISSUES[n]['sha256'][:12]}…)" for n in numbers)
            + f". Transcription scripts/corpus/transcribed/{act['text']}, made from the text layer, read against the page images and "
              "compared with the layer letter by letter. Recipe: scripts/corpus/hbz_school_standards.py.",
            *([f"Edits applied ({len(log)}): " + "; ".join(log) + "."] if log else [])],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({key: previous[key] for key in ("norms_partial", "validity") if key in previous})
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {count_articles(articles)} articles; {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
