#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Kanton 10 law on employment mediation and of six bylaws on child and maternity
allowances, support in a child's first year and health insurance (MH-3302).

  python3 scripts/corpus/hbz_employment_maternity_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl; "A|B" is the provision's text from the words A to the words B. A list that has no `tač.` form and stands in
one norm gets a `covered` record (`listed=True`). Run it again after a rebuild: it overwrites both files of each act.
"""
import json
import re
from pathlib import Path

CORPUS = Path(__file__).resolve().parents[2] / "corpus" / "canton-10"
LAW = "zakon-o-posredovanju-pri-uposljavanju-i-socijalnoj-sigurnosti-neuposlenih-osoba-hercegbosanske-zupanije"
HEALTH = "naputak-o-utvrdjivanju-prava-na-obvezno-zdravstveno-osiguranje-osoba-koje-nisu-osigurane-po-drugoj-osnovi"
CHILD = "odluka-o-djecjem-doplatku"
PAY = "odluka-o-pravu-na-naknadu-umjesto-place-zeni-majci"
MOTHER = "odluka-o-pravu-na-novcanu-pomoc-neuposlenoj-rodilji"
AMOUNT = "odluka-o-visini-iznosa-doplatka-za-djecu"
SUPPORT = "uredba-o-novcanoj-potpori-roditeljima-u-prvoj-godini-zivota-djeteta"
OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"

UN = "unemployed person (neuposlena osoba)"
SEEK = "unemployed person (neuposlena osoba): actively seeking work"
INST = "Cantonal Employment Institute (Županijski zavod za upošljavanje)"
BOARD = "Cantonal Employment Institute (governing board; Upravno vijeće)"
DIRECTOR = "Cantonal Employment Institute (director; ravnatelj)"
OFFICE = "branch offices of the Cantonal Employment Institute (ispostave za upošljavanje)"
AGENCY = "private agency (privatna agencija)"
CASH = "unemployment benefit (novčana naknada)"
GOV = "Government of the Canton (Vlada Hercegbosanske županije)"
LABOUR_MIN = "cantonal ministry responsible for labour (županijsko ministarstvo mjerodavno za rad)"
MIN = "Ministry (Ministarstvo rada, zdravstva, socijalne skrbi i prognanih HBŽ)"
HII = "Cantonal Health Insurance Institute (Zavod za zdravstveno osiguranje Hercegbosanske županije)"
CENTRE = "centre for social work or municipal social protection service (centar za socijalnu skrb ili općinska služba)"
BEN = "beneficiary (korisnik prava)"
APP = "applicant (podnositelj zahtjeva)"
EMPMOTHER = "employed mother (žena-majka u radnom odnosu)"
UNMOTHER = "unemployed mother after childbirth (neuposlena rodilja)"
COMP = "pay compensation of an employed mother (naknada umjesto plaće ženi-majci)"
CASHAID = "cash aid of an unemployed mother (novčana pomoć neuposlenoj rodilji)"
ALLOW = "child allowance (dječji doplatak)"
GRANT = "cash support of parents in the child's first year (novčana potpora)"

PASSIVE = "passive: the text names no body"
PAST = "transitional: a single act or time limit that has passed"
ZUP = "Zakon o upravnom postupku (fbih/zakon-o-upravnom-postupku)"
PENSION = "Zakon o penzijskom i invalidskom osiguranju (fbih/zakon-o-penzijskom-i-invalidskom-osiguranju)"
HEALTHLAW = "Zakon o zdravstvenom osiguranju (fbih/zakon-o-zdravstvenom-osiguranju)"
OLDLABOUR = "Zakon o radu Hercegbosanske županije (13/98, 7/05)"
LABOURNOTE = "the text cites the cantonal Labour Act 13/98, 7/05; the Labour Act in the corpus is 10/22 (canton-10/zakon-o-radu)"


class Act:
    def __init__(self, slug):
        self.slug, self.out, self.count, self.cover = slug, [], {}, {}
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (CORPUS / slug / "articles.jsonl").open(encoding="utf8"))}

    def paragraph(self, name, st):
        paragraphs = self.text[name]
        if st is None:
            return "\n".join(paragraphs)
        numbered = [p for p in paragraphs if p.startswith(f"({st})")]
        return numbered[0] if numbered else paragraphs[int(st) - 1]

    def add(self, where, modality, addressee, action, conditions=(), values=None, refs=(), quote=None, listed=False):
        number, st, item = re.fullmatch(r"(\d+|[IVX]+)(?:-(\d+))?(?:-t([a-z]))?", where).groups()
        article = f"čl. {number}" + (f" st. {st}" if st else "")
        text = self.paragraph(f"čl. {number}", st)
        if item:
            article += f" tač. {item}"
            text = re.search(rf"^{item}\).*?(?=\n[a-z]\)|\Z)", text, re.M | re.S).group()
        if quote and "|" in quote:
            start, end = quote.split("|")
            i = text.index(start)
            quote = text[i:text.index(end, i) + len(end)]
        base = f"cl-{where}"
        self.count[base] = self.count.get(base, 0) + 1
        ident = f"canton-10/{self.slug}#{base}" + (f".{self.count[base]}" if self.count[base] > 1 else "")
        self.out.append({"id": ident, "article": article, "modality": modality, "addressee": addressee, "action": action,
                         "conditions": [conditions] if isinstance(conditions, str) else list(conditions), "values": values or {},
                         "refs": [refs] if isinstance(refs, str) else list(refs), "quote": quote or text})
        if listed:
            self.cover[article] = ident

    def each(self, where, modality, addressee, action, items, conditions=(), values=None, refs=()):
        """One norm per lettered item. `action` None: the item is the action; otherwise the item is a condition of it.
        An item is a text or (text, values[, refs])."""
        number, _, st = where.partition("-")
        printed = re.findall(r"^([a-z])\) ?", self.paragraph(f"čl. {number}", st or None), re.M)
        if len(printed) != len(items):
            raise SystemExit(f"{self.slug} {where}: {len(items)} items written, {len(printed)} printed")
        common, rf = ([x] if isinstance(x, str) else list(x) for x in (conditions, refs))
        for letter, item in zip(printed, items):
            text, vals, own = (item, {}, ()) if isinstance(item, str) else (item + ((),))[:3]
            own = [own] if isinstance(own, str) else list(own)
            self.add(f"{where}-t{letter}", modality, addressee, action or text, ([text] if action else []) + common, {**(values or {}), **vals}, own + rf)

    def write(self):
        folder = CORPUS / self.slug
        (folder / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in self.out), encoding="utf8")
        if self.cover:
            (folder / "coverage.jsonl").write_text("".join(json.dumps({"provision": p, "status": "covered", "norms": [i], "note":
                "Read: the norm's action or conditions hold every item of the list, which has no `tač.` form.", "issue": "MH-3302"}, ensure_ascii=False) + "\n"
                for p, i in self.cover.items()), encoding="utf8")
        print(self.slug, len(self.out), "norms")


def law_general(n):
    a = n.add
    a("1", DE, "this Law", "governs employment mediation, vocational guidance, the education of unemployed persons, insurance for the case of unemployment, measures that encourage new employment and improve its conditions, the funds for employment activity, and the founding and work of the Cantonal Employment Institute and the employment services", "in accordance with the constitutions of the Federation and of the Canton")
    a("2", PR, "any person", "put a person at a disadvantage under this Law because of race, colour, sex, language, religion, political or other opinion, national or social origin, property, birth or any other circumstance, membership or non-membership of a political party or of a trade union, or physical or mental difficulties", "the text names no addressee; čl. 50 fines a legal person and its responsible person", refs="čl. 50")
    a("3", DE, UN, "a person fit for work who is not in an employment relationship and meets items a) to f)", "items a) to f) are printed as one list with no 'and' or 'or'", quote="Neuposlenom osobom|a koja:")
    n.each("3", DE, UN, None, [
        "has no registered craft business (obrt) or company",
        "does not do agricultural activity professionally, in the sense of being a registered agricultural producer",
        ("is not a beneficiary of a pension under the regulations on pension and disability insurance", {}, PENSION),
        "is not a regular pupil or student",
        ("gains income on any ground that is monthly not over 25 % of the average pay paid in the previous year (Federal Statistics Institute)", {"percent_of_average_pay_max": 25}),
        ("is actively seeking work", {}, "čl. 4")])
    n.each("4", DE, SEEK, None, ["reports regularly to the branch office (ispostava za upošljavanje)", "submits applications to employers, or places advertisements and answers advertisements and competitions", "keeps to the programme of vocational guidance, training and retraining"], "listed with items a) to c), no 'and' or 'or' printed")
    n.each("5-1", OB, INST, "stop keeping the person as unemployed in the basic records", [
        "the person enters an employment relationship",
        "the person refuses a suitable job",
        "the person is found at work without an employment contract, a written statement of the employer or a decision on employment or appointment",
        "the person registers a craft business or a company",
        ("the person gains income on any ground over the amount of čl. 3 e) (25 % of the average pay of the previous year)", {"percent_of_average_pay_over": 25}, "čl. 3 tač. e"),
        "the person starts to do agricultural activity professionally",
        ("the person meets the conditions for a pension under the regulations on pension and disability insurance", {}, PENSION),
        "the person starts military service",
        ("the person starts to serve a prison sentence or a security, protective or educational measure longer than six months", {"sentence_months_over": 6}),
        ("the person reaches 65 years of age", {"age_years": 65}),
        "the person refuses to join education at the same level of qualification, organised and paid for by the employment service to raise their chances of employment, or breaks it off or does not finish it without a justified reason",
        ("the person does not report to the employment service for two consecutive terms and does not tell it the justified reasons", {"consecutive_terms": 2}),
        ("the person does not meet the conditions of actively seeking work", {}, "čl. 4"),
        "the person signs off from the records",
        ("the person receives the benefit under čl. 30 (one-off payment)", {}, "čl. 30"),
        "the person becomes a regular pupil or student"])
    a("5-2", PE, "person removed from the records", "register in the records again", "the circumstances for which the person was removed have ended", refs="čl. 5 st. 1", quote="Osobe iz stavka 1.|prestale voditi")
    a("5-2", PR, "person removed from the records", "register in the records again before six months have passed", ["removed under st. 1 c) (work without a contract) or l) (did not report)", "the text prints 'c) i 1)'; the list has an item l) and no item 1)"], {"waiting_months": 6}, ["čl. 5 st. 1 tač. c", "čl. 5 st. 1 tač. l"], "osim u slučajevima|u evidenciji.")
    a("5-3", OB, "labour inspectorate (mjerodavna inspekcija rada)", "inform the Cantonal Employment Institute of persons found at work without an employment contract, a written statement of the employer or a decision on employment or appointment", refs="čl. 5 st. 1 tač. c")


def law_institute(n):
    a = n.add
    a("6-1", DE, INST, "is founded to meet the needs of employment and to follow movements on the labour market", "in accordance with this Law and other regulations")
    a("6-2", DE, INST, "is a public institution (javna ustanova)")
    a("6-3", DE, "regulations on institutions (propisi o ustanovama)", "apply to the founding, registration, activity, end and other questions of the work of the Cantonal Employment Institute", "unless this Law provides otherwise", refs="Zakon o ustanovama (canton-10/zakon-o-ustanovama)")
    a("6-4", DE, INST, "its work is public")
    a("6-5", DE, INST, "is a legal person with its seat in Livno")
    a("7-1", DE, INST, "its organs are the governing board and the director")
    a("7-2", DE, BOARD, "has five members", values={"count": 5})
    a("7-3", CO, GOV, "appoint and dismiss the president and members of the governing board", "in accordance with the federal law on ministerial, government and other appointments (12/03, 34/03)", refs="Zakon o ministarskim, vladinim i drugim imenovanjima Federacije BiH (fbih/zakon-o-ministarskim-vladinim-i-drugim-imenovanjima-federacije-bosne-i-hercegovine)")
    a("7-4", DE, BOARD, "its president and members are appointed for four years", values={"mandate_years": 4})
    a("7-5", CO, GOV, "appoint and dismiss the director of the Cantonal Employment Institute", "in accordance with the federal law on ministerial, government and other appointments", refs="Zakon o ministarskim, vladinim i drugim imenovanjima Federacije BiH (fbih/zakon-o-ministarskim-vladinim-i-drugim-imenovanjima-federacije-bosne-i-hercegovine)")
    n.each("8-1", CO, INST, None, [
        "mediate in employment", "collect data on unemployed persons", "inform about possibilities of employment",
        "cooperate with educational institutions to bring their programmes in line with employers' needs for staff",
        "carry out programmes of vocational guidance, training and retraining of unemployed persons and their new employment in suitable jobs",
        "establish the rights of persons for the case of unemployment",
        ("issue work permits to foreign nationals and stateless persons on the basis of the approval of the Federal Employment Institute", {}, "Zakon o zapošljavanju stranaca (FBiH)"),
        "adopt and carry out programmes of measures for the faster employment of categories of unemployed persons who are hard to employ",
        "do other tasks set by this Law and other regulations"])
    a("8-2", OB, INST, "organise the collection, exchange and publication of data on employed persons who seek a change of employment and of other data relevant to the tasks of st. 1", refs="čl. 8 st. 1")
    a("8-3", OB, INST, "assess the labour market periodically, to gain data and give information on its movements")
    a("9-1", DE, INST, "its organisation and way of work are set by its statute and other acts", "in accordance with this Law")
    a("9-2", OB, INST, "undergo periodic external and internal audit", "in accordance with law")
    a("9-3", CO, GOV, "give consent to the statute and the programme of work of the Cantonal Employment Institute", refs="čl. 9 st. 1")
    a("10-1", DE, OFFICE, "are founded in the municipalities by the acts of čl. 9 st. 1 and mediate in employment", "in accordance with this Law", refs="čl. 9 st. 1")
    a("10-2", CO, INST, "coordinate the work of the branch offices")
    a("10-3", OB, OFFICE, "deliver reports to the Cantonal Employment Institute", "in the way and within the time limits of the Institute's acts")
    a("10-4", OB, OFFICE, "cooperate with each other")
    a("11", OB, INST, "cooperate with other employment services and with the cantonal bodies responsible for labour and employment in making and carrying out framework employment programmes of interest to the Canton")
    a("12", PE, "employers who need employees and persons who seek employment", "ask the Cantonal Employment Institute and the branch offices for help in finding the persons, or the job or engagement, they need")
    a("13-1", OB, "Cantonal Employment Institute and its branch offices", "keep the necessary records of: 1. unemployed persons; 2. each unemployed person individually; 3. employed persons who seek a change of employment; 4. employed and unemployed foreign nationals and stateless persons with temporary residence in the Canton; 5. other matters necessary for their work", PASSIVE, listed=True)
    a("13-2", OB, INST, "set by its act the content, means, way, time limits and other questions of keeping the records of st. 1", refs="čl. 13 st. 1")
    a("14", OB, INST, "deliver the data it keeps records of", "at the request of the competent bodies of the Canton")
    a("15", OB, INST, "publish a yearly report on its activities", values={"count_per_year": 1})
    a("16", PE, "employed persons and persons equal to them (uposleni ili s njima izjednačene osobe)", "register with the Cantonal Employment Institute or a branch office to change employment, or for mediation, advice and information, without a duty to report regularly")
    a("17-1", OB, "employer (poslodavac)", "deliver to the Cantonal Employment Institute or the branch office a written notice of the employees whose work is no longer needed", ["employment is terminated within the meaning of čl. 101 and 102 of the cantonal Labour Act", LABOURNOTE], refs=OLDLABOUR + " čl. 101, 102")
    a("17-2", OB, "employer (poslodavac)", "deliver the written notice of st. 1 within 15 days", values={"deadline_days": 15, "deadline_from": "day the employment contract was terminated"}, refs="čl. 17 st. 1")


def law_mediation(n):
    a = n.add
    a("18", CO, "competent bodies of the Canton (mjerodavna tijela Županije)", "set measures that promote reaching and keeping a higher rate of employment and a better structure of the employed", "čl. 20 st. 2 names the Government of the Canton for the measures of čl. 20 st. 1", refs="čl. 20 st. 2")
    a("19-1", PE, GOV, "provide benefits and reliefs for employers who open new jobs and employ a larger number of unemployed persons, or who employ certain categories of unemployed persons", "under the conditions set by this Law", refs="čl. 18")
    a("19-2", CO, GOV, "set the programme that encourages employment and the benefits and reliefs for employers", "on the proposal of the minister responsible for labour and employment")
    a("19-3", OB, "budget of the Canton (Proračun Županije)", "secure funds for the measures of čl. 18 and the benefits of st. 1", ["in accordance with the policy of encouraging employment", PASSIVE], refs=["čl. 18", "čl. 19 st. 1"])
    n.each("20-1", DE, "measures of čl. 18 (aims)", None, [
        "reorientation and new employment because of technical and technological advances or economic and structural changes on the labour market",
        "a shorter duration of unemployment", "skilled staff according to the needs of mobility of employed and unemployed persons",
        "priority in employment for persons with disability (invalidne osobe)"], "the text says 'nastojat će se naročito osigurati' (an effort, not a result)", refs="čl. 18")
    a("20-2", CO, GOV, "set the measures of st. 1", "in accordance with law", refs="čl. 20 st. 1")
    a("21-1", DE, INST, "its activity is vocational guidance of unemployed and other persons in the choice of occupation, training of the unemployed and retraining of employed persons whose work is no longer needed, encouraging the opening of new jobs and taking other incentive measures")
    a("21-2", CO, BOARD, "give consent to the Institute's programmes for the activity of st. 1", refs="čl. 21 st. 1")
    a("22", DE, "employment mediation (posredovanje pri upošljavanju)", "all acts and measures taken, in accordance with law, to connect an unemployed person who seeks employment, or an employed person who seeks a change of employment, with an employer who needs an employee, for an employment relationship, an employment contract or other engagement")
    a("23-1", CO, OFFICE, "mediate in employment in the municipalities", "in accordance with this Law and the regulations of the Canton", refs="čl. 22")
    a("23-2", PE, AGENCY, "mediate in employment", ["in accordance with law and the regulations", "a legal person"], refs=["čl. 23 st. 1", "čl. 51"])
    a("23-3", OB, GOV, "set by its regulation the conditions and way of founding private agencies")
    a("24-1", PR, "Cantonal Employment Institute and its branch offices", "charge for mediation in employment (usluge su besplatne)")
    a("24-2", PR, AGENCY, "charge persons who seek employment for mediation", refs="čl. 24 st. 1")


def law_benefit(n):
    a = n.add
    a("25-1", DE, "employees (uposlenici)", "secure their material and social security during unemployment first of all by insurance for the case of unemployment", "in accordance with this and other laws")
    n.each("25-2", DE, "material and social security during unemployment", None, [
        "includes the unemployment benefit (novčana naknada), in accordance with this Law",
        "includes contributions for health and pension insurance, in accordance with this Law and the laws on contributions"], refs="čl. 25 st. 1")
    a("26-1", PE, UN, "have the right to health insurance", "in accordance with the regulations on health insurance", refs=HEALTHLAW)
    a("26-2", PE, UN, "have pension and disability insurance secured", ["up to three years of pension service are missing to the conditions for an old-age pension", "in accordance with the regulations on pension and disability insurance"], {"missing_service_years_max": 3}, PENSION)
    a("27-1", PE, UN, "gain the right to the unemployment benefit (novčana naknada)", ["when the employment relationship ends, at least eight months of work without a break, or eight months with breaks in the last 18 months", "not excluded by čl. 35", "claim within the time limits of čl. 32"], {"work_months_min": 8, "reference_period_months": 18}, ["čl. 35", "čl. 32"])
    a("27-2", DE, "year of work, for the right to the benefit", "is a time of 12 months; part-time work is converted to full time", values={"months": 12})
    a("27-3", DE, "time spent at work (čl. 27 st. 1)", "is the time of compulsory insurance under the regulations on taxes and compulsory contributions", refs="čl. 27 st. 1")
    a("28", DE, CASH, "is 40 % of the average net pay paid in the Federation in the last three months before the unemployed person's employment ended, as published by the Federal Statistics Institute", values={"percent_of_average_net_pay": 40, "reference_period_months": 3})
    rows = [(3, "eight months to 5 years", {"work_months_min": 8, "work_years_max": 5}), (6, "5 to 10 years", {"work_years_min": 5, "work_years_max": 10}), (9, "10 to 15 years", {"work_years_min": 10, "work_years_max": 15}),
            (12, "15 to 25 years", {"work_years_min": 15, "work_years_max": 25}), (15, "25 to 30 years", {"work_years_min": 25, "work_years_max": 30}), (18, "30 to 35 years", {"work_years_min": 30, "work_years_max": 35}), (24, "more than 35 years", {"work_years_over": 35})]
    for i, (months, span, values) in enumerate(rows, 1):
        bound = [f"the bound of {values['work_years_max']} years is in this row and in the next as printed"] if 5 <= values.get("work_years_max", 0) < 35 else []
        a("29-1", OB, INST, f"pay the unemployed person the unemployment benefit (novčana naknada) for {months} months (point {i})", [f"{span} spent at work"] + bound, {"period_months": months, **values}, "čl. 28", f"{i}. |godina")
    a("29-2", DE, "time spent at work on a new right to the benefit", "only the time at work after the last established right to the benefit ended counts", ["the unemployed person used the whole benefit", "the text cites čl. 28 for the time spent at work; that is in čl. 27"], refs=["čl. 28", "čl. 27"])
    a("29-3", OB, INST, "continue to pay the benefit for the remaining time", ["the right ended by new employment before its time ran out", "the person is unemployed again, other than for the reasons of čl. 35", "it is more favourable for the person", PASSIVE], refs="čl. 35")
    a("30-1", PE, INST, "pay the benefit as one sum", ["at the request of an unemployed person who has the right to it", "according to the established duration of the right (čl. 29)", "for founding, alone or with another person, a company, a craft business or another form of independent activity", PASSIVE], refs="čl. 29")
    a("30-2", PR, UN, "register with the employment service before the time for which the one-off payment was received has passed", "the benefit was paid under st. 1", refs="čl. 30 st. 1")
    a("30-3", PE, UN, "gain the right to the benefit again", ["the benefit was paid under st. 1", "the conditions of čl. 27 are met"], refs=["čl. 30 st. 1", "čl. 27"])


def law_procedure(n):
    a = n.add
    a("31-1", DE, UN, "exercises the rights during unemployment at the branch office of the place of permanent residence (prebivalište)")
    a("31-2", DE, UN, "exercises the rights during unemployment at the branch office of the place of stay (boravište)", "left the place of permanent residence because of the war")
    a("32-1", OB, UN, "register and file the claim for the benefit within 30 days", values={"deadline_days": 30, "deadline_from": "day the employment relationship ended, or the craft business or activity was signed off"})
    a("32-2", PE, UN, "register and file the claim within 30 days of the end of the reason for the delay", "missed the time limit of st. 1 for justified reasons", {"deadline_days": 30, "deadline_from": "day the reason for the delay ended"}, "čl. 32 st. 1")
    a("32-3", DE, "justified reason for the delay (čl. 32 st. 2)", "is temporary unfitness for work under the regulations on health insurance", refs=["čl. 32 st. 2", HEALTHLAW])
    a("32-4", DE, CASH, "belongs to the unemployed person from the first day after the employment relationship ended", "the claim is filed within the time limits of st. 1 and 2", refs=["čl. 32 st. 1", "čl. 32 st. 2"])
    a("33", OB, "person who claims the benefit", "deliver to the branch office all data needed to establish the right")
    a("34-1", CO, DIRECTOR, "decide by a decision (rješenje) on the claim for rights during unemployment")
    a("34-2", PE, "party", "appeal against the decision of the Cantonal Employment Institute to the Federal Employment Institute", "the text sets no time limit", refs="čl. 34 st. 1")
    a("34-3", PE, "party", "start an administrative dispute before the competent court against the decision of the Federal Employment Institute")
    a("34-4", DE, "Administrative Procedure Act (Zakon o upravnom postupku)", "applies to decisions on rights during unemployment", "unless this Law provides otherwise", refs=ZUP)
    n.each("35", PR, UN, "have the right to the unemployment benefit", ["the person knowingly contributed to the end of the employment relationship", ("it is established that the person left the job voluntarily without a justified reason", {}, "čl. 36")])
    just = "justified reason to leave the job voluntarily (čl. 35)"
    a("36", DE, just, "exists when, in view of all circumstances, the unemployed person has no other acceptable option than to end the employment relationship", refs="čl. 35", quote="Opravdanim razlogom|prekine radni odnos.")
    n.each("36", DE, just, None, ["sexual or other abuse", ("discrimination within the meaning of čl. 4 of the Labour Act; " + LABOURNOTE, {}, OLDLABOUR + " čl. 4"), "working conditions that endanger health or safety", "the employer acts contrary to law", "the employer's pressure on the employee for membership of a trade union or another organisation of employees"], "the list is not exhaustive ('posebice …, ali ne isključivo')")
    n.each("37-1", OB, INST, "suspend the payment of the benefit", ["during military service", ("while the person serves a prison sentence longer than six months", {"sentence_months_over": 6})], PASSIVE)
    a("37-2", OB, INST, "continue to pay the benefit for the rest of the recognised time", ["the person registers with the employment service within 30 days of the end of the circumstance that led to the suspension", PASSIVE], {"deadline_days": 30, "deadline_from": "end of the circumstance that led to the suspension"}, "čl. 37 st. 1")
    a("38", OB, UN, "report to the branch office every circumstance that affects a change or the end of the right", "exercises a right during unemployment", {"deadline_days": 15, "deadline_from": "day the circumstance arose"})
    n.each("39", OB, UN, "return the sums received, or compensate the costs", ["gained the right on an incorrect statement or data that the person knew or must have known to be incorrect", "gained the right in some unlawful way or to a larger extent than due", ("did not report changes or circumstances that affect the end of the right or its extent", {}, "čl. 38")], "received a payment to which the person had no right")
    a("40-1", OB, UN, "return to the Cantonal Employment Institute the sums paid on the restored right during unemployment", ["returned to work by a final court decision or a decision of the employer", "the employer paid the pay and the contributions for the time not worked"], refs="čl. 39")
    a("40-2", PE, INST, "recover the sum paid for pension and disability insurance from the competent pension and disability insurance service")
    n.each("41", PR, INST, "ask for the return of the sums received after 36 months", ["counted from the day the incorrect statement or data were given", "counted from the day the changed circumstances arose"], PASSIVE, {"limitation_months": 36})
    n.each("42-1", PE, INST, None, ["ask for the return of the sums received in instalments", "ask for the return of a smaller sum", "release the person from the duty to pay the whole sum"])
    a("42-2", CO, DIRECTOR, "decide on the way of returning the sums of čl. 41 or on the release from the duty to return them", refs="čl. 41")
    n.each("43", DE, "rights of the unemployed person under this Law", "end", ["the person failed, without a justified reason, to accept suitable employment", "the person gave false data when filing the claim", ("one of the conditions of čl. 5 is met", {}, "čl. 5"), ("the person acted contrary to čl. 38 (duty to report)", {}, "čl. 38")])


def law_final(n):
    a = n.add
    n.each("44", DE, "funds for employment and for the work of the Institute and its branch offices", None, ["contributions paid by employers, in accordance with law", "interest or income from deposits made by the Cantonal Employment Institute", "income from movable or immovable property the Institute buys or gains in accordance with law"], "in accordance with this Law")
    a("45-1", DE, "funds of čl. 44 (use)", "1. cover the administrative costs of the Cantonal Employment Institute and its branch offices", refs="čl. 44", quote="1. |za upošljavanje;")
    a("45-1", DE, "funds of čl. 44 (use)", "2. secure the material and social security of unemployed persons and carry out the programme of their social care", refs="čl. 44", quote="2. |neuposlenih osoba.")
    a("45-2", DE, "funds for administrative costs", "are set by the yearly financial plan")
    a("46", OB, INST, "use the funds for the measures of čl. 18 and 22", "the funds available are established to be enough for the material and social security of unemployed persons and the administrative costs of the coming month", refs=["čl. 18", "čl. 22"])
    a("47", OB, INST, "deliver a report on its work and finances to the cantonal ministry responsible for labour at least once a year", values={"count_per_year_min": 1})
    a("48", CO, LABOUR_MIN, "supervise (administrative and other supervision) the lawfulness of the work of the Cantonal Employment Institute, its branch offices and private agencies in applying this Law")
    a("49", CO, "inspectorate for labour and employment (mjerodavna inspekcija za rad i upošljavanje)", "carry out inspection of the execution of this Law and of the regulations on labour and employment")
    a("50-1", PR, "legal person (pravna osoba)", "act contrary to čl. 2 (discrimination)", "misdemeanour", {"fine_min_km": 1000, "fine_max_km": 10000}, "čl. 2")
    a("50-2", PR, "responsible person in the legal person (odgovorna osoba)", "commit the misdemeanour of st. 1", "misdemeanour", {"fine_min_km": 500, "fine_max_km": 2000}, ["čl. 50 st. 1", "čl. 2"])
    a("50-3", PE, "any person", "claim damages before the competent court", "considers that discrimination under čl. 2 was carried out against them", refs="čl. 2")
    a("51", PR, "legal person (pravna osoba)", "mediate in employment contrary to čl. 23", "misdemeanour", {"fine_min_km": 1000, "fine_max_km": 4000}, "čl. 23", "Novčanom kaznom|ovog Zakona")
    a("51", PR, "responsible person in the legal person (odgovorna osoba)", "commit the misdemeanour of st. 1", ["misdemeanour", "the text speaks of 'stavak 1.'; the gazette prints both paragraphs as one"], {"fine_min_km": 250, "fine_max_km": 1000}, ["čl. 51", "čl. 23"], "Za prekršaj iz stavka 1.|1.000,00 KM.")
    a("52-1", DE, INST, "continues its work in accordance with this Law", PAST)
    a("52-2", OB, INST, "align its work and acts with this Law", PAST, {"deadline_days": 60, "deadline_from": "entry into force of this Law"})
    a("53", PE, "persons who received the benefit under the law of 11/99", "continue to receive the benefit in accordance with this Law", ["they have the right to it", PAST])
    a("54", DE, "law of the same subject (11/99) and other employment regulations and decisions applied until then", "cease to apply in the Canton on the entry into force of this Law")
    a("55", DE, "this Law", "enters into force on the eighth day after publication", values={"days_after_publication": 8})


def health(n):
    a = n.add
    right = "right to compulsory health insurance of persons not insured on another ground"
    z = lambda k: f"Obrazac Z{k} (form not in the corpus)"
    notins = "a certificate of the area office of the Health Insurance Institute of the place of residence that "
    family = notins + "no family member (čl. 20 of the federal Health Insurance Act) is insured on another ground"
    residence = "a certificate of permanent residence of the CIPS service not older than three months"
    a("1", DE, "this Instruction", "sets the way and procedure of exercising the right to compulsory health insurance of persons not insured on another ground in the Canton, by categories: I. persons over 65 years of age; II. children of preschool age until regular schooling starts; III. beneficiaries of social protection; IV. persons with the recognised status of displaced person; V. persons with the recognised status of civilian victim of war with 60 % or more of bodily damage and persons with disability of groups I and II with 90 % and 100 % of bodily damage; VI. children not in regular education until 18 years of age", values={"age_over_category_1": 65, "organism_damage_percent_min_civilian_victim": 60, "age_max_category_6": 18}, listed=True)
    a("2-1", CO, CENTRE, "conduct the first-instance administrative procedure on the " + right, "by the place of permanent residence", refs="čl. 1")
    a("2-2", DE, "Administrative Procedure Act (Zakon o upravnom postupku FBiH)", "applies to the procedure, with other relevant federal and cantonal regulations", "unless this Instruction provides otherwise", refs=ZUP)
    a("2-3", OB, CENTRE, "conduct the procedure at the request of the party, and of its own motion on the proposal of a family member, a health institution, a local community or another body", ["for children of preschool age and children not in regular education until 18 the request is filed by a parent or legal guardian", PASSIVE])
    a("2-4", DE, APP, "is materially and criminally liable for the correctness of the data in the request")
    a("3-1", OB, "person over 65 years of age", "file the request in person on form Z1", "the text prints 'Obrascu Zl' (letter l)", {"age_over": 65}, z(1))
    a("3-2", OB, "person over 65 years of age", f"attach to the request: an identity card (for inspection); an extract from the register of births; {residence}; a certificate of the municipal service, not older than three months, that no craft business is registered; a statement certified in the municipality of residence that the person has no other income on which compulsory health insurance could be gained; the household list (kućna lista); {family}", values={"document_age_months_max": 3, "age_over": 65}, refs=["čl. 3 st. 1", HEALTHLAW + " čl. 20"], listed=True)
    a("4-1", OB, "parent or legal guardian of the child", "file the request for a child of preschool age on form Z2", "until regular schooling starts", refs=z(2))
    a("4-2", OB, "parent or legal guardian of the child", f"attach to the request: their identity card (for inspection); an extract from the register of births of the child; {residence}; {notins}the parent or legal guardian is not insured on another ground", values={"document_age_months_max": 3}, refs="čl. 4 st. 1", listed=True)
    kinds = [("beneficiary of the maintenance aid (pomoć za uzdržavanje)", "file the request in person on form Z3", "decision of the centre or service recognising the right to the maintenance aid", "the household list", family, ["Zakon o socijalnoj skrbi (canton-10/zakon-o-socijalnoj-skrbi) čl. 20"], ()),
             ("beneficiary of the right to training for life and work (osposobljavanje za život i rad)", "file the request in person on form Z3", "decision of the centre or service approving the right to training for life and work", "the household list", family, [], ()),
             ("foster carer (udomitelj)", "file the request for a person placed in another family on form Z3", "decision of the centre or service on the placement in another family (foster care)", "the household list of the family of placement", family, [], "the household list and the certificate: only for a family of relatives or a child without parents")]
    for st, (who, filing, decision, household, certificate, refs, cond) in enumerate(kinds, 1):
        a(f"5-{st}", OB, who, filing, refs=[z(3)] + refs, quote="Zahtjev za|ovog Naputka.")
        a(f"5-{st}", OB, who, f"attach to the request: the {decision}; {household}; {certificate}", cond, refs=HEALTHLAW + " čl. 20", quote="Uz zahtjev|po drugoj osnovi.", listed=True)
    a("5-4", OB, "family member of a person placed in a social protection institution", "file the request on form Z3", refs=z(3), quote="Zahtjev za|član obitelji")
    a("5-4", PE, "health institution, local community or another interested body", "propose the procedure for a person placed in a social protection institution", "the person has no family members", quote="ukoliko osoba|zainteresirano tijelo")
    a("5-4", OB, CENTRE, "conduct the procedure of its own motion on form Z3", ["a body proposed it under this paragraph", "the person is placed in a social protection institution"], refs=z(3), quote="u kojem slučaju|ovog Naputka.")
    a("5-4", OB, "family member of a person placed in a social protection institution", f"attach to the request: the decision on the placement in the institution; {notins}the person is not insured on another ground", quote="Uz zahtjev|po drugoj osnovi.", listed=True)
    a("6-1", OB, "displaced person (raseljena osoba)", "file the request in person on form Z4", "the status is recognised", refs=z(4))
    a("6-2", OB, "displaced person (raseljena osoba)", f"attach to the request: an extract from the register of births; {residence}; the decision of the centre or service on the status of displaced person; {notins}the person is not insured on another ground", values={"document_age_months_max": 3}, refs="čl. 6 st. 1", listed=True)
    five = "civilian victim of war or person with disability (category V)"
    a("7-1", OB, five, "file the request in person on form Z5", ["recognised status of civilian victim of war with 60 % or more of bodily damage, or person with disability of groups I and II with 90 % and 100 % of bodily damage"], {"organism_damage_percent_min_civilian_victim": 60}, z(5))
    a("7-2", OB, five, f"attach to the request: an extract from the register of births; {residence}; the decision of the centre or service on the status of civilian victim of war and civilian person with disability; {notins}the person is not insured on another ground", values={"document_age_months_max": 3}, refs="čl. 7 st. 1", listed=True)
    a("8-1", OB, "parent or legal guardian of the child", "file the request for a child not in regular education on form Z6", "child until 18 years of age", {"age_max": 18}, z(6))
    a("8-2", OB, "parent or legal guardian of the child", f"attach to the request: an extract from the register of births of the child; a certified copy of their identity card; {residence}; {notins}the parent or legal guardian is not insured on another ground", values={"document_age_months_max": 3}, refs="čl. 8 st. 1", listed=True)
    a("9-1", DE, right, "starts on the day the request is filed or the procedure is started of its own motion", "the beneficiary meets the conditions of this Instruction")
    a("9-2", DE, right, "is personal and cannot be transferred or inherited, and ends with the beneficiary's death or when the legal conditions for it end", refs="čl. 1")
    a("10", OB, CENTRE, "bear the costs of the procedure", "the text names 'the body that conducts the procedure'", refs="čl. 2 st. 1")
    a("11-1", OB, APP, "attach to the household list a notice of the records of permanent or temporary residence of each member of the household, issued by the cantonal ministry of internal affairs (CIPS)", "to prove the number and identity of the household's members")
    a("11-2", OB, APP, "give all documents that prove the conditions in the original or a certified copy", PASSIVE)
    a("12-1", OB, CENTRE, "register the person for compulsory health insurance", "the right was established in the administrative procedure", refs="čl. 1")
    a("12-2", OB, "beneficiary, or the beneficiary's legal guardian or legal heirs", "report to the centre or service every change that affects the extent or the further use of the right", values={"deadline_days": 15, "deadline_from": "day the change arose"})
    a("12-3", OB, "beneficiary over 65 years of age (čl. 3)", "deliver to the centre or service a certificate of life on form PŽ at the end of the calendar year", values={"count_per_year": 1}, refs=["čl. 3", "Obrazac PŽ (form not in the corpus)"])
    a("12-4", DE, "certificate of life (potvrda o životu)", "is valid if the beneficiary has it certified in the municipality of residence, by a notary or in the institution of placement", refs="čl. 12 st. 3")
    a("12-5", DE, right, "ends if the beneficiary does not act as st. 3 and 4 provide", "beneficiaries of čl. 3", refs=["čl. 12 st. 3", "čl. 12 st. 4", "čl. 3"])
    a("12-6", OB, "person for whom a contribution was paid without a right to it", "return the money from the day the facts that affected the right arose", "gained the right on incorrect data the person knew or must have known to be incorrect, or in another unlawful way, or did not report changes that affect the end of the right")
    a("12-7", DE, "procedures to recover money paid without ground", "are started against the persons of st. 2 who do not report the death in time", ["the text names no body that starts them", "since the correction 2/26 st. 2 of this article holds the duty to report changes within 15 days"], refs="čl. 12 st. 2")
    a("12-8", OB, CENTRE, "conduct the administrative procedure and make a decision on the right to compulsory health insurance", "persons who exercise rights to social protection of categories III and IV", refs="čl. 1")
    a("13-1", OB, MIN, "pay the contributions for the insured persons of čl. 1 through the centres or services", "the right was recognised", refs="čl. 1")
    a("13-2", OB, MIN, "transfer the money needed to the centres or services each month", "on the request with the costs of the previous month", refs="čl. 13 st. 1", quote="Ministarstvo doznačuje|za prethodni mjesec")
    a("13-2", OB, CENTRE, "deliver to the Ministry the request with the monthly costs of the previous month on form 1", values={"deadline_day_of_month": 5}, refs="Obrazac 1 (form not in the corpus)", quote="prema dostavljenom|tekućem mjesecu.")
    a("13-3", DE, "money for health insurance under this Instruction", "is paid monthly, in the current month for the previous month")
    a("13-4", OB, CENTRE, "deliver to the Ministry a monthly report on form 2 on the payment of the transferred money, the number of insured persons and the money spent", "the transferred money was paid", {"deadline_days": 5, "deadline_from": "day the money was received"}, "Obrazac 2 (form not in the corpus)")
    a("14-1", CO, MIN, "follow and supervise the work of the centres and services on this right, supervise the lawfulness of the acts that decide on it and, where needed, issue instructions or notices on applying this Instruction")
    a("14-2", CO, MIN, "decide in the second instance on the rights of the persons of čl. 1", refs="čl. 1")
    a("14-3", DE, "supervision of čl. 14 st. 1", "is done by inspection of the documents the centre or service has", refs="čl. 14 st. 1")
    a("14-4", PE, MIN, "inspect the case file and documents directly and check the facts on which the first-instance body recognised or ended the right")
    a("14-5", OB, MIN, "choose the first-instance bodies and the case files to be checked by random sample", PASSIVE, refs="čl. 14 st. 4")
    a("14-6", DE, "direct inspection of čl. 14 st. 4", "is done by delivery of the whole case file on the Ministry's written request or by a visit of its authorised representatives to the first-instance body", refs="čl. 14 st. 4")
    a("15-1", OB, CENTRE, "follow the conditions for the right to compulsory health insurance")
    a("15-2", OB, CENTRE, "make a decision on the end of the right", "establishes that the beneficiary does not meet the right, used it on incorrect data or did not report a change", {"deadline_days": 15, "deadline_from": "day those facts became known"})
    a("15-3", OB, CENTRE, "make a decision on the return of the money paid without ground", "the case of st. 2", {"deadline_days": 15, "deadline_from": "day the decision on the end of the right became final"}, "čl. 15 st. 2")
    a("15-4", OB, CENTRE, "inform the Ministry", "the decision on the return of the money became final", {"deadline_days": 3, "deadline_from": "day the decision on the return became final"}, "čl. 15 st. 3")
    a("15-5", OB, CENTRE, "inform the Ministry on form 3 of new registrations and deregistrations, with a covering letter, the final decision recognising the right and a copy of the registration, or the final decision on the end of the right and the proof of its ground", refs="Obrazac 3 (form not in the corpus)")
    first = "the decision of the first-instance body"
    a("16-1", OB, "guardian of the child who files the request", "attach the decision of the first-instance body that places the child under guardianship and appoints the applicant guardian")
    a("16-2", OB, APP, "attach the court decision that settles with which parent the minor child lives", "the marriage is established not to exist, annulled or dissolved, maternity or paternity was established, or the parents live apart in another case")
    a("16-3", OB, APP, f"attach {first} on the question with which parent the minor child lives", "the request is filed during mediation or divorce proceedings, until the divorce decision is final")
    a("16-4", PE, CENTRE, "obtain other evidence or carry out additional procedures to establish the facts relevant to the right", "in accordance with the regulations on administrative procedure", refs=ZUP)
    a("17-1", OB, CENTRE, "review the beneficiaries and complete the case files of its own motion with the documents needed", PAST, {"deadline_days": 120, "deadline_from": "entry into force of this Instruction"}, "čl. 1")
    a("17-2", OB, CENTRE, "make a decision on the end of the right, sign the person off from insurance and start the other procedures of this Instruction", ["it is established that there is no ground for the right, or that the person can gain it on another ground", PASSIVE], refs="čl. 1")
    a("18-1", DE, "this Instruction", "enters into force on the day after publication", values={"days_after_publication": 1})
    a("18-2", DE, "instruction of the same title (6/18)", "ceases to be in force on the entry into force of this Instruction")


def child(n):
    a = n.add
    a("1", DE, "this Decision", "governs the right to the child allowance (dječji doplatak), the procedure, conditions and way of exercising it, its financing, supervision and other questions in the Canton")
    a("2", OB, "budget of the Canton (Proračun Hercegbosanske županije)", "secure the funds for the child allowance", PASSIVE)
    a("3", DE, "beneficiary of the child allowance (korisnik)", "parents, adoptive parents, the guardian, the stepfather, the stepmother, and a person to whom the child was entrusted for upbringing and care by a decision of the social protection body or a court and who lives in a household with the child")
    a("4-1", PE, BEN, "have the right to the child allowance", ["citizen of Bosnia and Herzegovina", "permanent residence in the Canton for at least three years without a break before the request", "meets the conditions of this Decision", "not excluded by čl. 5"], {"residence_years_min": 3}, ["čl. 5", "čl. 8 st. 1"])
    a("4-2", PE, BEN, "have the right to the child allowance for a child in hospital treatment")
    a("4-3", PE, BEN, "have the right to the child allowance for a child in special schooling outside the place of residence", "the child stays in the institution only during the working week")
    a("4-4", PE, "foreign national with permanent stay in the Canton", "have the rights of this Decision", ["permanent stay (stalni boravak) was approved in the Canton", "under the conditions of this Decision", "the same right is governed by an agreement on social insurance between Bosnia and Herzegovina and the country of origin or residence", "exception to st. 1"], refs="čl. 4 st. 1")
    a("4-5", OB, "foreign national who is a member of the household", "prove that they do not have the same right in their place of residence or country of origin", "in the procedure for the rights of this Decision")
    a("4-6", PE, "foreign national with recognised international protection in BiH", "exercise the rights of this Decision in accordance with the state rulebook on social assistance (43/17)", "exception to st. 4", refs=["čl. 4 st. 4", "Pravilnik o načinu ostvarivanja prava na socijalnu pomoć osobama kojima je priznata međunarodna zaštita u BiH (43/17)"])
    a("4-7", DE, "rights of this Decision", "are personal and cannot be transferred")
    a("5-1", PR, BEN, "have the child allowance for a child placed in a foster family or a social protection institution for more than 30 days", "the costs of the placement are met in part or in full from the budget of čl. 2 or the budget of a local self-government body", {"placement_days_over": 30}, "čl. 2")
    a("5-2", PR, BEN, "have the child allowance for a child who has a child allowance outside the Canton", "čl. 7 st. 4 f) excepts the allowance under the federal regulation from the statement on this", refs="čl. 7 st. 4 tač. f")
    a("6", CO, GOV, "set the amount of the child allowance by a separate decision", ["on the proposal of the Ministry", "the decision found is 3/18, 4/24 (50 KM per child), adopted under the repealed 2/18; no later one was found"], refs=f"Odluka o visini iznosa doplatka za djecu (canton-10/{AMOUNT}) čl. 1")
    a("7-1", CO, HII, "decide in the first instance on the rights of this Decision, through its area offices", "by the beneficiary's place of permanent residence", quote="O pravima|korisnika")
    a("7-1", CO, MIN, "decide on appeals against the first-instance decisions", quote="a o žalbama|drugostupanjsko tijelo.")
    a("7-2", DE, "procedure for the child allowance", "starts with a written request")
    a("7-3", OB, APP, "attach the basic and the additional documents to the request", PASSIVE, refs=["čl. 7 st. 4", "čl. 7 st. 5"])
    fresh = {"document_age_months_max": 3}
    n.each("7-4", OB, APP, None, ["attach the household list (kućna lista)", "attach an extract from the register of births for each child", "attach a certificate of the beneficiary's citizenship",
        ("attach a certificate of the ministry of internal affairs that the beneficiary has had permanent residence in the Canton for at least three years without a break before the request, not older than three months on the day of the request", {"residence_years_min": 3, **fresh}, "čl. 4 st. 1"),
        ("attach a certificate of the ministry of internal affairs that the child has permanent residence in the Canton, not older than three months on the day of the request", fresh),
        ("attach a certified statement that the child has no right to a child allowance outside the Canton, except one under the federal regulation", {}, "čl. 5 st. 2"),
        "attach a bank's certificate of an open transaction account of the applicant that shows its number and owner",
        "attach a certificate: for a child of preschool age, of health insurance in the Canton; for a child of school age, of regular schooling in the Canton",
        ("attach a certificate of the centre for social work or the municipal service that placement in a foster family or an institution for more than 30 days at the cost of the budget was not used, stating whether the child is placed continuously or only during the working week", {"placement_days_over": 30}, "čl. 5 st. 1")],
        "basic document, required with every request")
    n.each("7-5", OB, APP, None, ["attach the decision of the first-instance body that places the child under guardianship and appoints the applicant guardian, where the guardian files the request",
        "attach the court decision that settles with which parent the child lives, where the marriage is established not to exist, annulled or dissolved, maternity or paternity was established, or the parents live apart in another case",
        "attach the decision of the competent body on the question with which parent the child lives, where the request is filed during mediation before divorce, until the divorce decision is final",
        ("attach the health institution's certificate of the child's treatment", {}, "čl. 4 st. 2"),
        ("attach, for the conditions of čl. 4 st. 4, 5 and 6, proof of approved permanent stay in the Canton, proof that the foreign national has no right on the same ground in the place of residence or country of origin, or proof of having no right under the rulebook of čl. 4 st. 6", {}, ["čl. 4 st. 4", "čl. 4 st. 5", "čl. 4 st. 6"]),
        ("deliver the documents of item e) in a foreign language translated by an authorised court interpreter into a language in official use in Bosnia and Herzegovina", {}, "čl. 7 st. 5 tač. e")],
        "additional document, only in the cases named")
    a("7-6", DE, "Administrative Procedure Act (Zakon o upravnom postupku FBiH)", "applies to the procedure, with other relevant cantonal and federal regulations", "unless this Decision provides otherwise", refs=ZUP)
    a("7-7", OB, APP, "attach all other basic documents to a renewed request", ["except the proof of the child's birth and identity and of the beneficiary's citizenship", "čl. 8 st. 5 names only the documents of čl. 7 st. 4 h) for the yearly renewal"], refs=["čl. 7 st. 4", "čl. 8 st. 5"])
    a("7-8", OB, APP, "attach the additional documents to a renewed request", "only where the earlier circumstances and facts changed, which the Health Insurance Institute establishes", refs="čl. 7 st. 5")
    a("7-9", OB, APP, "give all basic and additional documents in the original or a certified copy", PASSIVE)
    a("8-1", DE, ALLOW, "is due for a child until the age of 15 at the latest", "under the conditions of this Decision", {"child_age_max": 15})
    a("8-2", DE, ALLOW, "is recognised from the first day of the month after the request was filed", "the beneficiary meets the conditions of čl. 4", refs="čl. 4")
    a("8-3", DE, ALLOW, "is recognised for 12 months and lasts while the conditions are met", values={"period_months": 12})
    a("8-4", DE, ALLOW, "is recognised and paid up to and including the month in which the child reaches 15 years", "in the year in which the child reaches 15 years; exception to st. 3", {"child_age_max": 15}, "čl. 8 st. 3")
    a("8-5", OB, BEN, "renew the request once a year and deliver the documents of čl. 7 st. 4 h)", "in the month before the period for which the right was recognised ends", {"count_per_year": 1}, ["čl. 7 st. 4 tač. h", "čl. 7 st. 7"])
    a("8-6", OB, HII, "make an official note for the case file; the right continues without a break and without a new decision", "establishes in the procedure of st. 5 that the beneficiary still meets the conditions", refs="čl. 8 st. 5")
    a("8-7", OB, HII, "make a decision on the end of the right", "the beneficiary does not file the request for continuation within the time limit of st. 5", refs="čl. 8 st. 5")
    a("8-8", DE, ALLOW, "is recognised under st. 2", "the right ended under st. 7 and the beneficiary later files a new request and meets the conditions", refs=["čl. 8 st. 2", "čl. 8 st. 7"])
    a("8-9", OB, HII, "pay the allowance for the month in which the right ended", PASSIVE)
    a("9", DE, ALLOW, "ends: when the child reaches 15 years; when the request for continuation is not filed within the time limit; with the child's death; with the beneficiary's death, if the right cannot pass to another beneficiary under this Decision; at the beneficiary's own request; if the beneficiary or the child no longer meets the conditions of this Decision; in other cases of this Decision", values={"child_age_max": 15}, refs=["čl. 8 st. 1", "čl. 8 st. 7"], listed=True)
    a("10-1", OB, BEN, "report every change that affects the right", values={"deadline_days": 15, "deadline_from": "day the change arose"})
    a("10-2", OB, BEN, "return the sum received, or the difference between the sum received and the sum due", "the Health Insurance Institute establishes that money was paid to which the beneficiary had no right, or not to that extent")
    a("10-3", CO, MIN, "start recovery before the competent court through the cantonal attorney's office (pravobraniteljstvo)", "the beneficiary does not return the sum within the time limit of the Institute's decision", refs="čl. 10 st. 2")
    a("10-4", DE, "costs of recovering the money", "fall on the Health Insurance Institute", "the beneficiary told the Institute of the end of the right in time and the Institute failed to make the decision and went on paying")
    a("11-1", OB, HII, "follow of its own motion whether the conditions for the right are met and start the procedure of this Decision on changes that may affect it", values={"deadline_days": 8}, conditions="the text does not say from when the eight days run")
    a("11-2", OB, HII, "make a decision on the end of the right", "establishes that the beneficiary does not meet the right, used it on incorrect data or did not report a change", {"deadline_days": 15, "deadline_from": "day those facts became known"})
    a("11-3", OB, HII, "make a decision on the return of the money paid without ground", "the case of st. 2", {"deadline_days": 15, "deadline_from": "day the decision on the end of the right became final"}, "čl. 11 st. 2", "U slučaju|prestanku prava")
    a("11-3", OB, HII, "inform the Ministry of the decision on the return of the money", values={"deadline_days": 3, "deadline_from": "day the decision on the return became final"}, quote="i o navedenom|3 dana.")
    a("12-1", OB, HII, "deliver to the Ministry the request for the money to pay the allowance for the past month", values={"deadline_day_of_month": 5}, refs="čl. 7 st. 1")
    a("12-2", OB, HII, "give in the request: a covering letter; the number of persons who exercised the right; the sum needed, in total and for each beneficiary", refs="čl. 12 st. 1", listed=True)
    a("12-3", DE, ALLOW, "is paid monthly, in the current month for the previous month")
    a("13-1", CO, MIN, "follow and supervise the work of the Health Insurance Institute on the child allowance, supervise the lawfulness of the acts that decide on it and, where needed, issue instructions or notices on applying this Decision")
    a("13-2", DE, "supervision of čl. 13 st. 1", "is done by inspection of the documents the Health Insurance Institute has", refs="čl. 13 st. 1")
    a("13-3", PE, MIN, "inspect the case file and documents directly and check the facts on which the Institute recognised or ended the right")
    a("13-4", OB, MIN, "choose the first-instance bodies and the case files to be checked by random sample", PASSIVE, refs="čl. 13 st. 3")
    a("13-5", DE, "direct inspection", "is done by delivery of the whole case file on the Ministry's written request or by a visit of its authorised representatives to the first-instance body", "the text cites st. 4 for the direct inspection; that is in st. 3", refs=["čl. 13 st. 4", "čl. 13 st. 3"])
    a("14-1", OB, BEN, "file a request for continuation and complete the case file with: for a child of preschool age, a certificate of health insurance in the Canton; for a child of school age, a certificate of regular schooling in the Canton", ["gained the right before this Decision entered into force", PAST], {"deadline_days": 90, "deadline_from": "entry into force of this Decision"}, "čl. 7 st. 4 tač. h", listed=True)
    a("14-2", OB, HII, "make a decision on the end of the right", "it is established that there is no ground for gaining or continuing it")
    a("14-3", DE, "procedures under way on the day this Decision entered into force", "are finished under this Decision", "no decision was made in the administrative procedure")
    a("15-1", DE, "this Decision", "enters into force on the day of publication", values={"days_after_publication": 0})
    a("15-2", DE, "Odluka o doplatku za djecu (2/18)", "ceases to be in force on the entry into force of this Decision", f"the decision on the amount (canton-10/{AMOUNT}), adopted under 2/18, is not named")


def pay(n):
    a = n.add
    aid = f"Odluka o pravu na novčanu pomoć neuposlenoj rodilji (canton-10/{MOTHER})"
    work = ["at least six months of service without a break right before the maternity leave, or at least nine months with breaks in the last two years before it"]
    nums = {"employment_months_min": 6, "employment_months_min_with_breaks": 9, "reference_period_years": 2}
    a("I", DE, "this Decision", "governs more closely the right of an employed mother to compensation in place of pay during absence from work for pregnancy, childbirth and care of the child, its amount and duration, the funds, the procedure, the request for the funds and supervision")
    a("II-1", PE, EMPMOTHER, "have the right to compensation in place of pay during absence from work for pregnancy, childbirth and care of the child", ["permanent residence in the Canton"] + work, nums)
    a("II-2", PE, EMPMOTHER, "have the right to compensation in an amount equal to the cash aid of an unemployed mother", ["does not meet the condition of six months of service without a break or nine with breaks in two years", "exception to st. 1 (the other conditions of st. 1 remain)", "the text calls the decision 'Odluka o pravu na novčanu pomoć nezaposlenoj porodilji'; the one in force is titled '… neuposlenoj rodilji' (6/23)"], refs=["čl. II st. 1", aid + " čl. 4 st. 2"])
    a("II-3", PE, "father or adoptive parent of the child (otac, odnosno usvojitelj)", "exercise the right to compensation in place of pay", "the mother died, left the child or is prevented from using the right for justified reasons")
    a("III-1", DE, COMP, "is the average pay the mother earned in the six months before the maternity leave", "basic pay for regular work with the supplement for past work, without overtime and other supplements", {"reference_period_months": 6}, quote="Naknada umjesto plaće|porodiljni dopust.")
    a("III-1", DE, COMP, "is the average pay earned in the last six months of work within the two years before the maternity leave", ["the right rests on at least nine months of service with breaks in the last two years", "basic pay for regular work with the supplement for past work, without overtime and other supplements"], {"reference_period_months": 6, "reference_period_years": 2, "employment_months_min_with_breaks": 9}, "čl. II st. 1", "Ako žena- majka|dvije (2) godine.")
    notto = "does not apply to the beneficiaries of čl. II st. 2 (čl. III st. 4)"
    a("III-2", DE, COMP, "is not over the average pay in the Federation by the last data of the Federal Statistics Institute in the month before the maternity leave", notto, {"percent_of_federation_average_pay_max": 100}, ["čl. III st. 1", "čl. III st. 4"], "Utvrđena naknada|porodiljnog dopusta")
    a("III-2", DE, COMP, "is not under the lowest guaranteed net pay in the Federation", notto, {"percent_of_lowest_federal_pay_min": 100}, ["čl. III st. 1", "čl. III st. 4"], "odnosno ne može|Federacije BiH.")
    a("III-3", PE, "employer (poslodavac)", "pay the employed mother the difference up to 100 % of her pay, or the whole compensation at 100 %, from its own funds", notto, {"percent_of_own_pay_max": 100}, "čl. III st. 4")
    a("III-4", DE, "čl. III (amount of the compensation)", "does not apply to the beneficiaries of čl. II st. 2", "the text says 'ovog članka' in an act divided into points", refs="čl. II st. 2")
    a("IV-1", DE, COMP, "lasts while the beneficiary uses the maternity leave, one year at the longest", values={"period_years_max": 1})
    a("IV-2", DE, COMP, "is paid in proportion to the time the maternity leave is used", refs="čl. II")
    a("V-1", OB, "budget of the Canton (Proračun Hercegbosanske županije)", "secure the funds for the compensation, in the Ministry's position", PASSIVE, refs="čl. II")
    a("V-2", OB, HII, "pay the compensation in place of pay", "when the funds arrive from the Ministry", refs="čl. II")
    a("V-3", OB, "employer (poslodavac)", "pay the contributions while the right lasts", refs="čl. II")
    a("VI-1", CO, HII, "decide in the first instance on the rights of this Decision", "by the applicant's place of permanent residence", quote="O pravima|podnositelja zahtjeva")
    a("VI-1", CO, MIN, "decide on appeals against the first-instance decisions", quote="a o žalbama|i prognanih.")
    a("VI-2", DE, "procedure for the compensation", "starts with a written request")
    a("VI-3", OB, APP, "attach to the request: a. a certificate of citizenship; b. an extract from the register of births for the child; c. the registration of the place of residence (from the ministry of internal affairs); d. the employer's certificate of at least six months of service without a break before the maternity leave, or at least nine months with breaks in the last two years before it; e. the doctor's certificates for each month from the first day of the maternity leave while it lasts; f. the pay slip", ["čl. II st. 2 gives a right without the service of item d."], nums, ["čl. II st. 1", "čl. II st. 2"], listed=True)
    a("VI-4", OB, "father or adoptive parent of the child (otac, odnosno usvojitelj)", "attach also: a. an extract from the register of deaths for the mother, or b. proof that the mother left the child or is prevented from using the right for justified reasons (decision of a court or the guardianship body), c. proof of the adoption", "the text cites čl. II st. 2 for the father or adoptive parent; since 10/26 that is st. 3", refs=["čl. II st. 2", "čl. II st. 3"], listed=True)
    a("VI-5", OB, APP, "file the request within 90 days", "the text names 'the party' (stranka)", {"deadline_days": 90, "deadline_from": "birth of the child"})
    a("VI-6", DE, COMP, "is due for a proportional number of months from the request while the maternity leave is used", "the request is filed after 90 days from the birth", {"request_after_days_over": 90}, "čl. VI st. 5")
    a("VI-7", DE, COMP, "is paid in proportion: the monthly sum divided by 30 days and multiplied by the days of the right", "the right was gained during a month", {"days_divisor": 30})
    a("VII-1", OB, HII, "deliver to the Ministry the request for the money for the compensations of the past month", values={"deadline_day_of_month": 5})
    a("VII-2", OB, HII, "give in the request: the number of persons who exercised the right; the sum needed, in total and for each beneficiary", refs="čl. VII st. 1", listed=True)
    a("VIII", CO, MIN + ", its authorised officials", "supervise the work of the first-instance body of this Decision")
    a("IX-1", DE, "requests for maternity compensation started before this Decision entered into force", "are finished under this Decision", PAST)
    a("IX-2", DE, "Odluka o pravu na naknade ženama-majkama (1/05) and the instruction for carrying it out (4/05)", "cease to apply on the entry into force of this Decision")
    a("IX-3", DE, "this Decision", "enters into force on the day of publication and applies until regulations on child protection that govern maternity leave at the level of the Canton are adopted", values={"days_after_publication": 0})


def mother(n):
    a = n.add
    a("1", DE, "this Decision", "governs more closely the right of an unemployed mother after childbirth to cash aid and to a one-off aid for the newborn's equipment, the duration and amount, the funds, the procedure, the request for the funds and supervision")
    a("2", DE, UNMOTHER, "is a mother who gave birth and is not in an employment relationship, or was in one for less than a month on the day the maternity leave started", values={"employment_months_under": 1}, quote="„Neuposlena rodilja“|porodiljnog dopusta")
    a("2", DE, BEN, "is the unemployed mother after childbirth, the father of the child or the guardian of the child", quote="„Korisnik prava“|skrbnik djeteta")
    a("2", DE, "one-off aid (jednokratna pomoć)", "is money paid once to the beneficiary for the newborn's equipment", quote="„Jednokratna pomoć“|novorođenčeta.")
    a("3-1", PE, UNMOTHER, "have the right to cash aid and to the one-off aid", ["a) citizen of Bosnia and Herzegovina", "b) permanent residence in the Canton without a break for at least three years before the request", "c) unemployed, or employed for less than a month on the day the maternity leave started"], {"residence_years_min": 3, "employment_months_under": 1})
    a("3-2", PE, UNMOTHER, "have the rights of this Decision", "does not meet st. 1 a) and b), but the father of the child does", refs=["čl. 3 st. 1 tač. a", "čl. 3 st. 1 tač. b"])
    base = ["meets st. 1 a) and b)", "whether or not the person is employed"]
    refs = ["čl. 3 st. 1 tač. a", "čl. 3 st. 1 tač. b"]
    n.each("3-3", PE, "father of the child (otac djeteta)", "have the right to the aids of this Decision", ["the mother died", "the mother left the child"], base + ["only in the cases of items a) and b)"], refs=refs)
    n.each("3-4", PE, "guardian of the child (skrbnik djeteta)", "have the right to the aids of this Decision", ["the mother and the father died", "the mother and the father left the child"], base, refs=refs)
    a("4-1", DE, CASHAID, "is recognised from the child's birth and lasts while the conditions are met, 12 months from the birth at the longest", "a request after 60 days: čl. 6 st. 6", {"period_months_max": 12}, "čl. 6 st. 6")
    a("4-2", DE, CASHAID, "is 55 % of the lowest pay in the Federation set under the Labour Act", values={"percent_of_lowest_federal_pay": 55}, refs="Zakon o radu (fbih/zakon-o-radu)")
    a("4-3", DE, "one-off aid (jednokratna pomoć)", "is 300 KM", values={"amount_km": 300})
    a("5-1", OB, "budget of the Canton (Proračun Hercegbosanske županije)", "secure the funds for the aids of čl. 3, in the Ministry's position", PASSIVE, refs="čl. 3")
    a("5-2", DE, CASHAID, "is paid monthly, for the period before the month of payment")
    a("6-1", CO, CENTRE, "decide in the first instance on the rights of this Decision", "by the applicant's place of permanent residence", quote="O pravima|podnositelja zahtjeva")
    a("6-1", CO, MIN, "decide on appeals against the first-instance decisions", quote="a o žalbama|i prognanih.")
    a("6-2", DE, "Administrative Procedure Act (Zakon o upravnom postupku)", "applies to the procedure, with other relevant federal and cantonal regulations", refs=ZUP)
    a("6-3", DE, "procedure for the aids", "starts with a written request")
    n.each("6-4", OB, APP, None, ["attach a certificate of citizenship", "attach an extract from the register of births for the child", "attach the registration of the place of residence (from the ministry of internal affairs)",
        "attach proof that the mother is in the records of the unemployed of the employment service, or in regular schooling, or a certified statement that she is unemployed if she is not in those records",
        ("attach the employer's certificate that she was employed for less than a month on the day the maternity leave started", {"employment_months_under": 1}, "čl. 3 st. 1 tač. c"),
        ("attach, where the father files the request, an extract from the register of deaths for the mother, or proof that she left the child or cannot care for it for justified reasons (decision of a court or the guardianship body); čl. 3 st. 3 names only the mother's death and the mother's leaving the child", {}, "čl. 3 st. 3"),
        ("attach, where the guardian files the request, extracts from the register of deaths for both parents, or proof that they left the child or cannot care for it for justified reasons (decision of a court or the guardianship body); čl. 3 st. 4 names only the parents' death and their leaving the child", {}, "čl. 3 st. 4")])
    a("6-5", OB, APP, "file the request within 60 days", values={"deadline_days": 60, "deadline_from": "birth of the child"})
    a("6-6", DE, "cash aid and one-off aid", "are recognised from the first day of the month in which the request is filed", "the request is filed after 60 days from the birth", {"request_after_days_over": 60}, "čl. 6 st. 5")
    a("7", OB, BEN, "report every change that affects the right to cash aid", values={"deadline_days": 15, "deadline_from": "day the change arose"})
    n.each("8", DE, CASHAID, "ends", ["an employment relationship is entered", "the child dies", "the mother asks for it", "parental care ends or is taken away", "the child is placed in a foster family or a social protection institution and the costs are met in part or in full from budget funds", ("the conditions of čl. 3 end", {}, "čl. 3")])
    a("9-1", OB, CENTRE, "deliver to the Ministry the request for the money to pay the aid for the past month", "the text names 'the competent body' (nadležno tijelo)", {"deadline_day_of_month": 5}, "čl. 6 st. 1")
    a("9-2", OB, CENTRE, "give in the request: a) the number of persons who exercised the right to the cash and one-off aid; b) the sum needed, in total and for each beneficiary", refs="čl. 9 st. 1")
    a("10", CO, MIN + ", its authorised officials", "supervise the work of the first-instance body of this Decision")
    a("11-1", DE, "procedures started before this Decision entered into force", "are finished under this Decision", PAST)
    a("11-2", DE, "Odluka o pravu na novčanu naknadu neuposlenim majkama (6/15)", "ceases to apply on the entry into force of this Decision")
    a("12", DE, "this Decision", "enters into force 8 days after publication", values={"days_after_publication": 8})


def amount(n):
    a = n.add
    doubt = "adopted under the Odluka o doplatku za djecu 2/18, repealed on 18 August 2026 by 10/26, which does not name this decision; whether it still applies is open, no later decision on the amount was found"
    refs = [f"Odluka o dječjem doplatku (canton-10/{CHILD}) čl. 6", f"Odluka o dječjem doplatku (canton-10/{CHILD}) čl. 15 st. 2"]
    a("1", DE, "child allowance (doplatak za djecu)", "is 50 KM a month per child", ["50 KM in place of 30 KM since 1 March 2024 (4/24)", doubt], {"amount_km": 50}, refs)
    a("2", CO, HII, "decide in the first instance on the right to the child allowance and carry out this Decision", doubt, refs=f"Odluka o dječjem doplatku (canton-10/{CHILD}) čl. 7 st. 1")
    a("3", DE, "this Decision", "enters into force on the day of adoption and is published in the cantonal gazette", values={"days_after_adoption": 0})


def support(n):
    a = n.add
    mum, dad = "mother of the newborn (rodilja, majka djeteta)", "father of the child (otac djeteta)"
    year = "the calendar year in which the payment is made from that year's budget of the Canton"
    a("1", DE, "this Decree", "governs the procedure of paying cash support to parents in the child's first year in the Canton, its beneficiaries and conditions, the procedure of approval and other questions of it")
    a("2", DE, "words of this Decree", "cover men and women equally, whether used in the masculine or feminine gender")
    a("3-1", PE, mum, "have the cash support", [f"the child was born from 1 January to 31 December of {year}", "under the conditions of this Decree"], refs="čl. 4 st. 1", quote="Pod uvjetima|na temelju ove uredbe")
    a("3-1", PE, mum, "have the cash support", [f"the child was born in the calendar year before {year}", "the support was not paid to her", "under the conditions of this Decree", "čl. 4 st. 1 b) asks for a birth in the year of payment and makes no exception for this case"], refs="čl. 4 st. 1 tač. b", quote="kao i rodilja|nije isplaćena.")
    a("3-2", PE, dad, "have the cash support", ["citizen of Bosnia and Herzegovina and of the Federation", "registered permanent residence in the Canton for at least one year before the child's birth", f"the child was born from 1 January to 31 December of {year}", "the mother died, is temporarily prevented by illness or a prison sentence from caring for the child, lost parental rights or left the child", "exception to st. 1"], {"residence_years_min": 1}, "čl. 3 st. 1")
    a("3-3", PR, "parents (roditelji djeteta)", "have the cash support", "parental rights were taken away, or the child was placed in a foster family or a social protection institution by a decision of the centre or municipal service during the period for requests", refs="čl. 7")
    a("3-4", OB, MIN, "check in the official records of the centres for social work and municipal services whether parental rights were taken away and whether the children were placed in a foster family or an institution", f"children born in {year}, for whom the support was approved")
    a("3-5", OB, "parent who was paid the support", "return the money", "the Ministry establishes in the check of st. 4 that parental rights were taken away or the child was placed during the period for requests", refs=["čl. 3 st. 3", "čl. 3 st. 4"])
    a("3-6", DE, "recovery before the competent court", "is started through the cantonal attorney's office (pravobraniteljstvo)", "the parent does not return the money in the way and time the Ministry sets in its written notice", refs="čl. 3 st. 5")
    n.each("4-1", DE, "condition of the cash support", None, [("the mother is a citizen of Bosnia and Herzegovina and of the Federation with registered permanent residence in the Canton for at least one year before the child's birth", {"residence_years_min": 1}),
        f"the child is a citizen of Bosnia and Herzegovina and of the Federation with registered permanent residence in the Canton, born in Bosnia and Herzegovina from 1 January to 31 December of {year}"], "items a) and b) together ('i')")
    a("4-2", PE, MIN, "approve the support to a mother who is not a citizen of Bosnia and Herzegovina or of the Federation", ["the father is a citizen of both with registered permanent residence in the Canton for at least one year before the child's birth", "exception to st. 1 a)", PASSIVE], {"residence_years_min": 1}, "čl. 4 st. 1 tač. a")
    a("4-3", PE, MIN, "approve the support to a mother who gave birth outside Bosnia and Herzegovina", ["a domestic health institution or doctor sent her to give birth in another country", "exception to st. 1 b)", PASSIVE], refs="čl. 4 st. 1 tač. b")
    a("4-4", PE, MIN, "approve the support to a mother who gave birth outside Bosnia and Herzegovina and was not sent by a domestic health institution or doctor", ["the discharge letter or other relevant document of the foreign health institution states her address of residence in the Canton", "exception to st. 3", PASSIVE], refs="čl. 4 st. 3")
    a("4-5", OB, APP, "deliver the foreign institution's documents translated by an authorised court interpreter into a language in official use in Bosnia and Herzegovina", "they are in a foreign language or script", refs="čl. 4 st. 4")
    a("5-1", OB, APP, "file the request through the electronic application on the Ministry's website", "within the time and in the way of this Decree", refs="čl. 7")
    a("5-2", DE, "registration in the electronic application", "starts the request and is consent to the Ministry's further collection, processing and distribution of the personal data needed for the procedures of this Decree", refs="čl. 5 st. 1")
    a("5-3", OB, MIN, "send the applicant by e-mail a confirmation of the registration with the access data", ["the registration is done", PASSIVE])
    a("5-4", OB, APP, "enter in the electronic form: a) name, surname and personal number (JMB) of the mother and father; b) of the newborn; c) of the other members of the household; d) the addresses of residence of the parents and the other members of the household; e) the applicant's telephone number and e-mail; f) the bank and the number of a valid bank account", refs="čl. 5 st. 3")
    a("5-5", OB, APP, "upload a scanned certificate of the bank on the ownership of the account, in the name of the mother", "except where the father is the applicant")
    a("5-6", PE, MIN, "ask the applicant to upload other documents", ["the facts relevant to the approval cannot be established in the regular check of official records", "in the exceptional circumstances of this Decree"])
    a("5-7", DE, APP, "is solely responsible for the correctness and credibility of the data entered", refs="čl. 5 st. 1")
    a("6-1", OB, MIN, "check the data entered", "the registration and the request are done", refs="čl. 5 st. 1")
    a("6-2", OB, MIN, "check the data of its own motion in the official databases of IDDEEA")
    a("6-3", PE, MIN, "ask for the check of the data also in the official records of the ministry of internal affairs", "for a more efficient check, or to enter data IDDEEA does not have")
    a("6-4", OB, MIN, "file the request for the check electronically; the kinds of data and the legal, technical and other details are set by separate agreements with the institutions of st. 3", refs="čl. 6 st. 3")
    a("6-5", OB, "ministry of internal affairs (Ministarstvo unutarnjih poslova)", "make possible to the Ministry the transfer, check and verification of the data it has", "in the way and extent of this Decree and the agreements of st. 4", refs="čl. 6 st. 4")
    a("6-6", DE, "check of the data (čl. 6 st. 2)", "covers the citizenship of the parents and the newborn, the child's year of birth, and the parents' permanent residence with the time it was registered before the child's birth", refs=["čl. 6 st. 2", "čl. 4 st. 1"])
    a("6-7", OB, MIN, "approve the request", ["all data entered are verified in the databases of IDDEEA as correct and credible", PASSIVE])
    a("6-8", OB, MIN, "refuse the request and inform the applicant by e-mail", ["one or more data entered cannot be verified in the databases of IDDEEA", PASSIVE])
    a("6-9", PE, APP, "file an objection (prigovor) by e-mail, supported by uploaded documents that prove the data that could not be verified", ["the text cites st. 7 (requests approved); the refusal is in st. 8", "the text sets no time limit"], refs=["čl. 6 st. 7", "čl. 6 st. 8"])
    n.each("6-10", OB, MIN, None, ["finally approve the request, if it establishes that the conditions for the support are met", "finally refuse the request, if it establishes that the conditions for the support are not met"], "after an additional check of the facts on the uploaded documents", refs="čl. 6 st. 9")
    a("6-11", OB, MIN, "finally refuse the request", ["the objection is not supported by uploaded documents", "the text cites st. 8 for that duty; it is in st. 9", PASSIVE], refs=["čl. 6 st. 8", "čl. 6 st. 9"])
    a("6-12", PR, MIN, "decide on the approval or refusal of the request by a formal decision (rješenje)", "at any stage of the procedure of this Decree; the text says 'ne odlučuje se rješenjem'", refs=ZUP)
    a("7", DE, "period for requests", f"runs from 1 January of {year} to 15 February of the next calendar year", values={"period_from": "01-01", "period_to": "02-15"})
    a("8-1", DE, GRANT, "is 1,200 KM per child", values={"amount_km": 1200})
    a("8-2", OB, MIN, "pay the support from the budget of the Canton once, to the bank account of the mother", PASSIVE)
    a("8-3", PE, MIN, "pay the support to the father's account", ["only under the conditions of this Decree", "exception to st. 2", PASSIVE], refs=["čl. 8 st. 2", "čl. 3 st. 2"])
    a("9-1", OB, MIN, "make payment lists from the approved requests", quote="Na temelju odobrenih|isplatne liste")
    a("9-1", CO, "minister (ministar rada, zdravstva, socijalne skrbi i prognanih)", "make the decision on the payment of the support", "on the payment lists", quote="na temelju kojih|novčane potpore.")
    a("9-2", OB, MIN, "make the payment lists and decisions once a month for the period before the month in which they are made", PASSIVE, {"count_per_month": 1}, "čl. 9 st. 1")
    a("9-3", OB, MIN, "make the one-off payment to the bank accounts of the mothers, or of the fathers in the cases of this Decree", ["on the decision of st. 1", PASSIVE], refs="čl. 9 st. 1")
    a("10-1", OB, "budget of the Canton (proračun Hercegbosanske županije)", "secure the funds for the support, in the position 'Beneficije za socijalnu zaštitu'", PASSIVE)
    a("10-2", PR, "any person", "make the support paid under this Decree the object of enforcement (ovrha)", PASSIVE)
    a("11", OB, MIN, "deliver to the Government of the Canton a report on the transfer for the support", "all payments were made")
    a("12", DE, "this Decree", "enters into force on the day of publication", values={"days_after_publication": 0}, quote="Ova Uredba|danom objave")
    a("12", DE, "this Decree", "applies from 1 May 2026", values={"applies_from": "2026-05-01"}, quote="primjenjivat će se|godine.")


def main():
    for slug, parts in ((LAW, (law_general, law_institute, law_mediation, law_benefit, law_procedure, law_final)), (HEALTH, (health,)), (CHILD, (child,)),
                        (PAY, (pay,)), (MOTHER, (mother,)), (AMOUNT, (amount,)), (SUPPORT, (support,))):
        act = Act(slug)
        for part in parts:
            part(act)
        act.write()


if __name__ == "__main__":
    main()
