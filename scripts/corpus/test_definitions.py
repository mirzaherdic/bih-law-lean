"""Tests for definitions.py (MH-349) on fictional acts: every triage class and both kinds of control."""
import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import definitions as D  # noqa: E402


def act(root: Path, juris: str, slug: str, title: str, rank: str, articles: list[dict]) -> Path:
    d = root / juris / slug
    d.mkdir(parents=True)
    (d / "meta.json").write_text(json.dumps({"title": title, "jurisdiction": juris, "rank": rank,
                                             "gazette": "DEMO 1/26"}), encoding="utf-8")
    (d / "articles.jsonl").write_text("\n".join(json.dumps(a, ensure_ascii=False) for a in articles) + "\n",
                                      encoding="utf-8")
    return d


def graph(*dirs):
    return D.build([D.read_act(d) for d in dirs])


def defs_by_term(g):
    return {d["key"]: d for d in g["definitions"]}


class Definitions(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.root = Path(self.tmp.name)

    def tearDown(self):
        self.tmp.cleanup()

    def test_paradox_and_explicit_reference(self):
        """Authority includes sector body; sector body excludes authority: an odd cycle through a negation."""
        law = act(self.root, "state", "zakon-o-demo", "Zakon o demo", "law", [
            {"article": "čl. 2", "heading": "(Definicije)", "paragraphs": [
                "(1) Pojedini pojmovi koji se koriste u ovom zakonu imaju sljedeća značenja:\n"
                "a) organ je tijelo iz člana 4. ovog zakona ili sektorsko tijelo;\n"
                "b) sektorsko tijelo je društvo u oblasti vodosnabdijevanja koje nije organ;"]},
            {"article": "čl. 4", "heading": "(Lista)", "paragraphs": ["(1) Tijelo, u smislu ovog zakona, je ministarstvo."]},
        ])
        g = graph(law)
        by = defs_by_term(g)
        self.assertEqual(by["organ"]["scope"], "act")
        self.assertEqual(by["organ"]["version"], "DEMO 1/26")
        explicit = [e for e in g["edges"] if e["term"] == "tijelo"]
        self.assertTrue(explicit and all(e["resolution"] == "explicit" and e["to"] == by["tijelo"]["id"] for e in explicit))
        self.assertEqual([c["class"] for c in g["circles"]], ["no_meaning?"])
        neg = [e for e in g["edges"] if e["position"] == "negated"]
        self.assertEqual([(e["from"], e["to"]) for e in neg], [(by["sektorsko tijelo"]["id"], by["organ"]["id"])])

    def test_mutual_restriction_is_multiple_meanings(self):
        law = act(self.root, "state", "zakon-o-demo", "Zakon o demo", "law", [
            {"article": "čl. 2", "paragraphs": [
                "U smislu ovog zakona:\n"
                "\"Manjina\" znači zajednica koja je nedovoljno zastupljena;\n"
                "\"Zajednica\" znači manjina koja ispunjava statistički uslov."]},
        ])
        g = graph(law)
        self.assertEqual([c["class"] for c in g["circles"]], ["multiple_meanings?"])

    def test_relational_circle_is_harmless_candidate(self):
        law = act(self.root, "state", "zakon-o-demo", "Zakon o demo", "law", [
            {"article": "čl. 2", "paragraphs": [
                "Pojedini pojmovi koji se koriste u ovom zakonu imaju sljedeće značenje:\n"
                "a) ponuda je dokument koji podnosi ponuđač;\n"
                "b) ponuđač je privredni subjekt koji je dostavio ponudu;"]},
        ])
        g = graph(law)
        self.assertEqual([c["class"] for c in g["circles"]], ["harmless_recursion?"])
        self.assertTrue(all(e["position"] == "mention" for e in g["edges"]))

    def test_self_use_after_first_sentence_is_not_a_circle(self):
        law = act(self.root, "state", "zakon-o-demo", "Zakon o demo", "law", [
            {"article": "čl. 2", "paragraphs": [
                "Pojedini pojmovi koji se koriste u ovom zakonu imaju sljedeće značenje:\n"
                "a) lot je dio predmeta nabavke. Lot se označava u dokumentaciji;"]},
        ])
        self.assertEqual(graph(law)["circles"], [])

    def test_same_scope_pair_and_narrower_special_control(self):
        law = act(self.root, "state", "zakon-o-demo", "Zakon o demo", "law", [
            {"article": "čl. 2", "paragraphs": [
                "Pojedini pojmovi koji se koriste u ovom zakonu imaju sljedeće značenje:\n"
                "a) ponuda je dokument koji podnosi privredni subjekt;"]},
            {"article": "čl. 9", "heading": "(Ponuda)", "paragraphs": ["(1) Ponuda je pisani prijedlog za nabavku."]},
            {"article": "čl. 12", "paragraphs": ["(3) Ponuda, u smislu ovog člana, je i elektronska poruka."]},
        ])
        kinds = sorted(p["kind"] for p in graph(law)["pairs"])
        self.assertEqual(kinds, ["narrower_special", "narrower_special", "same_scope"])

    def test_other_legal_order_is_a_control_only(self):
        a = act(self.root, "fbih", "zakon-o-koncesijama", "Zakon o koncesijama", "law", [
            {"article": "čl. 4", "paragraphs": ["Pojmovi koji se koriste u ovom zakonu imaju sljedeće značenje:\n"
                                                "\"Koncesionar\" - pravno lice kome se dodjeljuje koncesija."]}])
        b = act(self.root, "rs", "zakon-o-koncesijama", "Закон о концесијама", "law", [
            {"article": "čl. 5", "paragraphs": ["Поједини појмови који се користе у овом закону имају сљедеће значење:\n"
                                                "а) концесионар је привредно друштво,"]}])
        g = graph(a, b)
        self.assertEqual(g["pairs"], [])
        self.assertEqual([(c["key"], c["orders"]) for c in g["controls"]], [("koncesionar", ["fbih", "rs"])])
        juris = {d["id"]: d["jurisdiction"] for d in g["definitions"]}
        self.assertTrue(all(juris[e["from"]] == juris[e["to"]] for e in g["edges"]))

    def test_bylaw_sees_its_law_and_redefinition_is_a_control(self):
        law = act(self.root, "state", "zakon-o-demo-nabavkama", "Zakon o demo nabavkama", "law", [
            {"article": "čl. 2", "paragraphs": ["Pojedini pojmovi koji se koriste u ovom zakonu imaju sljedeće značenje:\n"
                                                "a) ugovorni organ je ministarstvo;"]}])
        bylaw = act(self.root, "state", "pravilnik-o-demo", "Pravilnik o demo", "bylaw", [
            {"article": "čl. 1", "paragraphs": ["Ovim pravilnikom provodi se Zakon o demo nabavkama."]},
            {"article": "čl. 3", "paragraphs": ["Izrazi upotrebljeni u ovom pravilniku imaju sljedeće značenje:\n"
                                                "a) \"Notifikacija\" je poruka koju šalje ugovorni organ;\n"
                                                "b) ugovorni organ je i agencija;"]}])
        g = graph(law, bylaw)
        self.assertEqual([p["kind"] for p in g["pairs"]], ["bylaw_own_scope"])
        by = {(d["act"], d["key"]): d for d in g["definitions"]}
        notif = by[("state/pravilnik-o-demo", "notifikacija")]
        targets = {e["to"] for e in g["edges"] if e["from"] == notif["id"]}
        self.assertEqual(targets, {by[("state/zakon-o-demo-nabavkama", "ugovorni organ")]["id"],
                                   by[("state/pravilnik-o-demo", "ugovorni organ")]["id"]})

    def test_glossary_by_heading_pojam_and_jeste(self):
        """MH-370: articles headed "Definicije"/"Tumačenje" are glossaries without a lead-in ('"X" ima značenje …');
        'pojam "X" odnosi se na' and 'X, u smislu ovog zakona, jeste' are definitions."""
        law = act(self.root, "state", "zakon-o-demo-porezu", "Zakon o demo porezu", "law", [
            {"article": "čl. 1", "heading": "Nadležnost", "paragraphs": [
                "Ovim zakonom uređuje se demo porez.",
                "U smislu ovog zakona, pojam \"indirektni porez\" odnosi se na demo porez i akcize."]},
            {"article": "čl. 12", "heading": "Definicije", "paragraphs": [
                "Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost.",
                "Pod pojmom djelatnosti, u smislu stava 1. ovog člana, podrazumijeva se djelatnost trgovca.",
                "Obveznik je lice u čije ime se vrši promet."]},
            {"article": "čl. 20", "paragraphs": ["(1) Radnik, u smislu ovog zakona, jeste fizičko lice."]},
            {"article": "čl. 71", "heading": "Tumačenje", "paragraphs": [
                "U ovom zakonu \"poslovanje\" uključuje svaki oblik trgovine.",
                "\"Dokument\" znači sve na čemu su zabilježeni podaci.",
                "\"Poreski obveznik\" ima značenje dato članom 12. i predstavlja lice koje je obavezno da se registrira."]},
            {"article": "čl. 80", "heading": "Rokovi", "paragraphs": ["Obveznik je dužan platiti porez."]},
        ])
        g = graph(law)
        got = {(d["key"], d["provision"], d["verb"]) for d in g["definitions"]}
        self.assertTrue({("indirektni porez", "čl. 1 ¶2", "odnosi se na"), ("poreski obveznik", "čl. 12", "je"),
                         ("obveznik", "čl. 12 ¶3", "je"), ("radnik", "čl. 20 st. 1", "jeste"),
                         ("dokument", "čl. 71 ¶2", "znači"), ("poreski obveznik", "čl. 71 ¶3", "ima značenje")} <= got)
        self.assertFalse([k for k, p, _ in got if p.startswith("čl. 80")])   # no heading glossary, no definition
        pairs = [(p["kind"], p["key"]) for p in g["pairs"]]
        self.assertIn(("same_scope", "poreski obveznik"), pairs)

    def test_term_key_is_cautious(self):
        self.assertEqual(D.term_key("„Концесионар“"), "koncesionar")
        self.assertEqual(D.term_key("Jedinstveni rječnik (CPV)"), "jedinstveni rječnik")
        self.assertNotEqual(D.term_key("uslov"), D.term_key("uvjet"))


if __name__ == "__main__":
    unittest.main()
