#!/usr/bin/env python3
"""Writes norms.jsonl (and coverage.jsonl) of the Covenant on Civil and Political Rights and the European Convention with
Protocols 1, 4, 7, 12 and 16 (human_rights_treaties.py; MH-2071), of the Covenant on Economic, Social and Cultural Rights
and the first protocols to both Covenants (social_rights_treaties.py; MH-2938), of the Convention on the Elimination of
Discrimination against Women (maternity_treaties.py; MH-2873) with its Optional Protocol (un_conventions.py; MH-2990), and of the conventions on the rights of the child, against
torture and on racial discrimination with their four protocols (human_rights_treaties.py; MH-2935).

  python3 scripts/corpus/human_rights_treaties_norms.py

The norms are written by hand, after reading each article, in human_rights_treaties_norms.txt: '@ <slug>' starts an act ('@ <slug> <issue>'
names the issue of its review records), then one line per norm: cite | modality | addressee | action | conditions | values | quote | refs. `cite` is '14.3.a' (čl. 14 st. 3
tač. a; in an article of one paragraph '25.a' is the item). `<cite> | KEEP` leaves the provision's norms as they are in
norms.jsonl (Covenant čl. 15 and Convention čl. 7, which BIH-2989 rests on). `10¶1 | - | note` writes a `no_norm` record on that unit. A `o*` modality also writes a `covered` record: the
action names every item. The quote: empty, the whole provision without its number; '^', its first line without the items;
'#2' or '#1-2', its sentences; '@b', the item printed 'b.', '@(ii)' or '@ii)' the one printed so (an item cited as 'tač.' keeps the points nested in it);
'a...b', from the words a to the words b; anything else, those words. Run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
STATE = HERE.parents[1] / "corpus" / "state"
ISSUE = "MH-2071"
MODALITY = {"o": "obligation", "x": "prohibition", "p": "permission", "d": "definition", "c": "competence"}
WHO = {
    "SP": "state party (država članica)", "HCP": "high contracting party (visoka strana ugovornica)", "AP": "any person",
    "ACC": "person charged with a criminal offence", "CIT": "citizen (građanin)", "ALI": "alien lawfully resident in the territory of the state",
    "SGU": "Secretary-General of the United Nations", "SGC": "Secretary General of the Council of Europe",
    "CES": "Committee on Economic, Social and Cultural Rights (Komitet)", "ESC": "Economic and Social Council (Ekonomski i socijalni savjet)",
    "HRC": "Human Rights Committee (Komitet)", "MEM": "members of the Human Rights Committee",
    "CHR": "chairman of the Human Rights Committee (predsjednik Komiteta)",
    "CC": "ad hoc Conciliation Commission (Komisija)", "MCC": "members of the ad hoc Conciliation Commission",
    "ECT": "European Court of Human Rights (Sud)", "PLE": "plenary European Court of Human Rights (Sud u Plenumu)",
    "JUD": "judges of the European Court of Human Rights", "SJ": "single judge (sudija pojedinac)",
    "T3": "committee of three judges (komitet)", "CHA": "Chamber (vijeće)", "GC": "Grand Chamber (Veliko vijeće)",
    "PCT": "President of the European Court of Human Rights", "COM": "Committee of Ministers (Komitet ministara)",
    "CDW": "Committee on the Elimination of Discrimination against Women (Komitet)",
    "MCD": "members of the Committee on the Elimination of Discrimination against Women",
    "CHD": "chairman of the Committee on the Elimination of Discrimination against Women (predsjednik Komiteta)",
    "CRC": "Committee on the Rights of the Child (Komitet za prava djeteta)", "MCR": "members of the Committee on the Rights of the Child",
    "CAT": "Committee against Torture (Komitet protiv torture)", "MCT": "members of the Committee against Torture",
    "CERD": "Committee on the Elimination of Racial Discrimination (Komitet)",
    "MCE": "members of the Committee on the Elimination of Racial Discrimination", "ERC": "ad hoc Conciliation Commission (Komisija)",
    "SPT": "Subcommittee on Prevention (Potkomitet za sprečavanje)", "NPM": "national preventive mechanism (nacionalni mehanizam za sprečavanje)",
    "GA": "General Assembly of the United Nations (Generalna skupština)", "SPA": "specialised agencies (specijalizirane agencije)",
    "REQ": "requesting court or tribunal (sud ili tribunal koji traži mišljenje)",
}
CONVENTION = "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
SENTENCE = re.compile(r"(?<=[.])\s+(?=[A-ZČĆĐŠŽ])")


def cite(text: str) -> str:
    """'14.3.a' as 'čl. 14 st. 3 tač. a'."""
    art, *rest = text.split(".")
    return f"čl. {art}" + "".join(f" st. {r}" if r.isdigit() else f" tač. {r}" for r in rest)


def ref(text: str) -> str:
    return cite(text) if text[0].isdigit() else re.sub(r"^CONV\b", CONVENTION, text)


def item(lines: list[str], letter: str, key: str) -> str:
    """Item '(a)', else 'a)', else 'a.' without its letter, with the points of another form nested in it ('(i)', 'i)', 'a.')."""
    for form in (r"\({}\) ", r"{}\) ", r"{}\. "):
        at = [i for i, x in enumerate(lines) if re.match(form.format(letter), x)]
        if at:
            break
    if len(at) != 1:
        sys.exit(f"{key}: item not found once")
    end = at[0] + 1
    while end < len(lines) and re.match(r"\(?[ivx]+[).] |[a-z]\. ", lines[end]) and not re.match(form.format(chr(ord(letter) + 1)), lines[end]):
        end += 1
    return re.sub(r"^\(?[a-z][).] ", "", "\n".join(lines[at[0]:end]))


def provision(entry: dict, key: str) -> str:
    """The text of the provision `key` names, without its number or letter."""
    _, *rest = key.split(".")
    pars = entry["paragraphs"]
    par = pars[0]
    if rest and rest[0].isdigit():  # the paragraph printed with that number (after a lead-in), else the one in that place
        par = next((p for p in pars if p.startswith(f"{rest[0]}. ")), None) or pars[int(rest[0]) - 1]
    if len(pars) > 1 and not rest:
        sys.exit(f"{entry['article']}: cite the paragraph")
    if rest and not rest[-1].isdigit():
        return item(par.split("\n"), rest[-1], key)
    return re.sub(r"^\d+\. ", "", par)


def quote(entry: dict, key: str, choice: str) -> str:
    text = provision(entry, key)
    if not choice:
        return text
    if choice == "^":
        return text.split("\n")[0]
    if choice[0] == "#":
        first, _, last = choice[1:].partition("-")
        parts = SENTENCE.split(text)
        return " ".join(parts[int(first) - 1:int(last or first)])
    if choice[0] == "@":
        label = choice[1:] + (" " if choice.endswith(")") else ". ")
        lines = [x for x in text.split("\n") if x.startswith(label)]
        if len(lines) != 1:
            sys.exit(f"{key} {choice}: item not found once")
        return lines[0][len(label):]
    start, dots, end = choice.partition("...")
    if text.count(start) < 1:
        sys.exit(f"{key}: no {start!r}")
    i = text.index(start)
    if not dots:
        return start
    j = text.find(end, i)
    if j < 0:
        sys.exit(f"{key}: no {end!r}")
    return text[i:j + len(end)]


def value(text: str):
    return int(text) if text.isdigit() else text


def norm(slug: str, entry: dict, fields: list[str], n: int) -> dict:
    key, mod, who, action, conditions, values, choice, refs = fields
    article = cite(key)
    ident = "cl-" + "-".join(p if p.isdigit() else f"t{p}" for p in key.split("."))
    found, last = {}, None
    for piece in filter(None, values.split(", ")):  # a comma inside deadline_from stays in it
        k, eq, v = piece.partition("=")
        if eq:
            found[k], last = v, k
        else:
            found[last] += ", " + piece
    return {"id": f"state/{slug}#{ident}" + (f".{n}" if n > 1 else ""), "article": article, "modality": MODALITY[mod[0]],
            "addressee": "; ".join(WHO.get(w.strip(), w.strip()) for w in who.split(";")), "action": action, "conditions": [c.strip() for c in conditions.split(";") if c.strip()],
            "values": {k: value(v) for k, v in found.items()}, "refs": [ref(r.strip()) for r in refs.split(";") if r.strip()],
            "quote": quote(entry, key, choice)}


def main() -> int:
    acts: dict[str, list[list[str]]] = {}
    issues: dict[str, str] = {}
    for line in (HERE / "human_rights_treaties_norms.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            slug, _, issue = line[2:].strip().partition(" ")
            rows, issues[slug] = acts.setdefault(slug, []), issue or ISSUE
        elif line and not line.startswith("#"):
            fields = [f.strip() for f in line.split("|")]
            if len(fields) > 8:
                sys.exit(f"too many fields: {line}")
            rows.append(fields + [""] * (8 - len(fields)))
    for slug, rows in acts.items():
        act = STATE / slug
        entries = {e["article"]: e for e in map(json.loads, (act / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
        path = act / "norms.jsonl"
        old = path.read_text(encoding="utf-8").splitlines() if path.exists() else []
        out, records, seen = [], [], {}
        for f in rows:
            if f[1] == "KEEP":
                kept = [x for x in old if re.match(rf"{re.escape(cite(f[0]))}(?: |$)", json.loads(x)["article"])]
                if not kept:
                    sys.exit(f"{slug} čl. {f[0]}: nothing to keep")
                out += kept
                continue
            if f[1] == "-":
                records.append(json.dumps({"provision": f"čl. {f[0].replace('¶', ' ¶')}", "status": "no_norm", "note": f[2], "issue": issues[slug]}, ensure_ascii=False))
                continue
            seen[f[0]] = seen.get(f[0], 0) + 1
            n = norm(slug, entries[cite(f[0].split('.')[0])], f, seen[f[0]])
            out.append(json.dumps(n, ensure_ascii=False))
            if f[1].endswith("*"):
                records.append(json.dumps({"provision": n["article"], "status": "covered", "norms": [n["id"]],
                                           "note": "Read: the action names every item of the list.", "issue": issues[slug]}, ensure_ascii=False))
        path.write_text("\n".join(out) + "\n", encoding="utf-8")
        if records:
            (act / "coverage.jsonl").write_text("\n".join(records) + "\n", encoding="utf-8")
        print(slug, len(out), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
