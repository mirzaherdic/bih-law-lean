"""The treaties recognition_treaties.py ingests: where each is printed, its notes, its word fixes and its tables (MH-3007)."""
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=7&GodinaIzdanja={}"
TREATY = "This is an international treaty: it stands under the legal order that ratified it, with rank 'law' (corpus/README.md, MH-244). "
LISTS = ("Amendments and denunciation: none in the act lists of Međunarodni ugovori 2001-2026 (read 2026-12-29); issues not checked: 2002: 9; "
         "2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9.")
KOSOVO = ("Left out: the footnote on Kosovo (its name does not prejudge its status and accords with UN Security Council Resolution 1244/1999 and "
          "the opinion of the International Court of Justice), the closing formula, the signatures and the certification. ")
DEPOSIT = ("It enters into force on the 30th day after the third deposit, for the parties that have deposited; for a later party, on the 30th day after "
           "its own deposit ({}). ")

LISBON = "konvencija-o-priznavanju-kvalifikacija-koje-se-odnose-na-visoko-obrazovanje-u-evropskoj-regiji"
GLOBAL = "globalna-konvencija-o-priznavanju-visokoskolskih-kvalifikacija"
BALKANS = "sporazum-o-priznavanju-visokoskolskih-kvalifikacija-na-zapadnom-balkanu"
ACCESS = "sporazum-o-pristupu-visokom-obrazovanju-i-prijemu-na-studije-na-zapadnom-balkanu"
DOCTORS = "sporazum-o-priznavanju-strucnih-kvalifikacija-doktora-medicine-doktora-dentalne-medicine-i-arhitekata"
NURSES = "sporazum-o-priznavanju-strucnih-kvalifikacija-medicinskih-sestara-veterinara-farmaceuta-i-babica"


def published(issue: str, date: str) -> dict:
    return {"issue": f"Međunarodni ugovori {issue}", "date": date, "source": "the header of the issue's pages (sluzbenilist.ba PDF, MH-3007)"}


