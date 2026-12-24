"""Tests of the verbatim-quote check of scripts/check_findings.py (MH-371), on a fictional act.

  python3 -m unittest discover -s scripts/schema

fixtures/corpus/state/zakon-o-primjeru is a fictional act (not law). A finding whose quote is copied from the cited
provision passes; one whose quote went stale (a comma, a capital, as gazette corrections left quotes in MH-361) fails,
and so do a quote from another paragraph, an act not in the corpus and a provision that cannot be read, unless
`quote_exceptions` lists the norm with a reason; an exception the check no longer needs is reported.
"""
import copy
import json
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
sys.path.insert(0, str(ROOT / "scripts"))
import check_findings  # noqa: E402

CORPUS = check_findings.Corpus(HERE / "fixtures" / "corpus")
NORM = {"jurisdiction": "state", "rank": "law", "act": "Zakon o primjeru", "gazette": "Službeni glasnik BiH 1/99",
        "url": "https://example.invalid/zakon-o-primjeru"}
FINDING = {"id": "BIH-9999", "norms": [
    dict(NORM, article="čl. 1 st. 1", quote="Rok za žalbu je osam dana od dana dostavljanja rješenja."),
    dict(NORM, article="čl. 1 st. 2", quote="Žalba se podnosi organu … koji je donio rješenje."),
]}


def problems(f: dict) -> list[str]:
    out: list[str] = []
    check_findings.check_quotes(f["id"], f, CORPUS, out)
    return out


def with_norm(i: int, **changes) -> dict:
    f = copy.deepcopy(FINDING)
    f["norms"][i].update(changes)
    return f


class Quotes(unittest.TestCase):
    def test_correct_quotes_pass(self):
        self.assertEqual(problems(FINDING), [])

    def test_stale_quote_fails(self):
        for stale in ("Rok za žalbu je osam dana, od dana dostavljanja rješenja.",  # a comma added
                      "rok za žalbu je osam dana od dana dostavljanja rješenja."):  # a capital lost
            with self.subTest(quote=stale):
                found = problems(with_norm(0, quote=stale))
                self.assertEqual(len(found), 1, found)
                self.assertIn("norm 1 quote is not verbatim in corpus/state/zakon-o-primjeru čl. 1 st. 1", found[0])

    def test_quote_from_another_paragraph_fails(self):
        self.assertTrue(problems(with_norm(1, article="čl. 1 st. 1")))

    def test_whitespace_and_ellipsis(self):
        self.assertEqual(problems(with_norm(0, quote="Rok za žalbu\n je osam dana  od dana dostavljanja rješenja.")), [])
        self.assertTrue(problems(with_norm(1, quote="koji je donio rješenje. … Žalba se podnosi")))  # out of order

    def test_point_with_its_lead_in(self):
        for article, quote in (("čl. 2 st. 1 tač. b", "Organ je nadležan za sljedeće poslove: … izdaje uvjerenja."),
                               ("čl. 2 st. 1 tač. b", "izdaje uvjerenja."),
                               ("čl. 3 tač. a", "da prima zahtjeve;")):  # points printed "a."
            with self.subTest(article=article, quote=quote):
                self.assertEqual(problems(with_norm(0, article=article, quote=quote)), [])
        self.assertTrue(problems(with_norm(0, article="čl. 2 st. 1 tač. b", quote="vodi evidenciju,")))

    def test_sub_point_is_checked_against_its_point(self):
        self.assertEqual(problems(with_norm(0, article="čl. 2 st. 1 tač. a alineja 1", quote="vodi evidenciju")), [])
        self.assertTrue(problems(with_norm(0, article="čl. 2 st. 1 tač. a podtač. 1", quote="izdaje uvjerenja")))

    def test_act_not_in_corpus_needs_an_exception(self):
        f = with_norm(0, act="Zakon o nepostojećem")
        self.assertTrue(any("not in corpus/state/" in p for p in problems(f)))
        f["quote_exceptions"] = [{"norm": 1, "reason": "fictional: the act was read in the gazette, not ingested"}]
        self.assertEqual(problems(f), [])

    def test_same_title_in_another_jurisdiction_is_not_the_act(self):
        self.assertTrue(any("not in corpus/fbih/" in p for p in problems(with_norm(0, jurisdiction="fbih"))))

    def test_unreadable_provision_needs_an_exception_and_the_quote_is_still_read_in_the_article(self):
        # čl. 2 prints "(2)" twice: no paragraph "(3)" can be read
        f = with_norm(0, article="čl. 2 st. 3", quote="Pravilnik se objavljuje u službenom glasniku.")
        self.assertTrue(any("cannot be checked: čl. 2 has no paragraph (3)" in p for p in problems(f)))
        f["quote_exceptions"] = [{"norm": 1, "reason": "fictional: '(2)' printed twice"}]
        self.assertEqual(problems(f), [])
        f["norms"][0]["quote"] = "Pravilnik se objavljuje u Službenom glasniku."
        self.assertTrue(any("whole article read" in p for p in problems(f)))

    def test_exception_rules(self):
        f = copy.deepcopy(FINDING)
        f["quote_exceptions"] = [{"norm": 1, "reason": "not needed"}]
        self.assertTrue(any("drop its quote_exceptions entry" in p for p in problems(f)))
        for bad in ([], [{"norm": 3, "reason": "x"}], [{"norm": 1, "reason": " "}], [{"norm": True, "reason": "x"}]):
            f["quote_exceptions"] = bad
            with self.subTest(exceptions=bad):
                self.assertTrue(any("quote_exceptions" in p or "needs a reason" in p for p in problems(f)))

    def test_entry_cited_by_name(self):
        f = with_norm(0, article="čl. 1 (the deadline article)", quote="Rok za žalbu je osam dana")
        self.assertTrue(problems(f))  # "čl. 1 (…)" is no reference; only an entry not numbered "čl." takes a note
        rows = [{"article": "Amandman I", "paragraphs": ["U članu 1. stav (1) mijenja se i glasi: “(1) Rok je osam dana.”"]}]
        texts, _, failure = check_findings.provision_texts(rows, "Amandman I (čl. 1 st. 1)")
        self.assertIsNone(failure)
        self.assertTrue(check_findings.check_norms.quote_in("Rok je osam dana.", texts[0]))

    def test_paragraph_emptied_by_a_judgment(self):
        # MH-1152: only a rejected finding keeps the quote of a paragraph a judgment removed, with an exception
        rows = [{"article": "čl. 1", "paragraphs": ["(1) (ne primjenjuje se)", "(2) Drugi stav."]}]
        corpus = check_findings.Corpus(HERE / "fixtures" / "corpus")
        corpus.articles = lambda act: rows
        f = copy.deepcopy(FINDING)
        f["norms"] = f["norms"][:1]

        def out(finding: dict) -> list[str]:
            found: list[str] = []
            check_findings.check_quotes("BIH-9999", finding, corpus, found)
            return found
        f["status"] = "rejected"
        self.assertTrue(any("judgment emptied" in p for p in out(f)))
        f["quote_exceptions"] = [{"norm": 1, "reason": "fictional: removed by a judgment"}]
        self.assertEqual(out(f), [])
        for status in ("candidate", "certified"):
            f["status"] = status
            with self.subTest(status=status):
                self.assertTrue(out(f))

    def test_every_finding_passes(self):
        findings = findings_store.load(ROOT)
        corpus = check_findings.Corpus(ROOT / "corpus")
        out: list[str] = []
        for f in findings:
            check_findings.check_quotes(f["id"], f, corpus, out)
        self.assertEqual(out, [])


if __name__ == "__main__":
    unittest.main()
