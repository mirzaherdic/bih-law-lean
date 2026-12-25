#!/usr/bin/env python3
"""Writes norms.jsonl of the two FBiH laws of fbih_veterans_laws.py (MH-1609).

  python3 scripts/corpus/fbih_veterans_laws_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl. Run it again after a rebuild: it overwrites both files. Every
paragraph and list item has a norm of its own, so neither act needs a coverage.jsonl.
"""
import json
import re
from pathlib import Path

from fbih_veterans_laws import CONTROL, DEMOB

CORPUS = Path(__file__).resolve().parents[2] / "corpus" / "fbih"

DB = "demobilised veteran (demobilizirani branilac)"
DBU = "unemployed demobilised veteran (nezaposleni demobilizirani branilac)"
P2 = "person of čl. 2 (demobilised veteran)"
FAM = "member of the family of a demobilised veteran (čl. 3)"
WIDOW = "widow of a demobilised veteran (supruga umrlog demobiliziranog branioca)"
CHILD = "child of a demobilised veteran"
MIN = "Federal ministry for veterans (Federalno ministarstvo za pitanja boraca i invalida odbrambeno-oslobodilačkog rata)"
MINISTER = "Federal minister for veterans (federalni ministar)"
GOV = "Government of the Federation of BiH"
FIRST = "first-instance body (municipal service for the protection of veterans and invalids; općinska služba za boračko-invalidsku zaštitu)"
FIRST_S = "first-instance body for the supplement (city or municipal service for the protection of veterans and invalids)"
CANTONS = "cantons (cantonal regulations)"
MUNI = "municipalities (općine)"
BUDGET = "Federation of BiH (federal budget)"
NEN = "monthly existence allowance (novčana egzistencijalna naknada)"
BOR = "veterans' supplement (borački dodatak)"
F27 = "applies from 1. 1. 2027 (59/26 čl. 6)"
INCOME = "income limit: 50 % of the minimum pension paid in the Federation for December 2024, adjusted by all increases due (from 1. 1. 2027, 59/26; until then December of the previous year, 81/23)"
MEANS = "within the means (u skladu sa mogućnostima)"
VET = "Zakon o pravima branilaca i članova njihovih porodica (fbih/zakon-o-pravima-branilaca-i-clanova-njihovih-porodica)"
PENSION = "Zakon o penzijskom i invalidskom osiguranju Federacije BiH (fbih/zakon-o-penzijskom-i-invalidskom-osiguranju)"
EARLY = "Zakon o prijevremenom povoljnijem penzionisanju branilaca odbrambeno-oslobodilačkog rata (41/13, fbih/zakon-o-prijevremenom-povoljnijem-penzionisanju-branilaca-odbrambeno-oslobodilackog-rata)"
INST = "Institute for Medical Assessment of Health (Institut za medicinsko vještačenje zdravstvenog stanja)"
PIO = "Federal pension institute (Federalni zavod PIO/MIO)"
TEAM = "revision team for control (revizorski tim za kontrolu)"
COORD = "Revision team for coordination (Revizorski tim za koordinaciju)"
GROUPS = "groups and independent officers for records of military duty (grupe i samostalni izvršioci)"
BEN = "beneficiary (korisnik prava)"


class Norms:
    def __init__(self, slug):
        self.slug, self.out, self.count = slug, [], {}
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (CORPUS / slug / "articles.jsonl").open(encoding="utf8"))}

    def provision(self, article):
        name, st, item = re.fullmatch(r"(čl\. \d+[a-z]?)(?: st\. (\d+))?(?: tač\. ([a-z]))?", article).groups()
        paragraphs = self.text[name]
        text = next(p for p in paragraphs if p.startswith(f"({st})")) if st else paragraphs[0] if name == "čl. 3" else "\n".join(paragraphs)
        return next(x for x in text.split("\n") if x.startswith(f"{item}) ")) if item else text

    def add(self, article, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        article = re.sub(r"^(\d+[a-z]?)(?:-(\d+))?(?:-t([a-z]))?$", lambda m: f"čl. {m[1]}" + (f" st. {m[2]}" if m[2] else "") + (f" tač. {m[3]}" if m[3] else ""), article)
        base = article.replace("čl. ", "cl-").replace(" st. ", "-").replace(" tač. ", "-t")
        self.count[base] = self.count.get(base, 0) + 1
        ident = f"fbih/{self.slug}#{base}" + (f".{self.count[base]}" if self.count[base] > 1 else "")
        self.out.append({"id": ident, "article": article, "modality": modality, "addressee": addressee, "action": action,
                         "conditions": [conditions] if isinstance(conditions, str) else list(conditions), "values": values or {},
                         "refs": [refs] if isinstance(refs, str) else list(refs), "quote": quote or self.provision(article)})

    def write(self):
        (CORPUS / self.slug / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in self.out), encoding="utf8")
        print(self.slug, len(self.out), "norms")


