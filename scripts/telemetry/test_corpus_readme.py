"""corpus/README.md holds the general rules; the conventions for kinds of act and the notes on single acts moved,
unchanged, to corpus/conventions/ and corpus/notes/ (MH-638).

  python3 -m unittest discover -s scripts/telemetry

`corpus_readme_blocks.json` has one entry per block (paragraph, top-level list item, heading, code fence) of
corpus/README.md before the split (origin/main dfcf5107, with the block MH-161 added in 8095e792): its opening words,
the SHA-256 of its text and the file of `corpus/` that holds it now. The test finds every block, word for word, in that file and nowhere else.
"""
import hashlib
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
CORPUS = ROOT / "corpus"
FIXTURE = json.loads((Path(__file__).parent / "corpus_readme_blocks.json").read_text(encoding="utf8"))
README_MAX_CHARS = 50_000   # one Read call (about 25k tokens at 2.4 characters per token) with room to grow
SHARED_LEADS = {"Dates that stay unknown (MH-358):"}   # the lead line of a list split between two legal orders
# The pointers MH-638 added to general rules that name an act as their example; the test compares the rules without them.
POINTERS = ["; its notes: `corpus/notes/rs.md`", "; its norm conventions: `corpus/conventions/education.md`",
            # MH-642 added the per-act source records to the layout block
            "\n  sources/<jurisdiction>.md       where single acts' texts came from, one section per ingest issue (MH-642)",
            # MH-768 moved their index to a file of its own
            "\n  sources/README.md               index of those sections: one row per section, added by the ingest issue (MH-768)"]


def blocks(text: str) -> list[str]:
    """Paragraphs, top-level list items, headings and code fences of a markdown file, each without trailing space."""
    out, cur, fence = [], [], False
    for line in text.split("\n"):
        if fence:
            cur.append(line)
            fence = not line.startswith("```")
            continue
        if not line.strip() or line.startswith(("- ", "#", "```")):
            if cur:
                out.append("\n".join(cur).rstrip())
            cur = []
        if line.startswith("#"):
            out.append(line.rstrip())
        elif line.strip():
            cur.append(line)
            fence = line.startswith("```")
    if cur:
        out.append("\n".join(cur).rstrip())
    return out


def sha(text: str) -> str:
    return hashlib.sha256(text.encode("utf8")).hexdigest()


def new_files() -> dict[str, str]:
    paths = [CORPUS / "README.md", *sorted((CORPUS / "conventions").glob("*.md")), *sorted((CORPUS / "notes").glob("*.md"))]
    return {str(p.relative_to(CORPUS)): p.read_text(encoding="utf8") for p in paths}


class CorpusReadmeSplit(unittest.TestCase):
    def setUp(self):
        self.files = new_files()
        self.where = {}
        for name, text in self.files.items():
            for block in blocks(text):
                for pointer in POINTERS:
                    block = block.replace(pointer, "")
                self.where.setdefault(sha(block), []).append(name)

    def test_every_old_block_is_in_its_file_word_for_word_and_only_there(self):
        for entry in FIXTURE:
            holders = self.where.get(entry["sha256"], [])
            if entry["lead"] in SHARED_LEADS:
                self.assertIn(entry["file"], holders, entry["lead"])
            else:
                self.assertEqual(holders, [entry["file"]], entry["lead"])

    def test_each_pointer_is_in_the_readme_once(self):
        for pointer in POINTERS:
            self.assertEqual(self.files["README.md"].count(pointer), 1, pointer)

    def test_old_headings_stay_in_the_readme(self):
        for entry in FIXTURE:
            if entry["lead"].startswith("#"):
                self.assertEqual(entry["file"], "README.md", entry["lead"])

    def test_readme_holds_general_rules_only_and_fits_one_read(self):
        readme = self.files["README.md"]
        self.assertLessEqual(len(readme), README_MAX_CHARS)
        moved = {e["sha256"] for e in FIXTURE if e["file"] != "README.md"}
        self.assertFalse(moved & {h for h, names in self.where.items() if "README.md" in names})

    def test_readme_index_names_every_moved_block_and_file(self):
        readme = self.files["README.md"]
        index = readme[readme.index("## Conventions for kinds of act and notes on single acts"):]
        listed = set(re.findall(r"`((?:conventions|notes)/[a-z0-9-]+\.md)`", index))   # digits: notes/canton-10.md (MH-229)
        self.assertEqual(listed, {n for n in self.files if n != "README.md"})
        for entry in FIXTURE:
            if entry["file"] != "README.md" and entry["lead"] not in SHARED_LEADS:
                row = [line for line in index.splitlines() if line.startswith("| " + entry["lead"][:60])]
                self.assertEqual(len(row), 1, entry["lead"])
                self.assertIn(f"`{entry['file']}`", row[0], entry["lead"])

    def test_notes_name_existing_acts(self):
        for name, text in self.files.items():
            if name.startswith("notes/"):
                jurisdiction = Path(name).stem
                self.assertTrue((CORPUS / jurisdiction).is_dir(), name)
                for line in text.splitlines():
                    if line.startswith("Acts: "):
                        for act in re.findall(r"`([^`]+)`", line):
                            self.assertTrue(act.startswith(jurisdiction + "/"), act)
                            self.assertTrue((CORPUS / act / "meta.json").exists(), act)

    def test_no_reference_to_a_missing_conventions_or_notes_file(self):
        paths = [ROOT / "CLAUDE.md", ROOT / ".claude/skills/deliver-issue/SKILL.md", *(ROOT / "docs").rglob("*.md"),
                 *self_and_corpus_docs(), *(ROOT / "scripts").rglob("*.py"), ROOT / "documentation/telemetry/README.md"]
        for path in paths:
            for name in re.findall(r"corpus/((?:conventions|notes)/[A-Za-z0-9-]+\.md)", path.read_text(encoding="utf8")):
                self.assertTrue((CORPUS / name).exists(), f"{path}: corpus/{name}")


def self_and_corpus_docs() -> list[Path]:
    return [CORPUS / "README.md", CORPUS / "INDEX.md", CORPUS / "MAINTENANCE.md",
            *(CORPUS / "conventions").glob("*.md"), *(CORPUS / "notes").glob("*.md")]


if __name__ == "__main__":
    unittest.main()
