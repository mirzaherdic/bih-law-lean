#!/usr/bin/env python3
"""Writes norms.jsonl of five decisions of the FBiH Banking Agency: recovery plans, external audit, disclosure, temporary limits (MH-3420).

  python3 scripts/corpus/fbih_bank_decisions_norms.py [--refs]

The norms are written by hand, after reading each article, in fbih_bank_decisions_norms.txt: '@ <slug> | <condition>' starts an act
(the condition, if any, is added to every norm of it), then one line per norm:

  cite | modality | addressee | action | conditions | values | quote | further refs

`cite` is '14.2.ta' (čl. 14 st. 2 tač. a), '5.ta' (an article of one unnumbered paragraph) or 'Prilog 1'. A quote left out is the whole
provision, lists included, so that a norm that names every item is linked to each; 'a...b' runs from the words a to the words b.
References are read from the quote ('člana 132. stav (4) Zakona' is the law on banks) and the further ones added; --refs prints them
for review. '=' before the further refs replaces those read. Run it again after a rebuild of the text: it overwrites the file.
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
    "D": "this Decision", "B": "bank", "BSB": "bank (supervisory board)", "BMB": "bank (management board)",
    "BBB": "bank (supervisory board and management board)", "BRF": "bank (risk management function; funkcija rizika)",
    "BIA": "bank (internal audit)", "BAC": "bank (audit committee)", "BGM": "bank (general meeting; skupština)",
    "RP": "recovery plan (plan oporavka)", "PB": "parent bank of a banking group (nadređena banka)",
    "CR": "reporting entity on a consolidated basis (obveznik izvještavanja na konsolidovanoj osnovi)",
    "AG": "banking agency (Agencija za bankarstvo FBiH)", "DIR": "Agency's director",
    "EA": "external auditor (društvo za reviziju)", "AP": "external auditor (društvo za reviziju, applicant for consent)",
    "AUD": "external auditor (ovlašteni revizor)",
}
LAW = "Zakon o bankama"
CKR = "Odluka o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka (44/19)"   # the decision replaced by 100/25: only the interest-rate decision cites its articles
OTHER = [(r"Zakona o zaštiti korisnika", "Zakon o zaštiti korisnika finansijskih usluga"), (r"Zakona(?: o o? ?bankama)?\b(?! o)", LAW),
         (r"Odluke o izračunavanju kapitala banke", "Odluka o izračunavanju kapitala banke"),
         (r"Odluke o velikim izloženostima", "Odluka o velikim izloženostima"), (r"Odluke o upravljanju kreditnim rizikom", CKR),
         (r"Uputstva za klasifikaciju", "Uputstvo za klasifikaciju i vrednovanje finansijske aktive")]
SEP = r"(?:, |,| i | do | ili )"
CITED = re.compile(rf"\b(?:čl\.|član\w*) (?:od )?(?P<arts>\d+\.?(?:{SEP}\d+\.?)*)(?:,? (?:st\.|stav\w*) (?P<sts>\(\d+\)(?:{SEP}\(\d+\))*))?"
                   rf"(?:,? ?(?:od )?(?:tač\.|tačk\w*) (?P<tacs>(?:[a-z]{{1,2}}|\d+)\)(?:(?:{SEP})(?:[a-z]|\d+)\))*))?")
OWN = re.compile(rf"\b(?:st\.|stav\w*) (?P<sts>\(\d+\)(?:{SEP}\(\d+\))*)(?:,? (?:tač\.|tačk\w*) (?P<tacs>[a-z]\)(?:{SEP}[a-z]\))*))? ovog?a? član")


def spread(text: str) -> list[str]:
    """'10. do 14.' names 10, 11, … 14; 'a) do d)' a, b, c, d."""
    out: list[str] = []
    for m in re.finditer(r"(do )?\(?(\d+|[a-z]{1,2})[.)]*", re.sub(r" i |, | ili ", ",", text)):
        t = m[2]
        if m[1] and out:
            a = out[-1]
            out += [str(n) for n in range(int(a) + 1, int(t) + 1)] if t.isdigit() else [chr(n) for n in range(ord(a) + 1, ord(t) + 1)]
        else:
            out.append(t)
    return out


def refs_of(text: str, article: str) -> list[str]:
    out = []

    def add(prefix: str, arts: list[str], sts: str | None, tacs: str | None) -> None:
        for a in arts:
            for s in [f" st. {s}" for s in spread(sts)] if sts else [""]:
                out.extend([f"{prefix}{a}{s} tač. {t}" for t in spread(tacs)] if tacs else [f"{prefix}{a}{s}"])
    for m in CITED.finditer(text):
        after = text[m.end():].lstrip(" ,")
        prefix = next((f"{name} čl. " for pattern, name in OTHER if re.match(pattern, after)), "čl. ")
        add(prefix, spread(m["arts"]), m["sts"], m["tacs"])
    for m in OWN.finditer(text):
        add("", [article], m["sts"], m["tacs"])
    return out


def build(head: str, lines: list[str], show: bool) -> list[str]:
    slug, _, shared = (x.strip() for x in head.partition("|"))
    folder = FBIH / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf8").splitlines())}
    norms, seen = [], {}
    for line in lines:
        cite, mod, addr, action, conds, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        if cite.startswith("Prilog"):
            article = key = cite
            unit, base = "\n".join(acts[cite]), "prilog-" + cite.split()[1]
        else:
            m = re.fullmatch(r"(\d+)(?:\.(\d+))?(?:\.t([a-z]))?", cite)
            if not m:
                raise SystemExit(f"{cite}: not a cite")
            art, st, tac = m.groups()
            article, paragraphs = f"čl. {art}", acts[f"čl. {art}"]
            if paragraphs[0].startswith("(1) ") != bool(st):
                raise SystemExit(f"{slug} {cite}: the article's paragraphs are {'not ' if st else ''}numbered")
            unit = check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
            if unit and tac:
                unit = check_norms.list_item(unit, tac)
            if not unit:
                raise SystemExit(f"{slug} {cite}: no such provision")
            unit = re.sub(r"^(?:\(\d+\)|[a-z]\)) ", "", unit.strip())
            key = article + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
            base = f"cl-{art}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        quote = writer.cut(unit, spec, f"{slug} {cite}").strip()
        val: dict = {}
        for pair in filter(None, (v.strip() for v in values.split(";"))):
            k, _, v = pair.partition("=")
            val[k] = int(v) if re.fullmatch(r"\d+", v) else v
        extra = [r.strip() for r in more.lstrip("=").split(";") if r.strip()]
        refs = [r for r in dict.fromkeys(extra if more.startswith("=") else refs_of(quote, article) + extra) if r != key]
        for ref in refs:
            r = check_norms.ARTICLE.fullmatch(ref)
            if ref.startswith("čl.") and (not r or f"čl. {r['art']}" not in acts or check_norms.provision(acts[f"čl. {r['art']}"], r)[1]):
                raise SystemExit(f"{slug} {cite}: the reference {ref} does not exist")
        conditions = [c.strip() for c in conds.split(";") if c.strip()] + ([shared] if shared else [])
        norms.append({"id": f"fbih/{slug}#{base}" + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key,
                      "modality": writer.MODALITY[mod], "addressee": writer.who(addr), "action": action, "conditions": conditions,
                      "values": val, "refs": refs, "quote": quote})
        if show and (refs or re.search(r"\bčlan\w* \d|\bstav", quote)):
            print(f"  {key}: {refs} <- {re.findall(r'(?:član|čl[.]|stav|st[.])[^;:]{0,55}', quote)}")
    (folder / "norms.jsonl").write_text("".join(json.dumps(n, ensure_ascii=False) + "\n" for n in norms), encoding="utf8")
    print(f"{slug}: {len(norms)} norms")
    return check_norms.check(folder, folder / "norms.jsonl")


def main() -> int:
    writer.WHO = WHO
    acts: dict[str, list[str]] = {}
    for line in (HERE / "fbih_bank_decisions_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("@ "):
            acts[head := line[2:]] = []
        elif line and not line.startswith("#"):
            acts[head].append(line)
    problems = [p for head, lines in acts.items() for p in build(head, lines, "--refs" in sys.argv)]
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