def demobilised(n):
    a = n.add
    OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"
    a("1", DE, "this Law", "governs the rights of demobilised veterans and members of their families, and the conditions and procedure for them")
    a("2-1", DE, DB, "a member of the Army of the Republic of BiH, the Croatian Defence Council or the police of the competent interior body (Oružane snage) who took part in preparing the defence or in the defence of BiH",
      ["at least one year", "in the period 18. 9. 1991 to 22. 4. 1996", "no circumstances of čl. 36 of the law on the rights of veterans"], {"period_from": "1991-09-18", "period_to": "1996-04-22", "service_years_min": 1}, f"{VET} čl. 36")
    a("2-2", DE, "demobilised veteran volunteer (demobilizirani branilac dobrovoljac)", "also a person who as a minor voluntarily joined the armed forces in the period of st. 1", refs="čl. 2 st. 1")
    a("3", DE, FAM, "parents, spouse and children who live in a common household with the demobilised veteran", "the age limit of 25 was deleted by 29/22 čl. 1")
    a("3-2", DE, CHILD, "a child born in or out of marriage, an adopted child or a stepchild of the demobilised veteran")
    rights = {"a": ("health care", ["čl. 5", "čl. 6", "čl. 7"]),
              "b": ("treatment abroad, spa and climatic treatment and rehabilitation in specialised institutions, one-off money help for treatment, priority in health institutions, travel costs for treatment in another canton, free treatment of PTSD", ["čl. 8", "čl. 9", "čl. 10", "čl. 11", "čl. 12", "čl. 13"]),
              "c": ("more favourable conditions for employment and priority in employment", ["čl. 14", "čl. 15"]), "d": ("help in case of death", ["čl. 16", "čl. 17"]),
              "e": (f"the {NEN}", ["čl. 18", "čl. 19"]), "f": ("early retirement on more favourable terms", "čl. 30"), "g": ("longer annual leave for taking part in the armed forces", "čl. 31"),
              "h": ("housing", ["čl. 32", "čl. 33", "čl. 34"]), "i": ("a subsidy of the fee for the advantage of a site (naknada za pogodnost)", ["čl. 35", "čl. 36"]),
              "j": ("a subsidy of the fee for allotted city building land and of the fee for its development", "čl. 37"), "k": ("funds for sustainable return", ["čl. 39", "čl. 41"]),
              "l": ("a free connection to infrastructure networks (water, electricity, gas)", "čl. 42"), "m": ("priority in homes for pensioners and gerontological centres", "čl. 43"),
              "n": ("more favourable conditions of schooling", ["čl. 44", "čl. 45", "čl. 46", "čl. 47"]), "o": ("an identification card of a demobilised veteran", "čl. 48"),
              "p": ("free legal aid", "čl. 50"), "r": (f"the {BOR}", ["čl. 50a", "čl. 50b"])}
    for item, (what, refs) in rights.items():
        a(f"4-t{item}", PE, "demobilised veterans and members of their families", f"can have the right to {what}", ["under the conditions of this Law", *([F27] if item == "r" else [])], refs=refs)
    HEALTH = "Zakon o zdravstvenom osiguranju (30/97, 7/02, 70/08, 48/11 and 36/18, as cited)"
    a("5-1", PE, DBU, "gain the status of an insured person under the law on health insurance", refs=HEALTH)
    a("5-2", OB, "cantonal bodies for the protection of veterans and invalids", "pay the contributions for the person of st. 1", "base and rate as the law on health insurance sets", refs=["čl. 5 st. 1", HEALTH])
    a("6", PE, "unemployed demobilised veteran who returned to Republika Srpska or the Brčko District", "have health care", "under the decision of the Government of the Federation on hospital care for returnees (84/14, 36/15) and the agreement on health care outside the entity or District of insurance (41/01, 7/02, 14/17)")
    a("7", PE, DBU, "be exempt from the personal share in the costs of health care and of orthopaedic aids", "cannot use the right on another ground")
    a("8-1", PE, P2, "be paid the costs of treatment abroad and of travel to it and back", ["an illness that cannot be treated in BiH", "under the rulebook on sending insured persons abroad for treatment (93/13)"])
    a("8-2", CO, "competent medical council (konzilijarna ljekarska komisija)", "issue the certificate that the illness cannot be treated in BiH and propose the treatment", "on medical documentation", refs="čl. 8 st. 1")
    a("9-1", CO, "competent specialist physician", "issue the recommendation for spa and climatic treatment and rehabilitation in specialised institutions", "on the claim of a person of čl. 2", refs="čl. 2")
    a("9-1", CO, "medical commission appointed by the cantonal body for the protection of veterans and invalids", "decide on the treatment of st. 1", "on the recommendation of the specialist")
    a("9-2", CO, "cantonal body for the protection of veterans and invalids", "carry out the right of st. 1", refs="čl. 9 st. 1")
    a("10-1", PE, DB, "have a one-off money help for the costs of treatment")
    a("10-2", OB, "Federation, cantons, cities and municipalities (budgets)", "secure the funds for the help of st. 1", MEANS, refs="čl. 10 st. 1")
    a("10-3", OB, f"{MINISTER}; competent bodies of cantons, cities and municipalities", "adopt rules on carrying out the right to the one-off help", "within 30 days of the entry into force of the Law", {"deadline_days": 30}, "čl. 10 st. 1")
    a("11-1", PE, P2, "have priority in health services in health institutions, with every kind of diagnostics (CT, MR, laboratory tests)", refs="čl. 2")
    a("11-2", OB, "competent health institutions", "display in a visible place the notice that persons of čl. 2 have priority", "within 30 days of the entry into force of the Law", {"deadline_days": 30}, ["čl. 2", "čl. 11 st. 1"])
    a("12-1", PE, DBU, "be paid the travel costs of treatment in another canton, at the price of a return bus ticket", "by a decision of the municipal service, or the department, for veterans of the place of residence")
    a("12-1", CO, "municipal service for the protection of veterans and invalids, or the department (Odjeljenje), of the veteran's place of residence", "decide on the travel costs")
    a("12-2", OB, "municipality of the veteran's place of residence (budget)", "secure the funds for the travel costs", MEANS, refs="čl. 12 st. 1")
    a("12-3", OB, "health institutions and cantonal health insurance institutes (not named in the provision)", "carry out the treatment in another canton under the agreement on health care outside the area of the insured person's cantonal institute (41/01, 7/02, 14/17)", refs="čl. 2")
    a("13", PE, P2, "have free medicines for the treatment of PTSD", ["diagnosed with PTSD", "under the regulations on health insurance"], refs="čl. 2")
    a("14-1", PE, "unemployed demobilised veteran or member of the family (čl. 2 and 3)", "have priority in employment", refs=["čl. 2", "čl. 3"])
    a("14-2", OB, "federal, cantonal and city bodies, municipal services, public institutions and public companies founded by the Federation, a canton, a city or a municipality", "secure priority for persons of čl. 2 when employing", "under equal conditions (čl. 14 st. 4)", refs=["čl. 2", "čl. 14 st. 4"])
    a("14-3", OB, "companies and public companies in which the Federation has a majority share", "secure priority for persons of čl. 2 when employing", refs="čl. 14 st. 2")
    a("14-4", OB, "employers of st. 2 and 3", "align their acts and adopt a rule on the priority, so that persons of čl. 2 have priority under equal conditions (pod jednakim uslovima)", "within 60 days of the entry into force of the Law", {"deadline_days": 60}, ["čl. 14 st. 2", "čl. 14 st. 3", "čl. 2"])
    a("15-1", OB, "Federal employment institute and cantonal employment services", "set in their programmes of active employment policy measures with special funds for employing, self-employing, training and retraining persons of čl. 2", "persons registered as unemployed in the Federation", refs="čl. 2")
    a("15-2", OB, "Federal employment institute and cantonal employment services", "secure additional benefits for veterans who joined as minors", "when drawing up the programme of st. 1", refs=["čl. 2 st. 2", "čl. 15 st. 1"])
    a("15-3", PE, P2, "have priority in funds for investments in farms and crafts", "registered as an individual farmer or with a registered craft", refs="čl. 2")
    FUN = "the costs of the burial (dženaza/sahrana)"
    a("16-1", PE, "family members who lived with the deceased demobilised veteran in a common household until the death", f"be paid {FUN} at the average net pay in the Federation of the previous year", "cannot have the right under another regulation", {"average_net_salaries": 1}, "čl. 2")
    a("16-2", PE, "person who paid for the burial of a demobilised veteran", f"be paid {FUN} at the amount of st. 1", "the deceased has no living family members of čl. 3", {"average_net_salaries": 1}, ["čl. 16 st. 1", "čl. 3"])
    a("16-3", OB, BUDGET, "secure the funds of st. 1", MEANS, refs="čl. 16 st. 1")
    a("17-1", OB, "applicant for the help of čl. 16", "file the claim with the Federal ministry for veterans", "since 29/22; before, with the body of the last residence", refs="čl. 16")
    a("17-2", OB, MIN, "adopt a regulation on the way of using the right of čl. 16", "within 90 days of the entry into force of the Law", {"deadline_days": 90}, "čl. 16")
    a("18", DE, NEN, "a monthly money allowance to demobilised veterans, awarded under the conditions, in the manner and at the amount of this Law")
    base = {"service_months_min": 12, "income_percent_of_minimum_pension": 50}
    res = "residence in the territory of BiH"
    a("19-1", PE, DB, f"have the {NEN}", ["65 years of age or more", "at least 12 months in the armed forces", res, "monthly income under the limit", INCOME], {**base, "age_min": 65})
    a("19-2", PE, DB, f"have the {NEN}", ["57 years of age or more", "at least 12 months in the armed forces", "registered as unemployed for at least one year before the claim", res, "monthly income under the limit", INCOME], {**base, "age_min": 57, "unemployed_years_min": 1})
    a("19-3", PE, "demobilised veteran who returned to Republika Srpska or the Brčko District", f"have the {NEN}", ["whatever the age", "at least 12 months in the armed forces", "monthly income not over the limit", INCOME], base)
    a("19-4", PE, "widow of a demobilised veteran who returned to Republika Srpska or the Brčko District", f"have the {NEN}", ["whatever the age", "the deceased had at least 12 months in the armed forces", "monthly income not over the limit", INCOME], base)
    a("19-5", PE, WIDOW, f"have the {NEN}", ["57 years of age or more on the day of the claim", "the deceased had at least 12 months in the armed forces", "monthly income not over the limit", INCOME], {**base, "age_min": 57})
    a("19-6", OB, CANTONS, f"regulate the conditions, manner and procedure for the allowance of widows of demobilised veterans aged up to 57", values={"age_max": 57})
    a("19-7", PR, "person who meets the conditions of st. 1 to 5 on several grounds", "use the allowance on more than one ground, which they choose", refs=["čl. 19 st. 1", "čl. 19 st. 2", "čl. 19 st. 3", "čl. 19 st. 4", "čl. 19 st. 5"])
    a("20", OB, CANTONS, f"regulate the conditions, manner and procedure for the {NEN} of demobilised veterans not covered by čl. 19", refs="čl. 19")
    a("21-1", OB, "person of čl. 19", "prove that they have no other income over the limit", INCOME, {"income_percent_of_minimum_pension": 50}, "čl. 19")
    a("21-2", DE, "income in the sense of st. 1", "does not include the allowance for care and help of another person under the law on the basics of social protection", refs=["čl. 21 st. 1", "Zakon o osnovama socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom (36/99 to 40/18, as cited)"])
    a("21-3", OB, MIN, f"adopt a regulation on the manner, conditions and documents for the {NEN}", "the text cites the right 'iz člana 18.'", refs="čl. 18")
    a("22-1", PE, "person of čl. 19", f"have the {NEN} of 5 KM for each month in the armed forces", "adjusted under st. 3 and 4 by the Government's decisions", {"amount_km_per_month_of_service": 5}, ["čl. 19", "čl. 22 st. 3"])
    a("22-2", DE, f"amount of the {NEN}", "can also be lower, by a coefficient for reckoning", refs=["čl. 27 st. 2", "čl. 27 st. 3"])
    a("22-3", OB, GOV, "adjust the set amount of the allowance as pensions are adjusted by the regulation on pension and disability insurance", "from 1. 7. 2024 (60/24)", refs=["čl. 22 st. 1", "čl. 22 st. 4", PENSION])
    a("22-4", CO, GOV, "decide on the adjustment of the allowance, from 1. 7. 2024", values={"from": "2024-07-01"})
    a("22-5", PR, GOV, "lower the last amount of the allowance set under st. 3", refs="čl. 22 st. 3")
    a("23-1", CO, FIRST, f"decide in first instance on the {NEN}", "the service, or the department (Odjeljenje), of the applicant's place of residence")
    a("23-2", CO, FIRST, f"decide in first instance on the {NEN} of a person resident in Republika Srpska or the Brčko District", "the service in the Federation nearest to the residence, with regard to the territory and traffic")
    a("24", DE, NEN, "is due from the first day of the month after the claim is filed", "the conditions are met")
    a("25-1", PE, "party to the first-instance procedure", f"appeal against the first-instance decision on the {NEN}")
    a("25-2", OB, "party to the first-instance procedure", "file the appeal within 15 days of delivery of the decision", values={"deadline_days": 15, "deadline_from": "delivery of the decision"})
    a("25-3", CO, MIN, "decide the appeal", "for persons of čl. 19", refs="čl. 19")
    a("25-4", PE, "party", "start an administrative dispute before the competent court against the decision on the appeal")
    a("25-5", OB, MIN, "carry out the revision of the first-instance decision", quote="Prvostepeno rješenje podliježe reviziji. Reviziju obavlja Federalno ministarstvo.")
    a("25-5", DE, "revision", "delays the execution of the decision", quote="Revizija odlaže izvršenje rješenja.")
    a("25-5", CO, MIN, "in the revision consent to the first-instance decision, or annul it, or repeal it, or itself decide the matter otherwise", quote="U toku revizije Federalno ministarstvo može dati saglasnost na prvostepeno rješenje ili ga poništiti ili ukinuti ili samo drugačije riješiti upravnu stvar.")
    a("26-1-ta", DE, NEN, "ends by the death of the beneficiary")
    a("26-1-tb", DE, NEN, "ends by employment, a pension, registering an independent activity, a monthly benefit under federal, cantonal or municipal regulations, or income from letting real estate", ["the monthly income from it is over the limit", INCOME], {"income_percent_of_minimum_pension": 50})
    a("26-2", PR, BEN, f"transfer the {NEN} to another person")
    a("26-3", OB, BEN, "report every change that affects the end of the right to the first-instance body", "within 15 days of the change", {"deadline_days": 15, "deadline_from": "the change"})
    a("26-4", OB, FIRST, "decide of its own motion on the end of the right", "on the beneficiary's report or on learning of the reasons otherwise")
    a("27-1", OB, BUDGET, f"secure the funds for the {NEN} of persons of čl. 19", "the fixed yearly sum of 50.000.000,00 KM was deleted by 81/23 čl. 5", refs="čl. 19")
    a("27-2", OB, GOV, "apply the coefficient for reckoning", "the allowance of čl. 22 times the number of beneficiaries asks for more than the sum of st. 1", refs=["čl. 22", "čl. 27 st. 1"])
    a("27-3", OB, GOV, "set each quarter, after the budget is adopted, the coefficient and the amount of the allowance by the number of beneficiaries, so that the yearly need does not pass the sum planned in the federal budget for that year and purpose", values={"interval_months": 3})
    a("27-4", OB, FIRST, "keep the complete record of beneficiaries of rights under this Law")
    a("27-4", OB, MIN, "keep the record of payments and report on it to the Government each quarter", values={"interval_months": 3})
    a("28-1", OB, "person paid a money benefit under this Law without having the right", "return the amount received")
    a("28-2", OB, "body that conducted the procedure and made the error", "make good the wrongly paid funds and pay the amount to the account of the federal budget")
    a("29", CO, MIN, f"carry out inspection and control of the use of the funds for the {NEN}")
    a("30", PE, DB, "have early retirement on more favourable terms", "under the law on the early retirement of veterans and the law on pension and disability insurance (13/18)", refs=[EARLY, PENSION])
    a("31-1", PE, "demobilised veteran in employment", "have longer annual leave for taking part in the armed forces")
    for item, months, days, vals in (("a", "12 to 18 months", 1, {"service_months_min": 12, "service_months_max": 18}), ("b", "18 to 30 months", 2, {"service_months_min": 18, "service_months_max": 30}), ("c", "more than 30 months", 3, {"service_months_over": 30})):
        a(f"31-2-t{item}", DE, "increase of annual leave of st. 1", f"is {days} day" + ("s" if days > 1 else ""), f"part in the war of {months}" + ("; the text gives 18 months in items a) and b)" if item != "c" else ""), {**vals, "extra_leave_days": days}, "čl. 31 st. 1")
    a("31-3", OB, "every employer", "set in its rulebook or statute the manner, conditions and procedure for the longer leave", "within 90 days of the entry into force of the Law", {"deadline_days": 90}, "čl. 31 st. 1")
    a("31-4", PR, "every employer", "let the increase take the annual leave over the prescribed maximum")
    a("32-1", PE, DB, "have help in solving the housing question", ["owns no flat or house and uses no flat with a tenancy right", "under cantonal regulations and the canton's funds for the purpose"])
    a("32-2", OB, "canton (budget)", "secure the funds of st. 1", MEANS, refs="čl. 32 st. 1")
    a("32-3", OB, "canton of the last stay before the return, or the canton nearest to the returnee's residence (budget)", "secure the funds of st. 1 for a demobilised veteran settled in Republika Srpska", MEANS, refs="čl. 32 st. 1")
    a("33-1", PE, DB, "have credit for repairing family houses and flats, building new ones or buying a house or flat")
    a("33-2", OB, "Foundation for help in solving the housing of the veteran population (Fondacija)", "secure the funds of st. 1", refs="čl. 33 st. 1")
    a("34", OB, "governments of the cantons", "adopt a regulation on the criteria, kind, purpose, amount, procedure and conditions of funds for housing", "within 90 days of the entry into force of the Law", {"deadline_days": 90})
    a("35-1", PE, P2, "have the fee for the advantage of the site subsidised for building a family house for own needs of up to 200 m2 net", "solves the housing question for the first time", {"area_m2_max": 200}, "čl. 2")
    a("35-2", PE, P2, "have the subsidy of st. 1 also for extensions, added floors, converting roofs, attics and common rooms, and reconstruction that adds up to 100 m2 net", values={"area_m2_max": 100}, refs="čl. 35 st. 1")
    a("36", PE, P2, "have the fees for the advantage of the site and for developing building land subsidised for business premises of up to 100 m2 net", "in one case only", {"area_m2_max": 100, "count_max": 1}, "čl. 2")
    a("37", PE, P2, "have the fees for allotted building land and for its development subsidised for an individual house for own needs of up to 400 m2", "solves the housing question for the first time", {"area_m2_max": 400}, "čl. 2")
    a("38", OB, MUNI, "regulate the conditions, manner and procedure for the rights of čl. 35, 36 and 37", "within 60 days of the entry into force of the Law", {"deadline_days": 60}, ["čl. 35", "čl. 36", "čl. 37"])
    a("39", PE, P2, "have priority in funds for sustainable return", "returned to the place of residence or stay before the start of the aggression", refs="čl. 2")
    a("40", PR, "person who solved the housing question outside the pre-war place of residence", "have the rights of čl. 32 to 39", refs=["čl. 32", "čl. 33", "čl. 34", "čl. 35", "čl. 36", "čl. 37", "čl. 38", "čl. 39"])
    a("41", OB, "cantons (budgets) and the Federal ministry of displaced persons and refugees", "secure the funds for the right of čl. 39", MEANS, refs="čl. 39", quote="Sredstva za ostvarivanje prava iz člana 39. će se obezbijediti sredstvima kantonalnih budžeta i sredstvima Federalnog ministarstva raseljenih osoba i izbjeglica predviđenih u budžetu Federacije u skladu sa mogućnostima")
    a("41", OB, "cantons and the Federal ministry of displaced persons and refugees", "regulate by a special regulation the kind and amount of the funds, the criteria, manner, procedure and conditions of the award", refs="čl. 39", quote="koji su dužni da posebnim propisom urede vrstu i visinu ovih sredstava, kriterije za korištenje prava, način realizacije, postupak i uvjete pod kojima se sredstva za održivi povratak dodjeljuju, kao i ostala pitanja od značaja za ostvarivanje prava.")
    NET = ["solves the housing question for the first time", "the dwelling has the consent for the connection from the authorised body or legal person"]
    a("42-1", PE, P2, "be exempt from paying the connection to infrastructure networks (water, electricity, gas)", NET, refs="čl. 2")
    a("42-2", PE, P2, "connect the dwelling free of charge to the water and sewerage network, the gas network and, with a single-phase connection and a cable of up to 50 m, the electricity network", NET, {"cable_m_max": 50}, "čl. 42 st. 1")
    a("42-3", OB, "canton (budget)", "bear the costs of the rights of st. 1 and 2", refs=["čl. 42 st. 1", "čl. 42 st. 2"])
    a("43-1", PE, DB, "have priority in every public institution for the old and infirm founded by the Federation, a canton, a city or a municipality", "has no family members bound to support them under the Family law of the Federation", refs="Porodični zakon Federacije BiH")
    a("43-2", PE, P2, "have the costs of a home for pensioners or a gerontological centre subsidised by up to 50 %", values={"subsidy_percent_max": 50}, refs="čl. 2")
    a("43-3", OB, BUDGET, "secure the funds for the subsidy", MEANS, refs="čl. 43 st. 2")
    a("44", PE, CHILD, "have priority in enrolment in public secondary schools and higher education institutions", "reached the minimum of points or passed the entrance examination")
    a("45-1", PE, "child of an unemployed demobilised veteran without means of support", "have free textbooks during compulsory primary schooling", "lack of means by the data of the centre for social work")
    a("45-2", OB, "Federal ministry of education and science (federal budget)", "secure the funds of st. 1", MEANS, refs="čl. 45 st. 1")
    a("46-1", PE, "child of an unemployed demobilised veteran without means of support", "have the costs of enrolment in a new school or study year co-financed by up to 50 %", ["regular studies at a public higher education institution", "lack of means by the data of the centre for social work"], {"subsidy_percent_max": 50})
    a("46-2", DE, "right to co-financed enrolment", "belongs only to regular students of the first cycle leading to an undergraduate degree and of integrated programmes of the first and second cycle", refs="čl. 46 st. 1")
    a("46-3", OB, "Federal ministry of education and science (federal budget)", "secure the funds of st. 1", MEANS, refs="čl. 46 st. 1")
    a("47", PE, CHILD, "have priority in scholarships and in pupils' and students' homes", "by the criteria of cantonal regulations")
    a("48-1", PE, "demobilised veteran or member of the family (čl. 2 and 3)", "be issued an identification card of a demobilised veteran by the Federal ministry for veterans", refs=["čl. 2", "čl. 3"])
    a("48-2", OB, "demobilised veteran or member of the family (čl. 2 and 3)", "prove the status by the identification card when using rights of this Law", "until the card is issued, a certificate is enough (st. 4)", refs=["čl. 2", "čl. 3", "čl. 48 st. 4"])
    a("48-3", OB, MIN, "issue the card on the data of the Single register (Jedinstveni registar)")
    a("48-4", PE, "demobilised veteran or member of the family (čl. 2 and 3)", "prove the status by a certificate of membership of the armed forces from the competent group or independent officer for records of military duty", "until the card is issued", refs=["čl. 2", "čl. 3"])
    a("49", OB, MIN, "adopt a regulation on the conditions, manner and procedure of issuing the identification card", "within 60 days (the text names no start)", {"deadline_days": 60}, "čl. 48")
    a("50", PE, DBU, "have free legal aid from the competent services of cantons, municipalities and cities", ["when using rights of this Law", "under the regulations of that field"])
    a("50a", DE, BOR, "a monthly money allowance to demobilised veterans and to members of the family of a killed or deceased veteran who are beneficiaries under the law on the rights of veterans", F27, refs=VET)
    a("50b-1", PE, DB, f"have the {BOR}", [F27, "took part in the defence of BiH from 8. 4. 1992 to 23. 12. 1995", "at least one year"], {"period_from": "1992-04-08", "period_to": "1995-12-23", "service_years_min": 1})
    a("50b-1", PE, "member of the family of a killed or deceased veteran who is a beneficiary under the law on the rights of veterans", f"have the {BOR}", [F27, "whatever the veteran's time in the armed forces"], refs=VET)
    a("50b-2", DE, f"amount of the {BOR} for families of a killed or deceased veteran", "is reckoned for the period 8. 4. 1992 to 23. 12. 1995", F27, {"period_from": "1992-04-08", "period_to": "1995-12-23"})
    a("50b-3", OB, MIN, f"adopt a regulation on the manner, conditions and documents for the {BOR}", ["within 60 days of the entry into force of the Law", F27], {"deadline_days": 60}, "čl. 50a")
    a("50c-1", PE, "person of čl. 50b", f"have the {BOR} of 1,50 KM for each month of taking part in the defence of BiH", F27, {"amount_km_per_month_of_service": 1.5}, "čl. 50b")
    a("50c-2", CO, GOV, f"adjust the monthly amount of the {BOR} by a decision", F27)
    a("50d-1", CO, FIRST_S, f"decide in first instance on the {BOR}", ["the service of the applicant's place of residence", F27])
    a("50d-2", CO, FIRST_S, "decide in first instance on the claim of a demobilised veteran resident in Republika Srpska", ["the service in the Federation nearest to the residence, with regard to the territory and traffic", F27], refs="čl. 50b st. 1")
    a("50d-3", CO, "service for the protection of veterans and invalids of the Brčko District", f"decide on the {BOR} of persons resident in the Brčko District", F27, refs="čl. 50b st. 1")
    a("50e", DE, BOR, "is due from the first day of the month after the claim is filed", ["the conditions are met", F27])
    a("50f-1", PE, "party to the first-instance procedure", f"appeal against the first-instance decision on the {BOR}", F27)
    a("50f-2", OB, "party to the first-instance procedure", "file the appeal within 15 days of delivery of the decision", F27, {"deadline_days": 15, "deadline_from": "delivery of the decision"})
    a("50f-3", CO, MIN, "decide the appeal", F27)
    a("50f-4", PE, "party", "start an administrative dispute before the competent court against the decision on the appeal", F27)
    a("50f-5", OB, MIN, "carry out the revision of the first-instance decision, which delays its execution", F27)
    a("50f-6", CO, MIN, "in the revision consent to the first-instance decision, or annul or repeal it and itself decide the matter otherwise", F27)
    a("50g-1", DE, BOR, "ends by the death of the beneficiary", F27)
    a("50g-2", PR, BEN, f"transfer the {BOR} to another person", F27)
    a("50g-3", OB, "member of the closer family of the beneficiary", "report a change that affects the end of the right to the first-instance body", ["within 15 days of the change", F27], {"deadline_days": 15, "deadline_from": "the change"})
    a("50g-4", OB, FIRST_S, "decide of its own motion on the end of the right, from the last day of the month in which the reason arose", ["on a report or on learning of the reason otherwise", F27])
    a("50h-1", OB, BUDGET, f"secure the funds for the {BOR}", F27, refs="čl. 50b")
    a("50h-2", OB, FIRST_S, f"keep the complete record of beneficiaries of the {BOR}", F27, refs="čl. 50a")
    a("50h-3", OB, MIN, "keep the record of payments and report on it to the Government each quarter", F27, {"interval_months": 3})
    a("50i-1", OB, "person paid a money benefit under this Law without having the right", "return the amount received", F27)
    a("50i-2", OB, "heirs or legal successors of the person of st. 1", f"return the {BOR} paid without ground", ["the person of st. 1 died", F27], refs="čl. 50i st. 1")
    a("50i-3", OB, "body that conducted the procedure and made the error", "make good the wrongly paid funds and return the amount to the federal budget", F27)
    a("50j", CO, MIN, f"carry out inspection and control of the use of the funds for the {BOR}", F27)
    a("51-1", OB, MIN, "publish the Single register of veterans and beneficiaries of rights on its website", "after the register is set up, at the latest within 60 days of the entry into force of the Law", {"deadline_days": 60})
    a("51-2", OB, MIN, "make the Single register of veterans publicly accessible in electronic form, with membership of the ministry of defence, special-purpose industry, civil protection and logistic bases, and of war units by their numbers", "within 6 months", {"deadline_months": 6})
    fine = {"fine_max_km": 50000, "fine_responsible_person_km": 20000}
    note = "fines printed '50.000.00 KM' and '20.000.00 KM'"
    who = "legal person; responsible person in an administrative body, institution, public company or other legal person"
    a("52-1-ta", PR, who, "deny or limit a beneficiary's rights contrary to this Law", ["fine up to 50.000 KM for the legal person and of 20.000 KM for the responsible person", note], fine)
    a("52-1-tb", PR, who, "let a person use rights that do not belong to them, or not to that extent", ["fine up to 50.000 KM for the legal person and of 20.000 KM for the responsible person", note], fine)
    a("52-1-tc", PR, who, "refuse insight into the administrative decisions or fail to deliver data, files and notices asked for by the competent ministry or inspection", ["fine up to 50.000 KM for the legal person and of 20.000 KM for the responsible person", note], fine)
    a("52-2", PR, "demobilised veteran or member of the family (čl. 2 and 3)", "gain a right that does not belong to them by a false document, false testimony or in another forbidden way, or fail to report a change (čl. 26 st. 3)", "fine of 5.000 to 10.000 KM", {"fine_min_km": 5000, "fine_max_km": 10000}, ["čl. 2", "čl. 3", "čl. 26 st. 3"])
    a("53", OB, "bodies conducting procedures under this Law", "apply the Law on administrative procedure", "this Law does not provide otherwise", refs="Zakon o upravnom postupku (fbih/zakon-o-upravnom-postupku)")
    a("54", CO, "federal and cantonal inspections", "supervise the application of this Law, each within its competence")
    a("55", DE, "this Law", "enters into force on the eighth day after publication and applies from 1. 7. 2019, a day before its publication (31. 7. 2019)", values={"applies_from": "2019-07-01"})


