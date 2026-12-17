"""Tests of the Word list labels in doc_text.py and of proton_drive.py's pure helpers (MH-159)."""
import struct
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import doc_text  # noqa: E402
import proton_drive  # noqa: E402


class WordListTest(unittest.TestCase):
    def test_number_formats(self):
        self.assertEqual(doc_text.number_text(0, 12), "12")
        self.assertEqual(doc_text.number_text(4, 3), "c")
        self.assertEqual(doc_text.number_text(4, 27), "aa")
        self.assertEqual(doc_text.number_text(3, 2), "B")
        self.assertEqual(doc_text.number_text(2, 4), "iv")
        self.assertEqual(doc_text.number_text(1, 9), "IX")

    def test_list_props_read_from_grpprl(self):
        # sprmPJc80 (1-byte operand), sprmPIlvl = 1, sprmPIlfo = 7, sprmPDxaLeft (2-byte operand)
        grpprl = (struct.pack("<HB", 0x2403, 1) + struct.pack("<HB", 0x260A, 1) + struct.pack("<Hh", 0x460B, 7)
                  + struct.pack("<Hh", 0x840F, 360))
        self.assertEqual(doc_text.list_props(grpprl), (7, 1))
        self.assertEqual(doc_text.list_props(struct.pack("<Hh", 0x840F, 360)), (None, None))

    def test_variable_operand_is_skipped(self):
        # sprmPChgTabsPapx (variable, size byte 3) before sprmPIlfo
        grpprl = struct.pack("<HB", 0xC60D, 3) + b"\x00\x00\x00" + struct.pack("<Hh", 0x460B, 2)
        self.assertEqual(doc_text.list_props(grpprl), (2, None))


class ProtonHelpersTest(unittest.TestCase):
    def test_bcrypt_base64_alphabet(self):
        self.assertEqual(proton_drive.bcrypt_b64(b"\x00" * 3), "....")
        self.assertEqual(proton_drive.bcrypt_b64(b"\xff" * 3), "9999")

    def test_expand_hash_is_four_sha512(self):
        out = proton_drive.expand_hash(b"x")
        self.assertEqual(len(out), 256)

    def test_packets_new_and_old_format(self):
        new = bytes([0xC0 | 11, 3]) + b"abc"           # literal data, new format, 1-byte length
        old = bytes([0x80 | (11 << 2) | 0, 2]) + b"de"  # literal data, old format, 1-byte length
        self.assertEqual(list(proton_drive.packets(new + old)), [(11, b"abc"), (11, b"de")])

    def test_partial_body_lengths_are_joined(self):
        data = bytes([0xC0 | 18, 0xE1]) + b"ab" + bytes([1]) + b"c"  # 2-byte partial chunk, then a final 1 byte
        self.assertEqual(list(proton_drive.packets(data)), [(18, b"abc")])

    def test_iterated_s2k_matches_definition(self):
        import hashlib
        spec = bytes([3, 8]) + b"saltsalt" + bytes([0x10])  # count = (16 + 0) << (1 + 6) = 2048
        key, end = proton_drive.s2k_key(spec, 0, b"pw", 32)
        material = b"saltsalt" + b"pw"
        stream = (material * (2048 // len(material) + 1))[:2048]
        self.assertEqual(key, hashlib.sha256(stream).digest())
        self.assertEqual(end, len(spec))


if __name__ == "__main__":
    unittest.main()
