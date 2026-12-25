#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the FBiH law on the Institute for medical assessment of health (MH-1954).

  python3 scripts/corpus/fbih_medical_institute_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl. Run it again after a rebuild: it overwrites both files.
"""
from fbih_medical_institute import SLUG
from fbih_veterans_laws_norms import GOV, INST, PENSION, PIO
from fbih_veterans_pensions_honours_norms import Laws

OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"
MB = "Institute (governing board; upravni odbor)"
SB = "Institute (supervisory board; nadzorni odbor)"
DIR = "Institute (director)"
USER = "user of the services (korisnik usluga)"
RULEBOOK = "Pravilnik o jedinstvenim kriterijima i pravilima postupka medicinskog vještačenja zdravstvenog stanja (63/21, fbih/pravilnik-o-jedinstvenim-kriterijima-i-pravilima-postupka-medicinskog-vjestacenja-zdravstvenog-stanja)"
HEALTH = "Zakon o zdravstvenoj zaštiti"
APPOINT = "propisi o ministarskim, vladinim i drugim imenovanjima u Federaciji BiH"
ZUP = "Zakon o upravnom postupku (fbih/zakon-o-upravnom-postupku)"
OLD = "Uredba o postupku medicinskog vještačenja i osnivanju Instituta za medicinsko vještačenje (17/06; not in corpus/)"
F14, F18, F22 = "since 12. 4. 2014 (26/14)", "since 2. 6. 2018 (40/18)", "since 8. 4. 2022 (25/22); earlier wording in the edit list"


class Law(Laws):
    def covered(self, article, note):
        super().covered(article, note)
        self.review[-1]["issue"] = "MH-1954"

    def listed(self, article, modality, addressee, actions, refs=()):
        """One norm per dash of a list, its quote the printed item."""
        items = [x[2:].rstrip(",;.") for x in self.provision(self.name(article)).split("\n") if x.startswith("- ")]
        if len(items) != len(actions):
            raise SystemExit(f"čl. {article}: {len(items)} items, {len(actions)} actions")
        for item, action in zip(items, actions):
            self.add(article, modality, addressee, action, refs=refs, quote=item)
        self.covered(article, f"each of the {len(items)} indents has its norm.")


def institute(n):
    a = n.add
    a("1", DE, "this Law", "establishes the institution for medical assessment in the Federation and governs its activity, the procedure of medical assessment, its relations with the users of the services and other questions, in the fields of pension and disability insurance, "
      "social protection, protection of children and invalids, civilian victims of war, protection of veterans and invalids, defence and other fields")
    a("2", DE, "medical assessment (medicinsko vještačenje)", "is the assessment of a permanent functional damage to the organism that cannot be removed by further medical rehabilitation and protection, for exercising rights under the law", F22, refs="čl. 1")
    a("3", DE, INST, "is the institution established for the medical assessment of čl. 1", refs="čl. 1")
    a("4-1", DE, INST, "is a legal person")
    a("4-2", DE, "regulations on institutions (propisi o ustanovama)", "apply to the establishment, registration and work of the Institute", "unless this Law provides otherwise")
    a("5-1", OB, INST, "have departments for the first-instance procedure in Sarajevo, Mostar, Tuzla, Zenica, Bihać and Livno", F22, {"count": 6}, quote="Institut ima odjeljenja za prvostepeni postupak medicinskog vještačenja u: Sarajevu, Mostaru, Tuzli, Zenici, Bihaću i Livnu")
    a("5-1", PE, INST, "organise the direct work of assessing physicians and commissions in other places or premises", ["as needed", "premises that health and social protection institutions can make available", F22],
      quote="prema potrebi može organizovati neposredan rad ljekara vještaka i komisija i u drugim mjestima, odnosno prostorijama, koje se mogu staviti na raspolaganje od strane zdravstvenih ustanova i ustanova socijalne zaštite")
    a("5-2", OB, INST, "have a department for the second-instance procedure with its seat in Sarajevo, organising its work as needed where there are first-instance cases", F22)
    a("5-3", DE, "departments of the Institute (odjeljenja)", "are not business units or branches of the Institute as a legal person; they are set up only to ease access for the users", F22)
    a("5-4", PE, INST, "organise special specialist examinations in its own premises or with health institutions", ["to check the medical documents or for additional examinations, for a more objective assessment", "in accordance with the law on health care", F22], refs=HEALTH)
    a("5-5", PE, INST, "engage external associates for the additional specialist examinations", F22, refs="čl. 5 st. 4")
    a("5-6", OB, INST, "respect the national representation of the employees", ["when organising the work of the assessing physicians and commissions of the first-instance and second-instance departments", "in accordance with the regulations in force", F22])
    a("6", DE, INST, "has its seat in Sarajevo", "the street address was deleted by 25/22")
    a("7-1", CO, INST, "govern by its Rules and general act the procedure and criteria of medical assessment, the forms issued in it and other questions of medical assessment", refs=["čl. 20", RULEBOOK])
    a("7-2", CO, GOV, "give consent to the Rules (Pravila) of the Institute, on the Institute's proposal")
    n.listed("8-1", CO, INST, ["do the medical assessment in the field of pension and disability insurance", "do the medical assessment in the field of social protection and the protection of children and invalids", "do the medical assessment in the field of the protection of civilian victims of war",
                              "do the medical assessment in the field of the protection of veterans and invalids (boračko-invalidska zaštita)", "do the medical assessment in the field of defence"])
    a("8-2", CO, INST, "do medical assessments for other fields and other medical assessments in accordance with the law", "at the request of a court or of other legal and natural persons")
    a("9", OB, INST, "apply in the assessment procedure the principles of uniform rules of procedure, uniform criteria by the list of the World Health Organization, economical and fast conduct, two instances, the highest level of medical expertise and other principles set by its Rules and general acts",
      "the provision names no body ('primjenjuju se')")
    n.covered("9", "the action lists all six principles.")
    a("10", OB, INST, "ensure a high level of professionalism and economy towards the users and assess at the highest level of medical doctrine, applying the principles of čl. 9", refs="čl. 9")
    a("11-1", OB, INST, "conclude contracts with the interested parties as users of the services, for the assessments of čl. 8", refs="čl. 8")
    p = n.provision("čl. 11 st. 2")
    a("11-2", OB, "competent cantonal ministries (nadležna kantonalna ministarstva)", "bear the costs of the first-instance assessment of čl. 8 st. 1", f"except pension and disability insurance ({F14})", refs="čl. 8 st. 1", quote=p[:p.index(", a u drugostepenom")])
    a("11-2", OB, "competent Federal ministry (nadležno federalno ministarstvo)", "bear the costs of the second-instance assessment of čl. 8 st. 1", "except pension and disability insurance (st. 3)", refs=["čl. 8 st. 1", "čl. 11 st. 3"], quote="u drugostepenom postupku troškove postupka snosi nadležno federalno ministarstvo")
    a("11-2", OB, "applicant (podnosilac zahtjeva)", "always bear the costs of the assessments of čl. 8 st. 2", refs="čl. 8 st. 2", quote="troškove iz stava 2. član 8. uvijek snose podnosioci zahtjeva")
    a("11-3", OB, PIO, "bear the costs of the first-instance and second-instance assessment in pension and disability insurance", ["unless an international treaty provides otherwise", F14], refs=["čl. 8 st. 1", "čl. 11 st. 6"])
    a("11-4", DE, "contract of st. 1", "governs the relations of the parties and other questions (kind of service, time limits of the assessment, manner of payment and others)", refs="čl. 11 st. 1")
    a("11-5", OB, INST, "apply its price list in force to assessments in pension and disability insurance", ["the provision names no body ('primjenjuje se')", F14], refs="čl. 26")
    a("11-6", PE, "insured person assessed; employer of the insured person", "bear the costs of the assessment", ["exceptionally, instead of the pension institute of st. 3", F18], refs="čl. 11 st. 3")
    a("12-1", OB, INST, "deliver the finding, assessment and opinion with the file to the user of the services", "except when the user is a natural person", refs="čl. 11")
    a("12-2", PE, USER, "demand a review (revizija) of the assessment", "in case of doubt in the assessment", refs="čl. 12 st. 1")
    a("12-3", OB, INST, "carry out the review of st. 2 in accordance with its general act", refs="čl. 12 st. 2")
    a("13-1", DE, MB, "is the managing organ of the Institute and has five members", values={"count": 5})
    a("13-2", DE, DIR, "is the executive organ of the Institute (organ rukovođenja)")
    a("13-3", DE, SB, "has three members", values={"count": 3})
    a("13-4", CO, GOV, "appoint and dismiss the members of the governing and supervisory boards and the director of the Institute")
    a("13-5", OB, GOV, "appoint and dismiss the organs of the Institute under the regulations on ministerial, government and other appointments and this Law", refs=APPOINT)
    a("13-6", OB, GOV, "respect the national representation of the employees when appointing the organs of the Institute", "in accordance with the regulations in force")
    n.listed("14", CO, MB, ["adopt the rules and general acts", "set the programme of work", "adopt the report on work", "adopt the financial plan and the annual accounts", "set the programme of development", "adopt the rulebook on work and other general acts needed for the work of the Institute",
                           "decide on all questions of the activity of the Institute, unless another organ of the Institute is authorised", "direct, control and assess the work of the director", "settle all questions of the relations with the founder",
                           "do other tasks under the law, other regulations and the Rules of the Institute"])
    n.listed("15", CO, SB, ["analyse the report on operations", "supervise the use of the means for work and inspect the annual report on operations and the annual accounts or the report on the carrying out of the financial plan", "inspect and check the orderly and lawful keeping of the books",
                           "supervise the lawfulness of the decisions of the director", "do other tasks under the law, other regulations, the Rules and other general acts of the Institute"])
    a("16-1", OB, "Institute (governing board and supervisory board)", "decide by a majority of the votes of the appointed members", "unless the Rules ask for two thirds (st. 2)", refs="čl. 16 st. 2")
    a("16-2", CO, "Rules of the Institute (Pravila Instituta)", "set the questions on which the boards decide by a two-thirds majority")
    n.listed("17", CO, DIR, ["organise and direct the work of the Institute", "represent the Institute towards third persons", "propose to the governing board measures for effective and lawful medical assessment", "propose the general acts to the governing board", "propose the plans of work and development",
                            "decide on the rights, duties and responsibilities of the employees", "answer for the lawfulness of the work of the Institute", "submit the report on financial operations", "do other tasks under the law, other regulations and the general acts of the Institute"])
    a("18", DE, "term of office of the members of the boards and of the director", "is four years; they may be appointed again", values={"mandate_years": 4})
    a("19", OB, GOV, "appoint to the boards and as director a person with a university degree of level VII, a distinguished expert with considerable work experience in the fields of čl. 1", "the provision names no body ('imenuje se'); the Government appoints (čl. 13 st. 4)", refs=["čl. 1", "čl. 13 st. 4"])
    a("20-1", DE, "Rules of the Institute (Pravila Instituta)", "are the basic general act of the Institute")
    a("20-2", OB, INST, "adopt also the rulebook on the criteria and procedure of medical assessment, the rulebook on work and other general acts needed for its work", refs=RULEBOOK)
    n.covered("20-2", "the action lists all three indents.")
    a("21", OB, INST, "work in public (rad Instituta je javan)")
    a("22", DE, "Rules and other general acts of the Institute", "contain closer provisions on the publicity of its work")
    a("23", DE, "information tied to the documents on which an assessment was made", "is exempt from the right of access to information, for the privacy of a third person", refs="Zakon o slobodi pristupa informacijama u Federaciji Bosne i Hercegovine (32/01)")
    a("24-1", OB, INST, "deliver to the Government of the Federation for each calendar year the programme of work for consent and the report on work for consideration and adoption", refs="čl. 14")
    n.covered("24-1", "the action has both indents.")
    a("24-2", OB, INST, "deliver other materials to the Government of the Federation", "at the Government's request")
    a("25", DE, "means for the work of the Institute", "come from fees for services done under čl. 11 st. 2, interest or income from the services, the budget of the Federation for the development of the Institute, in particular of functional diagnostics, and other sources under the Rules", refs="čl. 11 st. 2")
    n.covered("25", "the action lists all four sources.")
    a("26-1", DE, "price of the services of medical assessment", "is set by a price list of services")
    a("26-2", DE, "price list of services (cjenovnik usluga)", "contains the kinds of services of medical assessment and their prices")
    a("26-3", CO, MB, "set the price list", ["after agreement with the competent ministries of the cantons", "with the consent of the ministries of čl. 29"], refs="čl. 29")
    a("26-4", OB, INST, "deliver with the price list the elements on which the prices are set to those who give the opinion or consent of st. 3", refs="čl. 26 st. 3")
    a("26-5", CO, GOV, "give consent to the price list")
    a("27", OB, INST, "use the surplus of income over expenditure for improving and developing medical assessment", "in accordance with the law, other regulations and its general acts")
    a("28", OB, INST, "answer for its obligations with all its means")
    a("29", CO, "Federal ministries of labour and social policy, of health, for veterans, of justice and of finance", "supervise the lawfulness of the work of the Institute", "each within its competence")
    a("30", OB, INST, "take over the employees, premises, means, equipment, archive, acts, cases and other documents of the earlier Institute for medical assessment", "spent transitional rule of 2007", refs=OLD)
    a("31", DE, "medical assessments the Institute made under the decree 17/06", "count as made under this Law", "made from 30. 5. 2007 to the entry into force of this Law", {"period_from": "2007-05-30"}, OLD)
    a("31a-1", PE, "institutions and other legal entities where the person is to exercise rights", "start a review (revizija) of decisions that recognised rights on the ground of invalidity of category I and II", ["decisions under the regulations on pension and disability insurance", F18], refs=PENSION)
    p = n.provision("čl. 31a st. 2")
    cut = p.index(" Uvjeti, način")
    a("31a-2", PE, PIO, "request the review of st. 1 for an insured person with invalidity of category I", F18, refs="čl. 31a st. 1", quote=p[4:cut])
    a("31a-2", CO, "special regulation (poseban propis)", "govern in detail the conditions, manner and procedure for starting the review of this paragraph", ["the provision does not say who adopts it", F18], refs="čl. 31a st. 2", quote=p[cut + 1:])
    a("31a-3", PE, "employer (poslodavac)", "request the review of st. 1 for an insured person with invalidity of category II whom it employs", F18, refs="čl. 31a st. 1")
    a("31a-4", OB, INST, "give the finding, assessment and opinion in the review only on the medical documents in the file and on an examination of the insured person", ["invalids of category I and II", F18])
    a("31a-5", OB, PIO, "decide on the rights of the insured person in accordance with the Institute's finding in the review", ["on the ground of the regulations on pension and disability insurance", F18], refs=PENSION)
    a("31a-6", OB, PIO, "bear the costs of the review for invalids of category I", F18)
    a("31a-7", OB, "employer (poslodavac)", "bear the costs of the review for invalids of category II", F18)
    a("32", OB, INST, "adopt the rules and other general acts under this Law", "spent", {"deadline_days": 90, "deadline_from": "entry into force of the Law"})
    a("33", OB, INST, "apply the rules of administrative procedure in the assessment procedure", "for questions of procedure this Law does not govern", refs=ZUP)
    a("34", OB, INST, "be entered in the court register on the ground of this Law", "the provision names no body ('izvršit će se upis')")
    a("35", DE, "this Law", "enters into force on the eighth day after publication in Službene novine Federacije BiH", values={"days_after_publication": 8})


if __name__ == "__main__":
    law = Law(SLUG)
    institute(law)
    law.write()
