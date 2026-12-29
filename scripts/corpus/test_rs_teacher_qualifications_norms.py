import json
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education_witnesses as recipe  # noqa: E402
import rs_teacher_qualifications_norms as tq  # noqa: E402


class TeacherQualifications(unittest.TestCase):
    def test_line_with_two_cells(self):
        got = [(k, t) for k, t, _ in tq.tokens(2, ["- дипломирани ветеринар Хирургија - дипломирани ветеринар"])]
        self.assertEqual(got, [("Q", "- дипломирани ветеринар"), ("S", "Хирургија"), ("Q", "- дипломирани ветеринар")])

    def test_norms_are_current_and_quote_every_qualification(self):
        entries = [json.loads(x) for x in (tq.ACT / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        norms = [json.loads(x) for x in (tq.ACT / "norms.jsonl").read_text(encoding="utf8").splitlines()]
        for e in entries:
            if e["article"].startswith("Prilog"):
                quotes = " ".join(n["quote"] for n in norms if n["article"] == e["article"])
                for word in ("дипломирани", "професор ", "доктор ", "степен"):
                    self.assertEqual(quotes.count(word), " ".join(e["paragraphs"]).count(word), (e["article"], word))

    def test_glyphs_after_kje(self):
        self.assertEqual([recipe.glyph_char(g) for g in ("g567", "g569", "g634", "g645", "g647")], list("ЌЏёќџ"))


if __name__ == "__main__":
    unittest.main()
