"""The issues, acts and notes of zdk_veterans_bylaws.py (MH-3285)."""
ISSUES = {
    "13/24": {"id": 7751, "name": "slzdk-13-2024-bs", "date": "2024-07-11", "masthead": "Godina XXIX - Broj 13 ZENICA, četvrtak, 11.07.2024.god.",
              "sha256": "1ae93cb5c7893626012b83a145b140951c300de4403afba8e07b85b12bb88fdc"},
    "26/24": {"id": 7777, "name": "slzdk-26-2024-bs", "date": "2024-12-30", "masthead": "Godina XXIX - Broj 26 ZENICA, ponedjeljak, 30.12.2024.god.",
              "sha256": "229a6c1ae0a429fe91696cb5023cc2987c9cd3521c60882bdc8281c64a814364"},
    "1/25": {"id": 7779, "name": "slzdk-01-2025-bs", "date": "2025-01-20", "masthead": "Godina XXX - Broj 1 ZENICA, ponedjeljak, 20.01.2025.god.",
             "sha256": "d1e6433163424d5cb2add30284d9fddfd600cc2fd886688304885a790aaee7f0"},
    "7/25": {"id": 7793, "name": "slzdk-07-2025-bs", "date": "2025-05-27", "masthead": "Godina XXX - Broj 7 ZENICA, utorak, 27.05.2025.god.",
             "sha256": "fb1f1f5c6e8bc5b399c935dae118331976bde1c709787cdb0a444ccaa9e17e53"},
    "9/26": {"id": 7850, "name": "slzdk-09-2026-bs", "date": "2026-04-14", "masthead": "Godina XXXI - Broj 9 ZENICA, utorak, 14.04.2026.god.",
             "sha256": "0dee8e7751f4bb50828fd864146241ff1358ad33be8d3a9f4aa01c01e0dac7ed"},
}
DIVIDED = ("zemljišnoknji-žnog",)
CHECK = ("Amendment check (MH-3285, 2027-01-02): the text of every Bosnian issue from the act's own to 30/26, the last on zdk.ba, was searched for decrees, decisions, "
         "instructions and rulebooks that amend, correct, interpret or repeal it; none does.")
LAW = "zakon-o-dopunskim-pravima-branilaca-i-clanova-njihovih-porodica"
SOCIAL = "zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom"
ACTS = {}


def _act(slug, title, issue, item, pages, printed, numbers, adopted, notes=(), **more):
    if isinstance(numbers, int):
        numbers = range(1, numbers + 1)
    ACTS[slug] = {"title": title, "issue": issue, "item": f"{item}.", "pages": pages, "printed": printed, "numbers": list(numbers),
                  "adopted": adopted, "notes": list(notes), **more}


def _decree(slug, title, item, pages, numbers, number, basis, repeals, notes, **more):
    """A decree of 27 December 2024 under the veterans' law."""
    _act(slug, title, "1/25", item, pages, "-".join(map(str, pages)), numbers,
         f"Adopted by the Government at its 63rd session on 27. 12. 2024 (Broj: {number}) under {basis} of the law on supplementary rights of veterans ({LAW}, 15/24). "
         f"In force on the eighth day after publication (28. 1. 2025), but applied from 1. 1. 2025, before it was published. From that day it repeals {repeals}.", notes, **more)


_act("odluka-o-prosirenom-obimu-prava-iz-oblasti-zdravstvene-zastite-za-branioce-i-clanove-njihovih-porodica",
     "Odluka o proširenom obimu prava iz oblasti zdravstvene zaštite za branioce i članove njihovih porodica", "26/24", 1105, (1, 9), "2429-2437", 38,
     f"Adopted by the Assembly at its 35th session on 23. 12. 2024 (Broj: 01-02-21197/24) under čl. 7 st. (2) of the law on supplementary rights of veterans ({LAW}, 15/24). "
     "In force on the eighth day after publication (7. 1. 2025), but applied from 1. 1. 2025; from that day it repeals the decision of 4/15 and 15/21 (čl. 37).",
     ["The contribution rate comes from the decision on bases and rates of health insurance contributions, 12/13 and 14/13 (čl. 7 st. (4)).",
      "Kept as printed: 'Sredstava za realizaciju' (čl. 7 st. (3)), 'rješenje gradske/općinske rješava' without 'službe' (čl. 8 st. (7)), 'poprvake' (čl. 18 st. (3)), 'Podnosioc' (čl. 20), "
      "'slučaj pružanje' (čl. 27 st. (1)). The definition of the 'gradska/općinska služba' stands before the words it defines (čl. 8 st. (1)); "
      "'Komisija' means the commission of čl. 17 in čl. 17-19 and that of čl. 28 st. (2) in čl. 25-30."],
     opens=("čl. 2 '(2) Prava po ovoj Odluci mogu koristiti lica iz stava (1)'",))
