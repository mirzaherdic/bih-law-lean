#!/usr/bin/env python3
"""Ingests the state law on salaries and allowances in the institutions of Bosnia and Herzegovina (MH-1859).

  python3 scripts/corpus/state_pay.py [--offline]

Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine (50/08 to 41/26): the Parliamentary Assembly's unofficial
consolidated text of July 2025, which ends with 30/25, and 41/26 applied by amend.py
(scripts/corpus/amendments/state-<slug>.json) from its act page on sluzbenilist.ba. The tables of pay grades, which the PDF's text layer prints as runs of cells, are rebuilt as one
paragraph per row, cells joined by " | " (rows()). Before 41/26 is applied, every line and every table row is looked up, whitespace, punctuation and
case removed, in the gazette texts of the law and its amending laws (Ministry of Finance and Treasury's copies, Wayback Machine;
act pages of sluzbenilist.ba). A line found nowhere must be counted in EDITED (read by hand in MH-1859), else the run fails.
35/09 was not found: it wrote čl. 7a only. The build is procurement.py's (build_act). Python 3 standard library and the
vendored pypdf.
"""
import argparse
import io
import re
import sys
from collections import Counter
from contextlib import redirect_stderr
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import labour_bylaws  # noqa: E402
import pdf_text  # noqa: E402
import procurement  # noqa: E402
import yu_font  # noqa: E402
from state_pay_notes import NOTES  # noqa: E402

fetch_act.USER_AGENT = labour_bylaws.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"
GAZETTE = "https://www.sluzbenilist.ba/page/akt/"
MINISTRY = "https://web.archive.org/web/{}id_/http://{}mft.gov.ba/{}"
PDFS = {
    "50-08.pdf": MINISTRY.format("20160910155415", "www.", "bos/images/stories/zakoni/2008/ZAKON_O_PLACAMA_BOSANSKI_50_08.pdf"),
    "75-09.pdf": MINISTRY.format("20190920165229", "", "bos/images/stories/zakoni/2009/2_Zakon_place_B_id_75_09.pdf"),
    "32-12.pdf": MINISTRY.format("20190920161753", "", "bos/images/stories/zakoni/2012/zakon_o_platama_dopuna_32_12_bs.pdf"),
    "42-12.pdf": MINISTRY.format("20190920170209", "", "bos/images/stories/zakoni/2012/zakon_o_platama_dopuna_42_12_bs.pdf"),
    "50-12.pdf": MINISTRY.format("20190920162214", "", "bos/images/stories/zakoni/2012/zakon_o_platama_dopuna_50_12_bs.pdf"),
    "32-13.pdf": MINISTRY.format("20190920170222", "", "bos/images/stories/zakoni/2013/Zakon%20o%20platama-izmjena%20i%20dopuna-bih.pdf"),
    "87-13-1.pdf": MINISTRY.format("20190920162029", "", "bos/images/stories/zakoni/2014/zakon%20o%20platama%20izmjena%20i%20dopune-87-13%20I%20bih.pdf"),
    "87-13-2.pdf": MINISTRY.format("20190920163122", "", "bos/images/stories/zakoni/2014/zakon%20o%20platama%20dopune-87-13%20II%20bih.pdf"),
    "88-15.pdf": MINISTRY.format("20190920164602", "", "bos/images/stories/zakoni/2014/zakon%20o%20platama%20dopuna%20bh.pdf"),
    "16-16.pdf": MINISTRY.format("20190920161734", "", "bos/images/stories/ministarstvo/registar%20propisa/Izmjena%20Zakona%20o%20platama_b.pdf"),
    "94-16.pdf": MINISTRY.format("20190920161700", "", "bos/images/stories/zakoni/2016/Zakon%20o%20platama-%20izmjena%2094-16%20bih.pdf"),
    "72-17.pdf": MINISTRY.format("20190920161832", "", "bos/images/stories/ministarstvo/registar%20propisa/Zakon%20o%20platama%20-%20izmjena%2072-17%20bh.pdf"),
    "25-18.pdf": MINISTRY.format("20190920162742", "", "bos/images/stories/tenderi/2018/sep/Zakon%20o%20platama-izmjena%2025-18-bh.pdf"),
}
PAGES = {
    "75-15.html": GAZETTE + "GWtgztz5k76kjn45hL8bYvsg=",
    "32-20.html": GAZETTE + "4bhpDtAiwKA=",
    "65-20.html": GAZETTE + "9Ca8yk9mwME=",
    "59-22.html": GAZETTE + "t5SzzCeAfDQ=",
    "20-25.html": GAZETTE + "4ykmmMWQLy4=",
    "30-25.html": GAZETTE + "u7gC1KQjaohz4nh78h774=",
}
COURT = GAZETTE + "hEfwcENEFUQ="   # 80/10, Constitutional Court: čl. 35 unconstitutional
KEYS_50_08 = str.maketrans("þãåüûÿýÊâ", "čšžćĆđČĐŠ")   # code points of the letters in the copy of 50/08
CORRECTED = [   # each stands once in the consolidation's text layer; what the amending law prints is on the right
    ("(4) i\n(5) ovog člana.", "(4) i (5) ovog člana."),   # page breaks inside a sentence
    ("tač.\nb) i c) ovog člana", "tač. b) i c) ovog člana"),
    ("čl.\n75., 76.", "čl. 75., 76."),
    ("\n7b.\n", "\nČlan 7b.\n"),   # printed without the word, as in 50/12
    ("\n((Novčana nagrada)\n", "\n(Novčana nagrada)\n"),
    ("vojnodiplomatskim", "vojno-diplomatskim"),   # hyphens at line ends
    ("informatičkoaplikativne", "informatičko-aplikativne"),
    ("administativnotehničku", "administativno-tehničku"),
    ("Stabni narednik", "Štabni narednik"),   # 59/22
    ("bolovanja porodiljskog", "bolovanja, porodiljskog"),
]
DELETED = re.compile(r"^(?:Brisan|Ukinut) – .*$|^(e\)|c\)|\(4\)) Brisano [-–] .*$")
TABLES = {"8": 1, "8a": 1, "9": 7, "10": 1, "11": 7, "13": 1, "14": 1, "17": 1, "18": 1, "21": 1, "22": 7, "24": 7}
HEAD = re.compile(r"Platni razred (Radno mjesto|Čin|Pozicija) (?:Koeficijenti Nulti 1 2 3 4 5 6|Koeficijent) ")
ROW = re.compile(r"([ABC]?\d{1,2}) (.+?) ((?:\d{1,2},\d{2}(?: |$))+)")
# Lines found in no compared text, by article: an amending law changes words inside them. Read by hand in MH-1859.
EDITED = {
    "čl. 7": 1, "čl. 7a": 1, "čl. 8": 1, "čl. 10": 1, "čl. 14": 1, "čl. 21": 3, "čl. 24": 1, "čl. 30": 1, "čl. 38": 1, "čl. 39": 1,
    "čl. 41": 1, "čl. 42": 2, "čl. 49": 1, "čl. 55": 2, "čl. 60": 1,
}


