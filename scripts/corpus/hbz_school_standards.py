#!/usr/bin/env python3
"""Ingests the school standards of Kanton 10: the pedagogical standard of primary schools, the rulebooks on teachers' weekly
workload and on the number of pupils in a class (MH-3194), the rulebooks on the qualifications of school staff (MH-3510), the
working-time criteria of primary schools with the programme of extended stay, and two acts of 2026 on hiring (MH-3511).

  python3 scripts/corpus/hbz_school_standards.py [--offline] [--only SLUG] [--dump]

The gazette issues of the free archive, all with a text layer. Half of these acts are tables, which the layer gives cell by cell,
so each act has a transcription in scripts/corpus/transcribed/ made from the layer and read against the page images:
  # title, ## title, …   division, section, and sections inside it
  Članak N.              article; in an act of chapters or points ("chapters") 'IV.', 'UVOD' or 'Obrazloženje' alone on the line
  @ title                the article's heading
  a line                 opens a paragraph (or a titled table)
  two spaces and a line  the next line of that paragraph: a list item or a table row, cells divided by " | "
check_words() then compares the transcription with the pages: every letter and digit, in the same order, article by article; in the
articles named in "cells" the layer runs across the cells of a table, so there the same letters and digits in any order.
The amending acts ("amendments": the first and last page in the issue and the line its title starts with) are applied by amend.py;
the words each edit adds are looked up on the pages. "footnotes" is the number of note marks and notes ('Ibid.') to leave out,
"moved" the lines of a table that stands across both columns (first line, last line, the line they go before).
The acts of 2026 ("scan") are signed scans with no text layer, transcribed by hand ("=== str. N": a page): only the file is checked.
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
    "9/22": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2022/10/narodne-novine-broj-9.pdf", "date": "2022-09-08",
             "dated_by": "the running header, '08. rujna 2022.' and 'Broj 9'",
             "sha256": "0309dc11c4bbaec48b837a3809fad082993ae319741b81963ae3c90dbe2ad9df"},
    "10/24": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2025/01/03-01-narodne-novine-10_compressed.pdf", "date": "2024-12-27",
              "dated_by": "the running header, '27. prosinca 2024.' and 'Broj 10'",
              "sha256": "558e5a95212346dda7ba89534f89353d653e9936393882c56c3cb12b398bf8dd"},
}
SCANS = {
    "06-01-30-2725/26": {"url": "https://www.vladahbz.com/sadrzaj/slike/objave/2026/12/NAPUTAK.pdf", "date": "2026-12-02",
                         "where": "the Ministry's page 'Propisi ministarstva' (vladahbz.com)",
                         "sha256": "0cd8a3b3d38c4f69bec066644918c098916f89de4454d1d13628981cd46dab14"},
    "01-02-63/26": {"url": "https://skupstinahbz.com/wp-content/uploads/2026/12/20261202104017-1.pdf", "date": "2026-11-30",
                    "where": "the Assembly's site (skupstinahbz.com/2026/12/02/zakljucak/)",
                    "sha256": "a9d4917b3e3baea58e9c0dfd111f222d00688b7e9e5ebf548d39b349ee1693a1"},
}
NORM = ("Pravilnik o normi neposrednog odgojno-obrazovnog rada po nastavnim predmetima i načinu utvrđivanja broja izvršitelja na "
        "odgojno-obrazovnim poslovima u osnovnoj školi")
ROMAN = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X", "XI", "XII", "XIII"]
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
    "kriteriji-za-radno-vrijeme-u-osnovnoj-skoli": {
        "title": "Kriteriji za radno vrijeme u osnovnoj školi", "issue": "9/22", "pages": (74, 75), "start": "KRITERIJI ZA RADNO VRIJEME U",
        "numbers": range(1, 10), "amendments": {"10/24": (65, 66, "KRITERIJA ZA RADNO VRIJEME")},
        "text": "canton-10-kriteriji-za-radno-vrijeme-9-22.txt"},
    "program-rada-produzenog-boravka-u-osnovnoj-skoli": {
        "title": "Program rada produženog boravka u osnovnoj školi", "issue": "9/22", "pages": (75, 80),
        "start": "PROGRAM RADA PRODUŽENOG", "chapters": True, "by_position": True, "cells": ["VIII"],
        "numbers": ["Uvod", *ROMAN],
        "footnotes": 4,
        "moved": ("PLAN AKTIVNOSTI (preporučeno vrijeme u", "5%", "IX."),
        "text": "canton-10-program-rada-produzenog-boravka-9-22.txt"},
    "naputak-o-obvezi-provodjenja-postupaka-zaposljavanja-u-osnovnim-i-srednjim-skolama": {
        "title": "Naputak o obvezi provođenja postupaka zapošljavanja u osnovnim i srednjim školama Hercegbosanske županije sukladno "
                 "važećim zakonskim propisima", "scan": "06-01-30-2725/26", "chapters": True, "by_position": True,
        "numbers": [*ROMAN[:5], "Obrazloženje"],
        "gazette": "Ministarstvo znanosti, prosvjete, kulture i športa Hercegbosanske županije, broj 06-01-30-2725/26 of 2. 12. 2026 "
                   "(published on the Ministry's website, čl. V; no gazette issue)",
        "text": "canton-10-naputak-o-zaposljavanju-u-skolama-2026.txt"},
    "zakljucak-skupstine-o-suglasnosti-za-popunu-radnih-mjesta": {
        "title": "Zaključak Skupštine Hercegbosanske županije o suglasnosti za popunu radnih mjesta i obustavi javnih natječaja",
        "scan": "01-02-63/26", "chapters": True, "by_position": True, "numbers": ROMAN[:5],
        "gazette": f"{hbz.GAZETTE_NAME} 2026 (issue number not found; broj 01-02-63/26 of 30. 11. 2026)",
        "text": "canton-10-zakljucak-skupstine-o-zaposljavanju-2026.txt"},
}
ARTICLE = re.compile(r"^Članak (\d+)\.$")
CHAPTER = re.compile(r"^(?:([IVX]+)\.|(UVOD|Obrazloženje))$")
HEADER = re.compile(r"NARODNE NOVINE|^HERCEGBOSANSKE ŽUPANIJE$|^Str\. ?\d+ ?-|^\d+\. \w+ \d{4}\.(?: godine)?$")
letters = lambda text: re.sub(r"[\W_]+", "", text)  # noqa: E731


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    source = {**ISSUES, **SCANS}[number]
    raw = usk.fetch(source["url"], folder / "raw" / f"NN-{number.replace('/', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != source["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {source['sha256']}")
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


def label(number: str) -> str:
    """The entry's name: an introduction and an explanation are not articles."""
    return {"UVOD": "Uvod", "Uvod": "Uvod", "Obrazloženje": "Obrazloženje"}.get(number, f"čl. {number}")


