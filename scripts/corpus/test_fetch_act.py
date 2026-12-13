"""Offline tests for fetch_act.py: python3 -m unittest discover -s scripts/corpus"""
import io
import unittest
import zipfile

import fetch_act

GAZETTE_HTML = """<html><head><title>x</title><script>var a = "Član 9.";</script></head><body>
<nav>Član 99.</nav>
<h1>Službeni glasnik BiH, broj 1/23</h1>
Na osnovu člana IV. 4. a) Ustava Bosne i Hercegovine ... usvojila je <br /><br />
<p class="text-center"><strong>ZAKON</strong><br /><strong>O PROBI</strong></p>
<p class="text-center"><strong> <b>DIO PRVI - UVODNE ODREDBE</b> </strong><br /></p>
<p class="text-center"><strong> Član 1. </strong><br /><strong> (Predmet) </strong><br /></p>
(1)\tOvim zakonom uređuje se proba.&nbsp;<br />
(2)\tProba se provodi:<br />
a) prvo,<br />
b) drugo. <br />
<p class="text-center"><strong> <b>DIO DRUGI - ZAVRŠNE ODREDBE</b> </strong><br /></p>
<p class="text-center"><strong> Član 2. </strong><br /><strong> (Stupanje na snagu) </strong><br /></p>
Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u "Službenom glasniku BiH". <br />
<p>Broj 01,02-02-1-1/23<br/>1. januara 2023. godine<br/>Sarajevo</p>
<p>Pretplatnici imaju dodatne pogodnosti.</p>
</body></html>"""


def docx(paragraphs: list[str]) -> bytes:
    w = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
    body = "".join(f"<w:p><w:r><w:t>{p}</w:t></w:r></w:p>" for p in paragraphs)
    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, "w") as z:
        z.writestr("word/document.xml", f'<w:document xmlns:w="{w}"><w:body>{body}</w:body></w:document>')
    return buffer.getvalue()


class SplitTest(unittest.TestCase):
    def test_gazette_html(self):
        articles = fetch_act.split_articles(fetch_act.lines_of(GAZETTE_HTML.encode(), "a.html", "text/html"))
        self.assertEqual(articles, [
            {"article": "čl. 1", "part": "DIO PRVI - UVODNE ODREDBE", "heading": "(Predmet)",
             "paragraphs": ["(1) Ovim zakonom uređuje se proba.", "(2) Proba se provodi:\na) prvo,\nb) drugo."]},
            {"article": "čl. 2", "part": "DIO DRUGI - ZAVRŠNE ODREDBE", "heading": "(Stupanje na snagu)",
             "paragraphs": ['Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u "Službenom glasniku BiH".']},
        ])

    def test_docx_cyrillic(self):
        raw = docx(["ЗАКОН", "Члан 1.", "(1) Први став.", "(2) Други став.", "Члан 2.", "Овај закон ступа на снагу."])
        articles = fetch_act.split_articles(fetch_act.lines_of(raw, "a.docx", ""))
        self.assertEqual([a["article"] for a in articles], ["čl. 1", "čl. 2"])
        self.assertEqual(articles[0]["paragraphs"], ["(1) Први став.", "(2) Други став."])

    def test_docx_in_zip(self):
        buffer = io.BytesIO()
        with zipfile.ZipFile(buffer, "w") as z:
            z.writestr("Zakon.docx", docx(["Član 1.", "Tekst."]))
        articles = fetch_act.split_articles(fetch_act.lines_of(buffer.getvalue(), "a.zip", ""))
        self.assertEqual(articles, [{"article": "čl. 1", "paragraphs": ["Tekst."]}])

    def test_amending_law_is_refused(self):
        lines = ["Član 1.", "Poslije člana 5. dodaje se novi član 5a. koji glasi:", "Član 5a.", "Tekst.", "Član 2.", "Kraj."]
        with self.assertRaises(SystemExit):
            fetch_act.split_articles(lines)
        self.assertEqual(len(fetch_act.split_articles(lines, allow_irregular=True)), 3)

    def test_pdf_is_refused(self):
        with self.assertRaises(SystemExit):
            fetch_act.lines_of(b"%PDF-1.7 ...", "a.pdf", "application/pdf")


if __name__ == "__main__":
    unittest.main()
