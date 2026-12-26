#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state law on free zones, 99/09 (state_free_zones.py; MH-2242).

  python3 scripts/corpus/state_free_zones_norms.py

The norms are written by hand, after reading each article, in state_free_zones_norms.txt; format and build are those of
state_police_officers_norms.py, with the addressee codes below. Run it again after a rebuild of the text: it overwrites both files.
"""
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

SLUG = "zakon-o-slobodnim-zonama-u-bosni-i-hercegovini"
WHO = {
    "LAW": "this Law", "F": "founder of the free zone (osnivač slobodne zone)", "U": "user of the free zone (korisnik slobodne zone)",
    "Z": "free zone (slobodna zona)", "CM": "Council of Ministers (Vijeće ministara BiH)",
    "M": "ministry (Ministarstvo vanjske trgovine i ekonomskih odnosa BiH)",
    "K": "Commission for establishing the conditions for starting work (Komisija za utvrđivanje uslova za početak rada)",
    "R": "responsible person of the founder (odgovorno lice osnivača slobodne zone)",
}


def main() -> int:
    writer.ISSUE, writer.WHO = "MH-2242", WHO
    text = (HERE / "state_free_zones_norms.txt").read_text(encoding="utf8")
    writer.build(SLUG, [line for line in text.split("\n") if line and not line.startswith("#")])
    folder = writer.STATE / SLUG
    problems = check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