ACTS = {
    LISBON: {
        "title": "Konvencija o priznavanju kvalifikacija koje se odnose na visoko obrazovanje u evropskoj regiji",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 16/03", "url": ISSUE.format(16, 2003), "file": "issue.pdf", "pages": (1, 8), "yu": True,
        "terms": {"čl. I": r"[А-ШЂЈЉЊЋЏ]{2,}[А-ШЂЈЉЊЋЏ ]+( \(.*)?$|[А-ШЂЈЉЊЋЏ]{4,} \("},
        "start": "На основу члана V", "consent": "103/03", "stop": "Temeljem članka V", "preamble": "Чланице ове конвенције", "closing": "У потврду чега",
        "decision": "Одлука о ратификацији (Предсједништво БиХ, број 01-2119-8/03, 19. новембар 2003. године)", "articles": 44,
        "published": published("16/03", "2003-12-19"),
        "notes": [
            TREATY + "It is the Lisbon Recognition Convention of the Council of Europe and UNESCO (ETS 165, 11 April 1997). Entry 'odluka' is the "
            "Presidency's ratification decision of 19 November 2003 (consent of the Parliamentary Assembly 103/03 of 29 October 2003). (MH-3007)",
            "It binds BiH: signed on 17 July 2003 (UNESCO's page of the convention), ratified by the decision here, and BiH stands in the Council "
            "of Europe's list of parties. In force for BiH since 1 March 2004, after the deposit on 9 January 2004 (Dutch treaty database, treatydatabase.overheid.nl, "
            "treaty 007848, read 2027-01-01; it fits čl. XI.2: first day of the month after one month from the deposit). The database lists no reservation or declaration of BiH, "
            "so neither one under čl. XI.7 nor the statement of čl. II.1 and II.2. The Council of Europe's own page refused automated requests. (MH-3169)",
            "The print departs from the English text: čl. XI.3 has no st. 4 (entry into force for acceding states), which čl. XI.9 st. 2 cites; in čl. IV.8 non-traditional "
            "qualifications 'prihvataju se na isti način', in English they 'shall be assessed in a similar manner'; in čl. III.3 st. 3 the information is 'o nosiocu' "
            "(about the holder), in English it goes to the holder. (MH-3169)",
            "Printed once, in Cyrillic (decision and text; the title above is our transliteration), in the free PDF of the whole issue; the act list of 16/03 on sluzbenilist.ba leaves this item "
            "(115) out. 'mutatis mutandis' is set in Cyrillic letters in čl. II.1 and in Latin in čl. IV.2. The authentic texts are the "
            "English, French, Russian and Spanish. Left out: the closing formula and signatures.",
            "The text layer splits words set with wide gaps ('ди плома', 'пе риод'); scripts/corpus/recognition_treaties_data.py lists each repair. "
            "Slips of the print are kept, among them 'дерогирање' for 'дерогација' in čl. II.3.",
            "Later treaties on the same matter: the Global Convention (2/25; its čl. 19 governs the relation) and the Western Balkans agreements "
            "(1/24, 6/25). (MH-3007)",
            LISTS]},
    GLOBAL: {
        "title": "Globalna konvencija o priznavanju visokoškolskih kvalifikacija",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 2/25", "url": ISSUE.format(2, 2025), "file": "issue.pdf", "pages": (15, 22),
        "titles": True, "untitled": ("čl. 1", "čl. 2", "čl. 3"), "terms": {"čl. 1": r"[^(]"},
        "start": "Na osnovu člana V", "consent": "1757/24", "stop": "Na temelju članka V", "preamble": "Generalna konferencija", "closing": "@@",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-3266-26/24, 12. decembra 2024. godine)", "articles": 25,
        "published": published("2/25", "2025-02-03"),
        "notes": [
            TREATY + "It is UNESCO's Global Convention of 25 November 2019. Entry 'odluka' is the Presidency's ratification decision of 12 December 2024 "
            "(consent of the Parliamentary Assembly 01,02-21-1-1757/24 of 12 November 2024). (MH-3007)",
            "In force for BiH since 18 June 2025, three months after its deposit on 18 March 2025; in force generally since 5 March 2023 (Dutch treaty "
            "database, treatydatabase.overheid.nl, treaty 013577). Čl. 20 has rules for parties with a federal or non-unitary system.",
            "Source: Bosnian edition in the free PDF of the whole issue, from p. 15. Čl. 1-3 are printed without a title; the sentence over čl. 4-11 ('Ova konvencija utvrđuje sljedeće obaveze …') stands in their `part`. Slips of the print "
            "are kept (the Universal Declaration dated 1945; 'neformalno učenje' for both informal and non-formal learning in čl. 1): the authentic texts are those of čl. 25.",
            LISTS]},
    BALKANS: {
        "title": "Sporazum o priznavanju visokoškolskih kvalifikacija na Zapadnom Balkanu",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 1/24", "url": ISSUE.format(1, 2024), "file": "issue.pdf", "pages": (117, 120), "caps": True,
        "start": "Na osnovu člana V", "consent": "2104/23", "stop": "Na temelju članka V", "preamble": "Predstavnici Albanije", "closing": "Berlin, 3.11.2022.",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-3445-70/23, 27. novembra 2023. godine)", "articles": 17,
        "published": published("1/24", "2024-01-15"),
        "notes": [
            TREATY + "Signed in Berlin on 3 November 2022 by Albania, BiH, Kosovo, Montenegro, North Macedonia and Serbia. Entry 'odluka' is the Presidency's "
            "ratification decision of 27 November 2023 (consent of the Parliamentary Assembly 01,02-21-1-2104/23 of 31 October 2023). (MH-3007)",
            DEPOSIT.format("čl. 14") + "In force generally: the declaration of the EU-Western Balkans summit of 13 December 2023 (eeas.europa.eu) welcomes its entry "
            "into force, and the Regional Cooperation Council says that all six ratified.",
            "By a notice of CIP, the state centre for information and recognition (cip.gov.ba, news 98, 6 March 2024), it entered into force for BiH on 21 February 2024; "
            "that is a statement of a state body, not the depositary's. General entry into force: 1 June 2023, for North Macedonia, Albania and Kosovo (MIA, 1 June 2023; "
            "list of the Albanian foreign ministry). The day of BiH's deposit was not found. (MH-3170)",
            "Source: Bosnian edition in the free PDF of the whole issue, from p. 117. " + KOSOVO,
            LISTS]},
    DOCTORS: {
        "title": "Sporazum o priznavanju stručnih kvalifikacija doktora medicine, doktora dentalne medicine i arhitekata u kontekstu Srednjoevropskog "
                 "sporazuma o slobodnoj trgovini",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 1/24", "url": ISSUE.format(1, 2024), "file": "issue.pdf", "pages": (124, 133),
        "titles": True, "untitled": ("čl. 24",), "annexes": 3, "first_annex": "Priznavanje na osnovu usklađivanja minimalnih",
        "start": "Na osnovu člana V", "consent": "2103/23", "stop": "Na temelju članka V", "preamble": "Predstavnici Albanije", "closing": "Sporazum je sastavljen",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-3445-71/23, 27. novembra 2023. godine)", "articles": 25,
        "published": published("1/24", "2024-01-15"),
        "notes": [
            TREATY + "Signed in Berlin on 3 November 2022 under CEFTA 2006 by Albania, BiH, Kosovo, Montenegro, North Macedonia and Serbia. Entry 'odluka' is "
            "the Presidency's ratification decision of 27 November 2023 (consent of the Parliamentary Assembly 01,02-21-1-2103/23 of 31 October 2023). (MH-3007)",
            DEPOSIT.format("čl. 21") + "In force generally: the declaration of the EU-Western Balkans summit of 13 December 2023 (eeas.europa.eu) welcomes the entry "
            "into force of the agreements on diplomas and professional qualifications signed in 2022. The parties adapt their laws within 18 months of the entry into force (čl. 19).",
            "By a notice of CIP, the state centre for information and recognition (cip.gov.ba, news 98, 6 March 2024), it entered into force for BiH on 21 February 2024; "
            "that is a statement of a state body, not the depositary's. General entry into force: 1 June 2023 (list of the Albanian foreign ministry). (MH-3170)",
            "Aneks I (doktor medicine; the gazette prints its title without the word 'ANEKS I'), II (doktori dentalne medicine) and III (arhitekt) are whole "
            "entries, their own articles being paragraphs that open with 'Član N.'. Tables of evidence of qualifications are printed as empty header rows, "
            "to be filled under čl. 20. Aneks I čl. 8: the empty columns 'Strana' and 'Naziv' are left out, one line per speciality.",
            "Source: Bosnian edition in the free PDF of the whole issue, from p. 124. " + KOSOVO + "Slips of the print are kept: 'Gerijatrija' and 'Bolesti "
            "bubrega' twice in Aneks I čl. 8, 'Prakse' three times in Aneks II čl. 4, 'Aneksa I' in the lead of Aneks II.",
            LISTS]},
    NURSES: {
        "title": "Sporazum o priznavanju stručnih kvalifikacija medicinskih sestara, veterinara, farmaceuta i babica u kontekstu Centralnoevropskog "
                 "sporazuma o slobodnoj trgovini",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 6/24", "url": ISSUE.format(6, 2024), "file": "issue.pdf", "pages": (11, 21),
        "titles": True, "untitled": ("čl. 24",), "annexes": 4,
        "start": "Na osnovu člana V", "consent": "1355/24", "stop": "Na temelju članka V", "preamble": "Predstavnici Albanije", "closing": "Sporazum je sačinjen",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-2700-2/24, 12. oktobra 2024. godine)", "articles": 25,
        "published": published("6/24", "2024-10-29"),
        "notes": [
            TREATY + "Signed in Tirana on 16 October 2023 under CEFTA 2006 by Albania, BiH, Kosovo, Montenegro, North Macedonia and Serbia. Entry 'odluka' is "
            "the Presidency's ratification decision of 12 October 2024 (consent of the Parliamentary Assembly 01,02-21-1-1355/24 of 10 October 2024). (MH-3007)",
            DEPOSIT.format("čl. 21") + "In force for BiH by 16 October 2025 by a press report only: Radio Slobodna Evropa of that day names it among the agreements that "
            "'su i zvanično stupili na snagu u BiH'. The Cooperation and Development Institute (Tirana, 10 December 2024) counts BiH as having ratified and in the phase of "
            "implementation, and the Regional Cooperation Council says that all six ratified. No official statement for BiH and no day of deposit or of entry into force were found, "
            "also on a second look (MH-3171). The day is not before 11 November 2024 (30 days after the ratification decision), so the 18 months of čl. 19 end between "
            "11 May 2026 and 16 April 2027, if the report is right. A finding that rests on it says so and claims no day.",
            "Aneks I (medicinske sestre odgovorne za opću njegu), II (veterinari), III (babice) and IV (farmaceuti) are whole entries, their own articles being "
            "paragraphs that open with 'Član N.'. The gazette prints 'PRIZNAVANJE NA OSNOVU KOORDINACIJE MINIMALNIH UVJETA OBRAZOVANJA' over all four. "
            "Tables of evidence of qualifications are printed as empty header rows, to be filled under čl. 20.",
            "Source: Bosnian edition in the free PDF of the whole issue, from p. 11. " + KOSOVO + "Slips of the print are kept: 'Vijeća' where advice is meant "
            "(Aneks I čl. 1, III čl. 3, IV čl. 2), '1. Biohemija' in the list of Aneks II čl. 3, 'Dodatak' for 'Aneks'.",
            LISTS]},
    ACCESS: {
        "title": "Sporazum o pristupu visokom obrazovanju i prijemu na studije na Zapadnom Balkanu",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 6/25", "url": ISSUE.format(6, 2025), "file": "issue.pdf", "pages": (179, 182),
        "start": "Na osnovu člana V", "consent": "1181/25", "stop": "Na temelju članka V", "preamble": "Predstavnici Albanije", "closing": "Sporazum je sastavljen",
        "decision": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-1655-42/25, 4. jula 2025. godine)", "articles": 11,
        "published": published("6/25", "2025-07-28"),
        "notes": [
            TREATY + "Signed in Berlin on 14 October 2024 by Albania, BiH, Kosovo, Montenegro, North Macedonia and Serbia. Entry 'odluka' is the Presidency's "
            "ratification decision of 4 July 2025 (consent of the Parliamentary Assembly 01,02-21-1-1181/25 of 26 June 2025). Its čl. 7 has the parties recognise "
            "qualifications of secondary education for access to higher education. (MH-3007)",
            DEPOSIT.format("čl. 9") + "In force in four parties by 16 October 2025: the chair's conclusions of the Western Balkans economic ministerial of that day "
            "(gov.uk) note 'its ratification and entry into force in 4 WB6 signatories'. They do not name the four; Albania, BiH, Montenegro and North Macedonia are those that "
            "had ratified by 21 July 2025 (Cooperation and Development Institute, 23 July 2025), and Radio Slobodna Evropa (16 October 2025) says of this and the other agreements "
            "that they 'su i zvanično stupili na snagu u BiH'. So it binds BiH by inference; no official statement for BiH and no day were found. A finding that rests on it "
            "says so and claims no day. (MH-3170)",
            "Source: Bosnian edition in the free PDF of the whole issue, from p. 179. " + KOSOVO + "Čl. 7 st. 5 and 6 have the same text, but st. 6 adds "
            "'omogućavajući pohađanje nastave, ali ne i polaganje ispita'; so does the Serbian translation in the bill of ratification (paragraf.rs).",
            LISTS]},
}

