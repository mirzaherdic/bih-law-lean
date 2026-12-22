#!/usr/bin/env python3
"""Ingests two decrees of the Government of the Federation of BiH on building (MH-912).

  python3 scripts/corpus/fbih_building_decrees.py [--only site|technical] [--offline] [--compare]

  site       Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju,
             Službene novine Federacije BiH 25a/22, with 42/22, 93/22, 33/24 and 59/25
  technical  Uredba o tehničkim svojstvima koje građevine moraju zadovoljavati u pogledu sigurnosti te načinu
             korištenja i održavanja građevina, 29/07, with 51/08 and 99/14

Source: the Federal Ministry of Spatial Planning (fmpu.gov.ba, Legislativa › Uredbe), PDFs of the gazette pages. Each act
is printed in the Bosnian, the Croatian and the Serbian text; the Bosnian is taken. The pages of 2022-2025 have a plain
text layer; 29/07 and 51/08 are set in a Latin YU font (CC-TimesRoman; yu_font.decode), 99/14 in a font whose text layer
gives č, đ, ć as 'þ', 'ÿ', 'ü' (CODES_99_14). The amendments are applied by amend.py from
scripts/corpus/amendments/fbih-<slug>.json; every text an edit puts in is looked up in the amending act's Bosnian text.
The forms of 25a/22 (Obrazac 1-4) are page images and are left out. --compare prints the differences between the rebuild
and the Ministry's unofficial consolidated text (Word), word by word; that text is not the source. --offline reads the
files in raw/. Python 3 standard library only (and the vendored pypdf).
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fbih_building_decrees_notes import SITE_NOTES, TECHNICAL_NOTES  # noqa: E402
from fetch_act import ARTICLE as PROTECT  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles, docx_lines  # noqa: E402
from yu_font import decode  # noqa: E402

UPLOADS = "https://fmpu.gov.ba/wp-content/uploads/"
PAGE = "https://fmpu.gov.ba/legislativa/uredbe/"
CODES_99_14 = str.maketrans("þýÿĈĊü", "čČđĐĐć")
# A running header the text layer runs into a paragraph.
RUNNING = re.compile(r"(?:Broj \w+ [-–] (?:Strana|Stranica) \d+ SLUŽBENE NOVINE FEDERACIJE BiH \w+, [\d. ]+\d{4}\.|"
                     r"\w+, [\d. ]+\d{4}\. SLUŽBENE NOVINE FEDERACIJE BiH Broj \w+ [-–] (?:Strana|Stranica) \d+)\s*")
ARTICLE = re.compile(r"Član (\d+)\.")
PART = re.compile(r"[IVX]+\. [A-ZČĆŽŠĐ ]{4,}$")
LABEL = re.compile(r"(?:[a-zčćžšđ]|\d+)\) ")

ACTS = {
    "site": {
        "slug": "uredba-o-uredjenju-gradilista-obaveznoj-dokumentaciji-na-gradilistu-i-sudionicima-u-gradjenju",
        "title": "Uredba o uređenju gradilišta, obaveznoj dokumentaciji na gradilištu i sudionicima u građenju",
        "gazette": "Službene novine Federacije BiH 25a/22, 42/22, 93/22, 33/24, 59/25",
        "files": {"25a-22.pdf": "2022/04/Uredba_o_uredjenju_gradilista-25-22.pdf",
                  "42-22.pdf": "2022/06/Uredba_uredjenje_gradilista-42-22.pdf",
                  "93-22.pdf": "2022/11/Uredba_o_uredjenju_gradilista_izmjena_93-22.pdf",
                  "33-24.pdf": "2024/05/Uredba_o_uredjenju_gradilista_izmjena-33-24.pdf",
                  "59-25.pdf": "2025/08/Uredba-uredjenje-gradilista-59-25.pdf"},
        "consolidation": "2025/08/Uredba_uredjenje_gradilista_25a-22_42-22_93-22_33-24_59_25_precisceni_tekst.docx",
        "base": "25a-22.pdf", "yu": False,
        "preamble": "Na osnovu člana 81. stav (2) Zakona o prostornom planiranju", "first": "I. OPĆE ODREDBE",
        "end": 'Ova uredba stupa na snagu osmog dana od dana objavljivanja', "count": 83, "parts": 9,
        # The text layer drops the hyphen of a compound divided at a line end; the act writes it with one elsewhere.
        "fixes": [("investicionotehničk", "investiciono-tehničk", 3), ("(u daljnjem tekstu:\nZakon)", "(u daljnjem tekstu: Zakon)", 1)],
        "amending": {"42/22": "42-22.pdf", "93/22": "93-22.pdf", "33/24": "33-24.pdf", "59/25": "59-25.pdf"},
        "notes": SITE_NOTES,
        "published": {"issue": "25a/22", "date": "2022-03-31"},
    },
    "technical": {
        "slug": "uredba-o-tehnickim-svojstvima-koje-gradjevine-moraju-zadovoljavati-u-pogledu-sigurnosti-te-nacinu-koristenja-"
                "i-odrzavanja-gradjevina",
        "title": "Uredba o tehničkim svojstvima koje građevine moraju zadovoljavati u pogledu sigurnosti te načinu "
                 "korištenja i održavanja građevina",
        "gazette": "Službene novine Federacije BiH 29/07, 51/08, 99/14",
        # The server's file name writes č, š, ž, đ with combining marks where they have one.
        "files": {"29-07_51-08_99-14.pdf": "2020/07/Uredba-o-tehnic\u030ckim-svojstvima-koje-građevine-moraju-zadovoljavati-"
                  "u-pogledu-sigurnosti-te-nac\u030cina-koris\u030ctenja-i-odrz\u030cavanja-građevina-SNFBiH-br-29-07-51-08-i-"
                  "99-14.pdf"},
        "consolidation": "precisceni/Uredba-o-tehnickim-svojstvima-gradjevine-PT.docx",
        "base": "29-07_51-08_99-14.pdf", "yu": True,
        "preamble": "Na osnovu člana 81. stava 4. Zakona o prostornom planiranju", "first": "I. OPĆE ODREDBE",
        "end": "Ova Uredba stu pa na snagu osmog dana od dana objavljivanja", "count": 21, "parts": 6,
        "fixes": [("stu pa na snagu", "stupa na snagu", 1), ("urbanističkotehničkim", "urbanističko-tehničkim", 1)],
        "amending": {"51/08": "29-07_51-08_99-14.pdf", "99/14": "29-07_51-08_99-14.pdf"},
        "notes": TECHNICAL_NOTES,
        "published": {"issue": "29/07", "date": "2007-04-27"},
    },
}


def folder(act: dict) -> Path:
    return ROOT / "corpus" / "fbih" / act["slug"]


def raw_file(act: dict, name: str, path: str, offline: bool) -> bytes:
    target = folder(act) / "raw" / name
    if not offline:
        target.parent.mkdir(parents=True, exist_ok=True)
        request = urllib.request.Request(UPLOADS + urllib.parse.quote(path), headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=110) as response:
            target.write_bytes(response.read())
    return target.read_bytes()


def text_lines(act: dict, raw: bytes) -> list[str]:
    lines = pdf_text.pdf_lines(raw, protect=PROTECT)
    if act["yu"]:   # decode() leaves the 99/14 pages' letters alone, and their codes do not occur in the YU pages
        lines = [decode(line).translate(CODES_99_14) for line in lines]
    return [re.sub(r"\s+", " ", RUNNING.sub("", line)).strip() for line in lines if RUNNING.sub("", line).strip()]


def base_lines(act: dict, lines: list[str]) -> list[str]:
    """The Bosnian text of the base act from its preamble to its last article, broken paragraphs joined."""
    starts = [i for i, line in enumerate(lines) if line.startswith(act["preamble"]) and act["first"] in lines[i:i + 8]]
    if len(starts) != 1:   # the Croatian and the Serbian text open with other words or another chapter title
        raise SystemExit(f"{len(starts)} Bosnian texts, expected 1")
    start = starts[0]
    first = lines.index(act["first"], start)
    end = next(i for i in range(first, len(lines)) if act["end"] in lines[i])
    out: list[str] = []
    for line in lines[start:end + 1]:
        # A paragraph broken at the end of a column goes on in small letters or, once, with a gazette number.
        if out and not LABEL.match(line) and re.match(r"[a-zčćžšđ]|\d+/\d", line):
            out[-1] += " " + line
        elif out and re.match(r"[A-ZČĆŽŠĐ ,]+$", line) and PART.match(out[-1]):   # a chapter title on two lines
            out[-1] += " " + line
        else:
            out.append(line)
    text = "\n".join(out)
    for old, new, count in act["fixes"]:
        if text.count(old) != count:
            raise SystemExit(f"{old!r}: expected {count} times, found {text.count(old)}")
        text = text.replace(old, new)
    return text.split("\n")


def heading(line: str) -> tuple[str, str]:
    """'(Kontrolor (revident)) text' -> the title in its parentheses and the rest."""
    depth = 0
    for i, c in enumerate(line):
        depth += (c == "(") - (c == ")")
        if depth == 0:
            return line[:i + 1], line[i + 1:].strip()
    raise SystemExit(f"title not closed: {line!r}")


def split(act: dict, lines: list[str]) -> list[dict]:
    first = lines.index(act["first"])
    if " ".join(lines[1:first]) != act["title"].upper().replace("UREDBA", "UREDBU", 1):
        raise SystemExit(f"title of the decree not as expected: {lines[1:first]}")
    articles: list[dict] = [{"article": "preambula", "paragraphs": [lines[0]]}]
    part = section = ""
    parts = 0
    for line in lines[first:]:
        current = articles[-1]
        if PART.match(line):
            part, section = line, ""
            parts += 1
        elif m := ARTICLE.fullmatch(line):
            articles.append({"article": f"čl. {m[1]}", "part": part} | ({"section": section} if section else {})
                            | {"paragraphs": []})
        elif re.match(r"[A-C]\. |\d\. [A-ZČĆŽŠĐ]", line):   # 'A. Knjiga inspekcije', '2. Mehanička otpornost …'
            section = line
            if act["yu"] and not current["paragraphs"]:   # '1. Sigurnost' stands below 'Član 4.'
                articles[-1] = {"article": current["article"], "part": part, "section": line, "paragraphs": []}
        elif re.match(r"\([A-ZČĆŽŠĐ]", line) and not current["paragraphs"]:
            title, rest = heading(line)
            del current["paragraphs"]
            current |= {"heading": title, "paragraphs": [rest] if rest else []}
        elif re.match(r"\(\d+\) ", line) or not current["paragraphs"]:
            current["paragraphs"].append(line)
        elif LABEL.match(line) or current["paragraphs"][-1].startswith("("):   # an unnumbered line within paragraph (N)
            current["paragraphs"][-1] += "\n" + line
        else:
            current["paragraphs"].append(line)
    if parts != act["parts"]:
        raise SystemExit(f"{parts} chapters, expected {act['parts']}")
    return articles


def squeeze(text: str) -> str:
    return re.sub(r"[\s\-–\"“”]", "", text)


def check_edits(act: dict, edits: list[dict], texts: dict[str, list[str]]) -> None:
    """Every text an edit puts in must stand in the amending act, line by line."""
    known = {number: squeeze(" ".join(lines)) for number, lines in texts.items()}
    for edit in edits:
        new = [edit[k] for k in ("text", "new") if edit.get(k)] + edit.get("paragraphs", [])
        for line in "\n".join(edit.get("printed", new)).split("\n"):
            number = edit["by"].split()[0]
            if squeeze(line).rstrip(".,") not in known[number]:
                raise SystemExit(f"{edit['by']}: not in the text of {number}: {line[:100]!r}")


def build(act: dict, offline: bool) -> None:
    files = {name: text_lines(act, raw_file(act, name, path, offline)) for name, path in act["files"].items()}
    articles = split(act, base_lines(act, files[act["base"]]))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["count"]:
        raise SystemExit(f"irregular article sequence: {problems} ({count_articles(articles)})")
    name = f"fbih-{act['slug']}.json"
    edits = json.loads((HERE / "amendments" / name).read_text(encoding="utf8"))
    check_edits(act, edits, {number: files[f] for number, f in act["amending"].items()})
    log = amend.apply(articles, edits)
    meta = {
        "title": act["title"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": act["gazette"],
        "source_urls": [UPLOADS + urllib.parse.quote(p) for p in act["files"].values()]
        + [PAGE, UPLOADS + urllib.parse.quote(act["consolidation"])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": act["notes"] + [f"Amendments applied (edits in scripts/corpus/amendments/{name}): " + "; ".join(log) + "."],
        "published": act["published"] | {"source": f"the act list of Službene novine Federacije BiH {act['published']['issue']} "
                                         "on sluzbenilist.ba (gazette_toc.py, MH-912), as the gazette page prints it"},
    }
    with (folder(act) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder(act) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: {meta['articles']} articles, {len(log)} edits")


def compare(act: dict, offline: bool) -> None:
    """Prints where the rebuild and the Ministry's unofficial consolidation differ, word by word."""
    theirs: dict[str, list[str]] = {}
    current = ""
    for line in docx_lines(raw_file(act, "consolidation.docx", act["consolidation"], offline), True):
        line = re.sub(r"\s+", " ", line).strip()
        if line.startswith(("V. broj", "V broj")):
            break
        if m := re.fullmatch(r"Član (\d+)\.?", line):
            current = f"čl. {m[1]}"
        elif current and line and not re.match(r"[IVX]+\. +[A-ZČĆŽŠĐ]{3}|[A-C]\. ", line):
            theirs.setdefault(current, []).append(line)
    for a in map(json.loads, (folder(act) / "articles.jsonl").read_text(encoding="utf8").splitlines()[1:]):
        ours = [a[k] for k in ("section", "heading") if k in a and (k == "heading" or act["yu"])] + a["paragraphs"]
        x, y = (re.findall(r"\w+|[^\w\s–\-„“”\"']", "\n".join(t)) for t in (theirs.get(a["article"], []), ours))
        for op, i, j, k, m in difflib.SequenceMatcher(None, x, y, autojunk=False).get_opcodes():
            if op != "equal":
                print(f"{a['article']}: {' '.join(x[i:j])!r} -> {' '.join(y[k:m])!r} (after {' '.join(y[max(0, k - 4):k])!r})")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--only", choices=ACTS)
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="print the differences from the Ministry's unofficial "
                                                               "consolidation (after a build)")
    args = parser.parse_args()
    for key in [args.only] if args.only else ACTS:
        (compare if args.compare else build)(ACTS[key], args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
