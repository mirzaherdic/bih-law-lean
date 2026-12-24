"""Tests of g4.py, the CCITT Group 4 decoder (MH-409)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import g4  # noqa: E402
import jpeg_gray  # noqa: E402


def pack(bits: str) -> bytes:
    bits += "0" * (-len(bits) % 8)
    return bytes(int(bits[i:i + 8], 2) for i in range(0, len(bits), 8))


class Decode(unittest.TestCase):
    def test_three_rows(self):
        # row 1 all white: V0 to the reference line's end; row 2 horizontal mode, 2 white then 3 black, then V0;
        # row 3 the same as row 2 by three V0 codes
        bits = "1" + "001" + "0111" + "10" + "1" + "111"
        rows = g4.decode(pack(bits), 8, 3)
        self.assertEqual(rows, [[8], [2, 5, 8], [2, 5, 8]])
        self.assertEqual([list(r) for r in g4.pixels(rows, 8)],
                         [[0] * 8, [0, 0, 1, 1, 1, 0, 0, 0], [0, 0, 1, 1, 1, 0, 0, 0]])

    def test_makeup_codes(self):
        # one row of 1504 pixels: 64 white (makeup 64 + terminating 0), 1440 black (makeup 1408 + terminating 32)
        bits = "001" + "11011" + "00110101" + "0000001010100" + "000001101010"
        rows = g4.decode(pack(bits), 1504, 1)
        self.assertEqual(rows, [[64, 1504]])
        self.assertEqual(sum(g4.pixels(rows, 1504)[0]), 1440)

    def test_vertical_offsets(self):
        # row 1 (white 4, black 4) is the reference of row 2: VR1 (black from 5), VL1 (white again from 7)
        bits = "001" + "1011" + "011" + "011" + "010" + "1"
        rows = g4.decode(pack(bits), 8, 2)
        self.assertEqual(rows[1], [5, 7, 8])

    def test_one_dimensional(self):
        # /K 0: an end-of-line code, then 2 white, 3 black, 3 white; then, with no such code, a row that starts black
        # (a white run of 0) and one all white
        bits = "000000000001" + "0111" + "10" + "1000" + "00110101" + "000101" + "10011"
        rows = g4.decode_1d(pack(bits), 8, 3)
        self.assertEqual(rows, [[2, 5, 8], [0, 8], [8]])
        self.assertEqual([sum(r) for r in g4.pixels(rows, 8)], [3, 8, 0])

    def test_bad_code(self):
        with self.assertRaises(ValueError):
            g4.decode(b"\x00\x00\x00", 8, 1)


class Placement(unittest.TestCase):
    def test_ctm_draws(self):
        # the Sarajevo Canton scan's layout (MH-524): each image drawn in q … Q under its own cm
        content = (b"q\n595.200 0.000 0.000 841.680 0.000 0.000 cm\n/JI1Obj1 Do\nQ\n0.004 g\nq\n"
                   b"13.440 0.000 0.000 18.240 301.440 336.720 cm\n/TI1Obj1 Do\nQ\n")
        draws = g4.ctm_draws(content)
        self.assertEqual([name for name, _ in draws], ["JI1Obj1", "TI1Obj1"])
        self.assertEqual(draws[1][1], (13.44, 0.0, 0.0, 18.24, 301.44, 336.72))

    def test_nested_cm(self):
        draws = g4.ctm_draws(b"q 2 0 0 2 10 10 cm q 3 0 0 4 1 1 cm /Im Do Q Q /Im Do")
        self.assertEqual(draws[0][1], (6.0, 0.0, 0.0, 8.0, 12.0, 12.0))
        self.assertEqual(draws[1][1], (1.0, 0.0, 0.0, 1.0, 0.0, 0.0))


class Jpeg(unittest.TestCase):
    def test_huffman(self):
        # one code of length 1 ('0' -> 5), two of length 2 ('10' -> 6, '11' -> 7)
        lengths = bytes([1, 2] + [0] * 14)
        self.assertEqual(jpeg_gray.huffman(lengths, bytes([5, 6, 7])), {(1, 0): 5, (2, 2): 6, (2, 3): 7})

    def test_extend(self):
        self.assertEqual(jpeg_gray.extend(0b0, 1), -1)
        self.assertEqual(jpeg_gray.extend(0b1, 1), 1)
        self.assertEqual(jpeg_gray.extend(0b01, 2), -2)
        self.assertEqual(jpeg_gray.extend(0, 0), 0)

    def test_flat_block(self):
        # a block with only its DC term is flat: DC / 8 + 128
        self.assertEqual(set(jpeg_gray.idct([-160] + [0] * 63)), {108.0})
        # the full transform agrees with it
        coef = [-160, 1e-9] + [0] * 62
        self.assertTrue(all(abs(v - 108) < 1e-6 for v in jpeg_gray.idct(coef)))

    def test_not_a_jpeg(self):
        with self.assertRaises(ValueError):
            jpeg_gray.gray(b"\x89PNG")


class Filters(unittest.TestCase):
    def test_filter_name_or_list_of_one(self):
        image = {"/Subtype": "/Image", "/Filter": "/CCITTFaxDecode"}
        self.assertTrue(g4.is_ccitt(image))
        self.assertTrue(g4.is_ccitt({**image, "/Filter": ["/CCITTFaxDecode"]}))   # 46/22 on mrsri.ks.gov.ba (MH-1520)
        self.assertFalse(g4.is_ccitt({**image, "/Filter": ["/FlateDecode", "/DCTDecode"]}))
        self.assertFalse(g4.is_ccitt({**image, "/Subtype": "/Form"}))
        self.assertFalse(g4.is_ccitt({"/Subtype": "/Image"}))


if __name__ == "__main__":
    unittest.main()
