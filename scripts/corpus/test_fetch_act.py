"""Offline tests for fetch_act.py: python3 -m unittest discover -s scripts/corpus"""
import hashlib
import io
import re
import unittest
import zipfile
from pathlib import Path

import doc_text
import fetch_act
import pdf_text

HERE = Path(__file__).resolve().parent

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

    def test_titles_of_a_procedure_law(self):
        """Part and chapter titles, numbered and lettered section titles as in the ZUP texts."""
        lines = ["ZAKON O UPRAVNOM POSTUPKU", "PRVI DIO", "OPĆE ODREDBE", "I - OSNOVNA NAČELA",
                 "1. Važenje Zakona", "Član 1.", "Tekst jedan.", "Drugi red.", "Umetnuti naslov",
                 "„Član 1a", "Umetnuti član.“",
                 "XVI - POSEBNI SLUČAJEVI PONIŠTAVANJA, UKIDANJA I MIJENJANJA", "RJEŠENJA",
                 "4. Posebni slučajevi dostavljanja pismena", "a) Dostavljanje punomoćniku", "Član 2.",
                 "Tekst dva u vezi s članom", "b) Promjena stana", "Član 3.", "(brisano)",
                 "Član 3a.", "5. Upravna stvar", "(1) Upravna stvar je stvar.",
                 "DRUGI DIO - PRVOSTEPENI POSTUPAK", "XI - POSTUPAK", "A. OPĆA NAČELA", "Član 4.",
                 "Ovaj zakon stupa na snagu.", "***", "“Službeni glasnik BiH“, broj 1/16", "Član 9.", "Kraj."]
        articles = fetch_act.split_articles(lines)
        self.assertEqual(articles, [
            {"article": "čl. 1", "part": "PRVI DIO - OPĆE ODREDBE / I - OSNOVNA NAČELA",
             "section": "1. Važenje Zakona", "paragraphs": ["Tekst jedan.\nDrugi red."]},
            {"article": "čl. 1a", "part": "PRVI DIO - OPĆE ODREDBE / I - OSNOVNA NAČELA",
             "section": "1. Važenje Zakona", "heading": "Umetnuti naslov", "paragraphs": ["Umetnuti član."]},
            {"article": "čl. 2", "part": "PRVI DIO - OPĆE ODREDBE / XVI - POSEBNI SLUČAJEVI PONIŠTAVANJA, "
             "UKIDANJA I MIJENJANJA RJEŠENJA", "section": "4. Posebni slučajevi dostavljanja pismena / "
             "a) Dostavljanje punomoćniku", "paragraphs": ["Tekst dva u vezi s članom"]},
            {"article": "čl. 3", "part": "PRVI DIO - OPĆE ODREDBE / XVI - POSEBNI SLUČAJEVI PONIŠTAVANJA, "
             "UKIDANJA I MIJENJANJA RJEŠENJA", "section": "4. Posebni slučajevi dostavljanja pismena / "
             "b) Promjena stana", "paragraphs": ["(brisano)"]},
            {"article": "čl. 3a", "part": "PRVI DIO - OPĆE ODREDBE / XVI - POSEBNI SLUČAJEVI PONIŠTAVANJA, "
             "UKIDANJA I MIJENJANJA RJEŠENJA", "section": "5. Upravna stvar",
             "paragraphs": ["(1) Upravna stvar je stvar."]},
            {"article": "čl. 4", "part": "DRUGI DIO - PRVOSTEPENI POSTUPAK / XI - POSTUPAK / A. OPĆA NAČELA",
             "paragraphs": ["Ovaj zakon stupa na snagu."]},
        ])

    def test_legacy_doc(self):
        raw = legacy_doc("ZAKON\rČlan 1.\rU članu 20. dodaje se tačka 4.\x13 PAGE \x147\x15\rČlan 2.\rKraj.\r")
        self.assertEqual(doc_text.doc_text(raw).split("\n")[:5],
                         ["ZAKON", "Član 1.", "U članu 20. dodaje se tačka 4.7", "Član 2.", "Kraj."])
        buffer = io.BytesIO()
        with zipfile.ZipFile(buffer, "w") as z:
            z.writestr("Zakon.doc", raw)
        articles = fetch_act.split_articles(fetch_act.lines_of(buffer.getvalue(), "a.zip", ""))
        self.assertEqual([a["article"] for a in articles], ["čl. 1", "čl. 2"])


