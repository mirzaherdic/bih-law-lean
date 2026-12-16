"""Tests of g4.py, the CCITT Group 4 decoder (MH-409)."""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import g4  # noqa: E402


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

    def test_bad_code(self):
        with self.assertRaises(ValueError):
            g4.decode(b"\x00\x00\x00", 8, 1)


if __name__ == "__main__":
    unittest.main()
