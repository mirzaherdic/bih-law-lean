"""Offline tests for fbih_constitution_amendments.py: python3 -m unittest discover -s scripts/corpus"""
import unittest

import fbih_constitution_amendments as fca
from fetch_act import html_lines

PAGE = """<html><body><nav><a>Početna</a></nav>
<div>02.10.2022</div><div>OHR</div>
<h1>Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine</h1>
<p>Br. 06/22</p>
<p><strong>Koristeći se</strong> ovlaštenjima koja su visokom predstavniku dana;</p>
<p><strong>Uzimajući u obzir</strong> sve prethodno navedeno, visoki predstavnik ovim donosi sljedeću odluku:</p>
<p>ODLUKA</p><p>kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine</p>
<p>Ova Odluka stupa na snagu odmah.</p>
<p>Sarajevo, 2. oktobra 2022.</p><p>Christian Schmidt</p><p>Visoki predstavnik</p>
<p>AMANDMANI NA USTAV</p><p>FEDERACIJE BOSNE I HERCEGOVINE</p>
<p>Ustav Federacije Bosne i Hercegovine mijenja se i glasi:</p>
<p>Amandman CXXIV</p><p>Član IV.D.1. mijenja se i glasi:</p>
<p>“(1) Od niže navedenih funkcija najviše jedna se može popuniti:</p>
<p>Premijer/predsjednik Vlade;</p><p>Predsjedavajući Doma naroda.</p>
<p>(2) Predsjednik Federacije i premijer ne mogu biti iz reda istog konstitutivnog naroda.</p>
<p>Amandman CXXV</p><p>Iza člana IX.11f, dodaje se novi član IX.11g, koji glasi:</p>
<p>“</p><p>Član 11g.</p><p>(1) Izuzetno …”</p>
<p>Saopćenja za javnost</p><p>Intervjui</p></body></html>"""

ARTICLES = """<html><body>
<h1>Odluka kojom se deblokira imenovanje Vlade Federacije Bosne i Hercegovine</h1><p>br.09/23</p>
<p>Uzimajući u obzir sve, visoki predstavnik ovim donosi sljedeću odluku:</p>
<p>ODLUKA</p><p>kojom se deblokira imenovanje Vlade Federacije Bosne i Hercegovine</p>
<p>Član 1.</p><p>(1) Prvi stav.</p><p>(2) Drugi stav.</p><p>Član 2.</p><p>Ova se Odluka odmah objavljuje.</p>
<p>Sarajevo, 27. aprila 2023.</p><p>Visoki predstavnik</p><p>Christian Schmidt</p>
<p>Saopćenja za javnost</p></body></html>"""


class Split(unittest.TestCase):
    def setUp(self):
        self.entries = fca.split_decision(html_lines(PAGE.encode()),
                                          "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine")
        self.by_id = {e["article"]: e for e in self.entries}

    def test_entry_ids_in_order(self):
        self.assertEqual([e["article"] for e in self.entries],
                         ["preambula", "odluka", "Amandmani", "Amandman CXXIV", "Amandman CXXV"])

    def test_number_and_signature_left_out(self):
        text = " ".join(p for e in self.entries for p in e["paragraphs"])
        for dropped in ("Br. 06/22", "Sarajevo,", "Christian Schmidt", "Saopćenja"):
            self.assertNotIn(dropped, text)

    def test_amendments_heading(self):
        self.assertEqual(self.by_id["Amandmani"]["heading"], "AMANDMANI NA USTAV FEDERACIJE BOSNE I HERCEGOVINE")
        self.assertEqual(self.by_id["Amandmani"]["paragraphs"], ["Ustav Federacije Bosne i Hercegovine mijenja se i glasi:"])

    def test_list_items_join_their_paragraph(self):
        self.assertEqual(self.by_id["Amandman CXXIV"]["paragraphs"], [
            "Član IV.D.1. mijenja se i glasi:",
            "“(1) Od niže navedenih funkcija najviše jedna se može popuniti:\nPremijer/predsjednik Vlade;\n"
            "Predsjedavajući Doma naroda.",
            "(2) Predsjednik Federacije i premijer ne mogu biti iz reda istog konstitutivnog naroda.",
        ])

    def test_lone_quote_joins_next_line_and_quoted_article_is_no_entry(self):
        self.assertEqual(self.by_id["Amandman CXXV"]["paragraphs"][1:], ["“Član 11g.", "(1) Izuzetno …”"])

    def test_numbered_articles(self):
        entries = fca.split_decision(html_lines(ARTICLES.encode()),
                                     "Odluka kojom se deblokira imenovanje Vlade Federacije Bosne i Hercegovine")
        self.assertEqual([(e["article"], len(e["paragraphs"])) for e in entries],
                         [("preambula", 1), ("čl. 1", 2), ("čl. 2", 1)])


class Checks(unittest.TestCase):
    def test_roman(self):
        self.assertEqual([fca.roman(r) for r in ("CX", "CXXIX", "CXXXI", "XLIV")], [110, 129, 131, 44])

    def test_missing_amendment_reported(self):
        entries = [{"article": "Amandman CX", "paragraphs": ["a"]}, {"article": "Amandman CXII", "paragraphs": ["b"]}]
        self.assertTrue(fca.check_amendments(entries, "CX", "CXII"))
        entries.insert(1, {"article": "Amandman CXI", "paragraphs": ["c"]})
        self.assertEqual(fca.check_amendments(entries, "CX", "CXII"), [])


if __name__ == "__main__":
    unittest.main()
