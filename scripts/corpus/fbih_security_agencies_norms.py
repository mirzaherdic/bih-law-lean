#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH law on security agencies and decree on technical protection (MH-2978).

  python3 scripts/corpus/fbih_security_agencies_norms.py [--refs]

The norms are written by hand, after reading each article, in fbih_security_agencies_law_norms.txt and …_decree_norms.txt, one line per norm:
cite | modality | addressee | action | conditions | values | quote | refs. `cite` is article.paragraph.item ('11.1.3'; '4a' or '63..1' in an
article of one unnumbered paragraph); an item with no `tač.` form is '@' and its label ('21.1.@aa'): the norm is on the paragraph and its action
opens with the label. The quote 'a...b' runs from the words a to the words b, 'a' alone to the end of its line; left out, it is the whole unit, or
the lead-in of a unit with a list. The provisions a quote cites become refs; more can follow, and '=' before them replaces the ones read. In the
decree 'Z:26.2' is čl. 26 st. 2 of the law. '*' before a cite: the action names every item of the list (a `covered` record). 'F=500-2000' is
the range of a fine. --refs prints the refs beside the quotes that cite something, for review.
It overwrites both files of each act, so run it again after a rebuild of the text.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path[:0] = [str(HERE), str(HERE.parent)]
import check_norms  # noqa: E402
from rs_violence_weapons_norms import refs_of, value  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

ISSUE = "MH-2978"
LAW = "Zakon o agencijama i unutrašnjim službama za zaštitu ljudi i imovine"
COMMON = {
    "AG": "agency (agencija za zaštitu ljudi i imovine)", "SV": "internal guard service (unutrašnja zaštitarska služba)",
    "AGS": "agency or internal guard service (agencija ili zaštitarska služba)", "BR": "branch of an agency (podružnica)",
    "FM": "Federal Ministry of the Interior (Federalno ministarstvo unutrašnjih poslova)",
    "FMIN": "federal minister of the interior (federalni ministar unutrašnjih poslova)",
    "CA": "cantonal internal affairs authority (kantonalni organ unutrašnjih poslova)", "GOV": "Government of the FBiH (Vlada Federacije)",
    "LP": "legal person (pravno lice)", "LPS": "legal person with an internal guard service", "ADM": "administrative bodies and other institutions (organi uprave)",
    "AGL": "agency, or legal person with an internal guard service", "FO": "founder of the agency (osnivač)", "G": "guard (čuvar)",
    "RP": "responsible person of the agency (odgovorno lice)", "RPL": "responsible person in the legal person (odgovorno lice u pravnom licu)",
    "RPA": "responsible person of the agency or of the legal person with an internal guard service",
    "WORK": "person carrying out protection work (lice koje obavlja poslove zaštite)", "CAND": "candidate for the certificate (kandidat)",
    "CH": "chamber (komora)", "INS": "federal or cantonal inspector (inspektor)", "C": "court (sud)",
    "OWN": "owner or user of the premises (vlasnik ili korisnik objekta)", "OWNREP": "authorised representative of the user (ovlašteni predstavnik korisnika)",
    "RPAG": "responsible person of the agency that installed the system",
}
ACTS = {
    f"fbih/{slug}": (f"fbih_security_agencies_{name}_norms.txt", COMMON | {"LAW": this}) for slug, name, this in (
        ("zakon-o-agencijama-i-unutrasnjim-sluzbama-za-zastitu-ljudi-i-imovine", "law", "this Law"),
        ("uredba-o-poslovima-tehnicke-zastite", "decree", "this Decree"))
}


def plain(quote: str) -> str:
    """The quote with its citations written as refs_of reads them: Croatian words, '(1)' and '26.b' turned into 'stav 1.' and '26b'."""
    text = re.sub(r"\bčlan(?:ak|ka|ku|kom)\b", "član", quote)
    text = re.sub(r"\bstav(?:ak|ka|ku|kom)\b", "stav", text)
    text = re.sub(r"\btoč(?:ka|ke|ki|kom)\b", "tačka", text)
    text = re.sub(r"\bčl\. od\b", "čl.", text)
    text = re.sub(r"(\bst(?:av|\.)) \((\d+)\)(?: i \((\d+)\))?", lambda m: f"{m[1]} {m[2]}." + (f" i {m[3]}." if m[3] else ""), text)
    return re.sub(r"\b(\d+)\.([a-e])\b\.?", r"\1\2", text)


