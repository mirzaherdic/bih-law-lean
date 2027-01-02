#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of three decisions of the FBiH Banking Agency: liquidity, interest rate and currency risk (fbih_bank_risk.py; MH-3427).

  python3 scripts/corpus/fbih_bank_risk_norms.py

The norms are written by hand, after reading each article, in fbih_bank_risk_norms.txt, in the format of rs_banking_customers_norms.py
('P1' is the entry Prilog 1, cited whole; '2/a' is čl. 2 tač. a, as '2//a'; a quote 'a...' runs to the provision's end). Besides: '% keys | conditions | values' adds the conditions and values to every later norm of the act
on those articles or provisions ('% 33,6/3 | …'): the dates of application that differ from the act's.
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from human_rights_treaties_norms import MODALITY  # noqa: E402
from recognition_treaties_norms import cite as article_cite  # noqa: E402
from rs_banking_customers_norms import ident as article_ident  # noqa: E402
from rs_banking_customers_norms import provision as article_provision  # noqa: E402
from rs_banking_customers_norms import quote, value  # noqa: E402

SOURCE = Path(__file__).with_suffix(".txt")
FBIH = Path(__file__).resolve().parents[2] / "corpus" / "fbih"
WHO = {
    "AP": "any person", "BK": "bank", "AG": "banking agency (Agencija za bankarstvo FBiH)", "DIR": "Agency's director (direktor Agencije)",
    "SB": "bank (supervisory board)", "MB": "bank (management board)", "SMB": "bank (supervisory board and management board)",
    "IA": "bank (internal audit)", "PB": "parent bank of a banking group (nadređena banka)",
}
ANNEX = re.compile(r"P(\d)")


def full(key: str) -> str:
    """'2/a' as '2//a': an item of an article without numbered paragraphs."""
    return re.sub(r"^(\d+)/([a-z]+)$", r"\1//\2", key)


def words(text: str, key: str, choice: str) -> str:
    """The quote, its white space single."""
    if choice.endswith("..."):
        start = text.find(choice[:-3])
        if start < 0:
            sys.exit(f"{key}: no {choice!r}")
        text, choice = text[start:], ""
    return re.sub(r"\s+", " ", quote(text, key, choice)).strip()


def cite(key: str) -> str:
    return f"Prilog {key[1:]}" if ANNEX.fullmatch(key) else article_cite(key)


def ident(key: str) -> str:
    return f"prilog-{key[1:]}" if ANNEX.fullmatch(key) else article_ident(key)


def provision(entries: dict[str, dict], key: str) -> str:
    return "\n".join(entries[cite(key)]["paragraphs"]) if ANNEX.fullmatch(key) else article_provision(entries, key)


def pairs(text: str) -> dict[str, int | float | str]:
    return {k: value(v) for k, _, v in (p.strip().partition("=") for p in text.split(",") if p.strip())}


def listed(text: str) -> list[str]:
    return [c.strip() for c in text.split(";") if c.strip()]


def main() -> int:
    acts: dict[str, tuple[str, list[list[str]]]] = {}
    for line in SOURCE.read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            slug, issue = line[2:].split()
            rows = acts.setdefault(slug, (issue, []))[1]
        elif line and not line.startswith("#"):
            fields = [f.strip() for f in line.split("|")]
            if len(fields) > 8:
                sys.exit(f"too many fields: {line}")
            rows.append(fields + [""] * (8 - len(fields)))
    for slug, (issue, rows) in acts.items():
        act, norms, records, seen, shared = FBIH / slug, [], [], {}, []
        entries = {e["article"]: e for e in map(json.loads, (act / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
        for key, mod, who, action, conditions, values, choice, refs in rows:
            if key.startswith("%"):
                shared += [(k.strip(), listed(mod), pairs(who)) for k in key[1:].split(",")]
                continue
            key = full(key)
            seen[key] = n = seen.get(key, 0) + 1
            also = [(c, v) for k, c, v in shared if key == k or key.startswith(k + "/")]
            norms.append({"id": f"fbih/{slug}#{ident(key)}" + (f".{n}" if n > 1 else ""), "article": cite(key), "modality": MODALITY[mod[0]],
                          "addressee": WHO.get(who, who), "action": action,
                          "conditions": listed(conditions) + [c for cs, _ in also for c in cs],
                          "values": pairs(values) | {k: v for _, vs in also for k, v in vs.items()},
                          "refs": [cite(full(r)) if r[0].isdigit() or ANNEX.fullmatch(r) else r for r in listed(refs)],
                          "quote": words(provision(entries, key), key, choice)})
            if mod.endswith("*"):
                records.append({"provision": cite(key), "status": "covered", "norms": [norms[-1]["id"]],
                                "note": f"Read in {issue}: the norm names every item of the list.", "issue": issue})
        for name, lines in (("norms", norms), ("coverage", records)):
            if lines:
                (act / f"{name}.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf-8")
        print(slug, len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
