#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS law on companies (company.py, entry rs-companies; MH-2575: čl. 1 to 178, MH-2576: čl. 179 to 446).

  python3 scripts/corpus/rs_companies_norms.py

The norms are written by hand, after reading each article, in rs_companies_norms/<first>-<last>.txt, one line per norm:

  cite | modality | addressee | action | conditions | values | quote | further refs

- cite: article.paragraph ('13.4'; '175g.2'; '19' an article of one paragraph). Several norms on one provision are lines with the
  same cite. '*' before the cite: the norm names every item of the list, and a `covered` record says so. 'cite | - | note' is a
  `no_norm` record.
- modality: o obligation, x prohibition, p permission, d definition, c competence. Addressee: codes of WHO or words, joined by ';'.
- conditions, values ('k=v') and refs are separated by ';'. A condition or ref that starts with '~' is a code of SAID.
- quote: left out, the whole provision; 's2' its second sentence; 'a...b' from the words a to the words b, 'a' alone to the end of its line.
- 'cite.@ | …': a list; '$' in its action is replaced by each following line '- item text | conditions | values', one norm per item, with
  the list's own conditions and refs. The items are lettered in Cyrillic and have no `tač.` form (check_norms.py): their norms stand on
  the paragraph, the quote being the item. In the lines the letters are Latin ('đ', 'lj').

Provisions of the same act cited in the quote are added to `refs`. Both files are overwritten: run it again after a rebuild of the text.
A new file needs its row in ISSUES.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import coverage  # noqa: E402
import rs_insolvency_norms  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

NAME = "rs/zakon-o-privrednim-drustvima"
FOLDER = HERE.parents[1] / "corpus" / NAME
SOURCES = HERE / "rs_companies_norms"
ISSUES = {"1-47": "MH-2575", "48-98": "MH-2575", "99-130": "MH-2575", "131-178": "MH-2575",
          "179-240": "MH-2576", "241-292": "MH-2576", "293-337": "MH-2576", "338-367": "MH-2576", "368-416": "MH-2576",
          "417-440": "MH-2576", "441-446": "MH-2576"}   # file -> issue, in the act's order
