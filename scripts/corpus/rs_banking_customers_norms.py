#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of eight acts of the RS Banking Agency on bank customers and the ombudsman (rs_banking_customers.py; MH-3423)
and of six on reports, interbank fees, the register, the statement of assets and the Investment-Development Bank (MH-3424);
also those of the law on payment services (MH-3440).

  python3 scripts/corpus/rs_banking_customers_norms.py

The norms are written by hand, after reading each article, in rs_banking_customers_norms.txt, rs_banking_reports_norms.txt and rs_payment_services_norms.txt: '@ <slug> <issue>' starts an act, then one line
per norm: cite | modality | addressee | action | conditions | values | quote | refs, as in recognition_treaties_norms.py ('4/2' is čl. 4 st. 2,
'5//1' čl. 5 tač. 1); 'P1/3' is row 3 of Prilog 1, 'O' the entry Obrazac. A `*` after the modality also writes a `covered` record: the norm
names every item of the list. `cite* | - | note | id-suffixes` writes a `covered` record for a list that several norms carry. The quote: empty,
the whole provision without its label; '^', its first line; '#2' or '#1-2', its sentences; 'a...b', from the words a to the words b;
anything else, those words.
"""
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from check_norms import list_item, paragraph  # noqa: E402
from human_rights_treaties_norms import MODALITY  # noqa: E402
from recognition_treaties_norms import SENTENCE, split  # noqa: E402
from recognition_treaties_norms import cite as article_cite  # noqa: E402

SOURCES = [Path(__file__).with_name(f"rs_{part}_norms.txt") for part in ("banking_customers", "banking_reports", "payment_services")]
RS = Path(__file__).resolve().parents[2] / "corpus" / "rs"
WHO = {
    "BK": "bank (banka)", "AG": "banking agency (Agencija za bankarstvo RS)", "AB": "Agency's management board (Upravni odbor Agencije)",
    "OMB": "ombudsman for banking (Ombudsman za bankarski sistem)", "CL": "client (klijent)", "USR": "client (korisnik)",
    "PRO": "financial service provider (davalac usluge)", "PAR": "party to the mediation (stranka u postupku posredovanja)",
    "ORG": "organisational unit in RS of a bank seated in the FBiH or Brčko District (organizacioni dio)",
    "MEM": "member of a bank's organ (član uprave / nadzornog odbora)", "DIR": "Agency's director (direktor Agencije)",
    "EMP": "Agency employee (ovlašćena lica Agencije)", "IRB": "Investment-Development Bank of RS (Investiciono-razvojna banka)",
    "LAW": "this Law (ovaj zakon)", "PSP": "payment service provider (pružalac platnih usluga)",
    "PSU": "payment service user (korisnik platnih usluga)", "PSPR": "payment service provider (of the payer; platioca)",
    "PSPE": "payment service provider (of the payee; primaoca plaćanja)", "PR": "payer (platilac)", "PE": "payee (primalac plaćanja)",
    "CON": "consumer (potrošač)", "PI": "payment institution (platna institucija)", "HPI": "hybrid payment institution (hibridna platna institucija)",
    "ASP": "account servicing payment service provider (pružalac platnih usluga koji vodi račun)",
    "PISP": "payment initiation service provider (pružalac usluge iniciranja plaćanja)",
    "AISP": "account information service provider (pružalac usluge pružanja informacija o računu)",
    "CIP": "payment service provider (issuing card-based payment instruments)", "ISS": "payment service provider (issuing the payment instrument)",
    "NPSP": "payment service provider (new, in account switching; novi)",
    "PPSP": "payment service provider (previous, in account switching; prethodni)",
    "EMI": "electronic money company (društvo za izdavanje elektronskog novca)", "POST": "public postal operator (javni poštanski operater)",
    "MPI": "member of a payment institution's management organ (član organa upravljanja)", "MGR": "manager of a payment institution (rukovodilac)",
    "ACQ": "acquirer (sticalac kvalifikovanog učešća)", "QH": "qualifying holder (lice sa kvalifikovanim učešćem)",
    "AGT": "agent of a payment institution (zastupnik)", "AUD": "external auditor (privredno društvo za reviziju)",
    "MIN": "minister of finance (ministar finansija)", "SEC": "person bound by business secrecy (obveznik čuvanja poslovne tajne)",
    "SUP": "supervised entity (subjekt nadzora)", "OP": "payment system operator (upravljač platnog sistema)",
    "PART": "payment system participant (učesnik u platnom sistemu)", "SA": "settlement agent (agent za poravnanje)",
    "CLR": "clearing organisation (obračunska organizacija)",
}
LABEL = re.compile(r"^(\(\d+\)|\d+[.)])\s+")


def cite(key: str) -> str:
    if key == "O":
        return "Obrazac"
    return f"Prilog 1 tač. {key[3:]}" if key.startswith("P1/") else article_cite(key)


def ident(key: str) -> str:
    if key == "O":
        return "obrazac"
    if key.startswith("P1/"):
        return f"prilog-1-t{key[3:]}"
    art, st, item = split(key)
    return f"cl-{art}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")


def provision(entries: dict[str, dict], key: str) -> str:
    if key == "O":
        return "\n".join(entries["Obrazac"]["paragraphs"])
    if key.startswith("P1/"):
        row = next(p for p in entries["Prilog 1"]["paragraphs"] if p.startswith(key[3:] + ". |"))
        return row.split(" | ", 1)[1]
    art, st, item = split(key)
    paragraphs = entries[f"čl. {art}"]["paragraphs"]
    if not st and len(paragraphs) > 1:
        sys.exit(f"{key}: cite the paragraph")
    text = paragraph(paragraphs, st) if st else paragraphs[0]
    if text and item:
        text = list_item(text, item)
    if not text:
        sys.exit(f"{key}: no such provision")
    return LABEL.sub("", text.strip(), count=1)


def quote(text: str, key: str, choice: str) -> str:
    if not choice:
        return text
    if choice == "^":
        return text.split("\n")[0]
    if re.fullmatch(r"#\d(-\d)?", choice):
        first, _, last = choice[1:].partition("-")
        return " ".join(SENTENCE.split(text)[int(first) - 1:int(last or first)])
    start, dots, end = choice.partition("...")
    i = text.find(start)
    j = text.find(end, i + len(start)) if dots else i
    if i < 0 or j < 0:
        sys.exit(f"{key}: no {choice!r}")
    return text[i:j + len(end)] if dots else start


def value(text: str) -> int | float | str:
    return int(text) if text.isdigit() else float(text) if re.fullmatch(r"\d+\.\d+", text) else text


def main() -> int:
    acts: dict[str, tuple[str, list[list[str]]]] = {}
    for line in (x for source in SOURCES for x in source.read_text(encoding="utf-8").splitlines()):
        if line.startswith("@ "):
            slug, issue = line[2:].split()
            rows = acts.setdefault(slug, (issue, []))[1]
        elif line and not line.startswith("#"):
            fields = [f.strip() for f in line.split("|")]
            if len(fields) > 8:
                sys.exit(f"too many fields: {line}")
            rows.append(fields + [""] * (8 - len(fields)))
    for slug, (issue, rows) in acts.items():
        act, norms, records, seen = RS / slug, [], [], {}
        entries = {e["article"]: e for e in map(json.loads, (act / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
        for key, mod, who, action, conditions, values, choice, refs in rows:
            if mod == "-":
                ids = [f"rs/{slug}#{ident(key.rstrip('*'))}{s.strip()}" for s in action.split(",")]
                records.append({"provision": cite(key.rstrip("*")), "status": "covered", "norms": ids, "note": who, "issue": issue})
                continue
            seen[key] = n = seen.get(key, 0) + 1
            pairs = (v.strip().partition("=") for v in values.split(",") if v.strip())
            norms.append({"id": f"rs/{slug}#{ident(key)}" + (f".{n}" if n > 1 else ""), "article": cite(key), "modality": MODALITY[mod[0]],
                          "addressee": WHO.get(who, who), "action": action,
                          "conditions": [c.strip() for c in conditions.split(";") if c.strip()],
                          "values": {k: value(v) for k, _, v in pairs},
                          "refs": [cite(r.strip()) if r.strip()[0].isdigit() else r.strip() for r in refs.split(";") if r.strip()],
                          "quote": quote(provision(entries, key), key, choice)})
            if mod.endswith("*"):
                records.append({"provision": cite(key), "status": "covered", "norms": [norms[-1]["id"]],
                                "note": "Read: the norm names every item of the list.", "issue": issue})
        for name, lines in (("norms", norms), ("coverage", records)):
            if lines:
                (act / f"{name}.jsonl").write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf-8")
        print(slug, len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
