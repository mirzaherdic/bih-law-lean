#!/usr/bin/env python3
"""Writes norms.jsonl of the FBiH law on employment mediation and the social security of the unemployed (MH-3055).

  python3 scripts/corpus/fbih_employment_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl. Run it again after a rebuild: it overwrites norms.jsonl and coverage.jsonl. Every paragraph
and list item has a norm of its own; the two records of coverage.jsonl settle the points printed only as '(brisano)'.
"""
import json
import re

from fbih_veterans_laws_norms import CORPUS, Norms

SLUG = "zakon-o-posredovanju-u-zaposljavanju-i-socijalnoj-sigurnosti-nezaposlenih-osoba"
OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"

UN = "unemployed person (nezaposlena osoba)"
SVC = "employment service (cantonal; služba za zapošljavanje)"
INS = "Federal Employment Institute (Federalni zavod za zapošljavanje)"
BOTH = "Federal Employment Institute and employment services (Federalni zavod i službe za zapošljavanje)"
BOARD = "Federal Employment Institute (governing board; Upravni odbor)"
COMM = "Federal Employment Institute (advisory commission; savjetodavna komisija)"
GOV = "Government of the Federation of BiH (Vlada FBiH)"
MIN = "federal ministry responsible for labour (federalno ministarstvo)"
MINISTER = "federal minister (federalni ministar)"
CANTON = "canton (kanton)"
BODIES = "competent bodies of the Federation or the canton (nadležna tijela)"
AGENCY = "private agency (privatna agencija)"
EMP = "employer (poslodavac)"
LEGAL = "legal person (pravna osoba)"
RESP = "responsible person of the legal person (odgovorna osoba)"
BENEFIT = "unemployment benefit (novčana naknada)"
THIS = "this Law"
TRANSFER = "commission for the transfer of property, or the arbitrator (komisija, odnosno arbitar)"

LABOUR_OLD = "Zakon o radu (43/99, 32/00; as cited, earlier law, not the one of 26/16 in corpus/)"
PENSION = "Zakon o penzijskom i invalidskom osiguranju (fbih/zakon-o-penzijskom-i-invalidskom-osiguranju)"
HEALTH = "Zakon o zdravstvenom osiguranju (fbih/zakon-o-zdravstvenom-osiguranju)"
BUDGETS = "Zakon o budžetima Federacije Bosne i Hercegovine (20/98; as cited)"
INSTITUTIONS = "regulations on institutions (propisi o ustanovama; fbih/uredba-sa-zakonskom-snagom-o-ustanovama)"
ZUP = "Zakon o upravnom postupku (fbih/zakon-o-upravnom-postupku)"
PROPERTY = "Zakon o imovini Zavoda za zapošljavanje Bosne i Hercegovine (čl. 3)"
PAST = "transitional: a single act or time limit that has passed"
LIMIT = "in the amount of čl. 3 st. 2 (monthly income over 25 % of the average pay of the previous year)"


class Law(Norms):
    def provision(self, article):
        name, st, item = re.fullmatch(r"(čl\. \d+[a-z]?)(?: st\. (\d+))?(?: tač\. ([a-z]))?", article).groups()
        text = self.text[name][int(st or 1) - 1]
        return next(x for x in text.split("\n") if x.startswith(f"{item}) ")) if item else text.split("\n")[0] if article in WHOLE_IS_LEAD else text

    def items(self, where, modality, addressee, actions, conditions=(), values=None, refs=None):
        """One norm for each lettered item: {letter: action}; conditions, values and refs of single items by letter."""
        for letter, action in actions.items():
            own = conditions.get(letter, ()) if isinstance(conditions, dict) else conditions
            self.add(f"{where}-t{letter}", modality, addressee, action, own, (values or {}).get(letter), (refs or {}).get(letter, ()))


# provisions whose first line is quoted alone: the lines after it are items with norms of their own, or '(brisano)'
WHOLE_IS_LEAD = {"čl. 14 st. 1", "čl. 31 st. 2", "čl. 34 st. 1", "čl. 50 st. 3"}


