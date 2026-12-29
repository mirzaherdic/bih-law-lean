"""corpus/SOURCES.md holds the general part (licence, the sections per legal order, gaps); the records of the sources
of particular acts (the sections per ingest issue) moved, unchanged, to corpus/sources/<jurisdiction>.md, with the
blocks of a sweep that concern several legal orders in corpus/sources/several.md (MH-642).

  python3 -m unittest discover -s scripts/telemetry

`corpus_sources_blocks.json` has one entry per block of corpus/SOURCES.md before the split (origin/main ecbb4b02):
its kind (`heading`, `para`: a paragraph, top-level list item or code fence, `thead`: a table's header and separator
lines, `row`: one table row), its opening words, the SHA-256 of its text and the files of `corpus/` that hold it now.
A paragraph or row is in exactly one file, word for word; a heading or table header of a section split by legal order
is repeated in each file that holds part of the section.

Sessions after the split add the source records of their acts as new sections ("## <title> (MH-…)") at the end of
corpus/sources/<jurisdiction>.md and name them in the index, corpus/sources/README.md (docs/method/corpus-work.md,
MH-653; moved there from the end of corpus/SOURCES.md by MH-768):
a section whose heading the fixture does not hold is new, its blocks are not checked against the fixture, and its
index row must name exactly the files that hold it.
"""
import hashlib
import json
import re
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
from split_doc import PARTS  # noqa: E402

CORPUS = ROOT / "corpus"
FIXTURE = json.loads((Path(__file__).parent / "corpus_sources_blocks.json").read_text(encoding="utf8"))
SOURCES_MAX_CHARS = 55_000   # one Read call (about 25k tokens; MH-642 read the 52.9k-character file in one call)
POINTER_HEADING = "## Source records of particular acts"   # last section of SOURCES.md: one paragraph naming INDEX
INDEX = "sources/README.md"
INDEX_HEADING = "# Source records of particular acts (index)"
CANTON_INDEX = "sources/README--cantons.md"   # the sections held only by files of cantons (MH-3011)
CANTON_INDEX_HEADING = "# Source records of particular acts: cantons (index)"
INDEXES = (INDEX, CANTON_INDEX)
INDEX_ROW = re.compile(r"\| (.+?) \| ([a-z0-9-]+(?:, [a-z0-9-]+)*) \|")   # digits: `canton-10` (MH-229)
RECORDS = ("para", "row")


def units(text: str) -> list[tuple[str, str]]:
    """(kind, text) for each heading, paragraph, top-level list item, code fence, table header and table row."""
    out, cur, fence = [], [], False
    lines = text.split("\n")

    def flush():
        if cur:
            out.append(("para", "\n".join(cur).rstrip()))
        cur.clear()

    i = 0
    while i < len(lines):
        line = lines[i]
        if fence:
            cur.append(line)
            fence = not line.startswith("```")
            if not fence:
                flush()
        elif line.startswith("|"):
            flush()
            if i + 1 < len(lines) and lines[i + 1].startswith("|--") and (i == 0 or not lines[i - 1].startswith("|")):
                out.append(("thead", line.rstrip() + "\n" + lines[i + 1].rstrip()))
                i += 1
            else:
                out.append(("row", line.rstrip()))
        else:
            if not line.strip() or line.startswith(("- ", "#", "```")):
                flush()
            if line.startswith("#"):
                out.append(("heading", line.rstrip()))
            elif line.strip():
                cur.append(line)
                fence = line.startswith("```")
        i += 1
    flush()
    return out


def sha(text: str) -> str:
    return hashlib.sha256(text.encode("utf8")).hexdigest()


def new_files() -> dict[str, str]:
    paths = [CORPUS / "SOURCES.md", *sorted(CORPUS.glob("SOURCES--*.md")), *sorted((CORPUS / "sources").glob("*.md"))]
    return {str(p.relative_to(CORPUS)): p.read_text(encoding="utf8") for p in paths}


def moved_sections() -> dict[str, list[str]]:
    """Heading text of each moved section -> the files that hold it (from the fixture)."""
    return {e["lead"][3:]: e["files"] for e in FIXTURE
            if e["kind"] == "heading" and e["lead"].startswith("## ") and not e["files"][0].startswith("SOURCES")}


