"""Offline tests for gazette_toc.py: parsing of sluzbenilist.ba year and issue pages (page excerpts as served)."""
import tempfile
import unittest
from pathlib import Path

import gazette_toc

YEAR_PAGE = """
        <div class="btn-group btn-group-lg btn-group-solid">
            <button type="button" class="btn blue" onclick="Doc(this)" style="padding:5px 8px; font-size:15px;">001</button>
            <a href="/page/i/1rZ99ALsxzk="></a>
        </div>
        <div class="btn-group btn-group-lg btn-group-solid">
            <button type="button" class="btn blue" onclick="Doc(this)" style="padding:5px 8px; font-size:15px;">061</button>
            <a href="/page/i/Ktfzohz4nh78h77rFZWoY="></a>
        </div>
"""

ISSUE_PAGE = """
<h3>Službene novine Federacije BiH broj 61/22 [3.8.2022.]</h3>
        <h2>Akti iz ovog broja:</h2>
                <div class="box-purple border-bottom-light service-box-v3 pageDivItem">
                    <span class="underline" style="font-weight:bold;">PARLAMENT FEDERACIJE
BOSNE I HERCEGOVINE</span>
                    <br />
                    <span style="padding-left:20px;"> UKAZ O PROGLAŠENJU ZAKONA O IZMJENAMA I DOPUNAMA ZAKONA O UPRAVNOM POSTUPKU</span>
                </div>
                <div class="box-purple border-bottom-light service-box-v3 pageDivItem">
                    <span class="underline" style="font-weight:bold;">VLADA FEDERACIJE
BOSNE I HERCEGOVINE</span>
                    <br />
                    <span style="padding-left:20px;"> ODLUKU O DAVANJU OVLAŠTENJA &quot;BH - GAS&quot; D.O.O.</span>
                </div>
"""


class Parsing(unittest.TestCase):
    def setUp(self):
        self.cache = Path(tempfile.mkdtemp())
        # Pre-fill the cache so nothing is fetched.
        for url, text in [(f"{gazette_toc.BASE}/Docs/Izdanja?godina=2022&nivoIzdavanja_FK=2", YEAR_PAGE),
                          (f"{gazette_toc.BASE}/page/i/Ktfzohz4nh78h77rFZWoY=", ISSUE_PAGE)]:
            name = gazette_toc.hashlib.sha1(url.encode()).hexdigest() + ".html"
            (self.cache / name).write_text(text, encoding="utf8")

    def test_year_page_lists_issues(self):
        self.assertEqual(gazette_toc.issues("fbih", 2022, self.cache),
                         [("001", "/page/i/1rZ99ALsxzk="), ("061", "/page/i/Ktfzohz4nh78h77rFZWoY=")])

    def test_issue_page_lists_acts(self):
        heading, acts = gazette_toc.acts("/page/i/Ktfzohz4nh78h77rFZWoY=", self.cache)
        self.assertEqual(heading, "61/22 [3.8.2022.]")
        self.assertEqual(acts[0], ("PARLAMENT FEDERACIJE BOSNE I HERCEGOVINE",
                                   "UKAZ O PROGLAŠENJU ZAKONA O IZMJENAMA I DOPUNAMA ZAKONA O UPRAVNOM POSTUPKU"))
        self.assertEqual(acts[1][1], 'ODLUKU O DAVANJU OVLAŠTENJA "BH - GAS" D.O.O.')

    def test_fold_ignores_case_and_diacritics(self):
        self.assertEqual(gazette_toc.fold("Ustav Federacije, službeni dio, Đ"), "USTAV FEDERACIJE, SLUZBENI DIO, DJ")

    def test_pattern_keeps_escapes(self):
        title = gazette_toc.fold("UREDBU O POSTUPKU PRIJEMA U RADNI ODNOS")
        self.assertTrue(gazette_toc.pattern(r"PRIJEM\w* U RADNI").search(title))
        self.assertTrue(gazette_toc.pattern("prijema u radni").search(title))
        self.assertTrue(gazette_toc.pattern("NAJNIŽ").search(gazette_toc.fold("UREDBU O NAJNIŽOJ PLAĆI")))


if __name__ == "__main__":
    unittest.main()
