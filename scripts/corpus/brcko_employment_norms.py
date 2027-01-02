#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the Brčko District law on employment and rights during unemployment (MH-3264).

  python3 scripts/corpus/brcko_employment_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl; "A|B" is the provision's text from the words A to the words B. Run it again after a rebuild of the act:
it overwrites both files.
"""
import json
import re
from pathlib import Path

ACT = "brcko/zakon-o-zaposljavanju-i-pravima-za-vrijeme-nezaposlenosti"
FOLDER = Path(__file__).resolve().parents[2] / "corpus" / ACT
OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"

LAW = "this Law"
UN = "unemployed person (nezaposleno lice)"
CASHMAN = "unemployed person (nezaposleno lice): beneficiary of the benefit"
CHANGER = "employed person seeking a change of job (zaposleno lice koje traži promjenu zaposlenja)"
LISTED = "person in the records of the Employment Institute (lice s evidencije Zavoda)"
INST = "Employment Institute (Zavod za zapošljavanje Brčko distrikta)"
BOARD = "Employment Institute (governing board; Upravni odbor)"
MEMBER = "Employment Institute (member of the governing board; član Upravnog odbora)"
DIRECTOR = "Employment Institute (director; direktor)"
AGENCY = "private agency (Agencija za zapošljavanje)"
BOTH = "Employment Institute and private agency (Zavod i Agencija)"
EMP = "employer (poslodavac)"
GOV = "Government of the District (Vlada Brčko distrikta)"
DEPT = "competent department for labour (nadležno odjeljenje za rad i radne odnose)"
CASH = "unemployment benefit (novčana naknada)"

PASSIVE = "passive: the text names no body"
PAST = "transitional: a single act or time limit that has passed"
ZUP = "Zakon o upravnom postupku Brčko distrikta Bosne i Hercegovine (brcko/zakon-o-upravnom-postupku-brcko-distrikta-bosne-i-hercegovine)"
ZUS = "Zakon o upravnim sporovima Brčko distrikta Bosne i Hercegovine (brcko/zakon-o-upravnim-sporovima-brcko-distrikta-bosne-i-hercegovine)"
HEALTH = "Zakon o zdravstvenom osiguranju Brčko distrikta Bosne i Hercegovine (brcko/zakon-o-zdravstvenom-osiguranju-brcko-distrikta-bosne-i-hercegovine)"
COMPANIES = "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine (brcko/zakon-o-preduzecima-brcko-distrikta-bosne-i-hercegovine)"


class Act:
    def __init__(self):
        self.out, self.count, self.records = [], {}, []
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (FOLDER / "articles.jsonl").open(encoding="utf8"))}

    def paragraph(self, number, st):
        paragraphs = self.text[f"čl. {number}"]
        if st is None:
            return "\n".join(paragraphs)
        return next(p for p in paragraphs if p.startswith(f"({st})"))

    def add(self, where, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        number, st, item = re.fullmatch(r"(\d+[a-z]?)(?:-(\d+))?(?:-t([a-z]))?", where).groups()
        article = f"čl. {number}" + (f" st. {st}" if st else "")
        text = self.paragraph(number, st)
        if item:
            article += f" tač. {item}"
            text = re.search(rf"^{item}\).*?(?=\n[a-z]\)|\Z)", text, re.M | re.S).group()
        if quote and "|" in quote:
            start, end = quote.split("|")
            i = text.index(start)
            quote = text[i:text.index(end, i) + len(end)]
        base = f"cl-{where}"
        self.count[base] = self.count.get(base, 0) + 1
        ident = f"{ACT}#{base}" + (f".{self.count[base]}" if self.count[base] > 1 else "")
        self.out.append({"id": ident, "article": article, "modality": modality, "addressee": addressee, "action": action,
                         "conditions": [conditions] if isinstance(conditions, str) else list(conditions), "values": values or {},
                         "refs": [refs] if isinstance(refs, str) else list(refs), "quote": quote or text})

    def each(self, where, modality, addressee, action, items, conditions=(), values=None, refs=()):
        """One norm per lettered item. `action` None: the item is the action; otherwise the item is a condition of it.
        An item is a text or (text, values[, refs])."""
        number, _, st = where.partition("-")
        printed = re.findall(r"^([a-z])\) ?", self.paragraph(number, st or None), re.M)
        if len(printed) != len(items):
            raise SystemExit(f"{where}: {len(items)} items written, {len(printed)} printed")
        common, rf = ([x] if isinstance(x, str) else list(x) for x in (conditions, refs))
        for letter, item in zip(printed, items):
            text, vals, own = (item, {}, ()) if isinstance(item, str) else (item + ((),))[:3]
            own = [own] if isinstance(own, str) else list(own)
            self.add(f"{where}-t{letter}", modality, addressee, action or text, ([text] if action else []) + common,
                     {**(values or {}), **vals}, own + rf)

    def no_norm(self, provision, note):
        self.records.append({"provision": provision, "status": "no_norm", "note": note, "issue": "MH-3264"})

    def write(self):
        for name, rows in (("norms.jsonl", self.out), ("coverage.jsonl", self.records)):
            if rows:
                (FOLDER / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        print(len(self.out), "norms,", len(self.records), "review records")


def general(n):
    a = n.add
    a("1", DE, LAW, "governs employment activities, their carriers, active employment policy, insurance for the case of unemployment, the rights of unemployed persons and the conditions for them, and other questions of employment and of preventing unemployment in Brčko District")
    a("2-1-ta", DE, UN, "a person registered in the Institute's records of the unemployed, from 15 completed to 65 completed years of age, fit or partly fit for work, not in an employment relationship, that is, for whom no employer has a legal duty to pay pension contributions, who seeks employment and is available for work",
      "all conditions together", {"age_years_min": 15, "age_years_max": 65})
    a("2-1-tb", DE, EMP, "a domestic or foreign legal or natural person that reports a need for employment, employs, and pays the unemployment insurance contribution for all its employed workers")
    n.each("2-2", DE, UN, "is not an unemployed person in the sense of this Law", [
        ("a regular pupil, or a regular student of basic studies up to 27 completed years of age", {"age_years_max": 27}),
        "a person whose rights from the employment relationship are suspended under the law",
        "a pension beneficiary retired under the regulations on pension and disability insurance",
        ("the holder of an agricultural holding who receives an incentive in agricultural production of more than 10,000 KM", {"amount_km_over": 10000}),
        "a person who founds a legal person alone or with another person",
        "an entrepreneur (preduzetnik)"])
    n.each("3", DE, "employment activities (poslovi u oblasti zapošljavanja)", None, [
        "include employment mediation", "include public information on the possibilities and conditions of employment",
        "include advice on the choice of occupation (profesionalno usmjeravanje)", "include vocational training and preparation for employment",
        "include carrying out programmes and measures of active employment policy",
        "include issuing work permits to a foreigner and a stateless person, under the Law and the Institute's general acts",
        "include other activities directed at raising employment or reducing unemployment, under the Law and other regulations"])
    a("4-1", DE, BOTH, "are the carriers of employment activities", "in the extent and under the conditions of this Law")
    a("4-2", PR, "natural person (fizičko lice)", "carry out employment activities", refs="čl. 77")
    a("5", OB, BOTH, "act in accordance with the state Law on the Prohibition of Discrimination", "when carrying out activities of their competence", refs="Zakon o zabrani diskriminacije (state/zakon-o-zabrani-diskriminacije)")


def institute(n):
    a = n.add
    a("6-1", DE, INST, "is a public institution with its seat in the District and the status of a legal person")
    a("6-2", DE, INST, "has the District as its founder (Osnivač)")
    a("6-3", CO, GOV, "exercise the founder's rights over the Institute", refs="čl. 6 st. 2")
    a("6-4", OB, INST, "regulate in more detail, in its Statute and its rulebook on internal organisation and job classification, its activities, organisation of work, job classification and other questions of its work", PASSIVE)
    n.each("7", CO, INST, None, [
        "realise rights during unemployment", "keep the records in the field of employment, under the Law",
        "research movements on the labour market and prepare the analytical and information basis for setting employment policy",
        "carry out international treaties on employment", "cooperate with employers, educational institutions and other legal and natural persons in carrying out employment activities",
        "do other work in the field of employment, under the Law and other regulations"], "besides the employment activities of čl. 3", refs="čl. 3")
    law = "under the law and other regulations"
    n.each("8-1", DE, INST, None, [
        "is financed from the unemployment insurance contribution", "is financed from its own revenue", "is financed from the budget of the District",
        f"is financed from domestic and foreign credits and loans, {law}", f"is financed from donations, interest, gifts and other sources, {law}",
        f"is financed from other funds it realises, {law}"])
    a("8-2", PR, INST, "charge fees for services it gives under the Law to unemployed persons seeking employment, employers and other legal and natural persons", refs="čl. 75 st. 1 tač. a")
    a("9-1", DE, BOARD, "is the Institute's organ of management")
    a("9-2", DE, DIRECTOR, "is the Institute's organ of executive leadership")
    a("10-1", DE, BOARD, "consists of five members who have higher education and five years of work experience with higher education", values={"count": 5, "work_years_min": 5}, quote="Upravni odbor|visokom stručnom spremom")
    a("10-1", PE, BOARD, "have three members from among the civil servants employed in the public administration organs and institutions of the District", "the text says 'tri člana mogu biti', not 'at most'", {"count": 3}, quote="od kojih tri|Distrikta")
    a("10-2", OB, INST, "set the monthly fee of a member of the governing board at no more than one average net pay paid in the District in the previous year", [PASSIVE], {"percent_of_average_net_pay_max": 100})
    a("10-3", OB, INST, "raise the fee of the president of the governing board by 20 %", [PASSIVE, "the text cites 'stava 3 ovog člana'; the fee is set in st. 2"], {"percent": 20}, ["čl. 10 st. 3", "čl. 10 st. 2"])
    a("11", OB, "authority choosing and appointing the members of the governing board", "choose and appoint them under the law on legal persons founded by Brčko District", PASSIVE, refs="Zakon o pravnim licima koje osniva Brčko distrikt")
    n.each("12", PR, MEMBER, "be a member of the governing board", [
        "a director of another legal person founded by the District or of a public enterprise",
        "a person who sits on the governing board of another legal person founded by the District or of a public enterprise",
        ("a person convicted by a final court judgment of criminal offences to imprisonment of more than six months", {"sentence_months_over": 6}),
        "a person in an employment relationship at the Institute",
        ("a person aged 65 or more; not applied to a mandate running when 31/24 entered into force (čl. 81a)", {"age_years_min": 65}, "čl. 81a")])
    a("13-1", DE, BOARD, "is appointed for four years, with the possibility of reappointment", values={"mandate_years": 4}, quote="Upravni odbor|ponovnog imenovanja")
    a("13-1", PR, "authority choosing and appointing the members of the governing board", "appoint the same person more than twice in a row", PASSIVE, {"consecutive_terms": 2}, quote="isto lice|uzastopno")
    a("13-2", OB, BOARD, "choose its president from among its members by a majority of votes")
    a("13-3", DE, MEMBER, "loses the mandate by force of law", "the period of the appointment has expired", refs=["čl. 13 st. 1", "čl. 15 st. 1 tač. a"])
    a("13-4", DE, MEMBER, "newly chosen in place of a member whose membership ended, has a mandate until the mandate of all other members expires")
    a("14-1", CO, BOARD, "make a decision when more than half of the total number of its members is present at the session", values={"percent_over": 50})
    a("14-2", OB, BOARD, "decide by more than half of the votes of the total number of its members", values={"percent_over": 50})
    n.each("15-1", DE, MEMBER, "loses the mandate", [
        "on the day the mandate expires", "on the day of death", "on the day of filing a written resignation",
        "on the day it is learned that the member does not meet the conditions of appointment of this Law and the founding act",
        ("on the day of completing 65 years of age; not applied to a mandate running when 38/26 entered into force (čl. 18a)", {"age_years": 65}, "čl. 18a"),
        "on the day a court decision taking away legal capacity becomes final",
        ("on the day a conviction of a criminal offence to imprisonment of more than six months becomes final", {"sentence_months_over": 6}),
        "on the day a judgment becomes final that imposes a ban on an activity, duty or occupation connected with the function",
        "on the day a judgment becomes final that imposes a sentence whose legal consequence is the end of the duty of board member",
        "on the day of the Government's decision, if the founder does not adopt the report on work and the Government establishes the member's direct responsibility for inexpedient, unlawful or inefficient work of the Institute"])
    a("15-2", CO, GOV, "make the decision on the end of the mandate of a member of the governing board", "for one of the reasons of st. 1", refs="čl. 15 st. 1")
    a("15-3", DE, "decision of the Government on the end of the mandate", "is final", quote="Odluka Vlade|je konačna")
    a("15-3", PE, MEMBER, "start an administrative dispute against the Government's decision on the end of the mandate", "the text names no person: 'može se pokrenuti'", refs=ZUS, quote="protiv nje|upravni spor")
    a("16-1", DE, BOARD, "answers to the Government for its work")
    a("16-2", OB, BOARD, "submit to the Government a report on its work twice a year", values={"count_per_year": 2})
    n.each("17", CO, BOARD, None, [
        "adopt the Statute and other general acts of the Institute, with the founder's consent",
        "adopt the Institute's yearly work plan and financial plan, with the founder's consent",
        "decide on the use of the Institute's funds, under the Law and the Statute",
        "decide on the extent of the Institute's share in projects for the working and development of the labour market and in projects of international organisations and associations on employment",
        ("decide, as the second-instance organ, on the appeal of persons in the Institute's records and of the Institute's workers against a decision of the director", {}, "čl. 65 st. 3"),
        "decide on other questions of its competence, under the Law, the founding act, the Statute and other regulations in force"])


def director(n):
    a = n.add
    a("18-1", CO, DIRECTOR, "lead the work of the Institute", "under the Law, the Statute, other general acts and the decisions of the governing board")
    a("18-2", CO, BOARD, "appoint the director for four years, with the possibility of reappointment", "after a public competition", {"mandate_years": 4}, quote="Direktora imenuje|ponovnog imenovanja")
    a("18-2", PR, BOARD, "appoint the same person as director more than twice in a row", values={"consecutive_terms": 2}, quote="isto lice|uzastopno")
    a("18-3", DE, "conditions for the appointment of the director", "are set by the Law and the Institute's Statute")
    n.each("18-4", DE, DIRECTOR, "may be appointed as director", [
        "is a citizen of Bosnia and Herzegovina",
        ("has at least higher education (VSS) VII/1, with at least 240 ECTS points", {"ects_min": 240}),
        ("has at least five years of work experience after acquiring higher education", {"work_years_min": 5}),
        ("is younger than 65; not applied to a mandate running when 31/24 entered into force (čl. 81a)", {"age_years_under": 65}, "čl. 81a")], "items a) to d) together (read so: the text prints no 'and')")
    a("18-5", PR, BOARD, "appoint as director a person convicted by a final court judgment of criminal offences to imprisonment of more than six months", PASSIVE, {"sentence_months_over": 6})
    n.each("18-6", DE, DIRECTOR, "loses the mandate", [
        "on the day the mandate expires", "on the day of death", "on the day of filing a written resignation",
        ("on the day it is learned that the director does not meet the conditions of this Law, the Statute and other general acts", {}, "čl. 18 st. 8"),
        ("on the day of the governing board's decision, if the founder does not adopt the report on work and the board establishes the director's direct responsibility for inexpedient, unlawful or inefficient work of the Institute", {}, "čl. 18 st. 8"),
        ("on the day of meeting the conditions for acquiring the right to a pension under the pension and disability insurance regulations of the entities (the text does not say which entity); not applied to a mandate running when 38/26 entered into force (čl. 18a)", {}, "čl. 18a"),
        "on the day a court decision taking away legal capacity becomes final",
        ("on the day a conviction of a criminal offence to imprisonment of more than six months becomes final", {"sentence_months_over": 6}),
        "on the day a judgment becomes final that imposes a ban on an activity, duty or occupation connected with the function of director",
        "on the day a final decision establishing complete loss of working capacity is delivered",
        "on the day a judgment becomes final that imposes a sentence whose legal consequence is the end of the employment relationship or of the duty",
        ("on the day of the governing board's decision on dismissal for established responsibility for breach of regulations and general acts of the Institute, unjustified failure to carry out the board's decisions or acting against them", {}, "čl. 18 st. 8"),
        ("on the day of the governing board's decision establishing that the director does not carry out the obligations and duties set by law, the founding act, the Statute and other regulations in force", {}, "čl. 18 st. 8")])
    a("18-7", CO, BOARD, "make the decision on the end of the director's mandate", "for one of the reasons of st. 6", refs="čl. 18 st. 6")
    a("18-8", OB, BOARD, "inform the director of the reasons for dismissal and give the possibility to answer them in writing within eight days", "before a decision on dismissal under st. 6 d), e), l) or m)", {"deadline_days": 8}, [f"čl. 18 st. 6 tač. {x}" for x in "delm"])
    a("18-9", DE, "decision of the governing board on the dismissal of the director", "is final", quote="Odluka upravnog odbora|je konačna")
    a("18-9", PE, DIRECTOR, "start an administrative dispute against the governing board's decision on dismissal", "the text names no person: 'može se pokrenuti'", refs=ZUS, quote="protiv nje|upravni spor")
    a("18a", DE, "čl. 15 st. 1 tač. e and čl. 18 st. 6 tač. f", "are not applied to persons whose mandate as member of the governing board or director is running when 'this law' enters into force", "'this law' is 38/26, which inserted the article; the day of its entry into force is not known to the corpus", refs=["čl. 15 st. 1 tač. e", "čl. 18 st. 6 tač. f"])
    n.each("19", CO, DIRECTOR, None, [
        "represent the Institute", "carry out the decisions and conclusions of the governing board",
        "propose to the governing board general and other acts of the board's competence",
        "decide on the rights, obligations and responsibilities of the Institute's workers, under the law", "form expert commissions and working bodies of the Institute",
        "answer for the lawfulness of the Institute's work", "do other work under the law, the Statute and other acts of the Institute"])
    a("20-1", OB, INST, "organise the Expert Service (Stručna služba) for its expert, administrative and other work", PASSIVE)
    a("20-2", OB, INST, "set the organisation of the Expert Service by the act on internal organisation", PASSIVE, refs="čl. 6 st. 4")


def agency(n):
    a = n.add
    a("21-1", PE, "legal or natural person", "found a private agency for the employment activities of čl. 3 a), b), c), d) and e)", refs=[f"čl. 3 tač. {x}" for x in "abcde"])
    n.each("21-2", PR, AGENCY, None, ["carry out employment activities for minors", "carry out employment activities for jobs with increased risk"], refs="čl. 76 st. 1")
    a("21-3", DE, "employment of the persons of čl. 21 st. 2", "is done under the regulations that govern that field", refs="čl. 21 st. 2")
    a("21-4", PR, AGENCY, "charge an unemployed person seeking employment a fee for the service given", "except for the service of mediation for a change of job")
    n.each("22-1", DE, "condition for an agency's employment activities", None, [
        ("the agency is entered in the court register under the District's law on enterprises", {}, COMPANIES), ("the agency has a work permit (dozvola za rad)", {}, "čl. 23 st. 1")], refs="čl. 76 st. 1")
    n.each("23-1", DE, "condition for an agency's work permit", None, [
        ("the premises and technical conditions of the agency meet the conditions of the bylaw of st. 2", {}, "čl. 23 st. 2"),
        ("the professional qualification of the agency's employees meets the conditions set by the competent department in the act of st. 2 (st. 2 has the Government adopt that act)", {}, "čl. 23 st. 2"),
        "the agency's founder has not been finally convicted of criminal offences, except traffic offences"])
    a("23-2", CO, GOV, "set by a bylaw the premises and technical conditions for an agency's work and the conditions on its employees' professional qualification", "on the proposal of the competent department for labour")
    a("24-1", OB, AGENCY, "file a written request for the work permit with the competent department", "to start the procedure")
    a("24-2", OB, AGENCY, "attach to the request proof that the conditions for the work permit are met", refs=["čl. 24 st. 1", "čl. 23 st. 1"])
    a("24-3", OB, AGENCY, "pay a fee for the issue of the work permit", PASSIVE)
    a("24-4", CO, GOV, "set the amount of the fee in the bylaw of čl. 23 st. 2", PASSIVE, refs=["čl. 24 st. 3", "čl. 23 st. 2"])
    n.each("25-1", OB, DEPT, "withdraw the agency's work permit", [("the agency stops meeting the conditions of čl. 23 st. 1", {}, "čl. 23 st. 1"), "the agency carries out employment activities contrary to the Law"])
    a("25-2", PE, DEPT, "issue a work permit again to an agency whose permit was withdrawn", "three years have passed since the withdrawal", {"waiting_years": 3}, "čl. 25 st. 1")
    a("26-1", OB, BOTH, "cooperate in the interest of the unemployed person seeking employment and of the employer, to carry out employment activities and the programmes and measures of active employment policy")
    a("26-2", OB, BOTH, "set the manner and extent of their cooperation by an agreement", refs="čl. 26 st. 1")


def mediation(n):
    a = n.add
    a("27-1", DE, "employment mediation (posredovanje u zapošljavanju)", "means activities and measures that connect an unemployed person seeking employment with an employer, with the aim of an employment relationship")
    a("27-2", OB, BOTH, "carry out mediation on the basis of their records of persons seeking employment and of an assessment of the knowledge, skills and abilities needed for the job, in direct cooperation with the employer")
    a("27-3", OB, BOTH, "act impartially towards the person seeking employment and the employer", "in mediation")
    a("27-4", DE, "mediation for employment abroad", "is done through the Labour and Employment Agency of Bosnia and Herzegovina")
    a("27-5", OB, BOTH, "adopt an instruction that regulates the mediation procedure")
    a("28-1", OB, BOTH, "assess and take into account the demands and conditions of the job and the education, knowledge and skills, experience and working abilities of the person seeking employment", "in the mediation procedure")
    a("28-2", PE, BOTH, "send the person seeking employment to an examination of fitness for work", "there is doubt about the person's fitness in health", refs="čl. 28 st. 1")
    a("28-3", OB, BOTH, "bear the costs of the examination of fitness (the Institute or the agency)", refs="čl. 28 st. 2", quote="Troškove ispitivanja|snosi Zavod ili Agencija")
    a("28-3", DE, "data from the examination of fitness", "are confidential", refs="čl. 28 st. 2", quote="podaci dobijeni|povjerljivim")
    a("29-1", OB, INST, "inform persons seeking employment directly of the conditions and possibilities of employment", "after it learns of employment possibilities")
    a("29-2", OB, UN, "also look for employment themselves and cooperate in it with the Institute", "seeks employment", quote="Nezaposleno lice|sa Zavodom")
    a("29-2", OB, INST, "give the unemployed person expert help and, as needed, make contact with an interested employer", quote="koji mu je|poslodavcem")
    a("29-3", OB, INST, "regulate by a general act its activities and those of the unemployed person seeking employment")
    a("30-1", OB, INST, "follow the state of the labour market, collect data from employers on their need for unemployed persons seeking employment, and inform the public and those persons of the possibilities and conditions of an employment relationship")
    a("30-2", PE, EMP, "deliver to the Institute the report of a need for employment, the report on the employment of a person from the Institute's records (with or without mediation) and the report on the end of an employment relationship",
      ["'može … najkasnije u roku od osam dana': the text joins 'may' to a time limit", "within eight days of the employment or of the end of the employment relationship", "since 19/23 čl. 78 no longer fines a breach of this paragraph"],
      {"deadline_days": 8, "deadline_from": "employment or end of the employment relationship"})
    a("30-3", OB, BOTH, "publish the employer's report of a need for employment on the notice board and the official website within three days of receiving it", "the one that received it ('Zavod odnosno Agencija')", {"deadline_days": 3, "deadline_from": "receipt of the report"}, "čl. 30 st. 2")
    a("31-1", PE, EMP, "ask the Institute to offer directly a choice of persons for employment", "instead of public announcement of the need")
    a("31-2", OB, INST, "propose the unemployed person seeking employment", "its records hold an unemployed person and an employed person seeking a change of job who equally meet the employer's conditions")
    a("32-1", DE, "advice on the choice of occupation (profesionalno usmjeravanje)", "covers individual or group consultations of the Institute's or agency's employees with pupils of the final grades of primary and secondary schools on the choice of occupation, and with persons seeking employment on the conditions and possibilities of choosing a kind of job, by their personal wishes, inclination and ability for work")
    n.each("32-2", OB, BOTH, None, ["give the participants information on the labour market and the development of occupations", "develop the participants' ability to decide on the choice of occupation",
        "develop the participants' ability to look for a job", "give the participants advice on the choice of occupation"], ["at the consultations of st. 1", PASSIVE], refs="čl. 32 st. 1")
    a("32-3", OB, BOTH, "guide the participants in planning the choice of occupation", ["at individual and group consultations", PASSIVE])
    a("32-4", PE, INST, "engage a suitable expert organisation or an expert not employed at the Institute", "for the work of st. 3", refs="čl. 32 st. 3")
    a("33-1", OB, INST, "carry out group consultations as an organised activity, grouping persons seeking employment and pupils of the final grades of primary and secondary schools by qualification or occupation")
    a("33-2", PE, INST, "engage a suitable expert organisation or an expert not employed at the Institute", "for the activities of st. 1", refs="čl. 33 st. 1")
    a("34", OB, INST, "give an employer and a person seeking employment in its records advice and information on the employer's rights and obligations under the regulations on employment and insurance during unemployment, and help in filling in and delivering forms and documents to the Institute")
    a("35", DE, "vocational training and preparation for employment", "means measures that let an unemployed person acquire, by a special programme, the knowledge needed for certain jobs and for handling means of work and of protection at work", quote="Stručnim osposobljavanjem|zaštite na radu")
    a("35", DE, "vocational training and preparation for employment", "includes retraining", ["the worker cannot be given a job in their own occupation", "there is a possibility of an employment relationship in occupations sought on the labour market"], quote="kao i prekvalifikacija|tržištu rada")
    a("36-1", OB, BOTH, "organise vocational training (the Institute or the agency)", "at an employer's request or for the needs of the labour market")
    a("36-2", OB, EMP, "bear the costs of vocational training the Institute organises at the employer's request", "exception: the Institute may bear them under st. 3", refs="čl. 36 st. 3", quote="Troškove stručnog|snosi poslodavac")
    a("36-2", OB, INST, "bear the costs of vocational training for the labour market", quote="troškove stručnog osposobljavanja za tržište|snosi Zavod")
    a("36-3", PE, INST, "bear the costs of vocational training for an employer's needs", "under the Institute's general act", refs="čl. 36 st. 2")
    a("36-4", PE, INST, "organise vocational training alone or with other organisations registered for it")


def policy(n):
    a = n.add
    a("37", DE, "active employment policy", "is a system of plans, programmes and measures directed at raising employment or reducing unemployment")
    a("38-1", OB, INST, "draw up the employment Strategy of the District and deliver it to the Government for adoption through an authorised proposer", quote="Strategiju zapošljavanja|radi usvajanja")
    a("38-1", CO, GOV, "adopt the employment Strategy of the District", refs="čl. 79 st. 3", quote="dostavlja Vladi radi usvajanja")
    a("38-2", DE, "employment Programme of the District (Program)", "sets the priorities, measures and funds, in particular for encouraging new employment, the employment of certain categories of unemployed persons, vocational rehabilitation, training and employment of persons with disabilities and with reduced working ability, self-employment, employment of surplus workers and other measures that improve employment")
    a("38-3", CO, GOV, "adopt the Programme financed from the budget of the District", "on the proposal of an authorised proposer")
    a("39-1", OB, INST, "take all measures and activities foreseen to carry out the Programme", "within the funds available")
    a("39-2", PE, AGENCY, "carry out the Programme", "chosen after a public tender that the Institute announces and organises")
    a("39-3", PE, INST, "finance the Programme from the budget of the District, gifts, donations, credit, contributions and other funds of the Institute", ["under the Law and the Institute's general acts", PASSIVE])
    a("39-4", PE, "employers and their associations", "take part in securing part of the funds for the Programme")
    a("40-1", PE, INST, "take part in financing an employment programme offered by an employer", "the programme sets the obligation to employ for an indefinite time an unemployed person seeking employment from the Institute's records")
    a("40-2", OB, EMP, "use the funds granted only to open new jobs, that is, to raise the number of employees", "the Institute accepted the employer's offer of a share in financing an employment programme", refs=["čl. 40 st. 1", "čl. 78 st. 1"])
    a("40-3", OB, "Employment Institute and employer", "regulate by a contract the conditions of giving the funds and their closer purpose")
    a("40-4", OB, INST, "regulate in more detail by general acts the criteria, manner and other questions of the programmes and measures of active employment policy it carries out")
    a("41-1", OB, INST, "take part in carrying out the employment programmes financed by the District", quote="Zavod učestvuje|finansira Distrikt")
    a("41-1", PE, INST, "take part in carrying out employment programmes financed by the competent organs of Bosnia and Herzegovina, the entities, other states, domestic or international organisations and other donors", quote="a može učestvovati|donatori")
    a("41-2", OB, "Employment Institute and the financing organ or organisation", "regulate by a contract the conditions and manner of the Institute's participation", refs="čl. 41 st. 1")
    a("42-1", PE, INST, "take part in financing programmes of retraining and additional training of workers whose work is no longer needed", "the worker is assured an employment contract for an indefinite time")
    a("42-2", OB, "Employment Institute and the employer who will employ the worker", "regulate the Institute's share by a contract", "the worker is employed after the retraining or additional training", refs="čl. 42 st. 1")
    a("43-1", DE, "organisation of public works (javni radovi)", "is one of the measures of active employment policy")
    a("43-2", DE, "public works (javni radovi)", "are works organised to employ unemployed persons, keep and improve their working abilities and realise a certain public interest, financed from the budget of the District")
    a("44-1", CO, GOV, "make the decision on public works of interest to the District", "on the proposal of a public administration organ or institution of the District")
    a("44-2", OB, GOV, "announce a public call for the choice of the most favourable contractor of the public work, under the public procurement law of Bosnia and Herzegovina", ["on the basis of the decision of st. 1", PASSIVE], refs=["čl. 44 st. 1", "Zakon o javnim nabavkama Bosne i Hercegovine (state/zakon-o-javnim-nabavkama)"])
    a("45-1", OB, "contractor of public works (izvođač javnog rada)", "carry out the public works", "chosen on the public call", refs="čl. 44 st. 2")
    a("45-2", OB, "contractor of public works (izvođač javnog rada)", "conclude with the District a contract binding it to take unemployed persons from the Institute's records")
    a("46-1", OB, INST, "research the labour market, alone or with other competent organs and organisations, and direct its activities by the results")
    a("46-2", OB, INST, "cooperate and exchange information on the labour market with the employment services in the Federation and Republika Srpska, the Labour and Employment Agency of Bosnia and Herzegovina, and the employment services of interested neighbouring and other countries", "in carrying out work under the Law")
    a("46-3", OB, INST, "establish cooperation with expert and scientific institutions and other organisations dealing with employment in Bosnia and Herzegovina, neighbouring and other countries")
    a("47", PE, INST, "carry out periodic surveys on the labour market, alone or with other organisations", "to obtain statistical data of interest to the District on employment", quote="S ciljem|tržištu rada")
    a("47", OB, INST, "cooperate with statistics institutes, trade unions, employers' associations and other organs and organisations interested in employment", "to realise the aim of the surveys", quote="u ostvarenju|zapošljavanja.")
    a("48-1", DE, "Law on Administrative Procedure (Zakon o upravnom postupku)", "is not applied in the procedure of the decision on financing the Programme", refs=ZUP, quote="U postupku donošenja|upravnom postupku")
    a("48-1", PR, "any person", "start an administrative dispute against the final decision on the award of funds", "the text names no person: 'niti se … može pokrenuti'", refs=ZUS, quote="niti se|upravni spor")
    a("48-2", OB, "maker of the decision on financing the employment programme", "ensure two instances in the decision-making")
    a("49", OB, "authority financing active employment measures", "finance them under the regulations on the system of state aid", PASSIVE)


def insurance(n):
    a = n.add
    a("50-1", DE, "insurance for the case of unemployment", "is the participation of the employed persons of the District in securing funds for rights on the ground of unemployment")
    n.each("50-2", DE, "person compulsorily insured for the case of unemployment", None, [
        "an employee and another person who has the right to pay or pay compensation under the labour regulations",
        "an elected or appointed person who receives pay or pay compensation for the work",
        "a natural person or entrepreneur who independently carries out an economic or other activity, if that gives the right to compulsory pension and health insurance",
        "an owner or co-owner of an enterprise, if that gives the right to compulsory pension and disability insurance"])
    a("51-1", DE, "funds for rights from compulsory unemployment insurance", "are secured from the compulsory unemployment insurance contribution and other funds secured under the law")
    a("51-2", CO, BOARD, "make the decision that sets those liable for the contribution, its base and rate, and the control of its calculation and payment", "with the prior consent of the Government",
      refs="Odluka o utvrđivanju obveznika, osnovici i stopi doprinosa … (brcko/odluka-o-utvrdjivanju-obveznika-osnovici-i-stopi-doprinosa-kontroli-obracuna-i-uplata-doprinosa-za-obavezno-osiguranje-za-slucaj-nezaposlenosti)")
    a("51-3", OB, "payer of the funds of čl. 51 st. 1", "pay them to the transaction account of the Institute", PASSIVE, refs="čl. 51 st. 1")
    n.each("52-1", PE, UN, None, [
        "be informed of the possibilities and conditions of employment", "use the Institute's services free of charge", "set an individual employment plan with the Institute",
        "take part in programmes and measures of active employment policy", ("receive the unemployment benefit", {}, "čl. 53"), ("have health insurance", {}, "čl. 61"),
        ("have contributions for pension and disability insurance paid (dokup staža)", {}, "čl. 63"), "have other rights under the Law and the Institute's general acts"],
        "realises a right on the ground of unemployment", refs="čl. 75 st. 1 tač. b")
    a("52-2", PE, CHANGER, "be informed of the possibilities and conditions of employment and use the Institute's services free of charge", refs=["čl. 52 st. 1 tač. a", "čl. 52 st. 1 tač. b"])
    a("52-3", OB, UN, "inform the Institute of every change that is a ground for the end of the rights of st. 1 e), f), g) and h), within eight days of the change", values={"deadline_days": 8, "deadline_from": "the change"}, refs=[f"čl. 52 st. 1 tač. {x}" for x in "efgh"])


def benefit(n):
    a = n.add
    nofault = "the employment relationship ended without the person's request for an agreed end, consent or fault"
    a("53-1", PE, UN, "receive the unemployment benefit", [nofault, "at least 12 months in an employment relationship without a break"], {"work_months_min": 12}, "čl. 54 st. 1", "Nezaposleno lice kojem|12 mjeseci neprekidno")
    a("53-1", PE, UN, "receive the unemployment benefit", [nofault, "12 months in an employment relationship with breaks in the last 18 months"], {"work_months_min": 12, "reference_period_months": 18}, "čl. 54 st. 1", "ili 12 mjeseci|novčanu naknadu za vrijeme nezaposlenosti")
    a("53-2", DE, "fault of the unemployed person", "does not include the worker's termination of the employment contract because pay and contributions were not paid", ["under a separate law", "for a period of more than three months"], {"unpaid_months_over": 3}, "čl. 53 st. 1")
    a("53-3", DE, UN, "realises the right to the benefit at the Institute")
    a("53-4", PE, UN, "have the rights of st. 1", ["stopped an independent activity for economic or technological reasons", "under the same conditions"], refs="čl. 53 st. 1")
    a("53-5", DE, "break of the employment relationship", "does not include a break shorter than 30 days", values={"break_days_under": 30})
    a("53-6", DE, "time spent at work (čl. 53 st. 1)", "is the time for which the compulsory insurance contribution was paid for the worker", refs="čl. 53 st. 1")
    n.each("54-1", DE, "condition of the unemployment benefit", None, [("the person spent the time of čl. 53 st. 1 in an employment relationship", {}, "čl. 53 st. 1"), "the employer paid the compulsory insurance contribution for all workers"],
        "listed with items a) and b), no 'and' or 'or' printed")
    a("54-2", PE, UN, "receive the benefit from the first day after the end of the employment relationship", "registers and files the request with the Institute within 30 days of the end of the employment relationship or of delivery of the decision on the end of the independent activity",
      {"deadline_days": 30, "deadline_from": "end of the employment relationship or delivery of the decision on the end of the independent activity"}, quote="Nezaposleno lice ima|samostalne djelatnosti")
    a("54-2", PE, UN, "receive the benefit from the first day after the end of the employment relationship", ["registers and files the request within 90 days of the end of the employment relationship (objective time limit)", "delivers proof of the reasons why the request could not be filed within 30 days"],
      {"deadline_days": 90, "deadline_from": "end of the employment relationship"}, quote="ili u objektivnom|prethodnom roku")
    a("54-3", DE, CASH, "is due from the day of filing the request until the end of the time for which it belongs to the person", "the request is filed after the time limit of st. 2", refs="čl. 54 st. 2")
    a("54-4", DE, UN, "has no right to the benefit", "does not file the request before the end of the time for which the benefit would belong to them", refs="čl. 55 st. 1")
    a("54-5", PE, "foreign citizen and stateless person (strani državljanin i lice bez državljanstva)", "receive the benefit and the rights of čl. 53", ["under the conditions of the Law and of the law on the employment of foreigners and stateless persons", "čl. 53 is the article on the benefit itself; the list of rights is in čl. 52 st. 1"], refs=["čl. 53", "čl. 52 st. 1"])
    rows = [(1, None, 2), (2, 2, 3), (3, 3, 5), (6, 5, 15), (9, 15, 25), (12, 25, 30), (18, 30, 35), (24, 35, None)]
    items = []
    for months, over, upto in rows:
        words = f"over {over} years (from {over} years and one day) " if over else ""
        words += f"up to {upto} completed years " if upto else ""
        vals = {"period_months": months, **({"work_years_over": over} if over else {}), **({"work_years_max": upto} if upto else {})}
        items.append((f"{words}in an employment relationship: {months} month{'s' if months > 1 else ''}", vals))
    items[-1] = (items[-1][0] + "; printed 'preko 35 godina i jedan dan'", items[-1][1])
    n.each("55-1", OB, INST, "pay the benefit without a break for at most the months of the row", items, "the duration depends on the length of service (radni staž)")
    a("55-2", DE, "length of service (radni staž)", "counts only the service gained after the last benefit was paid", "the right to the benefit is realised again", refs="čl. 55 st. 1")
    n.each("56-1", OB, INST, "interrupt the payment of the benefit", [
        ("detention, imprisonment, or a security, protective or educational measure of more than 90 days (čl. 72 st. 1 k) ends the record for more than three months)", {"duration_days_over": 90}, "čl. 72 st. 1 tač. k"),
        ("justified stay abroad of more than 90 days", {"duration_days_over": 90}, "čl. 56 st. 2")], PASSIVE)
    n.each("56-2", DE, "justified stay abroad (opravdani boravak u inostranstvu)", None, [
        "is a stay where the spouse was sent to work abroad in international technical or educational and cultural cooperation or in diplomatic, consular and other missions",
        "is a visit to a family member who lives abroad", "is a stay abroad for health reasons"], refs="čl. 56 st. 1 tač. b")
    a("56-3", PE, UN, "go on receiving the benefit for the remaining time", "registers with the Institute and files a request to continue within 30 days of the end of the reasons of st. 1", {"deadline_days": 30, "deadline_from": "end of the reasons of čl. 56 st. 1"}, "čl. 56 st. 1")
    a("56-4", DE, CASH, "continues from the day of filing the request until the end of the time for which the right was recognised", "the time limit of st. 3 has passed", refs="čl. 56 st. 3")
    a("57-1", DE, CASHMAN, "loses the right to the benefit before the end of the time of čl. 55", "the conditions for the end of the record under čl. 72 are met", refs=["čl. 55", "čl. 72"])
    a("57-2", DE, CASHMAN, "loses the right to the benefit", ["loses permanent residence (prebivalište) in the District", "unless an agreement between the employment institutes in Bosnia and Herzegovina on the rights of unemployed persons during a stay in an entity or the District sets otherwise"])
    a("57-3", PE, CASHMAN, "go on receiving the benefit for the remaining time", ["the right ended early because of an employment relationship (čl. 72 st. 1 b)", "becomes unemployed again", "it is more favourable for the person", "registers and files a request with the Institute within 30 days of the end of the employment relationship"],
      {"deadline_days": 30, "deadline_from": "end of the employment relationship"}, "čl. 72 st. 1 tač. b")
    a("57-4", DE, CASH, "continues from the day of filing the request", "the time limit of st. 3 has passed", refs="čl. 57 st. 3")
    a("57-5", OB, INST, "shorten the benefit for the remaining time by the period of delay", ["in the case of st. 4", PASSIVE], refs="čl. 57 st. 4")
    n.each("58-1", PE, INST, "ask the unemployed person to return the benefit paid", [("the person to whom it was paid stopped meeting the conditions of čl. 54", {}, "čl. 54"), "the benefit was obtained on false data and documents the person filed with the Institute"])
    a("58-2", OB, UN, "compensate the Institute for the damage in the full amount of the benefit unlawfully paid", "in the cases of st. 1", refs="čl. 58 st. 1")
    a("58-3", OB, UN, "return to the Institute the whole benefit paid", ["was returned to work by a final court decision or the employer's decision", "the employer paid the person pay and contributions for the period without work"])
    a("58-4", PE, INST, "decide that the benefit of st. 3 is returned at once or in at most six equal instalments", values={"instalments_max": 6}, refs="čl. 58 st. 3")
    a("58-5", PE, INST, "recover from the competent funds contributions calculated and paid in excess on the occasion of a benefit approved and paid")
    n.each("58-6", PR, INST, "ask for the return of the benefit paid and of contributions paid to the competent funds", ["36 months have passed since the incorrect statement or incorrect data were given", "36 months have passed since the changed circumstances arose"], PASSIVE, {"limitation_months": 36})
    own = "average net pay after tax the person earned in the last three full months of work"
    n.each("59-1", OB, INST, None, [
        (f"pay a benefit of 45 % of the {own}, for up to 15 years of service", {"percent_of_own_average_pay": 45, "work_years_max": 15, "reference_period_months": 3}),
        (f"pay a benefit of 50 % of the {own}, for 15 years and one day of service or more", {"percent_of_own_average_pay": 50, "work_years_over": 15, "reference_period_months": 3})], PASSIVE, refs="čl. 59 st. 2")
    a("59-2", OB, INST, "pay a benefit of not less than 45 % and not more than one average net pay in the District", ["by the last figure published by the institution competent for statistics in the District", PASSIVE],
      {"percent_of_average_net_pay_min": 45, "percent_of_average_net_pay_max": 100}, "čl. 59 st. 1")
    a("59-3", OB, INST, "set the benefit in proportion to the working time the person had before the end of the employment relationship", ["the person worked part-time", PASSIVE], refs="čl. 59 st. 2")
    a("59-4", OB, INST, "pay the benefit monthly, in the current month for the previous month", PASSIVE)
    a("60-1", PE, INST, "pay the benefit in one amount for self-employment", ["at the unemployed person's request", "under the Institute's general act", PASSIVE])
    a("60-2", PR, UN, "register in the Institute's records of the unemployed before the end of the time for which the benefit was recognised", "received the benefit in one amount", refs=["čl. 60 st. 1", "čl. 53"])
    a("60-3", DE, UN, "loses the rights of čl. 52 and stops being kept in the Institute's records", "the benefit was paid in one amount under st. 1", refs=["čl. 60 st. 1", "čl. 52", "čl. 72 st. 1 tač. i"])


def other_rights(n):
    a = n.add
    a("61-1", PE, UN, "have health insurance at the competent health insurance fund", ["is kept in the Institute's records", "under the law on health insurance"], refs=HEALTH, quote="Pravo na zdravstveno|zdravstvenog osiguranja,")
    a("61-1", OB, GOV, "calculate and pay the health insurance contribution for unemployed persons in the Institute's records", "for beneficiaries of the unemployment benefit st. 2 puts it on the Institute", refs="čl. 61 st. 2", quote="obračun i uplatu|vrši Vlada")
    a("61-2", OB, INST, "calculate and pay to the competent health insurance fund the contribution for an unemployed person who receives the unemployment benefit", ["the person is kept in the Institute's records", "under the regulations the fund applies"], refs="čl. 61 st. 1")
    a("61-3", OB, INST, "calculate and pay the health insurance contribution from the day the Institute makes the decision on the benefit", ["for an unemployed person kept in the Institute's records", PASSIVE], refs="čl. 61 st. 2")
    a("62", PE, "family member of an unemployed person", "have rights from health insurance under the District's law on health insurance", "is not insured on another ground", refs=HEALTH)
    a("63-1", PE, UN, "have contributions for pension and disability insurance paid for up to three years (dokup staža)", ["under the entity regulations; the text does not say which entity's", "with the time so paid and the total time in insurance the person meets the conditions for an old-age or early old-age pension"], {"period_years_max": 3})
    a("63-2", OB, INST, "regulate by a general act the conditions and manner of realising that right", refs="čl. 63 st. 1")
    a("64", OB, INST, "refund in full the costs of medical treatment of an unemployed person from its records", ["the person becomes unfit for work", "the costs are not covered by compulsory health insurance"], {"percent": 100})
    a("65-1", DE, "procedure on the rights of persons in the Institute's records", "is started by filing a request")
    a("65-2", CO, DIRECTOR, "decide in the first instance on the rights of persons in the Institute's records", refs="čl. 65 st. 1")
    a("65-3", PE, LISTED, "file an appeal with the governing board, as the second-instance organ, against the first-instance decision", "the text names no person: 'može se izjaviti'", refs="čl. 17 tač. e")
    a("65-4", DE, "decision of the governing board on the appeal", "is final", refs="čl. 65 st. 3")
    a("65-5", DE, "requests, decisions, appeals and other submissions in the procedure on those rights", "are free of administrative fees (taksa)", refs="čl. 65 st. 1")
    a("65-6", OB, INST, "apply the District's Law on Administrative Procedure to the form, parts and content of decisions, the correction of errors, the time limits for issuing a decision and for an appeal, the content of the appeal and the first-instance organ's work on it", PASSIVE, refs=ZUP)
    a("66", PE, LISTED, "start an administrative dispute by an action before the Basic Court of Brčko District within 30 days of delivery of the decision", ["the decision is final", "the text names no person: 'može se pokrenuti'"], {"deadline_days": 30, "deadline_from": "delivery of the decision"}, ZUS)


def records(n):
    a = n.add
    a("67-1", OB, INST, "keep records in the field of employment, to follow the state of and movements on the labour market", "under the Law")
    a("67-2", DE, "keeping of the records", "secures data for statistical research and a single information system in the field of employment")
    a("67-3", OB, INST, "keep the records under the principles of personal data protection, efficiency, conscientiousness, economy and responsibility")
    a("67-4", DE, "principle of personal data protection", "means the use of personal data under the Law on the Protection of Personal Data", refs="Zakon o zaštiti ličnih podataka (state/zakon-o-zastiti-licnih-podataka)")
    a("67-5", DE, "principle of efficiency", "means that the Institute secures the efficient realisation of the rights and interests of persons in its records")
    a("67-7", DE, "principle of economy", "means that the procedure is to be run quickly, with as little cost and loss of time as possible for the party and other participants, but so that all that is needed for establishing the facts correctly and for a lawful and correct decision is obtained")
    for st, name in ((6, "savjesnosti"), (8, "odgovornosti")):
        n.no_norm(f"čl. 67 st. {st}", f"Read: the paragraph only names the principle ('Načelo {name}.') and says nothing of it; st. 3 binds the Institute to it")
    a("67-9", OB, INST, "keep the records in electronic form")
    n.each("68", OB, INST, None, ["keep separate records of unemployed persons", "keep separate records of unemployed persons who realise rights on the ground of unemployment", "keep separate records of employed persons seeking a change of job"], refs="čl. 75 st. 1 tač. c")
    a("69-1", OB, "persons of čl. 68 (lica iz člana 68)", "register with the Institute in person", refs="čl. 68")
    a("69-2", PE, "foreign citizen and stateless person (strani državljanin i lice bez državljanstva)", "register in the Institute's records as an unemployed person", "has a permit for permanent or temporary residence in Bosnia and Herzegovina")
    a("69-3", DE, "record of an unemployed person", "is kept from the day of registration with the Institute and ends when a ground for its end arises", "under the Law", refs="čl. 72 st. 1")
    a("69-4", OB, UN, "give a written statement that there is no legal obstacle to registration, and state the reason of registration", "on registration with the Institute")
    a("69-5", DE, "personal data in the records of čl. 68", "are confidential", refs="čl. 68", quote="Lični podaci|povjerljivim")
    a("69-5", PE, INST, "give the personal data to other legal persons and to an agency", ["to include the person in measures of active labour market policy", "with the consent of the data subject"], refs="čl. 68", quote="Zavod ih može|ličnih podataka")
    n.each("69-6", PE, LISTED, None, ["inspect the personal data kept about them", "ask for the correction of incorrect data"])
    a("70-1", OB, UN, "report to the competent service of the Institute for information on employment possibilities and a check of the data and conditions for the rights under the Law")
    a("70-2", OB, f"{UN} and {CHANGER}", "inform the Institute of every change of address of permanent or temporary residence and of contact telephone within 15 days", values={"deadline_days": 15, "deadline_from": "the change"})
    a("70-3", OB, INST, "regulate by a general act the conditions and time limits of reporting for persons in its records")
    a("71-1", OB, INST, "remove a person from the records on the facts it establishes of its own motion", "under the Law and the Institute's general acts")
    a("71-2", OB, INST, "remove by a formal decision (rješenje) an unemployed person who uses the right to the benefit or to dokup staža")
    n.each("72-1", OB, INST, "stop keeping the person in the records", [
        "signs off the records", "enters an employment relationship", "founds a legal person alone or with another person, or becomes an entrepreneur",
        ("registers an agricultural holding and receives an incentive in agricultural production of more than 10,000 KM", {"amount_km_over": 10000}),
        "acquires the status of a pupil or regular student",
        "meets the conditions for an old-age, disability or early pension, or realises the right to a family pension",
        "becomes completely unfit for work", ("completes 65 years of age", {"age_years": 65}), ("is paid the benefit in one amount", {}, "čl. 60 st. 3"),
        ("does not report within the time limits of the Institute's general act and does not inform it of justified reasons within 15 days of the end of those reasons", {"deadline_days": 15, "deadline_from": "end of the justified reasons"}, ["čl. 70 st. 3", "čl. 72 st. 4"]),
        ("starts serving imprisonment, or a security, protective or educational measure, of more than three months", {"duration_months_over": 3}, "čl. 56 st. 1 tač. a"),
        "without a justified reason does not answer the call of the Institute or another competent organ to take part in public works and in removing the consequences of force majeure",
        "without justification refuses employment offered in the District that suits their qualifications and working abilities",
        "without justification refuses, at the Institute's request, training, additional training or retraining for an occupation that suits their level of education, or breaks it off by their own fault",
        "without justification refuses to answer the Institute's call for information on employment possibilities",
        ("is found to have realised the rights of čl. 53 and 62 on untrue data or forged documents, and to have given the Institute false telephone numbers and contact addresses (the text joins the two with 'te')", {}, ["čl. 53", "čl. 62"]),
        "is found to work or carry out an independent activity without registration for insurance, on a written report of the competent inspectorate",
        "is a foreigner or stateless person whose permit for permanent or temporary residence ends", "dies"])
    a("72-2", PR, LISTED, "register with the Institute again for three months after the end of the record", "the record ended under st. 1 a), j) or r)", {"waiting_months": 3}, [f"čl. 72 st. 1 tač. {x}" for x in "ajr"])
    a("72-3", PR, LISTED, "register with the Institute again for six months after the end of the record", "the record ended under st. 1 l), m), n), o), p) or q)", {"waiting_months": 6}, [f"čl. 72 st. 1 tač. {x}" for x in "lmnopq"])
    n.each("72-4", DE, "justified reason (opravdani razlog)", None, [
        "is the unemployed person's unfitness in health", ("is illness, also of their child up to seven years of age", {"child_age_years_max": 7}), "is the death of a close family member", "is a natural disaster"], refs="čl. 72 st. 1")
    a("72-5", OB, UN, "prove the facts of st. 4 by medical documents and extracts from the registers of births, marriages and deaths", refs="čl. 72 st. 4")
    a("73", CO, BOARD, "set the content of the data, the manner of keeping and the forms of the records of this Law")


def final(n):
    a = n.add
    a("74", CO, "Office of the Mayor – Inspectorate (Ured gradonačelnika – Inspektorat)", "supervise the work under and the carrying out of the Law and the regulations adopted for its execution")
    big, small = {"fine_min_km": 1000, "fine_max_km": 5000}, {"fine_min_km": 500, "fine_max_km": 1500}
    n.each("75-1", PR, INST, None, [
        ("charge a person seeking employment, an employer or another legal or natural person a fee contrary to čl. 8 st. 2", {}, "čl. 8 st. 2"),
        ("deny a person in its records a right that belongs to them under čl. 52", {}, "čl. 52"), ("fail to keep the records of čl. 68 or keep them in disorder", {}, "čl. 68")], "misdemeanour", big)
    a("75-2", PR, "responsible person in the Employment Institute", "commit the misdemeanour of st. 1", values=small, refs="čl. 75 st. 1")
    a("76-1", PR, AGENCY, "carry out employment mediation contrary to čl. 21 st. 2, čl. 22 and čl. 23", "misdemeanour", big, ["čl. 21 st. 2", "čl. 22", "čl. 23"])
    a("76-2", PR, "responsible person in the private agency", "commit the misdemeanour of st. 1", values=small, refs="čl. 76 st. 1")
    a("77", PR, "natural person (fizičko lice)", "carry out employment mediation contrary to čl. 4 st. 2", "misdemeanour", small, "čl. 4 st. 2")
    a("78-1", PR, EMP, "act contrary to čl. 40 st. 2 (use of the funds granted)", ["misdemeanour", "19/23 put čl. 40 st. 2 in place of čl. 30 st. 2"], big, "čl. 40 st. 2")
    a("78-2", PR, "responsible person of the employer", "commit the misdemeanour of st. 1", values=small, refs="čl. 78 st. 1")
    since = "entry into force of the Law"
    a("79-1", OB, INST, "align its Statute and other general acts with the Law within 90 days", PAST, {"deadline_days": 90, "deadline_from": since})
    a("79-2", OB, AGENCY, "align its organisation, work and acts with the Law within six months", PAST, {"deadline_months": 6, "deadline_from": since})
    a("79-3", OB, GOV, "adopt the Strategy of čl. 38 st. 1 within one year", PAST, {"deadline_years": 1, "deadline_from": since}, "čl. 38 st. 1")
    a("80-1", PE, UN, "have a right realised before the Law entered into force, in the extent and for the time set by the earlier regulations and general acts", "the right was realised under regulations in force until then")
    a("80-2", OB, "authority conducting the procedure", "finish a procedure started before the Law entered into force under the law it replaces", ["unless it is more favourable for the unemployed person to finish it under the Law", PASSIVE], refs="čl. 82")
    a("81", DE, "mandate of the members of the supervisory board (Nadzorni odbor) appointed under the earlier law", "lasts until it expires", refs="čl. 82")
    a("81a", DE, "čl. 12 tač. e and čl. 18 st. 4 tač. d", "are not applied to persons whose mandate as member of the governing board or director is running when 'this law' enters into force", ["'this law' is 31/24, which inserted the article", "the text cites čl. 12 st. 1; čl. 12 has one unnumbered paragraph"], refs=["čl. 12 tač. e", "čl. 18 st. 4 tač. d"])
    a("82", DE, "Zakon o zapošljavanju i pravima za vrijeme nezaposlenosti (33/04, 19/07, 25/08)", "stops being in force on the day this Law enters into force")
    a("83", DE, LAW, "enters into force on the eighth day after publication in the District's gazette", values={"days_after_publication": 8})


def main():
    act = Act()
    for part in (general, institute, director, agency, mediation, policy, insurance, benefit, other_rights, records, final):
        part(act)
    act.write()


if __name__ == "__main__":
    main()
