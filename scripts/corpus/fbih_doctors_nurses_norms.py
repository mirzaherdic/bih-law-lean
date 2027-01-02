#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH Zakon o liječništvu and Zakon o sestrinstvu i primaljstvu (MH-3326).

  python3 scripts/corpus/fbih_doctors_nurses_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl. Run it again after a rebuild: it overwrites the files of both acts.
"""
from fbih_dentistry_norms import AKAZ, CO, DE, INF, OB, PE, PHARM, PR, RECORDS, ZZO, ZZZ, Law

DOCTORS, NURSES = "zakon-o-lijecnistvu", "zakon-o-sestrinstvu-i-primaljstvu"

DOC = "health worker (doctor of medicine; liječnik)"
FDOC = "health worker (foreign doctor; stranac-liječnik)"
NUR = "health worker (nurse or midwife; medicinska sestra, odnosno primalja)"
NURSE = "health worker (nurse; medicinska sestra)"
FNUR = "health worker (foreign nurse or midwife; stranac)"
DCH = "chamber (competent doctors' chamber; nadležna liječnička komora)"
NCH = "chamber (competent chamber of nurses or midwives; nadležna komora)"
FMOH = "ministry (Federalno ministarstvo zdravstva)"
CMOH = "cantonal ministry of health (kantonalno ministarstvo zdravstva)"
MIN = "minister (federal minister of health; federalni ministar zdravstva)"
HIRER = "health care institution or other legal person that engages a foreign doctor"
PROV = "health care institution and private practice"
EMPLOYER = "health care institution and health worker in private practice (employer)"
HEADS = "head of health care institution, holder of the approval for private practice with whom the doctor is employed"
KEEPERS = "health worker (doctor), health care institution, other legal person carrying out the health activity and private practice"
INSP = "health inspector (cantonal and federal health inspection; zdravstvena inspekcija)"
AGENCY = "accreditation agency (AKAZ)"
RESP = "responsible person (in the legal person)"
HOLDER = "private practice (holder of the approval; nosilac odobrenja za privatnu praksu)"
COURT_FINE = "misdemeanour"
PATIENT = "Zakon o pravima, obavezama i odgovornostima pacijenata (Službene novine FBiH 40/10; fbih/zakon-o-pravima-obavezama-i-odgovornostima-pacijenata)"
FOREIGN = "regulations on the movement and stay of foreigners and asylum (propisi o kretanju i boravku stranaca i azilu)"
LABOUR = "regulations on labour (propisi o radu)"
EDU = "regulations on education (propisi iz oblasti obrazovanja)"
INSPLAW = "regulations on inspections in the Federation (propisi o inspekcijama u Federaciji)"
CPC = "regulations on criminal procedure (propisi o krivičnom postupku)"
ZPP = "regulations on civil procedure (propisi o parničnom postupku)"
MEDS = "regulations on medicines and medical devices (propisi o lijekovima i medicinskim sredstvima)"
TRANS = "regulations on the transplantation of organs and tissues (propisi o transplantaciji organa i tkiva u svrhu liječenja)"
MENTAL = "regulations on the protection of persons with mental disorders (propisi o zaštiti osoba sa duševnim smetnjama)"
BLOOD = "regulations on blood and blood components (propisi o krvi i krvnim sastojcima)"
SEXES = "regulations on gender equality (propisi o ravnopravnosti spolova)"
DISASTER = "regulations on the protection and rescue of people and goods from natural and other disasters"
COLLECTIVE = "collective agreement in health care (kolektivni ugovor iz oblasti zdravstva)"
NOBODY = "the provision names no body"
UNLESS = "this Law does not provide otherwise"
D_IN, N_IN = "entry into force of this Law (27. 7. 2013)", "entry into force of this Law (13. 6. 2013)"


class Act(Law):
    def covered(self, article, note):
        super().covered(article, note)
        self.review[-1]["issue"] = "MH-3326"

    def rows(self, article, modality, addressee, items, conditions=(), values=None, what="indents"):
        """One norm for each line of a list printed '- …' or '1. …'; an item is an action or (action, refs)."""
        lines = self.lines(article)
        if len(lines) != len(items):
            raise SystemExit(f"{article}: {len(lines)} {what}, {len(items)} norms")
        for i, (line, item) in enumerate(zip(lines, items), 1):
            action, refs = item if isinstance(item, tuple) else (item, ())
            self.add(article, modality, addressee, f"(item {i}) {action}", conditions, values, refs, line)
        self.covered(article, f"each of the {len(lines)} {what} has its norm.")

    def part(self, article, start, end):
        """The words of a provision from `start` through `end`."""
        text = self.provision(self.name(article))
        i = text.index(start)
        return text[i:text.index(end, i) + len(end)]


def shared_opening(n):
    n.add("3", DE, "gendered terms in this Law and the regulations under it", "cover the male and the female sex equally, whichever form is used")


DISCRIMINATE = "discriminate on the ground of race, skin colour, sex, language, religion or belief, political and other conviction, national and social origin"
UNDER = "in acts done under this Law and the regulations under it"
ACCESSIBLE = "is organised so as to secure accessible, just, comprehensive, good, continuous and efficient health care"


def doctors_activity(n):
    a = n.add
    a("1", DE, "this Law", "governs the notion, organisation and conditions of the doctor's profession, the doctor as the basic, independent and responsible holder of the health activity, which is of special interest for the Federation, and the rights, duties and responsibilities of doctors")
    a("2-1", PR, "any person", DISCRIMINATE, UNDER)
    a("2-2", PR, "any person", "discriminate against doctors by the place where they work, in the public or in the private health sector")
    shared_opening(n)
    a("4-1", DE, "doctor (liječnik)", "is a health worker who finished a medical faculty and gained the title doctor of medicine")
    a("4-2", DE, "doctor (liječnik)", "is the basic and decisive holder of the health activity, which he or she carries out by the principles of items 1 to 5", quote=n.provision("čl. 4 st. 2").split("\n")[0])
    n.points("4-2", OB, DOC, [
        "respect the principle of constantly keeping and raising the quality of doctors' services in the interest of the health and well-being of the population",
        ("respect the principle of keeping and improving the trust between doctor, patient and the patient's family by partnership", PATIENT),
        ("respect the rights of patients", PATIENT),
        "respect the principle of independent and professional work and of keeping and improving the freedom and reputation of the profession",
        "respect the principle of dignified and responsible conduct, by respecting the health regulations, the rules of the profession and the code of medical ethics and deontology"])
    a("5-1", DE, "medical activity (liječnička djelatnost)", "is the part of the health activity of interest for the Federation carried out at all levels of health care", refs=ZZZ)
    a("5-2", DE, "medical activity (liječnička djelatnost)", "has the purpose of protecting the health of the individual, the family and the whole population", refs="čl. 5 st. 1")
    n.rows("5-3", DE, "medical activity (liječnička djelatnost)", [
        "covers identifying the factors that can endanger health",
        "covers understanding the patient, the patient's knowledge and attitudes, and showing empathy to the patient and the family",
        "covers the examination that finds whether there are bodily or mental diseases, bodily damage or anomalies",
        ("covers assessing the state of 'item 1' with medical diagnostic instruments, procedures and means", "čl. 5 st. 3"),
        "covers treatment and rehabilitation",
        "covers preventing disease, health education and information to strengthen the health of the population",
        ("covers prescribing medicines and medical devices", MEDS),
        "covers coroner's work (mrtvozorništvo) and the autopsy of the dead",
        "covers issuing medical certificates, attestations, confirmations and opinions",
        "covers public health activities for studying, keeping and improving the health of the population, and the organisation and working of the health system",
        "covers other acts and activities that follow from general and special regulations"], what="items '1.' to '11.'")
    a("6", DE, "medical activity (liječnička djelatnost)", ACCESSIBLE, ["in line with the territorial organisation of health care", "within the material means of the health care system"])
    a("7-1", PE, DOC, "act independently in making decisions and choosing diagnostics and treatment", quote=n.part("7-1", "U procesu", "u postupanju"))
    a("7-1", OB, DOC, "base the procedure on scientific knowledge and professionally proven methods that meet the modern standard of the profession", "making decisions and choosing diagnostics and treatment", quote=n.part("7-1", "postupanju koje", "standardu struke"))
    n.rows("7-2", OB, DOC, [("respect the principles of carrying out the medical activity", "čl. 4 st. 2"), "refrain from every activity not compatible with the reputation, dignity and independence of the profession"])
    a("8", DE, "medical activity (liječnička djelatnost)", "is organised and carried out in health care institutions, private practice, the community, institutions of social care and institutions for the execution of criminal sanctions")
    a("9", PR, "any person other than a doctor", "carry out the medical activity", "only a doctor carries it out (obavlja samo liječnik)", refs="čl. 4 st. 1")


def doctors_conditions(n):
    a = n.add
    n.rows("10", OB, DOC, [("hold a diploma of a medical faculty in Bosnia and Herzegovina, or a recognised (nostrificirana) diploma of a foreign one", "regulations on higher education (propisi o visokom obrazovanju)"),
                           "have passed the professional exam (stručni ispit)",
                           "have passed the specialist or subspecialist exam, for independent work in specialist or subspecialist branches",
                           "have the citizenship of Bosnia and Herzegovina", "have the licence of the competent doctors' chamber"], "general condition for independently carrying out the medical activity")
    a("11-1", PE, FDOC, "independently carry out the medical activity in the Federation", "in line with the regulations on the employment of foreigners in the Federation, on their movement and stay and asylum, on health care, and this Law", refs=[FOREIGN, ZZZ])
    a("11-2", OB, FDOC, "meet the general conditions of čl. 10 and know the official language in use in the Federation",
      ["independently carrying out the medical activity", "without the professional exam (indent 2) if the foreigner comes from a country of the European Union or one with the Bologna system of education", "without the citizenship of Bosnia and Herzegovina (indent 4)"], refs="čl. 10")
    a("11-3", DE, FDOC, "need not have the licence (indent 5 of čl. 10)",
      ["engaged as a consultant, on a project important for health care in the Federation, canton or municipality, or as a volunteer", "does not directly carry out the medical activity in that work"], refs=["čl. 11 st. 2", "čl. 10"])
    a("12-1", OB, HIRER, "obtain the consent of the Federal or the cantonal ministry of health", "engaging a foreign doctor as a consultant, on a project important for health care in the Federation, canton or municipality, or as a volunteer", refs=[FOREIGN, ZZZ, "čl. 12 st. 2"])
    a("12-2", CO, FMOH, "decide on requests for consent to the consultant work of foreign doctors in health care institutions of tertiary care and to their engagement on a project important for health care in the Federation", quote=n.part("12-2", "Ministarstvo je", "u Federaciji"))
    a("12-2", CO, CMOH, "decide on requests for consent to the consultant work of foreign doctors in health care institutions of secondary care, to their engagement on a project important for health care in the canton or municipality, and to volunteer work in a humanitarian organisation, citizens' association or foundation", quote=n.part("12-2", "kantonalno ministarstvo zaduženo", "ili fondacije"))
    a("13-1", OB, HIRER, "submit the request for the consent to the Federal or the cantonal ministry of health", refs="čl. 12 st. 1")
    n.rows("13-2", OB, HIRER, [
        "attach the decision on the registration of the institution or legal person, issued by the competent court or administrative body",
        "attach the ground on which the engagement of the foreign doctor is asked for",
        ("attach proof that the general conditions for the work of a foreign doctor are met", "čl. 11"),
        "attach, for a consultant: the professional and scientific qualifications that justify the engagement; a copy of the contract or agreement on cooperation with the period of engagement and the rights and duties of the parties; proof of liability insurance for damage in the medical activity in the Federation",
        "attach, for a project important for health care: proof that the project is important for the Federation, canton or municipality; data on the function in the project and the time of engagement; proof of liability insurance for damage in the medical activity",
        "attach, for volunteer work: proof of the registration of the humanitarian organisation, citizens' association or foundation; its project on which the foreign doctor is engaged; the permit for the project by the competent body in Bosnia and Herzegovina for humanitarian organisations; a confirmation of the engagement with the kind of work and the time"],
           "request for the consent of čl. 12 st. 1")
    a("14-1", OB, "ministry (Federalno ministarstvo zdravstva) or cantonal ministry of health, by competence (čl. 12 st. 2)", "issue a decision (rješenje) that gives consent to the engagement of the foreign doctor, or refuses the request if it is unfounded",
      ["on a documented request", "within seven days", "reference as printed: 'u slučajevima iz stava 1. ovog člana' (the cases are in čl. 12 st. 1)"], {"deadline_days": 7}, ["čl. 13", "čl. 14 st. 1"])
    a("14-2", DE, "decision of the Federal Ministry of Health on the consent", "is final in the administrative procedure", refs="čl. 14 st. 1", quote=n.part("14-2", "Rješenje", "upravnom postupku"))
    a("14-2", PE, "party", "start an administrative dispute against the decision of the Federal Ministry", "the provision names no party", refs=["čl. 14 st. 1", "regulations on administrative disputes (propisi o upravnim sporovima)"], quote=n.part("14-2", "protiv njega", "upravnim sporovima"))
    a("14-3", PE, "party", "appeal to the Federal Ministry of Health against the decision of the cantonal ministry", ["within 15 days", "the provision names no party"], {"deadline_days": 15}, ["čl. 14 st. 1", "regulations on administrative procedure (propisi o upravnom postupku)"])
    a("14-4", DE, "decision of st. 1", "serves as proof in settling the stay of the foreigner with the competent body", refs=["čl. 14 st. 1", FOREIGN])
    a("15", OB, "ministry (Federalno ministarstvo zdravstva) and cantonal ministries of health", "keep a record of the consents given to the engagement of foreign doctors in the Federation", refs="čl. 12 st. 1")
    a("16", OB, INSP, "control the work of engaged foreign doctors in the Federation and take measures", "the text says 'the competent health inspection'", refs=[ZZZ, INSPLAW])
    a("17", OB, DOC, "gain the education at a medical faculty", refs=[EDU, ZZZ])
    a("18-1", OB, DOC, "do the internship (pripravnički staž) and pass the professional exam", "after the medical faculty", refs=ZZZ)
    a("18-2", PE, DOC, "sit the professional exam at once after the education", "finished the medical faculty under the Bologna process", refs=["čl. 18 st. 1", ZZZ])
    a("18-3", DE, "internship and professional exam done abroad", "are recognised in the manner and procedure of the regulations on health care", refs=ZZZ)
    a("19-1", OB, DOC, "enter in the register of health workers at the competent doctors' chamber, and so gain the right to a licence", "after passing the professional exam")
    a("19-2", PE, DOC, "carry out independently the work of their profession", "with the licence", refs="čl. 19 st. 1")
    a("19-3", OB, DOC, "renew the licence periodically", NOBODY, refs=[ZZZ, "regulations of the doctors' chamber"])
    a("20-1", OB, DOC, "carry out independently the work of the profession only within the professional title set in the licence of the competent chamber")
    n.rows("20-2", PE, DOC, ["carry out the activity without a licence in socially critical situations or other extraordinary circumstances, when it is necessary because regular health care cannot be given",
                            "carry out the activity without a licence in urgent cases, when the absence of an urgent intervention and help would permanently endanger the patient's health or life"], "by exception from čl. 20 st. 1")
    a("21", OB, DCH, "take away the doctor's licence", "in the cases set by the regulations on health care and the chamber's statute", refs=ZZZ)
    a("22-1", PE, DOC, "have a specialisation", refs=ZZZ)
    a("22-2", DE, "specialisation", "is a special form of organised professional training for work in particular narrower fields of medicine", refs="čl. 22 st. 1")
    a("22-3", DE, "regulations on health care", "apply accordingly (shodno) to the specialisations of doctors", refs=ZZZ)
    a("23", DE, "specialisations done abroad", "are recognised in the manner and procedure of the federal minister's special regulation adopted under the regulations on health care", refs=ZZZ)
    a("24", PE, FDOC, "specialise under the conditions and in the manner set for the specialisation of foreign citizens", "finished medical faculty", refs=ZZZ)
    a("25-1", PE, DOC, "have continuous and lasting professional training", "to keep and improve the quality of health care")
    a("25-1", OB, DOC, "undergo continuous and lasting professional training", "to keep and improve the quality of health care")
    a("25-2", DE, "continuous and lasting professional training", "is done in various forms, to secure and lastingly improve the safety and quality of the health services doctors organise and give within their professional title", refs="čl. 25 st. 1")
    a("25-3", OB, PROV, "adopt each calendar year the plan of continuous training of doctors, a part of the plan for all health workers", "in line with the registered activity and the priorities of development", refs=ZZZ)
    a("25-4", OB, EMPLOYER, "secure continuous and lasting professional training for the doctors they employ", ["in line with the plan of st. 3", "in line with the funds available for it in the business year"], refs="čl. 25 st. 3")
    a("26", OB, DOC, "gain and spread knowledge, skills and attitudes on the methods and techniques of improving the safety and quality of health care", refs=ZZZ)
    ends = "loses the right to carry out the medical activity independently when he or she "
    n.points("27-1", DE, DOC, [ends + "loses the citizenship of Bosnia and Herzegovina", ends + "loses legal capacity", ends + "becomes permanently unfit in health for the medical activity", ends + "is under a measure forbidding the medical activity",
                              ends + "has lost the licence, and so the right, by a disciplinary measure of the competent doctors' chamber"])
    a("27-2", DE, FDOC, "loses the right to carry out the medical activity in the cases of st. 1 items 2 to 5, on losing the work permit, and when the stay in the Federation is ended", refs=["čl. 27 st. 1 tač. 2", "čl. 27 st. 1 tač. 3", "čl. 27 st. 1 tač. 4", "čl. 27 st. 1 tač. 5", FOREIGN])
    a("28-1", CO, DCH, "decide that a doctor is unworthy of carrying out the medical activity",
      ["found guilty by a final judgment of criminal offences against people's health, of bribery or against official and other duty under the criminal regulations of the Federation",
       "having regard to the importance and nature of the good endangered or other consequences, and the circumstances of the act or omission"])
    a("28-2", PE, DCH, "refuse the licence, or take it away for a time or permanently", "doctor of st. 1", refs="čl. 28 st. 1")
    a("28-3", PE, DCH, "refuse the licence, or take it away for a time or permanently", "found guilty by a final judgment of competent courts in Bosnia and Herzegovina or abroad of offences similar to those of st. 1", refs="čl. 28 st. 1")
    a("28-4", OB, DCH, "set in the statute the unworthiness of st. 1 and 3, other cases of unworthiness, and the manner and procedure of pronouncing the measure", refs=["čl. 28 st. 1", "čl. 28 st. 3"])
    a("29", DE, "regulations on labour and the collective agreement in health care", "apply to the working conditions of doctors", UNLESS, refs=[LABOUR, COLLECTIVE])
    a("30-1", OB, DOC, "join the doctors' chambers as professional associations", "to protect the interests of the profession, meet professional and personal needs, secure organised representation and protect the health of citizens", refs=ZZZ)
    n.rows("30-2", PE, DOC, ["choose whether to be a member of the doctors' chamber: does not carry out the medical activity directly (employed in administrative bodies, health insurance institutes, the production and wholesale of medicines and medical devices, and the like)",
                            "choose whether to be a member of the doctors' chamber: carries out the medical activity outside the Federation", "choose whether to be a member of the doctors' chamber: is unemployed", "choose whether to be a member of the doctors' chamber: is retired"], "by exception from čl. 30 st. 1")
    a("31", DE, "regulations on health care and on gender equality", "apply accordingly (shodno) to the organisation and work of the doctors' chambers", f"the regulations on health care: where {UNLESS}", refs=["čl. 30", ZZZ, SEXES])


def doctors_rights_and_duties(n):
    a = n.add
    n.rows("32", PE, DOC, [("work in line with the regulations on health and labour and the material means of the health care system", [ZZZ, LABOUR]), "take part, or refuse to take part, in scientific research projects",
                          "refuse work for which he or she is not professionally trained or has no licence", ("train professionally by a specialisation or the continuous training organised by the competent chambers and health care institutions", ZZZ),
                          ("gain the honorary title primarijus", ZZZ)])
    a("33-1", OB, "employer (in health care; poslodavci u oblasti zdravstva)", "make possible the undisturbed use of the doctor's rights of čl. 32", refs=["čl. 32", ZZZ, ZZO, LABOUR])
    a("33-2", DE, "use of the rights of čl. 32", "depends on the doctor's meeting the duties and responsibilities set by this Law and the regulations on health and labour", refs=["čl. 33 st. 1", LABOUR])
    a("34-1", OB, DOC, "regard the patient's well-being as the first and basic duty")
    a("34-2", OB, DOC, "do the work professionally and ethically, without using the patient emotionally, bodily or materially, and respecting the patient's rights", refs=PATIENT)
    a("35-1", OB, DOC, "carry out the examination and the medical activity in the manner and under the conditions of the regulations on health care and on patients' rights", refs=[ZZZ, PATIENT])
    a("35-2", OB, DOC, "warn the responsible bodies, carefully keeping the privacy and interest of the child or victim, and act in the best interest of the child or victim",
      ["during the examination and the medical activity", "suspicion of neglect and abuse of children and minors, or of violence in the family"])
    a("36-1", OB, DOC, "give the patient, or the person the patient names, the information needed for an informed decision to accept or not accept the proposed medical measure")
    a("36-2", OB, DOC, "give the information of st. 1 in the manner and procedure of the regulations on patients' rights", refs=["čl. 36 st. 1", PATIENT])
    a("36-3", PE, DOC, "ask for the opinion of another doctor or propose a medical consilium", "judges during treatment that the professional advice of other doctors is needed")
    refuse = "the doctors called refuse to give the professional advice or to take part in the consilium"
    a("36-4", OB, "authority (not named in the provision)", "enter the refusal in the patient's medical documentation", [refuse, NOBODY], refs="čl. 36 st. 3", quote=n.part("36-4", "Ukoliko", "dokumentaciju pacijenta"))
    a("36-4", OB, "authority (not named in the provision)", "inform without delay the head of the health care institution or the holder of the approval for private practice with whom the doctor is employed", [refuse, NOBODY], refs="čl. 36 st. 3", quote=n.part("36-4", "bez odlaganje", "uposlen"))
    a("37", PE, DOC, "refuse the patient further health care",
      ["by exception", "the patient knows his or her state well and is able to decide independently", "the patient does not follow the instructions on treatment and prevention or the measures of the prescribed therapy",
       "not urgent medical help", "not an infectious or mental disease whose non-treatment could endanger the health and life of other people or the wider community"], refs=PATIENT)
    a("38-1", OB, DOC, "carry out the needed measures of prevention, diagnostics, treatment or rehabilitation", "patients whose chosen doctor he or she is, or who were sent by another doctor")
    a("38-2", OB, DOC, "help every patient without delay", "in urgent states (hitna stanja)", quote=n.part("38-2", "U hitnim", "bez odgađanja"))
    a("38-2", OB, DOC, "receive other patients by the degree of medical priority or by the waiting list", "states that are not urgent", quote=n.part("38-2", "a ostale", "listi čekanja"))
    a("38-3", DE, "urgent states (hitna stanja)", "are those in which the lack of a doctor's help could cause permanent harm to health (disability) or to the patient's life", refs="čl. 38 st. 2")
    a("38-4", PE, DOC, "refuse medical help to a patient", ["the patient threatens the doctor, or is physically aggressive towards the doctor or other health workers", "not in urgent states"])
    a("38-5", OB, DOC, "give the patient the necessary urgent medical help", ["case of st. 4", "protection by the police or another form of protection is secured"], refs="čl. 38 st. 4")
    a("39-1", OB, DOC, "propose and carry out only the diagnostic procedures necessary for a reliable diagnosis and only treatment in line with proven standards of modern medical science")
    a("39-2", OB, DOC, "act economically, in line with rational medical practice", quote=n.part("39-2", "U svom", "medicinskom praksom"))
    a("39-2", PR, DOC, "carry out needless examinations and treatment", "whoever bears the costs of the patient's health care", quote=n.part("39-2", "nepotrebne", "za pacijenta"))
    a("40-1", DE, DOC, "is not responsible for not carrying out the procedures of čl. 39", ["despite the use of the best knowledge and skills", "the employer did not secure the prescribed medicines, means, the minimum tools or technical equipment in line with the minimum standards"], refs="čl. 39")
    a("40-2", OB, DOC, "inform at once, orally and in writing, the leader of the medical team, or the head of the health care institution or the holder of the approval for private practice, and the patient, or the person the patient names, close family members, the legal representative or guardian",
      "the procedure cannot be carried out (st. 1)", refs=["čl. 40 st. 1", PATIENT])
    a("41-1", OB, DOC, "plan and carry out all procedures of medical prevention, diagnostics and treatment so that human dignity, the integrity of the person and the patient's rights are kept, above all the rights to information, to take part in the treatment, to self-determination and to consent", NOBODY, refs=PATIENT)
    a("41-2", OB, DOC, "apply and respect the regulations on patients' rights, above all those on keeping and improving the trust between doctor, patient and family", refs=PATIENT)
    a("42-1", OB, DOC, "keep as a professional secret everything learnt about the patient's state of health", quote=n.part("42-1", "Sve što", "profesionalnu tajnu"))
    a("42-1", PR, DOC, "disclose the professional secret on the patient's state of health", quote=n.part("42-1", "profesionalnu tajnu", "odati"))
    a("42-2", PE, DOC, "give information on the patient's state of health", ["by exception", "for the health care of the patient or the patient's surroundings", "with the approval of the patient, of the parent or legal representative of a minor, or of the guardian of an adult without legal capacity"], refs=["čl. 42 st. 1", PATIENT])
    a("42-3", OB, DOC, "keep the professional secret also when called as a witness in criminal and civil procedure", "in the manner and under the conditions of the regulations on criminal and on civil procedure", refs=[CPC, ZPP])
    a("42-4", DE, "regulations on patients' rights on the secrecy of data and the regulations of the competent doctors' chamber", "apply also to the duty of keeping the professional secret", refs=["čl. 42 st. 1", PATIENT])
    a("43-1", OB, DOC, "report to the police or another competent state body", "suspicion, in the medical activity, that the patient's death or bodily injury was caused by violence", refs=CPC)
    n.rows("43-2", OB, DOC, ["report when suspecting that the health of a child, a minor or a helpless person is endangered by gross neglect of care, or by neglect and abuse by the person bound to care for him or her",
                            "report when suspecting that there are signs of any kind of abuse by a family member or another person"], "the report of čl. 43 st. 1")
    a("44-1", OB, DOC, "keep accurate, exhaustive and dated medical documentation that can at any time give enough data on the patient's state of health and treatment", refs=[ZZZ, RECORDS])
    a("44-2", OB, DOC, "present the documentation of st. 1 to the ministry of health, bodies of state administration, health insurance institutes, the inspection, the court and the doctors' chamber", ["on request", "in line with special regulations"], refs="čl. 44 st. 1")
    a("44-3", OB, DOC, "let the patient see all medical documentation on the diagnostics and treatment of his or her disease", "on request", refs=PATIENT)
    a("44-4", OB, "health worker (doctor), responsible person of the health care institution, other legal person carrying out the health activity and private practice", "keep the data on the patient's outpatient treatment for ten years after the final service, and then act by the regulations on records in health care",
      values={"retention_years_min": 10}, refs=RECORDS)
    a("44-5", OB, "authorised person who takes over medical documentation under a special law", "issue to the doctor, the responsible person of the health care institution or the legal person an official signed confirmation with a list of the documentation taken over")
    a("45", PE, DOC, "issue medical certificates (liječnička uvjerenja)", ["only after a medical examination and a look at the existing medical documentation of the person", "only after the facts to be confirmed are accurately established", "by the best knowledge and conscience"])
    moved = "the patient moves, or chooses another doctor"
    a("46-1", OB, KEEPERS, "hand over all medical documentation on the patient to the newly chosen doctor and store the signed statement on the documentation taken over", moved, refs=RECORDS)
    a("46-2", OB, KEEPERS, "hand over the medical documentation to the patient", ["by exception from st. 1", "the patient moves to another canton, entity, the Brčko District or abroad", NOBODY], refs="čl. 46 st. 1", quote=n.part("46-2", "Izuzetno", "predaje pacijentu"))
    a("46-2", OB, "patient", "sign a statement on taking over the medical documentation", "moves to another canton, entity, the Brčko District or abroad", quote=n.part("46-2", "pacijentu koji", "medicinske dokumentacije"))
    a("46-3", OB, PROV, "store the statement of st. 2 in the archive and keep it in the manner and for the periods of the regulations on records in health care", NOBODY, refs=["čl. 46 st. 2", RECORDS])
    a("47", OB, DOC, "inform in time, by telephone, electronically or in another suitable way, the doctor, health care institution, other legal person or private practice to whom the patient is sent",
      "the patient's state or behaviour could endanger the health or life of the doctor, other health workers or other patients")
    a("48-1", OB, DOC, "apply accepted modern procedures of antenatal and postnatal care, to help family planning and the birth, growth and development of a healthy child")
    a("48-2", OB, DOC, "advise on natural methods of family planning, and then on those in line with medical knowledge and the moral views of the woman and the man")
    a("48-3", DE, "methods of family planning based on medically assisted reproduction", "are governed by a special regulation")
    a("49", OB, DOC, "prevent and relieve suffering and pain, as one of the basic duties", refs=[PATIENT, ZZZ])
    a("50", PE, DOC, "maintain the life of organs and tissues that can be used to treat other patients", ["brain death", "within the regulations on transplantation"], refs=TRANS)
    a("51-1", OB, DOC, "keep to the international regulations of the field and the regulations on patients' rights and on medicines and medical devices", "medical and scientific research on a patient, clinical trials of medicines and medical devices, inclusion of a patient in medical teaching", refs=[PATIENT, MEDS])
    a("51-2", OB, DOC, "be professionally educated and trained", "carries out the research or medical teaching of st. 1", refs="čl. 51 st. 1")
    a("52", OB, DOC, "keep the bodily and mental rights of persons with mental disorders and look to their personal dignity", refs=MENTAL)
    a("53-1", OB, DOC, "respect the honour, dignity and reputation of other doctors and other health staff, and their expertise")
    a("53-2", OB, DOC, "give professional advice and help by the best knowledge and to the patient's benefit", "another doctor or other health staff in the patient's treatment asks for it, directly or through the information system")
    a("53-3", OB, DOC, "warn associates or other health staff of their failures without hurting their human dignity", quote=n.part("53-3", "Saradnike", "dostojanstvo"))
    a("53-3", PR, DOC, "warn associates or other health staff of their failures in front of the patient or the patient's family", quote=n.part("53-3", "ali nikada", "porodice"))
    learns = "learns of a colleague's ethically or medically improper procedure"
    a("53-4", PR, DOC, "discuss it with the patient, the patient's family or other colleagues, or disclose it in the media", learns, quote=n.part("53-4", "U slučaju", "javnog informiranja"))
    a("53-4", OB, DOC, "send the knowledge to the leader of the medical team, or the head of the health care institution, the holder of the approval for private practice with whom the doctor is employed, the competent doctors' chamber and its bodies", learns, quote=n.part("53-4", "već će", "njenim organima"))
    a("53-5", OB, f"{HEADS}, and chamber (competent doctors' chamber)", "examine all claims and facts of the case reported and take measures", refs=["čl. 53 st. 4", ZZZ, PATIENT])
    a("53-6", OB, HEADS, "inform the competent bodies without delay", "the case reported has the features of a criminal offence, or requires the collection of material damage from the doctor, the health care institution or private practice", refs=["čl. 53 st. 4", CPC, ZPP])
    a("53-7", OB, f"{HEADS}, and chamber (competent doctors' chamber)", "inform the patient or the members of the patient's family of the measures taken", ["after the procedure of st. 4 and 5", "without delay and at the latest within seven days"],
      {"deadline_days": 7, "deadline_from": "day the measures were taken"}, ["čl. 53 st. 4", "čl. 53 st. 5"])
    a("54", PR, DOC, "cooperate with persons, institutions or companies that abuse public trust by advocating unproven things and procedures meant for treatment or for keeping and improving health")
    a("55-1", OB, DOC, "do the work of the profession by carrying out the orders of the competent civil protection headquarters", "a state of natural or other disaster was declared by the competent body of the municipality, canton or Federation", refs=[ZZZ, DISASTER])
    a("55-2", OB, DOC, "carry out the orders of the crisis headquarters formed by the competent ministries of health", "larger incident situations in which a state of disaster is not yet declared", refs=ZZZ)
    a("55-3", DE, "larger incident situation (veća incidentna situacija)", "is any event that is a serious threat to people's health in a community and causes, or could cause, a number or kind of victims that the regular organisation of work of health care institutions and private health workers cannot care for", refs=["čl. 55 st. 2", ZZZ])
    a("56-1", PE, DOC, "carry out the medical activity without charge as a volunteer in humanitarian organisations, citizens' associations and foundations")
    a("56-2", OB, DOC, "report the volunteer activity to the doctors' chamber for entry in its registers and records", refs="čl. 56 st. 1")
    a("56-3", OB, FDOC, "meet the general conditions of this Law for the medical activity and those of the regulations on health care and on foreigners, including the consent of the Federal Ministry of Health (Ministarstvo)", ["volunteer work in a humanitarian organisation, citizens' association or foundation",
      "reference as printed: 'saglasnosti od Ministarstva … u smislu člana 12.' (čl. 12 st. 2 gives consent to volunteer work to the cantonal ministry)"], refs=["čl. 12", ZZZ, FOREIGN])


def doctors_control_and_final(n):
    a = n.add
    a("57", OB, DOC, "take part in setting up, developing and keeping the system for improving the quality and safety of health services and in the work of the commissions for it, in the institution or private practice where employed", refs=AKAZ)
    a("58-1", OB, DOC, "take part in the control of the quality of the medical activity")
    a("58-2", CO, "health worker (doctor with additional education in quality control)", "carry out the control of quality", refs="čl. 58 st. 1")
    a("58-3", CO, AGENCY, "give the education in quality control", refs=["čl. 58 st. 2", AKAZ])
    a("59", OB, "chamber (doctors' chamber; liječnička komora)", "cooperate with the cantonal and federal health inspections, the accreditation agency (AKAZ), the competent ministries of health and health insurance institutes on the work of its members", "to secure the safety and quality of health services")
    a("60", OB, "inspections and bodies of čl. 59", "take account of the professional views and opinions of the doctors' chambers and of doctors", refs="čl. 59")
    a("61", CO, INSP, "carry out the health inspection supervision of this Law", refs=[ZZZ, INSPLAW])
    n.points("62", PR, DOC, [
        ("carry out the medical activity outside the scope set in the licence", "čl. 20"), ("fail to meet the duties to the patient", ["čl. 34", "čl. 35", "čl. 36", "čl. 37"]), ("deny medical help", "čl. 38"),
        ("carry out diagnostic procedures contrary to čl. 39", "čl. 39"), ("breach the duty of keeping the medical secret", "čl. 42"), ("fail to report", "čl. 43"), ("not keep and store the medical documentation in line with čl. 44", "čl. 44"),
        ("issue a medical certificate contrary to čl. 45", "čl. 45"), ("not hand over all medical documentation to the newly chosen doctor and store the signed statement", "čl. 46 st. 1"), ("fail to inform the other doctor", "čl. 47"),
        ("fail to meet the duties of special fields", [f"čl. {i}" for i in range(48, 57)])], COURT_FINE, {"fine_min_km": 250, "fine_max_km": 1500})
    a("63", DE, "penal provisions of the regulation on health care that govern the same matter", "apply accordingly (shodno) to a doctor who commits the misdemeanour of čl. 62 items 2, 5, 7 and 11", refs=["čl. 62 tač. 2", "čl. 62 tač. 5", "čl. 62 tač. 7", "čl. 62 tač. 11", ZZZ])
    legal, resp, holder = {"fine_min_km": 1000, "fine_max_km": 5000}, {"fine_min_km": 250, "fine_max_km": 1800}, {"fine_min_km": 250, "fine_max_km": 1200}
    a("64-1", PR, HIRER, "act contrary to čl. 12 in engaging a foreign doctor", COURT_FINE, legal, "čl. 12")
    a("64-2", PR, RESP, "commit the misdemeanour of st. 1", COURT_FINE, resp, "čl. 64 st. 1")
    a("65-1", PR, "health care institution or other legal person", "prevent the undisturbed use of the doctor's rights of čl. 33", COURT_FINE, legal, "čl. 33")
    a("65-2", PR, RESP, "commit the misdemeanour of st. 1", COURT_FINE, resp, "čl. 65 st. 1")
    a("65-3", PR, HOLDER, "commit the misdemeanour of st. 1", COURT_FINE, holder, "čl. 65 st. 1")
    a("66-1", PR, "health care institution or other legal person carrying out the health activity", "act contrary to čl. 46 st. 1 (handing over the medical documentation)", COURT_FINE, legal, "čl. 46 st. 1")
    a("66-2", PR, RESP, "commit the misdemeanour of st. 1", COURT_FINE, resp, "čl. 66 st. 1")
    a("66-3", PR, HOLDER, "commit the misdemeanour of st. 1", COURT_FINE, holder, "čl. 66 st. 1")
    a("67", DE, "regulations on health care, health insurance, patients' rights, medicines and medical devices, pharmacy, infectious diseases, persons with mental disorders, transplantation, blood and blood components, and quality, safety and accreditation", "apply accordingly (shodno) to the notion, organisation and conditions of the doctor's profession and the work of doctors, beside this Law", UNLESS,
      refs=[ZZZ, ZZO, PATIENT, MEDS, PHARM, INF, MENTAL, TRANS, BLOOD, AKAZ])
    a("68", OB, "chamber (doctors' chambers; liječničke komore)", "align their statutes with this Law", f"within six months of the {D_IN}", {"deadline_months": 6, "deadline_from": "entry into force"})
    a("69", DE, "this Law", "enters into force on the eighth day after publication in the Službene novine Federacije BiH", "published on 19. 7. 2013, in force on 27. 7. 2013")


CARE, MIDCARE = "nursing care (zdravstvena/sestrinska njega)", "midwifery care (primaljska njega)"
BOTH = "nursing and midwifery care (zdravstvena i primaljska njega)"
ACTIVITY = "activity of nursing and midwifery (djelatnost sestrinstva i primaljstva)"
LEADER = "health worker (leader of the nursing or midwifery team; voditelj tima)"


def nurses_activity(n):
    a = n.add
    a("1-1", DE, "this Law", "governs the activity of nurses-technicians and midwives, the manner and organisation of the activity, the standard of education and the conditions for it, the rights, duties and responsibilities of nurses and midwives, and the control of the safety and quality of their work in the Federation")
    a("1-2", DE, ACTIVITY, "is a part of the health activity of interest for the Federation, carried out under this Law and other regulations on health care", refs=ZZZ)
    a("2", PR, "any person", DISCRIMINATE, UNDER)
    shared_opening(n)
    a("4-1", DE, "nurses (medicinske sestre)", "are nurses of the general branch of all levels of education, and paediatric and psychogeriatric nurses-technicians")
    a("4-2", DE, "midwives (primalje)", "are health workers who finished a secondary medical school of the gynaecological-obstetric or midwifery branch, or a health college (visoka zdravstvena škola) in midwifery")
    a("5", OB, NUR, "apply the best professional knowledge in the activity", "respecting the principles of items 1 to 5", quote=n.provision("čl. 5").split("\n")[0])
    n.points("5", OB, NUR, [
        "respect the principle of constantly keeping and raising the quality of services in the interest of the health and well-being of the population",
        ("respect the principle of keeping and improving the trust between nurse or midwife, patient and the patient's family by partnership", PATIENT), ("respect the rights of patients", PATIENT),
        "respect the principle of independent and professional work and of keeping and improving the freedom and reputation of the profession",
        "respect the principle of dignified and responsible conduct, by respecting the health regulations, the rules of the profession and the code of nursing and midwifery ethics and deontology"])
    a("6-1", DE, "activity of nursing (djelatnost sestrinstva)", "is the carrying out of nursing care")
    a("6-2", DE, "activity of midwifery (djelatnost primaljstva)", "is the carrying out of midwifery care")
    a("6-3", DE, CARE, "covers the autonomous and group care of individuals of every age, families and groups in the community, ill or healthy, in any surroundings")
    a("6-4", DE, CARE, "means the promotion of health, the prevention of disease, the care of ill, helpless and dying persons and persons with disabilities, advocacy, the promotion of safe surroundings, research, and taking part in shaping health policies and the education of health workers")
    a("6-5", DE, MIDCARE, "covers all procedures, knowledge and skills for protecting the health of females before and during pregnancy, at birth and in the time after birth")
    a("6-6", DE, MIDCARE, "means the care of the health of females before and during pregnancy, at birth and in the time after birth")
    a("7", DE, BOTH, "include the use of specific knowledge and skills based on science in nursing, midwifery, natural, medical and human sciences, to protect the health of the population and of each patient")
    a("8", DE, BOTH, "are a part of the health care system and are carried out in line with the regulations on health care and health insurance and this Law", refs=[ZZZ, ZZO])
    a("9", DE, BOTH, "are public activities, subject to the control of the standards of education and of quality")
    a("10", DE, BOTH, "are based on the needs of the population, in line with the plan and programme of measures of health care", refs=ZZZ)
    n.rows("11-1", OB, NUR, ["work independently in the nursing care of healthy and ill persons, or in midwifery care", "work and take part as a member of the health care team in the diagnostic and therapeutic process, with the doctor of medicine and other members"], "in line with the tasks set", )
    a("11-2", DE, "independent work in nursing and midwifery care", "means assessing the need for care, planning, carrying out a given activity or intervention, and evaluation, in the patient's interest and for meeting basic needs of life")
    a("11-3", DE, "meeting basic needs of life", "means the help of the nurse or midwife in keeping the individual's health, in the patient's recovery and in a better life with a chronic disease or disability", refs="čl. 11 st. 2")
    a("11-4", OB, NUR, "take part in the diagnostic and therapeutic process by the instructions and under the professional supervision of the doctor of medicine", NOBODY, quote=n.part("11-4", "Djelovanje", "doktora medicine"))
    a("11-4", PE, NUR, "do the nursing or midwifery care itself independently", quote=n.part("11-4", "a sam rad", "samostalno"))
    a("11-5", OB, NUR, "carry out their activity also in interdisciplinary or multidisciplinary and in intersectoral or multisectoral teams")
    a("11-6", CO, MIN, "set by a special regulation the tasks nurses and midwives do independently and those they do in the health care team", ["on the proposal of the competent chamber", "within six months (čl. 51)"], refs="čl. 51")
    a("12", DE, BOTH, ACCESSIBLE, "within the material means of the health care system")
    a("13-1", DE, CARE, "is organised and carried out in health care institutions, private practice, the community, institutions of social care and institutions for the execution of criminal sanctions")
    a("13-2", DE, MIDCARE, "is organised and carried out in health care institutions, private practice and the community")
    a("14", PR, "any person other than a nurse or midwife", "carry out the activity of nursing and midwifery", "only nurses and midwives may ('mogu obavljati samo'), under this Law and the regulations on health care", refs=ZZZ)
    a("15-1", OB, "health care institution", "organise a nursing or midwifery team", NOBODY)
    a("15-2", DE, "team of st. 1", "is a team in the organisational sense, not that of the regulations on the standards and norms of health care: a professional group set and made up by nurses or midwives", refs="čl. 15 st. 1")
    a("15-3", DE, "team of st. 1", "has the aim of comprehensive, efficient, effective, continuous, coordinated, impartial, safe and good nursing or midwifery care", refs="čl. 15 st. 1")
    a("15-4", OB, "health care institution", "organise the work in the team by the level of education and the professional division of work of čl. 11", NOBODY, refs=["čl. 11", "čl. 15 st. 1"])
    a("16-1", OB, LEADER, "lead the nursing or midwifery team, organise and define the needs of care, and plan and evaluate the team's work")
    a("16-2", OB, "health worker (leader of the nursing team)", "be a graduate nurse (diplomirana medicinska sestra) or a nurse of higher education (viša medicinska sestra)")
    a("16-3", OB, "health worker (leader of the midwifery team)", "be a midwife with a health college in midwifery, or a graduate nurse or nurse of higher education with a secondary school of the gynaecological-obstetric or midwifery branch")


def nurses_conditions(n):
    a = n.add
    n.rows("17", OB, NUR, [("hold a diploma of a faculty of health studies, a health college, or a higher or secondary medical school of the general, paediatric, psychogeriatric or midwifery branch in Bosnia and Herzegovina, or a recognised (nostrificirana) foreign one", EDU),
                          "have passed the professional exam (stručni ispit)", "have the citizenship of Bosnia and Herzegovina", "have the licence of the competent chamber"], "general condition for carrying out the activity of nursing and midwifery")
    a("18-1", PE, FNUR, "carry out the activity of nurses and midwives in the Federation", "in line with the regulations on the employment of foreigners in the Federation, on their movement and stay and asylum, on health care, and this Law", refs=[FOREIGN, ZZZ])
    a("18-2", OB, FNUR, "meet the general conditions of čl. 17 and know the official language in use in the Federation",
      ["carrying out the activity of nursing and midwifery", "without the professional exam (indent 2) if the foreigner comes from a country of the European Union or one with the Bologna system of education", "without the citizenship of Bosnia and Herzegovina (indent 3)"], refs="čl. 17")
    a("19-1", DE, "nurses and midwives", "are health workers who gained their education at a faculty of health studies, health colleges, or higher and secondary schools of the health branch", refs=[EDU, ZZZ])
    a("19-2", DE, "basic education of the nurse and midwife", "is gained by finishing the secondary school programme for the occupation nurse or midwife")
    a("19-3", DE, "faculty of health studies and health college", "are the higher level of education of nurses and midwives, a continuation of their education", refs=EDU)
    a("20-1", OB, NUR, "do the internship (pripravnički staž) and pass the professional exam", "after the education of a faculty of health studies, health college, or higher or secondary school of the health branch", refs=ZZZ)
    a("20-2", PE, NUR, "sit the professional exam at once after the education", "finished a faculty of health studies or health college under the Bologna process", refs=["čl. 20 st. 1", ZZZ])
    a("20-3", DE, "internship and professional exam done abroad", "are recognised in the manner and procedure of the regulations on health care", refs=ZZZ)
    a("21-1", OB, NUR, "enter in the register of health workers at the competent chamber, and so gain the right to a licence", "after passing the professional exam", refs=ZZZ)
    a("21-2", PE, NUR, "carry out independently the work of their profession", "with the licence", refs="čl. 21 st. 1")
    a("21-3", OB, NUR, "renew the licence periodically", NOBODY, refs=[ZZZ, "regulations of the competent chamber"])
    a("22-1", OB, NUR, "carry out the work of the profession only within the professional title set in the licence of the competent chamber")
    n.rows("22-2", PE, NUR, ["carry out the activity without a licence in socially critical situations or other extraordinary circumstances, when it is necessary because regular health care cannot be given",
                            "carry out the activity without a licence in urgent cases, when the absence of an urgent intervention and help would permanently endanger the patient's health or life"], "by exception from čl. 22 st. 1")
    a("23", OB, NCH, "take away the approval for independent work (odobrenje za samostalan rad)", "in the cases set by the regulations on health care and the chamber's statute", refs=ZZZ)
    a("24-1", PE, NURSE, "have a specialisation for particular narrower fields of nursing care", "the text names nurses, not midwives")
    a("24-2", DE, "specialisation", "is a special form of organised professional training for work in particular narrower fields of nursing care", refs="čl. 24 st. 1")
    a("24-3", CO, MIN, "set the branches, duration and programme of the specialisations by a special bylaw", "on the basis of the regulations on health care", refs=["čl. 24 st. 2", ZZZ])
    a("25-1", PE, "minister (competent for approving specialisations)", "approve a specialisation for a nurse", ["under the conditions of the regulations on health care", NOBODY], refs=ZZZ)
    a("25-2", OB, "minister (competent for approving specialisations)", "issue the approval on the basis of the plan of needed staff", NOBODY, refs="čl. 25 st. 1", quote=n.part("25-2", "Odobrenje", "potrebnih kadrova"))
    a("25-2", CO, FMOH, "adopt the plan of needed staff", "on the agreed proposal of the cantonal ministries of health, the cantonal institutes of public health and the cantonal health insurance institutes", quote=n.part("25-2", "plana potrebnih", "osiguranja kantona"))
    a("25-3", PE, NURSE, "do the specialisation at faculties of the health branch and authorised health care institutions", refs=ZZZ)
    a("25-4", DE, "specialisations done abroad", "are recognised in the manner and procedure of the federal minister's special regulation adopted under the regulations on health care", refs=ZZZ)
    a("26", PE, FNUR, "specialise in the manner and under the conditions set for the specialisation of foreign citizens", "finished a college of the health branch", refs=ZZZ)
    a("27-1", PE, NUR, "have continuous and lasting professional training", "to keep and improve the quality of care and meet the needs of patients")
    a("27-1", OB, NUR, "undergo continuous and lasting professional training", "to keep and improve the quality of care and meet the needs of patients")
    a("27-2", DE, "continuous and lasting professional training", "means renewing knowledge and gaining new knowledge, skills and attitudes in nursing or midwifery, by taking part in professional seminars, courses and meetings", refs="čl. 27 st. 1")
    a("27-3", OB, PROV, "adopt each calendar year the plan of continuous training of nurses and midwives, a part of the plan for all health workers", "in line with the registered activity and the priorities of development", refs=ZZZ)
    a("27-4", OB, EMPLOYER, "secure continuous and lasting professional training for the nurses and midwives they employ", ["in line with the plan of st. 3", "in line with the funds available for it in the business year"], refs="čl. 27 st. 3")
    a("28-1", OB, NUR, "have additional education", "the scope and complexity of the work and the expected results require it")
    a("28-2", DE, "additional education", "has the aim of improving the quality and effect of the work of the nurse or midwife")
    a("28-3", DE, "scope and complexity of the work of st. 1", "are set by the content and kind of procedures and skills expected at particular levels of health care, tied to the changed needs of the population and patients, new scientific knowledge and new diagnostic and therapeutic procedures", refs="čl. 28 st. 1")
    a("28-4", CO, MIN, "set the need for, content and duration of the programmes of additional training", ["in cooperation with the competent chambers", "within six months (čl. 51)"], refs="čl. 51")
    ends = "loses the right to carry out the activity when she or he "
    n.points("29-1", DE, NUR, [ends + "loses the citizenship of Bosnia and Herzegovina", ends + "loses legal capacity", ends + "becomes permanently unfit in health for the activity", ends + "is under a measure forbidding the activity",
                              ends + "has lost the licence, and so the right, by a disciplinary measure of the competent chamber"])
    a("29-2", DE, FNUR, "ceases to carry out the activity in the cases of st. 1 items 2 to 5, on losing the work permit, and when the stay in the Federation is ended", refs=["čl. 29 st. 1 tač. 2", "čl. 29 st. 1 tač. 3", "čl. 29 st. 1 tač. 4", "čl. 29 st. 1 tač. 5", FOREIGN])
    a("30-1", CO, NCH, "decide that a nurse or midwife is unworthy of carrying out the activity",
      ["found guilty by a final judgment of criminal offences against people's health, of bribery or against official and other duty under the criminal regulations of the Federation",
       "having regard to the importance and nature of the good endangered or other consequences, and the circumstances of the act or omission"])
    a("30-2", PE, NCH, "refuse the licence, or take it away for a time or permanently", "nurse or midwife of st. 1", refs="čl. 30 st. 1")
    a("30-3", PE, NCH, "refuse the licence, or take it away for a time or permanently", "found guilty by a final judgment of competent courts in Bosnia and Herzegovina or abroad of offences similar to those of st. 1", refs="čl. 30 st. 1")
    a("30-4", OB, NCH, "set in the statute the unworthiness of st. 1 and 3, other cases of unworthiness, and the manner and procedure of pronouncing the measure", refs=["čl. 30 st. 1", "čl. 30 st. 3"])
    a("31", DE, "regulations on labour and the collective agreement in health care", "apply to the working conditions of nurses and midwives and their rights and duties from work", UNLESS, refs=[LABOUR, COLLECTIVE])


def nurses_rights_and_duties(n):
    a = n.add
    n.rows("32", PE, NUR, ["be an equal member of the nursing or midwifery team", "be an equal member of interdisciplinary, multidisciplinary, intersectoral and multisectoral teams, within the professional responsibility",
                          "organise, assess, plan, carry out and evaluate nursing or midwifery care", ("train professionally by a specialisation or the continuous training organised by the competent chamber", ZZZ),
                          "refuse to take part in scientific research projects that are not necessary for improving nursing or midwifery care", "refuse work for which she or he is not professionally trained", ("have professional awards and recognitions", "čl. 46")])
    a("33", PE, NUR, "carry out private practice", "in line with the regulations on health care", refs=ZZZ)
    a("34-1", PE, NUR, "carry out the activity without charge as a volunteer in humanitarian organisations, citizens' associations and foundations")
    a("34-2", OB, NUR, "report the volunteer activity to the competent chamber for entry in its registers and records", refs="čl. 34 st. 1")
    n.rows("35", OB, NUR, [
        "take part in the assessment, planning, implementation and evaluation of care, with other health workers and staff of public services",
        "apply all available knowledge of nursing or midwifery, based on a sufficient understanding of the structure, functions and behaviour of healthy and ill persons and of the relation between health and surroundings",
        "do the work of the professional title in line with the law, professional duties, the cultural, ethical and professional standards of care, and moral and ethical rules",
        ("respect basic human rights, human dignity, the integrity of persons and the rights of patients", PATIENT),
        "keep as a professional secret the data on the patient's state of health; the secret covers data on the patient's personal and family life and health learnt in the profession",
        "introduce new methods of work to improve care",
        "act by the rules and protocols set for procedures in nursing and midwifery care",
        "apply, carry out and record the local, peroral and parenteral therapies prescribed by the doctor of medicine",
        "report in time to the team leader and the doctor of medicine on complications of the therapy, and to the doctor on the patient's state, above all on a change of it",
        "carry out procedures of health promotion and disease prevention",
        "recognise a person whose life is in danger and apply urgent procedures within her or his competences",
        "use tools and equipment economically and efficiently in giving care",
        ("keep the nursing or midwifery documentation, a part of the medical documentation, that records the procedures carried out", RECORDS),
        "cooperate with family members and other persons in the patient's interest", "cooperate with the members of the team", "apply the rules of protection at work and of safe work",
        "apply procedures for keeping health and a healthy environment, and care for her or his own safety and that of the individual and the community",
        "act in the patient's best interest", "guard the reputation of the profession and of the employer", "educate, and take part in educating, the professional staff of nursing or midwifery care",
        "supervise, lead and give practical and theoretical teaching to students, pupils of medical schools and other staff", "carry out the health education of the population and health staff",
        "develop responsibility for lifelong learning, professional development and better competences, in line with the needs of patients or users, the community and the labour market",
        "take part in the scientific research process", "do other work set by this Law and the bylaws under it"])
    a("36", PR, NUR, "carry out procedures for which she or he is not professionally trained and which can directly or indirectly harm the patient")
    breach = "commits a serious breach of work duty (teža povreda radne dužnosti) when she or he "
    n.rows("37", DE, NUR, [breach + "harms the patient's health by improper procedure out of negligence or ignorance", breach + "changes the manner and content of the therapy prescribed by the doctor", breach + "causes material damage on purpose"])
    a("38", OB, NUR, "inform at once, orally and in writing, the leader of the nursing or midwifery team and the competent doctor of medicine", "the patient refuses the prescribed procedure or therapy", refs=["čl. 16", PATIENT], quote=n.part("38", "U slučaju", "doktora medicine"))
    a("38", OB, "health worker (leader of the nursing or midwifery team, competent doctor of medicine)", "act towards the patient in line with the regulations on patients' rights", "the patient refuses the prescribed procedure or therapy", refs=PATIENT, quote=n.part("38", "a koji prema", "odgovornostima pacijenata"))
    a("39-1", DE, NUR, "is not responsible for not carrying out procedures of care or a prescribed procedure", ["despite the use of the best knowledge and skills", "the employer did not secure the prescribed medicines, means, the minimum tools or technical equipment in line with the minimum standards"])
    a("39-2", OB, NUR, "inform at once, orally and in writing, the persons of čl. 38", "the prescribed procedure cannot be carried out (st. 1)", refs=["čl. 38", "čl. 39 st. 1"])
    a("40-1", OB, NUR, "help every patient without delay", "in urgent states (hitna stanja)", quote=n.part("40-1", "U hitnim", "bez odgađanja"))
    a("40-1", OB, NUR, "receive other patients by the degree of medical priority or by the waiting list", "states that are not urgent", quote=n.part("40-1", "a ostale", "listi čekanja"))
    a("40-2", DE, "urgent states (hitna stanja)", "are those in which the lack of help could cause permanent harm to the patient's health or life", refs="čl. 40 st. 1")
    a("40-3", PE, NUR, "refuse help to a patient", ["the patient threatens the nurse or midwife, or is physically aggressive towards her or him or other health workers", "not in urgent states"])
    a("40-4", OB, NUR, "give the patient the necessary urgent medical help and apply urgent procedures within her or his competences", ["case of st. 3", "protection by the police or another form of protection is secured"], refs="čl. 40 st. 3")
    a("41-1", OB, NUR, "record all procedures carried out in the nursing or midwifery documentation, a part of the medical documentation, for each patient at all levels of health care", refs=RECORDS)
    a("41-2", DE, "nursing and midwifery documentation", "is a set of data for following the care given and controlling the quality of the care planned and given, and serves evaluation, professional supervision and other purposes under the regulations on patients' rights and on records", refs=["čl. 41 st. 1", PATIENT, RECORDS])
    a("42-1", DE, "nursing documentation (sestrinska dokumentacija)", "consists of the nursing care card, the card of polyvalent visiting nursing care, and other documents that the person giving nursing care collects and draws up")
    n.covered("42-1", "the action names the items a) to c).")
    a("42-2", DE, "midwifery documentation (primaljska dokumentacija)", "consists of the midwifery care card and other documents that the person giving midwifery care collects and draws up")
    n.covered("42-2", "the action names the items a) and b).")
    a("42-3", CO, MIN, "prescribe the content and forms of the documentation of st. 1 and 2", "on the proposal of the competent chamber of nurses and midwives", refs=["čl. 42 st. 1", "čl. 42 st. 2", RECORDS])


def nurses_control_and_final(n):
    a = n.add
    a("43", OB, NUR, "take part in setting up, developing and keeping the system for improving the quality and safety of health services and in the work of the commissions for it, in the institution or private practice where employed", refs=AKAZ)
    a("44-1", OB, NUR, "take part in the control of the quality of nursing and midwifery care")
    a("44-2", CO, "health worker (graduate nurse or nurse of higher education, or midwife, with additional education in quality control)", "carry out the control of quality", refs="čl. 44 st. 1")
    a("44-3", CO, AGENCY, "give the education in quality control", refs=["čl. 44 st. 2", AKAZ])
    a("45-1", OB, NURSE, "join the chambers of nurses-technicians", "nurses of all levels of education", quote=n.part("45-1", "medicinske sestre svih", "sestara - tehničara"))
    a("45-1", OB, "health worker (midwife; primalja)", "join the chambers of midwives", "the duty ('obavezno') is printed for nurses and read for midwives too", quote=n.part("45-1", "obavezno se", "komore primalja"))
    a("45-2", DE, "regulations on health care and on gender equality", "apply accordingly (shodno) to the organisation and work of the chambers", f"the regulations on health care: where {UNLESS}", refs=["čl. 45 st. 1", ZZZ, SEXES])
    a("46-1", PE, NCH, "give a nurse or midwife the award for an exceptional contribution and the improvement of work in nursing or midwifery care",
      "her or his work helped to solve health problems of the population, above all of endangered groups; to humanise relations among health workers; to improve care or its efficiency; to develop and introduce new methods; or had success in the professional training of health workers", refs="čl. 46 st. 3")
    a("46-2", OB, NCH, "set by a special regulation the uniform criteria and the procedure of giving the award", refs="čl. 46 st. 1")
    a("46-3", CO, "chamber (commission appointed by the competent chamber)", "decide on giving the award", refs="čl. 46 st. 1")
    a("47", CO, INSP, "carry out the health inspection supervision of this Law", refs=[ZZZ, INSPLAW])
    n.rows("48", PR, "health worker (person giving nursing or midwifery care; izvršilac zdravstvene, odnosno primaljske njege)", [
        "do the work of nursing or midwifery care contrary to this Law", ("change the manner and content of the therapy prescribed by the doctor", "čl. 37"), ("cause material damage on purpose", "čl. 37"),
        ("not inform at once, orally and in writing, the team leader and the competent doctor of medicine that the patient refuses the prescribed procedure or therapy", "čl. 38")], COURT_FINE, {"fine_min_km": 250, "fine_max_km": 1000}, "items '1.' to '4.'")
    a("49", DE, "penal provisions of the regulations on health care that govern the same matters", "apply accordingly (shodno) to nurses and midwives who work without a passed professional or specialist exam and who do not keep medical documentation, and to a health care institution or health worker in private practice who does not make the continuous training of nurses and midwives possible", refs=ZZZ)
    a("50", DE, "regulations on health care, health insurance, patients' rights, medicines and medical devices, pharmacy, infectious diseases, persons with mental disorders, transplantation, and blood and blood components", "apply accordingly (shodno) to the notion, organisation and conditions of the activity of nurses and midwives and their work, beside this Law", UNLESS,
      refs=[ZZZ, ZZO, PATIENT, MEDS, PHARM, INF, MENTAL, TRANS, BLOOD])
    n.rows("51", OB, MIN, [("adopt the regulation on the tasks nurses and midwives do independently and those they do in the health care team", "čl. 11 st. 6"), ("adopt the regulation on the need for, content and duration of the programmes of additional training", "čl. 28 st. 4")],
           f"within six months of the {N_IN}", {"deadline_months": 6, "deadline_from": "entry into force"})
    a("52", OB, "chamber (chambers of nurses and midwives in the Federation formed under the earlier regulations)", "align with this Law", f"within 12 months of the {N_IN}", {"deadline_months": 12, "deadline_from": "entry into force"})
    a("53", DE, "this Law", "enters into force on the eighth day after publication in the Službene novine Federacije BiH", "published on 5. 6. 2013, in force on 13. 6. 2013")


if __name__ == "__main__":
    for slug, sections in ((DOCTORS, (doctors_activity, doctors_conditions, doctors_rights_and_duties, doctors_control_and_final)),
                           (NURSES, (nurses_activity, nurses_conditions, nurses_rights_and_duties, nurses_control_and_final))):
        law = Act(slug)
        for section in sections:
            section(law)
        law.write()
