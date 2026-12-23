#!/usr/bin/env python3
"""Writes the norms of Prilog 1 to 3 of the FBiH rulebook on specialisations 75/20 into its norms.jsonl (MH-1177).

  python3 scripts/corpus/fbih_specialisations_annex_norms.py

One norm per row of articles.jsonl (two where the row prints two durations), after the norms of the articles, which stay as they are. The rows have
no numbers in print, so every norm cites the annex ('Prilog 2', '#prilog-2.17'). The number of months is read from the row and compared with the
years printed next to it. A branch or a condition without an English name below stops the script. Python 3 standard library.
"""
import json
import re

from fbih_register_bylaws_2 import folder

SLUG = "pravilnik-o-specijalizacijama-i-subspecijalizacijama-zdravstvenih-radnika-i-zdravstvenih-saradnika"
# The names of the branches, in small letters as the rows and the conditions of Prilog 2 give them.
ENGLISH = {
    "abdominalna hirurgija": "abdominal surgery", "anesteziologija, reanimatologija i intenzivna medicina": "anaesthesiology, resuscitation and intensive care medicine",
    "dermatovenerologija": "dermatovenereology", "dječija hirurgija": "paediatric surgery", "endokrinologija i dijabetologija": "endocrinology and diabetology",
    "epidemiologija": "epidemiology", "fizikalna medicina i rehabilitacija": "physical medicine and rehabilitation", "gastroenterologija": "gastroenterology",
    "ginekologija i opstetricija": "gynaecology and obstetrics", "hematologija": "haematology", "higijena i medicinska ekologija": "hygiene and medical ecology",
    "infektologija": "infectious diseases", "internistička onkologija": "internal oncology", "kardiohirurgija": "cardiac surgery", "kardiologija": "cardiology",
    "klinička farmakologija s toksikologijom": "clinical pharmacology with toxicology", "klinička imunologija": "clinical immunology",
    "klinička mikrobiologija": "clinical microbiology", "klinička radiologija": "clinical radiology", "maksilofacijalna hirurgija": "maxillofacial surgery",
    "medicinska biohemija i laboratorijska dijagnostika": "medical biochemistry and laboratory diagnostics", "medicina rada i sporta": "occupational and sports medicine",
    "nefrologija": "nephrology", "neurohirurgija": "neurosurgery", "neurologija": "neurology", "nuklearna medicina": "nuclear medicine",
    "porodična medicina": "family medicine", "oftalmologija i optometrija": "ophthalmology and optometry", "onkologija i radioterapija": "oncology and radiotherapy",
    "opća interna medicina": "general internal medicine", "opća hirurgija": "general surgery", "ortopedija": "orthopaedics",
    "otorinolaringologija i hirurgija glave i vrata": "otorhinolaryngology and head and neck surgery", "patologija": "pathology", "pedijatrija": "paediatrics",
    "plastična, rekonstruktivna i estetska hirurgija": "plastic, reconstructive and aesthetic surgery", "psihijatrija": "psychiatry", "pulmologija": "pulmonology",
    "reumatologija": "rheumatology", "socijalna medicina, organizacija i ekonomika zdravstva": "social medicine, organisation and economics of health care",
    "sudska medicina": "forensic medicine", "torakalna hirurgija": "thoracic surgery", "transfuzijska medicina": "transfusion medicine",
    "urgentna medicina": "emergency medicine", "urologija": "urology", "vaskularna hirurgija": "vascular surgery",
    # Prilog 1.2
    "stomatološka protetika": "prosthodontics", "oralna medicina i parodontologija": "oral medicine and periodontology",
    "dentalna patologija i endodoncija": "dental pathology and endodontics", "oralna hirurgija": "oral surgery",
    "preventivna i dječija stomatologija": "preventive and paediatric dentistry", "ortodoncija": "orthodontics",
    # Prilog 1.3
    "analitička i forenzička toksikologija": "analytical and forensic toxicology", "bromatologija": "bromatology (food science)",
    "dijetoterapija i klinička prehrana": "diet therapy and clinical nutrition", "farmaceutska informatika i farmakoekonomika": "pharmaceutical informatics and pharmacoeconomics",
    "farmaceutska tehnologija": "pharmaceutical technology", "farmaceutska zdravstvena zaštita": "pharmaceutical care", "fitofarmacija": "phytopharmacy",
    "ispitivanje i kontrola lijekova": "testing and control of medicines", "klinička farmacija": "clinical pharmacy", "medicinska biohemija": "medical biochemistry",
    # Prilog 2
    "gastroenterohepatologija": "gastroenterohepatology", "medicinska onkologija": "medical oncology", "pedijatrijska nefrologija": "paediatric nephrology",
    "neuropedijatrija": "neuropaediatrics", "pedijatrijska imunologija i reumatologija": "paediatric immunology and rheumatology",
    "pedijatrijska endokrinologija i dijabetologija": "paediatric endocrinology and diabetology", "pedijatrijska infektologija": "paediatric infectious diseases",
    "neonatologija": "neonatology", "urgentna pedijatrija": "emergency paediatrics", "pedijatrijska pulmologija": "paediatric pulmonology",
    "pedijatrijska gastroenterohepatologija": "paediatric gastroenterohepatology", "pedijatrijska kardiologija": "paediatric cardiology",
    "pedijatrijska hematologija i onkologija": "paediatric haematology and oncology", "medicinska mikologija": "medical mycology", "parazitologija": "parasitology",
    "virusologija": "virology", "klinička psihijatrija": "clinical psychiatry", "psihoterapija": "psychotherapy", "forenzička psihijatrija": "forensic psychiatry",
    "suradna psihijatrija i psihosomatika": "liaison psychiatry and psychosomatics",
    "socijalna psihijatrija – mentalno zdravlje u zajednici": "social psychiatry – mental health in the community", "bolesti ovisnosti": "addiction diseases",
    "dječja i adolescentna psihijatrija i psihoterapija": "child and adolescent psychiatry and psychotherapy", "traumatologija": "traumatology", "angiologija": "angiology",
    "plastična hirurgija glave i vrata": "plastic surgery of the head and neck", "hirurgija baze lobanje": "skull base surgery",
    "cerebrovaskularna hirurgija": "cerebrovascular surgery", "audiologija": "audiology", "fonijatrija": "phoniatrics",
    "dječija abdominalna hirurgija": "paediatric abdominal surgery", "dječija grudna hirurgija": "paediatric thoracic surgery",
    "dječija urogenitalna hirurgija": "paediatric urogenital surgery", "neonatalna i dojenačka hirurgija": "neonatal and infant surgery",
    "dječija traumatologija lokomotornog aparata": "paediatric traumatology of the locomotor apparatus", "fetalna medicina i opstetricija": "fetal medicine and obstetrics",
    "humana reprodukcija": "human reproduction", "ginekološka onkologija": "gynaecological oncology", "uroginekologija": "urogynaecology",
    "preparativna transfuzijska medicina": "preparative transfusion medicine", "transfuzijska imunohematologija": "transfusion immunohaematology",
    "mikrobiologija u transfuzijskoj medicini": "microbiology in transfusion medicine", "koagulacija, hemostaza i terapija": "coagulation, haemostasis and therapy",
    "dermatohistopatologija": "dermatohistopathology", "dermatološka onkologija": "dermatological oncology", "dijagnostička neuroradiologija": "diagnostic neuroradiology",
    "dječja radiologija": "paediatric radiology", "gastrointestinalna i urogenitalna radiologija": "gastrointestinal and urogenital radiology",
    "intervencijska neuroradiologija": "interventional neuroradiology (intervencijska neuroradiologija)",
    "intervencijska radiologija": "interventional radiology (intervencijska radiologija)", "muskuloskeletna radiologija": "musculoskeletal radiology",
    "torakalna i radiologija dojke": "thoracic and breast radiology", "higijena ishrane sa dijetetikom": "food hygiene with dietetics", "školska higijena": "school hygiene",
    "promocija zdravlja": "health promotion", "zdravstvena ekonomika": "health economics", "zdravstveni menadžment": "health management",
    "zdravstvena informatika": "health informatics", "klinička farmakologija": "clinical pharmacology", "medicinska genetika": "medical genetics",
    "klinička imunologija i alergologija": "clinical immunology and allergology", "profesionalna patologija i toksikologija": "occupational pathology and toxicology",
    "intenzivna medicina": "intensive care medicine", "dječija anestezija i reanimacija": "paediatric anaesthesia and resuscitation",
    "interventna radiologija": "interventional radiology (interventna radiologija)",
    # Prilog 3
    "medicinska fizika": "medical physics", "klinička psihologija": "clinical psychology",
}
# Basic specialisations the conditions of Prilog 2 name otherwise than Prilog 1.
BASE = {
    "sve osnovne specijalizacije internističke grupe": "every basic specialisation of the internal medicine group",
    "sve ostale osnovne specijalizacije": "every other basic specialisation", "porodična/obiteljska medicina": "family medicine",
    "otorinolaringologija": "otorhinolaryngology", "anesteziologija": "anaesthesiology", "pulmologija – pneumoftiziologija": "pulmonology – pneumophthisiology",
    "interna medicina": "internal medicine", "dijagnostička (klinička) radiologija": "diagnostic (clinical) radiology",
    "dermatovenerologije": "dermatovenereology", "anestezije i reanimacije": "anaesthesia and resuscitation",
    "klinička radiologija specijalizacija iz oblasti kliničke radiologije, radiologije, radiodijagnostike":
        "clinical radiology, a specialisation in the field of clinical radiology, radiology or radiodiagnostics",
}
# Who trains: Prilog 1 by its parts, Prilog 3 by its rows (čl. 1 st. 3).
WHO = {"1.1.": "doctor of medicine", "1.2.": "doctor of dentistry", "1.3.": "master of pharmacy", "1.4.": "engineer of medical biochemistry",
       "medicinska fizika": "engineer of physics", "klinička psihologija": "psychologist"}
