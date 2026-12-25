#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH rulebook on the medical commissions (fbih_medical_commissions.py; MH-1654).

  python3 scripts/corpus/fbih_medical_commissions_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl. Run it again after a rebuild: it overwrites both files.
"""
import fbih_medical_assessment_norms as base
from fbih_medical_commissions import ACT

base.ISSUE = "MH-1654"
RB = "this Rulebook"
COMM = "medical commission (ljekarska komisija)"
FIRST = "first-instance medical commission (ljekarska komisija u prvostepenom postupku)"
SECOND = "second-instance medical commission (ljekarska komisija u drugostepenom postupku)"
REVISION = "medical commission for the revision of first-instance findings (ljekarska komisija za reviziju nalaza i mišljenja)"
SUPERVISION = "medical commission for supervision and medical assessment (ljekarska komisija za nadzor i medicinsko vještačenje)"
CANTON = "cantonal administrative body for the protection of veterans and invalids"
BRCKO = "body for the protection of veterans and invalids of the Government of the Brčko District"
MINISTER = "Federal minister for veterans (federalni ministar)"
APPOINTING = "body appointing the medical commissions"
AUTHORITY = "competent authority (nadležni organ)"
LAW = base.VET_LAW
PERCENT = "Pravilnik o utvrđivanju procenta vojnog invaliditeta (41/04, fbih/pravilnik-o-utvrdjivanju-procenta-vojnog-invaliditeta)"
ORTHO = "Pravilnik o ortopedskom dodatku vojnih invalida (41/04, fbih/pravilnik-o-ortopedskom-dodatku-vojnih-invalida)"
CARE = "Pravilnik o dodatku za njegu i pomoć od strane drugog lica vojnih invalida (41/04, fbih/pravilnik-o-dodatku-za-njegu-i-pomoc-od-strane-drugog-lica-vojnih-invalida)"
MISSING = ("text of 2004: the amendments 29/11, 63/15, 22/16 and 44/18 and the later rulebooks 62/23 and 21/24 were not found and may have "
           "changed or ended this provision")


def main() -> None:
    n = base.Norms(ACT["slug"])

    def a(article, modality, addressee, action, conditions=(), values=None, refs=(), quote=None):
        conditions = [conditions] if isinstance(conditions, str) else list(conditions)
        return n.add(article, modality, addressee, action, [*conditions, MISSING], values, refs, quote)

    a("čl. 1", "definition", RB, "governs the manner of work, composition, seat and other matters of the medical commissions that give a finding and opinion in proceedings on rights under the law 33/04 on: the percentage of military disability, damage giving the orthopaedic allowance, the allowance for care and help, incapacity for earning; and the supervision of the medical assessment", refs=LAW)
    a("čl. 2 tač. 1", "competence", FIRST, "give the finding and opinion to the authority deciding in the first instance", refs=LAW)
    a("čl. 2 tač. 2", "competence", SECOND, "give the finding and opinion to the federal authority deciding in the second instance and in the statutory revision of čl. 42 of the law", refs=LAW)
    a("čl. 2 tač. 3", "competence", REVISION, "give the finding and opinion to the cantonal authority revising first-instance decisions", refs=LAW)
    a("čl. 2 tač. 4", "competence", SUPERVISION, "give the finding and opinion to the federal authority supervising the municipal services and cantonal authorities", refs=LAW)
    a("čl. 3", "obligation", COMM, "give findings on the percentage of military disability by the rulebook on that percentage and the principles of medical science", refs=["čl. 2", PERCENT])
    a("čl. 4", "obligation", COMM, "give findings on damage giving the orthopaedic allowance by the rulebook on that allowance, in line with the rulebook on the percentage of military disability", refs=["čl. 2", ORTHO, PERCENT])
    a("čl. 5", "obligation", COMM, "give findings on damage giving the allowance for care and help, and on its degree, by the rulebook on that allowance, in line with the rulebook on the percentage of military disability", "war invalid of groups I to IV", refs=["čl. 2", CARE, PERCENT])
    a("čl. 6", "obligation", COMM, "give findings on the incapacity for earning of family members by the principles of medical science", "family members of čl. 20 st. 1 tač. 1, 2 and 6 and čl. 23 st. 3 of the law", refs=["čl. 2", LAW])
    a("čl. 7 st. 1", "prohibition", COMM, "give a finding and opinion when not sitting in full composition", refs="čl. 2")
    a("čl. 7 st. 2", "obligation", COMM, "give the finding and opinion by a majority of the votes of its members")
    a("čl. 7 st. 3", "obligation", "member of a medical commission", "give a separate opinion with reasons", "disagrees with the opinion of the majority")
    a("čl. 8 st. 1", "obligation", COMM, "give the finding and opinion on forms no. 1 and 2, part of the rulebook")
    a("čl. 8 st. 2", "obligation", COMM, "give a complete, clear and sufficiently reasoned finding and opinion with all facts that matter medically for a correct decision")
    a("čl. 8 st. 3", "definition", "reasons of a medical commission", "are complete when they state whether the form or degree of the damage is lighter, medium, pronounced, graver or gravest and describe the damage as the provision of the rulebook on the percentage does", refs=PERCENT)
    a("čl. 8 st. 4", "obligation", COMM, "give special reasons for the percentage of military disability", "the List of percentages sets a range for the damage", refs=PERCENT)
    a("čl. 9 st. 1", "obligation", FIRST, "give the finding and opinion at the written request of the authority deciding in the first instance", quote="Ljekarska komisija u prvostepenom postupku daje nalaz i mišljenje na pismeni zahtjev nadležnog organa koji rješava o pravima po Zakonu u prvom stepenu")
    a("čl. 9 st. 1", "obligation", SECOND, "give the finding and opinion at the written request of the competent federal authority", quote="ljekarska komisija u drugostepenom postupku – na pismeni zahtjev nadležnog federalnog organa")
    a("čl. 9 st. 2", "obligation", COMM, "pronounce on the facts and circumstances named in the written request, having regard to the documents in the case file sent with it", "request under st. 1", refs="čl. 9 st. 1")
    a("čl. 10", "obligation", REVISION, "give the finding and opinion at the written request of the cantonal authority and pronounce on the facts and circumstances named in it")
    a("čl. 11", "obligation", FIRST, "give the finding and opinion on the basis of a direct examination of the person and of medical and other documents", refs=["čl. 3", "čl. 4", "čl. 5", "čl. 6"])
    a("čl. 12 st. 1", "obligation", f"{SECOND}; {REVISION}", "give the finding and opinion as a rule on the basis of a direct examination and of the documents of the first-instance procedure", refs="čl. 11",
      quote="daju nalaz i mišljenje, po pravilu na osnovu neposrednog pregleda lica iz člana 11. ovog pravilnika i na osnovu medicinske i druge dokumentacije prikupljene u prvostepenom postupku")
    a("čl. 12 st. 1", "permission", f"{SECOND}; {REVISION}", "give the finding and opinion without a direct examination", ["it finds the examination not needed", "not for the allowance for care and help (st. 2)"], refs="čl. 12 st. 2",
      quote="Ta komisija može nalaz i mišljenje dati i bez neposrednog pregleda lica, ako nađe da takav pregled nije potreban.")
    a("čl. 12 st. 2", "obligation", f"{SECOND}; {REVISION}", "give the finding on damage giving the allowance for care and help, and on its degree, after examining the invalid", "war invalid of groups I to IV")
    a("čl. 12 st. 3", "obligation", f"{SECOND}; {REVISION}", "ask for the medical documents to be completed", "it finds the documents of the first-instance commission incomplete", refs=["čl. 12 st. 1", "čl. 12 st. 2"])
    a("čl. 13", "competence", SUPERVISION, "supervise and medically assess the findings and opinions of the other three commissions", "at the request of the head of the federal administrative body for the protection of veterans and invalids", refs=["čl. 2 tač. 1", "čl. 2 tač. 2", "čl. 2 tač. 3"])
    a("čl. 14", "permission", COMM, "give an opinion on the basis of the diagnosis, history of illness and the like of the medical institution, temporarily, up to one year", "the person is in inpatient treatment", {"validity_years_max": 1}, "čl. 2")
    a("čl. 15", "permission", "person who for a long time cannot move independently because of health", "be examined at home", "on the proposal of the competent authority in the Federation", quote="Lice koje zbog zdravstvenog stanja duže vrijeme nije sposobno da se samostalno kreće može, na prijedlog nadležnog organa u Federaciji BiH, biti pregledano u svom stanu.")
    a("čl. 15", "obligation", "physician, member of the medical commission", "carry out the examination at home", refs="čl. 2", quote="Pregled vrši ljekar - član ljekarske komisije iz člana 2. ovog pravilnika.")
    a("čl. 15", "obligation", COMM, "give the finding and opinion on the basis of the finding and report of the member who examined the person at home", quote="U takvom slučaju ljekarska komisija daje nalaz i mišljenje na osnovu nalaza i izvještaja ljekara – člana komisije koji je izvršio pregled.")
    a("čl. 16 st. 1", "obligation", COMM, "give the finding and opinion on the basis of the examination, diagnosis and report of a physician of the relevant specialty or the report of a health institution", "the person has residence abroad", refs=["čl. 3", "čl. 4", "čl. 5", "čl. 6"])
    a("čl. 16 st. 2", "obligation", AUTHORITY, "send the person to the medical commission at once, that is to its first session", ["the person of st. 1 who filed a claim is staying in Bosnia and Herzegovina", "at that person's request"], refs="čl. 16 st. 1")
    a("čl. 16 st. 3", "obligation", COMM, "send the finding and opinion at once to the authority that sent the person of st. 2", refs="čl. 16 st. 2")
    a("čl. 17", "obligation", COMM, "send the person to obtain the finding of the health institution concerned", "it finds that an examination in a specialist institution or a more detailed medical testing is needed", refs="čl. 2")
    a("čl. 18", "obligation", COMM, "name the finding by the medical term in Latin and describe the damage in Bosnian or Croatian")
    a("čl. 19 st. 1", "obligation", COMM, "state the percentage in figures and letters and the group of military disability, with the provisions of the rulebook on the percentage", refs=PERCENT)
    a("čl. 19 st. 2", "obligation", COMM, "mark the disability as under 20 %", "the damage to the organism is not at least 20 %", {"disability_percent_under": 20})
    a("čl. 19 st. 3", "obligation", COMM, "mark the disability as 0 %", "the damage neither arose nor worsened under the conditions of čl. 3 of the law", {"disability_percent": 0}, LAW)
    a("čl. 20 st. 1", "obligation", COMM, "state the degree of the damage with the provision of the rulebook on the orthopaedic allowance", "the damage gives the orthopaedic allowance", refs=ORTHO)
    a("čl. 20 st. 2", "obligation", COMM, "give reasons for the finding and opinion", "the damage does not give the orthopaedic allowance")
    a("čl. 21 st. 1", "obligation", COMM, "state the degree of the allowance for care and help with the provisions of the rulebooks on that allowance and on the percentage, and describe the damage fully", "war invalid of groups I to IV", refs=[CARE, PERCENT])
    a("čl. 21 st. 2", "obligation", COMM, "give reasons for the finding and opinion with a full description of the damage", ["war invalid of groups II to IV", "the damage does not give the allowance for care and help"])
    a("čl. 22", "obligation", COMM, "tell the person examined the finding and opinion right after the examination", "unless further consultations are needed")
    a("čl. 23", "obligation", COMM, "keep a record of findings and opinions in the Book of findings and opinions (form no. 3, part of the rulebook)")
    a("čl. 24 st. 1", "competence", CANTON, "appoint the first-instance and the revision commissions and set their seat, area and pay", "with the prior consent of the Federal minister", refs=["čl. 2 tač. 1", "čl. 2 tač. 3"])
    a("čl. 24 st. 2", "competence", BRCKO, "appoint the first-instance commission and set its seat, area and pay", "with the prior consent of the Federal minister", refs="čl. 2 tač. 1")
    a("čl. 24 st. 3", "competence", MINISTER, "appoint the second-instance and the supervision commissions and set their seat, area and pay", refs=["čl. 2 tač. 2", "čl. 2 tač. 4"])
    a("čl. 24 st. 4", "permission", f"{CANTON}; {BRCKO}", "engage a specialised health institution for the work of all or some of the medical commissions", "when appointing the commissions of st. 1 and 2", refs=["čl. 24 st. 1", "čl. 24 st. 2"])
    ids = [a("čl. 25", "obligation", APPOINTING, "ensure the proportional representation of the Bosniak and Croat peoples in the medical commissions", refs="čl. 2",
             quote="Prilikom imenovanja ljekarskih komisija iz člana 2. stav 1. ovog pravilnika obezbijedit će se proporcionalna zastupljenost bošnjačkog i hrvatskog naroda")]
    for who, action, conditions, values, quote in (
        (FIRST, "has two members: one Bosniak and one Croat physician; the deputies in the same composition", (), (2, 1, 1),
         "ljekarsku komisiju iz člana 2 stav 1. tačka 1 ovog pravilnika čine dva člana:\n– 1 (jedan) ljekar Bošnjak i 1 (jedan) ljekar Hrvat, zamjenski članovi u istom sastavu;"),
        (SECOND, "has three members: two Bosniak and one Croat physician; the deputies the other way round", (), (3, 2, 1),
         "ljekarsku komisiju iz člana 2. stav 1. tačka 2. ovog pravilnika čine tri člana:\n– 2 (dva) ljekara Bošnjaka i 1 (jedan) ljekar Hrvat, a zamjenski članovi obrnuto."),
        (REVISION, "has three members: two Bosniak and one Croat physician; the deputies the other way round", "canton with a Bosniak majority of beneficiaries", (3, 2, 1),
         "ljekarsku komisiju iz člana 2. stav 1. tačka 3. ovog pravilnika čine tri člana:\n- u kantonima sa bošnjačkom većinom korisnika prava imenovat će se 2 (dva) ljekara Bošnjaka i 1 (jedan) ljekar Hrvat, a zamjenski članovi obrnuto,"),
        (REVISION, "has three members: two Croat and one Bosniak physician; the deputies the other way round", "canton with a Croat majority of beneficiaries", (3, 1, 2),
         "- u kantonima sa hrvatskom većinom korisnika prava imenovat će se 2 (dva) ljekara Hrvata i 1 (jedan) ljekar Bošnjak, a zamjenski članovi obrnuto,"),
        (SUPERVISION, "has three members: two Bosniak and one Croat physician; the deputies the other way round", (), (3, 2, 1),
         "ljekarsku komisiju iz člana 2. stav 1. tačka 4. ovog pravilnika čine tri člana:\n– 2 (dva) ljekara Bošnjaka, 1 (jedan) ljekar Hrvat, a zamjenski članovi obrnuto."),
    ):
        ids.append(a("čl. 25", "definition", who, action, conditions, dict(zip(("members", "bosniak_members", "croat_members"), values)), "čl. 2", quote))
    n.covered("čl. 25", "One norm for the lead-in and one for each composition in the list (the revision commission has two).", *ids)
    a("čl. 26", "definition", RB, "applies from the start of application of the law 33/04, also to the beneficiaries of its čl. 69 st. 2", refs=LAW)
    a("čl. 27", "definition", RB, "from the start of its application ends the rulebooks on the medical commissions under the earlier laws (Službeni list RBiH 2/92, 6/94, 13/94; Narodni list HR-HB 28/96)")
    a("čl. 28", "definition", RB, "enter into force on the day after publication in Službene novine Federacije BiH")
    n.write()


if __name__ == "__main__":
    main()
