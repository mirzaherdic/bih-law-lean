#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of five bylaws of the Brčko Judicial Commission (MH-2965).

  python3 scripts/corpus/brcko_judicial_commission_norms.py

The norms are written by hand, after reading each article, in brcko_judicial_commission_norms.txt ('@ <slug>' starts an act), one
line per norm: cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is '25.1.ta' (čl. 25
st. 1 tač. a), '2.ta' (čl. 2 tač. a), '5' or '5.1'; quotes and codes work as in state_police_officers_norms.py. '*' before a cite
writes a `covered` record (the norm names every item). PASS in the conditions stands for "the text names no actor (passive)". J35, E60 and
K44 in the refs are articles of the juvenile law, the execution law and the criminal code; '=' before the refs replaces those read from the
quote. Run it again after a rebuild of the text: it overwrites both files of each act.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402
import state_sanctions_bylaws_norms as state_bylaws  # noqa: E402

BRCKO = HERE.parents[1] / "corpus" / "brcko"
ISSUE = "MH-2965"
WHO = {
    "RB": "this Rulebook", "CT": "court (sud)", "JC": "Judicial Commission (Pravosudna komisija)",
    "PJ": "president of the Judicial Commission (predsjednik Pravosudne komisije)",
    "CS": "official of the Judicial Commission (službenik Pravosudne komisije)", "CO": "commissioner (povjerenik)",
    "EM": "employer (poslodavac)", "OS": "convicted person (osuđeni)",
    "AP": "applicant for postponement or interruption (podnosilac molbe)",
    "PR": "prosecutor (tužilac)", "JJ": "juvenile judge (sudija za maloljetnike)",
    "PJJ": "prosecutor or juvenile judge (tužilac ili sudija za maloljetnike)",
    "GA": "guardianship authority (organ starateljstva)", "OGA": "official of the guardianship authority (službeno lice organa starateljstva)",
    "HGA": "head of the guardianship authority (rukovodilac organa starateljstva)",
    "ME": "mediator (posrednik)", "JU": "juvenile (maloljetnik)", "IP": "injured party",
    "LR": "legal representatives of the juvenile (zakonski zastupnici maloljetnika)",
    "LP": "legal person where the juvenile works (pravno lice)", "HI": "health institution (zdravstvena ustanova)",
    "AU": "authorised person of the health institution (ovlašteno lice ustanove)",
    "SUP": "person supervising the juvenile (lice koje nadzire maloljetnika)",
    "INST": "correctional institution for minors (vaspitno-popravni dom)",
}
LAWS = {
    "J": "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    "E": "Zakon o izvršenju krivičnih sankcija, pritvora i drugih mjera u Brčko distriktu Bosne i Hercegovine",
    "K": "Krivični zakon Brčko distrikta Bosne i Hercegovine",
}


def law_ref(ref: str) -> str:
    m = re.match(r"^([JEK])(\d+.*)$", ref)
    return f"{LAWS[m[1]]} čl. {m[2]}" if m else ref


def build(slug: str, lines: list[str]) -> None:
    folder = BRCKO / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        f = [x.strip() for x in line.split("|")] + [""] * 8
        cite = f[0].lstrip("*")
        m = re.fullmatch(r"(\d+)(?:\.(\d+))?(?:\.t([a-z]))?", cite)
        if not m:
            raise SystemExit(f"{cite}: not a cite")
        art, st, tac = m.groups()
        article = f"čl. {art}"
        paragraphs = acts[article]
        printed = bool(re.match(r"\(\d+\) ", paragraphs[0]))
        if (printed or len(paragraphs) > 1) != bool(st):
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs, numbered: {printed}")
        found = [p for p in paragraphs if p.startswith(f"({st}) ")] if printed else [paragraphs[int(st or 1) - 1]]
        if len(found) != 1:
            raise SystemExit(f"{cite}: no such paragraph")
        unit = found[0]
        key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        if tac:
            unit = check_norms.list_item(unit, tac)
            if not unit:
                raise SystemExit(f"{cite}: no such item")
            unit = re.sub(r"^\w\)\s*", "", unit.strip()).rstrip(",")
        base = f"brcko/{slug}#cl-{art}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^(\(\d+\) )+", "", writer.cut(unit, f[6], cite)).strip()
        values: dict = {}
        for pair in filter(None, (v.strip() for v in f[5].split(";"))):
            k, _, v = pair.partition("=")
            values[k] = int(v) if re.fullmatch(r"\d+", v) else v
        more = [law_ref(r.strip()) for r in f[7].lstrip("=").split(";") if r.strip()]
        refs = more if f[7].startswith("=") else state_bylaws.refs_of(quote, article) + more
        # 'člana 2. stav 1. tačka a)' where the article prints no paragraph number
        refs = [re.sub(r"^(čl\. (\d+)) st\. 1\b", lambda r: r[0] if len(acts.get(r[1], [])) != 1 or acts[r[1]][0].startswith("(1)") else r[1], r) for r in refs]
        conditions = [re.sub("^PASS$", "the text names no actor (passive)", c.strip()) for c in f[4].split(";") if c.strip()]
        norms.append({"id": nid, "article": key, "modality": writer.MODALITY[f[1]], "addressee": writer.who(f[2]), "action": f[3],
                      "conditions": conditions, "values": values, "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
        if f[0].startswith("*"):
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if rows:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        else:
            (folder / name).unlink(missing_ok=True)
    print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    writer.WHO = WHO
    acts: dict[str, list[str]] = {}
    for line in (HERE / "brcko_judicial_commission_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        build(slug, lines)
        problems += check_norms.check(BRCKO / slug, BRCKO / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