def general(n):
    a = n.add
    a("1-1", DE, THIS, "governs the rights and duties of the Federation in setting and carrying out measures that promote the conditions for employment, the basic principles of employment mediation, the material and social security of unemployed persons during temporary unemployment, the founding, organisation and work of the Federal Employment Institute and of the cantonal employment services, the financing of employment activity and other matters",
      "respecting the powers of the cantons and their differences")
    a("1-2", CO, GOV, "adopt more detailed regulations on the matters of st. 1", "in accordance with this Law", refs="čl. 1 st. 1")
    a("2", PR, "any person", "put a person at a disadvantage under this Law because of race, colour, sex, language, religion, political or other opinion, national or social origin, property, birth or any other circumstance, membership or non-membership of a political party or of a trade union, or physical or mental difficulties",
      "the text names no addressee; čl. 56 fines a legal person and its responsible person", refs="čl. 56")
    a("3-1", DE, UN, "a person fit for work who is not in an employment relationship and meets items a) to g)", "items a) to g) are printed as one list with no 'and' or 'or'",
      quote="1.Nezaposlenom osobom, u smislu ovog zakona, smatra se osoba sposobna za rad koja nije u radnom odnosu a koja:")
    n.items("3-1", DE, UN, {
        "a": "has no registered company or other legal person, or gains no dividend from a share in a company or other legal person",
        "b": "has no registered craft business (obrt)", "c": "does not do agricultural activity",
        "d": "is not a beneficiary of a pension under the regulations on pension and disability insurance", "e": "is not a regular pupil or student",
        "f": "gains income on any ground (as printed: 'ostvaruje prihod po bilo kom osnovu')", "g": "is actively seeking work"},
        {"a": ["person with such income is still unemployed up to the limit of čl. 3 st. 2"], "c": ["applies from the entry into force of the regulations on agricultural activity (čl. 3 st. 3)"],
         "f": ["printed without 'ne' in the only text read, a consolidation not checked against 22/05; st. 2 treats persons of item f) as unemployed only up to its limit"]},
        refs={"a": "čl. 3 st. 2", "c": "čl. 3 st. 3", "d": PENSION, "f": "čl. 3 st. 2", "g": "čl. 3a"})
    a("3-2", DE, UN, "also a person of st. 1 a) or f)", "their monthly income is not over 25 % of the average pay of the previous year (Federal Statistics Institute)", {"percent_of_average_pay_max": 25}, ["čl. 3 st. 1 tač. a", "čl. 3 st. 1 tač. f"])
    a("3-3", DE, "čl. 3 st. 1 c) (agricultural activity)", "applies from the entry into force of the regulations that govern agricultural activity", refs="čl. 3 st. 1 tač. c")
    n.items("3a-1", DE, f"{UN}: actively seeking work", {
        "a": "reports regularly to the employment service", "b": "submits applications to employers, or places advertisements and answers advertisements and competitions",
        "c": "keeps to the programme of vocational guidance, training and retraining"}, "listed with items a) to c), no 'and' or 'or' printed")
    n.items("3b-1", OB, SVC, dict.fromkeys("abcdefghijklmnop", "stop keeping the person as unemployed in the basic records"), {
        "a": ["the person enters an employment relationship"], "b": ["the person refuses a suitable job"],
        "c": ["the person is found at work without an employment contract, a written statement of the employer or a decision on employment or appointment"],
        "d": ["the person registers a company or other legal person, or gains a dividend from a share in one " + LIMIT],
        "e": ["the person registers a craft business, or gains income on any ground " + LIMIT], "f": ["the person starts agricultural activity"],
        "g": ["the person meets the conditions for a pension under the regulations on pension and disability insurance"], "h": ["the person begins military service"],
        "i": ["the person begins to serve a prison sentence or a security, protective or educational measure of more than six months"], "j": ["the person reaches the age of 65"],
        "k": ["the person refuses to join education at the same level of qualification that the service organises and pays for to raise the chance of employment, or breaks it off or does not finish it without a justified reason"],
        "l": ["the person does not report to the service at two successive dates and does not tell it of justified reasons"], "m": ["the person does not meet the conditions on actively seeking work"],
        "n": ["the person signs off from the records"], "o": ["the person receives the benefit under čl. 30a (one-off payment)"], "p": ["the person becomes a regular pupil or student"]},
        {"i": {"sentence_months_over": 6}, "j": {"age_years": 65}, "l": {"count": 2}},
        {"d": "čl. 3 st. 2", "e": "čl. 3 st. 2", "g": PENSION, "i": "čl. 38", "m": "čl. 3a", "o": "čl. 30a"})
    a("3b-2", PE, "person removed from the records under čl. 3b st. 1", "register again", ["the circumstance for the removal has ended", "not in the cases of st. 1 c) and l), which have their own time limit"], refs="čl. 3b st. 1")
    a("3b-2", PR, "person removed from the records under čl. 3b st. 1 c) (found at work without a contract) or l) (did not report)", "register again within six months of the day the records ended", values={"waiting_months": 6}, refs=["čl. 3b st. 1 tač. c", "čl. 3b st. 1 tač. l"],
      quote="osim u slučaju iz stava 1. tač. c) i l) ovog člana kada je rok za ponovno prijavljivanje šest mjeseci od dana prestanka vođenja u evidenciji.")
    a("3b-3", OB, "labour inspection (nadležna inspekcija rada)", "tell the competent cantonal service of persons found at work without an employment contract, a written statement of the employer or a decision on employment or appointment", refs="čl. 3b st. 1 tač. c")


