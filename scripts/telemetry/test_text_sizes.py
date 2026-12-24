"""Splitting a long Markdown file loses no word, and the size limits hold (scripts/split_doc.py, scripts/text_sizes.py).

  python3 -m unittest discover -s scripts/telemetry
"""
import contextlib
import io
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "scripts"))

import split_doc  # noqa: E402
import text_sizes  # noqa: E402

SECTIONS = ("# Notes\n\nOpening.\n\n## Tax law (MH-1)\n\n- a\n- b\n\n```\n## not a heading\n```\n\n"
            "## Labour law (MH-2)\n\n### Pay\n\nx\n\n### Leave\n\ny\n")
ITEMS = "# Conventions\n\nOpening.\n\n- Schools (MH-1) use\n  two lines\n  - nested\n- Police (MH-2)\n"


class Split(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.file = self.root / "notes.md"

    def split(self, text, *args, **kw):
        self.file.write_text(text, encoding="utf8")
        moved = split_doc.split(self.file, *args, root=self.root, **kw)
        return moved, self.file.read_text(encoding="utf8"), (self.root / f"notes--{args[0]}.md").read_text(encoding="utf8")

    def test_a_section_moves_word_for_word_and_the_file_names_its_part(self):
        moved, rest, part = self.split(SECTIONS, "tax", "taxes", ["Tax law"])
        self.assertEqual(moved, ["## Tax law (MH-1)"])
        self.assertIn("## Tax law (MH-1)\n\n- a\n- b\n\n```\n## not a heading\n```\n", part)
        self.assertNotIn("Tax law", rest)
        self.assertIn("## Labour law (MH-2)", rest)
        self.assertIn("`notes--tax.md`: taxes.", rest)
        self.assertIn("Part of `notes.md`", part)

    def test_list_items_and_subsections(self):
        _, rest, part = self.split(ITEMS, "schools", "schools", ["Schools"])
        self.assertIn("- Schools (MH-1) use\n  two lines\n  - nested\n", part)
        self.assertIn("- Police (MH-2)", rest)
        _, rest, part = self.split(SECTIONS, "pay", "pay", ["^### Pay"], level=3)
        self.assertIn("## Labour law (MH-2)\n\n### Pay\n\nx\n", part)
        self.assertIn("## Labour law (MH-2)\n\n### Leave", rest)

    def test_a_second_move_adds_to_the_part_and_lists_it_once(self):
        self.split(ITEMS + "- Fire (MH-3)\n", "x", "both", ["Schools"])
        split_doc.split(self.file, "x", "", ["Fire"], root=self.root)
        part = (self.root / "notes--x.md").read_text(encoding="utf8")
        self.assertLess(part.index("Schools"), part.index("Fire"))
        self.assertEqual(self.file.read_text(encoding="utf8").count("`notes--x.md`"), 1)

    def test_nothing_is_written_when_refused(self):
        for args in (("tax", "t", ["no such"]), ("tax", "t", ["law"]), ("Tax", "t", ["Tax"]), ("tax", "", ["Tax"])):
            self.file.write_text(SECTIONS, encoding="utf8")
            with self.assertRaises(ValueError):
                split_doc.split(self.file, *args, root=self.root)
            self.assertEqual(self.file.read_text(encoding="utf8"), SECTIONS)
            self.assertEqual([p.name for p in self.root.iterdir()], ["notes.md"])


class Sizes(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.write("mine.md", text_sizes.SPLIT_AT)
        self.write("old.md", text_sizes.SPLIT_AT + 1)
        self.write("FINDINGS.md", text_sizes.MAX_CHARS * 2)
        for args in (["init", "-q", "-b", "main"], ["add", "-A"], ["commit", "-q", "-m", "x"], ["branch", "origin/main"]):
            subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@example.invalid", *args], cwd=self.root, check=True)

    def write(self, name, n):
        (self.root / name).write_text("č" * n, encoding="utf8")

    def run_with(self, *args):
        out = io.StringIO()
        with contextlib.redirect_stdout(out):
            code = text_sizes.main(list(args), self.root)
        return code, out.getvalue()

    def test_a_session_answers_only_for_the_files_it_changed(self):
        self.assertEqual(self.run_with("--changed")[0], 0)
        self.write("mine.md", text_sizes.SPLIT_AT + 1)
        code, out = self.run_with("--changed")
        self.assertEqual(code, 1)
        self.assertIn("mine.md", out)
        self.assertNotIn("old.md", out)
        self.assertEqual(self.run_with("--check")[0], 0)

    def test_the_hard_limit_counts_new_files_and_leaves_out_exempt_ones(self):
        self.write("new.md", text_sizes.MAX_CHARS + 1)
        code, out = self.run_with("--check")
        self.assertEqual(code, 1)
        self.assertIn("new.md", out)
        self.assertNotIn("FINDINGS.md", out)

    def test_no_file_the_deliver_skill_has_sessions_read_is_exempt(self):
        for path in ("corpus/README.md", "corpus/SOURCES.md", "corpus/INDEX.md", "corpus/notes/fbih.md", "docs/method.md",
                     "corpus/sources/fbih--finance.md", "corpus/conventions/education.md", "docs/method/findings.md",
                     "docs/roadmap.md", ".claude/skills/deliver-issue/SKILL.md", "documentation/bulk/README.md"):
            self.assertFalse(text_sizes.exempt(path), path)


if __name__ == "__main__":
    unittest.main()