def legacy_doc(content: str) -> bytes:
    """A minimal Word 97 file: an OLE container (512-byte sectors) with a WordDocument stream
    holding the text as UTF-16 and a 0Table stream holding a one-piece table."""
    import struct
    text = content.encode("utf-16-le")
    word = bytearray(4096)
    struct.pack_into("<HH", word, 0, 0xA5EC, 0xC1)
    struct.pack_into("<H", word, 0x0A, 0)          # flags: 0Table, not encrypted
    word[1024:1024 + len(text)] = text
    plc = struct.pack("<II", 0, len(content)) + struct.pack("<HIH", 0, 1024, 0)
    clx = b"\x02" + struct.pack("<I", len(plc)) + plc
    table = bytearray(4096)
    table[:len(clx)] = clx
    struct.pack_into("<II", word, 0x01A2, 0, len(clx))
    # Sectors: 0 FAT, 1 directory, 2-9 WordDocument, 10-17 0Table.
    fat = [0xFFFFFFFD, 0xFFFFFFFE] + list(range(3, 10)) + [0xFFFFFFFE] + list(range(11, 18)) + [0xFFFFFFFE]
    fat += [0xFFFFFFFF] * (128 - len(fat))

    def entry(name, kind, start, size, child=0xFFFFFFFF, right=0xFFFFFFFF):
        n = (name + "\0").encode("utf-16-le")
        e = bytearray(128)
        e[:len(n)] = n
        struct.pack_into("<HBB", e, 64, len(n), kind, 1)
        struct.pack_into("<III", e, 68, 0xFFFFFFFF, right, child)
        struct.pack_into("<II", e, 116, start, size)
        return bytes(e)

    directory = (entry("Root Entry", 5, 0xFFFFFFFE, 0, child=1) + entry("WordDocument", 2, 2, 4096, right=2)
                 + entry("0Table", 2, 10, 4096) + bytes(128))
    header = bytearray(512)
    header[:8] = doc_text.OLE_MAGIC
    struct.pack_into("<HHHH", header, 24, 0x3E, 3, 0xFFFE, 9)
    struct.pack_into("<H", header, 32, 6)
    struct.pack_into("<IIIIIIII", header, 44, 1, 1, 0, 4096, 0xFFFFFFFE, 0, 0xFFFFFFFE, 0)
    struct.pack_into("<109I", header, 76, 0, *([0xFFFFFFFF] * 108))
    return bytes(header) + struct.pack("<128I", *fat) + directory + bytes(word) + bytes(table)



