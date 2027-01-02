#!/usr/bin/env python3
"""Ingests the Sarajevo Canton decree on medical devices and the canton's rulebooks on health insurance (MH-3104).

  python3 scripts/corpus/ks_health.py [--offline] [--only SLUG] [--dump]

The decree 22/20: gazette pages 1 to 12 with a text layer whose fonts shift the character codes: codes up to 0x61 stand 29
below the character, the others are in MAP. Paragraphs, items and titles are told apart by the indent from the column's edge;
every letter and digit is compared with the lines (check_words). The List of medical devices (pp. 13 to 55) is images: ks_health_list.py
adds it from its transcription (MH-3390). The six amending decrees are applied by amend.py; every inserted text is searched in the amending decree's own
text layer (30/21, 42/22, 1/24; 21/23 in the institute's Word copy), or was typed from the page images (48/22, 39/26).
The rulebooks: typed from page images (scripts/corpus/transcribed/, format in `transcribed`). 36/22 and 53/18 draw their
glyphs as Type 3 fonts: the typed text was compared, letter by letter, with a reading by type3_text.py.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import ks_health_list  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import count_articles  # noqa: E402
from ks_health_notes import NOTES  # noqa: E402

JURISDICTION = "canton-sarajevo"
INSTITUTE = "https://www.kzzosa.ba/wp-content/uploads/"
MINISTRY = "https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
FILES = json.loads((HERE / "ks_health_files.json").read_text(encoding="utf8"))
DECREE = "uredba-o-obimu-uslovima-i-nacinu-ostvarivanja-prava-osiguranih-lica-kantona-sarajevo-na-medicinska-sredstva"
WAITING = "pravilnik-o-zdravstvenim-uslugama-za-koje-se-ne-moze-formirati-lista-cekanja-na-podrucju-kantona-sarajevo"
SICK_PAY = "pravilnik-o-naknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad-na-teret-sredstava-zavoda-zdravstvenog-osiguranja"
ACTS = {
    DECREE: {
        "title": "Uredba o obimu, uslovima i načinu ostvarivanja prava osiguranih lica Kantona Sarajevo na medicinska sredstva",
        "base": "22/20", "amendments": ["30/21", "42/22", "48/22", "21/23", "1/24", "39/26"], "expected": 74},
    SICK_PAY: {
        "title": "Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog "
                 "osiguranja Kantona Sarajevo",
        "base": "42/24", "gazette": "42/24, 45/24", "expected": 15, "typed": "canton-sarajevo-pravilnik-o-naknadi-place-42-24.txt"},
    SICK_PAY + "-25-20": {
        "title": "Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog "
                 "osiguranja Kantona Sarajevo (25/20)",
        "base": "25/20", "expected": 16, "typed": "canton-sarajevo-pravilnik-o-naknadi-place-25-20.txt"},
    "pravilnik-o-utvrdjivanju-prava-osiguranih-osoba-na-medicinsku-rehabilitaciju-uslovima-i-postupku-za-ostvarivanje-tog-prava": {
        "title": "Pravilnik o utvrđivanju prava osiguranih osoba na medicinsku rehabilitaciju, uslovima i postupku za ostvarivanje "
                 "tog prava",
        "base": "32/21", "expected": 9, "typed": "canton-sarajevo-pravilnik-o-medicinskoj-rehabilitaciji-32-21.txt"},
    WAITING: {
        "title": "Pravilnik o zdravstvenim uslugama za koje se ne može formirati lista čekanja na području Kantona Sarajevo",
        "base": "36/22", "amendments": ["40/22"], "expected": 11,
        "typed": "canton-sarajevo-pravilnik-o-listama-cekanja-36-22.txt"},
    "odluka-o-nacinu-i-postupku-koristenja-zdravstvene-zastite-osiguranih-osoba-na-teritoriji-drugog-entiteta-odnosno-distrikta-brcko": {
        "title": "Odluka o načinu i postupku korištenja zdravstvene zaštite osiguranih osoba iz Federacije BiH, na teritoriji drugog "
                 "entiteta odnosno distrikta Brčko BiH",
        "base": "52/24", "expected": 8, "typed": "canton-sarajevo-odluka-o-zdravstvenoj-zastiti-u-drugom-entitetu-52-24.txt"},
    "pravilnik-o-kontroli-propisivanja-izrade-isporuke-preuzimanja-i-koristenja-medicinskih-sredstava": {
        "title": "Pravilnik o kontroli propisivanja, izrade, isporuke, preuzimanja i korištenja medicinskih sredstava",
        "base": "53/18", "expected": 27, "typed": "canton-sarajevo-pravilnik-o-kontroli-medicinskih-sredstava-53-18.txt"},
}
MAP = dict(zip("þãüåÿýâûäĈ", "čšćžđČŠĆŽĐ"))
FIXES = str.maketrans("ĉţĈĊŢ", "čžČđŽ")   # the font of 30/21
ARTICLE = re.compile(r"^Član (\d+)\.$")
PART = re.compile(r"^[IVX]+ - ")
SECTION = re.compile(r"^[A-F]\. [A-ZČĆŽŠĐ]{2}")
# unnumbered paragraphs that open inside an article of numbered ones (each read on the page)
UNNUMBERED = [("49", "Prvi prijedlog")]
letters = lambda text: re.sub(r"[\W_]+", "", text)  # noqa: E731


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(FILES[number]["url"], folder / "raw" / f"SN-KS-{number.replace('/', '-')}.pdf", offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != FILES[number]["sha256"]:
        raise SystemExit(f"{number}: SHA-256 {digest}, expected {FILES[number]['sha256']}")
    return raw


def decode(text: str) -> str:
    return "".join(chr(ord(c) + 29) if 3 <= ord(c) <= 0x61 else MAP.get(c, c) for c in text)


def decree_lines(raw: bytes) -> list[tuple[str, float]]:
    """(text, indent) of the decree's lines from its first division title to its signature block."""
    before, pdf_text.clean = pdf_text.clean, decode
    try:
        pages = [lines for _, (_, _, lines) in zip(range(12), pdf_text.page_lines(raw))]
    finally:
        pdf_text.clean = before
    out = []
    for lines in pages:
        for edge, inside in ((60, lambda x: x < 300), (305, lambda x: x >= 300)):
            out += [(line.text.strip(), line.x0 - edge) for line in lines if inside(line.x0) and line.y <= 745]
    start = next(i for i, (text, _) in enumerate(out) if text == "I - OSNOVNE ODREDBE")
    return out[start:next(i for i, (text, _) in enumerate(out) if text.startswith("Broj 02-04-13850"))]


