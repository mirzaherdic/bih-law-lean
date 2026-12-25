"""The acts of state_travel_document_rules.py (MH-1023): titles, sources, amending acts and notes."""

LAW = "the Zakon o putnim ispravama Bosne i Hercegovine (corpus/state/zakon-o-putnim-ispravama-bosne-i-hercegovine)"
MCP = "the Ministry of Civil Affairs of BiH"
AGENCY = "the Agency for Identification Documents, Registers and Data Exchange of BiH (IDDEEA)"
IDDEEA = "https://www.iddeea.gov.ba/wp-content/uploads/"
PI = IDDEEA + "WEB/ZAKONODAVSTVO/PODZAKONSKI%20AKTI/Putne%20isprave/"

# Date of publication of each issue, and as its act list prints it.
ISSUES = {
    "45/09": ("2009-06-09", "9.6.2009."), "55/09": ("2009-07-14", "14.7.2009."), "101/11": ("2011-12-20", "20.12.2011."),
    "73/13": ("2013-09-23", "23.9.2013."), "79/13": ("2013-10-14", "14.10.2013."), "83/13": ("2013-10-28", "28.10.2013."),
    "59/14": ("2014-07-29", "29.7.2014."),
}

EXCHANGE = "pravilnik-o-nacinu-dostavljanja-podataka-i-razmjene-podataka-o-izdatim-putnim-ispravama-izmedju-centralnog-registra-i-nadleznih-organa"
PROTECTION = "pravilnik-o-nacinu-zastite-podataka-o-izdatim-putnim-ispravama-u-centralnoj-evidenciji"
TECHNICAL = "uputstvo-o-tehnickim-uslovima-za-zastitu-podataka-kod-nadleznih-organa-za-izdavanje-putnih-isprava"
LOST = "uputstvo-o-nacinu-dostavljanja-podataka-u-centralnu-evidenciju-o-oduzetim-izgubljenim-unistenim-ili-ukradenim-putnim-ispravama-bih"
CHECK = "uputstvo-o-nacinu-elektronske-provjere-podataka"
NOT_ISSUED = "pravilnik-o-postupku-izdavanja-pasosa-drzavljaninu-kojemu-pasos-nije-izdao-entitet"
COLLECTION = "pravilnik-o-nacinu-preuzimanja-putnih-isprava"
PUTNI_LIST = "pravilnik-o-izgledu-i-sadrzaju-putnog-lista"
SUPERVISION = "pravilnik-o-vrsenju-nadzora-nad-provodjenjem-zakona-o-putnim-ispravama-bosne-i-hercegovine"
JOINT = "pravilnik-o-izgledu-zajednickog-pasosa-bosne-i-hercegovine"
NOTICE = "uputstvo-o-nacinu-obavjestavanja-organa-nadleznih-za-kontrolu-putnih-isprava"
PARENTS = "uputstvo-o-nacinu-utvrdjivanja-ispunjavanja-uvjeta-za-izdavanje-putne-isprave-iz-clana-18-stav-3-zakona-o-putnim-ispravama-bih"
SEIZURE = "uputstvo-o-nacinu-oduzimanja-i-ponistavanja-putnih-isprava"
FORMS = "pravilnik-o-nadleznosti-i-nacinu-nabavke-obrazaca-putnih-isprava"
PASSPORT = "pravilnik-o-obliku-sadrzaju-i-minimalnim-zastitnim-elementima-pasosa-diplomatskog-i-sluzbenog-pasosa"
PROXY = "uputstvo-o-preuzimanju-putne-isprave-putem-punomocnika-i-putem-poste"
MOBILE = "uputstvo-o-tehnickim-uslovima-i-procedurama-za-upotrebu-mobilne-stanice-na-udaljenim-lokacijama"
BIOMETRIC = "uputstvo-o-nacinu-uzimanja-biometrijskih-podataka-u-postupku-izdavanja-putnih-isprava"
CERTIFICATE = "uputstvo-o-nacinu-podnosenja-zahtjeva-za-izdavanje-uvjerenja-o-cinjenicama-iz-sluzbene-evidencije-o-putnim-ispravama-elektronskim-putem"
FINGERPRINTS = "uputstvo-o-postupanju-u-slucajevima-kada-se-privremeno-ne-mogu-uzeti-otisci-prstiju-u-postupku-izdavanja-putnih-isprava"
APPLICATION = "pravilnik-o-izgledu-i-sadrzaju-obrasca-zahtjeva-za-izdavanje-putne-isprave"