def rows(number: str, lines: list[str]) -> list[str]:
    """The rows of a table the text layer prints as runs of cells: grade, post and coefficients."""
    text = " ".join(lines) + " "
    if number == "11":   # row B8: the second line of the cell stands after the numbers
        text = text.replace("BiH, 5,51 5,69 5,88 6,07 6,28 6,48 6,70 pomoćnik direktora Uprave za indirektno oporezivanje BiH ",
                            "BiH, pomoćnik direktora Uprave za indirektno oporezivanje BiH 5,51 5,69 5,88 6,07 6,28 6,48 6,70 ")
    if number == "21":
        text = re.sub(r"Brisano – Zakon .*?25/18\) ", "", text)
    text = text.replace("Cl NSS", "C1 NSS")
    head = HEAD.match(text)
    if not head:
        raise SystemExit(f"čl. {number}: table heading {text[:80]!r}")
    grades = "Koeficijenti Nulti | 1 | 2 | 3 | 4 | 5 | 6" if TABLES[number] == 7 else "Koeficijent"
    out, at = [f"Platni razred | {head[1]} | {grades}"], head.end()
    while at < len(text):
        row = ROW.match(text, at)
        if not row:
            raise SystemExit(f"čl. {number}: row at {text[at:at + 60]!r}")
        out.append(" | ".join([row[1], row[2], *row[3].split()]))
        at = row.end()
    return out


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    raw = procurement.folder(act) / "raw"
    raw.mkdir(parents=True, exist_ok=True)
    if not offline:
        for name, url in {"source.pdf": act["url"], **PDFS, **PAGES}.items():
            (raw / name).write_bytes(fetch_act.download(url)[0])
    with redirect_stderr(io.StringIO()):
        lines = [re.sub(r"\s+", " ", x).strip() for x in pdf_text.pdf_lines((raw / "source.pdf").read_bytes(), labour_bylaws.PROTECT)]
    text = "\n".join(x for x in lines if x)
    text = text[text.index("DIO PRVI"):text.index("\n******")]
    for old, new in CORRECTED:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} stands {text.count(old)} times")
        text = text.replace(old, new)
    out: list[str] = []
    lines = text.split("\n")
    i = 0
    while i < len(lines):
        out.append(lines[i])
        table = re.match(r"Član (\d+a?)\.$", lines[i])
        i += 1
        if table and table[1] in TABLES:
            out.append(lines[i])   # the title
            end = next(k for k in range(i + 1, len(lines)) if re.match(r"Član \d+[a-c]?\.$|POGLAVLJE |DIO ", lines[k]))
            out += rows(table[1], lines[i + 1:end])
            i = end
    for k, line in enumerate(out):   # "Brisano - Zakon …": the consolidation's own remark
        deleted = DELETED.match(line)
        if deleted:
            out[k] = f"{deleted[1]} (brisano)" if deleted[1] else "(brisano)"
    at = out.index("Član 7c.") + 1   # no title: the mark keeps the splitter from reading its text as one; fix() removes it
    out[at] = "(1) " + out[at]
    return out, []


