"""Every word of the findings website that is not part of a finding, in English and Bosnian (MH-2644).

`TEXT["en"]` and `TEXT["bs"]` hold the same keys (test_site.py); `{…}` are filled in by build.py."""

EN = {
    "lang": "en", "other": "bs", "other_name": "Bosanski", "own_name": "English", "switch": "Language",
    "home": "./", "to_other": "bs/", "assets": "",
    "title": "Contradictions in the legislation of Bosnia and Herzegovina: findings",
    "description": "Searchable findings of conflicts and defects in the laws of Bosnia and Herzegovina, its entities, Brčko "
                   "District and cantons, with the exact provisions, sources and Lean proofs.",
    "skip": "Skip to the findings", "nav": "Site navigation", "nav_findings": "Findings", "nav_method": "Method",
    "h1": "Making law computable.",
    "lede": "Conflicts between norms and other defects found in the laws and bylaws of the state, the Federation of BiH, "
            "Republika Srpska, Brčko District and the cantons, each with the exact provisions, quotes, official sources and, "
            "where proved, the Lean theorem.",
    "stats": "Finding statistics", "m_total": "Total findings", "m_certified": "Certified", "m_candidate": "Candidates",
    "m_rejected": "Rejected",
    "snapshot": "Snapshot of {date}{commit}: <strong>{total}</strong> findings, {certified} certified, {candidate} "
                "candidates, {rejected} rejected.",
    "commit": "commit", "download": "Download the data (findings.json)", "repository": "Repository",
    "search": "Search", "placeholder": "Words, act, article (čl. 12), BIH-0001…",
    "f_status": "Status", "f_jurisdiction": "Jurisdiction", "f_domain": "Domain", "f_kind": "Type", "f_scope": "Scope",
    "all": "All", "sort": "Sort", "sort_status": "Status, then id", "sort_id": "Id", "sort_new": "Newest first",
    "count_all": "{total} of {total} findings", "count_match": "{shown} of {total} findings match",
    "clear": "Clear filters", "nojs": "Search and filters need JavaScript; without it every finding is listed below.",
    "results": "Findings", "empty": "No finding matches.",
    "generated": "Generated from <code>findings/findings.json</code> by <code>scripts/site/build.py</code> on the snapshot of "
                 "{date}. Status, type and scope are those of the record; the domain is the main legal domain recorded for each "
                 "cited act (<code>corpus/legal-domains.json</code>). Every finding is listed: nothing is added or left out.",
    "disclaimer": (
        "<strong>Not legal advice, and not reviewed by a lawyer.</strong> These findings come from an automated research "
        "project. <em>Certified</em> means that a Lean theorem proves the conflict (or the defect) on formal versions of "
        "the cited provisions and that a second formalization, written separately, proves it too; it rests on the "
        "project's reading of the texts and says nothing about how a court or authority would decide. "
        "<em>Candidates</em> are unverified leads and <em>rejected</em> findings are shown with the reason. Many texts "
        "used are unofficial consolidations: check every citation and quote against the official gazette, and have a "
        "qualified lawyer review a finding before relying on it."),
    "provisions": "Provisions:", "proof": "Proof:", "why_rejected": "Why rejected:", "review": "Legal review:",
    "details": "Quotes, sources and explanation", "quoted": "Provisions quoted", "claim": "The claim",
    "explanation": "Explanation", "open_terms": "Open terms",
    "open_intro": "The proof rests on these human determinations:", "decided_by": "decided by",
    "source": "official source", "corpus": "text in the corpus",
    "found": "Found in {issue} on {date} · Acts: {acts}", "proved_once": "Candidate · proved once",
    "p_rejected_lean": "Rejection backed by the Lean theorem {first}.", "p_rejected": "Rejected by reading (no Lean theorem).",
    "p_no_predicate": "No Lean proof predicate for this kind yet: it can stay a candidate only.",
    "p_none": "Not formalized yet.", "p_cross": "Proved by {first}; cross-checked by {second} (written separately, {issue}).",
    "p_one": "Proved by {first} (one formalization).",
    "p_unconfirmed": "Proved once by {first}; the cross-check ({second}) did not confirm it as stated, see the explanation.",
    "p_waiting": "Proved once by {first}; awaiting its independent cross-check.",
    "pending_title": "", "pending": "", "canton": "Canton {name}",
    "status": {"certified": "Certified", "candidate": "Candidate", "rejected": "Rejected"},
    "verdict": {"agrees": "agrees", "disagrees": "disagrees", "unsure": "unsure"},
    "rank": {},
    "jurisdiction": {"state": "BiH (state)", "fbih": "Federation of BiH", "rs": "Republika Srpska", "brcko": "Brčko District"},
    "kind": {
        "duty_conflict": ("Duty conflict", "two duties no conduct can honour together"),
        "permission_conflict": ("Permission conflict", "one norm allows what another forbids"),
        "impossible_duty": ("Impossible duty", "a duty some situation in its scope cannot meet"),
        "dead_rule": ("Dead rule", "a rule whose conditions can never hold together"),
        "definition_defect": ("Definition defect", "a definition no meaning satisfies, or several do"),
        "gap": ("Gap", "a situation of the act's own domain no norm gives an outcome for"),
        "inverted_rule": ("Inverted rule", "a rule that works against its stated purpose"),
        "competence": ("Competence", "a body regulating outside its competence"),
        "other": ("Other", "another defect")},
    "scope": {"intra_act": "Within one act", "law_vs_bylaw": "Law vs bylaw", "amendment": "Amendment",
              "law_vs_law": "Law vs law", "entity_vs_state": "Entity vs state", "cross_jurisdiction": "Across jurisdictions"},
    "domain": {},
    "defect": {
        "gap": [("domain", "Intended domain"), ("domain_norm", "Declared in"), ("situation", "Situation with no outcome"),
                ("searched", "Provisions read"), ("not_discretion", "Why not silence or a discretion")],
        "dead_rule": [("condition", "Condition no situation meets"), ("rule_norm", "In"), ("why_unsatisfiable", "Why")],
        "impossible_duty": [("duty_norm", "Duty"), ("situation", "Situation in its scope"),
                            ("why_impossible", "Why it cannot be met")],
        "definition_defect": [("term", "Term"), ("definition_norms", "Defined in"), ("failure", "Failure"), ("why", "Why"),
                              ("reading", "Reading it rests on")],
        "inverted_rule": [("purpose", "Stated purpose"), ("purpose_norm", "In"), ("rule_norm", "Rule"),
                          ("situation", "Situation"), ("why_inverted", "Why it works against the purpose")]},
    "citation": {},
}

