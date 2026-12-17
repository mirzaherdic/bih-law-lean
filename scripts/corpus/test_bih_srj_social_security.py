"""Tests for bih_srj_social_security.py (MH-438) that need no download."""
import json
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import bih_srj_social_security as b  # noqa: E402

ROOT = HERE.parents[1]


def page(lines: list[str]) -> bytes:
    body = "".join(f"<p>{line}</p>" for line in lines)
    return f"<html><body><p>Međunarodni ugovori, broj 13/10</p>{body}<p>Pretplatnici imaju dodatne pogodnosti.</p>" \
           "</body></html>".encode("utf8")


class TreatyText(unittest.TestCase):
    def test_unkern_counts(self):
        counts: dict = {}
        self.assertEqual(b.unkern("or gan za vezu, pe riod i stu - pa", counts), "organ za vezu, period i stupa")
        self.assertEqual(counts["or gan"], 1)
        self.assertEqual(counts["stu - pa"], 1)

    def test_hyphen_inside_word_only(self):
        self.assertEqual(b.HYPHEN.sub("", "država ugovo- rnica"), "država ugovornica")
        self.assertEqual(b.HYPHEN.sub("", "Hercegovine - Sarajevo"), "Hercegovine - Sarajevo")
        self.assertEqual(b.HYPHEN.sub("", "bosansko-hercegovačka"), "bosansko-hercegovačka")

    def test_items(self):
        for line in ("(2) Stav 1.", "1. \"teritorija\"", "a) lica", "- u Republici Srpskoj", "u Bosni i Hercegovini:",
                     "U Saveznoj Republici Jugoslaviji o:", "u odnosu na Bosnu"):
            self.assertTrue(b.ITEM.match(line), line)
        self.assertFalse(b.ITEM.match("zdravstvo, javnu bezbjednost"))


class AdminAgreement(unittest.TestCase):
    def test_parse(self):
        lines = ["Ovaj akt nije unešen na bosanskom jeziku.", "ADMINISTRATIVNI SPORAZUM", "ZA SPROVOĐENJE SPORAZUMA …",
                 "Na osnovu člana 31. stav 1. Sporazuma …", "DIO I. OPĆE ODREDBE"]
        for n in range(1, 25):
            lines += [f"Član {n}.", f"Naslov {n}"]
            if n in (21, 23):
                lines += ["(l) Prvi stav.", "(2) Drugi stav:", "- alineja;"]
            else:
                lines += ["Tekst:", "u Bosni i Hercegovini:"]
        lines += ["Sačinjeno u Sarajevu, dana 20.4.2004. godine", "Za Bosnu i Hercegovinu"]
        entries, _ = b.admin(page(lines))
        self.assertEqual(entries[0], {"article": "preambula", "paragraphs": ["Na osnovu člana 31. stav 1. Sporazuma …"]})
        self.assertEqual(entries[21]["paragraphs"], ["(1) Prvi stav.", "(2) Drugi stav:\n- alineja;"])
        self.assertEqual(entries[1]["paragraphs"], ["Tekst:\nu Bosni i Hercegovini:"])
        self.assertEqual(entries[1]["part"], "DIO I. OPĆE ODREDBE")

    def test_amendment_applied_in_corpus(self):
        folder = ROOT / "corpus" / "state" / b.ADMIN["slug"]
        articles = [json.loads(line) for line in (folder / "articles.jsonl").read_text(encoding="utf8").splitlines()]
        st3 = next(a for a in articles if a["article"] == "čl. 16")["paragraphs"][2]
        self.assertIn("rješenje o ponovnom određivanju penzije.", st3)
        self.assertNotIn("najprije", st3)
        edits = json.loads((HERE / "amendments" / f"state-{b.ADMIN['slug']}.json").read_text(encoding="utf8"))
        with self.assertRaises(amend.EditError):      # already applied: the expected 2004 text is gone
            amend.apply(articles, edits)


if __name__ == "__main__":
    unittest.main()