WHO = {
    "LAW": "this Law", "ANY": "any person", "CO": "company (privredno društvo)", "F": "founder (osnivač)", "CR": "creditor of the company (povjerilac društva)",
    "GP": "general partnership (ortačko društvo)", "P": "partner of a general partnership (ortak)", "LP": "limited partnership (komanditno društvo)",
    "GEN": "general partner (komplementar)", "LIM": "limited partner (komanditor)", "PM": "partner, member or shareholder (ortak, član ili akcionar)",
    "D": "limited liability company (društvo sa ograničenom odgovornošću)", "M": "member of a limited liability company (član društva)",
    "MS": "members of a limited liability company (članovi društva)", "JSC": "joint-stock company (akcionarsko društvo)", "SHR": "shareholder (akcionar)",
    "A": "assembly of members (skupština članova)", "CH": "chair of the assembly (predsjedavajući skupštine)", "MB": "director or management board (direktor ili upravni odbor)",
    "DM": "director or members of the management board (direktor ili članovi upravnog odbora)", "B": "management board (upravni odbor)",
    "BM": "member of the management board (član upravnog odbora)", "PR": "president of the management board (predsjednik upravnog odbora)",
    "AU": "audit committee (odbor za reviziju)", "IA": "internal auditor (interni revizor)", "IND": "independent auditor (nezavisni revizor)",
    "FA": "founding act (osnivački akt)", "PA": "partnership agreement (ugovor ortaka)", "MA": "members' agreement (ugovor članova društva)",
    "REP": "representative of the company (zastupnik)", "PRO": "procurator (prokurista)", "PROC": "procuration (prokura)", "C": "competent court (nadležni sud)", "CEN": "Central Registry (Centralni registar)",
    "S": "share in a limited liability company (udio)", "OS": "own share of the company (sopstveni udio)", "CO-O": "co-owners of a share (suvlasnici udjela)",
    "DUT": "person with duties to the company (lice iz čl. 31 st. 1)", "BU": "business unit (poslovna jedinica, ogranak)", "NAME": "business name (poslovno ime)",
    "CAP": "basic capital (osnovni kapital)", "T": "third party (treće lice)", "MIN": "minutes (zapisnik)",
    # čl. 179 on
    "OC": "open joint-stock company (otvoreno akcionarsko društvo)", "CC": "closed joint-stock company (zatvoreno akcionarsko društvo)", "ST": "statute (statut)",
    "GM": "general meeting of shareholders (skupština akcionara)", "FM": "founding meeting (osnivačka skupština)", "PGM": "president of the general meeting (predsjednik skupštine)",
    "SUB": "subscriber of shares (upisnik akcija)", "PSH": "holder of preferred shares (akcionar sa povlašćenim akcijama)", "COW": "co-owners of a share (suvlasnici akcije)",
    "PX": "proxy of a shareholder (punomoćnik)", "KB": "custody bank (kastodi banka)", "VC": "voting committee (komisija za glasanje)", "SC": "Securities Commission (Komisija za hartije od vrijednosti)",
    "DIR": "director (direktor)", "CEO": "general director (generalni direktor)", "ED": "executive directors (izvršni direktori)", "EB": "executive board (izvršni odbor)",
    "SEC": "secretary of the company (sekretar)", "EC": "expert commissioner (stručni povjerenik)", "VAL": "authorised valuer (ovlašćeni procjenjivač)", "NOT": "notary (notar)",
    "RC": "registration court (registarski sud)", "LIQ": "company in liquidation (privredno društvo u likvidaciji)", "LA": "liquidation trustee (likvidacioni upravnik)",
    "ACQ": "acquiring company (društvo sticalac)", "MRG": "merged company (društvo prestalo pripajanjem)", "BUY": "buyer of minority shares (otkupilac)", "MINS": "minority shareholder (manjinski akcionar)",
}
SAID = {
    "~f": "the founding act does not provide otherwise", "~fp": "the founding act or the partnership agreement does not provide otherwise",
    "~fp67": "the founding act or the partnership agreement does not provide otherwise (čl. 67)", "~fp94": "the founding act or the partnership agreement does not provide otherwise (čl. 94)",
    "~fm": "the founding act or the members' agreement does not provide otherwise",
    "~fm5": "the founding act or the members' agreement does not provide otherwise (čl. 157 st. 5)",
    "~fm7": "the founding act or the members' agreement does not provide otherwise (čl. 155 st. 7)",
    "~law": "this Law does not provide otherwise",
    "~n": "the text names no actor (passive)", "~reg": "Zakon o registraciji poslovnih subjekata u Republici Srpskoj",
    "~oo": "Zakon o obligacionim odnosima", "~st": "Zakon o stečaju", "~sec": "law on the securities market",
    "~acc": "law on accounting and auditing", "~comp": "law on the protection of competition", "~not": "law on notaries",
}
LETTERS = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџш", "a b v g d đ e ž z i j k l lj m n nj o p r s t ć u f h c č dž š".split()))
LATIN = str.maketrans(LETTERS | {k.upper(): v.capitalize() for k, v in LETTERS.items()})


def fields(line: str) -> list[str]:
    return ([x.strip() for x in line.split("|")] + [""] * 8)[:8]


def rows_of(path: Path) -> list[list[str]]:
    """The lines as fields, the item of a list (or '') before them, each list written out."""
    rows, head = [], None
    for line in path.read_text(encoding="utf8").split("\n"):
        if not line.strip() or line.startswith("#"):
            continue
        if line.startswith("- "):
            text, conditions, values = ([x.strip() for x in line[2:].split("|")] + ["", ""])[:3]
            item, text = text.split(" ", 1)
            rows.append([item, head[0][:-2], head[1], head[2], head[3].replace("$", text), "; ".join(x for x in (head[4], conditions) if x),
                         "; ".join(x for x in (head[5], values) if x), "", head[7]])
            continue
        f = fields(line)
        if f[0].endswith(".@"):
            if "$" not in f[3]:
                raise SystemExit(f"{path.name} {f[0]}: a list without '$'")
            head = f
        else:
            rows.append(["", *f])
    return rows


