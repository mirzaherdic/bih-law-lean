"""One file per finding (MH-958), python3 -m unittest discover -s scripts/findings: changes made at once, ids, invalid files, and branches from before the split.

The small repository is the one of test_integrate.py; `before` is its first commit with findings.json as the source."""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "integration"))
from test_integrate import ENV, FIRST, RECORD_1, ROOT, Repository, findings_store as fs  # noqa: E402

SECOND = "BIH-9102"
STORE = "scripts/findings_store.py"


class Store(Repository):
    @classmethod
    def setUpClass(cls):
        super().setUpClass()
        run = cls.run_in
        run(cls.template, "git", "checkout", "-q", "-b", "before")
        shutil.rmtree(cls.template / fs.RECORDS)
        run(cls.template, "git", "add", "-A")
        run(cls.template, "git", "commit", "-q", "-m", "before MH-958")
        run(cls.template, "git", "checkout", "-q", "-b", "split")
        fs.migrate(cls.template)
        run(cls.template, "git", "add", "-A")
        run(cls.template, "git", "commit", "-q", "-m", "split")

    def setUp(self):
        super().setUp()
        self.ids = Path(self.tmp.name) / "ids"

    def store(self, *args, code=0, data=None):
        r = subprocess.run([sys.executable, STORE, *args], cwd=self.root, input=data, capture_output=True, text=True,
                           env={**ENV, "BIH_FINDING_IDS_DIR": str(self.ids)})
        self.assertEqual(r.returncode, code, r.stdout + r.stderr)
        return r.stdout

    def branch(self, name, start, change):
        """Commits `change()` on a new branch, with findings.json built where the branch has records."""
        self.git("checkout", "-q", "-b", name, start)
        change()
        if (self.root / fs.RECORDS).exists():
            self.store("build")
        self.commit(name)

    def old_edit(self, **by_id):
        """What a session did before the split: edit findings.json. An id not there is added."""
        path = self.root / fs.AGGREGATE
        findings = {f["id"]: f for f in json.loads(path.read_text(encoding="utf8"))}
        for i, fields in by_id.items():
            i = i.replace("_", "-")
            findings[i] = {**findings.get(i, findings[FIRST]), "id": i, **fields}
        path.write_text(fs.render(findings), encoding="utf8")

    def finding(self, fid=FIRST):
        return json.loads((self.root / f"{fs.RECORDS}/{fid}.json").read_text(encoding="utf8"))

    def listed(self):
        return {f["id"]: f for f in json.loads((self.root / fs.AGGREGATE).read_text(encoding="utf8"))}

    def unmerged(self):
        return self.git("diff", "--name-only", "--diff-filter=U").splitlines()

    # --- changes made at once
    def test_independent_additions_and_edits_touch_no_common_canonical_file(self):
        self.branch("a", "split", lambda: (self.change("BIH-9201", title="New in a"), self.change(title="Edited in a")))
        self.branch("b", "split", lambda: (self.change("BIH-9202", title="New in b"), self.change(SECOND, title="Edited in b")))
        changed = [set(self.git("diff", "--name-only", "split", x, "--", fs.RECORDS).splitlines()) for x in "ab"]
        self.assertFalse(changed[0] & changed[1])
        self.integrate("--merge", "a")
        titles = {i: f["title"] for i, f in self.listed().items()}
        self.assertEqual((titles["BIH-9201"], titles["BIH-9202"], titles[FIRST], titles[SECOND]),
                         ("New in a", "New in b", "Edited in a", "Edited in b"))
        self.assertEqual(list(titles), sorted(titles))
        self.integrate("--check")

    def test_same_finding_edited_twice_and_same_id_added_twice_are_conflicts(self):
        self.branch("a", "split", lambda: (self.change(title="a"), self.change("BIH-9201", title="a")))
        self.branch("b", "split", lambda: (self.change(title="b"), self.change("BIH-9201", title="b")))
        self.integrate("--merge", "a", code=1)
        self.assertEqual(self.unmerged(), [RECORD_1, f"{fs.RECORDS}/BIH-9201.json"])

    # --- a branch from before the split
    def old_branch(self):
        self.branch("old", "before", lambda: self.old_edit(BIH_9101={"title": "Old edit"}, BIH_9201={"title": "Old new"}))

    def check_old_is_in(self):
        self.assertEqual(self.finding()["title"], "Old edit")
        self.assertEqual(self.finding("BIH-9201")["title"], "Old new")
        self.assertEqual(self.finding(SECOND)["title"], "New edit")
        self.assertEqual(self.listed(), {f["id"]: f for f in fs.load(self.root)})
        self.assertEqual(self.unmerged(), [])

    def test_old_branch_merged_into_main_loses_nothing(self):
        """What the merge queue does with an open PR."""
        self.old_branch()
        self.branch("new", "split", lambda: self.change(SECOND, title="New edit"))
        self.assertIn("BIH-9101, BIH-9201", self.integrate("--merge", "old"))
        self.check_old_is_in()
        self.assertEqual(self.git("status", "--porcelain"), "")
        self.integrate("--check")

    def test_old_branch_that_merges_main_by_itself_is_stopped_until_adopted(self):
        """What a session does whose worktree has the scripts from before the split."""
        self.branch("new", "split", lambda: self.change(SECOND, title="New edit"))
        self.old_branch()
        self.git("merge", "-q", "--no-commit", "new", code=None)
        self.git("checkout", "new", "--", fs.AGGREGATE)
        self.assertIn("adopt", self.integrate(code=1))
        self.store("adopt", "HEAD")
        self.integrate()
        self.check_old_is_in()

    def test_merge_committed_without_adopting_is_noticed(self):
        self.branch("new", "split", lambda: self.change(SECOND, title="New edit"))
        self.old_branch()
        self.git("update-ref", "refs/remotes/origin/main", "new")
        self.git("merge", "-q", "--no-commit", "new", code=None)
        self.old_edit(BIH_9102={"title": "New edit"})       # findings.json settled by hand, with both sides
        self.commit("merged")
        self.store("build", "--check", code=1)
        out = self.store("build", code=1)
        self.assertIn("BIH-9101, BIH-9201", out)
        self.assertIn("HEAD^1 (merge committed)", out)
        self.store("adopt", "HEAD^1")
        self.check_old_is_in()

    def test_old_branch_in_conflict_is_left_for_the_session(self):
        self.old_branch()
        self.branch("new", "split", lambda: (self.change(title="New edit"), self.change("BIH-9201", title="Other new")))
        out = self.integrate("--merge", "old", code=1)
        self.assertEqual(self.unmerged(), [RECORD_1, f"{fs.RECORDS}/BIH-9201.json"])
        self.assertIn(RECORD_1, out)
        self.assertIn("<<<<<<<", (self.root / RECORD_1).read_text(encoding="utf8"))
        self.integrate(code=1)
        self.git("checkout", "--ours", "--", fs.RECORDS)       # settled: main's versions stay
        self.git("add", "-A")
        self.integrate()
        self.assertEqual(self.listed()[FIRST]["title"], "New edit")

    def test_old_branch_that_removed_a_finding_is_refused(self):
        def remove():
            path = self.root / fs.AGGREGATE
            path.write_text(fs.dump(json.loads(path.read_text(encoding="utf8"))[1:]), encoding="utf8")
        self.branch("old", "before", remove)
        self.git("checkout", "-q", "split")
        self.assertIn(f"{FIRST}: ", self.integrate("--merge", "old", code=1))
        self.assertTrue((self.root / RECORD_1).exists())

    # --- nothing is lost or overwritten
    def test_hand_edit_of_the_generated_file_is_refused(self):
        self.git("checkout", "-q", "split")
        self.old_edit(BIH_9101={"title": "By hand"}, BIH_9300={"title": "By hand"})
        text = (self.root / fs.AGGREGATE).read_text(encoding="utf8")
        self.assertIn("BIH-9101, BIH-9300", self.integrate(code=1))
        self.assertEqual((self.root / fs.AGGREGATE).read_text(encoding="utf8"), text)
        self.commit("by hand")
        self.git("checkout", "-q", "-b", "other", "split")
        self.assertIn("not merged", self.integrate("--merge", "HEAD@{1}", code=1))

    def test_record_edited_twice_builds_twice(self):
        self.git("checkout", "-q", "split")
        for title in ("one", "two"):
            self.change(title=title)
            self.integrate()
            self.assertEqual(self.listed()[FIRST]["title"], title)

    def test_published_id_is_neither_removed_nor_given_to_another_finding(self):
        self.git("checkout", "-q", "split")
        self.git("update-ref", "refs/remotes/origin/main", "split")
        self.assertIn("is on main", self.store("withdraw", FIRST, code=1))
        self.change(SECOND, found_in="MH-9999")
        self.assertIn("a published id keeps its finding", self.store("build", "--check", code=1))
        self.git("checkout", "--", ".")
        (self.root / RECORD_1).rename(self.root / f"{fs.RECORDS}/BIH-9400.json")
        self.change("BIH-9400")
        self.assertIn(f"{FIRST}: is on main", self.store("build", code=1))

    def test_unpublished_finding_can_be_withdrawn(self):
        self.git("checkout", "-q", "split")
        self.git("update-ref", "refs/remotes/origin/main", "split")
        self.change("BIH-9201")
        self.store("build")
        self.store("withdraw", "BIH-9201")
        self.assertNotIn("BIH-9201", self.listed())
        self.store("build", "--check")

    def test_broken_records_are_named_and_nothing_is_written(self):
        self.git("checkout", "-q", "split")
        good, listed = (self.root / RECORD_1).read_text(encoding="utf8"), (self.root / fs.AGGREGATE).read_bytes()
        cases = {'{"id": "BIH-9101",\n<<<<<<< HEAD\n': "invalid JSON", "[]\n": "one JSON object",
                 good.replace('"title"', '"titel"'): "unknown field 'titel'", good.replace(FIRST, SECOND): "named after its id",
                 good.replace('"title"', '"id": "BIH-9101", "title"'): "repeated key 'id'",
                 good.replace("\n", ""): "not in the stored format", good.replace('"norms": [', '"norms": [{"qoute": "x"}, ').replace(", ]", "]"): "unknown field 'qoute'",
                 good.replace('"BIH-9101"', "NaN"): "NaN"}
        for text, why in cases.items():
            (self.root / RECORD_1).write_text(text, encoding="utf8")
            for args in (("build",), ("build", "--check")):
                self.assertIn(why, self.store(*args, code=1))
            with self.assertRaises(fs.StoreError):
                fs.load(self.root)
        (self.root / RECORD_1).write_text(good, encoding="utf8")
        (self.root / f"{fs.RECORDS}/note.json").write_text(good, encoding="utf8")
        self.assertIn("named after its id", self.store("build", code=1))
        self.assertEqual((self.root / fs.AGGREGATE).read_bytes(), listed)

    # --- ids
    def test_reservations_never_overlap_and_see_every_branch(self):
        self.old_branch()                                                 # BIH-9201 in an old findings.json
        self.branch("new", "split", lambda: self.change("BIH-9205"))      # and BIH-9205 in a record
        self.git("checkout", "-q", "split")
        jobs = [subprocess.Popen([sys.executable, STORE, "reserve", "3", "--issue", f"MH-{n}"], cwd=self.root, text=True,
                                 stdout=subprocess.PIPE, env={**ENV, "BIH_FINDING_IDS_DIR": str(self.ids)})
                for n in range(1, 6)]
        got = [i for j in jobs for i in j.communicate()[0].split()]
        self.assertEqual(sorted(got), [f"BIH-{n}" for n in range(9206, 9221)])

    def test_claim(self):
        self.old_branch()
        self.git("checkout", "-q", "split")
        taken = {"BIH-9300": "MH-1"}
        fs.claim(self.root, taken, "BIH-9300", "MH-1")
        fs.claim(self.root, taken, "BIH-9301", "MH-2")
        self.assertEqual(taken["BIH-9301"], "MH-2")
        for fid in ("BIH-9300", "BIH-9201"):       # another issue's; on another branch
            with self.assertRaises(fs.StoreError):
                fs.claim(self.root, taken, fid, "MH-2")


