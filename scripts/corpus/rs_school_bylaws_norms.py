#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of eight RS bylaws on primary schools and adult education (MH-3465).

  python3 scripts/corpus/rs_school_bylaws_norms.py [--refs]

The norms are written by hand, after reading each article, in rs_school_bylaws_norms.txt, one line per norm, under
'== <act> | <law it implements>':
cite | modality | addressee | action | conditions | values | quote | further refs. `cite` is article, article.paragraph or
article.paragraph.item (`5..3`: item 3 of an article without numbered paragraphs); `3.~5` is the fifth entry of an article that has
no "st." form (a repeated printed number), cited as the article. A leading '*' says that the action or the conditions hold every item of
the paragraph: a `covered` record is written. A quote left out is the whole provision (a paragraph's opening words when its items have
norms of their own); 'a...b' runs from the words a to the words b of it. Conditions, values and refs are separated by ';'.
The provisions of the act the quote cites become refs; further refs that open with '=' replace them; 'L 127 st. 5' is the law it
implements. Running it again overwrites the files. --refs prints the refs found.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402
from rs_hunting_norms import value  # noqa: E402
from state_police_officers_norms import MODALITY, cut  # noqa: E402

ISSUE = "MH-3465"
PREFIX = "pravilnik-o-"
WHO = {
    "PR": "this Pravilnik", "S": "school", "D": "school (director; direktor)", "SB": "school (school board; školski odbor)",
    "SBP": "school (school board; president; predsjednik školskog odbora)", "SBM": "school board member (član školskog odbora)",
    "SEC": "school (secretary; sekretar)", "TC": "school (teachers' council; nastavničko vijeće)",
    "PC": "school (parents' council; savjet roditelja)", "PUC": "school (pupils' council; savjet učenika)",
    "EMP": "school employee (radnik škole)", "TEAM": "school (school professional team; stručni tim škole)",
    "LEAD": "teacher or professional associate (trip leader; stručni vođa puta)", "PAR": "parent", "P": "pupil",
    "CT": "teacher (class teacher; odjeljenjski starješina)",
    "M": "minister (ministar prosvjete i kulture)", "MIN": "ministry (Ministarstvo prosvjete i kulture RS)",
    "GOV": "government (Vlada Republike Srpske)", "RPZ": "pedagogical institute (Republički pedagoški zavod; Zavod)",
    "INSP": "educational inspector (inspekcija)", "TU": "trade union (sindikat)", "FO": "founder (osnivač)",
    "LSG": "local self-government unit (jedinica lokalne samouprave)",
    "CD": "candidate for appointment (director; kandidat za direktora)",
    "K": "selection committee (komisija za prijem radnika)", "JA": "job applicant (kandidat)",
    "ISS": "issuer of the certificate of service (educational institution or employer)",
    "TA": "tourist agency (turistička agencija; ponuđač)", "CA": "carrier (prevoznik; ponuđač)",
    "TK": "selection committee (komisija za izbor turističke agencije, odnosno prevoznika)",
    "Z": "adult education institute (Zavod za obrazovanje odraslih)",
    "ZD": "adult education institute (director; direktor Zavoda)",
    "ZR": "adult education institute (person authorised to keep the Register; lice ovlašćeno za vođenje Registra)",
    "ZK": "selection committee (konkursna komisija Zavoda)", "O": "adult education provider (organizator obrazovanja odraslih)",
    "AL": "adult learner (polaznik)", "EC": "Examination Centre (Ispitni centar, organisational unit of the Zavod)",
    "EK": "examination committee (ispitna komisija)", "EKM": "examination committee member",
    "REG": "Register of adult education providers (Registar)", "DOC": "public document (javna isprava)",
}


