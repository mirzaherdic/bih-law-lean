"""Tests of the lawyer-review packet generator (MH-658). The fixtures are fictional; the last test runs the real
selection."""
import copy
import re
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import packets  # noqa: E402

GOOD = {"id": "BIH-9999", "status": "certified", "kind": "duty_conflict", "scope": "intra_act", "severity": "high",
        "lean": {"module": "BihLaw.Findings.Bih9999", "theorem": "BihLaw.Findings.Bih9999.conflict",
                 "cross_check": {"module": "BihLaw.Findings.Bih9999CrossCheck",
                                 "theorem": "BihLaw.Findings.Bih9999CrossCheck.conflict", "issue": "MH-1"}}}


class Criteria(unittest.TestCase):
    def test_good_finding_passes(self):
        self.assertEqual(packets.criteria_problems(GOOD), [])

    def test_each_criterion(self):
        for key, value in [("status", "candidate"), ("kind", "dead_rule"), ("scope", "amendment"),
                           ("severity", "low"), ("open_terms", [{"term": "x"}]), ("quote_exceptions", [{"norm": 1}]),
                           ("legal_review", {"verdict": "agrees"})]:
            f = copy.deepcopy(GOOD)
            f[key] = value
            self.assertTrue(packets.criteria_problems(f), key)

    def test_proven_once_is_not_certified(self):
        f = copy.deepcopy(GOOD)
        del f["lean"]["cross_check"]
        self.assertTrue(packets.criteria_problems(f))


class Phrases(unittest.TestCase):
    def test_apostrophes_in_words_are_not_quotes(self):
        self.assertEqual(packets.quoted_phrases("the Agency's act and the law's 'rok od osam dana' here"),
                         ["rok od osam dana"])

    def test_phrase_must_be_verbatim(self):
        articles = [{"texts": ["(1) Rok za žalbu je osam dana.\n(2) Žalba ne odlaže izvršenje."]}]
        ok = {"claim_bs": "x 'Rok za žalbu je osam dana' y", "question_bs": "'ne odlaže … izvršenje'"}
        self.assertEqual(packets.phrase_problems("BIH-9999", ok, articles), [])
        bad = dict(ok, question_bs="'rok za žalbu je petnaest dana'")
        self.assertEqual(len(packets.phrase_problems("BIH-9999", bad, articles)), 1)

    def test_cyrillic_text_quoted_in_latin(self):
        articles = [{"texts": ["Трошкови издавања картице сноси осигураник."]}]
        sel = {"claim_bs": "'snosi osiguranik'", "question_bs": ""}
        self.assertEqual(packets.phrase_problems("BIH-9999", sel, articles), [])


class Rendering(unittest.TestCase):
    def test_numbered_lines_are_not_markdown_lists(self):
        self.assertEqual(packets.md_escape("1. Rok je osam dana."), "1\\. Rok je osam dana.")
        self.assertEqual(packets.md_escape("- alineja"), "\\- alineja")
        self.assertEqual(packets.md_escape("a*b_c"), "a\\*b\\_c")

    def test_blockquote_keeps_paragraphs(self):
        self.assertEqual(packets.blockquote("(1) Prvi.\n(2) Drugi."), "> (1) Prvi.\n>\n> (2) Drugi.")

    def test_theorem_block_stops_at_next_declaration(self):
        src = "theorem conflict : P := by\n  exact unsettled_of_rank_ne h\n\n/-- doc -/\ntheorem other : Q := " \
              "unsettled_within_act\n"
        block = packets.theorem_block(src, "conflict")
        self.assertIn("unsettled_of_rank_ne", block)
        self.assertNotIn("unsettled_within_act", block)


class Consolidation(unittest.TestCase):
    META = {"title": "Zakon", "gazette": "Službeni glasnik BiH 29/02, 12/04", "consolidated": True,
            "consolidation": {"status": "unofficial", "by": "Parliamentary Assembly of BiH",
                              "by_bs": "Parlamentarna skupština BiH", "label": "Neslužbeni prečišćeni tekst",
                              "evidence": "internal use"}}

    def test_unofficial_is_not_called_official(self):
        line = packets.temporal_lines(self.META, [])[1]
        self.assertIn("nije službeni prečišćeni tekst", line)
        self.assertIn("Neslužbeni prečišćeni tekst", line)

    def test_official(self):
        meta = copy.deepcopy(self.META)
        meta["consolidation"].update(status="official", label="")
        self.assertIn("službeni prečišćeni tekst, utvrdilo ga je nadležno tijelo: Parlamentarna skupština BiH",
                      packets.temporal_lines(meta, [])[1])

    def test_consolidated_without_record_fails(self):
        meta = copy.deepcopy(self.META)
        del meta["consolidation"]
        with self.assertRaises(ValueError):
            packets.temporal_lines(meta, [])


class RealSelection(unittest.TestCase):
    def test_selection_builds_without_problems(self):
        files, problems = packets.build(packets.load_selection(), packets.load_findings())
        self.assertEqual(problems, [])
        self.assertEqual(len(files), 21)
        for name, text in files.items():
            if name != "README.md":
                self.assertIn("Nalaz nije pregledao pravnik", text)
                self.assertIn("## 8. Odgovor", text)

    def test_packets_hold_no_english(self):
        """A lawyer in BiH reads only Bosnian (CLAUDE.md). Links and law texts aside, no common English word."""
        files, _ = packets.build(packets.load_selection(), packets.load_findings())
        for name, text in files.items():
            plain = re.sub(r"https?://\S+|`[^`]*`", "", text)
            self.assertEqual(re.findall(r"\b(?:the|and|of|with|for|not|which|amendments?|their)\b", plain, re.I), [], name)


if __name__ == "__main__":
    unittest.main()
