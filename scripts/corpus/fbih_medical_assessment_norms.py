#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the four acts of fbih_medical_assessment.py (MH-1571).

  python3 scripts/corpus/fbih_medical_assessment_norms.py

The norms of the articles are written here by hand after reading them; those of the List's table (entry "Prilog") are made
from its rows: one per percentage, one per rule printed without one, one per note. A quote left out is the whole
provision, copied from articles.jsonl. Run it again after a rebuild: it overwrites both files.
"""
import json
import re
from pathlib import Path

FBIH = Path(__file__).resolve().parents[2] / "corpus" / "fbih"
ISSUE = "MH-1571"
P = "pravilnik-o-jedinstvenim-kriterijima-i-pravilima-postupka-medicinskog-vjestacenja-zdravstvenog-stanja"
L = "lista-invaliditeta"
N = "pravilnik-o-dodatku-za-njegu-i-pomoc-od-strane-drugog-lica-vojnih-invalida"
O = "pravilnik-o-ortopedskom-dodatku-vojnih-invalida"

INST = "Institute for Medical Assessment of Health (Institut za medicinsko vještačenje zdravstvenog stanja)"
PHYS = "assessing physician (ljekar vještak)"
PANEL = "second-instance panel (vijeće u drugostepenom postupku)"
CONTROL = "internal medical controller (interni medicinski kontrolor)"
DIRECTOR = "director of the Institute (direktor Instituta)"
REVIEW = "internal review commission (Komisija za internu reviziju)"
PERSON = "person assessed (lice čije se medicinsko vještačenje vrši)"
APPL = "applicant (podnosilac zahtjeva)"
STAFF = "authorised administrative worker of the Institute (ovlašteni radnik)"
RB, LIST = "this Rulebook", "this List"
PERCENT = "percentage of disability (procenat invaliditeta)"
CARE = "degree of the allowance for care and help of another person (stepen dodatka za njegu i pomoć od strane drugog lica)"
ORTHO = "war invalid (vojni invalid)"
FO = "finding, assessment and opinion (Nalaz, ocjena i mišljenje)"
OLD_LIST = "Lista procenta vojnog invaliditeta (41/04, fbih/pravilnik-o-utvrdjivanju-procenta-vojnog-invaliditeta Prilog)"
VET_LAW = "Zakon o pravima branilaca i članova njihovih porodica (33/04, fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica)"


class Norms:
    def __init__(self, slug):
        self.slug, self.out, self.count, self.records = slug, [], {}, []
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (FBIH / slug / "articles.jsonl").open(encoding="utf8"))}

    def provision(self, article):
        name, st, item = re.fullmatch(r"(čl\. \d+)(?: st\. (\d+))?(?: tač\. (\w+))?", article).groups()
        paragraphs = self.text[name]
        text = "\n".join(paragraphs) if not st else next(
            (p for p in paragraphs if p.startswith(f"({st})")), paragraphs[int(st) - 1])
        return text if not item else next(line for line in text.split("\n") if line.startswith(f"{item})"))

    def add(self, article, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        base = article.replace("čl. ", "cl-").replace(" st. ", "-").replace("Prilog tač. ", "prilog-t") \
            .replace("Prilog napomena", "prilog-n").replace(" tač. ", "-t")
        self.count[base] = self.count.get(base, 0) + 1
        ident = f"fbih/{self.slug}#{base}" + (f".{self.count[base]}" if self.count[base] > 1 else "")
        self.out.append({"id": ident, "article": article, "modality": modality, "addressee": addressee, "action": action,
                         "conditions": [conditions] if isinstance(conditions, str) else list(conditions), "values": values or {},
                         "refs": [refs] if isinstance(refs, str) else list(refs), "quote": quote or self.provision(article)})
        return ident

    def covered(self, provision, note, *norms):
        self.records.append({"provision": provision, "status": "covered", "norms": list(norms), "note": note, "issue": ISSUE})

    def none(self, provision, note):
        self.records.append({"provision": provision, "status": "no_norm", "note": note, "issue": ISSUE})

    def write(self):
        for name, rows in (("norms.jsonl", self.out), ("coverage.jsonl", self.records)):
            path = FBIH / self.slug / name
            if rows:
                path.write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
            elif path.exists():
                path.unlink()
        print(self.slug, len(self.out), "norms", len(self.records), "records")


def rulebook():
    n = Norms(P)
    a = n.add
    i = a("čl. 1", "definition", RB, "govern the uniform criteria and rules of the medical assessment of health done at the Institute in proceedings on rights from "
          "pension and disability insurance; social protection, the protection of children and persons with disabilities and of civilian victims of war; the protection of veterans and "
          "war invalids; defence; and every other assessment (at the request of courts, insurers, legal and natural persons)")
    n.covered("čl. 1", "The action lists every field of the dashed list.", i)
    for t, text in zip("abcde", ("uniform criteria of medical assessment", "uniform rules of the procedure (minimum documentation filed with the request, recording and handling of requests, minimum content of the forms)",
                                 "economical and quick procedure", "highest level of medical expertise",
                                 "two instances (competence and work of the assessing physicians in each), with internal control and internal review")):
        a(f"čl. 2 tač. {t}", "definition", "principles of medical assessment", text)
    a("čl. 3", "definition", "medical assessment", "is done in a first-instance and a second-instance procedure")
    a("čl. 4 st. 1", "competence", PHYS, "do the medical assessment in the first instance, as an individual", "experience in medical assessment")
    a("čl. 4 st. 2", "competence", PANEL, "do the medical assessment in the second instance", "a panel of two assessing physicians with considerable experience in medical assessment", {"members": 2})
    a("čl. 4 st. 3", "permission", INST, "engage outside associates in the procedure of medical assessment", "of the highest level of education and clinical experience")
    a("čl. 5", "obligation", INST, "respect the personality of the person assessed and of other participants, and keep secret the data whose disclosure could harm that person or another natural or legal person")
    a("čl. 6 st. 1", "definition", "medical assessment of health", "assessment of the physical, sensory, mental and intellectual state, to assess the degree of bodily damage, the capacity for work, the capacity for life and other circumstances of the person")
    a("čl. 6 st. 2", "obligation", INST, "apply the International Classification of Diseases ICD-10 (MKB 10), with the criteria for the degree of bodily damage aligned with the WHO classification of functioning, disability and health (MKF)")
    a("čl. 6 st. 3", "definition", "Lista invaliditeta U.O. 10/21", "the criteria for assessing the degree of bodily damage, aligned with the MKF, are part of this rulebook", refs="Lista invaliditeta (63/21)")
    a("čl. 7", "obligation", INST, "assess only permanent, that is final, changes of health: permanent damage to the organism",
      ["caused by disease (congenital or acquired), injury or wounding, whatever its cause", "it cannot be removed by medical rehabilitation and protection"])
    a("čl. 8 st. 1", "definition", "medical assessment", "is done at the request of the competent body, institution or other legal person conducting proceedings on a right (pension and disability insurance, social, child, disability protection, civilian victims of war, veterans and war invalids, defence) "
      "and at the request of courts, insurers and other legal persons")
    a("čl. 8 st. 2", "permission", APPL, "start the procedure by a personal request, by the place of residence", "under the rules in force the right needs a medical assessment or the Institute's finding, assessment and opinion")
    a("čl. 8 st. 3", "obligation", "bodies, institutions and legal persons (organi, institucije i pravna lica)", "start the procedure according to their own seat and their subject-matter or territorial jurisdiction")
    a("čl. 8 st. 4", "obligation", "legal representative", "file the request for medical assessment by the applicant's place of residence", "the applicant is a minor or has no legal capacity")
    dep = "the territorially competent first-instance department of the Institute"
    a("čl. 9 st. 1", "definition", "procedure in social, child and disability protection", f"is started at {dep}")
    a("čl. 9 st. 2", "competence", "pension and disability insurance service (nadležna služba penzijskog i invalidskog osiguranja)", f"start the procedure in the field of pension and disability insurance at {dep}")
    a("čl. 9 st. 3", "definition", "procedure for civilian victims of war", f"is started at the request of the centre for social work or of the municipal or city service for social protection or the protection of civilian victims of war, at {dep}")
    a("čl. 9 st. 4", "definition", "procedure in the protection of veterans and war invalids", f"is started at the request of the municipal, city or cantonal service for that field and, in cases set by special rules, of the Federal Ministry for veterans, at {dep}")
    a("čl. 9 st. 5", "definition", "procedure at the request of courts, insurers, legal and natural persons", "is started at the first-instance department by the seat of the court, insurer or legal person or by the residence or stay of the natural person")
    a("čl. 10 st. 1", "obligation", APPL, "give in the request enough data to conclude which kind of assessment is sought and which procedure of čl. 9 is started", refs="čl. 9")
    a("čl. 10 st. 2", "obligation", APPL, "file the request on the form set by the director of the Institute, published on the Institute's website and available at its premises", "a natural person files the request at a department of the Institute")
    file = "file with the request, as a minimum"
    a("čl. 11 st. 1 tač. a", "obligation", APPL, f"{file}: a certified copy of the identity card of the person assessed", "not where čl. 11 st. 2 applies")
    a("čl. 11 st. 1 tač. b", "obligation", APPL, f"{file}: the original or a certified copy of the registration of residence or stay (CIPS form) of the person assessed", ["not if a federal administrative body keeps the record of those facts", "not where čl. 11 st. 2 applies"])
    a("čl. 11 st. 1 tač. c", "obligation", APPL, f"{file}: the medical documentation the applicant has and the health record of earlier treatment", "the health record: if the applicant has it")
    a("čl. 11 st. 1 tač. d", "obligation", APPL, f"{file}: other documentation needed for the assessment", "in a procedure started by administrative bodies or institutions")
    a("čl. 11 st. 2", "permission", "administrative body or institution conducting the procedure", "deliver in the case file documents showing the needed data of the person instead of the documents of st. 1 a) and b)", "the request is made through that body or institution", refs="čl. 11 st. 1")
    a("čl. 11 st. 3", "obligation", APPL, "also file the documents and forms set by the law or bylaw on pension and disability insurance", "assessment in the field of pension and disability insurance")
    a("čl. 11 st. 4", "obligation", APPL, "also file the report of the injury at work or the medical documentation on the occupational disease", "an injury at work or an occupational disease")
    a("čl. 11 st. 5", "obligation", APPL, "also file the other documentation needed under the rules of that field", "assessment in the field of the protection of veterans and war invalids")
    a("čl. 11 st. 6", "obligation", APPL, "also file, where possible, a social anamnesis issued by the competent centre for social work", "assessment of bodily damage and mental difficulties for rights from social protection")
    a("čl. 12 st. 1", "definition", "medical documentation the applicant has", "in particular original medical documentation on the beginning, cause and circumstances of the disease, injury or wounding, the course, end, diagnosis and result of treatment, and the course, period, diagnosis and result of rehabilitation if there was one")
    a("čl. 12 st. 2", "definition", "medical documentation", "should also hold data on the state of health, in particular on the extent of anatomical and functional damage and the prognosis (improvement, no change or deterioration)")
    a("čl. 13", "definition", "verification of an occupational disease", "needs the documentation set by the law or by the competent ministry's bylaw under the rules on pension and disability insurance")
    a("čl. 14 st. 1", "obligation", STAFF, "receive the requests and register them in the protocol in the order of receipt")
    a("čl. 14 st. 2", "obligation", STAFF, "pass the requests to the authorised assessor for a preliminary look at the documentation, as a rule in the order of receipt", "after they are entered in the records")
    a("čl. 14 st. 3", "obligation", INST, "call on the applicant to complete the request with the missing documentation within a set time", "the preliminary look shows that the request or the documentation is incomplete")
    a("čl. 14 st. 4", "obligation", INST, "return the request to the applicant with reasons and an instruction on how to complete it, before entering it in the protocol", "on receipt the request is found plainly unfounded or incomplete, or the Institute not competent")
    a("čl. 15", "obligation", STAFF, "call the person to the examination, for a date set by the order of requests and the plan of work", "after registration of the request and the preliminary look at the documentation")
    a("čl. 16", "obligation", PHYS, "do the medical assessment on the day of the call", refs="čl. 4")
    a("čl. 17", "obligation", INST, f"give the {FO}", "after the medical assessment is done")
    a("čl. 18 st. 1", "obligation", INST, "express the assessment as a percentage under the Lista invaliditeta U.O. 10/21", "the right depends on the degree of bodily damage", refs="Lista invaliditeta (63/21)",
      quote="Ocjena nakon medicinskog vještačenja, kada se prava ostvaruju na osnovu stepena tjelesnog oštećenja, izražava se u procentima prema Listi invaliditeta broj U.O. 10/21 od 20.05.2021. godine koja čini sastavni dio ovog Pravilnika.")
    for t, text in zip("abcdef", ("congenital damage", "disease", "injury outside work", "injury at work", "wounding, injury or disease during the war", "a combination of these causes")):
        a(f"čl. 18 st. 1 tač. {t}", "definition", "cause of bodily damage", text)
    a("čl. 18 st. 2", "obligation", INST, "set a separate percentage for each damage", "several diseases and injuries affected the damage to the organism")
    a("čl. 18 st. 3", "prohibition", INST, "set the total percentage by simply adding the separate percentages")
    a("čl. 18 st. 4", "obligation", INST, "set the total percentage by taking the greatest damage found and raising it depending on how much the other damages affected the capacity for work or for life", refs="Lista invaliditeta (63/21) čl. 6")
    i = a("čl. 19", "definition", "assessment in the field of pension and disability insurance", "is worded under the rules on pension and disability insurance: no disability (loss of the capacity for work); loss of the capacity for work, category I; changed capacity for work, category II; incapacity for earning, or none; "
          "complete incapacity for earning, or none; complete incapacity for agricultural activity, or none; incapacity for independent life and work, or none; physical disability, or none (in percent)")
    n.covered("čl. 19", "The action lists every wording of the dashed list.", i)
    a("čl. 20 st. 1", "obligation", INST, "give the assessment 'Ispitivanje nije završeno' (examination not finished)", ["the examination and the documentation do not allow the state of health to be diagnosed", "new facts are found that may affect the assessment and need further examination"])
    a("čl. 20 st. 2", "obligation", INST, "give the assessment 'Liječenje nije završeno' (treatment not finished)", ["treatment and rehabilitation so far have not used every possibility", "further treatment and rehabilitation is expected to improve the state of health"])
    a("čl. 20 st. 3", "obligation", INST, "give the assessment 'Ispitivanje i liječenje nije završeno' (examination and treatment not finished)", "the circumstances of st. 1 and 2 exist at the same time", refs=["čl. 20 st. 1", "čl. 20 st. 2"])
    i = a("čl. 21", "obligation", INST, "word the assessment for the right to another person's help and care descriptively, under the rules of the field: 'ne pripada pravo za njegu i pomoć od drugog lica' or degree I, II or III of that right", values={"degrees": 3})
    n.covered("čl. 21", "Both wordings of the dashed list are in the action.", i)
    i = a("čl. 22", "obligation", INST, "word the assessment for the right to the orthopaedic allowance descriptively, under the rules of the field: degree I, II or III of the orthopaedic allowance, or none", values={"degrees": 3})
    n.covered("čl. 22", "Both wordings of the dashed list are in the action.", i)
    a("čl. 23", "obligation", INST, f"give the {FO} on the basis of the court's decision or the insurer's request, under the principles of the medical profession, this rulebook and the Lista invaliditeta", "the procedure is started at the request of courts or insurers")
    a("čl. 24 st. 1", "obligation", INST, f"deliver the {FO} to the person assessed or to the applicant", values={"deadline_days": 15, "deadline_from": "the assessment"})
    a("čl. 25 st. 1", "permission", PERSON, "file an objection (prigovor) for a new medical assessment", f"dissatisfied with the {FO} of the first-instance department", {"deadline_days": 8, "deadline_from": f"receipt of the {FO}"})
    a("čl. 25 st. 2", "prohibition", PHYS, "decide on the objection", f"the same physician gave the first {FO}", refs="čl. 25 st. 1")
    a("čl. 25 st. 3", "obligation", "person filing the objection (podnosilac prigovora)", "bear the costs of the procedure on the objection")
    a("čl. 26", "definition", "procedure of medical assessment", "begins on the day the Institute receives a complete request")
    a("čl. 27 st. 1", "obligation", INST, "finish the first-instance procedure, as a rule", "extended under st. 3", {"deadline_days": 45, "deadline_from": "receipt of the request for medical assessment"}, "čl. 27 st. 3")
    a("čl. 27 st. 2", "obligation", INST, "finish the second-instance procedure, as a rule", "extended under st. 3", {"deadline_days": 60, "deadline_from": "receipt of the appeal"}, "čl. 27 st. 3")
    a("čl. 27 st. 3", "definition", "time limits of st. 1 and 2", "are extended by circumstances the Institute cannot affect: the person does not answer the call or is prevented with good reason, the request or file must be completed, the documentation's credibility is checked, further diagnostic examinations, and others", refs=["čl. 27 st. 1", "čl. 27 st. 2"])
    a("čl. 28 st. 1", "obligation", PHYS, "do the first-instance assessment by examining the person directly and by reading the medical documentation, also that made in the Institute's functional diagnostics")
    home = ["exceptionally", "the request asks for it", "justified by the person's state of health", "allowed by special rules"]
    a("čl. 28 st. 2", "permission", PHYS, "examine the person at home or in the institution where the person is placed", home)
    dead = "the person died before the assessment was finished and a valid document on the death exists (extract from the register of deaths)"
    a("čl. 28 st. 3", "permission", INST, f"give the {FO}", dead)
    absent = ["the person cannot be transported because of the state of health", "the medical documentation is sufficient", "the file holds a valid document that the person is alive and cannot be transported because of a serious state of health"]
    a("čl. 28 st. 4", "permission", INST, f"give the {FO} without the person's presence", absent)
    a("čl. 29 st. 1", "definition", "second-instance medical assessment", "is done in case of an appeal against the decision on a right taken in the first instance")
    a("čl. 29 st. 2", "obligation", PANEL, "do the second-instance assessment, as a rule by examining the person directly, and by reading the medical documentation, also that made in the Institute's functional diagnostics", "a panel of two assessing physicians", {"members": 2})
    a("čl. 29 st. 3", "competence", PANEL, f"confirm or change, in part or in whole, the {FO} given in the first instance")
    a("čl. 29 st. 4", "permission", PANEL, "examine the person at home or in the institution where the person is placed", home)
    a("čl. 29 st. 5", "permission", INST, f"give the {FO}", dead)
    a("čl. 29 st. 6", "permission", INST, f"give the {FO} without the person's presence", absent)
    a("čl. 29 st. 7", "definition", f"{FO} of the second-instance department", "is final (konačan)")
    a("čl. 30 st. 1", "obligation", INST, "ask the competent physician or health institution for a copy of the medical history, health record or other medical documentation", "the assessing physician or the internal medical controller holds it needed for a complete assessment and the end of the procedure")
    a("čl. 30 st. 2", "obligation", INST, "ask the health institution or physician that issued the medical documentation to verify its credibility and authenticity", "the assessing physician or the internal medical controller doubts it")
    a("čl. 31 st. 1", "obligation", INST, "put every medical assessment of the first and second instance through internal medical control")
    a("čl. 31 st. 2", "obligation", CONTROL, f"do the internal medical control before the {FO} is delivered to the applicant, the person assessed, or the body, institution or legal person that asked for it")
    a("čl. 31 st. 3", "obligation", CONTROL, "do the internal medical control after the assessment", values={"deadline_days": 10, "deadline_from": "the medical assessment"})
    a("čl. 31 st. 4", "competence", DIRECTOR, "assign the physicians controllers in both instances under the rulebook on the Institute's work")
    i = a("čl. 32 st. 1", "definition", "internal medical control", f"covers the control of the medical and other documentation and of the {FO}", refs="čl. 31")
    n.covered("čl. 32 st. 1", "Both parts of the dashed list are in the action.", i)
    a("čl. 32 st. 2", "permission", CONTROL, "examine the person assessed, at their own judgment")
    a("čl. 33 st. 1", "competence", CONTROL, f"confirm the {FO} or return it for change or completion to the physician or panel that did the assessment")
    a("čl. 33 st. 2", "obligation", CONTROL, f"confirm the {FO} by signature and stamp on its form", "the controller agrees with it")
    a("čl. 33 st. 3", "obligation", "assessing physician or panel (ljekar vještak ili vijeće)", "act on the controller's written instructions, given on a form set by the director of the Institute", f"the controller holds that the {FO} must be changed or completed")
    a("čl. 33 st. 4", "obligation", CONTROL, f"sign and stamp the changed and completed form of the {FO}", "it was changed or completed on the controller's instruction")
    a("čl. 34 st. 1", "definition", "internal review (interna revizija)", "is done in case of doubt about the medical assessment")
    a("čl. 34 st. 2", "permission", "administrative body, institution or legal person before which the right is realised", f"ask for an internal review", f"the right is realised on the basis of the Institute's {FO}",
      quote="Internu reviziju može zahtijevati organ uprave, institucija ili pravna osoba kod koje se ostvaruje prava na osnovu Nalaza, ocjene i mišljenja Instituta")
    a("čl. 34 st. 2", "permission", DIRECTOR, "start an internal review", "justified doubt about the medical assessment", quote="te istu može pokrenuti i direktor Instituta u slučaju opravdane sumnje u ocjenu medicinskog vještačenja zdravstvenog stanja")
    a("čl. 34 st. 3", "obligation", APPL, "bear the costs of the review procedure")
    a("čl. 35 st. 1", "competence", REVIEW, "do the internal review, at the seat of the Institute", "a commission of three assessing physicians", {"members": 3})
    a("čl. 35 st. 2", "competence", DIRECTOR, "appoint the internal review commission")
    a("čl. 35 st. 3", "prohibition", PHYS, "do the internal review of an assessment", "the physician took part in the first- or second-instance assessment of the case")
    a("čl. 35 st. 4", "obligation", INST, "call a representative of the body, institution or legal person that asked for the internal review and before which the right is realised", "assessment in the internal review")
    a("čl. 35 st. 5", "obligation", REVIEW, f"give the {FO} on the basis of the medical documentation in the file", "the person called does not answer the call")
    a("čl. 36 st. 1", "competence", REVIEW, "confirm or change the medical assessment")
    a("čl. 36 st. 2", "obligation", DIRECTOR, "appoint and organise, at the commission's request, a council of five assessing physicians", "the commission has no unanimous opinion on the assessment", {"members": 5},
      quote="Ukoliko Komisija za internu reviziju medicinskog vještačenja nema jedinstveno mišljenje po pitanju ocjene medicinskog vještačenja, direktor Instituta će na zahtjev komisije imenovati i organizovati konzilij od pet ljekara vještaka")
    a("čl. 36 st. 2", "obligation", "council of five assessing physicians (konzilij)", f"consider the case and give the final {FO}", quote="koji je obavezan da razmotri predmet revizije i da donese konačan Nalaz, ocjenu i mišljenje medicinskog vještačenja")
    a("čl. 36 st. 3", "obligation", REVIEW, "do the review, as a rule, and report on it to the director and to the body that asked for it", values={"deadline_days": 15})
    a("čl. 36 st. 4", "definition", f"{FO} given in the internal review", "is final (konačan)")
    for t, text in zip("abcdef", ("name and surname and the name of one parent (natural persons), or the applicant's name (administrative bodies and legal persons)", "date and place of birth, personal identification number, residence or stay (natural persons)",
                                  "seat (administrative bodies and legal persons)", "date of receipt of the request", "kind of assessment sought", "other data relevant to the procedure")):
        a(f"čl. 37 tač. {t}", "obligation", STAFF, f"enter in the records of čl. 14: {text}", "after receipt of the request", refs="čl. 14")
    a("čl. 38 st. 1", "obligation", INST, f"deliver one copy of the {FO} to the applicant, body or institution that filed the request and keep one in its archive", "the procedure is finished", {"count": 2})
    a("čl. 38 st. 2", "obligation", INST, f"deliver several copies of the {FO} to the applicant", "the request of the body, institution or legal person says so, or a special rule sets it")
    i = a("čl. 39 st. 1", "definition", "form of the medical assessment ('NALAZ, OCJENA I MIŠLJENJE')", "holds at least: names; date and place of birth; personal identification number and residence; insurance number, years of service, job and education and other data for pension and disability insurance; protocol number; anamnesis, objective status and list of relevant medical documentation; "
          "list of other documentation; leading ICD-10 diagnoses; the assessment; its date and the date the damage or disability arose (pension and disability insurance); its cause (the same field); opinion on a control examination, if one is provided for; note; signatures and stamps of the assessing physician and the controller and the Institute's stamp", "in the first and second instance and in the review")
    n.covered("čl. 39 st. 1", "The action lists every item of the dashed list.", i)
    a("čl. 39 st. 2", "definition", "form of the medical assessment", "holds other data too", "set by special rules or needed under the request or decision of the body, institution, legal person or court")
    a("čl. 40", "definition", "rules that set a different conduct of the assessment for a kind of procedure", "apply if they are not contrary to this rulebook")
    a("čl. 41 st. 1", "definition", "requests filed before the entry into force of this rulebook", "are assessed under the rules in force until then")
    a("čl. 41 st. 2", "definition", "requests filed after the entry into force of this rulebook", "are assessed under this rulebook")
    a("čl. 41 st. 3", "definition", "procedures under the law on the control of the lawfulness of the use of rights of veterans and war invalids (82/09)", "are governed by the special laws and bylaws of that field",
      refs="Zakon o provođenju kontrole zakonitosti korištenja prava iz oblasti branilačko-invalidske zaštite (fbih/zakon-o-provodjenju-kontrole-zakonitosti-koristenja-prava-iz-oblasti-branilacko-invalidske-zastite)")
    a("čl. 42", "definition", "Lista invaliditeta U.O. 10/21", "is part of this rulebook", refs="Lista invaliditeta (63/21)")
    a("čl. 43", "definition", RB, "the rulebook on the criteria and procedure of medical assessment 6/10 and the Lista invaliditeta 32/10 end on its entry into force")
    a("čl. 45 st. 1", "definition", "consent to this rulebook", "was given by the Federal Ministries of labour and social policy, of veterans, of health, of justice and of finance")
    a("čl. 45 st. 2", "definition", RB, "enter into force thirty days after publication in Službene novine Federacije BiH", values={"days_after_publication": 30})
    n.write()


CHAPTERS = {"I": "arm", "II": "leg", "III": "skull and brain", "IV": "spine and spinal cord", "V": "larynx", "VI": "pharynx and oesophagus", "VII": "chest", "VIII": "abdomen",
            "IX": "urinary organs", "X": "genital organs", "XI": "neuroses and psychoses", "XII": "other injuries and diseases"}


def percent_values(cell):
    numbers = [int(x) for x in re.findall(r"\d+", cell)]
    if "/" in cell:
        return {"damage_percent_one_eye": numbers[0], "damage_percent_both_eyes": numbers[1]}
    return {"damage_percent": numbers[0]} if len(numbers) == 1 else {"damage_percent_min": numbers[0], "damage_percent_max": numbers[1]}


def table(n):
    paragraphs = n.text["Prilog"]
    chapter, notes, last = "", 0, ""
    for p in paragraphs[1:]:
        if p.startswith(" | "):
            if m := re.match(r" \| GLAVA ([IVX]+)", p):
                chapter = CHAPTERS[m[1]]
            continue
        if not (m := re.match(r"(\d+)\. \| ", p)):
            notes += 1
            article = "Prilog napomena" + (f"@{notes}" if notes > 1 else "")
            n.add(article, "definition", LIST, f"explanation printed after point {last} (chapter: {chapter}): '{' '.join(p.split())}'", quote=p)
            continue
        last, article = m[1], f"Prilog tač. {m[1]}"
        lines = p[m.end():].split("\n")
        title = lines[0].split(" | ")[0] if len(lines) > 1 and not re.match(r"[a-z]\)", lines[0]) else ""
        lead, grid = "", None
        for k, line in enumerate(lines):
            if line.startswith("Oštrina vida: "):
                grid = line.replace(" (T.O. u %)", "").split(" | ")[1:]
                continue
            if grid:
                better, *cells = line.split(" | ")
                n.add(article, "definition", PERCENT, f"point {last} (chapter: {chapter}), damage to sight by the best corrected acuity for distance: better eye {better}, by the acuity of the worse eye: "
                      + "; ".join(f"{w}: {c}" for w, c in zip(grid, cells) if c != "ø"), f"acuity of the better eye {better}",
                      {"damage_percent_worse_eye_" + w.replace(",", "_"): int(c[:-1]) for w, c in zip(grid, cells) if c != "ø"}, quote=line)
                continue
            text, _, cell = line.partition(" | ")
            if k == 0 and title and not cell:   # the point's title: its rows follow
                continue
            if line.endswith(":") or line.startswith("Procjena oštećenja vidnih"):   # a lead-in: its parts follow
                lead = text
                continue
            item = re.match(r"([a-z])\s?\.?\)", text)
            if item and not lead.startswith(item[0]):
                lead = ""
            where = f"point {last}" + (f" {item[1]})" if item else "") + f" (chapter: {chapter})"
            subject = "; ".join(x.rstrip(":") for x in (title if k else "", lead if text.startswith("-") else "", text) if x)
            if cell:
                n.add(article, "definition", PERCENT, f"{where}: {cell.rstrip(',')} for '{subject}'", values=percent_values(cell), quote=line)
            else:
                minimum = re.search(r"minimalno (\d+)%", text)
                n.add(article, "obligation", INST, f"{where}: assess as the List says: '{subject}'", values={"damage_percent_min": int(minimum[1])} if minimum else {}, quote=line)


def disability_list():
    n = Norms(L)
    a = n.add
    a("čl. 1 st. 1", "definition", "beneficiaries who acquired their rights before the entry into force of this List", "stay under the rulebooks in force before it, in every procedure: those on the percentage of military disability (41/04, 17/13, 34/18) with its list (41/04), the orthopaedic allowance (41/04, 17/13, 34/18, as printed), the allowance for care and help (41/04), the medical commissions (41/04, 29/11, 63/15; 77/08), "
      "the Lista invaliditeta 32/10 with its instruction, and the rulebooks on damage to the organism of persons with disabilities (73/10) and of civilian victims of war (55/06)")
    a("čl. 1 st. 2", "obligation", INST, "do the control examination under the rules named in st. 1", "those rules set a control examination", refs="čl. 1 st. 1")
    a("čl. 1 st. 3", "definition", "persons who apply for a right in any field of disability for the first time", "are assessed under this List")
    a("čl. 2", "definition", LIST, "sets the percentage of disability by the degree of damage to the organism", ["caused by disease (congenital or acquired), injury or wounding, whatever its cause", "it cannot be removed by medical rehabilitation and protection"])
    a("čl. 3", "definition", "disability (invaliditet)", "permanent physical, mental, intellectual or sensory damage")
    a("čl. 4 st. 1", "obligation", INST, "set the percentage of disability permanently", "except under st. 2", refs="čl. 4 st. 2")
    a("čl. 4 st. 2", "permission", INST, "set a control examination", ["the damage is likely to improve by a medical means or method, or to worsen because of the nature of the disease or damage", "only if a special rule provides for it"])
    a("čl. 5", "prohibition", INST, "take into account every disease and state of disease", "unless it led to serious functional failures or the loss of an organ or part of the body")
    a("čl. 6", "obligation", INST, "set the total disability by raising the greatest percentage found by up to 20 percent, depending on how much the other damages affected the general state of the organism", ["disability on several grounds", "whatever the number of the single disabilities and their percentages"], {"increase_percent_max": 20},
      "Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja (63/21) čl. 18 st. 4")
    a("čl. 7", "obligation", INST, "set the disability by the principles of medical science, that is by analogy", "the damage to the organism is not in the List")
    a("čl. 8", "obligation", INST, "assess the damage as an amputation or removal of the part of the body or organ", "the part or organ is damaged so much that it cannot be used")
    a("čl. 9", "prohibition", INST, "take into account a state of health that can be expected only in the future")
    a("čl. 10", "definition", PERCENT, "already covers the usual mental effects (as with the loss of a breast or a disfigured face)", quote="U listi invaliditeta u predviđenim procentima u obzir su uzete uobičajene duševne pojave (npr. kod gubitka dojke, unakaženost lica).")
    a("čl. 10", "definition", PERCENT, "does not cover exceptional accompanying mental changes that need special medical treatment", quote="Isključuju se izvanredne prateće duševne promjene za koje je potrebno specijalno medicinsko liječenje.")
    a("čl. 11 st. 1", "prohibition", INST, "take physiological changes of old age into account in the assessment")
    a("čl. 11 st. 2", "definition", "physiological changes of old age", "limits of physiological and mental abilities: less strength, endurance and load, less heart and lung capacity, slightly less mobility of the spine and limbs, loss of memory with age, presbyopia and presbyacusis")
    a("čl. 12", "definition", LIST, "parts of the body and systems are divided into chapters (glave) with Roman numbers, and each chapter into points (tačke) with Arabic numbers")
    a("čl. 13", "definition", "consent to this List", "was given by the Federal Ministries of labour and social policy, of veterans, of health, of justice and of finance")
    a("čl. 14", "definition", LIST, "is part of the rulebook on uniform criteria and rules and enters into force 30 days after publication in Službene novine Federacije BiH", values={"days_after_publication": 30})
    table(n)
    n.write()


def care():
    n = Norms(N)
    a = n.add
    a("čl. 1", "definition", RB, "sets the medical indications for placing war invalids of groups I to IV in degrees of the allowance by their need for care and help of another person and their group of military disability")
    i = a("čl. 2 st. 1", "definition", CARE, f"first degree: a damage listed in the {OLD_LIST} under points 56 (amputation of both arms at the elbow), 60 (both upper arms), 67 (both arms at the shoulder), 78 (complete paralysis of both arms), 121-b (both legs at the hip), 124 (paralysis of the lumbosacral plexus on both sides), 150-č (epilepsy with attacks once or more a day), "
          "157 (blindness, loss of sight on both eyes), 192 (gravest bulbar paralysis), 200-č (gravest Parkinsonism), 206 (spinal fractures with paraplegia, permanently immobile and bedridden), 207-č (cervical fractures, gravest forms), 208-č (cerebral ataxic syndrome after trauma, gravest forms), 209-č (polyneuritic syndrome, gravest forms, immobile)",
          "war invalid of group I", {"degree": 1})
    n.covered("čl. 2 st. 1", "The action lists all fourteen points of the dashed list.", i)
    a("čl. 2 st. 2", "permission", INST, "place in the first degree a war invalid who has, besides a damage of čl. 3, other damages (amputation of limbs on both sides, of a leg at the hip, dementia, progressive active tuberculosis with grave complications and others)",
      ["war invalid of group I", "the damages make the invalid unable to meet all basic needs of life and need constant care and help of another person", "by way of exception from st. 1", "the rulebook names no body: 'mogu se razvrstati'"], {"degree": 1}, ["čl. 2 st. 1", "čl. 3"])
    a("čl. 3", "definition", CARE, f"second degree: any damage of the {OLD_LIST} not covered by čl. 2 st. 1", "war invalid of group I", {"degree": 2}, "čl. 2 st. 1")
    c = ["war invalid of group II, III or IV", f"the damage, together with the military disability, has 100 % (group I) in the {OLD_LIST}"]
    a("čl. 4 tač. 1", "definition", CARE, "second degree: the damage is covered by čl. 2", c, {"degree": 2}, "čl. 2")
    a("čl. 4 tač. 2", "definition", CARE, "third degree: the damage is covered by čl. 3", c, {"degree": 3}, "čl. 3")
    a("čl. 5", "definition", RB, "applies from the start of application of the law 33/04 and also to the beneficiaries of its čl. 69 st. 2", refs=VET_LAW)
    a("čl. 6", "definition", RB, "the rulebook on the medical indications (Službeni list RBiH 2/92, 6/94, 13/94) and that on the medical damages (Narodni list HR-HB 28/96) end when its application starts")
    a("čl. 7", "definition", RB, "enter into force on the day after publication in Službene novine Federacije BiH")
    n.write()


def orthopaedic():
    n = Norms(O)
    missing = "15/13, whose text was not found, may have changed this article"

    def a(article, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        return n.add(article, modality, addressee, action, [*conditions, missing], values, refs, quote)

    a("čl. 1", "permission", ORTHO, "receive the orthopaedic allowance under čl. 15 of the law 33/04, in three degrees by the damage to the organism", ["military disability set under the rulebook on the percentage of military disability"], {"degrees": 3}, VET_LAW,
          "Pravo na ortopedski dodatak na osnovu člana 15. Zakona o pravima branilaca i članova njihovih porodica ima vojni invalid kome je vojni invaliditet utvrđen na osnovu Pravilnika o utvrđivanju procenta vojnog invaliditeta zbog sljedećih oštećenja organizma koja se razvrstavaju u tri stepena")
    text = n.text["čl. 1"][0].split("\n")
    wounds = "a consequence of a wound or injury"
    items = [
        (1, "amputation of two or more limbs", ["military disability of group I on that ground"], {}),
        (1, "damage to the function of two or more limbs", [wounds, "military disability of 100 %, group I or II, on that ground"], {"disability_percent": 100}),
        (1, "complete loss of sight on both eyes", [], {}),
        (1, "amputation of one leg at the thigh or of one arm at the elbow or upper arm", [], {}),
        (2, "amputation of one leg below the knee", [], {}),
        (2, "amputation of one forearm or one hand", [], {}),
        (2, "damage to the function of one or more limbs, or Chopart amputation of the foot on both sides", [f"for the damage: {wounds}", "military disability of 80 % or 90 % for it"], {"disability_percent_min": 80, "disability_percent_max": 90}),
        (3, "Lisfranc or Chopart amputation of the foot on both sides, or a combination of them", ["military disability under 80 % on that ground"], {"disability_percent_under": 80}),
        (3, "amputation or exarticulation at the ankle", [], {}),
        (3, "damage to the function of one limb", [wounds, "military disability of 60 % or 70 % for that limb"], {"disability_percent_min": 60, "disability_percent_max": 70}),
        (3, "amputation of the back part of the foot", ["military disability of at least 50 % on that ground"], {"disability_percent_min": 50}),
        (3, "damage to the function of one or more limbs", ["a consequence of disease", "military disability of at least 80 % on that ground"], {"disability_percent_min": 80}),
        (3, "complete loss of sight on one eye", [], {}),
    ]
    lines = [line for line in text[1:] if not re.match(r"\d\)", line)]
    assert len(lines) == len(items)
    for line, (degree, action, conditions, values) in zip(lines, items):
        a(f"čl. 1 tač. {degree}", "definition", "degree of the orthopaedic allowance (stepen ortopedskog dodatka)", f"degree {degree}, item {line.split(')')[0]}): {action}", conditions, {"degree": degree, **values}, quote=line)
    a("čl. 2", "definition", RB, "applies from the start of application of the law 33/04 and also to the beneficiaries of its čl. 69 st. 2", refs=VET_LAW)
    a("čl. 3", "definition", RB, "the rulebooks on the damages that give the right to the orthopaedic allowance (Službeni list RBiH 2/92, 6/94, 13/94; Narodni list HR-HB 28/96) end when its application starts")
    a("čl. 4", "definition", RB, "enter into force on the day after publication in Službene novine Federacije BiH")
    n.write()


if __name__ == "__main__":
    rulebook()
    disability_list()
    care()
    orthopaedic()
