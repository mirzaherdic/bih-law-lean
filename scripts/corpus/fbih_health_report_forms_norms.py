#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH rulebook on individual report forms in health care, 61/18, 72/22 (MH-2176).

  python3 scripts/corpus/fbih_health_report_forms_norms.py

Written by hand after reading each article and form. A quote left out is the whole provision, copied from articles.jsonl.
"""
import json
import re

from fbih_health_report_forms import ROOT, SLUG

OB, DE, CO = "obligation", "definition", "competence"
HCI = "health care institution (zdravstvena ustanova)"
HCP = "health care provider (javne i privatne zdravstvene ustanove i nosioci privatne prakse)"
WORK = "health worker and health associate (zdravstveni radnici i zdravstveni saradnici)"
FIPH = "institute of public health (Zavod za javno zdravstvo Federacije BiH; Federalni zavod)"
CIPH = "institute of public health (cantonal; kantonalni zavod za javno zdravstvo)"
LAW = "Zakon o evidencijama u oblasti zdravstva (Službene novine FBiH 37/12; fbih/zakon-o-evidencijama-u-oblasti-zdravstva)"
SICK = "Pravilnik o postupku i kriterijima za utvrđivanje privremene spriječenosti za rad osiguranika (Službene novine FBiH 3/17)"
INS22 = "as inserted by 72/22 (in force and applied from 17. 9. 2022)"
FROM22 = {"applies_from": "2022-09-17"}
FORM = "form 'Prijava porođaja' (Obr.br. 10-I-PP)"
FOLDER = ROOT / "corpus" / "fbih" / SLUG


class Norms:
    def __init__(self):
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (FOLDER / "articles.jsonl").open(encoding="utf8"))}
        self.out, self.review, self.count = [], [], {}

    def provision(self, article):
        name, st = re.fullmatch(r"(čl\. \d+a?)(?: st\. (\d+))?", article).groups()
        return self.text[name][int(st or 1) - 1]

    def add(self, article, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        article = re.sub(r"^(\d+a?)-(\d+)$", r"čl. \1 st. \2", article)
        article = re.sub(r"^(\d+a?)$", r"čl. \1", article)
        base = article.replace("čl. ", "cl-").replace(" st. ", "-").lower().replace(" ", "-")
        self.count[base] = self.count.get(base, 0) + 1
        as_list = lambda x: [x] if isinstance(x, str) else list(x)   # noqa: E731
        self.out.append({"id": f"fbih/{SLUG}#{base}" + (f".{self.count[base]}" if self.count[base] > 1 else ""), "article": article, "modality": modality,
                         "addressee": addressee, "action": action, "conditions": as_list(conditions), "values": values or {}, "refs": as_list(refs),
                         "quote": quote or self.provision(article)})

    def covered(self, article, note):
        self.review.append({"provision": article, "status": "covered", "norms": [r["id"] for r in self.out if r["article"] == article],
                            "note": f"Read: {note}", "issue": "MH-2176"})

    def write(self):
        for name, rows in (("norms.jsonl", self.out), ("coverage.jsonl", self.review)):
            (FOLDER / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        print(len(self.out), "norms", len(self.review), "records")


def articles(n):
    a = n.add
    a("1-1", DE, "this Rulebook", "regulates the form, content and keeping of the individual report forms and other auxiliary forms for keeping records", refs=LAW)
    a("1-2", DE, "keeping of the forms and delivery of the reports to the institutes of public health", "is of interest to the Federation, is part of the professional medical work of health care institutions and health workers and is done under this Rulebook")
    a("2-1", OB, "health care institution, or the responsible health worker", "fill in and deliver the individual report forms for the phenomena followed in the health sector", ["in the prescribed way", "within the time limits prescribed by law"])
    a("2-2", OB, HCI, "keep the individual report forms: a) patient statistics sheet (also oncological and psychiatric type); b) illness or death from an infectious disease; c) person with HIV/AIDS; d) child with HIV/AIDS; e) death of a person with HIV/AIDS; "
      "f) tuberculosis; g) hospital infection; h) start or end of an epidemic; i) complication after vaccination; j) birth (Prijava porođaja); k) termination of pregnancy; l) accident or injury at work; m) occupational disease; n) temporary incapacity for work; "
      "o) traffic injury; p) malignant neoplasm; q) diabetes; r) chronic renal insufficiency; s) congenital malformation; t) chronic psychosis; u) treated addicts to psychoactive substances", refs=["čl. 3", LAW + " čl. 54 st. 3"])
    n.covered("čl. 2 st. 2", "the action names all 21 items a) to u).")
    a("2-3", DE, "form, content and keeping of the forms of st. 2 a), j) to m) and o) to u)", "are set by the forms of Prilog 1, part of this Rulebook", "of Prilog 1 only the birth report form (Obrazac 10) is ingested", refs=["čl. 2 st. 2", "Obrazac 10"])
    a("2-4", DE, "form, content and keeping of the forms of st. 2 b), f) and h)", "are set by the rulebook on reporting infectious diseases", refs=["čl. 2 st. 2", "Pravilnik o načinu prijavljivanja zaraznih bolesti (Službene novine FBiH 101/12)"])
    a("2-5", DE, "form, content and keeping of the forms of st. 2 c), d) and e)", "are set by the rulebook on reporting HIV/AIDS", refs=["čl. 2 st. 2", "Pravilnik o načinu prijavljivanja HIV/AIDS-a u Federaciji Bosne i Hercegovine (Službene novine FBiH 36/09)"])
    a("2-6", DE, "form, content and keeping of the form of st. 2 g)", "are set by the rulebook on hospital infections", refs=["čl. 2 st. 2", "Pravilnik o uslovima i provođenju mjera za sprečavanje i suzbijanje bolničkih infekcija (Službene novine FBiH 84/10)"])
    a("2-7", DE, "form, content and keeping of the form of st. 2 i)", "are set by the rulebook on compulsory immunisation", refs=["čl. 2 st. 2", "Pravilnik o načinu provođenja obavezne imunizacije, imunoprofilakse i hemoprofilakse protiv zaraznih bolesti te o licima koja se podvrgavaju toj obavezi (Službene novine FBiH 68/16, 16/17)"])
    a("2-8", DE, "form, content and keeping of the form of st. 2 n)", "are set by the rulebook on temporary incapacity for work", refs=["čl. 2 st. 2", SICK])
    three = n.provision("čl. 3")
    cut = three.index("Izuzetak je")
    a("3", OB, HCP, "fill in the individual report forms of their field of work and deliver them to the competent cantonal institute of public health", "on the forms of this Rulebook and those set by the regulations of čl. 2 st. 4 to 7", refs=["čl. 2 st. 4", "čl. 2 st. 7"], quote=three[:cut].strip())
    a("3", OB, HCP, "deliver the individual report on temporary incapacity for work (čl. 2 st. 8) to the competent health insurance institute", "by the schedule of the Programme of statistical research of interest to the Federation, under the law on statistics",
      refs=["čl. 2 st. 8", "Zakon o statistici u Federaciji Bosne i Hercegovine (Službene novine FBiH 63/03, 9/09)"], quote=three[cut:])
    four = n.provision("čl. 4 st. 1")
    old = four[:four.index("\ni) ")]
    a("4-1", OB, HCP, "use the auxiliary forms: a) prescriptions; b) referral to a specialist, finding and opinion; c) referral to hospital; d) referral to a laboratory; e) laboratory finding; f) medical certificate; g) sanitary booklet; h) health booklet", quote=old)
    a("4-1", OB, HCP, "use the auxiliary forms: i) certificate of recovery; j) certificate of vaccination; k) certificate of testing", INS22, FROM22, quote=four[four.index("i) potvrda"):])
    n.covered("čl. 4 st. 1", "the two norms name all eleven items a) to k).")
    a("4-2", DE, "form, content and keeping of the forms of st. 1 b) to f)", "are in Prilog 2, part of this Rulebook", refs=["čl. 4 st. 1", "Prilog 2"])
    a("4-3", DE, "form, content and keeping of the prescription (st. 1 a)", "are set by the rulebook on prescribing and dispensing medicines", refs=["čl. 4 st. 1", "Pravilnik o uslovima za propisivanje i izdavanje lijekova u prometu na malo (Službene novine FBiH 42/11, 64/11, 82/11)"])
    a("4-4", DE, "form, content and keeping of the sanitary booklet (st. 1 g)", "are set by the rulebook on health examinations of persons under health supervision", refs=["čl. 4 st. 1", "Pravilnik o načinu obavljanja zdravstvenih pregleda lica pod zdravstvenim nadzorom (Službene novine FBiH 20/08, 39/14)"])
    a("4-5", DE, "form, content and keeping of the health booklet (st. 1 h)", "are set by the instruction on the health card", refs=["čl. 4 st. 1", "Uputstvo o sadržaju i obliku zdravstvene iskaznice (Službene novine FBiH 43/14, 47/15)"])
    a("4-6", DE, "form, content and keeping of the certificates of st. 1 i), j) and k)", "are in Prilog 2, part of this Rulebook", INS22, FROM22, ["čl. 4 st. 1", "Prilog 2"])
    a("5", OB, HCP, "keep records on the auxiliary forms of čl. 4", refs="čl. 4")
    a("6-1", OB, FIPH, "keep, on the basis of the individual report forms, the public health registers of: a) malignant neoplasms; b) diabetes; c) chronic renal insufficiency; d) congenital malformations; e) chronic psychoses; f) treated addicts to psychoactive substances")
    n.covered("čl. 6 st. 1", "the action names all six registers.")
    a("6-2", OB, FIPH, "develop the methods of keeping the registers", "in cooperation with the health care institutions that deal with the illnesses of greater social and medical importance for which registers are set up", refs="čl. 6 st. 1")
    seven = n.provision("čl. 7 st. 1")
    a("7-1", OB, HCP, "apply uniform definitions, nomenclatures, classifications and other elements of statistical method in keeping the forms", "the provision names no body ('primjenjuju se')", quote=seven[:seven.index(", a koje utvrđuje")])
    a("7-1", CO, FIPH, "set and publish the uniform definitions, nomenclatures, classifications and other elements of statistical method", "with the prior consent of the federal minister of health", quote=seven[seven.index("a koje utvrđuje"):])
    a("7-2", OB, FIPH, "develop the method for the flow of information from the individual report forms of čl. 2", refs="čl. 2")
    a("8-1", OB, HCI, "deliver the individual report forms to the competent cantonal institute of public health", ["by the 5th day of the month for the month before", "under the Programme of statistical research of interest to the Federation"], {"day_of_month": 5})
    a("8-2", OB, HCI, "deliver the report on temporary incapacity for work to the competent cantonal health insurance institute", ["by the 5th day of the month for the month before", "under the regulations on temporary incapacity for work"], {"day_of_month": 5}, ["čl. 2 st. 2 tač. n", SICK])
    a("8a", OB, "health care institution that must deliver individual report forms", "enter the data prescribed for the individual report forms in the electronic system of the Federal institute, RegiZ", ["within the time limits of čl. 8", "as inserted by 72/22 (applied from 1. 1. 2023)"], {"applies_from": "2023-01-01"}, "čl. 8")
    a("9", OB, WORK, "keep secret the data of the medical documentation that they process and use to fill in the forms", "in line with the law on records in health care and the regulations on personal data protection", refs=LAW)
    a("10", CO, CIPH, "supervise professionally, in health care institutions, the keeping and delivery of the individual report forms of this Rulebook")
    a("11", OB, FIPH, "set methodological instructions with: 1) the way and procedure of filling in the forms and the flow of information of the forms of čl. 2 and 4; 2) the definitions, nomenclatures, classifications and other elements of statistical method", "within three months of the entry into force of this Rulebook",
      {"deadline_months": 3, "deadline_from": "entry into force of the Rulebook (11. 8. 2018)"}, ["čl. 2", "čl. 4"])
    n.covered("čl. 11", "the action names both items.")
    a("12", DE, "this Rulebook", "enters into force on the eighth day after publication and applies from 1. 1. 2019", "published on 3. 8. 2018, in force on 11. 8. 2018", {"applies_from": "2019-01-01"})


def forms(n):
    birth = n.text["Obrazac 10"]
    mother = birth.index("PODACI O MAJCI")
    a = n.add
    a("Obrazac 10", DE, FORM, "bears the mark Obr.br. 10-I-PP and names the canton, the municipality and the health care institution", refs="čl. 2 st. 2 tač. j", quote=" … ".join(birth[1:5]))
    a("Obrazac 10", OB, HCI, "enter in the birth report the data of the child: born alive or dead, sex, day, month, year, hour and minute of birth, weight, length, head circumference, gestational age, visible congenital anomalies, Apgar score, basic cause of death if the child died",
      "the form asks for no name or identity number of the child", refs=["čl. 2 st. 2 tač. j", "čl. 3"], quote=" … ".join([birth[6], birth[7], birth[8], birth[9], birth[mother - 1]]))
    a("Obrazac 10", OB, HCI, "enter in the birth report the data of the mother: surname, her father's name and name, identity number, residence, occupation, number of deliveries, children and terminated pregnancies, dates of admission, discharge and delivery, kind and end of the delivery, number of children, complications, condition at discharge, cause of death",
      "the form has no field for the child's father ('ime oca' in field 11 is the mother's father)", refs=["čl. 2 st. 2 tač. j", "čl. 3"], quote=" … ".join([birth[mother], birth[mother + 1], birth[mother + 2], birth[mother + 3]]))
    aux = n.text["Prilog 2"]

    def form(title, action, addressee, conditions=(), values=None, ref="b", more=()):
        i = aux.index(title)
        a("Prilog 2", OB, addressee, action, conditions, values, [f"čl. 4 st. 1 tač. {ref}"], " … ".join([title, aux[i + 1], *more]))

    form("UPUTNICA SPECIJALISTI, NALAZ I MIŠLJENJE", "put in the referral to a specialist: the institution or practice, name, date of birth, sex, address, identity number and insurance holder of the patient, the reason (symptoms, earlier diagnostic and therapeutic procedures, working diagnosis), the date, the doctor's signature and stamp", HCP)
    form("UPUTNICA U BOLNICU", "put in the referral to hospital: the hospital, date, number and validity, the patient's name, father's name, date of birth, identity number, residence, relation to the insured person, kind of care, numbers of the health booklet and identity card, code of activity, the diagnosis and the doctor's remark, signature and stamp", HCP, ref="c")
    form("UPUTNICA ZA LABORATORIJ", "put in the referral to a laboratory: the institution or practice, the patient's name, date of birth, sex, address, identity number and insurance holder, the kind of sample, working diagnosis and analyses asked for, the doctor's stamp and signature", HCP, ref="d")
    form("LABORATORIJSKI NALAZ", "put in the laboratory finding: the institution or practice, the patient's name, date of birth, sex, address, identity number and insurance holder, the results with reference values, the stamp and signature of the head of the laboratory", HCP, ref="e")
    form("LJEKARSKO UVJERENJE", "put in the medical certificate: the institution, numbers and date, the person's surname, father's name, name, year of birth, residence, occupation, marital status, number and place of issue of the identity card, the purpose, anamnesis, status and the doctor's opinion, stamp and signature", HCP, ref="f")
    form("POTVRDA O PREBOLJEVANJU Certificate of Recovery", "put in the certificate of recovery: canton, issuer, disease, name, date of birth, sex, address, number of the health booklet, identity number, date of the first positive NAAT test, start and end of monitoring, validity, the doctor's signature", HCP,
         [INS22, "valid for at most 180 days after the first positive NAAT test"], {"period_days_max": 180, **FROM22}, "i", [next(x for x in aux if x.startswith("(najviše 180 dana"))])
    form("POTVRDA O VAKCINACIJI Vaccination Certificate", "put in the certificate of vaccination: canton, issuer, QR code, disease, name, date of birth, sex, vaccine, date and serial number of up to three doses, the country where the vaccine was given, the date of issue", HCP, INS22, FROM22, "j")
    form("POTVRDA O TESTIRANJU Test Certificate", "put in the certificate of testing: canton, issuer, disease, name, date of birth, sex, address, number of the health booklet, identity number, testing centre, date and time of the sample, kind, name, manufacturer and result of the test, country, signature", HCP, INS22, FROM22, "k")


if __name__ == "__main__":
    norms = Norms()
    articles(norms)
    forms(norms)
    norms.write()
