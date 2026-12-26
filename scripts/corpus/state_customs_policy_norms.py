#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state customs policy law, 58/15 (state_customs_policy.py; MH-2232).

  python3 scripts/corpus/state_customs_policy_norms.py

The norms are written by hand, after reading each article, in state_customs_policy_norms_<from>_<to>.txt, one file per part of
the law (MH-2232: čl. 1 to 70, MH-2233: čl. 71 to 181, MH-2234: čl. 182 to 279); the script reads every such file, so another part only adds its own. The first line is
'# issue: MH-…'. Then one line per norm:
cite | modality | addressee | action | conditions ("; ") | values ("; ") | quote | further refs ("; "). In `cite` a number after the
article is its paragraph and a letter its item: '16.4.a' is čl. 16 st. 4 tač. a, '4.aa' item aa) of čl. 4
(on the article, '(item aa)' in the action: two-letter items have no `tač.` form); '207.t5' is point 5) of a numbered list
inside the article's lettered one (`čl. 207 tač. 5`). A quote left out is the
whole provision with its list, '^' its first line, 'a...b' runs from the words a to the words b, 'a' alone to the end of its
line, and ' // ' joins two such pieces. The condition '~' is 'the text names no actor (passive)'. The script expands the
addressee codes, adds the articles the quote cites (further refs that open with '=' stand instead of them), and writes a `covered` record for a norm marked '*', whose action or
conditions name every item of the list. While an article has no file, meta.json carries `norms_partial`; with the last part
the script removes it. Run it again after a rebuild of the text: it overwrites both files. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from fbih_fire_protection_norms import MODALITY, cut  # noqa: E402

SLUG = "zakon-o-carinskoj-politici-u-bosni-i-hercegovini"
FOLDER = HERE.parents[1] / "corpus" / "state" / SLUG
PASSIVE = "the text names no actor (passive)"
WHO = {
    "LAW": "this Law", "ANY": "any person",
    "CA": "customs authority (carinski organ)", "CO": "customs office (carinski ured)",
    "EN": "customs office of entry (ulazni carinski ured)", "IM": "customs office of import (uvozni carinski ured)",
    "CM": "Council of Ministers (Vijeće ministara BiH)", "GB": "Governing Board (Upravni odbor UIO)",
    "MOFTER": "Ministry of Foreign Trade and Economic Relations (Ministarstvo vanjske trgovine i ekonomskih odnosa BiH)",
    "FTC": "Foreign Trade Chamber (Vanjskotrgovinska komora BiH)",
    "OA": "other authority", "D": "declarant (deklarant)", "AP": "applicant (podnosilac zahtjeva)",
    "REP": "representative (zastupnik)", "AEO": "authorised economic operator (ovlašteni privredni subjekat)",
    "ADD": "person the decision concerns (lice na koje se odluka odnosi)",
    "BI": "holder of binding information (lice kojem je izdata obavezujuća informacija)",
    "IN": "person who brought the goods in or took over responsibility for their transport (lice koje je unijelo robu ili preuzelo odgovornost za prijevoz)",
    "HG": "holder of the goods (imalac robe)",
    "DB": "debtor (dužnik)", "GU": "guarantor (jemac)", "IP": "interested person (zainteresirano lice)",
    "SEC": "person who must give security: the debtor or a person who may become the debtor (dužnik ili lice koje može postati dužnik)",
    "EX": "customs office of export (izvozni carinski ured)",
    "OUT": "person who takes the goods out or takes over responsibility for their transport (lice koje iznosi robu ili preuzima odgovornost za prijevoz)",
    "FZ": "person carrying on an activity in a free zone (lice koje obavlja djelatnost u slobodnoj zoni)",
    "CDI": "customs debt on importation (carinski dug pri uvozu)", "CDE": "customs debt on exportation (carinski dug pri izvozu)",
    "CDX": "customs debt (carinski dug)",
    "ENT": "person entitled to assign a customs-approved treatment to the goods (lice ovlašteno da robi odredi carinski odobreno postupanje)",
    "HA": "holder of the authorisation (imalac odobrenja)", "HP": "holder of the procedure (korisnik postupka)",
    "PR": "principal (glavni obveznik)", "CD": "customs office of destination (odredišni carinski ured)",
    "WK": "customs warehouse keeper (držalac carinskog skladišta)", "WU": "user of the customs warehouse (korisnik carinskog skladišta)",
}
NUMBERS = r"\(?\d+\.?\)?(?:(?:,| i| ili| do| ili od| i od)? \(?\d+\.?\)?)*"
LETTERS = r"[a-z]{1,2}\)(?:(?:,| i| ili| do) [a-z]{1,2}\))*"
ST = rf"(?:st\.|stav\w*) (?:od )?({NUMBERS})"
TAC = rf"(?:tač\.|tačk\w*) (?:od )?({LETTERS})"
CITED = re.compile(rf"\b(?:čl\.|[čČ]lan\w*) (?:od )?({NUMBERS})(?:,?(?: osim)? {ST}(?:,? {TAC})?|,? {TAC})?")
SAME = re.compile(rf"\b{ST}(?:,? {TAC})?")
ITEM = re.compile(rf"\b{TAC} (?:ovog stava|ove tačke)")


def expand(text: str | None) -> list[str]:
    """'(3) do (6)' or 'a) do i)' in full; '37. ili 38.' the two."""
    out: list[str] = []
    for a, b in re.findall(r"(\d+|[a-z]{1,2}(?=\)))\.?\)?(?: do \(?(\d+|[a-z]{1,2}(?=\))))?", text or ""):
        if not b:
            out.append(a)
        elif a.isdigit():
            out += [str(n) for n in range(int(a), int(b) + 1)]
        else:
            out += [chr(n) for n in range(ord(a), ord(b) + 1)]
    return out


