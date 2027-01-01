#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the two CEFTA agreements on professional qualifications (recognition_treaties.py; MH-3171).

  python3 scripts/corpus/cefta_qualifications_norms.py

The norms are written by hand in cefta_qualifications_norms.txt: '@ both' starts the articles, whose content is the same in both
agreements ({P}, {A} and {R} stand for the professions, the annexes and the recognised evidence), '@ 2022' and '@ 2023' what only one has. One line per norm, fields as in
human_rights_treaties_norms.py: cite | modality | addressee | action | conditions | values | quote | refs. `cite` is '11.1.d', or 'A2.3' for
the third paragraph of Aneks II, cited whole (`Aneks II`); its place in the annex opens the action. The quote: empty, the whole provision;
'^', its first line; '#2' or '#1-2', its sentences; 'a...b', from the words a to the words b. `<cite> | - | note` is a `no_norm` record.
The specialities of Aneks I čl. 8 (2022) come from the annex itself. Every norm but those of čl. 21 gets a last condition on the entry into force.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from human_rights_treaties_norms import MODALITY, value  # noqa: E402

STATE = HERE.parents[1] / "corpus" / "state"
ISSUE = "MH-3171"
SENTENCE = re.compile(r"(?<=[.])\s+(?=[A-ZČĆĐŠŽ])(?!Aneks|Dodatk)")  # 'članu 7. Aneksa I' goes on
ROMAN = ["", "I", "II", "III", "IV"]
SLUG = {
    "2022": "sporazum-o-priznavanju-strucnih-kvalifikacija-doktora-medicine-doktora-dentalne-medicine-i-arhitekata",
    "2023": "sporazum-o-priznavanju-strucnih-kvalifikacija-medicinskih-sestara-veterinara-farmaceuta-i-babica",
}
WORDS = {
    "2022": {"P": "doctors of medicine, doctors of dental medicine and architects", "A": "Aneks I, II and III",
             "R": "doctors of medicine with basic training, specialist doctors, doctors of dental medicine, specialist doctors of dental medicine and architects"},
    "2023": {"P": "nurses responsible for general care, veterinarians, midwives and pharmacists", "A": "Aneks I, II, III and IV",
             "R": "nurses responsible for general care, veterinarians, midwives and pharmacists"},
}
FORCE = {
    "2022": "in force for BiH since 21 February 2024 (notice of CIP; čl. 21 st. 3); the 18 months to adapt the laws (čl. 19) ended on 21 August 2025",
    "2023": "in force for BiH by 16 October 2025 by a press report only; the day was not found (čl. 21), so neither was the end of the 18 months to adapt the laws (čl. 19) (meta.json notes)",
}
WHO = {
    "SP": "state party (strana)", "REC": "receiving party (strana primalac)", "ISS": "issuing party (strana izdavalac / dodjelilac)",
    "AUT": "competent authority of the receiving party (nadležni organ)", "AIS": "competent authority of the issuing party (nadležni organ)",
    "APP": "applicant for recognition (podnosilac zahtjeva)", "PRO": "professional from another party (stručnjak / profesionalac)",
    "HEI": "higher education institution", "ASS": "professional association or organisation (udruženje ili organizacija)",
    "JWG": "Joint Working Group on the Recognition of Professional Qualifications (Zajednička radna grupa, JWGRPQ)",
    "DEP": "North Macedonia, depositary (Sjeverna Makedonija, depozitar)",
    "APB": "appeal body (organ drugačijeg sastava od onog koji je odbio zahtjev)",
}
SPECIALITIES = {
    "Anestezija": "anaesthetics", "Opća hirurgija": "general surgery", "Neurološka hirurgija": "neurological surgery",
    "Akušerstvo i ginekologija": "obstetrics and gynaecology", "Opća (interna) medicina": "general (internal) medicine",
    "Oftalmologija": "ophthalmology", "Otorinolaringologija": "otorhinolaryngology", "Pedijatrija": "paediatrics",
    "Respiratorna medicina": "respiratory medicine", "Urologija": "urology", "Ortopedija": "orthopaedics",
    "Patološka anatomija": "pathological anatomy", "Neurologija": "neurology", "Psihijatrija": "psychiatry",
    "Dijagnostička radiologija": "diagnostic radiology", "Radioterapija": "radiotherapy", "Plastična hirurgija": "plastic surgery",
    "Klinička biologija": "clinical biology", "Mikrobiologija - bakteriologija": "microbiology – bacteriology",
    "Biološka hemija": "biological chemistry", "Imunologija": "immunology", "Torakalna hirurgija": "thoracic surgery",
    "Vaskularna hirurgija": "vascular surgery", "Kardiologija": "cardiology", "Gastroenterologija": "gastroenterology",
    "Reumatologija": "rheumatology", "Opća hematologija": "general haematology", "Endokrinologija": "endocrinology",
    "Fizioterapija": "physiotherapy", "Neuropsihijatrija": "neuropsychiatry", "Dermatovenerologija": "dermato-venereology",
    "Radiologija": "radiology", "Dječija psihijatrija": "child psychiatry", "Gerijatrija": "geriatrics", "Bolesti bubrega": "renal diseases",
    "Infektivne bolesti": "communicable diseases", "Socijalna medicina": "social medicine", "Farmakologija": "pharmacology",
    "Medicina rada": "occupational medicine", "Alergologija": "allergology", "Nuklearna medicina": "nuclear medicine",
    "Maksilofacijalna hirurgija (osnovno medicinsko osposobljavanje)": "maxillo-facial surgery (basic medical training)",
    "Biološka hematologija": "biological haematology", "Stomatologija": "stomatology", "Dermatologija": "dermatology",
    "Venerologija": "venereology", "Tropska medicina": "tropical medicine", "Gastroenterološka hirurgija": "gastroenterological surgery",
    "Urgentna medicina": "emergency medicine", "Klinička neurofiziologija": "clinical neurophysiology",
    "Dentalna, oralna i maksilofacijalna hirurgija (osnovno medicinsko i stomatološko osposobljavanje)":
        "dental, oral and maxillo-facial surgery (basic medical and dental training)",
    "Medicinska onkologija": "medical oncology", "Medicinska genetika": "medical genetics",
}