_decree("uredba-o-medicinskoj-rehabilitaciji-branilaca-i-clanova-njihovih-porodica-u-banjsko-klimatskim-ljecilistima",
        "Uredba o medicinskoj rehabilitaciji branilaca i članova njihovih porodica u banjsko-klimatskim lječilištima", 3, (6, 11), 28, "02-02-21443/24", "čl. 13",
        "the decree of 4/14 and 15/21 (čl. 27)",
        ["Kept as printed: 'ministar Ministaratva' (čl. 13 st. (1)), 'rahabilitaciju' (čl. 13 st. (5)), 'POGLAVLJE IV. - ODLAZAK', 'liječilištu' (čl. 19 st. (1)), 'na medicinsku rehabilitaciji' "
         "(čl. 22 st. (2)), 'obuvaćeni' (čl. 23 st. (1)). Čl. 2 st. (4) cites a 'Lista indikacija i kontraindikacija' without saying where it is published."])
_decree("uredba-o-vanrednoj-novcanoj-pomoci-braniocima-i-clanovima-njihovih-porodica",
        "Uredba o vanrednoj novčanoj pomoći braniocima i članovima njihovih porodica", 4, (11, 14), 21, "02-02-21444/24", "čl. 21",
        "the decree of 4/14, 1/18, 15/21 and 3/24 (čl. 20)",
        ["Čl. 6 st. (4) cites 'člana 2. stav (1) tačka a), b) i c)', but čl. 2 numbers no paragraph. Kept as printed: 'da se se' (čl. 6 st. (4)), 'eventualno dopunu' (čl. 8 st. (2) a)), "
         "the gazette's name without a closing quotation mark (čl. 21)."])
_decree("uredba-o-pomoci-u-rjesavanju-stambenog-pitanja-branilaca-i-clanova-njihovih-porodica",
        "Uredba o pomoći u rješavanju stambenog pitanja branilaca i članova njihovih porodica", 5, (14, 20), 29, "02-02-21445/24", "čl. 28 st. (3)",
        "the decree of 4/14, 1/18, 15/21 and 18/22 (čl. 26)",
        ["References to numbered points that čl. 6 st. (1) does not have, its points being a) to e): 'tačka 3)' in čl. 4 st. (1) b) and 'tačka b), d) i 5)' in čl. 28.",
         "The law's čl. 28 st. (2) excludes a returnee who has solved the housing question in Bosnia and Herzegovina; čl. 19 st. (2) here, one who has solved it in the canton.",
         "Kept as printed: 'dodjeljenih' (čl. 4 st. (1) d)), 'te zahtjeva pribavljanje' (čl. 13 st. (3)), and čl. 21 st. (1), which begins 'doznačenim sredstvima' (the 'O' is missing). "
         "The Government's yearly programmes for repairs under čl. 6 st. (2) are not in the corpus."])
_decree("uredba-o-novcanoj-egzistencijalnoj-naknadi-za-demobilizirane-branioce-i-supruznike-umrlih-demobiliziranih-branilaca",
        "Uredba o novčanoj egzistencijalnoj naknadi za demobilizirane branioce i supružnike umrlih demobiliziranih branilaca", 6, (20, 24), 22, "02-02-21446/24", "čl. 30 st. (2)",
        "the decree of 6/20, 15/21, 18/22 and 3/24 (čl. 21)",
        ["The coefficient that multiplies the base of 7 KM per month of service is set by an instruction of the Ministry (čl. 4 st. (1)), which was not found in the gazette.",
         "Kept as printed: 'orginalu' (čl. 7), 'člana člana 7.' (čl. 12 st. (1)), 'ovom Uredom' (čl. 15 st. (1)), 'vode gradska/općinska služba' (čl. 17 st. (1)); čl. 13 st. (1) g) ends without a mark."])