BS = {
    "lang": "bs", "other": "en", "other_name": "English", "own_name": "Bosanski", "switch": "Jezik",
    "home": "./", "to_other": "../", "assets": "../",
    "title": "Protivrječnosti u propisima Bosne i Hercegovine: nalazi",
    "description": "Pretraživi nalazi o sukobima i nedostacima u propisima Bosne i Hercegovine, entiteta, Brčko distrikta i "
                   "kantona, s tačnim odredbama, izvorima i dokazima u Leanu.",
    "skip": "Pređi na nalaze", "nav": "Navigacija", "nav_findings": "Nalazi", "nav_method": "Metoda (na engleskom)",
    "h1": "Zakon koji računar može provjeriti.",
    "lede": "Sukobi između odredbi i drugi nedostaci u zakonima i podzakonskim aktima države, Federacije BiH, Republike "
            "Srpske, Brčko distrikta i kantona. Uz svaki nalaz su tačne odredbe, navodi, službeni izvori i, ako je dokazan, "
            "teorema u Leanu.",
    "stats": "Brojke o nalazima", "m_total": "Ukupno nalaza", "m_certified": "Potvrđeni", "m_candidate": "Kandidati",
    "m_rejected": "Odbačeni",
    "snapshot": "Stanje na dan {date}{commit}. Nalaza: <strong>{total}</strong>; potvrđenih: {certified}; kandidata: "
                "{candidate}; odbačenih: {rejected}.",
    "commit": "verzija", "download": "Preuzmi podatke (findings.json, na engleskom)", "repository": "Repozitorij (na engleskom)",
    "search": "Pretraga", "placeholder": "Riječi, propis, član (čl. 12), BIH-0001…",
    "f_status": "Status", "f_jurisdiction": "Nivo vlasti", "f_domain": "Oblast", "f_kind": "Vrsta", "f_scope": "Odnos propisa",
    "all": "Sve", "sort": "Redoslijed", "sort_status": "Po statusu, pa po oznaci", "sort_id": "Po oznaci",
    "sort_new": "Prvo najnoviji",
    "count_all": "Prikazano nalaza: {total} od {total}", "count_match": "Odgovara nalaza: {shown} od {total}",
    "clear": "Poništi filtere", "nojs": "Za pretragu i filtere potreban je JavaScript; bez njega su svi nalazi navedeni ispod.",
    "results": "Nalazi", "empty": "Nijedan nalaz ne odgovara pretrazi.",
    "generated": "Stranica je napravljena iz podataka projekta u stanju na dan {date}. Status, vrsta i odnos propisa preuzeti su "
                 "iz zapisa o nalazu, a oblast je glavna pravna oblast svakog navedenog propisa. Navedeni su svi nalazi: ništa "
                 "nije dodano ni izostavljeno. Tekst nalaza preveden je s engleskog automatski i nije ga pregledao pravnik; "
                 "navodi iz propisa su u izvornom obliku.",
    "disclaimer": (
        "<strong>Ovo nije pravni savjet i nije ga pregledao pravnik.</strong> Nalazi su rezultat automatizovanog "
        "istraživačkog projekta. <em>Potvrđen</em> znači da teorema u Leanu dokazuje sukob (ili nedostatak) na formalnom "
        "zapisu navedenih odredbi i da to dokazuje i druga, odvojeno napisana formalizacija. To počiva na tumačenju tekstova "
        "koje je dao projekat i ne govori kako bi odlučio sud ili drugi organ. <em>Kandidati</em> su neprovjereni, a uz "
        "<em>odbačene</em> nalaze naveden je razlog. Mnogi korišteni tekstovi su neslužbeni prečišćeni tekstovi: svaki navod "
        "provjerite u službenom glasilu, a prije nego što se oslonite na nalaz, neka ga pregleda kvalifikovan pravnik."),
    "provisions": "Odredbe:", "proof": "Dokaz:", "why_rejected": "Zašto je odbačen:", "review": "Pravna ocjena:",
    "details": "Navodi, izvori i obrazloženje", "quoted": "Navedene odredbe", "claim": "Tvrdnja",
    "explanation": "Obrazloženje", "open_terms": "Otvoreni pojmovi",
    "open_intro": "Dokaz zavisi od toga kako će nadležni odrediti ove pojmove:", "decided_by": "odlučuje",
    "source": "službeni izvor", "corpus": "tekst u korpusu",
    "found": "Pronađeno u {issue}, {date} · Propisi: {acts}", "proved_once": "Kandidat · dokazan jednom",
    "p_rejected_lean": "Odbacivanje potvrđuje teorema u Leanu {first}.", "p_rejected": "Odbačen čitanjem teksta (bez teoreme).",
    "p_no_predicate": "Za ovu vrstu još nema načina dokazivanja u Leanu, pa nalaz može biti samo kandidat.",
    "p_none": "Još nije formalizovan.",
    "p_cross": "{first}; nezavisna provjera: {second} (napisana odvojeno, {issue}).",
    "p_one": "{first} (jedna formalizacija).",
    "p_unconfirmed": "Dokazan jednom: {first}; nezavisna provjera ({second}) nije ga potvrdila u ovom obliku, vidi obrazloženje.",
    "p_waiting": "Dokazan jednom: {first}; čeka nezavisnu provjeru.",
    "pending_title": "Naslov se prevodi", "pending": "Ovaj dio nalaza je nov ili izmijenjen i prijevod je u pripremi.",
    "canton": "Kanton: {name}",
    "status": {"certified": "Potvrđen", "candidate": "Kandidat", "rejected": "Odbačen"},
    "verdict": {"agrees": "slaže se", "disagrees": "ne slaže se", "unsure": "nije siguran/sigurna"},
    "rank": {"law": "zakon", "bylaw": "podzakonski akt", "constitution": "ustav"},
    "jurisdiction": {"state": "BiH (država)", "fbih": "Federacija BiH", "rs": "Republika Srpska", "brcko": "Brčko distrikt"},
    "kind": {
        "duty_conflict": ("Sukob obaveza", "dvije obaveze koje se ne mogu ispuniti istim postupanjem"),
        "permission_conflict": ("Sukob s dozvolom", "jedna odredba dopušta ono što druga zabranjuje"),
        "impossible_duty": ("Nemoguća obaveza", "obaveza koja se u nekoj situaciji na koju se odnosi ne može ispuniti"),
        "dead_rule": ("Mrtvo pravilo", "pravilo čiji se uslovi nikada ne mogu ispuniti zajedno"),
        "definition_defect": ("Nedostatak definicije", "definicija koju ne ispunjava nijedno značenje ili ih ispunjava više"),
        "gap": ("Pravna praznina", "situacija iz oblasti samog propisa za koju nijedna odredba ne daje rješenje"),
        "inverted_rule": ("Izokrenuto pravilo", "pravilo koje djeluje suprotno svojoj navedenoj svrsi"),
        "competence": ("Nadležnost", "organ uređuje pitanje izvan svoje nadležnosti"),
        "other": ("Ostalo", "drugi nedostatak")},
    "scope": {"intra_act": "Unutar istog propisa", "law_vs_bylaw": "Zakon i podzakonski akt", "amendment": "Izmjena propisa",
              "law_vs_law": "Dva zakona", "entity_vs_state": "Entitet i država", "cross_jurisdiction": "Različiti nivoi vlasti"},
    "domain": {
        "Constitutional law and elections": "Ustavno pravo i izbori", "Personal data": "Lični podaci",
        "Misdemeanours": "Prekršaji", "Criminal law and procedure": "Krivično pravo i postupak",
        "Pensions and social security": "Penzije i socijalna sigurnost", "Education": "Obrazovanje",
        "Health care and health insurance": "Zdravstvena zaštita i zdravstveno osiguranje",
        "Banking and anti-money laundering": "Bankarstvo i sprečavanje pranja novca", "Taxes": "Porezi",
        "Public finance": "Javne finansije", "Public procurement and concessions": "Javne nabavke i koncesije",
        "Family law": "Porodično pravo", "Inheritance": "Nasljeđivanje",
        "Spatial planning and construction": "Prostorno uređenje i građenje",
        "Property, land registers and cadastre": "Imovina, zemljišne knjige i katastar",
        "Company law and accounting": "Privredna društva i računovodstvo", "Labour": "Rad",
        "Police and internal affairs": "Policija i unutrašnji poslovi", "Administrative procedure": "Upravni postupak",
        "Civil and non-contentious procedure": "Parnični i vanparnični postupak",
        "Courts and the judiciary": "Sudovi i pravosuđe",
        "Public administration, citizenship and asylum": "Javna uprava, državljanstvo i azil", "Forests": "Šume",
        "Sport": "Sport", "Games of chance": "Igre na sreću",
        "Energy and communal services": "Energetika i komunalne usluge", "Road traffic": "Cestovni saobraćaj",
        "Communications": "Komunikacije", "Environment": "Okoliš",
        "Agriculture and veterinary affairs": "Poljoprivreda i veterinarstvo", "Civil protection": "Civilna zaštita",
        "Associations and foundations": "Udruženja i fondacije",
        "Equality and non-discrimination": "Ravnopravnost i zabrana diskriminacije",
        "Contracts and obligations": "Ugovori i obaveze", "Trade, catering and tourism": "Trgovina, ugostiteljstvo i turizam"},
    "defect": {
        "gap": [("domain", "Oblast koju propis uređuje"), ("domain_norm", "Navedena u"), ("situation", "Situacija bez rješenja"),
                ("searched", "Pročitane odredbe"), ("not_discretion", "Zašto to nije namjerna šutnja ili diskreciona ocjena")],
        "dead_rule": [("condition", "Uslov koji ne ispunjava nijedna situacija"), ("rule_norm", "Odredba"),
                      ("why_unsatisfiable", "Zašto")],
        "impossible_duty": [("duty_norm", "Obaveza"), ("situation", "Situacija na koju se odnosi"),
                            ("why_impossible", "Zašto se ne može ispuniti")],
        "definition_defect": [("term", "Pojam"), ("definition_norms", "Definisan u"), ("failure", "Nedostatak"), ("why", "Zašto"),
                              ("reading", "Tumačenje na kojem počiva")],
        "inverted_rule": [("purpose", "Navedena svrha"), ("purpose_norm", "Odredba o svrsi"), ("rule_norm", "Pravilo"),
                          ("situation", "Situacija"), ("why_inverted", "Zašto djeluje suprotno svrsi")]},
    # citations that carry an English note: (English words, Bosnian words), replaced in the order given
    "citation": [
        ("not in the gazette: website of the Federal Ministry of Labour and Social Policy", "nije objavljeno u službenom glasilu: "
         "stranica Federalnog ministarstva rada i socijalne politike"),
        ("not in the gazette: website of the prison in Sarajevo", "nije objavljeno u službenom glasilu: stranica zatvora u Sarajevu"),
        ("not in the gazette: website of the prison in Zenica", "nije objavljeno u službenom glasilu: stranica zatvora u Zenici"),
        ("18/03's Amendment LXXXVIII was deleted by Amendment XC, 63/03", "Amandman LXXXVIII iz 18/03 brisan je Amandmanom XC, 63/03"),
        (", ingested as their own acts", ", koji su u korpusu kao posebni akti"),
        ("of the later 32/07, 79/22, 80/22 and 31/23 only Amendment CXXVIII (79/22) touches a provision cited here, čl. IX.7, "
         "cited separately", "od kasnijih 32/07, 79/22, 80/22 i 31/23 samo Amandman CXXVIII (79/22) mijenja ovdje navedenu "
         "odredbu, čl. IX.7, koja je navedena posebno"),
        ("the later 32/07, 79/22, 80/22 and 31/23 do not change the provision cited",
         "kasniji 32/07, 79/22, 80/22 i 31/23 ne mijenjaju navedenu odredbu"),
        ("correction of čl.", "ispravka čl."), ("correction 80/22) and", "ispravka 80/22) i"),
        ("Amendments I–CIX", "amandmani I–CIX"), ("amendments I–CIX", "amandmani I–CIX"),
        ("amendments CX–CXXX", "amandmani CX–CXXX"), ("not applied", "nije uneseno"),
        ("first published in", "prvi put objavljeno u"), ("Prečišćeni tekst of 15/09 and 4/13", "prečišćeni tekst 15/09 i 4/13"),
        ("prečišćeni tekst of 9/14, 12/14 and 4/16", "prečišćeni tekst 9/14, 12/14 i 4/16"),
        ("consolidated text of 16/03 and 102/09", "prečišćeni tekst 16/03 i 102/09"),
        ("not included; later rulebooks of the same subject", "nije uključeno; kasniji pravilnici o istom pitanju"),
        ("not included", "nije uključeno"), ("inserted after", "umetnute iza"),
        ("unchanged by the amending acts to 84/26: the Tax Administration's copy of 54/20 prints the same words",
         "izmjene do 84/26 ga ne mijenjaju: primjerak 54/20 Porezne uprave ima iste riječi"),
        ("unchanged by the amending acts to 84/26", "izmjene do 84/26 ga ne mijenjaju"),
        ("unofficial consolidation of the Tax Administration to 84/26", "neslužbeni prečišćeni tekst Porezne uprave do 84/26"),
        ("publication of the Convention with its protocols; text not read, see notes", "objava Konvencije s protokolima; taj tekst "
         "nije pročitan"),
        ("text read: Council of Europe / European Court of Human Rights, Bosnian translation",
         "pročitan tekst: Vijeće Evrope / Evropski sud za ljudska prava, bosanski prijevod"),
        ("issue number not found; adopted", "broj nije pronađen; usvojeno"),
        ("binds BiH by succession", "obavezuje BiH po osnovu sukcesije"), ("issue not read, see notes", "taj broj nije pročitan"),
        ("text read: UN Mission in Kosovo, Bosnian translation", "pročitan tekst: Misija UN-a na Kosovu, bosanski prijevod"),
        (" of 20. 2. 2026", " od 20. 2. 2026"), (" of 4. 10. 2024", " od 4. 10. 2024"), (" of 7. 12. 2017", " od 7. 12. 2017"),
        ("pay law", "zakon o plaćama"), ("the bill's words", "tekst prijedloga zakona"), ("st. 1 and 2", "st. 1 i 2"),
        ("of the rulebook 18/12 made under čl. 36, sixth paragraph", "pravilnika 18/12 donesenog na osnovu čl. 36, šesti stav"),
        (", read for 'poljoprivrednog … zemljišta' of", ", za značenje riječi 'poljoprivrednog … zemljišta' iz"),
    ],
}

TEXT = {"en": EN, "bs": BS}
