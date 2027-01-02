#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state law on restricting disposal of assets 31/26, the restrictive measures law 25/06
and the decision 18/24 (state_asset_freezing.py; MH-3407).

  python3 scripts/corpus/state_asset_freezing_norms.py

The norms are written by hand, after reading each article, in state_asset_freezing_norms.txt, in the format of
state_police_officers_norms.py. Every norm of 25/06 but its entry into force gets, as conditions, what 31/26 čl. 41 st. 1 takes out of its
application and what st. 3 keeps (`limits`). Run it again after a rebuild of the text: it overwrites the files.
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

WHO = {
    "LAW": "this Law", "CM": "Council of Ministers (Vijeće ministara BiH)", "MS": "Ministry of Security of BiH (Ministarstvo sigurnosti BiH)",
    "MFA": "Ministry of Foreign Affairs of BiH (Ministarstvo vanjskih poslova BiH)", "AO": "authorised body (ovlašteni organ)",
    "SB": "supervisory body (nadzorni organ)", "OE": "obliged entity (obveznik)", "NL": "natural or legal person (fizičko ili pravno lice)",
    "BP": "Border Police of BiH (Granična policija BiH)", "DP": "designated person or entity (označeno lice ili entitet)",
    "COU": "Court of BiH (Sud BiH)",
    "REG": "registration bodies, courts, notaries and lawyers (nadležne institucije za registraciju, sudovi, notari i advokati)",
}
OUT = ("since 13. 5. 2026 does not apply as the legal basis for targeted financial sanctions linked to terrorism, its financing or the "
       "financing of the spread of weapons of mass destruction (31/26 čl. 41 st. 1)")
KEEP = ("stays in force for persons indicted before the ICTY, their helpers and restrictive measures that are not financial "
        "(31/26 čl. 41 st. 3)")
KEPT = "stays in force as a provision on persons indicted before the ICTY or their helpers (31/26 čl. 41 st. 3)"
ICTY_ONLY = re.compile(r"1\.2|3\.[ab]|10\.\d|11\.[12]|13\.\d|14\.\d|17\.\d|19")
HEADING = re.compile(r"(?<=\d\.) \([A-ZŠĐČĆŽ][^()]*\)")     # 'člana 5. (Značaj privremenih mjera) stava (1)'


def limits(line: str) -> str:
    """A line of 25/06 with the conditions 31/26 čl. 41 adds."""
    f = [x.strip() for x in line.split("|")]
    f += [""] * (5 - len(f))
    cite = f[0].lstrip("*")
    if cite != "20":
        f[4] = "; ".join(filter(None, [f[4]] + ([KEPT] if ICTY_ONLY.fullmatch(cite) else [OUT, KEEP])))
    return " | ".join(f)


def refs(sizes: dict[str, int]):
    """The writer's references: heading notes dropped, only provisions the act has ('člana 8. st. (1) i (2), 9. … stava (1)' names no
    čl. 8 st. 9; other acts' articles), no 'st. 1' in an article of one paragraph."""
    def read(text: str, article: str) -> list[str]:
        out = []
        for r in original(HEADING.sub("", text), article):
            m = re.match(r"(čl\. \d+)(?: st\. (\d+))?", r)
            if int(m[2] or 1) <= sizes.get(m[1], 0):
                out.append(r.replace(" st. 1", "") if sizes[m[1]] == 1 else r)
        return list(dict.fromkeys(out))
    return read


original = writer.refs_of


def main() -> int:
    writer.ISSUE = "MH-3407"
    acts: dict[str, list[str]] = {}
    for line in (HERE / "state_asset_freezing_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            if line.count("|") > 7:
                raise SystemExit(f"too many fields: {line}")
            acts[slug].append(limits(line) if slug.startswith("zakon-o-primjeni") else line)
    problems = []
    for slug, lines in acts.items():
        entries = [writer.json.loads(x) for x in open(writer.STATE / slug / "articles.jsonl", encoding="utf8")]
        writer.WHO = WHO | ({"LAW": "this Decision"} if slug.startswith("odluka") else {})
        writer.refs_of = refs({e["article"]: len(e["paragraphs"]) for e in entries})
        writer.build(slug, lines)
        problems += check_norms.check(writer.STATE / slug, writer.STATE / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
