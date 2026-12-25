#!/usr/bin/env python3
"""Ingests the two RS rulebooks under the Zakon o državljanstvu Republike Srpske (Službeni glasnik RS 86/14; MH-1767).

  python3 scripts/corpus/rs_citizenship_bylaws.py [--offline]

The Ministry of Administration and Local Self-Government posted the gazette pages 3-5 as 'Microsoft: Print To PDF' copies (Wayback
Machine): digits, punctuation and Latin letters are text, every Cyrillic letter is a filled outline. The texts are transcribed by hand
(scripts/corpus/transcribed/) and checked here against the copy glyph by glyph: from the act's number to the next act's number the
page must have exactly the transcription's characters, in order; each text glyph must be that character, and each outline
shape must stand for one letter only (capital and small forms of one letter may share a shape). So a wrong, missing or extra letter
stops the run. Spaces, hyphens and blanks to fill in are not compared. --offline uses the originals in raw/. Python 3
standard library plus the vendored pypdf wheel.
"""
import argparse
import datetime as dt
import io
import json
import re
import sys
import urllib.parse
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fetch_act  # noqa: E402
import outline_text  # noqa: E402

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
SPLASH = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/muls/PAO/PublishingImages/Pages/Splash/"
EVIDENCE = "Правилник о начину прибављања доказа у поступку за стицање држављ Републике Српске прирођењем и олакшаним прирођењем.pdf"
RECORDS = "Правилник о вођењу евиденција о стицању и престанку држављанства Републике Српске.pdf"


def wayback(stamp: str, name: str) -> str:
    return f"https://web.archive.org/web/{stamp}id_/{SPLASH}{urllib.parse.quote(name)}"


PAGES = wayback("20260106202823", EVIDENCE)    # gazette pp. 3-5, both acts whole
COMMON = [
    "Source: gazette pages 3–5 of Službeni glasnik Republike Srpske 86/14 as the Ministry of Administration and Local Self-Government posted them on "
    "vladars.net ('broj 086.pdf', printed with 'Microsoft: Print To PDF'), read in the Wayback Machine. The Cyrillic letters are outlines, so the text was "
    "transcribed from renderings and then checked glyph by glyph against the outlines (scripts/corpus/rs_citizenship_bylaws.py). (MH-1767)",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2014–2026 (gazette_toc.py --gazette rs --match DRZAVLJANSTV, 2026-12-25) show no act that "
    "amends or repeals it; issues that list no act and whose PDF was not conclusive: 2014: 39, 105; 2016: 75, 99; 2018: 55, 110; 2020: 113; 2021: 3; 2022: 116; 2024: "
    "74, 104.",
]
LOOKALIKES = {("o", "о")}   # a Latin letter the page types inside a Cyrillic word ('oвог', twice) is read as Cyrillic
ACTS = [
    {"slug": "pravilnik-o-nacinu-pribavljanja-dokaza-u-postupku-za-sticanje-drzavljanstva-republike-srpske",
     "title": "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
     "file": "rs-pravilnik-o-nacinu-pribavljanja-dokaza-86-14.txt", "number": "1434", "next": "1435", "articles": 13, "urls": [PAGES],
     "notes": [
         "Issued by the Minister of Administration and Local Self-Government under čl. 11 st. 3, 12 st. 2, 16 and 28 st. 2 of the Zakon o državljanstvu Republike "
         "Srpske (corpus/rs/zakon-o-drzavljanstvu-republike-srpske); 16. 9. 2014 (Broj 10.02-020-1817/14); in force on the eighth day after publication (čl. 13).",
         "Kept as published: 'странац' is used from čl. 2 and 'Закон' from čl. 7, but both are defined in čl. 8 st. 1; 'уручења једног примјерка странци' (čl. 12 st. 3); 'димензија 210 мм · 290 мм' "
         "(čl. 12 st. 1). The Latin 'o' typed in 'овог' in čl. 8 st. 3 and čl. 11 st. 3 is read as Cyrillic. The form of the guarantee is the entry 'Prilog 1', one paragraph per printed line or paragraph, '___' for a blank."]},
    {"slug": "pravilnik-o-vodjenju-evidencija-o-sticanju-i-prestanku-drzavljanstva-republike-srpske",
     "title": "Правилник о вођењу евиденција о стицању и престанку држављанства Републике Српске",
     "file": "rs-pravilnik-o-vodjenju-evidencija-86-14.txt", "number": "1435", "next": "1436", "articles": 10,
     "urls": [PAGES, wayback("20260106231639", RECORDS)],
     "notes": [
         "Issued by the Minister of Administration and Local Self-Government, by its own words under čl. 34 st. 2 of the Zakon o državljanstvu Republike Srpske "
         "(corpus/rs/zakon-o-drzavljanstvu-republike-srpske; the power to prescribe the records is in its st. 4); 16. 9. 2014 (Broj 10.2-020-1817/14, the same number as the "
         "rulebook on evidence but for '10.2' and '10.02'); in force on the eighth day after publication (čl. 10).",
         "The second URL is the ministry's own copy of page 5 under this rulebook's name; the text was checked against the first, which has the same page."]},
]


