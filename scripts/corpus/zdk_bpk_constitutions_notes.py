"""Sources, readings and notes of the two constitutions zdk_bpk_constitutions.py ingests (MH-2312)."""
ZDK = "https://zdk.ba/skupstina-zdk-osnovni-akti/ustav-kantona/"
SCAN = "https://zdk.ba/component/advlisting/?view=download&format=raw&fileId="
BPK = "https://www.bpkg.gov.ba/media/images/2011/05/"
OHR = ("https://web.archive.org/web/20160310012344id_/http://www.ohr.int/ohr-dept/legal/laws-of-bih/pdf/001%20-%20Constitutions/"
       "Cantonal%20Constitutions/C-5%20-%20Amendments%20XLVI-XLVIII%20to%20the%20Constitution%20of%20the%20BPK-G%208-04.pdf")
UNREAD = (
    "**Amendments XLVI-XLVIII (8/04, adopted 12. 7. 2004) were read only in English**, in the translation of the Office of the High "
    "Representative; the yearly volume of 2004 on the canton's site has only the front page and the contents of 8/04. What they delete is "
    "deleted: čl. 54 b) (XLVII) and, in čl. 56 st. 1, the words after 'općinskog načelnika' (XLVIII). For each paragraph they add, a mark in brackets keeps "
    "the numbering; no norm rests on it. The translation reads. Čl. 53 st. 4: 'Pursuant to the Law referred to in paragraph 3 of this Article, the "
    "term of office of the members of the municipal council shall be four years. Municipal councilors shall be democratically elected by voters at direct "
    "and secret elections in the whole area of the municipality in manner specified by law. Every voter can be elected a municipal councilor in accordance "
    "with the law.' Čl. 56 st. 2: 'Term of office and procedure of election of the Head of Municipality shall be specified by the Law on Direct Election of "
    "Heads of Municipality in the Federation of Bosnia and Herzegovina.' St. 3: 'Pursuant to the Law referred to in paragraph 2 of this Article, the term of "
    "office of the members of the Head of Municipality shall be four years. Heads of Municipality shall be democratically elected by voters at direct and secret "
    "elections in the whole area of the municipality in manner specified by law. Every voter can be elected a Head of Municipality in accordance with the law "
    "and Constitution of the Federation of Bosnia and Herzegovina.' St. 5: 'Head of Municipality and the president of a municipal council in municipalities or "
    "municipal councils with multiethnic composition shall not be from the same constituent people i.e. from amongst the Others, except in those "
    "municipalities where one constituent people comprise more than 80% of the population according to the last population census in Bosnia and Herzegovina.'")


def gone(numbers, by: str, words: str) -> dict:
    return {f"čl. {n}": {"by": by, "footnote": words, "kind": "act"} for n in numbers}


