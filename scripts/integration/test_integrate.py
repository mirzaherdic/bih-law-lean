"""Rebuilding the derived files after two branches are merged (MH-953): python3 -m unittest discover -s scripts/integration

A small git repository holds this repository's scripts, the fictional act of scripts/screening/fixtures/tree and the
canonical files the generators read. Two branches change it independently (an act and its source record; a screening
record, a finding and its module), each rebuilds its derived files, and `integrate.py --merge` combines them. The result
must equal a rebuild from nothing of the merged canonical files."""
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts"))
import findings_store  # noqa: E402
import integrate  # noqa: E402

TREE = ROOT / "scripts/screening/fixtures/tree"
ACT = "corpus/fixture/zakon-o-primjeru"
RECORD = "documentation/screening/mh-9001.json"
LEDGER = "documentation/ledger/ledger.jsonl"
FIRST = "BIH-9101"
RECORD_1 = f"findings/records/{FIRST}.json"
ENV = {**{k: v for k, v in os.environ.items() if not k.startswith(("GIT_", "GITHUB_"))},
       "GIT_AUTHOR_NAME": "t", "GIT_AUTHOR_EMAIL": "t@example.invalid", "GIT_COMMITTER_NAME": "t",
       "GIT_COMMITTER_EMAIL": "t@example.invalid", "GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_SYSTEM": os.devnull,
       "PYTHONDONTWRITEBYTECODE": "1"}


def make_repository(root: Path) -> None:
    shutil.copytree(TREE, root)
    shutil.rmtree(root / "scripts")       # its schedule is a stub the discovery generator would refuse
    shutil.rmtree(root / "BihLaw")
    shutil.copytree(ROOT / "scripts", root / "scripts",
                    ignore=shutil.ignore_patterns("__pycache__", "schedules", "answer*.json", "fixtures", "amendments",
                                                  "transcribed", "vendor", "*_readings", "outline_glyphs", "test_*"))
    (root / "scripts/discovery/schedules").mkdir()
    for d in ("Findings", "Maintenance", "Discovery"):
        (root / "BihLaw" / d).mkdir(parents=True)
    for p in integrate.HANDWRITTEN_DISCOVERY:
        shutil.copy(ROOT / p, root / p)
    (root / "BihLaw/Maintenance/Fixture.lean").write_text("-- fictional\n")
    (root / "BihLaw/Findings/Bih9101.lean").write_text("-- fictional\n")
    (root / "documentation/discovery").mkdir()
    (root / "documentation/ledger").mkdir()
    record = json.loads((root / RECORD).read_text(encoding="utf8"))
    for entries in record["techniques"].values():       # the schedule and module left out above
        for e in entries:
            e.pop("evidence", None)
    write_json(root / RECORD, record)
    aggregate = root / findings_store.AGGREGATE
    aggregate.write_text(findings_store.render({f["id"]: f for f in json.loads(aggregate.read_text(encoding="utf8"))}),
                         encoding="utf8")
    findings_store.migrate(root)
    write_json(root / "findings/lint.json", [])
    (root / "corpus/sources").mkdir()
    (root / "corpus/sources/fbih.md").write_text("# Federation\n\nRecords.\n\n## First law (MH-1)\n\nText.\n")
    (root / "corpus/sources/rs.md").write_text("# RS\n\nRecords.\n\n## First law (MH-1)\n\nText.\n")


def write_json(path: Path, value) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=1) + "\n", encoding="utf8")


def change_finding(root: Path, fid: str, **fields) -> None:
    """Writes a record with these fields changed; one that is not there starts as a copy of the first."""
    path = root / f"findings/records/{fid}.json"
    source = path if path.exists() else min(path.parent.glob("*.json"))
    path.write_text(findings_store.dump({**json.loads(source.read_text(encoding="utf8")), "id": fid, **fields}), encoding="utf8")


