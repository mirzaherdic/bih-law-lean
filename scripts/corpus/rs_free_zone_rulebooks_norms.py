"""Norms of the RS rulebooks on free zones 54/21 and 87/21, written by hand after reading each article (MH-2257).

A quote left out is the whole provision; `covers` writes a `covered` record: the action names every item of the list.
rs_free_zone_rulebooks.py builds norms.jsonl from them. Run it again after a change here."""
RULES = "this Pravilnik"
M = "ministry (Ministarstvo privrede i preduzetništva Republike Srpske)"
F = "founder of the free zone (osnivač slobodne zone)"
MC = "company managing the free zone (privredno društvo za upravljanje slobodnom zonom)"
R = "responsible person of the company managing the free zone (odgovorno lice)"
FORCE = "enters into force on the eighth day after publication in the Službeni glasnik Republike Srpske"


def n(article: str, modality: str, addressee: str, action: str, **more) -> dict:
    return {"article": article, "modality": modality, "addressee": addressee, "action": action} | more


INVEST = "criterion of the planned total investment (planirani obim ukupnih investicionih ulaganja)"
IMPACT = "criterion of the effect of the planned production and services on the development of an area (uticaj na razvoj određenog područja)"
JOBS = "criterion of the employment plan (plan zapošljavanja)"

