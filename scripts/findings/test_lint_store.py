"""One file of lint entries per act (MH-1035), python3 -m unittest discover -s scripts/findings: acts linted at once, ids,
invalid files, and branches from before the split. scripts/lint/run.py itself lints fictional acts in the small repository
of test_integrate.py; `before` is its commit with lint.json as the source."""
import json
import shutil
import subprocess
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "integration"))
from test_integrate import ACT, ENV, ROOT, Repository  # noqa: E402
import lint_store as ls  # noqa: E402

ONE, TWO, THREE = (f"fixture/zakon-{x}" for x in ("a", "b", "c"))
FIRST = "LINT-00001"


def rows(*days):
    """An act whose articles 1, 2, … each print a date that does not exist (the 31st of a short month), or a good one."""
    return "".join(json.dumps({"article": f"čl. {n}", "heading": "", "paragraphs": [f"Rok je {d}. aprila 2019. godine."]},
                              ensure_ascii=False) + "\n" for n, d in enumerate(days, 1))


class LintStore(Repository):
    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        root = cls.template
        cls.env = {**ENV, "BIH_FINDING_IDS_DIR": str(Path(cls.base_dir.name) / "ids")}
        for act in (ONE, TWO, THREE):
            shutil.copytree(root / ACT, root / "corpus" / act)
            meta = json.loads((root / "corpus" / act / "meta.json").read_text(encoding="utf8"))
            (root / "corpus" / act / "meta.json").write_text(json.dumps({**meta, "title": act}), encoding="utf8")
            (root / "corpus" / act / "articles.jsonl").write_text(rows(31 if act == ONE else 30), encoding="utf8")
        cls.command(root, "scripts/lint/run.py")
        cls.command(root, "scripts/integrate.py")
        cls.run_in(root, "git", "add", "-A")
        cls.run_in(root, "git", "commit", "-q", "-m", "split")
        cls.run_in(root, "git", "branch", "split")
        cls.run_in(root, "git", "checkout", "-q", "-b", "before", "main")
        cls.run_in(root, "git", "checkout", "split", "--", ".")
        shutil.rmtree(root / ls.FILES)
        cls.run_in(root, "git", "add", "-A")
        cls.run_in(root, "git", "commit", "-q", "-m", "before MH-1035")
        cls.run_in(root, "git", "checkout", "-q", "-b", "after")
        cls.command(root, "scripts/lint_store.py", "migrate")
        cls.run_in(root, "git", "add", "-A")
        cls.run_in(root, "git", "commit", "-q", "-m", "split again")

    @classmethod
    def command(cls, root, *args, code=0):
        r = subprocess.run([sys.executable, *args], cwd=root, env=cls.env, capture_output=True, text=True)
        if r.returncode != code:
            raise AssertionError(f"{args}: exit {r.returncode}, expected {code}\n{r.stdout}{r.stderr}")
        return r.stdout

    def setUp(self):
        super().setUp()
        self.env = {**ENV, "BIH_FINDING_IDS_DIR": str(Path(self.tmp.name) / "ids")}

    def do(self, *args, code=0):
        r = subprocess.run([sys.executable, *args], cwd=self.root, env=self.env, capture_output=True, text=True)
        self.assertEqual(r.returncode, code, r.stdout + r.stderr)
        return r.stdout

    def store(self, *args, code=0):
        return self.do("scripts/lint_store.py", *args, code=code)

    def lint(self, act, *days):
        (self.root / "corpus" / act / "articles.jsonl").write_text(rows(*days), encoding="utf8")
        self.do("scripts/lint/run.py", act)

    def branch(self, name, act, *days, start="after"):
        self.git("checkout", "-q", "-b", name, start)
        self.lint(act, *days)
        self.integrate()
        self.commit(name)

    def old_branch(self, act, *days, ident="LINT-00002", name="old", start="before"):
        """What a session did before the split: only lint.json, its new entries numbered after the highest."""
        self.git("checkout", "-q", "-b", name, start)
        self.store("migrate")
        self.lint(act, *days)
        shutil.rmtree(self.root / ls.FILES)
        path = self.root / ls.AGGREGATE
        text = path.read_text(encoding="utf8")
        new = max((e["id"] for e in json.loads(text)), default=FIRST)
        path.write_text(text.replace(new, ident).replace("lint_" + new[5:], "lint_" + ident[5:]), encoding="utf8")
        self.do("scripts/lint/gen_lean.py")
        self.do("scripts/render_report.py")
        self.commit(name)

    def listed(self):
        return {e["id"]: e for e in json.loads((self.root / ls.AGGREGATE).read_text(encoding="utf8"))}

    def acts(self):
        return {i: e["act"] for i, e in self.listed().items()}

    def unmerged(self):
        return self.git("diff", "--name-only", "--diff-filter=U").splitlines()

    def check_current(self, acts):
        self.assertEqual(self.acts(), acts)
        self.assertEqual(self.unmerged(), [])
        self.integrate("--check")
        for i, e in self.listed().items():
            module = self.root / (e["lean"].rsplit(".", 1)[0].replace(".", "/") + ".lean")
            self.assertIn(f"theorem lint_{i[5:]} ", module.read_text(encoding="utf8"))

    # --- acts linted at once
    def test_two_branches_that_lint_different_acts(self):
        self.branch("a", TWO, 31)
        self.branch("b", THREE, 31, 31)
        changed = [set(self.git("diff", "--name-only", "after", x, "--", ls.FILES).splitlines()) for x in "ab"]
        self.assertEqual(changed, [{ls.file_of(TWO)}, {ls.file_of(THREE)}])
        self.integrate("--merge", "a")
        self.check_current({FIRST: ONE, "LINT-00002": TWO, "LINT-00003": THREE, "LINT-00004": THREE})

    def test_same_act_linted_on_both_sides_is_a_conflict(self):
        self.branch("a", ONE, 31, 31)
        self.branch("b", ONE, 31, 30, 31)
        self.assertIn(ls.file_of(ONE), self.integrate("--merge", "a", code=1))
        self.assertIn(ls.file_of(ONE), self.unmerged())

    def test_same_id_for_two_acts_is_refused(self):
        """Two hosts: neither saw the id of the other."""
        self.branch("a", TWO, 31)
        self.git("checkout", "-q", "-b", "b", "after")
        entry = {**self.listed()[FIRST], "id": "LINT-00002", "act": THREE}
        ls.write_act(self.root, THREE, ls.dump([entry]))
        self.store("build")
        self.commit("b")
        self.assertIn("LINT-00002: is in", self.integrate("--merge", "a", code=1))

    # --- run.py
    def test_ids_are_kept_and_a_corrected_act_loses_its_file(self):
        self.git("checkout", "-q", "after")
        before = self.listed()
        self.do("scripts/lint/run.py")
        self.assertEqual(self.listed(), before)
        self.do("scripts/lint/run.py", "--dry-run", ONE)
        self.assertEqual(self.git("status", "--porcelain"), "")
        self.assertFalse((Path(self.tmp.name) / "ids" / ls.LEDGER).exists())
        self.lint(ONE, 30)
        self.assertFalse((self.root / ls.file_of(ONE)).exists())
        self.assertEqual(self.listed(), {})
        self.store("build", "--check")

    # --- a branch from before the split
    def test_old_branch_merged_into_main(self):
        """What the merge queue does with an open PR."""
        self.old_branch(TWO, 31)
        self.branch("new", ONE, 31, 31)       # takes LINT-00003: it sees the old branch
        self.assertIn(TWO, self.integrate("--merge", "old"))
        self.check_current({FIRST: ONE, "LINT-00002": TWO, "LINT-00003": ONE})
        self.assertEqual(self.git("status", "--porcelain"), "")

    def test_main_from_before_the_split_merged_into_this_branch(self):
        self.old_branch(TWO, 31, name="main2")
        self.git("checkout", "-q", "after")
        self.integrate("--merge", "main2")
        self.check_current({FIRST: ONE, "LINT-00002": TWO})

    def test_old_branch_that_corrected_an_entry_removes_it(self):
        self.old_branch(TWO, 31)
        self.old_branch(ONE, 30, name="old2", start="old")
        self.branch("new", THREE, 31)
        self.integrate("--merge", "old2")
        self.check_current({"LINT-00002": TWO, "LINT-00003": THREE})
        self.assertFalse((self.root / ls.file_of(ONE)).exists())

    def test_old_branch_with_a_taken_id_is_renumbered_on_request(self):
        self.branch("new", TWO, 31)
        self.old_branch(THREE, 31)            # LINT-00002 too (its run took LINT-00003, so 4 is the next free one)
        self.git("checkout", "-q", "new")
        self.assertIn("--renumber", self.integrate("--merge", "old", code=1))
        self.assertIn("LINT-00002 is now LINT-00004", self.store("adopt", "old", "--renumber"))
        self.integrate()
        self.commit("merged")
        self.check_current({FIRST: ONE, "LINT-00002": TWO, "LINT-00004": THREE})

    def test_old_branch_in_conflict_is_left_for_the_session(self):
        self.old_branch(ONE, 31, 31)
        self.branch("new", ONE, 31, 30, 31)
        self.assertIn(ls.file_of(ONE), self.integrate("--merge", "old", code=1))
        self.assertIn("<<<<<<<", (self.root / ls.file_of(ONE)).read_text(encoding="utf8"))
        self.git("checkout", "--ours", "--", ls.file_of(ONE))
        self.git("checkout", "new", "--", "corpus/" + ONE)
        self.git("add", "-A")
        self.integrate()
        self.commit("settled")
        self.check_current({FIRST: ONE, "LINT-00003": ONE})

    def test_old_branch_that_merges_main_by_itself(self):
        """A session whose integrate.py does not know the split: merge open, then merge committed."""
        self.branch("new", ONE, 31, 31)
        self.old_branch(TWO, 31, ident="LINT-00009")
        self.git("update-ref", "refs/remotes/origin/main", "new")
        self.git("merge", "-q", "--no-commit", "new", code=None)
        self.git("checkout", "new", "--", ls.AGGREGATE)
        self.assertIn("adopt", self.integrate(code=1))
        self.store("adopt", "HEAD")
        self.integrate()
        self.commit("merged")
        want = {FIRST: ONE, "LINT-00002": ONE, "LINT-00009": TWO}
        self.check_current(want)

        both = (self.root / ls.AGGREGATE).read_bytes()
        self.git("reset", "-q", "--hard", "HEAD^1")
        self.git("merge", "-q", "--no-commit", "new", code=None)
        (self.root / ls.AGGREGATE).write_bytes(both)
        self.commit("merged")
        self.store("build", "--check", code=1)
        self.assertIn("LINT-00009", self.store("build", code=1))
        self.store("adopt", "HEAD^1")
        self.integrate()
        self.check_current(want)

    # --- nothing is lost or given out twice
    def test_hand_edit_of_the_generated_file_is_refused(self):
        self.git("checkout", "-q", "after")
        path = self.root / ls.AGGREGATE
        path.write_text(path.read_text(encoding="utf8").replace('"certain"', '"probable"'), encoding="utf8")
        text = path.read_bytes()
        self.assertIn(FIRST, self.integrate(code=1))
        self.do("scripts/lint/run.py", TWO, code=1)
        self.assertEqual(path.read_bytes(), text)
        self.commit("by hand")
        self.git("checkout", "-q", "-b", "other", "after")
        self.assertIn("not merged", self.integrate("--merge", "HEAD@{1}", code=1))

    def test_broken_files_are_named(self):
        self.git("checkout", "-q", "after")
        self.git("update-ref", "refs/remotes/origin/main", "after")
        path = self.root / ls.file_of(ONE)
        good, listed = path.read_text(encoding="utf8"), (self.root / ls.AGGREGATE).read_bytes()
        entry = json.loads(good)[0]
        cases = {"[\n<<<<<<< HEAD\n": "invalid JSON", "{}\n": "JSON array", "[]\n": "holds no entry",
                 good.replace(ONE + '"', TWO + '"', 1): "named after the act", good.replace("\n", ""): "stored format",
                 ls.dump([entry, entry]): "duplicate id", good.replace(FIRST, "LINT-1"): "JSON array",
                 good.replace('"unknown"', '"MH-1"'): "published id keeps its entry"}
        for text, why in cases.items():
            path.write_text(text, encoding="utf8")
            for args in (("build",), ("build", "--check")):
                self.assertIn(why, self.store(*args, code=1))
        self.assertEqual((self.root / ls.AGGREGATE).read_bytes(), listed)

    def test_reservations_never_overlap_and_see_every_branch(self):
        self.old_branch(TWO, 31, ident="LINT-00011")
        self.git("checkout", "-q", "after")
        code = ("import sys; sys.path.insert(0, 'scripts'); import lint_store as s; from pathlib import Path; "
                "print(*s.reserve(Path.cwd(), 3, 'MH-1'))")
        jobs = [subprocess.Popen([sys.executable, "-c", code], cwd=self.root, text=True, stdout=subprocess.PIPE, env=self.env)
                for _ in range(5)]
        got = [i for j in jobs for i in j.communicate()[0].split()]
        self.assertEqual(sorted(got), [f"LINT-{n:05}" for n in range(12, 27)])


class Published(unittest.TestCase):
    def test_the_list_holds_every_entry_once_in_the_old_format(self):
        entries = ls.load(ROOT)
        ids = [e["id"] for e in entries]
        self.assertEqual(ids, sorted(set(ids)))
        self.assertEqual((ROOT / ls.AGGREGATE).read_bytes(),
                         (json.dumps(entries, ensure_ascii=False, indent=1) + "\n").encode("utf8"))


if __name__ == "__main__":
    unittest.main()