DURATION = re.compile(r"Trajanje (?:sub)?specijalizacije")
CONDITION = re.compile(r"Uvjeti? ")
EARNED = re.compile(r"(?:Naziv koji se stiče polaganjem (?:sub)?(?:specijalističkog|stručnog) ispita|Zvanje koje stječe kandidat [^:]*:) (.*)")
GROUP_84 = "torakalna i radiologija dojke"
YEARS = {"1": 12, "1,5": 18, "2": 24, "2,5": 30, "3": 36, "3,5": 42, "4": 48, "5": 60, "6": 72, "tri": 36}
RADIOLOGY = "SUBSPECIJALIZACIJE KLINIČKE RADIOLOGIJE"


def months(part: str) -> int:
    """The number of months of 'Trajanje …', which must agree with the years printed with it."""
    text = re.sub(r"\(program \d\)", "", part)
    total = max(int(x) for x in re.findall(r"(\d+) mjesec", text))
    years = re.search(r"([\d,]+|[Tt]ri) godin[ae]", text)
    more = re.search(r"godin[ae] i (\d+) mjesec", text)
    if years and YEARS[years[1].lower()] + (int(more[1]) if more else 0) != total:
        raise SystemExit(f"years and months differ: {part}")
    return total


def base(part: str) -> str:
    """The English condition of 'Uvjeti za specijalizaciju …': which basic specialisation is completed."""
    text = re.sub(r"^Uvjeti? (?:za (?:sub)?specijalizaciju)?:?(?: ?- ?| )?", "", part)
    text = re.sub(r"^[Zz]avršena (?:osnovna )?specijalizacija:?(?: iz\b:?)?\s*", "", text)
    names = []
    for item in (x.strip(" .") for x in re.split(r"(?:^| )[-*] ", text)):
        item = item.removesuffix(" ili").lower()
        if not item:
            continue
        other = re.fullmatch(r"(.*?) \(([^()]*)\)", item)
        if item in ENGLISH or item in BASE:
            names.append((ENGLISH | BASE)[item])
        elif other and (ENGLISH | BASE).get(other[1]):
            names.append(f"{(ENGLISH | BASE)[other[1]]} (also printed: {other[2]})")
        else:
            raise SystemExit(f"no English name for the condition {item!r} in {part!r}")
    if not names:
        raise SystemExit(f"no condition in {part!r}")
    return "a completed specialisation in " + ("one of: " if len(names) > 1 else "") + "; ".join(names)