ACTS = {
    EXCHANGE: {
        "title": "Pravilnik o načinu dostavljanja podataka i razmjene podataka o izdatim putnim ispravama između centralnog registra i nadležnih organa",
        "issue": "45/09", "articles": 5, "by": AGENCY, "under": "čl. 27", "signed": "21. 5. 2009, Broj 15/01-02-2-1966/09",
        "copy": PI + "5/Pravilnik_o_nacinu_dostavljanja_podataka_i_razmjene_podataka_o_izdatim_putnim_ispravama_izmedju_cr_i_no_45-09_bos.pdf",
        "notes": ["čl. 4 calls the act 'ovog Uputstva' though it is a Pravilnik; kept as printed. The two rulebooks it refers to (on access to the "
                  "registers and data exchange, čl. 3; on the content and keeping of the registers, čl. 4, since replaced by 55/15) are in corpus/ (MH-1720)."]},
    PROTECTION: {
        "title": "Pravilnik o načinu zaštite podataka o izdatim putnim ispravama u centralnoj evidenciji",
        "issue": "45/09", "articles": 5, "by": AGENCY, "under": "čl. 8a st. 5", "signed": "21. 5. 2009, Broj 15/01-02-2-1967/09",
        "copy": PI + "6/Pravilnik_o_nacinu_zastite_podataka_o_izdatim_putnim_ispravama_u_centralnoj_evidenciji_45-09_bos.pdf",
        "notes": ["Printing slips of the copy are kept ('radna mjesto', 'podacimo', 'putnim ispravam', 'oragana', 'CD-ROOM')."]},
    TECHNICAL: {
        "title": "Uputstvo o tehničkim uslovima za zaštitu podataka kod nadležnih organa za izdavanje putnih isprava",
        "issue": "45/09", "articles": 8, "by": AGENCY, "under": "čl. 8a st. 5", "signed": "21. 5. 2009, Broj 15/01-02-2-1962/09",
        "copy": PI + "23/Uputstvo_o_tehnickim_uslovima_za_zastitu_podataka_kod_nadleznih_organa_za_izdavanje_putnih_isprava_45-09_bos.pdf",
        "notes": ["It replaced the Ministry's instruction no. 10-02-299/05 of 9. 8. 2005 (čl. 7). The protection standards it applies (čl. 2) are "
                  "the Agency's document of 19. 11. 2008, not in corpus/. Printing slips of the copy are kept ('isparava', "
                  "'zaštićenezaključane', 'CD-ROOM')."]},
    LOST: {
        "title": "Uputstvo o načinu dostavljanja podataka u centralnu evidenciju o oduzetim, izgubljenim, uništenim ili ukradenim putnim ispravama BiH",
        "issue": "45/09", "articles": 9, "by": AGENCY, "under": "čl. 27", "signed": "21. 5. 2009, Broj 15/01-02-2-1963/09",
        "copy": PI + "21/Uputstvo_o_nacinu_dostavljanja_podataka_u_ce_%20o_oduzetim_ukradenim_putnim_ispravama_BiH_45-09_bos.pdf",
        "notes": ["It replaced the Uputstvo o centralnoj evidenciji putnih isprava of 6/01 (čl. 8). The forms GPI-1 and GPI-2 annexed to it are "
                  "left out. The items of čl. 4 st. 2 are printed 'a.' to 'd.'. Printing slips are kept ('obrazca', 'stranci', 'obraza')."]},
    CHECK: {
        "title": "Uputstvo o načinu elektronske provjere podataka",
        "issue": "45/09", "articles": 9, "by": AGENCY, "under": "čl. 19 st. 1", "signed": "21. 5. 2009, Broj 15/01-02-2-1964/09",
        "copy": PI + "22/Uputstvo_o_nacinu_elektronske_provjere_podataka_45-09_bos.pdf",
        "notes": ["55/13 inserted čl. 3a (in force 23. 7. 2013), which covers identity cards too; its čl. 2 applies it to applications received "
                  "after its entry into force. 22/15 (in force 24. 3. 2015) replaced čl. 3 st. 2 and 3 and deleted st. 2 and 3 of čl. 3a, so "
                  "the former st. 4 is st. 2. What is left of čl. 3a gives the data checked a validity of 60 days (st. 1), without the "
                  "deleted rule that the check is not repeated within that time. The form 'Obrazac broj 1' (čl. 8) is left out."]},
    NOT_ISSUED: {
        "title": "Pravilnik o postupku izdavanja pasoša državljaninu kojemu pasoš nije izdao entitet",
        "issue": "55/09", "articles": 5, "by": MCP, "under": "čl. 14", "signed": "2. 7. 2009, Broj 06-2-30-4-152/09",
        "copy": IDDEEA + "2024/03/Pravilnik_o_postupku_izdavanja_pasosa_drzavljaninu_kojemu_pasos_nije_izdao_entitet_55-09_bos_0.pdf",
        "notes": []},
    COLLECTION: {
        "title": "Pravilnik o načinu preuzimanja putnih isprava",
        "issue": "55/09", "articles": 5, "by": MCP, "under": "čl. 18 st. 1", "signed": "2. 7. 2009, Broj 06-2-30-4-154/09",
        "copy": PI + "9/Pravilnik_o_nacinu_preuzimanja_putnih_isprava_55-09_bos.pdf",
        "notes": ["No act found repeals it, and IDDEEA lists it with the later Uputstvo o preuzimanju putne isprave putem punomoćnika i putem "
                  "pošte (79/13, under čl. 18 st. 7 of the law as amended by 60/13), which regulates collection by proxy and by post anew without "
                  "saying what becomes of this rulebook."]},
    PUTNI_LIST: {
        "title": "Pravilnik o izgledu i sadržaju putnog lista",
        "issue": "55/09", "articles": 6, "by": MCP, "under": "čl. 12 (the preamble cites st. 5, 9/15 st. 4)",
        "signed": "2. 7. 2009, Broj 06-2-30-4-155/09", "in_force": "on the day of publication (čl. 6), 14. 7. 2009",
        "copy": PI + "7/Pravilnik_o_izgledu_i_sadrzaju_putnog_lista_55-09_bos.pdf",
        "notes": ["9/15 (in force 11. 2. 2015) replaced čl. 2 and its title. The drawing of the travel certificate (čl. 5) is left out."]},
    SUPERVISION: {
        "title": "Pravilnik o vršenju nadzora nad provođenjem Zakona o putnim ispravama Bosne i Hercegovine",
        "issue": "55/09", "articles": 6, "by": MCP, "under": "čl. 33", "signed": "2. 7. 2009, Broj 06-2-30-4-156/09",
        "copy": PI + "11/Pravilnik_o_vrsenju_nadzora_nad_provodjenjem_Zakona_o_putnim_ispravama_BiH_55-09_bos.pdf",
        "notes": ["It replaced the rulebook of the same title of 10/98 (čl. 5). čl. 2 st. 1 says 'ovog zakona' for the law it applies; kept."]},
    JOINT: {
        "title": "Pravilnik o izgledu zajedničkog pasoša Bosne i Hercegovine",
        "issue": "55/09", "articles": 8, "by": MCP, "under": "čl. 10", "signed": "2. 7. 2009, Broj 06-2-30-4-157/09",
        "copy": PI + "8/Pravilnik_o_izgledu_zajednickog_pasosa%20BiH_55-09_bos.pdf",
        "notes": ["It replaced the rulebook of the same title of 10/98 (čl. 7). The form (čl. 5) is left out."]},
    NOTICE: {
        "title": "Uputstvo o načinu obavještavanja organa nadležnih za kontrolu putnih isprava",
        "issue": "55/09", "articles": 5, "by": MCP, "under": "čl. 25 st. 1 tač. b", "signed": "2. 7. 2009, Broj 06-2-30-4-159/09",
        "copy": PI + "24/Uputstvo_o_nacinu_obavjestavanja_organa_nadleznih_za_kontrolu_putnih_isprava_55-09_bos.pdf",
        "notes": []},
    PARENTS: {
        "title": "Uputstvo o načinu utvrđivanja ispunjavanja uvjeta za izdavanje putne isprave iz člana 18. stav (3) Zakona o putnim ispravama BiH",
        "issue": "55/09", "articles": 7, "by": MCP, "under": "čl. 18 st. 4", "signed": "2. 7. 2009, Broj 06-2-30-4-160/09",
        "copy": PI + "26/Uputstvo_o_nacinu_utvrdjivanja_ispunjavanja_uvjeta_za_izdavanje_putne_isprave_clana_18_stava_3_55-09_bos.pdf",
        "notes": ["12/14 čl. 1 (in force 25. 2. 2014) deletes 'tekst iza riječi \"maloljetnom licu\"' in čl. 4. čl. 4 has no such words: it says "
                  "'maloljetnoj osobi', once, at the end of its first sentence. Read here as those words, so the second sentence (the opinion "
                  "of the social protection service where the court's decision does not require both parents' consent) is deleted. čl. 6, "
                  "which still speaks of an opinion 'u slučajevima predviđenim u članu 4. i 5.', was not changed."]},
    SEIZURE: {
        "title": "Uputstvo o načinu oduzimanja i poništavanja putnih isprava",
        "issue": "55/09", "articles": 9, "by": MCP, "under": "čl. 25 st. 1 tač. a", "signed": "2. 7. 2009, Broj 06-2-30-4-161/09",
        "copy": PI + "25/Uputstvo_o_nacinu_oduzimanja_i_ponistavanja_putnih_isprava_55-09_bos.pdf",
        "notes": ["It replaced the instruction of the same title of 10/98 (čl. 8). 103/13 (in force 7. 1. 2014) added čl. 2 st. 3 and, in čl. 6 "
                  "st. 1, the travel document not collected within 90 days."]},
    FORMS: {
        "title": "Pravilnik o nadležnosti i načinu nabavke obrazaca putnih isprava",
        "issue": "101/11", "articles": 7, "by": MCP, "under": "čl. 28", "signed": "13. 11. 2011, Broj 06-30-4-194/11",
        "akt": "1G1blaBM2ik=",
        "notes": ["It replaced the rulebook of the same title of 55/09 (čl. 6). čl. 3 names the public procurement law of 49/04 to 60/10, since "
                  "replaced (corpus/state/zakon-o-javnim-nabavkama)."]},
    PASSPORT: {
        "title": "Pravilnik o obliku, sadržaju i minimalnim zaštitnim elementima pasoša, diplomatskog i službenog pasoša",
        "issue": "73/13", "articles": 11, "by": MCP, "under": "čl. 8a st. 2", "signed": "11. 9. 2013, Broj 06-30-4-108/13",
        "akt": "Q9gztz5k76kjn45hlvWW6uEY=",
        "notes": ["It replaced the rulebook of 51/09 (čl. 10). 59/14 (in force 6. 8. 2014) replaced čl. 2 and changed '32' to '34' in čl. 6, also "
                  "in its title; 2/17 (in force 18. 1. 2017) replaced čl. 2 again, with its title, struck the first words of čl. 3 st. 1 (which "
                  "so begins with a small letter) and replaced čl. 3 st. 2. Only the later wording of čl. 2 is applied. 2/17 does not number "
                  "the new paragraph; '(2)' is written here. čl. 8 st. 1 still places the machine-readable zone on the second page."]},
    PROXY: {
        "title": "Uputstvo o preuzimanju putne isprave putem punomoćnika i putem pošte",
        "issue": "79/13", "articles": 6, "by": MCP, "under": "čl. 18 st. 7", "signed": "1. 10. 2013, Broj 06-2-30-4-105/13",
        "akt": "hUdmTEY1BM8=",
        "notes": ["It does not name the Pravilnik o načinu preuzimanja putnih isprava (55/09), which regulates the same subject in part."]},
    MOBILE: {
        "title": "Uputstvo o tehničkim uslovima i procedurama za upotrebu mobilne stanice na udaljenim lokacijama",
        "issue": "83/13", "articles": 11, "by": AGENCY, "under": "čl. 18 st. 6", "signed": "3. 10. 2013, Broj 15-03-02-2-895/13",
        "akt": "MIReijigztz5k76kjn45hyF0=",
        "notes": ["čl. 2 cites čl. 15 of the law for the competent authorities, which names only the diplomatic and consular offices (čl. 13 lists "
                  "the authorities). The items of čl. 2 and 4 are printed '1.', '2.'."]},
    BIOMETRIC: {
        "title": "Uputstvo o načinu uzimanja biometrijskih podataka u postupku izdavanja putnih isprava",
        "issue": "83/13", "articles": 9, "by": AGENCY, "under": "čl. 19c", "signed": "3. 10. 2013, Broj 15-03-02-2-895/13",
        "akt": "oUReveBweac=",
        "notes": ["It replaced the instruction on taking biometric data of 45/09 (čl. 8). The items of čl. 4 st. 2 are printed a), d) to h), j) to "
                  "n): the gazette's PDF skips b), c) and i) too, in the Bosnian and the Croatian text. The act page has a stray line 'm: "
                  "24.10.2013. godine' after čl. 8, which the gazette does not print; left out."]},
    CERTIFICATE: {
        "title": "Uputstvo o načinu podnošenja zahtjeva za izdavanje uvjerenja o činjenicama iz službene evidencije o putnim ispravama elektronskim putem",
        "issue": "83/13", "articles": 7, "by": AGENCY, "under": "čl. 26 st. 3", "signed": "3. 10. 2013, Broj 15-03-02-2-895/13",
        "akt": "8Azx1mv3c4s=", "notes": []},
    FINGERPRINTS: {
        "title": "Uputstvo o postupanju u slučajevima kada se privremeno ne mogu uzeti otisci prstiju u postupku izdavanja putnih isprava",
        "issue": "83/13", "articles": 5, "by": AGENCY, "under": "čl. 29", "signed": "3. 10. 2013, Broj 15-03-02-2-895/13",
        "akt": "Ldlg672JjZU=", "notes": []},
    APPLICATION: {
        "title": "Pravilnik o izgledu i sadržaju obrasca zahtjeva za izdavanje putne isprave",
        "issue": "59/14", "articles": 7, "by": MCP, "under": "čl. 16", "signed": "17. 7. 2014, Broj 06-2-30-4-60/14",
        "in_force": "on the day after publication (čl. 7), 30. 7. 2014", "akt": "ohz4nh78h776J068WQohz4nh78h77F4=",
        "notes": ["It replaced the rulebook of the same title of 58/09 (čl. 6). The forms (čl. 2, 5) are left out. čl. 3 st. 1 prints 'lj)' after "
                  "'l)' and čl. 4 st. 4 skips 'i)'."]},
}

