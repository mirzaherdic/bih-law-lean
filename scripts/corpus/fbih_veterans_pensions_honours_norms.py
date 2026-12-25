#!/usr/bin/env python3
"""Writes norms.jsonl and coverage.jsonl of the two FBiH laws of fbih_veterans_pensions_honours.py (MH-1655).

  python3 scripts/corpus/fbih_veterans_pensions_honours_norms.py

The norms are written here by hand after reading each article. A quote left out is the whole provision, copied from
articles.jsonl; quote "3." is the list item printed so. Run it again after a rebuild: it overwrites both files.
"""
import json
import re

from fbih_veterans_laws_norms import BUDGET, CORPUS, GOV, MIN, MINISTER, PENSION, PIO, VET, Norms
from fbih_veterans_pensions_honours import HONOURS, RETIREMENT

OB, PE, DE, PR, CO = "obligation", "permission", "definition", "prohibition", "competence"
ZUP = "Zakon o upravnom postupku (fbih/zakon-o-upravnom-postupku)"
ZKZ = "Zakon o provođenju kontrole zakonitosti korištenja prava iz oblasti branilačko-invalidske zaštite (82/09, fbih/zakon-o-provodjenju-kontrole-zakonitosti-koristenja-prava-iz-oblasti-branilacko-invalidske-zastite)"
ZPH = f"Zakon o posebnim pravima dobitnika ratnih priznanja i odlikovanja i članova njihovih porodica (fbih/{HONOURS})"
OLD = "Zakon o potvrđivanju prava na prijevremenu starosnu penziju ostvarenu pod povoljnijim uvjetima (42/11, 37/12; not in corpus/)"
FMRSP = "Federal Ministry of Labour and Social Policy (Federalno ministarstvo rada i socijalne politike)"
PEN = "favourable pension (povoljna penzija)"
OLDB = "beneficiary of a pension under the earlier law (42/11, 37/12; čl. 3)"
LOWEST = "the lowest pension paid in the Federation in December 2024, adjusted by all increases due to the day of the award and later as the law on pension and disability insurance adjusts pensions"
FROM26 = "applies from 1. 1. 2026 (6/26); earlier wording in the edit list"
SPENT = "a time limit that has passed"


