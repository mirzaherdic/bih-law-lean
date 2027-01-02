#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the RS Zakon o zdravstvenoj dokumentaciji i evidencijama u oblasti zdravstva (MH-3363).

  python3 scripts/corpus/rs_health_records_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl. Run it again after a rebuild: it overwrites both files.
"""
import json
import re
from pathlib import Path

ACT = "rs/zakon-o-zdravstvenoj-dokumentaciji-i-evidencijama-u-oblasti-zdravstva"
DIR = Path(__file__).resolve().parents[2] / "corpus" / ACT

OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"
HCI = "health care institution (zdravstvena ustanova)"
HOSP = "health care institution (hospital; bolnica)"
UNITS = "health care institution and other legal person (zdravstvena ustanova i drugo pravno lice; čl. 2)"
STAFF = "responsible health worker, health associate and other responsible natural person (odgovorni zdravstveni radnik, zdravstveni saradnik i drugo odgovorno fizičko lice)"
GP = "health worker (doctor of the family medicine team or other responsible specialist doctor)"
MIN = "minister (ministar zdravlja i socijalne zaštite)"
MOH = "ministry (Ministarstvo zdravlja i socijalne zaštite RS)"
IPH = "institute of public health (Institut za javno zdravstvo RS)"
ZMR = "health care institution (Zavod za medicinu rada i sporta RS)"
AGENCY = "accreditation agency (Agencija za sertifikaciju, akreditaciju i unapređenje kvaliteta zdravstvene zaštite RS)"
FUND = "Fond zdravstvenog osiguranja Republike Srpske"
BOARD = "governing board (Upravni odbor Fonda zdravstvenog osiguranja RS)"
INSP = "health inspector (zdravstveni inspektor; Republička uprava za inspekcijske poslove)"
NOBODY = "the provision names no body"
ZZZ = "regulations on health care (Zakon o zdravstvenoj zaštiti)"
ZZO = "regulations on health insurance (Zakon o obaveznom zdravstvenom osiguranju)"
PHARM = "regulations on pharmacy (Zakon o apotekarskoj djelatnosti)"
EDOC = "regulations on electronic documents and electronic signatures"
DATA = "regulations on the protection of personal data"
ARCH = "regulations on archives"
STAT = "regulations on statistics"
INSPECT = "regulations on inspections"
MENTAL = "regulations on mental health (Zakon o zaštiti mentalnog zdravlja)"
INFECT = "regulations on the protection of the population from infectious diseases"
IN_FORCE = "entry into force of this Law (24. 6. 2022)"


class Law:
    def __init__(self):
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (DIR / "articles.jsonl").open(encoding="utf8"))}
        self.out, self.review, self.count = [], [], {}

    @staticmethod
    def name(short):
        n, st, t = re.fullmatch(r"(\d+)(?:-(\d+))?(?:-t(\d+))?", short).groups()
        return f"čl. {n}" + (f" st. {st}" if st else "") + (f" tač. {t}" if t else "")

    def provision(self, short):
        n, st, t = re.fullmatch(r"(\d+)(?:-(\d+))?(?:-t(\d+))?", short).groups()
        paragraphs = self.text[f"čl. {n}"]
        if st:
            text = next(p for p in paragraphs if p.startswith(f"({st}) "))
        else:
            (text,) = paragraphs
        if not t:
            return text
        lines = text.split("\n")
        i = next(i for i, x in enumerate(lines) if x.startswith(f"{t}) "))
        j = next((j for j in range(i + 1, len(lines)) if re.match(r"\d+\) ", lines[j])), len(lines))
        return "\n".join(lines[i:j])

    def add(self, short, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        text = self.provision(short)
        if quote and any(piece not in text for piece in quote.split(" … ")):
            raise SystemExit(f"{short}: quote not in the provision: {quote}")
        self.count[short] = self.count.get(short, 0) + 1
        ident = f"{ACT}#cl-{short}" + (f".{self.count[short]}" if self.count[short] > 1 else "")
        as_list = lambda x: [x] if isinstance(x, str) else list(x)
        self.out.append({"id": ident, "article": self.name(short), "modality": modality, "addressee": addressee, "action": action,
                         "conditions": as_list(conditions), "values": values or {}, "refs": as_list(refs), "quote": quote or text})

    def items(self, short):
        return len(re.findall(r"^\d+\) ", self.provision(short), re.M))

    def whole(self, short, modality, addressee, lead, items, *args, **kw):
        """One norm naming every item of the list, with its review record."""
        if len(items) != self.items(short):
            raise SystemExit(f"{short}: {len(items)} items written, {self.items(short)} printed")
        self.add(short, modality, addressee, f"{lead}: " + "; ".join(f"({i}) {x}" for i, x in enumerate(items, 1)), *args, **kw)
        self.review.append({"provision": self.name(short), "status": "covered", "norms": [self.out[-1]["id"]],
                            "note": f"Read: the action names all {len(items)} items.", "issue": "MH-3363"})

    def each(self, short, norms):
        """One norm per item: a list of (modality, addressee, action, …) in the order printed."""
        if len(norms) != self.items(short):
            raise SystemExit(f"{short}: {len(norms)} norms written, {self.items(short)} items printed")
        start = len(self.out)
        for i, norm in enumerate(norms, 1):
            self.add(f"{short}-t{i}", *norm)
        self.review.append({"provision": self.name(short), "status": "covered", "norms": [x["id"] for x in self.out[start:]],
                            "note": f"Read: the lead-in is in the norms; each of the {len(norms)} items has its norm.", "issue": "MH-3363"})

    def write(self):
        for name, rows in (("norms", self.out), ("coverage", self.review)):
            (DIR / f"{name}.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        print(ACT, len(self.out), "norms,", len(self.review), "review records")


def general(n):
    a, w = n.add, n.whole
    a("1", DE, "this Law", "governs health documentation and records, registers and statistical research in health, the integrated health information system (IZIS), the processing, use, storage and protection of data, and supervision")
    a("2", DE, "this Law", "applies to health care institutions, social protection institutions, the health services of institutions for the execution of criminal and misdemeanour sanctions, higher education institutions of the health profession doing certain health care work, health insurance organisations, and other legal persons that under a special law also do health care work (together: health care institution and other legal person)")
    w("3", DE, "health documentation and records in health (zdravstvena dokumentacija i evidencije)", "are kept in order to",
      ["follow, preserve and improve the patient's health", "follow and study the health of citizens", "follow risk factors and assess their influence on health", "follow the performance of the duties of health workers and associates",
       "follow the performance of the duties of the health care institution and other legal person", "follow the resources in health care", "follow and evaluate the quality of health care and give expert support to institutions", "finance health care",
       "plan and programme health care", "follow and assess the carrying out of health care plans and programmes", "do statistical and scientific research", "inform the public", "perform international obligations in health", "develop the health care and health insurance system"])
    w("4", DE, "keeping of health documentation and records", "rests on the principles of", ["purposefulness (svrsishodnost)", "quality of data", "rational use of the available resources", "operability (operabilnost)"], refs=["čl. 5", "čl. 6", "čl. 7", "čl. 8"])
    a("5", OB, UNITS, "secure that the data from health documentation and records are used for the purposes of čl. 3, and set the methods and procedures of collecting and processing them on professional standards, scientific methods and principles, so that the results reflect the health of citizens as far as possible", NOBODY, refs="čl. 3")
    a("6", OB, UNITS, "secure that the data from health documentation and records are accurate, usable and up to date for services to the patient and the health care of citizens", NOBODY)
    a("7", DE, "principle of rational use of the available resources", "means the optimal use of the resources of health care institutions for health care: more time for work with patients in relation to the keeping of documentation and records")
    a("8", OB, UNITS, "exchange health data in electronic format by structured messages agreed in advance, as the standard way of exchange", NOBODY)
    a("9", DE, "regulations on general administrative procedure, health care, health insurance, pharmacy, prevention of the abuse of narcotic drugs, protection of personal data, electronic documents and electronic signatures", "apply to questions this Law does not govern", refs=["Zakon o opštem upravnom postupku", ZZZ, ZZO, PHARM, DATA, EDOC])
    n.each("10", [(DE, t, f"is {d}", (), None, r) for t, d, r in [
        ("medical datum (medicinski podatak)", "a datum on the physical or mental health of a natural person and on the health services provided to that person", ()),
        ("health datum (zdravstveni podatak)", "a datum on facts arising in securing health care or providing a health service that do not relate directly to a natural person", ()),
        ("original datum (izvorni podatak)", "an authentic record made at the place where it arises, or whose originality, completeness and authenticity the responsible health worker can confirm at the moment of recording by a statement under full material and criminal liability", ()),
        ("processing of data (obrada podatka)", "every action or set of actions on data, automated or other, such as recording, entry, organising, storage, joining or change, withdrawal, consultation, use, disclosure by transfer, publication or otherwise making available, alignment, combining, blocking, erasure or destruction", ()),
        ("health information (zdravstvena informacija)", "what arises from processing health data for further use", ()),
        ("document (dokument)", "every record of data or information whatever its physical form, written or printed, electronic or physical, including sound, magnetic, electronic, optical and video records", ()),
        ("medical documentation (medicinska dokumentacija)", "the set of medical data and/or information arising in providing a health service to the patient, with data on the patient's health and the course of treatment", ()),
        ("health documentation (zdravstvena dokumentacija)", "original or reproduced documentation received or created in the work of health workers, health associates or other authorised persons working in the health care institution and other legal person, made up of medical documentation and other documentation made or taken over for doing health care work", "čl. 13 st. 1"),
        ("electronic medical summary (elektronski medicinski sažetak)", "an extract of data from the basic medical documentation and records on the health, services provided, medicines and medical devices prescribed and other information on the patient's movement in the health system of the Republic", "čl. 40"),
        ("record (evidencija)", "a set of structured individual or collective data used to follow and study the health of citizens, plan and programme health care, conduct health policy, do statistical and scientific research, inform the public, perform international obligations and for other needs of institutions", ()),
        ("auxiliary means of keeping records (pomoćno sredstvo za vođenje evidencije)", "an intermediate record between the basic health documentation and the report, used to follow the provision of health care and to make collective and individual reports", "čl. 28"),
        ("form (obrazac)", "a standardised and formalised means of transferring medical and other data and information on the patient, in physical or electronic form", "čl. 29"),
        ("report (izvještaj)", "a document of data or information grouped by a method set in advance, on an established illness or condition and on activities carried out in health care", "čl. 31"),
        ("individual report (individualni izvještaj)", "a document with personal and medical data on a natural person or an event involving one, or with data identifying a resource of the health system, the institution and other legal person", "čl. 32"),
        ("collective report (zbirni izvještaj)", "a document with collective data or depersonalised sets of data that can relate to natural persons, events involving them, or the resources of the health system, the institution and other legal person", "čl. 33"),
        ("register (registar)", "a collection of data defined and organised as a system for continuous collection, storage, processing, analysis and use of data on an illness, group of illnesses or other conditions related to health of the whole population, or on the staff and other capacities of the health sector", "čl. 36"),
        ("health statistics research (zdravstveno-statističko istraživanje)", "a system of collecting and processing data in health care by uniform methods and statistical standards under the regulations on statistics", STAT),
        ("information system (informacioni sistem)", "the whole of the technological infrastructure, organisation, people and procedures for collecting, placing, processing, storing, transferring, showing and using data and information by information and communication technologies", ()),
        ("responsible health worker, health associate or other responsible natural person", "the one authorised to keep medical or health documentation by entering, collecting, handling and processing the data and information from the documentation and records", ()),
        ("nomenclature, code list and classification (nomenklatura, šifarnik i klasifikacija)", "a system of categories into which data are sorted by generalisation under set criteria, for systematic following, comparison, interpretation and analysis", ()),
        ("health account (zdravstveni račun)", "the accounting framework for standardised reporting on the costs and financing of health, measuring the whole health expenditure of residents of the Republic", ())]])
    a("11", DE, "grammatical expressions for the male or female gender in this Law", "mean both sexes")


def documentation(n):
    a, w = n.add, n.whole
    a("12", OB, f"{UNITS}; {STAFF}", "keep health documentation and records in the manner, by the procedure and within the time limits set by this Law, the regulations under it and the regulations on health care and health insurance", refs=[ZZZ, ZZO])
    a("13-1", DE, "health documentation (zdravstvena dokumentacija)", "consists of medical documentation and the documentation the health care institution and other legal person must keep under the regulations on health care and health insurance", refs=[ZZZ, ZZO])
    a("13-2", OB, UNITS, "keep health documentation and records by entering data in the health documentation, the record and the auxiliary means", NOBODY)
    a("13-3", OB, UNITS, "keep health documentation and records in electronic and/or written form", NOBODY)
    a("13-4", OB, UNITS, "keep, or exchange, health documentation and records in electronic form and in line with the regulations on electronic documents and electronic signatures", [NOBODY, "except under st. 5"], refs=["čl. 13 st. 5", EDOC])
    a("13-5", OB, UNITS, "keep health documentation and records in paper form", ["they are kept in electronic form but do not meet the conditions of the law on electronic documents and electronic signatures", "exception from st. 4", NOBODY], refs=["čl. 13 st. 4", EDOC])
    w("14-1", DE, "medical documentation (medicinska dokumentacija)", "consists of", ["basic medical documentation", "records", "auxiliary means of keeping records", "forms"], refs=["čl. 15", "čl. 29"])
    a("14-2", DE, "medical documentation of st. 1", "is a forensic medical document (sudsko-medicinski dokument)", refs="čl. 14 st. 1")
    w("15-1", DE, "basic medical documentation (osnovna medicinska dokumentacija)", "is", ["the health file (zdravstveni karton)", "the history of hospital treatment and care", "the temperature, therapy and diet sheet", "the anaesthesia sheet", "the discharge letter", "the newborn sheet", "the patient's clinical pathway sheet"],
      refs=["čl. 18", "čl. 19", "čl. 20", "čl. 21", "čl. 22", "čl. 23", "čl. 24"])
    w("15-2", DE, "records (evidencije)", "are", ["the register book (matična knjiga)", "the protocol", "the books of record (knjige evidencije)"], refs=["čl. 25", "čl. 26", "čl. 27"])
    w("15-3", DE, "auxiliary means of keeping records", "are", ["daily records", "current records", "the record of appointments"], refs="čl. 28")
    enter = [NOBODY, "depending on the kind of documentation", "a minimum (najmanje)"]
    n.each("16", [(OB, STAFF, f"enter in the basic medical documentation data on {x}", enter) for x in (
        "the patient: 1. surname, name, surname and name of one parent, adoptive parent or guardian, sex, day, month, year and place of birth, unique identification number, marital status, address and place of permanent or temporary residence; 2. insurance; 3. identification number of the insured person; 4. medical data; 5. personal medical history; 6. family medical history; 7. disability and incapacity; 8. risk factors; 9. social data; 10. occupation and education; 11. contact data",
        "the patient's health and the health services: 1. date of the visit; 2. reason for the visit; 3. personal history and objective finding; 4. social and family history; 5. diagnoses and prognoses; 6. therapy and services provided; 7. planned services; 8. referral to specialist examinations; 9. referral to hospital treatment; 10. referral to commissions; 11. medical documents and certificates issued; 12. medicines; 13. medical devices issued; 14. implanted medical material; 15. significant medical information; 16. the patient's consent to the proposed service",
        "health care and information on the patient's condition and movement, such as: 1. findings; 2. referrals; 3. statements; 4. opinions; 5. dates; 6. cause of death; 7. identification of the doctor of medicine")])
    a("17-1", CO, STAFF, "keep the medical documentation and enter data in it", "within their activity they do health care work under the regulations on health care and health activities, including pharmacy", refs=[ZZZ, PHARM])
    a("17-2", OB, "responsible health worker and health associate", "confirm by signature the statements and results of examinations, other health services or medical measures entered in the basic medical documentation and records")
    a("17-3", DE, "health worker, health associate and other responsible natural person who enters or processes the data", "is responsible for the accuracy and completeness of the data entered in the basic medical documentation and records and for their being kept in time")
    a("18-1", OB, "health care institution (primary level)", "keep a health file for every patient to whom health care is provided, by areas of health care", "except for transient patients (prolazni pacijenti)")
    w("18-2", OB, "health care institution (primary level)", "keep the health file by the areas", ["family medicine", "health care of children", "compulsory immunisation", "health care of women", "dental health care"], NOBODY)
    a("18-3", DE, "health file", "also contains the insert of health nursing (uložak zdravstvene njege)")
    a("18-4", CO, "health worker (doctor of medicine, specialist in family medicine, or other responsible specialist doctor of the area)", "keep the health file")
    a("18-5", OB, "health care institution (primary level)", "keep the file of compulsory immunisation under the regulations on the protection of the population from infectious diseases and the annual programme on the elimination and eradication of infectious diseases", NOBODY, refs=INFECT)
    a("18-6", CO, "health worker (graduate nurse of health nursing, graduate physiotherapist or occupational therapist)", "keep the insert of health nursing", refs="čl. 18 st. 3")
    a("18-7", OB, "health worker (doctor of medicine of the family medicine team or other responsible doctor of medicine or dentistry of the area)", "open the health file by areas of st. 2", ["at the patient's first visit", NOBODY], refs="čl. 18 st. 2")
    a("18-8", PE, GP, "allow another health worker to look into the health file by giving an authorisation", "the authorisation relates to diagnosis and treatment, referral to a consultative examination, hospital health care, assessment of capacity, including the prescribing of medicines issued on prescription")
    a("18-9", PE, "health worker (doctor of medicine providing services to an ill or injured person in urgent prehospital care)", "look into the health file without the prior consent of the doctor of the family medicine team or other responsible specialist", "exception from st. 8", refs="čl. 18 st. 8")
    a("18-10", OB, HCI, "deliver the health file or a transcript of its data officially to the newly chosen family medicine team or to the institution where the patient uses health care", ["change of the family medicine team or of the institution", "the provision does not say who delivers ('obavezno se službeno dostavlja')"], refs="čl. 18 st. 1")
    a("18-11", DE, "health file of st. 1", "follows every patient for the whole life", refs="čl. 18 st. 1")
    a("19-1", OB, HCI, "keep a history of hospital treatment and care", "for a person in hospital treatment or care, treatment in a day hospital, delivery or rehabilitation")
    a("19-2", OB, HCI, "record in the history of hospital treatment and care data on the illness or condition, its beginning and cause, the manner, duration and outcome of the treatment, the nursing provided and the services done", ["a minimum (najmanje)", NOBODY])
    a("20", OB, HOSP, "keep a temperature, therapy and diet sheet", "for patients in hospital treatment, delivery or rehabilitation")
    a("21", OB, HCI, "keep an anaesthesia sheet", ["for a patient whose anaesthesia is determined by an anaesthesiologist", NOBODY])
    a("22-1", OB, "health care institution (hospital and day hospital)", "keep a discharge letter and issue it at the patient's discharge", "for a patient who was there for treatment, delivery or rehabilitation")
    w("22-2", OB, "health care institution (hospital and day hospital)", "record in the discharge letter", ["the patient's condition on admission and discharge", "a description of the course of treatment", "the discharge diagnoses", "all procedures and therapies applied", "recommendations for further treatment, nursing and rehabilitation"], ["a minimum (najmanje)", NOBODY], refs="čl. 22 st. 1")
    a("23-1", OB, "health care institution (where the delivery was done)", "keep a newborn sheet and issue it at the newborn's discharge")
    a("23-2", OB, "health care institution (where the delivery was done)", "issue one copy of the newborn sheet to the parent, guardian or legal representative, or to a member of the close family", "at the newborn's discharge", {"count": 1}, "čl. 23 st. 1")
    a("24-1", OB, HCI, "keep the patient's clinical pathway sheet", "the institution follows the course of the patient's treatment")
    a("24-2", OB, HCI, "keep the clinical pathway sheet in line with the clinical guides for the area of health care", NOBODY, refs=["čl. 24 st. 1", ZZZ], quote="Листа из става 1. овог члана води се у складу са клиничким водичима")
    a("24-2", CO, MIN, "establish the area of health care for which the clinical guides apply", ["under the regulations on health care", "as printed 'клиничким водичима за одређену области здравствене заштите, коју утврђује министар': 'коју' refers to the area; the guides may be meant"], refs=ZZZ)
    a("25", OB, "health care institution (providing hospital care or continuous nursing in stationary conditions)", "keep a register book (matična knjiga)", "for patients in hospital treatment, treatment in a day hospital, delivery, rehabilitation or continuous nursing")
    w("26", OB, UNITS, "keep a protocol", ["for transient patients", "for interventions: injections, dressing, minor surgery", "for prehospital urgent care of ill and injured persons", "for specialist consultative examinations", "for diagnostic tests and imaging: laboratory diagnostics and diagnostic imaging", "for hospital health care", "for nursing",
      "for anaesthesia", "for operated patients", "for home visits", "for examinations of persons for the issue of certificates", "in collecting, receiving and processing blood", "for deliveries", "for the deceased", "for terminations of pregnancy", "for transplantation of human organs, tissues and cells", "in biomedically assisted reproduction",
      "for recording adverse reactions to medicines and medical devices", "for screening", "for clinical pathology", "for autopsy", "for biopsy (pathohistological finding)", "in other areas where the results of medical work are not recorded in the health file"],
      "in providing health services and undertaking interventions and measures", refs=["regulations on transplantation", "regulations on biomedically assisted reproduction"])
    w("27-1", OB, UNITS, "keep a book of record on", ["persons ill with infectious diseases", "persons ill with diseases of greater public health importance", "persons injured at work", "persons ill with occupational diseases", "persons in jobs with increased risk", "the collection and processing of blood, the number of donors of blood and components and of donations", "trade in narcotic drugs",
      "trade in psychotropic substances", "users of narcotic drugs", "trade in and consumption of medicines", "the making of galenic and magistral preparations", "trade in and consumption of medical devices", "control of sterilisation", "adverse events", "infections connected with the provision of health services",
      "the use of physical restraint of persons with mental disorders", "injuries of persons deprived of liberty", "the order of providing services, or waiting lists"],
      ["in establishing certain illnesses or conditions and in providing, organising and securing health services", NOBODY], refs=[MENTAL, "misdemeanour and criminal regulations"])
    a("27-2", CO, MIN, "decide that other records in health care are kept", "in particular where an emergency situation, a state of emergency or a serious cross-border threat to health is proclaimed, or obligations under international conventions or agreements require it")
    w("28-1", OB, UNITS, "keep the auxiliary means of records", ["the daily record of visits: all visits of one day, first and repeated", "the daily record of the movement of patients in hospital treatment and in a day hospital: all patients in treatment, delivery or rehabilitation", "the current record of established illnesses and conditions: all final diagnoses made in one day", "the record of appointments for examinations, diagnostic, therapeutic and rehabilitation procedures that cannot be provided without delay"],
      ["periodic collective reports are made from items 1 to 3", NOBODY])
    a("28-2", OB, UNITS, "make the daily and current records from the data of the basic medical documentation", NOBODY, refs="čl. 28 st. 1")
    w("29-1", OB, UNITS, "use the forms", ["prescription (recept)", "referral to a specialist consultative examination", "referral to a laboratory or other diagnostic examination", "internal referral", "referral to hospital treatment", "laboratory finding", "referral to a commission", "order for prescribing a medical device", "finding and opinion", "certificate (uvjerenje)", "report on an examination done", "report on the assessment of capacity", "report on temporary incapacity for work", "confirmations (potvrde)"],
      ["in the health care system", NOBODY], refs="regulations on labour")
    a("29-2", CO, MIN, "adopt the rulebook prescribing the content and keeping of the documentation of čl. 18 to 29", "except the prescription (st. 3)", refs=[*(f"čl. {i}" for i in range(18, 30)), "čl. 29 st. 3"])
    a("29-3", DE, "content and appearance of the prescription", "are prescribed under the regulations on pharmacy", "exception from st. 2", refs=["čl. 29 st. 2", "čl. 29 st. 1 tač. 1", PHARM])
    w("30-1", OB, HCI, "keep basic documentation on its resources", ["the file of the institution", "the file of the employee", "the file of equipment", "the file of the building and space", "the file of the medical device and medicine", "the file of information and communication technologies"])
    a("30-2", DE, "head of health care institution (rukovodilac)", "is responsible for the accuracy of the data of st. 1", refs="čl. 30 st. 1")
    a("30-3", CO, MIN, "adopt the Rulebook on the records of the resources of the health care institution")
    a("30-4", DE, "rulebook of st. 3", "prescribes the content and keeping of the documentation of st. 1", refs=["čl. 30 st. 3", "čl. 30 st. 1"])


def reports(n):
    a, w = n.add, n.whole
    a("31", DE, "report (izvještaj)", "contains data or information on established illnesses or conditions and measures taken in health care, and other data and information needed for the functioning of the health care system")
    w("32-1", OB, UNITS, "make an individual report on", ["a patient in hospital treatment, a woman in childbirth and a patient in rehabilitation", "a patient in continuous nursing in stationary conditions", "a person with a malignant tumour", "a person with diabetes", "a person with chronic renal insufficiency, including dialysis", "a person with acute coronary syndrome", "a person with an addiction",
      "a person with cerebrovascular disease", "a person with disability", "a person with a rare disease", "a person with injuries and trauma", "a person injured at work", "a person with an occupational disease", "the notification of a delivery", "a termination of pregnancy", "a deceased person", "a person with an infectious disease", "a person who died of an infectious disease", "a person with tuberculosis",
      "a person with HIV/AIDS", "a person who had a transplantation of organs, tissues or cells", "a suspicion of neglect and abuse of children", "a suspicion of domestic violence", "the use of measures of physical restraint of persons with mental disorders", "a hospital infection", "an epidemic of an infectious disease", "an adverse event after immunisation", "the costs of providing health services",
      "health workers, health associates and other employees", "equipment", "information and communication technologies", "biomedically assisted reproduction", "an adverse event", "other illnesses or conditions, if found to be of importance for the health of the population"], NOBODY)
    a("32-2", OB, UNITS, "submit an individual report", ["when a certain condition is noticed, when a change arises and when the reported condition ends", NOBODY])
    w("33-1", OB, UNITS, "make and deliver a collective report on", ["organisational structure, staff, medical equipment and other resources", "work and established illnesses, conditions and injuries in primary health care in all activities except pharmacy", "the same in specialist consultative care", "the same in hospital care", "the same in dental care", "systematic, preventive and periodic examinations of citizens",
      "compulsory and recommended immunisation", "nursing", "the status of breastfeeding", "autopsies done", "work and established illnesses, conditions and injuries in occupational and sports medicine", "systematic examinations of preschool and school children", "preventive examinations of women", "work and established conditions and illnesses in mental health protection", "work and established conditions in physical rehabilitation",
      "the work of the multidisciplinary centre for health promotion and disease prevention", "the work and services of prehospital urgent care", "the work and results of the institute for transfusion medicine", "the work of dialysis centres", "the work of laboratories", "trade in and consumption of medicines", "trade in and consumption of medical devices", "the safety of dialysis water",
      "the services of diagnostic units, including radiology", "temporary incapacity for work", "occupational diseases", "injuries at work", "poisonings", "the whole funds gained and spent for compulsory health insurance, with the account of funds by purpose", "adverse events", "cases used to calculate the indicators of quality and safety of health care", "indicators of the financial success of the public health care institution",
      "consumption and costs of health care needed for the health account", "other matters the Ministry finds important for the health care system"], ["by the method set in bylaws", NOBODY], refs="čl. 33 st. 2")
    a("33-1-t34", CO, MOH, "determine that other collective reports are of importance for the health care system of the Republic")
    a("33-2", CO, MIN, "adopt the Rulebook on the content, form, making and delivery procedures of reports")
    a("34-1", OB, UNITS, "prepare reports on the basis of the original data they keep in the health documentation and records", refs="čl. 10 tač. 3")
    a("34-2", OB, UNITS, "deliver the report in electronic and/or written form", NOBODY)
    a("34-3", DE, "health worker, health associate and other natural person who prepared the report", "is responsible for the accuracy and completeness of the data and information in it")
    a("35-1", OB, UNITS, "deliver the individual reports of čl. 32 to the Institute of Public Health", ["at the latest by the tenth of the month for the previous month", "except under st. 2, 3 and 4"], {"day_of_month": 10}, ["čl. 32", "čl. 35 st. 2", "čl. 35 st. 3", "čl. 35 st. 4"])
    a("35-2", OB, UNITS, f"deliver the individual reports on injuries at work and occupational diseases to the {ZMR}", ["exception from st. 1", NOBODY], refs=["čl. 35 st. 1", "čl. 32 st. 1 tač. 12", "čl. 32 st. 1 tač. 13"])
    a("35-3", OB, UNITS, f"deliver the individual report on an adverse event to the {AGENCY}", ["exception from st. 1", NOBODY], refs=["čl. 35 st. 1", "čl. 32 st. 1 tač. 33"])
    ex = ["exception from st. 1", NOBODY]
    change = {"deadline_days": 10, "deadline_from": "the change"}
    n.each("35-4", [
        (OB, UNITS, "deliver the individual report on persons ill with infectious diseases", ["at once after the illness is recorded (odmah po evidentiranju)", *ex], {"deadline_from": "recording of the illness"}, ["čl. 35 st. 1", "čl. 32 st. 1 tač. 17"]),
        (OB, UNITS, "deliver the individual report on employed health workers, health associates and other employees", ["at the latest ten days from the change", *ex], change, ["čl. 35 st. 1", "čl. 32 st. 1 tač. 29"]),
        (OB, UNITS, "deliver the individual report on equipment", ["at the latest ten days from the change", *ex], change, ["čl. 35 st. 1", "čl. 32 st. 1 tač. 30"]),
        (OB, UNITS, "deliver the individual report on persons ill with diseases of greater public health importance", ["within ten days of establishing the illness or confirming the diagnosis", *ex], {"deadline_days": 10, "deadline_from": "establishing of the illness or confirmation of the diagnosis"}, "čl. 35 st. 1")])
    a("35-5", OB, UNITS, "deliver the collective reports of čl. 33 to the Institute of Public Health every half-year", ["at the latest by the 15th of the month for the previous period", "except under st. 6, 7 and 8"], {"day_of_month": 15, "period_months": 6}, ["čl. 33", "čl. 35 st. 6", "čl. 35 st. 7", "čl. 35 st. 8"])
    asp = "reference as printed: 'став 4.' (the collective reports are in st. 5, which is presumably meant)"
    month = {"day_of_month": 15, "period_months": 1}
    a("35-6", OB, UNITS, f"deliver the collective reports on adverse events and on the cases for the quality and safety indicators to the {AGENCY} monthly", ["at the latest by the 15th of the month for the previous period", asp, NOBODY], month, ["čl. 35 st. 4", "čl. 33 st. 1 tač. 30", "čl. 33 st. 1 tač. 31"])
    a("35-7", OB, "health care institution (public)", "deliver the report on the indicators of financial success to the Ministry monthly", ["at the latest by the 15th of the month for the previous period", asp, NOBODY], month, ["čl. 35 st. 4", "čl. 33 st. 1 tač. 32"])
    a("35-8", OB, UNITS, "deliver the report on trade in and consumption of medicines under the law and the regulations on pharmacy", [asp, NOBODY], refs=["čl. 35 st. 4", "čl. 33 st. 1 tač. 21", PHARM])


def registers(n):
    a, w = n.add, n.whole
    w("36-1", DE, "registers of persons ill with diseases of greater public health importance, registers of importance for the health system and registers of resources", "are kept in the health system of the Republic in order to", ["follow and study the health of citizens", "follow and constantly improve the quality and safety of health care", "plan the financing of health care", "plan and programme health care",
      "follow and assess the carrying out of health care plans and programmes", "do statistical and scientific research", "inform the public", "perform international obligations in health", "develop the health care system"])
    ill = ["malignant tumours", "diabetes", "addictions", "acute coronary syndrome", "rare diseases", "tuberculosis", "HIV/AIDS", "haemophilia", "chronic renal insufficiency, including dialysis", "mental illnesses", "occupational disease", "injury at work", "congenital anomalies", "cystic fibrosis", "cerebral palsy"]
    w("36-2", DE, "registers of persons ill with diseases of greater public health importance", "are kept for persons with", ill, "the keepers are in st. 6 (items 1 to 10) and st. 8 (items 11 and 12); none is named for items 13 to 15", refs=["čl. 36 st. 1", "čl. 36 st. 6", "čl. 36 st. 8"])
    w("36-3", DE, "registers of importance for the health system of the Republic", "are kept for persons", ["who are donors and recipients of human organs", "who are donors and recipients of human tissues and/or cells", "who oppose the donation of human organs, tissues and/or cells", "who are donors and recipients of embryos, reproductive tissues and cells in biomedically assisted reproduction", "who are voluntary donors of blood and bone marrow",
      "exposed at the workplace to physical, chemical and biological harm"], refs=["čl. 36 st. 1", "čl. 36 st. 8", "čl. 36 st. 9"])
    w("36-4", DE, "registers of resources", "are kept for", ["health care institutions", "health workers, health associates and other employees in the health system", "medical equipment in public health care institutions without which a certain service cannot be provided", "workplaces with increased risk to health", "code lists of importance for the functioning of the integrated health information system"],
      refs=["čl. 36 st. 1", "čl. 36 st. 5", "čl. 36 st. 6", "čl. 36 st. 7", "čl. 36 st. 8"])
    a("36-5", CO, MOH, "keep the register of health care institutions", refs="čl. 36 st. 4 tač. 1")
    a("36-6", CO, IPH, "keep the registers of persons with the diseases of st. 2 items 1 to 10, of health workers, health associates and other employees, and of medical equipment in public institutions", refs=[*(f"čl. 36 st. 2 tač. {i}" for i in range(1, 11)), "čl. 36 st. 4 tač. 2", "čl. 36 st. 4 tač. 3"])
    a("36-7", CO, FUND, "keep the register of code lists of importance for IZIS", refs="čl. 36 st. 4 tač. 5")
    a("36-8", CO, ZMR, "keep the registers of persons with an occupational disease, of persons injured at work, of persons exposed to harm at the workplace, and of workplaces with increased risk", refs=["čl. 36 st. 2 tač. 11", "čl. 36 st. 2 tač. 12", "čl. 36 st. 3 tač. 6", "čl. 36 st. 4 tač. 4"])
    a("36-9", DE, "keeping of the registers of st. 3 items 1 to 5", "is governed by the regulations on transplantation of organs, tissues and cells, biomedically assisted reproduction and transfusion", refs=[*(f"čl. 36 st. 3 tač. {i}" for i in range(1, 6)), "regulations on transplantation", "regulations on biomedically assisted reproduction", "regulations on transfusion"])
    a("36-10", DE, "source of data for the registers of the health system", "is individual and collective reports", refs=["čl. 32", "čl. 33"])
    a("36-11", CO, MIN, "prescribe the keeping of additional registers", ["on the proposal of the Institute of Public Health", "for the purposes of st. 1"], refs="čl. 36 st. 1")
    a("37", OB, UNITS, "keep records and deliver the reports of čl. 33 to the Institute of Public Health and to other institutions under the regulations on statistics, as a reporting unit (izvještajna jedinica)", "within the prescribed time limits", refs=["čl. 33", "čl. 35", STAT])


def izis(n):
    a, w = n.add, n.whole
    IZIS = "integrated health information system (IZIS)"
    a("38", DE, IZIS, "is organised and developed under the regulations on health care and health insurance", refs=[ZZZ, ZZO])
    a("39-1", DE, IZIS, "secures that health data and information are available to health care institutions and the institutions of the health sector", "in line with their competences, rights, roles and responsibilities")
    a("39-2", PE, "institutions of the health system and public health care institutions", "use IZIS", "in line with their competences, rights, roles and responsibilities in the health system of the Republic")
    a("39-3", DE, IZIS, "enables the electronic health file, electronic medical summary, electronic prescription, electronic referral, electronic appointments, electronic waiting lists, electronic reminder, and electronic communication with laboratory and radiological information systems")
    a("39-4", DE, IZIS, "enables the exchange and use of individual and collective reports", refs=["čl. 32", "čl. 33"])
    a("39-5", CO, BOARD, "adopt the Rulebook on the architecture and manner of work of IZIS", "with the minister's consent")
    a("39-6", DE, "rulebook of st. 5", "prescribes the architecture and structure of IZIS, access and use, delegation and allotment of authorisations, nomenclatures, code lists, protocols of data exchange, definitions of data, mechanisms of data protection, terminological, communication and security standards, and the allotment of a unique identifier in health", refs="čl. 39 st. 5")
    gaz = "in the Službeni glasnik Republike Srpske"
    a("39-7", OB, BOARD, f"publish the rulebook of st. 5 {gaz}", NOBODY, refs="čl. 39 st. 5")
    a("40-1", DE, "medical documentation, records, auxiliary means, forms and reports", "are the basis for the functioning of IZIS")
    a("40-2", OB, FUND, "form an electronic medical summary for every citizen of the Republic for whom basic medical documentation is opened or kept", f"{NOBODY}; IZIS is developed by the Fund's services (čl. 41 st. 3)", refs="čl. 41 st. 3")
    a("40-3", DE, "electronic medical summary", "is kept in IZIS")
    a("41-1", DE, "registers and code lists for the functioning of IZIS", "are formed and uniformly applied; their maintenance and updating rest on mechanisms and principles that secure accuracy and consistency of the data")
    w("41-2", DE, "unique registers and code lists formed in IZIS", "are", ["the register of users of health care", "the register of health care institutions", "the register of health workers, health associates and other employees in institutions", "the register of family medicine, gynaecology and paediatrics teams", "the register of persons ill with diseases of greater social and medical importance", "the register of contribution payers", "the register of doctors of medicine",
      "the register of activities in health", "the register of health services and procedures", "the register of health devices and apparatus", "the register of medicines and medical devices", "the code list of diagnoses under the International Classification of Diseases, tenth edition", "the code list of diagnosis-related groups", "the code list of the grounds of health insurance", "the code list of projects in health"], refs="čl. 41 st. 1")
    a("41-3", OB, FUND, "develop and put into use the basic services that enable the forming and updating of the registers and code lists of st. 2", ["in cooperation with the health care institution and other legal person", "with prior check and confirmation when they are formed"], refs="čl. 41 st. 2")
    a("41-4", CO, BOARD, "adopt the Rulebook on the unique registers in IZIS", "with the minister's consent")
    a("41-5", DE, "rulebook of st. 4", "prescribes the content, form, keeping, organisation and method of work of the unique registers", refs="čl. 41 st. 4")
    a("41-6", OB, BOARD, f"publish the rulebook of st. 4 {gaz}", NOBODY, refs="čl. 41 st. 4")
    own = "they use their own information system"
    a("42-1", OB, UNITS, "adapt their information system so that it enables automatic electronic exchange of data and reports with IZIS, and secure interoperability", own)
    a("42-2", OB, UNITS, "deliver to IZIS the data needed for the electronic medical summary", own, refs="čl. 40")
    a("42-3", CO, BOARD, "adopt the Rulebook on the manner of access to and exchange of data with IZIS", "with the minister's consent")
    a("42-4", DE, "rulebook of st. 3", "prescribes the conditions of data exchange, the sets of data and their format, the manner of communication, security measures and other conditions of the electronic exchange", refs="čl. 42 st. 3")
    a("42-5", OB, BOARD, f"publish the rulebook of st. 3 {gaz}", NOBODY, refs="čl. 42 st. 3")


def data(n):
    a = n.add
    a("43-1", OB, UNITS, "apply uniform methodological principles and standards (definitions, nomenclatures, classifications, code lists) and procedures for keeping health documentation and records and for making and delivering reports", ["to secure a uniform system of keeping them", NOBODY])
    a("43-2", CO, MIN, "adopt the rulebook prescribing the methodological principles, standards and procedures of st. 1", "on the proposal of the Institute of Public Health", refs="čl. 43 st. 1")
    a("44-1", OB, UNITS, "store medical documentation and records in written, electronic or other form, so that their usable value is preserved", "depending on the kind of documentation and records")
    a("44-2", OB, UNITS, "deal with the health documentation and records under the regulations on archives", "after the health care activity ends or the entity is deleted from the register of the competent body", refs=ARCH)
    n.each("45-1", [(OB, UNITS, f"store {what} {years} years {start}", (), {"retention_years_min": years, "deadline_from": since}, [f"čl. {i}" for i in refs]) for what, years, start, since, refs in (
        ("the medical documentation of čl. 18 to 24", 10, "after the person's death", "death of the person", range(18, 25)),
        ("the medical documentation of čl. 25, 26 and 27 (register book, protocol, books of record)", 10, "from the last entry of data", "last entry of data", (25, 26, 27)),
        ("the auxiliary means of čl. 28", 5, "from the last entry of data", "last entry of data", (28,)),
        ("the forms of čl. 29", 5, "from the date they are made", "date the form is made", (29,)))])
    a("45-2", OB, FUND, "store the data processed in IZIS for the time limits of this Law", NOBODY, refs="čl. 45 st. 1")
    a("45-3", OB, UNITS, "store the health documentation and records for the time limits of this Law and of the regulations on the keeping of archival material", refs=["čl. 45 st. 1", ARCH])
    a("46-1", OB, f"{UNITS}; {FUND}; institutions competent for health statistics research", "keep, collect and process data from medical documentation and records, health insurance documentation and the system of statistical research in health under the regulations on the protection of personal data", NOBODY, refs=DATA)
    a("46-2", OB, f"{FUND}; {UNITS}; {STAFF}", "guard the medical documentation and records from unauthorised access, inspection, copying and abuse", ["they keep medical documentation and records under this Law and its bylaws", "whatever the form in which the data are stored"])
    a("46-3", OB, f"{FUND}; {UNITS}", "set up and maintain a security system with measures securing the data they hold or process", "in line with this Law and the regulations on the protection of personal data", refs=DATA)
    a("47-1", DE, "data from the patient's medical documentation and individual reports, and data processed and kept in records and registers", "are secret")
    a("47-2", OB, "health worker, health associate and other person employed in a health care institution", "keep the data, information and documentation of st. 1 as a professional secret", ["in line with the regulations on health care", "except under st. 3"], refs=["čl. 47 st. 1", "čl. 47 st. 3", ZZZ])
    a("47-3", PE, "health worker, health associate and other person employed in a health care institution", "be released from keeping the professional secret", ["exception from st. 2", "in line with criminal regulations and the regulations on misdemeanours, inspections and protection from domestic violence"], refs=["čl. 47 st. 2", INSPECT, "regulations on protection from domestic violence"])
    a("48-1", PE, f"{IPH}; {FUND}", "collect other data too on the health care of the population and on health insurance", ["for epidemiological and other population health research", "in line with this Law"])
    a("48-2", OB, UNITS, "deliver other requested data besides those from the records set by this Law", ["in the case of st. 1", "on the request of the Institute and the Fund, or of the institutions competent for health statistics research", "in line with the regulations on statistics, scientific research and technological development"], refs=["čl. 48 st. 1", STAT])
    who = f"{UNITS}; institutions competent for health statistics research"
    a("49-1", OB, who, "deliver to the Ministry data from the medical documentation, records and reports set by this Law", "on the Ministry's request")
    a("49-2", PR, who, "deliver to the Ministry personal data of citizens with the data of st. 1", "except under st. 3", refs=["čl. 49 st. 1", "čl. 49 st. 3"])
    a("49-3", PE, who, "deliver to the Ministry data with the personal data of the individual", ["exception from st. 2", "the purpose for which the data are asked cannot be reached with anonymised data"], refs=["čl. 49 st. 1", "čl. 49 st. 2"])


def supervision(n):
    a = n.add
    a("50-1", CO, MOH, "carry out administrative supervision over the application of this Law and the regulations under it")
    a("50-2", CO, INSP, "carry out inspection supervision over the carrying out of this Law and the regulations under it")
    a("50-3", CO, INSP, "examine the medical documentation, records and reports prescribed by this Law", ["besides the powers of the law on inspections", "taking account of the secrecy of data"], refs=INSPECT)
    n.each("51", [(CO, INSP, x, ["in inspection supervision", "besides the powers of the regulations on inspections"], None, r) for x, r in (
        ("order the keeping of medical documentation and records in line with this Law and its bylaws", INSPECT), ("order the storage of medical documentation and records for the prescribed time limits", ["čl. 45", INSPECT]),
        ("order the delivery of reports to the competent institutions in the prescribed form, content and time limits", ["čl. 35", INSPECT]), ("forbid the entry of data in medical documentation and records in an unlawful way", INSPECT),
        ("forbid the entry of data in medical documentation and records to persons not authorised to keep them", ["čl. 17 st. 1", INSPECT]), ("order the protection of the privacy and confidentiality of the identity data of users of health care", ["čl. 47", INSPECT]),
        ("order the protection of medical documentation and records from unauthorised access, inspection, copying and abuse", ["čl. 46 st. 2", INSPECT]), ("order the integration of the information system into IZIS", ["čl. 42 st. 1", INSPECT]),
        ("order the putting into function of information infrastructure to secure adequate transfer of data for vital applications and services of the health system", INSPECT), ("order other measures in line with this Law and forbid actions contrary to it and its bylaws", INSPECT))])


def fines(n):
    big = {"fine_min_km": 3000, "fine_max_km": 30000}
    rows = [("not keep health documentation and records in the prescribed manner and by the prescribed procedure", "čl. 12"),
            ("store health documentation and records in an electronic form not in line with the regulations on electronic documents and signatures, or not store them in paper form", "čl. 13 st. 4", "the paper form is required by čl. 13 st. 5, which the item does not cite"),
            ("keep health documentation and enter data of a person for which it is not authorised", "čl. 17 st. 1"), ("not deliver the health file to the other institution where the patient registered", "čl. 18 st. 10"),
            ("not keep medical documentation with the prescribed content in the prescribed manner", [f"čl. {i}" for i in range(18, 25)]), ("not keep records with the prescribed content in the prescribed manner", ["čl. 25", "čl. 26", "čl. 27", "čl. 28"]),
            ("issue a wrongly filled-in form", "čl. 29"), ("not keep basic documentation on the resources in the institution", "čl. 30"),
            ("not make and deliver an individual report with the prescribed content and form, or not report a condition, its change or its end", "čl. 32"), ("not make and deliver a collective report with the prescribed content and form", "čl. 33 st. 1"),
            ("not prepare the report from the original data in the health documentation and records", "čl. 34 st. 1"), ("deliver incomplete or inaccurate reports", "čl. 34 st. 3"), ("not deliver the report within the prescribed time limits", "čl. 35"),
            ("not keep the register of persons ill with diseases of greater public health importance, the registers of importance for the health system and the registers of resources", ["čl. 36 st. 2", "čl. 36 st. 3", "čl. 36 st. 4"]),
            ("not keep records and not deliver individual and collective reports under the reporting duties in statistical research", "čl. 37 st. 1", "reference as printed: 'члан 37. став 1' (čl. 37 has one unnumbered paragraph)"),
            ("not keep and deliver the records on health insurance", "čl. 37"), ("not adapt the information system so as to secure automatic electronic exchange of data with IZIS", "čl. 42 st. 1"), ("not deliver the data needed for the electronic medical summary", "čl. 42 st. 2"),
            ("not apply the methodological principles, standards and procedures for keeping documentation and records and making and delivering reports", "čl. 43 st. 1"), ("not store medical documentation and records in written, electronic or other form in a manner that preserves their usable value", "čl. 44 st. 1"),
            ("not hand over the health documentation and records for storage to the competent institution or archive after the activity ends or the entity is deleted from the register", "čl. 44 st. 2"), ("not store medical documentation for the time limits of this Law", "čl. 45"),
            ("not protect medical documentation and records from unauthorised access, inspection, copying and abuse, whatever the form", "čl. 46 st. 2"), ("not set up and maintain the measures of the data security system", "čl. 46 st. 3"),
            ("not deliver in time and with the prescribed content the data needed for epidemiological and other population research", "čl. 48 st. 2"), ("not deliver in time and with the prescribed content the necessary data to the Ministry", "čl. 49 st. 1")]
    n.each("52-1", [(PR, UNITS, r[0], ["misdemeanour", *r[2:]], big, r[1]) for r in rows])
    n.add("52-2", PR, "responsible person (in the legal person)", "commit a misdemeanour of st. 1 items 1 to 26 (all items)", "misdemeanour", {"fine_min_km": 500, "fine_max_km": 5000}, [f"čl. 52 st. 1 tač. {i}" for i in range(1, 27)])
    third = [1, 2, 4, 5, 6, 8, 9, 12, 16, 18, 19, 20, 22, 23, 24, 25, 26]
    n.add("52-3", PR, STAFF, "commit a misdemeanour of st. 1 items 1, 2, 4, 5, 6, 8, 9, 12, 16, 18, 19, 20, 22, 23, 24, 25 and 26", "misdemeanour", {"fine_min_km": 150, "fine_max_km": 1500}, [f"čl. 52 st. 1 tač. {i}" for i in third])


def final(n):
    a = n.add
    by = "entry into force of the rulebooks adopted under this Law"
    a("53", OB, "health care institutions and legal persons whose activity requires health documentation, records and reports under this Law", "align their organisation and business with this Law and the regulations under it", f"within one year of the {by}", {"deadline_years": 1, "deadline_from": by})
    a("54", OB, UNITS, "secure the exchange of health data through IZIS", ["they use their own information system", f"within one year of the {by}"], {"deadline_years": 1, "deadline_from": by}, "čl. 42")
    two, one = (({"deadline_years": y, "deadline_from": IN_FORCE}) for y in (2, 1))
    n.each("55-1", [(CO, MIN, f"adopt the rulebook on {x}", [f"within two years of the {IN_FORCE}", *c], two, r) for x, r, c in (
        ("the content, form and keeping of the basic medical documentation and records", "čl. 29 st. 4", ["reference as printed: 'члан 29. став 4' (čl. 29 has three paragraphs; the rulebook is in st. 2)"]), ("the records of the resources of the health care institution", "čl. 30 st. 4", []),
        ("the content, form, making and delivery procedures of reports", "čl. 33 st. 2", []), ("the methodological principles and standards, procedures for keeping documentation and records, and making and delivering reports", "čl. 43 st. 2", []))])
    n.each("55-2", [(CO, BOARD, f"adopt the rulebook on {x}", f"within one year of the {IN_FORCE}", one, r) for x, r in (
        ("the architecture and work of IZIS", "čl. 39 st. 6"), ("the unique registers in IZIS", "čl. 41 st. 5"), ("the manner of access to and exchange of data with IZIS", "čl. 42 st. 3"))])
    a("56", DE, "bylaws adopted under the earlier law", "apply until the bylaws of čl. 55 are adopted", refs=["čl. 55", "Zakon o evidencijama i statističkim istraživanjima u oblasti zdravstvene zaštite (53/07)"])
    a("57", DE, "Zakon o evidencijama i statističkim istraživanjima u oblasti zdravstvene zaštite (53/07)", "ceases to apply on the entry into force of this Law")
    a("58", DE, "this Law", "enters into force on the eighth day after publication in the Službeni glasnik Republike Srpske", "published on 16. 6. 2022, in force on 24. 6. 2022")


if __name__ == "__main__":
    law = Law()
    for part in (general, documentation, reports, registers, izis, data, supervision, fines, final):
        part(law)
    law.write()
