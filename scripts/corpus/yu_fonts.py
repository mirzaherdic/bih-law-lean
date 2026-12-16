#!/usr/bin/env python3
"""Which fonts a PDF draws its text in, and whether an old YU font among them shows Cyrillic or Latin letters.

  python3 scripts/corpus/yu_fonts.py FILE.pdf [FILE.pdf …] [--pages A-B] [--json]

Old gazette pages (Službeni glasnik Republike Srpske about 2002-2008, Službene novine Federacije BiH, Službeni
glasnik BiH of the same years) are set in "YU" fonts that draw letters on ASCII code points. The Latin YU font and
the Cyrillic one ("CirTimes New Roman") give the same text layer ("zemqi{ne kwige", "Slu`beni glasnik"), so the text
layer alone cannot tell which script the page shows (MH-402, MH-407). The font can:

  - its name: the Cyrillic YU font is called "CirTimes…" ("CirTimes_New_Roman", "CirTimes New Roman,Bold");
  - its glyph widths (/Widths, per mille of the font size): a Cyrillic face draws i as и, l as л and f as ф, about
    490-540, 490-510 and 640-685 wide (CirTimes New Roman; "Times-C", the Serbian edition of Službeni glasnik BiH
    2003), where a Latin Times draws i, l and f about 278, 278 and 333 wide.

For each font this prints the base font (subset prefix removed), the widths of i, l and f, how many glyphs the
pages draw in it, a sample of that text, and a verdict:

  cyrillic-yu   the name contains "CirTimes", or i and l are wider than 400 and f wider than 550 in a font whose
                letters a-z have at least 5 different widths (a Cyrillic face on ASCII keys; a table of one or two
                widths is a placeholder for glyphs the font lacks, as in the form-field font "CHelv", 750 each);
  latin-yu      a Latin face whose text, mostly ASCII letters, uses the YU font's code points for letters ('~' č,
                '{' š, '`' ž, …);
  plain         neither: an ordinary font (its text is what it shows).

yu_font.cyrillic_paragraphs() decodes text drawn in a cyrillic-yu font to Cyrillic; yu_font.decode() reads a
latin-yu font. Read-only: nothing is written.
"""
import argparse
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

CYRILLIC_NAME = "CirTimes"
NARROW_MAX = 400           # per mille: i and l wider than this are и and л
WIDE_F = 550               # f wider than this is ф
DISTINCT = 5               # a real face has at least this many different widths for a-z
YU_CODES = set("~{}`|^@[]\\")
SAMPLE = 60


def widths(font_dict) -> dict[str, int | None]:
    """Widths of a-z from a simple font's /Widths (None where the font has no width for the code)."""
    out: dict[str, int | None] = {}
    first = font_dict.get("/FirstChar")
    table = font_dict.get("/Widths")
    table = table.get_object() if table is not None and hasattr(table, "get_object") else table
    for letter in "abcdefghijklmnopqrstuvwxyz":
        index = ord(letter) - int(first) if first is not None else -1
        out[letter] = int(table[index]) if table is not None and 0 <= index < len(table) else None
    return out


def font_dicts(reader) -> dict[str, object]:
    """Base font name (subset prefix removed) -> font dictionary, for the fonts of every page and form XObject."""
    found: dict[str, object] = {}
    seen: set[int] = set()

    def walk(resources) -> None:
        if resources is None:
            return
        resources = resources.get_object()
        if id(resources) in seen:
            return
        seen.add(id(resources))
        fonts = resources.get("/Font")
        if fonts is not None:
            for ref in fonts.get_object().values():
                font = ref.get_object()
                name = re.sub(r"^[A-Z]{6}\+", "", str(font.get("/BaseFont", "?")).lstrip("/"))
                found.setdefault(name, font)
        xobjects = resources.get("/XObject")
        if xobjects is not None:
            for ref in xobjects.get_object().values():
                xobject = ref.get_object()
                if xobject.get("/Subtype") == "/Form":
                    walk(xobject.get("/Resources"))

    for page in reader.pages:
        walk(page.get("/Resources"))
    return found


def verdict(name: str, w: dict[str, int | None], text: str) -> str:
    if CYRILLIC_NAME.lower() in name.lower().replace(" ", "").replace("_", "").replace(".", ""):
        return "cyrillic-yu"
    known = {v for v in w.values() if v}
    if (len(known) >= DISTINCT and (w["i"] or 0) > NARROW_MAX and (w["l"] or 0) > NARROW_MAX
            and (w["f"] or 0) > WIDE_F):
        return "cyrillic-yu"
    letters = sum(1 for i, c in enumerate(text) if c in YU_CODES and (
        (i > 0 and text[i - 1].isalpha()) or (i + 1 < len(text) and text[i + 1].isalpha())))
    ascii_letters = sum(1 for c in text if c.isascii() and c.isalpha())
    other_letters = sum(1 for c in text if not c.isascii() and c.isalpha())
    return "latin-yu" if letters and ascii_letters > other_letters else "plain"


def survey(raw: bytes, pages: tuple[int, int] | None = None) -> list[dict]:
    """One record per font: name, widths, glyphs drawn (on the pages chosen), sample and verdict."""
    from pdf_text import PageReader, pypdf  # noqa: PLC0415  (the vendored wheel)
    reader = pypdf.PdfReader(io.BytesIO(raw))
    dicts = font_dicts(reader)
    interpreter = PageReader(reader)
    drawn: dict[str, list[str]] = {}
    for number, page in enumerate(reader.pages, 1):
        if pages and not pages[0] <= number <= pages[1]:
            continue
        for piece in interpreter.page(page):
            drawn.setdefault(piece.font, []).append(piece.text)
    out = []
    for name in sorted(set(dicts) | set(drawn)):
        text = "".join(drawn.get(name, []))
        w = widths(dicts[name]) if name in dicts else dict.fromkeys("abcdefghijklmnopqrstuvwxyz")
        sample = re.sub(r"\s+", " ", text).strip()[:SAMPLE]
        out.append({"font": name, "widths": {k: w[k] for k in "ilf"}, "glyphs": len(text.replace(" ", "")), "sample": sample,
                    "verdict": verdict(name, w, text)})
    return out


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("files", nargs="+", type=Path)
    parser.add_argument("--pages", help="only count glyphs on these pages (1-based, e.g. 3-7)")
    parser.add_argument("--json", action="store_true", help="print JSON lines, one per file")
    args = parser.parse_args()
    pages = tuple(int(p) for p in args.pages.split("-")) if args.pages else None
    for path in args.files:
        records = survey(path.read_bytes(), pages)
        if args.json:
            print(json.dumps({"file": str(path), "fonts": records}, ensure_ascii=False))
            continue
        print(path)
        for r in records:
            w = r["widths"]
            print(f"  {r['verdict']:<12} {r['font']:<36} i {w['i']} l {w['l']} f {w['f']}  "
                  f"{r['glyphs']} glyphs  {r['sample']!r}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