def join(before: str, text: str) -> str:
    return before + ("" if re.search(r"\w-$", before) else " ") + text   # no word is divided; 'e-', 'stomatološko-' stay


def parse(lines: list) -> list[dict]:
    articles, titles, state, current = [], {"part": "", "section": ""}, None, None
    for text, indent in lines:
        article = ARTICLE.match(text)
        if article:
            current = {"article": f"čl. {article[1]}", **titles, "heading": "", "paragraphs": []}
            articles.append(current)
            state = "heading"
        elif PART.match(text):
            titles, state = {"part": text, "section": ""}, "part"
        elif SECTION.match(text):
            titles, state = {**titles, "section": text}, "section"
        elif state in ("part", "section") and text.isupper():
            titles[state] = join(titles[state], text)
        elif state == "heading" and (text.startswith("(") and not re.match(r"\(\d+\)", text) or current["heading"]
                                     and not current["heading"].endswith(")")):
            current["heading"] = join(current["heading"], text) if current["heading"] else text
        else:
            state, paragraphs = None, current["paragraphs"]
            numbered = bool(paragraphs) and paragraphs[0].startswith("(1)")
            opens = any(text.startswith(start) for number, start in UNNUMBERED if number == current["article"][4:])
            if not paragraphs or re.match(r"\(\d+\) ", text) and indent < 5 or opens:
                paragraphs.append(text)
            elif (re.match(r"\(?[a-zčćžšđ]\) |[A-F] - ", text) and 15 < indent < 25
                  or re.match(r"\d\) ", text) and 35 < indent < 45):
                paragraphs[-1] += "\n" + text
            elif not numbered and 15 < indent < 25 and "\n" not in paragraphs[-1]:
                paragraphs.append(text)
            else:
                paragraphs[-1] = join(paragraphs[-1], text)
    for a in articles:
        for key in ("part", "section", "heading"):
            if not a[key]:
                del a[key]
    return articles


