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
from domains import OTHER, domain_of, fold  # noqa: E402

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
        self.assertNotRegex(self.page, r"<script(?! src=\"app\.js\")")
        f = dict(FINDINGS[0], id="BIH-9999", title="<script>alert(1)</script>")
        card, _ = build.card(f, COMMIT, {})
        self.assertNotIn("<script>", card)
        self.assertIn("&lt;script&gt;", card)


class Domains(unittest.TestCase):
    def test_every_act_has_a_domain(self):
        """A new kind of act needs a rule in scripts/site/domains.py (the site would file it under 'Other')."""
        missing = sorted({n["act"] for f in FINDINGS for n in f["norms"] if domain_of(n["act"]) == OTHER})
        self.assertEqual(missing, [], "add a rule to scripts/site/domains.py for these acts")

    def test_fold_and_rules(self):
        self.assertEqual(fold("Закон о раду"), "zakon o radu")
        self.assertEqual(fold("Zakon o nasljeđivanju"), "zakon o nasljedjivanju")
        cases = {
            "Zakon o radu": "Labour",
            "Закон о раду": "Labour",
            "Правилник о поступку за пријем у радни однос у средњој школи": "Education",
            "Уредба о медицинском вјештачењу у пензијском и инвалидском осигурању": "Pensions and social security",
            "Zakon o prostornom planiranju i korištenju zemljišta": "Spatial planning and construction",
            "Zakon o Centralnoj banci Bosne i Hercegovine": "Banking and anti-money laundering",
            "Ustav Republike Srpske": "Constitutional law and elections",
            "Zakon o upravnom postupku": "Administrative procedure",
            "Uredba o šumama": "Forests",
            "Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma": "Forests",
            "Zakon o igrama na sreću": "Games of chance",
        }
        for title, domain in cases.items():
            self.assertEqual(domain_of(title), domain, title)


if __name__ == "__main__":
    unittest.main()