def transcribed(name: str, chapters: bool = False) -> list[dict]:
    articles, titles = [], []
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        if line.startswith("=== str. "):
            continue
        article, title = (CHAPTER if chapters else ARTICLE).match(line), re.match(r"^(#+) (.+)$", line)
        if title:
            level = len(title[1])
            titles = titles[:level - 1] + [""] * (level - 1 - len(titles)) + [title[2]]
        elif article:
            entry = {"article": label(article[article.lastindex])}
            if titles:
                entry["part"] = titles[0]
            if titles[1:]:
                entry["section"] = " / ".join(titles[1:])
            articles.append({**entry, "paragraphs": []})
        elif line.startswith("@ "):
            del articles[-1]["paragraphs"]
            articles[-1].update(heading=line[2:], paragraphs=[])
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
    if "footnotes" in act:
        text, found = re.subn("\ue000\\d\ue001(?: Ibid\\.)?", "", text)   # pdf_text marks raised digits so
        if found != act["footnotes"]:
            raise SystemExit(f"{act['title']}: {found} note marks")
    if "moved" in act:
        first, last, before = act["moved"]
        begin = text.index(f"\n{first}\n")
        end = text.rindex(f"\n{last}\n") + len(last) + 1
        target = text.index(f"\n{before}\n")
        text = text[:target] + text[begin:end] + text[target:begin] + text[end:]
    heads = r"(?m)^((?:[IVX]+(?=\.$))|UVOD$)\.?" if act.get("chapters") else r"(?m)^Članak (\d+)\.$"
    split = lambda body: re.split(heads, body)  # noqa: E731
    printed = split(text)
    written = split((HERE / "transcribed" / act["text"]).read_text(encoding="utf8"))
    if "hidden" in act:
        index = printed.index(act["hidden"][2]) + 1
        printed[index] += table
        cells = [int(act["hidden"][2])]
    else:
        cells = act.get("cells", [])
    title, head = letters(act["title"]).lower(), letters(printed[0]).lower()
    if not head.startswith(title):   # most start at the line after the kind of act
        title = letters(act["title"].split(" ", 1)[1]).lower()
    if not head.startswith(title) or head[len(title):] != letters(written[0]).lower():
        raise SystemExit(f"{act['title']}: title {printed[0]!r}")
    if printed[1::2] != written[1::2]:
        raise SystemExit(f"{act['title']}: articles {printed[1::2]} on the pages")
    for number, page, mine in zip(printed[1::2], printed[2::2], written[2::2]):
        page, mine = letters(page), letters(mine)
        if page != mine and not (number in map(str, cells) and Counter(page) == Counter(mine)):
            at = next((i for i, (a, b) in enumerate(zip(page, mine)) if a != b), min(len(page), len(mine)))
            raise SystemExit(f"{act['title']} čl. {number}: pages {page[at - 20:at + 40]!r}, transcription {mine[at - 20:at + 40]!r}")


