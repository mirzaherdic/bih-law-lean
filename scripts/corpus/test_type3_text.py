"""Tests of type3_text.py, the reader of PDFs set in Type 3 fonts without Unicode maps (MH-808)."""
import hashlib
import io
import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import type3_text as t3  # noqa: E402
import pypdf  # noqa: E402  (the vendored one, put on sys.path by pdf_text)
from pypdf.generic import (ArrayObject, DecodedStreamObject, DictionaryObject, FloatObject, NameObject,  # noqa: E402
                           NumberObject)

DRAWINGS = {"/2": b"500 0 0 0 400 700 d1\n0 0 m 400 0 l 200 700 l f", "/3": b"500 0 0 0 300 700 d1\n0 0 300 700 re f"}


def stream(data: bytes) -> DecodedStreamObject:
    out = DecodedStreamObject()
    out.set_data(data)
    return out


def small_pdf(content: bytes) -> bytes:
    """One page in a Type 3 font whose codes 2 and 3 are the two drawings; every advance is one em."""
    writer = pypdf.PdfWriter()
    page = writer.add_blank_page(200, 200)
    procs = DictionaryObject({NameObject(n): writer._add_object(stream(d)) for n, d in DRAWINGS.items()})
    font = DictionaryObject({
        NameObject("/Type"): NameObject("/Font"), NameObject("/Subtype"): NameObject("/Type3"),
        NameObject("/FontBBox"): ArrayObject([NumberObject(n) for n in (0, 0, 1000, 1000)]),
        NameObject("/FontMatrix"): ArrayObject([FloatObject(n) for n in (0.001, 0, 0, 0.001, 0, 0)]),
        NameObject("/CharProcs"): procs, NameObject("/FirstChar"): NumberObject(2), NameObject("/LastChar"): NumberObject(3),
        NameObject("/Widths"): ArrayObject([NumberObject(1000)] * 2),
        NameObject("/Encoding"): DictionaryObject({NameObject("/Differences"): ArrayObject(
            [NumberObject(2), NameObject("/2"), NameObject("/3")])})})
    page[NameObject("/Resources")] = DictionaryObject({NameObject("/Font"): DictionaryObject(
        {NameObject("/F1"): writer._add_object(font)})})
    page[NameObject("/Contents")] = writer._add_object(stream(content))
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


def table_for(raw: bytes) -> dict:
    a, b = (t3.key_of(stream(DRAWINGS[n])) for n in ("/2", "/3"))
    return {"files": {"small": hashlib.sha256(raw).hexdigest()}, "glyphs": {a: "a", b: "b"}, "advance": {a: 0.5, b: 0.5}}


class Type3(unittest.TestCase):
    # 'ab' set half an em apart, then 'a' after a gap of 0.4 em
    RAW = small_pdf(b"BT /F1 10 Tf 20 100 Td <02> Tj 5 0 Td <03> Tj 9 0 Td <02> Tj ET")

    def test_key_leaves_out_the_advance(self):
        same = DRAWINGS["/2"].replace(b"500 0 0 0 400 700", b"900 0 0 0 1 1")
        self.assertEqual(t3.key_of(stream(DRAWINGS["/2"])), t3.key_of(stream(same)))
        self.assertNotEqual(t3.key_of(stream(DRAWINGS["/2"])), t3.key_of(stream(DRAWINGS["/3"])))

    def test_letters_and_word_spaces(self):
        lines = [line.text for _, _, ls in t3.page_lines(self.RAW, table_for(self.RAW)) for line in ls]
        self.assertEqual(lines, ["ab a"])

    def test_unknown_drawing_or_file_stops(self):
        table = table_for(self.RAW)
        short = {**table, "glyphs": dict(list(table["glyphs"].items())[:1])}
        with self.assertRaises(SystemExit):
            t3.page_lines(self.RAW, short)
        with self.assertRaises(SystemExit):
            t3.page_lines(self.RAW, {**table, "files": {}})

    def test_table_of_the_gazette(self):
        table = json.loads((Path(t3.__file__).parent / "outline_glyphs/ks-sluzbene-novine-type3.json").read_text("utf8"))
        self.assertTrue(set(table["advance"]) <= set(table["glyphs"]))
        self.assertTrue(all(len(sha) == 64 for sha in table["files"].values()))


if __name__ == "__main__":
    unittest.main()
