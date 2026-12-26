"""Tests of jbig2.py, the JBIG2 generic region decoder, and of the law transcribed from its renderings (MH-746)."""
import json
import struct
import sys
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_cadastre as cadastre  # noqa: E402
import fbih_land_cadastre as land  # noqa: E402
import jbig2  # noqa: E402
import zdk_health_insurance as law  # noqa: E402

# T.88 Annex H.2: the arithmetic coder's test sequence (one context), encoded and decoded.
ENCODED = bytes.fromhex("84C73B FC E1A1 430402 2000 0041 0D BB86F431 7FFF 88FF 37 47 1A DB 6A DF FFAC".replace(" ", ""))
DECODED = bytes.fromhex("00020051 000000C0 0352872A AAAAAAAA 82C02000 FCD79EF6 BF7FED90 4F46A3BF".replace(" ", ""))


def segment(number: int, kind: int, body: bytes) -> bytes:
    return struct.pack(">IBBBI", number, kind, 0, 1, len(body)) + body


class Encoder:
    """The MQ encoder (T.88 E.2) behind the decoder's interface: bit() encodes the next wanted bit and returns it, so
    the decoder's own procedures, run once with it, write the data they then have to read."""

    def __init__(self, wanted: str):
        self.wanted = [int(b) for b in wanted if b in "01"]
        self.a, self.c, self.ct, self.out = 0x8000, 0, 12, bytearray(1)

    def byte_out(self) -> None:
        if self.out[-1] != 0xFF and self.c >= 0x8000000:
            self.out[-1] += 1
            self.c &= 0x7FFFFFF
        shift = 20 if self.out[-1] == 0xFF else 19
        self.out.append(self.c >> shift)
        self.c &= (1 << shift) - 1
        self.ct = 27 - shift

    def bit(self, index: list, mps: list, context: int) -> int:
        value = self.wanted.pop(0)
        qe, nmps, nlps, switch = jbig2.QE[index[context]]
        self.a -= qe
        if value == mps[context]:
            if self.a & 0x8000:
                self.c += qe
                return value
            low, index[context] = self.a >= qe, nmps
        else:
            low, index[context] = self.a < qe, nlps
            mps[context] ^= switch
        if low:
            self.c += qe
        else:
            self.a = qe
        while not self.a & 0x8000:
            self.a <<= 1
            self.c <<= 1
            self.ct -= 1
            if not self.ct:
                self.byte_out()
        return value

    def data(self) -> bytes:
        top = self.c + self.a
        self.c |= 0xFFFF
        self.c -= 0x8000 if self.c >= top else 0
        for _ in range(2):
            self.c <<= self.ct
            self.byte_out()
        return bytes(self.out[1:]) + b"\xff\xac"


def coded(value: int | None) -> str:
    """The bits of a small integer (T.88 Annex A): 0 to 3, 4 to 19, negatives, None for out of band."""
    if value is None:
        return "1000"
    sign = "1" if value < 0 else "0"
    return sign + (f"0{abs(value):02b}" if abs(value) < 4 else f"10{abs(value) - 4:04b}")


def encoded(header: bytes, wanted: str, read) -> bytes:
    """The segment body whose arithmetic-coded part gives the wanted bits when `read` reads it."""
    encoder = Encoder(wanted)
    with mock.patch.object(jbig2, "Arithmetic", lambda data: encoder):
        read(header)
    assert not encoder.wanted
    return header + encoder.data()


