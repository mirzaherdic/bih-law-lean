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

    def test_body_filter(self):
        match, agency = [gazette_toc.pattern("^ODLUK")], [gazette_toc.pattern("AGENCIJA ZA LIJEKOVE")]
        self.assertTrue(gazette_toc.selected("AGENCIJA ZA LIJEKOVE I MEDICINSKA SREDSTVA BOSNE I HERCEGOVINE", "ODLUKU",
                                             match, agency))
        self.assertFalse(gazette_toc.selected("VIJEĆE MINISTARA BOSNE I HERCEGOVINE", "ODLUKU", match, agency))
        self.assertTrue(gazette_toc.selected("VIJEĆE MINISTARA BOSNE I HERCEGOVINE", "ODLUKU", match, []))
        self.assertFalse(gazette_toc.selected("AGENCIJA ZA LIJEKOVE", "PRAVILNIK O GDP", match, agency))


RS_YEAR = """{"data":[{"id":877,"title":"Регистар 2016","slug":"-2016-2016","date":"31. decembar 2016."},
{"id":760,"title":"002","slug":"002-2016","date":"18. januar 2016."},
{"id":759,"title":"001","slug":"001-2016","date":"12. januar 2016."}]}"""

RS_ISSUE = """<title>Службени гласник 118/2026</title>
<div class="tab-pane pt-4 show active" id="sr" role="tabpanel" aria-labelledby="sr-tab">
<p class="date">11. децембар 2026.</p>
<div class="post-text"><p><span style="font-size: small;">ВИЈЕЋЕ НАРОДА РЕПУБЛИКЕ СРПСКЕ<br>Одлука о избору \
предсједавајућег Вијећа народа Републике Српске<br><br>МИНИСТАРСТВО ФИНАНСИЈА<br>Правилник о измјенама \
Правилника о радној књижици<br></span></p></div></div>
<div class="tab-pane pt-4" id="hr" role="tabpanel"><p>VIJEĆE NARODA<br>Odluka o izboru</p></div>
"""


class RepublikaSrpska(unittest.TestCase):
    def setUp(self):
        self.cache = Path(tempfile.mkdtemp())
        for url, text in [(f"{gazette_toc.RS_BASE}/api/documents/category/2016", RS_YEAR),
                          (f"{gazette_toc.RS_BASE}/sr/propisi/118-2026", RS_ISSUE)]:
            name = gazette_toc.hashlib.sha1(url.encode()).hexdigest() + ".html"
            (self.cache / name).write_text(text, encoding="utf8")

    def test_year_lists_issues_in_order_without_register(self):
        self.assertEqual(gazette_toc.issues("rs", 2016, self.cache),
                         [("001", "/sr/propisi/001-2016"), ("002", "/sr/propisi/002-2016")])

    def test_issue_lists_serbian_tab_by_body(self):
        heading, acts = gazette_toc.acts("/sr/propisi/118-2026", self.cache)
        self.assertEqual(heading, "118/2026 [11. децембар 2026.]")
        self.assertEqual(acts, [("ВИЈЕЋЕ НАРОДА РЕПУБЛИКЕ СРПСКЕ", "Одлука о избору предсједавајућег Вијећа народа Републике Српске"),
                                ("МИНИСТАРСТВО ФИНАНСИЈА", "Правилник о измјенама Правилника о радној књижици")])

    def test_fold_transliterates_cyrillic(self):
        title = gazette_toc.fold("Правилник о измјенама Правилника о радној књижици, џ ђ љ")
        self.assertEqual(title, "PRAVILNIK O IZMJENAMA PRAVILNIKA O RADNOJ KNJIZICI, DZ DJ LJ")
        self.assertTrue(gazette_toc.pattern("radnoj knjižici").search(title))


if __name__ == "__main__":
    unittest.main()
