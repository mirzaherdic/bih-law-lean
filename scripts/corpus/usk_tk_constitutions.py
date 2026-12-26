#!/usr/bin/env python3
"""Ingests the constitutions of Unsko-sanski kanton and of Tuzlanski kanton (MH-2311):

  python3 scripts/corpus/usk_tk_constitutions.py [usk|tk] [--offline] [--dump]

  * usk: Ustav Unsko-sanskog kantona, the official consolidated text of 1/04 (the constitution of 1995 with the amendments to 11/03),
         with Amendments I to VIII of 11/04 applied by amend.py.
  * tk:  Ustav Tuzlanskog kantona, the text of 7/97 (Bosnian edition) with Amendments I to LXXXII (3/99 to 10/04) applied by amend.py.
         The result is compared, article by article, with the unofficial consolidated text on the Assembly's site: the articles whose
         words differ must be those the notes record.

The paragraphs are read from the gazette's layout: a paragraph starts with an indented line, "(1)", "a)" or "-". Every paragraph an edit
writes must stand in the gazette's text of the amendments (letters and digits compared), and every word it inserts too. The files are tied
to their SHA-256. Notes and misprints put right: usk_tk_constitutions_notes.py. --offline uses the files in raw/. Python 3 standard library
and pypdf (pdf_text.py).
"""
import argparse
import collections
import datetime as dt
import difflib
import hashlib
import html
import io
import json
import logging
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
from attorney_appointments import check_edits  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402
from k10_zp_constitutions import check_paragraphs, squash  # noqa: E402
from usk_education import fetch  # noqa: E402
from usk_tk_constitutions_notes import ACTS  # noqa: E402
from zp_civil_service import pages_of  # noqa: E402

HEAD = re.compile(r"Član (\d+|l)([a-c]?)\.")
MARK = re.compile(r"\(\d\)|\([a-z]\)|[a-z]\) |- [a-z]")
ITEM = re.compile(r"\([a-z]\)|[a-z]\) |- ")
MIDDLE, INDENT = 297, 8                    # the gutter between the two columns; the least indentation of a first line, in points
COMPOUND = re.compile(r"(?:Unsko|Tuzlansko|unsko|tuzlansko)-$")
# the letters the fonts of the Tuzla gazette draw under ASCII codes
YUSCII = str.maketrans({"~": "č", "`": "ž", "‘": "ž", "{": "š", "}": "ć", "|": "đ", "^": "Č", "@": "Ž", "[": "Š", "]": "Ć", "\\": "Đ"})
# Windows-1250 codes of the Bihać gazette's fonts, whose files name no encoding
CP1250 = {0x8A: "Scaron", 0x8E: "Zcaron", 0x9A: "scaron", 0x9E: "zcaron", 0xC6: "Cacute", 0xC8: "Ccaron", 0xD0: "Dcroat", 0xE6: "cacute",
          0xE8: "ccaron", 0xF0: "dcroat", 0x84: "quotedblbase", 0x93: "quotedblleft", 0x94: "quotedblright", 0x96: "endash", 0x97: "emdash"}


def with_encoding(raw: bytes) -> bytes:
    """The file with Windows-1250 written into every font that names no encoding of its own."""
    from pypdf import PdfReader, PdfWriter
    from pypdf.generic import ArrayObject, DictionaryObject, NameObject, NumberObject
    writer = PdfWriter(clone_from=PdfReader(io.BytesIO(raw)))
    for page in writer.pages:
        for reference in page["/Resources"]["/Font"].values():
            font = reference.get_object()
            if "/ToUnicode" not in font:
                font[NameObject("/Encoding")] = DictionaryObject({
                    NameObject("/Type"): NameObject("/Encoding"), NameObject("/BaseEncoding"): NameObject("/WinAnsiEncoding"),
                    NameObject("/Differences"): ArrayObject(x for c, n in CP1250.items() for x in (NumberObject(c), NameObject("/" + n)))})
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