class Helper(unittest.TestCase):
    """add and update on a few real findings, with the corpus and modules of this repository."""

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name) / "repo"
        (self.root / fs.RECORDS).mkdir(parents=True)
        for d in ("corpus", "BihLaw"):
            (self.root / d).symlink_to(ROOT / d)
        shutil.copy(ROOT / fs.RECORDS / "BIH-0001.json", self.root / fs.RECORDS)
        self.path = self.root / fs.RECORDS / "BIH-0001.json"
        self.new = {k: v for k, v in json.loads(self.path.read_text(encoding="utf8")).items() if k not in ("id", "lean")}
        self.new.update(status="candidate", found_in="MH-9001")
        old = os.environ.get("BIH_FINDING_IDS_DIR")
        os.environ["BIH_FINDING_IDS_DIR"] = str(Path(tmp.name) / "ids")
        self.addCleanup(lambda: os.environ.pop("BIH_FINDING_IDS_DIR") if old is None
                        else os.environ.update(BIH_FINDING_IDS_DIR=old))
        subprocess.run(["git", "init", "-q"], cwd=self.root, check=True)

    def test_add(self):
        self.assertEqual(fs.add(self.root, [self.new, {**self.new, "id": "BIH-0007"}, self.new]),
                         ["BIH-0008", "BIH-0007", "BIH-0009"])
        self.assertEqual(fs.build(self.root), 0)
        before = self.path.read_bytes()
        bad = {**self.new, "norms": [{**self.new["norms"][0], "quote": "nije u zakonu"}, *self.new["norms"][1:]]}
        for value, why in ((bad, "not verbatim"), ({**self.new, "id": "BIH-0001"}, "never overwritten"),
                           ({**self.new, "kind": "x"}, "kind must be"), ({**self.new, "note": "x"}, "unknown field"),
                           ([self.new, {**self.new, "found_in": ""}], "found_in"),
                           ([{**self.new, "id": "BIH-0020"}] * 2, "given twice")):
            with self.assertRaisesRegex(fs.StoreError, why):
                fs.add(self.root, value)
        self.assertEqual(len(list(self.path.parent.iterdir())), 4)
        self.assertEqual(self.path.read_bytes(), before)

    def test_update(self):
        old = json.loads(self.path.read_text(encoding="utf8"))
        self.assertEqual(fs.update(self.root, "BIH-0001", {"severity": "low", "lean": {"cross_check": {"issue": "MH-9"}}}),
                         ["lean", "severity"])
        old["severity"], old["lean"]["cross_check"]["issue"] = "low", "MH-9"
        self.assertEqual(self.path.read_text(encoding="utf8"), fs.dump(old))
        for patch, why in (({"id": "BIH-0002"}, "cannot be changed"), ({"found_in": "MH-1"}, "cannot be changed"),
                           ({"title": None}, "missing title"), ({"lean": None}, "certified finding needs"), ([], "JSON object")):
            with self.assertRaisesRegex(fs.StoreError, why):
                fs.update(self.root, "BIH-0001", patch)
        self.assertEqual(self.path.read_text(encoding="utf8"), fs.dump(old))
        with self.assertRaisesRegex(fs.StoreError, "no such finding"):
            fs.update(self.root, "BIH-0002", {})


class Published(unittest.TestCase):
    def test_the_list_holds_every_record_once_in_the_old_format(self):
        findings = fs.load(ROOT)
        ids = [f["id"] for f in findings]
        self.assertEqual(ids, sorted(set(ids)))
        self.assertEqual(ids, sorted(p.stem for p in (ROOT / fs.RECORDS).iterdir()))
        self.assertEqual((ROOT / fs.AGGREGATE).read_bytes(),
                         (json.dumps(findings, ensure_ascii=False, indent=2) + "\n").encode("utf8"))


if __name__ == "__main__":
    unittest.main()