def organisation(n):
    a = n.add
    a("4-1", DE, INS, "is founded to meet the needs of employment and follow the labour market", "in accordance with this Law and other regulations")
    a("4-2", DE, INS, "is a public institution (javna ustanova)")
    a("4-3", DE, INSTITUTIONS, "apply to the founding, registration, activity, end and other matters of the work of the Federal Institute", "unless this Law provides otherwise")
    a("4-4", DE, INS, "works in public (rad je javan)")
    a("4-5", DE, INS, "is a legal person with its seat in Sarajevo")
    a("4a-1", DE, "organs of the Federal Employment Institute", "are the governing board and the director")
    a("4a-2", DE, BOARD, "has seven members", values={"count": 7})
    appoint = "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine (12/03, 34/03; fbih/zakon-o-ministarskim-vladinim-i-drugim-imenovanjima-federacije-bosne-i-hercegovine)"
    a("4a-3", CO, GOV, "appoint and dismiss the president and members of the governing board", "in accordance with the law on ministerial, government and other appointments", refs=appoint)
    a("4a-4", DE, BOARD, "is appointed for four years (president and members)", values={"mandate_years": 4})
    a("4a-5", CO, GOV, "appoint and dismiss the director of the Federal Institute")
    a("4b-1", DE, INS, "has an advisory commission")
    n.items("4b-2", CO, COMM, {
        "a": "give the governing board opinions on employment and social insurance policy and recommendations on the employment programme of the Institute that the competent bodies of the Federation adopt",
        "b": "give the governing board recommendations on the work programme of the Institute", "c": "give the governing board opinions on the Institute's work and recommendations for improving it"},
        {"b": ["the Government of the Federation gives its consent to the programme"]}, refs={"b": "čl. 6 st. 3"})
    a("4c", CO, BOARD, "form the advisory commission", refs="čl. 4b", quote="Savjetodavnu komisiju iz člana 4.b ovog Zakona formira Upravni odbor Federalnog zavoda")
    a("4c", DE, COMM, "has seven members: two representatives each of trade unions and employers, and one each of the Federal Ministry of Labour and Social Policy, the Federal Institute and the Chamber of Economy of the Federation", values={"count": 7},
      quote="čini je sedam članova i to po dva predstavnika sindikata i poslodavaca, te po jedan predstavnik Federalnog ministarstva rada i socijalne politike, Federalnog zavoda i Privredne komore Federacije.")
    a("4d", OB, f"{GOV}; {BOARD}", "take account of the representation of the sexes when the organs of the Institute are appointed and the advisory commission is formed", ["in accordance with the state law on gender equality", "the text names no actor; the appointing bodies are those of čl. 4a and 4c"],
      refs=["Zakon o ravnopravnosti spolova u Bosni i Hercegovini (16/03; state/zakon-o-ravnopravnosti-spolova-u-bosni-i-hercegovini)", "čl. 4a", "čl. 4c"])
    n.items("5", CO, INS, {
        "a": "follow and propose measures to improve employment and the social security of unemployed persons", "b": "follow and secure the carrying out of set policy and measures on labour and employment in the Federation and inform the competent federal bodies",
        "c": "manage the funds for material security during unemployment", "d": "follow, align and coordinate the work of the employment services in carrying out policy and measures on employment and the social security of the unemployed within the powers of the Federation",
        "e": "follow and propose measures to improve the employment and vocational rehabilitation of disabled persons and secure the conditions for their employment, together with the employment services",
        "f": "help to carry out programmes of vocational guidance, training and retraining of unemployed persons and their re-employment in suitable jobs", "g": "unite and keep the collective records on labour and employment of interest to the Federation and propose measures and funds for a single information system",
        "h": "follow the carrying out of treaties and agreements on labour and employment that concern the Federation", "i": "represent the employment services in relations with bodies and services of BiH, the Federation and Republika Srpska",
        "j": "approve the employment of foreign nationals and stateless persons", "k": "follow and take measures to create conditions for the return of citizens of the Federation from temporary work abroad and their employment",
        "l": "do other tasks set by law, the statute and acts of the Institute and by ILO conventions and recommendations on labour, employment and social policy", "m": "submit a yearly report on its work to the Parliament of the Federation", "n": "submit the united yearly financial plans of the Institute and the employment services to the federal ministry responsible for labour"},
        {"c": ["in accordance with this Law"], "j": ["on the proposal of the employment service", "in accordance with the law on the employment of foreigners"], "n": ["in accordance with the law on budgets"]},
        refs={"j": "Zakon o zapošljavanju stranaca (8/99; as cited)", "n": [BUDGETS, "čl. 51 st. 3"]})
    a("6-1", DE, INS, "has its organisation and way of work set by its statute and other acts", "in accordance with this Law")
    a("6-2", OB, INS, "undergo periodic external and internal audit", "in accordance with law")
    a("6-3", CO, GOV, "give consent to the statute and work programme of the Federal Institute")
    a("7", OB, INS, "cooperate with the employment services and the cantonal bodies competent for labour and employment in drawing up and carrying out framework employment programmes of interest to the Federation")
    a("8-1", CO, CANTON, "govern the founding, work, end of work and other matters of the work of the employment services", "unless this Law provides otherwise")
    a("8-2", DE, SVC, "has its organisation set by its statute and other acts", "in accordance with this Law and the regulations of the canton", refs="čl. 8 st. 1")
    a("8-3", CO, "government of the canton (vlada kantona)", "give consent to the statute and other acts of the employment services that govern the matters of st. 2", refs="čl. 8 st. 2")
    n.items("8-4", CO, SVC, {
        "a": "mediate in employment", "b": "gather data on unemployed persons and send them to the Federal Institute", "c": "inform about employment openings",
        "d": "cooperate with educational institutions to align educational programmes with employers' staffing needs", "e": "carry out programmes of vocational guidance, training and retraining of unemployed persons and their re-employment in suitable jobs",
        "f": "establish the rights of persons in the case of unemployment", "g": "issue work permits to foreign nationals and stateless persons", "h": "adopt and carry out programmes of measures for faster employment of categories of unemployed persons who are hard to employ",
        "i": "do other tasks set by this and other laws"}, refs={"a": "čl. 26 st. 1", "f": "čl. 35 st. 1", "g": "čl. 5 tač. j"})
    a("8-5", OB, SVC, "organise the gathering, exchange and publication of data on employed persons who seek a change of employment and other data that can matter for its basic activity")
    a("8-6", OB, SVC, "assess the labour market periodically", "by the instructions of the Federal Institute")
    a("9-1", DE, INSTITUTIONS, "apply to the founding, registration, organisation, activity and end of the employment service in a canton", "unless a regulation of the canton provides otherwise")
    a("9-2", OB, SVC, "undergo periodic external and internal audit", "in accordance with law")
    a("10", PE, "employers who need employees and persons who seek employment", "ask the employment service for help in finding the persons needed or finding work")
    a("11", OB, SVC, "cooperate with the other employment services, coordinate work and exchange the information on which they keep official records")
    a("12", OB, SVC, "send reports to the Federal Institute", "in the way and within the time limits set by an act of the Federal Institute")
    a("14-1", OB, SVC, "keep the necessary records of items a) to c)")
    n.items("14-1", OB, SVC, {"a": "keep records of unemployed persons", "b": "keep an individual record of each unemployed person", "c": "keep the records needed for the work of the service"})
    a("14-2", PE, SVC, "keep individual records also of persons for whom it mediates in employment")
    a("15-1", DE, "information on an individual (informacija koja se odnosi na pojedinca)", "is confidential", "the employment services or the Federal Institute came to it in their work")
    a("15-2", PR, BOTH, "give confidential information of st. 1 to another legal or natural person", ["unless a law provides for it", "the text names no actor"], refs="čl. 15 st. 1")
    a("15-3", OB, BOTH, "take all measures to secure and protect the documentation")
    a("16", OB, SVC, "send the data on which it keeps records", "on the request of competent bodies of the Federation or the canton", refs="čl. 15 st. 2")
    a("17", OB, SVC, "publish a yearly report on its activities")
    a("18", PE, "employed persons and persons equated with them", "register with the employment service for a change of employment, mediation, advice and information", "without a duty of regular reporting")
    a("19", CO, MINISTER, "prescribe the content, means, way, time limits and other matters of keeping the basic records on employment", "in accordance with this Law", refs="čl. 14", quote="u vezi sa vođenjem osnovnih evidencija u oblasti zapošljavanja, u skladu sa ovim zakonom, propisat će federalni ministar")
    a("19", CO, SVC, "prescribe the content, means, way, time limits and other matters of keeping records by its own act", "the records are set up by a regulation of the canton", refs="čl. 14", quote="odnosno propisat će se aktom službe za zapošljavanje, ako se radi o evidencijama ustanovljenim propisom kantona.")
    a("20-1", OB, EMP, "send the employment service a written notice of the employees whose work is no longer needed", "an employment contract is terminated in the sense of čl. 98 and 99 of the labour law as cited", refs=f"{LABOUR_OLD} čl. 98, 99")
    a("20-2", OB, EMP, "send the written notice of st. 1 within 15 days", values={"deadline_days": 15, "deadline_from": "day the employment contract was terminated"}, refs="čl. 20 st. 1")


