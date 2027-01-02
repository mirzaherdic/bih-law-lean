#!/usr/bin/env python3
"""Writes norms.jsonl of the RS law on employment mediation and unemployment rights and of its rulebook 6/26 (MH-3250).

  python3 scripts/corpus/rs_employment_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl; "A|B" is the provision's text from the words A to the words B. Lists lettered in Cyrillic or with dashes have
no `tač.` form, so each item is a norm of its own on the paragraph and `action` ends with the item's letter in Latin.
Run it again after a rebuild: it overwrites norms.jsonl of both acts.
"""
import json
import re
from pathlib import Path

CORPUS = Path(__file__).resolve().parents[2] / "corpus" / "rs"
LAW = "zakon-o-posredovanju-u-zaposljavanju-i-pravima-za-vrijeme-nezaposlenosti"
RULEBOOK = "pravilnik-o-nacinu-i-postupku-ostvarivanja-prava-nezaposlenih-lica-na-novcanu-naknadu-i-penzijsko-i-invalidsko-osiguranje"
OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"
LETTERS = dict(zip("абвгдђежзијклљмн", ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n"]))

UN = "unemployed person (nezaposleno lice)"
INS = "Employment Institute (Zavod za zapošljavanje Republike Srpske)"
DIR = "Employment Institute (director; direktor)"
BOARD = "Employment Institute (governing board; Upravni odbor)"
STATUTE = "Employment Institute (its Statute; Statut Zavoda)"
RESP = "responsible person in the Employment Institute (odgovorno lice u Zavodu)"
AGENCY = "private agency (Agencija)"
BOTH = "Employment Institute and private agencies (Zavod i Agencije)"
MIN = "Ministry of Labour and War Veterans and Disabled Persons' Protection (Ministarstvo rada i boračko-invalidske zaštite)"
MINISTER = "minister (ministar rada i boračko-invalidske zaštite)"
GOV = "government (Vlada Republike Srpske)"
LOCAL = "competent body of the local self-government unit (nadležni organ jedinice lokalne samouprave)"
EMP = "employer (poslodavac)"
COMM = "Complaints Commission (Komisija za predstavke)"
BEN = "beneficiary of unemployment rights (korisnik prava)"
CASH = "unemployment benefit (novčana naknada)"
BUREAU = "Employment Institute (competent bureau; biro)"
RIGHTS = "rights of čl. 36 and 37 (benefit, health insurance, pension and disability insurance)"
THIS, RULE = "this Law", "this Rulebook"

LABOUR = "Zakon o radu (rs/zakon-o-radu)"
PENSION = "Zakon o penzijskom i invalidskom osiguranju (rs/zakon-o-penzijskom-i-invalidskom-osiguranju)"
HEALTH = "Zakon o obaveznom zdravstvenom osiguranju (rs/zakon-o-obaveznom-zdravstvenom-osiguranju)"
CONTRIB = "Zakon o doprinosima (rs/zakon-o-doprinosima)"
FOREIGN = "Zakon o zapošljavanju stranih državljana i lica bez državljanstva (rs/zakon-o-zaposljavanju-stranih-drzavljana-i-lica-bez-drzavljanstva)"
ZUP = "Zakon o opštem upravnom postupku (rs/zakon-o-opstem-upravnom-postupku) čl. 56"
OWN = "Zakon o posredovanju u zapošljavanju i pravima za vrijeme nezaposlenosti (rs/" + LAW + ")"
PASSIVE = "passive: the text names no body"
PAST = "transitional: a single act or time limit that has passed"


class Act:
    def __init__(self, slug):
        self.slug, self.out, self.count = slug, [], {}
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (CORPUS / slug / "articles.jsonl").open(encoding="utf8"))}

    def paragraph(self, name, st):
        paragraphs = self.text[name]
        if st is None:
            return "\n".join(paragraphs)
        numbered = [p for p in paragraphs if p.startswith(f"({st})")]
        return numbered[0] if numbered else paragraphs[int(st) - 1]

    def add(self, where, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        if where.startswith("Obrazac"):
            article, base, text = where, where.lower().replace(" ", "-"), "\n".join(self.text[where])
        else:
            number, st, item = re.fullmatch(r"(\d+[a-z]?)(?:-(\d+))?(?:-t(\d+))?", where).groups()
            article = f"čl. {number}" + (f" st. {st}" if st else "") + (f" tač. {item}" if item else "")
            base, text = f"cl-{where}", self.paragraph(f"čl. {number}", st)
            if item:
                text = next(x for x in text.split("\n") if x.startswith(f"{item})"))
        if quote and "|" in quote:
            start, end = quote.split("|")
            i = text.index(start)
            quote = text[i:text.index(end, i) + len(end)]
        self.count[base] = self.count.get(base, 0) + 1
        ident = f"rs/{self.slug}#{base}" + (f".{self.count[base]}" if self.count[base] > 1 else "")
        self.out.append({"id": ident, "article": article, "modality": modality, "addressee": addressee, "action": action,
                         "conditions": [conditions] if isinstance(conditions, str) else list(conditions), "values": values or {},
                         "refs": [refs] if isinstance(refs, str) else list(refs), "quote": quote or text})

    def items(self, where, modality, addressee, items, conditions=(), values=None, refs=()):
        """One norm for each item of the paragraph's list, in order. An item is its action, or (action, conditions[, values[, refs]]),
        which are added to those of the whole list. The list must have as many items as the text."""
        number, _, st = where.partition("-")
        lines = [x for x in self.paragraph(f"čl. {number}", st or None).split("\n") if re.match(r"([а-шђјљњћџ]\)|-) ", x)]
        if len(lines) != len(items):
            raise SystemExit(f"{where}: {len(items)} items written, {len(lines)} printed")
        listed = lambda x: [x] if isinstance(x, str) else list(x)
        for n, (line, item) in enumerate(zip(lines, items), 1):
            item = (item,) if isinstance(item, str) else item
            action, own, vals, rf = item + ((), {}, ())[len(item) - 1:]
            label = f"indent {n}" if line[0] == "-" else f"item {LETTERS[line[0]]}"
            self.add(where, modality, addressee, f"{action} ({label})", listed(own) + listed(conditions), {**(values or {}), **vals},
                     listed(rf) + listed(refs), line)

    def write(self):
        (CORPUS / self.slug / "norms.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in self.out), encoding="utf8")
        print(self.slug, len(self.out), "norms")


def general(n):
    a = n.add
    a("1", DE, THIS, "governs employment activities, employment mediation and who carries it out, employment on public works, insurance against unemployment, the rights of unemployed persons and the conditions for them, and other matters of organised employment in the Republic")
    a("2-1", CO, GOV, "adopt the Employment Strategy of the Republic")
    a("2-2", CO, GOV, "adopt the Employment Action Plan", "to carry out the Strategy of st. 1", refs="čl. 2 st. 1")
    a("2-3", CO, INS, "adopt the Employment Programme of the Republic", "in accordance with the Action Plan of st. 2", refs="čl. 2 st. 2")
    n.items("3", DE, "employment activities (poslovi u oblasti zapošljavanja)", [
        "employment mediation", "informing the public of the possibilities and conditions of employment", "vocational guidance and career planning advice",
        "training and preparation for employment", "carrying out measures of active employment policy",
        ("issuing work permits to foreigners and stateless persons", "in accordance with the law on their employment", {}, FOREIGN),
        ("other activities that raise employment or lower unemployment", "in accordance with this Law and the regulations under it"),
        "following the labour market and planning the activities needed for its development"])
    a("4-1", DE, UN, "a person aged 15 to 65, entered in the records of the Institute, who is not in an employment relationship, actively seeks work and is available for work",
      ["fit or partly fit for work", "the persons of st. 6 are excluded"], {"age_years_min": 15, "age_years_max": 65}, ["čl. 4 st. 2", "čl. 4 st. 3", "čl. 4 st. 6"])
    a("4-2", DE, f"{UN}: actively seeking work", "meets the duties under this Law and the individual employment plan drawn up by the Institute")
    a("4-3", DE, f"{UN}: available for work", "answers every call of the Institute for preparation for employment and for mediation", "not where objectively prevented from accepting the job offered", refs="čl. 4 st. 4")
    a("4-4", DE, "objective circumstances that may prevent acceptance of a job", "in particular temporary unfitness for work through injury or illness, care of a sick member of the family household, distance of the workplace from the residence, qualifications not suited to the work, and other circumstances", "the list is not exhaustive ('naročito', 'i drugo')", refs="čl. 4 st. 3")
    a("4-5", DE, "person actively seeking employment", "also an employed person who seeks a change of employment in line with their qualification")
    a("4-6", DE, UN, "does not include a pupil, a regular student, the holder of a commercial agricultural holding, pensioners, persons whose employment rights are suspended, and an owner or co-owner of more than 51 % of the share in a legal entity that carries on a profit-making activity",
      "the agricultural holding as defined by the regulations on agriculture", {"ownership_percent_over": 51})
    a("5-1", PR, "any person", "discriminate against a person because of race, skin colour, sex, language, religion, political or other opinion, ethnic or social origin, property, membership or non-membership of a trade union, political organisation or association, physical or mental health, or any other circumstance contrary to the equality of citizens before the law",
      ["in applying this Law, other regulations and the acts of the Institute and of other organisations doing employment activities", "as printed: 'ako uslovi posla to dozvoljavaju' (if the conditions of the work allow it) follows physical or mental health", "the text names no addressee"])
    a("5-2", DE, "all persons", "are equal in the employment process regardless of sex")
    a("5-3", PR, "any person", "discriminate on the ground of sex in the employment process, in an open advertisement or in the procedure of filling vacancies", ["not the norms, criteria or practice of item a)", "the text names no addressee"], quote="(3) У супротности|радних мјеста:")
    a("5-3", DE, "discrimination on the ground of sex", "does not include norms, criteria or practice that can be objectively justified by achieving a lawful aim (item a)", "proportionate to the necessary and justified measures taken", quote="а) дискриминацијом|мјерама и")
    a("5-3", PE, "any person", "set up special measures to promote equality of the sexes and remove existing inequality, or to protect the sexes on the ground of biological determination (item b)", "the text names no addressee", quote="б) дозвољено|одређења.")


def bodies(n):
    a = n.add
    a("6", CO, INS, "exercise public powers and do the organisational, professional and other employment activities set by this Law in the Republic")
    a("7-1", DE, INS, "is a public institution founded in accordance with the law")
    a("7-2", DE, GOV, "is the founder of the Institute")
    a("7-3", CO, "Employment Institute (its Statute and the rulebook on internal organisation)", "regulate in more detail the activities of the Institute, the organisation of its work and other matters of its work")
    a("8", DE, INS, "has as its organs the governing board and the director")
    a("9-1", DE, BOARD, "has five members including its president", values={"count": 5}, quote="(1) Управни одбор|предсједника одбора")
    a("9-1", CO, GOV, "appoint and dismiss the members of the governing board", quote="које именује и разрјешава Влада")
    n.items("9-2", CO, GOV, [
        ("appoint three members of the governing board on the proposal of the Ministry", "after a public competition procedure", {"count": 3}),
        ("appoint one member of the governing board on the proposal of the representative trade union at the level of the Republic", (), {"count": 1}),
        ("appoint one member of the governing board on the proposal of the representative employers' association at the level of the Republic", (), {"count": 1})])
    a("9-3", DE, BOARD, "a member's term lasts four years", values={"mandate_years": 4}, quote="(3) Мандат|четири године")
    a("9-3", PR, GOV, "appoint a member of the governing board more than twice in a row", "the text states the limit for the members; čl. 9 st. 1 gives the appointment to the Government", {"consecutive_terms_max": 2}, "čl. 9 st. 1", "чланови Управног одбора могу|узастопно.")
    a("9-4", OB, GOV, "take account of the equal representation of both sexes", ["when appointing the members of the governing board", "passive: the appointment is the Government's (st. 1)"], refs="čl. 9 st. 1")
    a("9-5", CO, STATUTE, "regulate other matters of the work of the governing board")
    n.items("10", CO, BOARD, [("adopt the Statute of the Institute", "with the consent of the Government"), "decide on the operation of the Institute", "consider and adopt the report on operation and the annual accounts",
        "adopt the work programme and the financial plan", ("decide on the use of funds", "in accordance with the law and the Statute"), "do other tasks set by the founding act and the Statute"])
    a("11-1", CO, DIR, "direct the work of the Institute and represent it", quote="(1) Директор|заступа Завод")
    a("11-1", OB, DIR, "answer for the legality of the work of the Institute", quote="одговоран је за законитост његовог рада")
    a("11-2", CO, GOV, "appoint and dismiss the director for a term of four years", ["after a public competition procedure", "the text says 'osnivač' (the founder); čl. 7 st. 2 names the Government"], {"mandate_years": 4}, "čl. 7 st. 2")
    a("11-3", CO, STATUTE, "set the conditions for the director")
    a("12-1", DE, "activities of the Employment Institute", "are financed from the unemployment insurance contributions that employed persons pay and from other funds the Institute obtains", "in accordance with the law", refs=CONTRIB)
    a("12-2", PR, INS, "charge a fee for services it gives under this Law to unemployed and other persons, employers and other legal and natural persons", refs="čl. 61 st. 1")
    a("13-1", PE, AGENCY, "do employment activities of mediation, advice on the choice of occupation, and training and preparation for employment, beside the Institute",
      ["a legal person as a company or a natural person as an entrepreneur", "meets the conditions for these activities"], refs="čl. 13 st. 2")
    a("13-2", CO, MINISTER, "prescribe by rulebook the conditions for doing employment mediation", refs=["čl. 13 st. 1", "čl. 69 st. 1"])
    a("13-3", CO, MINISTER, "issue the decision (rješenje) that the conditions for doing employment mediation are met")
    a("13-4", DE, "decision of čl. 13 st. 3", "is final", refs="čl. 13 st. 3", quote="(4) Рјешење|је коначно")
    a("13-4", PE, "party", "bring an administrative dispute against the decision of st. 3", "the text names no one who may bring it", refs="čl. 13 st. 3", quote="против истог се може покренути управни спор")
    a("13-5", OB, MIN, "keep the register of legal and natural persons to whom the decision of st. 3 was issued", refs="čl. 13 st. 3")
    n.items("13a-1", OB, AGENCY, [
        "do employment mediation in accordance with this Law and other regulations on the operation of legal persons",
        ("tell the Ministry of every circumstance that may affect the conditions for doing employment mediation", (), {"deadline_days": 15, "deadline_from": "the day the circumstances arose"}),
        ("tell the Ministry that it stopped doing employment mediation", (), {"deadline_days": 8, "deadline_from": "the day the activity ended"})])
    a("13a-2", OB, MINISTER, "issue a decision that revokes the decision of čl. 13 st. 3 and strikes the agency off the register",
      ["the duties of čl. 13a st. 1 were not respected", "on the agency's request, on a report of the competent inspector or ex officio"], refs=["čl. 13 st. 3", "čl. 13 st. 5", "čl. 13a st. 1"])
    a("13a-3", DE, "decision of čl. 13a st. 2", "is final", refs="čl. 13a st. 2", quote="(3) Рјешење|је коначно")
    a("13a-3", PE, "party", "bring an administrative dispute against the decision of st. 2", "the text names no one who may bring it", refs="čl. 13a st. 2", quote="против њега се може покренути управни спор")
    a("14-1", OB, AGENCY, "be registered with the competent body", "in accordance with the law")
    a("14-2", PR, AGENCY, "charge unemployed persons a fee for the services given to them", "except for mediation for a change of employment", refs="čl. 62 st. 1")
    a("15-1", OB, BOTH, "cooperate in the interest of the unemployed person and the employer in doing employment mediation")
    a("15-2", OB, BOTH, "regulate the manner and extent of the cooperation by an agreement", refs="čl. 15 st. 1")
    a("15-3", CO, MINISTER, "appoint the joint commission of five members from representatives of the Ministry, the Institute, the majority representative trade union, the majority representative employers' organisation and the agencies", values={"count": 5}, quote="која има пет чланова|и Агенција.")
    a("15-3", CO, "joint commission (zajednička komisija)", "follow the cooperation of the Institute and the agencies", refs="čl. 15 st. 1", quote="(3) Сарадњу|комисија")


def mediation(n):
    a = n.add
    a("16-1", DE, "employment mediation (posredovanje u zapošljavanju)", "activities and measures aimed at the employment of unemployed persons, and mediation in organising retraining and additional training in order to gather information on the needs and demand for organisers and workers who want it")
    a("16-2", DE, "employment mediation (posredovanje u zapošljavanju)", "also setting up direct contact between an employer and an employed person who seeks a change of employment")
    a("16-3", OB, INS, "act impartially towards unemployed persons and employers", "in employment mediation")
    a("16-4", OB, DIR, "issue the instruction that governs the procedure of employment mediation", refs="čl. 69 st. 2")
    a("17-1", OB, INS, "follow the labour market, gather data from employers on the need for workers and inform the public and interested persons of the possibilities and conditions of employment with given qualifications")
    a("17-2", OB, EMP, "send the Institute a notice of the need for workers and a report on the employment of a worker", "no time limit is stated here; for a person employed from the records without the Institute's mediation see st. 3", refs=["čl. 17 st. 3", "čl. 65"], quote="(2) Послодавац|запослењу радника.")
    a("17-2", OB, INS, "publish the need for workers on its notice board and website", (), {"deadline_days": 3, "deadline_from": "the day the notice was sent in"}, quote="Завод је дужан|интернет адреси Завода")
    a("17-2", OB, INS, "publish the need for workers also in the media available to citizens of the Republic", "the employer asks for it", {"deadline_days": 3, "deadline_from": "the day the notice was sent in"}, quote="ако послодавац захтијева|у Републици.")
    a("17-3", OB, EMP, "send the Institute a report on the employment of the worker", "the employer employed a person from the records of unemployed persons without the mediation of the Institute", {"deadline_days": 7}, "čl. 65")
    a("18-1", PE, EMP, "ask the Institute to offer a choice of candidates directly instead of publishing the need for workers")
    a("18-2", OB, INS, "propose the unemployed person to the employer with priority", "the records hold both unemployed persons and employed persons seeking a change who equally meet the conditions set by the employer")
    a("18-3", PE, EMP, "decide independently on the choice of the candidate", "among those offered by the Institute or an agency and others who applied directly to the employer")
    a("19-1", OB, INS, "inform unemployed and other interested persons directly of the conditions and possibilities of employment", "after learning of a possibility to employ one or more workers")
    a("19-2", OB, UN, "take part in seeking employment and cooperate in it with the Institute", quote="(2) Незапослено лице|сарађује са Заводом")
    a("19-2", OB, INS, "give the unemployed person professional help and, where needed, set up contact with an interested employer", quote="који ће му|послодавцем.")
    a("19-3", CO, MINISTER, "regulate by rulebook the activities of the Institute and the unemployed person in seeking work", refs="čl. 69 st. 1")
    a("20-1", DE, "advice on the choice of occupation (profesionalno usmjeravanje)", "individual and group consultations of the Institute's professional workers with pupils of the final years of primary and secondary schools, unemployed persons and persons seeking a change of employment on the conditions and possibilities of choosing a kind of work", "on the basis of their wishes, inclination and fitness for work")
    a("20-2", OB, INS, "hold group consultations as an organised activity in which unemployed persons are grouped by qualification or occupation", refs="čl. 20 st. 1")
    a("20-3", PE, INS, "engage a suitable professional organisation or experts who do not work permanently in the Institute", "where needed for these activities")
    a("21-1", DE, "training and preparation for employment (stručno osposobljavanje i priprema za zapošljavanje)", "measures that let an unemployed person or a person seeking a change of employment gain, under a special programme, the knowledge needed for given work and for handling means of work and of protection at work, and retraining",
      "retraining: where the worker cannot be given work in their occupation but may be employed in occupations the labour market seeks")
    a("21-2", OB, INS, "organise and finance training and preparation for employment", "alone or with educational institutions, organisations for safety at work, the Fund for Pension and Disability Insurance and the Fund for Vocational Rehabilitation and Employment of Disabled Persons")
    a("21-3", OB, INS, "cooperate with employers in organising and carrying out programmes of training, retraining and additional training of workers and their adaptation to new technologies")
    a("22-1", PE, INS, "take part in financing employment programmes offered by employers", "the programmes set the duty to employ a given number of workers from the records of unemployed persons for at least 12 months", {"employment_months_min": 12})
    a("22-2", OB, EMP, "use the granted funds only to open new jobs, that is to raise the number of employees", "the Institute accepted the employer's offer to take part in financing the employment programme", refs="čl. 22 st. 1")
    a("22-3", OB, "Employment Institute and employer", "regulate by contract the conditions on which the funds are given and their closer purpose", "passive ('uređuju se ugovorom')")
    a("23-1", OB, INS, "take part in carrying out employment programmes financed by the Republic", quote="(1) Завод|Република")
    a("23-1", PE, INS, "take part in carrying out programmes financed by competent bodies of Bosnia and Herzegovina, other states, domestic or international organisations and other donors", quote="може учествовати у реализацији програма који|донатори.")
    a("23-1", PE, AGENCY, "take part in carrying out the programmes of st. 1", "printed as st. (1a)", refs="čl. 23 st. 1", quote="(1а) Агенције|овог члана.")
    a("23-2", OB, "Employment Institute, private agencies and the body or organisation that finances the programme", "regulate by contract the conditions and manner of taking part in the programme", "passive ('uređuju se ugovorom')", refs="čl. 23 st. 1")
    a("24-1", PE, INS, "take part in financing programmes of retraining and additional training of redundant workers", "these workers are secured employment contracts of at least 12 months", {"employment_months_min": 12})
    a("24-2", OB, "Employment Institute and employer", "regulate by contract the Institute's share in financing the programme", ["the employer is the one who will employ the workers after the training", "passive ('uređuje se ugovorom')"], refs="čl. 24 st. 1")
    a("25-1", OB, INS, "research the labour market, direct its activities accordingly, publish information of importance for employment policy and inform the public of its activities", "alone and with other competent bodies and organisations")
    a("25-2", OB, INS, "cooperate and exchange information on the labour market with the employment services of the Federation of BiH and the Brčko District and of interested neighbouring and other countries")
    a("25-3", OB, INS, "set up cooperation with professional and scientific institutions and other organisations that deal with employment in neighbouring and other countries")
    a("26", PE, INS, "carry out periodic surveys on the labour market and cooperate for that with statistical institutes, trade unions, employers' associations, citizens' associations, funds and other interested bodies", ["to obtain statistical data of interest to the Republic in employment", "on the request of the Ministry or on its own initiative"])


def public_works(n):
    a = n.add
    n.items("27", DE, "public works (javni radovi)", [
        "works in social, humanitarian, cultural and other activities", "works of maintaining and renewing public infrastructure", "works of maintaining and protecting the environment and nature",
        ("works of general interest", "outside the regular activity of a public enterprise, or the public enterprise is unable to do them")])
    a("28-1", CO, GOV, "decide on organising and carrying out public works of interest to the Republic")
    a("28-2", CO, LOCAL, "decide on organising and carrying out public works of interest to the local self-government unit")
    a("29-1", OB, GOV, "issue a public call for organising and carrying out public works of interest to the Republic")
    a("29-2", OB, LOCAL, "issue a public call for organising and carrying out public works of interest to the local self-government unit")
    a("30", DE, "funds for public works", "come from the budget of the Republic or of the local self-government unit, and from gifts, donations, legacies, loans and other funds secured for the purpose")
    a("31-1", OB, BOTH, "assign an unemployed person from their records to the work at the employer", "in accordance with the contract between the body that decided on the public works and the employer")
    n.items("31-2", DE, "priority for taking part in public works", ["beneficiaries of the unemployment benefit", "persons who wait longer for employment", ("persons over 50", (), {"age_years_over": 50}), "women", ("persons in social need", "in accordance with the law")],
            "the text sets no order among the groups")
    a("32", OB, EMP, "conclude a fixed-term employment contract with an unemployed person sent by the Institute and the agencies", "the employer carries out public works and chooses the person itself", refs="čl. 31 st. 1")


def insurance(n):
    a = n.add
    a("33", DE, "insurance against unemployment (osiguranje za slučaj nezaposlenosti)", "the share of employed persons and of bodies and organisations of the Republic and others in securing the funds for the rights based on unemployment", "in accordance with this Law")
    a("34-1", DE, "persons in an employment relationship", "are compulsorily insured against unemployment with the Institute", "to the extent and in the manner set by the regulations on contributions", refs=CONTRIB)
    a("34-2", DE, "funds for rights from compulsory unemployment insurance", "come from the contributions of persons in an employment relationship and from earmarked funds of bodies of the Republic and other bodies and organisations", "in accordance with the law", refs=CONTRIB)
    a("35-1", PE, "person who reports to the Institute to seek employment", "be informed of the possibilities and conditions of employment, and have employment mediation, advice on the choice of occupation, and training and preparation for employment")
    grounds = ["the employer ended the employment by notice without the worker's fault under the labour regulations, or the employer ceased to operate in accordance with the law",
               "spent more than 12 months, with or without breaks, in unemployment insurance in the last 18 months", "the contribution was paid for the minimum period (čl. 38 st. 1)"]
    n.items("36-1", PE, UN, ["have the unemployment benefit", ("have health insurance", (), {}, HEALTH), ("have pension and disability insurance", (), {}, PENSION)], grounds,
            {"insurance_months_over": 12, "reference_period_months": 18}, ["čl. 36 st. 3", "čl. 38 st. 1", LABOUR])
    a("36-2", PE, "person who permanently stopped an entrepreneurial activity as the main occupation", "have the rights of st. 1", ["stopped for economic reasons under the regulations on entrepreneurial activity", "signed off from the compulsory kinds of insurance", "under the same conditions as st. 1"],
      {"insurance_months_over": 12, "reference_period_months": 18}, "čl. 36 st. 1")
    a("36-3", DE, "break in unemployment insurance", "does not include a break of less than 30 days", values={"break_days_under": 30}, refs="čl. 36 st. 1")
    a("36-4", PE, "worker (radnik)", "have the rights of st. 1 also after giving the employer unilateral notice", "pay or contributions were not paid for a period longer than three months", {"arrears_months_over": 3}, "čl. 36 st. 1")
    a("37-1", PE, UN, "have pension and disability insurance for up to three years, beside the rights of čl. 36 st. 1",
      ["an unemployed person of čl. 4 entered in the records without a break for at least a year before the request", "with that insurance period and the time in insurance they will meet the conditions for an old-age pension on the minimum insurance period and age"],
      {"insured_years_max": 3, "registration_years_min": 1}, ["čl. 4", "čl. 36 st. 1", PENSION])
    a("37-2", OB, INS, "pay the contribution for the pension and disability insurance of st. 1 monthly", PASSIVE, {"interval_months": 1}, "čl. 37 st. 1")
    a("37-3", DE, "right of čl. 37 st. 1", "lasts while the unemployed person is kept in the records of the Institute", "in accordance with this Law", refs=["čl. 37 st. 1", "čl. 54"])
    a("38-1", DE, "rights of čl. 36 st. 1", "may be had only if the unemployment insurance contribution was paid for the prescribed minimum period of insurance", "in accordance with the regulations on contributions", refs=["čl. 36 st. 1", CONTRIB])
    a("38-2", PE, "foreign citizen and stateless person", "have the rights of čl. 35 and 36", "under the conditions of this Law and of the regulations on the employment of foreign citizens and stateless persons", refs=["čl. 35", "čl. 36", FOREIGN])
    a("38-3", DE, CASH, "belongs to the unemployed person from the first day from the end of the employment", "the person registers and files the request with the Institute in time", {"deadline_days": 30, "deadline_from": "the day the employment ended"})
    a("38-4", DE, CASH, "belongs to the unemployed person from the day of the request, reduced by the time of the delay after the 30 days", "the request for the rights of čl. 36 st. 1 is filed after 30 days", {"deadline_days": 30}, ["čl. 36 st. 1", "čl. 38 st. 3"])
    a("38-5", PR, UN, "have the right to the benefit", "the request is filed after the time for which the benefit would have belonged to the person has run out", refs="čl. 39")
    row = lambda months, **v: (f"grant the rights of čl. 36 st. 1 for {months} month{'s' if months > 1 else ''}", (), {"period_months": months, **v})
    n.items("39-1", OB, INS, [row(1, insurance_months_over=12), row(2, insurance_years_min=2, insurance_years_max=3), row(3, insurance_years_min=3, insurance_years_max=5), row(6, insurance_years_min=5, insurance_years_max=10),
        row(9, insurance_years_min=10, insurance_years_max=20), row(12, insurance_years_min=20, insurance_years_max=30), row(15, insurance_years_min=30, insurance_years_max=35), row(18, insurance_years_over=35)],
        ["depends on the time spent in unemployment insurance", "as printed: item a) has no upper limit; items b) to e) run 'od … do navršene …', so the end of one row and the start of the next name the same year"], refs="čl. 36 st. 1")
    a("39-2", OB, INS, "count only the time in unemployment insurance after the last benefit was received", ["the right to the benefit is gained again", PASSIVE])
    a("39-3", OB, INS, "set the length of the right to the benefit in part-time work by the time worked in relation to full working time", PASSIVE)


def suspension(n):
    a = n.add
    a("40-1", OB, INS, "suspend the payment of the benefit and the other rights of čl. 36 from the day the person starts to have the right on the other ground", ["the person starts an employment relationship or gains a right to compensation of pay on any ground before the time of čl. 39 ends", PASSIVE], refs=["čl. 36", "čl. 39"])
    a("40-2", OB, INS, "allow again the payment of the benefit set under čl. 36 and the other rights until the time of čl. 39 ends", ["the payment and the other rights were suspended under st. 1 during the time of čl. 39 st. 1", PASSIVE], refs=["čl. 36", "čl. 39 st. 1", "čl. 40 st. 1"])
    a("40-3", OB, INS, "calculate the benefit and the other rights of čl. 36 anew after the employment ends, instead of continuing the old benefit", ["it is more favourable for the unemployed person", "the person reports to the Institute in time", PASSIVE], {"deadline_days": 30, "deadline_from": "the day the employment ended"}, ["čl. 36", "čl. 40 st. 2"])
    a("40-4", DE, CASH, "continues from the day of the request, reduced by the time of the delay after the 30 days", "the time limit of 30 days has passed", {"deadline_days": 30}, "čl. 40 st. 3")
    a("40-5", PR, UN, "have the right to continued payment of the benefit", "the request is filed after the time for which the continued payment would have belonged to the person has run out", refs="čl. 39")
    n.items("41-1", OB, INS, [("apply čl. 40 accordingly to a person who carries out civil protection duties"),
        ("apply čl. 40 accordingly to a person in detention or serving a prison sentence, security, protective or educational measure of up to three months", (), {"sentence_months_max": 3}, "čl. 43 st. 1 tač. d"),
        ("apply čl. 40 accordingly to a beneficiary with a justified stay outside the Republic of more than 90 days", (), {"absence_days_over": 90}, "čl. 41 st. 2")], PASSIVE, refs="čl. 40")
    n.items("41-2", DE, "justified stay of a beneficiary abroad of more than 90 days", ["the spouse was sent to work abroad within international technical or educational and cultural cooperation, or in diplomatic, consular and other missions", "a visit to a family member who lives abroad", "a stay for health reasons"],
            values={"absence_days_over": 90}, refs="čl. 41 st. 1")
    a("41-3", OB, INS, "continue to pay the benefit for the time left", ["the circumstances of st. 1 have ended", "the unemployed person registers and files a request with the Institute within 30 days", PASSIVE], {"deadline_days": 30, "deadline_from": "the end of the circumstances of st. 1"}, "čl. 41 st. 1")
    a("41-4", CO, "employment institutes in Bosnia and Herzegovina (zavodi za zapošljavanje u BiH)", "regulate by agreement the conditions and manner in which unemployed persons have their rights while staying in the territory of the other entity", "the agreement (103/12) is not in corpus/")
    n.items("42", PE, "unemployed person whose employment ended by written agreement", [("have the benefit: the employment ended because the spouse was moved to another place of residence"),
        ("have the benefit: the employment ended because the family was joined after marriage and the residence changed for that reason")], "the text joins the two items with 'i' (and)", refs="čl. 36")
    grounds = ["starts an employment relationship", "founds a company or another form of entrepreneurial activity alone or with another person", "starts a registered agricultural activity",
        ("meets the conditions for an old-age or disability pension, or gains a family pension", (), {}, PENSION),
        ("begins to serve a prison sentence, security, protective or educational measure of more than three months", (), {"sentence_months_over": 3}, "čl. 41 st. 1"),
        ("refuses without justification a job offered that suits their qualifications and fitness for work", "no limit of distance is stated (deleted by 114/25); čl. 54 st. 1 m) still has 50 km", {}, "čl. 54 st. 1 tač. m"),
        ("refuses without justification to answer the call of the competent body for public works or for removing the effects of force majeure", (), {}, ["čl. 43 st. 2", "čl. 45"]),
        ("refuses without justification to answer the request of the Institute or the Pension Fund to train, take additional training or retrain for an occupation of their level of qualification", "an employment contract is secured to the person by it"),
        ("does not report to the Institute once in 30 days", (), {"interval_days_max": 30}, "čl. 54 st. 1 tač. i"), "refuses without justification to answer the call of the Institute to be informed of the possibilities of employment",
        "becomes a pupil or regular student", "is found to have gained the right on untrue data or forged documents, and to have given the Institute false telephone numbers and contact addresses", "signs off from the records",
        ("is found to work or carry on an independent activity without being registered for insurance", "established by a written report of the competent inspection"),
        ("moves away from the territory of the Republic", "the agreement of čl. 41 does not say otherwise", {}, "čl. 41 st. 4"), "dies"]
    n.items("43-1", DE, RIGHTS, [(f"end before the time of čl. 39 runs out, and the beneficiary is struck off the records: the beneficiary {g if isinstance(g, str) else g[0]}",) + (() if isinstance(g, str) else g[1:]) for g in grounds], refs=["čl. 36", "čl. 37", "čl. 39", "čl. 53"])
    a("43-2", PE, BEN, "register again in the records of unemployed persons after six months", "the right ended under st. 1 e) (unjustified refusal of public works or of work after force majeure)", {"waiting_months": 6, "deadline_from": "the day the right ended"}, ["čl. 43 st. 1 tač. e", "čl. 54 st. 3"])
    a("44-1", OB, UN, "tell the Institute of the change", "a circumstance of čl. 40 or 41 arose", {"deadline_days": 8, "deadline_from": "the day the circumstances arose"}, ["čl. 40", "čl. 41"])
    a("44-2", OB, INS, "strike the unemployed person off the records", ["in the cases of st. 1 (circumstances of čl. 40 and 41)", PASSIVE], refs=["čl. 44 st. 1", "čl. 40", "čl. 41"])
    a("44-3", OB, UN, "compensate the Institute for the damage in the full amount of the benefit unlawfully received", "had the rights of čl. 36 after the circumstances of st. 1 arose, or on false data and documents given to the Institute", refs=["čl. 36", "čl. 44 st. 1"])
    a("44-4", OB, UN, "return to the Institute the whole amount of the benefit paid", ["returned to work on a final court decision or a decision of the employer", "the employer paid the pay and contributions for the time not worked"])
    a("44-5", PE, INS, "decide that the benefit of st. 4 is returned at once or in up to six equal instalments", values={"instalments_max": 6}, refs="čl. 44 st. 4")
    n.items("45-1", DE, "unjustified refusal of public works", ["does not include a refusal because of the unemployed person's illness", "does not include a refusal because of care of a sick family member", ("does not include a refusal because of parental or guardian's care of a child up to three years old", (), {"child_age_max": 3})], refs="čl. 43 st. 1 tač. e")
    a("45-2", OB, UN, "prove the facts of st. 1 by medical documents of the competent doctor of medicine and an extract from the civil register", refs="čl. 45 st. 1")


def benefit(n):
    a = n.add
    base = "of the average pay the person earned in the last 12 months of work"
    n.items("47-1", OB, INS, [(f"pay the benefit at 45 % {base}", "the unemployed person has up to 15 years in unemployment insurance", {"percent_of_own_average_pay": 45, "insurance_years_max": 15}),
        (f"pay the benefit at 50 % {base}", "the unemployed person has 15 or more years in unemployment insurance", {"percent_of_own_average_pay": 50, "insurance_years_min": 15})],
        ["within the limits of st. 3", PASSIVE], {"reference_period_months": 12}, "čl. 47 st. 3")
    a("47-2", OB, INS, "take the amount of the lowest pay in the Republic for each month without pay when calculating the average pay", ["the person did not earn pay for all of the last 12 months of work", PASSIVE], {"reference_period_months": 12}, "čl. 47 st. 1")
    full = "the unemployed person worked full time"
    a("47-3", PR, INS, "set the benefit below 55 % of the lowest net pay in the Republic", [full, PASSIVE], {"percent_of_lowest_net_pay_min": 55}, "čl. 47 st. 1", "(3) Износ|нето плате у Републици")
    a("47-3", PR, INS, "set the benefit above one average monthly net pay in the Republic for the previous year", [full, "by the last published figure of the Republic Statistics Institute", PASSIVE], {"percent_of_average_net_pay_max": 100}, "čl. 47 st. 1", "нити виши|пуним радним временом.")
    a("47-4", OB, INS, "set the amount of the benefit by the time worked in relation to full working time", ["the person worked part time before the employment ended", PASSIVE])
    a("47-5", OB, INS, "pay the benefit monthly", PASSIVE, {"interval_months": 1})
    a("48-1", PE, INS, "pay the benefit at once for the whole time for which the person has the right", "the person uses the funds for self-employment", refs="čl. 39")
    a("48-2", PR, UN, "register in the records before the time for which the right to the benefit was recognised runs out", "received the one-off payment of st. 1", refs=["čl. 39", "čl. 48 st. 1"])
    a("48-3", DE, "other rights of čl. 36", "end on the day of the one-off payment of the benefit", refs=["čl. 36", "čl. 48 st. 1"], quote="(3) С даном|36. овог закона")
    a("48-3", OB, INS, "strike the person off the records", ["the one-off payment of st. 1 was made", PASSIVE], refs="čl. 48 st. 1", quote="брише се из евиденције незапослених")
    a("49-1", OB, DIR, "prescribe by a general act the cases and conditions in which the unemployed person is granted, in whole or in part, the costs of individual training, retraining or additional training and of travel made on the Institute's call or referral to be informed of the possibilities of employment", refs="čl. 69 st. 2")
    a("49-2", PR, INS, "require the unemployed person to share the costs of training to which the Institute sent them", PASSIVE)
    a("50-1", DE, "rights from health insurance and from pension and disability insurance", "are exercised by the unemployed person, and health insurance also by their family members, under the regulations on health insurance and on pension and disability insurance", "for the family members: the person was the holder of the health insurance", refs=[HEALTH, PENSION])
    a("50-2", CO, "Employment Institute (its Statute and other general acts)", "prescribe other rights of unemployed persons and the conditions and procedure for them")


def records(n):
    a = n.add
    n.items("51-1", OB, INS, ["keep records of unemployed persons", "keep records of persons who seek a change of employment", "keep records of persons who have rights based on unemployment", "keep records of persons who seek work on seasonal and other jobs of a temporary nature"])
    a("51-2", OB, INS, "gather and process personal data of the persons of st. 1 in accordance with the regulations on the protection of personal data", PASSIVE, refs=["čl. 51 st. 1", "Zakon o zaštiti ličnih podataka (state)"])
    a("51-3", OB, "persons in the records of čl. 51 st. 1", "register in person with the unit of the Institute competent for their place of permanent residence (prebivalište)", refs="čl. 51 st. 1")
    a("51-4", OB, "persons under international protection", "register with the Institute by their place of stay (boravište)")
    a("51-5", OB, MINISTER, "issue the rulebook on the content and manner of keeping the records of st. 1", refs=["čl. 51 st. 1", "čl. 69a"])
    a("52", OB, UN, "tell the Institute of every change of the data of which it keeps records", values={"deadline_days": 15}, refs="čl. 44 st. 1")
    a("53", OB, "Employment Institute (competent branch; filijala)", "strike the person off the records by a decision (rješenje)", "the right of čl. 36 ended under čl. 43", refs=["čl. 36", "čl. 43"])
    grounds = ["concludes an employment contract", "signs off from the records", "founds a company alone or with another person", "carries on an entrepreneurial activity",
        ("becomes owner or co-owner of more than 51 % of the share in a legal entity", (), {"ownership_percent_over": 51}, "čl. 4 st. 6"), "starts a registered agricultural activity",
        ("gains an old-age, disability or family pension", (), {}, PENSION), "becomes wholly unfit for work", ("begins to serve a prison sentence of more than three months", (), {"sentence_months_over": 3}),
        ("does not report once in 60 days, or once in 30 days if a beneficiary of the benefit", "and does not tell the Institute of justified reasons within eight days of the day they arose", {"interval_days_max": 60, "interval_days_max_beneficiary": 30, "deadline_days": 8, "deadline_from": "the day the justified reasons arose"}, ["čl. 43 st. 1 tač. z", "čl. 54 st. 2"]),
        "becomes a pupil or regular student", ("states that they solve their employment under čl. 48", (), {}, "čl. 48"), ("reaches the age of 65", (), {"age_years": 65}, "čl. 4 st. 1"),
        ("does not answer, without a justified reason, the call of the Institute or another competent body for public works and for removing the effects of force majeure", (), {}, ["čl. 43 st. 1 tač. e", "čl. 54 st. 3"]),
        ("refuses without justification a job offered in the place of residence or up to 50 km from it that suits their qualifications and fitness for work", (), {"distance_km_max": 50}, ["čl. 43 st. 1 tač. đ", "čl. 54 st. 3"]),
        ("refuses without justification the Institute's request to train, take additional training or retrain for an occupation of their level of qualification, or through their own fault breaks off or does not finish the education", (), {}, ["čl. 43 st. 1 tač. ž", "čl. 54 st. 3"])]
    n.items("54-1", OB, INS, [(f"stop keeping the unemployed person in the records: the person {g if isinstance(g, str) else g[0]}",) + (() if isinstance(g, str) else g[1:]) for g in grounds])
    a("54-2", PR, "person removed from the records under čl. 54 st. 1 i)", "register again with the Institute for six months", "the person did not report in time", {"waiting_months": 6, "deadline_from": "the end of keeping in the records"}, "čl. 54 st. 1 tač. i")
    a("54-3", PR, "person removed from the records under čl. 54 st. 1 lj), m) or n)", "register again with the Institute for 12 months", "refusal of public works, of a job offered or of training", {"waiting_months": 12, "deadline_from": "the end of keeping in the records"},
      ["čl. 54 st. 1 tač. lj", "čl. 54 st. 1 tač. m", "čl. 54 st. 1 tač. n", "čl. 43 st. 2"])
    a("56-1", OB, "Employment Institute and employer", "show by sex all statistical data and information gathered, recorded and processed", refs="čl. 66 st. 1")
    a("56-2", OB, "Employment Institute and employer", "make the data and information of st. 1 part of the statistical records and accessible to the public", PASSIVE, refs=["čl. 56 st. 1", "čl. 66 st. 1"])


def special(n):
    a = n.add
    a("57-1", OB, MIN, "set up the Complaints Commission to decide complaints of unemployed persons about the work of the Institute's employees")
    a("57-2", DE, COMM, "has three members appointed for four years", values={"count": 3, "mandate_years": 4})
    a("57-3", OB, MINISTER, "issue the decision setting up the Commission", PAST, {"deadline_days": 60, "deadline_from": "entry into force of this Law"}, "čl. 57 st. 1")
    a("58-1", DE, COMM, "is independent in its work")
    a("58-2", OB, MINISTER, "appoint as members distinguished legal experts in labour legislation who hold no function in organs of political organisations, taking account of the equal representation of the sexes", "passive; čl. 57 st. 3 gives the minister the decision on setting up the Commission", refs="čl. 57 st. 3")
    a("59-1", PE, UN, "file a complaint with the Commission", "holds that a right under this Law was violated by improper conduct of an employee of the Institute", {"deadline_days": 30, "deadline_from": "the day of the violation"})
    a("59-2", OB, COMM, "decide on the complaint", values={"deadline_days": 30, "deadline_from": "the day the complaint was received"})
    a("59-3", OB, COMM, "deliver the final decision to the Institute and the unemployed person who filed the complaint", values={"deadline_days": 8}, refs="čl. 59 st. 2")
    a("59-4", OB, INS, "act on the Commission's decision in the manner and time it sets")
    a("60-1", CO, MIN, "carry out administrative supervision of the application of this Law")
    a("60-2", CO, "competent inspection (nadležna inspekcija)", "carry out inspection supervision of the application of this Law", "in accordance with the law on inspection supervision")
    a("60-3", OB, INS, "submit a report on its work at least once a year", "in accordance with the law on the system of public services; the text does not say to whom", {"times_per_year_min": 1})
    a("60-4", OB, AGENCY, "submit a report on its work to the Ministry at least once a year", values={"times_per_year_min": 1})


def penal(n):
    a = n.add
    high, resp = {"fine_min_km": 1000, "fine_max_km": 5000}, {"fine_min_km": 500, "fine_max_km": 1500}
    n.items("61-1", PR, INS, [("charge an unemployed person, an employer or another legal or natural person a fee for a service", "contrary to čl. 12 st. 2", {}, "čl. 12 st. 2"), "deny an unemployed person a right that belongs to them under this Law", "not keep, or keep in disorder, the records prescribed by law"], "fined as a misdemeanour", high)
    a("61-2", PR, RESP, "commit a misdemeanour of st. 1", "fined as a misdemeanour", resp, "čl. 61 st. 1")
    a("62-1", PR, f"{AGENCY}: company or entrepreneur doing employment mediation", "charge an unemployed person a fee for a service", ["contrary to čl. 14 st. 2", "fined as a misdemeanour"], high, "čl. 14 st. 2")
    a("62-2", PR, "responsible person", "commit the misdemeanour of st. 1", "fined as a misdemeanour", resp, "čl. 62 st. 1")
    a("63-1", PR, "legal person doing employment activities", "do employment activities set by this Law without the activity being entered in the court register", ["contrary to čl. 14 st. 1", "fined as a misdemeanour"], high, "čl. 14 st. 1")
    a("63-2", PR, "responsible person of the legal person", "commit the misdemeanour of st. 1", "fined as a misdemeanour", resp, "čl. 63 st. 1")
    a("64", PR, "natural person", "do employment mediation contrary to čl. 13 and 14", "fined as a misdemeanour", {"fine_min_km": 1000, "fine_max_km": 1700}, ["čl. 13", "čl. 14"])
    a("65", PR, EMP, "not send the Institute the notice of the need for workers or the report on the employment of a worker", "fined as a misdemeanour", high, ["čl. 17 st. 2", "čl. 17 st. 3"])
    n.items("66-1", PR, "body of the Republic, public service or legal person", ["not break down by sex the statistical data and information gathered, recorded and processed", "not let the public see the statistical data kept under this Law"], "fined as a misdemeanour", {"fine_min_km": 5000, "fine_max_km": 15000}, "čl. 56")
    a("66-2", PR, "responsible person in the body of the Republic, public service or legal person; individual who independently carries on an activity by personal work", "commit a misdemeanour of st. 1", "fined as a misdemeanour", {"fine_min_km": 100, "fine_max_km": 1000}, "čl. 66 st. 1")


def final(n):
    a = n.add
    a("67-1", PE, UN, "keep the rights in the extent and for the time set by the earlier regulations", ["gained a right based on unemployment before this Law entered into force", "transitional"])
    a("67-2", OB, INS, "finish under this Law a procedure for a right based on unemployment not finished before this Law entered into force", ["transitional", PASSIVE], refs="čl. 67a")
    a("67a", OB, INS, "finish under this Law a procedure for a right based on unemployment not finished before this Law entered into force", ["it is more favourable for the unemployed person", "transitional: inserted by 94/19, and the text does not say which law 'ovog zakona' means", PASSIVE], refs="čl. 67 st. 2")
    a("68", DE, "buildings and other immovable property managed by the Employment Institute of the former Bosnia and Herzegovina", "become property of the Republic, managed by the Institute", "found in the present territory of the Republic on 31 December 1991", {"cutoff_date": "1991-12-31"})
    ninety = {"deadline_days": 90, "deadline_from": "entry into force of this Law"}
    n.items("69-1", OB, MINISTER, [("issue the rulebook on the conditions for legal and natural persons who do employment mediation", (), {}, "čl. 13 st. 2"), ("issue the rulebook on actively seeking work", (), {}, "čl. 19 st. 3")], PAST, ninety)
    n.items("69-2", OB, DIR, [("issue the instruction on the procedure of employment mediation", (), {}, "čl. 16 st. 4"), ("issue the rulebook on the rights of unemployed persons to reimbursement of costs", (), {}, "čl. 49 st. 1")], PAST, ninety)
    a("69a", OB, MINISTER, "issue the rulebook on the records of unemployed persons", ["inserted by 94/19; the text does not say which law 'ovog zakona' means", PAST], {"deadline_months": 6, "deadline_from": "entry into force of this Law"}, "čl. 51 st. 5")
    a("70", OB, INS, "bring the Statute and other general acts into line with this Law", PAST, ninety)
    a("70a-1", OB, INS, "go on keeping all records of unemployed persons under the Law of 30/10 and 102/12 until 31 December 2019", PAST, {"deadline_date": "2019-12-31"})
    a("70a-2", PE, "unemployed persons actively seeking work and persons registered for other rights", "have health insurance through the Institute until 31 December 2019", ["registered under the Law of 30/10 and 102/12", "unless they become insured persons earlier under another regulation", PAST], {"deadline_date": "2019-12-31"}, HEALTH)
    a("71", DE, "Zakon o zapošljavanju (54/05, 64/06)", "ceases to be in force on the entry into force of this Law")
    a("72", DE, THIS, "enters into force on the eighth day after publication", values={"days_after_publication": 8})


def rulebook(n):
    a = n.add
    place = "competent by the place of permanent residence"
    a("1", DE, RULE, "governs the manner and procedure by which unemployed persons have the benefit, and pension and disability insurance for up to three years to meet the conditions for an old-age pension on the minimum insurance period and age", refs=[f"{OWN} čl. 36", f"{OWN} čl. 37"])
    a("2-1", OB, UN, "start the procedure for the benefit by a request to the bureau", place)
    documents = ["an identity card or other identification document", "the act on the end of the employment and the employment contract",
        "a photocopy of the work booklet or form T8, form T7-AM and other documents on facts of which the Pension Fund (Fond PIO) keeps official records", "the last 12 pay slips or a certificate of the average net pay for the last twelve months of work",
        "the number of the current account", "a statement signed by the applicant"]
    for i, document in enumerate(documents, 1):
        a(f"2-2-t{i}", OB, UN, f"attach to the request for the benefit {document}", {4: ["st. 3 applies where the pay slips cannot be given"], 6: ["the employment ended by the applicant's unilateral notice for unpaid pay or contributions"]}.get(i, ()), {"count": 12} if i == 4 else None,
          ["čl. 2 st. 1"] + ({4: ["čl. 2 st. 3"], 6: [f"{OWN} čl. 36 st. 4"]}.get(i, [])))
    a("2-3", OB, INS, "establish the pay by looking into the Single system of registration, control and collection of contributions of the Tax Administration", ["the unemployed person cannot give the pay slips", PASSIVE, "the text cites 'tačka 4.' of a list printed '4)'"], refs="čl. 2 st. 2 tač. 4")
    a("2-4", OB, INS, "take, for each month without pay, the lowest pay in the Republic for the previous year when calculating the average pay", ["the person did not earn pay for all of the last 12 months of work but received compensation of pay", "by the last published figure of the Republic Statistics Institute", "the person worked full time", PASSIVE], {"reference_period_months": 12}, f"{OWN} čl. 47 st. 2")
    a("2-5", OB, UN, "attach documents that prove the change of residence", "the employment ended because the family was joined after marriage, which changed the residence", refs=f"{OWN} čl. 42")
    a("2-6", OB, UN, "fill in the request on form 1 (Prilog 1)", refs=["čl. 2 st. 1", "Obrazac 1"])
    a("3-1", OB, "unemployed person who temporarily signed off an entrepreneurial activity", "file the request for the benefit after signing off the activity permanently", "did not go on with the work", refs=f"{OWN} čl. 36 st. 2")
    a("3-2", OB, INS, "recognise the right to the benefit from the day named as the end of the employment in the decision on the permanent signing off of the activity", PASSIVE, refs=["čl. 3 st. 1", f"{OWN} čl. 38 st. 3"])
    a("4", OB, INS, "check the payment of the unemployment insurance contribution by looking into the Single system of registration, control and collection of contributions, or into the analytical card of recorded obligations and payments of the Tax Administration", ["in the procedure for the benefit", "the card is given by the unemployed person or by the employer where the employment ended", PASSIVE], refs=f"{OWN} čl. 38 st. 1")
    a("5-1", DE, "time in unemployment insurance (vrijeme provedeno u osiguranju od nezaposlenosti)", "the time in full-time and part-time employment recorded in the Single system of registration, control and collection of contributions of the Tax Administration")
    a("5-2", OB, INS, "establish the time in unemployment insurance from the work booklet or the documents of čl. 2", PASSIVE, refs="čl. 2 st. 2")
    n.items("5-3", DE, "time in unemployment insurance (vrijeme provedeno u osiguranju od nezaposlenosti)", ["does not include time in voluntary insurance", ("does not include the insurance period of demobilised soldiers from 1996 to 2000", (), {"period_from": "1996", "period_until": "2000"}),
        ("does not include special service under the law on pension and disability insurance", (), {}, PENSION), "does not include service counted with increased duration"])
    a("6-1", OB, INS, "set the amount of the benefit from the average pay earned in the last twelve months of work", PASSIVE, {"reference_period_months": 12}, f"{OWN} čl. 47 st. 1")
    a("6-2", OB, INS, "establish the average pay from the pay slips of the last twelve months of work", PASSIVE, {"reference_period_months": 12}, ["čl. 6 st. 1", "čl. 2 st. 3"])
    a("6-3", DE, "average pay for the benefit", "consists of the basic pay and all increases of pay (performance, incentive, overtime, military supplement and other increases)", refs="čl. 6 st. 2")
    a("6-4", DE, "average pay for the benefit", "does not include other income from work set by the Labour Act", refs=LABOUR)
    a("7-1", OB, INS, "issue a decision suspending the payment as of the day the ground for the suspension arose", ["a ground set by law for suspending the payment arose", PASSIVE], refs=[f"{OWN} čl. 40 st. 1", f"{OWN} čl. 41 st. 1"])
    a("7-2", OB, INS, "issue a decision that the right to the benefit ended as of the day the grounds arose", ["a ground set by law for the end of the right arose", PASSIVE], refs=f"{OWN} čl. 43 st. 1")
    a("8-1", PE, "beneficiary of the benefit (korisnik novčane naknade)", "go on receiving the benefit set by the earlier decision", "the payment was suspended on a ground set by law before the time of the right ran out", refs=f"{OWN} čl. 40 st. 2")
    a("8-2", OB, UN, "start the procedure for the continued payment by a request to the bureau", place)
    a("8-3", OB, INS, "set the benefit for the time left in the same amount as in the earlier decision", ["st. 5 is the exception", PASSIVE], refs="čl. 8 st. 5")
    a("8-4", PE, UN, "have the continued payment whatever the reason for the end of the last employment")
    a("8-5", PE, INS, "calculate anew the amount of the benefit and the length of the right", ["it is more favourable for the unemployed person", "the conditions for the benefit are met in accordance with the law", PASSIVE], refs=["čl. 8 st. 3", f"{OWN} čl. 40 st. 3"])
    a("8-6", OB, UN, "fill in the request on form 2 (Prilog 2)", refs=["čl. 8 st. 2", "Obrazac 2"])
    a("9-1", PE, "beneficiary of the benefit (korisnik novčane naknade)", "file a request for the one-off payment of the benefit for self-employment", refs=f"{OWN} čl. 48 st. 1", quote="(1) Корисник|новчане накнаде.")
    a("9-1", OB, "beneficiary of the benefit (korisnik novčane naknade)", "file the request with the bureau before registering the activity with the competent body", place, quote="Захтјев се подноси|надлежног органа.")
    n.items("9-2", OB, "applicant for the one-off payment (podnosilac zahtjeva)", ["give the bureau a photocopy of the decision of the competent body on carrying on the activity", ("give the bureau a photocopy of the decision on registration with the Tax Administration (JIB)", "only where the JIB is not named in the decision on registration of the legal person or entrepreneur"),
        "give the bureau a photocopy of the registration, change or signing off of the payment of contributions (form PD 3100)"], "after the request and the registration of the activity")
    a("9-3", OB, INS, "calculate the one-off payment for the time left of the recognised right, counted from the day the activity was registered", PASSIVE, refs=f"{OWN} čl. 48 st. 1")
    a("9-4", CO, DIR, "decide on the request for the one-off payment")
    a("9-5", OB, "Employment Institute and the beneficiary of the funds", "regulate their mutual rights and duties by a special contract")
    a("10-1", OB, INS, "issue a decision that sets the duty to return the benefit unlawfully received, the time limit and the manner of payment", ["the unemployed person gained the benefit unlawfully", PASSIVE], refs=f"{OWN} čl. 44 st. 3")
    a("10-2", OB, INS, "start enforcement to collect the claim", ["the unemployed person does not act on the decision of st. 1", PASSIVE], refs="čl. 10 st. 1")
    a("10-3", PE, "person who must return the benefit", "ask to return it in instalments", refs=f"{OWN} čl. 44 st. 5")
    a("10-4", OB, "Employment Institute and the person who must return the benefit", "conclude an agreement on returning the debt in instalments", ["the request was granted", PASSIVE], refs="čl. 10 st. 3")
    a("11-1", OB, UN, "start the procedure for pension and disability insurance for up to three years by a request to the bureau", place, {"insured_years_max": 3}, f"{OWN} čl. 37 st. 1")
    n.items("11-2", OB, UN, ["attach to the request an identity card or other identification document", "attach to the request a certificate of the Pension Fund on the data in its register (form T-8)", "attach to the request a photocopy of the work booklet"], refs="čl. 11 st. 1")
    a("11-2", PE, UN, "attach extracts from the register of births for children", ["it is in the person's interest for rights under the Labour Act", "the unnumbered closing paragraph of st. 2"], refs=LABOUR, quote="Незапослено лице уз захтјев|Законом о раду.")
    n.items("11-3", OB, INS, ["establish whether the condition on the time the applicant spent in the records is met", "establish whether the condition on the minimum insurance period is met", "establish whether the condition on the applicant's age on the day of the request and on the day of removal from the records is met"],
            ["when deciding on the request for pension and disability insurance for up to three years", PASSIVE], refs=[f"{OWN} čl. 37 st. 1", f"{OWN} čl. 54"])
    a("11-4", OB, UN, "fill in the request on form 3 (Prilog 3)", refs=["čl. 11 st. 1", "Obrazac 3"])
    a("12", DE, "rulebook of the same title (72/24)", "ceases to be in force on the entry into force of this Rulebook")
    a("13", DE, RULE, "enters into force on the eighth day after publication", values={"days_after_publication": 8})
    form = "applicant who fills in the form (podnosilac zahtjeva)"
    late = ["the documents were not available on the day of the request", "the form cites the law on general administrative procedure čl. 56 st. 1 and 2"]
    a("Obrazac 1", OB, form, "state name, one parent's name, surname, personal number, occupation, address and telephone, the last employment with its dates, the day and reason of its end, the day of registration with the Institute and earlier periods of the benefit", "the form cites čl. 36 of the Law", refs=["čl. 2 st. 6", f"{OWN} čl. 36"], quote="___ (Име|новчану накнаду од ___ до ___ године.")
    a("Obrazac 1", OB, form, "attach the six documents the form lists, the same as čl. 2 st. 2", refs="čl. 2 st. 2", quote="Као доказ|уплате доприноса.")
    a("Obrazac 1", OB, form, "give the documents that are missing", late, {"deadline_days": 7, "deadline_from": "the day the request was filed"}, ZUP, "На дан подношења|подношења Захтјева.")
    a("Obrazac 2", OB, form, "state name, one parent's name, surname, personal number, occupation, address and telephone, the earlier decision on the benefit and its period, the later employment with its dates and the day of registration with the Institute", ["the form cites čl. 40 st. 2 of the Law", "the printed text names only employment as the ground of the suspension"], refs=["čl. 8 st. 6", f"{OWN} čl. 40 st. 2"], quote="___ (Име|лица ЈУ Завод за запошљавање Републике Српске.")
    a("Obrazac 2", OB, form, "attach the act on the end of the employment and the employment contract, and photocopies of the work booklet, of the decision recognising the benefit and of the current account", refs="čl. 8 st. 2", quote="Као доказ|текућег рачуна.")
    a("Obrazac 2", OB, form, "state that the continued payment is more favourable than a new calculation on the service gained after the benefit was used", "the form cites čl. 40 st. 2 of the Law; the new calculation is in čl. 40 st. 3", refs=[f"{OWN} čl. 40 st. 3", "čl. 8 st. 5"], quote="изјављујем да ми|новчане накнаде.")
    a("Obrazac 2", OB, form, "give the documents that are missing", late, {"deadline_days": 7, "deadline_from": "the day the request was filed"}, ZUP, "На дан подношења|подношења Захтјева.")
    a("Obrazac 3", OB, form, "state name, one parent's name, surname, personal number, occupation, address and telephone, the age and the insurance period on the day of the request and the time missing to the conditions for an old-age pension", "the form cites čl. 37 of the Law", refs=["čl. 11 st. 4", f"{OWN} čl. 37"], quote="___ (Име|приложене документације.")
    a("Obrazac 3", OB, form, "attach an identity card or other identification document, the certificate of the Pension Fund (form T-8), a photocopy of the work booklet and, where it is in the party's interest, extracts from the register of births for children", refs="čl. 11 st. 2", quote="Уз Захтјев прилажем:|странке).")
    a("Obrazac 3", OB, form, "give the documents that are missing", late, {"deadline_days": 7, "deadline_from": "the day the request was filed"}, ZUP, "На дан подношења|подношења Захтјева.")


def main():
    law = Act(LAW)
    for part in (general, bodies, mediation, public_works, insurance, suspension, benefit, records, special, penal, final):
        part(law)
    law.write()
    act = Act(RULEBOOK)
    rulebook(act)
    act.write()


if __name__ == "__main__":
    main()