def names(articles: list[str], sts: list[str], tacs: list[str]) -> list[str]:
    if len(articles) > 1:
        return [f"čl. {n}" for n in articles]
    base = f"čl. {articles[0]}"
    if not sts:
        return [f"{base} tač. {t}" for t in tacs] or [base]
    if len(sts) > 1 or not tacs:
        return [f"{base} st. {s}" for s in sts]
    return [f"{base} st. {sts[0]} tač. {t}" for t in tacs]


def refs_of(text: str, number: str, st: str | None) -> list[str]:
    """The provisions of this law the quoted words cite, in their order."""
    found = []
    for m in CITED.finditer(text):
        found.append((m.start(), names(expand(m.group(1)), expand(m.group(2)), expand(m.group(3) or m.group(4)))))
    rest = CITED.sub(lambda m: "#" * len(m.group(0)), text)
    for m in SAME.finditer(rest):
        found.append((m.start(), names([number], expand(m.group(1)), expand(m.group(2)))))
    rest = SAME.sub(lambda m: "#" * len(m.group(0)), rest)
    for m in ITEM.finditer(rest):
        found.append((m.start(), names([number], [st] if st else [], expand(m.group(1)))))
    return list(dict.fromkeys(r for _, rs in sorted(found) for r in rs))


def read(path: Path, acts: dict) -> tuple[list, list]:
    lines = path.read_text(encoding="utf-8").splitlines()
    issue = lines[0].removeprefix("# issue: ")
    norms, records, seen = [], [], {}
    for line in lines[1:]:
        if not line.strip() or line.startswith("#"):
            continue
        f = [x.strip() for x in line.split("|")] + [""] * 8
        cite, mod, addressee, action, conds, values, spec, more = f[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        number, *rest = cite.split(".")
        st = next((r for r in rest if r.isdigit()), None)
        tac = next((r for r in rest if not r.isdigit()), None)
        paragraphs = acts[f"čl. {number}"]
        if not st and len(paragraphs) > 1:
            raise SystemExit(f"{cite}: the article has {len(paragraphs)} paragraphs")
        tac = tac[1:] if tac and re.fullmatch(r"t\d+", tac) else tac
        double = tac if tac and len(tac) > 1 and tac.isalpha() else None   # items 'aa)' have no tač. form: the norm sits on the paragraph
        label, tac = tac, None if double else tac
        key = f"čl. {number}" + (f" st. {st}" if st else "") + (f" tač. {tac}" if tac else "")
        base = f"state/{SLUG}#cl-{number}" + (f"-{st}" if st else "") + (f"-t{tac}" if tac else "")
        seen[base] = seen.get(base, 0) + 1
        unit = paragraphs[int(st) - 1 if st else 0]
        if label:
            m = check_norms.list_item_match(unit, label)
            if not m:
                raise SystemExit(f"{cite}: no such item")
            text = m.group(1) if label.isalpha() else re.split(r"\n[a-z]\)", m.group(1))[0]
            unit = re.sub(r"[;,]?(?: (?:i|ili|te))?$", "", text.strip())
        unit = re.sub(r"^\(\d+\) ", "", unit)
        quote = unit.split("\n")[0] if spec == "^" else " … ".join(cut(unit, s, cite) for s in spec.split(" // "))
        val: dict = {}
        for pair in filter(None, (v.strip() for v in values.split(";"))):
            k, _, v = pair.partition("=")
            val[k] = int(v) if re.fullmatch(r"\d+", v) else v
        refs = [r for r in refs_of(quote, number, st) if r != key]
        if more.startswith("="):
            refs, more = [], more[1:]
        refs += [r for r in (x.strip() for x in more.split(";")) if r and r not in refs]
        for a in addressee.split(";"):
            if re.fullmatch(r"[A-Z]+", a.strip()) and a.strip() not in WHO:
                raise SystemExit(f"{cite}: no addressee {a.strip()}")
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": key, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(a.strip(), a.strip()) for a in addressee.split(";")), "action": f"(item {double}) {action}" if double else action,
                      "conditions": [PASSIVE if c.strip() == "~" else c.strip() for c in conds.split(";") if c.strip()],
                      "values": val, "refs": refs, "quote": quote})
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [norms[-1]["id"]],
                            "note": f"Read in {issue}: the norm's action or conditions name every item of the list", "issue": issue})
    return norms, records


def main() -> int:
    acts = {}
    for line in open(FOLDER / "articles.jsonl", encoding="utf8"):
        a = json.loads(line)
        acts[a["article"]] = a["paragraphs"]
    parts = sorted((tuple(int(n) for n in re.findall(r"\d+", p.stem)), p) for p in HERE.glob("state_customs_policy_norms_*_*.txt"))
    norms, records, done = [], [], set()
    for (first, last), path in parts:
        done |= {f"čl. {n}" for n in range(first, last + 1)}
        for rows, new in zip((norms, records), read(path, acts)):
            rows += new
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        with open(FOLDER / name, "w", encoding="utf8") as out:
            for row in rows:
                out.write(json.dumps(row, ensure_ascii=False) + "\n")
    meta = json.loads((FOLDER / "meta.json").read_text(encoding="utf-8"))
    meta.pop("norms_partial", None)
    if set(acts) - done:
        spans = ", ".join(f"čl. {a} to {b}" for (a, b), _ in parts)
        meta["norms_partial"] = (f"Norms extracted for {spans}, every paragraph and list item; the other articles are left to the "
                                 "issues MH-2232 (čl. 1 to 70), MH-2233 (čl. 71 to 181) and MH-2234 (čl. 182 to 279).")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
