"""Tests for the cross-reference parser (MH-258). Run: python3 -m unittest discover -s scripts/lint"""
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from refs import Parser, act_nouns  # noqa: E402

IDS = [f"čl. {n}" for n in range(1, 300)]


def parse(text, ids=IDS, title="Zakon o upravnom postupku"):
    return [(c.anchor, [{k: g.items for k, g in s.items()} for s in c.subs], text[c.start:c.end])
            for c in Parser(ids, act_nouns(title)).chains(text)]


class ParserTest(unittest.TestCase):
    def test_article_and_paragraph_with_act_anchor(self):
        self.assertEqual(parse("u skladu sa članom 12. stav 2. ovog zakona."),
                         [("act", [{"art": ["12"], "par": ["2"]}], "članom 12. stav 2. ovog zakona")])

    def test_paragraph_of_this_article(self):
        self.assertEqual(parse("iz st. (1), (2) i (4) ovog člana")[0][:2], ("article", [{"par": ["1", "2", "4"]}]))

    def test_range_and_list(self):
        self.assertEqual(parse("čl. 150., 151. i 154. do 156. ovog zakona")[0][1], [{"art": ["150", "151", "154", "156"]}])

    def test_several_chains_share_the_anchor(self):
        self.assertEqual(parse("člana 289. stava 2., člana 290. stava 2. i člana 291. stava 2. ovog zakona")[0][1],
                         [{"art": ["289"], "par": ["2"]}, {"art": ["290"], "par": ["2"]}, {"art": ["291"], "par": ["2"]}])

    def test_lower_level_repeated_keeps_article(self):
        self.assertEqual(parse("članom 179. stav 1. tačka 2) i stav 2. ovog zakona")[0][1],
                         [{"art": ["179"], "par": ["1"], "pt": ["2"]}, {"art": ["179"], "par": ["2"]}])

    def test_cyrillic(self):
        self.assertEqual(parse("из става 1. овог члана", title="Правилник о радној књижици")[0][:2],
                         ("article", [{"par": ["1"]}]))
        self.assertEqual(parse("члана 4. ст. 1. и 2. овог правилника", title="Правилник о радној књижици")[0][:2],
                         ("act", [{"art": ["4"], "par": ["1", "2"]}]))

    def test_other_act_is_not_this_act(self):
        self.assertEqual(parse("člana 103. stav 2. Zakona o radu")[0][0], None)
        self.assertEqual(parse("člana 5. ovog pravilnika")[0][0], "other")

    def test_parenthesis_in_penal_provision(self):
        self.assertEqual(parse("ne izda rješenje (član 210. stav 1.);")[0][:2], ("paren", [{"art": ["210"], "par": ["1"]}]))

    def test_list_item_after_reference_is_not_a_number(self):
        self.assertEqual(parse("(član 74. stav 3.),\n51. uskrati radniku")[0][1], [{"art": ["74"], "par": ["3"]}])

    def test_quoted_text_is_skipped(self):
        self.assertEqual(parse("u članu 5. riječi „člana 7. ovog zakona“ zamjenjuju se"), [(None, [{"art": ["5"]}], "članu 5.")])

    def test_letter_suffix_and_chapter_numbering(self):
        self.assertEqual(parse("člana 17a ovog zakona")[0][1], [{"art": ["17a"]}])
        self.assertEqual(parse("članu 1.8, stav (6) ovog zakona", ids=["čl. 1.8"], title="Izborni zakon Bosne i Hercegovine")[0][1],
                         [{"art": ["1.8"], "par": ["6"]}])

    def test_brcko_statute_form(self):
        self.assertEqual(parse("članova 46(3) i 47(1) ovog statuta", title="Statut Brčko distrikta")[0][:2],
                         ("act", [{"art": ["46"], "par": ["3"]}, {"art": ["47"], "par": ["1"]}]))


def fake_act(articles, title="Zakon o upravnom postupku", rel="test/zakon"):
    """An Act built in memory: {"čl. 1": ["(1) …", "(2) …"], …}."""
    import run
    act = object.__new__(run.Act)
    act.rel, act.dir, act.touched = rel, None, None
    act.meta = {"title": title, "jurisdiction": "test", "gazette": ""}
    act.entries = [{"article": a, "paragraphs": ps} for a, ps in articles.items()]
    act.articles = {e["article"]: run.article_facts(e) for e in act.entries}
    return act


def lint(articles, **kw):
    import run
    act = fake_act(articles, **kw)
    linter = run.Linter([act])
    hits = [h for h in linter.lint_act(act) if h["category"].endswith("_ref")]
    return [(h["article"], h["target"], h.get("target_item"), h["certainty"]) for h in hits], linter


def kl(items):
    return items.kind, items.labels


