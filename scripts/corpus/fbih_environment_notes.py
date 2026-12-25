"""Notes, article titles and act definitions' texts for fbih_environment.py (MH-1624)."""
CHECKED = ("Later amendments looked for in the act lists of Službene novine FBiH on sluzbenilist.ba, 2000 to 2026 (gazette_toc.py, "
           "2026-12-24; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 show no list and were not conclusive): ")
REGISTER = ("Text from the Government of FBiH's old register of laws (fbihvlada.gov.ba/bosanski/zakoni, Bosnian page), read in the "
            "Internet Archive's copy because the Government's site shows automated readers a browser check. ")
PDF = ("Text of the law as adopted, from the Parliament of FBiH's PDF; not compared with the gazette pages, whose text needs "
       "a subscription. ")
GAZETTE = ("Text from the gazette pages posted by the Federal Ministry of Agriculture, Water Management and Forestry "
           "(fmpvs.gov.ba); of the three language versions they print, the Bosnian one. Words the tight setting breaks "
           "('or gan', 'pe riod') and lines the columns break were joined (BROKEN and goes_on in the recipe). ")
NOTES = {
    "environment": [
        PDF + "The amending laws of the old law (33/03, 38/09) ended with it (čl. 148).",
        CHECKED + "none to 15/21.",
        "Typing errors kept as on the PDF ('starteške', 'nosoca'), but Cyrillic letters inside Latin words ('strаtegiju', "
        "'OКOLINSKIH') were replaced by the Latin ones. The first chapter's number and title, printed on two lines, stand on one."],
    "air": [
        PDF + "The file is in the folder of drafts and is named 'Prijedlog', but it carries the names of the chairs of both "
        "houses and stands beside the waste amendments of the same gazette issue.",
        CHECKED + "none to 72/24. The law ends the old one (33/03, 4/10).",
        "In čl. 39 st. (2) the standards' roman list marks ('i.', 'ii.') are printed as here."],
    "advocates": [
        PDF + "It ends the old law (40/02, 29/03, 18/05, 68/05, 42/11).",
        CHECKED + "none to 1/25."],
    "water": [
        GAZETTE + "The article titles, printed in bold on the article's first line, are kept as headings; each was found also in "
        "the retyped Serbian-language copy on the Ministry's site (zakon-vode-7006.pdf).",
        CHECKED + "none to 70/06.",
        "čl. 5: the watercourses and reservoirs of a district are printed in two columns; each line here holds a row of both "
        "('1. Sava 1. Hazna'), and 'Sve preostale vode su vode II. kategorije.' closes the paragraph.",
        "čl. 170 st. (1): the gazette prints the calculation rules of two charges as lines of their own between the items; they are "
        "kept in the paragraph, whose points the other paragraphs cite."],
    "hunting": [
        GAZETTE + "8/10 (in force the day after publication) and 81/14 are gazette pages from the same site; 8/10 is set in a "
        "Latin YU font and was decoded (yu_font.py).",
        "The result was compared with the Ministry's unofficial working consolidation (Zakon-lovstvo-preciscena-verzija.pdf): no "
        "difference of substance (it words the final provisions as the amending law's own and puts t. 13a before t. 14).",
        CHECKED + "none after 81/14.",
        "As printed: 'ako.' for 'ako:' and 'prekšraj' (8/10 čl. 3, 4); čl. 34 st. 1 without a conjunction after 81/14 čl. 15. "
        "čl. 48: the quotation in 81/14 closes two paragraphs early; both belong to the article, since čl. 83 cites its st. 7. "
        "81/14 čl. 40 (the federal minister adjusts the bylaws) and its transitional rules are not in this text."],
    "veterinary": [
        GAZETTE + "Compared word by word with the Government register's copy, typed without diacritics: the same text, but for "
        "small words and typing slips.",
        CHECKED + "none to 46/00, and no FBiH law that repeals it. The state Zakon o veterinarstvu u Bosni i Hercegovini (34/02) "
        "came later (state/zakon-o-veterinarstvu-u-bosni-i-hercegovini, MH-1637) and does not repeal this law: its čl. 102 ends "
        "only the laws 2/92, 13/94 and 14/78. Its čl. 99 names 46/00 and gives the entities one year from its entry into force to "
        "bring it into line, and čl. 98 st. 2 keeps the bylaws made under 46/00 in use where not contrary to it. No FBiH act that did so "
        "was found, so 46/00 stands as published beside the state law; where the two differ is a question for the candidate "
        "search, not settled here.",
        "Items whose number has no full stop in the gazette ('3 u slučaju', čl. 2, 91, 99, 143, 144) were given one.",
        "Section 4 of part V numbers its headings a) to c) and then a) to e) again; two headings are both numbered as printed."],
    "waste": [
        REGISTER + "72/09 is a page of the same register, 92/17 and 72/24 are the Parliament's PDFs of the laws as adopted.",
        CHECKED + "none after 72/24.",
        "čl. 53: its changes by 72/09 čl. 13 and 92/17 čl. 5 are not all in the edit list, because 72/24 čl. 5 replaced the whole "
        "article. For a time between 72/09 and 72/24 read the amending laws: the fines were 10.000 to 40.000 KM under 92/17.",
        "Page and amending law differ: 72/09 čl. 8 replaces 'termalna obrada' where the page has 'termalno odlaganje' (čl. 33); 72/24 "
        "čl. 1 replaces 'Upravljanje' where it has 'Upravaljanje' (čl. 3). The replacements were made there. Grammar left by the "
        "amendments is kept ('svake pet godine', čl. 19; 'fizičke tretmane', čl. 33; 'i da:', čl. 39). The capital in čl. 39 st. 4 is "
        "ours, the clause before it being deleted. čl. 12: only 'tretmana otpada' was replaced, so 'i njegovog odlaganja' stays.",
        "Paragraphs are not numbered except in čl. 33a and 53; the paragraphs 72/24 adds to čl. 49 and 58 as '(2)' and '(9)' stand "
        "without their numbers. čl. 52, the law's own criminal offences, has never been amended.",
        "čl. 5: the principles are kept as lines of one paragraph; the page prints them without list marks. čl. 8: the title is "
        "printed with a full stop. The number 'Članak 37.' is written 'Član 37.' as in the other articles."],
    "noise": [
        REGISTER.rstrip(),
        CHECKED + "none to 110/12.",
        "Tables 1 to 4 (čl. 31) are pictures in Croatian on the register's page, not text (35hrv_clip_image002.gif, "
        "35hrv_clip_image004.gif, read from the Internet Archive's copy of 2025-11-24). Table 2, highest permitted outdoor level in dBA "
        "(Leq day / Leq night / L1): I hospital and spa 45/40/60; II tourist, recreation, convalescence 50/40/65; III purely "
        "residential, education and health institutions, public green areas 55/45/70; IV commercial, business, residential, and "
        "residential along traffic corridors, stores without heavy transport 60/50/75; V business, administrative, commercial, crafts, "
        "services 65/60/80; VI industrial, storage, services and traffic area without housing 70/70/85.",
        "Table 1, rooms, from outside sources (15-min Leq day / night / L1): hospital wards 35/30/45, surgeries 40/40/55, operating "
        "block 35/35/50; hotel rooms of 5 stars 35/30/45 (sources in the building and stationary) and 40/35/50 (moving), of 4 stars "
        "40/35/50 and 45/40/55, dormitories 40/35/55 and 45/35/55; lecture halls and classrooms 40/40/50, university offices "
        "35/35/50, school offices 40/40/50, reading rooms 40/40/45; cinemas 35/35/45, theatres and concert halls 30/30/35; "
        "children's rest rooms 40/35/50 and 45/35/50, rooms for work with children 45/45/50; bedrooms and living rooms "
        "40/30/45 and 45/35/50.",
        "Table 3, workplaces (Leq): 1. mostly intellectual or routine work 55; 2. control of a group's work, speech or telephone "
        "50; 3. control of intellectual work, work only by telephone 45; 4. great concentration 40; 5. mental work such as "
        "drafting concepts 35. Table 4, corrections (Leq / LAmax): aircraft -5/-10, railway -5/-10, impulse noise +5/+10, "
        "distinct tones +5/+5.",
        "Typing errors of the page kept ('Bukaje', 'bukeu', 'iobjektima', 'usklađivan?e'); in čl. 3 it lost the letter before 'Pa' "
        "('P0 = 20 Pa-20x10-6 Pa', that is 20 µPa)."],
    "fishing": [
        REGISTER + "10/25 is the Parliament's PDF of the law as adopted.",
        CHECKED + "none after 10/25. 27/10, which 10/25 cites, is a correction of the Croatian text only ('Ispravka Zakona o "
        "slatkovodnom ribarstvu (objavljenog na hrvatskom jeziku)'); its text was not found and it does not touch the Bosnian one.",
        "The page lost the numbers of most list items (some remain: '4. ugovor se može'). Each item stands on its own line, in the "
        "printed order, so that 'član 46. tač. 5.' is the fifth line after the opening words. Group titles printed above an "
        "article ('Ribički ispit') are kept as its section.",
        "10/25 čl. 1 cites '(u daljnjem tekstu: …)' where the page has '(u daljem tekstu: …)' (čl. 5); its words end with a full stop."],
    "nature": [
        REGISTER + "10/25 is the Parliament's PDF of the law as adopted (MH-1636).",
        CHECKED + "none but 10/25. The law ends the old one (33/03).",
        "The page breaks its lines in mid-sentence; they were joined before a small letter and at the places of NATURE_JOIN. Paragraphs "
        "are not numbered and are cited by position. Checked against the paragraphs and indents 10/25 names: they agree, but for the "
        "slips named below. čl. 28: the page runs 'Popis iz stava 6. …', which 10/25 čl. 8 calls st. 8, on in the line of st. 7, where it stays.",
        "Group titles printed above an article are its section, the names of the categories (čl. 135 to 141) its heading. čl. 134: the "
        "lines '(1)' to '(6)' are the indents the law and 10/25 cite as 'stav 1. alineja 1.' to '6.'.",
        "10/25 cites these places wrongly; the change was made where its words fit: čl. 34 ('stav 2', the words 'Ako se' open "
        "čl. 129 st. 3); čl. 38 ('dosadašnji st. 5. i 6.', čl. 144 had five paragraphs, so its st. 4 and 5 became 5 and 6 and the words "
        "'uz saglasnost' changed are in the present st. 6); čl. 3 (čl. 8 st. 4: the old indents 5 to 16 become 13 to 24, not 25).",
        "10/25 read with a repair: čl. 75 to 78, bands 'u iznosu od 500 KM' replaced by 'od 2000 KM …' without a doubled 'od'; čl. 40 "
        "'u Federalnom odnosno kantonalnom ministarstvu' without a doubled 'ministarstvu' (čl. 147 st. 2); čl. 81 ('rok od tri godine "
        "produžava se do kraja 2025. godine') written into čl. 243 st. 1 as 'do kraja 2025. godine'; čl. 54 and 58, commas around the "
        "inserted words. 'Sedra' was put in the case each place needs, as 10/25 orders; čl. 127 st. 3 got the comma it lacked.",
        "10/25 carried out to the letter although the result limps: čl. 196 st. 2 ends 'dozvolu Federalnog.' (the noun 'ministarstva' is "
        "deleted); čl. 170 st. 2 'određen Zakon o eksproprijaciji (…) koji uređuje izvlaštenje nekretnina'; čl. 38 st. 2; čl. 232, "
        "'minerale, sedre, sigovine'; čl. 239 and 244 'pet godine', '5 godine'.",
        "References 10/25 did not adjust: čl. 232 cites čl. 40 st. 3 and 4 (now 4 and 5), čl. 99 st. 7 and 8 (now 8 and 9) and čl. 125 "
        "st. 4 (now three paragraphs); čl. 232, 234 and 235 cite paragraphs of the old čl. 131, which 10/25 replaced; čl. 158a cites "
        "čl. 158 st. 3, which 10/25 čl. 49 made st. 1. čl. 232 cites čl. 44 st. 5 for the duty to report a cave, which stood in st. 6 "
        "already in 66/13. 10/25 čl. 83 and 84 (a consolidated text to be made; in force on the eighth day after publication) are not "
        "in this text.",
        "Kept as printed on the page: 'proctor', 'ilisirovina', 'sirovina' for 'sigovina' (čl. 130), 'void' for 'vodi', 'čl132.'."],
    "monuments": [
        REGISTER + "So are the three amending laws. The High Representative's amending law 8/02, which 27/02 confirms (čl. 6), "
        "was not read; its changes are taken from 27/02.",
        "The law was published as 'Zakon o zaštiti dobara koja su odlukama Komisije za zaštitu nacionalnih spomenika proglašena kao "
        "nacionalni spomenik Bosne i Hercegovine'; 27/02 čl. 1 gave it its present title.",
        CHECKED + "none after 51/07.",
        "čl. 6 was deleted by 51/07 čl. 2. čl. 8 still refers to it and to 'kriteriji 2(2), 6. i 7.(1)', which 51/07 replaced. In "
        "čl. 14 the law cited is the Zakon of čl. 5 st. 1 (2/06), as 51/07 čl. 7 left it.",
        "The law has no penal provisions. FBiH's general protection of cultural property (the SRBiH law of 1985 taken over) was not "
        "looked for here."],
}
FISHING_TITLES = ("Privredni ribolov", "Sportsko-rekreacioni ribolov", "Sportsko-ribolovni savez Federacije BiH",
                  "Ribički ispit", "Dozvole", "VII UPRAVNI NADZOR", "Upravni nadzor", "Inspekcijski nadzor")