class Decode(unittest.TestCase):
    def test_text_region(self):
        bar, box = [[1], [1], [1]], [[1, 1], [1, 1], [1, 0]]
        pixels = "".join(str(v) for row in bar for v in row), "".join(str(v) for row in box for v in row)
        dictionary = encoded(
            struct.pack(">H8bII", 0, 3, -1, -3, -1, 2, -2, -2, -2, 2, 2),
            coded(3) + coded(1) + pixels[0] + coded(1) + pixels[1] + coded(None) + coded(0) + coded(2),
            jbig2.symbol_dictionary)
        symbols = jbig2.symbol_dictionary(dictionary)
        self.assertEqual([[list(r) for r in s] for s in symbols], [bar, box])
        # one strip on row 1: the box at x = 2, then the bar one pixel after it
        header = struct.pack(">IIIIBHI", 8, 5, 0, 0, 0, 0x10, 2)
        wanted = coded(0) + coded(1) + coded(2) + "1" + coded(2) + "0" + coded(None)
        blank = [bytearray(8) for _ in range(5)]
        region = encoded(header, wanted, lambda body: jbig2.text_region(body, symbols, [bytearray(8) for _ in blank]))
        page = segment(0, 48, struct.pack(">IIIIBH", 8, 5, 0, 0, 0, 0))
        rows = jbig2.decode(page + segment(1, 0, dictionary) + segment(2, 6, region))
        self.assertEqual(["".join(map(str, r)) for r in rows],
                         ["00000000", "00110100", "00110100", "00100100", "00000000"])

    def test_arithmetic_decoder_annex_h2(self):
        decoder, index, mps = jbig2.Arithmetic(ENCODED), [0], [0]
        bits = "".join(str(decoder.bit(index, mps, 0)) for _ in range(256))
        self.assertEqual(int(bits, 2).to_bytes(32, "big"), DECODED)

    def test_other_segments_are_refused(self):
        page = segment(0, 48, struct.pack(">IIIIBH", 8, 2, 0, 0, 0, 0))
        self.assertEqual(jbig2.decode(page), [bytearray(8), bytearray(8)])
        with self.assertRaises(ValueError):
            jbig2.decode(page + segment(1, 6, b""))   # a text region with no symbols to draw
        with self.assertRaises(ValueError):
            jbig2.decode(page + segment(1, 22, b""))   # a halftone region
        with self.assertRaises(ValueError):           # a symbol dictionary with Huffman coding
            jbig2.decode(page + segment(1, 0, struct.pack(">H", 1) + bytes(30)))
        with self.assertRaises(ValueError):           # a generic region coded with MMR
            jbig2.decode(page + segment(1, 38, struct.pack(">IIIIBB", 8, 2, 0, 0, 0, 1) + bytes(12)))

    def test_generic_region_of_unknown_length(self):
        """7.2.7: the region ends at FF AC and takes its height from the row count after it (MH-2323)."""
        page = segment(0, 48, struct.pack(">IIIIBH", 8, 2, 0, 0, 0, 0))
        head = struct.pack(">IIIIBB", 8, 2, 0, 0, 0, 0) + bytes.fromhex("03fffdff02fefefe")
        coded = bytes.fromhex("0011223344ffac")
        known = segment(1, 38, head + coded)
        unknown = (struct.pack(">IBBBI", 1, 38, 0, 1, 0xFFFFFFFF) + struct.pack(">II", 8, 9) + head[8:] + coded
                   + struct.pack(">I", 2))
        end = segment(2, 49, b"")
        self.assertEqual(list(jbig2.segments(page + unknown + end)), list(jbig2.segments(page + known + end)))
        self.assertEqual(jbig2.decode(page + unknown + end), jbig2.decode(page + known + end))
        with self.assertRaises(ValueError):   # any other segment must state its length
            list(jbig2.segments(page + struct.pack(">IBBBI", 1, 6, 0, 1, 0xFFFFFFFF) + head + coded + bytes(4)))

    def test_turn_clockwise(self):
        self.assertEqual([list(r) for r in jbig2.turn([bytearray([1, 0]), bytearray([0, 0])], 90)], [[0, 1], [0, 0]])
        self.assertEqual([list(r) for r in jbig2.turn([bytearray([1, 0]), bytearray([0, 0])], 270)], [[0, 0], [1, 0]])


class Cadastre(unittest.TestCase):
    """The law on the survey and cadastre of real property, transcribed from such a scan (MH-1464, MH-1471)."""

    def test_articles_and_amendments(self):
        articles = cadastre.act_articles()
        self.assertEqual(len(articles), 212)
        self.assertEqual(articles[129]["section"], "2. Vrste upisa / c. Zabilježba")
        self.assertEqual(articles[130]["section"], "2. Vrste upisa / c. Zabilježba / a) Zabilježba prvenstvenog reda")
        path = Path(cadastre.HERE) / "amendments" / f"{cadastre.JURISDICTION}-{cadastre.SLUG}.json"
        edits = json.loads(path.read_text(encoding="utf8"))
        old = [e for e in edits if not e["by"].startswith("61/22")]
        cadastre.usk.check_inserted(old, cadastre.texts())   # 12/87, 26/90 and 36/90, word for word (MH-1471)
        log = cadastre.amend.apply(articles, edits)
        text = {a["article"]: a["paragraphs"] for a in articles}
        self.assertEqual((len(articles), len(old), len(log)), (cadastre.EXPECTED, 109, 112))
        self.assertTrue(text["čl. 47"][3].endswith("Pravilnikom o BPKN."))
        self.assertEqual(text["čl. 96"][0], "Izvodi, uvjerenja, kopije i drugi podaci iz katastra nekretnina imaju "
                                            "značaj javne isprave.")
        self.assertEqual(len(text["čl. 97"][0].split("\n")), 14)
        self.assertFalse([a for a, p in text.items() if any("Izvršno vijeće" in x for x in p)])
        self.assertTrue(text["čl. 194"][1].endswith("od 500 do 1.000 dinara."))
        self.assertIn("\n7) spisak obveznika", text["čl. 87"][0])
        self.assertIn("zahtjev nije podnijet", text["čl. 163"][1])

    def test_fines_of_the_land_law(self):
        """12/87 and 26/90 change the fines of čl. 92 and 93 one after the other (MH-1477)."""
        path = Path(land.HERE) / "amendments" / f"{land.JURISDICTION}-{land.SLUG}.json"
        edits = json.loads(path.read_text(encoding="utf8"))
        old = [e for e in edits if not e["by"].startswith("61/22")]
        land.usk.check_inserted(old, land.texts(land.SLUG, ("12/87", "26/90")))
        articles = land.act_articles()
        land.amend.apply(articles, edits)
        text = {a["article"]: a["paragraphs"] for a in articles}
        self.assertIn("od 1.200 do 12.000 dinara", text["čl. 92"][0])
        self.assertIn("od 400 do 1.600 dinara", text["čl. 92"][1])
        self.assertIn("od 120 do 400 dinara", text["čl. 93"][0])


class Law(unittest.TestCase):
    def test_amendments_apply(self):
        articles, log = law.consolidated()
        text = {a["article"]: a["paragraphs"] for a in articles}
        self.assertEqual(len(articles), law.EXPECTED)
        self.assertEqual(text["čl. 23"][2], "Skupština Kantona daje saglasnost na Statut.")
        self.assertIn("60 dana donijeti Statut", text["čl. 25"][0])
        self.assertIn("devet članova", text["čl. 13"][1])
        self.assertEqual(len(text["čl. 6"][0].split("\n")), 13)


if __name__ == "__main__":
    unittest.main()
