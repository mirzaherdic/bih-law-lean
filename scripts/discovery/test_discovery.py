"""Tests of the MH-355/MH-374/MH-383/MH-387/MH-394 discovery pilot (no Lean needed: the answers are read from answers.json, and
`lake build` checks them as theorems)."""
import copy
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(HERE.parent))

import run  # noqa: E402
import check_findings  # noqa: E402


def schedule(sid: str) -> dict:
    return next(s for s in run.load_schedules() if s["id"] == sid)


def rule(sch: dict, cite: str) -> dict:
    return next(r for r in sch["rules"] if r["cite"] == cite)


class Evidence(unittest.TestCase):
    def test_all_schedules_validate(self):
        for s in run.load_schedules():
            self.assertEqual(run.validate(s), [], s["id"])

    def test_wrong_endpoint_fails(self):
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 1 tač. g")["when"] = [["gt", "value", 9000000]]  # text: 'jednaka ili veća od'
        self.assertTrue(any("endpoint gt" in p for p in run.validate(s)))

    def test_wrong_threshold_fails(self):
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 1 tač. f")["when"][1][2] = 9000001
        self.assertTrue(any("threshold 9000001" in p for p in run.validate(s)))

    def test_wrong_unit_fails(self):
        s = copy.deepcopy(schedule("zjn-93"))
        s["variants"][0]["rules"][0]["when"][0][2] = 800000  # fening variant with the KM number
        self.assertTrue(any("threshold 800000 fening" in p for p in run.validate(s)))

    def test_altered_quote_fails(self):
        s = copy.deepcopy(schedule("zjn-93"))
        rule(s, "čl. 93 st. 8")["evidence"] = rule(s, "čl. 93 st. 8")["evidence"].replace("do 800", "manje od 800")
        self.assertTrue(any("not verbatim" in p for p in run.validate(s)))

    def test_wrong_outcome_fails(self):
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 1 tač. a")["out"] = 80000
        self.assertTrue(any("outcome 80000" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-93"))
        rule(s, "čl. 93 st. 7")["out"] = "filijala"
        self.assertTrue(any("outcome label" in p for p in run.validate(s)))

    def test_only_controls_alter(self):
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 1 tač. g")["altered"] = "tried"
        self.assertTrue(any("only a control" in p for p in run.validate(s)))

    def test_missing_article_fails(self):
        s = copy.deepcopy(schedule("zjn-93"))
        s["outside"][0]["article"] = "čl. 93 st. 40"
        self.assertTrue(any("not found" in p for p in run.validate(s)))

    def test_feature_words_must_be_in_the_quote(self):
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 5")["given"][0][2] = "nije poznata u trenutku donošenja odluke"
        self.assertTrue(any("words for unknown" in p for p in run.validate(s)))

    def test_undeclared_feature_or_value_fails(self):
        s = copy.deepcopy(schedule("zjn-87"))
        rule(s, "čl. 87 st. 2")["given"][0][1] = "usluge"
        self.assertTrue(any("not a value of feature subject" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 5")["given"][0][0] = "published"
        self.assertTrue(any("undeclared feature published" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-108"))
        rule(s, "čl. 108 st. 5")["given"][0][1] = 1  # a feature is never a number
        self.assertTrue(any("not a value of feature unknown" in p for p in run.validate(s)))

    def test_feature_quote_and_label_checked(self):
        s = copy.deepcopy(schedule("zjn-93"))
        s["features"][0]["evidence"]["quote"] = "institucija entiteta"
        self.assertTrue(any("feature stateOrBrcko: quote" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-87"))
        s["features"][0]["values"][1]["label"] = "radove"
        self.assertTrue(any("label 'radove'" in p for p in run.validate(s)))

    def test_feature_is_not_a_measure(self):
        s = copy.deepcopy(schedule("zjn-108"))
        s["features"][0]["field"] = "value"
        self.assertTrue(any("new lower-case identifier" in p for p in run.validate(s)))

    def test_exception_needs_words_and_reading(self):
        s = copy.deepcopy(schedule("zjn-93"))
        rule(s, "čl. 93 st. 8")["unless"][0]["words"] = "osim institucija Bosne i Hercegovine"
        self.assertTrue(any("exception čl. 93 st. 7 are not verbatim" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-93"))
        rule(s, "čl. 93 st. 8")["unless"][0]["reading"] = ""
        self.assertTrue(any("reading that makes it one" in p for p in run.validate(s)))

    def test_alternative_evidence_checked(self):
        s = copy.deepcopy(schedule("zjn-87"))
        rule(s, "čl. 87 st. 2")["or"][0]["when"][0][2] = 70000
        self.assertTrue(any("threshold 70000" in p for p in run.validate(s)))

    def test_stance_checked_against_words_and_norm(self):
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 2")["stance"] = "permission"  # 'obavezna je'; norms.jsonl: obligation
        ps = run.validate(s)
        self.assertTrue(any("needs 'može'" in p for p in ps))
        self.assertTrue(any("differs from the norm's modality obligation" in p for p in ps))
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 87 st. 4")["stance"] = "duty"  # 'može'
        self.assertTrue(any("do not state a duty" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        del rule(s, "čl. 14 st. 3")["stance"]
        self.assertTrue(any("needs a stance" in p for p in run.validate(s)))

    def test_outcome_set_checked(self):
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 3")["out"]["members"].append(["konkurentskiZahtjev", "konkurentski zahtjev"])
        self.assertTrue(any("words for outcome konkurentskiZahtjev" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 87 st. 4")["out"]["articles"] = [25, 34]  # the words say čl. 25.-35.
        self.assertTrue(any("do not name čl. 25–34" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 1")["out"]["all_except"][0][1] = "osim direktnog sporazuma"
        self.assertTrue(any("words for outcome direktniSporazum" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        s["outcome"]["values"][0]["label"] = "otvoreni postupak"
        self.assertTrue(any("label 'otvoreni postupak'" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-87"))
        rule(s, "čl. 87 st. 2")["stance"] = "duty"  # an enum schedule takes no stances
        self.assertTrue(any("need a set or bound outcome" in p for p in run.validate(s)))

    def test_outcome_sets(self):
        s = schedule("zjn-14")
        six = ["otvoreni", "ograniceni", "pregovarackiSObjavom", "pregovarackiBezObjave", "takmicarskiDijalog", "konkurs"]
        self.assertEqual(run.rule_members(s, rule(s, "čl. 14 st. 1")), six + ["konkurentskiZahtjev"])
        self.assertEqual(run.rule_members(s, rule(s, "čl. 87 st. 4")), six)
        self.assertEqual(run.rule_members(s, rule(s, "čl. 14 st. 3")), six)
        self.assertEqual(run.rule_members(s, rule(s, "čl. 87 st. 3")), six + ["direktniSporazum"])

    def test_widening_needs_a_permission_and_a_reading(self):
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 87 st. 2")["also"][0]["reading"] = ""
        self.assertTrue(any("reading that makes it one" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 1")["also"] = copy.deepcopy(rule(s, "čl. 87 st. 2")["also"])
        self.assertTrue(any("only a duty is widened" in p for p in run.validate(s)))

    def test_referenced_threshold_checked(self):
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 4")["when"][0][0] = "gt"  # 'jednaka ili veća od vrijednosti iz stava (1)'
        self.assertTrue(any("endpoint gt for 50000" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 4")["when"][0][3]["ref"] = "čl. 14 st. 3"
        self.assertTrue(any("do not name st. 3" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 4")["when"][1][2] = 300000
        self.assertTrue(any("threshold 300000 KM is not an amount of the quote of čl. 14 st. 2 tač. a" in p
                            for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 87 st. 4")["when"][0][0] = "le"  # inherits 'manja od' from st. 2
        self.assertTrue(any("not what the words of čl. 87 st. 2 say" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 4")["given"][1][3] = "čl. 14 st. 2 tač. b"  # no threshold refers to it
        self.assertTrue(any("which no threshold of the alternative refers to" in p for p in run.validate(s)))

    def test_shared_endpoint_checked(self):
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 1")["or"][0]["when"][0][0] = "le"  # '... manje od 50.000,00 KM, ..., ili 80.000,00 KM'
        self.assertTrue(any("not shared from 'manje od'" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-14"))
        rule(s, "čl. 14 st. 1")["or"][0]["when"][0][3]["shared"] = "postupaka"
        self.assertTrue(any("not shared from 'postupaka'" in p for p in run.validate(s)))

    def test_sentence_citations(self):
        arts = run.articles("state/zakon-o-javnim-nabavkama")
        self.assertEqual(run.locate(arts, "čl. 61 st. 2 sentence 2"),
                         "Garancija za ozbiljnost ponude ne može se zahtijevati ako je vrijednost nabavke manja od 100.000,00 KM.")
        self.assertIsNone(run.locate(arts, "čl. 61 st. 2 sentence 3"))
        self.assertEqual(run.ident("čl. 61 st. 4 sentence 2"), "c61_4_s2")

    def test_percentages(self):
        from fractions import Fraction
        self.assertEqual(run.percent_fraction("1,5%"), Fraction(3, 200))
        self.assertEqual(run.percent_fraction("10%"), Fraction(1, 10))
        self.assertIsNone(run.percent_fraction("1.5%"))

    def test_share_checked_against_the_quote(self):
        """The percentage and the measure it is a share of must follow each other in the words."""
        s = copy.deepcopy(schedule("zjn-61"))
        rule(s, "čl. 61 st. 3 sentence 1")["out"]["hi"]["of"] = "contract"  # 'procijenjene vrijednosti ugovora'
        self.assertTrue(any("do not give 1,5% of 'vrijednosti ugovora'" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-61"))
        rule(s, "čl. 61 st. 3 sentence 1")["out"]["hi"]["share"] = "1,6%"
        self.assertTrue(any("do not give 1,6%" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-61"))
        rule(s, "čl. 61 st. 4 sentence 2")["out"]["words"] = "10% od vrijednosti ugovora"  # no ceiling word
        self.assertTrue(any("no ceiling word" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-61"))
        s["measures"][2]["unit"] = "KM"
        self.assertTrue(any("not in the outcome's unit" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-61"))
        del s["outcome"]["rounding"]
        self.assertTrue(any("needs its rounding" in p for p in run.validate(s)))

    def test_banking_ceiling_words(self):
        """MH-394: the banking ceiling wordings are ceilings; the same words without the negation, or a floor, are not."""
        for words in ("ne smije prelaziti 25%", "ne smije biti veći od 10%", "ne može biti veće od 25%",
                      "ne može preći 10%", "ne može, direktno ili indirektno, imati vlasničko učešće u jednom pravnom licu koji prelazi 15%"):
            self.assertTrue(run.CEILING_WORDS.search(words), words)
        for words in ("smije prelaziti 25%", "može prelaziti 25%", "smije biti veći od 10%", "ne smije biti manji od 10%",
                      "može biti veće od 25%", "ne može biti niže od 25%", "može preći 10%", "učešće može preći 49%",
                      "može imati vlasničko učešće u jednom pravnom licu koji prelazi 15%",
                      "ne može imati učešće. Učešće koje prelazi 15%"):
            self.assertFalse(run.CEILING_WORDS.search(words), words)

    def test_banking_ceiling_words_needed(self):
        """Each banking rule's bound fails without its ceiling word."""
        for sid, cite, words in (("zbanke-fbih-90", "čl. 90 st. 1", "25% osnovnog kapitala banke"),
                                 ("zbanke-fbih-90", "čl. 90 st. 2", "10% osnovnog kapitala banke"),
                                 ("zbanke-fbih-94", "čl. 94 st. 4 clause 1", "imati vlasničko učešće u jednom pravnom licu koji prelazi 15% njenog regulatornog kapitala"),
                                 ("zbanke-fbih-94", "čl. 94 st. 4 clause 2", "10% njenog regulatornog kapitala"),
                                 ("zbanke-fbih-94", "čl. 94 st. 5 clause 1", "25% priznatog kapitala banke"),
                                 ("zbanke-fbih-94", "čl. 94 st. 6", "40% iznosa priznatog kapitala banke")):
            s = copy.deepcopy(schedule(sid))
            rule(s, cite)["out"]["words"] = words
            self.assertTrue(any("no ceiling word" in p for p in run.validate(s)), cite)

    def test_clause_citations(self):
        arts = run.articles("fbih/zakon-o-bankama")
        self.assertEqual(run.locate(arts, "čl. 94 st. 4 clause 2"),
                         "vlasničko učešće u nefinansijskom licu ne može preći 10% njenog regulatornog kapitala")
        self.assertIsNone(run.locate(arts, "čl. 94 st. 4 clause 4"))
        self.assertIsNone(run.locate(arts, "čl. 94 st. 6 clause 1"))  # one clause: cite the paragraph
        self.assertEqual(run.ident("čl. 94 st. 5 clause 2"), "c94_5_k2")

    def test_share_words_of_a_measure(self):
        """Several share words need the measure's definition, and each must be in one of its quotes."""
        s = copy.deepcopy(schedule("zbanke-fbih-94"))
        del s["measures"][0]["defined"]
        self.assertTrue(any("several share_words but no definition" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zbanke-fbih-94"))
        s["measures"][0]["share_words"].append("osnovnog kapitala banke")
        self.assertTrue(any("no share_words in its own quote" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zbanke-fbih-94"))
        s["measures"][0]["share_words"].remove("iznosa priznatog kapitala banke")
        self.assertTrue(any("do not give 40%" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zbanke-fbih-94"))
        s["measures"][0]["also"][0]["quote"] = "ne može biti veće od 25% regulatornog kapitala banke"
        self.assertTrue(any("quote for čl. 94 st. 5 is not verbatim" in p for p in run.validate(s)))

    def test_prohibitions_and_bounds(self):
        s = copy.deepcopy(schedule("zjn-61"))
        rule(s, "čl. 61 st. 2 sentence 2")["stance"] = "permission"  # 'ne može se zahtijevati'; norm: prohibition
        ps = run.validate(s)
        self.assertTrue(any("needs 'može'" in p for p in ps))
        self.assertTrue(any("differs from the norm's modality prohibition" in p for p in ps))
        s = copy.deepcopy(schedule("zjn-61"))
        rule(s, "čl. 61 st. 2 sentence 2")["out"] = {"hi": {"const": 0}, "words": "Garancija za ozbiljnost ponude"}
        self.assertTrue(any("a bound of 0 is a prohibition" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-61"))
        rule(s, "čl. 61 st. 3 sentence 1")["out"]["hi"] = None  # a duty naming no amount
        self.assertTrue(any("only a permission may name no upper end" in p for p in run.validate(s)))

    def test_limit_needs_its_paragraph_a_prohibition_and_a_reading(self):
        s = copy.deepcopy(schedule("zjn-61"))
        rule(s, "čl. 61 st. 4 sentence 1")["limited_by"]["reading"] = ""
        self.assertTrue(any("a limit needs the reading" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-61"))
        lim = rule(s, "čl. 61 st. 4 sentence 1")["limited_by"]
        lim["cite"], lim["words"] = "čl. 61 st. 3 sentence 1", "neće preći 1,5% procijenjene vrijednosti ugovora"
        self.assertTrue(any("another sentence of the rule's own paragraph" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("zjn-61"))
        rule(s, "čl. 61 st. 2 sentence 2")["limited_by"] = copy.deepcopy(rule(s, "čl. 61 st. 4 sentence 1")["limited_by"])
        self.assertTrue(any("only a permission naming no amount is limited" in p for p in run.validate(s)))

    def test_bounds_in_lean(self):
        s = schedule("zjn-61")
        self.assertEqual(run.rule_out_lean(s, rule(s, "čl. 61 st. 3 sentence 1")), "(.duty, ⟨0, some (.share 1 3 200)⟩)")
        self.assertEqual(run.rule_out_lean(s, rule(s, "čl. 61 st. 2 sentence 2")), "(.duty, ⟨0, some (.const 0)⟩)")
        # the permission of st. 4 sentence 1 is read with its limit (sentence 2)
        self.assertEqual(run.rule_out_lean(s, rule(s, "čl. 61 st. 4 sentence 1")), "(.permission, ⟨0, some (.share 2 1 10)⟩)")

    def test_assignments(self):
        self.assertEqual(run.assignments(schedule("zjn-108")), [(False,), (True,)])
        self.assertEqual(run.assignments(schedule("zjn-87")), [("robaIliUsluge",), ("radovi",)])
        self.assertEqual(len(run.assignments(schedule("zjn-14"))), 6)

    def test_endpoint_words(self):
        cases = {"do": "le", "od": "ge", "manja od iznosa od": "lt", "jednaka ili manja od iznosa od": "le",
                 "u iznosu većem od": "gt", "jednaka ili veća od": "ge", "nije jednaka ili veća od": "lt",
                 "nije veća od": "le", "prelazi": "gt", "manje od": "lt", "za": None,
                 "ne prelazi iznos od": "le", "prelazi iznos od": "gt",  # MH-683
                 "ako pristojba iznosi više od": "gt", "i više od": "ge"}  # MH-1413
        for words, op in cases.items():
            self.assertEqual(run.endpoint(words + " "), op, words)


class Mh538(unittest.TestCase):
    """MH-538: the currency written out, 'Zabranjeno je … koje prelazi' and 'može biti najviše do' as ceilings of a
    duty, and rules read a contrario, each with a negative control."""

    def test_currency_written_out(self):
        self.assertEqual([v for v, _ in run.km_amounts("veće od 800 konvertibilnih maraka, manji od 100 konvertibilnih maraka")],
                         [80000, 10000])
        self.assertEqual([v for v, _ in run.km_amounts("1.000,00 konvertibilnih maraka i 5 KM")], [100000, 500])
        self.assertEqual(run.km_amounts("800 maraka"), [])  # not the currency's name
        self.assertEqual(run.km_amounts("800 KMX"), [])
        q = "Zahtjev za povrat PDV podnosi se samo za iznose PDV-a veće od 800 konvertibilnih maraka."
        self.assertEqual([run.endpoint_at(q, pos, "KM") for _, pos in run.km_amounts(q)], ["gt"])

    def test_prohibition_and_maximum_ceilings(self):
        for words in ("Zabranjeno je da banka … ima: 1) učešće u pravnom licu koje prelazi iznos od 5%",
                      "može biti najviše do 15%"):
            self.assertTrue(run.CEILING_WORDS.search(words), words)
        for words in ("Dozvoljeno je da banka ima učešće koje prelazi iznos od 5%", "Zabranjeno je. Učešće koje prelazi 5%"):
            self.assertFalse(run.CEILING_WORDS.search(words), words)
        self.assertTrue(run.PROHIBITION_WORDS.search("Zabranjeno je da banka"))

    def test_rs_banking_stances(self):
        s = schedule("zbanke-rs-111")
        self.assertEqual(run.validate(s), [])
        t = copy.deepcopy(s)
        rule(t, "čl. 111 st. 2")["stance"] = "permission"  # 'može biti najviše do' is not a permission
        self.assertTrue(any("not a maximum" in p for p in run.validate(t)))
        t = copy.deepcopy(s)
        rule(t, "čl. 111 st. 1")["out"]["words"] = "učešće u pravnom licu ili u zavisnom društvu tog pravnog lica koje prelazi iznos od 5% priznatog kapitala banke"
        self.assertTrue(any("no ceiling word" in p for p in run.validate(t)))  # without 'Zabranjeno je'
        t = copy.deepcopy(s)
        rule(t, "čl. 111 st. 1")["stance_words"] = "ima"
        self.assertTrue(any("do not state a duty" in p for p in run.validate(t)))

    def test_nemaju_is_fewer_than(self):
        self.assertEqual(run.counted_endpoint("koja na dan stupanja na snagu ovog Zakona nemaju "), "lt")
        self.assertEqual(run.counted_endpoint("koja imaju "), None)
        t = copy.deepcopy(schedule("usk-zoo-167"))
        rule(t, "čl. 167 st. 4")["when"][0][0] = "le"
        self.assertTrue(any("endpoint le for 30" in p for p in run.validate(t)))

    def test_contrario_checked(self):
        s = schedule("pdv-pravilnik-94")
        self.assertEqual(run.validate(s), [])
        self.assertEqual(run.ident("čl. 94 st. 5 (a contrario)"), "c94_5_ac")
        cases = [
            (lambda t: rule(t, "čl. 94 st. 5 (a contrario)")["when"][0].__setitem__(0, "gt"), "endpoint le for 800"),
            (lambda t: rule(t, "čl. 94 st. 5 (a contrario)")["contrario"].__setitem__("words", "nikad"), "allow the a contrario"),
            (lambda t: rule(t, "čl. 94 st. 5 (a contrario)")["contrario"].pop("reading"), "needs its reading"),
            (lambda t: rule(t, "čl. 94 st. 5 (a contrario)").__setitem__("out", "podnosi"), "needs 'of'"),
            (lambda t: rule(t, "čl. 94 st. 5 (a contrario)")["when"].append(["gt", "vat", 0]), "exactly one threshold"),
            (lambda t: rule(t, "čl. 94 st. 5 (a contrario)").__setitem__("cite", "čl. 94 st. 5 sentence 1"), "needs ' (a contrario)'"),
        ]
        for change, msg in cases:
            t = copy.deepcopy(s)
            change(t)
            self.assertTrue(any(msg in p for p in run.validate(t)), msg)


class Mh171(unittest.TestCase):
    """MH-171: the value an a contrario rule names may be printed in one of its `spellings` ('su donesene' for the
    label 'donesena'), with a negative control."""

    def test_contrario_spellings(self):
        s = schedule("tk-zup-32")
        self.assertEqual(run.validate(s), [])
        t = copy.deepcopy(s)
        t["outcome"]["values"][0].pop("spellings")
        self.assertTrue(any("of the value read a contrario is not in the quote" in p for p in run.validate(t)))
        t = copy.deepcopy(s)
        t["outcome"]["values"][0]["spellings"] = ["donesen"]  # a whole word only: 'donesen' is not 'donesene'
        self.assertTrue(any("of the value read a contrario is not in the quote" in p for p in run.validate(t)))


class Mh548(unittest.TestCase):
    """MH-548: the accusative 'stariju od'/'mlađu od' as counted endpoints, and list items numbered '1)' cited as
    'tač. 1', each with a negative control."""

    def test_accusative_age_endpoints(self):
        self.assertEqual(run.counted_endpoint("za odrasle i djecu stariju od "), "gt")
        self.assertEqual(run.counted_endpoint("za djecu mlađu od "), "lt")
        self.assertEqual(run.counted_endpoint("za djecu nije stariju od "), "le")
        self.assertIsNone(run.counted_endpoint("za djecu starosti "))

    def test_genitive_age_endpoints(self):  # MH-862
        self.assertEqual(run.counted_endpoint("roditelj/skrbnik polaznika mlađeg od "), "lt")
        self.assertEqual(run.counted_endpoint("ugovor polaznika starijeg od "), "gt")
        self.assertEqual(run.counted_endpoint("polaznika ne starijeg od "), "le")
        self.assertEqual(run.counted_endpoint("s djetetom mlađim od "), "lt")  # MH-1311
        self.assertEqual(run.counted_endpoint("s djetetom starijim od "), "gt")
        self.assertEqual(run.counted_endpoint("prema djetetu starijem od "), "gt")
        self.assertEqual(run.counted_endpoint("djetetu mlađem od "), "lt")
        self.assertEqual(run.counted_endpoint("polaznika od "), "ge")

    def test_numbered_items(self):
        s = schedule("rs-zozo-73")
        self.assertEqual(run.validate(s), [])
        t = copy.deepcopy(s)
        rule(t, "čl. 73 st. 1 tač. 1")["cite"] = "čl. 73 st. 1 tač. 9"  # no item 9)
        self.assertTrue(any("not found in the corpus" in p for p in run.validate(t)))
        t = copy.deepcopy(s)
        rule(t, "čl. 73 st. 1 tač. 2")["when"] = [["ge", "age", 15]]  # 'starije od' is strictly above
        self.assertTrue(any("not what the words say" in p for p in run.validate(t)))

    def test_new_schedules_validate(self):
        for sid in ("fpio-81", "usk-pson-11", "usk-zso-155", "fbih-pbu-145"):
            self.assertEqual(run.validate(schedule(sid)), [], sid)
        t = copy.deepcopy(schedule("fbih-pbu-145"))
        rule(t, "čl. 145 tač. c")["when"] = [["gt", "age", 6]]  # the words say 7
        self.assertTrue(run.validate(t))


class Mh167(unittest.TestCase):
    """MH-167: the dative 'dužem od'/'kraćem od' (a prison term 'u trajanju dužem od tri mjeseca') as counted
    endpoints, with a negative control."""

    def test_dative_duration_endpoints(self):
        self.assertEqual(run.counted_endpoint("kazne zatvora u trajanju dužem od "), "gt")
        self.assertEqual(run.counted_endpoint("kazne zatvora u trajanju kraćem od "), "lt")
        self.assertEqual(run.counted_endpoint("u trajanju ne dužem od "), "le")
        self.assertEqual(run.counted_endpoint("dopust u trajanju duljem od "), "gt")  # MH-987: Croatian dative
        self.assertEqual(run.counted_endpoint("dopust u trajanju ne duljem od "), "le")
        self.assertEqual(run.counted_endpoint("trajanje ugovora ne može biti duže od "), "le")  # MH-1004
        self.assertEqual(run.counted_endpoint("rok ne može biti kraći od "), "lt")  # the prohibited side (rs-zor-192)
        self.assertEqual(run.counted_endpoint("osuđenim na kaznu zatvora dužu od "), "gt")  # MH-1317: accusative
        self.assertEqual(run.counted_endpoint("na kaznu zatvora ne kraću od "), "ge")
        self.assertIsNone(run.counted_endpoint("kazne zatvora u trajanju "))
        q = "u trajanju dužem od tri mjeseca, odnosno u trajanju kraćem od tri mjeseca"
        self.assertEqual([(v, run.endpoint_at(q, p, "mjesec")) for v, p in run.counted_amounts(q, "mjesec")],
                         [(3, "gt"), (3, "lt")])

class Mh209(unittest.TestCase):
    """MH-209: a count in digits restated in words in brackets ('najmanje 3 (tri) godine iskustva', HNK Zakon o gradnji
    čl. 17 st. 4), with negative controls (the words alone in brackets, another unit word)."""

    def test_thousands_point_with_a_stray_space(self):
        # MH-951: the traffic law čl. 185 st. 6 prints '7. 500 kg'
        q = "čija je najveća dozvoljena masa veća od 7. 500 kg."
        self.assertEqual([(v, run.endpoint_at(q, p, "kg")) for v, p in run.counted_amounts(q, "kg")], [(7500, "gt")])
        self.assertEqual([v for v, _ in run.counted_amounts("iz člana 7. 15 kg", "kg")], [15])

    def test_restated_count(self):
        q = "ako je diplomirani inženjer ili inženjer odgovarajuće struke, ima najmanje 3 (tri) godine iskustva u struci"
        self.assertEqual([(v, run.endpoint_at(q, p, "godina")) for v, p in run.counted_amounts(q, "godina")],
                         [(3, "ge")])
        self.assertEqual([v for v, _ in run.counted_amounts("u roku od 2 (dvije) godine od dana", "godina")], [2])
        self.assertEqual(run.counted_amounts("ima (tri) godine iskustva", "godina"), [])
        self.assertEqual(run.counted_amounts("najmanje 3 (tri) mjeseca", "godina"), [])

    def test_mora_states_a_duty(self):
        self.assertIsNotNone(run.DUTY_WORDS.search("investitor mora povjeriti"))
        self.assertIsNotNone(run.DUTY_WORDS.search("građevine moraju biti projektirane"))
        self.assertIsNone(run.DUTY_WORDS.search("izvedbeni projekt ne mora raditi projektant"))
        self.assertIsNone(run.DUTY_WORDS.search("investitor smije povjeriti"))


class Mh176(unittest.TestCase):
    """MH-176: failing grades counted ('jednu ili više ocjena nedovoljan (1)', 'jednu ili dvije nedovoljne ocjene', 'tri
    i više nedovoljnih ocjena', 'više od dvije nedovoljne zaključne brojčane ocjene'), and a canton name with diacritics
    ('Zeničko-dobojski' for canton-zenicko-dobojski); each with a negative control."""

    def test_failing_grade_counts(self):
        unit = "nedovoljna ocjena"
        def got(q):
            return [(v, run.endpoint_at(q, p, unit)) for v, p in run.counted_amounts(q, unit)]
        self.assertEqual(got("imaju jednu ili više ocjena nedovoljan (1) prevode se"), [(1, "ge")])
        self.assertEqual(got("ima jednu ili dvije ocjene nedovoljan (1) prevodi se"), [(1, "ge"), (2, "le")])
        self.assertEqual(got("ima tri i više nedovoljnih ocjena i učenik"), [(3, "ge")])
        self.assertEqual(got("ima više od dvije nedovoljne zaključne brojčane ocjene ne ponavlja"), [(2, "gt")])
        self.assertEqual(got("ima tri ili više zaključnih ocjena nedovoljan (1), upućuje se"), [(3, "ge")])
        self.assertEqual(got("ima jednu ili dvije zaključne ocjene nedovoljan (1), upućuje se"), [(1, "ge"), (2, "le")])
        self.assertEqual(got("ima tri ocjene odličan"), [])  # not failing grades
        self.assertEqual(run.validate(schedule("zdk-os-53")), [])
        t = copy.deepcopy(schedule("zdk-os-53"))
        rule(t, "čl. 53 st. 5")["when"] = [["gt", "fails", 3]]  # the words say 'tri i više' (ge)
        self.assertTrue(any("not what the words say" in p for p in run.validate(t)))

    def test_canton_name_with_diacritics(self):
        t = copy.deepcopy(schedule("zdk-os-53"))
        self.assertFalse(any("canton_name" in p for p in run.validate(t)))
        t["canton_name"] = "Zenički"
        self.assertTrue(any("canton_name" in p for p in run.validate(t)))


class Mh230(unittest.TestCase):
    """MH-230: failing subjects counted ('iz najviše dva predmeta', 'iz tri ili više predmeta', 'iz najviše jednog
    nastavnog predmeta') and 'upućuju se' as a duty's words; each with a negative control."""

    def test_subject_counts(self):
        unit = "predmet"
        def got(q):
            return [(v, run.endpoint_at(q, p, unit)) for v, p in run.counted_amounts(q, unit)]
        self.assertEqual(got("ocijenjen iz najviše dva predmeta ocjenom nedovoljan"), [(2, "le")])
        self.assertEqual(got("negativnom ocjenom iz tri ili više predmeta, kao i"), [(3, "ge")])
        self.assertEqual(got("iz najviše jednog nastavnog predmeta imaju ocjenu"), [(1, "le")])
        self.assertEqual(got("iz najviše dva nastavna predmeta upućuju se"), [(2, "le")])
        self.assertEqual(got("ima tri ocjene odličan"), [])  # not subjects
        self.assertEqual(run.validate(schedule("k10-ss-83")), [])
        t = copy.deepcopy(schedule("k10-ss-83"))
        rule(t, "čl. 83 st. 4")["when"] = [["gt", "neg", 3]]  # the words say 'tri ili više' (ge)
        self.assertTrue(any("not what the words say" in p for p in run.validate(t)))

    def test_uputiti_is_a_duty(self):
        self.assertEqual(run.validate(schedule("k10-os-50")), [])
        q = "Učenici predmetne nastave … upućuju se na popravni ispit."
        self.assertEqual(run.check_stance({"stance": "duty", "stance_words": "upućuju se"}, q, "x"), [])
        self.assertTrue(run.check_stance({"stance": "permission", "stance_words": "upućuju se"}, q, "x"))
        self.assertTrue(run.check_stance({"stance": "duty", "stance_words": "na popravni"}, q, "x"))


class Mh971(unittest.TestCase):
    """MH-971: a reached age, 'nije navršio tri godine' (below three), with negative controls."""

    def test_reached_age(self):
        self.assertEqual(run.counted_endpoint("Državljaninu koji nije navršio "), "lt")
        self.assertEqual(run.counted_endpoint("lice koje je navršilo "), "ge")
        self.assertIsNone(run.counted_endpoint("lice koje navršava "))
        self.assertEqual(run.validate(schedule("bih-zpi-29")), [])
        t = copy.deepcopy(schedule("bih-zpi-29"))
        rule(t, "čl. 29 st. 1 sentence 2 clause 1")["when"] = [["le", "age", 3]]
        self.assertTrue(any("not what the words say" in p for p in run.validate(t)))


class Mh221(unittest.TestCase):
    """MH-221: students counted in the genitive plural ('za preko 100 studenata'), with a negative control."""

    def test_students_genitive_plural(self):
        def got(q):
            return [(v, run.endpoint_at(q, p, "student")) for v, p in run.counted_amounts(q, "student")]
        self.assertEqual(got("u roku od 8 radnih dana za preko 100 studenata, koji izlaze"), [(100, "gt")])
        self.assertEqual(got("u roku 5 radnih dana do 50 studenta, koji izlaze"), [(50, "le")])
        self.assertEqual(got("za preko 100 učenika"), [])  # pupils are not students
        self.assertEqual(run.validate(schedule("ks-vo-97")), [])
        t = copy.deepcopy(schedule("ks-vo-97"))
        rule(t, "čl. 97 st. 8 clause 2")["when"] = [["ge", "students", 100]]  # the words say 'preko' (gt)
        self.assertTrue(any("not what the words say" in p for p in run.validate(t)))


class Mh1780(unittest.TestCase):
    """MH-1780: 'iznad' before a KM amount is above it, as it already was for counted units; with a negative control."""

    def test_iznad_km(self):
        self.assertEqual(run.endpoint("Poklon vrijednosti iznad "), "gt")
        self.assertEqual(run.endpoint("Poklon u vrijednosti do "), "le")
        self.assertEqual(run.validate(schedule("bih-zssi-15")), [])
        t = copy.deepcopy(schedule("bih-zssi-15"))
        rule(t, "čl. 15 st. 4")["when"] = [["ge", "value", 300]]  # the words say 'iznad' (gt)
        self.assertTrue(any("not what the words say" in p for p in run.validate(t)))


class Mh714(unittest.TestCase):
    """MH-714: mass and volume counted in their own units (kg, tona, litra), items numbered '1.' and their lettered
    sub-items ('čl. 10 tač. 1 c'), and the upper end of a range 'od 50 - 100 t'; each with a negative control."""

    def test_mass_and_volume_units(self):
        self.assertEqual([v for v, _ in run.counted_amounts("b) od 1.001 kg do 1.500 kg 15,00 KM", "kg")], [1001, 1500])
        self.assertEqual([v for v, _ in run.counted_amounts("2. od 3 do 10 tona 8,00 KM", "tona")], [3, 10])
        self.assertEqual([v for v, _ in run.counted_amounts("2. od 10.000 do 50.000 litara 0,0015 KM", "litra")],
                         [10000, 50000])
        self.assertEqual(run.counted_amounts("c) od 2,5 do 5 t 7,00 KM", "tona")[0][0], 5)  # '2,5' is not a count
        self.assertEqual(run.counted_amounts("2. od 3 do 10 tona 8,00 KM", "kg"), [])  # a tonne is not a kilogram

    def test_range_upper_end(self):
        self.assertEqual(run.counted_endpoint("mjesečnog ulaska od 50 - "), "le")
        self.assertEqual(run.counted_endpoint("mjesečnog ulaska od "), "ge")
        self.assertIsNone(run.counted_endpoint("mjesečnog ulaska "))

    def test_dot_items_and_sub_items(self):
        lines = ["Lead-in:", "1. Jaja:", "a) do 1.000 kg 10,00 KM", "b) od 1.001 kg 15,00 KM", "2. Proizvodi od jaja",
                 "a) do 3 t 10,00 KM"]
        self.assertEqual(run.item_text(lines, "1 b"), "b) od 1.001 kg 15,00 KM")
        self.assertEqual(run.item_text(lines, "2 a"), "a) do 3 t 10,00 KM")
        self.assertTrue(run.item_text(lines, "1").startswith("1. Jaja: a)"))
        self.assertIsNone(run.item_text(lines, "1 c"))
        self.assertEqual(run.ident("čl. 10 tač. 1 c"), "c10_1c")

    def test_numbered_sub_items_of_lettered_items(self):
        """MH-198: 'čl. 101 st. 2 tač. b 3' cites the sub-item '3)' of item 'b)' (the SBK leave bands); the sub-item
        of another item and a missing one are not taken (negative controls)."""
        lines = ["(2) Lead-in:", "a) na osnovi stručne spreme:", "1) VSS – 4 radna dana,", "2) SSS – 3 radna dana;",
                 "b) na osnovi radnog staža:", "1) od 3 do 5 godina – 2 radna dana,", "2) od 5 do 7 godina – 4 radna dana,"]
        self.assertEqual(run.item_text(lines, "b 2"), "2) od 5 do 7 godina – 4 radna dana,")
        self.assertEqual(run.item_text(lines, "a 2"), "2) SSS – 3 radna dana;")
        self.assertIsNone(run.item_text(lines, "b 3"))
        self.assertEqual(run.ident("čl. 101 st. 2 tač. b 3"), "c101_2_b3")
        self.assertEqual(run.cite_parts("čl. 101 st. 2 tač. b 3"), ("čl. 101", "2"))

    def test_new_schedules_validate(self):
        for sid in ("fbih-vet-naknade-8", "fbih-vet-naknade-9", "fbih-vet-naknade-10-1", "fbih-vet-naknade-11",
                    "fbih-vet-naknade-13", "fbih-vet-naknade-14", "fbih-vet-naknade-16", "fbih-vet-naknade-18",
                    "fbih-vet-naknade-20", "fbih-vet-naknade-10-3"):
            self.assertEqual(run.validate(schedule(sid)), [], sid)
        t = copy.deepcopy(schedule("fbih-vet-naknade-10-1"))
        rule(t, "čl. 10 tač. 1 d")["when"] = [["ge", "kilos", 3001], ["le", "kilos", 10000]]  # invents the missing band
        self.assertTrue(any("not an amount of the quote" in p for p in run.validate(t)))
        t = copy.deepcopy(schedule("fbih-vet-naknade-8"))
        rule(t, "čl. 8 tač. 2")["when"] = [["gt", "tonnes", 3], ["le", "tonnes", 10]]  # 'od 3' includes 3
        self.assertTrue(any("not what the words say" in p for p in run.validate(t)))
        t = copy.deepcopy(schedule("fbih-vet-naknade-8"))
        t["measures"][0]["unit"] = "kg"  # the article counts tonnes
        self.assertTrue(run.validate(t))


class Mh216(unittest.TestCase):
    """MH-216: 'čl. 101 st. 2 row N' cites row N of a table printed as lines of cells (the ŽZH police officers' leave
    table); the header, row 0 and a row past the end are not taken (negative controls)."""

    ZPS = "canton-zapadnohercegovacki/zakon-o-policijskim-sluzbenicima-zupanije-zapadnohercegovacke"

    def test_table_rows(self):
        arts = run.articles(self.ZPS)
        self.assertEqual(run.locate(arts, "čl. 101 st. 2 row 1"), "Od 6 mjeseci do 3 godine | 20")
        self.assertEqual(run.locate(arts, "čl. 101 st. 2 row 9"), "Preko 25 godina | 30")
        self.assertIsNone(run.locate(arts, "čl. 101 st. 2 row 0"))
        self.assertIsNone(run.locate(arts, "čl. 101 st. 2 row 10"))
        self.assertIsNone(run.locate(arts, "čl. 101 st. 1 row 1"))  # a paragraph without a table
        self.assertEqual(run.ident("čl. 101 st. 2 row 3"), "c101_2_r3")
        self.assertEqual(run.cite_parts("čl. 101 st. 2 row 3"), ("čl. 101", "2"))

    def test_schedule_validates(self):
        self.assertEqual(run.validate(schedule("zzh-zps-101")), [])
        t = copy.deepcopy(schedule("zzh-zps-101"))
        rule(t, "čl. 101 st. 2 row 3")["out"] = "d21"  # the row gives 22 days
        self.assertTrue(run.validate(t))


class Mh234(unittest.TestCase):
    """MH-234: a table the text layer gave as one run of cells (the Kanton 10 police officers' leave table, čl. 101
    st. 2) is cited by row through the rows its schedule declares (`table_rows`), which must make up the run exactly;
    rows that do not, a table already printed as lines of cells, and a row cited without the declaration are refused
    (negative controls)."""

    ZPS = "canton-10/zakon-o-policijskim-sluzbenicima-kantona-10"

    def test_declared_rows(self):
        s = schedule("k10-zps-101")
        arts = run.articles(self.ZPS)
        self.assertIsNone(run.locate(arts, "čl. 101 st. 2 row 2"))  # no lines of cells: nothing without the declaration
        self.assertEqual(run.declare_table_rows(s, arts), [])
        self.assertEqual(run.locate(arts, "čl. 101 st. 2 row 2"), "od 2 do 4 godine 22")
        self.assertEqual(run.locate(arts, "čl. 101 st. 2 row 12"), "preko 25 godina 36")
        self.assertIsNone(run.locate(arts, "čl. 101 st. 2 row 13"))
        self.assertIsNone(run.locate(arts, "čl. 101 st. 1 row 1"))

    def test_declaration_checked(self):
        self.assertEqual(run.validate(schedule("k10-zps-101")), [])
        t = copy.deepcopy(schedule("k10-zps-101"))
        t["table_rows"][0]["rows"][1] = "od 2 do 5 godina 22"  # not the printed row
        self.assertTrue(any("do not make up" in p for p in run.validate(t)))
        t = copy.deepcopy(schedule("k10-zps-101"))
        del t["table_rows"][0]["rows"][-1]  # a row left out
        self.assertTrue(any("do not make up" in p for p in run.validate(t)))
        t = copy.deepcopy(schedule("k10-zps-101"))
        del t["table_rows"]  # rows cited without the declaration
        self.assertTrue(run.validate(t))
        z = copy.deepcopy(schedule("zzh-zps-101"))
        z["table_rows"] = [{"article": "čl. 101 st. 2", "header": "Godine radnog iskustva | Radni dani", "rows": ["x"]}]
        self.assertTrue(any("lines of cells" in p for p in run.validate(z)))


class Mh1099(unittest.TestCase):
    """MH-1099: a table printed one row a line with no mark between the cells (the Tuzlanski police officers' leave table,
    čl. 107 st. 2) is cited through `table_rows` too; a row changed, left out or run together with the next is refused."""

    def test_rows_on_lines(self):
        s = schedule("tk-zps-107")
        self.assertEqual(run.validate(s), [])
        arts = run.articles(s["act_dir"])
        self.assertEqual(run.declare_table_rows(s, arts), [])
        self.assertEqual(run.locate(arts, "čl. 107 st. 2 row 2"), "од 2 до 5 година 24")
        self.assertEqual(run.locate(arts, "čl. 107 st. 2 row 10"), "преко 26 година 36")

    def test_declaration_checked(self):
        rows = schedule("tk-zps-107")["table_rows"][0]["rows"]
        for bad in (["од 6 мјесеци до 3 године 22"] + rows[1:], rows[:-1], rows[1:], [rows[0] + " " + rows[1]] + rows[2:]):
            t = copy.deepcopy(schedule("tk-zps-107"))
            t["table_rows"][0]["rows"] = bad
            self.assertTrue(any("do not make up" in p for p in run.validate(t)))


class Mh647(unittest.TestCase):
    """MH-647: an item's text runs to the next item, `given` words and an item's outcome may come from the lead-in of
    its list, outcome spellings are matched as whole words, and 'st. N' of an article without numbered paragraphs is
    its N-th paragraph; each with a negative control."""

    MSR = "state/pravilnik-o-medicinskim-sredstvima"
    PSI = "fbih/pravilnik-o-polaganju-strucnih-ispita-iz-oblasti-arhitekture-gradjevinarstva-elektrotehnike-masinstva-i-saobracaja-9-06"

    def test_item_runs_to_next_item(self):
        arts = run.articles(self.MSR)
        self.assertEqual(run.locate(arts, "čl. 12 tač. a"), "a) Klasu I; Ako se upotrebljavaju kao mehanička prepreka "
                         "za kompresiju ili upijanje tekućine iz rana, kao što su: povezi za rane, zavoji za rane i slično.")
        self.assertTrue(run.locate(arts, "čl. 13 tač. a").endswith("ili u nosnim otvorima."))  # with its sub-items
        self.assertNotIn("Klasu IIa", run.locate(arts, "čl. 13 tač. a"))  # stops at the next lettered item
        self.assertIsNone(run.locate(arts, "čl. 12 tač. e"))

    def test_lead_in(self):
        arts = run.articles(self.MSR)
        self.assertEqual(run.lead_in(arts, "čl. 12 tač. b"),
                         "Sva neinvazivna medicinska sredstva koja dolaze u kontakt s oštećenom kožom razvrstavaju se u:")
        self.assertIsNone(run.lead_in(arts, "čl. 12"))  # names no item
        s = schedule("msr-klase-ni-rane")
        self.assertEqual(run.validate(s), [])
        t = copy.deepcopy(s)
        rule(t, "čl. 12 tač. a")["given"][0][2] = "koja sadrže lijekove"  # words of tač. d, not of the lead-in
        self.assertTrue(any("are not in the lead-in" in p for p in run.validate(t)))
        t = copy.deepcopy(s)
        rule(t, "čl. 9")["given"][0] = ["pravilo1", True, "Neinvazivna", "lead-in"]  # čl. 9 names no item
        self.assertTrue(any("names no item" in p for p in run.validate(t)))

    def test_outcome_in_lead_in(self):
        s = schedule("zlms-79")
        self.assertEqual(run.validate(s), [])
        t = copy.deepcopy(s)
        rule(t, "čl. 79 st. 1 tač. e")["out"] = "ovlastena"  # 'laboratorija ovlaštena' is neither in tač. e nor its lead-in
        self.assertTrue(any("not in the quote or its lead-in" in p for p in run.validate(t)))

    def test_spellings_whole_word(self):
        s = schedule("msr-klase-otvori")
        self.assertEqual(run.validate(s), [])
        t = copy.deepcopy(s)
        rule(t, "čl. 13 tač. b")["out"] = "klasaI"  # 'Klasu I' is only a prefix of 'Klasu IIa'
        self.assertTrue(any("no spelling of outcome 'Klasu I'" in p for p in run.validate(t)))

    def test_unnumbered_paragraphs(self):
        arts = run.articles(self.PSI)
        self.assertTrue(run.locate(arts, "čl. 28 st. 2").startswith("Kandidat koji je položio stručni ispit"))
        self.assertIsNone(run.locate(arts, "čl. 28 st. 3"))
        self.assertEqual(run.validate(schedule("fbih-psi-9-06-28")), [])

    def test_new_schedules_validate(self):
        for sid in ("msr-klase-sastav", "msr-klase-ni-tekucine", "msr-klase-aktivna-dijagnostika",
                    "msr-klase-aktivna-davanje", "msr-klase-ivd", "zlms-66"):
            self.assertEqual(run.validate(schedule(sid)), [], sid)


class CountedUnits(unittest.TestCase):
    """MH-525: thresholds counted in whole units (days, hours, years, persons, …) and dates, on fictional quotes and
    on the counted-unit schedules. Each negative control changes one thing: the unit word, the number word, the
    endpoint, the kind of day."""

    def atom(self, op, k, unit, quote):
        return run.check_atom(op, "m", k, {}, quote, {}, "čl. 1", {"m": unit}, False, "fixture")

    def test_counts_in_digits_and_words(self):
        q = "Rad ne može trajati više od deset časova sedmično, niti duže od četiri časa dnevno, ni 1.000 sati ukupno."
        self.assertEqual([v for v, _ in run.counted_amounts(q, "sat")], [10, 4, 1000])
        self.assertEqual([v for v, _ in run.counted_amounts("dvadeset i pet dana, sto dvadeset tri člana", "dan")], [25])
        self.assertEqual([v for v, _ in run.counted_amounts("sto dvadeset tri člana", "član")], [123])
        self.assertEqual(run.counted_amounts("do navršene 18. godine", "godina"), [])  # an ordinal is not a count
        self.assertEqual(run.counted_amounts("1,5 godina", "godina"), [])  # not a whole count

    def test_endpoint_words(self):
        cases = {"najmanje": "ge", "ne manje od": "ge", "najviše": "le", "ne više od": "le", "najviše do": "le",
                 "više od": "gt", "duže od": "gt", "dulje od": "gt", "ne dulje od": "le", "stariji od": "gt", "starije od": "gt", "preko": "gt",
                 "manje od": "lt", "kraće od": "lt", "mlađi od": "lt", "mlađe od": "lt", "nije stariji od": "le",
                 "nije mlađi od": "ge", "do": "le", "od": "ge", "jednak ili veći od": "ge", "za": None,
                 "jednak ili kraći od": "le", "jednako ili duže od": "ge", "nije jednak ili kraći od": "gt",  # MH-1100
                 "do navršenih": "le", "od navršenih": "ge", "sa navršenih": "ge", "navršenih": None}
        for words, op in cases.items():
            self.assertEqual(run.counted_endpoint(words + " "), op, words)
        q = "za 15 godina staža i više a manje od 20 godina"
        self.assertEqual([(v, run.endpoint_at(q, p, "godina")) for v, p in run.counted_amounts(q, "godina")],
                         [(15, "ge"), (20, "lt")])

    def test_alternative_after_the_count(self):
        """MH-1446: 'od tri mjeseca ili manje', 'tri mjeseca ili kraći' are at most three; other words before stay as read."""
        for q, op in {"rok od tri mjeseca ili manje": "le", "rok dospijeća tri mjeseca ili kraći": "le",
                      "rok od tri mjeseca ili duži": "ge", "rok od tri mjeseca": "ge", "duži od tri mjeseca ili kraći": "gt",
                      "najviše tri mjeseca ili manje": "le", "od tri mjeseca ili manje od pet radnika": "ge"}.items():
            self.assertEqual([(v, run.endpoint_at(q, p, "mjesec")) for v, p in run.counted_amounts(q, "mjesec")], [(3, op)], q)

    def test_fictional_controls(self):
        q = "Radnik ne može raditi više od deset časova sedmično."
        self.assertEqual(self.atom("gt", 10, "sat", q), [])
        self.assertTrue(any("threshold 11 sat" in p for p in self.atom("gt", 11, "sat", q)))  # wrong number word
        self.assertTrue(any("threshold 10 dan" in p for p in self.atom("gt", 10, "dan", q)))  # wrong unit word
        self.assertTrue(any("endpoint ge" in p for p in self.atom("ge", 10, "sat", q)))  # wrong endpoint
        q = "Komisija odlučuje ako su glasala najmanje pet članova."
        self.assertEqual(self.atom("ge", 5, "član", q), [])
        self.assertTrue(any("endpoint le" in p for p in self.atom("le", 5, "član", q)))
        self.assertTrue(any("threshold 4 član" in p for p in self.atom("ge", 4, "član", q)))  # 'pet' is not four
        q = "Lice koje nije starije od 50 godina života."
        self.assertEqual(self.atom("le", 50, "godina", q), [])
        self.assertTrue(any("endpoint gt" in p for p in self.atom("gt", 50, "godina", q)))
        self.assertTrue(any("threshold 50 mjesec" in p for p in self.atom("le", 50, "mjesec", q)))

    def test_calendar_and_working_days_are_never_one_another(self):
        self.assertEqual(run.counted_amounts("u roku od osam radnih dana", "dan"), [])
        self.assertEqual(run.counted_amounts("u roku od osam dana", "radni dan"), [])
        self.assertEqual([v for v, _ in run.counted_amounts("osam radnih dana", "radni dan")], [8])
        self.assertEqual([v for v, _ in run.counted_amounts("15 kalendarskih dana", "dan")], [15])
        self.assertTrue(any("threshold 8 dan" in p for p in self.atom("ge", 8, "dan", "najmanje osam radnih dana")))

    def test_dates_are_days_from_a_stated_epoch(self):
        unit = "dan od 1.1.2000"
        q = "za prava stečena do 31.07.1998. i od 1. januara 2011. godine"
        self.assertEqual([v for v, _ in run.counted_amounts(q, unit)], [4018])  # 1998 is before the epoch
        self.assertEqual(self.atom("ge", 4018, unit, q), [])
        self.assertTrue(any("endpoint le" in p for p in self.atom("le", 4018, unit, q)))
        self.assertTrue(any("threshold 4019" in p for p in self.atom("ge", 4019, unit, q)))  # the day after is not it
        self.assertEqual([v for v, _ in run.counted_amounts(q, "dan od 1.1.1990")], [3133, 7670])

    def test_unknown_unit_fails(self):
        self.assertTrue(any("not a known unit" in p for p in self.atom("gt", 10, "minuta", "više od deset minuta")))
        s = copy.deepcopy(schedule("rs-zor-61"))
        s["measures"][0]["unit"] = "časova"
        self.assertTrue(any("unknown unit 'časova'" in p for p in run.validate(s)))

    def test_schedule_controls(self):
        s = copy.deepcopy(schedule("rs-zor-61"))
        rule(s, "čl. 61 st. 2")["when"] = [["ge", "hours", 180]]  # 'više od 180 časova' is gt
        self.assertTrue(any("endpoint ge for 180 sat" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("rs-zor-61"))
        s["measures"][0]["unit"] = "dan"  # the quotes count hours, not days
        self.assertTrue(any("threshold 180 dan" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("fbih-zor-38"))
        rule(s, "čl. 38 st. 3")["or"][1]["when"] = [["le", "childAge", 4]]  # 'do tri godine života'
        self.assertTrue(any("threshold 4 godina" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("rs-zpio-85"))
        rule(s, "čl. 85 st. 3 tač. a")["when"][0] = ["gt", "service", 15]  # '15 godina … i više' is ge
        self.assertTrue(any("endpoint gt for 15 godina" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("usk-pson-40"))
        rule(s, "čl. 40 st. 5 tač. b")["when"][1] = ["lt", "pupils", 600]  # 'od 400 do 600 učenika' is le
        self.assertTrue(any("endpoint lt for 600 učenik" in p for p in run.validate(s)))
        s = copy.deepcopy(schedule("usk-pson-40"))
        s["canton_name"] = "Sarajevo"
        self.assertTrue(any("canton_name" in p for p in run.validate(s)))

    def test_canton_jurisdiction(self):
        s = schedule("usk-pson-40")
        self.assertEqual(run.findings_jurisdiction(s), "canton:Unsko-sanski")
        self.assertEqual(run.lean_jurisdiction(s), '.canton "Unsko-sanski"')
        self.assertEqual(run.lean_jurisdiction(schedule("zjn-93")), ".state")


class Answers(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.schedules = run.load_schedules()
        cls.answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        cls.results, cls.cands = run.analyse(cls.schedules, cls.answers, run.known_findings())
        cls.by_id = {e["id"]: e for e in cls.results["schedules"]}

    def variant(self, sid, name):
        return next(v for v in self.by_id[sid]["variants"] if v["name"] == name)

    def test_generated_files_current(self):
        self.assertEqual(run.main(["--check"]), 0)

    def test_positive_control_found_and_genuine(self):
        k = self.by_id["zjn-108"]["known"][0]
        self.assertEqual((k["finding"], k["found"], k["verdict"]), ("BIH-0075", True, "genuine"))

    def test_feature_only_overlap_found_without_the_exception(self):
        """st. 5 has no threshold: its collisions with st. 1 exist only through the feature (noexc)."""
        v = self.variant("zjn-108", "noexc")
        pairs = {tuple(c["pair"]): c for c in v["collisions"]}
        c = pairs[("čl. 108 st. 1 tač. a", "čl. 108 st. 5")]
        self.assertEqual((c["witness"]["features"], c["witness"]["point"]), ({"unknown": True}, [0]))
        self.assertEqual(len([p for p in pairs if "čl. 108 st. 5" in p]), 7)

    def test_exception_repairs_it(self):
        text = self.variant("zjn-108", "text")
        self.assertEqual([c["pair"] for c in text["collisions"]], [["čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"]])
        self.assertEqual(len(self.by_id["zjn-108"]["removed_by_exceptions"]), 7)
        self.assertEqual(self.variant("zjn-108", "text")["gaps"], "none")

    def test_category_clause_of_93(self):
        self.assertEqual(self.variant("zjn-93", "text")["overlaps"], "none")
        v = self.variant("zjn-93", "noexc")
        self.assertEqual([(c["pair"], c["witness"]["features"], c["verdict"]) for c in v["collisions"]],
                         [(["čl. 93 st. 7", "čl. 93 st. 8"], {"stateOrBrcko": True}, "genuine")])

    def test_works_settled_for_every_subject(self):
        v = self.variant("zjn-87", "text")
        self.assertEqual([(c["pair"], c["verdict"]) for c in v["collisions"]], [(["čl. 87 st. 2", "čl. 87 st. 3"], "settled")])
        incl = self.answers["zjn-87"]["text"]["incl"]["c87_3 c87_2"]
        self.assertEqual([r["result"] for r in incl], ["none", "none"])

    def test_counted_unit_schedules(self):
        """MH-525: the four counted-unit schedules, searched fresh."""
        self.assertEqual(self.variant("rs-zor-61", "text")["overlaps"], "none")
        self.assertEqual([(r["pair"], r["witness"]["point"], r["verdict_without"])
                          for r in self.by_id["rs-zor-61"]["removed_by_exceptions"]],
                         [(["čl. 61 st. 2", "čl. 61 st. 3"], [181], "genuine")])
        v = self.variant("fbih-zor-38", "text")
        self.assertEqual([(c["pair"], c["verdict"], c["more_specific"]) for c in v["collisions"]],
                         [(["čl. 38 st. 3", "čl. 38 st. 4"], "settled", "čl. 38 st. 4")])
        self.assertEqual(self.by_id["fbih-zor-38"]["known"][0]["found"], True)
        v = self.variant("rs-zpio-85", "text")
        self.assertEqual((v["overlaps"], v["gaps"]), ("none", "none"))
        v = self.variant("usk-pson-40", "text")
        self.assertEqual([(c["pair"], c["witness"]["point"], c["verdict"], [d["id"] for d in c["duplicates"]])
                          for c in v["collisions"]],
                         [(["čl. 40 st. 5 tač. a", "čl. 40 st. 5 tač. b"], [400], "genuine", ["BIH-0270"])])
        self.assertEqual(v["gaps"], "none")

    # Raw collisions a session reread and recorded as no candidate (documentation/screening/<issue>.json); any other
    # new genuine collision fails here until a session rereads it.
    REVIEWED = {
        ("fbih-kz-384", "čl. 384 st. 1", "čl. 385 st. 2"): "MH-1313: both articles lay down the same band at each amount and the higher amount displaces the lower inside each, so nothing is left to collide",
        ("fbih-kz-384", "čl. 384 st. 1", "čl. 385 st. 3"): "MH-1313: both articles lay down the same band at each amount and the higher amount displaces the lower inside each, so nothing is left to collide",
        ("fbih-kz-384", "čl. 384 st. 1", "čl. 395 st. 2"): "MH-1313: two acts: keeping a movable thing entrusted at work, and changing the outcome of data processing",
        ("fbih-kz-384", "čl. 384 st. 1", "čl. 395 st. 3"): "MH-1313: two acts: keeping a movable thing entrusted at work, and changing the outcome of data processing",
        ("fbih-kz-384", "čl. 384 st. 2", "čl. 385 st. 1"): "MH-1313: both articles lay down the same band at each amount and the higher amount displaces the lower inside each, so nothing is left to collide",
        ("fbih-kz-384", "čl. 384 st. 2", "čl. 385 st. 3"): "MH-1313: both articles lay down the same band at each amount and the higher amount displaces the lower inside each, so nothing is left to collide",
        ("fbih-kz-384", "čl. 384 st. 2", "čl. 395 st. 1"): "MH-1313: two acts: keeping a movable thing entrusted at work, and changing the outcome of data processing",
        ("fbih-kz-384", "čl. 384 st. 2", "čl. 395 st. 2"): "MH-1313: two acts: keeping a movable thing entrusted at work, and changing the outcome of data processing",
        ("fbih-kz-384", "čl. 384 st. 2", "čl. 395 st. 3"): "MH-1313: two acts: keeping a movable thing entrusted at work, and changing the outcome of data processing",
        ("fbih-kz-384", "čl. 384 st. 3", "čl. 385 st. 1"): "MH-1313: both articles lay down the same band at each amount and the higher amount displaces the lower inside each, so nothing is left to collide",
        ("fbih-kz-384", "čl. 384 st. 3", "čl. 385 st. 2"): "MH-1313: both articles lay down the same band at each amount and the higher amount displaces the lower inside each, so nothing is left to collide",
        ("fbih-kz-384", "čl. 384 st. 3", "čl. 395 st. 1"): "MH-1313: two acts: keeping a movable thing entrusted at work, and changing the outcome of data processing",
        ("fbih-kz-384", "čl. 384 st. 3", "čl. 395 st. 2"): "MH-1313: two acts: keeping a movable thing entrusted at work, and changing the outcome of data processing",
        ("fbih-kz-384", "čl. 384 st. 3", "čl. 395 st. 3"): "MH-1313: two acts: keeping a movable thing entrusted at work, and changing the outcome of data processing",
        ("fbih-kz-384", "čl. 385 st. 1", "čl. 395 st. 2"): "MH-1313: two acts: deceiving an authorised person into a payment, and changing the outcome of data processing, where no person is deceived",
        ("fbih-kz-384", "čl. 385 st. 1", "čl. 395 st. 3"): "MH-1313: two acts: deceiving an authorised person into a payment, and changing the outcome of data processing, where no person is deceived",
        ("fbih-kz-384", "čl. 385 st. 2", "čl. 395 st. 1"): "MH-1313: two acts: deceiving an authorised person into a payment, and changing the outcome of data processing, where no person is deceived",
        ("fbih-kz-384", "čl. 385 st. 2", "čl. 395 st. 2"): "MH-1313: two acts: deceiving an authorised person into a payment, and changing the outcome of data processing, where no person is deceived",
        ("fbih-kz-384", "čl. 385 st. 2", "čl. 395 st. 3"): "MH-1313: two acts: deceiving an authorised person into a payment, and changing the outcome of data processing, where no person is deceived",
        ("fbih-kz-384", "čl. 385 st. 3", "čl. 395 st. 1"): "MH-1313: two acts: deceiving an authorised person into a payment, and changing the outcome of data processing, where no person is deceived",
        ("fbih-kz-384", "čl. 385 st. 3", "čl. 395 st. 2"): "MH-1313: two acts: deceiving an authorised person into a payment, and changing the outcome of data processing, where no person is deceived",
        ("fbih-kz-384", "čl. 385 st. 3", "čl. 395 st. 3"): "MH-1313: two acts: deceiving an authorised person into a payment, and changing the outcome of data processing, where no person is deceived",
        ("fbih-pbu-145", "čl. 145 tač. a", "čl. 145 tač. b"): "MH-548: two minimum areas per bed; 4,5 m2 meets both",
        ("usk-zso-155", "čl. 155 st. 1 tač. b", "čl. 155 st. 1 tač. c"): "MH-548: two permissions ('može imati')",
        ("msr-klase-aktivna-davanje", "čl. 17 st. 2 tač. a", "čl. 19 tač. b"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-aktivna-davanje", "čl. 17 st. 2 tač. b", "čl. 19 tač. a"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-aktivna-dijagnostika", "čl. 18 st. 1 tač. a", "čl. 18 st. 1 tač. b"): "MH-647: tač. b the riskier case Rule 10 singles out",
        ("msr-klase-aktivna-dijagnostika", "čl. 17 st. 2 tač. a", "čl. 18 st. 1 tač. b"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-aktivna-dijagnostika", "čl. 17 st. 2 tač. b", "čl. 18 st. 1 tač. a"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-ivd", "čl. 5 st. 4 tač. e", "čl. 5 st. 4 tač. g"): "MH-647: two rules; čl. 8 st. 7, the classes read as rising from A to D",
        ("msr-klase-ivd", "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. g"): "MH-647: two rules; čl. 8 st. 7, the classes read as rising from A to D",
        ("msr-klase-ivd", "čl. 5 st. 4 tač. d", "čl. 5 st. 4 tač. e"): "MH-647: two rules; čl. 8 st. 7, the classes read as rising from A to D",
        ("msr-klase-ivd", "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. g"): "MH-647: two rules; čl. 8 st. 7, the classes read as rising from A to D",
        ("msr-klase-ivd", "čl. 5 st. 4 tač. c", "čl. 5 st. 4 tač. e"): "MH-647: two rules; čl. 8 st. 7, the classes read as rising from A to D",
        ("msr-klase-ivd", "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. g"): "MH-647: two rules; čl. 8 st. 7, the classes read as rising from A to D",
        ("msr-klase-ivd", "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. e"): "MH-647: two rules; čl. 8 st. 7, the classes read as rising from A to D",
        ("msr-klase-ivd", "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. d"): "MH-647: two rules; čl. 8 st. 7, the classes read as rising from A to D",
        ("msr-klase-ivd", "čl. 5 st. 4 tač. a", "čl. 5 st. 4 tač. c"): "MH-647: two rules; čl. 8 st. 7, the classes read as rising from A to D",
        ("msr-klase-kirurska", "čl. 14 st. 2 tač. a", "čl. 15 tač. a"): "MH-647: two rules; Rule 6's heading (transient use) and čl. 8 st. 7",
        ("msr-klase-kirurska", "čl. 14 st. 2 tač. a", "čl. 16 st. 2 tač. b"): "MH-647: two rules; Rule 6's heading (transient use) and čl. 8 st. 7",
        ("msr-klase-kirurska", "čl. 14 st. 2 tač. a", "čl. 16 st. 2 tač. a"): "MH-647: two rules; Rule 6's heading (transient use) and čl. 8 st. 7",
        ("msr-klase-kirurska", "čl. 14 st. 2 tač. b", "čl. 16 st. 2 tač. b"): "MH-647: two rules; Rule 6's heading (transient use) and čl. 8 st. 7",
        ("msr-klase-ni-rane", "čl. 12 tač. b", "čl. 12 tač. d"): "MH-647: tač. d with čl. 21 and 25 tač. b (III) under čl. 8 st. 7",
        ("msr-klase-ni-rane", "čl. 12 tač. b", "čl. 12 tač. c"): "MH-647: tač. c the riskier case Rule 4 singles out",
        ("msr-klase-ni-rane", "čl. 12 tač. c", "čl. 12 tač. d"): "MH-647: tač. d with čl. 21 and 25 tač. b (III) under čl. 8 st. 7",
        ("msr-klase-ni-rane", "čl. 12 tač. a", "čl. 12 tač. d"): "MH-647: tač. d with čl. 21 and 25 tač. b (III) under čl. 8 st. 7",
        ("msr-klase-ni-rane", "čl. 12 tač. a", "čl. 12 tač. c"): "MH-647: tač. c the riskier case Rule 4 singles out",
        ("msr-klase-ni-rane", "čl. 9", "čl. 12 tač. b"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-ni-rane", "čl. 9", "čl. 12 tač. d"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-ni-rane", "čl. 9", "čl. 12 tač. c"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-ni-tekucine", "čl. 11 st. 1", "čl. 11 st. 2"): "MH-647: st. 2 read as the narrower case of st. 1 (means of changing blood)",
        ("msr-klase-ni-tekucine", "čl. 10 st. 3", "čl. 11 st. 2"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-ni-tekucine", "čl. 10 st. 1", "čl. 11 st. 1"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-ni-tekucine", "čl. 10 st. 3", "čl. 11 st. 1"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-ni-tekucine", "čl. 9", "čl. 11 st. 2"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-ni-tekucine", "čl. 9", "čl. 11 st. 1"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-ni-tekucine", "čl. 9", "čl. 10 st. 1"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-otvori", "čl. 13 tač. b", "čl. 13 tač. c"): "MH-647: tač. c (long-term) narrower than tač. b 3, which repeats the rule's subject",
        ("msr-klase-otvori", "čl. 13 tač. a", "čl. 13 tač. c"): "MH-647: the place items read as reliefs narrower than tač. c; leads back to BIH-0587",
        ("msr-klase-sastav", "čl. 22 tač. a", "čl. 25 tač. b"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-sastav", "čl. 22 tač. a", "čl. 25 tač. a"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-sastav", "čl. 21", "čl. 22 tač. a"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("msr-klase-sastav", "čl. 21", "čl. 25 tač. a"): "MH-647: two numbered rules; čl. 8 st. 7 gives the higher class",
        ("zlms-66", "čl. 66 st. 3", "čl. 66 st. 8"): "MH-647: st. 8 is the Agency's own authorisation testing, the narrower case",
        ("zlms-79", "čl. 79 st. 1 tač. e", "čl. 79 st. 2"): "MH-647: st. 2 names only tač. c; tač. e its narrower case for high-risk batches",
        ("pnp-ms-prijava", "čl. 10 st. 1", "čl. 12 st. 1"): "MH-670: the čl. 10 items a serious misuse could meet exclude it on their words (tač. c only cause, d, e 2, f)",
        ("pnp-ms-prijava", "čl. 13", "čl. 33 st. 1"): "MH-670: releases of Chapter II (manufacturer) do not reach Chapter VI ('ostalih sudionika')",
        ("pnp-ms-prijava", "čl. 12 st. 3", "čl. 33 st. 1"): "MH-670: releases of Chapter II (manufacturer) do not reach Chapter VI ('ostalih sudionika')",
        ("pnp-ms-prijava", "čl. 10 st. 1", "čl. 33 st. 1"): "MH-670: releases of Chapter II (manufacturer) do not reach Chapter VI ('ostalih sudionika')",
        ("pnp-ms-prijava", "čl. 5 st. 2", "čl. 12 st. 3"): "MH-670: čl. 12 is the act's rule on misuse; st. 3 would have no effect otherwise",
        ("ppvms-uvoz", "čl. 14 st. 1 tač. c", "čl. 14 st. 2"): "MH-670: st. 2 gives humanitarian and clinical-trial imports to the ministries whatever the need",
        ("ppvms-uvoz", "čl. 14 st. 1 tač. b", "čl. 14 st. 2"): "MH-670: st. 2 gives humanitarian and clinical-trial imports to the ministries whatever the need",
        ("ppvms-uvoz", "čl. 14 st. 1 tač. a", "čl. 14 st. 2"): "MH-670: st. 2 gives humanitarian and clinical-trial imports to the ministries whatever the need",
        ("ppvms-uvoz", "čl. 13 st. 1", "čl. 14 st. 2"): "MH-670: st. 1 releases only from the Agency's consent; the ministries' approval does not contradict it",
        ("fbih-zpd-36-4", "čl. 36 st. 3", "čl. 36 st. 4"): "MH-685: direct foreign income is another source, or the one employer's salary on which the employee pays the advance himself (čl. 27 st. 10)",
        ("fbih-zpd-36-5", "čl. 36 st. 3", "čl. 36 st. 5"): "MH-685: income with a return or from abroad is never final; final income is not entered in the return, so st. 5 is the rule for it",
        ("fbih-zpd-37-1", "čl. 37 st. 2", "čl. 37 st. 7"): "MH-685: st. 2 governs the tax withheld under čl. 27, st. 7 the annual tax on several sources; st. 7 outside the Federation left to MH-688",
        ("fbih-zpd-37-2", "čl. 37 st. 3", "čl. 37 st. 7"): "MH-685: st. 3 governs the advance and lump sum (čl. 29–31), st. 7 the annual tax on several sources",
        ("fbih-zpd-37-2", "čl. 37 st. 4 clause 1", "čl. 37 st. 7"): "MH-685: st. 4 governs the tax paid under čl. 32 (advances, final withholdings), st. 7 the annual tax on several sources",
        ("fbih-zpd-37-2", "čl. 37 st. 4 clause 2", "čl. 37 st. 7"): "MH-685: st. 4 governs the tax paid under čl. 32 (advances, final withholdings), st. 7 the annual tax on several sources",
        ("fbih-zpd-37-2", "čl. 37 st. 5", "čl. 37 st. 7"): "MH-685: capital income is taxed finally (čl. 33 st. 3) and never enters the annual tax of st. 7",
        ("fbih-zpd-37-2", "čl. 37 st. 6 clause 2", "čl. 37 st. 7"): "MH-685: winnings are taxed finally (čl. 34 st. 2) and never enter the annual tax of st. 7",
        ("zp-zps-108", "čl. 108 st. 2 tač. b", "čl. 108 st. 2 tač. c"): "MH-162: the boundary question of BIH-0601 (tač. a/b at 5 years), at 10 years; recorded in its explanation, not one by one",
        ("zp-zps-108", "čl. 108 st. 2 tač. c", "čl. 108 st. 2 tač. d"): "MH-162: the boundary question of BIH-0601 (tač. a/b at 5 years), at 15 years; recorded in its explanation, not one by one",
        ("zp-zps-108", "čl. 108 st. 2 tač. d", "čl. 108 st. 2 tač. e"): "MH-162: the boundary question of BIH-0601 (tač. a/b at 5 years), at 20 years; recorded in its explanation, not one by one",
        ("zdk-zps-101", "čl. 101 st. 2 tač. b", "čl. 101 st. 2 tač. c"): "MH-180: the boundary question of BIH-0710 (tač. a/b at 5 years), at 7 years; recorded in its explanation, not one by one",
        ("zdk-zps-101", "čl. 101 st. 2 tač. c", "čl. 101 st. 2 tač. d"): "MH-180: the boundary question of BIH-0710 (tač. a/b at 5 years), at 10 years; recorded in its explanation, not one by one",
        ("zdk-zps-101", "čl. 101 st. 2 tač. d", "čl. 101 st. 2 tač. e"): "MH-180: the boundary question of BIH-0710 (tač. a/b at 5 years), at 12 years; recorded in its explanation, not one by one",
        ("zdk-zps-101", "čl. 101 st. 2 tač. e", "čl. 101 st. 2 tač. f"): "MH-180: the boundary question of BIH-0710 (tač. a/b at 5 years), at 15 years; recorded in its explanation, not one by one",
        ("zdk-zps-101", "čl. 101 st. 2 tač. f", "čl. 101 st. 2 tač. g"): "MH-180: the boundary question of BIH-0710 (tač. a/b at 5 years), at 20 years; recorded in its explanation, not one by one",
        ("bpk-zps-112", "čl. 112 st. 2 tač. f", "čl. 112 st. 2 tač. g"): "MH-189: the boundary question of BIH-0742 (tač. e/f at 5 years), at 7 years; recorded in its explanation, not one by one",
        ("bpk-zps-112", "čl. 112 st. 2 tač. g", "čl. 112 st. 2 tač. h"): "MH-189: the boundary question of BIH-0742 (tač. e/f at 5 years), at 10 years; recorded in its explanation, not one by one",
        ("bpk-zps-112", "čl. 112 st. 2 tač. h", "čl. 112 st. 2 tač. i"): "MH-189: the boundary question of BIH-0742 (tač. e/f at 5 years), at 12 years; recorded in its explanation, not one by one",
        ("bpk-zps-112", "čl. 112 st. 2 tač. i", "čl. 112 st. 2 tač. j"): "MH-189: the boundary question of BIH-0742 (tač. e/f at 5 years), at 15 years; recorded in its explanation, not one by one",
        ("bpk-zps-112", "čl. 112 st. 2 tač. j", "čl. 112 st. 2 tač. k"): "MH-189: the boundary question of BIH-0742 (tač. e/f at 5 years), at 20 years; recorded in its explanation, not one by one",
        ("bpk-kup-22", "čl. 22 st. 1 tač. f", "čl. 22 st. 1 tač. g"): "MH-1825: the boundary question of BIH-2452 (tač. e/f at 5 years), at 7 years; recorded in its explanation, not one by one",
        ("bpk-kup-22", "čl. 22 st. 1 tač. g", "čl. 22 st. 1 tač. h"): "MH-1825: the boundary question of BIH-2452 (tač. e/f at 5 years), at 10 years; recorded in its explanation, not one by one",
        ("bpk-kup-22", "čl. 22 st. 1 tač. h", "čl. 22 st. 1 tač. i"): "MH-1825: the boundary question of BIH-2452 (tač. e/f at 5 years), at 12 years; recorded in its explanation, not one by one",
        ("bpk-kup-22", "čl. 22 st. 1 tač. i", "čl. 22 st. 1 tač. j"): "MH-1825: the boundary question of BIH-2452 (tač. e/f at 5 years), at 15 years; recorded in its explanation, not one by one",
        ("bpk-kup-22", "čl. 22 st. 1 tač. j", "čl. 22 st. 1 tač. k"): "MH-1825: the boundary question of BIH-2452 (tač. e/f at 5 years), at 20 years; recorded in its explanation, not one by one",
        ("sbk-urt-10", "čl. 10 st. 2", "čl. 10 st. 3"): "MH-2078: a coordination body of a project team completes no case ('predmet'), so st. 2 has nothing to pay",
        ("sbk-urt-11", "čl. 11 st. 1 tač. a", "čl. 11 st. 1 tač. c"): "MH-2078: tač. c names the payer of tač. b, so it adds something only for the coordination bodies tač. b does not reach: their special rule",
        ("sbk-urt-11", "čl. 11 st. 1 tač. c", "čl. 11 st. 1 tač. d"): "MH-2078: the Government appoints a coordination body (čl. 10 st. 3), so it is no body of a cantonal authority of tač. d",
        ("sbk-zps-101", "čl. 101 st. 2 tač. b 2", "čl. 101 st. 2 tač. b 3"): "MH-198: the boundary question of BIH-0759 (podtač. 1/2 at 5 years), at 7 years; recorded in its explanation, not one by one",
        ("sbk-zps-101", "čl. 101 st. 2 tač. b 3", "čl. 101 st. 2 tač. b 4"): "MH-198: the boundary question of BIH-0759 (podtač. 1/2 at 5 years), at 10 years; recorded in its explanation, not one by one",
        ("sbk-zps-101", "čl. 101 st. 2 tač. b 4", "čl. 101 st. 2 tač. b 5"): "MH-198: the boundary question of BIH-0759 (podtač. 1/2 at 5 years), at 12 years; recorded in its explanation, not one by one",
        ("sbk-zps-101", "čl. 101 st. 2 tač. b 5", "čl. 101 st. 2 tač. b 6"): "MH-198: the boundary question of BIH-0759 (podtač. 1/2 at 5 years), at 15 years; recorded in its explanation, not one by one",
        ("sbk-zps-101", "čl. 101 st. 2 tač. b 6", "čl. 101 st. 2 tač. b 7"): "MH-198: the boundary question of BIH-0759 (podtač. 1/2 at 5 years), at 20 years; recorded in its explanation, not one by one",
        ("fbih-pripadnost-naknade", "čl. 4 tač. c", "čl. 13 st. 1 tač. b"): "MH-700: tač. b names one charge of the kind tač. c covers in general, in the same law (specialis), and čl. 13 st. 4 has the municipal councils set it",
        ("fbih-pripadnost-naknade", "čl. 10 tač. c", "čl. 13 st. 1 tač. b"): "MH-700: tač. b names one charge of the kind tač. c covers in general, in the same law (specialis), and čl. 13 st. 4 has the municipal councils set it",
        ("fbih-vet-naknade-8", "čl. 8 tač. 2", "čl. 8 tač. 3"): "MH-714: the end-point question of BIH-0634 at 10 t; recorded in its explanation, not one by one",
        ("zdk-zpug-127", "čl. 114 st. 2", "čl. 127 st. 1"): "MH-182: the consent of čl. 114 st. 2 'važi kao odobrenje za građenje' and carries the term and removal duty of čl. 80 st. 1–2 that čl. 127 st. 2 asks of the permit for temporary buildings; one act honours both",
        ("fbih-vet-naknade-13", "čl. 13 tač. 2", "čl. 13 tač. 3"): "MH-714: the end-point question of BIH-0638 at 2 t; recorded in its explanation, not one by one",
        ("fbih-vet-naknade-14", "čl. 14 tač. 2", "čl. 14 tač. 3"): "MH-714: the end-point question of BIH-0639 at 3 t; recorded in its explanation, not one by one",
        ("fbih-vet-naknade-16", "čl. 16 tač. 2", "čl. 16 tač. 3"): "MH-714: the end-point question of BIH-0640 at 50 t; recorded in its explanation, not one by one",
        ("fbih-vet-naknade-16", "čl. 16 tač. 3", "čl. 16 tač. 4"): "MH-714: the end-point question of BIH-0640 at 100 t; recorded in its explanation, not one by one",
        ("fbih-vet-naknade-18", "čl. 18 tač. 2", "čl. 18 tač. 3"): "MH-714: the end-point question of BIH-0641 at 25 t; recorded in its explanation, not one by one",
        ("fbih-zmk-27", "čl. 27 st. 3", "čl. 27 st. 5"): "MH-971: st. 5 enters the death in the register of the place where it happened and so presupposes a known place; st. 3 is written for an unknown one",
        ("bih-pnpi-2", "čl. 2 st. 3", "čl. 2 st. 4"): "MH-1052: 'do navršenih 14' ends where 'od navršenih 14' starts; the shared point is an artefact of the endpoint of 'do', not a clash",
        ("bih-ppii-10", "čl. 10 st. 2", "čl. 10 st. 3"): "MH-1054: 'do navršenih 14' ends where 'sa navršenih 14' starts; the shared point is an artefact of the endpoint of 'do', not a clash",
        ("bih-ppbd-10", "čl. 10 st. 2", "čl. 10 st. 3"): "MH-1054: 'do navršenih 14' ends where 'sa navršenih 14' starts; the shared point is an artefact of the endpoint of 'do', not a clash",
        ("fbih-uvmk-113a", "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. c"): "MH-1026: repeats čl. 27 st. 3 and 4 of the law it is issued under; the clash is recorded there as BIH-1737, not again for the instruction",
        ("fbih-uvmk-113a", "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. d"): "MH-1026: repeats čl. 27 st. 3 and 5 of the law (fbih-zmk-27); tač. d presupposes a known place of death",
        ("fbih-uvmk-113a", "čl. 113a st. 2 tač. c", "čl. 113a st. 2 tač. d"): "MH-1026: repeats čl. 27 st. 4 and 5 of the law it is issued under; the clash is recorded there as BIH-1736, not again for the instruction",
        ("zzh-zpu-50", "čl. 50 st. 2", "čl. 50 st. 3 tač. a"): "MH-218: recorded as BIH-0817, which also cites the Zakon o građenju čl. 46–47 (another act), so it is matched as related, not as a duplicate",
        ("ks-zpu-48", "čl. 48 st. 1 tač. b", "čl. 48 st. 2 tač. a"): "MH-227: the second limb of st. 1 tač. b ('dio infrastrukture koji se odnosi na područje općine') is written for infrastructure crossing municipal boundaries and would have no case if st. 2 tač. a took it",
        ("ks-zpu-48", "čl. 48 st. 1 tač. b", "čl. 48 st. 4 tač. b"): "MH-227: the second limb of st. 1 tač. b ('dio infrastrukture koji se odnosi na područje općine') is written for infrastructure crossing municipal boundaries and would have no case if st. 4 tač. b took it",
        ("ks-zpu-48", "čl. 48 st. 2 tač. b", "čl. 48 st. 4 tač. b"): "MH-227: works on municipalities outside the Grad are outside the Grad's area; the mayor's list of st. 3 cannot reach them",
        ("k10-uredba-4", "čl. 4 st. 2", "čl. 5 tač. b"): "MH-1004: čl. 5 is an express exception to the whole of čl. 4 ('Iznimno od odredbe članka 4.')",
        ("k10-uredba-4", "čl. 4 st. 2", "čl. 5 tač. d"): "MH-1004: čl. 5 is an express exception to the whole of čl. 4 ('Iznimno od odredbe članka 4.')",
        ("k10-uredba-4", "čl. 4 st. 3", "čl. 16"): "MH-1004: the extended contract followed a notice, as čl. 16 asks of a trainee's admission; čl. 16 says nothing on extending it",
        ("k10-zss-68", "čl. 68 st. 1", "čl. 69 st. 1"): "MH-3305: both articles give a right, neither forbids the other school, and they meet only if 'do navršenih 15' includes the birthday (documentation/leads/mh-3305-k10-social-protection.md)",
        ("ks-zps-97", "čl. 97 st. 2 tač. b", "čl. 97 st. 2 tač. c"): "MH-824: recorded as BIH-0853, which also cites the police collective agreement čl. 3 st. 3 (another act), so it is matched as related, not as a duplicate",
        ("ks-zps-97", "čl. 97 st. 2 tač. c", "čl. 97 st. 2 tač. d"): "MH-225: the boundary question of BIH-0853 (tač. b/c at 5 years), at 7 years; recorded in its explanation, not one by one",
        ("ks-zps-97", "čl. 97 st. 2 tač. d", "čl. 97 st. 2 tač. e"): "MH-225: the boundary question of BIH-0853 (tač. b/c at 5 years), at 10 years; recorded in its explanation, not one by one",
        ("ks-zps-97", "čl. 97 st. 2 tač. e", "čl. 97 st. 2 tač. f"): "MH-225: the boundary question of BIH-0853 (tač. b/c at 5 years), at 12 years; recorded in its explanation, not one by one",
        ("ks-zps-97", "čl. 97 st. 2 tač. f", "čl. 97 st. 2 tač. g"): "MH-225: the boundary question of BIH-0853 (tač. b/c at 5 years), at 15 years; recorded in its explanation, not one by one",
        ("ks-zps-97", "čl. 97 st. 2 tač. g", "čl. 97 st. 2 tač. h"): "MH-225: the boundary question of BIH-0853 (tač. b/c at 5 years), at 20 years; recorded in its explanation, not one by one",
        ("rs-okr-19", "čl. 19 st. 1 tač. 1", "čl. 20 st. 2"): "MH-1100: the decision sets minimum requirements (čl. 1 st. 2), so level 1 is the floor of a low-risk exposure and a higher level honours both; the FBiH twin is BIH-0110 (rejected)",
        ("rs-okr-19", "čl. 19 st. 1 tač. 1", "čl. 21 st. 1 tač. 1"): "MH-1100: as the pair above, at level 3; the reasoning of BIH-0110 (rejected) on the RS text",
        ("rs-posn-16", "čl. 16 st. 5", "čl. 16 st. 9"): "MH-1100: 'do osamnaest' ends where 'od 18 i više' starts, an artefact of the endpoint of 'do'; and both staffing ratios can be met",
        ("rs-pous-26", "čl. 26 st. 1 tač. 3", "čl. 26 st. 1 tač. 4"): "MH-1100: recorded as BIH-0302, which also cites the law (another act), so it is matched as related, not as a duplicate",
        ("rs-oik-56", "čl. 56 st. 2", "čl. 56 st. 5"): "MH-1446: st. 1, 2 and 4 together divide every exposure of the article, so st. 5 never applies unless it prevails: it is the special rule for short terms",
        ("rs-oik-61", "čl. 61 st. 2", "čl. 61 st. 3"): "MH-1446: st. 1 and 2 together divide every exposure of the article, so st. 3 never applies unless it prevails: it is the special rule for short terms",
        ("bpk-zvo-75", "čl. 75 st. 1 tač. a", "čl. 75 st. 5"): "MH-764: st. 5 extends 'период на који је изабран' and so presupposes the first period; genuine to the grid only because st. 5 covers assistants at both kinds of institution",
        ("bpk-zvo-75", "čl. 75 st. 3 tač. a", "čl. 75 st. 5"): "MH-764: st. 5 extends 'период на који је изабран' and so presupposes the first period; genuine to the grid only because st. 5 covers assistants at both kinds of institution",
        ("bd-zospi-27", "čl. 24 st. 9", "čl. 27 st. 3 tač. a"): "MH-2361: a request rejected for lack of competence is not decided; the conclusion comes before the grounds of čl. 27 st. 3 (leads file)",
        ("bd-zospi-27", "čl. 24 st. 9", "čl. 27 st. 3 tač. b"): "MH-2361: a request rejected for lack of competence is not decided; the conclusion comes before the grounds of čl. 27 st. 3 (leads file)",
        ("bd-zospi-27", "čl. 24 st. 9", "čl. 27 st. 3 tač. e"): "MH-2361: a request rejected for lack of competence is not decided; the conclusion comes before the grounds of čl. 27 st. 3 (leads file)",
        ("bd-zospi-27", "čl. 24 st. 9", "čl. 27 st. 3 tač. h"): "MH-2361: no common case: content no institution holds is no information in the sense of čl. 2 tač. c, as in the rejected state twin BIH-2108",
        ("bd-zospi-27", "čl. 24 st. 9", "čl. 27 st. 3 tač. i"): "MH-2361: a request rejected for lack of competence is not decided; the conclusion comes before the grounds of čl. 27 st. 3 (leads file)",
        ("bd-zospi-27", "čl. 26 st. 3", "čl. 27 st. 3 tač. a"): "MH-2361: čl. 26 st. 1 orders a decision only on a proper request; one rejected as unclear never reaches the grounds of čl. 27 st. 3 (leads file)",
        ("bd-zospi-27", "čl. 26 st. 3", "čl. 27 st. 3 tač. b"): "MH-2361: čl. 26 st. 1 orders a decision only on a proper request; one rejected as unclear never reaches the grounds of čl. 27 st. 3 (leads file)",
        ("bd-zospi-27", "čl. 26 st. 3", "čl. 27 st. 3 tač. e"): "MH-2361: čl. 26 st. 1 orders a decision only on a proper request; one rejected as unclear never reaches the grounds of čl. 27 st. 3 (leads file)",
        ("bd-zospi-27", "čl. 26 st. 3", "čl. 27 st. 3 tač. h"): "MH-2361: čl. 26 st. 1 orders a decision only on a proper request; one rejected as unclear never reaches the grounds of čl. 27 st. 3 (leads file)",
        ("bd-zospi-27", "čl. 26 st. 3", "čl. 27 st. 3 tač. i"): "MH-2361: čl. 26 st. 1 orders a decision only on a proper request; one rejected as unclear never reaches the grounds of čl. 27 st. 3 (leads file)",
        ("bih-zospi-26", "čl. 26 st. 2 tač. a", "čl. 26 st. 5"): "MH-1278: cannot meet: information the user has already received is held by an institution",
        ("bih-zospi-26", "čl. 26 st. 2 tač. a", "čl. 26 st. 6 tač. c"): "MH-1278: cannot meet: what the user has already received is information in the sense of čl. 5 tač. c",
        ("bih-zospi-26", "čl. 26 st. 2 tač. e", "čl. 26 st. 5"): "MH-1278: a request for an analysis nobody holds; the same facts as BIH-2107, not recorded apart",
        ("bih-zospi-26", "čl. 26 st. 2 tač. e", "čl. 26 st. 6 tač. d"): "MH-1278: abuse by requests that are none: a rare case, named in the leads file, not recorded",
        ("bih-zospi-26", "čl. 26 st. 5", "čl. 26 st. 6 tač. d"): "MH-1278: abuse by requests for information nobody holds: a rare case, named in the leads file, not recorded",
        ("fbih-kz-dijete", "čl. 203 st. 1", "čl. 210c st. 1"): "MH-1311: a child under 15 cannot consent (čl. 203 st. 7), so čl. 210c is the special rule by age",
        ("fbih-kz-dijete", "čl. 203 st. 1", "čl. 210c st. 2"): "MH-1311: a child under 15 cannot consent (čl. 203 st. 7), so čl. 210c is the special rule by age",
        ("fbih-kz-dijete", "čl. 203 st. 1", "čl. 222a st. 2"): "MH-1311: čl. 203 st. 4 and 210c st. 2 displace st. 1 for a relative; recorded against those",
        ("fbih-kz-dijete", "čl. 203 st. 1", "čl. 210d st. 1"): "MH-1311: čl. 203 st. 4 displaces st. 1 for a child over 15; recorded against st. 4",
        ("fbih-kz-dijete", "čl. 203 st. 1", "čl. 210d st. 2"): "MH-1311: čl. 203 st. 4 displaces st. 1 for a child over 15; recorded against st. 4",
        ("fbih-kz-dijete-sila", "čl. 203 st. 5", "čl. 210c st. 1"): "MH-1311: čl. 210c st. 3 displaces st. 1 where there is force; recorded against st. 3",
        ("brcko-zmo-12", "čl. 12 st. 1 tač. a", "čl. 12 st. 2"): "MH-2360: st. 2 binds an organiser who thinks more security is needed; a spontaneous assembly as a rule has none (documentation/leads/mh-2360-assembly-defamation-citizenship.md)",
        ("k10-mo-12", "čl. 12 st. 1 tač. a", "čl. 12 st. 2"): "MH-2845: st. 2 takes back the kinds of b) and c) only; the spontaneous assembly stays free under a), as in brcko-zmo-12 (documentation/leads/mh-2845-finite-cases-gatherings-events.md)",
        ("k10-zpu-29", "čl. 29 st. 1 tač. 2", "čl. 29 st. 1 tač. 3"): "MH-3306: the shared end at 10 years, the same defect as BIH-4431, in its explanation, not one by one",
        ("k10-zpu-29", "čl. 29 st. 1 tač. 3", "čl. 29 st. 1 tač. 4"): "MH-3306: the shared end at 15 years, the same defect as BIH-4431, in its explanation, not one by one",
        ("k10-zpu-29", "čl. 29 st. 1 tač. 4", "čl. 29 st. 1 tač. 5"): "MH-3306: the shared end at 25 years, the same defect as BIH-4431, in its explanation, not one by one",
        ("k10-zpu-29", "čl. 29 st. 1 tač. 5", "čl. 29 st. 1 tač. 6"): "MH-3306: the shared end at 30 years, the same defect as BIH-4431, in its explanation, not one by one",
        ("sbk-mo-12", "čl. 12 st. 1 tač. d", "čl. 12 st. 2"): "MH-2845: d) is no kind st. 2 takes back; c), which it names, is the funeral procession here, a reference not moved (documentation/leads/mh-2845-finite-cases-gatherings-events.md)",
        ("sbk-mo-12", "čl. 12 st. 1 tač. a", "čl. 12 st. 2"): "MH-2845: st. 2 takes back the kinds of b) and c) only; the spontaneous assembly stays free under a), as in brcko-zmo-12 (documentation/leads/mh-2845-finite-cases-gatherings-events.md)",
        ("usk-dpb-41", "čl. 41 st. 2 tač. a", "čl. 41 st. 2 tač. d"): "MH-3276: d) gives disabled veterans and holders of honours 3 days 'bez obzira na period', the special rule for them; read, no candidate (documentation/leads/mh-3276-usk-social-and-veterans.md)",
        ("usk-dpb-41", "čl. 41 st. 2 tač. b", "čl. 41 st. 2 tač. d"): "MH-3276: d) gives disabled veterans and holders of honours 3 days 'bez obzira na period', the special rule for them; read, no candidate (documentation/leads/mh-3276-usk-social-and-veterans.md)",
        ("usk-mo-14", "čl. 14 st. 1 tač. a", "čl. 14 st. 2"): "MH-2845: st. 2 takes back the kinds of b) and c) only; the spontaneous assembly stays free under a), as in brcko-zmo-12 (documentation/leads/mh-2845-finite-cases-gatherings-events.md)",
        ("zdk-mo-12", "čl. 12 st. 1 tač. a", "čl. 12"): "MH-2845: st. 2 takes back the kinds of b) and c) only; the spontaneous assembly stays free under a), as in brcko-zmo-12 (documentation/leads/mh-2845-finite-cases-gatherings-events.md)",
        ("zp-mo-13", "čl. 13 st. 1 tač. a", "čl. 13 st. 2"): "MH-2845: st. 2 takes back the kinds of b) and c) only; the spontaneous assembly stays free under a), as in brcko-zmo-12 (documentation/leads/mh-2845-finite-cases-gatherings-events.md)",
        ("zzh-mo-13", "čl. 13 st. 1 tač. a", "čl. 13 st. 2"): "MH-2845: st. 2 takes back the kinds of b) and c) only; the spontaneous assembly stays free under a), as in brcko-zmo-12 (documentation/leads/mh-2845-finite-cases-gatherings-events.md)",
        ("fbih-kz-268", "čl. 268 st. 1", "čl. 251 st. 2"): "MH-1312: a higher amount's paragraph displaces the lower one of its article here; recorded for the paragraphs of the amount as BIH-2239",
        ("fbih-kz-268", "čl. 268 st. 2", "čl. 251 st. 1"): "MH-1312: a higher amount's paragraph displaces the lower one of its article here; recorded for the paragraphs of the amount as BIH-2239",
        ("fbih-kz-268", "čl. 268 st. 2", "čl. 251 st. 2"): "MH-1312: the range from 10,000 to 50,000 KM of BIH-2239, in its explanation, not one by one",
        ("fbih-kz-268", "čl. 268 st. 2", "čl. 251 st. 3"): "MH-1312: a higher amount's paragraph displaces the lower one of its article here; recorded for the paragraphs of the amount as BIH-2239",
        ("fbih-kz-268", "čl. 268 st. 3", "čl. 251 st. 2"): "MH-1312: a higher amount's paragraph displaces the lower one of its article here; recorded for the paragraphs of the amount as BIH-2239",
        ("fbih-kz-383", "čl. 383 st. 2", "čl. 247 st. 1"): "MH-1312: the range from 10,000 to 50,000 KM of BIH-2242, in its explanation, not one by one",
        ("fbih-kz-383", "čl. 383 st. 1", "čl. 247 st. 2"): "MH-1312: a higher amount's paragraph displaces the lower one of its article here; recorded for the paragraphs of the amount as BIH-2242",
        ("fbih-kz-383", "čl. 383 st. 2", "čl. 247 st. 2"): "MH-1312: a higher amount's paragraph displaces the lower one of its article here; recorded for the paragraphs of the amount as BIH-2242",
        ("fbih-kz-383", "čl. 383 st. 3", "čl. 247 st. 2"): "MH-1312: the range over 200,000 KM of BIH-2242, in its explanation, not one by one",
        ("state-kz-216", "čl. 210 st. 4", "čl. 216 st. 1"): "MH-2345: over 200,000 KM čl. 216 st. 3 displaces its lower paragraphs, and it has the same band as čl. 210 st. 4",
        ("state-kz-216", "čl. 210 st. 4", "čl. 216 st. 2"): "MH-2345: over 200,000 KM čl. 216 st. 3 displaces its lower paragraphs, and it has the same band as čl. 210 st. 4",
        ("fbih-pls-19", "čl. 19 st. 4", "čl. 21 st. 2"): "MH-1704: collides read literally, but čl. 19 can be read as the act's own remedy for a harmful budget; taken out of BIH-2278, reason in its explanation",
        ("brcko-kz-dijete", "čl. 200 st. 2", "čl. 218a"): "MH-2347: čl. 200 st. 3 displaces st. 1 and 2 for a family member; recorded against st. 3 as BIH-3628",
        ("brcko-kz-dijete", "čl. 207d st. 3", "čl. 218a"): "MH-2347: čl. 207d st. 2 and 4 displace st. 3 for a blood relative; recorded against st. 2 as BIH-3628",
        ("brcko-kz-dijete", "čl. 200 st. 2", "čl. 207d st. 2"): "MH-2347: čl. 207d st. 4 has force by a trusted person against a child under 15 and is the narrower rule",
        ("brcko-kz-dijete", "čl. 207d st. 2", "čl. 207d st. 3"): "MH-2347: čl. 207d st. 4 has the case where both hold",
        ("brcko-kz-dijete", "čl. 200 st. 2", "čl. 207e st. 1"): "MH-2347: čl. 200 st. 3 displaces st. 2 for a child over 15; recorded against st. 3 as BIH-3626",
        ("brcko-kz-dijete", "čl. 200 st. 1", "čl. 207d st. 1"): "MH-2347: a child under 15 cannot validly consent and čl. 207d asks for no refusal, so čl. 207d is the special rule by age",
        ("brcko-kz-dijete", "čl. 200 st. 1", "čl. 218a"): "MH-2347: čl. 200 st. 3 displaces st. 1 and 2 for a family member; recorded against st. 3 as BIH-3628",
        ("brcko-kz-dijete", "čl. 200 st. 1", "čl. 207d st. 2"): "MH-2347: a child under 15 cannot validly consent and čl. 207d asks for no refusal, so čl. 207d is the special rule by age",
        ("brcko-kz-dijete", "čl. 200 st. 1", "čl. 200 st. 2"): "MH-2347: whoever is forced does not consent, so st. 2 is the graver and narrower form of st. 1",
        ("rs-zkp-204", "čl. 204 st. 2 clause 1", "čl. 204 st. 2 clause 2"): "MH-2837: 48 and 72 hours are both latest times for one duty, and the shorter meets both (as BIH-3862, rejected)",
        ("brcko-kz-dijete", "čl. 200 st. 1", "čl. 207d st. 3"): "MH-2347: a child under 15 cannot validly consent and čl. 207d asks for no refusal, so čl. 207d is the special rule by age",
        ("brcko-zzo-33", "čl. 33 st. 1 clause 1", "čl. 48 st. 1"): "MH-3115: čl. 48 st. 1 is the special rule for its grounds and starts \"od prvog dana\", so it displaces the employer's first 30 days",
        ("brcko-zzz-153", "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. c"): "MH-3115: the same overlap of the ten cases as BIH-4075, in its explanation, not one by one",
        ("rs-kz-dijete", "čl. 172 st. 1", "čl. 193"): "MH-2838: čl. 172 st. 2 and 3 displace st. 1 for a blood relative; recorded against them as BIH-3527",
        ("rs-kz-dijete", "čl. 165 st. 1", "čl. 172 st. 1"): "MH-2838: čl. 172 st. 3 has force against a child under 15 and is the narrower rule",
        ("rs-kz-dijete", "čl. 165 st. 1", "čl. 193"): "MH-2838: force and the blood tie are two harms, each left out by the other article: two offences, each with its own range (čl. 56)",
        ("rs-kz-dijete", "čl. 165 st. 2", "čl. 193"): "MH-2838: force and the blood tie are two harms, each left out by the other article: two offences, each with its own range (čl. 56)",
        ("rs-kz-dijete", "čl. 165 st. 1", "čl. 172 st. 2"): "MH-2838: čl. 172 st. 3 has force against a child under 15 and is the narrower rule",
        ("rs-kz-sloboda", "čl. 143 st. 3", "čl. 143 st. 4"): "MH-2838: the death of the victim is the graver result and st. 4 is written over st. 1, 2 and 3",
        ("rs-kz-sloboda", "čl. 142 st. 1", "čl. 143 st. 3"): "MH-2838: čl. 142 st. 3 has the kidnapping of over fifteen days and is the narrower rule",
        ("rs-kz-sloboda", "čl. 142 st. 1", "čl. 143 st. 4"): "MH-2838: čl. 142 st. 4 has the kidnapping that ends in death and is the narrower rule",
        ("rs-kz-sloboda", "čl. 142 st. 4", "čl. 143 st. 3"): "MH-2838: čl. 142 st. 4 is written over its st. 3 (over fifteen days) and adds the purpose and the death",
        ("state-kz-147", "čl. 147 st. 2", "čl. 147 st. 3"): "MH-2838: the death of the victim is the graver result and takes the case from the length of the detention",
        ("brcko-zzz-153", "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. c"): "MH-3115: the same overlap of the ten cases as BIH-4075, in its explanation, not one by one",
    }

    def test_no_new_candidates(self):
        new = sorted((c["schedule"], *c["pair"]) for c in self.cands if c["new"])
        self.assertEqual(new, sorted(self.REVIEWED))

    def test_permission_against_set_duty_settled(self):
        """čl. 14 st. 1 allows the competitive request, which čl. 87 st. 3 (read with st. 4) does not make lawful;
        st. 3 is narrower for every assignment."""
        v = self.variant("zjn-14", "text")
        self.assertEqual([(c["pair"], c["verdict"], c["more_specific"]) for c in v["collisions"]],
                         [(["čl. 14 st. 1", "čl. 87 st. 3"], "settled", "čl. 87 st. 3")])
        self.assertEqual((v["gaps"], v["unreachable"]), ("none", []))
        c = next(c for c in self.cands if c["pair"] == ["čl. 14 st. 1", "čl. 87 st. 3"])
        self.assertEqual((c["finding_draft"]["kind"], c["new"]), ("permission_conflict", False))

    def test_widening_removes_collisions(self):
        e = self.by_id["zjn-14"]
        self.assertEqual(len(self.variant("zjn-14", "noexc")["collisions"]), 5)
        self.assertEqual(sorted(tuple(c["pair"]) for c in e["removed_by_exceptions"]),
                         [("čl. 14 st. 1", "čl. 87 st. 2"), ("čl. 87 st. 2", "čl. 87 st. 3"),
                          ("čl. 87 st. 2", "čl. 87 st. 4"), ("čl. 87 st. 3", "čl. 87 st. 4")])
        k = e["known"][0]
        self.assertEqual((k["finding"], k["found"], k["verdict"], k["variant"]), ("BIH-0084", True, "settled", "noexc"))

    def test_share_schedule_settled(self):
        """ZJN čl. 61: the permissions of st. 2 name no amount; st. 2 sentence 2 and st. 3 are narrower."""
        v = self.variant("zjn-61", "text")
        self.assertEqual([(c["pair"], c["verdict"], c["more_specific"]) for c in v["collisions"]],
                         [(["čl. 61 st. 2 sentence 1", "čl. 61 st. 2 sentence 2"], "settled", "čl. 61 st. 2 sentence 2"),
                          (["čl. 61 st. 2 sentence 1", "čl. 61 st. 3 sentence 1"], "settled", "čl. 61 st. 3 sentence 1")])
        self.assertEqual((v["gaps"], v["unreachable"]), ("not searched", []))

    def test_limit_removes_the_same_conditions_collision(self):
        e = self.by_id["zjn-61"]
        self.assertEqual([(c["pair"], c["verdict_without"]) for c in e["removed_by_exceptions"]],
                         [(["čl. 61 st. 4 sentence 1", "čl. 61 st. 4 sentence 2"], "same_conditions")])
        self.assertEqual(e["limits"][0]["to"], "at most 10% of vrijednost ugovora (⌊x·1/10⌋ fening)")

    def test_share_overlaps_built_from_pairs(self):
        sch = schedule("zjn-61")
        a = self.answers["zjn-61"]["text"]
        rules = sch["rules"]
        self.assertEqual(run.overlaps_of_pairs(sch, rules, a["pairs"], 2), a["overlaps"])
        self.assertEqual(len(a["pairs"]), 10)

    def test_banking_schedules(self):
        """MH-394: čl. 90 st. 3 (no amount on the whole exposure) against st. 1 is settled; čl. 94 has no collision;
        BIH-0107 (law against bylaw) is related, not a duplicate."""
        v = self.variant("zbanke-fbih-90", "text")
        self.assertEqual([(c["pair"], c["verdict"], c["more_specific"], c["duplicates"], [r["id"] for r in c["related"]])
                          for c in v["collisions"]],
                         [(["čl. 90 st. 1", "čl. 90 st. 3"], "settled", "čl. 90 st. 3", [], ["BIH-0107"])])
        r = self.variant("zbanke-fbih-90", "trading500")
        self.assertEqual([(c["pair"], c["witness"]["point"], c["verdict"]) for c in r["collisions"]],
                         [(["čl. 90 st. 1", "čl. 90 st. 3"], [1], "settled")])
        self.assertEqual(self.variant("zbanke-fbih-94", "text")["collisions"], [])
        self.assertEqual(len(self.answers["zbanke-fbih-94"]["text"]["pairs"]), 10)

    def test_mh538_schedules(self):
        """MH-538: PDV pravilnik čl. 94 st. 5–6 has no overlap and no gap; without st. 6's exception the two a
        contrario readings meet at an annual request of 100 KM; RS Zakon o bankama čl. 111 has no collision."""
        v = self.variant("pdv-pravilnik-94", "text")
        self.assertEqual((v["overlaps"], v["gaps"]), ("none", "none"))
        self.assertEqual([(r["pair"], r["witness"]["features"], r["witness"]["point"], r["verdict_without"])
                          for r in self.by_id["pdv-pravilnik-94"]["removed_by_exceptions"]],
                         [(["čl. 94 st. 5 (a contrario)", "čl. 94 st. 6 (a contrario)"], {"annual": True}, [10000], "genuine")])
        self.assertEqual(self.variant("zbanke-rs-111", "text")["collisions"], [])
        self.assertEqual(len(self.answers["zbanke-rs-111"]["text"]["pairs"]), 3)
        v = self.variant("usk-zoo-167", "text")
        self.assertEqual((v["overlaps"], v["gaps"]), ("none", "none"))
        v = self.variant("rs-zor-192", "text")
        self.assertEqual([(c["pair"], c["witness"]["point"], [d["id"] for d in c["duplicates"]]) for c in v["collisions"]],
                         [(["čl. 192 st. 2", "čl. 178 st. 3"], [1], ["BIH-0061"])])

    def test_two_shares_in_lean(self):
        s = schedule("zbanke-fbih-90")
        r3 = next(r for r in s["variants"][0]["rules"] if r["cite"] == "čl. 90 st. 3")
        self.assertEqual(run.rule_out_lean(s, r3), "(.permission, ⟨0, some (.share 0 5 1)⟩)")
        self.assertEqual(run.rule_out_lean(s, rule(s, "čl. 90 st. 1")), "(.duty, ⟨0, some (.share 0 1 4)⟩)")

    def test_repaired_control_clean(self):
        v = self.variant("zjn-108", "repaired")
        self.assertEqual((v["overlaps"], v["gaps"]), ("none", "none"))

    def test_settled_control(self):
        k = self.by_id["zjn-87"]["known"][0]
        self.assertEqual((k["finding"], k["found"], k["verdict"]), ("BIH-0084", True, "settled"))

    def test_broken_control_gap(self):
        v = self.variant("zjn-93", "broken")
        self.assertEqual((v["gaps"], [(g["features"], g["point"]) for g in v["gap_points"]]),
                         ("found", [({"stateOrBrcko": False}, [800000])]))

    def test_constraint_check(self):
        s = schedule("zjn-87")
        self.assertEqual(run.broken_constraints(s, [5, 0]), ["annual ge value"])
        self.assertEqual(run.broken_constraints(s, [0, 0]), [])

    def test_duplicates_marked(self):
        dups = {tuple(c["pair"]): [d["id"] for d in c["duplicate_of"]] for c in self.cands}
        self.assertEqual(dups[("čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g")], ["BIH-0075"])
        self.assertEqual(dups[("čl. 87 st. 2", "čl. 87 st. 3")], ["BIH-0084"])

    def test_drafts_fit_the_findings_schema(self):
        for c in self.cands:
            problems = []
            check_findings.check_finding("draft", dict(c["finding_draft"], id="BIH-0000"), set(), problems)
            self.assertEqual(problems, [], c["pair"])


BUILT = (run.ROOT / ".lake/build/lib/BihLaw/Discovery/Core.olean").exists()
LAKE = shutil.which("lake", path=str(Path.home() / ".elan/bin") + os.pathsep + os.environ.get("PATH", ""))


@unittest.skipUnless((LAKE and BUILT) or os.environ.get("CI"), "needs lake and a `lake build`")
class TamperedAnswers(unittest.TestCase):
    """A module generated from a wrong stored answer must not compile: the answers are theorems."""

    def compiles(self, answers: dict, sid: str = "zjn-108") -> bool:
        schedules = run.load_schedules()
        res, _ = run.analyse(schedules, answers, run.known_findings())
        i = next(i for i, s in enumerate(schedules) if s["id"] == sid)
        text = run.module_text(schedules[i], answers[sid], res["schedules"][i])
        with tempfile.TemporaryDirectory() as d:
            path = Path(d) / "Tampered.lean"
            path.write_text(text, encoding="utf8")
            proc = subprocess.run(["lake", "env", "lean", str(path)], cwd=run.ROOT, env=run.lake_env(),
                                  capture_output=True, text=True)
        return proc.returncode == 0

    def test_true_answers_compile(self):
        self.assertTrue(self.compiles(json.loads(run.ANSWERS.read_text(encoding="utf8"))))

    def test_hidden_overlap_does_not_compile(self):
        answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        answers["zjn-108"]["text"]["overlaps"][0] = {"result": "none"}
        self.assertFalse(self.compiles(answers))

    def test_hidden_feature_only_overlap_does_not_compile(self):
        answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        answers["zjn-108"]["noexc"]["overlaps"][1] = {"result": "none"}
        self.assertFalse(self.compiles(answers))

    def test_hidden_permission_collision_does_not_compile(self):
        answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        answers["zjn-14"]["text"]["overlaps"][0] = {"result": "none"}
        self.assertFalse(self.compiles(answers, "zjn-14"))

    def test_hidden_share_collision_does_not_compile(self):
        answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        answers["zjn-61"]["text"]["pairs"]["c61_2_s1 c61_3_s1"][0] = {"result": "none"}
        self.assertFalse(self.compiles(answers, "zjn-61"))

    def test_hidden_limit_collision_does_not_compile(self):
        """Claiming the noexc pair of st. 4 never clashes (it does without the limit) must fail."""
        answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        answers["zjn-61"]["noexc"]["pairs"]["c61_4_s1 c61_4_s2"][1] = {"result": "none"}
        self.assertFalse(self.compiles(answers, "zjn-61"))

    def test_hidden_two_share_collision_does_not_compile(self):
        """Claiming 500 % allowed never passes 25 % required of the same capital must fail (MH-394)."""
        answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        answers["zbanke-fbih-90"]["trading500"]["pairs"]["c90_1 c90_3"][1] = {"result": "none"}
        self.assertFalse(self.compiles(answers, "zbanke-fbih-90"))

    def test_invented_gap_does_not_compile(self):
        answers = json.loads(run.ANSWERS.read_text(encoding="utf8"))
        answers["zjn-108"]["repaired"]["gaps"][0] = {"result": "found", "points": [[9000000]]}
        self.assertFalse(self.compiles(answers))


if __name__ == "__main__":
    unittest.main()
