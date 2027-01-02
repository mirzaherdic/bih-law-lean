#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of eight Central Bank decisions: oversight, settlement finality, instant payments, gross
settlement, giro clearing, foreign cash and KM (MH-3412).

  python3 scripts/corpus/state_payment_systems_norms.py [--refs]

The norms are written by hand, after reading each article, in state_payment_systems_norms.txt ('@ <slug>' starts an act), one line
per norm: cite | modality | addressee | action | conditions | values | quote | further refs. Cites ('8.2.ta' is čl. 8 st. 2 tač. a,
'2.tb' čl. 2 tač. b), codes, quotes ('first words...last words' of the provision; empty: all of it), '%' lists with their '+ a |
item | conditions | quote | further refs | values' lines and PASS work as in brcko_foreign_exchange_norms.py. '2.1.-3' is the third dash item of čl. 2
st. 1, which has no tač. form: the norm sits on the paragraph. 'Prilog 3.2' is the second printed line of that annex, 'Obrazac 1.8'
of that form: the norm sits on the annex. '*' before a cite writes a `covered` record (the norm names every item). '=' before the
refs replaces those read from the quote. --refs prints every norm's refs for review. Run it again after a rebuild of the text: it
overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import brcko_foreign_exchange_norms as lists  # noqa: E402
import check_norms  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402

STATE = HERE.parents[1] / "corpus" / "state"
ISSUE = "MH-3412"
WHO = {
    "DEC": "this Decision", "ANY": "any person", "CB": "Central Bank of BiH", "GOV": "Governor", "GB": "Governing Board",
    "CBE": "Central Bank employee", "INSP": "authorised person (ovlašteno lice) carrying out the supervision",
    "OP": "payment system operator (operater platnog sistema)", "PS": "payment system (platni sistem)",
    "RULES": "operating rules of a payment system (pravila rada)", "APP": "applicant (podnosilac zahtjeva) for a payment system licence",
    "PART": "payment system participant (učesnik)", "PSP": "payment service provider (pružalac platnih usluga)",
    "PI": "payment institution or electronic money institution (institucija za platni promet, institucija za elektronski novac)",
    "COURT": "court or other competent authority", "AUTH": "authorities in BiH (organi)", "B": "bank",
    "IP": "IPS BiH participant (učesnik)", "DIR": "IPS BiH participant (direct; direktni učesnik)",
    "IND": "IPS BiH participant (indirect; indirektni učesnik)", "PAYER": "IPS BiH participant (on the originator's side; na strani nalogodavca)",
    "PAYEE": "IPS BiH participant (on the beneficiary's side; na strani primaoca)", "IPS": "IPS BiH (the system)",
    "INIT": "IPS BiH participant (initiator of a recall; inicijator opoziva)", "REC": "IPS BiH participant (recipient of a recall; primalac opoziva)",
    "RP": "BPRV participant (učesnik)", "ZP": "giro clearing participant (učesnik u žirokliringu)", "RTGS": "BPRV (the system)",
    "GIRO": "giro clearing (žirokliring)", "AGENT": "clearing agent (obračunski agent)", "VAULT": "Central Bank vault (nadležni trezor)",
}
# 'člana 18. stav (1)', 'članom 6a. tačka a)', 'članovima 22. i 23.'; not an article of another act ('člana 2. … Zakona o')
CITED = re.compile(r"\bčlan(?:a|u|om|ovima|ova)? (\d+[a-z]?)\.?(?: i (\d+[a-z]?)\.)?(?:,? stav(?:a|u)? \(?(\d+)\)?\.?)?(?:,? tačk[aeiu] ([a-z])\))?"
                   r"(?! (?:Zakona|Odluke o))")
OWN = re.compile(r"(?<!\. )(?<!\d )\b[Ss]tav(?:a|u|om|ova|ovima)? (?:od )?(\(\d+\)(?:(?:, | i | do )\(\d+\))*)(?:,? tačk[aeiu] ([a-z])\))?")
CITE = re.compile(r"(?:(?P<annex>(?:Prilog|Obrazac) \d+)(?:\.(?P<line>\d+))?|(?P<art>\d+[a-z]?)(?:\.(?P<st>\d+))?(?:\.t(?P<tac>[a-z])|\.-(?P<dash>\d+))?)")