class CorpusSourcesSplit(unittest.TestCase):
    def setUp(self):
        self.files = new_files()
        self.units = {name: units(text) for name, text in self.files.items()}
        self.where = {}   # (kind, sha) -> files, once per occurrence
        for name, us in self.units.items():
            for kind, text in us:
                self.where.setdefault((kind, sha(text)), []).append(name)

    def test_every_old_record_is_in_its_file_word_for_word_and_only_there(self):
        for entry in FIXTURE:
            if entry["kind"] in RECORDS:
                self.assertEqual(self.where.get((entry["kind"], entry["sha256"]), []), entry["files"], entry["lead"])

    def test_headings_and_table_headers_are_in_each_file_of_their_section(self):
        for entry in FIXTURE:
            if entry["kind"] not in RECORDS:
                holders = self.where.get((entry["kind"], entry["sha256"]), [])
                self.assertTrue(entry["files"], entry["lead"])
                for name in entry["files"]:
                    self.assertIn(name, holders, entry["lead"])

    def test_sources_holds_the_general_part_only_and_fits_one_read(self):
        text = self.files["SOURCES.md"]
        self.assertLessEqual(len(text), SOURCES_MAX_CHARS)
        here = {(k, sha(t)) for k, t in self.units["SOURCES.md"]}
        for entry in FIXTURE:
            if entry["files"] == ["SOURCES.md"]:
                self.assertIn((entry["kind"], entry["sha256"]), here, entry["lead"])
            elif entry["kind"] in RECORDS or entry["kind"] == "heading":
                self.assertNotIn((entry["kind"], entry["sha256"]), here, entry["lead"])

    def test_nothing_but_moved_blocks_in_the_new_files(self):
        allowed = {}
        for entry in FIXTURE:
            for name in entry["files"]:
                allowed.setdefault(name, set()).add((entry["kind"], entry["sha256"]))
        for name, us in self.units.items():
            if name in INDEXES:
                continue   # test_index_file_holds_the_index_only
            if name == "SOURCES.md":
                at = us.index(("heading", POINTER_HEADING))
                self.assertEqual([k for k, _ in us[at + 1:]], ["para"], f"index rows go to corpus/{INDEX}")
                self.assertIn(f"corpus/{INDEX}", us[at + 1][1])
                us = us[:at]
            else:
                self.assertEqual(us[0][0], "heading", name)
                self.assertEqual(us[1][0], "para", name)   # the file's opening: what it holds and where to look
                us = us[2:]
            us = [u for u in us if not u[1].startswith(PARTS)]   # the list of a split file's parts (scripts/split_doc.py)
            moved = {e["sha256"] for e in FIXTURE if e["kind"] == "heading"}
            in_new_section = False
            for kind, text in us:
                if kind == "heading" and text.startswith("## "):
                    in_new_section = sha(text) not in moved
                    if in_new_section:
                        self.assertNotEqual(name, "SOURCES.md", f"new section in the general part: {text}")
                        continue
                if in_new_section:
                    continue
                self.assertIn((kind, sha(text)), allowed.get(name, set()), f"{name}: {text[:80]}")

    def test_index_files_hold_the_index_only(self):
        for index, heading in ((INDEX, INDEX_HEADING), (CANTON_INDEX, CANTON_INDEX_HEADING)):
            us = self.units[index]
            self.assertEqual(us[0], ("heading", heading))
            self.assertEqual([k for k, _ in us[1:3]], ["para", "thead"])
            for kind, text in us[3:]:
                self.assertEqual(kind, "row", text[:80])
                m = INDEX_ROW.fullmatch(text)
                self.assertIsNotNone(m, text)
                files = m.group(2).split(", ")
                self.assertEqual(all(f.startswith("canton-") for f in files), index == CANTON_INDEX, text)

    def test_index_names_every_moved_section_and_its_files(self):
        rows = {}
        for line in (self.files[INDEX] + self.files[CANTON_INDEX]).splitlines():
            m = INDEX_ROW.fullmatch(line)
            if m:
                rows.setdefault(m.group(1), []).append(m.group(2).split(", "))
        sections = moved_sections()
        for heading in set(rows) - set(sections):   # sections added after the split
            self.assertEqual(len(rows[heading]), 1, heading)
            holders = {name for name, us in self.units.items() if ("heading", "## " + heading) in us}
            self.assertEqual({f"sources/{f}.md" for f in rows[heading][0]}, holders, heading)
        self.assertLessEqual(set(sections), set(rows))
        moved = {e["sha256"] for e in FIXTURE if e["kind"] == "heading"}
        for name, us in self.units.items():
            if not name.startswith("SOURCES") and name not in INDEXES:
                for kind, text in us[2:]:
                    if kind == "heading" and text.startswith("## ") and sha(text) not in moved:
                        self.assertIn(text[3:], rows, f"{name}: section not in the index: {text}")
        for heading, files in sections.items():
            self.assertEqual(len(rows[heading]), 1, heading)
            self.assertEqual({f"sources/{f}.md" for f in rows[heading][0]}, set(files), heading)
        listed = {f for found in rows.values() for f in found[0]}
        self.assertEqual({f"sources/{f}.md" for f in listed}, {n for n in self.files if n.startswith("sources/") and n not in INDEXES})

    def test_sources_files_are_named_by_legal_order(self):
        # A legal order is a directory of corpus/, or a canton that SOURCES.md's canton table names ("(`canton-…`)"):
        # a search that found no act to ingest is still recorded under its legal order (MH-186).
        cantons = set(re.findall(r"\(`(canton-[a-z0-9-]+)`\)", self.files["SOURCES.md"]))
        for name in self.files:
            if name.startswith("sources/") and name not in INDEXES:
                stem = Path(name).stem.split("--")[0]   # a part is named after its file: `fbih--finance`
                self.assertTrue((CORPUS / stem).is_dir() or stem in cantons or stem == "several", name)

    def test_references_name_existing_files_and_no_moved_section_is_cited_in_sources_md(self):
        tracked = subprocess.run(["git", "ls-files"], cwd=ROOT, capture_output=True, text=True, check=True).stdout.split()
        sections = moved_sections()
        cite = re.compile(r"(?<![\w/])(?:corpus/)?SOURCES\.md`?[,;]?\s*(?:\(|\")?['\"]([^'\"\n]{8,120})['\"]")
        for rel in tracked:
            if rel.startswith(("findings/", "FINDINGS.md", "docs/progress.md", "BihLaw/", "documentation/ledger/")):
                continue   # records of earlier sessions, left as written
            if not rel.endswith((".md", ".py", ".json")) or rel.endswith("corpus_sources_blocks.json"):
                continue
            path = ROOT / rel
            if not path.exists():
                continue
            text = path.read_text(encoding="utf8")
            for name in re.findall(r"corpus/(sources/[A-Za-z0-9-]+\.md)", text):
                self.assertTrue((CORPUS / name).exists(), f"{rel}: corpus/{name}")
            for m in cite.finditer(text):
                name = m.group(1).split(" (")[0]   # a section is cited with or without its issue numbers
                self.assertFalse(any(h.split(" (")[0] == name for h in sections), f"{rel}: {m.group(0)}")


if __name__ == "__main__":
    unittest.main()
