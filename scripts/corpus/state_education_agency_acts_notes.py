"""The acts of state_education_agency_acts.py: titles, sources, amending acts and notes for meta.json (MH-3006)."""

STANDARDS = "odluka-o-normama-kojima-se-odredjuju-minimalni-standardi-u-podrucju-visokog-obrazovanja-u-bosni-i-hercegovini"
DIPLOMA = "uputstvo-o-formi-i-sadrzaju-diplome-i-dodatka-diplome-koju-izdaju-akreditirane-visokoskolske-ustanove"
COMMISSION = "odluka-o-nacinu-formiranja-komisije-za-izbor-strucnjaka-za-ocjenu-i-reviziju-kvaliteta-visokoskolskih-ustanova"
CRITERIA = "odluka-o-kriterijima-za-izbor-strucnjaka-za-ocjenu-i-reviziju-kvaliteta-visokoskolskih-ustanova"
COMPETITION = "pravilnik-o-nacinu-provodjenja-javnog-konkursa-za-izbor-strucnjaka-za-ocjenjivanje-i-reviziju-kvaliteta-visokoskolskih-ustanova"
AGENCY = "zakon-o-agenciji-za-predskolsko-osnovno-i-srednje-obrazovanje"
SOCIAL_AID = "pravilnik-o-nacinu-ostvarivanja-prava-na-socijalnu-pomoc-osoba-kojima-je-priznata-medjunarodna-zastita-u-bosni-i-hercegovini"
PROTECTION = "pravilnik-o-nacinu-ostvarivanja-prava-na-obrazovanje-osoba-kojima-je-priznata-medjunarodna-zastita-u-bosni-i-hercegovini"

ISSUES = {   # date of the issue; id of the act page on sluzbenilist.ba (by slug where an issue has several acts); yu: the PDF has a YU font
    "88/07": {"date": "2007-11-20"},
    "86/09": {"date": "2009-11-03"},
    "100/11": {"date": "2011-12-19", "akt": "h4A34rGMbG0=", "yu": True},
    "42/17": {"date": "2017-06-13", "akt": "jpmScYoTohz4nh78h77VI="},
    "43/17": {"date": "2017-06-16", "akt": "rELQCohz4nh78h77AVZ5w="},
    "26/19": {"date": "2019-04-05", "akt": "MbpOT17hw3E="},
    "22/23": {"date": "2023-03-31", COMMISSION: "GvLvDWAsTPU=", CRITERIA: "OXkg6la7fohz4nh78h770=", COMPETITION: "ja3obdUVrxk="},
    "39/23": {"date": "2023-05-30", "akt": "2m2icgztz5k76kjn45hkom9s="},
    "36/26": {"date": "2026-05-22", "akt": "5UmYppWjPpA="},
}

EDITION = ("Text: the act page on sluzbenilist.ba, which says 'Ovaj akt nije unešen na bosanskom jeziku'; every line of the act was found in the free "
           "PDF of the whole issue (white space, quotation marks and dashes not compared).")
LISTS = ("No {what} in the act lists of Službeni glasnik BiH {years} (gazette_toc.py, read 2026-12-29); the issues whose page lists no act and whose "
         "PDF is not free are listed in corpus/sources/state--education.md.")
HEA = "director of the Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta with the consent of its Upravni odbor"
EXPERTS = " koji daju ocjenu i obavljaju reviziju kvaliteta i daju preporuke o akreditaciji visokoškolskih ustanova i studijskih programa"