def check_words(lines: list, articles: list[dict]) -> None:
    """Every letter and digit of the lines is in the articles, in the same order."""
    built, seen = "", {"part": "", "section": ""}
    for a in articles:
        for key in seen:
            if a.get(key, "") != seen[key]:
                built += a.get(key, "")
                seen[key] = a.get(key, "")
        built += "Član" + a["article"][4:] + a.get("heading", "") + "".join(a["paragraphs"])
    if letters("".join(text for text, _ in lines)) != letters(built):
        raise SystemExit("the decree's articles differ from its pages")


def transcribed(name: str) -> list[dict]:
    """'Član N.' or 'Prilog N.', then its title in brackets, then one paragraph a line; an indented line is a list item of the
    paragraph above; '## ' a division title; '#' and '===' (a page) are not text."""
    articles, part = [], ""
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        article = ARTICLE.match(line)
        if line.startswith("## "):
            part = line[3:]
        elif line.startswith(("#", "===")):
            continue
        elif article or re.match(r"Prilog \d\.$", line):
            articles.append({"article": f"čl. {article[1]}" if article else line.rstrip("."), **({"part": part} if part else {}),
                             "paragraphs": []})
        elif re.match(r"\((?!\d+\))", line) and not articles[-1]["paragraphs"]:
            articles[-1] = {**articles[-1], "heading": line, "paragraphs": []}
        elif line.startswith("  "):
            articles[-1]["paragraphs"][-1] += "\n" + line.strip()
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def amending_text(number: str, folder: Path, offline: bool) -> str:
    """The amending decree's text layer in one line; quotation marks and spaces as printed."""
    source = "21/23 Word" if number == "21/23" else number
    lines = [line.text for _, _, page in pdf_text.page_lines(fetch(source, folder, offline)) for line in page]
    text = re.sub(r"\s+", " ", " ".join(lines)).translate(FIXES)
    return re.sub(r" S L U Ž B E N E N O V I N E .{0,80}?\d{4}\.(?: Broj \d+ - Strana \d+)?(?= )", "", text)   # running headers


def build(slug: str, offline: bool, dump: bool) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["base"], folder, offline)
    if "typed" in act:
        articles = transcribed(act["typed"])
        read = f"Text from the transcription scripts/corpus/transcribed/{act['typed']}."
    else:
        lines = decree_lines(raw)
        articles = parse(lines)
        check_words(lines, articles)
        read = "Text of 22/20 as extracted, every letter and digit compared with the lines of pp. 1 to 12."
    if [a["article"] for a in articles if a["article"].startswith("čl.")] != [f"čl. {n}" for n in range(1, act["expected"] + 1)]:
        raise SystemExit(f"{act['title']}: articles {[a['article'] for a in articles]}")
    if dump:
        for a in articles:
            print(f"\n## {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print("\n".join("¶ " + p for p in a["paragraphs"]))
        return
    log = []
    if act.get("amendments"):
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        for number in act["amendments"]:
            fetch(number, folder, offline)
        layered = [n for n in act["amendments"] if FILES[n].get("text_layer")]
        texts = {n: amending_text(n, folder, offline) for n in layered}
        usk.check_inserted([e for e in edits if e["by"].split()[0] in layered], texts)
        log = amend.apply(articles, edits)
        if slug == DECREE:
            parts, more = ks_health_list.build(texts)
            articles += parts
            log += more
    numbers = [act["base"], *act.get("amendments", [])]
    base = FILES[act["base"]]
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "bylaw",
        "gazette": "Službene novine Kantona Sarajevo " + act.get("gazette", ", ".join(numbers)),
        "published": {"issue": act["base"], "date": base["date"], "source": base["dated_by"]},
        "source_urls": [FILES[n]["url"] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": NOTES[slug] + [
            "Source: " + "; ".join(f"{n} of {FILES[n]['date']} (SHA-256 {FILES[n]['sha256'][:12]}…)" for n in numbers)
            + f". {read} Recipe: scripts/corpus/ks_health.py.",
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