def refs_of(text: str, article: str) -> list[str]:
    found = []
    for m in CITED.finditer(text):
        if m[2]:
            found += [f"čl. {m[1]}", f"čl. {m[2]}"]
        else:
            found.append(f"čl. {m[1]}" + (f" st. {m[3]}" if m[3] else "") + (f" tač. {m[4]}" if m[4] else ""))
    for m in OWN.finditer(CITED.sub("", text)):
        nums = [int(n) for n in re.findall(r"\d+", m[1])]
        if " do " in m[1]:
            nums = list(range(nums[0], nums[-1] + 1))
        found += [f"{article} st. {n}" + (f" tač. {m[2]}" if m[2] and len(nums) == 1 else "") for n in nums]
    return found


def locate(cite: str, acts: dict) -> tuple[str, str, str, str]:
    """The norm's `article`, its id suffix, the unit its quote is cut from, and the article's name."""
    m = CITE.fullmatch(cite)
    if not m:
        raise SystemExit(f"{cite}: not a cite")
    if m["annex"]:
        lines = acts[m["annex"]]
        unit = lines[int(m["line"]) - 1] if m["line"] else "\n".join(lines)
        return m["annex"], m["annex"].lower().replace(" ", "-"), unit, m["annex"]
    article = f"čl. {m['art']}"
    paragraphs, st = acts[article], m["st"]
    if paragraphs[0].startswith("(1) ") != bool(st) or not st and len(paragraphs) != 1:
        raise SystemExit(f"{cite}: the article's paragraphs are {'not ' if st else ''}numbered")
    at = check_norms.paragraph_index(paragraphs, st) if st else 0
    if at is None:
        raise SystemExit(f"{cite}: no such paragraph")
    unit = paragraphs[at]
    if m["tac"]:
        unit = check_norms.list_item(unit, m["tac"])
        if not unit:
            raise SystemExit(f"{cite}: no such item")
        unit = re.sub(r"^\w+\)\s*", "", unit.strip()).rstrip(",;")
    elif m["dash"]:
        unit = [x[2:] for x in unit.split("\n") if x.startswith("- ")][int(m["dash"]) - 1].rstrip(",;")
    key = article + (f" st. {st}" if st else "") + (f" tač. {m['tac']}" if m["tac"] else "")
    return key, f"cl-{m['art']}" + (f"-{st}" if st else "") + (f"-t{m['tac']}" if m["tac"] else ""), unit, article


def build(slug: str, lines: list[str], show: bool) -> None:
    folder = STATE / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for f in lists.rows_of(lines):
        cite = f[0].lstrip("*")
        key, suffix, unit, article = locate(cite, acts)
        base = f"state/{slug}#{suffix}"
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", writer.cut(unit, f[6], cite)).strip()
        values: dict = {}
        for pair in filter(None, (v.strip() for v in f[5].split(";"))):
            k, _, v = pair.partition("=")
            values[k] = int(v) if re.fullmatch(r"\d+", v) else v
        more = [r.strip() for r in f[7].lstrip("=").split(";") if r.strip()]
        refs = more if f[7].startswith("=") else refs_of(quote, article) + more
        for ref in refs:
            r = re.fullmatch(r"(čl\. \d+[a-z]?)(?: st\. (\d+))?(?: tač\. ([a-z]))?", ref)
            if ref.startswith("čl.") and (not r or r[1] not in acts or r[2] and check_norms.paragraph_index(acts[r[1]], r[2]) is None):
                raise SystemExit(f"{cite}: the reference {ref} does not exist")
        refs = [r for r in dict.fromkeys(refs) if r != key]
        conditions = [re.sub("^PASS$", "the text names no actor (passive)", c.strip()) for c in f[4].split(";") if c.strip()]
        norms.append({"id": nid, "article": key, "modality": writer.MODALITY[f[1]], "addressee": writer.who(f[2]), "action": f[3],
                      "conditions": conditions, "values": values, "refs": refs, "quote": quote})
        if show and (refs or re.search(r"\bčlan|\b[Ss]tav\w* \(", quote)):
            print(f"  {cite}: {refs} <- {re.findall(r'.{0,12}(?:član|[Ss]tav)[^;]{0,40}', quote)}")
        if f[0].startswith("*"):
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    for name, out in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if out:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in out), encoding="utf8")
        else:
            (folder / name).unlink(missing_ok=True)
    print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")


def main() -> int:
    writer.WHO = WHO
    acts: dict[str, list[str]] = {}
    for line in (HERE / "state_payment_systems_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[slug := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[slug].append(line)
    problems = []
    for slug, lines in acts.items():
        build(slug, lines, "--refs" in sys.argv)
        problems += check_norms.check(STATE / slug, STATE / slug / "norms.jsonl")
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