def mediation(n):
    a = n.add
    a("21", CO, BODIES, "set measures to promote a higher rate of employment and a better structure of the employed")
    a("22", CO, "Federation (law) and canton (regulation)", "provide benefits and reliefs for employers who open new jobs and employ a larger number of unemployed persons", "to make the measures of čl. 21 effective", refs="čl. 21")
    n.items("23", OB, BODIES, dict(
        a="aim to secure reorientation and new employment because of technical and technological progress or structural economic changes on the labour market", b="aim to secure a shorter duration of unemployment",
        c="aim to secure skilled staff to the needs of the employer", d="aim to secure local and professional mobility of employed and unemployed persons", e="aim to secure priority in employment for disabled persons"),
        "by the measures of čl. 21; the list is not exhaustive ('naročito')", refs=dict.fromkeys("abcde", "čl. 21"))
    a("24", CO, SVC, "do vocational guidance of unemployed and other persons, training of the unemployed, retraining of employees whose work is no longer needed, encouragement of new jobs and other incentives", quote="poduzimanje drugih podsticajnih mjera, jeste djelatnost službe za zapošljavanje")
    a("24", CO, CANTON, "govern by its regulation the guidance, training, retraining and incentives", quote="a uređuje se propisom kantona.")
    a("25", DE, "employment mediation (posredovanje u zapošljavanju)", "all acts and measures taken, in accordance with law, to connect an unemployed person who seeks employment, or an employed person who seeks a change of employment, with an employer who needs an employee, for an employment relationship, an employment contract or other engagement")
    a("26-1", CO, SVC, "mediate in employment in the territory of the Federation", "in accordance with this Law and the regulation of the canton", refs="čl. 25")
    a("26-2", PE, AGENCY, "mediate in employment", "in accordance with this Law", refs=["čl. 26 st. 1", "čl. 26 st. 3"])
    a("26-3", OB, GOV, "set by its regulation the conditions and way of founding private agencies", refs="čl. 26 st. 2")
    a("27-1", PR, SVC, "charge for mediation in employment (usluge su besplatne)")
    a("27-2", PR, AGENCY, "charge persons who seek employment for mediation", refs="čl. 27 st. 1")


