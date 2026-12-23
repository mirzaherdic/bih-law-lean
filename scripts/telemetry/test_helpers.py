"""The MH-639 helpers: paged act readers in show.py, persisted outputs and routing in sessions.py.

  python3 -m unittest discover -s scripts/telemetry
"""
import io
import json
import sys
import tempfile
import unittest
from contextlib import redirect_stdout
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "scripts/telemetry"))

import sessions  # noqa: E402
import show  # noqa: E402


def run_show(*args):
    buf = io.StringIO()
    with redirect_stdout(buf):
        code = show.main(list(args))
    return code, buf.getvalue()


class ShowActs(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.act = Path(self.tmp.name) / "corpus/x/act"
        self.act.mkdir(parents=True)
        rows = [{"article": "preambula", "paragraphs": ["Na osnovu člana 1."]}]
        rows += [{"article": f"čl. {i}", "heading": f"Naslov {i}", "paragraphs": [f"({j}) Tekst {i}.{j} " + "x" * 100
                                                                               for j in (1, 2)]}
                 for i in range(1, 41)]
        rows.append({"article": "Prilog 1", "paragraphs": ["Otkaz ugovora."]})
        (self.act / "articles.jsonl").write_text("\n".join(json.dumps(r, ensure_ascii=False) for r in rows) + "\n",
                                                 encoding="utf8")

    def tearDown(self):
        self.tmp.cleanup()

    def test_entries_in_the_order_given(self):
        code, out = run_show("articles", str(self.act), "3", "čl. 1", "Prilog 1")
        self.assertEqual(code, 0)
        heads = [line for line in out.splitlines() if line.startswith("== ")]
        self.assertEqual(heads, ["== čl. 3  (Naslov 3)", "== čl. 1  (Naslov 1)", "== Prilog 1"])
        self.assertIn("[2] (2) Tekst 3.2", out)

    def test_range_and_paging_never_cut_an_entry(self):
        code, out = run_show("articles", str(self.act), "--from", "2", "--to", "30", "--max-chars", "1000")
        self.assertEqual(code, 0)
        self.assertLessEqual(len(out.split("… ")[0]), 1000)
        last = [line for line in out.splitlines() if line.startswith("== ")][-1].split()[2]
        self.assertIn(f"[2] (2) Tekst {last}.2", out)              # the last entry printed is whole
        self.assertIn(f"--from 'čl. {int(last) + 1}' --to 'čl. 30'", out.splitlines()[-1])
        code, out = run_show("articles", str(self.act), "--from", "38")
        self.assertEqual([line for line in out.splitlines() if line.startswith("== ")],
                         ["== čl. 38  (Naslov 38)", "== čl. 39  (Naslov 39)", "== čl. 40  (Naslov 40)", "== Prilog 1"])

    def test_pages_count_bytes(self):
        # The CLI's inline limit is in bytes: a Cyrillic page of as many characters is almost twice as long.
        act = Path(self.tmp.name) / "corpus/x/cyr"
        act.mkdir()
        (act / "articles.jsonl").write_text("\n".join(json.dumps(
            {"article": f"čl. {i}", "part": "I ДИО" if i < 100 else "II ДИО", "heading": "Наслов",
             "paragraphs": ["закон " * 60]}, ensure_ascii=False) for i in range(1, 201)) + "\n", encoding="utf8")
        code, out = run_show("articles", str(act))
        self.assertLess(len(out.encode("utf8")), 28000)
        self.assertIn("next page:", out.splitlines()[-1])
        code, out = run_show("toc", str(act))              # each part once, above its entries
        self.assertEqual([line for line in out.splitlines() if line.startswith("# ")], ["# I ДИО", "# II ДИО"])
        self.assertEqual(len(out.splitlines()), 202)

    def test_missing_entry_fails(self):
        self.assertEqual(run_show("articles", str(self.act), "99")[0], 1)
        self.assertEqual(run_show("articles", str(self.act), "--from", "99")[0], 1)

    def test_toc_and_search(self):
        code, out = run_show("toc", str(self.act))
        self.assertEqual(len(out.splitlines()), 42)
        self.assertRegex(out.splitlines()[1], r"^čl\. 1\s+2 ¶\s+\d+ ch  Naslov 1$")
        code, out = run_show("search", "otkaz", str(self.act))
        self.assertEqual(code, 0)
        self.assertTrue(out.strip().endswith("Prilog 1 [1] Otkaz ugovora."))
        self.assertEqual(run_show("search", "otkaz", str(self.act), "--case")[0], 1)
        code, out = run_show("search", r"Tekst \d+\.1", str(self.act), "--max-chars", "500")
        self.assertIn("of 40 matches not shown", out.splitlines()[-1])


class Persisted(unittest.TestCase):
    def test_counts_saved_outputs_and_their_read_back(self):
        with tempfile.TemporaryDirectory() as tmp:
            log = Path(tmp) / "MH-2-2026-12-20T07-04-54-061Z-claude.jsonl"
            saved = "/home/x/.claude/projects/p/s/tool-results/b1.txt"
            lines = [
                {"type": "assistant", "message": {"content": [{"type": "tool_use", "id": "t1", "name": "Bash",
                 "input": {"command": "python3 -c \"import json; open('corpus/a/b/articles.jsonl')\""}}]}},
                {"type": "user", "message": {"content": [{"type": "tool_result", "tool_use_id": "t1", "content":
                 f"<persisted-output>\nOutput too large (40.5KB). Full output saved to: {saved}\n\nPreview"}]}},
                {"type": "assistant", "message": {"content": [{"type": "tool_use", "id": "t2", "name": "Read",
                 "input": {"file_path": saved}}]}},
                {"type": "user", "message": {"content": [{"type": "tool_result", "tool_use_id": "t2",
                                                          "content": "y" * 500}]}},
            ]
            log.write_text("\n".join(json.dumps(x) for x in lines) + "\n", encoding="utf8")
            row = sessions.read_log(log, None)
        self.assertEqual(row["persisted"], [["ad-hoc: articles.jsonl", 1, 40.5, 1, 500]])

    def test_since_takes_a_time(self):
        self.assertEqual(sessions.since_key("2026-12-19"), "2026-12-19")
        self.assertEqual(sessions.since_key("2026-12-19T09:02+01:00"), "2026-12-19T08:02")
        self.assertEqual(sessions.since_key("2026-12-19T08:02Z"), "2026-12-19T08:02")
        self.assertEqual(sessions.log_key("2026-12-19T08-04-54-061Z"), "2026-12-19T08:04:54")


class Routing(unittest.TestCase):
    def test_blind_order(self):
        ev = lambda name, **inp: (name, inp)
        events = [
            ev("Bash", command="git log --oneline -- BihLaw/Findings/Bih0001.lean; ls BihLaw/Findings"),
            ev("Bash", command="cat > plan.md <<'EOF'\nDo not open Bih0001.lean before the commit.\nEOF"),
            ev("Bash", command="python3 scripts/show.py finding BIH-0001 --blind"),
            ev("Write", file_path="BihLaw/Findings/Bih0001CrossCheck.lean", content="…"),
            ev("Bash", command="git add -A && git commit -m 'MH-9: blind module, Bih0001.lean unopened' "
                               "&& cat BihLaw/Findings/Bih0001.lean"),
            ev("Read", file_path="BihLaw/Findings/Bih0001.lean"),
        ]
        self.assertEqual(sessions.blind_order("0001", events),
                         {"first_module": 0, "may_show": 0, "committed": True})
        early = [ev("Read", file_path="BihLaw/Findings/Bih0001.lean"),
                 ev("Bash", command="grep -c x FINDINGS.md")] + events
        self.assertEqual(sessions.blind_order("0001", early),
                         {"first_module": 1, "may_show": 1, "committed": True})
        names = [ev("Bash", command="grep -ln 1991 BihLaw/Findings/*.lean | grep -v 'x\\|Bih0001.lean' | head"),
                 ev("Bash", command="grep -ln 1991 BihLaw/Findings/Bih0001.lean")]
        self.assertEqual(sessions.blind_order("0001", names + events)["first_module"], 0)   # names only
        shows = [ev("Bash", command="grep -v '^$' BihLaw/Findings/Bih0001.lean"),
                 ev("Bash", command="grep -n theorem BihLaw/Findings/Bih0001.lean")]
        self.assertEqual(sessions.blind_order("0001", shows + events)["first_module"], 2)

    def test_module_coverage(self):
        lines = [x.strip() for x in (ROOT / "docs/method/corpus-work.md").read_text(encoding="utf8").splitlines()
                 if x.strip()]
        self.assertEqual(sessions.coverage(set(lines), "corpus-work.md"), "full")
        self.assertRegex(sessions.coverage(set(lines[:len(lines) // 2]), "corpus-work.md"), r"^part \d+%$")
        self.assertEqual(sessions.coverage(set(), "corpus-work.md"), "-")
        self.assertEqual(sessions.NUMBERED_RE.sub("", "    12\t- a rule"), "- a rule")


if __name__ == "__main__":
    unittest.main()
