#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the state law on customs misdemeanours, 28/22 (MH-2203).

  python3 scripts/corpus/state_customs_misdemeanours_norms.py

The conduct of the penal provisions (čl. 4 to 32) is written by hand, after reading each item, in the .txt file next to this script;
the fines, the offenders and the articles cited in brackets are read from the text. The other articles are in OTHER below.
Run it again after a rebuild of the text: it overwrites both files. Python 3 standard library.
"""
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import check_norms  # noqa: E402

FOLDER = HERE.parents[1] / "corpus" / "state" / "zakon-o-carinskim-prekrsajima-bosne-i-hercegovine"
ISSUE = "MH-2203"
KM = r"(\d[\d.]*),00 KM"
RANGE = re.compile(rf"u iznosu od {KM} do {KM}")
CITED = re.compile(r"\(((?:čl\.|član) [^()]*(?:\(\d+\))?[^()]*?) (ZCPBiH|Odluke)\)")
LAWS = {"ZCPBiH": "Zakon o carinskoj politici u BiH", "Odluke": "Odluka o provođenju Zakona o carinskoj politici u BiH"}
LEGAL = "legal person or other person (pravno lice ili drugo lice)"
NATURAL = "natural person (fizičko lice)"
BUSINESS = "person carrying on an independent business activity (fizičko lice koje obavlja samostalnu poslovnu djelatnost)"
RESPONSIBLE = "responsible person in the legal person (odgovorno lice u pravnom licu)"
OFFENDERS = {"2": (RESPONSIBLE, "i odgovorno lice u pravnom licu"), "3": (BUSINESS, "fizičko lice koje obavlja samostalnu poslovnu djelatnost"),
             "4": (NATURAL, "fizičko lice novčanom kaznom")}
COURT, CUSTOMS, LAW = "court (sud)", "customs authority (carinski organ)", "this Law"
OFFENDER = "offender (počinilac prekršaja)"
PASSIVE = "the text names no actor (passive)"
GOODS = ["čl. 4", "čl. 5", "čl. 6", "čl. 7", "čl. 8", "čl. 9", "čl. 11 st. 1 tač. a", "čl. 16 tač. a", "čl. 17 st. 1 tač. f", "čl. 25"]
MISCITED = "the text cites čl. 16 st. 1 tač. a; čl. 16 has one paragraph without a number"
VEHICLE = ["čl. 4", "čl. 5", "čl. 6", "čl. 7", "čl. 8 st. 1 tač. a"]
APPLIED = "the day the Zakon o carinskoj politici u BiH (58/15) begins to apply"

# (provision, modality, addressee, action, conditions, values, refs, quote or None for the whole provision)
OTHER = [
    ("čl. 1", "definition", LAW, "what the Law covers: customs misdemeanours committed by legal, natural and other persons in the customs territory of BiH in applying the "
     "Zakon o carinskoj politici u BiH (58/15) and its implementing Odluka (13/19, 54/19, 21/20), their sanctions, and the collection of import and export duties ex officio",
     [], {}, [LAWS["ZCPBiH"], LAWS["Odluke"]], None),
    ("čl. 2 tač. a", "definition", LAW, "customs territory (carinsko područje): the territory of BiH bounded by the customs line, which is identical with the border of BiH", [], {}, [], None),
    ("čl. 2 tač. b", "definition", LAW, "import duties (uvozne dažbine): customs duty and duties of equal effect; import duties set within agricultural policy measures or special measures "
     "on certain goods processed from agricultural products", [], {}, [], None),
    ("čl. 2 tač. c", "definition", LAW, "export duties (izvozne dažbine): customs duty and duties of equal effect; export duties set within agricultural policy measures or special measures "
     "on certain goods processed from agricultural products", [], {}, [], None),
    ("čl. 2 tač. d", "definition", LAW, "customs supervision (carinski nadzor): action of the customs authority to ensure the correct application of customs and, where needed, other regulations "
     "on goods under customs supervision", [], {}, [], None),
    ("čl. 2 tač. e", "definition", LAW, "bringing in goods (unos robe): bringing goods into the customs territory of BiH by any person in any way, whatever customs treatment follows", [], {}, [], None),
    ("čl. 2 tač. f", "definition", LAW, "taking out goods (iznos robe): taking goods out of the customs territory of BiH by any person in any way, whatever customs treatment is given", [], {}, [], None),
    ("čl. 2 tač. g", "definition", LAW, "person (lice): a natural person; a natural person carrying on an independent business activity; a legal person; a responsible person in a legal person; "
     "another person, an association or other organisation without the status of a legal person that may take certain legal actions", [], {}, [], None),
    ("čl. 3", "definition", LAW, "expressions in one grammatical gender refer to men and women without discrimination", [], {}, [], None),
    ("čl. 25", "prohibition", "any person (pravno lice, odgovorno lice u pravnom licu, fizičko lice koje obavlja samostalnu poslovnu djelatnost, fizičko lice i drugo lice)",
     "buy, sell, receive as a gift, hide, take into keeping, use or hold on any basis goods with which a customs misdemeanour was committed; the fine is the one prescribed for those who "
     "committed that misdemeanour", ["the person knows or could have known that a misdemeanour of čl. 4 to 9, čl. 11 st. 1 tač. a, čl. 13, čl. 14 or čl. 15 st. 1 tač. a and b was committed with the goods"],
     {}, ["čl. 4", "čl. 5", "čl. 6", "čl. 7", "čl. 8", "čl. 9", "čl. 11 st. 1 tač. a", "čl. 13", "čl. 14", "čl. 15 st. 1 tač. a", "čl. 15 st. 1 tač. b"], None),
    ("čl. 33 st. 1", "permission", COURT, "impose the protective measure of a ban on foreign trade on a legal or other person, for up to six months",
     ["a misdemeanour of čl. 4 or 5", PASSIVE], {"ban_max_months": 6}, ["čl. 4", "čl. 5"], None),
    ("čl. 33 st. 2", "permission", COURT, "impose the protective measure of a ban on foreign trade on the responsible person in the legal person, for three to six months",
     [PASSIVE], {"ban_min_months": 3, "ban_max_months": 6}, ["čl. 33 st. 1"], None),
    ("čl. 34 st. 1", "obligation", COURT, "confiscate the goods that are the object of the misdemeanour",
     ["a misdemeanour of čl. 4 to 9, čl. 11 st. 1 tač. a, čl. 16 tač. a or čl. 17 st. 1 tač. f, or of čl. 25 where the offender did an act of those provisions", MISCITED, PASSIVE], {}, GOODS, None),
    ("čl. 34 st. 2", "permission", COURT, "confiscate the goods that are the object of the misdemeanour also when they are not the offender's property",
     ["a misdemeanour of čl. 4 to 9, čl. 11 st. 1 tač. a, čl. 16 tač. a or čl. 17 st. 1 tač. f, or of čl. 25 where the offender did an act of those provisions", MISCITED, PASSIVE], {}, GOODS, None),
    ("čl. 34 st. 3", "obligation", "court or customs authority (the text names no actor)", "collect from the offender the counter-value of the goods, their customs value under the Zakon o carinskoj politici u BiH, "
     "and carry out the procedure for collecting import and export duties", ["the goods are not found"], {}, ["čl. 34 st. 1", LAWS["ZCPBiH"]], None),
    ("čl. 34 st. 4", "definition", LAW, "goods that cannot be confiscated for any reason are deemed not found", [], {}, ["čl. 34 st. 3"], None),
    ("čl. 34 st. 5", "obligation", OFFENDER, "be jointly and severally liable for the value of the goods not found", ["several offenders", "the goods are not found"], {}, ["čl. 34 st. 3"], None),
    ("čl. 34 st. 6", "permission", CUSTOMS, "place the goods under customs supervision until the misdemeanour proceedings end",
     ["goods for which the protective measure of confiscation is prescribed, or for which no customs procedure was carried out", PASSIVE], {}, ["čl. 34 st. 1"], None),
    ("čl. 34 st. 7", "obligation", OFFENDER, "give a guarantee in the counter-value of the goods and the duties lawfully claimed for them",
     ["the goods of st. 6 are not placed under customs supervision", "confiscation is prescribed for the goods"], {}, ["čl. 34 st. 6"],
     "počinilac prekršaja dužan je položiti garanciju u visini protuvrijednosti robe i dažbina koje se za tu robu zakonski potražuju ako je riječ o robi za koju je propisana zaštitna mjera oduzimanja robe"),
    ("čl. 34 st. 7", "obligation", OFFENDER, "give a guarantee in the amount of the duties lawfully claimed for the goods",
     ["the goods of st. 6 are not placed under customs supervision", "no customs procedure was carried out for the goods and no protective measure is prescribed for them"], {}, ["čl. 34 st. 6"],
     "u visini iznosa dažbina koje se za tu robu zakonski potražuju ako je riječ o robi za koju nije proveden carinski postupak, a za koju nije propisano izricanje zaštitne mjere"),
    ("čl. 35 st. 1", "obligation", COURT, "confiscate the means of transport or carriage",
     ["it was built, adapted, altered or adjusted in any way to hide goods that are the object of a misdemeanour of čl. 4 to 7 or čl. 8 st. 1 tač. a", "it was used to transport or carry those goods", PASSIVE],
     {}, VEHICLE, None),
    ("čl. 35 st. 2", "permission", COURT, "confiscate the means of transport or carriage",
     ["it was used exclusively to transport or carry goods that are the object of a misdemeanour of čl. 4 to 7 or čl. 8 st. 1 tač. a", PASSIVE], {}, VEHICLE, None),
    ("čl. 35 st. 3", "permission", "third person (treće lice)", "claim compensation for damage from the offender", ["the means of transport was confiscated under st. 1 or 2"], {},
     ["čl. 35 st. 1", "čl. 35 st. 2"], None),
    ("čl. 36 st. 1", "permission", COURT, "confiscate the goods or the means of transport or carriage with which the misdemeanour was committed",
     ["the protective measure of confiscation is prescribed for it", "the proceedings are discontinued because the offender was a minor at the time of the misdemeanour", PASSIVE], {},
     ["čl. 34", "čl. 35"], None),
    ("čl. 36 st. 2", "permission", COURT, "confiscate the goods or the means of transport or carriage with which the misdemeanour was committed, or collect their counter-value",
     ["the protective measure of confiscation is prescribed for it", "no proceedings can be conducted because the offender is unknown or out of reach of the authorities, or because of other legal obstacles",
      "not where the absolute limitation period has expired", PASSIVE], {}, ["čl. 34", "čl. 35", "čl. 40 st. 2"], None),
    ("čl. 37 st. 1", "obligation", CUSTOMS, "start ex officio the procedure for collecting import and export duties",
     ["the misdemeanour decision does not confiscate the goods, or the request for proceedings was rejected, or the proceedings were discontinued, or the defendant was acquitted, or proceedings cannot be conducted "
      "because the offender is unknown or out of reach or because of other legal obstacles"], {}, [], None),
    ("čl. 37 st. 2", "obligation", "holder of the goods (držalac robe)", "pay the duties", ["the duties cannot be collected from the offender"], {}, ["čl. 37 st. 1"], None),
    ("čl. 38 st. 1", "competence", CUSTOMS, "allow the offender, or the owner of goods taken from a person who is not the owner, to buy the goods back",
     ["the protective measure of confiscation of goods was imposed", "in justified cases", "the person pays the value of the goods and the import or export duties on them"], {}, ["čl. 34"], None),
    ("čl. 38 st. 2 tač. a", "obligation", CUSTOMS, "take into account, in judging whether the buy-back is justified, the character and specificity of the goods", [PASSIVE], {}, ["čl. 38 st. 1"], None),
    ("čl. 38 st. 2 tač. b", "obligation", CUSTOMS, "take into account, in judging whether the buy-back is justified, the purpose of the goods", [PASSIVE], {}, ["čl. 38 st. 1"], None),
    ("čl. 38 st. 2 tač. c", "obligation", CUSTOMS, "take into account, in judging whether the buy-back is justified, the shelf life of the goods", [PASSIVE], {}, ["čl. 38 st. 1"], None),
    ("čl. 38 st. 3", "obligation", CUSTOMS, "determine the customs value of the goods and the duties under the regulations in force on the day the buy-back decision is made", [PASSIVE], {}, ["čl. 38 st. 1"], None),
    ("čl. 39", "prohibition", "court or authorized body (sud ili ovlašteni organ)", "start misdemeanour proceedings for a customs misdemeanour after three years", [],
     {"limitation_years": 3, "deadline_from": "commission of the misdemeanour"}, [], None),
    ("čl. 40 st. 1", "definition", LAW, "limitation is interrupted by every action of the customs authority taken to prosecute the offender", [], {}, ["čl. 39"], None),
    ("čl. 40 st. 2", "definition", LAW, "the limitation period starts again after each interruption", [], {}, ["čl. 40 st. 1"], "Svakim prekidom rok zastarjelosti počinje ponovo teći"),
    ("čl. 40 st. 2", "prohibition", "court or authorized body (sud ili ovlašteni organ)", "prosecute a customs misdemeanour after six years, whatever interruptions there were (absolute limitation)", [],
     {"limitation_years": 6, "deadline_from": "commission of the misdemeanour"}, ["čl. 40 st. 1"], "bez obzira na prekide, zastarjelost u svakom slučaju nastupa kada protekne šest godina od dana kada je prekršaj počinjen"),
    ("čl. 41", "competence", "authorized body: Indirect Taxation Authority of BiH (ovlašteni organ: Uprava za indirektno oporezivanje)", "start misdemeanour proceedings against those who commit the customs misdemeanours of this Law",
     [], {}, [], None),
    ("čl. 42 st. 1", "competence", COURT, "decide on customs misdemeanours: the courts in the Federation, Republika Srpska and Brčko District; local jurisdiction is by the place where the misdemeanour was committed, under "
     "the laws on courts and on misdemeanours of the Federation, Republika Srpska and Brčko District", [], {}, [], None),
    ("čl. 42 st. 2", "competence", "first-instance court (općinski sud, osnovni sud, Osnovni sud Brčko Distrikta)", "conduct customs misdemeanour proceedings in the first instance: the municipal and basic courts that the laws on "
     "courts of the Federation and Republika Srpska name for it, and the Basic Court of Brčko District for misdemeanours committed in the District", [], {}, [], None),
    ("čl. 42 st. 3", "competence", "second-instance court (drugostepeni sud)", "decide appeals against first-instance misdemeanour decisions: the cantonal court in the Federation, the district court in Republika Srpska, the "
     "Appellate Court of Brčko District", [], {}, [], None),
    ("čl. 43", "obligation", COURT, "apply the procedural provisions of the law on misdemeanours applied in the Federation, Republika Srpska or Brčko District, and the substantive provisions of this Law",
     ["in customs misdemeanour proceedings"], {}, [], None),
    ("čl. 44", "obligation", COURT, "complete the proceedings under the law on misdemeanours applied in the Federation, Republika Srpska or Brčko District and the Zakon o carinskim prekršajima BiH applied when the misdemeanour was committed",
     ["proceedings begun before this Law began to apply", "not where the provisions of this Law are more favourable for the offender"], {}, ["Zakon o carinskim prekršajima BiH (88/05)"], None),
    ("čl. 45", "definition", LAW, "the Zakon o carinskim prekršajima BiH, 88/05, ceases to be in force on the day this Law begins to apply", [], {}, ["čl. 46 st. 1", "Zakon o carinskim prekršajima BiH (88/05)"], None),
    ("čl. 46 st. 1", "definition", LAW, "the Law enters into force on the eighth day after publication", [], {"days_after_publication": 8}, [],
     'Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u "Službenom glasniku BiH"'),
    ("čl. 46 st. 1", "definition", LAW, f"the Law applies from {APPLIED}", [], {}, [LAWS["ZCPBiH"]], "a primjenjuje se od dana početka primjene Zakona o carinskoj politici u Bosni i Hercegovini"),
    ("čl. 46 st. 2", "definition", LAW, "čl. 30 st. 1 tač. d applies from the day named in Zakon o carinskoj politici u BiH čl. 279 st. 2 tač. a", [], {},
     ["čl. 30 st. 1 tač. d", LAWS["ZCPBiH"] + " čl. 279 st. 2 tač. a"], None),
]
# provisions whose list items the norm on them carries
COVERED = {"čl. 2 tač. b": "the action names both kinds of import duties", "čl. 2 tač. c": "the action names both kinds of export duties",
           "čl. 2 tač. g": "the action names all five kinds of person"}


def amount(text: str) -> int:
    return int(text.replace(".", ""))


def provision(acts: dict, cite: str) -> str:
    """The provision's text without its label; an item with the lines of its sub-items."""
    m = re.fullmatch(r"(čl\. \d+)(?: st\. (\d+))?(?: tač\. ([a-z]))?", cite)
    paragraphs = acts[m[1]]
    text = next(p for p in paragraphs if p.startswith(f"({m[2]}) ")) if m[2] else paragraphs[0]
    if not m[3]:
        return re.sub(r"^\(\d+\) ", "", text)
    lines = text.split("\n")
    i = next(i for i, line in enumerate(lines) if line.startswith(f"{m[3]}) "))
    j = next((j for j in range(i + 1, len(lines)) if re.match(r"[a-z]\) ", lines[j])), len(lines))
    return "\n".join(lines[i:j])[3:]