def refs_of(text: str, article: str) -> list[str]:
    """The provisions of the same act the quote cites: 'члана 12. став 12. овог правилника', 'из става 1. тачка 4) овог члана'."""
    out = []
    for m in re.finditer(r"(?:члан[а-я]* (?P<a>\d+[a-zа-ш]?)\.?)?(?: ?(?:став[а-я]*|ст\.) (?P<s>\d+(?:(?:\.,|,|\.? и|\. и) ?\d+)*)\.?)?"
                         r"(?: (?:тачк[а-я]*|т\.) (?P<t>\d+)\))? ов(?:ог|им) (?P<w>члан|правилник)", text):
        if (m["w"] == "правилник") != bool(m["a"]) or not (m["a"] or m["s"]):
            continue
        for s in re.findall(r"\d+", m["s"] or "") or [""]:
            out.append(f"čl. {m['a'] or article}" + (f" st. {s}" if s else "") + (f" tač. {m['t']}" if m["t"] else ""))
    return list(dict.fromkeys(out))


def build(act: str, law: str, lines: list[str], show: bool) -> list[str]:
    folder = HERE.parents[1] / "corpus" / "rs" / (PREFIX + act)
    full = f"rs/{PREFIX}{act}"
    texts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(folder / "articles.jsonl", encoding="utf8"))}
    norms, records, seen = [], [], {}
    for line in lines:
        cite, mod, who, action, conditions, values, spec, more = ([x.strip() for x in line.split("|")] + [""] * 8)[:8]
        covered, cite = cite.startswith("*"), cite.lstrip("*")
        n, st, item = (cite.split(".") + ["", ""])[:3]
        article, paragraphs = f"čl. {n}", texts[f"čl. {n}"]
        if bool(st) != (len(paragraphs) > 1):
            raise SystemExit(f"{act} {cite}: {len(paragraphs)} paragraphs")
        place = "" if st.startswith("~") else st
        unit = paragraphs[int(st[1:]) - 1] if st.startswith("~") else check_norms.paragraph(paragraphs, st) if st else paragraphs[0]
        key = article + (f" st. {place}" if place else "")
        if item:
            unit = check_norms.list_item_match(unit, item)[1].strip()
            key += f" tač. {item}"
        else:
            unit = re.sub(r"^\(\d+\) ", "", unit)
        quote = cut(unit, spec, f"{act} {cite}")
        refs = [] if more.startswith("=") else refs_of(quote, n)
        if show and (refs or "члан" in quote or "став" in quote):
            print(cite, refs, "|", more, "|", " / ".join(re.findall(r".{0,40}(?:члан|став|ст\.).{0,40}", quote))[:200])
        refs += [re.sub(r"^L (?=\d)", f"{law} čl. ", r.strip()) for r in more.lstrip("=").split(";") if r.strip()]
        base = f"{full}#cl-{n}" + (f"-{place}" if place else "") + (f"-t{item}" if item else "")
        seen[base] = seen.get(base, 0) + 1
        nid = base + (f".{seen[base]}" if seen[base] > 1 else "")
        vals = {k.strip(): value(v.strip()) for k, v in (p.split("=", 1) for p in values.split(";") if p.strip())}
        norms.append({"id": nid, "article": key, "modality": MODALITY[mod], "addressee": WHO.get(who, who), "action": action,
                      "conditions": [c.strip() for c in conditions.split(";") if c.strip()], "values": vals,
                      "refs": [r for r in dict.fromkeys(refs) if r != key], "quote": quote})
        if covered:
            records.append({"provision": key, "status": "covered", "norms": [nid],
                            "note": "Read: the norm's action or conditions hold every item of the list", "issue": ISSUE})
    for name, rows in (("norms", norms), ("coverage", records)):
        (folder / f"{name}.jsonl").unlink(missing_ok=True)
        if rows:
            (folder / f"{name}.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    problems = check_norms.check(folder, folder / "norms.jsonl")
    print("\n".join(problems) or f"{full}: {len(norms)} norms, {len(records)} records; check_norms: no problem")
    return problems


def main() -> int:
    acts: dict[tuple[str, str], list[str]] = {}
    for line in (HERE / "rs_school_bylaws_norms.txt").read_text(encoding="utf8").split("\n"):
        if line.startswith("== "):
            act, law = (x.strip() for x in line[3:].split("|"))
            acts[act, law] = lines = []
        elif line and not line.startswith("#"):
            lines.append(line)
    return 1 if [p for (act, law), lines in acts.items() for p in build(act, law, lines, "--refs" in sys.argv)] else 0


if __name__ == "__main__":
    sys.exit(main())
