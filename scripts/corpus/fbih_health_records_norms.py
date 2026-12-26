#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH Zakon o evidencijama u oblasti zdravstva (MH-2168).

  python3 scripts/corpus/fbih_health_records_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl. Run it again after a rebuild: it overwrites both files.
"""
from fbih_health_records import SLUG
from fbih_veterans_pensions_honours_norms import Laws

OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"
HCP = "health care provider (zdravstvene ustanove i nosioci privatne prakse)"
HCI = "health care institution (zdravstvena ustanova)"
HOSP = "health care institution (hospital; bolnička zdravstvena ustanova)"
UNITS = "health care provider and other legal and natural persons doing health care work (izvještajne jedinice)"
WORKERS = "health worker, health associate and other natural persons doing health care work"
SOC = "social and health care institutions and prisons (socijalno-zdravstvene ustanove, ustanove za izdržavanje kazne zatvora)"
DOC = "health worker (authorised doctor of medicine; ovlašteni doktor medicine)"
DENT = "health worker (authorised doctor of dentistry; ovlašteni doktor stomatologije)"
MIN = "minister (federal minister of health; federalni ministar zdravstva)"
MOH = "ministry (Federalno ministarstvo zdravstva)"
FIPH = "institute of public health (Zavod za javno zdravstvo Federacije BiH)"
IPH = "institute of public health (federal and cantonal; zavodi za javno zdravstvo)"
HIF = "health insurance fund (Zavod zdravstvenog osiguranja i reosiguranja Federacije BiH)"
HIFS = "health insurance fund (institutes of health insurance in the Federation; zavodi zdravstvenog osiguranja)"
INSP = "health inspector (federal and cantonal; zdravstveni inspektor)"
PLAN = "in line with the Plan and Programme of statistical research of interest to the Federation"
ZZZ = "Zakon o zdravstvenoj zaštiti (Službene novine FBiH 46/10; fbih/zakon-o-zdravstvenoj-zastiti)"
ZZO = "Zakon o zdravstvenom osiguranju (Službene novine FBiH 30/97, 7/02, 70/08, 48/11; fbih/zakon-o-zdravstvenom-osiguranju)"
STAT = "Zakon o statistici u Federaciji Bosne i Hercegovine (Službene novine FBiH 63/03, 9/09)"
INF = "Zakon o zaštiti stanovništva od zaraznih bolesti (Službene novine FBiH 29/05)"
PHARM = "Zakon o apotekarskoj djelatnosti (Službene novine FBiH 40/10; fbih/zakon-o-apotekarskoj-djelatnosti)"
INSPECT = "Zakon o inspekcijama u Federaciji Bosne i Hercegovine (Službene novine FBiH 69/05)"
ZZLP = "Zakon o zaštiti ličnih podataka (Službeni glasnik BiH 49/06, 76/11)"
PATIENT = "Zakon o pravima, obavezama i odgovornostima pacijenata (Službene novine FBiH 40/10)"


class Law(Laws):
    def covered(self, article, note):
        super().covered(article, note)
        self.review[-1]["issue"] = "MH-2168"

    def record(self, article, keeper, what, contents, count, conditions=(), refs=()):
        """The contents of one record: one norm naming every item."""
        if self.provision(self.name(article)).count("\n") != count:
            raise SystemExit(f"čl. {article}: not {count} items")
        self.add(article, OB, keeper, f"enter in the record of {what} at least: {contents}", conditions, refs=refs)
        self.covered(article, f"the action names all {count} items.")

    def keep(self, article, keeper, what, conditions=(), refs=()):
        self.add(article, OB, keeper, f"keep the record of {what}", conditions, refs=refs)


def general(n):
    a = n.add
    a("1", DE, "this Law", "governs the kinds, content and keeping of records in health care, the collection, processing, use, protection and storage of the data in them, and the content of the basic medical documentation that is their source")
    a("2", DE, "health statistics research (zdravstveno-statistička istraživanja)", "is the collection and processing of data in the health care system with uniform statistical standards and methods under the law on statistics", refs=STAT, quote=n.item("2", "1."))
    a("2", DE, "medical documentation (medicinska dokumentacija)", "means structured records supporting certain statements, gathered and secured in the course of health care", quote=n.item("2", "2."))
    a("2", DE, "report (izvještaj)", "is data grouped by a method set in advance, on an established illness or condition and on the activities carried out in health care", quote=n.item("2", "3."))
    a("2", DE, "register (registar)", "is a longitudinal and continuous collection of data: an organised system for gathering, keeping, processing, analysing and using data on an illness, group of illnesses or other health condition of the whole population, or on the staff and other capacities of the health sector", quote=n.item("2", "4."))
    n.covered("2", "each of the four terms has its norm.")
    a("3-1", DE, "records (evidencije)", "are sets of precisely defined data, the source of statistical research in health care, used to follow and study the health of the population, plan and programme health care, conduct health policy, do statistical and scientific research, inform the public, meet international obligations in health care and for other official purposes")
    a("3-2", PE, "individuals to whom the data relate", "use the data contained in the records", ["to exercise their rights", "in accordance with special laws"])
    a("4", OB, UNITS, "keep the records by the principles of relevance, impartiality, reliability, legality (pravomoćnost), economy, consistency and confidentiality: (a) each datum meets clear conditions securing a purpose relevant to the health of the population and the health system; (b) definitions and methods are set objectively; "
      "(c) methods follow professional standards and scientific principles, so that the results reflect the health of the population; (d) records are kept within the prescribed time limits; (e) resources are used optimally", "the provision names no body ('vođenje evidencija zasniva se na principima')")
    n.covered("4", "the action names all five items.")
    a("5", CO, MOH, "prescribe the uniform methodological principles, statistical standards (definitions, classifications, nomenclatures) and standard procedures for forming and sending reports", ["on the proposal of the federal institute of public health for health care records", "on the proposal of the federal health insurance institute for health insurance records"])
    a("6-1", OB, UNITS, "keep records under this Law, the regulations adopted under it and the law on health care", refs=ZZZ)
    a("6-2", OB, UNITS, "keep the records in written and electronic form", refs="čl. 6 st. 1", quote="dužne voditi evidencije u pisanoj i elektronskoj formi")
    a("6-2", OB, UNITS, "deliver individual, collective and periodic reports to the competent institute of public health and to other institutions", ["within the prescribed time limits", PLAN], refs=["čl. 6 st. 1", STAT],
      quote="u propisanim rokovima dostavljati individualne, zbirne i periodične izvještaje nadležnom zavodu za javno zdravstvo, kao i drugim institucijama")
    a("6-3", OB, UNITS, "keep also the records on health insurance and deliver them to the competent health insurance institute", refs=["čl. 6 st. 1", ZZZ, ZZO])
    a("7-1", OB, UNITS, "keep a record by entering the data in the basic medical documentation (individual file, register, book, medical history, electronic records and others) and in other means set by a special regulation under this Law", "the provision names no body ('evidencija se vodi')")
    a("7-2", PR, "any person other than health workers, health associates and other natural persons doing health care work", "keep medical documentation or enter data in it", "'isključivo obavljaju': only these persons, in accordance with the law")
    a("7-2", CO, WORKERS, "keep the medical documentation and enter data in it", "in accordance with the law")
    a("7-3", DE, "keeping of records in health care", "is an integral part of the professional medical work of health care institutions, private practices and other persons doing health care work")


def records(n):
    a, r, k = n.add, n.record, n.keep
    a("8-1", DE, "records in health care", "are established on: (1) the state of the environment and measures protecting life and health in it; (2) health safety of food and objects of general use; (3) health safety of drinking water, dialysis water, medicinal waters and pool waters; (4) visits and kinds of health services given; "
      "(5) established illnesses, conditions and injuries; (6) preventive, systematic and periodic examinations; (7) illnesses of greater social and medical importance; (8) infectious diseases; (9) immunisation; (10) disinfection, disinsection and deratisation; (11) deliveries (porođaji); (12) terminations of pregnancy; (13) family planning; "
      "(14) jobs with special working conditions; (15) occupational diseases; (16) injuries at work; (17) traffic injuries; (18) trade in and consumption of medicines and medical devices; (19) human blood and blood components; (20) transplantation of organs, tissues and cells; (21) receipt and issue of narcotic drugs; "
      "(22) treated addicts to psychoactive substances (drugs, alcohol); (23) autopsies; (24) staff structure in institutions and private practices; (25) medical equipment; (26) health insurance")
    n.covered("8-1", "the action names all 26 records.")
    a("8-2", CO, MIN, "introduce other records by a rulebook, in particular where special laws, international conventions or agreements oblige to it", "on the proposal of the federal institute of public health and the federal health insurance institute, the chambers, expert associations of health workers and competent institutions")
    env = "the state of the environment and the measures protecting life and health in it"
    e = "administrative bodies of all levels competent for protection from harmful environmental factors; health care and other institutions; legal and natural persons whose activity is the protection of air, water, soil, protection from ionising radiation and other harmful factors"
    r("9-1", e, env, "(a) source, cause and place of the pollution, (b) date of the inspection, (c) kind and quantity of the harmful biological, chemical, physical and other matter released, (d) degree of pollution, (e) consequences for human health or life of the pollution of air, water and soil, (f) kinds of protective measures or of decontamination of air, water, soil and food or fodder", 6, refs="čl. 9 st. 2")
    k("9-2", e, env, refs="čl. 9 st. 1")
    food, lab = "the health safety of food and objects of general use", "public health institutions; legal and natural persons doing laboratory and other analyses of the health safety of food or objects of general use"
    r("10-1", lab, food, "(a) date of the analysis, (b) kind of food or object analysed, (c) name and seat of the producer or other person whose samples are analysed, (d) kinds of analyses and their results", 4, refs="čl. 10 st. 2")
    k("10-2", lab, food, refs="čl. 10 st. 1")
    water, lab = "the health safety of drinking water, dialysis water, medicinal waters and pool waters", "public health institutions; legal and natural persons doing laboratory and other analyses of the health safety of these waters"
    r("11-1", lab, water, "(a) date of the analysis, (b) physical and chemical characteristics of the water at the intakes and sanitary state of the intake, (c) name and seat of the owner of the water facility, (d) kinds of tests (microbiological, chemical, radiological), (e) results", 5, "except dialysis water (st. 2)", ["čl. 11 st. 2", "čl. 11 st. 3"])
    a("11-2", DE, "records of the health safety of dialysis water", "are kept under the regulation on the health safety of dialysis water adopted by the minister", "exception from st. 1", refs=["čl. 11 st. 1", ZZZ])
    k("11-3", lab, water, refs="čl. 11 st. 1")
    r("12-1", f"{HCP}; {SOC}", "visits and kinds of health services given", "(a) date of the visit, (b) history (anamneza), status, results of the examination, final diagnosis or established condition, (c) kind of service given", 3, refs="čl. 12 st. 3")
    a("12-2", DE, "provisions of čl. 12", "apply also to social and health care institutions and prisons that must organise health care for the persons placed in them", "within their registered activity")
    k("12-3", f"{HCP}; {SOC}", "visits and kinds of health services given", refs="čl. 12 st. 1")
    ill = "established illnesses, conditions and injuries"
    r("13-1", HCP, ill, "(a) diagnosis or established condition, (b) prescribed therapy, (c) complications during treatment, (d) rehabilitation, (e) cause and duration of temporary incapacity for work, (f) assessment of work capacity, (g) outcome of treatment", 7, refs="čl. 13 st. 4")
    r("13-2", "health care institution (giving hospital care)", ill, "besides the data of st. 1, (a) duration and outcome of the hospital treatment, (b) date and kind of the operations", 2, refs="čl. 13 st. 1")
    a("13-3", DE, "provisions of čl. 13", "apply also to social and health care institutions and prisons that must organise health care for the persons placed in them", "within their registered activity", refs="čl. 13 st. 4")
    a("13-4", OB, HCP, f"keep the record of {ill}", refs="čl. 13 st. 1", quote="Evidenciju iz stava 1. ovog člana dužne su voditi zdravstvene ustanove i nosioci privatne prakse")
    a("13-4", OB, SOC, f"keep the record of {ill} without entering the data on the cause and duration of temporary incapacity for work and on the assessment of work capacity", refs="čl. 13 st. 1",
      quote="socijalno-zdravstvene ustanove, kao i ustanove za izdržavanje kazne zatvora vode evidencije iz stava 1. ovog člana u koje ne upisuju podatke koji se odnose na uzrok i trajanje privremene spriječenosti za rad, kao i ocjenu radne sposobnosti")
    ex, reg = "preventive, systematic and periodic health examinations of the population", "health care provider (registered for the examinations of st. 1)"
    r("14-1", reg, ex, "(a) date, (b) kind of the examinations, (c) illnesses or conditions established, (d) measures taken", 4, refs="čl. 14 st. 3")
    a("14-2", OB, "health care institution (doing periodic examinations of persons in jobs harmful to health or life)", "enter in the record, besides the data of st. 1, data on the influence of the person's job on the illness established at the periodic examination", refs="čl. 14 st. 1")
    k("14-3", reg, ex, refs=["čl. 14 st. 1", "čl. 14 st. 2"])
    soc = "illnesses of greater social and medical importance"
    r("15-1", HCP, soc, "(a) dates of reporting the illness and its end, (b) occupation of the patient, (c) established illness (diagnosis) and other illnesses relevant to it, (d) basic diagnostic and therapeutic procedures, (e) outcome of treatment", 5, refs="čl. 15 st. 5")
    a("15-2", DE, "record of st. 1", f"consists of the registers of {soc}", refs="čl. 15 st. 1")
    a("15-3", DE, soc, "are malignant neoplasm, diabetes, chronic renal insufficiency, chronic psychoses and congenital malformations", refs="čl. 15 st. 1")
    a("15-4", CO, MIN, "order the keeping of other registers (naredba), in particular where international conventions or agreements oblige to it", "on the proposal of the federal institute of public health and of institutions giving specialist-consultative or hospital care")
    k("15-5", HCP, soc, refs="čl. 15 st. 1")
    r("16-1", HCP, "infectious diseases", "(a) diagnosis (clinical and laboratory), (b) date of onset, (c) contacts of the sick person with possible sources of infection, (d) movements of the sick person until the disease was established, (e) data on the relevant immunisation, (f) date of the report of the disease, (g) measures of isolation and treatment, (h) outcome, (i) date and result of the examination for carrier state", 9, "not for the illnesses of st. 3", ["čl. 16 st. 2", "čl. 16 st. 3"])
    k("16-2", HCP, "infectious diseases", refs=["čl. 16 st. 1", INF])
    a("16-3", DE, "illnesses surrounded by strong stigma that can cause discrimination (HIV, sexually transmitted diseases and others)", "are not recorded in the manner of st. 1; their reporting is governed by other protocols under the regulations on protection from infectious diseases", refs=["čl. 16 st. 1", INF])
    r("17-1", HCI, "immunisation against infectious diseases with epidemiological and medical indications", "(a) date, (b) kind of immunisation, (c) kind and series of the immunobiological preparation and its producer, (d) dose used, (e) reason why the immunisation was not done, (f) complications", 6, refs="čl. 17 st. 2")
    k("17-2", HCI, "immunisation against infectious diseases", refs=["čl. 17 st. 1", INF])
    ddd, who = "disinfection, disinsection and deratisation", "public health institutions; companies and natural persons (craftsmen) doing systematic or preventive disinfection, disinsection and deratisation"
    r("18-1", who, ddd, "(a) name of the person carrying it out, (b) place and time, (c) kind of means used, (d) quantity used", 4, refs="čl. 18 st. 2")
    k("18-2", who, ddd, refs=["čl. 18 st. 1", INF])
    r("19-1", HOSP, "deliveries (porođaji)", "(a) number of earlier deliveries and terminations of pregnancy, (b) health of the woman in childbirth, (c) the delivery, position of the foetus and number of children born, (d) sex of the child, (e) length and weight of the child, (f) condition (score) of the child (Apgar), (g) pathological conditions of the child, "
      "(h) duration of the stay and health of the woman and the child at discharge from the maternity ward, (i) cause of death of the woman or the child", 9, "the items name no identity data of the parents (the basic medical documentation, čl. 39 st. 1, holds the patient's)", ["čl. 19 st. 2", "čl. 39 st. 1"])
    k("19-2", HOSP, "deliveries (porođaji)", refs="čl. 19 st. 1")
    who = "health care provider (registered for terminations of pregnancy)"
    r("20-1", who, "terminations of pregnancy", "(a) age of the pregnant woman, (b) week of pregnancy, (c) earlier number of children (born alive and stillborn), (d) number of earlier terminations, (e) manner of the termination, (f) complications during it, (g) death during it, (h) means used to prevent unwanted pregnancy", 8, refs="čl. 20 st. 2")
    k("20-2", who, "terminations of pregnancy", refs="čl. 20 st. 1")
    r("21-1", HCP, "family planning", "data on the services given to individuals: (a) date of the visit, (b) kind of service, (c) kind and quantity of the means applied or prescribed to prevent unwanted pregnancy, (d) kind of information material", 4, refs="čl. 21 st. 2")
    k("21-2", HCP, "family planning", refs="čl. 21 st. 1")
    jobs, who = "jobs with special working conditions", "health care institution; legal and natural persons whose activity is the protection of health at the workplace"
    r("22-1", who, jobs, "(a) name and seat of the company, other legal person or craftsman, (b) jobs with special working conditions, (c) source and cause of the harm, (d) certificate of the examinations and measurements, (e) consequences for life or health, (f) kind of hygienic and technical protection measures, (g) occupational diseases and injuries at work", 7, refs="čl. 22 st. 2")
    k("22-2", who, jobs, refs="čl. 22 st. 1")
    who = "health care provider (whose activity is the protection of health at the workplace)"
    r("23-1", who, "occupational diseases", "(a) kind and nature, (b) date of establishing it, (c) severity and outcome, (d) source and cause, (h) measures of treatment", 5, "the item after d) is printed h)", "čl. 23 st. 2")
    k("23-2", who, "occupational diseases", refs="čl. 23 st. 1")
    r("24-1", who, "injuries at work", "(a) kind and nature, (b) time and place, (c) severity and outcome, (d) source, cause and description, (e) measures of treatment", 5, refs="čl. 24 st. 2")
    k("24-2", who, "injuries at work", refs="čl. 24 st. 1")
    r("25-1", HCP, "traffic injuries", "(a) kind and nature, (b) time, place and circumstances, (c) severity and outcome, (d) source, cause and description, (e) measures of treatment", 5, refs="čl. 25 st. 2")
    k("25-2", HCP, "traffic injuries", refs="čl. 25 st. 1")
    ph = "health care institution (pharmacy; hospital pharmacy); private practice (pharmacy in private practice)"
    med, dev = "the trade in and consumption of medicines", "the trade in and consumption of medical devices"
    r("26-1", ph, med, "(a) ID code, (b) ATC code, (c) international non-proprietary name, (d) name of the finished medicine, (e) form, strength and packaging, (f) producer, (g) way of issue (with or without prescription), (h) way of financing (health insurance institute, patient, combined), (i) total quantity bought and issued in boxes, "
      "(j) total amount in KM for each medicine at wholesale prices, (k) place of delivery, (l) place and quantity of issue, (m) other data set by a special regulation of the minister", 13, refs=["čl. 26 st. 2", "čl. 26 st. 3"])
    k("26-2", ph, med, refs="čl. 26 st. 1")
    a("26-3", CO, MIN, "regulate the ID marking of medicines by a special regulation", refs="čl. 26 st. 1 tač. a")
    shop = f"{ph}; specialised shop for retail trade in medical devices (specijalizirane trgovine za promet medicinskim sredstvima na malo)"
    r("26-4", shop, dev, "(a) name, (b) declared purpose, (c) packaging (size, dimension with all variations), (d) class (I, IIa, IIb, III), (e) category, (f) nature (non-invasive, invasive, active), (g) catalogue number, (h) producer, (i) way of issue (with or without prescription), (j) way of financing (health insurance institute, patient, combined), "
      "(k) total quantity bought and issued, (l) total amount in KM for each device at wholesale prices, (m) place of delivery, (n) place and quantity of issue, (o) other data set by a special regulation of the minister", 15, refs="čl. 26 st. 5")
    k("26-5", shop, dev, refs="čl. 26 st. 4")
    a("27", DE, "record of the collection, testing, processing, storage, distribution, issue and use of human blood and blood components", "is kept under the law on blood and blood components", refs="Zakon o krvi i krvnim sastojcima (Službene novine FBiH 9/10)")
    a("28", DE, "record of transplantation of organs and tissues for treatment", "is kept under the law on transplantation", refs="Zakon o transplantaciji organa i tkiva u svrhu liječenja (Službene novine FBiH 75/09)")
    a("29", DE, "record of the receipt and issue of narcotic drugs", "is kept under the law on pharmacy activity and the state law on preventing the abuse of narcotic drugs", refs=[PHARM, "Zakon o sprečavanju i suzbijanju zloupotrebe opojnih droga (Službeni glasnik BiH 8/06)"])
    a("30-1", DE, "record of treated addicts to psychoactive substances", "means the records of treated drug addicts and of treated alcohol addicts")
    who = "health care institutions for detoxification, treatment and rehabilitation of addicts; other institutions, religious communities and associations that care for or help addicts"
    r("30-2", who, "treated drug addicts", "(a) kind of drug, (b) beginning of use (month and year), (c) social circumstances of the addict, (d) prescribed therapy, (e) earlier treatment, (f) name of the institution of treatment", 6, refs="čl. 30 st. 3")
    k("30-3", who, "treated drug addicts", "within their regular activities", "čl. 30 st. 2")
    r("30-4", who, "treated alcohol addicts", "(a) beginning of drinking (month and year), (b) social circumstances of the addict, (c) prescribed therapy, (d) earlier treatment, (e) name of the institution of treatment", 5, refs="čl. 30 st. 5")
    k("30-5", who, "treated alcohol addicts", "within their regular activities", "čl. 30 st. 4")
    who = "health care institution (doing autopsies)"
    r("31-1", who, "autopsies", "(a) clinical diagnosis of the person, (b) course and findings, (c) final diagnosis after the autopsy, (d) name and surname of the person doing it", 4, refs="čl. 31 st. 2")
    k("31-2", who, "autopsies", refs=["čl. 31 st. 1", ZZZ])
    r("32-1", HCP, "the staff structure", "(a) name of the institution or private practice, (b) data on the education and professional profile of the staff, (c) data on their specialisations and subspecialisations", 3, refs="čl. 32 st. 3")
    a("32-2", DE, "record of the staff structure", "consists of the register of health workers (registar zdravstvenih radnika)", refs="čl. 32 st. 1")
    k("32-3", HCP, "the staff structure", refs="čl. 32 st. 1")
    r("33-1", HCP, "medical equipment", "(a) name of the institution or private practice, (b) kind and quantity of the equipment by the prescribed specification, (c) year of production, (d) indication of the producer's certificate, (e) number and date of the Ministry's permit for new health technologies, where the equipment introduces one", 5, refs=["čl. 33 st. 3", ZZZ])
    a("33-2", DE, "record of medical equipment", "consists of the register of medical equipment (registar medicinske opreme)", refs="čl. 33 st. 1")
    k("33-3", HCP, "medical equipment", refs="čl. 33 st. 1")
    a("34-1", DE, "records on health insurance", "are the records kept by health care institutions, private practices, health insurance institutes in the Federation and other legal and natural persons that do health insurance work within their activity", refs=ZZO)
    r("34-2", f"{HCP}; {HIFS}; other persons doing health insurance work", "health insurance", "(a) total population, (b) insured persons by category of insurance, (c) persons not insured, (d) consumption per insured person from compulsory insurance, (e) consumption per inhabitant from compulsory insurance, (f) consumption for health care by purpose and level, (g) consumption for medicines and orthopaedic aids by prescriptions issued, "
      "(h) total revenue of the health sector from compulsory insurance, other insurance and other sources, (i) total expenditure of the health sector from the same, (j) temporary incapacity for work up to 42 days and over 42 days", 10, refs="čl. 34 st. 1")
    a("34-3", CO, MIN, "set by a rulebook the content and keeping of the records of st. 2 and the time limits for reports from them to the competent bodies", "on the proposal of the federal health insurance institute", refs=["čl. 34 st. 2", ZZO])
    a("35", OB, UNITS, "enter the data in the records at once after learning the relevant facts", ["respecting the prescribed technological process of work", "the provision names no body ('upisivanje … obavlja se')"])
    a("36", OB, UNITS, "sort the records of čl. 8 by sex", ["as a rule (po pravilu)", "the provision names no body ('razvrstavaju se')"], refs=["čl. 8", "Zakon o ravnopravnosti spolova u Bosni i Hercegovini (Službeni glasnik BiH 16/03)"])
    a("37", CO, MIN, "regulate by a rulebook the form, content and keeping of the records and other questions of importance for them")


def documentation(n):
    a = n.add
    BMD = "basic medical documentation (osnovna medicinska dokumentacija)"
    a("38-1", DE, BMD, "is established in health care")
    a("38-2", DE, BMD, "used by health care institutions, private practices, health workers and health associates when giving health care, is the basic source of data for the records and the ground for entering facts in them")
    a("38-3", OB, HCP, "keep the medical documentation in written and electronic form", "the provision names no body ('vodi se')", refs="čl. 38 st. 1")
    a("39-1", DE, BMD, "contains data on: (a) the individual: JMBG, surname, name, name of a parent (ime roditelja), marital status, education, occupation, address of permanent residence, municipality, employment, insurance, date of death; (b) health care: date of the visit, personal, social and family history, diagnosis and prognosis, therapy and other medical measures, "
      "the patient's consent to the proposed measure, written information on the patient's condition, plan of nursing, planned visits, referral to other institutions, reason of temporary incapacity for work, cause of death, identification of the doctor and others; (c) nursing and other associated activities; (d) other data on health care (findings, statements, opinions and other documents)",
      "'pojedinac' is the patient (st. 2: 'lične podatke o pacijentu')", refs="čl. 39 st. 2")
    n.covered("39-1", "the action names all four items with the data they list.")
    a("39-2", DE, "data in the medical documentation", "are personal data about the patient and an official secret (službena tajna)")
    a("39-3", DE, BMD, "is the source of data for preparing the collective reports set by this Law", quote="Osnovna medicinska dokumentacija je izvor podataka za pripremu zbirnih izvještaja utvrđenih ovim zakonom")
    a("39-3", PR, UNITS, "put data on the individual (st. 1 item a) in the collective reports", "the provision names no body", refs="čl. 39 st. 1 tač. a", quote="zbirnih izvještaja utvrđenih ovim zakonom, a koji ne smiju sadržavati podatke o pojedincu iz tačke a) stav 1. ovog člana")
    a("40-1", OB, WORKERS, "enter the data of čl. 39 in the medical documentation on the basis of the results of the examination, of insight into public and other documents of the patient, or of a statement of the patient whose data are entered", "the provision names no body ('unos podataka … vrši se')", refs="čl. 39")
    a("40-2", OB, WORKERS, "enter the data on the basis of a signed statement of the patient, or of the natural person accompanying the patient who gives the data", "the data cannot be entered in the manner of st. 1", refs="čl. 40 st. 1")
    a("40-3", DE, "person who gave the statement of st. 2", "is responsible for the accuracy of the data in it", refs="čl. 40 st. 2")
    a("41-1", OB, "health worker, health associate", "confirm by signature the statements and results of examinations and other health services or medical measures recorded in the basic medical documentation")
    a("41-2", DE, "health worker, health associate (entering the data)", "is responsible for the accuracy, completeness and timeliness of the data entered in the medical documentation")
    a("42-1", DE, BMD, "is: (a) the patient's health file (zdravstveni karton), (b) file of compulsory immunisation, (c) protocol of patients, (d) register book of persons placed in a hospital (matična knjiga), (e) medical history (historija bolesti), (f) temperature, therapy and diet sheet, (g) anaesthesia sheet, (h) discharge letter, (i) sheet of the patient's clinical pathway, "
      "(j) nursing file, (k) file of polyvalent community nursing, (l) midwifery file, (m) books: of infectious diseases, of the production, trade or consumption of narcotic drugs, of the consumption of narcotic drugs in health care institutions, of sterilisation")
    n.covered("42-1", "the action names all 13 items and the four books of item m).")
    a("42-2", CO, MIN, "regulate the form and content of the documentation of st. 1 by a rulebook", refs="čl. 42 st. 1")
    a("42-3", OB, "health care institution (emergency medical care; hitna medicinska pomoć)", "keep special medical documentation of its work under the minister's regulation on emergency medical care", "the provision names no body ('vodi se')", refs=ZZZ)
    a("43-1", OB, "health care institution (primary level); private practice", "open a health file for each patient at the first visit")
    a("43-2", DE, "health file (zdravstveni karton)", "follows each patient through the whole life", refs="čl. 43 st. 1", quote="Zdravstveni karton iz stava 1. ovog člana prati svakog pacijenta tokom cijelog života")
    a("43-2", OB, "health care provider (keeping the health file)", "deliver the health file or a copy of its data to the new health care institution or private practice where the patient uses health care", ["change of the doctor, the institution or the place of residence", "the provision names no body ('obavezno se dostavlja')"], refs="čl. 43 st. 1",
      quote="u slučaju promjene doktora medicine, zdravstvene ustanove ili mjesta stanovanja zdravstveni karton ili prijepis podataka iz zdravstvenog kartona obavezno se dostavlja novoj zdravstvenoj ustanovi, odnosno privatnoj praksi u kojoj pacijent ostvaruje prava na zdravstvenu zaštitu")
    a("43-3", CO, DOC, "enter data in the health file", "exclusively (isključivo)")
    a("43-4", DE, "provisions of čl. 43", "apply also to the patient's dental file (stomatološki karton), filled in by the authorised doctor of dentistry")
    a("44-1", DE, "file of compulsory immunisation (karton obavezne imunizacije)", "is basic medical documentation opened for children who must be vaccinated", refs=[INF, "program obaveznih imunizacija stanovništva protiv zaraznih bolesti"])
    a("44-2", OB, HCI, "open the file of compulsory immunisation when the child gets the first vaccine", "the provision names no body ('otvara se')", refs="čl. 44 st. 1")
    a("44-3", DE, "file of compulsory immunisation (karton obavezne imunizacije)", "follows the child to the age of 18, or until the programme of compulsory immunisation is carried out in full", values={"age_years_max": 18}, refs="čl. 44 st. 1")
    a("45-1", OB, HCP, "keep a protocol of patients (protokol bolesnika) where no health file is opened: (a) for users who seek the service outside their place of residence, (b) for medical interventions in health care institutions (injections, dressing, minor surgery and others), (c) in emergency care, (d) in specialist-consultative services, (e) in diagnostic services, "
      "(f) in all hospitals and inpatient units for admitted patients, (g) for home visits of health workers, (h) for examinations to issue medical certificates, (i) for operations", refs="čl. 43")
    n.covered("45-1", "the action names all nine items.")
    a("45-2", OB, DOC, "enter in the protocol the established diagnosis, the prescribed therapy and the referral to a diagnostic test and/or inpatient hospital treatment")
    a("45-3", DE, "provisions of čl. 45", "apply also to the protocol of patients given a dental service, filled in by the authorised doctor of dentistry")
    a("46-1", OB, HOSP, "keep the register book of persons placed in the hospital (matična knjiga) for patients in treatment, rehabilitation or delivery")
    a("46-2", CO, WORKERS, "fill in the register book of st. 1", refs=["čl. 46 st. 1", "čl. 7 st. 2"])
    a("47-1", OB, HOSP, "keep a medical history (historija bolesti) for the patients treated in it", "the provision says 'vodi se u svim bolničkim zdravstvenim ustanovama'")
    a("47-2", OB, HOSP, "record in the medical history the data on the illness, its beginning and cause, and the manner, duration and outcome of the treatment", refs="čl. 47 st. 1")
    a("47-3", CO, f"{DOC}, in the hospital", "make the medical history", "exclusively (isključivo)", refs="čl. 47 st. 1")
    a("48-1", OB, HOSP, "keep a temperature, therapy and diet sheet for each patient treated in it")
    a("48-2", OB, f"{DOC}, in the hospital", "record in the sheet the vital parameters (blood pressure, pulse, body temperature etc.), the therapy given and the data on diet", "exclusively (isključivo)", refs="čl. 48 st. 1")
    a("49-1", OB, HCI, "keep an anaesthesia sheet for all patients who received anaesthesia in it", "the provision names no body ('vodi se')")
    a("49-2", OB, "health worker (authorised doctor of medicine, specialist in anaesthesia and reanimation)", "fill in the anaesthesia sheet with at least the kind and quantity of the anaesthetic, the duration and the course of the anaesthesia", "exclusively (isključivo)", refs="čl. 49 st. 1")
    a("50-1", OB, HOSP, "issue a discharge letter (otpusno pismo) to the patient whose treatment has ended in it")
    a("50-2", OB, f"{DOC}, in the hospital", "record in the discharge letter the discharge diagnoses, all procedures and therapy applied and the recommendation for further treatment", refs="čl. 50 st. 1")
    a("51-1", DE, "sheet of the patient's clinical pathway (lista kliničkog puta)", "is medical documentation kept by a health care institution to follow the course of the patient's treatment")
    a("51-2", OB, f"{DOC}; {DENT}", "keep the sheet of the clinical pathway in accordance with the accepted clinical protocols for each illness", refs="čl. 51 st. 1")
    a("52-1", OB, "health worker (nursing and midwifery; izvršioci zdravstvene njege i akušerstva)", "keep the nursing file, the file of polyvalent community nursing and the midwifery file for all procedures done for each patient, at all levels of health care", refs=["čl. 42 st. 1 tač. j", "čl. 42 st. 1 tač. k", "čl. 42 st. 1 tač. l"])
    a("52-2", DE, "files of st. 1", "are a set of data for assessing, planning, carrying out, evaluating, controlling and expertly supervising the quality of nursing and midwifery", refs="čl. 52 st. 1")
    a("53-1", DE, "books of records (knjige evidencije)", "are basic medical records, established when an illness or condition is found and health services are given", refs="čl. 42 st. 1 tač. m")
    a("53-2", OB, HCP, "establish the books of records", "the provision says 'ustanovljavaju se u zdravstvenim ustanovama i kod nosioca privatne prakse'", refs="čl. 53 st. 1")
    a("54-1", DE, "individual report forms and other auxiliary forms (individualni izvještajni obrasci, pomoćni obrasci)", "are set for keeping records as a part of the medical documentation")
    a("54-2", DE, "individual report forms and auxiliary forms", "mean written proofs, statements and findings used in giving health care, the ground for entering data in the records")
    a("54-3", OB, UNITS, "fill in and deliver by the set method the forms: (1) patient statistics sheet; (2) reports: (a) illness or death from infectious diseases, (b) person with HIV/AIDS, (c) child with HIV/AIDS, (d) death of a person with HIV/AIDS, (e) tuberculosis, (f) hospital infection, (g) start and end of an epidemic, (h) post-vaccination complication, (i) delivery (Prijava porođaja), "
      "(j) termination of pregnancy, (k) accident or injury at work, (l) occupational disease, (m) temporary incapacity for work, (n) traffic injury, (o) malignant neoplasm, (p) diabetes, (q) chronic renal insufficiency, (r) congenital malformation, (s) chronic psychoses, (t) treated addicts to psychoactive substances; (3) prescriptions; (4) referral to a specialist, finding and opinion; "
      "(5) referral to a hospital; (6) referral to a laboratory; (7) laboratory finding; (8) medical certificate; (9) sanitary booklet; (10) health booklet", ["the provision names no body ('popunjavaju se i dostavljaju')", "the content of the forms is left to the minister's rulebook (čl. 55 st. 1)"], refs="čl. 55 st. 1")
    n.covered("54-3", "the action names all ten items and the twenty reports of item 2.")
    a("55-1", CO, MIN, "regulate by a rulebook the form, content and keeping of the individual report forms and other auxiliary forms", refs="čl. 54")
    a("55-2", CO, MIN, "set by a rulebook other forms for keeping records", ["on the proposal of the federal institute of public health", "an obligation set by a special law requires it"])
    a("56-1", DE, "collective periodic reports (zbirni periodični izvještaji)", "are set in health care, with statutory time limits of delivery", PLAN)
    a("56-2", OB, UNITS, "fill in and deliver by the set method the collective periodic reports on: (1) organisation, staff and medical equipment, (2) family medicine, (3) systematic, preventive and periodic examinations in primary care, (4) specialist-consultative services, (5) hospitals, (6) autopsies in hospitals, (7) oral and dental health, (8) occupational medicine, (9) health of preschool children, "
      "(10) health of schoolchildren, (11) systematic examinations of preschool and school children, (12) reproductive health of women, (13) preventive examinations of women, (14) treatment of tuberculosis, (15) community mental health centre, (16) centre for physical rehabilitation, (17) hygiene and epidemiology service, (18) polyvalent community nurses, (19) emergency care, (20) blood transfusion, "
      "(21) dialysis centres, (22) clinical laboratories, (23) bacteriological, parasitological and serological laboratory, (24) consumption of medicines and medical devices, (25) pharmacies, (26) safety of drinking water, (27) safety of dialysis water, (28) safety of food and objects of general use, (29) radiology services, (30) illnesses and conditions found in primary care, (31) those found in "
      "the reproductive health service, (32) those and injuries found in hospitals, (33) duration of temporary incapacity for work, (34) accounts of funds in health care, of compulsory health insurance and of the Solidarity Fund, (35) other reports the Ministry finds important", "the provision names no body ('popunjavaju se i dostavljaju')")
    n.covered("56-2", "the action names all 35 items.")
    a("56-3", CO, MIN, "prescribe by a rulebook the manner and time limits of delivery and the form of the collective reports", ["on the proposal of the federal institute of public health or the federal health insurance institute", "reference as printed: 'iz stava 1. ovog člana' (the forms are listed in st. 2)"], refs=["čl. 56 st. 1", "čl. 56 st. 2"])
    a("56-4", OB, "competent authorities in the Federation (nadležni organi vlasti)", "consider as one the report on the health of the population, the report on the accounts of funds in health care, the report on the funds of compulsory health insurance and the report on the Solidarity Fund, made as a single document", refs=[ZZZ, ZZO])


def use(n):
    a = n.add
    a("57-1", OB, "Federation of BiH", "develop and improve the health information system", ["in accordance with technical standards and financial possibilities", "to process data and make reports for entity, state and international bodies"])
    a("57-2", OB, HCI, "maintain its own information technology infrastructure in accordance with technical standards")
    a("57-3", CO, MIN, "regulate the architecture of the health information system, nomenclature, data exchange protocol, data definitions and data protection, the standards (CEN/TC 251, ISO/TC 215), uniform code lists and a unique identification number in health care", refs=ZZZ)
    a("58-1", DE, IPH, "are responsible for health statistics research to follow, assess and analyse the health of the population and the organisation of health care")
    a("58-2", OB, UNITS, "continuously collect and process data on the phenomena, illnesses and conditions of the records of čl. 8 and report every half-year and every year to the institutes of public health on the content of the records", PLAN, {"reports_per_year_half_yearly": 2, "reports_per_year_annual": 1}, "čl. 8")
    a("59-1", DE, HIFS, "are responsible for health statistics research to follow, assess and analyse health insurance in the Federation and the financing of health care")
    a("59-2", OB, UNITS, "continuously collect and process data from the records on health insurance and report every half-year and every year to the health insurance institutes on their content", PLAN, {"reports_per_year_half_yearly": 2, "reports_per_year_annual": 1}, ["čl. 8 st. 1", "čl. 34"])
    a("60-1", PE, f"{IPH}; {HIFS}", "collect also other data on the health care of the population and health insurance", "for epidemiological and other population research")
    a("60-2", OB, HCP, "deliver also the other data asked for", ["on the request of the institutes of st. 1 or of the institutions competent for health statistics research", "in accordance with special laws"], refs="čl. 60 st. 1")
    a("61-1", OB, UNITS, "deliver the necessary data to the institutions competent for health statistics research, for timely measures", "special circumstances in health care whose data the records of this Law do not cover")
    a("61-2", CO, MIN, "regulate by a rulebook the form, content and time limits of delivering the data of st. 1", "on the proposal of the federal institute of public health", refs="čl. 61 st. 1")
    a("62-1", OB, f"{UNITS}; institutions competent for health statistics research", "deliver to the Ministry data from the medical documentation and health reports", "on the Ministry's request")
    a("62-2", PR, f"{UNITS}; institutions competent for health statistics research", "deliver to the Ministry personal data of the individual with the data of st. 1", "except under st. 3", refs=["čl. 62 st. 1", "čl. 62 st. 3"])
    a("62-3", PE, f"{UNITS}; institutions competent for health statistics research", "deliver also personal data to the Ministry", ["exceptionally", "an obligation of the Ministry under the law cannot be carried out with anonymous data"], refs="čl. 62 st. 1")
    a("63-1", PE, "individuals to whom the data relate", "use the data contained in the medical documentation", ["to exercise their rights", "in accordance with special laws"])
    a("63-2", DE, "law on the protection of personal data", "applies to collecting, processing and giving the personal data contained in the records", ["unless this Law provides otherwise", "the law cited (49/06, 76/11) was replaced by the Zakon o zaštiti ličnih podataka 12/25 (state/zakon-o-zastiti-licnih-podataka)"], refs=ZZLP)
    a("63-3", OB, UNITS, "keep secret the data from patients' medical documentation processed and delivered for the individual and collective periodic reports or processed for the records", ["the provision names no body ('zagarantirana je tajnost')", "reference as printed: 'izvještaje iz stava 1. ovog člana' (st. 1 names no reports; they are in čl. 54 and 56)"], refs="čl. 63 st. 1")
    a("63-4", OB, HCP, "guard the patients' medical documentation from unauthorised access, copying and abuse, whatever the form in which the data are kept (paper, microfilm, optical and laser discs, magnetic media, electronic records and others)", "in accordance with the law")
    a("63-5", PE, "health worker, health associate", "be released from the duty to keep the data secret", ["only on a written or otherwise clearly and unambiguously expressed consent of the patient, or on the request of the prosecutor's office or of the court in court proceedings", "in accordance with the laws on criminal procedure, civil procedure and the rights of patients"],
      refs=["Zakon o krivičnom postupku Federacije Bosne i Hercegovine", "Zakon o parničnom postupku", PATIENT])
    a("64-1", OB, HCP, "keep the medical documentation for 10 years from the last entry of data", ["except the dental file, the health file and the medical history", "the provision names no body ('čuva se')"], {"retention_years": 10}, quote="Medicinska dokumentacija čuva se 10 godina od posljednjeg unosa podataka")
    a("64-1", OB, HCP, "keep the dental file permanently", quote="stomatološkog kartona koji se čuva trajno")
    a("64-1", OB, HCP, "keep the health file and the medical history for 10 years after the patient's discharge from hospital", values={"retention_years": 10}, quote="zdravstvenog kartona i historije bolesti koji se čuvaju 10 godina nakon otpuštanja pacijenta iz bolnice")
    a("64-2", OB, HCP, "keep the medical documentation in written and electronic form", "in accordance with this Law and the law on archive material", refs="Zakon o arhivskoj građi Federacije Bosne i Hercegovine (Službene novine FBiH 45/02)")


def supervision(n):
    a = n.add
    a("65-1", CO, "supervisory authority (competent inspection administration; nadležna uprava za inspekcije)", "supervise the application of this Law and the regulations adopted under it")
    a("65-2", CO, INSP, "do the health inspection of st. 1", refs=["čl. 65 st. 1", ZZZ, INSPECT])
    for item, action in enumerate((
            "follow and study the keeping, collection, processing, use, protection and storage of the data of the records",
            "supervise the legality of the work of health care institutions, private practices, health workers and health associates in applying this Law and the regulations adopted under it",
            "consider submissions of legal and natural persons on its supervision and inform them in writing of the actions and measures taken",
            "take preventive measures, ordered by a decision (rješenje), against harmful consequences of shortcomings and irregularities in applying this Law"), 1):
        a("66", CO, INSP, action, refs="čl. 65 st. 2", quote=n.item("66", f"{item})"))
    n.covered("66", "each of the four items has its norm.")
    for item, action in {
            "a": "order the keeping of the prescribed records", "b": "forbid entering data in the records in an unlawful way", "c": "forbid persons who are not competent to keep medical documentation", "d": "order the keeping of medical documentation",
            "e": "order the delivery of reports in the prescribed form, content and time limits", "f": "forbid the work of an institution or private practice that does not keep the prescribed records or medical documentation as this Law and its bylaws prescribe, or does not store the medical documentation for the time this Law sets",
            "g": "forbid the work of a health worker or health associate who keeps the medical documentation inaccurately, incompletely or late", "h": "order other measures within the inspector's competence"}.items():
        a(f"67-1-t{item}", CO, INSP, action, ["during the inspection of a health care institution or private practice", "a right and a duty (ima pravo i obavezu)"])
    n.review.append({"provision": "čl. 67 st. 1", "status": "covered", "norms": [x["id"] for x in n.out if x["article"].startswith("čl. 67 st. 1 tač.")], "note": "Read: the lead-in ('ima pravo i obavezu preduzeti sljedeće mjere'); each of the eight items has its norm.", "issue": "MH-2168"})
    a("67-2", OB, INSP, "inform the competent administrative body of irregularities or breaches of regulations and ask it to start a procedure and take the prescribed measures", "the inspector is not competent to act directly")
    a("67-3", OB, INSP, "issue a decision (rješenje) on the facts established", refs=["čl. 67 st. 1", INSPECT, "Zakon o upravnom postupku (Službene novine FBiH 2/98, 48/99; fbih/zakon-o-upravnom-postupku)"])
    days = {"deadline_days": 8, "deadline_from": "receipt of the decision"}
    a("68-1", PE, "party", "appeal against the decision of a cantonal health inspector to the director of the Federal Administration for Inspection Affairs", "within eight days of receipt", days)
    a("68-2", PE, "party", "appeal against the decision of a federal health inspector to the Ministry", "within eight days of receipt", days)
    a("68-3", DE, "decision of the Ministry on an appeal against a federal health inspector's decision", "is final in the administrative procedure; an administrative dispute can be started against it", refs=["čl. 68 st. 2", "Zakon o upravnim sporovima (Službene novine FBiH 9/05)"])
    a("69-1", OB, INSP, "file, besides the decision within the inspector's competence, a request to start misdemeanour proceedings or a report of a criminal offence", ["reasonable suspicion that a misdemeanour or criminal offence was committed", "without delay, at the latest within 15 days of the end of the inspection"], {"deadline_days": 15, "deadline_from": "end of the health inspection"})
    a("69-2", OB, "authority with which the request or report was filed", "inform the competent ministry of health of the outcome of the proceedings", refs="čl. 69 st. 1")


def fines(n):
    a = n.add
    big, person, small = {"fine_min_km": 10000, "fine_max_km": 15000}, {"fine_min_km": 500, "fine_max_km": 3000}, {"fine_min_km": 300, "fine_max_km": 1500}
    seventy = [("not keep the prescribed records of čl. 8 st. 1", ["čl. 8 st. 1"]), ("not enter the compulsory data in the records, or not at least the prescribed content", ["čl. 9", "čl. 34"]),
               ("not keep the record in the prescribed manner and form", ["čl. 35", "čl. 36", "čl. 37"]), ("not secure the signature and confirmation of findings, results of examinations and other services in the documentation", ["čl. 41"]),
               ("not keep the medical documentation in the prescribed form, content and manner and by the competent person", ["čl. 42", "čl. 52"]), ("not secure and use the prescribed forms for keeping records, or not keep them as prescribed", ["čl. 53", "čl. 54"]),
               ("not deliver the reports to the competent institution in the prescribed form, content and time limits", ["čl. 58", "čl. 61"]), ("not deliver the necessary data to the Ministry in time and in the prescribed content", ["čl. 62"]), ("not store the medical documentation for the time set by this Law", ["čl. 64"])]
    for i, (action, refs) in enumerate(seventy, 1):
        a("70-1", PR, HCI, f"(item {i}) {action}", "misdemeanour", big, refs, n.item("70-1", f"{i}."))
    n.covered("70-1", "each of the nine items has its norm.")
    a("70-2", PR, "responsible person (in the legal person)", "commit a misdemeanour of st. 1", "misdemeanour", person, "čl. 70 st. 1")
    a("70-3", PR, "private practice (nosilac privatne prakse)", "commit a misdemeanour of st. 1", "misdemeanour", small, "čl. 70 st. 1")
    a("70-4", PR, "health worker, health associate", "commit a misdemeanour of st. 1 items 4 and 5 (signature and confirmation; medical documentation)", "misdemeanour", {"fine_min_km": 250, "fine_max_km": 1000}, "čl. 70 st. 1")
    other = "legal person (other than those of čl. 70; pravno lice)"
    for i, (action, refs) in enumerate([("not keep the prescribed records of čl. 9, 10, 11, 22, 30 and 34", ["čl. 9", "čl. 10", "čl. 11", "čl. 22", "čl. 30", "čl. 34"]), ("not enter the compulsory data in the records of čl. 9, 10, 11, 22 and 30, or not at least the prescribed content", ["čl. 9", "čl. 10", "čl. 11", "čl. 22", "čl. 30"]),
                                       seventy[2], seventy[6], seventy[7], seventy[8]], 1):
        a("71-1", PR, other, f"(item {i}) {action}", "misdemeanour", big, refs, n.item("71-1", f"{i}."))
    n.covered("71-1", "each of the six items has its norm.")
    a("71-2", PR, "responsible person (in the legal person)", "commit a misdemeanour of st. 1", "misdemeanour", person, "čl. 71 st. 1")
    a("71-3", PR, "natural person whose activity requires records and reports under this Law", "commit a misdemeanour of st. 1 items 1 to 5", "misdemeanour", small, "čl. 71 st. 1")


def final(n):
    a = n.add
    a("72-1", OB, MIN, "adopt the bylaws on: the ID marking of medicines (čl. 26 st. 3); the content and keeping of the health insurance records and the time limits of reports (čl. 34); the form and content of the basic medical documentation (čl. 42 st. 2); the individual report forms and auxiliary forms (čl. 55 st. 1); the delivery and form of the collective reports (čl. 56 st. 3); "
      "the health information system (čl. 57 st. 3); the data in special circumstances (čl. 61 st. 2)", ["within 12 months of the entry into force of this Law (11. 5. 2012)", "reference as printed: 'član 34. stav 2.' (the minister's rulebook is in st. 3)"], {"deadline_months": 12, "deadline_from": "entry into force"},
      ["čl. 26 st. 3", "čl. 34 st. 2", "čl. 42 st. 2", "čl. 55 st. 1", "čl. 56 st. 3", "čl. 57 st. 3", "čl. 61 st. 2"])
    n.covered("72-1", "the action names all seven indents.")
    a("72-2", OB, MIN, "put in the regulations of st. 1 provisions that guarantee equal opportunities, forbid discrimination on the ground of sex and secure that the data and information are, as a rule, sorted by sex", refs="čl. 72 st. 1")
    a("72-3", DE, "implementing regulations on records in health care applied in the Federation before the entry into force of this Law", "apply until the regulations of st. 1 are adopted", "except provisions contrary to this Law", refs="čl. 72 st. 1")
    a("73", DE, "this Law", "applies accordingly (shodno) to the health insurance records kept by health insurance institutes, health care institutions, private practices and other persons who must deliver data from the records of čl. 34", refs=["čl. 34", ZZO])
    a("74", OB, UNITS, "enter, keep and process the facts and data and deliver the reports continuously, on the basis of uniform prescribed programmes for electronic processing", ["as a rule (po pravilu)", "the provision names no body ('obavlja se')"])
    a("75", OB, UNITS, "align their organisation and business with this Law and the regulations adopted under it", "within 16 months of the entry into force of this Law (11. 5. 2012)", {"deadline_months": 16, "deadline_from": "entry into force"})
    a("76", DE, "law on records in health care taken over from the Republic (Službeni list RBiH 2/92, 13/94)", "ceases to apply on the day this Law enters into force", "except the regulations of čl. 72 st. 3: the Instruction on uniform methodological principles and statistical standards for keeping records in health care (Službeni list SFRJ 13/79)", refs="čl. 72 st. 3")
    n.covered("76", "the condition names the one indent.")
    a("77", DE, "this Law", "enters into force on the eighth day after publication in the Službene novine Federacije BiH", "published on 3. 5. 2012, in force on 11. 5. 2012")


if __name__ == "__main__":
    law = Law(SLUG)
    for part in (general, records, documentation, use, supervision, fines, final):
        part(law)
    law.write()