def cited(text: str) -> list[str]:
    """'(čl. 48. i 202. ZCPBiH)' → 'Zakon o carinskoj politici u BiH čl. 48. i 202.'."""
    return [f"{LAWS[law]} {what.replace('član ', 'čl. ')}" for what, law in CITED.findall(text)]


def penal(acts: dict) -> list[tuple]:
    rows, gists = [], {}
    for line in open(HERE / "state_customs_misdemeanours_norms.txt", encoding="utf8"):
        if not line.strip() or line.startswith("#"):
            continue
        cite, action, *conditions = [x.strip() for x in line.split("|")]
        if cite.startswith("="):
            gists[cite[1:]] = action
            continue
        number, st, item = (cite.split(".") + ["", ""])[:3]
        name = f"čl. {number}" + (f" st. {st}" if st else "")
        whole = provision(acts, name)
        low, high = RANGE.search(whole).groups()
        who = LEGAL if "kaznit će se za prekršaj pravno lice ili drugo lice ako" in whole else NATURAL
        if who == NATURAL and "fizičko lice ako" not in whole:
            raise SystemExit(f"{name}: offender not read")
        name += f" tač. {item}" if item else ""
        text = provision(acts, name)
        rows.append((name, "prohibition", who, action, [c.strip() for c in conditions[0].split(";")] if conditions else [],
                     {"fine_min_km": amount(low), "fine_max_km": amount(high)}, cited(text), None))
    for number, gist in gists.items():
        if len(acts[f"čl. {number}"]) != 4:
            raise SystemExit(f"čl. {number}: four paragraphs expected")
        for st, (who, words) in OFFENDERS.items():
            name = f"čl. {number} st. {st}"
            text = provision(acts, name)
            if words not in text or not text.startswith("Za radnje iz stava (1) ovog člana kaznit će se"):
                raise SystemExit(f"{name}: offender not read")
            low, high = RANGE.search(text).groups()
            rows.append((name, "prohibition", who, f"commit an act of st. 1 ({gist})", [], {"fine_min_km": amount(low), "fine_max_km": amount(high)},
                         [f"čl. {number} st. 1"], None))
    return rows