NATURE_TITLES = (
    "Opšte mjere", "Uređenje prostora i korištenje prirodnih dobara", "Ocjena prihvatljivosti za ekološku mrežu i zahvati u prirodu",
    "Ublažavanje štetnih posljedica na prirodu nastalih zahvatima u prirodu ili korištenjem prirodnih dobara", "Pejzaži", "Ekosistemi",
    "Držanje, uzgoj i trgovina divljim vrstama i podvrstama", "Posebna zaštita divljih vrsta/podvrsta",
    "Strogo zaštićene divlje vrste i podvrste", "Zaštićene divlje vrste i podvrste", "Genetička raznolikost",
    "Autohtone odomaćene vrste/podvrste", "Zaštićeni minerali, fosili i sigovine",
    "Pronalazak minerala, fosila te sigovina i istraživanje nalazišta", "Korištenje minerala, fosila i sigovina",
    "Zaštićene prirodne vrijednosti", "Postupak proglašavanja zaštićenih prirodnih vrijednosti",
    "Upravljanje zaštićenim prirodnim vrijednostima", "Provođenje zaštite", "Korištenje zaštićenih prirodnih vrijednosti",
    "Pravo prvokupa i ograničenja u pravnom prometu", "Izvlaštenje i ograničenje vlasničkog prava", "Naknada štete", "Podsticajne mjere",
    "Koncesije", "Osnovni dokumenti zaštite prirode", "Obavljanje upravnih i stručnih poslova zaštite prirode",
    "Obavljanje stručnih poslova zaštite prirode", "Obavještavanje javnosti", "Sudjelovanje javnosti u odlučivanju",
    "Čuvanje i korištenje podataka", "Priznanja i nagrade za postignuća u zaštiti prirode", "Upravni nadzor",
    "Organizacija vršenja inspekcijskog nadzora", "Ovlaštenja inspektora", "Stručni poslovi po nalogu inspekcije",
    "Inspekcijski postupci", "Nadležnost i ovlaštenje za odlučivanje o prekršaju")