def said(text: str) -> list[str]:
    return [SAID[x] if x.startswith("~") else x for x in (y.strip() for y in text.split(";")) if x]


def build(files: list[Path], acts: dict) -> tuple[list[dict], list[dict]]:
    names, norms, records, seen, last = list(acts), [], [], {}, 0
    for path in files:
        issue = ISSUES[path.stem]
        for item, cite, mod, addressee, action, conditions, values, spec, more in rows_of(path):
            covered, cite = cite.startswith("*"), cite.lstrip("*")
            n, st = (cite.split(".") + [""])[:2]
            where = f"{path.name} {cite} {item}".strip()
            if f"čl. {n}" not in acts or names.index(f"čl. {n}") < last:
                raise SystemExit(f"{where}: no such article, or out of order")
            last = names.index(f"čl. {n}")
            paragraphs = acts[f"čl. {n}"]
            if bool(st) != paragraphs[0].startswith("(1)"):
                raise SystemExit(f"{where}: {len(paragraphs)} paragraphs")
            unit = check_norms.paragraph(paragraphs, st) if st else "\n".join(paragraphs)
            if unit is None:
                raise SystemExit(f"{where}: no such paragraph")
            article = f"čl. {n}" + (f" st. {st}" if st else "")
            if mod == "-":
                records.append({"provision": article, "status": "no_norm", "note": f"Read: {addressee}", "issue": issue})
                continue
            if mod not in MODALITY or not action:
                raise SystemExit(f"{where}: modality {mod!r}, action {action!r}")
            unit, lead = re.sub(r"^\(\d+\)\s+", "", unit), ""
            if item:
                line = next((x for x in unit.split("\n") if ")" in x and x.split(")")[0].translate(LATIN) == item), None)
                if line is None:
                    raise SystemExit(f"{where}: no such item")
                quote, lead = line.split(") ", 1)[1], unit.split("\n")[0] + " "
            elif re.fullmatch(r"s\d", spec):
                quote = re.split(r"(?<=\.)\s+(?=[А-ЯЂЈЉЊЋЏ])", unit)[int(spec[1]) - 1]
            else:
                quote = cut(unit, spec, where)
            cited = lead + quote   # an item also refers to what the words above the list cite
            base = f"{NAME}#cl-{n}" + (f"-{st}" if st else "")
            seen[base] = seen.get(base, 0) + 1
            ident = base + (f".{seen[base]}" if seen[base] > 1 else "")
            vals = {k: int(v) if v.isdigit() else v for k, v in (x.strip().split("=", 1) for x in values.split(";") if x.strip())}
            refs = [r for r in rs_insolvency_norms.refs_of(cited.translate(LATIN), f"čl. {n}") if r != article] + said(more)
            norms.append({"id": ident, "article": article, "modality": MODALITY[mod],
                          "addressee": "; ".join(WHO.get(x.strip(), x.strip()) for x in addressee.split(";")), "action": action,
                          "conditions": said(conditions), "values": vals, "refs": list(dict.fromkeys(refs)), "quote": quote})
            if covered:
                records.append({"provision": article, "status": "covered", "norms": [ident],
                                "note": f"Read in {issue}: the norm names every item of the list", "issue": issue})
    return norms, records


def main() -> int:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    files = [SOURCES / f"{stem}.txt" for stem in ISSUES if (SOURCES / f"{stem}.txt").exists()]
    norms, records = build(files, acts)
    for file, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (FOLDER / file).write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in rows), encoding="utf8")
    print(f"{len(norms)} norms, {len(records)} coverage records")
    final = list(acts).index(norms[-1]["article"].split(" st.")[0])
    done = set(list(acts)[:final + 1])
    act = coverage.load(FOLDER)
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl") + act.problems
    problems += [f"no norm for {n}" for n in done - {x["article"].split(" st.")[0] for x in norms} if acts[n] != ["(брисано)"]]
    problems += [f"{u.key}: {u.cls} ({u.why})" for e in act.entries for u in e.units
                 if u.cls in ("unread", "ambiguous") and re.match(r"čl\. \d+\w*", u.key)[0] in done]
    print("\n".join(problems) or "no problem, every unit read")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
