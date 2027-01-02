"""Tests of the findings website (MH-656): python3 -m unittest discover -s scripts/site"""
import html
import json
import re
import sys
import tempfile
import unittest
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
import build  # noqa: E402
import translations as tr  # noqa: E402
from legal_domains import MissingDomain, Registry  # noqa: E402  (build put scripts/corpus on the path)
from text import TEXT  # noqa: E402

FINDINGS = json.loads((ROOT / "findings" / "findings.json").read_text(encoding="utf-8"))
COMMIT = "0123456789abcdef0123456789abcdef01234567"


class Site(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        cls.out = Path(cls.tmp.name)
        build.build(cls.out, "2026-12-19", COMMIT)
        cls.page = (cls.out / "index.html").read_text(encoding="utf-8")
        cls.cards = re.findall(r'<article class="finding" id="([^"]+)"(.*?)</article>', cls.page, re.S)

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_exactly_the_findings(self):
        """Every finding of findings.json is printed once, and nothing else."""
        ids = [i for i, _ in self.cards]
        self.assertEqual(Counter(ids), Counter(f["id"] for f in FINDINGS))
        self.assertIn(f'data-total="{len(FINDINGS)}"', self.page)
        self.assertEqual((self.out / "findings.json").read_bytes(),
                         (ROOT / "findings" / "findings.json").read_bytes())

    def test_card_content_is_the_record(self):
        by_id = {i: body for i, body in self.cards}
        for f in FINDINGS:
            body = html.unescape(by_id[f["id"]])
            self.assertIn(f["title"], body, f["id"])
            self.assertIn(f'data-status="{f["status"]}"', by_id[f["id"]], f["id"])
            self.assertIn(f'data-kind="{f["kind"]}"', by_id[f["id"]], f["id"])
            for n in f["norms"]:
                self.assertIn(n["article"], body, f["id"])
                self.assertIn(n["quote"], body, f["id"])
                self.assertIn(n["gazette"], body, f["id"])
                if n.get("url"):
                    self.assertIn(n["url"], body, f["id"])
            if f["status"] == "rejected" and f.get("rejected_reason"):
                self.assertIn(f["rejected_reason"], body, f["id"])

    def test_proof_links_point_at_existing_modules(self):
        links = re.findall(r'href="https://github\.com/mirzaherdic/bih-law-lean/blob/' + COMMIT + r'/(BihLaw/[^"]+)"',
                           self.page)
        self.assertTrue(links)
        for path in set(links):
            self.assertTrue((ROOT / path).exists(), path)
        by_id = {i: body for i, body in self.cards}
        for f in FINDINGS:
            lean = f.get("lean") or {}
            if f["status"] == "certified":
                for m in (lean["module"], lean["cross_check"]["module"]):
                    self.assertIn(build.module_path(m), by_id[f["id"]], f["id"])

    def test_snapshot_disclaimer_and_counts(self):
        self.assertIn('<time datetime="2026-12-19">', self.page)
        self.assertIn(COMMIT[:10], self.page)
        self.assertIn("Not legal advice", self.page)
        self.assertIn("qualified lawyer", self.page)
        st = Counter(f["status"] for f in FINDINGS)
        self.assertIn(f"<strong>{len(FINDINGS)}</strong> findings, {st['certified']} certified", self.page)

    def test_filters_offer_every_value(self):
        for facet in ("status", "jurisdiction", "domain", "kind", "scope"):
            self.assertIn(f'data-facet="{facet}"', self.page)
        for value in {f["kind"] for f in FINDINGS} | {f["scope"] for f in FINDINGS} | \
                {n["jurisdiction"] for f in FINDINGS for n in f["norms"]}:
            self.assertIn(f'<option value="{html.escape(value)}"', self.page)

    def test_text_is_escaped(self):
        self.assertNotRegex(self.page, r"<script(?! src=\"(app|language)\.js\")")
        f = dict(FINDINGS[0], id="BIH-9999", title="<script>alert(1)</script>")
        card, _ = build.card(f, COMMIT, {}, Registry())
        self.assertNotIn("<script>", card)
        self.assertIn("&lt;script&gt;", card)


CARD = re.compile(r'<article class="finding" id="([^"]+)"(.*?)</article>', re.S)


class TwoLanguages(unittest.TestCase):
    """The Bosnian page is the same register as the English one (MH-2644)."""

    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        out = Path(cls.tmp.name)
        build.build(out, "2026-12-19", COMMIT)
        cls.en = (out / "index.html").read_text(encoding="utf-8")
        cls.bs = (out / "bs" / "index.html").read_text(encoding="utf-8")
        cls.cards_en, cls.cards_bs = CARD.findall(cls.en), CARD.findall(cls.bs)
        cls.translated = tr.load()

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def test_same_findings_in_the_same_order(self):
        self.assertEqual([i for i, _ in self.cards_en], [i for i, _ in self.cards_bs])
        self.assertEqual(len(self.cards_bs), len(FINDINGS))

    def test_facts_are_equal(self):
        """Status, filter values, links, quotes and act names are the same bytes in both languages."""
        for (i, en), (_, bs) in zip(self.cards_en, self.cards_bs):
            self.assertEqual(en.split(">", 1)[0], bs.split(">", 1)[0], i)
            for pattern in (r'href="([^"]*)"', r"<blockquote[^>]*>(.*?)</blockquote>"):
                self.assertEqual(re.findall(pattern, en, re.S), re.findall(pattern, bs, re.S), i)
        for f, body in ((f, dict(self.cards_bs)[f["id"]]) for f in FINDINGS[:200]):
            for n in f["norms"]:
                self.assertIn(html.escape(n["act"]), body, f["id"])

    def test_same_filters_and_counts(self):
        def values(page):
            return {name: sorted(re.findall(r'<option value="([^"]+)"[^>]*>[^<]*?\((\d+)\)', body))
                    for name, body in re.findall(r'<select[^>]*data-facet="([^"]+)"[^>]*>(.*?)</select>', page, re.S)}
        self.assertEqual(len(values(self.en)), 5)
        self.assertTrue(all(values(self.en).values()))
        self.assertEqual(values(self.en), values(self.bs))

    def test_language_links_work_without_javascript(self):
        self.assertIn('<html lang="en">', self.en)
        self.assertIn('<html lang="bs">', self.bs)
        self.assertRegex(self.en, r'<a id="other-language" href="bs/" lang="bs" hreflang="bs">Bosanski</a>')
        self.assertRegex(self.bs, r'<a id="other-language" href="\.\./" lang="en" hreflang="en">English</a>')
        for page in (self.en, self.bs):
            for code, path in (("en", ""), ("bs", "bs/"), ("x-default", "")):
                self.assertIn(f'<link rel="alternate" hreflang="{code}" href="{build.SITE}{path}">', page)
        for asset in ("style.css", "app.js", "language.js", "findings.json"):
            self.assertIn(f'"../{asset}"', self.bs)

    def test_no_english_stands_in_for_a_translation(self):
        cards = dict(self.cards_bs)
        for f in FINDINGS:
            body = html.unescape(cards[f["id"]])
            have = tr.current(f, self.translated.get(f["id"]))
            for name, text in have.items():
                self.assertIn(text, body, f"{f['id']} {name}")
            if "title" not in have:
                self.assertIn(f"<h3>{TEXT['bs']['pending_title']}</h3>", body, f["id"])
            if set(tr.fields(f)) - set(have) - {"title"}:
                self.assertIn(TEXT["bs"]["pending"], body, f["id"])
            if "explanation" not in have:
                self.assertNotIn(f["explanation"], body, f["id"])

    def test_page_text_has_both_languages(self):
        def shape(v):
            return {k: shape(x) for k, x in v.items()} if isinstance(v, dict) else None
        en, bs = ({k: v for k, v in TEXT[x].items() if k != "citation"} for x in ("en", "bs"))
        self.assertEqual(set(en), set(bs))
        for key in ("status", "kind", "scope", "defect", "jurisdiction"):
            self.assertEqual(shape(en[key]), shape(bs[key]), key)
        for key, v in en.items():
            if isinstance(v, str):
                self.assertEqual(set(re.findall(r"\{\w+\}", v)), set(re.findall(r"\{\w+\}", bs[key])), key)
        self.assertEqual({d for d in Registry().order} - set(TEXT["bs"]["domain"]), set())


class Translations(unittest.TestCase):
    """A translation counts only while the English it was made from is unchanged."""
    F = {"id": "BIH-9999", "status": "certified", "kind": FINDINGS[0]["kind"], "scope": FINDINGS[0]["scope"],
         "title": "Article 5 sets 30 days", "explanation": "The law sets 30 days.", "norms": FINDINGS[0]["norms"],
         "found_in": "MH-1", "found_at": "2026-12-19"}

    def translation(self, **text):
        text = {"title": "Član 5. određuje 30 dana", "explanation": "Zakon određuje 30 dana.", **text}
        return {"id": "BIH-9999", "source": tr.sources(self.F), "text": text}

    def card(self, f, translation):
        return html.unescape(build.card(f, COMMIT, {}, Registry(), TEXT["bs"], translation)[0])

    def test_current_then_stale(self):
        t = self.translation()
        self.assertEqual(tr.state(self.F, t), "current")
        self.assertEqual(tr.state(self.F, None), "missing")
        changed = {**self.F, "explanation": "The law sets 60 days."}
        self.assertEqual(tr.state(changed, t), "stale")
        body = self.card(changed, t)
        self.assertIn("Član 5. određuje 30 dana", body)
        self.assertNotIn("Zakon određuje 30 dana.", body)
        self.assertNotIn("The law sets 60 days.", body)
        self.assertIn(TEXT["bs"]["pending"], body)

    def test_translation_is_escaped(self):
        card, _ = build.card(self.F, COMMIT, {}, Registry(), TEXT["bs"], self.translation(title="<script>x</script>"))
        self.assertNotIn("<script>", card)

    def test_checks_find_a_changed_number_and_english(self):
        good = self.translation()["text"]
        english = self.F["explanation"]
        self.assertEqual(tr.problems(self.F, "explanation", english, good["explanation"]), [])
        self.assertTrue(tr.problems(self.F, "explanation", english, "Zakon određuje 60 dana."))
        long = "The law sets a period of 30 days for the appeal and the decision of the court is final."
        self.assertTrue(tr.problems(self.F, "explanation", long, long))

    def test_stored_translations_are_consistent(self):
        ids = {f["id"] for f in FINDINGS}
        for i, t in tr.load().items():
            self.assertIn(i, ids)
            self.assertEqual(set(t["source"]), set(t["text"]), i)


class Domains(unittest.TestCase):
    """The filter values come from the acts' metadata (scripts/corpus/test_legal_domains.py tests the metadata)."""

    def test_the_card_has_the_main_domain_of_every_cited_act(self):
        reg = Registry()
        for f in FINDINGS:
            _, facets = build.card(f, COMMIT, {}, reg)
            self.assertEqual(set(facets["domain"]), {reg.of_norm(n)[0] for n in f["norms"]}, f["id"])
            self.assertEqual(facets["domain"], sorted(facets["domain"], key=reg.order.index), f["id"])

    def test_an_act_without_a_domain_stops_the_build(self):
        norm = dict(FINDINGS[0]["norms"][0], act="Zakon koji nije u korpusu")
        with self.assertRaisesRegex(MissingDomain, "external-acts.json"):
            build.card(dict(FINDINGS[0], norms=[norm]), COMMIT, {}, Registry())


if __name__ == "__main__":
    unittest.main()
