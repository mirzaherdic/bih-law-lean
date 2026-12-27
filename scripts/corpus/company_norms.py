#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH Zakon o privrednim društvima (MH-2573).

  python3 scripts/corpus/company_norms.py [--draft]

The norms are written by hand, after reading each article, in company_norms/[0-9]_*.txt (read in name order), one line per norm:

  cite | modality | addressee | action | conditions | values | quote | further refs

- cite: article.paragraph.item ('57.3'; '73..a' is čl. 73 tač. a, an article without numbered paragraphs; '49' the whole article).
  Several norms on one provision are lines with the same cite. '*' before the cite: the norm names every item of the list, and a
  `covered` record says so. 'cite | - | note' is a `no_norm` record.
- modality: o obligation, x prohibition, p permission, d definition, c competence. Addressee: codes of WHO or words, joined by ';'.
- conditions, values ('k=v') and refs are separated by ';'.
- quote: left out, the whole provision; 'a...b' from the words a to the words b, 'a' alone to the end of its line.
- 'cite.@ | …': a list; '$' in its addressee or action is replaced by each following line '- item | text | conditions | values', one norm per item,
  with the list's own conditions, values and refs. An item with two letters ('aa') has no `tač.` form: its norm stands on the article.

Provisions of the act cited in the quote are added to `refs`. Both files are overwritten: run it again after a rebuild of the text.
--draft: only the articles written so far, nothing saved.
"""
import argparse
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import coverage  # noqa: E402
from insolvency_norms import refs_of  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

ACT = "fbih/zakon-o-privrednim-drustvima"
FOLDER = HERE.parents[1] / "corpus" / ACT
SOURCES = HERE / "company_norms"
ISSUE = "MH-2573"
WHO = {
    "LAW": "this Law", "CO": "company (društvo)", "MEM": "member of the company (član društva)", "F": "founder (osnivač)",
    "GP": "general partnership (društvo sa neograničenom solidarnom odgovornošću)", "PT": "member of a general partnership (član d.n.o.)",
    "LP": "limited partnership (komanditno društvo)", "GEN": "general partner (komplementar)", "LIM": "limited partner (komanditor)",
    "JSC": "joint-stock company (dioničko društvo)", "OJ": "open joint-stock company (otvoreno dioničko društvo)",
    "CJ": "closed joint-stock company (zatvoreno dioničko društvo)", "LLC": "limited liability company (društvo sa ograničenom odgovornošću)",
    "SH": "shareholder (dioničar)", "OWN": "owner of a share in the company (vlasnik udjela)",
    "GM": "general meeting (skupština)", "FM": "founding general meeting (osnivačka skupština)", "SB": "supervisory board (nadzorni odbor)",
    "SBM": "member of the supervisory board (član nadzornog odbora)", "SBP": "president of the supervisory board (predsjednik nadzornog odbora)",
    "MB": "management (uprava)", "MBM": "member of the management (član uprave)", "DIR": "director (direktor)",
    "AC": "audit committee (odbor za reviziju)", "AUD": "auditor (revizor)", "PRO": "procurator (prokurist)",
    "BODY": "competent body of the company (nadležni organ društva)", "SPEC": "person with special duties to the company (lice iz čl. 32 st. 1)",
    "RC": "registration court (registarski sud)", "CT": "court (sud)", "REG": "register of companies (registar društava)",
    "SEC": "Securities Commission (Komisija za vrijednosne papire FBiH)", "RVP": "Securities Registry (Registar vrijednosnih papira FBiH)",
    "ISS": "Register of issuers (Registar emitenata)", "CR": "creditor of the company (povjerilac društva)",
    "DOM": "controlling company (vladajuće društvo)", "DEP": "dependent company (zavisno društvo)", "ANY": "any person",
    "SEK": "secretary of the company (sekretar društva)", "GMP": "president of the general meeting (predsjednik skupštine)",
    "VC": "voting committee (odbor za glasanje)", "LIQ": "liquidator (likvidacioni upravnik)", "PX": "shareholder's proxy (punomoćnik dioničara)",
    "ST": "statute (statut)", "FA": "founding act (osnivački akt)", "FC": "founding contract (ugovor o osnivanju)",
}


def fields(line: str) -> list[str]:
    return ([x.strip() for x in line.split("|")] + [""] * 8)[:8]


def rows() -> list[list[str]]:
    """The lines of every source file as fields, each list written out."""
    out, head = [], None
    for path in sorted(SOURCES.glob("[0-9]_*.txt")):
        for line in path.read_text(encoding="utf8").split("\n"):
            if not line.strip() or line.startswith("#"):
                continue
            if line.startswith("- "):
                text, conditions, values = ([x.strip() for x in line[2:].split("|")] + ["", ""])[:3]
                item, text = text.split(" ", 1)
                out.append([head[0][:-1] + item, head[1], head[2].replace("$", text), head[3].replace("$", text), "; ".join(x for x in (head[4], conditions) if x),
                            "; ".join(x for x in (head[5], values) if x), "", head[7]])
                continue
            f = fields(line)
            if f[0].endswith(".@"):
                head = f if f[0].count(".") == 2 else [f[0][:-1] + ".@", *f[1:]]   # '73.@' as '73..@'
            else:
                out.append(f)
    return out


def build(acts: dict) -> tuple[list[dict], list[dict]]:
    names, norms, records, seen, last = list(acts), [], [], {}, 0
    for cite, mod, addressee, action, conditions, values, spec, more in rows():
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        if f"čl. {n}" not in acts or names.index(f"čl. {n}") < last:
            raise SystemExit(f"{cite}: no such article, or out of order")
        last = names.index(f"čl. {n}")
        paragraphs = acts[f"čl. {n}"]
        numbered = paragraphs[0].startswith("(1)")
        unit = check_norms.paragraph(paragraphs, st) if st else "\n".join(paragraphs)
        if (st and not numbered) or unit is None:
            raise SystemExit(f"{cite}: no such paragraph")
        if numbered and not st:
            raise SystemExit(f"{cite}: the article has numbered paragraphs")
        article = f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        if mod == "-":
            records.append({"provision": article, "status": "no_norm", "note": f"Read: {addressee}", "issue": ISSUE})
            continue
        if mod not in MODALITY or not action:
            raise SystemExit(f"{cite}: modality {mod!r}, action {action!r}")
        if item:
            found = check_norms.list_item_match(unit, item)
            if not found:
                raise SystemExit(f"{cite}: no such item")
            unit = found[1].strip()
            if len(item) > 1:   # items 'aa)' to 'mm)' (čl. 367) have no `tač.` form: the norm stands on the provision around them
                article, item = article.rsplit(" tač. ", 1)[0], ""
        if codes := [x for x in map(str.strip, addressee.split(";")) if x.isupper() and x not in WHO]:
            raise SystemExit(f"{cite}: unknown addressee {codes}")
        ident = f"{ACT}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[ident] = seen.get(ident, 0) + 1
        ident += f".{seen[ident]}" if seen[ident] > 1 else ""
        quote = re.sub(r"^\(\d+\)\s+", "", cut(unit, spec, cite))
        refs = [r for r in refs_of(quote, f"čl. {n}") if r != article] + [r.strip() for r in more.split(";") if r.strip()]
        norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                      "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()],
                      "values": {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())},
                      "refs": list(dict.fromkeys(refs)), "quote": quote})
        if covered:
            records.append({"provision": article, "status": "covered", "norms": [ident],
                            "note": f"Read in {ISSUE}: the norm names every item of the list", "issue": ISSUE})
    return norms, records


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--draft", action="store_true")
    draft = parser.parse_args().draft
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, (FOLDER / "articles.jsonl").open(encoding="utf8"))}
    norms, records = build(acts)
    print(f"{len(norms)} norms, {len(records)} coverage records")
    for file, lines in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (FOLDER / file).write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in lines), encoding="utf8")
    act = coverage.load(FOLDER)
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl") + act.problems
    problems += [f"{u.key}: {u.cls} ({u.why})" for e in act.entries for u in e.units if u.cls in ("unread", "ambiguous")]
    if draft:
        done = {n["article"].split(" st.")[0].split(" tač.")[0] for n in norms}
        problems = [p for p in problems if any(re.search(re.escape(a) + r"(?!\w)", p) for a in done)]
        for file in ("norms.jsonl", "coverage.jsonl"):
            (FOLDER / file).unlink()
    print("\n".join(problems) or "no problem, every unit read")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
