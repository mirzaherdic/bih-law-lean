#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH rulebook on the percentage of military disability (41/04; MH-1586).

  python3 scripts/corpus/fbih_military_disability_norms.py

The norms of the articles and of the List's rules printed without a percentage (RULES) are written here by hand after reading
them; those of its percentages are made from the rows of the entry "Prilog", one per percentage. It stops when a rule has no
entry in RULES or an entry has no rule. Run it again after a rebuild: it overwrites both files.
"""
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_medical_assessment_norms as base  # noqa: E402

SLUG = "pravilnik-o-utvrdjivanju-procenta-vojnog-invaliditeta"
MISSING = "17/13 and 34/18, whose texts were not found, may have changed this provision"
RB = "this Rulebook"
PERCENT = "percentage of military disability (procenat vojnog invaliditeta)"
BODY = "body assessing military disability (not named in the rulebook)"
INVALID = "war invalid (vojni invalid)"
LAW = "Zakon o pravima branilaca i članova njihovih porodica (33/04, fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica)"
UP = "raise the percentage"
CHAPTERS = {"I": "arm", "II": "leg", "III": "head", "IV": "spine and spinal cord", "V": "larynx", "VI": "pharynx", "VII": "chest", "VIII": "pelvis", "IX": "neuroses and psychoses",
            "X": "tuberculosis", "XI": "heart diseases", "XII": "abdomen", "XIII": "urinary organs", "XIV": "genital organs", "XV": "other injuries and diseases"}
BOTH = "the changes are on both sides"
O, P, F, D = "obligation", "permission", "prohibition", "definition"


def up(low, high=None):
    return {"increase_percent": low} if high is None else {"increase_percent_min": low, "increase_percent_max": high}


# (point, or note number as "n1") -> its rules in the order of the page: modality, action, conditions, values, refs
RULES = {
    "6": [(O, "set the percentage as for an amputation", ["very marked contractures in a bad position that practically exclude every function"], {}, [])],
    "7": [(O, "take into account how much the single fingers matter for the function of the hand as a whole", ["points 2 and 5 are applied"], {}, ["Prilog tač. 2", "Prilog tač. 5"])],
    "21": [(O, "add 10 percent", ["amputation of the thumb with any two fingers (item a)", "the index finger is amputated too"], up(10), [])],
    "31": [(O, "set the percentage by the scheme of items a) to c), adding up the percentages for the lost joints of each finger: a sum over 15 % gives 20 %, over 25 % gives 30 %, and so on", ["partial amputation of several fingers"], {}, [])],
    "35": [(O, f"{UP} by 10 or 20, by the damage to the function", ["ankylosis of the wrist in an unfavourable position"], up(10, 20), [])],
    "52": [(O, f"{UP} by 20 or 30", ["the changes of points 48 to 51 are on both sides"], up(20, 30), ["Prilog tač. 48", "Prilog tač. 51"])],
    "54": [(O, "set the percentage by the harmful consequences for the function of the elbow joint; old dislocations and the consequences of dislocations likewise", ["fractures and dislocations of the elbow"], {}, [])],
    "63": [(O, "set a permanent percentage", ["loose joint of one shoulder", "it cannot be healed by an operation"], {}, [])],
    "65": [(O, "assess as contractures and ankyloses", ["old and unreduced dislocations of the shoulder"], {}, [])],
    "68": [(O, "take fractures of the collarbone into account only if the mobility of the shoulder joint is limited or there are complications with the neighbouring nerves or blood vessels", [], {}, [])],
    "79": [(O, f"{UP} by 20 or 30", ["paralysis of any of the nerves of points 69 to 77 on both arms"], up(20, 30), ["Prilog tač. 69", "Prilog tač. 77"]),
           (O, "set the percentage by the motor weakness, the change of the electromyographic finding and the finding of a neurologist", ["conditions of points 70, 71 and 75"], {}, ["Prilog tač. 70", "Prilog tač. 71", "Prilog tač. 75"])],
    "81": [(O, "set the percentage as for an amputation of the toes", ["ankylosis of all toes in a bad position that hinders walking"], {}, [])],
    "86": [(O, f"{UP} by 10 or 20", ["the amputations of points 83, 84 and 85 are on both legs"], up(10, 20), ["Prilog tač. 83", "Prilog tač. 84", "Prilog tač. 85"])],
    "91": [(O, f"{UP} by 20", ["contracture of the foot in equinus", BOTH], up(20), [])],
    "99": [(O, f"{UP} by 20 or 30 %", ["the changes of points 96 to 98 are on both sides"], up(20, 30), ["Prilog tač. 96", "Prilog tač. 98"])],
    "104": [(O, f"{UP} by 20 or 30", ["contracture of both knees"], up(20, 30), [])],
    "105": [(O, f"{UP} by 20 or 30", ["arthroplasty and artificial joint on both sides (knee)"], up(20, 30), [])],
    "110": [(O, f"{UP} by 10 or 20", ["fracture of the thigh bone shortened by over 3 to 6 cm", "deformation or contracture in the neighbouring joints besides the shortening"], up(10, 20), [])],
    "111": [(O, f"{UP} by 10 or 20", ["fracture of the thigh bone shortened by over 6 cm", "deformation or contracture in the neighbouring joints besides the shortening"], up(10, 20), [])],
    "112": [(O, f"{UP} by 20", ["badly healed fracture of the neck of the thigh bone", "both neighbouring joints are damaged"], up(20), [])],
    "113": [(O, f"{UP} by 20", ["false joint of the thigh bone", BOTH], up(20), [])],
    "114": [(O, f"{UP} by 20", ["false joint of the neck of the thigh bone", BOTH], up(20), [])],
    "117": [(O, f"{UP} by 20 or 30", ["limited mobility of the hip joint", BOTH], up(20, 30), [])],
    "118": [(O, f"{UP} by 20 or 30", ["limited mobility of the hip, the leg in an unfavourable position", BOTH], up(20, 30), [])],
    "133": [(O, f"{UP} by 20 to 30", ["the paralyses or pareses of points 125 to 132 are on both sides"], up(20, 30), ["Prilog tač. 125", "Prilog tač. 132"])],
    "n1": [(O, "assess the percentage on the finding of a neurologist or physiatrist and an electromyographic finding that lets the degree of functional damage or loss be assessed", ["damage to the peripheral nerves of the legs (points 125 to 132)"], {}, ["Prilog tač. 125", "Prilog tač. 132"])],
    "145": [(O, f"{UP} by 10 or 20, by the degree of damage", ["the changes of points 141 to 143 are on both sides"], up(10, 20), ["Prilog tač. 141", "Prilog tač. 143"])],
    "149": [(O, "recognise a traumatic encephalopathy only on objective signs and positive laboratory findings; the subjective syndrome is not assessed as one", [], {}, []),
            (O, "have the fundus, an EEG, a psychological test and a computed tomography of the brain done", ["assessment under this point"], {}, [])],
    "150": [(O, f"{UP} by 40 to 60; in the gravest cases it is 100 %, group I (item ć)", ["epilepsy", "besides the attacks, however frequent, permanent mental changes that gravely compromise social behaviour"], {**up(40, 60), "disability_percent_max": 100, "group": 1}, []),
            (O, "set the percentage only after an observation in hospital, at a neurological department, that finds every element needed (cause, frequency of the attacks, degree of mental changes)", ["epilepsy"], {}, []),
            (P, "give the assessment during treatment too", ["epilepsy", "the observation in hospital found every element needed"], {}, [])],
    "156": [(O, f"{UP} of 50 % by 10 % for each 0,20 of lost sight on the other eye (a loss of 0,40: 70 %); the loss of sight on both eyes is assessed in the same way (0,80 and 0,60: 30 %)", ["sight is lost on one eye and reduced on the other, or reduced on both"], {"increase_percent": 10, "per_loss_of_sight": 0.2}, []),
            (O, "assess the loss of sight with correction", [], {}, [])],
    "157": [(D, "the complete loss of sight on one eye means an acuity under 0,05", [], {"visual_acuity_under": 0.05}, [])],
    "165": [(O, "set the percentage temporarily", ["scar on the mouth", "it can be repaired by an operation"], {}, [])],
    "174": [(O, "assess on the basis of an otological and an audiometric finding", ["damage to hearing"], {}, [])],
    "176": [(O, "assess the disfigurement of other exposed parts of the body too (arms and legs)", ["the war invalid is a woman", "no assessment was made under čl. 5"], {}, ["čl. 5"])],
    "184": [(O, "assess incomplete atrophies of the optic nerve by the degree of damage to sight", [], {}, [])],
    "188": [(O, "set the percentage temporarily, then assess again with an obligatory electronystagmography ('elektrospazmografija' in the copy) and a neurologist's finding", ["isolated uncompensated damage to the vestibular apparatus"], {"temporary_years": 2}, [])],
    "194": [(O, "award the allowance for care and help of another person only for fresh hemiplegias, temporarily, and permanently where a contracture of the leg in flexion makes walking impossible even with aids", ["hemiplegia"], {"temporary_years": 1}, ["Pravilnik o dodatku za njegu i pomoć od strane drugog lica vojnih invalida (41/04)"])],
    "195": [(O, "assess with obligatory hospitalisation in a neuropsychiatric health organisation", ["thalamic syndromes"], {}, [])],
    "196": [(O, "assess on evidence of a direct link between the brain injury and the mental disorders, and set the percentage on a detailed examination of the mental functions", ["organic traumatic psychosyndrome"], {}, [])],
    "n2": [(O, "assess on an electromyographic finding and the opinion of a neurologist and a physiatrist, and if needed on treatment in a neurological department of a hospital", ["conditions of points 205 to 209"], {}, ["Prilog tač. 205", "Prilog tač. 209"])],
    "223": [(O, "have ergospirometric tests and an analysis of the blood gases done", ["assessment under this point"], {}, [])],
    "229": [(O, "set the percentage for the most damaged organ and raise it by 10 to 30, by the gravity of all injuries", ["healed fracture of the pelvic bones with an injury of neighbouring organs"], up(10, 30), [])],
    "230": [(O, "set the percentage temporarily for up to five years, then permanently", ["clinically established neurotic disorders"], {"temporary_years_max": 5}, [])],
    "231": [(O, "set the percentage temporarily for up to five years, then permanently", ["clinically established psychoses"], {"temporary_years_max": 5}, [])],
    "232": [(O, "take neuroses and psychoses into account as a ground of military disability, as diseases whose rise was considerably affected by the exertions in those circumstances", ["they first appeared in the circumstances of čl. 3 of the law", "it was established that they can no longer be removed or eased by psychotherapy or other treatment"], {}, [LAW]),
            (O, "take into account, besides the gravity of the disease, how long and to what hardships the invalid was exposed", ["neuroses and psychoses"], {}, []),
            (F, "set a military disability for neuroses and psychoses", ["the first signs did not appear in those circumstances, nor within six months of their end (čl. 3 st. 1 to 4 of the law), nor within 30 days of the discharge from the Armed Forces (čl. 3 st. 5 of the law)"], {"first_signs_within_months": 6, "first_signs_within_days_after_discharge": 30}, [LAW])],
    "233": [(O, "set a military disability for psychopathy only in case of a neurotic and psychotic decompensation (points 230 and 231)", [], {}, ["Prilog tač. 230", "Prilog tač. 231"])],
    "234": [(O, "diagnose PTSD by a multi-method approach, on the opinions of two psychiatrists based on a clinical structured examination under ICD-10 or DSM-4 and an annex based on at least one instrument for diagnosing PTSD and the MMPI-2", ["mental disorders linked to a war trauma"], {"count_min": 2}, [])],
    "240": [(O, f"{UP} by 20 in the first year after the operation, by the cardiorespiratory function, with an obligatory control before the commission at the latest six months after the operation", ["state after operations on the chest because of tuberculosis of the lungs"], {**up(20), "deadline_months": 6, "deadline_from": "the operation"}, [])],
    "242": [(O, "set the percentage by the importance of the organ and the activity of the process", ["tuberculosis of other bones and joints, not named in 'point 239' (as printed; the bones and joints stand in point 241)"], {}, ["Prilog tač. 239"])],
    "243": [(O, "assess the consequences as for a trauma of the organ and raise the percentage by 10 to 30, by the nature of the disease, the quality of the healing and the need of preventive immobilisation", ["healed tuberculosis of bones and joints"], up(10, 30), [])],
    "244": [(O, "set the percentage as for other diseases of the organ, taking into account the tuberculous nature of the process and the general state of health", ["tuberculosis of other organs"], {}, [])],
    "n3": [(O, "as a rule do not apply the principle of aggravation of čl. 11 of the law, but hold that the disease arose in the circumstances of čl. 3 of the law; set the percentage only for the aggravation if the disease existed before, was not fully healed or caused a disability over 20 % under this List (it is held to have existed before if an active process was found within six weeks of the beginning of those circumstances or the state is plainly older)", ["tuberculosis"], {"earlier_disability_percent_over": 20, "active_process_within_weeks": 6}, [LAW])],
    "n4": [(D, "the causal link between a wound or injury and tuberculosis is held to exist if the injured organ or part of the body has the disease and its first signs arose after six weeks and at the latest six months from the wounding or injury", ["tuberculosis linked to a wound or injury"], {"first_signs_after_weeks": 6, "first_signs_within_months": 6}, [])],
    "n5": [(O, "set the percentage temporarily for up to five years: for tuberculosis of the lungs with a control every six months and then permanently, for tuberculosis of the bones also up to five years", ["tuberculosis"], {"temporary_years_max": 5, "control_every_months": 6}, [])],
    "247": [(O, "prove and establish the size and gravity of the damage to the valves, the heart muscle and the pericardium and the enlargement of the heart, besides a clinical examination, by X-ray and electrocardiography and, if needed, by further methods", [], {}, [])],
    "250": [(P, f"{UP} of points 245 and 246 by 10 to 30, up to 100 (group II)", ["post-traumatic penetrating or non-penetrating injury of the heart with damage to the valves, pericardium or heart muscle, or after an operation on the heart"], {**up(10, 30), "disability_percent_max": 100, "group": 2}, ["Prilog tač. 245", "Prilog tač. 246"])],
    "n6": [(F, "take involutive and old-age changes of the cardiovascular system into account; for organic diseases of the heart valves and the myocardium that arose in the circumstances of čl. 3 of the law, or at the latest three months after the end of the war, the whole damage to the heart is taken into account", [], {"months_after_war_max": 3}, [LAW])],
    "264": [(F, "take non-traumatic hernias into account", [], {}, [])],
    "275": [(O, "assess as for nephritis", ["chronic pyelonephritis on both sides", "considerable damage to the function of the kidneys"], {}, [])],
    "285": [(O, "set the percentage of the point that provides for the complication", ["narrowing of the urethra", "a complication of the bladder or the kidneys"], {}, [])],
    "298": [(O, "take existing complications into account (tuberculosis of the lungs, cardiovascular, nervous and of the eyes)", ["diabetes mellitus"], {}, [])],
    "304": [(P, f"{UP} by 10", ["a badly healed fracture, pseudoarthrosis, contracture or ankylosis with a chronic osteomyelitis"], up(10), [])],
}


def values(cell):
    numbers = [int(x) for x in re.findall(r"\d+", cell)]
    if cell.startswith(("ispod", "manje")):
        out = {"disability_percent_under": numbers[0]}
    elif cell.startswith("do"):
        out = {"disability_percent_max": numbers[0]}
    elif len(numbers) == 2:
        out = {"disability_percent_min": numbers[0], "disability_percent_max": numbers[1]}
    else:
        out = {"disability_percent": numbers[0]}
    if m := re.search(r"(II ili I|II|I) grupa", cell):
        if m[1] == "II ili I":
            out |= {"group_min": 1, "group_max": 2}
        else:
            out["group"] = len(m[1])
    return out


def table(n):
    chapter, notes, used = "", 0, set()

    def rule(key, article, line):
        rules = RULES.get(key, [])
        index = sum(1 for k, _ in used if k == key)
        if index >= len(rules):
            raise SystemExit(f"point {key}: rule without a norm: {line!r}")
        used.add((key, index))
        modality, action, conditions, vals, refs = rules[index]
        where = f"note {key[1:]} (chapter: {chapter})" if key.startswith("n") else f"point {key} (chapter: {chapter})"
        n.add(article, modality, PERCENT if modality == D else BODY, f"{where}: {action}", [*conditions, MISSING], vals, refs, line)

    for p in n.text["Prilog"]:
        if p.startswith(" | "):
            if m := re.match(r" \| GLAVA ([IVX]+) - ", p):
                chapter = CHAPTERS[m[1]]
            continue
        if not (m := re.match(r"(\d+)\. \| ", p)):
            notes += 1
            rule(f"n{notes}", "Prilog napomena" + (f"@{notes}" if notes > 1 else ""), p)
            continue
        number, lines, title = m[1], p[m.end():].split("\n"), ""
        article = f"Prilog tač. {number}"
        for k, line in enumerate(lines):
            text, _, cell = line.partition(" | ")
            item = re.match(r"(\w)\)", text)
            if k == 0 and not cell and text.endswith(":"):
                title = text.rstrip(":")
                if number != "31":
                    continue
            if not cell:
                rule(number, article, line)
                continue
            where = f"point {number}" + (f" {item[1]})" if item else "") + f" (chapter: {chapter})"
            subject = "; ".join(x for x in (title if item else lines[0].partition(" | ")[0] if k else "", text) if x)
            temporary = ["the percentage is temporary for the time the text says"] if "privremen" in subject else []
            n.add(article, D, PERCENT, f"{where}: {cell} for '{subject}'", [*temporary, MISSING], values(cell), quote=line)
    left = {(k, i) for k, v in RULES.items() for i in range(len(v))} - used
    if left:
        raise SystemExit(f"rules without a place in the List: {sorted(left)}")


def main():
    base.ISSUE = "MH-1586"
    n = base.Norms(SLUG)

    def a(article, modality, addressee, action, conditions=(), vals=None, refs=(), quote=None):
        conditions = [conditions] if isinstance(conditions, str) else list(conditions)
        return n.add(article, modality, addressee, action, [*conditions, MISSING], vals, refs, quote)

    a("čl. 1", D, RB, "sets how the percentage of military disability is set by the degree of damage to the organism caused by a wound, injury or disease in the circumstances of the law, and other conditions and criteria", refs=LAW)
    a("čl. 2", O, BODY, "set the percentage of military disability under this rulebook and the Lista procenta vojnog invaliditeta, printed with it and part of it", refs="Prilog")
    a("čl. 3 st. 1", O, BODY, "as a rule set a lower percentage than the List's for the complete loss (amputation) of the organ", "a part of the body is damaged to a great extent")
    a("čl. 3 st. 2", P, BODY, "set the percentage the List gives for the complete loss (amputation) of the organ", "the organ exists but is so damaged that it is functionally quite unusable")
    several = "the disability comes from several woundings, injuries or diseases"
    a("čl. 4 st. 1", F, BODY, "add up the percentages of the List for the single damages", several, quote="procenti predviđeni u Listi za pojedina oštećenja organizma ne sabiraju se")
    a("čl. 4 st. 1", O, BODY, f"take the damage with the highest percentage as the base and {UP} by 10 % to 30 %, by the effect of the other damages on the whole organism", [several, "the List gives at least 20 % for each of those damages"],
      {**up(10, 30), "other_damage_percent_min": 20}, quote="nego se kao osnov uzima oštećenje koje povlači najveći procenat, pa se taj procenat povećava za 10% do 30%, s obzirom na uticaj ostalih oštećenja na cijeli organizam, i to samo ako je i za svako od tih oštećenja u Listi predviđeno najmanje od po 20%")
    a("čl. 4 st. 2", P, BODY, f"{UP} for the damage with the highest percentage by more than 30 %, up to 100 % (group II)", ["at least two damages of st. 1 have 50 % or more each in the List", "marked damage to the organism and a number of functions"],
      {"increase_percent_over": 30, "other_damage_percent_min": 50, "disability_percent_max": 100, "group": 2}, "čl. 4 st. 1")
    a("čl. 4 st. 3", P, BODY, f"{UP} for the basic damage by 40 %", "four or more damages of st. 1 have under 50 % and at least 20 % each in the List", {"increase_percent": 40, "count_min": 4, "other_damage_percent_min": 20, "other_damage_percent_under": 50}, "čl. 4 st. 1")
    a("čl. 4 st. 4", O, BODY, "set 100 %, group I", ["because of all damages of st. 1 the invalid is immobile", "the invalid cannot meet basic physiological needs without another person's help"], {"disability_percent": 100, "group": 1}, "čl. 4 st. 1")
    a("čl. 4 st. 5", P, BODY, "set a percentage of 20 % to 30 %", ["several wounds or injuries, each under 20 % in the List", "all of them together damage the whole organism by 20 % or up to 30 %"], {"disability_percent_min": 20, "disability_percent_max": 30, "other_damage_percent_under": 20})
    women = ["the war invalid is a woman", "anatomical and functional damage of parts of the body (amputation, contracture, paralysis, shortening of the leg by over 3 cm, loss of an eye, pseudoarthrosis, grave varicosities with elephantiasis, post-traumatic epilepsy, complete deafness, parkinsonism, grave osteomyelitis with a fistula)"]
    q = "procenti predviđeni u Listi povećavaju se za 10% ako su manji od 60%, odnosno povećavaju se za 20% - ako su 60% ili veći od 60%"
    a("čl. 5", O, BODY, f"{UP} of the List by 10 %, up to 100 % (group II)", [*women, "the percentage is under 60 %"], {"increase_percent": 10, "disability_percent_under": 60, "disability_percent_max": 100, "group": 2}, quote=q)
    a("čl. 5", O, BODY, f"{UP} of the List by 20 %, up to 100 % (group II)", [*women, "the percentage is 60 % or more"], {"increase_percent": 20, "disability_percent_min": 60, "disability_percent_max": 100, "group": 2}, quote=q + ". To povećanje može iznostiti do 100% - II grupa")
    a("čl. 6 st. 1", O, BODY, "set the percentage as if the damage to both paired organs had arisen in the circumstances of čl. 3 of the law; it may be set up to 100 %, group I", ["a person without one paired organ", "loss of the other, or damage to it of at least 60 %, in the circumstances of čl. 3 of the law"],
      {"other_organ_damage_percent_min": 60, "disability_percent_max": 100, "group": 1}, LAW)
    after = ["one paired organ was gravely damaged or lost in the circumstances of čl. 3 of the law and a percentage was set for it", "the other was lost or damaged by at least 60 % after those circumstances and independently of their consequences"]
    a("čl. 6 st. 2", O, BODY, "set the percentage for the damage to or loss of both paired organs and lower it by 20 %", after, {"other_organ_damage_percent_min": 60, "decrease_percent": 20}, LAW,
      "procenat vojnog invaliditeta se određuje za oštećenje, odnosno gubitak oba parna organa i umanjuje za 20%")
    a("čl. 6 st. 2", O, BODY, "set 100 %, group II", [*after, "the List gives 100 %, group I, for such damage"], {"disability_percent": 100, "group": 2}, "čl. 12", "Ako se za ovakvo oštećenje organizma u Listi predviđa 100% - I grupa, određuje se 100% vojnog invaliditeta - II grupa")
    a("čl. 6 st. 3", D, "damage to the other eye in the sense of st. 1 and 2", "is a loss of the eye's function by at least one half (loss of sight of at least 5/10)", vals={"loss_of_sight_min": 0.5}, refs=["čl. 6 st. 1", "čl. 6 st. 2"])
    a("čl. 7", P, BODY, f"{UP} for an amputated leg or arm by 10 %", "the stump is unfit for a prosthesis", up(10))
    a("čl. 8", O, BODY, f"{UP} by 10 to 30 %", "clinical observation and a documented anamnesis can prove neuromas ('neurizmi' in the copy) with pain and disturbances in the phantom limb, or causalgia", up(10, 30))
    a("čl. 9 st. 1", P, BODY, f"{UP} by 10 or 20 %, up to 100 % (group II)", ["a wartime war invalid who as a minor or as a prisoner of war was exposed to hard conditions of life during the war", "psychosomatic damage to the organism because of it"], {**up(10, 20), "disability_percent_max": 100, "group": 2}, "čl. 9 st. 3")
    a("čl. 9 st. 2", P, BODY, f"{UP} set in the List by 10 or 20 %, up to 100 % (group II)", ["the war invalid was a minor when the disability arose", "a psychosomatic disorder arose from the damage for which the disability was set, at the latest one year after the disability arose"], {**up(10, 20), "disability_percent_max": 100, "group": 2, "disorder_within_years": 1}, "čl. 9 st. 3")
    a("čl. 9 st. 3", D, PERCENT, "raised under st. 1 and 2 is at most 100 %, group II", vals={"disability_percent_max": 100, "group": 2}, refs=["čl. 9 st. 1", "čl. 9 st. 2"])
    a("čl. 10 st. 1", F, BODY, "take an endogenous or other inborn or acquired disposition as a ground for recognising military disability", "it conditions diseases whose etiology is unknown or not yet surely established")
    a("čl. 10 st. 2", P, BODY, "by way of exception recognise the military disability in part", "the first signs of the disease of st. 1 arose in the circumstances of čl. 3 of the law, or the state of health grew considerably worse in them, or they hindered proper treatment", refs=["čl. 10 st. 1", LAW])
    a("čl. 10 st. 3", D, "diseases of st. 1", "include schizophrenia, manic-depressive psychoses, epileptic disease, neuroses, psychopathies, post-traumatic stress disorders, amyotrophic nervous diseases, multiple sclerosis, diabetes, every endocrine disease (but Addison's disease of tuberculous etiology), ulcer disease, allergic diseases, "
      "spondyloses, spondylarthroses, rheumatoid arthritis, discopathies, essential hypertension, inborn heart defects, lithiases, polycystic diseases, malignant neoplastic processes, trophic changes of the limbs unless from freezing or typhus, and every other disease of endogenous and unknown etiology", refs="čl. 10 st. 1")
    a("čl. 10 st. 4", O, BODY, "set the percentage without applying st. 1 and 2", "malignant neoplastic processes or diabetes that arose from a wound or injury", refs=["čl. 10 st. 1", "čl. 10 st. 2"])
    a("čl. 11", O, BODY, "take scars into account if they hinder the function of an organ or part of the body or cause disfigurement")
    a("čl. 12", D, "military disability of group I", "may be set only for damages for which the List gives 100 %, group I, and in the cases of čl. 4 and čl. 6 st. 1", vals={"disability_percent": 100, "group": 1}, refs=["čl. 4", "čl. 6 st. 1", "Prilog"])
    a("čl. 13", F, BODY, "take into account damage that comes from ageing, or education, occupation, means, talent and other facts", "unless this rulebook provides otherwise")
    a("čl. 14 st. 1", O, BODY, "set the percentage permanently or temporarily")
    a("čl. 14 st. 2", O, BODY, "set a temporary percentage", "the damage is likely to improve considerably by any medical means (operation, physical therapy and rehabilitation, medicines and others)")
    a("čl. 14 st. 3", P, BODY, "as a rule set a temporary percentage for up to two years; a permanent one is set afterwards", "unless this rulebook or the List provides otherwise", {"temporary_years_max": 2})
    a("čl. 15", O, BODY, "set the percentage by the principles of medical science and by analogy with this rulebook's provisions on similar damage; it may be lower than the List's", "the damage is not provided for in this rulebook")
    a("čl. 16", P, INVALID, "ask for a new percentage before the period for a request under čl. 49 st. 1 of the law expires", "damage linked to the military disability arose: removal of an organ, operations on vital organs, decompensation of the heart, liver, lungs, kidneys or pancreas, paralysis of nerves, active tuberculosis, loss of or grave damage to a paired organ", refs=LAW)
    a("čl. 17", D, RB, "applies from the start of application of the law 33/04 and also to the beneficiaries of its čl. 69 st. 2", refs=LAW)
    a("čl. 18", D, RB, "the rulebook on the percentage of military disability (Službeni list RBiH 2/92, 6/94, 13/94) and that on the percentage of bodily damage of war invalids (Narodni list HR-HB 29/96) end when its application starts")
    a("čl. 19", D, RB, "enter into force on the day after publication in Službene novine Federacije BiH")
    table(n)
    n.write()


if __name__ == "__main__":
    main()