ACTS = {
    AGENCY: {
        "title": "Zakon o Agenciji za predškolsko, osnovno i srednje obrazovanje", "issue": "88/07", "rank": "law", "articles": 18,
        "domains": ["Education"], "copy": "https://aposo.gov.ba/sadrzaj/uploads/Zakon-o-Agenciji.pdf",
        "joins": [("(u daljnjem tekstu:\nOdbor)", "(u daljnjem tekstu: Odbor)"), ("br.\n37/03)", "br. 37/03)")],
        "notes": [
            "Text: the copy published by the Agency itself (aposo.gov.ba, 'Zakoni i propisi'), in the Croatian language; a retyped text that ends with "
            "'PSBiH broj 123/07', 30. 10. 2007, not a gazette page. Not checked against the gazette: sluzbenilist.ba gives the PDF of 88/07 to "
            "subscribers only, and the page of the law on parlament.ba links no document.",
            "Printed so in the copy and kept: 'ne mogi biti', 'konstitiutivnog', 'samofinananciranje'.",
            "čl. 17 st. 1 repeals čl. 46–48 of the Okvirni zakon o osnovnom i srednjem obrazovanju u Bosni i Hercegovini (18/03).",
            LISTS.format(what="amending law", years="2007–2026"),
        ],
    },
    STANDARDS: {
        "title": "Odluka o normama kojima se određuju minimalni standardi u području visokog obrazovanja u Bosni i Hercegovini", "issue": "100/11",
        "articles": 3, "domains": ["Education"], "amending": ["26/19", "36/26"],
        "printed": [   # two footnotes the page runs into the titles they belong to; 26/19 replaced both passages
            ("U postupku akreditacije ispunjenost standarda 1.1 procjenjuje se ispunjenošću kriterija 1. Razvoj i strategija visokoškolske ustanove, "
             "te kriterija 2. Organizacija visokoškolske ustanove i sistem unutrašnjeg osiguranja kvaliteta.", ""),
            ("Premda Standardima i smjernicama za osiguranje kvaliteta u visokom obrazovanju u Bosni i Hercegovini međunarodna saradnja nije utvrđena "
             "kao poseban standard, u postupku akreditacije će se procjenjivati njena ispunjenost i to ispunjenošću kriterija 9.", "")],
        "notes": [
            f"Bylaw of the {HEA}, under the Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini čl. 48 al. 1.",
            "Not an official consolidated text: 100/11 with 26/19 (in force 8. 3. 2019, the day it was adopted) and 36/26 (in force the eighth day after "
            "22. 5. 2026) applied by amend.py, edits in scripts/corpus/amendments/state-" + STANDARDS + ".json. " + EDITION,
            "čl. I–III are the decision's points I–III as 26/19 replaced them; 'Prilog' holds the rules printed after the signature, cited whole or by "
            "paragraph. In its first part each criterion is one paragraph: the title line and its items below it.",
            "What binds: until 26/19 the rules set 'norms' worded as what an institution 'should' (treba, trebala bi) do; since 26/19 point I says the "
            "decision 'utvrđuju se minimalni standardi', and the criteria of the first part are stated as facts the institution must show (ima, osigurava, "
            "primjenjuje). The second part, on external quality assurance, still mostly says 'treba' and has two parts titled 'Preporuka' (recommendation).",
            "Definitions a)–h) stay: neither amending act deletes them. The Agency's unofficial consolidated text up to 26/19 (hea.gov.ba) leaves them "
            "out; its other differences are of wording (e.g. 'uz primjenu ovih minimalnih standarda' for 'uz primjenu ovih Pravila') and no "
            "amending act orders them, so the gazette text is followed.",
            "The page of 26/19 prints its lines out of order; they were put in the order of the Bosnian edition in the issue's PDF. Item 2.6 of the "
            "criteria for study programmes breaks off in the gazette ('aktivno učešću studenata u'); the Agency's copy of the adopted act goes on 'naučnom/"
            "umjetničkom istraživanju u okviru studijskog programa.' Kept as published. Other slips are kept too ('oosiguranje', 'aktom. nadležne').",
            LISTS.format(what="other amendment", years="2011–2026"),
        ],
    },
    COMMISSION: {
        "title": "Odluka o načinu formiranja Komisije za izbor domaćih i međunarodnih stručnjaka" + EXPERTS, "issue": "22/23", "articles": 9,
        "domains": ["Education"],
        "printed": [("\"Službenom glasniku Bosne i Hercegovine\"", "\"Službenom glasniku BiH\"")],
        "notes": [
            f"Bylaw of the {HEA}, 23. 3. 2023, under the Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini čl. 48 and 49; in force the day it was "
            "adopted. It repeals the decisions of 88/09 and 2/18.",
            EDITION + " One place follows the PDF: čl. 9 'Službenom glasniku BiH' (page: 'Službenom glasniku Bosne i Hercegovine').",
            LISTS.format(what="amendment", years="2023–2026"),
        ],
    },
    CRITERIA: {
        "title": "Odluka o kriterijima za izbor domaćih i međunarodnih stručnjaka" + EXPERTS, "issue": "22/23", "articles": 15,
        "domains": ["Education"], "printed": [("dodjelila akreditovana", "dodijelila akreditovana")],
        "notes": [
            f"Bylaw of the {HEA}, 23. 3. 2023, under the Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini čl. 48 al. 2; in force the day it was "
            "adopted. It repeals the decisions of 2/18 and 6/19.",
            EDITION + " One place follows the PDF: čl. 5 st. 2 'dodijelila' (page: 'dodjelila').",
            LISTS.format(what="amendment", years="2023–2026"),
        ],
    },
    COMPETITION: {
        "title": "Pravilnik o načinu provođenja javnog konkursa za izbor domaćih i međunarodnih stručnjaka za ocjenjivanje i reviziju kvaliteta i davanje "
                 "preporuka o akreditaciji visokoškolskih ustanova i studijskih programa", "issue": "22/23", "articles": 10, "domains": ["Education"],
        "printed": [(f"\"Službeni glasnik Bosne i Hercegovine\", broj {n}", f"\"Službeni glasnik BiH\", broj {n}") for n in ("32/02", "59/07", "86/09")],
        "notes": [
            f"Bylaw of the {HEA}, 23. 3. 2023, under the Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini čl. 49 al. 1 and 2; in force the eighth "
            "day after publication. It repeals the earlier rulebook, which it cites as '7/17; 2/18'; the act lists show that rulebook in 9/17.",
            EDITION, LISTS.format(what="amendment", years="2023–2026"),
        ],
    },
    DIPLOMA: {
        "title": "Uputstvo o formi i sadržaju diplome i dodatka diplome koju izdaju akreditirane visokoškolske ustanove", "issue": "86/09",
        "articles": 14, "domains": ["Education"], "amending": ["39/23"],
        "copy": "https://hea.gov.ba/datoteke/shared/diploma_82eeaf6482814402.pdf",
        "joins": [("(član 6.\nOkvirnog zakona", "(član 6. Okvirnog zakona")],
        "notes": [
            f"Bylaw of the {HEA}, under the Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini čl. 50; čl. 2 calls it a binding framework for the "
            "ministries and the accredited institutions. The act 39/23 names it 'Uputstvo o formi i sadržaju diplome i dodatka diplomi …'.",
            "Not an official consolidated text: 86/09 with 39/23 (in force the eighth day after 30. 5. 2023) applied by amend.py, edits in "
            "scripts/corpus/amendments/state-" + DIPLOMA + ".json.",
            "Text of 86/09: the Agency's copy (hea.gov.ba), the adopted text 'Broj:01-50-624-2/09' of 6. 10. 2009, not a gazette page: sluzbenilist.ba gives "
            "the PDF of 86/09 to subscribers only. Text of 39/23: the act page on sluzbenilist.ba, every line found in the free PDF of the issue.",
            "39/23 replaces čl. 10 and 11 without printing titles in brackets; the titles of 86/09 are kept.",
            "Aneks I (the form of the diploma supplement) is two images on the act page, transcribed by hand; '___' stands for an empty field. The form "
            "numbers the date of birth and the student number 1.1 and 1.2 again (čl. 10: 1.3 and 1.4), and its 4.5 reads 'Ukupna klasifikacija "
            "kvalifikacija' (čl. 10: 'Ukupna kvalifikacija'). Kept as printed.",
            LISTS.format(what="other amendment", years="2009–2026"),
        ],
    },
    PROTECTION: {
        "title": "Pravilnik o načinu ostvarivanja prava na obrazovanje osoba kojima je priznata međunarodna zaštita u Bosni i Hercegovini",
        "issue": "42/17", "articles": 18, "domains": ["Education", "Public administration, citizenship and asylum"],
        "notes": [
            "Bylaw of the Ministarstvo za ljudska prava i izbjeglice, 12. 5. 2017, under the Zakon o azilu čl. 78 st. 1 tač. e) and čl. 81 st. 6. It repeals "
            "the rulebook of 67/08.",
            EDITION, "Printed so and kept: 'ostv arivanja', 'zakondavstvom', 'BiH. javne'.",
            LISTS.format(what="amendment", years="2017–2026"),
        ],
    },
    SOCIAL_AID: {
        "title": "Pravilnik o načinu ostvarivanja prava na socijalnu pomoć osoba kojima je priznata međunarodna zaštita u Bosni i Hercegovini",
        "issue": "43/17", "articles": 30, "domains": ["Pensions and social security", "Public administration, citizenship and asylum"], "in": "MH-3313",
        "notes": [
            "Bylaw of the Ministarstvo za ljudska prava i izbjeglice, 1. 6. 2017, under the Zakon o azilu čl. 78 st. 1 tač. g) and st. 4 and čl. 81 st. 6. It "
            "repeals the rulebook of 3/09 and 5/10.",
            EDITION,
            "No amendment in the act lists of Službeni glasnik BiH 2017–2026 (gazette_toc.py, read 2027-01-02); the issues whose page lists no act and whose "
            "PDF is not free are listed in corpus/sources/state--social-security.md.",
        ],
    },
}