def squeeze(text: str) -> str:
    return re.sub(r"[^\w]+", "", text).lower()


def gazette_text(raw: Path) -> str:
    out = ""
    for name in [*PDFS, *PAGES]:
        data = (raw / name).read_bytes()
        with redirect_stderr(io.StringIO()):
            text = "".join(pdf_text.pdf_lines(data)) if name.endswith("pdf") else " ".join(fetch_act.html_lines(data))
        text = text.translate(KEYS_50_08) if name == "50-08.pdf" else yu_font.decode(text) if name == "75-09.pdf" else text
        out += squeeze(text) + "\n"
    return out


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Every line must be found in a compared gazette text or be counted in EDITED."""
    sources = gazette_text(procurement.folder(act) / "raw")
    differ = Counter()
    for a in articles:
        if a["article"].removeprefix("čl. ") in TABLES:   # one paragraph per table, one line per row
            a["paragraphs"] = ["\n".join(a["paragraphs"])]
        elif a["article"] == "čl. 7c":
            a["paragraphs"] = [a["paragraphs"][0].removeprefix("(1) ")]
        for line in [a.get("heading", "")] + [x for p in a["paragraphs"] for x in p.split("\n")]:
            if squeeze(line) not in sources and "(brisano)" not in line:
                differ[a["article"]] += 1
                if differ[a["article"]] > EDITED.get(a["article"], 0):
                    print(a["article"], "|", line[:400], file=sys.stderr)
    if dict(differ) != EDITED:
        raise SystemExit(f"lines found in no compared text: {dict(differ)}")
    return []


ACT = {
    "jurisdiction": "state",
    "slug": "zakon-o-placama-i-naknadama-u-institucijama-bosne-i-hercegovine",
    "title": "Zakon o plaćama i naknadama u institucijama Bosne i Hercegovine",
    "gazette": "Službeni glasnik BiH 50/08, 35/09, 75/09, 80/10, 32/12, 42/12, 50/12, 32/13, 87/13, 75/15, 88/15, 16/16, 94/16, "
               "72/17, 25/18, 32/20, 65/20, 59/22, 20/25, 30/25, 41/26",
    "url": "https://www.parlament.ba/law/DownloadDocument?lawDocumentId=0afcf2c8-e6be-456c-a5d5-f58eba3f22c4&langTag=bs",
    "published": {"issue": "50/08", "date": "2008-06-23",
                  "source": "act list of Službeni glasnik BiH 50/08 on sluzbenilist.ba (gazette_toc.py, MH-1859)"},
    "consolidated": False,
    "read": read,
    "start": "DIO PRVI",
    "layout": {"title_below": True},
    "fix": fix,
    "amendments": [{"act": "41/26", "file": "41-26.html", "url": GAZETTE + "NvzKFJe7gHg="}],
    "also": ["https://www.parlament.ba/law/LawDetails?lawId=1230", *PDFS.values(), *PAGES.values(), COURT],
    "notes": NOTES,
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    procurement.build_act(ACT, parser.parse_args().offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