def place(key: str, entries: dict) -> tuple[str, str, str]:
    """`article` and the id of the provision `key` names, and its text without its number or letter."""
    head, *rest = key.split(".")
    if head[0] == "A":
        name = ROMAN[int(head[1:])]
        text = entries[f"Aneks {name}"]["paragraphs"][int(rest[0]) - 1]
        return f"Aneks {name}", f"aneks-{name}", re.sub(r"^(Član \d+\. .*\n)?(\d+a?\. )?", "", text)
    pars = entries[f"čl. {head}"]["paragraphs"]
    numbered = bool(re.match(r"1\. ", pars[0]))
    if numbered and not (rest and rest[0].isdigit()):  # one printed '1.' in this agreement only
        rest = ["1", *rest]
    if not numbered and rest and rest[0].isdigit():
        rest = rest[1:]
    text = pars[int(rest[0]) - 1] if numbered else pars[0]
    text = re.sub(r"^\d+\. ", "", text)
    if rest and not rest[-1].isdigit():
        lines = text.split("\n")
        start = [i for i, x in enumerate(lines) if re.match(rf"\(?{rest[-1]}\)", x)]
        if len(start) != 1:
            sys.exit(f"{key}: item not found once")
        end = start[0] + 1
        while end < len(lines) and not re.match(r"\(?[a-z]\)|Gdje to stranka", lines[end]):
            end += 1
        text = re.sub(r"^\(?[a-z]\) ?", "", "\n".join(lines[start[0]:end]))
    elif head == "11":  # the paragraph's title, printed on a line of its own
        text = text.split("\n", 1)[1]
    if key == "11.1.g" and "Gdje to stranka" in pars[0]:
        tail = pars[0][pars[0].index("Gdje to stranka"):]
        text += "\n" + tail
    article = f"čl. {head}" + "".join(f" st. {r}" if r.isdigit() else f" tač. {r}" for r in rest)
    return article, "cl-" + "-".join([head, *(r if r.isdigit() else f"t{r}" for r in rest)]), text


