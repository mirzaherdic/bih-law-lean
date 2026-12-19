"""Tests for compare_bih.py (MH-659): title normalisation and the amendment check."""

import unittest

import compare_bih as c


def ours(title, gazette, juris="fbih"):
    return {"dir": f"corpus/{juris}/x", "jurisdiction": juris, "rank": "law", "title": title,
            "gazette": gazette, "meta_text": gazette}


def lex(acts=(), index=(), juris="fbih"):
    return {"r": {"jurisdiction": juris, "commit": None, "meta": {}, "acts": list(acts), "index": list(index)}}


def rec(title, gazette, kind="zakon"):
    return {"title": title, "path": f"{kind}/{gazette}", "kind": kind, "gazette": gazette, "url": None}


class Norm(unittest.TestCase):
    def test_cyrillic_and_diacritics(self):
        self.assertEqual(c.norm("Закон о пореском поступку Републике Српске"),
                         "zakon o poreskom postupku republike srpske")
        self.assertEqual(c.norm("Zakon o nasljeđivanju"), "zakon o nasljedjivanju")

    def test_accusative_and_parenthesis(self):
        self.assertEqual(c.norm('ODLUKU O IZMJENAMA USTAVA ("SLUŽBENE NOVINE", BR. 1/94)'),
                         "odluka o izmjenama ustava")

    def test_loose_drops_legal_order(self):
        self.assertEqual(c.loose(c.norm("Zakon o radu Brčko distrikta Bosne i Hercegovine")),
                         c.loose(c.norm("Zakon o radu Brčko distrikta BiH")))

    def test_gazette_from_path(self):
        self.assertEqual(c.gazette_from_path("zakon/2010/sg012-183639"), "12/10")
        self.assertEqual(c.gazette_from_path("zakon/2014/sn001-2"), "1/14")


class Amendments(unittest.TestCase):
    def leads(self, our, records):
        return c.compare(lex(index=records), [our])["amending_leads"]

    def test_missing_amendment_is_a_lead(self):
        out = self.leads(ours("Zakon o bankama", "Službene novine FBiH 27/17"),
                         [rec("ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O BANKAMA", "22/25")])
        self.assertEqual([l["gazette"] for l in out], ["22/25"])

    def test_named_amendment_is_not(self):
        out = self.leads(ours("Zakon o bankama", "Službene novine FBiH 27/17, 22/25"),
                         [rec("Zakon o izmjenama i dopunama Zakona o bankama", "22/25")])
        self.assertEqual(out, [])

    def test_older_than_base_is_predecessor(self):
        out = self.leads(ours("Zakon o bankama", "Službene novine FBiH 27/17"),
                         [rec("Zakon o izmjenama i dopunama Zakona o bankama", "28/03")])
        self.assertEqual(out, [])

    def test_amendment_of_a_bylaw_of_the_law_is_not(self):
        out = self.leads(ours("Zakon o porezu na dobit", "Službene novine FBiH 15/16"),
                         [rec("PRAVILNIK O IZMJENAMA PRAVILNIKA O PRIMJENI ZAKONA O POREZU NA DOBIT", "11/17")])
        self.assertEqual(out, [])

    def test_longer_title_is_another_act(self):
        out = self.leads(ours("Zakon o porezu na dobit", "Službene novine FBiH 15/16"),
                         [rec("Zakon o izmjeni Zakona o porezu na dobit banaka", "20/18")])
        self.assertEqual(out, [])

    def test_language_editions_counted_once(self):
        r = rec("Zakon o izmjeni Zakona o bankama", "22/25")
        out = self.leads(ours("Zakon o bankama", "Službene novine FBiH 27/17"), [r, dict(r, path="other")])
        self.assertEqual(len(out), 1)


class Overlap(unittest.TestCase):
    def test_title_and_loose_matches(self):
        data = lex(acts=[rec("Zakon o radu Brčko distrikta BiH", "12/25")], juris="brcko")
        report = c.compare(data, [ours("Zakon o radu Brčko distrikta Bosne i Hercegovine", "12/25", "brcko")])
        self.assertEqual([o["match"] for o in report["overlap"]], ["loose"])
        self.assertEqual(report["missing_laws"], [])


if __name__ == "__main__":
    unittest.main()