ACTS = {
    "zdk": {
        "slug": "ustav-zenicko-dobojskog-kantona", "jurisdiction": "canton-zenicko-dobojski", "title": "Ustav Zeničko-dobojskog kantona",
        "gazette": "Službene novine Federacije BiH 7/96; Službene novine Zeničko-dobojskog kantona 1/96, 10/00, 8/04, 10/04 (amandmani i ispravka)",
        "files": {"ustav.html": {"url": ZDK + "98-ustav-zenicko-dobojskog-kantona", "sha256": "379b5e4423035c8098393937418efab5b4dc5998bbd62e1fb17c9dc0bd7a5e72"}},
        "source_urls": [ZDK + "98-ustav-zenicko-dobojskog-kantona", ZDK + "99-amandmani-i-v", ZDK + "100-amandmani-vi",
                        ZDK + "101-amandmani-vii-lii", ZDK + "102-amandmani-liii-lxi", ZDK + "114-ispravka",
                        SCAN + "6855", SCAN + "6929", SCAN + "7008", SCAN + "7012"],
        "base": "ustav.html", "base_articles": 101, "case_forms": "Kantonalnim", "preamble": True, "headings": False, "marks": 0,
        "amendments": "canton-zenicko-dobojski-amandmani-na-ustav-1-96-10-04.txt",
        "join": [(["VIII - USVAJANJE I STUPANJE NA SNAGU", "USTAVA I PRIJELAZNA RJEŠENJA"],
                  "VIII - USVAJANJE I STUPANJE NA SNAGU USTAVA I PRIJELAZNA RJEŠENJA"),
                 (["A. Zakonodavna vlast kantona", "Skupština Kantona"], "A. Zakonodavna vlast kantona - Skupština Kantona")],
        "titles": {
            "I - USPOSTAVLJANJE KANTONA": "division", "II - LJUDSKA PRAVA I OSNOVNE SLOBODE": "division",
            "III - SURADNJA SA OMBUDSMENIMA": "division", "IV - NADLEŽNOSTI KANTONALNE VLASTI": "division",
            "V - STRUKTURA KANTONALNE VLASTI": "division", "A. Zakonodavna vlast kantona - Skupština Kantona": "power",
            "1. Opće odredbe": "section", "B - Izvršna vlast kantona": "power", "1. Predsjednik Kantona": "section",
            "2. Vlada Kantona": "section", "C - SUDSKA VLAST KANTONA": "power", "VI - OPĆINSKE VLASTI": "division",
            "2. Općinsko vijeće": "section", "3. Općinski načelnik": "section", "4. Općinski sudovi": "section",
            "VII - AMANDMANI NA USTAV": "division", "VIII - USVAJANJE I STUPANJE NA SNAGU USTAVA I PRIJELAZNA RJEŠENJA": "division"},
        "breaks": {
            "čl. 8": ["Za prihvaćanje simbola"], "čl. 9": ["Službeno pismo", "Ostali jezici"], "čl. 15": ["Organi Kantona"],
            "čl. 16": ["Kanton će ombudsmenu", "Organi Kantona i općina su"], "čl. 21": ["Zakon iz prethodnog"],
            "čl. 23": ["Organizacija i funkcioniranje"], "čl. 29": ["Poslanici u Skupštini", "Zamjene za"], "čl. 30": ["Nespojive su"],
            "čl. 34": ["Kantonalni propisi mogu"], "čl. 43": ["U slučaju da"], "čl. 49": ["Zakonom Kantona će"],
            "čl. 52": ["Propis donesen"], "čl. 57": ["Sve presude"], "čl. 60": ["Presude, kao"],
            "čl. 61": ["Skupština može", "U skladu sa pravilima"], "čl. 64": ["Plaće i"], "čl. 68": ["Lokalna samouprava ostvaruje"],
            "čl. 84": ["Za dvije"], "čl. 88": ["Predloženi amandman na", "Predloženi amandman usvaja"],
            "čl. 90": ["Usvajanje Ustava"], "čl. 93": ["Čim ovaj", "Predsjednik Kantona u prijelaznom periodu nakon", "Predsjednik Kantona vrši"],
            "čl. 97": ["U slučaju iz"], "čl. 98": ["U roku od", "Odredbe iz"]},
        "repealed": {
            **gone([15, 16], "Amandman XII, 8/04 (in force 29. 6. 2004)", "Glava \"III - SARADNJA SA OMBUDSMENIMA\", članovi 15. i 16. se brišu."),
            **gone([40], "Amandman XXVI, 8/04 (in force 29. 6. 2004)", "Član 40. se briše."),
            **gone([45], "Amandman XXXI, 8/04 (in force 29. 6. 2004)", "Član 45 se briše."),
            **gone([47], "Amandman XXXIII, 8/04 (in force 29. 6. 2004)", "Amandman III Ustava Kantona se briše i briše se stav 2. člana 47. Ustava."),
            **gone([65], "Amandman XLIV, 8/04 (in force 29. 6. 2004)", "Član 65. se briše.")},
        "notes": [
            "**Not an official consolidated text.** The base is the Constitution of 20. 9. 1995 (Broj 40/95; Službene novine Federacije BiH 7/96) as the Assembly's "
            "own site publishes it. The issue 7/96 itself was not read: it is behind the publisher's subscription. Applied here (scripts/corpus/amend.py): "
            "Amendments I-V, 1/96 (16. 12. 1996; adopted 26. 11. 1996); VI, 10/00 (9. 6. 2000; adopted 11. 5. 2000, applied from the next elections); VII-LII, 8/04 "
            "(14. 7. 2004; adopted and in force 29. 6. 2004, LII); LIII-LXI, 10/04 (12. 8. 2004; adopted 29. 7. 2004, in force on the eighth day after publication, "
            "LXI, so 20. 8. 2004); and the corrigendum of 9. 8. 2004 (10/04) to Amendment XXX.",
            "Source of the words: the amendments were read on the page images of the gazette's own issues "
            "(scripts/corpus/transcribed/canton-zenicko-dobojski-amandmani-na-ustav-1-96-10-04.txt), whose words, capitals and commas are used here; the site's "
            "copy differs in small things ('uvjet' for 'uslov', 'Premijer' for 'premijer', 'od strane' added). The corrigendum was read only in the site's copy; "
            "10/04 lists it in its contents.",
            "**Paragraphs of the text of 1995.** The site runs the paragraphs of an article together. They are divided here as the translation of the Office of the High "
            "Representative divides them, where the amendments' own references agree (čl. 9 'stavovi 1. i 2.', čl. 30 'stav 2.', čl. 60 'stavovi 1. i 2.', "
            "čl. 61 'stav 2.', čl. 68 'iza stava 3.'). Čl. 70 and 83, of two sentences, are one paragraph there and here. A finding that turns on "
            "a paragraph number of an article no amendment touched should cite the words.",
            "**Čl. 47 has no text.** Amendment III had replaced st. 1 (the President of the canton appoints the Prime Minister and the ministers); Amendment XXXIII "
            "deletes Amendment III and st. 2. Whether the first wording of st. 1 ('Ministre imenuje predsjednik Kantona, a imenovanje potvrđuje Skupština') came back "
            "is not said; the office it names no longer exists, and čl. 46 st. 2 now has the Assembly confirm the Government. It is recorded as deleted.",
            "**Provisions that still name the abolished President of the canton:** čl. 48 st. 1 ('odlukom Predsjednika Kantona'), which no amendment changed, and čl. 92-94 "
            "and 98 (transitional). Čl. 85 (jurisdiction of the municipal courts) and čl. 69 stand as in 1995.",
            "Readings of the amendments, kept to the letter: XXXVI deletes 'svakog kantonalnog i federalnog suda' in čl. 50 b), where the text has 'ili'; it "
            "deletes e) and g) without relettering, so čl. 50 runs a)-d), f), h). XXI writes čl. 37 b) and c) without a comma at the end. XIII writes čl. 19 f) with a "
            "capital and a full stop and deletes g) without relettering. LIX letters čl. 82 a), b), c), d), f), g), h), i), without e). XLI puts the plural "
            "'kantonalni sudovi' into the singular: 'Kantonalnim sudom i općinskim sudovima' in čl. 61 st. 2. LVI writes čl. 75 b) with a capital and a full stop. "
            "In čl. 38a the last item ('druga pitanja, ukoliko …') has no dash. L keeps 'osim ako ne podnesu ostavku' in čl. 87, where XLIII has "
            "'osim ako podnesu ostavku' in čl. 64.",
            "Kept as the site prints them: 'Anexu' (čl. 67, 89), 'u suglasnosti'; 'odgovarajuć u konsultaciju' (čl. 18 m)), 'uređuje sa sporazumom' (čl. 23), "
            "'materijali i drugi uvjeti' (čl. 68 a)), 'donese propisi o operezivanju' (čl. 68 j)), 'obdusmenima' (čl. 82), 'po privremenom okupacijom' (čl. 97), "
            "'Skupštine Kantona' (čl. 92), 'Obavljeni rezultati' (čl. 100). The title 'Skupština Kantona' under 'A. Zakonodavna vlast kantona' is joined to it.",
            "Amendment check (2026-12-26, MH-2312): the gazette's issue of 15. 12. 2026 still cites the Constitution as '7/96 … 1/96, 10/00, 8/04 i 10/04'. The "
            "yearly registers of 2007-2012 and 2015-2025 list no other amendment. Not checked: the registers of 2005, 2013 and 2014 (scans) and 2006 (none on the site). A "
            "draft 'Amandman LXII' of 2017 is on the Assembly's site; the registers of 2017 and 2018 do not list its adoption."],
    },
    "bpk": {
        "slug": "ustav-bosansko-podrinjskog-kantona-gorazde", "jurisdiction": "canton-bosansko-podrinjski",
        "title": "Ustav Bosansko-podrinjskog kantona Goražde",
        "gazette": "Službene novine Bosansko-podrinjskog kantona Goražde 8/98 (prečišćeni tekst), 10/00, 5/03, 8/04",
        "files": {
            "ustav_bpk_gorazde.pdf": {
                "url": "https://web.archive.org/web/20230128135358id_/" + BPK + "ustav_bpk_gorazde.pdf",
                "sha256": "defe3c8c0b4b119e405c99c18589bd360322c9c3b39566a0c801206a1a1709d2",
                "transcribed": "canton-bosansko-podrinjski-ustav-8-98.txt", "start": "I - OPŠTE ODREDBE"},
            "Amandmani-na-Ustav-BPK-Gorazde.pdf": {
                "url": "https://web.archive.org/web/20230128132736id_/" + BPK + "Amandmani-na-Ustav-BPK-Gora%C5%BEde.pdf",
                "sha256": "081e33def473e489e50ad71e728c8cd7d4001dd9100ba99e77b125e64fe15dd1",
                "transcribed": "canton-bosansko-podrinjski-amandmani-na-ustav-5-03.txt", "start": "AMANDMAN XIX", "end": "Broj: 01-01-369"},
        },
        "source_urls": [BPK + "ustav_bpk_gorazde.pdf", BPK + "Amandmani-na-Ustav-BPK-Gora%C5%BEde.pdf", OHR],
        "base_text": "canton-bosansko-podrinjski-ustav-8-98.txt", "base_articles": 71, "headings": True, "marks": 4,
        "amendments": "canton-bosansko-podrinjski-amandmani-na-ustav-5-03.txt",
        "titles": {
            "I - OPŠTE ODREDBE": "division", "II - ZAŠTITA LJUDSKIH PRAVA I SLOBODA": "division", "III - NADLEŽNOSTI KANTONA": "division",
            "IV-STRUKTURA VLASTI": "division", "A – ZAKONODAVNA VLAST": "power", "B. IZVRŠNA VLAST": "power", "C. KANTONALNO SUDSTVO": "power",
            "D. SAVJETI KANTONA": "power", "V - POLOŽAJ OPĆINA": "division", "VI - FINANSIRANJE I IMOVINA KANTONA": "division",
            "VII - MEĐUNARODNI ODNOSI": "division", "VIII - AMANDMANI NA USTAV": "division", "IX - PRELAZNE I ZAVRŠNE ODREDBE": "division"},
        "repealed": {
            **gone([30, 31, 32], "Amandman XXIX, 5/03 (adopted 10. 6. 2003)", "Članovi 30.,31. i 32. se brišu:"),
            **gone([46, 47], "Amandman XXXVII, 5/03 (adopted 10. 6. 2003)", "Članovi 46. i 47. se brišu."),
            **gone(range(64, 72), "Amandman XLV, 5/03 (adopted 10. 6. 2003)", "Članovi 64.,65.,66.,67.,68.,69.,70. i 71. se brišu.")},
        "notes": [
            "**Not an official consolidated text as it stands.** The base is the consolidated text of 8/98 (1. 7. 1998), which the Assembly's Komisija za ustavna pitanja "
            "established on 30. 6. 1998 (Broj 01-5862-87/98) from the Constitution (3/97 by the gazette's page; the site's copy writes 5/97) and Amendments I-IV (6/97) and "
            "V-XVII (6/98). Applied here (scripts/corpus/amend.py): Amendments XIX-XLV, 5/03 (14. 6. 2003, item 158; adopted 10. 6. 2003), and XLVI-XLVIII, 8/04 "
            "(14. 7. 2004; adopted 12. 7. 2004). Amendment XVIII, 10/00 (July 2000), set 25 deputies in čl. 21 st. 1; XXIII replaced the whole article, so it is not applied.",
            "Source of the words: the two files of the canton's site, not the gazette. The site now answers with a security check that a program cannot pass, which was "
            "not worked around; the copies are those of the Internet Archive (28. 1. 2023). They write c and d for č, ć and đ, and the text of 8/98 has slips of character "
            "recognition ('nacelmk', 'Ijudska'). The letters were restored and the slips corrected in scripts/corpus/transcribed/; every correction is listed in "
            "READINGS (scripts/corpus/zdk_bpk_constitutions_notes.py), and the recipe checks that nothing else differs. The gazette's own page was seen only for čl. 1-5 of 8/98 and "
            "Amendments XIX-XXI. A finding that turns on a single word here should be checked against the gazette.",
            UNREAD,
            "Paragraphs and layout: the paragraphs are the lines of the site's file; čl. 28b st. 3 and 4 run together there without a full stop and are divided as in the translation of the "
            "Office of the High Representative. 'Bosansko - podrinjski' is written without spaces. List items printed 'a/' are written 'a)' as in the amendments. The quotation marks of čl. 8 st. 1 are "
            "left out. Čl. 35 d) and f), and čl. 23 n), begin with a capital as the amendments write them. The heading 'D. SAVJETI KANTONA', printed "
            "under 'Član 49.', is the title of its part.",
            "**Headings the amendments left behind:** an amendment that replaced an article did not repeat its heading, so čl. 5 to 61 carry those of 8/98. Čl. 1 "
            "now holds the words of a preamble (Amendment XIX), so the short names 'Kanton' and 'Federacija' are no longer defined there; čl. 2 defines the second.",
            "Kept as printed: 'koja su izvršena razgraničenjem' (čl. 2), 'Naziv sjedište' (čl. 6), 'konstitutivni narod' (čl. 4), 'gde', 'delatnosti' (čl. 16 l)), 'sadržajnoj' (čl. 28a), "
            "'će održavati popis' (čl. 33 st. 2, 51 st. 2; čl. 39 has 'odražavati'), 'ne usvojenim' and 'usvojenim / usvaja se prostom većinom glasova' (čl. 28b), 'ako se ne penzionišu' "
            "(čl. 45, 57), 'obezbjediti' (čl. 10), 'Zakonodavnu vlasti' (čl. 53), 'kantonalne ili federalna vlast' (čl. 54). Čl. 23 a) and čl. 28 both give the two-thirds "
            "majority for the Constitution. Amendment XXVII deleted čl. 28 st. 3 (the right of 15 % of the deputies to ask for a two-thirds majority), so the old st. 4 is st. 3.",
            "**Provisions beside later amendments:** čl. 41-44 and 48 (cantonal courts, immunity of judges) were not changed, though čl. 45 leaves immunity to the federal law; čl. 52 st. 2 "
            "still leaves the election of the mayor's and the chair's procedure to the municipal statute.",
            "Amendment check (2026-12-26, MH-2312): acts of the canton published since 2010 cite the Constitution as '8/98, 10/00, 5/03 i 8/04'. The issue 9/26, the latest read, has "
            "no amendment. Not checked: the registers after 2004, since the site does not answer programs."],
    },
}