FIXES: dict[str, list[tuple[str, str, int]]] = {slug: [] for slug in ACTS} | {
    LISBON: [
        ("ди плома", "диплома", 13), ("сту па ", "ступа ", 6), ("пе риод", "период", 4), ("про грам", "програм", 2), ("цен тре", "центре", 2),
        ("ел е мент", "елемент", 1), ("тер мини", "термини", 1), ("ОР ГАН", "ОРГАН", 1), ("ПРО ГРАМ", "ПРОГРАМ", 1), ("ПЕ РИОД", "ПЕРИОД", 1),
        ("ста тус", "статус", 1), ("Ор ган ", "Орган ", 1), ("ор ган ", "орган ", 1), ("про це дуре", "процедуре", 1), ("сту дент ", "студент ", 1),
        ("му та - тис му тан дис", "мутатис мутандис", 1), ("mu ta - tis mu tan dis", "mutatis mutandis", 1), ("mu ta tis mu tan dis", "mutatis mutandis", 2),
        ("закони- ма", "законима", 1), ("при-с тупа", "приступа", 1), ("Ди - плома", "Диплома", 1), ("призна-вању", "признавању", 1),
        ("UNESCO- а", "UNESCO-а", 1), ("дру- га", "друга", 1), ("нотифи- кација", "нотификација", 1), ("ратифика- ције", "ратификације", 1),
        ("приступа- ња", "приступања", 1), ("конве- нције", "конвенције", 1), ("чланицао својој", "чланица о својој", 1), ("члана В.1", "члана V.1", 1),
        ("1 .Носиоци", "1. Носиоци", 1), ("става 1.и 2.", "става 1. и 2.", 1), ("образовање,науку", "образовање, науку", 1),
        ("ставу 1.,у", "ставу 1., у", 1), ("( високом образовању )", "(високом образовању)", 1), ("( у институције", "(у институције", 1),
        ("( институција или програма )", "(институција или програма)", 1), ("и/ или", "и/или", 4), ("регији ;", "регији;", 1),
        ("XI.8, и ј) сваком", "XI.8, и\nј) сваком", 1),
        ("члан IV.8 члан V.3 члан VI.3 члан VIII.2 члан IX.3 Никаква", "члан IV.8\nчлан V.3\nчлан VI.3\nчлан VIII.2\nчлан IX.3\nНикаква", 1),
    ],
    DOCTORS: [("2. Ostale potvrde Kako", "2. Ostale potvrde\nKako", 1), ("3. Format i jezik Sve", "3. Format i jezik\nSve", 1)],
    NURSES: [("2. Ostali certifikati Da bi", "2. Ostali certifikati\nDa bi", 1), ("3. Format i jezik Sve", "3. Format i jezik\nSve", 1),
             ("prerada hrane) Praktična", "prerada hrane)\nPraktična", 1), ("klinička obuka Ova obuka", "klinička obuka\nOva obuka", 1)],
}

