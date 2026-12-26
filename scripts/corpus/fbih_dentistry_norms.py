#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH Zakon o stomatološkoj djelatnosti (MH-2281).

  python3 scripts/corpus/fbih_dentistry_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl. Run it again after a rebuild: it overwrites both files.
"""
import re

from fbih_dentistry import SLUG
from fbih_veterans_pensions_honours_norms import Laws

OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"
HCP = "health care provider (zdravstvene ustanove i privatne prakse koje obavljaju stomatološku djelatnost)"
HCI = "health care institution (zdravstvena ustanova koja obavlja stomatološku djelatnost)"
WORKERS = "health worker (dental workers; stomatološki radnici)"
DENT = "health worker (doctor of dentistry; doktor stomatologije)"
PDENT = "health worker (doctor of dentistry in private practice; doktor stomatologije koji obavlja privatnu praksu)"
SPEC = "health worker (doctor of dentistry, specialist; doktor stomatologije-specijalista)"
NURSE = "health worker (dental nurse-technician; stomatološka sestra - tehničar)"
TECH = "health worker (dental technician; zubni tehničar)"
MIN = "minister (federal minister of health; federalni ministar zdravstva)"
FIPH = "institute of public health (Zavod za javno zdravstvo Federacije BiH)"
IPH = "institute of public health (federal and cantonal; zavodi za javno zdravstvo)"
FCH = "chamber (Federal dental chamber; Federalna stomatološka komora)"
CH = "chamber (competent dental chamber; nadležna stomatološka komora)"
MOH = "ministry (competent ministries of health; nadležna ministarstva zdravstva)"
BOARD = "chamber (Committee for expert supervision of the Federal dental chamber; Odbor za vršenje stručnog nadzora)"
INSP = "health inspector (cantonal and federal health inspection; zdravstvena inspekcija)"
SUPER = "health worker (doctor of dentistry carrying out expert supervision; doktor stomatologije koji vrši stručni nadzor)"
CARE = "dental care (stomatološka zaštita)"
ACT = "dental activity (stomatološka djelatnost)"
ZZZ = "Zakon o zdravstvenoj zaštiti (Službene novine FBiH 46/10; fbih/zakon-o-zdravstvenoj-zastiti)"
ZZO = "Zakon o zdravstvenom osiguranju (Službene novine FBiH 30/97, 7/02, 70/08, 48/11; fbih/zakon-o-zdravstvenom-osiguranju)"
PATIENT = "Zakon o pravima, obavezama i odgovornostima pacijenata (Službene novine FBiH 40/10)"
PHARM = "Zakon o apotekarskoj djelatnosti (Službene novine FBiH 40/10; fbih/zakon-o-apotekarskoj-djelatnosti)"
MEDS = "Zakon o lijekovima i medicinskim sredstvima (Službeni glasnik BiH 58/08)"
INF = "Zakon o zaštiti stanovništva od zaraznih bolesti (Službene novine FBiH 29/05)"
RECORDS = "regulations on records in health care (propisi o evidencijama u oblasti zdravstva; Zakon o evidencijama u oblasti zdravstva, 37/12)"
AKAZ = "regulations on the system of improving quality and safety and on accreditation in health care"
MOTHERS = "children, young people and women during pregnancy and motherhood"
FORCE = "entry into force of this Law (11. 5. 2012)"


class Law(Laws):
    def provision(self, article):
        name, st, item = re.fullmatch(r"(čl\. \d+)(?: st\. (\d+))?(?: tač\. (\d+))?", article).groups()
        text = self.text[name][int(st) - 1 if st else 0]
        return next(x for x in text.split("\n") if x.startswith(f"{item}) ")) if item else text

    def add(self, article, *args, **kwargs):
        m = re.fullmatch(r"(\d+)(?:-(\d+))?(?:-t(\d+))?", article)
        if bool(m[2]) != (len(self.text[f"čl. {m[1]}"]) > 1):
            raise SystemExit(f"{article}: paragraph number missing, or not needed")
        super().add(self.name(article), *args, **kwargs)

    @staticmethod
    def name(short):
        m = re.fullmatch(r"(\d+)(?:-(\d+))?(?:-t(\d+))?", short)
        return f"čl. {m[1]}" + (f" st. {m[2]}" if m[2] else "") + (f" tač. {m[3]}" if m[3] else "")

    def lines(self, article):
        return self.provision(self.name(article)).split("\n")[1:]

    def covered(self, article, note):
        super().covered(article, note)
        self.review[-1]["issue"] = "MH-2281"

    def dashes(self, article, modality, addressee, items):
        """One norm for each indent; an item is an action or (action, conditions, refs)."""
        rows = self.lines(article)
        if len(rows) != len(items):
            raise SystemExit(f"{article}: {len(rows)} indents, {len(items)} norms")
        for i, (row, item) in enumerate(zip(rows, items), 1):
            action, conditions, refs = item if isinstance(item, tuple) else (item, (), ())
            self.add(article, modality, addressee, f"(item {i}) {action}", conditions, refs=refs, quote=row)
        self.covered(article, f"each of the {len(rows)} indents has its norm.")

    def points(self, article, modality, addressee, items, conditions=(), values=None, refs=()):
        """One norm for each item 'N)'; an item is an action or (action, refs)."""
        rows = self.lines(article)
        if len(rows) != len(items):
            raise SystemExit(f"{article}: {len(rows)} items, {len(items)} norms")
        for i, item in enumerate(items, 1):
            action, more = item if isinstance(item, tuple) else (item, refs)
            self.add(f"{article}-t{i}", modality, addressee, action, conditions, values, more)


def general(n):
    a = n.add
    a("1", DE, "this Law", "governs the principles, measures, organisation and carrying out of the dental activity, the holders of social care for the oral health of the population, the rights and duties of persons in giving and using dental care, and the content, manner and supervision of the dental activity in the Federation")
    a("2-1", DE, ACT, "is the part of the health activity of special interest for the Federation carried out at all levels of health care: social, group and individual measures, services and activities for keeping and improving oral health, preventing, detecting early and treating disease, nursing and rehabilitation, and the use of health technologies in dentistry")
    a("2-2", DE, ACT, "is carried out in two organisational forms: a health care institution; the private practice of a doctor of dentistry or of a doctor of dentistry, specialist", refs=["čl. 2 st. 1", "čl. 27"])
    n.covered("2-2", "the action names both indents.")
    a("2-3", OB, WORKERS, "give the dental activity by modern procedures and technologies and by following the achievements of dental science", "doctors of dentistry, specialists, dental nurses-technicians and dental technicians", refs="čl. 2 st. 2")
    a("3-1", PE, "any person", "have dental care and the possibility of the highest attainable level of oral health", "in line with this Law, the laws on health care and on health insurance and the regulations under them", refs=[ZZZ, ZZO])
    a("3-2", OB, "any person", "take care of their own oral health")
    a("4-1", PR, "any person", "discriminate on the ground of race, skin colour, sex, language, religion or belief, political and other conviction, national and social origin", "in acts done under this Law and the regulations under it")
    a("4-2", DE, "masculine or feminine grammatical terms in this Law and the regulations under it", "include both sexes")
    a("5-1", OB, "Federation, canton, municipality, employer and individual", "realise social care for the oral health of the population")
    n.points("5-2", OB, "Federation, canton, municipality, employer and individual (social care for oral health)", [
        "secure dental care that covers keeping and improving oral health and finding and suppressing risk factors for diseases of the teeth and mouth",
        "secure dental care that covers the promotion of healthy ways of life that help oral health",
        "secure dental care that covers preventive programmes for children, young people and pregnant women, with the repair of the teeth of preschool children",
        "secure dental care that covers preventing, suppressing and detecting early diseases of the teeth and mouth",
        "secure dental care that covers timely diagnostics, treatment and rehabilitation of the ill and injured",
        "secure dental care that covers the information the population or an individual needs to act responsibly and realise the right to health, oral health included"], refs="čl. 5 st. 1")
    a("5-3", OB, "institutes of public health in the Federation, health care institutions, clinics of the dental faculty and private practices of doctors of dentistry and specialists", "carry out the dental care of st. 2", refs="čl. 5 st. 2")
    a("5-4", PE, "special regulations on primary education", "make the dental care of st. 2 item 3 a precondition for enrolling children in primary school", refs="čl. 5 st. 2 tač. 3")


def care(n):
    a = n.add
    a("6", DE, "social care for oral health at the level of the Federation", "is made of measures that create the conditions for dental care and that align the working and development of the dental care system of the Federation")
    n.points("7-1", OB, "Federation (social care for oral health)", [
        "set priorities, plan and adopt special programmes for carrying out dental care", "adopt laws and bylaws within the competence of the Federation",
        "regulate and lead health policy and carry out the reform through strategic development plans",
        "lead a health policy that encourages healthy habits of the population for the best level of oral health",
        "secure the conditions for educating the population on oral health, with special stress on children, young people and women in pregnancy and motherhood",
        "secure the conditions for an integrated health information system in dentistry as part of the single health information system in the Federation",
        "secure the conditions for the professional training of dental workers", "develop research in dentistry", "set up a system of improving the quality and safety of dental care",
        "cooperate with humanitarian and professional organisations, dental chambers, unions and associations in developing dental care"], refs="čl. 6")
    a("7-2", OB, "Federation", "realise social care for the oral health of its inhabitants, above all children, young people and pregnant women, by specific preventive and curative measures")
    a("7-3", CO, MIN, "adopt the measures of st. 2", ["on the proposal of the institute of public health of the Federation", "within six months of the entry into force of this Law (čl. 65 st. 1)"], refs=["čl. 7 st. 2", "čl. 65 st. 1"])
    a("7-4", OB, FIPH, "obtain the expert opinion of the Federal dental chamber on the proposal of the measures of st. 3", refs="čl. 7 st. 3")
    n.points("8-1", OB, "Federation (federal budget)", [
        ("secure funds for the social care for oral health of čl. 7", "čl. 7"), "secure funds for programming, aligning, carrying out and following health education of the population in dentistry",
        f"secure funds for programmes of preventive dental care of {MOTHERS}, with the repair of the teeth of preschool children",
        ("secure funds for other tasks within its competence under this Law, the regulations under it and the laws on health care and on health insurance", [ZZZ, ZZO])],
        "as far as the revenue of the federal budget and the Government's priorities in the fiscal year allow (čl. 8 st. 2)")
    a("8-2", DE, "financing of the activities of st. 1", "depends on the revenue side of the federal budget for the fiscal year and the priority policies of the Government of the Federation", refs="čl. 8 st. 1")
    n.points("9-1", OB, "canton (social care for oral health)", [
        "follow the oral health of the population and the work of health care institutions in dentistry in the canton and care for the carrying out of the priority programmes",
        "create the conditions for accessible and even use of dental care in the canton", "set up a system of improving the quality and safety of dental care",
        f"plan and realise cantonal programmes for improving oral health, above all of {MOTHERS}",
        "carry out the epidemiological, health statistics and social medicine activity to improve oral health and prevent disease", "secure the examination of deceased persons for dental forensic purposes",
        "cooperate with humanitarian and professional organisations, dental chambers, unions and associations in developing dental care in the canton"])
    a("9-2", PE, "canton", "adopt special programmes of dental care for categories of the population or diseases specific to the canton", ["no special programme of health care was adopted for them at the federal level", "in line with its means"])
    revenue = "as far as the revenue of the cantonal budget and the priorities of the cantonal government in the fiscal year allow (čl. 10 st. 2)"
    insured = "at the charge of compulsory health insurance and other sources, under the law on health insurance (čl. 10 st. 3)"
    for i, (action, condition, refs) in enumerate([
            ("secure funds for the social care for oral health of čl. 9", revenue, "čl. 9"), ("secure funds for emergency dental help", insured, ()),
            ("secure funds for polyvalent dental care in the community", ["within the scope and kind of rights from compulsory health insurance", insured], ()),
            (f"secure funds for the preventive dental care of {MOTHERS}", revenue, ()), (f"secure funds for the specific dental care of {MOTHERS}", insured, ())], 1):
        a(f"10-1-t{i}", OB, "canton (cantonal budgets)", action, condition, refs=refs)
    a("10-2", DE, "financing of the activities of st. 1 items 1 and 4", "depends on the revenue side of the cantonal budget for the fiscal year and the priority policies of the cantonal government", refs=["čl. 10 st. 1 tač. 1", "čl. 10 st. 1 tač. 4"])
    a("10-3", OB, "health insurance fund (compulsory health insurance) and other sources", "finance the activities of st. 1 items 2, 3 and 5", "in the manner and under the conditions of the law on health insurance and the regulations under it", refs=["čl. 10 st. 1 tač. 2", "čl. 10 st. 1 tač. 3", "čl. 10 st. 1 tač. 5", ZZO])
    a("11", OB, "municipality", "assess the work of the health care institutions and private practices of the dental activity and the quality of dental services, and secure funds for improving them", ["by the needs of the population and the means of the unit of local self-government", "in line with the regulations on the principles of local self-government"])
    a("12", DE, "provisions of the law on health care on social care for health at the level of the employer and of the individual and for public health", "apply accordingly (shodno) in this Law", refs=ZZZ)
    a("13", DE, "provisions of the law on health care on human rights and values and the rights of patients, and the law on the rights, duties and responsibilities of patients", "apply accordingly (shodno) in this Law", refs=[ZZZ, PATIENT])
    a("14", DE, "provisions of the law on health care on the principles of health care", "apply accordingly (shodno) in this Law: accessibility, fairness, solidarity, comprehensiveness, continuity, specialised approach, constant improvement of quality, efficiency", refs=ZZZ)
    n.points("15-1", DE, "measures of dental care (mjere stomatološke zaštite)", [
        "are health education with raising general knowledge of oral health", "are finding and removing the causes of oral diseases, treatment and rehabilitation, and preventing and suppressing infectious, chronic, mass non-infectious (caries) and malignant diseases",
        "are the prevention of caries in preschool and school children, young people and pregnant women, and of other anomalies of the teeth, oral tissue and dental bone",
        "are the treatment and oral and dental rehabilitation of the ill, of physically and mentally handicapped and of injured persons",
        "are securing whole (preventive, curative, rehabilitative) dental care of children and young people and of women in pregnancy and motherhood",
        ("are the supply of oral and dental medicines and other medical devices for the dental activity", [MEDS, PHARM]), "are the examination of deceased persons for dental forensic purposes"])
    a("15-2", OB, "canton", "carry out the measures of st. 1", "the provision names no body ('provode se na nivou kantona')", refs="čl. 15 st. 1")


def activity(n):
    a = n.add
    a("16-1", CO, WORKERS, "carry out the dental activity", "doctors of dentistry, specialists, dental nurses-technicians and dental technicians")
    n.points("16-2", DE, ACT, [
        "covers dental health education and counselling", "covers the examination that finds disease of the teeth and mouth, the planning and assessment of the condition by dental medical devices, and dental treatment: preventive, therapeutic, restorative, rehabilitative and aesthetic",
        "covers preventing and suppressing diseases of the teeth and mouth", ("covers prescribing medicines and medical devices under the pharmacy law", PHARM),
        ("covers issuing medical certificates under the law on health care and other special laws", ZZZ), ("covers continuous professional education under the law on health care and the rules of the federal dental chamber", ZZZ),
        "covers other tasks in line with this Law and the laws on health care"], refs="čl. 16 st. 1")
    a("17-1", DE, ACT, "is the organised giving of dental care by dental workers in health care institutions or private practice, by professional dental doctrine and with health technology", "under the conditions of this Law, the law on health care and the regulations under them", refs=ZZZ)
    a("17-2", DE, ACT, "is carried out as primary, specialist and consultative, and hospital activity and as public health activity")
    a("17-3", DE, "funds for the dental activity of st. 1 and 2", "come from health insurance contributions, cantonal budgets as far as they allow in the fiscal year, the users' share in the costs in part or whole, and other sources", "in the manner and under the conditions of the law on health insurance", refs=["čl. 17 st. 1", "čl. 17 st. 2", ZZO])
    a("18", DE, ACT, "is carried out at the primary, secondary and tertiary level of health care and at the level of the federal and cantonal institutes of public health")
    a("19-1", DE, "dental care at the primary level", "covers polyvalent dentistry (dentistry in the community); children's and preventive dental care; dental diagnostics; following the condition of the teeth and mouth of the inhabitants and proposing measures; prevention, treatment and rehabilitation of diseases and injuries of the teeth and mouth; "
      f"finding risk factors; specific preventive dental care of {MOTHERS}; measures promoting breastfeeding")
    n.covered("19-1", "the action names all eight indents.")
    a("19-2", OB, "organisers of dental care at the primary level", "organise it so that it is accessible to users in the municipality of their residence (prebivalište)", "the provision names no body")
    a("19-3", OB, "organisers of dental care at the primary level", "develop and improve an approach friendly to young people", "the provision names no body")
    a("19-4", PE, "health care institution (primary level, with the status of a teaching institution and an approval for teaching)", "organise and carry out teaching and research in dentistry", "approval issued under the law on health care", refs=ZZZ)
    a("19-5", CO, MIN, "consent to the teaching plans and programmes of st. 4", refs="čl. 19 st. 4")
    a("20-1", OB, "health care provider (dental activity at the primary level)", "carry it out in a team of at least a doctor of dentistry and a dental nurse-technician", values={"dentist_count_min": 1, "dental_nurse_count_min": 1})
    a("20-2", CO, "health worker (doctor of dentistry, dental nurse-technician and dental technician)", "do the work of the dental activity at the primary level")
    a("20-3", PE, SPEC, "do the work of the dental care of children at the primary level", ["specialists in polyvalent dentistry, children's and preventive dentistry, orthodontics and other dental specialists", "by the needs of the population", "with the consent of the cantonal minister of health"])
    a("20-4", OB, "health worker (dental teams of st. 1)", "cooperate with the teams of family medicine, paediatricians, gynaecologists and other specialists by the need of the single patient", refs="čl. 20 st. 1")
    a("21-1", DE, "dental activity at the secondary level", "covers the specialist and consultative and the hospital activity in dentistry", "in line with the regulations on health care and on health insurance", refs=[ZZZ, ZZO])
    a("21-2", PE, "health care institution (secondary level)", "organise and carry out teaching and research in dentistry", "the provision names no body")
    a("21-3", CO, MIN, "consent to the teaching plans and programmes of st. 2", refs="čl. 21 st. 2")
    a("22", DE, "specialist and consultative dental activity at the secondary level", "is the part of the dental activity that supports the primary level by services outside hospital, to solve more dental problems of patients and use the resources more rationally")
    a("23-1", DE, "dental activity at the tertiary level", "covers the most complex forms of dental care of the specialist and consultative and hospital activity, research, and teaching under a contract for the dental faculty")
    a("23-2", CO, MIN, "consent to the teaching plans and programmes of st. 1", refs="čl. 23 st. 1")
    a("24-1", OB, "health care institution (hospital; bolnička zdravstvena ustanova)", "secure maxillofacial surgery, a specialist branch of the dental and medical activity", "the provision is worded passively ('osigurava se u okviru bolničkih zdravstvenih ustanova')")
    a("24-2", DE, "hospital activity of maxillofacial surgery", "covers diagnosing, treating and rehabilitating dental diseases, conditions and injuries, nursing, stay and food of patients in hospitals")
    a("25-1", CO, IPH, "carry out the public health activity in dentistry: statistical research to assess the condition of the teeth and mouth of the population, and the organisation of dental care")
    a("25-2", CO, "institutes of public health, health care institutions, private practices, schools and faculties of dental orientation, professional dental associations and dental chambers", "carry out the activities of st. 1", refs="čl. 25 st. 1")
    a("26", OB, "health care institution (primary, secondary and tertiary, carrying out the dental activity)", "set up a single system of referring patients from one level of health care to another", "applying čl. 109 of the law on health care", refs=["čl. 14", f"{ZZZ} čl. 109"])
    a("27", PE, "health care institution; private practice of a doctor of dentistry or of a specialist", "carry out the dental activity")
    n.covered("27", "the addressee names both indents.")
    a("28-1", PE, "health care institution (dom zdravlja; ustanova za hitnu medicinsku pomoć; stomatološka poliklinika, independent or part of a hospital; zavod; institutions of tertiary care)", "carry out dental care")
    n.covered("28-1", "the addressee names all five indents.")
    a("28-2", CO, "clinics of the dental faculty (klinike stomatološkog fakulteta)", "carry out dental care for the needs of teaching and dental care paid by compulsory health insurance", "under a contract with the competent health insurance institute and the laws on health care and on health insurance", refs=[ZZZ, ZZO])


def practice(n):
    a = n.add
    a("29-1", PE, "health worker (doctor of dentistry, or doctor of dentistry, specialist)", "carry out a private practice in the dental activity", "in the manner and under the conditions of the law on health care and the regulations under it", refs=ZZZ)
    a("29-2", DE, "private practice of st. 1", "is carried out in private polyvalent dental surgeries or private specialist dental surgeries, with or without a dental laboratory (zubotehnički laboratorij)", refs="čl. 29 st. 1")
    a("29-3", PE, TECH, "do the work of private practice in a dental laboratory", ["by the instructions and under the expert supervision of a doctor of dentistry", "in the manner and under the conditions of the law on health care and the regulations under it"], refs=ZZZ)
    a("30-1", PE, PDENT, "have one dental surgery with at most two functional dental units (funkcionalne stomatološke jedinice)", values={"surgeries_count_max": 1, "dental_units_count_max": 2})
    a("30-1", PR, PDENT, "have more than one dental surgery", values={"surgeries_count_max": 1}, quote="Doktor stomatologije može imati samo jednu stomatološku ordinaciju")
    a("30-2", OB, PDENT, "employ full time a dental technician with a passed professional exam and a licence of the competent dental chamber", "founds a dental laboratory for the needs of the own private practice", {"dental_technician_count_min": 1})
    a("30-3", PE, PDENT, "employ one more doctor of dentistry during one working time (u toku jednog radnog vremena) for the work in the second functional dental unit", "the surgery has two functional dental units (st. 1)", {"employed_dentists_per_working_time_max": 1}, "čl. 30 st. 1")
    a("31-1", DE, "dental surgery (stomatološka ordinacija)", "is the basic organisational and working unit that meets the conditions of space, equipment and staff of the law on health care and the regulations under it", refs=ZZZ)
    a("31-2", OB, DENT, "do the work in the dental surgery in person, as the holder of its professional and organisational work")
    a("32-1", PE, PDENT, "join in a group private practice", "in the manner and under the conditions of the law on health care and the regulations under it", refs=ZZZ)
    a("32-2", DE, "doctor of dentistry in a group private practice", "keeps independence and own responsibility in the work", refs="čl. 32 st. 1")
    a("33", OB, f"{HCP} and dental workers", "keep and store the prescribed dental records", "in line with the regulations on records in health care", refs=RECORDS)
    a("34", DE, "provisions of the law on health care and the regulations under it on private practice", "apply accordingly (shodno) in this Law: rights and duties of health workers in private practice, group private practice, approval, temporary suspension and end of private practice, income in private practice, advertising of health services, additional work of health workers", refs=ZZZ)


def workers(n):
    a = n.add
    a("35-1", DE, "dental workers (stomatološki radnici)", "are persons with an education of dental orientation who directly give dental services")
    a("35-2", DE, "dental workers (stomatološki radnici)", "are the doctor of dentistry; the doctor of dentistry, specialist; the dental nurse-technician; the dental technician")
    n.covered("35-2", "the action names all four indents.")
    a("36-1", DE, "doctor of dentistry (doktor stomatologije)", "is a person who has completed the dental faculty")
    a("36-2", DE, "doctor of dentistry, specialist (doktor stomatologije-specijalista)", "is a person who has completed the dental faculty and passed the specialist exam in a dental discipline")
    a("36-3", DE, "dental nurse-technician and dental technician", "are persons who have completed a secondary school of dental orientation")
    n.dashes("37-1", OB, "health worker (doctor of dentistry, dental nurse-technician and dental technician)", [
        "hold the diploma of the dental faculty, or of the secondary school of dental orientation for the title, to carry out the dental activity", "have passed the professional exam in the title, to carry out the dental activity",
        "be a citizen of Bosnia and Herzegovina, to carry out the dental activity", "have legal capacity, to carry out the dental activity", "hold a licence for work issued by the competent dental chamber, to carry out the dental activity"])
    a("37-2", PE, "foreign nationals", "carry out the dental activity in the Federation without the conditions of st. 1 indents 2 and 3", "in line with this Law, the regulations on health care and on employing foreigners", refs="čl. 37 st. 1")
    a("37-3", OB, SPEC, "have the specialisation in the field, to carry out the specialist activity")
    a("38", DE, "activity of doctors of dentistry", "covers doing independently the work of prevention, diagnostics, treatment and rehabilitation of dental diseases, injuries and conditions by modern procedures and technologies")
    a("39", DE, "activity of dental technicians", "covers making fixed and mobile dental prosthetic replacements, orthodontic appliances and other therapeutic dental prosthetic aids", "by the instructions and under the expert supervision of a doctor of dentistry")
    a("40", DE, "activity of dental nurses-technicians", "covers assisting the doctor of dentistry, keeping the hygiene of the equipment in the surgery, keeping the prescribed records and dental documentation, and other necessary accompanying work", "by the instructions and under the expert supervision of a doctor of dentistry")
    n.dashes("41", PE, WORKERS, [
        ("work in line with this Law and the regulations on health care", "in line with the means of the health system of the Federation", ()), ("be equal members of the dental team", (), ZZZ),
        ("refuse to take part in research projects", "the projects are not necessary for dental help", ()), ("refuse to do work for which they are not trained", (), ()), "organise and carry out the dental activity and have it properly valued",
        ("train by specialisation or by the continuous training of the competent dental chamber", "in line with the law on health care and the regulations under it", ZZZ),
        ("gain the honorary title primarijus", ["doctor of dentistry", "in line with the law on health care and the regulations under it"], ZZZ), "have other rights that follow from the regulations on health care"])
    n.dashes("42", OB, WORKERS, [
        "do the work professionally and ethically without fault by the rules of the profession, by modern procedures and with respect for the code of dental ethics",
        "give emergency dental help without delay, and take other patients by priority or by the waiting list", ("respect the patient's rights", (), PATIENT), ("report infectious diseases that must be reported", (), INF),
        ("report to the competent body a suspicion that the death or bodily injury of a patient came about by violence", "in line with the regulations on criminal procedure", ()),
        ("keep and store the dental documentation", "in line with the regulations on records in health care and on keeping archive material", RECORDS), ("train professionally to keep and improve the quality of the dental activity", (), ZZZ),
        "respect the principle of professional secrecy", "cooperate with the other members of the dental team, the other services of primary health care, other specialists as needed and the higher levels of dental care"])
    a("43", PR, "employer (health care institution or private practice; not named in the provision)", "employ in the posts of doctor of dentistry, dental nurse-technician and dental technician persons of another health orientation or persons without the qualifications this Law asks for")
    a("44-1", OB, WORKERS, "keep as a professional secret all they learn about the patient's health")
    a("44-1", PR, WORKERS, "give away the professional secret", quote="ne smiju je odati")
    a("44-2", PE, DENT, "give information on the patient's health", ["for the health care of the patient or their surroundings", "with the approval of the patient, of the parent or statutory representative of a minor, or of the guardian of an adult without legal capacity"], refs="čl. 44 st. 1")
    a("44-3", OB, WORKERS, "keep the professional secret also when called as a witness in criminal and civil proceedings", "in the manner and under the conditions of the regulations on criminal and civil procedure", refs="čl. 44 st. 1")
    a("44-4", DE, "provisions of the law on the rights, duties and responsibilities of patients on the secrecy of data and the rules of the competent dental chamber", "apply to the duty of secrecy too", refs=["čl. 44 st. 1", PATIENT])
    a("45", DE, "valuing of dental work", "is regulated by the labour law and a collective agreement, with regard to the length of studies, specialist and subspecialist training, work experience, continuous education for renewing the licence and the exceptional responsibility", refs="Zakon o radu (Službene novine FBiH 43/99, 32/00, 29/03)")
    a("46-1", PE, WORKERS, "carry out the dental activity without charge as humanitarian work", "with religious or non-governmental associations or on their own")
    a("46-2", OB, WORKERS, "report the activity of st. 1 to the competent dental chamber for entry in its registers", refs="čl. 46 st. 1")


def chamber(n):
    a = n.add
    a("47-1", OB, "health worker (doctors of dentistry, dental nurses-technicians and dental technicians)", "join in dental chambers as professional associations")
    a("47-2", DE, "dental chamber", "has two professional classes (strukovni razredi): of dental technicians and of dental nurses-technicians", refs="čl. 47 st. 1")
    n.covered("47-2", "the action names both indents.")
    a("47-3", OB, CH, "regulate by its statute the rights and duties of its members, the working of the professional classes, their relation and scope, and their share in the governing bodies and organisation", refs="čl. 47 st. 2")
    a("47-4", OB, MOH, "follow the work of the dental chambers as to the carrying out of the laws and health policy and propose measures for improving their work")
    a("48", DE, "law on health care and law on the equality of the sexes (Službeni glasnik BiH 16/03)", "apply accordingly (shodno) to the organisation and scope of the chambers of čl. 47", "this Law does not provide otherwise", refs=["čl. 47", ZZZ])
    a("49", PE, CH, "found, alone or with others, insurance funds for doctors of dentistry, dental nurses-technicians and dental technicians and other forms of personal and material insurance", "in line with the law on insurance companies in private insurance", refs="Zakon o društvima za osiguranje u privatnom osiguranju (Službene novine FBiH 24/05)")
    a("50-1", PE, "dental workers; any person", "form associations of dental workers, or associations for the highest attainable oral health of the population", ["voluntarily", "in line with the law on health care and the regulations on associations and foundations"], refs=ZZZ)
    a("50-2", OB, "associations of st. 1", "improve their fields by voluntary work, align professional views in them and cooperate with the competent ministries of health", refs="čl. 50 st. 1")
    a("50-3", PE, "associations of st. 1", "have support from the budgets of the canton or the Federation", "in line with the means of the budgets in the calendar year", refs="čl. 50 st. 1")
    a("50-4", CO, MOH, "supervise the legality of the work of the associations of st. 1", "each within its competence", refs="čl. 50 st. 1")


def supervision(n):
    a = n.add
    a("51-1", DE, "supervision of the work of health care institutions, private practices and dental workers", "covers internal supervision, health inspection and expert supervision by the Federal dental chamber")
    n.covered("51-1", "the action names all three indents.")
    a("51-2", PE, "outside team of authorised quality assessors", "check the quality and safety of dental services in health care institutions and private practices in the accreditation procedure", "in line with the regulations on quality, safety and accreditation", refs=[AKAZ, "čl. 51 st. 1"])
    a("52-1", OB, HCI, "carry out internal supervision of the work of its organisational units and dental workers")
    a("52-2", DE, "head of health care institution (direktor)", "is responsible for the professional work of the institution of st. 1", refs="čl. 52 st. 1")
    a("52-3", DE, "provisions of the law on health care and the regulations under it", "apply accordingly (shodno) to the internal supervision of st. 1", refs=["čl. 52 st. 1", ZZZ])
    a("53-1", CO, INSP, "carry out the health inspection of the application of this Law and the regulations under it")
    a("53-2", DE, "regulations on health care and on inspections in the Federation on the conditions for health inspectors and their rights and duties", "apply accordingly (shodno) in this Law", refs=ZZZ)
    a("54-1", CO, FCH, "carry out expert supervision of the work of doctors of dentistry, dental nurses-technicians and dental technicians")
    a("54-2", OB, FCH, "carry out the expert supervision in line with its statute and a general act on it", refs="čl. 54 st. 1")
    a("54-3", CO, MIN, "consent to the general act of st. 2", refs="čl. 54 st. 2")
    a("55-1", OB, FCH, "appoint the Committee for expert supervision of the work of dental workers")
    n.points("55-2", OB, BOARD, ["organise the training of dental workers for expert supervision", "adopt the list of the dental workers who carry out expert supervision", "adopt the professional criteria for expert supervision",
                                "draw up the proposal of the yearly programme of expert supervision", "keep the record of the supervisions carried out and the measures proposed or taken", "draw up the yearly report on the supervisions carried out",
                                "coordinate the expert supervision with the competent health inspection", "do other work under the statute and general acts of the Federal dental chamber"], refs="čl. 55 st. 1")
    a("56-1", OB, SUPER, "have at least the same degree of title as the doctor of dentistry supervised and long work experience in the profession (dugogodišnje)", "supervision of doctors of dentistry in health care institutions")
    a("56-2", OB, SUPER, "have the title of a general dentist and long work experience in the profession", "supervision in private polyvalent dental surgeries")
    a("56-3", OB, SUPER, "have the specialisation in the activity of the surgery supervised and long specialist experience", "supervision in private specialist surgeries")
    a("56-4", PE, "health worker (doctor of dentistry, or dental nurse-technician and dental technician)", "carry out the expert supervision of the work of a dental nurse-technician and dental technician")
    a("56-5", OB, "health worker (dental nurse or dental technician carrying out expert supervision)", "have at least the same degree of title as the worker supervised and long work experience in the profession", "supervision of st. 4", refs="čl. 56 st. 4")
    a("56-6", OB, "health worker (dental nurse-technician or dental technician carrying out expert supervision)", "carry it out under the expert supervision (stručna supervizija) of a doctor of dentistry", "supervision of st. 4", refs="čl. 56 st. 4")
    a("57-1", DE, "expert supervision", "can be regular and extraordinary")
    a("57-2", OB, FCH, "carry out regular expert supervision in all health care institutions and private practices", "in line with the yearly programme")
    a("57-3", OB, FCH, "carry out extraordinary expert supervision", "on a written and signed complaint against the work of a dental worker, or a request of the competent ministry of health or of other state bodies of the executive or judiciary")
    a("57-4", PE, FCH, "carry out extraordinary expert supervision on information that shows a need for it")
    a("58", OB, "dental workers in health care institutions and private practice, head of health care institution, holder of the approval for private practice", "make the expert supervision possible and give all needed data and information")
    n.points("59-1", DE, "expert supervision", ["is only on the organisation of work and manner of business in the health care institution and private practice, and the matters of items 2 to 4", "is on the professional qualifications of dental workers", "is on the continuous training of dental workers", ("is on keeping and storing the dental documentation", RECORDS)],
             "the list is exclusive ('odnosi se isključivo na')")
    a("59-2", DE, "expert supervision of st. 1", "does not mean the outside assessment of control and safety that the accreditation agency (AKAZ) carries out", refs=["čl. 59 st. 1", AKAZ])
    a("60-1", OB, FCH, "draw up a report on the supervision carried out, with the facts found and a proposal of measures", "the provision names no body")
    a("60-2", OB, FCH, "deliver the report to the competent ministry of health, the health care institution and the private practice", "the provision names no body", refs="čl. 60 st. 1")
    a("61-1", OB, FCH, "cooperate with the health inspections in the Federation in expert supervision")
    a("61-2", OB, FCH, "inform the competent health inspection of a breach of the regulations and general acts on health care", ["found in the supervision", "without delay and at the latest within 15 days"], {"deadline_days": 15, "deadline_from": "knowledge of the breach (dan saznanja)"})


def fines(n):
    a = n.add
    big, small = {"fine_min_km": 10000, "fine_max_km": 15000}, {"fine_min_km": 250, "fine_max_km": 1500}
    n.points("62-1", PR, "legal person", [
        ("deny dental care", "čl. 3"), ("not keep and store the prescribed dental records", "čl. 33"), ("carry out the dental activity without meeting the conditions of this Law and the regulations on health care", "čl. 34"),
        ("employ in the post of doctor of dentistry, dental nurse-technician or dental technician a person of another health orientation or without the needed qualifications", "čl. 43")], "misdemeanour", big)
    a("62-2", PR, "responsible person (in the legal person)", "commit a misdemeanour of st. 1", "misdemeanour", {"fine_min_km": 500, "fine_max_km": 3000}, "čl. 62 st. 1")
    a("62-3", PR, PDENT, "commit a misdemeanour of st. 1", "misdemeanour", {"fine_min_km": 500, "fine_max_km": 1500}, "čl. 62 st. 1")
    ban = "forbid the carrying out of the activity besides the fine"
    a("62-4", PE, "court (not named in the provision)", ban, "for a misdemeanour of st. 1, up to six months, to prevent future misdemeanours", {"period_months_max": 6}, "čl. 62 st. 1")
    n.points("63-1", PR, WORKERS, [
        ("not keep and store the prescribed dental records", "čl. 33"), ("carry out private dental activity without the approval of the competent body or outside its scope", "čl. 34"),
        ("carry out the dental activity without a passed professional exam and without a licence of the competent dental chamber", "čl. 37"), ("not respect the duty of professional secrecy", "čl. 44")], "misdemeanour", small)
    a("63-2", PE, "court (not named in the provision)", ban, "for a misdemeanour of st. 1, up to six months, to prevent future misdemeanours", {"period_months_max": 6}, "čl. 63 st. 1")
    a("64", PR, "natural person", "give dental care without meeting the conditions for the dental activity, or without authority", "misdemeanour", {"fine_min_km": 500, "fine_max_km": 1500})


def final(n):
    a = n.add
    a("65-1", OB, MIN, "adopt the regulation of čl. 7 st. 3", f"within six months of the {FORCE}", {"deadline_months": 6, "deadline_from": "entry into force"}, "čl. 7 st. 3")
    a("65-2", DE, "regulations on health care", "apply until the regulation of st. 1 is adopted", "they are not contrary to this Law", refs="čl. 65 st. 1")
    a("66", DE, "laws on health care, health insurance, patients' rights, medicines and medical devices, pharmacy, infectious diseases and blood and blood components, with the regulations under them", "apply accordingly (shodno) to the organisation and carrying out of the dental activity", "this Law does not provide otherwise (ako ovim zakonom nije drugačije određeno)",
      refs=[ZZZ, ZZO, PATIENT, MEDS, PHARM, INF, "Zakon o krvi i krvnim sastojcima (Službene novine FBiH 9/10)"])
    a("67", DE, "general nurses-technicians found in the posts of dental nurse-technician", "count as dental workers of čl. 35 and gain the status of dental nurse", [f"in the post on the day of the {FORCE}", "five or more years of medical service in the dental activity"], {"service_years_min": 5}, "čl. 35")
    a("67", OB, "general nurses-technicians found in the posts of dental nurse-technician", "gain the additional qualification (dokvalifikovati se)", [f"in the post on the day of the {FORCE}", "less than five years of medical service", "within five years"], {"service_years_below": 5, "deadline_years": 5, "deadline_from": "not stated"}, "čl. 35",
      "medicinske sestre – tehničari kojima je medicinski radni staž manji od pet godina da se u roku pet godina dokvalifikuju u skladu sa Zakonom")
    a("68", OB, "chamber (dental chambers in the Federation formed under the earlier regulations)", "align with this Law", f"within 12 months of the {FORCE}", {"deadline_months": 12, "deadline_from": "entry into force"})
    a("69", DE, "this Law", "enters into force on the eighth day after publication in the Službene novine Federacije BiH", "published on 3. 5. 2012, in force on 11. 5. 2012")


if __name__ == "__main__":
    law = Law(SLUG)
    for section in (general, care, activity, practice, workers, chamber, supervision, fines, final):
        section(law)
    law.write()