def quote(text: str, choice: str, key: str) -> str:
    if not choice:
        return text
    if choice == "^":
        return text.split("\n")[0]
    if choice[0] == "#":
        first, _, last = choice[1:].partition("-")
        parts = SENTENCE.split(text)
        if int(last or first) > len(parts):
            sys.exit(f"{key}: {len(parts)} sentences")
        return " ".join(parts[int(first) - 1:int(last or first)])
    start, dots, end = choice.partition("...")
    i = text.find(start)
    j = text.find(end, i) if i >= 0 else -1
    if i < 0 or j < 0:
        sys.exit(f"{key}: no {choice!r}")
    return text[i:j + len(end)] if dots else start


def specialities(entries: dict) -> list[list[str]]:
    """One norm per line of Aneks I čl. 8; a line printed twice gives one."""
    lines = entries["Aneks I"]["paragraphs"][17].split("\n")[1:]
    rows = []
    for line in dict.fromkeys(lines):
        name, _, rest = line.partition(" | ")
        years = re.search(r"\d+", rest).group()
        note = "printed twice" if lines.count(line) > 1 else ""
        if name == "Pedijatrija" and years == "5":
            note = "a second line 'Pedijatrija', printed between thoracic and vascular surgery with 5 years; the first has 4"
        rows.append(["A1.18", "o", "SP", f"(čl. 8) specialist training in {SPECIALITIES[name]} ({name}) lasts at least {years} years",
                     note, f"training_years_min={years}", line, ""])
    return rows


def position(article: str, order: list[str]) -> tuple[int, int, str]:
    """Where a provision stands in the act; the norms of one provision keep their order."""
    entry, st, item = re.fullmatch(r"(čl\. \d+|Aneks [IV]+)(?: st\. (\d+))?(?: tač\. (\w))?", article).groups()
    return order.index(entry), int(st or 0), item or ""


def main() -> int:
    blocks: dict[str, list[list[str]]] = {"both": [], "2022": [], "2023": []}
    for line in (HERE / "cefta_qualifications_norms.txt").read_text(encoding="utf-8").splitlines():
        if line.startswith("@ "):
            rows = blocks[line[2:].strip()]
        elif line and not line.startswith("#"):
            fields = [f.strip() for f in line.split("|")]
            if len(fields) > 8:
                sys.exit(f"too many fields: {line}")
            rows.append(fields + [""] * (8 - len(fields)))
    for act, slug in SLUG.items():
        folder = STATE / slug
        entries = {e["article"]: e for e in map(json.loads, (folder / "articles.jsonl").read_text(encoding="utf-8").splitlines())}
        order = list(entries)
        rows = blocks["both"] + blocks[act] + (specialities(entries) if act == "2022" else [])
        norms, records, seen = [], [], {}
        for key, mod, who, action, conditions, values, choice, refs in rows:
            article, ident, text = place(key, entries)
            if mod == "-":
                records.append({"provision": article, "status": "no_norm", "note": who, "issue": ISSUE})
                continue
            for k, w in WORDS[act].items():
                action, conditions = action.replace("{%s}" % k, w), conditions.replace("{%s}" % k, w)
            seen[ident] = seen.get(ident, 0) + 1
            conds = [c.strip() for c in conditions.split(";") if c.strip()]
            if not key.startswith("21"):
                conds.append(FORCE[act])
            pairs = (v.partition("=") for v in values.split(", ") if v)
            norms.append({
                "id": f"state/{slug}#{ident}" + (f".{seen[ident]}" if seen[ident] > 1 else ""), "article": article, "modality": MODALITY[mod[0]],
                "addressee": WHO.get(who, who), "action": action, "conditions": conds, "values": {k: value(v) for k, _, v in pairs},
                "refs": [f"čl. {r}" if r[0].isdigit() else r for r in (x.strip() for x in refs.split(";")) if r], "quote": quote(text, choice, key)})
            if mod.endswith("*"):
                records.append({"provision": article, "status": "covered", "norms": [norms[-1]["id"]],
                                "note": "Read: the action names every item of the list.", "issue": ISSUE})
        norms.sort(key=lambda n: position(n["article"], order))
        for name, items in (("norms.jsonl", norms), ("coverage.jsonl", records)):
            if items:
                (folder / name).write_text("".join(json.dumps(x, ensure_ascii=False) + "\n" for x in items), encoding="utf-8")
        print(slug, len(norms), "norms,", len(records), "records")
    return 0


if __name__ == "__main__":
    sys.exit(main())
