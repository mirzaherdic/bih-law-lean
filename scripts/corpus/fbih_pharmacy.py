#!/usr/bin/env python3
"""Ingests the FBiH Zakon o apotekarskoj djelatnosti (Službene novine FBiH 40/10; MH-802, gap found by MH-214).

  python3 scripts/corpus/fbih_pharmacy.py [--offline] [--show]

Two official copies are read together:

- the gazette issue 40/10 (uip-zzh.com, inspection administration of Županija Zapadnohercegovačka): the law in Croatian,
  Serbian (Cyrillic) and Bosnian, one after another, with a text layer in the old YU font (yu_font.decode). The Bosnian
  version gives the letters, the paragraphs and the labels of the list items, but its text layer loses many word spaces;
- the Ministry of Health of Kanton Sarajevo's retyped copy of the Bosnian version (mz.ks.gov.ba), which gives the word
  spaces. It drops the dashes of the lists.

The two must agree letter for letter apart from white space, the list dashes and the slips in GAZETTE_FIXES and
COPY_FIXES (each must occur exactly once); otherwise the script stops. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles  # noqa: E402

JURISDICTION = "fbih"
SLUG = "zakon-o-apotekarskoj-djelatnosti"
TITLE = "Zakon o apotekarskoj djelatnosti"
GAZETTE_URL = "https://uip-zzh.com/files/zakoni/2305/40-10.pdf"
COPY_URL = ("https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
            "Zakon%2520o%2520apotekarskoj%2520djelatnosti%2520Sln%2520FBiH%252040-10.pdf")
ALSO = [
    "https://fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/29bos.html",
    "https://fmoh.gov.ba/uploads/files/Zakon_o_apotekarskoj_djelatnosti_40-10.pdf",
]
PUBLISHED = {"issue": "40/10", "date": "2010-07-14",
             "source": "act list of Službene novine FBiH 40/10 on sluzbenilist.ba (gazette_toc.py, MH-802)"}

# Decoding and layout slips of the gazette's text layer (white space already removed).
GAZETTE_FIXES = [
    ("TheEdžtraPharmacopea", "TheExtraPharmacopea"),                       # 'x' of an English title read as 'dž'
    ("dobavljačaveleprometnika", "dobavljača-veleprometnika"),             # hyphen at a line end
    ("prezimekupcafizičkoglica", "prezimekupca-fizičkoglica"),             # dash at a line end
]
COPY_FIXES = [("farmaceutskoinspekcijskog", "farmaceutsko-inspekcijskog")]  # hyphen at a line end
SUBTITLES = ["Apoteka zdravstvena ustanova", "Bolnička apoteka", "Apoteka u privatnoj praksi",
             "Specijalizovana trgovina za promet medicinskim sredstvima na malo", "Unutrašnji nadzor",
             "Farmaceutsko-inspekcijski nadzor"]
ITEM = re.compile(r"(?:[a-z]\)|\d{1,2}\)|\d{1,2}\.|–) \S")
HEADING = re.compile(r"Član (\d+)\.")
PART = re.compile(r"[IVX]+\. [A-ZČĆŽŠĐ ,]+")

NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 40/10 of 14. 7. 2010; in force on the "
    "eighth day after publication (čl. 74), 22. 7. 2010. From that day the Zakon o lijekovima (Službene novine FBiH 51/01, "
    "29/05) stopped applying in the part on retail trade in medicines (čl. 73). It is the federal framework of the "
    "cantonal pharmacy laws (Zakon o ljekarničkoj djelatnosti, Narodne novine ŽZH 6/21).",
    "Text: the Bosnian version of the gazette issue 40/10 (uip-zzh.com, whole issue with a text layer in the YU font; the "
    "law is printed in Croatian, Serbian in Cyrillic and Bosnian), read with scripts/corpus/fbih_pharmacy.py. The text "
    "layer loses word spaces, which are taken from the retyped Bosnian copy of the Ministry of Health of Kanton Sarajevo "
    "(mz.ks.gov.ba, node 7699). The two agree letter for letter apart from the list dashes, which the copy drops, and "
    "the hyphens at line ends the script lists.",
    "Other copies compared word by word and not used: the Government of FBiH's register (2010/zakoni/29bos.html) "
    "replaces the item labels of the lists (čl. 4, 5, 12, 20, 32, 51–53, 61, 62) by dashes and has slips the gazette "
    "does not have ('OSNOVNE ODREDBA', 'područje kanton', 'zvršiti', 'obezbjediti'; the title 'XII.' is missing; čl. 68 "
    "prints a second '6.' for the gazette's '7.'); the Federal Ministry of Health's PDF is the gazette's Serbian version "
    "in Latin letters ('sprovođenje', 'opština', 'Savjet ministara').",
    "Amendments: none found. The act lists of Službene novine FBiH 2010–2026 on sluzbenilist.ba (gazette_toc.py --gazette "
    "fbih --match APOTEKAR --match LJEKARNI, read 2026-12-22, MH-802) show the law and, under its name, only the federal "
    "rulebook on space, equipment and staff of pharmacies 44/12 with 23/13, 27/14 and 36/19 (ingested in MH-873). Issues whose "
    "page lists no act and whose PDF was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, "
    "005. Judgments of the Constitutional Court of FBiH do not show in these lists under a law's title and were not searched.",
    "Paragraphs are not numbered and are cited by position ('stava 1. ovog člana'); each entry of 'paragraphs' is one "
    "paragraph with its list items ('a)', '1)', '1.' or '–', the last cited as 'alineja') after line breaks. Unnumbered "
    "titles between articles are 'section'.",
]


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def plain(text: str) -> str:
    return text.replace("„", '"').replace("“", '"').replace("”", '"').replace("’", "'")


def squash(text: str) -> str:
    return re.sub(r"\s+", "", text)


def fix_once(text: str, fixes: list[tuple[str, str]], source: str) -> str:
    for old, new in fixes:
        if text.count(old) != 1:
            raise SystemExit(f"{source}: {old!r} occurs {text.count(old)} times, not once")
        text = text.replace(old, new)
    return text


def gazette_lines(raw: bytes) -> list[str]:
    """The Bosnian law's lines (from its title to čl. 74) with white space removed, wrapped lines not yet joined."""
    text = yu_font.decode("\n".join(pdf_text.pdf_lines(raw)))
    lines = [squash(plain(line)) for line in text.split("\n")]
    # the Serbian version prints the same title; only the Bosnian one has 'općina' and 'provođenja'
    starts = [i for i, line in enumerate(lines) if line == "OAPOTEKARSKOJDJELATNOSTI"]
    starts = [i for i in starts if "organizovanjaiprovođenjaapotekarske" in "".join(lines[i:i + 6])]
    if len(starts) != 1:
        raise SystemExit(f"gazette: {len(starts)} Bosnian versions found")
    lines = lines[starts[0] + 1:]
    end = next(i for i, line in enumerate(lines) if line.startswith("Predsjedavajući"))
    return fix_once("\n".join(lines[:end]), GAZETTE_FIXES, "gazette").split("\n")


