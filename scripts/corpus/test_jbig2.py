"""Tests of jbig2.py, the JBIG2 generic region decoder, and of the law transcribed from its renderings (MH-746)."""
import struct
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import jbig2  # noqa: E402
import zdk_health_insurance as law  # noqa: E402

# T.88 Annex H.2: the arithmetic coder's test sequence (one context), encoded and decoded.
ENCODED = bytes.fromhex("84C73B FC E1A1 430402 2000 0041 0D BB86F431 7FFF 88FF 37 47 1A DB 6A DF FFAC".replace(" ", ""))
DECODED = bytes.fromhex("00020051 000000C0 0352872A AAAAAAAA 82C02000 FCD79EF6 BF7FED90 4F46A3BF".replace(" ", ""))


def segment(number: int, kind: int, body: bytes) -> bytes:
    return struct.pack(">IBBBI", number, kind, 0, 1, len(body)) + body


class Decode(unittest.TestCase):
    def test_arithmetic_decoder_annex_h2(self):
        decoder, index, mps = jbig2.Arithmetic(ENCODED), [0], [0]
        bits = "".join(str(decoder.bit(index, mps, 0)) for _ in range(256))
        self.assertEqual(int(bits, 2).to_bytes(32, "big"), DECODED)

    def test_other_segments_are_refused(self):
        page = segment(0, 48, struct.pack(">IIIIBH", 8, 2, 0, 0, 0, 0))
        self.assertEqual(jbig2.decode(page), [bytearray(8), bytearray(8)])
        with self.assertRaises(ValueError):
            jbig2.decode(page + segment(1, 6, b""))   # a text region
        with self.assertRaises(ValueError):           # a generic region coded with MMR
            jbig2.decode(page + segment(1, 38, struct.pack(">IIIIBB", 8, 2, 0, 0, 0, 1) + bytes(12)))

    def test_turn_clockwise(self):
        self.assertEqual([list(r) for r in jbig2.turn([bytearray([1, 0]), bytearray([0, 0])], 90)], [[0, 1], [0, 0]])
        self.assertEqual([list(r) for r in jbig2.turn([bytearray([1, 0]), bytearray([0, 0])], 270)], [[0, 0], [1, 0]])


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