_decree("uredba-o-prednosti-u-skolovanju-djece-branilaca", "Uredba o prednosti u školovanju djece branilaca", 7, (24, 28), 25, "02-02-21447/24", "čl. 25",
        "the decree of 4/14, 1/18, 15/21 and 14/24 (čl. 24)",
        ["Čl. 1 speaks of veterans and members of their families, čl. 3 gives the rights to children only, as the title does.",
         "Kept as printed: 'aktima kojim propisuju' (čl. 8), 'mora bit' (čl. 16 st. (1)), and čl. 19 st. (1), which begins 'doznačenim sredstvima' (the 'O' is missing)."])
_decree("uredba-o-naknadi-troskova-podizanja-nisana-nadgrobnog-spomenika", "Uredba o naknadi troškova podizanja nišana/nadgrobnog spomenika", 8, (28, 30), 14,
        "02-02-21448/24", "čl. 38 st. (2)", "the decree of 4/14 (čl. 13)", ["Kept as printed: the label 'a)' twice in čl. 6 a)."])
_decree("uredba-o-stipendiranju-redovnog-studija-branilaca-i-clanova-njihovih-porodica",
        "Uredba o stipendiranju redovnog studija branilaca i članova njihovih porodica", 9, (30, 35), 31, "02-02-21438/24", "čl. 25", "the decree of 4/14, 1/18 and 15/21 (čl. 30)",
        ["Čl. 11 labels its items g) to l), without a) to f): a misprint, kept. Also kept: 'mora bit' (čl. 20 st. (1)), 'dodjeljenih' (čl. 22 st. (1)), 'stav (1). i (2).' (čl. 22 st. (2))."],
        labels={"čl. 11": "ghijkl"})
_decree("uredba-o-dodjeli-kredita-za-zaposljavanje-branilaca-i-clanova-njihovih-porodica",
        "Uredba o dodjeli kredita za zapošljavanje branilaca i članova njihovih porodica", 10, (35, 38), 28, "02-02-21449/24", "čl. 18 st. (2)",
        "the decree of 4/14 and 15/21 (čl. 27)",
        ["Čl. 17 st. (2) cites the 'odluke iz člana 15. stav (1)', but čl. 15 st. (1) is on the city's or municipality's ruling; the Ministry's decision on the credit is in čl. 16 st. (1).",
         "Kept as printed: 'obavjesti' (čl. 14, 17), 'sevisiranja' (čl. 19 st. (3)), 'dodijeljnih' (čl. 26)."])
_decree("uredba-o-naknadi-troskova-dzenaze-sahrane-branilaca-i-clanova-njihovih-porodica",
        "Uredba o naknadi troškova dženaze/sahrane branilaca i članova njihovih porodica", 11, (38, 41), [*range(1, 18), 19], "02-02-21450/24", "čl. 41 st. (3)",
        "the decree of 4/14 (čl. 17)",
        ["No čl. 18 is printed: čl. 19 follows čl. 17. Kept as printed: 'demobilizirani braniocu' (čl. 4), 'na području koje je umrli' (čl. 8 st. (1))."])
_decree("uredba-o-sufinansiranju-sportskih-aktivnosti-ratnih-vojnih-invalida", "Uredba o sufinansiranju sportskih aktivnosti ratnih vojnih invalida", 12, (41, 43), 16,
        "02-02-21451/24", "čl. 33 st. (3)", "the decree of 4/14 (čl. 15, 'Danom primjene')",
        ["The Ministry's rulebook on the criteria for the money (čl. 5 st. (2), due 15 days after entry into force) was not found in the gazette. Kept as printed: 'gradocima/općinama' (čl. 1)."])
