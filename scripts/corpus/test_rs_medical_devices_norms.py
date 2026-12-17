"""rs_medical_devices_norms.py writes what norms.jsonl holds for Prilog 1 (MH-462)."""
import json
import unittest

import rs_medical_devices_norms as gen


class ListNorms(unittest.TestCase):
    def test_norms_file_is_generated(self):
        text = "\n".join(gen.build()) + "\n"
        self.assertEqual((gen.ACT / "norms.jsonl").read_text(encoding="utf8"), text,
                         "run scripts/corpus/rs_medical_devices_norms.py")

    def test_every_row_and_note(self):
        lines = [json.loads(ln) for ln in gen.build()]
        annex = [n for n in lines if n["article"].startswith("Prilog 1 ")]
        self.assertEqual(sum(1 for n in annex if " tač. " in n["article"]), 206)
        self.assertEqual(len({n["article"] for n in annex if " napomena " in n["article"]}), 10)

    def test_refs_of(self):
        self.assertEqual(gen.refs_of("Чл. 8, 12. и 13."), ["čl. 8", "čl. 12", "čl. 13"])
        self.assertEqual(gen.refs_of(""), [])


if __name__ == "__main__":
    unittest.main()
