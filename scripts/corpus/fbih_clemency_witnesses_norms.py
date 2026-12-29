#!/usr/bin/env python3
"""Writes norms.jsonl of seven FBiH acts: witness protection, pardon, the register of persons convicted of sexual offences against
children with its rulebook, and three amnesties (fbih_clemency_witnesses.py; MH-2896).

  python3 scripts/corpus/fbih_clemency_witnesses_norms.py

The norms are written by hand, after reading each article, in fbih_clemency_witnesses_norms.txt ('@ <slug>' starts an act), one per
line: cite | modality | addressee | action | conditions | values | quote | further refs, with the quote and addressee rules of
state_police_officers_norms.py. `cite` is '14.2' (čl. 14 st. 2), '14' (an article of one paragraph), '10.1.t3' (st. 1 tač. 3), '4.t1'
(tač. 1 of an article of one paragraph) or 'F2' (Obrazac broj 2). Run it again after a rebuild of the text: it overwrites the files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

FBIH = HERE.parents[1] / "corpus" / "fbih"
WHO = {
    "LAW": "this Law", "RB": "this Rulebook", "CT": "court (sud)", "PR": "prosecutor (tužitelj)", "SP": "suspect (osumnjičeni)", "AC": "accused (optuženi)",
    "CO": "counsel (branitelj)", "PJ": "judge for preliminary proceedings (sudija za prethodni postupak)",
    "JP": "judge or president of the panel (sudija, odnosno predsjednik vijeća)", "PA": "panel (vijeće)",
    "OP": "panel outside the main trial (vanraspravno vijeće)", "PP": "president of the panel (predsjednik vijeća)",
    "AP": "person submitting the proposal (podnosilac prijedloga)",
    "PF": "President of the Federation (predsjednik Federacije BiH)", "MJ": "Federal Ministry of Justice (Federalno ministarstvo pravde)",
    "FMJ": "Federal Minister of Justice (federalni ministar pravde)", "PC": "Pardon Commission (Komisija za pomilovanja)",
    "PET": "petitioner for pardon (podnosilac molbe)", "CON": "convicted person (osuđeni)",
    "PRI": "prison administration (ustanova za izdržavanje kazne)",
    "PCB": "prison administration and first-instance court (uprava ustanove i sud koji je vodio prvostepeni postupak)",
    "KB": "body keeping the Register (organ nadležan za vođenje Registra)",
    "KM": "cantonal ministry of internal affairs (kantonalno ministarstvo unutrašnjih poslova)",
    "FM": "Federal Ministry of Internal Affairs (Federalno ministarstvo unutrašnjih poslova)",
    "PD": "police administration or police station (policijska uprava ili policijska stanica)",
    "PU": "police administration of the cantonal ministry of internal affairs (policijska uprava)",
    "NL": "natural or legal person (fizičko ili pravno lice)",
}
RANGE = re.compile(r"\b(član\w*|čl\.) (?:od )?(\d+)\. do (\d+)\.")
BEFORE = re.compile(r"\b(stava?|st\.) ((?:\d+\.(?:, | i )?)+) (?=član)")   # 'st. 3., 4., 5. i 6. člana 4.'


def refs_of(text: str, article: str, last: int) -> list[str]:
    """The writer's references, ranges written out; an article number the act does not have is another act's."""
    text = RANGE.sub(lambda m: f"{m[1]} " + ", ".join(f"{n}." for n in range(int(m[2]), int(m[3]) + 1)), text)
    text = BEFORE.sub(lambda m: "stava " + re.sub(r"(\d+)\.", r"(\1)", m[2]) + " ", text)
    return [r for r in writer.refs_of(text, article) if int(re.match(r"čl\. (\d+)", r)[1]) <= last]


def provision(acts: dict, cite: str) -> tuple[str, str, str]:
    """`article` value, id suffix and text of a cited provision."""
    if cite.startswith("F"):
        name = f"Obrazac broj {cite[1:]}"
        return name, f"obrazac-broj-{cite[1:]}", "\n".join(acts[name])
    number, *rest = cite.split(".")
    item = rest.pop()[1:] if rest and rest[-1].startswith("t") else None
    st = rest[0] if rest else None
    paragraphs = acts[f"čl. {number}"]
    if (len(paragraphs) > 1) != bool(st) or int(st or 1) > len(paragraphs):
        raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
    text = re.sub(r"^\(\d+\) ", "", paragraphs[int(st or 1) - 1])
    if item:
        match = check_norms.list_item_match(text, item)
        if not match:
            raise SystemExit(f"{cite}: no such item")
        text = match[1].strip().rstrip(";,. ")
    return (f"čl. {number}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else ""),
            f"cl-{number}" + (f"-{st}" if st else "") + (f"-t{item}" if item else ""), text)


def value(text: str) -> int | str:
    return int(text) if text.isdigit() else text


def build(slug: str, lines: list[str]) -> None:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FBIH / slug / "articles.jsonl", encoding="utf8"))}
    last = sum(name.startswith("čl.") for name in acts)
    norms, seen = [], {}
    for line in lines:
        fields = [f.strip() for f in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"too many fields: {line}")
        cite, modality, addressee, action, conditions, values, spec, more = fields + [""] * (8 - len(fields))
        article, suffix, text = provision(acts, cite)
        seen[suffix] = seen.get(suffix, 0) + 1
        quote = writer.cut(text, spec, f"{slug} {cite}")
        refs = [r for r in refs_of(quote, article.split(" st. ")[0].split(" tač. ")[0], last) if r != article]
        refs += [r.strip() for r in more.split(";") if r.strip()]
        norms.append({"id": f"fbih/{slug}#{suffix}" + (f".{seen[suffix]}" if seen[suffix] > 1 else ""), "article": article,
                      "modality": writer.MODALITY[modality], "addressee": writer.who(addressee), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()],
                      "values": {k.strip(): value(v) for k, _, v in (p.partition("=") for p in values.split(";") if p.strip())},
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
    (FBIH / slug / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf8")
    print(f"{slug}: {len(norms)} norms")


def main() -> int:
    writer.WHO = WHO
    acts: dict[str, list[str]] = {}
    for line in (HERE / "fbih_clemency_witnesses_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        build(slug, lines)
        problems += check_norms.check(FBIH / slug, FBIH / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