_act("uredba-o-podsticaju-zaposljavanja-i-samozaposljavanja-branilaca-i-clanova-njihovih-porodica",
     "Uredba o podsticaju zapošljavanja i samozapošljavanja branilaca i članova njihovih porodica", "1/25", 13, (43, 45), "43-45", 11,
     f"Adopted by the Government at its 3rd extraordinary session on 31. 12. 2024 (Broj: 02-02-21580/24) under čl. 19 st. (4) of the law on supplementary rights of veterans ({LAW}, 15/24). "
     "In force on the day after publication (21. 1. 2025). It repeals nothing.",
     ["The amounts and criteria are in programmes the Government adopts each year (čl. 6), which are not in the corpus. 'Ministarstvo' is used without a definition. "
      "Kept as printed: 'demobilizirani braniocu' (čl. 5), 'za ostvarivanja prava' (čl. 6 st. (2))."])
_act("odluka-o-finansiranju-rada-kantonalnih-udruzenja-branilaca-i-clanova-njihovih-porodica",
     "Odluka o finansiranju rada kantonalnih udruženja branilaca i članova njihovih porodica", "1/25", 39, (91, 92), "91-92", 8,
     f"Adopted by the Government at its 3rd extraordinary session on 31. 12. 2024 (Broj: 02-11-21581/24) under čl. 34 st. (2) of the law on supplementary rights of veterans ({LAW}, 15/24). "
     "In force on the day after publication (21. 1. 2025); from that day it repeals the decision of 4/14 and 15/20 (čl. 7).",
     ["Čl. 4 st. (1) and (2) cite the associations 'iz člana 1.', but they are listed in čl. 2; 'Ministarstvo' is used in čl. 3 and defined in čl. 4 st. (3). "
      "The Ministry's rulebook of čl. 3 st. (2) was not found in the gazette. Kept as printed: 'kan-tona' (čl. 2 j))."])
_act("uputstvo-o-nacinu-ostvarivanja-prava-na-pokrice-troskova-dzenaze-sahrane-po-osnovu-smrti-civilne-zrtve-rata",
     "Uputstvo o načinu ostvarivanja prava na pokriće troškova dženaze/sahrane po osnovu smrti civilne žrtve rata i člana uže porodice civilne žrtve rata",
     "13/24", 595, (67, 68), "1161-1162", [*range(1, 8), 7],
     "Issued by the Minister of Labour, Social Policy and Refugees on 21. 6. 2024 (Broj: 09-02-7922-3/24) under čl. 102 st. (2) of the law on social protection, protection of civilian war victims "
     f"and of families with children, which is čl. 91 st. (2) in the consolidated text 4/25 ({SOCIAL}). In force on the day after publication (12. 7. 2024).",
     ["Two articles are numbered čl. 7 in the gazette: the first (Trebovanje sredstava) and the last (Stupanje na snagu). A citation of the second writes `čl. 7@2`.",
      "The forms OB MRSPI, Br. 9 (application), PTUCŽR br. 1 and br. 2 (items 596-598, the pages after the instruction) are images without a text layer and are left out.",
      "Kept as printed: 'civilne žrtva rata' (čl. 2 st. (3))."])