def benefits(n):
    a = n.add
    a("28-1", DE, "employees (zaposlenici)", "secure their material and social security during unemployment first of all by insurance for the case of unemployment", "in accordance with this and other laws")
    n.items("28-2", DE, "material and social security during unemployment", {"a": "includes the unemployment benefit", "b": "includes contributions for health and pension insurance"},
            {"a": ["in accordance with this Law"], "b": ["in accordance with this and other laws"]}, refs={"a": ["čl. 29", "čl. 30"], "b": "čl. 31"})
    a("29-1", PE, UN, f"gain the right to the {BENEFIT}", ["when the employment relationship ends, at least eight months of work without a break, or eight months with breaks in the last 18 months", "not excluded by čl. 36", "claim within the time limits of čl. 33"],
      {"work_months_min": 8, "reference_period_months": 18}, ["čl. 36", "čl. 33"])
    a("29-2", DE, "year of work, for the right to the benefit", "is a time of 12 months; part-time work is converted to full time", values={"months": 12})
    a("29-3", DE, "time spent at work of čl. 29 st. 1", "is the time of compulsory insurance under the regulations on the system of taxes and compulsory contributions", refs="čl. 29 st. 1")
    a("30-1", DE, BENEFIT, "is 40 % of the average net pay paid in the Federation in the last three months before the unemployed person's employment ended, as published by the Federal Statistics Institute", values={"percent_of_average_net_pay": 40, "reference_period_months": 3}, refs="čl. 50 st. 4")
    spans = {"a": (3, None, 5, "8 months to 5 years"), "b": (6, 5, 10, "5 to 10 years"), "c": (9, 10, 15, "10 to 15 years"), "d": (12, 15, 25, "15 to 25 years"), "e": (15, 25, 30, "25 to 30 years"), "f": (18, 30, 35, "30 to 35 years"), "g": (24, 35, None, "over 35 years")}
    for item, (months, low, high, words) in spans.items():
        values = {"period_months": months}
        values.update({"work_months_min": 8} if item == "a" else {"work_years_over": 35} if item == "g" else {"work_years_min": low})
        if high:
            values["work_years_max"] = high
        doubt = [] if item in "g" else [f"the bound of {high} years is in this row and in the next as printed" if high != 35 else "exactly 35 years is in this row only"]
        a(f"30-2-t{item}", OB, SVC, f"pay the unemployed person the {BENEFIT} for {months} months", [f"{words} spent at work", *doubt], values, "čl. 30 st. 1")
    a("30-3", OB, SVC, "count only the time at work after the end of the last established right to the benefit", ["the person used the benefit in full", "the person gains the right again"], refs="čl. 29")
    a("30-4", OB, SVC, "go on paying the benefit for the remaining time", ["the right ended because of new employment before its time ran out", "the person is unemployed again, not for the reasons of čl. 36", "if more favourable to the person"], refs="čl. 36")
    a("30a-1", PE, f"{UN} with the right to the benefit", "be paid the benefit in one sum that depends on the duration of the right", ["on the person's claim", "to found a company, shop or other form of independent activity, alone or with another person", "the text says it 'may' be paid (može se isplatiti)"], refs="čl. 30")
    a("30a-2", PR, f"{UN} paid under čl. 30a st. 1", "register with the employment service before the end of the time for which the one-off payment was received", refs="čl. 30a st. 1")
    a("30a-3", PE, f"{UN} paid under čl. 30a st. 1", "gain the right to the benefit again", "the conditions of čl. 29 are met", refs=["čl. 30a st. 1", "čl. 29"])
    a("31-1", OB, SVC, "secure health insurance for the unemployed person", ["in accordance with the regulations on health insurance", "the text names no actor"], refs=HEALTH)
    a("31-2", OB, SVC, "secure pension and disability insurance for the unemployed person", ["up to three years of pensionable service are missing for the conditions of the old-age pension", "in accordance with the regulations on pension and disability insurance", "the text names no actor"], {"missing_service_years_max": 3}, PENSION)