def control(n):
    a = n.add
    OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"
    REV = "revision (revizija)"
    laws = {"a": f"the law on the rights of veterans (33/04, 56/05, 70/07): {VET}", "b": "the law on the special rights of holders of war honours (70/05, 61/06; fbih/zakon-o-posebnim-pravima-dobitnika-ratnih-priznanja-i-odlikovanja-i-clanova-njihovih-porodica)",
            "c": "the earlier law on demobilised veterans (61/06, 27/08, 32/08; ended by a law in 9/10)", "d": "the law on the early retirement of veterans (41/13; since 103/21, in place of three decrees on pensions of military insured persons)"}
    for item, text in laws.items():
        a(f"1-t{item}", DE, "this Law", f"governs the conditions, manner and procedure of the control of legality (revizija) of rights used under {text}", refs=VET if item == "a" else EARLY if item == "d" else ())
    a("2-1", DE, REV, "a re-examination of every certificate of membership and of the circumstances of a wound, injury, illness or its worsening, death or disappearance on which rights rest, and of the documents behind it")
    a("2-2", DE, REV, "includes checking and comparing the military records of the units held by the Federal ministry with the archives of the Army of RBiH, the HVO and the Ministry of the Interior, and with the certificates of unpaid military pay")
    a("2-2", CO, "revision team (revizorski tim)", "establish the authenticity of the data in each case", "the data of the Federal ministry and of the archives differ (corrected by 11/10: 'autentičnost' for 'nadležnost')", quote="Ukoliko se utvrdi razlika između podataka kojima raspolaže Federalno ministarstvo sa podacima arhiva, autentičnost podataka utvrdit će revizorski tim u svakoj konkretnoj situaciji.")
    a("2-3", OB, "revision team (not named in the provision)", "carry out an additional check of how the right was established", ["within 30 days", "original certificates are found missing, above all where no certificates of unpaid military pay exist"], {"deadline_days": 30})
    a("2-4", DE, REV, "includes re-examining the validity of medical documentation and the percentage of military disability in every case")
    a("2-5", DE, REV, "includes the revision of every decision recognising the personal invalidity benefit, care allowance, orthopaedic allowance, family benefit, increased family benefit, monthly supplement for war honours and pensions on more favourable terms", refs="čl. 7 st. 1")
    a("2-6", DE, REV, "includes beneficiaries of rights gained by 6. 4. 1992", values={"acquired_by": "1992-04-06"})
    a("3", DE, "revision of certificates (revizija uvjerenja)", "covers checking the issued certificates of beneficiaries of the armed forces (Army of RBiH, HVO and MUP)")
    a("4-1-ta", OB, INST, "check the medical documentation of treatment that served to set the percentage of military disability, the orthopaedic allowance and the care allowance", "after the revision of certificates of čl. 3 (the body follows from čl. 6 st. 7)", refs=["čl. 3", "čl. 6 st. 7"])
    a("4-1-tb", OB, INST, "check the percentage of military disability and the degrees of the orthopaedic and care allowances by the rulebooks in force (41/04)", "after the revision of certificates of čl. 3 (the body follows from čl. 6 st. 7)",
      refs=["čl. 3", "čl. 6 st. 7", "fbih/pravilnik-o-utvrdjivanju-procenta-vojnog-invaliditeta", "fbih/pravilnik-o-ortopedskom-dodatku-vojnih-invalida", "fbih/pravilnik-o-dodatku-za-njegu-i-pomoc-od-strane-drugog-lica-vojnih-invalida"])
    a("4-2", OB, MIN, "carry out the revision of decisions on the family benefit", "after the revision of certificates of čl. 3", refs="čl. 3")
    a("5-1", DE, "original medical documentation (izvorna medicinska dokumentacija)", "documentation of treatment issued under čl. 43 and 45 of the law on the rights of veterans", refs=[f"{VET} čl. 43", "čl. 45 of that law"])
    a("5-2", OB, "bodies conducting the revision", "establish that a wound was received on military duty only by written evidence and original medical documentation of treatment", "the ban on statements as written evidence was deleted by 103/21 čl. 3")
    a("5-3", OB, "bodies conducting the revision", "establish psychosomatic damage or disorders in the manner and periods of čl. 9 and 45 of the law on the rights of veterans", refs=[f"{VET} čl. 9", "čl. 45 of that law"])
    a("6-1", CO, f"{TEAM}; {COORD}", "carry out the revision of certificates")
    a("6-2", OB, MINISTER, "appoint the revision teams for control", ["on the joint proposal of the cantonal minister or director for veterans and the proposal of the coordination of veterans' associations", "with representatives of beneficiaries, and in parity of the Army of RBiH and the HVO", "within 15 days of the entry into force"], {"deadline_days": 15})
    a("6-3", OB, TEAM, "check by direct insight every certificate of status, death, circumstances and manner of suffering of members of the armed forces", "on the original military documents of the units held by the ministry, the groups and independent officers, and the archives")
    a("6-4", OB, TEAM, "order in its written report that a new certificate matching the records be issued", ["the certificates were not issued in line with the official records", "the new certificate within eight days of the revision"], {"deadline_days": 8, "deadline_from": "the revision"})
    a("6-5", OB, GROUPS, "issue new certificates on form FMB-2 and deliver them to the Federal ministry to stop the payment", "within eight days of receiving the minutes of the revision team", {"deadline_days": 8, "deadline_from": "receipt of the minutes"}, "čl. 6 st. 4")
    a("6-6", OB, MIN, "start the procedure at once of its own motion on the new certificate and decide under čl. 7 st. 2", refs=["čl. 6 st. 5", "čl. 7 st. 2"])
    ok = "the revision team finds that the certificate matches the official records"
    a("6-7", OB, GROUPS, "issue a new certificate on form FMB-1 and deliver it to the Federal ministry (personal benefit) or to the municipal services for veterans (family benefit)", ok, quote="U slučajevima da revizorski tim utvrdi da je uvjerenje izdato u skladu sa službenim evidencijama grupe i samostalni izvršioci izdat će novo uvjerenje na obrazcu FMB-1")
    a("6-7", OB, "municipal services for the protection of veterans and invalids", "deliver the file of the family benefit for revision", "at the request of the Federal ministry", quote="a koje su dužne na zahtjev Federalnog ministarstva spis dostaviti na reviziju")
    a("6-7", OB, MIN, "send the files of the personal benefit to the cantonal departments of the Institute for a finding and opinion", ok, quote="Federalno ministarstvo će predmete lične invalidnine dostaviti u kantonalna odjeljenja Instituta")
    a("6-8", OB, COORD, "deliver to the Federal ministry the reports that find breaches of the rules on pensions of čl. 1", "the text says 'Revizorski tim', without which one", refs="čl. 1", quote="Za korisnike prava na penzije ostvarene prema propisima iz člana 1. ovog Zakona izvještaje u kojima se konstatuju povrede propisa Revizorski tim će dostaviti Federalnom ministarstvu")
    a("6-8", OB, MIN, "issue new certificates on form FMB2 and deliver them to the Federal pension institute, to stop the payment and take its measures", "breaches found in rights to pensions of čl. 1", refs="čl. 1", quote="koje će izdati nova uvjerenja na obrazcu FMB2 i dostaviti ih Federalnom zavodu penzijsko-invalidskog osiguranja")
    a("6-9", OB, PIO, "inform the Federal ministry in writing of the measures taken", refs="čl. 6 st. 8")
    a("6-10", OB, "issuer of the certificate (Federal ministry by the sense of st. 8; not named)", "issue a new certificate on form FMB1 and deliver it to the Federal pension institute for the file", "in the cases of st. 8, the revision team finds the certificate matches the official records of the ministry", refs="čl. 6 st. 8")
    a("7-1", DE, "decisions recognising rights to the personal benefit, care and orthopaedic allowances, family and increased family benefit, supplement for war honours, basic insurance and pensions on more favourable terms", "are subject to revision under this Law", "'osnovno osiguranje' stayed here though 103/21 deleted it from čl. 2 st. 5")
    a("7-2", OB, MIN, "repeal the decision that recognised a right of st. 1, from the day the new certificate is issued", ["on the certificate of čl. 6 st. 5", "not pensions on more favourable terms"], refs=["čl. 6 st. 5", "čl. 7 st. 1"])
    a("7-2", OB, PIO, "repeal the decision on a pension on more favourable terms", "on the certificate of čl. 6 st. 5", refs="čl. 6 st. 5", quote="osim penzija pod povoljnijim uvjetima koje će ukinuti Federalni zavod PIO/MIO")
    a("7-3", OB, MIN, "repeal the decision from the day the new decision is made", ["in the cases of čl. 6 st. 7", "the commission of the Institute finds a lower or higher percentage of military disability, one under 20 %, or a lower or higher degree of the orthopaedic or care allowance"], {"disability_percent_under": 20}, "čl. 6 st. 7")
    a("7-4", OB, INST, "give its finding, assessment and opinion only on the existing medical documentation of the file and on an examination of the beneficiary")
    a("7-5", OB, "medical commission of the Institute", "send the beneficiary to a health institution for new specialist findings", "it finds them necessary")
    a("7-6", OB, MIN, "stop the payment of the benefit temporarily", "the beneficiary does not come to the examination within 30 days of the Institute's call", {"deadline_days": 30, "deadline_from": "the call"}, quote="Ukoliko se korisnik prava ne odazove na pregled po pozivu Instituta u roku od 30 dana od dana poziva, privremeno će mu se obustaviti isplata invalidnine.")
    a("7-6", OB, MIN, "decide that the right ends on the day this period expires", "the beneficiary does not come after a repeated call within 90 days of the first call", {"deadline_days": 90, "deadline_from": "the first call"}, quote="Ukoliko se ne odazove na pregled po ponovljenom pozivu u roku od 90 dana od dana prvog poziva, donijet će se rješenje o prestanku prava koje je do tada koristio sa danom isteka ovog roka.")
    a("7-7", PR, "medical commission of the Institute", "set in the revision a higher percentage than the decision revised", "the disability was assessed on a worsened illness under čl. 11 of the law on the rights of veterans", refs=f"{VET} čl. 11")
    a("7-8", OB, "body appointing the medical commissions of the Institute", "follow čl. 5 of the law founding the Institute on their national composition", refs="Zakon o osnivanju Instituta za medicinsko vještačenje zdravstvenog stanja (70/07, not in corpus/)", quote="Prilikom imenovanja ljekarskih komisija Instituta postupit će se prema odredbi člana 5. Zakona o osnivanju Instituta za medicinsko vještačenje zdravstvenog stanja u pogledu nacionalnog sastava ljekarskih komisija.")
    a("7-8", PE, "authorised representatives of veterans' associations", "be present at the work of the medical commissions", quote="Prilikom rada ljekarskih komisija mogu prisustvovati ovlašteni predstavnici udruženja branilačke populacije.")
    a("7-9", PR, BEN, "appeal against the decisions of the Federal ministry in the revision", quote="Protiv rješenja Federalnog ministarstva donesenih u postupku revizije ne može se izjaviti žalba")
    a("7-9", PE, BEN, "start an administrative dispute before the cantonal court of the place where the decision recognising the right was made", "since 103/21 (23. 12. 2021); before, before the Supreme Court of the Federation", quote="ali se može pokrenuti upravni spor kod kantonalnog suda nadležnog prema mjestu donošenja rješenja kojim je priznato pravo koje je bilo predmet kontrole po odredbama ovog zakona.")
    a("8", OB, PIO, "deliver the lists of beneficiaries of pensions under čl. 1", "within eight days of the request of the Federal ministry", {"deadline_days": 8, "deadline_from": "the request"}, "čl. 1")
    a("9", OB, GROUPS, "put out of force the certificates of membership, circumstances of suffering, command duty and others issued contrary to the Law on administrative procedure, from the day the new certificate is issued", "found in the revision; the body follows from čl. 6 st. 5", refs=["čl. 6 st. 5", "Zakon o upravnom postupku (fbih/zakon-o-upravnom-postupku)"])
    a("10-1", OB, COORD, "coordinate, supervise and follow the revision teams for control")
    a("10-2", OB, "President of the Federation of BiH", "appoint the Revision team for coordination", ["after consulting the Vice-Presidents", "on the agreed proposal of the federal minister, cantonal ministers and directors for veterans", "national parity and full transparency", "within 30 days of the entry into force"], {"deadline_days": 30})
    a("10-3", DE, COORD, "is dismissed in the procedure and manner in which it is appointed", refs="čl. 10 st. 2")
    a("11-1", OB, TEAM, "report on each revision to the federal minister, the cantonal ministers and directors for veterans and the Revision team for coordination", quote="Revizorski timovi za kontrolu dostavljat će izvještaje o radu federalnom ministru, kantonalnim ministrima i direktorima uprava")
    a("11-1", OB, MINISTER, "deliver the report on the revision to the Government of the Federation", quote="a federalni ministar izvještaj o reviziji dostavit će Vladi Federacije Bosne i Hercegovine.")
    a("11-1", OB, GOV, "deliver the report on the revision to the President and the Parliament of the Federation", quote="Vlada Federacije Bosne i Hercegovine izvještaj o reviziji dostavljat će predsjednici Federacije Bosne i Hercegovine i Parlamentu Federacije Bosne i Hercegovine.")
    a("11-2", OB, MIN, "inform the Government of the results of the revision at least every three months", values={"interval_months": 3})
    a("12", OB, GOV, "authorise the federal minister to sign an agreement with the Ministry of Defence of BiH on using the archives of the HVO and the Army of RBiH", "within 15 days of the entry into force", {"deadline_days": 15})
    a("13-1", PR, "institution or body, and its responsible person", "withhold needed documents from the revision team, give false data or hide data it holds", "fine of 15.000,00 KM for the institution and 1.500,00 KM for the responsible person", {"fine_km": 15000, "fine_responsible_person_km": 1500})
    a("13-2", PR, "member of a revision team", "draw up minutes contrary to the facts found", "fine of 1.500,00 KM", {"fine_km": 1500})
    a("13-3", PR, "natural person; responsible person", "breach the time limits of this Law", "fine of 500,00 to 1.500,00 KM for a natural person and 500,00 to 3.000,00 KM for a responsible person", {"fine_min_km": 500, "fine_max_km": 1500, "fine_responsible_person_max_km": 3000})
    a("13-4", OB, "bodies that appoint the revision teams (not named in the provision)", "suspend the persons of st. 2 at once and not have them in a revision team", refs="čl. 13 st. 2", quote="Lica iz stava 2. ovog člana bit će odmah suspendovana i neće moći biti članovi Revizorskog tima.")
    a("13-4", DE, "minor offences of st. 2", "are a ground for disciplinary proceedings", refs="čl. 13 st. 2", quote="Prekršaji iz stava 2. ovog člana smatrat će se osnovom za pokretanje disciplinskog postupka.")
    a("13-5", PR, "any person", "give a false statement in the administrative procedure on membership of the armed forces, circumstances of suffering or command duty", "fine of 1.500,00 KM", {"fine_km": 1500})
    a("13-6", PR, f"member of a medical commission of the Institute; {INST}", "issue a finding and opinion contrary to the Law and the rulebooks", "fine of 1.500,00 KM for the member and 15.000,00 KM for the Institute", {"fine_km": 1500, "fine_institution_km": 15000})
    a("13-7", OB, "bodies that appoint the medical commissions (not named in the provision)", "suspend the persons of st. 6 at once and not appoint them to a commission or body of the same or similar competence", refs="čl. 13 st. 6")
    a("13-8", OB, f"{TEAM}, with the Federal ministry", "report to the competent prosecutor at once", "a grounded suspicion (false statement, forged documents and the like)")
    a("13-9", OB, MIN, "start minor-offence or criminal proceedings against members of medical commissions at once", "irregularities found in the revision, or an earlier finding and opinion issued contrary to the Law and the rulebooks")
    a("13-10", DE, "liability for a minor offence", "does not exclude criminal liability")
    a("14", CO, f"{MIN}; {PIO}; {INST}", "carry out the revision under this Law")
    a("15", DE, "revision under this Law", "also covers the decisions of veterans who claimed their rights in time under the law on the rights of veterans, after they are introduced into the right", refs=VET)
    a("16-1", OB, GOV, "secure the staff and material conditions for applying this Law")
    a("16-2", OB, BUDGET, "secure the funds for new findings and opinions of specialist health institutions and other acts of the revision")
    a("16-3", OB, INST, "set a special price of its finding and opinion in the revision", "with the consent of the federal minister")
    for item, text in (("a", "a rulebook on forming and work of the revision teams and the Revision team for coordination"), ("b", "an instruction on using documents of the archives, needed instructions and the content of forms"),
                       ("c", "an agreement with the Institute on carrying out the revision"), ("d", "a rulebook on the manner and procedure of the revision")):
        a(f"17-1-t{item}", OB, MINISTER, f"adopt {text}", ["with the consent of the Government of the Federation", "within 15 days of the entry into force"], {"deadline_days": 15})
    a("18", DE, "payments made before the entry into force of this Law", "are definitive and final")
    a("19", DE, "nouns for holders of rights in one gender", "refer to both sexes")
    a("20", DE, "this Law", "enters into force on the day after its publication (30. 12. 2009)", values={"in_force": "2009-12-30"})


def main() -> None:
    for slug, write in ((DEMOB, demobilised), (CONTROL, control)):
        n = Norms(slug)
        write(n)
        n.write()


if __name__ == "__main__":
    main()
