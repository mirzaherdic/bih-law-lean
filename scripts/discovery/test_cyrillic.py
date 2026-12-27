"""MH-732: Cyrillic text in triage.py and run.py, on fictional provisions (no Lean)."""
import copy
import json
import shutil
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
for d in (HERE, HERE.parent / "bulk", HERE.parent / "ledger", HERE.parent):
    sys.path.insert(0, str(d)) if d != HERE.parent else sys.path.append(str(d))

import run as R  # noqa: E402
import triage as T  # noqa: E402
from cyrillic import read  # noqa: E402

ACT = "fixture/zakon-o-dozvolama"
ARTICLES = [
    {"article": "čl. 1", "heading": "", "paragraphs": [
        "(1) Дозвола се издаје ако рад захтијева најдуже 30 дана.",
        "(2) Дозвола се одбија ако рад захтијева дуже од 30 дана.",
        "(3) Такса се плаћа за вриједност до 1.000,00 КМ:\nа) за физичко лице,\nб) за правно лице које има најмање пет чланова,\nц) за удружење."]},
]
NORMS = [{"id": f"{ACT}#cl-1-{i}", "article": f"čl. 1 st. {i}", "modality": "obligation", "quote": p}
         for i, p in enumerate(ARTICLES[0]["paragraphs"], 1)]