def procedure(n):
    a = n.add
    a("32-1", PE, UN, "claim the rights during unemployment at the employment service of the place of permanent residence (prebivalište)")
    a("32-2", PE, f"{UN} who left the permanent residence because of the state of war", "claim the rights during unemployment at the employment service of the place of stay (boravište)")
    a("33-1", PE, UN, "gain the right to the benefit by registering and claiming within 30 days", values={"deadline_days": 30, "deadline_from": "day the employment relationship ended, or the craft business or activity was signed off"}, refs=["čl. 29 st. 1", "čl. 33 st. 5"])
    a("33-2", PE, f"{UN} who missed the time limit of st. 1 for a justified reason", "register and claim within 30 days", values={"deadline_days": 30, "deadline_from": "day the reason for the delay ended"}, refs="čl. 33 st. 1")
    a("33-3", DE, "justified reason of čl. 33 st. 2", "is temporary incapacity for work under the regulations on health insurance", refs=["čl. 33 st. 2", HEALTH])
    a("33-4", PE, UN, "have the benefit from the first day after the end of the employment relationship", "claim within the time limits of st. 1 and 2", refs=["čl. 33 st. 1", "čl. 33 st. 2"])
    a("33-5", PE, UN, "have the benefit from the day of the claim to the end of the time for which it would be due", "claim after the time limits of st. 1 and 2", refs=["čl. 33 st. 1", "čl. 33 st. 2"])
    a("33-6", PR, UN, "have the benefit", "claim after the end of the time for which the benefit would be due under this Law", refs="čl. 30 st. 2")
    a("34-1", OB, "applicant for the benefit (osoba koja podnosi zahtjev)", "send the employment service all data needed to establish the right")
    a("35-1", CO, SVC, "decide by a decision (rješenje) on a claim for rights during unemployment")
    a("35-2", PE, "party", "appeal to the Federal Employment Institute against the decision of the employment service", refs="čl. 35 st. 1")
    a("35-3", PE, "party", "start an administrative dispute before the competent court against the decision of the Federal Employment Institute")
    a("35-4", DE, ZUP, "applies to deciding on rights during unemployment", "unless this Law provides otherwise")
    n.items("36", PR, UN, {"a": f"have the {BENEFIT}", "b": f"have the {BENEFIT}"},
            {"a": ["the person knowingly contributed to the end of the employment relationship"], "b": ["it is established that the person left the job voluntarily without a justified reason (čl. 37)"]}, refs={"b": "čl. 37"})
    a("37", DE, "justified reason for ending the employment relationship voluntarily (čl. 36)", "exists when, in all the circumstances, the unemployed person has no other acceptable option than to end it", "items a) to e) are examples, not exhaustive", refs="čl. 36",
      quote="Opravdan razlog, u smislu člana 36. ovog zakona, za dobrovoljno prekidanje radnog odnosa postoji u slučaju kada, s obzirom na sve okolnosti, nezaposlena osoba nema druge prihvatljive mogućnosti nego da prekine radni odnos.")
    n.items("37", DE, "justified reason for ending the employment relationship voluntarily (čl. 36)", {
        "a": "includes sexual or other abuse", "b": "includes discrimination in the sense of čl. 5 of the labour law", "c": "includes conditions of work that endanger health or safety", "d": "includes conduct of the employer contrary to law",
        "e": "includes pressure of the employer on the employee because of membership of a trade union or other organisation of employees"}, refs={"b": f"{LABOUR_OLD} čl. 5"})
    n.items("38-1", OB, SVC, {"a": f"suspend payment of the {BENEFIT}", "b": f"suspend payment of the {BENEFIT}"}, {"a": ["during military service or its completion"], "b": ["while a prison sentence of more than six months is served"]},
            {"b": {"sentence_months_over": 6}}, {"a": ["čl. 3b st. 1 tač. h", "čl. 38 st. 2"], "b": ["čl. 3b st. 1 tač. i", "čl. 38 st. 2"]})
    a("38-2", OB, SVC, "go on paying the benefit for the rest of the period for which the right was recognised", "the person registers with the employment service within 30 days", {"deadline_days": 30, "deadline_from": "end of the circumstance that led to the suspension"}, "čl. 38 st. 1")
    a("39", OB, f"{UN} who uses rights during unemployment", "report to the competent employment service every circumstance that affects the change or end of the rights", values={"deadline_days": 15, "deadline_from": "day the circumstance arose"}, refs=["čl. 32", "čl. 44 tač. d"])
    n.items("40", OB, UN, dict.fromkeys("abc", "return the amounts received or make good the costs of income to which the person had no right"), {
        "a": ["gained on a false statement or data the person knew or had to know to be false"], "b": ["gained in another unlawful way or to a greater extent than due"], "c": ["gained because the person did not report changes or circumstances that affect the end or extent of the right"]},
        refs={"a": ["čl. 42", "čl. 43"], "b": ["čl. 42", "čl. 43"], "c": ["čl. 39", "čl. 42", "čl. 43"]})
    a("41-1", OB, UN, "return to the employment service the amounts paid on the right during unemployment", ["returned to work by a final court decision or a decision of the employer", "the employer paid the person's pay and contributions for the time not worked"], refs="čl. 40")
    a("41-2", PE, SVC, "recover the amount paid for pension and disability insurance from the competent pension and disability insurance service", "in the case of st. 1", refs="čl. 41 st. 1")
    n.items("42", PR, SVC, dict.fromkeys("ab", "ask for the return of amounts received after 36 months"), "the text names no actor",
            {"a": {"limitation_months": 36, "deadline_from": "day the false statement was given or the false data were sent"}, "b": {"limitation_months": 36, "deadline_from": "day the changed circumstances arose"}}, {"a": "čl. 40 tač. a", "b": "čl. 40 tač. c"})
    n.items("43", PE, SVC, {"a": "ask for the return of amounts in instalments", "b": "ask for the return of a smaller amount", "c": "release the person from paying the whole amount"}, refs=dict.fromkeys("abc", "čl. 40"))
    n.items("44", DE, "rights of the unemployed person under this Law", dict.fromkeys("abcd", "end"), {
        "a": ["the person, without a justified reason, failed to accept suitable employment"], "b": ["the person gave false data with the claim"], "c": ["one of the conditions of čl. 3b is met"], "d": ["the person acted contrary to čl. 39"]},
        refs={"a": "čl. 3b st. 1 tač. b", "c": "čl. 3b", "d": "čl. 39"})