def paragraphs(raw: bytes, spec: dict) -> list[str]:
    """The paragraphs of a gazette file from the one that starts with `first` to the one before `end`, headings as '# …'."""
    bihac = spec["gazette"] == "usk"
    lines = []
    raw = pages_of(raw, 1, spec["pages"])
    for number, (_, _, page) in enumerate(pdf_text.page_lines(with_encoding(raw), skip_white=True) if bihac else pdf_text.page_lines(raw)):
        for t in page:
            if t.y < 760 and t.text.strip():
                text = " ".join((t.text if bihac else t.text.translate(YUSCII)).split())
                lines.append(((number, t.x0 > MIDDLE), t.x0, t.font_start in spec["bold"] or "Bold" in t.font_start, text))
    margins: dict = {}
    for column, x, _, _ in lines:
        margins.setdefault(column, collections.Counter())[round(x)] += 1
    left = {c: min(x for x, n in m.items() if n >= .3 * max(m.values())) for c, m in margins.items()}
    out: list[str] = []
    before = (False, False, False)                                  # bold, article heading, marked paragraph
    for column, x, bold, text in lines:
        head, marked = bool(HEAD.fullmatch(text)), bool(MARK.match(text))
        indented = x - left[column] > INDENT
        if bihac and out and before[2]:                             # there the lines after "(1)" and "a)" hang
            indented = indented and out[-1][-1] in ".;:," and not text[0].islower()
        if not out or head or before[1] or bold != before[0] or marked or indented:
            out.append(("# " if bold else "") + text)
            before = (bold, head, marked)
        elif out[-1][-1] == "-" and not COMPOUND.search(out[-1]) and out[-1][-2:] != " -":
            out[-1] = out[-1][:-1] + text
        else:
            out[-1] += ("" if COMPOUND.search(out[-1]) else " ") + text
    text = "\n".join(out)
    for old, new in spec.get("layout", []):
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    out = text.split("\n")
    first = next(i for i, t in enumerate(out) if t.removeprefix("# ").startswith(spec["first"]))
    return out[first:next(i for i in range(first, len(out)) if out[i].removeprefix("# ").startswith(spec["end"]))]


def split(lines: list[str], titles: dict[str, tuple], chapters: bool) -> list[dict]:
    """The articles; `titles` gives each printed heading the part and section it opens. With `chapters` the articles are numbered anew in each."""
    articles = [{"article": "preambula", "paragraphs": []}]
    part = section = ""
    seen, heading = set(), ""
    for t in lines:
        plain = t.removeprefix("# ")
        if m := HEAD.fullmatch(plain):
            number = ("1" if m[1] == "l" else m[1]) + m[2]
            prefix = ".".join(re.findall(r"(?:^|/ )([IVXABC]+)\b", part)) + "." if chapters else ""
            articles.append({"article": f"čl. {prefix}{number}", "part": part} | ({"section": section} if section else {}) | {"paragraphs": []})
            heading = ""
        elif t != plain:
            heading = f"{heading} {plain}".strip()
            if heading in titles:
                part, section = titles[heading]
                seen.add(heading)
                heading = ""
        elif ITEM.match(t) and articles[-1]["paragraphs"]:
            articles[-1]["paragraphs"][-1] += "\n" + t
        else:
            articles[-1]["paragraphs"].append(t)
    if missing := set(titles) - seen:
        raise SystemExit(f"titles not found: {missing}")
    return articles


def web_articles(raw: bytes) -> dict[str, str]:
    """The words of each article of the Assembly's unofficial text, headings of divisions left out."""
    text = html.unescape(re.sub(r"<[^>]+>", "\n", raw.decode("utf8")))
    text = text[text.index("Uvjereni da"):text.index("dok se Aneks 7. u potpunosti ne provede") + 60]
    text = text.replace("USTAV TUZLANSKOG KANTONA", "").replace("(neslužbeni prećišćeni tekst)", "")
    text = re.sub(r"Član(?:ovi)?\s+\d+\.\s*-\s*(?:\d+\.\s*)?briš[eu] se", "", text)
    parts = re.split(r"\n\s*Član\s+(\d+\s*[a-c]?)\s*\.?[\s·]*(?=\n)", text)
    out = {"preambula": parts[0]}
    for number, body in zip(parts[1::2], parts[2::2]):
        out["čl. " + re.sub(r"\s", "", number)] = body
    return out


