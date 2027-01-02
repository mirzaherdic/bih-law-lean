#!/usr/bin/env python3
"""Tests of usk_school_staff.py (MH-3209): points tables read by position, and the closing part without a number."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import pdf_text  # noqa: E402
import usk_school_staff as staff  # noqa: E402


def line(x0, x1, y, text):
    values = {field: 0 for field in pdf_text.Line.__dataclass_fields__}
    return pdf_text.Line(**{**values, "chars": {}, "x0": x0, "x1": x1, "y": y, "size": 12, "text": text})


class PointsTable(unittest.TestCase):
    FIRST = [line(191, 518, 90, "KATEGORIJE AKTIVNOSTI Sati/bodovi"),
             line(108, 491, 80, "Mentorstvo učenicima, studentima i"),
             line(240, 358, 70, "pripravnicima (bodovi)"),
             line(77, 494, 60, "Mentorstvo u projektima (po projektu) 5"),
             line(77, 450, 50, "Učešće u edukaciji (po broju"),
             line(77, 200, 40, "edukacija)"),
             line(77, 185, 30, "od 5 do 10 sati = 1 bod"),
             line(481, 499, 50, "1-4")]
    SECOND = [line(77, 200, 90, "više od 40 sati = 4 bodova"),
              line(77, 126, 80, "Rad u timu"),
              line(486, 538, 80, "1"),
              line(460, 521, 70, "(po učeniku)")]
    ROWS = ["KATEGORIJE AKTIVNOSTI | Sati/bodovi",
            "Mentorstvo učenicima, studentima i pripravnicima (bodovi)",
            "Mentorstvo u projektima (po projektu) | 5",
            "Učešće u edukaciji (po broju edukacija) | 1-4",
            "od 5 do 10 sati = 1 bod",
            "više od 40 sati = 4 bodova",
            "Rad u timu | 1 (po učeniku)"]

    def test_rows(self):
        self.assertEqual(staff.points_rows([], [(1, self.FIRST, 0), (2, self.SECOND, 1)]), self.ROWS)

    def test_cut_puts_the_table_in_its_place(self):
        before, after = line(77, 200, 99, "boduje se kako slijedi:"), line(77, 200, 5, "Član 8.")
        pages = [(0, 800, [before, *self.FIRST, after])]
        spec = {"page": 1, "after": "boduje se", "regions": [(1, 95, 20)]}
        cut, rows = staff.cut_tables(pages, [spec])
        (mark, text), = rows.items()
        self.assertEqual([x.text for x in cut[0][2]], ["boduje se kako slijedi:", mark, "Član 8."])
        self.assertEqual(text.split("\n"), self.ROWS[:5])

    def test_transcription_must_have_the_words_of_the_page(self):
        pages = [(0, 800, [line(77, 200, 99, "slijedi:"), line(77, 200, 50, "a) borac 9")])]
        spec = {"page": 1, "after": "slijedi:", "regions": [(1, 95, 20)], "rows": ["a) borac | 8"]}
        with self.assertRaises(SystemExit):
            staff.cut_tables(pages, [spec])


class ClosingPart(unittest.TestCase):
    def test_entry_without_number(self):
        lines = ["I - OPĆE ODREDBE", "Član 1.", "(Dom)", "Dom je ustanova.", "IV - ZAVRŠNE ODREDBE",
                 "Ovaj Pravilnik stupa na snagu.", "Prestaje da važi raniji."]
        got = staff.split_homes(lines)
        self.assertEqual([a["article"] for a in got], ["čl. 1", "Završne odredbe"])
        self.assertEqual(got[1]["paragraphs"], lines[5:])


if __name__ == "__main__":
    unittest.main()