def respace(gazette: list[str], copy: str) -> list[str]:
    """The gazette's lines with the copy's word spaces; stops at the first letter in which the two differ."""
    copy = re.sub(r"\s+", " ", plain(copy)).strip()
    pos, out = 0, []
    for line in gazette:
        text = ""
        if line.startswith("–"):
            text, line = "– ", line[1:]
        while copy[pos:pos + 1] == " ":
            pos += 1
        for char in line:
            if copy[pos] == " ":
                text += " "
                pos += 1
            if copy[pos] != char:
                raise SystemExit(f"the copies differ at {text[-60:]!r}: gazette {char!r}, copy {copy[pos:pos + 20]!r}")
            text += char
            pos += 1
        out.append(text)
    if copy[pos:].strip():
        raise SystemExit(f"the copy goes on: {copy[pos:pos + 80]!r}")
    return out


def logical_lines(lines: list[str]) -> list[str]:
    """Joins a line the gazette continues in its next column or page, or a title on two lines, to the line before."""
    out: list[str] = []
    for line in lines:
        titled = re.fullmatch(r"(.+\S) (Član \d+\.)", line)   # a sub-title and the heading under it on one line
        if titled and titled[1] in SUBTITLES:
            out += [titled[1], titled[2]]
            continue
        before = out[-1] if out else ""
        wrapped = (line[0].islower() and not ITEM.match(line) or before.endswith("(u daljnjem tekstu:")
                   or re.search(r" (iz člana|član)$", before) or PART.fullmatch(before) and line.isupper())
        if wrapped and before:
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = section = ""
    for line in lines:
        if PART.fullmatch(line):
            part, section = line, ""
        elif line in SUBTITLES:
            section = line
        elif m := HEADING.fullmatch(line):
            entry = {"article": f"čl. {m[1]}", "part": part}
            if section:
                entry["section"] = section
            entry["paragraphs"] = []
            articles.append(entry)
        elif ITEM.match(line) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def build(offline: bool, show: bool) -> None:
    base = ROOT / "corpus" / JURISDICTION / SLUG
    raws = []
    for name, url in (("gazette-40-10.pdf", GAZETTE_URL), ("mz-ks.pdf", COPY_URL)):
        path = base / "raw" / name
        if not offline:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(fetch(url))
        raws.append(path.read_bytes())
    copy = "\n".join(pdf_text.pdf_lines(raws[1]))
    copy = copy[copy.index("\nI. OSNOVNE ODREDBE"):copy.index("\nPredsjedavajući")]
    copy = fix_once(copy, COPY_FIXES, "copy")
    articles = split(logical_lines(respace(gazette_lines(raws[0]), copy)))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"irregular article sequence: {problems}")
    if show:
        for a in articles:
            print(json.dumps(a, ensure_ascii=False))
        return
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Službene novine Federacije BiH 40/10",
        "source_urls": [GAZETTE_URL, COPY_URL] + ALSO,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "paragraphs_by_position": True,
        "notes": NOTES,
        "published": PUBLISHED,
    }
    old = json.loads((base / "meta.json").read_text(encoding="utf8")) if (base / "meta.json").exists() else {}
    if old.get("validity"):   # keep what later stages add
        meta["validity"] = old["validity"]
    (base / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles),
                                         encoding="utf8")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading them")
    parser.add_argument("--show", action="store_true", help="print the articles instead of writing them")
    args = parser.parse_args()
    build(args.offline, args.show)
    return 0


if __name__ == "__main__":
    sys.exit(main())