def norms_of(paragraph: str, annex: str, who: str, group: str) -> list[dict]:
    heading, *parts = paragraph.split(" | ")
    name = re.sub(r"^\d+\. ", "", heading).lower()
    sub = annex == "Prilog 2"
    kind, trainee = ("subspecialisation", "trainee subspecialist (subspecijalizant)") if sub else ("specialisation", "trainee specialist (specijalizant)")
    earned = next((m[1] for p in parts if (m := EARNED.match(p))), "").rstrip(".")
    durations = [i for i, p in enumerate(parts) if DURATION.match(p)]
    out = []
    for n, i in enumerate(durations):
        conditions = []
        if sub:
            # the condition printed before or after the only duration, or after each of the two
            found = [p for p in (parts[i + 1:i + 2] if len(durations) > 1 else parts) if CONDITION.match(p)]
            conditions.append(base(found[0]))
            if group == RADIOLOGY:
                conditions.append("as added by 84/26 (in force 31. 10. 2026)" if name == GROUP_84 else "as added by 53/26 (in force 23. 7. 2026)")
        elif found := [p for p in parts if p.startswith("Uvjeti za kandidate")]:
            conditions.append("the candidate completed the Faculty of Science, department of physics, 240 ETC (as printed) credits")
        quote = paragraph
        if name == "porodična medicina":
            quote = " | ".join(parts[:i + 1]) if not n else parts[i - 1] + " | " + parts[i]
            if n:
                conditions.append("the shorter table is printed after the sentence that the plan and programme are adapted for a candidate who completed another "
                                  "specialisation or a programme of additional training in family medicine; the asterisk after the duration is explained nowhere in the annex")
        elif len(durations) > 1:
            quote = f"{heading} … {parts[i]} | {parts[i + 1]}"
        values = {"duration_months": months(parts[i])}
        if group == RADIOLOGY and sub:
            values["applies_from"] = "2026-10-31" if name == GROUP_84 else "2026-07-23"
        action = f"the {kind} in {ENGLISH[name]} lasts {values['duration_months']} months"
        if program := re.search(r"program (\d)", parts[i]):
            action += f" (programme {program[1]})"
        if earned:
            action += f"; title earned by the examination: {earned}"
        out.append({"article": annex, "modality": "definition", "addressee": f"{trainee}, {who}", "action": action, "conditions": conditions, "values": values,
                    "refs": [{"Prilog 1": "čl. 2 st. 4", "Prilog 2": "čl. 2 st. 5", "Prilog 3": "čl. 2 st. 6"}[annex]], "quote": quote})
    return out


def main() -> None:
    act = folder(SLUG)
    entries = [json.loads(x) for x in (act / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    path = act / "norms.jsonl"
    lines = [x for x in path.read_text(encoding="utf8").splitlines() if not json.loads(x)["article"].startswith("Prilog ")]
    for entry in (e for e in entries if e["article"].startswith("Prilog ")):
        who, group, count = "doctor of medicine", "", 0
        for paragraph in entry["paragraphs"]:
            if " | " not in paragraph:
                group = paragraph
                if part := re.match(r"PRILOG (\d\.\d\.)", paragraph):
                    who = WHO[part[1]]
                continue
            if entry["article"] == "Prilog 3":
                who = WHO[re.sub(r"^\d+\. ", "", paragraph.split(" | ")[0]).lower()]
            for norm in norms_of(paragraph, entry["article"], who, group):
                count += 1
                norm_id = f"fbih/{SLUG}#prilog-{entry['article'].split()[1]}" + (f".{count}" if count > 1 else "")
                lines.append(json.dumps({"id": norm_id, **norm}, ensure_ascii=False))
        print(f"{entry['article']}: {count} norms")
    path.write_text("\n".join(lines) + "\n", encoding="utf8")


if __name__ == "__main__":
    main()