_act("uputstvo-o-postupku-i-nacinu-isplate-naknade-place-radniku-za-vrijeme-odsustva-s-posla-radi-trudnoce-porodjaja-i-njege-djeteta",
     "Uputstvo o postupku i načinu isplate naknade plaće radniku za vrijeme odsustva s posla radi trudnoće, porođaja i njege djeteta koja se refundira poslodavcu",
     "7/25", 539, (127, 129), "1161-1166", 13,
     "Issued by the Minister of Labour, Social Policy and Refugees on 6. 5. 2025 (Broj: 09-02-7922-3/24) under čl. 105 st. (5) of the law on social protection, protection of civilian war victims "
     f"and of families with children ({SOCIAL}, consolidated text 4/25). In force on the day it was issued, three weeks before it was published (čl. 13); it repeals the instruction 09-02-7922-2/24 of 22. 7. 2024, 14/24 (čl. 12).",
     ["The two forms that are part of it (čl. 7 st. (1), čl. 10 st. (2)) follow the articles, in the order printed; '___' stands for a blank, ' | ' divides the cells of a table. They hold rules the articles do not: "
      "no document older than six months unless stated otherwise, and a fourth ground, a parent of a disabled child who works half time.",
      "The number 09-02-7922-3/24 is also that of the instruction on funeral costs of civilian war victims of 21. 6. 2024 (13/24).",
      "Kept as printed: 'njegovo usvojitelj' (čl. 2 st. (1) b) and form 7), čl. 10 st. (3) d) without a mark at the end, 'refundacija sredstava', '2001ili' (form 7 R), 'navedih' (form 7)."],
     forms=[
         {"article": "Zahtjev br. 7 R", "heading": "OB MRSPI, Br.7 R", "pages": (130, 130), "paragraphs": [
             "PODACI O POSLODAVCU", "Naziv poslodavca: ___", "Adresa i broj telefona: ___", "Mail: ___", "ID/ PDV broj: ___", "Broj protokola: ___",
             "JU Centar za socijalni rad/Služba socijalne zaštite ___",
             "Z A H T J E V za refundacija sredstava isplaćenih po osnovu naknade plaće radniku za vrijeme odsustvovanja s rada radi trudnoće, porođaja i njege djeteta",
             "Zahtjev se podnosi za refundaciju sredstava za radnika/cu ___ iz ___, isplaćenih od strane poslodavca na osnovu rješenja Centra za socijalni rad ___/Službe ___ (Broj: ___ od ___ godine)",
             "U skladu s Uputstvom o postupku i načinu isplate naknade plaće radniku za vrijeme odsustva s posla radi trudnoće, porođaja i njege djeteta izvršili smo isplatu sredstava kako je to navedeno u tabeli:",
             "Mjesec za koji se refundiraju sredstva | Iznos mjesečne naknade | Iznos uplaćenih doprinosa | Ukupan iznos za refundaciju", "1. | 2. | 3. | 2+3",
             "Uz zahtjev se prilaže dokumentacija kako slijedi:\n"
             "1. Specifikacija uz isplatu plaća - Obrazac 2001ili Specifikacija uz uplatu doprinosa poduzetnika - Obrazac 2002, sa bar kodom Porezne uprave;\n"
             "2. Platna lista korisnika prava (ovjerena), izuzev vlasnika obrta i samostalne djelatnosti;\n"
             "3. P-MIP- za period od otvaranja porodiljskog odsustva do dostavljanja rješenja poslodavcu (isplata zaostale naknade)\n"
             "4. Dokaz o otvorenom računu i naziv banke",
             "Napomena: Dokaz pod tačkom 4. dostavlja se samo prilikom prvog podnošenja zahtjeva za refundaciju sredstava.",
             "Mjesto i datum ___ | M.P. | Potpis ovlaštenog lica ___"]},
         {"article": "Zahtjev br. 7", "heading": "OB MRSPI, Br. 7", "pages": (131, 132), "paragraphs": [
             "Prezime (ime jednog roditelja) i ime | ___", "Adresa prebivališta i broj telefona | ___", "JU Centar za socijalni rad ___", "Služba Općina/ Grad ___",
             "Predmet: Zahtjev za ostvarivanje prava na naknadu plaće radniku za vrijeme odsustva s posla radi trudnoće, porođaja i njege djeteta",
             "Zaokružiti jednu od niže navedih opcija u zavisnosti od osnova po kojem se zahtjev podnosi\n"
             "a) žena-majka koja je u radnom odnosu za vrijeme odsustvovanja s posla radi trudnoće, porođaja i njege djeteta;\n"
             "b) otac djeteta, odnosno njegovo usvojitelj, ukoliko porodiljsko odsustvo koristi zbog smrti majke djeteta ili zbog toga što je majka napustila dijete ili je iz drugih opravdanih razloga spriječena da koristi porodiljsko odsustvo;\n"
             "c) žena majka koja rodi mrtvo dijete ili dijete umre prije isteka porođajnog odsustva ako je nalazom ovlaštenog ljekara produžen period porođajnog odsustva.",
             "Dokazi o ispunjavanju uslova (obavezno za sve podnosioce)",
             "1. Lična karta | na uvid Original | MUP ZDK",
             "2. Uvjerenje o kretanju – Obrazac PBA-4 (ne starije od mjesec dana) | Original/ovjerena kopija | MUP ZDK",
             "3. Izvod iz matične knjige rođenih za dijete | Original/ovjerena kopija | Nadležna općinska/gradska služba",
             "4. Nalaz o otvorenom porođajnom odsustvu | Original/ovjerena kopija | Ovlašteni ljekar nadležne zdravstvene ustanove",
             "5. Ugovor o radu | Ovjerena kopija | Poslodavac",
             "Dokazi o ispunjavanju uslova u zavisnosti od osnova po kojem je zahtjev podnesen",
             "Otac djeteta, odnosno njegov usvojitelj, ukoliko porodiljsko odsustvo koristi zbog smrti majke djeteta ili zbog toga što je majka napustila dijete ili je iz drugih opravdanih razloga spriječena da koristi porodiljsko odsustvo: "
             "izjava o zajedničkom domaćinstvu (kućna lista); izvod iz matične knjige umrlih (za majku djeteta); izjava da je majka napustila dijete; dokaz o spriječenosti majke da koristi porodiljsko odsustvo. "
             "| Original/Ovjerena kopija | Nadležna općinska/gradska služba",
             "Žena majka koja rodi mrtvo dijete ili dijete umre prije isteka porođajnog odsustva ako je nalazom ovlaštenog ljekara produžen period porođajnog odsustva: "
             "izvod iz matične knjige umrlih (za dijete); nalaz ovlaštenog ljekara o produženom periodu porođajnog odsustva. "
             "| Original/ovjerena kopija | Nadležna općinska/gradska služba Ovlašteni ljekar nadležne zdravstvene ustanove",
             "Jedan od roditelja djeteta s težim smetnjama u razvoju (teže hendikepirano dijete) ukoliko se radi o samohranom roditelju ili su oba roditelja zaposlena, a dijete nije smješteno u ustanovu socijalno-zdravstvenog zbrinjavanja: "
             "odluka ili rješenje poslodavca o priznavanju prava na rad sa polovinom punog radnog vremena; platna lista za mjesec koji prethodi mjesecu u kojem je priznato pravo na rad sa polovinom punog radnog vremena "
             "| Original/ovjerena kopija | Poslodavac",
             "Dodatna dokumentacija: ___",
             "*Napomena: Sva potrebna dokumentacija kojom se dokazuje ispunjavanje uslova za ostvarivanje prava ne smije biti starija od šest mjeseci, računajući od dana podnošenja zahtjeva ako drugačije nije posebno naznačeno.",
             "* Svojim potpisom podnosilac zahtjeva daje saglasnost za korištenje i obradu ličnih podataka u svrhu rješavanja predmetnog zahtjeva.",
             "___ (Mjesto i datum) | ___ (Potpis podnosioca zahtjeva)"]}])