class PdfTest(unittest.TestCase):
    """A tiny hand-built PDF: running header and page numbers, a footnote, line-end hyphenation,
    č ć đ š ž through a simple font's /ToUnicode, and Cyrillic through a Type0 font whose
    word spaces are /ActualText spans and whose glyph 3 is a soft hyphen (as in the BiH
    Constitution from ustavnisud.ba)."""

    def test_split(self):
        articles = fetch_act.split_articles(fetch_act.lines_of(fixture_pdf(), "a.pdf", "application/pdf"))
        self.assertEqual(articles, [
            {"article": "čl. 1", "heading": "(Predmet)", "paragraphs": [
                "(1) Ovim zakonom uređuju se čačkalice, ćevapi, đaci, šume i žabe; ovaj stav se nastavlja u novom redu.",
                "(2) Čačak, Ćuprija, Đakovo, Šabac i Žepče."]},
            {"article": "čl. 2", "paragraphs": ["Овај закон ступа на снагу."]},
            {"article": "čl. 3", "paragraphs": ["Tekst izmijenjen."]},
        ])

    def test_page_text(self):
        lines = pdf_text.pdf_lines(fixture_pdf(), fetch_act.ARTICLE)
        self.assertNotIn("SLUŽBENE NOVINE KANTONA PROBA Broj 3 - Strana 2", lines)
        self.assertFalse(any("Izmjena" in line for line in lines), "footnote kept")
        self.assertEqual(lines[0], "ZAKON O PROBI")

    def test_body_size_footnote_and_reference_join(self):
        """parlament.ba style: a note in the body size, its mark a plain digit glued to a word;
        a cross-reference broken before the article number."""
        def line(y, text):
            return pdf_text.Line(72, 500, y, 12.0, "F", "F", text, {12.0: len(text)})
        page = [line(760, "(Neslužbeni prečišćeni tekst1)"), line(700, "Član 1."),
                line(680, "Tekst se odnosi na član"), line(665, "45. stav 4. ovog zakona."),
                line(200, "1Neslužbeni prečišćeni tekst sadrži Zakon o probi"), line(186, "(“Službeni glasnik BiH“, broj 1/02).")]
        kept = pdf_text.drop_footnotes([page])[0]
        self.assertEqual([l.text for l in kept][:2], ["(Neslužbeni prečišćeni tekst)", "Član 1."])
        self.assertEqual(len(kept), 4)
        self.assertEqual(pdf_text.paragraphs([kept])[2], "Tekst se odnosi na član 45. stav 4. ovog zakona.")

    def test_scanned_pdf_is_refused(self):
        with self.assertRaises(SystemExit):
            fetch_act.lines_of(build_pdf([[]]), "a.pdf", "application/pdf")

    def test_vendored_wheel_matches_requirements(self):
        pinned = re.search(r"pypdf==([\d.]+) --hash=sha256:([0-9a-f]{64})", (HERE / "requirements.txt").read_text())
        self.assertEqual(pinned.group(1), pdf_text.PYPDF_VERSION)
        self.assertEqual(hashlib.sha256(pdf_text.PYPDF_WHEEL.read_bytes()).hexdigest(), pinned.group(2))


# Fixture fonts. F1: simple font, ASCII as is, the letters below as codes 128... via /ToUnicode.
LATIN = "čćđšžČĆĐŠŽ–"
# F2: Type0, Identity-H; CID 3 is the soft hyphen, real spaces are /ActualText spans.
CYRILLIC = "ОвајзконступнсгЧл."


def f1(text: str) -> str:
    return "<" + "".join(f"{(128 + LATIN.index(c)) if c in LATIN else ord(c):02X}" for c in text) + "> Tj"


def f2(text: str) -> str:
    """Words separated by spaces become glyph runs with /ActualText spaces; "|" is a soft hyphen."""
    def cid(c):
        return "0003" if c == "|" else f"{10 + CYRILLIC.index(c):04X}"
    words = ["<" + "".join(cid(c) for c in word) + "> Tj" for word in text.split(" ")]
    return " /Span <</ActualText <FEFF0020>>> BDC <0003> Tj EMC ".join(words)


def text(x, y, font, size, shown):
    return f"BT /{font} {size} Tf 1 0 0 1 {x} {y} Tm {shown} ET"


