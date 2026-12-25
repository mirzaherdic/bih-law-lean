#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH law on the rights of veterans (fbih_veterans.py; MH-1589).

  python3 scripts/corpus/fbih_veterans_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, or the list line
named by `item`, copied from articles.jsonl. Items printed '1.' have no `tač.` form, so their norms stand on the paragraph and
a `covered` record says that every item was read. Run it again after a rebuild: it overwrites both files.
"""
import json
import re
from pathlib import Path

SLUG = "zakon-o-pravima-branilaca-i-clanova-njihovih-porodica"
FOLDER = Path(__file__).resolve().parents[2] / "corpus" / "fbih" / SLUG
ISSUE = "MH-1589"

LAW = "this Law"
RVI = "war invalid (ratni vojni invalid)"
MVI = "peacetime military invalid (mirnodopski vojni invalid)"
FAMILY = "member of the family of a killed, deceased or missing veteran or of a deceased war invalid"
SPOUSE = "spouse of a killed, deceased or missing veteran or of a deceased war invalid"
CHILD = "child of a killed, deceased or missing veteran or of a deceased war invalid"
PARENT = "parent of a killed veteran"
BEN = "beneficiary (korisnik prava)"
APPL = "applicant (podnosilac zahtjeva)"
FIRST = "first-instance body for the protection of veterans and invalids (prvostepeni organ)"
CANTON = "cantonal administrative body for the protection of veterans and invalids"
CANTONS = "cantons"
MIN = "Federal ministry for veterans (Federalno ministarstvo za pitanja branilaca i invalida odbrambeno-oslobodilačkog rata)"
MINISTER = "Federal minister for veterans (federalni ministar)"
GOV = "Government of the Federation of BiH"
INST = "Institute for Medical Assessment of Health (Institut za medicinsko vještačenje zdravstvenog stanja)"
COMM = "medical commission (ljekarska komisija)"
RECORDS = "body competent for military records (nadležni organ za vojne evidencije)"
MILITARY = "first-instance body for records of military duty (prvostepeni organ za pitanja evidencija iz oblasti vojne obaveze)"
REVISION = "revision commission of the President of the Federation (komisija za praćenje realiziranja revizije)"
PERSONS1 = "person of čl. 1 (war invalids and their families, families of šehidi and of killed, deceased and missing veterans, persons of merit)"

BASE = "čl. 12 st. 2"
SURVIVOR = "family invalidity benefit (porodična invalidnina)"
BENEFIT = "personal invalidity benefit (lična invalidnina)"
CARE = "allowance for care and help of another person (dodatak za njegu i pomoć od drugog lica)"
ORTHO = "orthopaedic allowance (ortopedski dodatak)"
RULE_PERCENT = "Pravilnik o utvrđivanju procenta vojnog invaliditeta (41/04, fbih/pravilnik-o-utvrdjivanju-procenta-vojnog-invaliditeta)"
RULE_CARE = "Pravilnik o dodatku za njegu i pomoć od strane drugog lica vojnih invalida (41/04, fbih/pravilnik-o-dodatku-za-njegu-i-pomoc-od-strane-drugog-lica-vojnih-invalida)"
RULE_ORTHO = "Pravilnik o ortopedskom dodatku vojnih invalida (41/04, fbih/pravilnik-o-ortopedskom-dodatku-vojnih-invalida)"
RULE_COMM = "Pravilnik o radu ljekarskih komisija (41/04, fbih/pravilnik-o-radu-ljekarskih-komisija-u-postupku-za-ostvarivanje-prava-po-zakonu-o-pravima-branilaca-i-clanova-njihovih-porodica; later rulebooks of the same name in 62/23 and 21/24, not in corpus/)"
PENSION = "Zakon o penzijskom i invalidskom osiguranju Federacije BiH (fbih/zakon-o-penzijskom-i-invalidskom-osiguranju)"
PIO_STALE = "since 90/17 the peacetime military invalid is in čl. 3 st. 6, not st. 5"


class Norms:
    def __init__(self):
        self.out, self.count, self.records = [], {}, []
        self.text = {a["article"]: a["paragraphs"] for a in map(json.loads, (FOLDER / "articles.jsonl").open(encoding="utf8"))}

    def provision(self, article):
        name, st = re.fullmatch(r"(čl\. \d+[a-z]?)(?: st\. (\d+))?", article).groups()
        return self.text[name][int(st) - 1] if st else "\n".join(self.text[name])

    def add(self, article, modality, addressee, action, conditions=(), values=None, refs=(), item=None, quote=None):
        base = article.replace("čl. ", "cl-").replace(" st. ", "-")
        self.count[base] = self.count.get(base, 0) + 1
        ident = f"fbih/{SLUG}#{base}" + (f".{self.count[base]}" if self.count[base] > 1 else "")
        if item is not None:   # "2" the line "2. …", "VI" the table row "VI. | …", "-3" the third dash
            lines = self.provision(article).split("\n")
            quote = [x for x in lines if x.startswith("- ")][int(item[1:]) - 1] if item[0] == "-" else \
                next(x for x in lines if x.startswith((f"{item}. ", f"{item} grupa")))
        self.out.append({"id": ident, "article": article, "modality": modality, "addressee": addressee, "action": action,
                         "conditions": [conditions] if isinstance(conditions, str) else list(conditions), "values": values or {},
                         "refs": [refs] if isinstance(refs, str) else list(refs), "quote": quote or self.provision(article)})
        return ident

    def covered(self, article, note="Every item of the list is in a norm of the paragraph."):
        self.records.append({"provision": article, "status": "covered", "norms": [x["id"] for x in self.out if x["article"] == article],
                             "note": note, "issue": ISSUE})

    def none(self, article, note):
        self.records.append({"provision": article, "status": "no_norm", "note": note, "issue": ISSUE})

    def write(self):
        for name, rows in (("norms.jsonl", self.out), ("coverage.jsonl", self.records)):
            (FOLDER / name).write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows), encoding="utf8")
        print(SLUG, len(self.out), "norms", len(self.records), "records")


def basics(n):
    a = n.add
    a("čl. 1 st. 1", "definition", LAW, "governs the conditions, manner and procedure for the rights of war invalids and their families, families of šehidi, families of killed, "
      "deceased and missing veterans, and persons of merit in the defensive-liberation war, and other matters of the protection of veterans and invalids",
      "demobilised veterans were taken out by 29/22 čl. 1")
    a("čl. 1 st. 2", "definition", "šehid / killed veteran (poginuli branilac)", "are the same concept; the beneficiary chooses the word")
    a("čl. 2 st. 1", "definition", "veteran (branilac)", "a member of the Army of the Republic of BiH, the Croatian Defence Council or the police of the competent interior body (Oružane snage) who took part in "
      "the defence of BiH from 18. 9. 1991 to 23. 12. 1996, that is until the immediate threat of war ended, and was demobilised by a decision of the competent military body; and a person who took "
      "part in preparing the defence and in the defence of BiH", values={"period_from": "1991-09-18", "period_to": "1996-12-23"})
    a("čl. 2 st. 2", "definition", "volunteer (dobrovoljac)", "a member of military units who took part in preparing the defence and in the defence of BiH from 18. 9. 1991 to 9. 4. 1992; and another person "
      "with no military duty when voluntarily joining the armed forces who stayed in the units without a break to the end of the war or was demobilised earlier", values={"period_from": "1991-09-18", "period_to": "1992-04-09"})
    a("čl. 2 st. 3", "definition", "organiser of the resistance (organizator otpora)", "a person who organised and led in preparing the defence and in the defence of BiH in the period 18. 9. 1991 to 9. 4. 1992",
      ["at least 100 days", "also a member of the armed forces or of state bodies or institutions tied to the defence of BiH for at least two years", "status confirmed by the Federal ministry for veterans"],
      {"days_min": 100, "period_from": "1991-09-18", "period_to": "1992-04-09", "service_years_min": 2})
    a("čl. 2 st. 4", "definition", "veteran of long service (veteran)", "a person who joined the units of st. 1 from 18. 9. 1991 to 31. 12. 1992 and stayed without a break to 23. 12. 1995, or was demobilised earlier by the competent military body",
      values={"joined_from": "1991-09-18", "joined_to": "1992-12-31", "served_to": "1995-12-23"}, refs="čl. 2 st. 1")
    a("čl. 2 st. 5", "obligation", "authorities at every level", "use the concepts and definitions of čl. 2 when regulating rights and benefits of veterans and their families")
    war = ["in the period, conditions and circumstances of čl. 2 st. 1"]
    a("čl. 3 st. 1", "definition", RVI, "a citizen of BiH who, doing military or other duties for the aims of defence in the armed forces, was wounded, injured or fell ill, or whose illness the duty worsened, with bodily damage of at least 20 %",
      war, {"disability_percent_min": 20}, "čl. 2 st. 1")
    a("čl. 3 st. 2", "definition", RVI, "also a citizen of BiH wounded, injured or fallen ill (or whose illness worsened) on the order of the competent military body or the administrative body for defence and state security, with bodily damage of at least 20 %",
      "in the conditions and circumstances of st. 1", {"disability_percent_min": 20}, "čl. 3 st. 1")
    a("čl. 3 st. 3", "definition", RVI, "also a person who in the period and circumstances of st. 1 and 2 was a prisoner of war and was wounded, injured or fell ill (or whose illness worsened), with bodily damage of at least 20 %",
      values={"disability_percent_min": 20}, refs=["čl. 3 st. 1", "čl. 3 st. 2"])
    a("čl. 3 st. 4", "definition", RVI, "also a foreigner with bodily damage arisen in the circumstances and conditions of st. 1, 2 and 3", refs=["čl. 3 st. 1", "čl. 3 st. 2", "čl. 3 st. 3"])
    a("čl. 3 st. 5", "prohibition", COMM, "set the degree of disability below 20 % (group X)",
      ["pending proceedings and proceedings executing court judgments", "wounded and captured members of the armed forces, and persons from an area where a genocide recognised by the International Court in The Hague was committed, whatever the ground of disability",
       "they already had the right and the file holds medical documentation on it", "in carrying out the law on the control of legality (82/09)"], {"disability_percent_min": 20, "group": "X"},
      'Zakon o provođenju kontrole zakonitosti korištenja prava iz oblasti branilačko-invalidske zaštite (fbih/zakon-o-provodjenju-kontrole-zakonitosti-koristenja-prava-iz-oblasti-branilacko-invalidske-zastite)')
    a("čl. 3 st. 6", "definition", MVI, "a person on compulsory military service, a cadet of a military school or a member of the reserve on military duty who in peace, without intent and doing military duty, was wounded or injured with bodily damage of at "
      "least 20 %, or has bodily damage of at least 60 % from an illness or its worsening", "in the period 24. 12. 1996 to 1. 1. 2006",
      {"disability_percent_min": 20, "disability_percent_min_illness": 60, "period_from": "1996-12-24", "period_to": "2006-01-01"})
    n.covered("čl. 3 st. 6", "The three dashes (conscript, cadet, reservist) are the addressee's cases, all named in the action.")
    a("čl. 4 st. 1", "definition", "family of a killed, deceased or missing veteran", "the family of a person killed, deceased or missing in the conditions and circumstances of čl. 2 and čl. 3 st. 1 to 4, or who died by 23. 12. 1996 of a wound, injury, illness or its worsening of those "
      "circumstances", values={"died_by": "1996-12-23"}, refs=["čl. 2", "čl. 3 st. 1", "čl. 3 st. 2", "čl. 3 st. 3", "čl. 3 st. 4"])
    a("čl. 4 st. 2", "permission", "family of a killed or deceased peacetime military invalid", "have certain rights in the conditions and manner valid for the family of a deceased war invalid", refs="čl. 3 st. 6")
    a("čl. 5", "definition", "regulations on defence", "set who is a member of the armed forces, a military person, what military service and doing military duty for defence are, and all other matters of the status of members of the armed forces")
    a("čl. 6", "permission", MVI, "become a war invalid, the disability then set by the total bodily damage on both grounds", "later meets the conditions for the status of war invalid through part in the armed forces")
    a("čl. 8", "permission", RVI, "have the rights: 1. personal invalidity benefit; 2. allowance for care and help of another person; 3. orthopaedic allowance; 4. other rights of part VI", refs=["čl. 12", "čl. 13", "čl. 15", "čl. 26"])
    n.covered("čl. 8", "The action lists every item.")


def invalids(n):
    a = n.add
    a("čl. 9 st. 1", "definition", "groups of military disability", "war invalids are sorted into groups by the degree of bodily damage expressed as a percentage", refs="čl. 10")
    a("čl. 9 st. 2", "obligation", COMM, "set the percentage of disability in proportion to the bodily damage that follows from the wound, injury or illness incurred in the circumstances of the Law, or where those circumstances worsened an illness", refs=RULE_PERCENT)
    a("čl. 9 st. 3", "definition", "status of war invalid", "can be gained only by bodily damage from a wound or injury incurred in the circumstances of čl. 3 that left visible traces",
      "read with čl. 3 and čl. 45, which also recognise illness", refs="čl. 3")
    a("čl. 9 st. 4", "definition", "visible traces (vidni tragovi)", "clearly visible traces on the surface of the body and visible damage of internal organs found by suitable diagnostic methods", refs="čl. 9 st. 3")
    a("čl. 9 st. 5", "obligation", COMM, "also count, in the percentage, bodily damage from: standard medicines; operations and other therapy for the wound, injury or illness, and wearing orthopaedic aids; psychosomatic damage and disorders manifested by 23. 12. 1997; loss or grave damage of a "
      "paired organ when the other was lost or gravely damaged by the war wound, injury or illness", values={"manifested_by": "1997-12-23"})
    percents = [100, 100, 90, 80, 70, 60, 50, 40, 30, 20]
    for g, p in zip("I II III IV V VI VII VIII IX X".split(), percents):
        a("čl. 10", "definition", f"group {g} of disability", f"war invalids with {p} % disability" + (" of the first degree, who need the care and help of another person for ordinary life" if g == "I" else ""),
          values={"group": g, "disability_percent": p}, item=g)
    n.covered("čl. 10", "One norm per row of the table, I to X.")
    a("čl. 11 st. 1", "obligation", COMM, "take a corresponding percentage of the whole bodily damage, by the nature and course of the illness, the length and weight of the war effort or the effort of service, and the other circumstances of the case",
      ["the damage follows from an illness that worsened in the circumstances of čl. 3, or from an illness that cannot reliably be said to be caused by them but whose worsening the war effort influenced", "at most 100 % of group II"],
      {"disability_percent_max": 100, "group_max": "II"}, "čl. 3")
    a("čl. 11 st. 2", "prohibition", COMM, "raise later the percentage set by a final decision under st. 1", "whatever the further worsening of the damage", refs="čl. 11 st. 1")
    a("čl. 12 st. 1", "definition", BENEFIT, "is set as a monthly amount by the group of military disability")
    a("čl. 12 st. 2", "definition", "base of the monthly benefits (osnovica)", "is 910,00 KM, changed and adjusted at the start of each year by a decision of the Government of the Federation under čl. 57",
      "in force from 15. 4. 2022; the adjusted amount is in the Government's decisions", {"amount_km": 910}, "čl. 57 st. 3")
    for g, p in zip("I II III IV V VI VII VIII IX X".split(), [100, 73, 55, 43, 32, 18, 13, 7, 6, 5]):
        a("čl. 12 st. 3", "permission", RVI, f"receive a monthly personal invalidity benefit of {p} % of the base", f"group {g}", {"group": g, "benefit_percent_of_base": p}, [BASE, "čl. 10"], item=g)
    n.covered("čl. 12 st. 3", "One norm per row of the table, I to X.")
    a("čl. 13 st. 1", "permission", RVI, "have the allowance for care and help of another person", ["groups I to IV", "unable to meet basic needs of life without the help of another person"], {"group_max": "IV"}, RULE_CARE)
    a("čl. 13 st. 2", "definition", f"first degree of the {CARE}", "invalids of group I wholly unable to care for themselves and to do basic needs of life, who need constant care and help", values={"degree": 1}, item="1")
    a("čl. 13 st. 2", "definition", f"second degree of the {CARE}", "other invalids of group I, and invalids of groups II, III and IV with other bodily damage independent of the military disability that together with it equals the damage of an invalid of group I in the first degree", values={"degree": 2}, item="2")
    a("čl. 13 st. 2", "definition", f"third degree of the {CARE}", "invalids of groups II, III and IV whose inability equals that of an invalid of group I in the second degree", values={"degree": 3}, item="3")
    n.covered("čl. 13 st. 2")
    for i, (d, p) in enumerate((("first", 200), ("second", 140), ("third", 100)), 1):
        a("čl. 14", "permission", RVI, f"receive the {CARE} of {p} % of the adjusted base", f"{d} degree", {"degree": i, "benefit_percent_of_base": p}, [BASE, "čl. 13 st. 2"], item=f"-{i}")
    n.covered("čl. 14")
    a("čl. 15 st. 1", "permission", RVI, "have the orthopaedic allowance", "the medical commission found military disability from damage directly due to the wound, injury, illness or its worsening that caused an amputation of a limb, grave damage of a limb's function, loss of sight of both eyes or enucleation of one eye", refs=RULE_ORTHO)
    a("čl. 15 st. 2", "definition", f"degrees of the {ORTHO}", "the damage is sorted into three degrees by weight, kind and cause", values={"degrees": 3}, refs=["čl. 15 st. 1", RULE_ORTHO])
    for i, (d, p) in enumerate((("first", 29), ("second", 22), ("third", 17)), 1):
        a("čl. 16 st. 1", "permission", RVI, f"receive the orthopaedic allowance of {p} % of the base", f"{d} degree", {"degree": i, "benefit_percent_of_base": p}, [BASE, "čl. 15 st. 2"], item=str(i))
    n.covered("čl. 16 st. 1")
    a("čl. 16 st. 2", "permission", RVI, "receive the orthopaedic allowance of the first degree increased by 25 %", "several damages of the first degree", {"increase_percent": 25}, "čl. 16 st. 1")


def families(n):
    a = n.add
    fam = "family member (član porodice)"
    before = "of the death, or of the veteran's joining the armed forces"
    a("čl. 17", "definition", fam, "spouse; children born in or out of marriage", item="1")
    a("čl. 17", "definition", fam, "adopted children, and stepchildren who lived in a common household with the veteran or invalid", f"in the last year before the time {before}", {"household_years_min": 1}, item="2")
    a("čl. 17", "definition", fam, "parents and the adopter", item="3")
    a("čl. 17", "definition", fam, "stepfather and stepmother who lived in a common household with the veteran or invalid", f"at least three years immediately before the time {before}", {"household_years_min": 3}, item="4")
    a("čl. 17", "definition", fam, "grandfather and grandmother (father's and mother's side) who raised the person and lived with them in a common household", ["at least three years immediately before joining the armed forces", "no persons of items 1 to 4"], {"household_years_min": 3}, item="5")
    a("čl. 17", "definition", fam, "minor siblings, and siblings incapable of earning whose incapacity arose before the age of 15", ["lived with the person in a common household until the death or joining the armed forces", "no parents or closer family at the moment of claiming the family benefit"],
      {"incapacity_before_age": 15}, item="6")
    a("čl. 17", "definition", fam, "unmarried partner of an unmarried killed, deceased or missing veteran, who had a child with the veteran and lived with them in a common household",
      [f"at least one year before the time {before}", "the status proved before the competent court", "no marriage or non-marital union after the veteran's death"], {"household_years_min": 1}, item="7")
    n.covered("čl. 17")
    a("čl. 18", "definition", "common household (zajedničko domaćinstvo)", "a community of living, earning and spending the income")
    a("čl. 19", "permission", FAMILY, "have the rights: 1. family invalidity benefit; 2. increased family invalidity benefit; 3. help in case of death; 4. other rights of part VI", refs=["čl. 20", "čl. 23", "čl. 25", "čl. 26"])
    n.covered("čl. 19", "The action lists every item.")
    c20 = "čl. 20 st. 1"
    a(c20, "permission", "widow or widower", "have the family invalidity benefit", ["from the age of 45 (widow) or 60 (widower)", "before that age if the medical commission finds them permanently incapable of earning, or if the children's right has ended"],
      {"age_min_widow": 45, "age_min_widower": 60}, item="1")
    a(c20, "permission", "child, adopted child or stepchild", "have the family invalidity benefit", ["until the age of 15", "in schooling: until regular schooling ends, at most until the age of 25", "incapable of earning: while the incapacity lasts, if it arose before the age of 35"],
      {"age_max": 15, "age_max_schooling": 25, "incapacity_before_age": 35}, "čl. 37 st. 1", item="2")
    a(c20, "permission", "parent or adopter", "have the family invalidity benefit", "also where persons of items 1 and 2 have it", item="3")
    a(c20, "permission", "stepfather or stepmother", "have the family invalidity benefit", ["no person of item 3", "at least three years in a common household immediately before the death or joining the armed forces"], {"household_years_min": 3}, item="4")
    a(c20, "definition", "stepfather, stepmother and adopter", "have a better right than a parent who did not carry out parental duties under the law", "they meet the conditions for the family benefit", item="4")
    a(c20, "permission", "grandfather or grandmother", "have the family invalidity benefit", ["raised the person and lived with them in a common household at least three years immediately before joining the armed forces", "no persons of items 1 to 4"], {"household_years_min": 3}, item="5")
    a(c20, "permission", "sibling", "have the family invalidity benefit", ["a minor, or incapable of earning since before the age of 15", "lived with the person in a common household until the death or joining the armed forces", "no parents or closer family at the moment of claiming"], {"incapacity_before_age": 15}, item="6")
    a(c20, "permission", "unmarried partner of čl. 17 item 7", "have the family invalidity benefit in the conditions and manner set for the widow or widower", "no marriage or non-marital union after the veteran's death", refs="čl. 17", item="7")
    n.covered(c20)
    a("čl. 20 st. 2", "permission", SPOUSE, "have the family invalidity benefit as co-beneficiary with the children", ["the closer family is the spouse with one or more children of st. 1 item 2", "whatever the conditions of st. 1 item 1"], refs=c20)
    a("čl. 20a", "permission", "child of a šehid or killed veteran", "keep the status of family member and every other right set by the cantonal laws on supplementary rights, municipal or city rules and other rules", "also after the right to the family benefit ended")
    for i, p in enumerate((43, 55, 60, 65), 1):
        a("čl. 21 st. 1", "permission", "spouse and children (čl. 20 st. 1 items 1 and 2)", f"receive the family invalidity benefit of {p} % of the base", ("four or more" if i == 4 else ["one", "two", "three"][i - 1]) + (" family member" if i == 1 else " family members"),
          {"members" if i < 4 else "members_min": i, "benefit_percent_of_base": p}, [BASE, c20], item=str(i))
    n.covered("čl. 21 st. 1")
    a("čl. 21 st. 2", "permission", "widow or widower with no children", "receive the family invalidity benefit of 43 % of the base", values={"benefit_percent_of_base": 43}, refs=c20)
    a("čl. 21 st. 3", "permission", SPOUSE, "receive the family invalidity benefit of 43 % of the base", ["whatever the age", "no other income", "the children stopped being beneficiaries"], {"benefit_percent_of_base": 43}, c20)
    fam3 = ["lived with the invalid in a common household for the three years before the death (not required of children and of spouses with children, čl. 21 st. 6)"]
    a("čl. 21 st. 4", "permission", "family member of a deceased war invalid of groups I to IV", "have the family invalidity benefit in the manner and conditions of čl. 17, 20, 21 and 22", ["the invalid received the allowance for care and help of another person", *fam3], {"household_years_min": 3, "group_max": "IV"}, ["čl. 17", "čl. 20", "čl. 21", "čl. 22"])
    a("čl. 21 st. 5", "permission", "family member of a deceased war invalid of groups II to VII", "have the family invalidity benefit in the manner and conditions of čl. 17, 20, 21 and 22", ["the death follows from the wound, injury or illness for which the invalid had the personal benefit", *fam3], {"household_years_min": 3, "group_max": "VII"}, ["čl. 17", "čl. 20", "čl. 21", "čl. 22"])
    a("čl. 21 st. 6", "permission", "child of a deceased war invalid, and spouse with children with the invalid", "have the family invalidity benefit whatever the length of the common life", "the other conditions of st. 5 and 6 are met (as printed; since 90/17 the paragraphs meant are st. 4 and 5)",
      refs=["st. 5. i 6. ovog člana", "čl. 21 st. 4", "čl. 21 st. 5"])
    young = ["under 45, capable of earning and without children", "spouse of a killed veteran, or of a deceased war invalid who had the care allowance of čl. 13, whatever the cause of death"]
    a("čl. 21 st. 7", "permission", SPOUSE, "receive the family invalidity benefit of 43 % of the base", [*young, "no income from employment, a pension or an independent activity"], {"age_under": 45, "benefit_percent_of_base": 43}, "čl. 13")
    a("čl. 21 st. 7", "permission", SPOUSE, "receive the family invalidity benefit of 20 % of the base", [*young, "income from employment, a pension or an independent activity"], {"age_under": 45, "benefit_percent_of_base": 20}, "čl. 13")
    a("čl. 21a st. 1", "permission", "spouse or child (čl. 20 st. 1 items 1 and 2) of a deceased war invalid", "receive the family invalidity benefit of 50 % of the invalid's own benefit",
      ["invalid of groups II to VII whose death does not follow from the wound, injury or illness of the benefit, or of groups VIII to X", "not employed", "lived in a common household"], {"benefit_percent_of_invalids_benefit": 50}, c20)
    a("čl. 21a st. 2", "permission", "wife (supruga) of a deceased war invalid", "receive the family invalidity benefit of 50 % of the invalid's benefit", ["under 45", "not employed", "whatever the cause of death"], {"age_under": 45, "benefit_percent_of_invalids_benefit": 50})
    a("čl. 21b", "permission", "wife (supruga) of a deceased war invalid", "use the right of čl. 21a", "lived with the husband in a common household at least one year", {"household_years_min": 1}, "čl. 21a")
    a("čl. 21b", "permission", CHILD, "use the right of čl. 21a whatever the length of the common life", refs="čl. 21a")
    a("čl. 21c", "permission", "child without both parents", "have the family invalidity benefit in the amount of čl. 21 st. 1 until employment, at most until the age of 35", "unemployed and registered with the cantonal employment service", {"age_max": 35}, [c20, "čl. 21 st. 1"])
    for st, who, amount, cond in ((1, "one parent", 43, "unmarried killed veteran"), (2, "both parents", 50, "unmarried killed veteran"), (3, "one parent", 10, "married killed veteran; the parent has other monthly income"),
                                 (4, "both parents", 15, "the parents have other monthly income"), (5, "one parent", 43, "married killed veteran; no other income"), (6, "both parents", 50, "conditions of st. 5")):
        a(f"čl. 22 st. {st}", "permission", PARENT, f"receive the family invalidity benefit of {amount} % of the base ({who})", cond, {"benefit_percent_of_base": amount}, "čl. 22 st. 5" if st == 6 else ())
    a("čl. 22 st. 7", "permission", PARENT, "have the family invalidity benefit of st. 1 or st. 2", ["married killed, deceased or missing veteran who left no descendants", "the spouse does not use the benefit because of a new marriage or non-marital union, or the marriage ended before the veteran's death"], refs=["čl. 22 st. 1", "čl. 22 st. 2"])
    for who, p in (("one child", 35), ("two children", 45), ("three or more children", 55)):
        a("čl. 23 st. 1", "permission", "child of a killed, deceased or missing veteran without both parents", f"receive the benefit of čl. 21 increased by {p} % of the base", who, {"increase_percent_of_base": p}, "čl. 21")
    a("čl. 23 st. 2", "permission", FAMILY, "receive one family invalidity benefit of their choice, increased by 20 % of the base for each further killed person", "conditions met on account of two or more killed persons", {"increase_percent_of_base": 20})
    a("čl. 23 st. 3", "permission", PARENT, "receive the family invalidity benefit increased by 30 % of the base", "the only child was killed, or the parents have one or more children incapable of earning under čl. 20 st. 1 item 2", {"increase_percent_of_base": 30}, c20)
    a("čl. 24", "definition", SURVIVOR, "belongs to the beneficiaries in equal parts", "two or more family members use it")
    a("čl. 25 st. 1", "permission", "family member of a deceased war invalid", "receive a one-off help of 100 % of the base", ["they have the family invalidity benefit", "lived with the invalid in a common household until the death", "the right cannot be had on another ground"], {"benefit_percent_of_base": 100}, BASE)
    a("čl. 25 st. 2", "definition", "help in case of death", "only one person of st. 1 can have it, whatever the number of household members", refs="čl. 25 st. 1", values={"count_max": 1})


def other_rights(n):
    a = n.add
    a("čl. 26", "obligation", "authorities", "secure for persons of čl. 2, 3 and 4 fitting treatment in other rights and in honours, mindful of their contribution to the defence of BiH", refs=["čl. 2", "čl. 3", "čl. 4"])
    a("čl. 27 st. 1", "permission", "war invalids and their families, families of killed, deceased and missing veterans and of deceased war invalids", "have health care from compulsory health insurance", "the right cannot be had on another ground",
      refs=["Zakon o zdravstvenoj zaštiti Federacije BiH (fbih/zakon-o-zdravstvenoj-zastiti)", "Zakon o zdravstvenom osiguranju Federacije BiH (fbih/zakon-o-zdravstvenom-osiguranju)"])
    a("čl. 27 st. 2", "obligation", "competent cantonal body", "set by a special rule the procedure and manner of health care for uninsured persons", refs="Zakon o zdravstvenom osiguranju (fbih/zakon-o-zdravstvenom-osiguranju)")
    a("čl. 27 st. 3", "obligation", "competent cantonal body", "set by a special rule the criteria for treatment abroad of war invalids and of children of killed, deceased and missing veterans, by the medical indication", refs="Zakon o zdravstvenom osiguranju (fbih/zakon-o-zdravstvenom-osiguranju)")
    a("čl. 27 st. 4", "permission", RVI, "use an orthopaedic aid under the medical indication and the rules on it")
    a("čl. 27 st. 5", "obligation", "competent bodies", "see that a notice stands in visible places (hospitals, clinics, municipalities, courts, other public institutions) that war invalids and families of šehidi and killed veterans have priority without waiting", "the status is proved by the proper card")
    a("čl. 28 st. 1", "obligation", "Federal Employment Institute and cantonal employment services", "take measures in the programmes of active employment policy that secure special funds for more favourable co-financing of employment, self-employment, training, retraining and further qualification", "for persons of čl. 1 registered as unemployed in the Federation", refs="čl. 1")
    a("čl. 28 st. 2", "permission", PERSONS1, "have priority in the award of investment funds for farms and crafts", "registered as individual farmers or with a registered craft", refs="čl. 1")
    a("čl. 28a st. 1", "obligation", "federal, cantonal and city bodies, municipal services, administrative organisations, and public institutions and public companies founded by the Federation, a canton, a city or a municipality", "give priority to persons of čl. 1 in recruitment", refs="čl. 1")
    a("čl. 28a st. 2", "obligation", "companies and public companies in which the Federation has a majority share", "give the same priority in recruitment", refs="čl. 28a st. 1")
    a("čl. 28a st. 3", "obligation", "subjects of čl. 28a st. 1 and 2", "align their acts and adopt an implementing rule on priority in employment", "within 60 days of the entry into force of the Law (29/22: 15. 4. 2022)", {"deadline_days": 60}, ["čl. 28a st. 1", "čl. 28a st. 2"])
    a("čl. 29 st. 1", "obligation", CANTONS, "secure by their rules priority in the housing of the veteran population")
    order = ["children of killed, deceased or missing veterans without both parents, and war invalids of group I (100 %)", "families with two or more killed, deceased or missing veterans, and war invalids of group II (100 %)",
             "families of killed, deceased or missing veterans, and war invalids with 90, 80 and 70 %", "other war invalids"]
    for i, who in enumerate(order, 1):
        a("čl. 29 st. 2", "permission", who, f"have priority of rank {i} in housing and housing help", values={"rank": i}, item=str(i))
    n.covered("čl. 29 st. 2", "One norm per item; item 5 (demobilised veterans) was deleted by 29/22 čl. 15.")
    a("čl. 30", "obligation", "cantonal bodies", "secure by their rules other supplementary rights, first for the most endangered categories", "the text cites čl. 7, deleted by 29/22 čl. 2", refs="čl. 7")
    a("čl. 31", "permission", "war invalids, families of killed, deceased and missing veterans and of war invalids", "have a pension and a supplement to the pension in more favourable conditions", refs=PENSION)
    a("čl. 31a", "permission", RVI, "have a disability pension in the conditions of the pension law",
      ["incapable of earning, category I, only from bodily damage of the wound, injury or illness of the military disability", "special service counted double", "not insured when joining the armed forces"], refs=PENSION)
    pension = "in the amount of the lowest pension paid in December 2024 in the Federation, with every increase to the day the right is had, and adjusted further as pensions are"
    a("čl. 31b", "permission", RVI, f"have an old-age pension {pension}", "35 years of pension service, whatever the age", {"service_years_min": 35}, PENSION)
    a("čl. 31b", "permission", RVI, f"have an old-age pension {pension}", ["55 years of age", "at least 15 years of pension service"], {"age_min": 55, "service_years_min": 15}, PENSION)


def use_of_rights(n):
    a = n.add
    a("čl. 32 st. 1", "definition", "rights under this Law", "belong from the first day of the month after the claim", "unless this Law or a cantonal law provides otherwise")
    a("čl. 32 st. 2", "obligation", FIRST, "pay the monthly benefits in monthly amounts for the month before")
    a("čl. 32 st. 3", "permission", "peacetime military invalid and the family of čl. 4 st. 2", "have the rights of čl. 8, 19 and 25 in the conditions and manner of the Law", PIO_STALE, refs=["čl. 8", "čl. 19", "čl. 25", "čl. 3 st. 5", "čl. 3 st. 6", "čl. 4 st. 2"])
    a("čl. 32 st. 4", "obligation", FIRST, "pay the monthly benefits in the domestic currency")
    a("čl. 33 st. 1", "permission", f"{RVI}; {MVI}", "choose between the personal invalidity benefit under this Law and the money benefit for bodily damage under another regulation", "a right for the same bodily damage under another regulation", refs="čl. 3")
    a("čl. 33 st. 2", "permission", f"{RVI}; {MVI}", "choose the allowance for care and help under this Law only or under another regulation", "conditions met for that allowance or another personal right under other regulations", refs=["čl. 3", "čl. 13"])
    a("čl. 34 st. 1", "permission", BEN, "use the rights while the conditions of the Law for them last")
    a("čl. 34 st. 2", "obligation", BEN, "report every change that affects the use, extent or end of the rights", "within 15 days of the change", {"deadline_days": 15})
    a("čl. 34 st. 3", "obligation", FIRST, "start the procedure of its own motion at once, at most within 30 days of the report or of learning of the change, and decide on the end or change of the rights with effect from the first day of the month after the change", values={"deadline_days": 30}, refs="čl. 34 st. 2")
    a("čl. 34 st. 4", "prohibition", BEN, "transfer the rights to another person")
    a("čl. 35 st. 1", "definition", "rights from a wound, injury, illness or its worsening", "lapse three years after the entry into force of the Law or after the wound, injury, illness or worsening arose", values={"limitation_years": 3})
    a("čl. 35 st. 2", "obligation", MVI, "claim recognition of the status within three years of the wound, injury, illness or its worsening, or of the entry into force of the Law", PIO_STALE, {"deadline_years": 3}, ["čl. 3 st. 5", "čl. 3 st. 6"])
    a("čl. 35 st. 3", "definition", "help in case of death (čl. 25)", "lapses one year after the invalid's death", values={"limitation_years": 1}, refs="čl. 25")
    a("čl. 35 st. 4", "definition", "monthly benefits", "lapse three years after the last payment fell due", values={"limitation_years": 3})
    c = "čl. 36 st. 1"
    act = "have rights under this Law"
    a(c, "prohibition", "person who left a unit of the armed forces without leave of the competent command", act, "in any period", item="1")
    a(c, "prohibition", "person who wounded or injured themselves to avoid military duty", act, item="2")
    a(c, "prohibition", "person finally convicted of serious crimes against the constitutional order of BiH or the Federation, against humanity and international law, or against the armed forces", act, item="3")
    a(c, "prohibition", "family members of persons convicted of the acts of items 1, 2 and 3", act, item="4")
    n.covered(c)
    a("čl. 36 st. 2", "obligation", "Revision team for coordination (Revizorski tim za koordinaciju)", "check every certificate on which rights of persons of st. 1 items 3 and 4 or members of their families were founded", refs=c)
    c = "čl. 37 st. 1"
    right = "rights under this Law"
    a(c, "definition", right, "end by the death of the beneficiary", item="1")
    a(c, "definition", right, "end in the cases of čl. 36 when the judgment of the competent court is final", refs="čl. 36 st. 1", item="2")
    a(c, "definition", right, "end for children of čl. 20 st. 1 item 2 at the age of 15, or 25 in regular schooling", values={"age_max": 15, "age_max_schooling": 25}, refs="čl. 20 st. 1", item="3")
    a(c, "definition", right, "end for the spouse by marriage or a non-marital union", item="4")
    a(c, "definition", right, "end for a spouse who does not carry out parental duties toward the children", ["the spouse is physically and mentally healthy", "a decision of the guardianship body"], item="5")
    n.covered(c)
    det = "criminal proceedings for a crime of čl. 36 against the invalid or beneficiary"
    a("čl. 37 st. 2", "obligation", FIRST, "pay the family half of the benefit and of the orthopaedic allowance", [det, "while the person is in detention"], {"benefit_fraction_percent": 50}, "čl. 36")
    a("čl. 37 st. 2", "obligation", FIRST, "pay out the withheld half", [det, "the proceedings are finally discontinued, the person is acquitted, or the charge is rejected other than for lack of jurisdiction"], refs="čl. 36")
    a("čl. 37 st. 3", "permission", RVI, "have rights again, at the earliest from the first day of the month after the act of amnesty or pardon", "amnesty or pardon removed the legal consequences of the conviction")


def procedure(n):
    a = n.add
    a("čl. 38", "competence", "municipal service of the claimant's residence (nadležna općinska služba)", "decide in the first instance on the rights of the Law", "unless this Law or another regulation provides otherwise")
    a("čl. 39", "obligation", FIRST, "execute of its own motion the decisions on the benefits of čl. 8, 19 and 25", refs=["čl. 8", "čl. 19", "čl. 25"])
    a("čl. 40 st. 1", "obligation", FIRST, "keep complete records of beneficiaries and payments and send the Federal ministry monthly summary reports on the number of beneficiaries, the amounts and the payments")
    a("čl. 40 st. 2", "competence", MINISTER, "prescribe the manner of keeping the records, the deadline and the form of the report", refs="čl. 40 st. 1")
    a("čl. 41 st. 1", "definition", "first-instance decision recognising a benefit (personal, care, orthopaedic, family, increased family)", "is subject to revision")
    a("čl. 41 st. 2", "obligation", CANTON, "carry out the revision of first-instance decisions within three months of receiving the case", values={"deadline_months": 3})
    a("čl. 41 st. 2", "competence", CANTON, "in the revision give consent to the decision, change, annul or repeal it and decide the matter itself, or return the case for a new procedure")
    a("čl. 41 st. 3", "definition", "revision", "delays the execution of the decision")
    a("čl. 41 st. 4", "definition", "revision not carried out in three months", "counts as carried out and the consent as given", "no appeal was filed against the first-instance decision", {"deadline_months": 3})
    a("čl. 42 st. 1", "competence", "body for the protection of veterans and invalids of the Government of the Brčko District", "decide in the first instance for persons resident in the Brčko District")
    a("čl. 42 st. 1", "competence", MIN, "decide on appeals and in the revision for persons resident in the Brčko District")
    a("čl. 42 st. 2", "competence", "nearest cantonal body for the protection of veterans and invalids", "decide in the first instance for persons resident in Republika Srpska")
    a("čl. 42 st. 2", "competence", MIN, "decide on appeals and in the revision for persons resident in Republika Srpska")
    a("čl. 42 st. 3", "obligation", MINISTER, "set by a special act which cantons are competent for which municipalities", refs="čl. 42 st. 2")
    a("čl. 43 st. 1", "obligation", APPL, "prove by the evidence of čl. 44 that the wound or injury, or the death or disappearance of the person from whom the family derives the rights, arose in the circumstances of čl. 3", refs=["čl. 3", "čl. 44"])
    a("čl. 43 st. 2", "permission", APPL, "prove the circumstances in administrative proceedings under the law on administrative procedure", "the military documentation was destroyed by war, or the archive depot of the Ministry of Defence of BiH has no data on the unit", refs=["čl. 3", "čl. 4", "Zakon o upravnom postupku (fbih/zakon-o-upravnom-postupku)"])
    a("čl. 43 st. 3", "competence", MILITARY, "conduct the administrative proceedings of st. 2", "at the party's request", refs="čl. 43 st. 2")
    a("čl. 43 st. 4", "permission", APPL, "appeal against the decision or conclusion", "within 15 days of receiving it", {"deadline_days": 15}, "čl. 43 st. 3")
    a("čl. 43 st. 5", "definition", "appeal", "is filed with the Federal ministry through the first-instance body")
    a("čl. 43 st. 6", "definition", "decision of st. 4", "is subject to revision", "not a first-instance decision that refuses the claim", refs="čl. 43 st. 4")
    a("čl. 43 st. 7", "obligation", MIN, "carry out the revision within three months of receiving the case", values={"deadline_months": 3})
    a("čl. 43 st. 8", "competence", MIN, "in the revision give consent to the decision, change, annul or repeal it and decide otherwise, or return the case for a new procedure")
    a("čl. 43 st. 9", "definition", "appeal and revision", "delay the execution of the decision, that is the entry of the facts in the military records")
    a("čl. 43 st. 10", "obligation", MIN, "decide on the appeal and the revision by the same decision", "an appeal was filed")
    a("čl. 44", "obligation", RECORDS, "issue a certificate on the status (membership) and circumstances in which the person was wounded, injured, killed, died or went missing",
      ["on written military documentation or a final decision under čl. 43", "military persons, members of the police and other persons of the circumstances of čl. 3"], refs=["čl. 3", "čl. 43"])
    a("čl. 45", "competence", INST, "establish that an illness arose or worsened in the circumstances of čl. 3", "on an examination and on medical documentation of treatment in the war or within 90 days of discharge from the armed forces", {"days_max": 90}, "čl. 3")
    a("čl. 46", "obligation", "body deciding on the rights", "establish the military disability, the right to the care allowance, the orthopaedic allowance, incapacity to earn, and the cause of the invalid's death by the finding and opinion of the medical commissions of čl. 47",
      "the text cites čl. 21 st. 5 and 6; since 90/17 the paragraphs on the cause of death and the care allowance are st. 5 and st. 4", refs=["čl. 47", "član 21. st. 5. i 6. ovog Zakona", "čl. 21 st. 4", "čl. 21 st. 5"])
    a("čl. 47 st. 1", "definition", "first-instance medical commission", "has two members, medical specialists", values={"members": 2})
    a("čl. 47 st. 2", "definition", "second-instance medical commission", "has three members, at least two medical specialists", values={"members": 3, "specialists_min": 2})
    a("čl. 47 st. 3", "definition", "medical commission in the revision", "has three members, at least two medical specialists", values={"members": 3, "specialists_min": 2})
    a("čl. 47 st. 4", "obligation", MINISTER, "appoint a special medical commission for supervision and medical assessment, of three members, at least two medical specialists", values={"members": 3, "specialists_min": 2})
    a("čl. 47 st. 5", "competence", CANTON, "appoint the members of the commissions of st. 1 and 3 and set their seat, area and manner of work", "with the prior consent of the Federal minister", refs=["čl. 47 st. 1", "čl. 47 st. 3"])
    a("čl. 47 st. 6", "competence", MINISTER, "appoint the members of the commissions of st. 2 and 4 and set their seat, area and manner of work", refs=["čl. 47 st. 2", "čl. 47 st. 4"])
    a("čl. 47 st. 7", "obligation", f"{CANTON}; {MINISTER}", "also appoint deputies of the members")
    a("čl. 47 st. 8", "permission", f"{CANTON}; {MINISTER}", "engage a specialised medical institution for the work of all or some of the commissions", refs=["čl. 47 st. 5", "čl. 47 st. 6"])
    a("čl. 47 st. 9", "obligation", f"{CANTON}; {MINISTER}", "secure in the commissions the representation of the Bosniak and Croat peoples and their occasional replacement")
    a("čl. 47 st. 10", "obligation", CANTON, "bear the costs of the commissions of st. 1 and 3", refs=["čl. 47 st. 1", "čl. 47 st. 3"])
    a("čl. 47 st. 10", "obligation", MIN, "bear the costs of the commissions of st. 2 and 4", refs=["čl. 47 st. 2", "čl. 47 st. 4"])
    a("čl. 48 st. 1", "obligation", FIRST, "conduct of its own motion the procedure for a new decision", "the percentage of disability was set temporarily")
    a("čl. 48 st. 2", "definition", "new decision of st. 1", "takes effect from the first day after the temporary decision expires", refs="čl. 48 st. 1")
    a("čl. 48 st. 3", "definition", "invalid or beneficiary who does not come to the examination or otherwise prevents the commission's finding", "is deemed to have withdrawn the claim", refs="čl. 47")
    a("čl. 48 st. 4", "definition", "temporary right", "ends on the day to which it was set", "the case of st. 3", refs="čl. 48 st. 3")
    a("čl. 48 st. 5", "definition", "new decision on a repeated claim", "takes effect from the first day of the month after that claim", refs="čl. 48 st. 3")
    a("čl. 49 st. 1", "permission", RVI, "claim a new percentage of disability because of a change", ["two years after the final decision, for a wound or injury", "four years, for an illness"], {"waiting_years_wound": 2, "waiting_years_illness": 4})
    a("čl. 49 st. 2", "permission", RVI, "claim a new percentage before those periods end", "in connection with the disability: surgical removal of an organ, surgery on vital organs, decompensation of the heart, liver, lungs, kidneys or pancreas, paralysis of nerves, active tuberculosis, loss or grave damage of a paired organ", refs="čl. 49 st. 1")
    a("čl. 49 st. 3", "permission", RVI, "claim again after a refusal, once the periods of st. 1 pass from the refusal, or earlier in the cases of st. 2", refs=["čl. 49 st. 1", "čl. 49 st. 2"])
    a("čl. 49 st. 4", "permission", MVI, "keep the status and use the rights by the lower percentage", ["the right rests on an illness and was used at least five years", "the disability then fell below the percentage of čl. 3"], {"used_years_min": 5}, "čl. 3")
    a("čl. 50 st. 1", "permission", APPL, "appeal against the first-instance decision", "within 15 days of receiving it", {"deadline_days": 15})
    a("čl. 50 st. 2", "competence", MIN, "decide on the appeal against a first-instance decision")
    a("čl. 50 st. 3", "obligation", MIN, "decide on the revision and the appeal by the same decision", "an appeal was filed")
    a("čl. 50 st. 4", "definition", "appeal", "delays the execution of the decision")
    a("čl. 51 st. 1", "permission", APPL, "start an administrative dispute against the decision on the appeal")
    a("čl. 51 st. 2", "prohibition", APPL, "start an administrative dispute against a revision decision that annuls or repeals the first-instance decision and returns the case", "whether or not an appeal was filed")
    a("čl. 51 st. 3", "definition", "rights set in proceedings reopened at the party's motion", "belong from the first day of the month after the motion")
    a("čl. 52 st. 1", "definition", "finding of the revision commission (čl. 47 st. 3)", "can be a ground for reopening the procedure", "not used in the revision because it was given after the period of čl. 41", refs=["čl. 47 st. 3", "čl. 41"])
    a("čl. 52 st. 2", "definition", "finding of the special commission (čl. 47 st. 4) that differs from those of the other commissions", "is a ground for reopening the procedure", refs=["čl. 47 st. 1", "čl. 47 st. 2", "čl. 47 st. 3", "čl. 47 st. 4"])
    a("čl. 53 st. 1", "obligation", "bodies deciding on the rights", "apply the law on administrative procedure", "unless this Law provides otherwise", refs="Zakon o upravnom postupku (fbih/zakon-o-upravnom-postupku)")
    a("čl. 53 st. 2", "permission", "supervising body", "repeal by right of supervision a final decision that breaks the law", "within five years of the decision becoming final or of the entry into force of the Law, whichever is later", {"deadline_years": 5})
    a("čl. 54", "obligation", MIN, "supervise the carrying out of the Law and its bylaws, issue binding instructions, and directly supervise the use of the funds of the federal budget for the rights of the Law")
    a("čl. 55 st. 1", "obligation", MINISTER, "issue rules on the work of medical commissions, the percentage of military disability and its criteria, the care allowance, the orthopaedic allowance, the manner of payment, the records and the reports on funds spent",
      "within 30 days of the entry into force of the Law", {"deadline_days": 30}, [RULE_PERCENT, RULE_CARE, RULE_ORTHO, RULE_COMM])
    a("čl. 55 st. 2", "obligation", MINISTER, "issue binding instructions on setting and reckoning the benefits")
    a("čl. 55a st. 1", "obligation", MIN, "set up a single register made of the list of veterans and the list of beneficiaries financed from the federal budget")
    a("čl. 55a st. 2", "definition", "single register", "holds the data of čl. 2, data on beneficiaries, and the processing of data on all veterans and their money and other receipts as members of the veteran population", refs="čl. 2")
    a("čl. 55b st. 1", "obligation", CANTONS, "regulate the register of beneficiaries of the rights of čl. 7 and čl. 26 to 31 and of cantonal and municipal rights, and the publication of data of beneficiaries of supplementary rights paid from cantonal and municipal budgets", "čl. 7 was deleted by 29/22 čl. 2", refs=["čl. 7", "čl. 26", "čl. 31"])
    a("čl. 55b st. 2", "obligation", MIN, "set up, by electronic exchange of data with federal, cantonal, municipal and Brčko District bodies, a single register of beneficiaries at every level in the Federation and the Brčko District")
    a("čl. 55b st. 3", "obligation", MINISTER, "issue a rulebook on the single register", "within 30 days of the entry into force of the Law (90/17: 23. 11. 2017)", {"deadline_days": 30})


def money(n):
    a = n.add
    ret = "return the amount received"
    who = "person paid a benefit without a right to it"
    a("čl. 56 st. 1", "obligation", who, ret, "had it, or a higher amount, by incorrect data they knew or had to know were incorrect, or in another unlawful way", item="1")
    a("čl. 56 st. 1", "obligation", who, ret, "had it by not reporting changes that end or reduce a right, and knew or had to know of them", refs="čl. 34 st. 2", item="2")
    a("čl. 56 st. 1", "obligation", who, ret, "received more than the decision set", item="3")
    n.covered("čl. 56 st. 1")
    a("čl. 56 st. 2", "definition", "claim for the return", "lapses in the period of the federal law on limitation, counted from the day the decision that the payment was not due became final (items 1 and 2) or from the last wrong payment (item 3)", refs="čl. 56 st. 1")
    a("čl. 56 st. 3", "definition", "amount to return", "is at most what was received in the last three years, counted from the last payment without a right", values={"period_years_max": 3}, refs="čl. 56 st. 1")
    a("čl. 56 st. 4", "definition", "duty to return", "exists whether or not the decision recognising the right was annulled or repealed")
    a("čl. 56 st. 5", "obligation", "body whose error caused the wrong payment", "make good the funds and pay the amount to the account of the Federal ministry")
    a("čl. 57 st. 1", "definition", "funds for the rights of the Law", "come from the federal budget, cantonal budgets, municipal budgets and other income")
    n.covered("čl. 57 st. 1", "The action lists every dash.")
    a("čl. 57 st. 2", "obligation", "Federation of BiH (federal budget)", "secure the funds for the family, increased family and personal benefits, the orthopaedic allowance, the care allowance and the help in case of death")
    n.covered("čl. 57 st. 2", "The action lists every dash.")
    a("čl. 57 st. 3", "obligation", GOV, "decide the adjustment of the base of čl. 12 st. 2 in the way pensions are adjusted by the regulation on pension and disability insurance", "from 1. 7. 2024", {"from": "2024-07-01"}, [BASE, PENSION])
    a("čl. 57 st. 4", "prohibition", GOV, "lower the adjusted base", refs=["čl. 12", "čl. 57 st. 3"])
    a("čl. 57 st. 5", "obligation", FIRST, "apply a coefficient in reckoning and paying the monthly benefits, under the law on budgets", refs="Zakon o budžetima u Federaciji BiH (fbih/zakon-o-budzetima-u-federaciji-bosne-i-hercegovine)")
    a("čl. 57a", "obligation", "Federation of BiH (federal budget)", "secure the funds for the pensions of čl. 31a and 31b and refund them to the Federal pension institute", "until the beneficiary meets the conditions for a full old-age pension under the pension law", refs=["čl. 31a", "čl. 31b", PENSION])
    a("čl. 58 st. 1", "obligation", "body conducting the procedure", "bear its costs")
    a("čl. 58 st. 2", "prohibition", "body conducting the procedure", "charge a fee in the procedure")
    a("čl. 58 st. 3", "definition", "benefits under this Law", "are free of taxes and contributions")
    a("čl. 59", "obligation", "authorities", "apply the laws and bylaws in force to enforcement, inheritance and other matters the Law does not regulate")
    a("čl. 60 st. 1", "definition", "minor offence: fine of 1.000,00 to 3.000,00 KM", "the responsible person of the first-instance body who executes a decision subject to revision before the period for it ends, or without the reviser's consent", "unless this Law provides otherwise", {"fine_min_km": 1000, "fine_max_km": 3000}, "čl. 41")
    a("čl. 60 st. 2", "definition", "minor offence: fine of 1.000,00 to 2.000,00 KM", "the responsible person of the competent body that recognised a right in the revision contrary to the Law", values={"fine_min_km": 1000, "fine_max_km": 2000})
    a("čl. 60 st. 3", "definition", "minor offence: fine of 1.000,00 to 3.000,00 KM", "a member of the medical commission who gives a finding and opinion contrary to the Law and the rulebook, or another person who on purpose or by negligence issues a finding and opinion or a certificate with data they know or could know to be false",
      values={"fine_min_km": 1000, "fine_max_km": 3000}, refs="čl. 47")
    a("čl. 60 st. 4", "obligation", "competent body", "suspend at once the persons of st. 3", refs="čl. 60 st. 3")
    a("čl. 60 st. 4", "prohibition", "competent body", "appoint the persons of st. 3 to a commission or body of the same or similar competence", refs="čl. 60 st. 3")
    a("čl. 61", "obligation", BEN, "return the full amount", "the revision of certificates finds a fictitious record of membership of the armed forces")


def transitional(n):
    a = n.add
    a("čl. 62 st. 1", "definition", "payment of benefits under the earlier regulations", "ends on 31. 12. 2004", values={"until": "2004-12-31"})
    a("čl. 62 st. 2", "obligation", FIRST, "recognise the rights of beneficiaries who still meet the conditions from the first day of the month after 31. 12. 2004", refs="čl. 62 st. 1")
    a("čl. 62 st. 3", "definition", "payment of benefits under the earlier regulations to beneficiaries from the HVO", "ends when the treaty between BiH and Croatia on victims of war who were members of the HVO applies, at the latest on 31. 12. 2005", values={"until": "2005-12-31"}, refs=["čl. 62 st. 1", "čl. 62 st. 2"])
    a("čl. 62 st. 4", "definition", "payment of st. 3", "is made in the existing manner", refs="čl. 62 st. 3")
    a("čl. 63 st. 1", "obligation", FIRST, "issue new decisions of its own motion for beneficiaries who meet the conditions", "by 31. 12. 2004", {"deadline": "2004-12-31"})
    a("čl. 63 st. 2", "obligation", FIRST, "send the decisions of st. 1 for revision when the period for appeal ends", "at most three months after the decision", {"deadline_months": 3}, "čl. 63 st. 1")
    a("čl. 63 st. 2", "obligation", CANTON, "carry out the revision of the decisions of st. 1 within 12 months of the decision", values={"deadline_months": 12}, refs="čl. 63 st. 1")
    a("čl. 63 st. 3", "obligation", CANTON, "carry out the revision for beneficiaries of groups VIII to X within 12 months after the period of st. 2 ends", values={"deadline_months": 12}, refs="čl. 63 st. 2")
    a("čl. 63 st. 4", "definition", "revision of the decisions of st. 1, 2 and 3", "does not delay their execution in the period for issuing and revising them", refs=["čl. 63 st. 1", "čl. 63 st. 2", "čl. 63 st. 3", "čl. 41 st. 3"])
    a("čl. 64 st. 1", "obligation", MINISTER, "issue a regulation setting the territorially competent body for claims of persons resident outside the Federation and the conditions of payment to them")
    a("čl. 64 st. 2", "permission", "war invalids, families of killed, deceased and missing veterans and of deceased war invalids, and demobilised veterans, temporarily staying in the Federation", "keep the rights they had at the temporary stay after return to their earlier residence in Republika Srpska or the Brčko District", "under the Law")
    a("čl. 65 st. 1", "permission", "user of funds given as help to the State or a person for personal receipts of categories of the veteran population", "use them as the donor wishes")
    a("čl. 65 st. 2", "definition", "use of the funds of st. 1", "is regulated by a treaty of BiH and the donor's state", refs="čl. 65 st. 1")
    mins = "Federal ministry of defence and Federal ministry of the interior"
    a("čl. 66 st. 1", "obligation", mins, "form commissions that check and issue new certificates on the status, circumstances and manner of suffering of persons of čl. 2 st. 1, and deliver them to the first-instance body", ["commissions: within 15 days of the entry into force", "delivery: within 60 days of the claim"], {"deadline_days": 15, "delivery_days": 60}, "čl. 2 st. 1")
    a("čl. 66 st. 2", "obligation", FIRST, "decide on the end of the rights", ["within 30 days of getting the new certificate", "the person is not one of čl. 3 and 4"], {"deadline_days": 30}, ["čl. 3", "čl. 4", "čl. 66 st. 1"])
    a("čl. 66 st. 3", "obligation", mins, "finish the revision of the certificates by 31. 12. 2004", values={"deadline": "2004-12-31"}, refs="čl. 66 st. 1")
    a("čl. 67 st. 1", "obligation", "President of the Federation of BiH", "appoint a commission to follow the revision of čl. 66 st. 1", ["on the agreed proposal of the Government of the Federation", "within 15 days of the entry into force"], {"deadline_days": 15}, "čl. 66 st. 1")
    a("čl. 67 st. 2", "competence", REVISION, "directly inspect and check the new certificates and the findings and opinions of medical commissions on which rights rest")
    a("čl. 67 st. 3", "obligation", "President of the Federation of BiH", "have all three constituent peoples in the commission, with representatives of the Bosniak and Croat peoples in parity")
    a("čl. 67 st. 4", "obligation", REVISION, "finish the revision within 18 months of the entry into force", values={"deadline_months": 18})
    a("čl. 67 st. 5", "obligation", REVISION, "adopt a rulebook on its work within 15 days of its appointment", values={"deadline_days": 15})
    a("čl. 68", "obligation", FIRST, "decide claims for benefits filed before the entry into force under the conditions and in the manner of the Law")
    a("čl. 69 st. 1", "definition", "earlier laws on military invalids, families of fallen fighters and members of the defence forces", "stop applying to the persons of čl. 1, 2, 3 and 4 on the day the Law enters into force", refs=["čl. 1", "čl. 2", "čl. 3", "čl. 4"])
    a("čl. 69 st. 2", "definition", "earlier laws on military invalids, fighters of the National Liberation War, fighters of the Spanish war and holders of the Partisan and national hero honours", "stay in application for beneficiaries who had their rights by 6. 4. 1992", values={"acquired_by": "1992-04-06"})
    a("čl. 70", "definition", LAW, "enters into force on the day after its publication in Službene novine Federacije BiH (20. 6. 2004)", values={"in_force": "2004-06-20"})


def main() -> None:
    n = Norms()
    for part in (basics, invalids, families, other_rights, use_of_rights, procedure, money, transitional):
        part(n)
    n.write()


if __name__ == "__main__":
    main()
