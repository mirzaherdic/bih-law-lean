"""Tests of scripts/bulk/category_screen.py (MH-538): the class of each lead on a fictional act."""
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import category_screen as S  # noqa: E402

ARTICLES = [
    {"article": "čl. 1", "paragraphs": ["(1) Za učenike kategorije A škola je dužna osigurati prevoz.",
                                        "(2) Za učenike kategorije A škola može odbiti prevoz."]},
    {"article": "čl. 2", "paragraphs": ["Ministar pravilnikom propisuje kategorije učenika i obaveze škole prema njima."]},
    {"article": "čl. 3", "paragraphs": ["Škola je dužna odrediti broj učenika u odjeljenju u zavisnosti od vrste smetnji."]},
    {"article": "čl. 4", "heading": "Prekršajne odredbe",
     "paragraphs": ["Novčanom kaznom od 100 KM kazniće se škola koja ne osigura prevoz za učenike kategorije B."]},
    {"article": "čl. 5", "paragraphs": ["(1) Školski odbor ima pet članova.", "(2) Najmanje dva člana odbora imenuju se iz reda roditelja."]},
    {"article": "čl. 6", "paragraphs": ["Komisija ima tri člana koje imenuje direktor."]},
    {"article": "čl. 7", "paragraphs": ["Škola je dužna voditi evidenciju za svaku vrstu učenika posebno."]},
]
NORMS = [("čl. 1 st. 1", "obligation"), ("čl. 1 st. 2", "permission"), ("čl. 2", "competence"), ("čl. 3", "obligation"),
         ("čl. 4", "prohibition"), ("čl. 5 st. 1", "definition"), ("čl. 5 st. 2", "obligation"), ("čl. 6", "competence"),
         ("čl. 7", "obligation")]
LEADS = {"finite_case": ["čl. 1 st. 1", "čl. 2", "čl. 3", "čl. 4", "čl. 7"], "joint_compliance": ["čl. 5 st. 1", "čl. 6"]}


class CategoryScreen(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.tmp = tempfile.TemporaryDirectory()
        root = Path(cls.tmp.name)
        d = root / "corpus/fbih/fiktivni-zakon"
        d.mkdir(parents=True)
        (d / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in ARTICLES), encoding="utf8")
        (d / "norms.jsonl").write_text("".join(json.dumps({"article": a, "modality": m}, ensure_ascii=False) + "\n"
                                               for a, m in NORMS), encoding="utf8")
        cls.rows = {(r["technique"], r["provision"]): r for r in S.screen_act("fbih/fiktivni-zakon", LEADS, root)}

    @classmethod
    def tearDownClass(cls):
        cls.tmp.cleanup()

    def cls_of(self, tech, cite):
        return self.rows[(tech, cite)]["class"]

    def test_classes(self):
        self.assertEqual(self.cls_of("finite_case", "čl. 1 st. 1"), "pair")  # a duty and a permission on category A
        self.assertEqual(self.rows[("finite_case", "čl. 1 st. 1")]["with"], ["čl. 1 st. 2"])
        self.assertEqual(self.cls_of("finite_case", "čl. 2"), "delegated")
        self.assertEqual(self.cls_of("finite_case", "čl. 3"), "open")
        self.assertEqual(self.cls_of("finite_case", "čl. 4"), "sanction")
        self.assertEqual(self.cls_of("finite_case", "čl. 7"), "single")
        self.assertEqual(self.cls_of("joint_compliance", "čl. 5 st. 1"), "pair")
        self.assertEqual(self.cls_of("joint_compliance", "čl. 6"), "single")

    def test_every_lead_once(self):
        self.assertEqual(len(self.rows), sum(len(v) for v in LEADS.values()))


class Cyrillic(unittest.TestCase):
    """MH-1446: an act printed in Cyrillic, given as a directory and triaged now."""
    ARTICLES = [
        {"article": "čl. 1", "paragraphs": ["(1) За ученике категорије А школа је дужна осигурати превоз.",
                                            "(2) За ученике категорије А школа може одбити превоз."]},
        {"article": "čl. 2", "paragraphs": ["(1) Школски одбор има пет чланова.",
                                            "(2) Најмање два члана одбора именују се из реда родитеља."]},
        {"article": "čl. 3", "heading": "Прекршајне одредбе",
         "paragraphs": ["Школа одговара ако не осигура превоз за ученике категорије Б."]},
    ]
    NORMS = [("čl. 1 st. 1", "obligation"), ("čl. 1 st. 2", "permission"), ("čl. 2 st. 1", "definition"),
             ("čl. 2 st. 2", "obligation"), ("čl. 3", "prohibition")]

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        self.dir = self.root / "corpus/rs/fiktivni-zakon"
        self.dir.mkdir(parents=True)
        (self.dir / "meta.json").write_text(json.dumps({"title": "Фиктивни закон", "jurisdiction": "rs", "rank": "law"}), encoding="utf8")
        (self.dir / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in self.ARTICLES), encoding="utf8")
        (self.dir / "norms.jsonl").write_text("".join(json.dumps({"article": a, "modality": m}, ensure_ascii=False) + "\n"
                                                      for a, m in self.NORMS), encoding="utf8")

    def test_act_directory(self):
        rows = {(r["technique"], r["provision"]): r for r in S.screen_acts(["corpus/rs/fiktivni-zakon"], self.root)}
        self.assertEqual(rows[("finite_case", "čl. 1 st. 1")]["class"], "pair")
        self.assertEqual(rows[("finite_case", "čl. 1 st. 1")]["with"], ["čl. 1 st. 2"])
        self.assertEqual(rows[("finite_case", "čl. 3")]["class"], "sanction")  # by its heading alone
        self.assertEqual(rows[("joint_compliance", "čl. 2 st. 1")]["class"], "pair")


if __name__ == "__main__":
    unittest.main()