def fixture() -> Path:
    root = Path(tempfile.mkdtemp())
    d = root / "corpus" / ACT
    d.mkdir(parents=True)
    (d / "meta.json").write_text(json.dumps({"title": "Закон о дозволама", "jurisdiction": "fixture", "rank": "law",
                                             "gazette": "Фиктивни гласник 1/26"}), encoding="utf8")
    for name, rows in (("articles", ARTICLES), ("norms", NORMS)):
        (d / f"{name}.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    return root


def schedule() -> dict:
    p = ARTICLES[0]["paragraphs"]
    return {"id": "fixture-1", "act_dir": ACT, "act": "Закон о дозволама", "jurisdiction": "fixture", "rank": "law",
            "gazette": "Фиктивни гласник 1/26", "no_domain_why": "fixture",
            "measures": [{"field": "days", "unit": "dan", "evidence": {"article": "čl. 1 st. 1", "quote": "најдуже 30 дана"}}],
            "outcome": {"kind": "enum", "values": [{"ctor": "yes", "label": "издаје"}, {"ctor": "no", "label": "одбија"}]},
            "rules": [{"cite": "čl. 1 st. 1", "norm": f"{ACT}#cl-1-1", "when": [["le", "days", 30]], "out": "yes", "evidence": p[0]},
                      {"cite": "čl. 1 st. 2", "norm": f"{ACT}#cl-1-2", "when": [["gt", "days", 30]], "out": "no", "evidence": p[1]}]}


class Reading(unittest.TestCase):
    def test_letters_and_digraphs(self):
        self.assertEqual(read("Љубав, њега, џеп, ђак, ћуп, човјек, шест, живот, цијена"),
                         "Ljubav, njega, džep, đak, ćup, čovjek, šest, život, cijena")
        self.assertEqual(read("člana 5. ćč Lj"), "člana 5. ćč Lj")

    def test_look_alike_letters(self):
        # Latin letters inside Cyrillic words, and Cyrillic ones inside Latin words
        self.assertEqual(read("лицa cтoпe Pоба Bода сa"), "lica stope Roba Voda sa")
        self.assertEqual(read("upravlјanja ВiН кW"), "upravljanja BiH kW")
        self.assertEqual(read("tačka с)"), "tačka c)")
        self.assertEqual(read("тачка с)"), "tačka s)")


class Families(unittest.TestCase):
    CASES = [("најмање 30 дана", "dan", 30, "ge", "najmanje"), ("најдуже 30 дана", "dan", 30, "le", "najduže"),
             ("дуже од десет радних дана", "radni dan", 10, "gt", "duže od"), ("више од шест мјесеци", "mjesec", 6, "gt", "više od"),
             ("до пет година", "godina", 5, "le", "do"), ("најмање 24 сата", "sat", 24, "ge", "najmanje"),
             ("најкраће 12 сати", "sat", 12, "ge", "najkraće")]

    def test_counts_in_run(self):
        for words, unit, n, op, _ in self.CASES:
            q = read("ако траје " + words)
            hits = R.counted_amounts(q, unit)
            self.assertEqual([v for v, _ in hits], [n], words)
            self.assertEqual(R.endpoint_at(q, hits[0][1], unit), op, words)
        # a working day is not a calendar day
        self.assertEqual(R.counted_amounts(read("дуже од десет радних дана"), "dan"), [])

    def test_counts_in_triage(self):
        for words, _, _, _, end in self.CASES:
            ts = T.shaped(T.thresholds(read("ако се рад обавља " + words)))
            self.assertEqual([(t["kind"], t["endpoint"]) for t in ts], [("period", end)], words)

    def test_amounts(self):
        for words, op, end in (("до 1.000,00 КМ", "le", "do"), ("више од 1.000,00 КМ", "gt", "više od")):
            q = read("вриједност " + words)
            (v, pos), = R.km_amounts(q)
            self.assertEqual((v, R.endpoint_at(q, pos, "KM")), (100000, op))
            self.assertEqual([(t["kind"], t["endpoint"]) for t in T.shaped(T.thresholds(q))], [("amount", end)])

    def test_exact_count_and_dashed_band(self):
        # MH-764: a count with no endpoint word, a band printed with a dash alone, 'наставних часова'
        q = read("има једну недовољну оцјену")
        (v, pos), = R.counted_amounts(q, "nedovoljna ocjena")
        self.assertEqual((v, R.endpoint_at(q, pos, "nedovoljna ocjena")), (1, None))
        units = {"n": "nedovoljna ocjena"}
        check = lambda text, src: R.check_atom("eq", "n", 1, src, read(text), {}, "čl. 1", units, False, "x")
        self.assertEqual(check("има једну недовољну оцјену", {"exact": "ima"}), [])
        self.assertTrue(check("има једну недовољну оцјену", {}))
        self.assertTrue(check("има једну недовољну оцјену", {"exact": "nema"}))
        self.assertTrue(check("има најмање једну недовољну оцјену", {"exact": "najmanje"}))
        q = read("носи 85-94 бодова")
        self.assertEqual([(v, R.endpoint_at(q, p, "bod")) for v, p in R.counted_amounts(q, "bod")], [(85, "ge"), (94, "le")])
        q = read("има више од 25 наставних часова")
        self.assertEqual([(v, R.endpoint_at(q, p, "sat")) for v, p in R.counted_amounts(q, "sat")], [(25, "gt")])

    def test_band_with_do_and_no_od(self):
        # MH-1225: the lower end is read only when a second count of the same unit follows 'do'
        ends = lambda q: [(v, R.endpoint_at(q, p, "bod")) for v, p in R.counted_amounts(q, "bod")]
        self.assertEqual(ends("ako ima 26 do 30 bodova"), [(26, "ge"), (30, "le")])
        self.assertEqual(ends("ako ima 21 bod do 25 bodova"), [(21, "ge"), (25, "le")])
        self.assertEqual(ends("ako ima 21 bod do kraja godine"), [(21, None)])

    def test_before_and_after_a_period_runs_out(self):
        q = "i prije isteka roka od 24 sata, odnosno poslije isteka roka od 48 sati"
        self.assertEqual([R.endpoint_at(q, pos, "sat") for _, pos in R.counted_amounts(q, "sat")], ["lt", "gt"])


class Act(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.root = fixture()
        cls.addClassCleanup(shutil.rmtree, cls.root)

    def test_triage_groups_and_items(self):
        r = T.triage(ACT, self.root, {})
        g = {x["id"]: x for x in r["groups"]}
        self.assertTrue(g["čl. 1/period"]["eligible"])
        self.assertEqual(g["čl. 1/count"]["provisions"], ["čl. 1 st. 3 tač. b"])
        self.assertIn("čl. 1/amount", g)

    def test_items_are_cited_in_latin_and_quoted_as_printed(self):
        arts = R.articles(ACT, self.root)
        self.assertEqual(R.locate(arts, "čl. 1 st. 3 tač. b"), "б) за правно лице које има најмање пет чланова,")
        self.assertEqual(R.locate(arts, "čl. 1 st. 3 tač. c"), "ц) за удружење.")
        self.assertTrue(R.lead_in(arts, "čl. 1 st. 3 tač. c").endswith("КМ:"))

    def test_inserted_articles_with_a_digraph_or_a_cyrillic_letter_are_cited(self):
        for cite in ("čl. 433lj", "čl. 433nj st. 2", "čl. 433đ", "čl. 433e"):
            self.assertTrue(R.CITE.match(cite), cite)
        self.assertEqual(R.CITE.match("čl. 433lj").group(1), "čl. 433lj")

    def test_schedule_validates(self):
        self.assertEqual(R.validate(schedule(), self.root), [])

    def test_wrong_endpoint_or_threshold_fails(self):
        for atom, words in ((["lt", "days", 30], "endpoint lt"), (["le", "days", 31], "threshold 31")):
            s = schedule()
            s["rules"][0]["when"] = [atom]
            self.assertTrue(any(words in p for p in R.validate(s, self.root)), words)

    def test_quotes_stay_verbatim(self):
        latin = schedule()
        latin["rules"][0]["evidence"] = read(latin["rules"][0]["evidence"])  # right words, not the act's letters
        slip = copy.deepcopy(schedule())
        slip["rules"][0]["evidence"] = slip["rules"][0]["evidence"].replace("рад", "рaд")  # a Latin a
        label = schedule()
        label["outcome"]["values"][0]["label"] = "izdaje"
        for s in (latin, slip, label):
            self.assertTrue(any("verbatim in the act" in p for p in R.validate(s, self.root)))


if __name__ == "__main__":
    unittest.main()