READINGS = {
  "canton-bosansko-podrinjski-ustav-8-98.txt": [
    ("ostallma", "ostalima"), ("Goražde. Foca i Pale", "Goražde, Foca i Pale"), ("Skup-ština", "Skupština"),
    ("dajc svoje", "daje svoje"), ("hrvatskl", "hrvatski"), ("utvdene", "utvrdene", 2), ("medunarodmm", "medunarodnim"),
    ("na svlrn", "na svim"), ("porodlca", "porodica"), ("naležnosti", "nadležnosti", 2), ("nadležnosi ", "nadležnosti "),
    ("c/ utvrdivanje politike koja se tice", "e/ utvrdivanje politike koja se tice"), ("zemIjišta", "zemljišta"),
    ("lokalmm", "lokalnim"), ("J/ ", "j/ "), ("fnansiranje", "finansiranje"), ("okvlru", "okviru"), ("komumkacijska", "komunikacijska"),
    ("Hercgovine:", "Hercegovine;"), ("Hercegovme", "Hercegovine"), ("vršrti", "vršiti"), ("mtože", "može"), ("claha", "clana"),
    ("Izabranl", "Izabrani"), ("dobijeiiih", "dobijenih"), ("slljede", "slijede"),
    ("ostalih naroda. proporcionalno", "ostalih naroda, proporcionalno"), ("s tim. što Izbore", "s tim, što izbore"),
    ("Skupština Kantona;", "Skupština Kantona:"), ("rezultata izbora;", "rezultata izbora."), ("Kahtona", "Kantona"),
    ("njiliove", "njihove"), ("finanstranje", "finansiranje"), ("donesemm", "donesenim"), ("drugl nacin", "drugi nacin"),
    ("odobranja", "odobrenja"), ("prilogadavanje", "prilagodavanje"), ("odlucivania", "odlucivanja"), ("Kantonalm", "Kantonalni"),
    ("kako jc", "kako je"), ("objavljem", "objavljeni"), ("predsjedmka", "predsjednika"), ("gradana. 15%", "gradana, 15%"),
    ("sniijenjen", "smijenjen"), ("kantonalmh", "kantonalnih"), ("Ustavom sudu", "Ustavnom sudu"),
    ("drugih. medunarodnih", "drugih medunarodnih"), ("stava i zakona;", "Ustava i zakona;"), ("predsjednlka", "predsjednika"),
    ("munistri", "ministri"), ("odredeniin", "odredenim"), ("rninistri", "ministri"), ("irnenovanje", "imenovanje"),
    ("nacionalm", "nacionalni"), ("stanovmštva", "stanovništva"), ("izuzetnlrn. ", "izuzetnim "), ("stranarna", "stranama"),
    ("prostupcima", "postupcima"), ("odluke, opcinskih", "odluke opcinskih"), ("ako se, radi", "ako se radi"),
    ("u vezi stim", "u vezi s tim"), ("Broj sudija: utvrduje", "Broj sudija utvrduje"), ("kantonalnih. sudova", "kantonalnih sudova"),
    ("re-da", "reda"), ("žlvota", "života"), ("simjenjeni", "smijenjeni"), ("postuku", "postupku"), ("koorinaciona", "koordinaciona"),
    ("sa moupravi", "samoupravi"), ("nadležnostl", "nadležnosti"), ("Fede-racije", "Federacije"), ("pose- bnim", "posebnim"),
    ("ovorn Ustavu", "ovom Ustavu"), ("zastite životnja", "zaštite životinja"), ("urbansticko", "urbanisticko"),
    ("djelatoosti", "djelatnosti"), ("efikanosti", "efikasnosti"), ("funkcioiusanju", "funkcionisanju"), ("naceInika", "nacelnika"),
    ("srazmjernom procentu", "srazmjerno procentu"), ("važecito", "važecih"), ("Zapisnik o", "zapisnik o"), ("irna ", "ima "),
    ("nacelmk", "nacelnik"), ("tevrsnu", "izvršnu"), ("izvršavanje, opcinskih", "izvršavanje opcinskih"),
    ("ombudsmemma", "ombudsmenima"), ("sudlja", "sudija"), (", stim da se", ", s tim da se"), ("Finansiranie", "Finansiranje"),
    ("zadužlvanje", "zaduživanje"), ("podrucu", "podrucju"), ("opcnama", "opcinama"), ("nepokrenu", "nepokretnu"),
    ("Presjednik", "Predsjednik"), ("koja ni Skupština", "koja im Skupština"), ("Uspostavljanie", "Uspostavljanje"),
    ("zakljucivanie", "zakljucivanje"), ("veritikacije", "verifikacije"), ("Skupšini", "Skupštini"), ("promjenitl", "promijeniti"),
    ("Goraže", "Goražde"), ("predložiti. Prelaznoj", "predložiti Prelaznoj"), ("Federcije", "Federacije"),
    # š and ž the file writes s and z
    ("izvrsena razgr", "izvršena razgr"), ("f/ donosenje", "f/ donošenje"), ("koristenje prirodnih", "korištenje prirodnih"),
    ("nego sto budu", "nego što budu"), ("glasalo vise", "glasalo više"), ("birati vise", "birati više"), ("moze izglasati", "može izglasati"),
    ("d/ vrse i", "d/ vrše i"), ("najviseg", "najvišeg"), ("sjedistu", "sjedištu"), ("vrsiti policija", "vršiti policija"),
    ("Clan 49. D. SAVJETI KANTONA", "D. SAVJETI KANTONA Clan 49."),
  ],
  "canton-bosansko-podrinjski-amandmani-na-ustav-5-03.txt": [
    ("kivicno pravnoj", "krivicno pravnoj"), ("indenticna", "identicna"), ("Opcinki", "Opcinski"),
    ("propisne za obavezan", "propisane za obavezan"), ("Visoko, sudsko", "Visoko sudsko"), ("AMNDMAN", "AMANDMAN", 2),
    ("rjeci", "rijeci"),
  ],
}