class Laws(Norms):
    def __init__(self, slug):
        super().__init__(slug)
        self.review = []

    def provision(self, article):
        name, st, item = re.fullmatch(r"(čl\. \d+[a-z]?)(?: st\. (\d+))?(?: tač\. ([a-z]))?", article).groups()
        paragraphs = self.text[name]
        text = paragraphs[int(st) - 1] if st else paragraphs[0]
        return next(x for x in text.split("\n") if x.startswith(f"{item}) ")) if item else text

    def item(self, article, label):
        """The list item of a provision printed '3. …'."""
        return next(x for x in self.provision(self.name(article)).split("\n") if x.startswith(label + " "))

    @staticmethod
    def name(short):
        m = re.fullmatch(r"(\d+[a-z]?)(?:-(\d+))?", short)
        return f"čl. {m[1]}" + (f" st. {m[2]}" if m[2] else "")

    def covered(self, article, note):
        name = self.name(article)
        self.review.append({"provision": name, "status": "covered", "norms": [r["id"] for r in self.out if r["article"] == name], "note": f"Read: {note}", "issue": "MH-1655"})

    def write(self):
        super().write()
        (CORPUS / self.slug / "coverage.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in self.review), encoding="utf8")


def table(n, article, where, who, group):
    """One norm per row: 'rank or post | coefficient'."""
    text = n.provision(article)
    if where:   # the rows of one lettered item
        text = text[text.index(f"\n{where}) "):]
        text = re.split(r"\n[a-z]\) ", text[1:])[0]
    for row in text.split("\n"):
        cells = row.split(" | ")
        if len(cells) == 2 and cells[1] != "Pripadajući koeficijent":
            conditions = [group]
            if row == "Kapetan | 1,8" and article.endswith("st. 3"):
                conditions.append("1,8 from 1. 1. 2026 (6/26 čl. 3); before, 1,5")
            n.add(article + (f" tač. {where}" if where else ""), DE, "coefficient of the pension (pripadajući koeficijent)", f"is {cells[1]} for the {who} '{cells[0]}'", conditions,
                  {"coefficient": float(cells[1].replace(",", "."))}, "čl. 6 st. 1", row)


def retirement(n):
    a = n.add
    a("1", DE, "this Law", "governs the right to early retirement on more favourable terms of former members of the armed forces of the Republic of BiH (Army of RBiH, HVO, HOS, interior ministry of RBiH and of HZHB), the base, calculation, payment, new calculation, procedure and funds")
    a("2-1", DE, "terms and categories of beneficiaries", "apply as set by the regulations in force when the favourable pension was gained, when the person was released from military service or when state service in the former Federal ministry of defence ended")
    a("2-2", DE, "terms and categories of beneficiaries of the police", "apply as the regulations on the police of RBiH and of HZHB set them", ["members of the police during the state of war who, in an immediate danger of war, did tasks for which ranks could be gained under the decrees named (RBiH 18/93, 21/95, 47/95; HZHB 6/93)"])
    a("3-1", PE, OLDB, "keep the pension gained or confirmed under the earlier law", "if that is more favourable to them (90/17)", refs=OLD)
    a("3-2", OB, PIO, "calculate the pension anew under this Law", "for beneficiaries of st. 1", refs="čl. 3 st. 1")
    a("3-3", OB, PIO, "calculate the pension anew on the monthly average of the pay, not revalued, of the last five years before the right was gained", "beneficiaries of čl. 4 item 5 (soldiers of the Armed Forces of BiH)", {"pay_years": 5}, "čl. 4",
      "Korisnicima prava iz člana 4. tačka 5. Zakona ponovo će se izvršiti preračun penzija na osnovu mjesečnog prosjeka nevaloriziranih plaća ostvarenih u posljednjih pet godina prije ostvarivanja prava na penziju.")
    a("3-3", DE, "pension of the beneficiaries of čl. 4 item 5", "is 55 % of the pension base for 20 years of pensionable service and 2 % more for each further full year, at most 75 %", values={"percent_of_pension_base": 55, "service_years": 20, "increase_percent_per_year": 2, "percent_of_pension_base_max": 75}, refs="čl. 4",
      quote="Visina penzije odrediti će se u postotku od penzijskog osnova prema dužini penzijskog staža i iznosi za 20 godina 55% od penzijskog osnova, a za svaku narednu navršenu godinu uvećava se za 2%, s tim da ne može iznositi više od 75% od penzijskog osnova.")
    a("4", PE, "members of the police", f"have a {PEN}", ["at least 12 months, not necessarily without a break, from 18. 9. 1991 to 23. 12. 1995 as commander, commanding officer or chief in the units and police bodies named",
      "claim by 1. 12. 2015 (čl. 14 st. 3)"], {"service_months_min": 12, "period_from": "1991-09-18", "period_to": "1995-12-23"}, "čl. 14 st. 3", n.item("4", "1."))
    a("4", PE, "members of the former Army of the Federation of BiH whose service ended in 2001; civil servants and employees of the former Federal ministry of defence released in 2002", f"have a {PEN}",
      ["40 years of age in the year of release", "20 years of pensionable service, of which three years (men) or two years (women) of effective service in the war counted double", "claim by 1. 12. 2013 (čl. 14 st. 3)"],
      {"age_min": 40, "service_years_min": 20, "war_service_years_min_men": 3, "war_service_years_min_women": 2}, "čl. 14 st. 3", n.item("4", "2."))
    three = n.item("4", "3.")
    a("4", PE, "members of the armed forces of the Republic of BiH (OSRBiH)", f"gain an old-age pension before the age of 65, at the amount of {LOWEST}", ["recognised part in the defence of BiH of at least three years", "did not desert", "at least 20 years of pensionable service", FROM26],
      {"defence_years_min": 3, "service_years_min": 20, "age_under": 65}, PENSION, three.split(" Starosna penzija iz ove tačke")[0])
    a("4", DE, "age for the old-age pension of item 3", "is 65 years less the time recognised as part in the defence of BiH, counted once", values={"age_base": 65, "defence_time_factor": 1}, quote="Starosna penzija iz ove tačke ostvaruje se tako da se od 65 godina života oduzima period koji je licu priznat u učestvovanju u odbrani Bosne i Hercegovine u jednostrukom trajanju.")
    a("4", DE, "age for the old-age pension of item 3", "is 65 years less twice the time recognised as part in the defence of BiH, the special war service then counting once as service", "20 years of pensionable service without the special war service counted double", {"age_base": 65, "defence_time_factor": 2, "service_years_min": 20},
      quote=three[three.index("Ukoliko korisnik iz ove tačke"):])
    a("4", PE, "war military invalids", f"have a pension at the amount of {LOWEST}", ["disability of 60 % or more", "the percentage of military disability was set only on the ground of a wound", FROM26], {"disability_percent_min": 60}, PENSION, n.item("4", "4."))
    a("4", PE, "soldiers of the Armed Forces of BiH", f"have a {PEN}", ["at least two years to 23. 12. 1995 in the Army of RBiH or the HVO", "in military service on 1. 1. 2010", "service ends under čl. 101 st. 1 c) of the law on service in the Armed Forces of BiH", "claim by 1. 12. 2013 (čl. 14 st. 3)"],
      {"war_service_years_min": 2}, ["Zakon o službi u Oružanim snagama Bosne i Hercegovine (88/05, 53/07, 59/09, 74/10, 42/12)", "čl. 14 st. 3"], n.item("4", "5."))
    n.covered("4", "each of the items 1. to 5. has its norm, item 3 three.")
    a("5", DE, "single base (jedinstvena osnovica) of the pensions under this Law", "is the guaranteed pension paid in December 2011, 414,30 KM", values={"amount_km": 414.3}, refs=PENSION)
    a("6-1", DE, "pension", "is the base of čl. 5 multiplied by the coefficient of st. 2 (army), 3 (police) or 4 (civil servants, employees and civilians)", refs=["čl. 5", "čl. 6 st. 2", "čl. 6 st. 3", "čl. 6 st. 4"])
    a("6-2", DE, "coefficient for members of the army", "goes by the personal rank or the rank of the post, whichever is more favourable when the right is first gained", "the tasks of the rank of the post were done for at least 12 months", {"service_months_min": 12}, "čl. 6 st. 1", n.provision("čl. 6 st. 2").split("\n")[0])
    table(n, "čl. 6 st. 2", None, "army rank", "members of the army")
    n.covered("6-2", "one norm for the rule and one for each of the 17 rows of the table.")
    a("6-3", DE, "coefficient for members of the police", "goes by the personal rank or the rank of the post when the right is gained", refs="čl. 6 st. 1", quote=n.provision("čl. 6 st. 3").split("\n")[0])
    table(n, "čl. 6 st. 3", None, "police rank", "members of the police")
    n.covered("6-3", "one norm for the rule and one for each of the 13 rows of the table.")
    table(n, "čl. 6 st. 4", "a", "post", "civil servants and employees retired from the Federal ministry of defence")
    table(n, "čl. 6 st. 4", "b", "post", "civilians in the service of the Army of the Federation of BiH")
    a("6-5", DE, "coefficient of holders of the highest war honours", "is raised by 1", "honours of the first group of čl. 5 (st. 3 as cited, st. 6 since 29/22) of the law on holders of war honours", {"coefficient_increase": 1}, ZPH)
    a("6-6", PE, "civil servants and employees of the Federal ministry of defence who came from the armed forces of RBiH; civilians in the service of the Army of the Federation", "use the coefficients for members of the Army of the Federation", "they hold a personal rank", refs="čl. 6 st. 2")
    a("6-7", DE, "pension of st. 1", "is reduced by 2 % for each full year missing to 40 years of pensionable service, at most by 30 %", values={"reduction_percent_per_year": 2, "reduction_percent_max": 30, "full_service_years": 40}, refs="čl. 6 st. 1",
      quote="Penzija iz stava (1) ovog člana se umanjuje za svaku punu godinu nedostajućeg penzijskog staža do punog penzijskog staža (40 godina) za 2%, a najviše do 30%")
    a("6-7", PR, PIO, f"set the pension after the reduction under {LOWEST}", FROM26, refs=PENSION, quote="iznos penzije nakon umanjenja ne može biti manji od iznosa najniže penzije isplaćene u decembru 2024. godine … usklađivanje penzija Zakonom o PIO")
    a("7-1", OB, PIO, "take the pensionable service set when the right was recognised", "new calculation for beneficiaries of čl. 3", refs="čl. 3")
    a("7-2", OB, PIO, "take the newly gained insurance service into account too", ["the beneficiary of čl. 3 entered employment", "the pension was not paid in that time"], refs="čl. 3")
    a("7-3", DE, "new calculation of the pension of st. 2", "is made on a claim, not ex officio", refs="čl. 7 st. 2")
    a("7-4", OB, PIO, "calculate the pension of a deceased beneficiary of čl. 3 under this Law and then set the new family pension", refs="čl. 3")
    a("9-1", PE, "only persons who have not gained the right to a pension under other regulations in the Federal institute", "have a pension under this Law", refs="čl. 9 st. 2")
    a("9-2", PE, "persons who were commanders of a battalion or higher, chiefs of staff or deputy commanders in units of brigade rank or higher; members of the police of čl. 4 item 1", "use the rights of this Law although they have a pension under other regulations",
      ["more favourable to them", "the duties of command were done for at least 12 months, not necessarily without a break"], {"service_months_min": 12}, ["čl. 9 st. 1", "čl. 4"])
    a("10-1", DE, "pension calculated under this Law", "is the statutory amount, paid with the coefficient 1", values={"payment_coefficient": 1})
    a("10-2", PE, "beneficiaries of 'čl. 1 st. 1'", "keep the amount of the pension in payment set before this Law", "the text cites čl. 1 st. 1 (90/17); čl. 1 has one paragraph, the earlier beneficiaries are in čl. 3 st. 1", refs=["čl. 1", "čl. 3 st. 1"])
    for item, day, c in (("a", "2018-01-01", 1.161), ("b", "2019-01-01", 1.32), ("c", "2020-01-01", 1.485)):
        a(f"10-3-t{item}", OB, PIO, f"pay the pension with the coefficient {str(c).replace('.', ',')} from {day}", ["beneficiaries of st. 2 and of 'čl. 1 st. 2' as cited (čl. 1 has one paragraph)", "restored over three years"], {"payment_coefficient": c, "applies_from": day}, ["čl. 10 st. 2", "čl. 1"])
    a("11-1", OB, PIO, "carry out the procedure ex officio and issue new decisions to the beneficiaries of čl. 3 whose control is finished", ["within 60 days of the entry into force", SPENT], {"deadline_days": 60}, ["čl. 3", ZKZ], n.provision("čl. 11 st. 1").split(" Za korisnike iz člana 3.")[0])
    a("11-1", OB, PIO, "issue provisional decisions to the beneficiaries of čl. 3 whose control is not finished, and decisions under this Law after it", ["within the same 60 days", SPENT], {"deadline_days": 60}, ["čl. 3", ZKZ], n.provision("čl. 11 st. 1")[n.provision("čl. 11 st. 1").index("Za korisnike iz člana 3."):])
    a("11-2", OB, MIN, "carry out the control of legality for the beneficiaries with provisional decisions", ["within 120 days of the entry into force", SPENT], {"deadline_days": 120}, ["čl. 11 st. 1", ZKZ])
    a("11-3", OB, OLDB, "deliver the documents needed for the new decisions", "on the request of the Federal institute", refs="čl. 3", quote=n.provision("čl. 11 st. 3").split(" Korisnicima prava")[0])
    a("11-3", OB, PIO, "set the new amount of the pension under this Law", "beneficiaries of čl. 3", refs="čl. 3", quote="Korisnicima prava iz člana 3. ovog zakona odredit će se novi iznos penzije u skladu sa odredbama ovog zakona.")
    a("11-4", DE, "payment of the pension under this Law to the beneficiaries of čl. 3", "is due from 1. 8. 2013", values={"applies_from": "2013-08-01"}, refs="čl. 3")
    restored = "the text cites 'čl. 2 ovog zakona', the čl. 2 of 90/17 (here čl. 10 st. 2 and 3)"
    a("11-5", OB, PIO, "restore the amount of the pension", ["on the beneficiary's claim, under the law on administrative procedure", restored], refs=["čl. 2", "čl. 10 st. 2", ZUP])
    a("11-6", DE, "right to the restored amount and its payment", "is due at the earliest from the entry into force of the law (90/17: 23. 11. 2017)", restored, {"applies_from": "2017-11-23"}, ["čl. 2", "čl. 10 st. 2"])
    a("12-1", OB, PIO, "issue a decision that the pension ends until the control of legality is finished", ["the beneficiary of čl. 3 did not deliver the documents, or has no valid ones", "the control must be finished within 120 days of the entry into force"], {"deadline_days": 120}, ["čl. 3", "čl. 11", ZKZ])
    a("12-2", PE, "beneficiary whose pension was ended (st. 1)", "appeal to the Federal institute", "within 15 days of receipt", {"deadline_days": 15, "deadline_from": "receipt of the decision"}, "čl. 12 st. 1")
    a("12-3", DE, "appeal", "does not stay the decision", refs="čl. 12 st. 2")
    a("12-4", OB, PIO, "issue a decision with the amount of the pension and pay it from the day the right was ended", ["the appeal shows that the appellant has the right", "within a further 15 days"], {"deadline_days": 15}, "čl. 12 st. 2")
    a("12-5", PE, "person who missed the time limits or could not deliver the documents for objective reasons", "have a further 15 days for the appeal", "the reasons are proved", {"deadline_days": 15}, "čl. 12 st. 2")
    a("13", CO, PIO, "conduct the procedure for the rights under this Law")
    a("14-1", DE, "procedure for a favourable pension", "begins on the claim of a party who holds to meet the conditions of čl. 4", refs="čl. 4")
    a("14-2", PE, "persons who met the conditions of the earlier law and missed its time limits", "claim the right under this Law", refs=OLD)
    a("14-3", OB, "claimants under čl. 4", "file the claim at the latest on 1. 12. 2013; persons of item 1 by 1. 12. 2015", ["no time limit for persons of items 3 and 4 (item 4 since 1. 1. 2026, 6/26)", SPENT], {"deadline_date": "2013-12-01", "deadline_date_police": "2015-12-01"}, "čl. 4")
    a("14-4", DE, "procedure under this Law", "follows the law on administrative procedure and the regulations on pension and disability insurance", "this Law sets nothing else", refs=[ZUP, PENSION])
    a("14-5", OB, PIO, "decide on the claim", "at the latest within 60 days of the claim", {"deadline_days": 60, "deadline_from": "filing of the claim"}, "čl. 14 st. 1")
    a("14-6", DE, "payment to persons of st. 1", "is due from 1. 1. 2014; for persons of čl. 4 item 5 from the day of the decision", values={"applies_from": "2014-01-01"}, refs=["čl. 14 st. 1", "čl. 4"])
    a("15-1", OB, "claimant under čl. 4 item 1 (member of the police)", "prove the conditions by a certificate of the interior body", refs=["čl. 4", "čl. 15 st. 3"])
    a("15-2", OB, "interior body issuing the certificate (organ unutrašnjih poslova)", "state in it the rank of čl. 6 st. 3 that fits the tasks of čl. 4 item 1 under the decrees on police ranks", refs=["čl. 15 st. 1", "čl. 6 st. 3", "čl. 4"])
    a("15-3", OB, GOV, "regulate the content, procedure and issuing of the certificate, the record and the issuing body", ["on the proposal of the Federal ministry of the interior", "within eight days of the entry into force"], {"deadline_days": 8}, "čl. 15 st. 1")
    a("15-4", CO, MIN, "issue the certificates of membership of the armed forces for persons of čl. 4 items 2 to 5, on a special form", "after a check of the data", refs="čl. 4")
    a("15-5", OB, GOV, "regulate the content, procedure and issuing of the certificate of st. 4", ["on the proposal of the Federal ministry for veterans", "within eight days of the entry into force"], {"deadline_days": 8}, "čl. 15 st. 4")
    a("16-1", DE, "funds for the pensions", "are half from the sub-account of čl. 126 of the law on pension and disability insurance and half from the budget of the Federation, and after the beneficiary meets the conditions for an old-age pension under that law, the budget refunds only the difference between the two pensions",
      values={"share_percent_pension_fund": 50, "share_percent_budget": 50}, refs=PENSION)
    a("16-2", OB, PIO, "calculate the budget funds by showing for each beneficiary only the difference between the service gained and the 40 years needed for an old-age pension, by years, percentages and money", values={"full_service_years": 40}, refs=PENSION)
    a("16-3", OB, PIO, "state in its decisions the amount paid under the pension regulations (50 % from the sub-account) and the amount that falls on the budget", values={"share_percent_pension_fund": 50}, refs=PENSION, quote=n.provision("čl. 16 st. 3").split("\n")[0])
    a("16-3", PR, PIO, "pay from the sub-account a pension higher than the coefficients of čl. 6", refs="čl. 6", quote=n.provision("čl. 16 st. 3").split("\n")[1])
    a("16-4", PR, "share of the sub-account of čl. 126 of the law on pension and disability insurance", "be increased in any case", refs="čl. 16 st. 1")
    five = n.provision("čl. 16 st. 5")
    a("16-5", OB, PIO, "calculate each month the funds for each beneficiary and deliver them to the Federal Ministry of Labour and Social Policy for control and approval", values={"interval_months": 1}, refs="čl. 16 st. 2", quote=five[:five.index(", nakon čega će")])
    a("16-5", OB, FMRSP, "deliver the calculation of the funds needed to the Federal Ministry of Finance for payment", "after its control and approval", quote="Federalno ministarstvo rada i socijalne politike obračun potrebnih sredstava dostavljati Federalnom ministarstvu finansija na uplatu")
    a("16-5", OB, "governing board of the Federal pension institute (Upravni odbor)", "propose to the Federal Ministry of Labour and Social Policy a correction of the payment coefficient", "the amount needed exceeds the funds in the budget", quote="Ukoliko iznos potreban za realizaciju ovog zakona premaši sredstva predviđena budžetom Federacije BiH, Upravni odbor Federalnog zavoda za penzijsko i invalidsko osiguranje će Federalnom ministarstvu rada i socijalne politike predložiti korekciju isplatnog koeficijenta")
    a("16-5", CO, GOV, "decide on the correction of the payment coefficient", "on the proposal of the ministry", quote="o čemu će na prijedlog resornog ministarstva odluku donijeti Vlada Federacije Bosne i Hercegovine")
    a("16-5", OB, "governing board of the Federal pension institute (Upravni odbor)", "set the payment coefficient so that it fits the funds available", "no decision within 30 days of the receipt of the proposal", {"deadline_days": 30, "deadline_from": "receipt of the proposal"}, quote=five[five.index("Ukoliko odluka o usklađivanju"):])
    a("16-6", OB, PIO, "set ex officio the pension under the pension regulations, the budget then paying only the difference, without a change of the amount under this Law", "the beneficiary meets the conditions for an old-age pension under the law on pension and disability insurance", refs=PENSION)
    a("16-7", PR, "yearly increase of the pensions under this Law", "exceed the rate of inflation (consumer price index) of the previous year", ["no pension may be under the lowest pension", "čl. 16a adjusts the pensions as the law on pension and disability insurance does (29/22): which rule governs is open"], refs=["čl. 16a", PENSION])
    a("16-8", DE, "pension of a beneficiary with no insurance service", "falls wholly on the budget of the Federation while it is used")
    a("16a", OB, PIO, "adjust and increase the pensions each year under the law on pension and disability insurance", "since 15. 4. 2022 (29/22); before, by the consumer price index and only for čl. 3 and čl. 4 item 5 (90/17)", {"interval_years": 1}, PENSION)
    a("17-1", OB, f"{PIO}, through the {FMRSP}", "report on the funds spent to the Federal Ministry of Finance, and that ministry to the Government", "under the law on budgets in the Federation", refs="čl. 16")
    a("17-2", OB, BUDGET, "secure part of the funds for the pensions at the position of the Federal Ministry of Labour and Social Policy")
    a("18-1", OB, PIO, "make good the wrong payments and pay them to the budget of the Federation", ["they come from its error", "they were secured in the budget"])
    a("18-2", OB, PIO, "report to the Government each month, through the ministry, on the beneficiaries whose right ended under čl. 12", values={"interval_months": 1}, refs="čl. 12")
    a("18-3", OB, GOV, "take the measures the law provides against persons who used the right by abuse, and those who made it possible, to the damage of the budget", "after the information of st. 2", refs="čl. 18 st. 2")
    a("19-1", CO, f"{FMRSP}; {MIN}", "supervise the carrying out of this Law", "the second ministry since 23. 11. 2017 (90/17)")
    a("19-2", CO, f"{FMRSP}; {MIN}", "supervise directly, through the competent inspection and in another way the law provides", refs="čl. 19 st. 1")
    a("19-3", OB, PIO, "allow both ministries and the competent inspections to inspect the cases, and follow their orders", refs="čl. 19 st. 1")
    a("20", OB, GOV, "form a Commission of eight members to inspect directly how rights are decided", "three members from the Federal Ministry of Labour and Social Policy, one each from the ministries for veterans, of the interior and of finance, two from the Government's General Secretariat", {"count": 8})
    fine = {"fine_min_km": 500, "fine_max_km": 5000, "fine_responsible_person_min_km": 500, "fine_responsible_person_max_km": 1500}
    who = "institution or other legal person (ustanova, odnosno drugo pravno lice)"
    for i, what in enumerate(("deny or limit the beneficiary's rights contrary to this Law", "enable a person without the right, or without it in that extent, to use it", "withhold data it must give, or give untrue data on an insured person", "fail to issue the decision within the time limits of this Law",
                              "give untrue data on the funds needed for the pensions that fall on the budget", "not allow inspection of the administrative decisions, not deliver data and files, or not follow the orders of the administrative inspection",
                              "not allow the Federal Ministry of Labour and Social Policy or the Commission to inspect the administrative decisions, or not deliver data and files", "not follow the instruction of the Federal Ministry of Labour and Social Policy"), 1):
        a("21-1", PR, who, what, "fine of 500 to 5.000 KM; the responsible person 500 to 1.500 KM (st. 4)", fine, "čl. 21 st. 4", n.item("21-1", f"{i}."))
    n.covered("21-1", "each of the items 1. to 8. has its norm with the fine of the lead-in.")
    a("21-2", PR, "natural person claiming a favourable pension", "enclose a document with untrue data that essentially affect the right and the amount", ["knew or could have known that the document holds untrue or incomplete data", "fixed fine"], {"fine_km": 1500})
    a("21-3", OB, "person of st. 2 who gained a pension", "return the whole amount received", "whether the decision was annulled or repealed", refs="čl. 21 st. 2")
    a("21-4", PR, "responsible person in the institution or other legal person", "commit the misdemeanours of st. 1", values={"fine_min_km": 500, "fine_max_km": 1500}, refs="čl. 21 st. 1")
    a("22", DE, "matters not regulated in this Law", "follow the law on pension and disability insurance", "its provisions are not contrary to this Law", refs=PENSION)
    a("23", OB, "use of the rights of čl. 3", "is subject to the revision of the law on the control of legality", refs=["čl. 3", ZKZ])
    a("23-2", OB, "use of the rights of čl. 4", "is subject to the regular control of čl. 19", "since 15. 4. 2022 (29/22); before, to the revision of st. 1", refs=["čl. 4", "čl. 19"])
    a("24", DE, "rights under this Law", "end when the conditions for them no longer exist")
    a("25", DE, "procedures begun on a claim before the entry into force", "are finished under this Law")
    a("26", DE, "nouns in one gender", "refer to both sexes")
    a("27", DE, "earlier law on confirming the right to an early old-age pension on more favourable terms", "ceases to be in force on 30. 5. 2013", values={"ends": "2013-05-30"}, refs=OLD)
    a("28", DE, "this Law", "enters into force on the day after its publication (30. 5. 2013)", values={"in_force": "2013-05-30"})


HOLDER = "holder of a war honour (dobitnik ratnog priznanja ili odlikovanja)"
SUP = "monthly money supplement (mjesečni novčani dodatak)"
FAMILY = "members of the immediate family of a killed, deceased or missing holder"
SERVICE = "municipal service for the protection of veterans and invalids (općinska služba)"
BRCKO = "competent department of the Government of the Brčko District (nadležni odjel Vlade Brčko Distrikta BiH)"
CANTON = "cantonal body for the protection of veterans and invalids (kantonalni organ uprave)"


def honours(n):
    a = n.add
    a("1", DE, "this Law", "governs the rights of holders of war honours and of members of families of killed, deceased and missing holders, members of the Army of RBiH, the HVO and the interior ministry, for military merit from 18. 9. 1991 to 23. 12. 1995",
      "honours awarded or handed over by 1. 2. 2000 (29/22)", {"period_from": "1991-09-18", "period_to": "1995-12-23", "awarded_to": "2000-02-01"})
    a("2-1", DE, HOLDER, "is a citizen of BiH with repeated courage and contribution in the period of čl. 1 who was awarded one of the honours listed: the badge Zlatni ljiljan, the orders of freedom, hero, liberation, the golden coat of arms and the golden lily, the medals of courage, victory, resistance and military merit, the police medal and stars, Srebreni štit, "
      "Red hrvatskog trolista, bana Jelačića, Nikole Šubića Zrinjskog, kneza Domagoja and hrvatskog pletera", refs="čl. 1")
    a("2-2", DE, "member of the family of a holder", "is a member of the immediate family of the holder, whenever the holder died", refs="čl. 2 st. 1")
    a("2-3", DE, "immediate family (uža porodica)", "is the spouse, children born in or out of marriage, adopted children and stepchildren, and the parents of an unmarried holder who left no offspring", refs="čl. 2 st. 2")
    a("3-1", PE, "persons of čl. 2 (holders and members of their families)", "have all the rights of the law on the rights of veterans and of other regulations on the protection of veterans and invalids", refs=["čl. 2", VET], quote=n.provision("čl. 3 st. 1").split(", kao i pravo na:")[0])
    equal = "under equal conditions, within the veterans' category the person belongs to (st. 2)"
    canton = "cantons set the right (čl. 4)"
    rights = ["care and help of another person, under the conditions of the law on the rights of veterans", "notice of the death in the public media, a burial with state honours and a grave where persons of merit are buried", "the costs of the burial and of a tombstone",
              "health care, treatment abroad and spa treatment in the extent set for military invalids", "priority in employment", "priority in the programmes of the employment services", "the money benefit during unemployment", "priority of enrolment in schools and free obligatory textbooks for regular schooling",
              "priority for scholarships and places in pupils' and students' homes", "priority in solving the housing question", "priority in the lease or purchase of business premises", "exemption from the fees for the advantage of a site, for the development of building land and for allotted city building land",
              "benefits in city transport", f"the {SUP}", "more favourable conditions of retirement"]
    for i, what in enumerate(rights, 1):
        a("3-1", PE, "persons of čl. 2 (holders and members of their families)", f"have the right to {what}", ([equal] if i in (5, 6, 8, 9, 10, 11) else []) + ([canton] if i < 14 else []),
          refs=["čl. 2", "čl. 4"] if i < 14 else ["čl. 2", "čl. 5"] if i == 14 else ["čl. 2", "čl. 13"], quote=n.item("3-1", f"{i}."))
    n.covered("3-1", "one norm for the rights of the other laws and one for each of the items 1. to 15.")
    a("3-2", DE, "priority under equal conditions (items 5, 6, 8, 9, 10 and 11)", "is priority within the veterans' category to which the person belongs (demobilised veterans, war military invalids, families of killed, deceased or missing veterans)", refs=["čl. 3 st. 1", "čl. 2"])
    a("4", OB, "cantons", "regulate the rights of čl. 3 items 1 to 13, by the beneficiary's last residence", ["within 90 days of the entry into force", SPENT], {"deadline_days": 90}, "čl. 3 st. 1")
    a("5-1", PE, HOLDER, f"have a {SUP} besides the pension, the pay or the unemployment benefit, or during unemployment", refs="čl. 2 st. 1")
    a("5-2", DE, f"base of the {SUP}", "is 730,00 KM", "since 15. 4. 2022 (29/22), then adjusted by st. 3 and 4", {"amount_km": 730}, "čl. 5 st. 3")
    a("5-3", OB, GOV, "adjust the base as the regulation on pension and disability insurance adjusts pensions", "since 1. 7. 2024 (60/24)", refs=["čl. 5 st. 4", PENSION])
    a("5-4", CO, GOV, "decide on the adjustment of the base", "from 1. 7. 2024", {"applies_from": "2024-07-01"}, "čl. 5 st. 3")
    a("5-5", PR, GOV, "lower the last adjusted base", refs="čl. 5 st. 2")
    first = "first group of honours: Zlatni ljiljan, Red hrvatskoga trolista, Orden slobode, Red bana Jelačića, Orden heroja oslobodilačkoga rata, Red Nikole Šubića Zrinjskog, Orden oslobođenja, Red kneza Domagoja s ogrlicom, Orden zlatnog grba sa mačevima, Orden zlatnog ljiljana (both wreaths), Medalja za hrabrost, pobjeda, otpora, za vojne zasluge, Policijska medalja za hrabrost, Zlatna policijska značka-zvijezda"
    a("5-6", DE, SUP, "is 50 % of the base", first, {"benefit_percent_of_base": 50}, "čl. 5 st. 1")
    a("5-7", DE, SUP, "is 25 % of the base", "Srebrena policijska zvijezda and Srebreni štit", {"benefit_percent_of_base": 25}, "čl. 5 st. 1")
    a("5-8", DE, SUP, "is 10 % of the base", "Red hrvatskog pletera", {"benefit_percent_of_base": 10}, "čl. 5 st. 1")
    a("5-9", PR, "bearers of an honour not awarded under čl. 1 and čl. 2 st. 1", "use the rights of this Law", refs=["čl. 1", "čl. 2 st. 1"])
    lost = "9/10 deleted the general rule that the family has or inherits the supplement"
    a("6-1", PE, "spouse of a killed, deceased or missing holder", f"have the {SUP}", ["whatever the age and income", lost], refs="čl. 5")
    a("6-2", PE, "children (born in or out of marriage, adopted, stepchildren) of a killed, deceased or missing holder", f"have the {SUP}", ["the conditions of čl. 20 st. 1 item 2 of the law on the rights of veterans", lost], refs=["čl. 5", f"{VET} čl. 20 st. 1"])
    a("6-3", PE, "parents of an unmarried killed, deceased or missing holder", f"have the {SUP} at the amount of čl. 5", "the holder left no offspring", refs="čl. 5")
    a("6-4", PE, "parents of a married killed, deceased or missing holder", f"have the {SUP} at the amount of čl. 5", ["no offspring", "the person of 'st. 2' as cited (the spouse, st. 1 since 9/10) has no right because of a marriage or a union out of marriage, or the marriage ended before the holder's death"], refs=["čl. 5", "čl. 6 st. 2", "čl. 6 st. 1"])
    a("6-5", OB, "Federal ministry for veterans (body deciding on the supplement)", f"set one {SUP} and divide it into equal parts", "two or more members of the immediate family meet the conditions", refs="čl. 5")
    a("7", PR, "beneficiary", f"use the {SUP} on more than one honour, which they choose")
    a("8-1", OB, "claimant (party)", f"file the claim for the {SUP} with the municipal service for the protection of veterans and invalids")
    a("8-2", OB, "persons of čl. 2 living in the Brčko District", "file the claim with the department of the District's Government for the protection of veterans and invalids", refs="čl. 2", quote="lica iz člana 2. ovog Zakona sa prebivalištem u Brčko Distriktu Bosne i Hercegovine zahtjev podnose odjelu Vlade Brčko Distrikta nadležnom za boračko-invalidsku zaštitu")
    a("8-2", OB, "persons living in Republika Srpska who have a disability benefit under the law on the rights of veterans", "file the claim with the cantonal body for the protection of veterans and invalids", refs=VET, quote="lica sa prebivalištem u Republici Srpskoj koja su korisnici prava na invalidninu na osnovu Zakona o pravima branilaca i članova njihovih porodica zahtjev podnose kantonalnom organu nadležnom za boračko-invalidsku zaštitu")
    a("8-2", OB, "persons living in Republika Srpska who have no disability benefit under the law on the rights of veterans", "file the claim with the Federal ministry for veterans", refs=VET, quote="a lica sa prebivalištem u Republici Srpskoj koja nisu korisnici prava na invalidninu na osnovu Zakona o pravima branilaca i članova njihovih porodica zahtjev podnose Federalnom ministarstvu za pitanja boraca i invalida odbrambeno-oslobodilačkog rata")
    lead = n.provision("čl. 9").split("\n")
    a("9", DE, "fact that a person holds a war honour", "is established by a certificate of the administrative body that keeps the official record", refs="čl. 2 st. 1", quote=lead[0])
    for body, what, line in (("competent service of the Presidency of BiH", "issue the certificate for war decorations", lead[1]), ("Federal ministry of defence", "issue the certificate for holders of war honours who were members of the Army of RBiH and the HVO", lead[2]),
                             ("Federal ministry of the interior", "issue the certificate for holders of war honours of the interior ministry", lead[3])):
        a("9", CO, body, what, refs="čl. 2 st. 1", quote=line)
    n.covered("9", "the rule and each of the three dashed items have their norms.")
    a("10-1", OB, f"{SERVICE}; {BRCKO}; {CANTON}", "obtain the documents and deliver them with a reasoned proposal to the Federal ministry for veterans", "within 30 days of the receipt of the claim", {"deadline_days": 30, "deadline_from": "receipt of the claim"})
    a("10-2", DE, f"decision on the right to the {SUP}", "rests on the claim, the documents and the reasoned proposal")
    a("10-3", CO, MIN, f"decide (odlukom) on the right to the {SUP}, the base and the percentage", refs="čl. 5")
    a("11-1", CO, MIN, f"issue the decision (rješenje) on the amount of the {SUP} and pay it", ["persons living in the Brčko District, and persons living in Republika Srpska who have no disability benefit under the law on the rights of veterans", "the text names no body for the others"], refs=["čl. 10 st. 3", "čl. 5", "čl. 6", VET])
    a("11-2", DE, SUP, "does not affect the unemployment benefit or the other rights of the persons of čl. 2 under other regulations", refs=["čl. 5", "čl. 6", "Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba (fbih/zakon-o-posredovanju-u-zaposljavanju-i-socijalnoj-sigurnosti-nezaposlenih-osoba)"])
    a("12-1", DE, "procedure for the rights under this Law", "follows the law on administrative procedure", "this Law sets nothing else", refs=ZUP)
    a("12-2", DE, "decision of čl. 10 st. 3 and decision of čl. 11", "are final in the administrative procedure", refs=["čl. 10 st. 3", "čl. 11"], quote="Odluka iz člana 10. stav 3. ovog Zakona i rješenje iz člana 11. ovog Zakona su konačni u upravnom postupku")
    a("12-2", PE, "party", "bring an administrative dispute before the competent court against the decisions of čl. 10 st. 3 and čl. 11", refs=["čl. 10 st. 3", "čl. 11"], quote="protiv njih se može pokrenuti upravni spor kod nadležnog suda")
    a("13-1", PE, HOLDER, "gain an old-age pension with 35 years of pensionable service whatever the age, or at the age of 55 with at least 15 years of service", ["under the conditions and in the manner of the law on pension and disability insurance", FROM26],
      {"service_years_min": 35, "age_min": 55, "service_years_min_at_age": 15}, ["čl. 2 st. 1", PENSION], n.provision("čl. 13 st. 1").split(", s tim da najniži")[0])
    a("13-1", PR, "body setting the pension", f"set it under {LOWEST}", FROM26, refs=PENSION, quote=n.provision("čl. 13 st. 1")[n.provision("čl. 13 st. 1").index("najniži iznos penzije"):])
    a("13-2", OB, BUDGET, "secure the money for the pensions of st. 1", refs="čl. 13 st. 1")
    a("14", OB, BUDGET, f"secure the funds for the {SUP}")
    a("14a", OB, "body calculating and paying the supplement (not named)", "apply a coefficient under the law on budgets in the Federation of BiH", refs="čl. 5")
    a("15-1", OB, f"{CANTON}; {SERVICE}; {BRCKO}", "keep records of the beneficiaries and of changes, and report on them to the Federal ministry for veterans", quote=n.provision("čl. 15 st. 1").split(", koje vodi centralnu")[0])
    a("15-1", OB, MIN, "keep the central record of beneficiaries under this Law", quote="koje vodi centralnu evidenciju o korisnicima prava prema ovom Zakonu")
    a("15-2", CO, MINISTER, "regulate how the records are kept, the time limit for the reports and their forms", refs="čl. 15 st. 1")
    a("16", DE, "rights under this Law", "run from the first day of the month after the claim and last while the conditions exist")
    a("17-1", DE, "rights under this Law", "cannot be gained and end in the cases of čl. 36 and 37 of the law on the rights of veterans", refs=[f"{VET} čl. 36", f"{VET} čl. 37"])
    a("17-2", PR, "persons who receive a pension or another benefit on the same ground from another state", "use the rights of čl. 5, 6 and 13", refs=["čl. 5", "čl. 6", "čl. 13"])
    a("17-3", OB, "beneficiary (korisnik prava)", "report every change that affects the use, extent or end of the right to the municipal service, or the department of the Brčko District, the cantonal body and the Federal ministry", "within 15 days of the change", {"deadline_days": 15, "deadline_from": "the change"}, quote=n.provision("čl. 17 st. 3").split(" Promjena utječe")[0])
    a("17-3", DE, "a change", "affects the right from the first day of the following month", quote="Promjena utječe na pravo od prvog dana narednog mjeseca po nastaloj promjeni.")
    a("17-4", OB, f"{SERVICE}; {BRCKO}; {CANTON}; {MIN}", "follow the changes that affect the right ex officio", "each within its competence")
    a("17-5", OB, "person paid a benefit under this Law without having the right", "return the amount received", "under the conditions of čl. 56 of the law on the rights of veterans", refs=f"{VET} čl. 56")
    a("18-1", OB, "administrative body, institution, public company or other user of public revenue that conducts the procedure", "bear the costs of the procedure")
    a("18-2", DE, "procedure for the rights under this Law", "is free of charges (taksa)")
    a("18-3", DE, SUP, "is a special supplement without the character of pay; no taxes and contributions are paid on it")
    a("19-1", PR, "institution, public company or other user of public revenue", f"not issue or not carry out the decision on the right to and the amount of the {SUP}", values={"fine_min_km": 1000, "fine_max_km": 3000}, refs="čl. 11")
    a("19-2", PR, "responsible person in an administrative body, administrative organisation, institution, public company or other user of public revenue", "commit the misdemeanour of st. 1", values={"fine_min_km": 1000, "fine_max_km": 2000}, refs="čl. 19 st. 1")
    a("20-1", CO, MIN, "supervise the carrying out of this Law and of the regulations under it")
    a("20-2", OB, MINISTER, "adopt the detailed regulations and instructions needed to apply this Law", "within 60 days of the entry into force", {"deadline_days": 60})
    a("21-1", OB, "Federal ministry of defence; Federal ministry of the interior", "check the war honours issued and the certificates on their holders", ["within 30 days of the entry into force", SPENT], {"deadline_days": 30}, "čl. 2")
    a("21-2", OB, "Federal minister of defence; Federal minister of the interior", "regulate the conditions, procedure and ground for issuing the certificates of čl. 9", refs="čl. 9")
    a("22-1", OB, GOV, "regulate by a decision the rights of bearers of the Partizanska spomenica 1941.")
    a("22-2", DE, "decision of st. 1", "applies from the entry into force of this Law", refs="čl. 22 st. 1")
    a("23", DE, "this Law", "enters into force on the eighth day after its publication and applies from 1. 1. 2006", values={"applies_from": "2006-01-01"})


def main() -> None:
    for slug, write in ((RETIREMENT, retirement), (HONOURS, honours)):
        n = Laws(slug)
        write(n)
        n.write()


if __name__ == "__main__":
    main()
