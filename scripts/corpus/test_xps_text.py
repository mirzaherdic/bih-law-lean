"""Tests of xps_text.py, the reader of XPS files whose letters are outlines (MH-2893)."""
import hashlib
import io
import json
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import xps_text as xt  # noqa: E402


def glyph(ch, x0, x1, y=100.0, kind="o"):
    return {"kind": kind, "ch": ch, "x0": x0, "x1": x1, "y0": y - 6, "y1": y}


def package(page: str) -> bytes:
    out = io.BytesIO()
    with zipfile.ZipFile(out, "w") as archive:
        archive.writestr("Documents/1/Pages/1.fpage", page)
    return out.getvalue()


PAGE = ('<FixedPage><Path Fill="#000" Data="F1 M 10,90 L 14,90 14,100 Z" /><Path Stroke="#000" Data="M 0,0 L 9,0" />'
        '<Glyphs FontRenderingEmSize="10" OriginX="14.2" OriginY="100" UnicodeString=" 7" Indices="3,25;26,50" /></FixedPage>')


class Read(unittest.TestCase):
    def table(self, raw, ops="M1L2Z", digest=None):
        file = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False, encoding="utf8")
        self.addCleanup(Path(file.name).unlink)
        with file:
            json.dump({"sha256": digest or hashlib.sha256(raw).hexdigest(),
                       "shapes": [{"ops": ops, "heights": [10], "char": "ц"}]}, file)
        return Path(file.name)

    def test_outline_and_text_in_one_line(self):
        raw = package(PAGE)
        (items,) = xt.read(raw, self.table(raw))
        self.assertEqual([line["text"] for line in xt.lines(items)], ["ц 7"])   # the rule is no glyph

    def test_unknown_shape_stops(self):
        raw = package(PAGE)
        with self.assertRaises(SystemExit):
            xt.read(raw, self.table(raw, ops="M1C3Z"))

    def test_other_file_stops(self):
        raw = package(PAGE)
        with self.assertRaises(SystemExit):
            xt.read(raw, self.table(raw, digest="0" * 64))


class Lines(unittest.TestCase):
    def test_operators(self):
        self.assertEqual(xt.operators("F 1 M 1,2 C 1,2 3,4 5,6 Z"), "M1C3Z")

    def test_gap_is_a_space_but_not_between_digits(self):
        items = [glyph("а", 0, 4), glyph("к", 8, 12), glyph("1", 16, 20, kind="t"), glyph("2", 24, 28, kind="t")]
        self.assertEqual(xt.lines(items)[0]["text"], "а к 12")

    def test_two_lines(self):
        items = [glyph("к", 0, 4, 112), glyph("а", 0, 4, 100)]
        self.assertEqual([line["text"] for line in xt.lines(items)], ["а", "к"])

    def test_join_divided_word(self):
        self.assertEqual(xt.join(["имо-", "вина", "Агенције"]), "имовина Агенције")


if __name__ == "__main__":
    unittest.main()
