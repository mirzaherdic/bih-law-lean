#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH rulebook on the basic medical documentation, 61/18, 72/22 (MH-2180).

  python3 scripts/corpus/fbih_medical_documentation_norms.py

Written by hand after reading each article and each document of Prilog 1. A quote left out is the whole provision, copied from articles.jsonl.
"""
import json
import re

from fbih_medical_documentation import ROOT, SLUG

OB, DE, PE = "obligation", "definition", "permission"
HCP = "health care provider (zdravstvene ustanove i nosioci privatne prakse)"
HOSP = "health care institution (hospital; bolnička zdravstvena ustanova)"
PRIM = "health care provider (zdravstvena ustanova primarnog nivoa ili privatna praksa)"
NURSE = "health worker (nurse or midwife; izvršioci zdravstvene njege i akušerstva)"
FIPH = "institute of public health (Zavod za javno zdravstvo Federacije BiH)"
LAW = "Zakon o evidencijama u oblasti zdravstva (Službene novine FBiH 37/12; fbih/zakon-o-evidencijama-u-oblasti-zdravstva)"
FROM23 = {"applies_from": "2023-01-01"}
INS22 = "as inserted by 72/22 (in force 17. 9. 2022, applied from 1. 1. 2023)"
FOLDER = ROOT / "corpus" / "fbih" / SLUG


class Norms:
    def __init__(self):
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (FOLDER / "articles.jsonl").open(encoding="utf8"))}
        self.out, self.review, self.count = [], [], {}

    def provision(self, article):
        name, st = re.fullmatch(r"(čl\. \d+)(?: st\. (\d+))?", article).groups()
        return self.text[name][int(st or 1) - 1]

    def add(self, article, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        article = re.sub(r"^(\d+)-(\d+)$", r"čl. \1 st. \2", article)
        article = re.sub(r"^(\d+)$", r"čl. \1", article)
        base = article.replace("čl. ", "cl-").replace(" st. ", "-").lower().replace(" ", "-")
        self.count[base] = self.count.get(base, 0) + 1
        as_list = lambda x: [x] if isinstance(x, str) else list(x)   # noqa: E731
        self.out.append({"id": f"fbih/{SLUG}#{base}" + (f".{self.count[base]}" if self.count[base] > 1 else ""), "article": article, "modality": modality,
                         "addressee": addressee, "action": action, "conditions": as_list(conditions), "values": values or {}, "refs": as_list(refs),
                         "quote": quote or self.provision(article)})

    def covered(self, article, note):
        self.review.append({"provision": article, "status": "covered", "norms": [r["id"] for r in self.out if r["article"] == article],
                            "note": f"Read: {note}", "issue": "MH-2180"})

    def write(self):
        for name, rows in (("norms.jsonl", self.out), ("coverage.jsonl", self.review)):
            (FOLDER / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        print(len(self.out), "norms", len(self.review), "records")


def articles(n):
    a = n.add
    a("1-1", DE, "this Rulebook", "regulates the form and content of the basic medical documentation", refs=LAW + " čl. 42 st. 2")
    a("1-2", DE, "basic medical documentation (osnovna medicinska dokumentacija)", "is the basic source of data for the records and the ground for entering facts in the records set by the law on records in health care and its bylaws",
      "used by health care institutions, private practice, health workers and health associates in giving health care", refs=LAW)
    a("1-3", DE, "data of the medical documentation", "are personal data of the patient and an official secret (službena tajna)")
    a("2-1", OB, "health worker, health associate and other natural person doing health care work under the law", "keep the basic medical documentation and enter the data in it; nobody else may ('isključivo')")
    a("2-2", OB, HCP, "keep the medical documentation in written and electronic form", ["in line with the law on records in health care", "the provision names no body ('vodi se')"], refs=["čl. 2 st. 1", LAW])
    a("3", DE, "keeping of the basic medical documentation", "is part of the professional medical work of health care institutions, private practice and other legal and natural persons doing health care work")
    one = n.provision("čl. 4 st. 1")
    j, k = one.index("\n1) PRIM 1"), one.index("\nk) ")
    a("4-1", DE, "basic medical documentation in health care", "consists of: a) the patient's health file (family medicine; occupational medicine; preschool child; school child; student; woman; dental file; user of a mental health centre); b) compulsory immunisation card; c) protocol of patients; "
      "d) register of persons in a hospital; e) medical history (historija bolesti); f) temperature, therapy and diet chart; g) anaesthesia chart; h) discharge letter; i) clinical pathway list; j) nursing care card", "the list goes on in the norms .2 and .3", refs=LAW + " čl. 42 st. 1", quote=one[:j])
    a("4-1", DE, "nursing care card (karton zdravstvene njege)", "comprises: 1) PRIM 1 nursing form in primary care; 2) PRIM 2 care plan for the chronically ill; 3) PRIM 3 record of an intervention; 4) PRIM 4 book of interventions; 5) S/T 1 nursing history; 6) S/T 2 questionnaire on the risk of a fall; 7) S/T 3 care plan; "
      "8) S/T 4 record of carrying out the plan; 9) S/T 5 report of a pressure ulcer; 10) S/T 6 follow-up of a pressure ulcer; 11) S/T 7 record of intensive care; 12) S/T 8 overview of therapy given; 13) S/T 9 nursing discharge letter; 14) other: PRIM 5 protocol of appointments, S/T 10 notice of a transfer",
      INS22, FROM23, LAW + " čl. 42 st. 1", one[j + 1:k])
    a("4-1", DE, "basic medical documentation in health care", "also consists of: k) card of polyvalent visiting nursing care (PAT 1 to PAT 12: family; nursing history; pregnant woman; woman after childbirth; newborn and infant; preschool child; school child; malignant disease; diabetes; chronic disease; tuberculosis; order for a visit; "
      "13) other: care plan, protocol of planned visits, statement refusing a visit, report and analysis of an incident, recommendation to a centre for social work, status of the local community with the list of participants); l) midwifery care card; m) books: 1) infectious diseases, "
      "2) production, trade and consumption of narcotic drugs, 3) consumption of narcotic drugs in health care institutions, 4) sterilisation", refs=LAW + " čl. 42 st. 1", quote=one[k + 1:])
    n.covered("čl. 4 st. 1", "the three norms name all items a) to m) with their sub-items.")
    a("4-2", DE, "content of the basic medical documentation of st. 1", "is set in Prilog 1, part of this Rulebook", "except the compulsory immunisation card (b) and the books m) 1) and 2)", refs=["čl. 4 st. 1", "Prilog 1"])
    a("4-3", DE, "content of the compulsory immunisation card", "is set by the rulebook on compulsory immunisation", refs=["čl. 4 st. 1", "Pravilnik o načinu provođenja obavezne imunizacije, imunoprofilakse i hemoprofilakse protiv zaraznih bolesti te o licima koja se podvrgavaju toj obavezi (Službene novine FBiH 68/16, 16/17)"])
    a("4-4", DE, "content of the book of infectious diseases", "is set by the rulebook on reporting infectious diseases", refs=["čl. 4 st. 1", "Pravilnik o načinu prijavljivanja zaraznih bolesti (Službene novine FBiH 101/12)"])
    a("4-5", DE, "content of the book on trade in and consumption of narcotic drugs", "is set by the law on pharmacy", refs=["čl. 4 st. 1", "Zakon o apotekarskoj djelatnosti (Službene novine FBiH 40/10; fbih/zakon-o-apotekarskoj-djelatnosti)"])
    a("5", DE, "collection, processing and giving of the personal data in the medical documentation", "are governed by the state law on the protection of personal data", "cited as Službeni glasnik BiH 49/06, 76/11, a law that ended with the application of the law 12/25",
      refs="Zakon o zaštiti ličnih podataka (Službeni glasnik BiH 49/06, 76/11)")
    a("6", PE, "patient", "use the data on themselves in the medical documentation", ["to exercise their rights", "in line with special laws"])
    seven = n.provision("čl. 7")
    a("7", OB, HCP, "keep the medical documentation for 10 years from the last entry of data", ["not the dental file, the health file and the medical history", "the provision names no body ('čuva se')"], {"retention_years": 10, "deadline_from": "last entry of data"},
      LAW + " čl. 64 st. 1", seven[:seven.index(", osim")])
    a("7", OB, HCP, "keep the dental file (stomatološki karton) for good", (), None, LAW + " čl. 64 st. 1", "stomatološkog kartona koji se čuva trajno")
    a("7", OB, HCP, "keep the health file and the medical history for 10 years after the patient's discharge from hospital", (), {"retention_years": 10, "deadline_from": "discharge from hospital"}, LAW + " čl. 64 st. 1",
      seven[seven.index("zdravstvenog kartona i"):])
    a("8", OB, HCP, "keep the medical documentation in written and electronic form in line with the health care regulations and the law on archival material", refs=[LAW + " čl. 64 st. 2",
      "Zakon o arhivskoj građi Federacije Bosne i Hercegovine (Službene novine FBiH 45/02; fbih/zakon-o-arhivskoj-gradji-federacije-bosne-i-hercegovine)"])
    a("9-1", OB, HCP, "align their medical documentation with this Rulebook", "by the instruction of the institute of public health; no time limit is set", refs="čl. 9 st. 2")
    a("9-2", OB, FIPH, "issue the instruction on alignment", ["within three months of the entry into force of this Rulebook", "with the prior consent of the federal minister of health"],
      {"deadline_months": 3, "deadline_from": "entry into force of the Rulebook (11. 8. 2018)"}, "čl. 9 st. 1")
    a("10", DE, "this Rulebook", "enters into force on the eighth day after publication and applies from 1. 1. 2019", "published on 3. 8. 2018, in force on 11. 8. 2018", {"applies_from": "2019-01-01"})


def annex(n):
    docs = {p.split("\n")[0]: p.split("\n") for p in n.text["Prilog 1"]}

    def add(title, addressee, action, conditions=(), pieces=(), values=None, refs=(), modality=OB):
        """pieces: starts of lines of the document, in order; the title opens every quote."""
        lines, at, quote = docs[title], 0, [title]
        for piece in pieces:
            at = next(i for i in range(at + 1, len(lines)) if lines[i].startswith(piece))
            quote.append(lines[at])
        n.add("Prilog 1", modality, addressee, action, conditions, values, refs, " … ".join(quote))

    family, item = "Zdravstveni karton pacijenata u porodičnoj medicini", "čl. 4 st. 1 tač. {}".format
    add(family, PRIM, "open a health file for every patient at the first visit; it follows the patient for life, and on a change of doctor, institution or residence the file or a transcript of it must be delivered to the new institution or practice",
        ["at the first visit to an institution of primary care or a private practice", "printed again in the files of occupational medicine, of a preschool child, a school child, a student and a woman"], ["Zdravstveni karton pacijenta je"], refs=[item("a"), LAW + " čl. 43"])
    add(family, PRIM, "put in the family medicine file: institution, file number and date, identity data (name, father's name, sex, birth, residence, identity number, health booklet), health condition, employment, illnesses with diagnosis, code and therapy, history, status, check-ups, certificates, "
        "preventive measures, hospital treatment, closing of the file, the doctor's signature and stamp", "for the patients who chose the family medicine team",
        ["Ovaj karton se otvara", "Obavezno sadrži:", "Podaci o zdravstvenoj ustanovi", "Lični podaci", "Podaci o zdravstvenom stanju", "Evidencija o oboljenjima", "Potpis i pečat"], refs=item("a"))
    add("Zdravstveni karton medicine rada", PRIM, "put in the occupational medicine file: institution, identity data, health condition, employment, illnesses, history (also of work), status, medical examination, fitness for work, certificates, hospital treatment, closing of the file, the doctor's signature and stamp",
        "the document has no words 'obavezno sadrži'", ["Podaci o zdravstvenoj ustanovi", "Lični podaci", "Podaci o zaposlenju", "Radna anamneza", "Radna sposobnost", "Potpis i pečat"], refs=item("a"))
    add("Zdravstveni karton predškolskog djeteta", PRIM, "put in the file of a preschool child: institution, identity data, insurance, health condition, the mother's delivery, hygiene and social conditions, family history, visits, signs of neglect and abuse, check-ups, feeding, vaccination, hospital treatment, closing of the file, the doctor's signature and stamp",
        ["for children from 0 to 6 years of age", "its attachment on early development (61/18 p. 18) is an image, not ingested"], ["Ovaj karton se otvara", "Zdravstveni karton predškolskog djeteta obvezno", "Lični podaci", "Podaci o porođaju majke", "Znakovi zanemarivanja", "Vakcinacija"], {"age_max_years": 6}, item("a"))
    add("Zdravstveni karton školskog djeteta", PRIM, "put in the file of a school child: institution, identity data, insurance, health condition, hygiene conditions, school, data on the father and the mother (name, year of birth, occupation, literacy), parents' marital status, history, status, visits, signs of neglect and abuse, check-ups, hospital treatment, "
        "vaccination, the doctor's signature and stamp", "check-ups in the 2nd, 4th, 6th and 8th grade of primary and the 1st and 3rd of secondary school", ["Obavezno sadrži:", "Lični podaci", "Otac (ime", "Majka (ime", "Bračno stanje roditelja", "Znakovi zanemarivanja", "Broj učenika"], refs=item("a"))
    add("Zdravstveni karton studenata", PRIM, "put in the file of a student: institution, identity data, insurance, health condition, hygiene conditions, data on the father and the mother, history, status, visits, preventive measures, check-ups, hospital treatment, vaccination, the doctor's signature and stamp", (),
        ["Obavezno sadrži:", "Lični podaci", "Otac (ime", "Majka (ime", "Preventivne mjere", "Vakcinacija"], refs=item("a"))
    add("Zdravstveni karton žene", PRIM, "put in the file of a woman: institution, identity data, insurance, health condition, employment, history with earlier pregnancies, illnesses, contraception, preventive check-ups, violence against women (suspected, confirmed, repeated, its form and treatment), certificates, hospital treatment", (),
        ["Zdravstveni karton za žene obavezno sadrži:", "Lični podaci", "Anamneza ranijih trudnoća", "Preventivni pregledi", "Nasilje nad ženama", "Sumnja na nasilje", "Potvrđeno nasilje"], refs=item("a"))
    add("Stomatološki karton", PRIM, "put in the dental file: institution, identity data, employment, therapy, allergies, risks, caries and treatment needed by tooth, soft tissue, irregularities, dentures, periodontal index, visits and services", (),
        ["Stomatološki karton obavezno sadrži:", "Lični podaci", "Status zubnog karijesa", "Zubne proteze", "Evidencija o posjetama"], refs=item("a"))
    mental = "KARTON KORISNIKA CENTRA ZA MENTALNO ZDRAVLJE"
    add(mental, "health care institution (mental health centre; centar za mentalno zdravlje)", "put in the file of a user: institution, name, sex, birth, identity number, address, telephone, contact person, marital status, education, occupation, visits, history, disability, risk factors (smoking, alcohol, psychoactive substances), medicines, hospitalisations "
        "(voluntary or forced), safety and protective measures ordered, family history, status, diagnosis, therapy, referral, coordinated care", (), ["1. Ime i prezime", "4. JMBG", "14. Anamneza", "20. Ranije hospitalizacije", "21. Izrečene mjere", "27. RADNA DIJAGNOZA", "31. UKLJUČEN"], refs=item("a"))
    add(mental, "social worker, psychologist, nurse and occupational therapist of a mental health centre", "enter their own part of the file: the social worker's observation, the psychologist's finding, the nursing history, the occupational therapy", "each profession its own part",
        ["(UPISUJE SOCIJALNI RADNIK)", "Nalaz i mišljenje (UPISUJE PSIHOLOG)", "Sestrinski nalaz", "Opis i ishod"], refs=[item("a"), LAW + " čl. 43 st. 3"])
    add(mental, "electronic form of the file of a user of a mental health centre", "follows the current tenth International Classification of Diseases", (), ["* ELEKTRONSKU FORMU"], refs=item("a"), modality=DE)
    protocol = "Protokol bolesnika"
    add(protocol, HCP, "keep a protocol of patients where no health file is opened: a) users away from their residence; b) medical interventions; c) emergency care; d) specialist services; e) diagnostic services; f) hospitals, for inpatients; g) home visits; h) examinations for medical certificates; i) operations", "when no health file is opened for the patient",
        ["Protokol bolesnika je", "a) ", "b) ", "c) ", "d) ", "e) ", "f) ", "g) ", "h) ", "i) "], refs=[item("c"), LAW + " čl. 45"])
    add(protocol, "health worker (authorised doctor of medicine or of dentistry)", "enter in the protocol the diagnosis, the therapy prescribed and the referral to a diagnostic test or hospital treatment", (), ["Ovlašteni doktor medicine dužan je"], refs=[item("c"), LAW + " čl. 45"])
    add(protocol, HCP, "put in the protocol: institution, number, date and time, name, father's name, year of birth, address, insurance, diagnosis and code, therapy, where and when the patient was sent, remark, the doctor's signature and stamp", (), ["Protokol bolesnika obavezno sadrži:", "Redni broj", "Lični podaci", "Dijagnoza i šifra", "Potpis i pečat"], refs=item("c"))
    register = "Matična knjiga lica smještenih u bolničkoj zdravstvenoj ustanovi"
    add(register, HOSP, "keep a register of the persons in treatment, rehabilitation or childbirth, made from the admission sheets (matični listovi), with: number, department and room, identity data, identity card and its issuer, occupation, institution that sent the person, admission and discharge, diagnosis, condition at discharge, date of death, "
        "insurance and costs", (), ["Matična knjiga lica smještenih", "Podaci o zdravstvenoj ustanovi", "Lični podaci", "Mjere zdravstvene zaštite", "Datum smrti", "Troškove treba platiti"], refs=[item("d"), LAW + " čl. 46"])
    history = "Historija bolesti"
    add(history, HOSP, "keep a medical history for every patient treated there and enter in it the illness, its start and cause and the way, length and outcome of the treatment", (), ["Historija bolesti je"], refs=[item("e"), LAW + " čl. 47"])
    add(history, HOSP, "put in the medical history: institution, identity data (names of the father and the mother, place and date of birth, sex, occupation), insurance, admission and discharge with the diagnosis, injury, operation, anaesthesia, course by days, condition at discharge, epicrisis, signatures of the doctor in charge and the head of the department",
        "the document has no words 'obavezno sadrži'", ["Lični podaci", "Podaci o osiguranju", "Podaci o liječenju", "Stanje pri otpustu", "Epikriza"], refs=item("e"))
    chart = "Temperaturno-terapijsko-dijetetska lista"
    add(chart, HOSP, "keep for every patient a chart of the vital signs, the therapy given and the diet, with: institution, number of the medical history, ward, room and bed, admission, diagnosis, name and date of birth, parameters followed, the doctor's signature and stamp", (),
        ["Temperaturno-terapijsko-dijetetska lista je", "Obavezno sadrži:", "Lični podaci", "Podaci o oboljenju", "Terapijsko-dijetetski podaci"], refs=[item("f"), LAW + " čl. 48"])
    anaesthesia = "Lista anestezije"
    add(anaesthesia, "health worker (authorised doctor of medicine, specialist in anaesthesia; only that doctor)", "fill in the anaesthesia chart, with at least the kind and amount of the anaesthetic and the length and course of the anaesthesia", "for every patient given anaesthesia in a health care institution",
        ["List anestezije je"], refs=[item("g"), LAW + " čl. 49"])
    add(anaesthesia, "health care institution (zdravstvena ustanova)", "put in the anaesthesia chart: institution, number of the medical history, date, name, preoperative diagnosis, health condition, preoperative status, premedication, course of the operation, technique, names and signatures of the anaesthetist, the anaesthetic nurse and the surgeon", (),
        ["Lični podaci", "Preoperativni status", "Tok operacije", "Tehnika anestezije", "Ime i prezime anesteziologa"], refs=item("g"))
    letter = "Otpusno pismo"
    add(letter, HOSP, "issue a discharge letter to the patient whose treatment ended there, with the discharge diagnoses, all procedures and therapy and the recommendation for further treatment, made by the authorised doctor of medicine", (), ["Otpusno pismo je"], refs=[item("h"), LAW + " čl. 50"])
    add(letter, HOSP, "put in the discharge letter: institution, protocol number, days, department, admission and discharge, identity data, diagnosis at admission and discharge, injury, operation, epicrisis, condition at discharge, way of discharge (home; home with community services; another institution; other), signatures", (),
        ["Obavezno sadrži:", "Lični podaci", "Epikriza", "Stanje pri otpustu", "Način otpusta", "1. kući", "2. kući", "3. u drugu", "4. drugo", "Potpis ordinarijusa"], refs=item("h"))
    path = "Lista kliničkog puta pacijenta"
    add(path, "health worker (authorised doctor of medicine or of dentistry)", "keep the clinical pathway list by the accepted clinical protocols for each illness", "kept by the health care institution, to follow the course of the treatment", ["Lista kliničkog puta pacijenata je"], refs=[item("i"), LAW + " čl. 51"])
    add(path, "clinical pathway (klinički put; KP)", "is basic medical documentation, by the definition of the European Pathway Association a method for joint decisions and the organisation of foreseeable care of a well-defined group of patients in a well-defined period; it can be a part or the whole of the medical documentation", (),
        ["Klinički putevi (KP) su"], refs=item("i"), modality=DE)
    add(path, "health care institution (zdravstvena ustanova)", "put in the clinical pathway list: the patient's name and identity number, the name, development date, revision date, version and page number of the pathway (on every page), the institution and unit, personal and insurance data, allergies, a table and instructions for the staff, start and end of the treatment, "
        "and the number of the medical history or file where the pathway is a part of the documentation", (), ["Lista kliničkog puta pacijenata obavezno sadrži", "- prezime i ime", "- naziv kliničkog puta", "- datum razvoja", "- datum revizije", "- broj verzije", "- broj stranice", "(nabrojani podaci", "- naziv zdravstvene ustanove", "- naziv organizacione",
        "- lični podaci", "- podaci o alergijama", "- tabela", "- uputstvo za osoblje", "- datum – početak", "- datum – završetak", "- ukoliko"], refs=item("i"))
    add(path, "health care institution (zdravstvena ustanova)", "have in the clinical pathway an algorithm, the patient's valid consent to the medical procedures (written proof that the patient was told of the procedure, its risks and alternatives and consented) and instructions for patients", "'treba da sadrži'",
        ["Klinički put treba da sadrži", "- algoritam", "- punovažni pristanak", "- uputstvo za pacijente"], refs=item("i"))
    add("Karton zdravstvene njege", NURSE, "open a nursing care card for every patient treated at any level of health care, with: institution, file number and date, identity data, address, marital status, occupation, insurance, parameters followed, care given, care plan (needs, results expected, interventions planned and done, evaluation)",
        "since 1. 1. 2023 beside the forms PRIM and S/T of 72/22", ["Ovaj karton se otvara", "Obavezno sadrži:", "Lični podaci", "Podaci o oboljenju", "Njega pacijenta", "Plan zdravstvene njege"], refs=[item("j"), LAW + " čl. 52"])
    visiting = "DOKUMENTI ZA VOĐENJE EVIDENCIJA U POLIVALENTNOJ PATRONAŽI"
    add(visiting, "documents for keeping records in polyvalent visiting nursing", "are the forms PAT 1 to PAT 12 and six other documents", "the forms are images, not ingested", ["PAT 1 ", "PAT 12", "OSTALA DOKUMENTACIJA"], refs=item("k"), modality=DE)
    add("Karton akušerske njege", NURSE, "open a midwifery care card for every woman after childbirth at any level of health care, with: file number and date, institution, identity data, marital status, occupation, insurance, date, place and kind of the delivery, the doctor, number of children, cause of death of a child, weight and length, breastfeeding, Apgar score, care, care plan", (),
        ["Ovaj karton se otvara", "Obavezno sadrži:", "Lični podaci", "Datum porođaja", "Njega", "Plan zdravstvene njege"], refs=[item("l"), LAW + " čl. 52"])
    add("Knjiga evidencije o potrošnji opojnih droga u zdravstvenim ustanovama", "health care institution (zdravstvena ustanova)", "put in the book on the consumption of narcotic drugs: institution, the patient's name, date, kind of the drug, amount bought, issued and in stock, the patient's address and identity card number, code of the illness, prescribing doctor, pharmacist", (),
        ["Knjiga evidencije o potrošnji", "Ime i prezime pacijenta", "Vrsta opojne droge", "Količina", "Adresa i broj lične", "Propisivač", "Magistar farmacije"], refs=item("m"))
    add("Knjiga evidencije o sterilizaciji", "health care institution (zdravstvena ustanova)", "put in the book on sterilisation: institution, start and end, kind and amount of the material, the device, kind of sterilisation, its check, temperature, length, parameters, chemical and biological indicators, signatures of those who checked, took over, handed over and finished", (),
        ["Knjiga evidencije o sterilizaciji obavezno sadrži:", "Datum i vrijeme početka", "Datum i vrijeme završene", "Vrsta i količina", "Provjera sterilizacije", "Kontrolu nakon", "Potpis osobe koja je završila"], refs=item("m"))
    add("Sestrinska dokumentacija PRIMARNI NIVO ZDRAVSTVENE ZAŠTITE", "nursing documentation of primary care", "is made of the forms PRIM 1 to PRIM 5", [INS22, "the forms are images, not ingested"], ["PRIM 1", "PRIM 2", "PRIM 3", "PRIM 4", "PRIM 5"], FROM23, item("j"), DE)
    add("Sestrinska dokumentacija SEKUNDARNI I TERCIJARNI NIVO ZDRAVSTVENE ZAŠTITE", "nursing documentation of secondary and tertiary care", "is made of the forms S/T 1 to S/T 10", [INS22, "the forms are images, not ingested"], [f"S/T {i} " for i in range(1, 11)], FROM23, item("j"), DE)


if __name__ == "__main__":
    norms = Norms()
    articles(norms)
    annex(norms)
    norms.write()