def financing(n):
    a = n.add
    n.items("45", DE, "funds for the needs of employment and the work of the Federal Institute and the employment services", {
        "a": "come from contributions paid by employers and employees", "b": "come from interest or income from deposits of the Federal Institute and the employment service", "c": "come from income from movable or immovable property that the Federal Institute and the employment service buy or gain"},
        {"a": ["in accordance with law"], "c": ["in accordance with law"]})
    a("46", DE, "funds of čl. 45 a) (contributions)", "go to the Federal Institute at 30 % and to the employment services at 70 %", values={"percent_federal_institute": 30, "percent_employment_services": 70}, refs="čl. 45 tač. a")
    a("47-1", PE, BOTH, "use the funds of čl. 45 to cover administrative costs", refs="čl. 45")
    a("47-2", PE, BOTH, "use their funds for the material and social security of unemployed persons and for programmes of social care for them")
    a("47-3", DE, "funds for the administrative costs of the employment services and the Federal Institute", "are set by the yearly financial plans", refs="čl. 51")
    a("48", OB, SVC, "use its funds, after administrative costs, for the material and social security of unemployed persons", refs="čl. 28")
    a("49-1", OB, SVC, "use the remaining funds for the measures of čl. 21 and 25", "its funds are enough for the material and social security of unemployed persons and administrative costs in the coming month", refs=["čl. 21", "čl. 25"])
    a("49-2", OB, SVC, "ask the Federal Institute for the missing funds with the monthly report", "its funds are not enough for the material and social security of unemployed persons and administrative costs in the coming month", refs="čl. 52")
    a("50-1", OB, INS, "use its funds, after administrative costs, for a more even material and social security of unemployed persons in the Federation", "in accordance with this Law")
    a("50-2", OB, INS, "unite all requests for funds", refs="čl. 49 st. 2")
    a("50-3", CO, INS, "allot the employment services the funds asked for", "with the approval of the federal ministry", refs="čl. 49 st. 2")
    n.items("50-3", OB, INS, {"a": "use the remaining funds to finance programmes for the labour market", "b": "divide the existing funds in proportion to each request"}, {"a": ["its funds are enough for the requests"], "b": ["its funds are not enough for the requests"]})
    a("50-4", OB, SVC, "lower the benefit paid for the month to all unemployed persons in its records, in the ratio that lets it pay the benefits", "its own income and the funds from the Federal Institute are not enough for all the benefits of that month", refs="čl. 30 st. 1")
    a("50-5", CO, INS, "supervise the use of the funds allotted", "in accordance with this Law")
    a("51-1", OB, BOTH, "draw up and send financial plans", "in the way and by the procedure of the law on budgets", refs=BUDGETS)
    a("51-2", OB, SVC, "submit its yearly financial plan to the Federal Institute")
    a("51-3", OB, INS, "submit the united financial plans to the federal ministry", refs="čl. 51 st. 1")
    a("52-1", OB, SVC, "submit a monthly report on its work to the Federal Institute", values={"interval_months": 1})
    a("52-2", OB, INS, "submit a report on its work, with data on its finances, to the federal ministry every three months", values={"interval_months": 3})
    a("53", CO, INS, "assess the business of the employment services")