AMENDING = {
    PUTNI_LIST: {"9/15": "cupbQHg2rX0="},
    PARENTS: {"12/14": "tSohz4nh78h77BJ5Eq3oI="},
    SEIZURE: {"103/13": "D7sG1AbmKG0="},
    CHECK: {"55/13": "rrttPogztz5k76kjn45hxG6w=", "22/15": "2qWQJyFHg2M="},
    PASSPORT: {"59/14": "mE60GDhIxSg=", "2/17": "6S718Clo5QU="},
}

IN_FORCE = {"45/09": "17. 6. 2009", "55/09": "22. 7. 2009", "101/11": "28. 12. 2011", "73/13": "1. 10. 2013", "79/13": "22. 10. 2013",
            "83/13": "5. 11. 2013"}
COPY = ("Source: IDDEEA's PDF copy of the Bosnian text (iddeea.gov.ba, 'Podzakonski akti'), made in 2009, not a gazette page. The act list of "
        "the issue on sluzbenilist.ba names the act, but the issue has no act pages and its PDF needs a subscription, so the copy could "
        "not be compared with the gazette.")
PAGE = ("Source: the act page of sluzbenilist.ba (free HTML), which says 'Ovaj akt nije unešen na bosanskom jeziku' but carries the Bosnian "
        "edition. Every line was compared, whitespace, quotation marks and dashes removed, with the free PDF of the whole issue: identical.")
AMENDING_PAGE = "The amending acts were read on their act pages and compared with the PDFs of their issues in the same way."
CHECKED = ("Amendments: the act lists of Službeni glasnik BiH 2009–2026 (gazette_toc.py --gazette bih, patterns for travel documents, passports, "
           "'elektronske provjere', biometric data and the mobile station; 2026-12-23) list no {other}act that amends or repeals this one; issues whose "
           "page lists no act and whose PDF was not conclusive are not covered.")


def notes(slug: str) -> list[str]:
    spec, amended = ACTS[slug], slug in AMENDING
    in_force = spec.get("in_force") or f"on the eighth day after publication (čl. {spec['articles']}), {IN_FORCE[spec['issue']]}"
    return [f"Issued by {spec['by']} under {spec['under']} of {LAW}; signed {spec['signed']}. In force {in_force}. (MH-1023)",
            *spec["notes"], (COPY if "copy" in spec else PAGE) + (" " + AMENDING_PAGE if amended else ""),
            CHECKED.format(other="other " if amended else "")]