class ItemsTest(unittest.TestCase):
    """Points (tačka) and indents (alineja), MH-262."""

    def test_items_of(self):
        import run
        self.assertEqual(kl(run.items_of("(1) Uvod:\n1) a,\n2) b,\n3) c.")), ("number", ["1", "2", "3"]))
        self.assertEqual(kl(run.items_of("(2) Uvod:\na) x;\nb) y.")), ("letter", ["a", "b"]))
        self.assertEqual(kl(run.items_of("Увод:\nа) x;\nб) y;\nв) z.")), ("letter", ["a", "b", "v"]))
        self.assertEqual(kl(run.items_of("Uvod:\n- x,\n- y.")), ("indent", ["1", "2"]))
        self.assertEqual(run.items_of("(1) Jedna rečenica.").why, "no items")
        self.assertEqual(run.items_of("Uvod:\n1) x:\na) y\n2) z").why, "mixed numbering styles")
        self.assertEqual(run.items_of("Uvod:\n1) x\n3) z").why, "irregular numbering")
        self.assertEqual(run.items_of("Rok iz člana\n86. ovog zakona").why, "irregular numbering")
        self.assertEqual(run.items_of("(4) Uvod:\nа) x;\nb) y;\nс) z").why, "item letters in another script than the text")
        self.assertEqual(run.items_of("a) Prva tačka\nb) druga").why, "the paragraph itself is an item")

    def test_point_of_this_article(self):
        hits, _ = lint({"čl. 1": ["(1) Organ:\na) x;\nb) y.", "(2) Iz stava 1. tačka c) ovog člana i tačke b) stava 1. ovog člana."]})
        self.assertEqual(hits, [("čl. 1", "čl. 1 st. 1 tač. c", {"kind": "letter", "label": "c"}, "certain")])

    def test_point_of_another_article_without_paragraph(self):
        hits, _ = lint({"čl. 2": ["Pojmovi:\n1) x,\n2) y."], "čl. 3": ["Iz člana 2. tačka 5) ovog zakona i člana 2. tačka 2) ovog zakona."]})
        self.assertEqual(hits, [("čl. 3", "čl. 2 st. 1 tač. 5", {"kind": "number", "label": "5"}, "certain")])

    def test_only_paragraph_with_a_list(self):
        hits, _ = lint({"čl. 2": ["(1) Uvod.", "(2) Pojmovi:\n1) x,\n2) y."], "čl. 3": ["(1) Iz člana 2. tačka 3) ovog zakona."]})
        self.assertEqual(hits, [("čl. 3", "čl. 2 st. 2 tač. 3", {"kind": "number", "label": "3"}, "certain")])

    def test_indent(self):
        hits, _ = lint({"čl. 4": ["Organi su:\n- vlada,\n- ministarstvo."], "čl. 5": ["Iz člana 4. alineja 3. ovog zakona."]})
        self.assertEqual(hits, [("čl. 5", "čl. 4 st. 1 al. 3", {"kind": "indent", "label": "3"}, "certain")])

    def test_unresolved_cases_are_not_reported(self):
        cases = {
            "no items": {"čl. 1": ["(1) Jedna rečenica.", "(2) Iz stava 1. tačka 2) ovog člana."]},
            "mixed numbering styles": {"čl. 1": ["(1) Uvod:\n1) x:\na) y\n2) z", "(2) Iz stava 1. tačka 3) ovog člana."]},
            "letter cited, paragraph lists number items": {"čl. 1": ["(1) Uvod:\n1) x\n2) z", "(2) Iz stava 1. tačka c) ovog člana."]},
            "indent of a point": {"čl. 1": ["(1) Uvod:\n- x\n- z", "(2) Iz stava 1. tačka 2. alineja 3. ovog člana."]},
            "points of several paragraphs": {"čl. 1": ["(1) U:\n1) x", "(2) U:\n1) x", "(3) Iz st. 1. i 2. tačka 4) ovog člana."]},
            "no paragraph cited, article has several lists": {"čl. 1": ["(1) U:\n1) x", "(2) U:\n1) x"], "čl. 2": ["Iz člana 1. tačka 4) ovog zakona."]},
            "letter cited in another script than the list": {"čl. 1": ["(1) U:\na) x\nb) y", "(2) Iz stava (1) tačka с) ovog člana."]},
        }
        for why, arts in cases.items():
            hits, linter = lint(arts)
            self.assertEqual(hits, [], why)
            self.assertEqual(linter.stats["unresolved: points: " + why], 1, why)

    def test_paragraph_out_of_range_reports_the_paragraph_only(self):
        hits, _ = lint({"čl. 1": ["(1) U:\n1) x", "(2) Iz stava 3. tačka 9) ovog člana."]})
        self.assertEqual(hits, [("čl. 1", "čl. 1 st. 3", None, "certain")])


if __name__ == "__main__":
    unittest.main()