def plain(text: str) -> str:
    """The letters and digits, without case, and with the site's 'dj' for 'đ' and its 'utvđen' evened out."""
    return squash(text).lower().replace("đ", "dj").replace("utvdj", "utvrdj")


def compare(articles: list[dict], act: dict, raw: bytes, dump: bool) -> None:
    """The articles whose words differ from the unofficial text are exactly those recorded."""
    other = web_articles(raw)
    titles = {squash(t) for a in articles for t in re.split(r" / ", a.get("part", "")) + [a.get("section", "")]} - {""}
    found = []
    for a in articles:
        theirs = [t for t in other.get(a["article"], "").split("\n") if squash(t) and squash(t) not in titles]
        ours, theirs = " ".join(a["paragraphs"]).split(), " ".join(theirs).split()
        if plain("".join(ours)) != plain("".join(theirs)):
            found.append(a["article"])
            if dump:
                pairs = difflib.SequenceMatcher(None, [plain(t) for t in ours], [plain(t) for t in theirs], autojunk=False).get_opcodes()
                print(a["article"], *(f"{' '.join(ours[i:j])!r} / {' '.join(theirs[k:n])!r}" for op, i, j, k, n in pairs if op != "equal"), sep="\n  ")
    if found != act["differ"]:
        raise SystemExit(f"articles that differ from the unofficial text: {found}")


def build(act: dict, offline: bool, dump: bool) -> None:
    folder = ROOT / "corpus" / act["jurisdiction"] / act["slug"]
    raws = {}
    for name, spec in act["files"].items():
        path = folder / "raw" / name
        raws[name] = fetch(spec["url"], path, offline or path.exists())
        if spec.get("sha256") and hashlib.sha256(raws[name]).hexdigest() != spec["sha256"]:
            raise SystemExit(f"{name} is not the file read (SHA-256 {hashlib.sha256(raws[name]).hexdigest()})")
    base, *later = [name for name in act["files"] if "gazette" in act["files"][name]]
    articles = split(paragraphs(raws[base], act["files"][base]), act["titles"], act["chapters"])
    if len(articles) != act["base_entries"]:
        raise SystemExit(f"{len(articles)} entries in the first text")
    law = "\n".join(t for name in later for t in paragraphs(raws[name], act["files"][name]))
    edits = json.loads((HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
    check_edits(edits, law)
    check_paragraphs(edits, law)
    amend.apply(articles, edits)
    if "differ" in act:
        compare(articles, act, raws["ustav.html"], dump)
    if problems := [p for p in check_sequence(articles) if not p.endswith("has no text")] if not act["chapters"] else []:
        raise SystemExit(f"{problems}")
    empty = [a["article"] for a in articles if not a["paragraphs"]]
    if empty != list(act["repealed"]):
        raise SystemExit(f"articles without text {empty}, recorded {list(act['repealed'])}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a.get('part')} | {a.get('section')}]"] + [f"¶ {p}" for p in a["paragraphs"]]))
        return
    meta = {"title": act["title"], "jurisdiction": act["jurisdiction"], "rank": "constitution", "gazette": act["gazette"],
            "source_urls": [s["url"] for s in act["files"].values()] + act.get("more_urls", []),
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"), "consolidated": False}
    if not act["chapters"]:
        meta["paragraphs_by_position"] = True
    meta |= {"articles": count_articles(articles), "notes": act["notes"], "published": act["published"], "repealed": act["repealed"]}
    old = folder / "meta.json"
    if old.exists() and (kept := json.loads(old.read_text(encoding="utf8")).get("validity")):
        meta["validity"] = kept                         # written by hand (corpus/README.md, "Validity dates")
    order = ("article", "part", "section", "paragraphs")
    (folder / "articles.jsonl").write_text("".join(
        json.dumps({k: a[k] for k in order if a.get(k) or k == "paragraphs"}, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{act['slug']}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("act", nargs="?", choices=sorted(ACTS), help="one act only")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles")
    args = parser.parse_args()
    logging.getLogger("pypdf").setLevel(logging.ERROR)      # it warns of every CFF font; only the text is used
    for name in [args.act] if args.act else list(ACTS):
        build(ACTS[name], args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
