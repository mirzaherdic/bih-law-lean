#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the house rules of the prisons in Sarajevo and Zenica (fbih_prison_house_rules.py; MH-2959).

  python3 scripts/corpus/fbih_prison_house_rules_norms.py

The norms are written by hand, after reading each article, in fbih_prison_house_rules_norms_sarajevo.txt and …_zenica.txt, one per line:
cite | modality | addressee | action | conditions | values | quote | further refs, with the quote rules of state_police_officers_norms.py
(no quote: the whole provision; 'a...b': from a to b; 'a': from a to the end of its line).

- cite: '14.2' (čl. 14 st. 2; in Zenica by position), '14' (an article of one unnumbered paragraph), '63.1.ta' (st. 1 tač. a), '58.¶6' (the
  sixth paragraph, which no 'st.' reaches: the norm sits on the article). '*' before it: the norm names every item of a list that has no
  'tač.' form (dashes, '1.'), and the script writes a `covered` record.
- addressee: codes of WHO. Condition '~': "the text names no actor (passive)". Reference 'L čl. 100': the law on execution, 'M': the law on
  juveniles. 'prethodni stav / član' is resolved by position; '! …' gives all references by hand.

Run it again after a rebuild of the text: it overwrites both files.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
import coverage  # noqa: E402
import state_police_officers_norms as writer  # noqa: E402
from fbih_prison_house_rules import SARAJEVO, ZENICA  # noqa: E402

FBIH = HERE.parents[1] / "corpus" / "fbih"
ISSUE = "MH-2959"
PASSIVE = "the text names no actor (passive)"
TITLES = {"L": "Zakon o izvršenju krivičnih sankcija u Federaciji Bosne i Hercegovine",
          "M": "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku"}
WHO = {
    "RB": "this Rulebook", "C": "convicted person (osuđeni)", "PA": "prison administration (ustanova za izdržavanje kazne)",
    "D": "prison director (rukovodilac / direktor ustanove)", "DD": "deputy prison director (zamjenik direktora)",
    "O": "prison official (službena osoba ustanove)", "DR": "prison doctor (ljekar ustanove)", "G": "prison guard (stražar)",
    "GS": "shift leader of the guards (vođa smjene zatvorske policije-straže)",
    "DC": "disciplinary commission (disciplinska komisija ustanove)",
    "DP": "president of the disciplinary commission or panel (predsjednik disciplinske komisije, odnosno disciplinskog vijeća)",
    "FM": "Federal Minister of Justice (federalni ministar pravde)", "MJ": "Federal Ministry of Justice (Federalno ministarstvo pravde)",
    "T": "treatment sector (sektor za odgoj / tretman)", "SS": "security sector (sektor za poslove osiguranja)",
    "HS": "health care sector (sektor za zdravstvenu zaštitu)", "ES": "economic affairs sector (sektor za ekonomske poslove)",
    "AT": "assistant director for treatment (pomoćnik direktora za odgoj / tretman)", "ED": "educator (odgajatelj)",
    "WI": "work instructor (radni instruktor)", "MT": "micro-team (mikro-tim)",
    "AU": "admission unit (prijemno odjeljenje / odsjek za prijem i opservaciju)",
    "RU": "records unit (odsjek za vođenje matične evidencije)", "RO": "registry of the prison (pisarnica)",
    "SW": "social worker (socijalni radnik)", "MTN": "medical technician (medicinski tehničar)",
    "HC": "hygiene commission (komisija za održavanje higijene)", "DM": "commission for damage (komisija za naknadu štete)",
    "LA": "official giving legal aid (službena osoba za pružanje pravne pomoći)",
    "PP": "person proposing the disciplinary procedure (podnosilac prijedloga)",
    "CR": "conditionally released person (uvjetno otpuštena osoba)", "CM": "convicted minor (osuđeni maloljetnik)",
}


def provision(paragraphs: list[str], cite: str) -> tuple[str, str, str]:
    """`article` value, id suffix and text of a cited provision."""
    number, *rest = cite.split(".")
    item = rest.pop()[1:] if rest and rest[-1].startswith("t") else None
    st = rest[0] if rest else None
    if st and st.startswith("¶"):
        text, st = paragraphs[int(st[1:]) - 1], None
    elif st:
        text = check_norms.paragraph(paragraphs, st)
        if text is None or len(paragraphs) == 1 and not text.startswith("(1)"):
            raise SystemExit(f"{cite}: no such paragraph")
    elif len(paragraphs) > 1 or paragraphs[0].startswith("(1)"):
        raise SystemExit(f"{cite}: name the paragraph")
    else:
        text = paragraphs[0]
    text = re.sub(r"^\(\d+\) ", "", text)
    if item:
        match = check_norms.list_item_match(text, item)
        if not match:
            raise SystemExit(f"{cite}: no such item")
        text = match[1].strip().rstrip(";,. ")
    return (f"čl. {number}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else ""),
            f"cl-{number}" + (f"-{st}" if st else "") + (f"-t{item}" if item else ""), text)