def transcription(name: str) -> list[str]:
    lines = (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines()
    return [line for line in lines if line and not line.startswith(("#", "==="))]


def glyphs(raw: bytes, number: str, following: str) -> list[dict]:
    """The page's glyphs in reading order between two act numbers; spaces, hyphens and rules left out."""
    items = []
    for page in outline_text.pypdf.PdfReader(io.BytesIO(raw)).pages:
        found = [g for g in outline_text.page_glyphs(page) if g["y0"] < 755 and g["y1"] - g["y0"] < 30 and g["x1"] - g["x0"] < 30]
        if not items:   # the first page: a form of another act stands above, over both columns
            found = [g for g in found if g["y0"] < 332]
        for column in outline_text.page_columns(found):
            for line in outline_text.group_lines(column):
                items += [g for g in line if g["kind"] == "o" or g["ch"] not in " -\u00ad_"]
    text = "".join(g["ch"] if g["kind"] == "t" else "\0" for g in items)
    start, end = text.index(number) + len(number), text.index(following)
    return items[start:end]


def check(lines: list[str], items: list[dict]) -> int:
    """Raises unless the transcription and the glyphs agree one to one; returns the number of glyphs compared."""
    chars = [c for c in "".join(lines) if c not in " -_"]
    shapes: dict[str, dict[str, list[int]]] = defaultdict(lambda: defaultdict(list))
    problems = []
    for i, (char, glyph) in enumerate(zip(chars, items)):
        context = "".join(chars[max(0, i - 15):i]) + "[" + char + "]" + "".join(chars[i + 1:i + 10])
        if glyph["kind"] == "t":
            if glyph["ch"] != char and (glyph["ch"], char) not in LOOKALIKES:
                problems.append(f"text glyph {glyph['ch']!r}: {context}")
        elif not re.match(r"[\u0400-\u04ff]", char):
            problems.append(f"outline where the transcription has no Cyrillic letter: {context}")
        else:
            shapes[glyph["key"]][char.lower()].append(i)
    for key, letters in shapes.items():
        if len(letters) > 1:
            rare = min(letters, key=lambda c: len(letters[c]))
            at = letters[rare][0]
            problems.append(f"one shape, letters { {c: len(p) for c, p in letters.items()} }: {''.join(chars[max(0, at - 15):at + 10])}")
    if len(chars) != len(items):
        problems.append(f"{len(chars)} characters transcribed, {len(items)} glyphs printed")
    if problems:
        raise SystemExit("\n".join(problems[:25]))
    return len(chars)


def split(lines: list[str]) -> list[dict]:
    """The preamble, the articles and the form of the guarantee."""
    end = next(i for i, line in enumerate(lines) if line.startswith("Број: 10."))
    entries = [{"article": "preambula", "paragraphs": [lines[0]]}]
    entries += fetch_act.split_articles(fetch_act.normalise("\n".join(lines[3:end])))
    form = lines[end + 3:]
    if form:
        entries.append({"article": "Prilog 1", "heading": "Гаранција", "paragraphs": form[1:]})
    return entries


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    raw = b""
    for act in ACTS:
        folder = ROOT / "corpus" / "rs" / act["slug"]
        original = folder / "raw" / "sluzbeni-glasnik-rs-86-14-str-3-5.pdf"
        original.parent.mkdir(parents=True, exist_ok=True)
        if not args.offline:
            raw = raw or fetch_act.download(PAGES)[0]
            original.write_bytes(raw)
        lines = transcription(act["file"])
        compared = check(lines, glyphs(original.read_bytes(), act["number"], act["next"]))
        entries = split(lines)
        numbered = [e["article"] for e in entries if e["article"].startswith("čl.")]
        if numbered != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
            raise SystemExit(f"unexpected articles {numbered}")
        meta_file = folder / "meta.json"
        old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
        now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
        meta = {"title": act["title"], "jurisdiction": "rs", "rank": "bylaw", "gazette": "Službeni glasnik Republike Srpske 86/14",
                "source_urls": act["urls"], "fetched_at": old.get("fetched_at", now) if args.offline else now, "consolidated": False,
                "articles": len(numbered),
                "published": {"issue": "86/14", "date": "2014-09-29",
                              "source": "act list of Službeni glasnik Republike Srpske 86/14 ('29. септембар 2014.', gazette_toc.py --gazette rs)"},
                "notes": act["notes"] + COMMON}
        meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
        with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
            for entry in entries:
                out.write(json.dumps(entry, ensure_ascii=False) + "\n")
        print(f"corpus/rs/{act['slug']}: {len(numbered)} articles, {compared} glyphs agree")
    return 0


if __name__ == "__main__":
    sys.exit(main())