class Repository(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.base_dir = tempfile.TemporaryDirectory()
        cls.template = Path(cls.base_dir.name) / "template"
        make_repository(cls.template)
        cls.run_in(cls.template, "git", "init", "-q", "-b", "main")
        cls.run_in(cls.template, "git", "add", "-A")
        cls.run_in(cls.template, "git", "commit", "-q", "-m", "canonical")
        cls.run_in(cls.template, sys.executable, "scripts/integrate.py")
        cls.run_in(cls.template, "git", "add", "-A")
        cls.run_in(cls.template, "git", "commit", "-q", "-m", "derived")

    @classmethod
    def tearDownClass(cls):
        cls.base_dir.cleanup()

    @staticmethod
    def run_in(root, *cmd, code=0):
        r = subprocess.run(cmd, cwd=root, env=ENV, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
        if code is not None and r.returncode != code:
            raise AssertionError(f"{' '.join(map(str, cmd))}: exit {r.returncode}, expected {code}\n{r.stdout}")
        return r.stdout

    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name) / "repo"
        shutil.copytree(self.template, self.root)

    def git(self, *args, code=0):
        return self.run_in(self.root, "git", *args, code=code)

    def integrate(self, *args, code=0):
        return self.run_in(self.root, sys.executable, "scripts/integrate.py", *args, code=code)

    def commit(self, message):
        self.git("add", "-A")
        self.git("commit", "-q", "-m", message)

    def derived(self):
        return {p: (self.root / p).read_text(encoding="utf8") for p in self.git("ls-files").splitlines()
                if integrate.is_output(p)}

    def change(self, fid=FIRST, **fields):
        change_finding(self.root, fid, **fields)


class Integration(Repository):
    def branch_corpus(self):
        """A second act with its source record, and a changed first act."""
        self.git("checkout", "-q", "-b", "a", "main")
        new = self.root / "corpus/fixture/drugi-zakon"
        shutil.copytree(self.root / ACT, new)
        meta = json.loads((new / "meta.json").read_text(encoding="utf8"))
        write_json(new / "meta.json", {**meta, "title": "Drugi zakon (fictional)"})
        with (self.root / "corpus/sources/fbih.md").open("a") as f:
            f.write("\n## Second law (MH-3)\n\nText.\n")
        (self.root / "BihLaw/Findings/Bih9101CrossCheck.lean").write_text("-- fictional\n")
        self.integrate()
        self.commit("a")

    def branch_screens(self):
        """A second screening record, a finding's title and module, and another source record."""
        self.git("checkout", "-q", "-b", "b", "main")
        record = json.loads((self.root / RECORD).read_text(encoding="utf8"))
        write_json(self.root / "documentation/screening/mh-9002.json", {**record, "issue": "MH-9002", "date": "2026-12-21"})
        self.change(title="A new title")
        (self.root / "BihLaw/Findings/Bih9103.lean").write_text("-- fictional\n")
        with (self.root / "corpus/sources/rs.md").open("a") as f:
            f.write("\n## Third law (MH-2)\n\nText.\n")
        self.integrate()
        self.commit("b")

    def test_second_run_changes_nothing_and_check_writes_nothing(self):
        self.assertIn("0 derived file(s) rewritten", self.integrate())
        self.assertIn("derived files are current", self.integrate("--check"))
        self.assertEqual(self.git("status", "--porcelain"), "")

    def test_two_branches_merged_equal_a_clean_rebuild(self):
        self.branch_corpus()
        self.branch_screens()
        self.git("merge", "-q", "--no-commit", "a", code=1)      # a plain merge conflicts, in derived files only
        self.assertTrue(all(integrate.is_output(p) for p in
                            self.git("diff", "--name-only", "--diff-filter=U").splitlines()))
        self.git("merge", "--abort")

        out = self.integrate("--merge", "a")
        self.assertIn("settled by rebuilding", out)
        self.assertIn("documentation/screening/mh-9002.json", out)      # a diff is traced to the inputs of both sides
        self.assertIn("corpus/fixture/drugi-zakon/articles.jsonl", out)
        self.assertEqual(self.git("status", "--porcelain"), "")
        self.assertEqual(len(self.git("rev-list", "--parents", "-1", "HEAD").split()), 3)
        merged = self.derived()
        self.assertIn("A new title", merged["FINDINGS.md"])
        self.assertIn("fixture/drugi-zakon", merged[LEDGER])
        self.assertIn("mh-9002.json", merged[LEDGER])
        self.assertLess(merged["corpus/sources/README.md"].index("Third law (MH-2)"),
                        merged["corpus/sources/README.md"].index("Second law (MH-3)"))
        for module in ("Bih9101CrossCheck", "Bih9103"):
            self.assertIn(f"import BihLaw.Findings.{module}\n", merged["BihLaw/Findings.lean"])

        for p in merged:
            (self.root / p).unlink()
        self.integrate()
        self.assertEqual(self.derived(), merged)
        self.assertEqual(self.git("status", "--porcelain"), "")

    def test_canonical_conflict_is_left_for_the_session(self):
        self.git("checkout", "-q", "-b", "a")
        self.change(title="Title of a")
        self.integrate()
        self.commit("a")
        self.git("checkout", "-q", "-b", "b", "main")
        self.change(title="Title of b")
        self.integrate()
        self.commit("b")
        out = self.integrate("--merge", "a", code=1)
        self.assertIn(f"  {RECORD_1}\n", out)
        text = (self.root / RECORD_1).read_text(encoding="utf8")
        self.assertTrue("Title of a" in text and "Title of b" in text and "<<<<<<<" in text)
        self.assertIn("unmerged", self.integrate(code=1))
        self.git("add", RECORD_1)                # added without settling it
        self.assertIn("conflict marker", self.integrate(code=1))
        self.git("checkout", "HEAD", "--", RECORD_1)
        self.integrate()
        self.commit("settled")
        self.assertIn("Title of b", self.derived()["FINDINGS.md"])
        self.integrate("--check")

    def progress_branches(self, base, branch, main):
        """Commits these lines of the progress log on main, on the branch `a` and again on main; `a` is checked out."""
        log = self.root / integrate.PROGRESS
        log.parent.mkdir(exist_ok=True)
        for ref, lines in (("main", base), ("a", branch), ("main", main)):
            self.git("checkout", "-q", *(["-b"] if ref == "a" else []), ref)
            log.write_text("# Progress\n\n" + "".join(f"- 2026-12-01 · MH-{n} · Text.\n" for n in lines), encoding="utf8")
            self.commit(f"log on {ref}")
        self.git("update-ref", "refs/remotes/origin/main", "main")
        self.git("checkout", "-q", "a")
        return log

    def test_progress_lines_main_added_between_existing_ones_are_combined(self):
        log = self.progress_branches((3, 2, 1), (9, 3, 2, 1), (6, 3, 2, 5, 1, 4))
        self.integrate("--merge", "origin/main")
        self.assertEqual(re.findall(r"MH-(\d+)", log.read_text(encoding="utf8")), list("9632514"))
        self.assertEqual(self.git("status", "--porcelain"), "")

    def test_reordered_progress_lines_are_left_for_the_session(self):
        self.progress_branches((3, 2, 1), (9, 3, 2, 1), (6, 2, 3, 1))
        self.assertIn("left for you", self.integrate("--merge", "origin/main", code=1))
        self.assertIn(integrate.PROGRESS, self.git("diff", "--name-only", "--diff-filter=U"))

    def test_translation_renewed_on_both_sides_keeps_the_one_of_the_merged_finding(self):
        """The branch translated the title main changed; the other side's text is of the old title, whichever is merged."""
        path = self.root / f"findings/translations/bs/{FIRST}.json"
        path.parent.mkdir(parents=True)
        mark = lambda text: hashlib.sha256(text.encode("utf8")).hexdigest()[:16]
        for ref, title, bosnian in (("main", "Old title", "Stari"), ("a", "Old title", "Stari, ponovo"),
                                    ("main", "New title", "Novi")):
            self.git("checkout", "-q", *(["-b"] if ref == "a" else []), ref)
            self.change(FIRST, title=title)
            write_json(path, {"id": FIRST, "source": {"title": mark(title)}, "text": {"title": bosnian}})
            self.integrate()
            self.commit(f"translation on {ref}")
        for here, other in (("a", "main"), ("main", "a")):
            self.git("checkout", "-q", "-B", f"merge-{here}", here)
            self.integrate("--merge", other)
            self.assertEqual(json.loads(path.read_text(encoding="utf8"))["text"]["title"], "Novi")
            self.assertEqual(self.git("status", "--porcelain"), "")

    def test_id_taken_on_both_sides_is_refused_not_repaired(self):
        self.git("checkout", "-q", "-b", "a")
        self.change("BIH-9200", title="One finding")
        self.integrate()
        self.commit("a")
        self.git("checkout", "-q", "-b", "b", "main")
        self.change("BIH-9200", title="Another finding")
        self.integrate()
        self.commit("b")
        self.assertIn("  findings/records/BIH-9200.json\n", self.integrate("--merge", "a", code=1))
        self.git("rev-parse", "-q", "--verify", "MERGE_HEAD")

    def test_every_stale_output_fails_the_check(self):
        cases = {"BihLaw/Findings.lean": "indexes", "corpus/sources/README.md": "indexes", "FINDINGS.md": "report",
                 "findings/findings.json": "findings", "findings/lint.json": "lint entries",
                 LEDGER: "ledger", "BihLaw/Discovery.lean": "discovery", "BihLaw/Validity/Generated.lean": "validity lean",
                 "BihLaw/Lint/Generated.lean": "lint lean"}
        for p in cases:
            with (self.root / p).open("a") as f:
                f.write("\n" if p.startswith("findings/") else "-- edited\n")   # broken, it would not be overwritten
        orphan = self.root / "BihLaw/Discovery/Gone.lean"
        orphan.write_text("**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/gone.json`")
        before = self.git("status", "--porcelain")
        out = self.integrate("--check", code=1)
        for p, name in cases.items():
            self.assertIn(p, out)
            self.assertIn(f"FAIL  {name}\n", out)
        self.assertIn("Gone.lean (its schedule is gone)", out)
        self.assertEqual(self.git("status", "--porcelain"), before)
        self.assertIn("edited by hand", self.integrate())
        self.assertEqual(self.git("status", "--porcelain"), "")
        self.assertTrue((self.root / "BihLaw/Discovery/Core.lean").exists())

    def test_changed_input_fails_the_check_until_rebuilt(self):
        self.change(title="Another title")
        self.assertIn("FAIL  report", self.integrate("--check", code=1))
        self.assertIn(f"from {RECORD_1}", self.integrate())
        self.integrate("--check")

    def test_invalid_input_writes_nothing(self):
        (self.root / RECORD_1).write_text('{"id": "BIH-1"\n"title": 2}')
        before = self.derived()
        self.assertIn(f"{RECORD_1}:2:1", self.integrate(code=1))
        self.assertEqual(self.derived(), before)

    def test_generator_that_writes_elsewhere_fails(self):
        script = self.root / "scripts/render_report.py"
        script.write_text(script.read_text(encoding="utf8").replace(
            "    target.write_text(text", "    (ROOT / 'corpus/INDEX.md').write_text('x')\n    target.write_text(text"),
            encoding="utf8")
        self.assertIn("outside the declared outputs changed during the run: corpus/INDEX.md", self.integrate(code=1))

    def test_merge_needs_a_clean_tree(self):
        (self.root / "note.txt").write_text("mine")
        self.assertIn("not clean", self.integrate("--merge", "main", code=1))


class Manifest(unittest.TestCase):
    def test_a_generator_reads_only_earlier_outputs(self):
        for i, g in enumerate(integrate.GENERATORS):
            for later in integrate.GENERATORS[i + 1:]:
                for path in later.outputs:
                    self.assertFalse(integrate.matches(path, g.inputs),
                                     f"{g.name} reads {path}, written later by {later.name}")

    def test_outputs_are_tracked_and_have_one_generator(self):
        tracked = subprocess.run(["git", "ls-files"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.splitlines()
        for g in integrate.GENERATORS:
            for pattern in g.outputs:
                self.assertTrue(any(integrate.matches(p, (pattern,)) for p in tracked), pattern)
        for p in tracked:
            self.assertLessEqual(sum(integrate.is_output(p, g) for g in integrate.GENERATORS), 1, p)

    def test_canonical_files_are_not_outputs(self):
        for p in ("findings/records/BIH-0001.json", "findings/lint/rs/zakon-o-radu.json", "corpus/INDEX.md", "corpus/sources/fbih.md",
                  "docs/progress.md", "documentation/ledger/seed.json", "documentation/ledger/README.md",
                  "scripts/discovery/answers.json", "BihLaw/Findings/Bih0001.lean", "BihLaw/Lint/Core.lean",
                  "BihLaw/Maintenance/Fixture.lean", *integrate.HANDWRITTEN_DISCOVERY):
            self.assertTrue((ROOT / p).exists(), p)
            self.assertFalse(integrate.is_output(p), p)

    def test_hand_written_discovery_modules_are_the_ones_without_a_schedule(self):
        generated = {json.loads(p.read_text(encoding="utf8"))["module"]
                     for p in (ROOT / "scripts/discovery/schedules").glob("*.json")}
        here = {p.stem for p in (ROOT / "BihLaw/Discovery").glob("*.lean")}
        self.assertEqual({Path(p).stem for p in integrate.HANDWRITTEN_DISCOVERY}, here - generated)


if __name__ == "__main__":
    unittest.main()