def added(edit: dict) -> str:
    """The words of the amending act in an edit: nothing for a deletion."""
    return "".join(edit["paragraphs"]) if "paragraphs" in edit else edit.get("added", edit["new"])


def build(slug: str, offline: bool, dump: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / "canton-10" / slug
    if "scan" in act:
        fetch(act["scan"], folder, offline)
    else:
        check_words(page_text(fetch(act["issue"], folder, offline), act["pages"], act["start"]), act)
    articles = transcribed(act["text"], act.get("chapters", False))
    if [a["article"] for a in articles] != [label(str(n)) for n in act["numbers"]]:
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
    if "scan" in act:
        source = SCANS[act["scan"]]
        origin = {"gazette": act["gazette"], "source_urls": [source["url"]]}
        text_from = (f"Source: {source['where']}, a signed and stamped scan with no text layer, {act['scan']} of {source['date']} (SHA-256 "
                     f"{source['sha256'][:12]}…). Transcribed by hand: scripts/corpus/transcribed/{act['text']}. ")
    else:
        numbers = [act["issue"], *act.get("amendments", {})]
        issue = ISSUES[act["issue"]]
        origin = {
            "gazette": f"{hbz.GAZETTE_NAME} " + ", ".join(numbers),
            "published": {"issue": act["issue"], "date": issue["date"], "source": f"{issue['url']} ({issue['dated_by']})"},
            "source_urls": [ISSUES[n]["url"] for n in numbers]}
        text_from = ("Source: the free gazette archive of vladahbz.com: "
                     + "; ".join(f"{n} of {ISSUES[n]['date']} (SHA-256 {ISSUES[n]['sha256'][:12]}…)" for n in numbers)
                     + f". Transcription scripts/corpus/transcribed/{act['text']}, made from the text layer, "
                     + ("compared with the layer letter by letter. " if act["issue"] == "9/22" else
                        "read against the page images and compared with the layer letter by letter. "))
    meta = {
        "title": act["title"], "jurisdiction": "canton-10", "rank": "bylaw",
        **origin,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        **({"paragraphs_by_position": True} if act.get("by_position") else {}),
        "notes": NOTES[slug] + [
            text_from + "Recipe: scripts/corpus/hbz_school_standards.py.",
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