def order(row: tuple) -> tuple:
    m = re.fullmatch(r"čl\. (\d+)(?: st\. (\d+))?(?: tač\. ([a-z]))?", row[0])
    return int(m[1]), int(m[2] or 0), m[3] or ""


def main() -> int:
    acts = {a["article"]: a["paragraphs"] for a in map(json.loads, open(FOLDER / "articles.jsonl", encoding="utf8"))}
    norms, seen = [], {}
    for cite, modality, who, action, conditions, values, refs, quote in sorted(penal(acts) + OTHER, key=order):
        text = provision(acts, cite)
        base = "state/" + FOLDER.name + "#" + cite.replace("čl. ", "cl-").replace(" st. ", "-").replace(" tač. ", "-t")
        seen[base] = seen.get(base, 0) + 1
        norms.append({"id": base + (f".{seen[base]}" if seen[base] > 1 else ""), "article": cite, "modality": modality, "addressee": who, "action": action,
                      "conditions": conditions, "values": values, "refs": refs, "quote": quote or text})
    records = [{"provision": cite, "status": "covered", "norms": [n["id"] for n in norms if n["article"] == cite], "note": f"Read in {ISSUE}: {why}", "issue": ISSUE}
               for cite, why in COVERED.items()]
    for name, rows in (("norms.jsonl", norms), ("coverage.jsonl", records)):
        (FOLDER / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
    problems = check_norms.check(FOLDER, FOLDER / "norms.jsonl")
    print("\n".join(problems) or f"{len(norms)} norms")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