def build_pdf(pages: list[list[str]]) -> bytes:
    """A PDF with the two fixture fonts; each page is a list of content-stream lines."""
    def cmap(pairs):
        body = "".join(f"<{code}> <{ord(char):04X}>\n" for code, char in pairs)
        return ("/CIDInit /ProcSet findresource begin 12 dict begin begincmap /CMapName /Fixture def "
                "1 begincodespacerange <00> <FF> endcodespacerange "
                f"{len(pairs)} beginbfchar\n{body}endbfchar endcmap CMapName currentdict /CMap defineresource pop end end")

    objects: dict[int, bytes] = {}

    def stream(data: str) -> bytes:
        raw = data.encode("latin-1")
        return b"<< /Length %d >>\nstream\n" % len(raw) + raw + b"\nendstream"

    latin_map = [(f"{128 + i:02X}", c) for i, c in enumerate(LATIN)]
    cyrillic_map = [("0003", "\u00ad")] + [(f"{10 + i:04X}", c) for i, c in enumerate(CYRILLIC)]
    objects[3] = (b"<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding "
                  b"/FirstChar 32 /LastChar 255 /Widths [" + b" 500" * 224 + b"] /ToUnicode 4 0 R >>")
    objects[4] = stream(cmap(latin_map))
    objects[5] = (b"<< /Type /Font /Subtype /Type0 /BaseFont /Fixture /Encoding /Identity-H "
                  b"/DescendantFonts [6 0 R] /ToUnicode 7 0 R >>")
    objects[6] = (b"<< /Type /Font /Subtype /CIDFontType2 /BaseFont /Fixture /DW 500 /W [3 [250]] "
                  b"/CIDSystemInfo << /Registry (Adobe) /Ordering (Identity) /Supplement 0 >> >>")
    objects[7] = stream(cmap(cyrillic_map).replace("<00> <FF>", "<0000> <FFFF>"))
    kids = []
    for i, lines in enumerate(pages):
        page, content = 8 + 2 * i, 9 + 2 * i
        kids.append(f"{page} 0 R")
        objects[page] = (f"<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Contents {content} 0 R "
                         "/Resources << /Font << /F1 3 0 R /F2 5 0 R >> >> >>").encode()
        objects[content] = stream("\n".join(lines))
    objects[1] = b"<< /Type /Catalog /Pages 2 0 R >>"
    objects[2] = f"<< /Type /Pages /Kids [{' '.join(kids)}] /Count {len(kids)} >>".encode()
    out = bytearray(b"%PDF-1.7\n")
    offsets = {}
    for number in sorted(objects):
        offsets[number] = len(out)
        out += b"%d 0 obj\n" % number + objects[number] + b"\nendobj\n"
    xref = len(out)
    out += b"xref\n0 %d\n0000000000 65535 f \n" % (len(objects) + 1)
    for number in sorted(objects):
        out += b"%010d 00000 n \n" % offsets[number]
    out += b"trailer\n<< /Size %d /Root 1 0 R >>\nstartxref\n%d\n%%%%EOF\n" % (len(objects) + 1, xref)
    return bytes(out)


def fixture_pdf() -> bytes:
    def page(number, body):
        return [text(72, 800, "F1", 9, f1(f"SLUŽBENE NOVINE KANTONA PROBA Broj 3 – Strana {number}")),
                *body, text(290, 30, "F1", 9, f1(str(number)))]
    return build_pdf([
        page(1, [text(72, 700, "F1", 12, f1("ZAKON O PROBI")),
                 text(72, 670, "F1", 12, f1("Član 1.")),
                 text(72, 655, "F1", 12, f1("(Predmet)")),
                 text(72, 640, "F1", 12, f1("(1) Ovim zakonom uređuju se čačkalice, ćevapi, đaci, šume i")),
                 text(72, 626, "F1", 12, f1("žabe; ovaj stav se nastavlja u novom re-")),
                 text(72, 612, "F1", 12, f1("du.")),
                 text(72, 598, "F1", 12, f1("(2) Čačak, Ćuprija, Đakovo, Šabac i Žepče."))]),
        page(2, [text(72, 700, "F1", 12, f1("Član 2.")),
                 text(72, 686, "F2", 12, f2("Ов|ај за|кон сту|па на сна|гу."))]),
        page(3, [text(72, 700, "F1", 12, f1("Član 3.")),
                 text(114, 704, "F1", 7, f1("1")),
                 text(72, 686, "F1", 12, f1("Tekst izmijenjen.")),
                 text(72, 90, "F1", 7, f1("1")),
                 text(76, 86, "F1", 9, f1("Izmjena: Službene novine Kantona proba 2/24"))]),
    ])


if __name__ == "__main__":
    unittest.main()