def law_ref(ref: str) -> str:
    n, st = (ref.removeprefix("Z:").split(".") + [""])[:2]
    return f"{LAW} čl. {n}" + (f" st. {st}" if st else "")


def build(act: str, source: str, who: dict[str, str], show: bool) -> list[str]:
    folder = HERE.parents[1] / "corpus" / act
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    by_position = json.loads((folder / "meta.json").read_text(encoding="utf8")).get("paragraphs_by_position")
    norms, records, seen = [], [], {}
    for line in (HERE / source).read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        fields = [x.strip() for x in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"too many fields: {line[:80]}")
        cite, mod, addressee, action, conditions, values, spec, more = (fields + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        cite, _, label = cite.partition(".@")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        article = f"čl. {n}"
        if bool(st) != (len(acts[article]) > 1 if by_position else acts[article][0].startswith("(1)")):
            raise SystemExit(f"{cite}: paragraph wanted or not wanted: {acts[article][0][:30]!r}")
        key = article + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
        unit = acts[article][int(st or 1) - 1]
        if st and not by_position and not unit.startswith(f"({st})"):
            raise SystemExit(f"{cite}: paragraph {st} is not at its position")
        if item or label:
            lines = unit.split("\n")
            starts = [i for i, x in enumerate(lines) if x.startswith(f"{item or label}) ")]
            if len(starts) != 1:
                raise SystemExit(f"{cite}: item found {len(starts)} times")
            end = next((i for i in range(starts[0] + 1, len(lines)) if re.match(r"\w{1,2}\) ", lines[i])), len(lines))
            unit = "\n".join(lines[starts[0]:end]).split(") ", 1)[1]
        if label:
            action = f"(tač. {label}) {action}"
        elif not spec and not covered and "\n" in unit:
            unit = unit.split("\n")[0]
        base = f"{act}#cl-{n}" + (f"-{st}" if st else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        quote = re.sub(r"^\(\d+\) ", "", cut(unit, spec, cite))
        conds, vals = [c.strip() for c in conditions.split(";") if c.strip()], {}
        for part in filter(None, (p.strip() for p in values.split(";"))):
            k, v = part.split("=", 1)
            vals |= dict(zip(("fine_min_km", "fine_max_km"), map(int, v.split("-")))) if k == "F" else {k: value(v)}
        given = [law_ref(r) if r.startswith("Z:") else r for r in filter(None, (x.strip() for x in more.lstrip("=").split(";")))]
        refs = given if more.startswith("=") else list(dict.fromkeys(refs_of(plain(quote), article) + given))
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod], "addressee": "; ".join(who.get(w.strip(), w.strip()) for w in addressee.split(";")),
                      "action": action, "conditions": conds, "values": vals, "refs": [r for r in refs if r != key], "quote": quote})
        if show and re.search(r"\b(član|stav|čl\.|st\.|tač|toč)", quote):
            print(f"{key}{' (given)' if more.startswith('=') else ''}: {norms[-1]['refs']}\n    {quote[:600]}")
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [nid], "note": f"Read in {ISSUE}: the norm's action names every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    for r in sorted({r for x in norms for r in x["refs"] if r.startswith("čl. ")}):   # each cited provision exists
        m = check_norms.ARTICLE.fullmatch(r)
        if not m or f"čl. {m['art']}" not in acts or check_norms.provision(acts[f"čl. {m['art']}"], m)[1]:
            print(f"{act}: ref {r} names no provision: {[x['id'].split('#')[1] for x in norms if r in x['refs']]}")
    print(f"{act}: {len(norms)} norms, {len(records)} coverage records")
    return check_norms.check(folder, folder / "norms.jsonl")


def main() -> int:
    problems = [p for act, (source, who) in ACTS.items() for p in build(act, source, who, "--refs" in sys.argv)]
    print("\n".join(problems) or "check_norms: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
