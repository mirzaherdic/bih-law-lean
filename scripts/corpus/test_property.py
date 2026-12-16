"""Tests for property.py (MH-135). Run: python3 -m unittest discover -s scripts/corpus"""
import unittest
from unittest import mock

import property as prop


class RejoinTest(unittest.TestCase):
    def test_joins_lines_that_start_no_item(self):
        articles = [{"article": "čl. 1", "paragraphs": [
            "(1) Ako vlasnik\n(suvlasnici, zajedničari) nije drugačije odredio.",
            "(2) Pravo\n.",
            "(3) Smatra se:\n1) prvo,\n2) drugo."]}]
        notes = prop.rejoin({}, articles)
        self.assertEqual(articles[0]["paragraphs"], [
            "(1) Ako vlasnik (suvlasnici, zajedničari) nije drugačije odredio.",
            "(2) Pravo.",
            "(3) Smatra se:\n1) prvo,\n2) drugo."])
        self.assertIn("(2×)", notes[0])

    def test_keeps_lines_of_a_form(self):
        articles = [{"article": "čl. 95", "paragraphs": ["Forma:\nPOTVRDA\nDATUM"]}]
        self.assertEqual(prop.rejoin({"keep_lines": ["čl. 95"]}, articles), [])
        self.assertEqual(articles[0]["paragraphs"], ["Forma:\nPOTVRDA\nDATUM"])


class LabelsTest(unittest.TestCase):
    PAGE = ('<html><head><meta charset="windows-1250"></head><body><p>Glava II<br>SUVLASNIŠTVO</p>'
            '<ol start="1" type="1"><li>Suvlasništvo</li></ol><p>Član 25.</p><p>Pojam</p><p>(1) Tekst.</p>'
            '<ol><li>Upravnik</li></ol><p>Član 34.</p></body></html>').encode("windows-1250")

    def read(self, labels):
        act = {"slug": "test", "labels": labels}
        with mock.patch.object(prop.labour_bylaws, "source", return_value=self.PAGE):
            return prop.read_register(act, True)

    def test_writes_each_label(self):
        lines, notes = self.read([("1.", "Suvlasništvo"), ("a)", "Upravnik")])
        self.assertIn("1. Suvlasništvo", lines)
        self.assertIn("a) Upravnik", lines)
        self.assertIn("2 sub-titles", notes[-1])

    def test_refuses_a_label_for_another_title(self):
        with self.assertRaises(SystemExit):
            self.read([("1.", "Suvlasništvo"), ("a)", "Zaštita suvlasništva")])


if __name__ == "__main__":
    unittest.main()