def final(n):
    a = n.add
    a("54-1", DE, "administrative and other supervision of the lawfulness of the work of the employment service and private agencies in a canton", "is done in accordance with this Law and the regulation of the canton")
    a("54-2", CO, MIN, "supervise the lawfulness of the work of the employment service and private agencies in applying this Law and international agreements, and the lawfulness of the work of the Federal Institute", refs="čl. 54 st. 1")
    a("55", CO, "Federal labour inspection (Federalna inspekcija rada)", "do the inspection of the carrying out of this Law, other federal regulations and acts and international agreements on labour and employment")
    a("56-1", PR, LEGAL, "act contrary to čl. 2 (discrimination)", values={"fine_min_km": 1000, "fine_max_km": 10000}, refs="čl. 2")
    a("56-2", PR, RESP, "act contrary to čl. 2 (discrimination)", values={"fine_min_km": 500, "fine_max_km": 2000}, refs=["čl. 56 st. 1", "čl. 2"])
    a("56-3", PE, "person who considers that discrimination of čl. 2 was done against them", "claim damages through the competent court", refs="čl. 2")
    a("57-1", PR, LEGAL, "mediate in employment contrary to čl. 26", values={"fine_min_km": 1000, "fine_max_km": 4000}, refs="čl. 26")
    a("57-2", PR, RESP, "mediate in employment contrary to čl. 26", values={"fine_min_km": 250, "fine_max_km": 1000}, refs=["čl. 57 st. 1", "čl. 26"])
    a("58", OB, INS, "begin work within 30 days", PAST, {"deadline_days": 30, "deadline_from": "entry into force of this Law"})
    a("59", OB, INS, "take over from the Employment Institute of Bosnia and Herzegovina the employees, equipment, inventory, archive, files, documentation, means of work, premises and other property needed for its powers", PAST)
    a("60", OB, SVC, "take over from the Employment Institute of BiH and the existing cantonal employment services the employees, equipment, inventory, archive, files, documentation, means of work, premises and other property needed for its powers", PAST)
    a("61-1", OB, GOV, "appoint two representatives to the commission for the transfer of the property of the Employment Institute of BiH", PAST, {"count": 2}, ["čl. 59", "čl. 60", PROPERTY])
    a("61-2", CO, TRANSFER, "decide on taking over employees and on dividing the funds and other things of čl. 59 and 60", PAST, refs=["čl. 59", "čl. 60", PROPERTY])
    a("61-3", OB, f"{BOTH}; institutions of the Federation", "follow the decisions of the commission or the arbitrator", PAST, refs="čl. 61 st. 2")
    a("62", PE, "persons who received a benefit under the Zakon o zapošljavanju (Službeni list SRBiH 20/90)", "go on receiving the benefit under this Law", ["if they have a right to it", "transitional"], refs="Zakon o zapošljavanju (Službeni list SRBiH 20/90)")
    a("63", DE, "regulations and decisions on employment applied until this Law", "cease to apply in the Federation on the entry into force of this Law")
    a("64", DE, THIS, "is published without delay and enters into force on the day after publication", "41/01; the later wording follows 22/05 and 9/08", {"days_after_publication": 1})


def main():
    n = Law(SLUG)
    for part in (general, organisation, mediation, benefits, procedure, financing, final):
        part(n)
    n.write()
    records = [{"provision": provision, "status": "covered", "norms": [r["id"] for r in n.out if r["article"] == article], "note": f"Read: the norm carries the one point that stands; {deleted} printed '(brisano)'.", "issue": "MH-3055"}
               for provision, article, deleted in (("čl. 31 st. 2", "čl. 31 st. 2", "point 3 is"), ("čl. 34", "čl. 34 st. 1", "points 2 and 3 are"))]
    (CORPUS / SLUG / "coverage.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in records), encoding="utf8")


if __name__ == "__main__":
    main()
