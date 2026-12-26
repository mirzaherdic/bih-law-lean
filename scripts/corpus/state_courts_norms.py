#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the law on the Court of BiH and the Rules of the Constitutional Court (state_courts.py;
MH-2317).

  python3 scripts/corpus/state_courts_norms.py

The norms are written by hand in state_courts_norms.txt, in the format of state_police_officers_norms.py, whose reader this script
uses with its own addressee codes. Run it again after a rebuild of the text: it overwrites both files.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import state_police_officers_norms as reader  # noqa: E402

LAW = "zakon-o-sudu-bosne-i-hercegovine"
WHO = {
    LAW: {
        "LAW": "this Law", "CT": "Court of BiH (Sud BiH)", "PRES": "president of the Court (predsjednik Suda)",
        "SG": "secretary general of the Court (generalni sekretar)", "ATT": "attorney (opunomoćenik)",
    },
    "pravila-ustavnog-suda-bosne-i-hercegovine": {
        "RULES": "these Rules", "CC": "Constitutional Court (Ustavni sud BiH)",
        "P": "president of the Constitutional Court (predsjednik Ustavnog suda)",
        "VP": "vice-president of the Constitutional Court (potpredsjednik)", "J": "judge of the Constitutional Court (sudija)",
        "JR": "judge rapporteur (sudija izvjestitelj)", "SG": "secretary general of the Constitutional Court (generalni sekretar)",
        "REG": "registrar of the Constitutional Court (registrar)", "APP": "applicant (podnositelj zahtjeva/apelacije)",
        "AP": "appellant (podnositelj apelacije)",
    },
}


def main() -> int:
    reader.ISSUE = "MH-2317"
    acts: dict[str, list[str]] = {}
    for line in (HERE / "state_courts_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    for slug, lines in acts.items():
        reader.WHO = WHO[slug]
        reader.build(slug, lines)
    return 0


if __name__ == "__main__":
    sys.exit(main())
