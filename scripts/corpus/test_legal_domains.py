"""Tests of the legal-domain metadata (MH-955): python3 -m unittest discover -s scripts/corpus"""
import contextlib
import io
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
sys.path.insert(0, str(HERE))
import legal_domains  # noqa: E402
from legal_domains import MissingDomain, Registry, fold, rule_matches, write_domains  # noqa: E402

PUBLIC = "Public administration, citizenship and asylum"
HEALTH = "Health care and health insurance"
COMPANY = "Company law and accounting"


class RealCorpus(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.reg = Registry()

    def test_every_act_and_cited_act_is_valid(self):
        findings = findings_store.load(ROOT)
        self.assertEqual(self.reg.problems(findings), [])

    def test_titles_that_failed_ci(self):
        """Acts whose titles the website's old rules did not know (Bosnian, Croatian, Cyrillic): the main domain."""
        cases = {
            "canton-zapadnohercegovacki/zakon-o-priznavanju-inozemnih-obrazovnih-kvalifikacija": "Education",
            "canton-unsko-sanski/zakon-o-priznavanju-inostranih-obrazovnih-kvalifikacija": "Education",
            "canton-hercegovacko-neretvanski/zakon-o-nostrifikaciji-i-ekvivalenciji-inozemnih-obrazovnih-isprava": "Education",
            "canton-sarajevo/zakon-o-drzavnoj-sluzbi-u-kantonu-sarajevo": PUBLIC,
            "canton-tuzlanski/zakon-o-drzavnoj-sluzbi-u-tuzlanskom-kantonu": PUBLIC,
            "fbih/zakon-o-apotekarskoj-djelatnosti": HEALTH,
            "canton-zapadnohercegovacki/zakon-o-ljekarnickoj-djelatnosti": HEALTH,
            "fbih/zakon-o-registraciji-poslovnih-subjekata-u-federaciji-bosne-i-hercegovine": COMPANY,
            "state/zakon-o-licnoj-karti-drzavljana-bosne-i-hercegovine": PUBLIC,
        }
        for act, domain in cases.items():
            self.assertEqual(self.reg.domains(act)[0], domain, act)

    def test_the_script_or_language_of_a_title_changes_nothing(self):
        """The same law in Cyrillic, Bosnian and Croatian editions has the same main domain."""
        for part, domain in (("zakon-o-srednj", "Education"), ("zakon-o-zdravstvenoj-zastiti", HEALTH),
                             ("zakon-o-unutrasnjim-poslovima", "Police and internal affairs"),
                             ("zakon-o-unutarnjim-poslovima", "Police and internal affairs")):
            acts = [a for a in self.reg.acts() if a.split("/")[1].startswith(part)]
            self.assertGreater(len(acts), 2, part)
            self.assertEqual({self.reg.domains(a)[0] for a in acts}, {domain}, part)

    def test_cross_domain_acts_keep_every_domain(self):
        self.assertEqual(self.reg.domains("fbih/zakon-o-placama-i-naknadama-policijskih-sluzbenika-federacije-bosne-i-"
                                          "hercegovine"), ["Labour", "Police and internal affairs"])

    def test_ingest_needs_a_domain_before_the_download(self):
        cmd = [sys.executable, str(HERE / "fetch_act.py"), "https://invalid.invalid/x", "--jurisdiction", "state",
               "--slug", "zakon-koji-ne-postoji", "--title", "Zakon", "--gazette", "1/26"]
        for extra, message in (([], "a new act needs --domain"), (["--domain", "Sport"], "reviewed_in"),
                               (["--domain", "Šport", "--issue", "MH-1"], "is not in corpus/legal-domains.json")):
            run = subprocess.run(cmd + extra, capture_output=True, text=True)
            self.assertEqual(run.returncode, 2, run.stderr)
            self.assertIn(message, run.stderr)
        self.assertFalse((ROOT / "corpus/state/zakon-koji-ne-postoji").exists())


class SmallCorpus(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name) / "corpus"
        self.write("legal-domains.json", [{"name": n, "covers": "x"} for n in ("Labour", "Sport")])
        self.write("external-acts.json", [])
        self.act("rs/zakon-o-radu", "Закон о раду")
        write_domains(self.root / "rs/zakon-o-radu", ["Labour"], "MH-1")

    def write(self, name, data):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(data, ensure_ascii=False), encoding="utf8")

    def act(self, name, title, gazette="1/26"):
        self.write(f"{name}/meta.json", {"title": title, "gazette": gazette})

    def norm(self, act, jurisdiction="rs", gazette="1/26"):
        return {"jurisdiction": jurisdiction, "act": act, "gazette": gazette}

    def problems(self, *norms):
        return Registry(self.root).problems([{"id": "BIH-0001", "norms": list(norms)}])

    def test_valid(self):
        self.assertEqual(self.problems(self.norm("Закон о раду")), [])

    def test_a_new_act_fails_with_the_command_to_run(self):
        self.act("rs/zakon-o-sportu", "Zakon o sportu")
        [problem] = self.problems()
        self.assertIn("corpus/rs/zakon-o-sportu has no legal domain", problem)
        self.assertIn("legal_domains.py set rs/zakon-o-sportu", problem)
        with self.assertRaises(MissingDomain):
            Registry(self.root).of_norm(self.norm("Zakon o sportu"))

    def test_bad_records(self):
        good = {"domains": ["Labour"], "reviewed_in": "MH-1"}
        for change, message in (({"domains": []}, "non-empty list"), ({"domains": "Labour"}, "non-empty list"),
                                ({"domains": ["Other"]}, "'Other' is not in"), ({"domains": ["Labour"] * 2}, "twice"),
                                ({"reviewed_in": ""}, "reviewed_in"), ({"note": " "}, "note"), ({"x": 1}, "unknown field")):
            self.write("rs/zakon-o-radu/domains.json", {**good, **change})
            self.assertIn(message, " ".join(self.problems()), change)
        (self.root / "rs/zakon-o-radu/domains.json").write_text("{", encoding="utf8")
        self.assertIn("invalid JSON", " ".join(self.problems()))

    def test_same_title_in_another_jurisdiction_or_version(self):
        self.act("canton-zenicko-dobojski/zakon-o-radu", "Закон о раду")
        self.act("rs/zakon-o-radu-2", "Закон о раду", "2/26")
        write_domains(self.root / "canton-zenicko-dobojski/zakon-o-radu", ["Sport"], "MH-1")
        write_domains(self.root / "rs/zakon-o-radu-2", ["Sport", "Labour"], "MH-1")
        reg = Registry(self.root)
        self.assertEqual(reg.of_norm(self.norm("Закон о раду")), ["Labour"])
        self.assertEqual(reg.of_norm(self.norm("Закон о раду", gazette="2/26")), ["Sport", "Labour"])
        self.assertEqual(reg.of_norm(self.norm("Закон о раду", "canton:Zeničko-dobojski")), ["Sport"])

    def test_external_acts(self):
        norm = self.norm("Zakon o sportu", "canton:Sarajevo")
        [problem] = self.problems(norm)
        self.assertIn("BIH-0001", problem)
        self.assertIn("external-acts.json", problem)
        entry = {"jurisdiction": "canton-sarajevo", "title": "Zakon o sportu", "gazette": "1/26", "domains": ["Sport"],
                 "reviewed_in": "MH-1", "reason": "waits for its text"}
        self.write("external-acts.json", [entry])
        self.assertEqual(self.problems(norm), [])
        self.assertEqual(Registry(self.root).main_domain(norm), "Sport")
        self.assertIn("cited by no finding", " ".join(self.problems()))
        self.assertIn("cited by no finding", " ".join(self.problems({**norm, "gazette": "2/26"})))
        self.write("external-acts.json", [entry, entry])
        self.assertIn("listed twice", " ".join(self.problems(norm)))
        self.write("external-acts.json", [{**entry, "domains": ["Other"]}])
        self.assertIn("'Other' is not in", " ".join(self.problems(norm)))
        self.write("external-acts.json", [entry])
        self.act("canton-sarajevo/zakon-o-sportu", "Zakon o sportu")
        write_domains(self.root / "canton-sarajevo/zakon-o-sportu", ["Sport"], "MH-1")
        self.assertIn("is in corpus/ now", " ".join(self.problems(norm)))


