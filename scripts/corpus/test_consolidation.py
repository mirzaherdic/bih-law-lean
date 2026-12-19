"""Every act whose text is taken as consolidated by its source says by whom and whether officially (MH-673).

`meta.json` `"consolidated": true` only says that the project did not apply the amendments itself. The record
`consolidation` says what the text is, so that no packet or report calls an unofficial consolidation official
(corpus/README.md, "consolidation"):

    "consolidation": {"status": "official" | "unofficial" | "not_stated" | "as_published",
                      "by": "<who established or published the text>", "by_bs": "<the same in Bosnian>",
                      "label": "<the source's own title words, verbatim, where it labels itself>",
                      "evidence": "<the words of the act's notes that show the status, verbatim>"}
"""
import json
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent.parent
STATUSES = {"official", "unofficial", "not_stated", "as_published"}
UNOFFICIAL_WORDS = re.compile(r"neslužben|unofficial|tehnički prečišćen", re.I)


def problems(meta: dict) -> list[str]:
    """What is wrong with one act's `consolidation` record (empty when nothing is)."""
    c = meta.get("consolidation")
    if not meta.get("consolidated"):
        return ["'consolidation' on an act that is not consolidated"] if c is not None else []
    if not isinstance(c, dict):
        return ["consolidated act without a 'consolidation' record"]
    out = []
    if c.get("status") not in STATUSES:
        out.append(f"status {c.get('status')!r} is not one of {sorted(STATUSES)}")
    for key in ("by", "by_bs", "evidence"):
        if not (isinstance(c.get(key), str) and c[key].strip()):
            out.append(f"'{key}' missing")
    unknown = set(c) - {"status", "by", "by_bs", "label", "evidence"}
    if unknown:
        out.append(f"unknown keys {sorted(unknown)}")
    notes = "\n".join(meta.get("notes") or [])
    for key in ("label", "evidence"):
        if isinstance(c.get(key), str) and c[key] not in notes:
            out.append(f"'{key}' is not verbatim in the act's notes: {c[key]!r}")
    if c.get("status") != "unofficial" and UNOFFICIAL_WORDS.search(c.get("label", "")):
        out.append(f"the source labels the text unofficial ({c['label']!r}) but status is {c.get('status')!r}")
    if c.get("status") == "as_published" and "," in str(meta.get("gazette", "")):
        out.append("status 'as_published' but the gazette lists several issues")
    return out


class Fixtures(unittest.TestCase):
    GOOD = {"consolidated": True, "gazette": "Službeni glasnik BiH 29/02, 12/04",
            "notes": ["Text: 'Neslužbeni prečišćeni tekst (2016.)'. Its footnote says it is for internal use."],
            "consolidation": {"status": "unofficial", "by": "Parliamentary Assembly of BiH",
                              "by_bs": "Parlamentarna skupština BiH", "label": "Neslužbeni prečišćeni tekst (2016.)",
                              "evidence": "Its footnote says it is for internal use"}}

    def test_good(self):
        self.assertEqual(problems(self.GOOD), [])

    def test_missing_record(self):
        meta = dict(self.GOOD)
        del meta["consolidation"]
        self.assertEqual(len(problems(meta)), 1)

    def test_unofficial_label_cannot_be_official(self):
        meta = json.loads(json.dumps(self.GOOD))
        meta["consolidation"]["status"] = "official"
        self.assertEqual(len(problems(meta)), 1)

    def test_evidence_must_be_in_notes(self):
        meta = json.loads(json.dumps(self.GOOD))
        meta["consolidation"]["evidence"] = "an official consolidated text"
        self.assertEqual(len(problems(meta)), 1)

    def test_as_published_needs_one_issue(self):
        meta = json.loads(json.dumps(self.GOOD))
        meta["consolidation"].update(status="as_published", label="")
        self.assertEqual(len(problems(meta)), 1)

    def test_not_consolidated_has_no_record(self):
        meta = json.loads(json.dumps(self.GOOD))
        meta["consolidated"] = False
        self.assertEqual(len(problems(meta)), 1)


class Corpus(unittest.TestCase):
    def test_every_act(self):
        bad = {}
        for path in sorted((ROOT / "corpus").glob("*/*/meta.json")):
            p = problems(json.loads(path.read_text(encoding="utf8")))
            if p:
                bad[path.parent.relative_to(ROOT).as_posix()] = p
        self.assertEqual(bad, {})


if __name__ == "__main__":
    unittest.main()