_act("uputstvo-o-nacinu-ostvarivanja-prava-na-zdravstveno-osiguranje-i-osnovnu-zdravstvenu-zastitu-za-odredjene-kategorije-neosiguranih-lica",
     "Uputstvo o načinu ostvarivanja prava na zdravstveno osiguranje i osnovnu zdravstvenu zaštitu za određene kategorije neosiguranih lica",
     "9/26", 410, (103, 106), "941-944", 11,
     "Issued by the Minister of Labour, Social Policy and Refugees on 31. 3. 2026 (Broj: 09-31-6428/26) under čl. 18 st. (3), (4) and (5) of the law on social protection, protection of civilian war victims "
     f"and of families with children ({SOCIAL}, consolidated text 4/25) and the decision amending the decision on bases and rates of health insurance contributions (3/26). In force on the day it was issued, two weeks before it was published (čl. 11 st. (1)); "
     "it repeals the instruction 09-37-15175-4/18 of 5. 9. 2022 (čl. 11 st. (2)).",
     ["'Zakon' is the law on social protection, defined in the enacting clause, which is not in the articles. Čl. 2 st. (1) g) cites čl. 106 st. (5) for the father's money benefit; that is st. (4), st. (5) being on foster parents.",
      "Kept as printed: čl. 2 st. (1) i) ends with a semicolon, 'Vareš,Visoko' (čl. 3 b)), the references of čl. 8 st. (1) c) without 'Zakona', 'boračko-invalidske' (čl. 8 st. (1) a))."])