WATER_TITLES = {
    4: "Definicije", 13: "Vodni objekti", 21: "Upravljanje vodama", 22: "Ciljevi upravljanja vodama",
    28: "Priprema prvog plana upravljanja vodama", 29: "Posebne dužnosti agencije za vode u upravljanju vodama",
    44: "Korištenje voda", 58: "Zabrana pranja vozila", 60: "Prijevoz opasnih materija", 63: "Vađenje materijala",
    67: "Zone sanitarne zaštite u planovima upravljanja vodama", 77: "Područja namijenjena zaštiti staništa ili vrsta",
    80: "Uređenje vodotoka i drugih voda", 81: "Održavanje vodotoka, vodnog dobra i vodnih objekata",
    83: "Planiranje i izvođenje uređenja", 87: "Poplavno područje", 88: "Erozivno područje", 93: "Način provođenja mjera",
    95: "Opće zabrane", 103: "Evidencija inspekcijskih pregleda", 105: "Obaveza ustupanja podataka za ISV",
    108: "Sadržaj vodnog akta", 128: "Dodatni uvjeti u izdatom vodnom aktu", 137: "Trajno oduzimanje", 140: "Služnosti",
    141: "Pravo prijelaza preko zemljišta", 168: "Izvori sredstava", 171: "Visina posebne vodne naknade",
    172: "Oslobađanje od plaćanja posebnih vodnih naknada", 175: "Kamata na zakašnjele uplate", 176: "Platni nalog",
    182: "Zajednička odredba", 186: "Predmet inspekcijskog nadzora", 197: "Obaveze agencija za vode prema vodnoj inspekciji",
    212: "Osnivanje savjetodavnog vijeća vodnog područja", 213: "Planski dokumenti",
    215: "Neriješeni zahtjevi za izdavanje vodoprivrednih akata", 217: "Postupci po žalbama",
    221: "Primjena postojećih podzakonskih propisa", 223: "Prestanak primjene zakona",
    224: "Stupanje na snagu i početak primjene",
}