class TitleRules(unittest.TestCase):
    """The rules only propose; still, a proposal should not depend on script or standard language."""

    def test_fold(self):
        self.assertEqual(fold("Закон о раду"), "zakon o radu")
        self.assertEqual(fold("Zakon o nasljeđivanju"), "zakon o nasljedjivanju")

    def test_variants(self):
        for titles, domain in (
                (("Zakon o državnoj službi", "Закон о државној служби"), PUBLIC),
                (("Zakon o apotekarskoj djelatnosti", "Zakon o ljekarničkoj djelatnosti", "Закон о апотекарској дјелатности"),
                 HEALTH),
                (("Zakon o priznavanju inostranih obrazovnih kvalifikacija",
                  "Закон о признавању иностраних образовних квалификација"), "Education"),
                (("Zakon o registraciji poslovnih subjekata", "Закон о регистрацији пословних субјеката"), COMPANY),
                (("Zakon o unutrašnjim poslovima", "Zakon o unutarnjim poslovima", "Закон о унутрашњим пословима"),
                 "Police and internal affairs")):
            for title in titles:
                self.assertIn(domain, rule_matches(title), title)
        self.assertEqual(rule_matches("Zakon o nečemu sasvim drugom"), [])

    def test_rules_name_the_vocabulary(self):
        names = Registry().order
        self.assertEqual([n for n, _ in legal_domains.TITLE_RULES if n not in names], [])

    def test_check_command_reports_one_act(self):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = legal_domains.main(["check", "corpus/rs/zakon-koji-ne-postoji"])
        self.assertEqual(code, 1)
        self.assertIn("is not an act", out.getvalue())


if __name__ == "__main__":
    unittest.main()
