#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH law on patients' rights (40/10) and of the rulebook on the consent and
refusal forms (95/13) (MH-3325).

  python3 scripts/corpus/fbih_patients_rights_norms.py

The norms are written here by hand after reading each article and form. A quote left out is the whole provision, copied
from articles.jsonl. Run it again after a rebuild: it overwrites both files.
"""
import json
import re
from pathlib import Path

FBIH = Path(__file__).resolve().parents[2] / "corpus" / "fbih"
LAW = "zakon-o-pravima-obavezama-i-odgovornostima-pacijenata"
RULES = "pravilnik-o-obrascu-saglasnosti-odnosno-pristanka-pacijenta-na-predlozenu-medicinsku-mjeru"
ISSUE = "MH-3325"

OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"
PAT = "patient (pacijent)"
MINOR = "patient (minor; child of 15 or more)"
DOC = "health worker (doctor responsible for the treatment; nadležni zdravstveni radnik)"
DENT = "health worker (doctor of medicine or dentistry)"
WORK = "health worker and health associate (zdravstveni radnici i zdravstveni saradnici)"
HCI = "health care institution (zdravstvena ustanova)"
HCP = "health care provider (zdravstvena ustanova, privatna praksa)"
HCW = "health care institution and health workers"
HEAD = "head of health care institution (direktor)"
HEADP = "head of health care institution (direktor), or holder of the approval for private practice"
HOLDER = "private practice (holder of the approval; nosilac odobrenja za privatnu praksu)"
REP = "legal representative (parent, legal representative or guardian of the patient; roditelj, zakonski zastupnik, staratelj)"
HEIRS = "heirs of the patient (pacijentovi nasljednici)"
COMM = "Commission for patients' complaints (Komisija za prigovore pacijenata)"
QUAL = "Commission for the quality and safety of health services (Komisija za kvalitet i bezbjednost zdravstvenih usluga)"
FMIN = "minister (federal minister of health; federalni ministar zdravstva)"
CMIN = "minister (cantonal minister of health; kantonalni ministar zdravstva)"
AMIN = "minister (competent minister of health; nadležni ministar zdravstva)"
LOCAL = "health council of the local self-government unit (zdravstveni savjet jedinice lokalne samouprave)"
CANT = "health council of the cantonal ministry of health (zdravstveni savjet kantonalnog ministarstva)"
FED = "health council of the Federal Ministry of Health (zdravstveni savjet Federalnog ministarstva)"
MAYOR = "head of municipality (opštinski načelnik)"
COURT = "court (not named in the provision)"

ZZZ = "Zakon o zdravstvenoj zaštiti (Službene novine FBiH 46/10; fbih/zakon-o-zdravstvenoj-zastiti)"
ZZZ97 = "Zakon o zdravstvenoj zaštiti (Službene novine FBiH 29/97)"
INSURE = "regulations on health insurance (propisi o zdravstvenom osiguranju)"
MENTAL = "regulations on the protection of persons with mental disorders (propisi o zaštiti lica sa duševnim smetnjama)"
TRANS = "regulations on the transplantation of organs and tissues for treatment"
CRIM = "regulations on criminal procedure of the Federation of BiH"
DATA = "regulations on the protection of personal data (propisi o zaštiti ličnih podataka)"
QREG = "regulations on the system of improving quality and safety and on accreditation in health care"
VIOL = "regulations on protection from domestic violence"
RECORDS = "regulations on records in health care (propisi o evidencijama u oblasti zdravstva)"
MEDS = "regulations on medicines and medical devices"
CARE = "regulations on health care (propisi o zdravstvenoj zaštiti)"
PATREG = "Zakon o pravima, obavezama i odgovornostima pacijenata (Službene novine FBiH 40/10; fbih/" + LAW + ")"
PASSIVE = "the provision names no body"
FORCE = "entry into force of this Law (22. 7. 2010)"
ACCORDINGLY = "apply accordingly (shodno)"


def as_list(x):
    return [x] if isinstance(x, str) else list(x)


class Act:
    def __init__(self, slug):
        self.slug, self.out, self.count, self.review = slug, [], {}, []
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (FBIH / slug / "articles.jsonl").open(encoding="utf8"))}

    def name(self, short):
        if short.startswith("Prilog"):
            return short
        art, st, item = re.fullmatch(r"(\d+)(?:-(\d+))?(?:-t(\w+))?", short).groups()
        if bool(st) != (len(self.text[f"čl. {art}"]) > 1):
            raise SystemExit(f"{short}: paragraph number missing, or not needed")
        return f"čl. {art}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")

    def provision(self, name):
        art, st, item = re.fullmatch(r"(čl\. \d+)(?: st\. (\d+))?(?: tač\. (\w+))?", name).groups()
        text = self.text[art][int(st or 1) - 1]
        if item:
            text = re.search(rf"(?ms)^{item}\) .*?(?=^\w+\) |\Z)", text)[0].strip()
        return text

    def add(self, short, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        name = self.name(short)
        base = name.replace("čl. ", "cl-").replace(" st. ", "-").replace(" tač. ", "-t").replace("Prilog ", "prilog-")
        self.count[base] = self.count.get(base, 0) + 1
        ident = f"fbih/{self.slug}#{base}" + (f".{self.count[base]}" if self.count[base] > 1 else "")
        self.out.append({"id": ident, "article": name, "modality": modality, "addressee": addressee, "action": action, "conditions": as_list(conditions),
                         "values": values or {}, "refs": as_list(refs), "quote": quote or self.provision(name)})

    def covered(self, short, note):
        name = self.name(short)
        self.review.append({"provision": name, "status": "covered", "norms": [r["id"] for r in self.out if r["article"] == name], "note": f"Read: {note}", "issue": ISSUE})

    def dashes(self, short, modality, addressee, items, conditions=(), refs=()):
        """One norm for each dash; an item is an action or (action, refs)."""
        rows = [x for x in self.provision(self.name(short)).split("\n") if x.startswith(("– ", "- "))]
        if len(rows) != len(items):
            raise SystemExit(f"{short}: {len(rows)} dashes, {len(items)} norms")
        for i, (row, item) in enumerate(zip(rows, items), 1):
            action, more = item if isinstance(item, tuple) else (item, refs)
            self.add(short, modality, addressee, f"(item {i}) {action}", conditions, refs=more, quote=row)
        self.covered(short, f"each of the {len(rows)} dashes has its norm.")

    def points(self, short, modality, addressee, items, conditions=(), values=None):
        """One norm for each item 'N)'; an item is (action, refs)."""
        rows = re.findall(r"(?m)^(\d+)\) ", self.provision(self.name(short)))
        if rows != [str(i) for i in range(1, len(items) + 1)]:
            raise SystemExit(f"{short}: items {rows}, {len(items)} norms")
        for i, (action, refs) in enumerate(items, 1):
            self.add(f"{short}-t{i}", modality, addressee, action, conditions, values, refs)

    def write(self):
        order = list(self.text)
        self.out.sort(key=lambda r: order.index(re.match(r"čl\. \d+|Prilog \d", r["article"])[0]))   # čl. 70 and 73 are written together
        for name, rows in (("norms.jsonl", self.out), ("coverage.jsonl", self.review)):
            (FBIH / self.slug / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        print(self.slug, len(self.out), "norms", len(self.review), "records")


def principles(n):
    a = n.add
    a("1-1", DE, "this Law", "sets the rights, duties and responsibilities of patients in using health care, the way these rights are used, protected and improved, and other matters linked to them")
    a("1-2", DE, "regulations on health care and health insurance", f"{ACCORDINGLY} to the rights, duties and responsibilities of st. 1", "this Law does not provide otherwise (ako ovim zakonom nije drugačije određeno)", refs=["čl. 1 st. 1", CARE, INSURE])
    a("1-3", DE, PAT, "is every person, sick or healthy, insured or uninsured, who asks for or is given a measure or service to keep and improve health, prevent disease, or for treatment, nursing or rehabilitation")
    a("2-1", DE, "purpose of this Law", "is to give patients in the Federation equal, suitable, continuous, good and safe health care, resting on the partnership of the patient as receiver and the health care institution, private practice, health worker or health associate as giver of health services")
    a("2-2", DE, "partnership of st. 1", "rests on mutual trust and respect at all levels of health care and on the rights, duties and responsibilities of the partners", refs="čl. 2 st. 1")
    a("3", PR, "any person", "discriminate in any way on the ground of race, skin colour, sex, sexual orientation, genetic inheritance, language, religion or belief, political and other conviction, national and social origin",
      ["in acts done under this Law and the regulations under it", PASSIVE])
    a("4", DE, "this Law and the regulations under it", "mean an equal relation of both sexes, whatever the grammatical gender used for persons")
    n.dashes("5", DE, "use of health care under this Law", ["rests on the patient's right to the highest objectively possible keeping and protection of health, by treatment and prevention", "rests on respect for the human dignity of the patient",
             "rests on respect for the right to physical and mental integrity and personal safety", "rests on respect for the protection of the patient's personality, with privacy, world view and moral and religious beliefs"])
    rights = [("accessible health care, with the right to emergency medical aid", "čl. 7"), ("information", ["čl. 8", "čl. 9"]), ("be informed and take part in the treatment", ["čl. 10", "čl. 11", "čl. 12", "čl. 13", "čl. 14", "čl. 15"]), ("free choice", "čl. 16"),
              ("self-determination and consent, with the protection of a patient unable to consent", ["čl. 17", "čl. 18", "čl. 19", "čl. 20", "čl. 21", "čl. 22", "čl. 23", "čl. 24"]), ("confidentiality of information and privacy", ["čl. 25", "čl. 26"]),
              ("secrecy of data", ["čl. 27", "čl. 28", "čl. 29"]), ("personal dignity", "čl. 30"), ("prevention and relief of suffering and pain", "čl. 31"), ("respect for the patient's time", "čl. 32"), ("see the medical documentation", ["čl. 33", "čl. 34", "čl. 35", "čl. 36"]),
              ("leave the health care institution of one's own will", "čl. 37"), ("the rights of a patient on whom medical research is done", ["čl. 38", "čl. 39"]), ("preventive measures and information on keeping health", "čl. 40"), ("complaint", ["čl. 41", "čl. 42", "čl. 43"]),
              ("compensation for damage", "čl. 44"), ("food in line with one's world view", "čl. 45"), ("keep personal contacts", "čl. 46"), ("perform religious rites", "čl. 47")]
    n.dashes("6-1", PE, PAT, [(f"is guaranteed the right to: {what}", refs) for what, refs in rights])
    a("6-2", PE, PAT, "realise the rights of st. 1 on the ground of modern medical doctrine and professional standards and norms", ["in line with the possibilities of the health system in the Federation", "the patient first fulfils the duties and responsibilities set by this Law"],
      refs=["čl. 6 st. 1", "čl. 48"])


def information(n):
    a = n.add
    a("7-1", PE, PAT, "have accessible health care in line with the state of health and personal needs", ["in line with the law", "within the material possibilities of the health care system"])
    a("7-2", PE, PAT, "have emergency medical aid", "it cannot be made conditional on the status of health insurance", refs="čl. 7 st. 1")
    a("7-3", PE, PAT, "have equal access to health care without the discrimination of čl. 3 and without discrimination by kind of illness", refs="čl. 3")
    a("7-4", PE, "patient (victim of domestic violence, or child victim of violence)", "have the health care of st. 1, with care for and treatment of the consequences of the violence on physical, mental and reproductive health", "in line with the regulations on protection from domestic violence", refs=["čl. 7 st. 1", VIOL])
    a("8-1", PE, PAT, "have all kinds of information on one's health, rights and duties and how to use them")
    a("8-2", PE, PAT, "have information on the health services that can be given in the health care institution or private practice")
    a("9-1", OB, HCW, "give the information of čl. 8 orally or in writing, in a language the patient understands", ["a foreign citizen: as a rule in the mother tongue or with an authorised translator", "a patient with a disability: a sign language interpreter", f"{PASSIVE}; addressee from st. 4"],
      refs=["čl. 8", "čl. 9 st. 4"])
    a("9-2", OB, HCW, "write the information legibly and clearly", ["information given in writing", f"{PASSIVE}; addressee from st. 4"], refs="čl. 9 st. 1")
    a("9-3", DE, "understandable wording (razumljiv rječnik)", "is information fitted to the level of education and the physical, mental and emotional state of the person advised or informed", refs="čl. 9 st. 1")
    n.dashes("9-4-ta", OB, HCW, ["secure general information: a guide for patients on the institution and the house rules, with all contact telephones", "secure general information: the legal rights and duties of patients",
             "secure general information: other information set by the general act of the institution"], refs="čl. 9 st. 1")
    n.dashes("9-4-tb", OB, HCW, [("secure special information: the right to complain about the conduct of health workers and associates as to the safety and quality of the service, with the procedure and time limits", ["čl. 9 st. 1", "čl. 41"]),
             "secure special information: surveys of patients' satisfaction and other measures of quality improvement", "secure special information: teaching and medical research, and the option to accept or refuse to take part"], refs="čl. 9 st. 1")
    n.dashes("9-4-tc", OB, HCW, ["secure individual information: name, professional and academic title of the health workers and associates who treat the patient, visibly shown where care is given and on the working clothes, and their personal introduction before the treatment begins",
             "secure individual information: the organisation of the treatment, how examinations and procedures are booked, and a clear explanation when a measure is postponed or given up", "secure individual information: the reasons for replacing a health worker or associate during treatment",
             "secure individual information: the reasons for moving the patient to another unit or institution", ("secure individual information: the waiting list for certain services, how it is made, the waiting time, and the right to be told of being put on it", ["čl. 9 st. 1", "čl. 32"]),
             "secure individual information: promotion of health and prevention of disease", "secure individual information: the rights under health insurance and the procedures for them"], refs="čl. 9 st. 1")
    a("9-5", DE, "information of st. 4 c)", "includes the content of the notice of čl. 11", refs=["čl. 9 st. 4 tač. c", "čl. 11"])
    a("10-1", PE, PAT, "get in time from the doctor responsible for the treatment the notices needed for an informed decision to consent or not to the proposed medical measure")
    a("10-2", OB, DOC, "inform the patient comprehensively enough, accurately and in time", "'treba da je'")
    a("10-3", DE, "comprehensiveness of the notice", "is judged in each case by the patient's possibility to put questions to the responsible health worker after or during the notice and get answers the patient understands")
    a("10-4", DE, "accuracy of the notice", "rests on the medical and other facts learned during the examination and treatment")
    a("10-5", DE, "timeliness of the notice", "is informing the patient of the clinical findings and proposed measures so that at least 24 hours from the notice are left to think about the decision", "except in emergencies (izuzev u hitnim slučajevima)", {"deadline_hours_min": 24, "deadline_from": "giving of the notice"})
    parts = ["the diagnosis and prognosis of the disease", "a short description, aim and benefit of the proposed measure and its date", "the kind and probability of possible risks, painful and other side or lasting consequences", None,
             "possible changes of the patient's state after the measure and changes needed in the way of life", "alternative methods of treatment with the benefits and risks of each, and the effect of no treatment", "the effect of medicines and possible side effects",
             "the further course of health care, with other medical measures and other services open to the patient that are not only medical measures", "the right to decide on the recommended measure",
             "the information at discharge from hospital or another inpatient institution: the discharge letter with diagnosis, description of treatment and nursing and instructions for further treatment and rehabilitation"]
    for i, what in enumerate(parts, 1):
        if what:
            a(f"11-t{i}", OB, DOC, f"include in the notice of čl. 10: {what}", "'treba da obuhvati'; addressee from čl. 12 st. 1", refs=["čl. 10", "čl. 12 st. 1"])
        else:
            a("11-t4", OB, "health worker (doctor who will do the intervention; liječnik koji će obaviti zahvat)", "give the patient oral and written explanations in an understandable way", ["operations and other interventions linked to a greater risk or burden", "if that doctor cannot, another doctor trained for the intervention"], refs="čl. 10")
    a("12-1", OB, DOC, "give the notice of čl. 11 in wording the patient understands", refs="čl. 11")
    a("12-2", OB, DOC, "give the notice of čl. 11 in line with the patient's age and physical, mental and psychological state", "patient without legal capacity or with mental disorders", refs=["čl. 11", MENTAL])
    a("12-3", OB, HCP, "secure a translator; for a patient with a disability who cannot be informed orally in the usual way, a sign language interpreter, or written information in a script the person understands",
      ["the patient does not know the language in official use in the area of the institution or private practice, or has a disability", "as a rule (u pravilu)", PASSIVE], refs="regulations on the official use of language and script")
    a("12-4", PE, "patient (with a disability)", "get notices in a form accessible to them, fitted to their level of education and physical and emotional state")
    a("13-1", OB, DOC, "give the notice of čl. 11 and 12 also without the patient's request", "after telling the patient of the right to refuse the notice (čl. 14)", refs=["čl. 11", "čl. 12", "čl. 14"])
    a("13-2", PE, DOC, "give information on the patient's state of health also to an adult member of the close family whom the patient names, or to the legal representative or guardian", "the patient consented")
    a("13-3", PE, DOC, "keep from the patient data on the patient's state of health", "the responsible health worker judges that the notice would, in the circumstances, cause serious harm to the patient's health", refs="čl. 13 st. 1")
    a("13-4", OB, DOC, "enter in the medical documentation that the notice was given to the patient or family member, or the reasons for keeping it back", refs=["čl. 13 st. 1", "čl. 13 st. 2", "čl. 13 st. 3"])
    a("14-1", PE, PAT, "refuse, by a written and signed statement, to receive the notice on the nature of the state of health and the expected outcome of proposed or taken procedures and measures", "the patient is capable of judgement (sposoban za rasuđivanje)", refs="čl. 15 st. 1")
    a("14-2", OB, HCP, "keep the statement of st. 1 in the patient's medical documentation", PASSIVE, refs="čl. 14 st. 1")
    a("15-1", PR, PAT, "waive the right to be informed", ["the patient is capable of judgement", "the patient must be aware of the nature of the disease because not being informed would endanger the life and health of others"], refs="čl. 14 st. 1")
    a("15-2", PE, PAT, "name, in writing or in another credible way, a person to be informed instead", "the patient of st. 1", refs="čl. 15 st. 1")
    a("15-3", PE, DOC, "inform of the patient's state of health an adult member of the close family who lives with the patient in a common household", ["the patient has not named a person under st. 2", "telling the family member is necessary to avoid a risk to their health"], refs="čl. 15 st. 2")
    a("15-4", PE, "patient, the person the patient names, or member of the close family", "be informed as set in st. 1, 2 and 3", "also where the patient's consent is no condition for beginning the therapy (emergencies)", refs=["čl. 15 st. 1", "čl. 15 st. 2", "čl. 15 st. 3"])


def consent(n):
    a = n.add
    a("16-1", PE, PAT, "freely choose the doctor of medicine or of dentistry", "in line with the territorial organisation of health care")
    a("16-2", PE, DENT, "refuse the patient's choice", ["not emergency medical aid", "only where one of the three cases holds: the treatment would have less success or be impossible; the choice is not in line with the law; trust between doctor and patient is lost"], refs="čl. 16 st. 1")
    n.covered("16-2", "one norm whose condition holds the three cases.")
    a("16-3", OB, DENT, "give reasons for the refusal and inform the head of the health care institution or the holder of the approval for private practice who employs them", "the cases of st. 2", refs="čl. 16 st. 2")
    a("16-4", PE, PAT, "freely choose among the proposed medical procedures and measures", ["in line with the law", "on the ground of suitable notices on possible risks and consequences for health"])
    a("17-1", PE, PAT, "decide freely on everything that concerns one's life and health", "except where that directly endangers the life and health of others")
    a("17-2", DE, "right of st. 1", "does not include euthanasia", refs="čl. 17 st. 1")
    a("17-3", PR, HCP, "take any medical measure on the patient without the patient's consent", ["as a rule (po pravilu)", PASSIVE])
    a("17-4", PE, HCP, "take a medical measure against the will of the patient, or of the parent, guardian or legal representative of a patient without legal capacity", ["only in exceptional cases set by law", "in line with medical ethics", PASSIVE])
    a("17-5", PE, HCP, "take a medical measure against the will of the patient, or of the parent, guardian or legal representative of a patient without legal capacity", ["physical examination and other acts for criminal proceedings, or compulsory psychiatric expert examination",
      "for the latter, a suspicion that the sanity (uračunljivost) of the suspect or accused is excluded or diminished", "in line with the regulations on criminal procedure", PASSIVE], refs=CRIM)
    a("18-1", OB, PAT, "give consent to the proposed specific medical measure expressly, orally or in writing")
    a("18-2", OB, PAT, "give consent in writing", "invasive diagnostic interventions and operations", refs="čl. 18 st. 1")
    a("18-3", PE, PAT, "give one consent for several medical services", "they form a functional whole within the treatment", refs="čl. 18 st. 1")
    a("18-4", DE, "consent not preceded by the notice of čl. 10, 11 and 12", "does not bind", refs=["čl. 10", "čl. 11", "čl. 12"], quote="Pristanak kome nije prethodilo potrebno obavještenje u skladu sa čl. 10., 11. i 12. ovog zakona ne obavezuje")
    a("18-4", OB, DOC, "bear the risk of the harmful consequences", "takes the medical measure on a consent not preceded by the notice of čl. 10, 11 and 12", refs=["čl. 10", "čl. 11", "čl. 12"], quote="nadležni zdravstveni radnik koji preduzme medicinsku mjeru u tom slučaju snosi rizik za štetne posljedice")
    a("18-5", PE, PAT, "revoke the consent orally", "until the measure begins")
    a("18-6", PE, PAT, "name a person who will consent in the patient's name, or be informed instead, on medical measures", "the patient becomes unable to decide on consent")
    a("19-1", PE, PAT, "refuse the proposed medical measure", ["except where the measure saves or keeps the patient's life", "except where not taking it would endanger the life or health of others"])
    a("19-2", OB, DOC, "point out to the patient the consequences of refusing the proposed measure, and ask for a written statement, which is kept in the medical documentation", refs="čl. 19 st. 1",
      quote="Nadležni zdravstveni radnik dužan je da pacijentu ukaže na posljedice njegove odluke o odbijanju predložene medicinske mjere i da o tome od pacijenta zatraži pisanu izjavu koja se čuva u medicinskoj dokumentaciji o liječenju")
    a("19-2", OB, DOC, "draw up an official note", ["the patient refuses to give the written statement", PASSIVE], quote="ako pacijent odbije davanje pisane izjave, o tome će se sačiniti službena zabilješka")
    a("19-3", OB, DOC, "enter in the medical documentation the patient's consent to the proposed measure, and its refusal")
    a("19-4", PE, PAT, "withdraw the statement of refusal at any time, without limits on one's rights")
    a("19-5", OB, FMIN, "prescribe by a rulebook the form of consent to the proposed measure and the form of the statement of refusal", refs=["čl. 80", f"fbih/{RULES}"])
    a("20-1", PE, HCP, "take an emergency medical measure without the consent of the patient, guardian or legal representative", ["the patient is unconscious or for other reasons unable to express consent", "not taking the measure would further endanger or harm the patient's health or endanger life", PASSIVE])
    a("20-2", PE, HCI, "take an emergency medical measure on the ground of a finding of a council of doctors (konzilijarni nalaz)", ["the patient is unconscious or for other reasons unable to express consent", "the parent, legal representative or guardian cannot be reached"])
    a("20-3", OB, FMIN, "set by a rulebook the procedure and manner of work of the council of doctors", refs="čl. 80")
    a("21-1", PE, HCP, "do an extended operation without the consent of the patient, parent, legal representative or guardian", ["the need for an extension that could not be foreseen appears during an invasive operation",
      "if ('ako'): the urgency of the patient's state requires it; not doing it would lead to lasting harm to health or an acute threat to life; not doing it would have further possible health problems for the patient",
      "the text does not say whether the three dashes are cumulative or alternative", PASSIVE])
    n.covered("21-1", "one norm whose conditions hold the three dashes.")
    a("21-2", DE, "presumed consent (pretpostavljeni pristanak) of the patient, parent, legal representative or guardian to the extension of the operation", "counts as obtained", "the cases of st. 1", refs="čl. 21 st. 1")
    a("22-1", PE, HCP, "take a medical measure with notice to and consent of the parent, legal representative or guardian", ["the patient is a minor or deprived of legal capacity", PASSIVE], refs="čl. 22 st. 5")
    a("22-2", OB, HCP, "include the patient in the decision on consent", ["the patient is a minor or deprived of legal capacity", "in line with the patient's maturity and capacity of judgement", "'treba'", PASSIVE])
    a("22-3", DE, MENTAL, f"{ACCORDINGLY} to the protection of the rights of a patient with mental disorders", refs=MENTAL)
    a("22-4", PE, "patient (with a disability)", "accept the medical measure by consent in a form accessible to them, fitted to their level of education and physical, mental and emotional state")
    a("22-5", PE, MINOR, "consent alone to the proposed medical measure", ["completed the 15th year", "capable of judgement", "except invasive diagnostic and therapeutic procedures, an operation and termination of pregnancy"], {"age_years_min": 15}, "čl. 22 st. 1")
    a("22-6", OB, HCP, "consult the child and ask for the child's opinion, in line with the child's capacity and maturity of judgement", ["operations or termination of pregnancy", "the child completed the 15th year", PASSIVE], {"age_years_min": 15})
    a("22-7", OB, DOC, "inform the competent centre for social work at once", "the interests of the patient of st. 1 and 2 and of the parent, legal representative or guardian are opposed", refs=["čl. 22 st. 1", "čl. 22 st. 2"])
    a("23-1", OB, HCP, "have the patient's written consent for using cells, tissues, organs or parts of the body removed in life", ["for an intervention not linked to the health care of the patient", PASSIVE])
    a("23-2", DE, "patient's consent", "is not asked for the destruction of these materials in the usual way", refs="čl. 23 st. 1")
    a("23-3", DE, TRANS, f"{ACCORDINGLY} to the organs and tissues of the patient as a living donor for the treatment of another patient", refs=TRANS)
    a("24-1", PE, PAT, "not allow any procedure on one's dead body that concerns an autopsy", ["in line with the regulations on health care", "except where the autopsy is compulsory", "except the cases of the regulations on criminal procedure"], refs=[CARE, CRIM])
    a("24-2", PE, PAT, "not allow any procedure on one's dead body for research and education", "in line with the regulations on health care", refs=CARE)
    a("24-3", DE, TRANS, f"{ACCORDINGLY} to the organs and tissues of the patient after death for the treatment of another patient", refs=TRANS)


def privacy(n):
    a = n.add
    as_printed = "reference as printed: čl. 36, which is on the access of the heirs of a dead patient (the giving of data without consent is in čl. 35)"
    a("25-1", PE, PAT, "have all personal information told to the responsible health worker kept confidential, with that on the state of health and potential diagnostic and therapeutic procedures", "also after the patient's death")
    a("25-2", PR, DOC, "tell other persons the personal data of st. 1", ["except the cases of čl. 36", as_printed], refs=["čl. 25 st. 1", "čl. 36"])
    a("26-1", PE, PAT, "have privacy protected during diagnostic examinations, visits to a doctor of medicine or dentistry or a specialist, and medical and surgical treatment as a whole")
    a("26-2", PR, "any person", "be present at the examination of the patient and at medical measures", "other than the health workers and health associates included in the treatment", refs="čl. 26 st. 3")
    a("26-3", PE, PAT, "ask that family members or persons the patient names be present at the examination and medical procedures", refs="čl. 26 st. 1",
      quote="pacijent ima pravo zatražiti da pregledu i izvođenju medicinskih postupaka prisustvuju članovi njegove porodice ili lica koja on odredi")
    a("26-3", OB, REP, "be present at the examination: one of the parents, or, if the child has none, the legal representative or guardian", "examination of a child up to the 15th year or of a person deprived of legal capacity", {"age_years_max": 15},
      quote="pri pregledu djece do 15. godine života odnosno lica lišenih poslovne sposobnosti, obavezno prisustvuje jedan od roditelja, a ako ih dijete nema obavezno prisustvuje zakonski zastupnik ili staratelj")
    a("26-4", OB, "health care institution or health workers", "secure the sound and visual privacy of patients during the examination and medical procedures", ["except in emergencies", "'trebaju osigurati'"])
    a("27-1", DE, "data from the medical documentation", "are personal data on the patient and an official secret (službena tajna)")
    a("27-2", DE, "personal data of st. 1", "are all identification and identifying data on the patient's health and medical state, diagnosis, prognosis and treatment, data on human substances from which a person's identity can be established, and the sick-leave slips handed to the employer in a closed envelope", refs="čl. 27 st. 1")
    a("28-1", OB, "health workers and associates, other employees of health care institutions, private practice and the insurance institute of the patient, and authorised external quality assessors", "keep the personal data on the patient and the patient's state of health as an official secret",
      "the employees: the data are open to them and needed for their powers set by law", refs=["čl. 27", QREG])
    a("28-2", OB, "persons who take part in making and publishing professional and scientific papers, in marketing materials of health care institutions and in teaching in them", "keep the data of čl. 27 secret", "they come into possession of personal data on the patient and the state of health", refs="čl. 27")
    a("28-3", OB, "health care institutions, private practices, legal and natural persons of st. 1 and 2", "apply the regulation on the protection of personal data when processing personal data and special categories of data", refs=["čl. 28 st. 1", "čl. 28 st. 2", DATA])
    a("28-4", DE, "natural persons of st. 1 and 2", "can be released from the duty of secrecy only by a written or other clear and unambiguous consent of the patient, or in the cases of the regulations on criminal procedure and on civil procedure", refs=["čl. 28 st. 1", "čl. 28 st. 2", CRIM, "regulations on civil procedure (propisi o parničnom postupku)"])
    a("29-1", PE, PAT, "limit the use of the personal data after one's death to the persons named in life", "in the sense of čl. 36", refs="čl. 36")
    a("29-2", PE, HEIRS, "see the personal data of the dead patient", ["only the heirs in the sense of the regulations on inheritance", "the patient has not provided otherwise under st. 1"], refs=["čl. 29 st. 1", "regulations on inheritance (propisi o nasljeđivanju)"])
    a("29-3", PE, HEIRS, "see the personal data in this exclusive order: 1. spouse, common-law partner; 2. adult children; 3. parents or adoptive parents", "the heirs of st. 2", refs="čl. 29 st. 2")
    n.covered("29-3", "the action names the three dashes in their order.")
    a("30-1", PE, PAT, "have dignity and physical and mental integrity protected, with respect for personality, intimacy, world view, moral and religious beliefs", "in all circumstances of giving and using health care")
    a("30-2", OB, "health worker (zdravstveni radnici)", "treat patients with kindness and respect for their personal dignity", "'trebaju'")
    a("31-1", PE, PAT, "have the highest level of relief of suffering and pain: pain therapy and humane palliative care in the last stage of the disease", "in line with generally accepted professional standards and ethical principles")
    a("31-2", DE, "right of st. 1", "does not include euthanasia", refs="čl. 31 st. 1")
    a("32-1", PR, HCP, "put a patient on a waiting list for certain health services", ["other than for reasonable reasons and a reasonable time", PASSIVE])
    a("32-2", OB, HCP, "set waiting lists for certain services by medical indications, the patient's state of health and the date of coming to the institution", ["only for services that are not urgent", "the waiting time cannot be such as to endanger the patient's health or life", PASSIVE], refs="čl. 32 st. 1")
    a("32-3", OB, "health care institution or competent health insurance institute", "inform the patient in writing of being put on a waiting list, of the place on it on the day the notice is received and of how the patient will be informed of it")


def records(n):
    a = n.add
    a("33-1", PE, PAT, "see one's medical documentation and the single and total costs of the treatment")
    a("33-2", PE, REP, "see the medical documentation", "the patient is a child or a person deprived of legal capacity", refs="čl. 33 st. 1")
    a("33-3", PE, "members of the patient's close family in the common household", "see the medical documentation of the family member", "the data matter for their own treatment")
    a("33-4", PE, PAT, "have corrections or deletion of text", "the text describes the patient as a person wrongly or subjectively, is materially untrue, or does not matter for nursing and treatment", refs=["čl. 33 st. 1", "čl. 33 st. 2"])
    a("33-5", PR, HCP, "delete wrong data on the health care given", ["they are corrected so that the data first entered can always be reconstructed", PASSIVE], refs="čl. 33 st. 4")
    a("34-1", OB, DOC, "keep the medical documentation accurately, orderly and in time and record all medical measures taken, above all history, diagnosis, diagnostic measures, therapy and its result, and the advice given", "in line with the law", refs=RECORDS)
    a("34-2", CO, HCP, "holds the medical documentation (raspolaže)", quote="Medicinskom dokumentacijom raspolaže zdravstvena ustanova odnosno privatna praksa")
    a("34-2", PE, PAT, "see the data in the medical documentation", quote="pacijent ima pravo uvida u podatke koji se u njoj nalaze", refs="čl. 33 st. 1")
    a("34-2", PE, PAT, "get a transcript of the medical documentation", "asked for in writing", quote="te pravo dobiti prepis medicinske dokumentacije ukoliko je to zahtijevano u pisanoj formi")
    a("34-3", PR, HCP, "use the medical documentation and its data for purposes unknown to the patient or without the patient's consent", ["except for statistical research in health under the regulations on records in health care", PASSIVE], refs=[RECORDS, "čl. 34 st. 4", "čl. 35"])
    a("34-4", OB, DOC, "ask for and be informed of the data of the patient's medical documentation", ["in charge of the further treatment and nursing", "so that not knowing them does not worsen the patient's state of health"], refs="čl. 34 st. 3")
    a("35-1", PE, HCP, "give data from the medical documentation or health records for inspection, as a record or extract, without the patient's consent", ["at the request of a court, or of another body where the law so provides",
      "where the protection of the life of others, or their physical safety and health, requires it", "in other cases of the regulations on personal data that govern exceptions for processing without consent", PASSIVE], refs=DATA)
    a("35-2", OB, HCP, "deliver the data of st. 1 as an official secret", PASSIVE, refs="čl. 35 st. 1")
    a("36-1", PE, HEIRS, "see the medical documentation of the dead patient and learn the data that are or can be linked to the cause of death and the medical procedures before it")
    a("36-2", PE, HEIRS, "get a copy of the medical documentation", refs="čl. 36 st. 1")
    a("36-3", PE, HEIRS, "see the medical documentation in the order of čl. 29 st. 3", refs=["čl. 36 st. 1", "čl. 29 st. 3"])
    a("37-1", PE, PAT, "leave an inpatient health care institution of one's own will", ["except the cases of special laws", "except where it could harm the health and safety of others"])
    a("37-2", OB, PAT, "give a written statement of the intention to leave, or an oral one before two witnesses present at the same time who sign it", "despite the warning of the responsible health worker that leaving can endanger one's health", {"count": 2}, "čl. 37 st. 1")
    a("37-3", OB, HCI, "put the statements of st. 2 with the patient's medical documentation", PASSIVE, refs="čl. 37 st. 2")
    a("37-4", OB, DOC, "enter at once in the medical documentation that the patient left the institution", "the patient left of their own will without announcing it")
    a("37-5", OB, DOC, "inform the person of čl. 13 st. 2 that the patient left without announcing it, and the competent bodies", ["the patient's state of health requires it", "the competent bodies: in the cases of special regulations"], refs="čl. 13 st. 2")
    a("37-6", OB, DOC, "inform the parent, guardian or legal representative that the patient left of their own will", "the patient is incapable of judgement or a minor")
    research = "medical and scientific research on the patient, clinical trials of medicines and medical devices on the patient, or inclusion in medical teaching"
    a("38-1", OB, "person carrying out the research, trial or teaching (not named in the provision)", "have the express consent of the informed patient", research)
    a("38-2", OB, PAT, "give the consent of st. 1 in writing, in a script the patient understands", "after agreeing to have been informed thoroughly enough, accurately and in time of the meaning, aim, procedures, expected results, possible risks and unwanted consequences", refs="čl. 38 st. 1")
    a("38-3", OB, REP, "give the consent of st. 1 for the patient, the patient's own opinion being taken into account", "the patient is a minor or without legal capacity", refs=["čl. 38 st. 1", "čl. 38 st. 7"])
    a("38-4", OB, "person carrying out the research, trial or teaching (not named in the provision)", "warn the patient, or the parent, legal representative or guardian, specially of the freedom to refuse and to revoke the consent at any time", refs="čl. 38 st. 1")
    a("38-5", DE, MENTAL, f"{ACCORDINGLY} to the rights of a patient with mental disorders on whom the research of st. 1 is done", refs=["čl. 38 st. 1", MENTAL])
    a("38-6", DE, MEDS, f"{ACCORDINGLY} to the rights of a patient in clinical trials of medicines and medical devices", refs=MEDS)
    a("38-7", PE, MINOR, "consent alone to the proposed survey and the taking of blood for a sample", ["a survey on risky behaviour that can go with a minor medical measure (a small amount of blood)", "completed the 15th year", "capable of judgement"], {"age_years_min": 15}, "čl. 38 st. 3")
    a("39-1", PE, PAT, "have compensation from the health care institution or the client of the research", ["damage to body or health from medical and scientific research, a clinical trial or taking part in medical teaching", "the damage is a consequence of it", "in line with the law"], refs="čl. 38 st. 1")
    a("39-2", PE, HEIRS, "have the compensation", "the patient of st. 1 died", refs="čl. 39 st. 1")
    a("39-3", PE, HEIRS, "have the compensation in the order of čl. 29 st. 3", refs=["čl. 39 st. 2", "čl. 29 st. 3"])
    a("39-4", PE, PAT, "have the payment that belongs to a voluntary participant in the research and teaching of čl. 38 st. 1", refs="čl. 38 st. 1")
    a("40-1", PE, PAT, "have preventive measures and information needed to keep health and gain healthy habits, and information on risky behaviour and harmful factors of the living and working environment")
    a("40-2", DE, "preventive measures and information of st. 1", "are given at the primary, secondary and tertiary level of health care", "in line with the regulations on health care", refs=["čl. 40 st. 1", CARE])
    a("40-3", PE, PAT, "be informed on the protection of one's health in epidemics and natural and other disasters", "the competent body proclaims the state of natural or other disaster")
    a("40-4", OB, "health workers, health care institutions and the authorities of all levels responsible for health and for natural and other disasters", "give the patient the information of st. 1, 2 and 3", "'kada se proglasi stanje prirodne i druge nesreće': it follows the authorities, and may be read for the disasters only",
      refs=["čl. 40 st. 1", "čl. 40 st. 2", "čl. 40 st. 3"])
    a("40-5", DE, "information of st. 1, 2 and 3", "does not depend on a prior request of the patient", refs=["čl. 40 st. 1", "čl. 40 st. 2", "čl. 40 st. 3"])
    a("40-6", PE, "patient (victim of domestic violence, or child victim of violence)", "have preventive measures and information to keep physical and mental health", "in line with the regulations on protection from domestic violence and the special regulations of the field", refs=VIOL)


def complaints(n):
    a = n.add
    day = "submission of the complaint"
    a("41-1", PE, PAT, "submit a complaint (prigovor) to the head of the health care institution or the holder of the approval for private practice", "denied the right to health care, or not satisfied with the service or the conduct of a health or other worker of the institution")
    a("41-2", DE, "complaint", "is submitted directly or in writing")
    a("41-3", OB, HEAD, "obtain without delay the opinion of the Commission for patients' complaints on the complaint", refs="čl. 62", quote="O podnijetom prigovoru pacijenta direktor bez odlaganja pribavlja izjašnjenje komisije za prigovore pacijenta zdravstvene ustanove iz člana 62. ovog zakona")
    a("41-3", OB, COMM, "establish all important circumstances and facts of the complaint", "at the latest within three days", {"deadline_days": 3, "deadline_from": day}, "čl. 62", "koja utvrđuje sve bitne okolnosti i činjenice iznijete u prigovoru, i to najkasnije u roku od tri dana od dana podnijetog prigovora")
    a("41-4", OB, COMM, "deliver the opinion of st. 3 to the head of the institution without delay", refs="čl. 41 st. 3")
    a("41-5", OB, HEADP, "decide on the complaint", "at the latest within seven days", {"deadline_days": 7, "deadline_from": day}, "čl. 41 st. 1")
    a("42-1", PE, PAT, "ask the competent minister of health for protection of one's rights", "not satisfied with the decision of the head of the institution or the holder of the approval", {"deadline_days": 15, "deadline_from": "receipt of the decision"}, "čl. 41 st. 5")
    two = n.provision("čl. 42 st. 2")
    cut = two.index(", a ukoliko se prigovor")
    a("42-2", CO, FMIN, "decides the complaint of st. 1", "against the decision of the head of an institution whose founder or co-founder is the Federation", refs="čl. 42 st. 1", quote=two[:cut])
    a("42-2", CO, CMIN, "decides the complaint of st. 1", "against the decision of the head of an institution founded by a canton or municipality, or of an institution in private or mixed ownership, 'kao nosioca odobrenja za privatnu praksu'", refs="čl. 42 st. 1", quote=two[cut + 2:])
    a("43-1", PE, PAT, "ask the competent court for protection of one's rights", ["against the final decision (konačno rješenje) of the minister of čl. 42 st. 2", "in line with the law"], refs="čl. 42 st. 2")
    a("43-2", PE, PAT, "realise the protection of one's rights also by mediation", ["before or during the court proceedings of st. 1", "in line with the regulations on mediation"], refs=["čl. 43 st. 1", "regulations on the mediation procedure (propisi o postupku medijacije)"])
    a("44-1", PE, PAT, "have compensation for damage", ["damage to the body or a worse state of health caused by a professional error of a health worker or health associate", "in line with the law"])
    a("44-2", PE, HEIRS, "have the compensation for damage", "the patient died of a proven professional error of a health worker or health associate")
    a("44-3", PE, HEIRS, "have the compensation in the order of čl. 29 st. 3", refs=["čl. 44 st. 2", "čl. 29 st. 3"])
    a("44-4", PR, "any person", "exclude or limit the right to compensation in advance")
    stay = "during a stay in an inpatient health care institution"
    a("45", PE, PAT, "have food in line with one's world view (svjetonazor)", stay)
    a("46", PE, PAT, "receive visitors, and forbid visits by certain persons", [stay, "receiving: in line with the house rules"])
    a("47", PE, PAT, "perform religious rites in the room set aside for them, with the laying out in the mortuary with religious rites, by confession", [stay, "as a rule (u pravilu)", "in line with the possibilities of space of the institution"])


def duties(n):
    a = n.add
    n.dashes("48-1", DE, "duties and responsibilities of the patient under this Law", ["concern one's own health", "concern other users of health services", "concern the health workers and associates who give the health services", "concern the wider community"])
    a("48-2", DE, "regulations on obligations (propisi o obligacijama)", f"{ACCORDINGLY} to the duties and responsibilities of st. 1", refs=["čl. 48 st. 1", "Zakon o obligacionim odnosima (fbih/zakon-o-obligacionim-odnosima)"])
    a("49-1", OB, PAT, "act responsibly towards one's health and take an active part in protecting, keeping and improving it")
    a("49-2", OB, PAT, "keep to the instructions and measures of the therapy prescribed by the responsible health worker", "when realising health care")
    a("49-3", DE, "duties of st. 1 and 2", "include undergoing the special measures for preventing and suppressing infectious diseases", refs=["čl. 49 st. 1", "čl. 49 st. 2", "Zakon o zaštiti stanovništva od zaraznih bolesti (fbih/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti)"])
    a("50-1", OB, PAT, "give a written statement and be aware of all consequences of the decision", "asks for the treatment to be stopped despite the responsible health worker's warning of the possible consequences")
    a("50-2", OB, DOC, "draw up an official note, entered and kept in the medical documentation", "the patient refuses to give the written statement", refs="čl. 50 st. 1")
    a("51", OB, PAT, "respect human rights and the rights of patients under this Law, by not wilfully preventing other patients from using them")
    a("52-1", PR, "any person", "hinder health workers or health associates while they give health care to another patient")
    a("52-2", OB, "staff of the health care institution (osoblje)", "warn the patient who hinders a health worker or associate of liability under this Law", "the case of st. 1", refs=["čl. 52 st. 1", "čl. 78"])
    a("53-1", PR, HCP, "deny further treatment to a patient who endangers the rights of other patients or hinders a health worker or associate giving care to another patient", "the patient breaks čl. 51 or 52", refs=["čl. 51", "čl. 52", "čl. 60 st. 1"])
    a("53-2", PE, HCP, "start proceedings before the competent court to establish the patient's misdemeanour liability", "justified suspicion of a breach of čl. 51 and 52", refs=["čl. 51", "čl. 52", "čl. 78"])
    a("54", OB, PAT, "inform the responsible health worker fully and give true data on the state of health and on a change of address and telephone number")
    a("55", OB, PAT, "inform the competent health care institution or private practice of the cancellation of an appointment for booked examinations and procedures")
    a("56", OB, PAT, "respect the house rules of the health care institution set by its general acts on stay and conduct")
    a("57", OB, PAT, "respect the duties of the health staff towards other patients, not hindering their work and so not leading them into a professional error")
    a("58", OB, PAT, "accept the proposed form of medical treatment that protects the health of the staff giving it", "in a health care institution or private practice")
    a("59-1", PR, PAT, "cause by any act a danger to the health and life of other people in the wider community", "the patient has a disease that can affect the health and life of others")
    a("59-2", OB, REP, "answer for the patient's conduct in line with the advice and recommendations of the responsible health worker", "the patient is a minor or without legal capacity")
    sixty = n.provision("čl. 60 st. 1")
    cut = sixty.index(", s tim da je dužan")
    a("60-1", PE, DOC, "cancel further health care to the patient", ["the patient does not keep to the duties of čl. 49, 51, 52, 54, 55, 56, 57 or 58", "except emergency medical aid", "not where st. 2 forbids it"],
      refs=["čl. 49", "čl. 51", "čl. 52", "čl. 54", "čl. 55", "čl. 56", "čl. 57", "čl. 58", "čl. 53 st. 1", "čl. 60 st. 2"], quote=sixty[:cut])
    a("60-1", OB, DOC, "enter the reasons for refusing health care in the medical documentation and inform the head of the institution or the holder of the approval for private practice", "cancels further health care under this paragraph", quote=sixty[cut + 2:])
    a("60-2", PR, DOC, "cancel health care to the patient", "the patient has an infectious or mental illness whose non-treatment could endanger the health and life of others and the wider community", refs="čl. 60 st. 1")
    a("60-3", OB, HEADP, "inform the ministry of the interior competent for the patient's place of residence", ["the patient does not keep to the duties of čl. 59", "in line with a special law"], refs="čl. 59")


def bodies(n):
    a = n.add
    a("61-1", OB, HCI, "form a Commission for patients' complaints, to secure and follow respect for patients' rights")
    a("61-2", OB, HCI, "respect the equal representation of both sexes when forming the Commission", PASSIVE, refs="čl. 61 st. 1")
    a("61-3", OB, HCI, "set the term of office, manner of choice and financing of the Commission in its statute", refs="čl. 61 st. 1")
    a("61-4", PE, "two or more health care institutions", "appoint a joint Commission", refs="čl. 61 st. 1")
    a("61-5", OB, "private practice (privatna praksa)", "secure that the work and tasks of the Commission are done; the provisions of this article apply accordingly", refs="čl. 61 st. 1")
    a("62-1", CO, HEAD, "appoints the Commission")
    n.dashes("62-2", OB, COMM, [("consider patients' complaints in time and draw up opinions on them for the head of the institution", ["čl. 41 st. 3"]), "keep records of the kinds and frequency of complaints by unit and for the whole institution", "analyse the statistics of complaints and draw lessons for practice",
             "follow the activities that improve the protection and respect of patients' rights in the institution as a result of complaints", "analyse patients' praise and suggestions, so that good practice spreads among the units", "do other work under the general act of the institution"])
    a("63-1", PE, QUAL, "do work and tasks also in the protection of patients' rights", ["appointed in the institution under the regulations on quality, safety and accreditation", "in line with the general acts of the institution"], refs=QREG)
    n.dashes("63-2", OB, QUAL, ["follow, consider and propose measures to improve the protection of patients' rights on the ground of the internal check of quality and safety set by the accreditation standards and criteria", "analyse and assess the application of the measures proposed",
             "cooperate with the Commission for patients' complaints and link the data on complaints with the data on incidents (adverse events) and court proceedings, to manage clinical and non-clinical risks"], refs="čl. 63 st. 1")
    a("64", OB, HCP, "deliver to the health council of the local self-government unit and that of the cantonal ministry of health, by the seat of the institution or practice, a report on the complaints received and settled, linked with the data on incidents (adverse events) and court proceedings",
      "once in six months", {"period_months": 6}, ["čl. 66", "čl. 70"])
    a("65", DE, "health councils of the local self-government units, of the cantonal ministry and of the Federal Ministry of Health", "are founded to realise and improve patients' rights")
    a("66-1", DE, LOCAL, "has at least eight members from health and non-health professions", values={"count_min": 8})
    sexes = "respect the equal representation of both sexes when founding the council"
    a("66-2", OB, "local self-government unit", sexes, PASSIVE, refs="čl. 66 st. 1")
    a("66-3", OB, "municipality", "set the number and composition of the members, term of office, manner of choice and financing of the council more closely in the statute", refs="čl. 66 st. 1")
    a("66-4", CO, MAYOR, "appoints the council on a public call, as a rule representatives of patients, young people, the local self-government unit, chambers in health, professional associations, associations for patients' rights, trade unions, health care institutions or private practices and the Red Cross of the area", "as a rule (u pravilu), for the composition", refs="čl. 66 st. 1")
    n.dashes("67-1", OB, LOCAL, ["propose and evaluate the carrying out of health care in the area of the local self-government unit", "give an opinion on the plans and programmes of health care for the area and propose measures for better access and quality",
             "follow the application of the regulations on patients' rights and interests in the area", "organise educational courses for citizens on patients' rights and the legislation", "give recommendations for courses in health care institutions on patients' rights for management and health workers",
             "follow breaches of single patients' rights in the area", "propose measures for the protection and improvement of patients' rights in the area", "inform without delay the health council of the cantonal ministry of serious breaches of patients' rights that can endanger life or health",
             "submit a yearly report on its work to the assembly of the local self-government unit and to the cantonal ministry", "inform the public of breaches of patients' rights", "do other work set by this Law"])
    a("67-2", OB, LOCAL, "adopt rules of procedure on its organisation and manner of work")
    a("68", OB, "members of the health council of the local self-government unit", "act so as not to endanger the duty to keep official secrets", refs="čl. 27")
    a("69-1", PE, LOCAL, "warn, propose and give recommendations", "within its scope of work")
    a("69-2", PE, LOCAL, "propose to state administration and local bodies, ministries of health, health insurance institutes, health care institutions, private practices and chambers measures against harmful actions that endanger patients' rights and interests, and ask for a report on the measures taken")
    for art, minister, council, area in (("70", CMIN, CANT, "cantonal ministry"), ("73", FMIN, FED, "Federal Ministry")):
        a(f"{art}-1", OB, minister, f"found and appoint the health council of the {area}")
        a(f"{art}-2", DE, council, f"has at least eight members, as a rule representatives of patients, young people, the {area}, chambers in health, professional associations, associations for patients' rights, trade unions of health care institutions or private practices and the Red Cross",
          "as a rule (u pravilu), for the composition", {"count_min": 8}, f"čl. {art} st. 1")
        a(f"{art}-3", OB, minister, sexes, PASSIVE, refs=f"čl. {art} st. 1")
        a(f"{art}-4", OB, minister, "set by a regulation the number and composition of the members, term of office, manner of choice and financing of the council more closely", refs=[f"čl. {art} st. 1", "čl. 80"])
    laws = "give initiatives for regulations that improve patients' rights and opinions on regulations of the field prepared by the authorities of all levels"
    n.dashes("71-1", OB, CANT, ["follow how patients' rights are realised under this Law", "follow the educational activities on patients' rights", "discuss the reports of the health councils of the local self-government units",
             "give opinions, recommendations and proposals to the competent bodies on the state found in the field of the local health councils", "propose measures for a full system of protection and improvement of patients' rights in the canton or the Federation", laws,
             "cooperate with bodies and organisations for patients' rights in the Federation", "submit a yearly report on its work to the cantonal minister of health", "inform the public of breaches of patients' rights", "do other work given by the cantonal minister under this Law and the regulations under it"])
    a("71-2", OB, CANT, "adopt rules of procedure on its organisation and manner of work")
    a("72", OB, "members of the health council of the cantonal ministry of health", "act so as not to endanger the duty to keep official secrets", refs="čl. 27")
    n.dashes("74", OB, FED, ["follow how patients' rights are realised under this Law", "coordinate all activities of the educational programmes on patients' rights for citizens and health care institutions", "discuss the reports of the health councils of the cantonal ministries",
             "give opinions, recommendations and proposals to the competent bodies on the state found in the field of the cantonal health councils", "propose measures for a full system of protection and improvement of patients' rights in the Federation or Bosnia and Herzegovina", laws,
             "cooperate with authorities in Bosnia and Herzegovina and with domestic and international organisations for patients' rights", "submit a yearly report on its work to the federal minister", "inform the public of breaches of patients' rights", "do other work given by the federal minister under this Law and the regulations under it"])
    a("75", OB, "health inspection (zdravstvena inspekcija), health insurance institutes and the institution of the ombudsman", "follow the application and respect of patients' rights and propose measures to improve the state and remove shortcomings", "within their powers set by special laws")


def fines(n):
    a = n.add
    arts = lambda *numbers: [f"čl. {x}" for x in numbers]   # noqa: E731
    n.points("76-1", PR, HCI, [
        ("deny a patient the right to accessible health care", arts(7)), ("not give all kinds of information of čl. 8 and 9", arts(8, 9)), ("deny a patient the right to the notice of čl. 10, 11 and 12", arts(10, 11, 12)),
        ("act contrary to čl. 13, 14 and 15 when the patient refuses the notice", arts(13, 14, 15)), ("deny a patient the free choice of doctor of medicine or dentistry, or of the proposed procedures and measures", arts(16)),
        ("deny a patient the right to self-determination and consent", arts(17, 18, 19, 20, 21, 22)), ("act contrary to the patient's will of čl. 23 and 24", arts(23, 24)), ("break the patient's right to confidentiality and privacy, or to secrecy", arts(25, 26, 27)),
        ("offend the patient's personal dignity", arts(30)), ("break the patient's right to prevention and relief of suffering", arts(31)), ("put a patient on a waiting list contrary to čl. 32, or deny the prior written notice of it or the information on the place on it", arts(32)),
        ("not allow access to the medical documentation, or the correction or deletion of text, or access by the heirs after the patient's death", arts(33, 36)), ("not keep the medical documentation orderly, not let the patient see it, or dispose of it contrary to čl. 34", arts(34)),
        ("do medical, scientific and other research on a patient, or include a patient in medical teaching, contrary to čl. 38 and 39", arts(38, 39)), ("not inform the patient of preventive measures and keeping health", arts(40)),
        ("not settle the patient's complaint in the way and time of čl. 41", arts(41)), ("not allow the patient food in line with the world view in an inpatient institution, or personal contacts", arts(45, 46)),
        ("not report to the health councils of the local self-government unit and the cantonal ministry on the complaints made and settled", arts(64))], "misdemeanour", {"fine_min_km": 10000, "fine_max_km": 15000})
    a("76-2", PR, "responsible person (in the health care institution)", "commit a misdemeanour of st. 1", "misdemeanour", {"fine_min_km": 500, "fine_max_km": 3000}, "čl. 76 st. 1")
    a("76-3", PR, HOLDER, "commit a misdemeanour of st. 1 tač. 2, 3, 4, 5, 6, 7, 8, 10, 11, 12, 13, 15, 16 or 18", ["misdemeanour", "tač. 1, 9, 14 and 17 are not named"], {"fine_min_km": 300, "fine_max_km": 1500}, "čl. 76 st. 1")
    a("76-4", PE, COURT, "forbid the carrying out of the activity besides the fine", "for a misdemeanour of st. 1, up to six months, to prevent future misdemeanours", {"period_months_max": 6}, "čl. 76 st. 1")
    n.points("77", PR, "health worker (zdravstveni radnik)", [
        ("deny information or a notice at the patient's request", arts(8, 9, 10, 11, 12)), ("act contrary to čl. 13, 14 and 15 when the patient refuses the notice", arts(13, 14, 15)),
        ("take a medical measure on a patient without consent, except where not taking it would endanger the patient's life and health", arts(17, 18)), ("act contrary to čl. 20 to 24", arts(20, 21, 22, 23, 24)),
        ("break the patient's right to confidentiality and privacy, the secrecy of data, or the right to personal dignity", arts(25, 26, 27, 28, 29, 30)), ("not keep the medical documentation orderly, accurately and in time", ["čl. 34 st. 1"]),
        ("act contrary to čl. 37 when a patient leaves the institution of their own will", arts(37)), ("not inform the patient of preventive measures and keeping health", arts(40)),
        ("do other acts contrary to this Law and the regulations under it", ["this Law and the regulations under it"])], "misdemeanour", {"fine_min_km": 250, "fine_max_km": 1500})
    a("78", PR, PAT, "not fulfil the duties and responsibilities of čl. 51, 52, 57, 58 and 59", "misdemeanour", {"fine_min_km": 50, "fine_max_km": 500}, arts(51, 52, 57, 58, 59))
    start = "entry into force of this Law"
    a("79", OB, "head of municipality, cantonal ministers and federal minister of health", "appoint the health councils", f"within six months of the {FORCE}", {"deadline_months": 6, "deadline_from": start}, arts(66, 70, 73))
    a("80", OB, "minister (federal minister for čl. 19 st. 5, 20 st. 3 and 73 st. 4; cantonal minister for čl. 70 st. 4)", "adopt the bylaws of čl. 19 st. 5, čl. 20 st. 3, čl. 70 st. 4 and čl. 73 st. 4", [f"within three months of the {FORCE}", f"{PASSIVE}; addressees from the articles cited"],
      {"deadline_months": 3, "deadline_from": start}, ["čl. 19 st. 5", "čl. 20 st. 3", "čl. 70 st. 4", "čl. 73 st. 4"])
    a("81", OB, HCI, "align its general acts and business with this Law and the regulations under it, and appoint the Commission of čl. 61", f"within nine months of the {FORCE}", {"deadline_months": 9, "deadline_from": start}, "čl. 61")
    a("82", DE, "čl. 26, čl. 28 st. 5 and čl. 29 to 34 of the Zakon o zdravstvenoj zaštiti 29/97", "cease to apply", f"on the day of {FORCE}", refs=ZZZ97)
    a("83", DE, "this Law", "enters into force on the eighth day after publication in the Službene novine Federacije BiH", "published on 14. 7. 2010, in force on 22. 7. 2010")


def rulebook(n):
    a = n.add
    doctor = "health worker (responsible doctor of medicine or dentistry; nadležni doktor medicine/stomatologije)"
    signer = "patient, or legal representative or guardian of the patient"
    consent_form, refusal_form = "form of consent (Obrazac saglasnosti, Prilog 1)", "form of the statement of refusal (Obrazac izjave o odbijanju medicinske mjere, Prilog 2)"
    a("1-1", DE, "this Rulebook", "governs the content of the form of consent to a proposed medical measure and of the form of the statement refusing a medical measure", refs=["Prilog 1", "Prilog 2", f"{PATREG} čl. 19 st. 5"])
    a("1-2", DE, "medical measure (medicinska mjera)", "is the recommended diagnostic and therapeutic procedures and, in line with the regulations on health care, the allowed methods and procedures of alternative medicine", refs=CARE)
    a("2-1", PE, PAT, "express consent to the proposed medical measure orally and in writing", "in line with the regulations on patients' rights, duties and responsibilities", refs=f"{PATREG} čl. 18")
    a("2-2", OB, signer, f"express written consent by signing the {consent_form}", refs="Prilog 1")
    a("2-3", OB, PAT, "give written consent on the form of consent", "invasive diagnostic interventions and operations", refs=["Prilog 1", f"{PATREG} čl. 18 st. 2"])
    a("2-4", PE, HCP, "apply the written consent on the form also to other medical measures", refs="čl. 2 st. 3")
    a("3-1", PE, PAT, "refuse the proposed medical measure", "in line with the regulations on patients' rights, duties and responsibilities", refs=f"{PATREG} čl. 19 st. 1")
    a("3-2", OB, signer, f"express the refusal by signing the {refusal_form}", refs="Prilog 2")
    a("4-1", OB, doctor, "draw up a detailed official note with the reasons", "the patient refuses to sign the forms of čl. 2 and 3", refs=["čl. 2", "čl. 3", f"{PATREG} čl. 19 st. 2"])
    a("4-2", OB, "health worker (attending doctor of medicine or dentistry; ordinirajući doktor medicine/stomatologije)", "sign the official note, with one more person", "one more person: if present during the informing of the patient", refs="čl. 4 st. 1")
    a("5-1", OB, PAT, "sign the form of consent or of refusal after getting a comprehensive enough, accurate and timely notice", "in line with the regulations on patients' rights, duties and responsibilities", refs=f"{PATREG} čl. 10")
    a("5-2", DE, "comprehensiveness of the notice", "is judged in each case by the patient's possibility to put questions to the responsible doctor after or during the notice and get answers the patient understands", refs=f"{PATREG} čl. 10 st. 3")
    a("5-3", DE, "accuracy of the notice", "rests on the medical and other facts learned during the examination and treatment", refs=f"{PATREG} čl. 10 st. 4")
    a("5-4", DE, "timeliness of the notice", "is informing the patient of the clinical findings and proposed measures so that at least 24 hours from the notice are left to think about the decision", "except in emergencies (izuzev u hitnim slučajevima)", {"deadline_hours_min": 24, "deadline_from": "giving of the notice"}, f"{PATREG} čl. 10 st. 5")
    n.dashes("6", OB, doctor, [f"include in the notice: {x}" for x in (
        "the right to decide on consent or refusal and the right to withdraw the consent", "the right to refuse the notice and the possibility to name a person who receives the full notice instead", "the description and explanation of the diagnosis and prognosis",
        "the aim and benefit of the proposed measure (date)", "the kind and probability of possible risks, painful and other side or lasting consequences, in line with professional positions", "possible changes of the state after the measure and changes needed in the way of life",
        "the effect of medicines and possible side effects", "other possible methods of treatment with the benefits and risks of each, and the effect of no treatment", "the further course of health care, with other medical measures and services open to the patient",
        "the organisation of the treatment", "how examinations and procedures are booked, and a clear explanation when a measure is postponed or given up", "the waiting list, the waiting time, how the list is made, and the date of the measure or how it is booked",
        "the date booked for the proposed measure", "the rights under health insurance and the procedures for them")], "addressee from čl. 7 st. 1", ["čl. 5", "čl. 7 st. 1", f"{PATREG} čl. 11"])
    a("7-1", OB, doctor, "give the notice of čl. 5 orally or in writing", "in line with the regulations on patients' rights, duties and responsibilities", refs=["čl. 5", f"{PATREG} čl. 12 st. 1"])
    a("7-2", CO, HCP, "sets the medical measures for which the notice has to be in writing, and their content", refs=f"{PATREG} čl. 11 tač. 4")
    a("7-3", DE, "notice of st. 2", "is part of the forms of čl. 1", refs=["čl. 7 st. 2", "čl. 1"])
    a("8", OB, HCP, "align its business with this Rulebook", "within six months of its entry into force (7. 12. 2013)", {"deadline_months": 6, "deadline_from": "entry into force of this Rulebook"})
    a("9", DE, "this Rulebook", "enters into force on the eighth day after publication in the Službene novine Federacije BiH", "published on 29. 11. 2013, in force on 7. 12. 2013")


def forms(n):
    """The forms: who fills in what, one norm for the head, the declarations, each instruction and each confirmation."""
    signer = "patient, or legal representative or guardian of the patient"
    for name, title, first, last, filler in (("Prilog 1", "form of consent", 10, 25, HCI), ("Prilog 2", "form of refusal", 10, 24, "health care provider (authorised person of the institution or private practice)")):
        rows = [""] + n.text[name]   # rows counted from 1, as show.py prints them
        join = lambda *i: " … ".join(rows[x] for x in i)   # noqa: E731
        third = name == "Prilog 1"

        def a(*args, **kwargs):
            n.add(name, *args, **kwargs)

        a(OB, filler, f"fill in the head of the {title}: institution, unit, name of the proposed measure, place, date and time; the patient's name with one parent's name, name of the legal representative or guardian, date of birth, sex, place of birth, address and number of the health booklet",
          "'Popunjava' stands below these rows", quote=join(*range(1, 8)))
        a(OB, PAT, "confirm by signing that the notices and information on the proposed measure were received before the procedure, in an understandable language, orally, in writing or both (to be circled), from the responsible doctor", refs="čl. 5 st. 1", quote=join(8, 9).split(" | ")[0])
        a(OB, PAT, "initial (parafirati) each statement read", quote=rows[9].split(" | ")[1])
        a(DE, f"statements of the {title}", "the patient was told of: the possible refusal of the measure; the possible refusal of the notice or naming of another person to receive it; diagnosis and prognosis; aim and benefit; risks and consequences; changes of state and way of life; "
          "medicines and side effects; other methods and the effect of no treatment; further course of care; the right to decide, refuse and withdraw consent; organisation, waiting list and booking; the date; and could put questions and get satisfying answers",
          refs="čl. 6", quote=join(*(i for i in range(first, last + 1) if i not in (12, 13, *([14] if third else [])))))
        a(OB, PAT, "declare: 1. I agree to receive the notices; 2. I do not agree to receive them" + ("; 3. I authorise a named person to receive them in my name" if third else ""),
          [] if third else "the form has no row '3. ovlaštujem …' (Prilog 1 has it)", refs=f"{PATREG} čl. 14 st. 1", quote=join(11, 12, 13, *([14] if third else [])))
        a(OB, signer, "sign one of the confirmations printed, by the circumstances of the case", quote=rows[last + 1])
        will = "consents to the proposed diagnostic or therapeutic procedure of free will" if third else "refuses the proposed diagnostic or therapeutic procedure of free will"
        for i, what in enumerate(("received all the information", "refused to receive all the information", "refused to receive all the information and named a person who will receive it"), last + 2):
            if i < len(rows):
                a(DE, f"confirmation {i - last - 1} of the {title}", f"the patient {what} and {will}; signed by the patient or the legal representative or guardian, with the doctor's name, signature and stamp", quote=rows[i])


if __name__ == "__main__":
    law, rules = Act(LAW), Act(RULES)
    for section in (principles, information, consent, privacy, records, complaints, duties, bodies, fines):
        section(law)
    rulebook(rules)
    forms(rules)
    law.write()
    rules.write()