DENTAL = "Aneks I čl. 8"
SPECIALITIES = [
    ("Anestezija", "Opća hirurgija"), ("Neurološka hirurgija", "Akušerstvo i ginekologija"), ("Opća (interna) medicina", "Oftalmologija"),
    ("Otorinolaringologija", "Pedijatrija"), ("Respiratorna medicina", "Urologija"), ("Ortopedija", "Patološka anatomija"),
    ("Neurologija", "Psihijatrija"), ("Dijagnostička radiologija", "Radioterapija"), ("Plastična hirurgija", "Klinička biologija"),
    ("Mikrobiologija - bakteriologija", "Biološka hemija"), ("Imunologija", "Torakalna hirurgija"), ("Pedijatrija", "Vaskularna hirurgija"),
    ("Kardiologija", "Gastroenterologija"), ("Reumatologija", "Opća hematologija"), ("Endokrinologija", "Fizioterapija"),
    ("Neuropsihijatrija", "Dermatovenerologija"), ("Radiologija", "Dječija psihijatrija"), ("Gerijatrija", "Bolesti bubrega"),
    ("Gerijatrija", "Bolesti bubrega"), ("Infektivne bolesti", "Socijalna medicina"), ("Farmakologija", "Medicina rada"),
    ("Alergologija", "Nuklearna medicina"), ("Maksilofacijalna hirurgija (osnovno medicinsko osposobljavanje)", "Biološka hematologija"),
    ("Stomatologija", "Dermatologija"), ("Venerologija", "Tropska medicina"), ("Gastroenterološka hirurgija", "Urgentna medicina"),
    ("Klinička neurofiziologija", "Dentalna, oralna i maksilofacijalna hirurgija (osnovno medicinsko i stomatološko osposobljavanje)"),
    ("Medicinska onkologija", "Medicinska genetika"),
]
TABLES: dict[str, dict[str, list[str]]] = {
    DOCTORS: {
        "Aneks I čl. 6": ["Strana | Dokaz o formalnim kvalifikacijama | Organ koji dodjeljuje kvalifikaciju | Propratna potvrda uz kvalifikaciju | "
                          "Referentni datum"],
        "Aneks I čl. 7": ["Strana | Dokaz o formalnim kvalifikacijama | Organ koji dodjeljuje kvalifikaciju | Referentni datum"],
        "Aneks I čl. 9": ["Strana | Dokaz o formalnim kvalifikacijama | Stručno zvanje | Referentni datum"],
        "Aneks II čl. 4": [
            "A. Osnovni predmeti:", "Hemija", "Fizika", "Biologija",
            "B. Medicinsko-biološki predmeti i opšti medicinski predmeti:", "Anatomija", "Embriologija", "Histologija, uključujući citologiju",
            "Psihologija", "Biohemija (ili psihološka hemija)", "Patološka anatomija", "Opšta patologija", "Farmakologija", "Mikrobiologija",
            "Higijena", "Preventivna medicina i epidemiologija", "Radiologija", "Fizioterapija", "Opšta hirurgija",
            "Opšta medicina, uključujući i pedijatriju", "Otorinolaringologija", "Dermatovenerologija",
            "Opšta psihologija – psihopatologija – neuropatologija", "Anestezija",
            "C. Predmeti koji su direktno povezani sa stomatologijom:", "Protetika", "Stomatološki materijali i oprema",
            "Konzervativna stomatologija", "Preventivna stomatologija", "Anestetici i sedacija", "Oralna hirurgija", "Posebna patologija",
            "Klinička praksa", "Pedodoncija", "Ortodoncija", "Parodontologija", "Dentalna radiologija", "Dentalna okluzija i funkcija vilice,",
            "Profesionalna organizacija, etika i zakonodavstvo", "Socijalni aspekti stomatološke", "Prakse", "Prakse", "Prakse",
            "Maksilofacijalna hirurgija"],
        "Aneks II čl. 5": ["Strana | Dokaz o formalnim kvalifikacijama | Organ koji dodjeljuje dokaz o kvalifikaciji | "
                           "Propratna potvrda uz dokaz o kvalifikaciji | Stručno zvanje | Referentni datum"],
        "Aneks II čl. 6": ["Oralna hirurgija", "Strana | Dokaz o formalnim kvalifikacijama | Organ koji dodjeljuje dokaz o kvalifikaciji | Referentni datum",
                           "Ortodoncija", "Strana | Dokaz o formalnim kvalifikacijama | Organ koji dodjeljuje dokaz o kvalifikaciji | Referentni datum"],
        "Aneks III čl. 3": ["Strana | Dokaz o formalnim kvalifikacijama | Organ koji dodjeljuje dokaz o kvalifikaciji | "
                            "Popratna potvrda uz dokaz o kvalifikaciji | Referentna akademska godina"]},
    NURSES: {
        "Aneks I čl. 4": ["Strana | Dokaz formalnih kvalifikacija | Organ koji dodjeljuje kvalifikacije | Profesionalno zvanje | Referentni datum"],
        "Aneks II čl. 4": ["Strana | Dokaz formalnih kvalifikacija | Organ koji dodjeljuje kvalifikacije | Certifikat koji dolazi uz dokaz kvalifikacija | "
                           "Referentni datum"],
        "Aneks III čl. 5": ["Stranka | Dokaz formalnih kvalifikacija | Organ koji dodjeljuje kvalifikacije | Profesionalno zvanje | Referenca"],
        "Aneks IV čl. 4": ["Strana | Dokaz formalnih kvalifikacija | Organ koji dodjeljuje kvalifikacije | certifikat koji dolazi uz dokaz o kvalifikacijama | "
                           "Referenca"]},
}