def references(quote: str, article: str, more: str, acts: dict) -> list[str]:
    given = [re.sub(r"^([LM])(?= |$)", lambda m: TITLES[m[1]], r.strip()) for r in more.lstrip("! ").split(";") if r.strip()]
    if more.startswith("!"):
        return given
    number, _, st = article.split(" tač. ")[0].removeprefix("čl. ").partition(" st. ")
    text = re.sub(r"\b(stav\w*|tačk\w*) ((?:\d+\.?(?:, | i )?)+)(?= ?(?:član|ov))", lambda m: f"{m[1]} " + re.sub(r"(\d+)\.?", r"(\1)", m[2]), quote)
    found = writer.refs_of(text, f"čl. {number}")
    if st and int(st) > 1 and re.search(r"prethodn\w+ stav", quote):
        found.append(f"čl. {number} st. {int(st) - 1}")
    if re.search(r"prethodn\w+ član", quote):
        found.append(f"čl. {int(number) - 1}")
    out = []
    for ref in found:   # a reference to an item or paragraph the act does not have is cut back to what it has
        while ref and (ref not in acts) and check_norms.provision(acts.get(ref.split(" st. ")[0], [""]), check_norms.ARTICLE.fullmatch(ref))[1]:
            ref = ref.rpartition(" tač. ")[0] or ref.rpartition(" st. ")[0]
        if ref and ref.split(" st. ")[0] in acts and ref != article:
            out.append(ref)
    return list(dict.fromkeys(out + given))


def value(text: str) -> int | float | str:
    return int(text) if re.fullmatch(r"\d+", text) else float(text) if re.fullmatch(r"\d+\.\d+", text) else text


def build(slug: str, source: Path) -> list[str]:
    folder = FBIH / slug
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in source.read_text(encoding="utf8").split("\n"):
        if not line or line.startswith("#"):
            continue
        fields = [f.strip() for f in line.split("|")]
        if len(fields) > 8:
            raise SystemExit(f"too many fields: {line}")
        cite, modality, addressee, action, conditions, values, spec, more = fields + [""] * (8 - len(fields))
        listed, cite = cite.startswith("*"), cite.lstrip("*")
        for code in addressee.split(";"):
            if re.match(r"[A-Z]+$", code.strip()) and code.strip() not in WHO:
                raise SystemExit(f"{cite}: unknown addressee {code}")
        article, suffix, text = provision(acts[f"čl. {cite.split('.')[0]}"], cite)
        seen[suffix] = seen.get(suffix, 0) + 1
        nid = f"fbih/{slug}#{suffix}" + (f".{seen[suffix]}" if seen[suffix] > 1 else "")
        quote = writer.cut(text, spec, f"{slug} {cite}")
        norms.append({"id": nid, "article": article, "modality": writer.MODALITY[modality], "addressee": writer.who(addressee), "action": action,
                      "conditions": [PASSIVE if c.strip() == "~" else c.strip() for c in conditions.split(";") if c.strip()],
                      "values": {k.strip(): value(v.strip()) for k, _, v in (p.partition("=") for p in values.split(";") if p.strip())},
                      "refs": references(quote, article, more, acts), "quote": quote})
        if listed:
            records.append({"provision": article, "status": "covered", "norms": [nid],
                            "note": f"Read in {ISSUE}: the norm's action or conditions name every item of the list", "issue": ISSUE})
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        if rows:
            (folder / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    print(f"{slug}: {len(norms)} norms, {len(records)} coverage records")
    return check_norms.check(folder, folder / "norms.jsonl") + coverage.ActCoverage(folder).problems


def main() -> int:
    writer.WHO = WHO
    problems = []
    for slug, name in ((SARAJEVO, "sarajevo"), (ZENICA, "zenica")):
        source = HERE / f"fbih_prison_house_rules_norms_{name}.txt"
        if source.exists():
            problems += build(slug, source)
    print("\n".join(problems) or "check_norms, coverage records: no problem")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