NORMS = {
    "54/21": [
        n("čl. 1", "definition", RULES, "lays down the criteria for assessing the economic justification of founding a free zone and of changing its boundaries in the territory of Republika Srpska"),
        n("čl. 2", "obligation", M, "assess the economic justification of founding a free zone by five criteria: the planned total investment for the zone's work (1), the effect of the planned production of goods and "
          "supply of services in the zone on the development of an area (2), the plan of employment in the zone (3), the plan of transfer of modern technologies in the zone (4), the value of goods planned to be exported from the zone (5)",
          quote="Министарство привреде и предузетништва врши оцјену економске оправданости оснивања слободне зоне на основу сљедећих критеријума:",
          covers="the norm's action names all five criteria; each has its own norms on čl. 3 to 7"),
        n("čl. 3", "definition", INVEST, "is economically justified if the planned value of building infrastructure and facilities for the zone's work, of investment in equipment and of other investment, domestic and foreign, exceeds three million KM",
          values={"amount_over_km": 3000000}),
        n("čl. 3", "definition", INVEST, "is economically justified only if at least one million KM of the investment falls in the first year of the zone's work",
          conditions=["the total of over three million KM is planned"], values={"amount_min_km": 1000000, "period_years": 1},
          quote="од чега у првој години рада слободне зоне износи најмање један милион конвертибилних марака"),
        n("čl. 4", "definition", IMPACT, "is economically justified if the assessment is that item 1) or item 2) is met",
          quote="Критеријум утицај планираног обима производње робе и пружања услуга у слободној зони на развој одређеног подручја економски је оправдан ако се оцијени да:"),
        n("čl. 4 tač. 1", "definition", IMPACT, "is met where business in the free zone contributes to the development of an area, especially of insufficiently developed areas of Republika Srpska",
          conditions=["alternative to item 2)"]),
        n("čl. 4 tač. 2", "definition", IMPACT, "is met where business activities in the free zone have a positive effect on the development of businesses that work outside the zone's boundaries",
          conditions=["alternative to item 1)"]),
        n("čl. 5", "definition", JOBS, "is economically justified if what items 1) and 2) name is planned in the free zone",
          conditions=["the two items are separated by a comma, with no 'и' or 'или'"],
          quote="Критеријум план запошљавања у слободној зони економски је оправдан ако се у слободној зони:"),
        n("čl. 5 tač. 1", "definition", JOBS, "requires that at least 100 workers are planned to be employed in the free zone in the first two years of its work", values={"count_min": 100, "period_years": 2}),
        n("čl. 5 tač. 2", "definition", JOBS, "requires that employment of workers with higher qualifications and of persons registered with the Employment Institute of Republika Srpska (Zavod za zapošljavanje) is planned"),
        n("čl. 6", "definition", "criterion of the plan of transfer of modern technologies (plan transfera savremenih tehnologija)", "is economically justified if the purchase of assets for the business also covers equipment by which modern technologies are transferred"),
        n("čl. 7", "definition", "criterion of the value of goods planned to be exported (vrijednost robe koja se planira izvesti)", "is economically justified if at least 50 % of the total value of the goods produced that leave the free zone in a period of 12 months is planned to be placed abroad",
          values={"percent_min": 50, "period_months": 12}),
        n("čl. 8", "definition", "founding of a free zone (osnivanje slobodne zone)", "is economically justified if each criterion laid down in čl. 3 to 7 is assessed positively", refs=["čl. 3", "čl. 4", "čl. 5", "čl. 6", "čl. 7"]),
        n("čl. 9", "definition", "criteria for assessing economic justification (kriterijumi)", "apply also to a change of the free zone's boundaries"),
        n("čl. 10", "definition", RULES, FORCE, values={"days_after_publication": 8}),
    ],
    "87/21": [
        n("čl. 1", "definition", RULES, "lays down the content and the form of the Report on the business of a free zone"),
        n("čl. 2", "definition", "Report on the business of a free zone (Izvještaj o poslovanju slobodne zone)", "contains data on the founder and the managing company (1), on the free zone (2), on the results of business in the zone (3) and on the "
          "business of the managing company (4), a statement under full moral, material and criminal liability that the data are correct (5), and the signature and stamp of the managing company's responsible person and of the founder (6)",
          quote="Извјештај о пословању слободне зоне (у даљем тексту: Извјештај) садржи сљедеће групе података:",
          covers="the norm's action names all six groups of data; the form's norms are on Prilog"),
        n("čl. 3 st. 1", "obligation", F, "deliver the Report for the previous year to the Ministry of Economy and Entrepreneurship, through the managing company", conditions=["by the end of March of the current year"],
          values={"deadline_month_day": "03-31"}),
        n("čl. 3 st. 2", "obligation", F, "deliver the Report on the form printed in the Annex, which is part of this Pravilnik", conditions=["the text names no actor (passive)"], refs=["Prilog"]),
        n("čl. 4", "obligation", M, "check ex officio, with the Agency for Intermediary, Information Technology and Financial Services (APIF), the financial data on the users of the free zone and on the managing company stated in the Report"),
        n("čl. 5", "definition", RULES, FORCE, values={"days_after_publication": 8}),
        n("Prilog", "obligation", F + "; " + MC, "state in the form the data on the founder and the managing company: the founder's name and share in the founding capital, the company's name, seat, unique identification number (JIB) and "
          "contact of its responsible person, and the number of its workers on 31 December of the previous year",
          quote="ПОДАЦИ О ОСНИВАЧУ И ПРИВРЕДНОМ ДРУШТВУ ЗА УПРАВЉАЊЕ СЛОБОДНОМ ЗОНОМ"),
        n("Prilog", "obligation", F + "; " + MC, "state in the form the data on the free zone: name, area, number and date of the decision designating parts of the customs territory of BiH as the zone and of the decision that the conditions for "
          "starting work are met, and the surface of the zone (ha) and of its office, production and other premises (m²), in the corresponding unit of measure",
          quote="ПОДАЦИ О СЛОБОДНОЈ ЗОНИ (површина се изражава у одговарајућој мјерној јединици)"),
        n("Prilog", "obligation", F + "; " + MC, "state in the form, for each user of the free zone and in total, the results of business in the year: name, JIB, value of goods brought into the zone from abroad and from BiH, of goods produced in the zone, "
          "of produced goods exported and of those placed on the domestic market (KM), number of workers on 31 December of the previous year, code of the main activity and amount of foreign capital (KM)",
          quote="ПОДАЦИ О РЕЗУЛТАТИМА ПОСЛОВАЊА У СЛОБОДНОЈ ЗОНИ ЗА ___ ГОДИНУ"),
        n("Prilog", "obligation", F + "; " + MC, "state in the form the data on the managing company's business in the year: total income, total expenditure, profit and loss (KM), and the kind of services it supplied to the users",
          quote="ПОДАЦИ О ПОСЛОВАЊУ ПРИВРЕДНОГ ДРУШТВА ЗА УПРАВЉАЊЕ СЛОБОДНОМ ЗОНОМ У ___ ГОДИНИ"),
        n("Prilog", "obligation", R + "; " + F, "declare under full moral, material and criminal liability that the data given are correct, and sign and stamp the form",
          quote="Изјављујем под пуном моралном, материјалном и кривичном одговорношћу да су дати подаци тачни."),
        n("Prilog", "definition", "form of the Report (obrazac Izvještaja)", "does not contain the founder's stamp", conditions=["the founder of the free zone is one or more natural persons"],
          quote="У случају да је оснивач слободне зоне физичко лице или више физичких лица, образац Извјештаја о пословању слободне зоне не садржи печат оснивача."),
    ],
}
