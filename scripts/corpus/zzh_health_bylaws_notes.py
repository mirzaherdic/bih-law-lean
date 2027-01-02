"""The acts of zzh_health_bylaws.py: titles, files, where each starts on its page, and the notes of meta.json (MH-3396)."""
GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
SITE = "https://zzozzh.com/testNewSite/wp-content/uploads/"
FUND = "Zavod za zdravstveno osiguranje Županije Zapadnohercegovačke"
ARCHIVE_NOTE = (f"Source: whole issues of {GAZETTE} from the Assembly's archive (skupstina-zzh.ba), open to guests for issues older than 365 days; "
                "text layer, assembled by indent and list label and read against the gazette's own lines.")
SITE_NOTE = ("No gazette number: none in the act, and none in Paragraf's register of the gazette's contents from 19/20 to 25/26 (titles only, "
             "read 2027-01-01). The text is the institute's own file (zzozzh.com), which says it is posted on the notice board and the site.")
LATER = ("Amendment check (2027-01-02, MH-3396): the contents pages of the issues of 2017 to 2020 in the archive and Paragraf's register of the gazette's "
         "contents from 19/20 to 25/26 (titles only): ")

ACTS = {
    "odluka-o-placanju-premije-sudjelovanja-osiguranih-osoba-u-troskovima-zdravstvene-zastite": {
        "title": "Odluka o plaćanju premije – sudjelovanja osiguranih osoba u troškovima zdravstvene zaštite u Županiji Zapadnohercegovačkoj",
        "issues": ["1/17"], "count": 4, "cut": {"title": "O PLAĆANJU PREMIJE"}, "position": True,
        "notes": [ARCHIVE_NOTE,
                  "Item 2 of 1/17 (16. 1. 2017): the Government, 59th session, 29. 12. 2016, Broj: 01-897-3/16-59. In force on the day of adoption (čl. 4).",
                  "The decision sets no amount of co-payment: it says for whom the Ministry pays it, and refers for the premium to another decision of the Government.",
                  LATER + "no later decision on co-payment or the premium. Earlier ones (1/06, 3/07, 3/09, 5/10) are not ingested."]},
    "uredba-o-ostvarivanju-prava-na-koristenje-ortopedskih-i-drugih-pomagala": {
        "title": "Uredba o obujmu, uvjetima i načinu ostvarivanja prava osiguranih osoba na korištenje ortopedskih i drugih pomagala koja se odobravaju "
                 "osiguranim osobama u Županiji Zapadnohercegovačkoj",
        "issues": ["3/19", "23/21", "33/23", "27/25"], "count": 30,
        "cut": {"title": "o obujmu, uvjetima", "drop": ((2, False, 345), (2, True, 450))}, "list": ("27/25", "LISTA", "Članak 2."),
        "notes": [ARCHIVE_NOTE,
                  "Decree 3/19 (14. 2. 2019; Broj: 01-161-1/19-7), changed by 23/21 (item 424, 12. 10. 2021; Broj: 01-936-1/21-102), 33/23 (item 732, 5. 10. 2023; "
                  "Broj: 01-1073-1/23-18) and 27/25 (item 758, 11. 12. 2025; Broj: 01-1426-1/25-84); each in force on the day after publication.",
                  "The Lista is the one of 27/25 čl. 1, which replaces the whole list of 3/19 ('Lista … mijenja se i glasi'); the changes of the old list in "
                  "23/21 čl. 2 and 33/23 čl. 1 went with it and are not applied. One line per device, its cells parted by ' | '; the devices of one indication, "
                  "the indication and who prescribes them are one paragraph.",
                  "The Lista was compared word by word with the institute's own 'Lista pomagala - veljača 2026' (zzozzh.com, SHA-256 80c990f1…): besides spelling and "
                  "the words 'Prema medicinskim indikacijama' the two differ in one amount, 1.11.10 Revizijska proteza zgloba koljena: 1.500 KM in the gazette, 5.000 KM in the "
                  "institute's list. The gazette's amount is kept; no decision of the institute's board under čl. 11 st. (8) or čl. 28 st. (2) was found.",
                  "As printed: 'oveUredbe' and 'doprinosi(„Službene' (čl. 28a), 6.1.8 given to two devices, 'najviše do iznosa od 55.000KM', 'medicinska indikacijama' (4.1.12).",
                  LATER + "no later change of the decree."]},
    "odluka-o-naknadi-place-za-vrijeme-privremene-sprijecenosti-za-rad": {
        "title": "Odluka o naknadi plaće za vrijeme privremene spriječenosti za rad",
        "transcribed": ("canton-zapadnohercegovacki-odluka-o-naknadi-place-2020.txt", "canton-zapadnohercegovacki-odluka-o-izmjeni-naknada-place-2022.txt"),
        "gazette": f"broj U-V-12-48-9-II/20 od 31. 8. 2020, U-V-12-16-3/22 od 14. 5. 2022 ({FUND}, Upravno vijeće; oglasna ploča)",
        "files": ["U-V-12-48-9-II/20", "U-V-12-16-3/22"], "count": 13,
        "notes": [SITE_NOTE,
                  "Both files are scans, transcribed from the page images (scripts/corpus/transcribed/). The decision is in force on the day it was posted on the notice "
                  "board (čl. 13 st. (2)), a day the file does not give; the change is in force on adoption and applies from 1. 1. 2022 (its čl. 3).",
                  "As printed: 'stavkom(3) ovog člankom' (čl. 2), 'ne može niti niža' (čl. 3), 'izabranog liječniku' (čl. 11), 'refundiranju' (title VI). Lines set apart "
                  "inside a numbered paragraph without a number ('Iznimno, …', čl. 2 st. (5); čl. 3 st. (3) and (5)) are new lines of that paragraph.",
                  "The change replaces čl. 7 without printing its title, which is kept."]},
    "odluka-o-visini-uvjetima-i-nacinu-koristenja-naknade-za-putne-troskove": {
        "title": "Odluka o visini, uvjetima i načinu korištenja naknade za putne troškove",
        "gazette": f"broj U-V-12-23-4/23 od 31. 1. 2023 ({FUND}, Upravno vijeće; oglasna ploča)",
        "files": ["U-V-12-23-4/23"], "count": 9, "cut": {"title": "o visini, uvjetima"},
        "notes": [SITE_NOTE,
                  "In force on adoption, applied from 1. 2. 2023 (čl. 9 st. (2)). Čl. 9 st. (1) dates the decision it repeals, U-V-12-4-7/21, '25.2.2022.'; the institute's "
                  "file of that decision is dated 25. 2. 2021.",
                  "Prilog 1 (the travel order form, čl. 2 st. (2)) is not in the file: it ends with the signature and the list of addressees."]},
    "odluka-o-naknadi-za-pogrebne-troskove": {
        "title": "Odluka o naknadi za pogrebne troškove na teret sredstava Zavoda za zdravstveno osiguranje Županije Zapadnohercegovačke",
        "gazette": f"broj U-V-12-23-3/23 od 31. 1. 2023 ({FUND}, Upravno vijeće; oglasna ploča)",
        "files": ["U-V-12-23-3/23"], "count": 5, "cut": {"title": "o naknadi za pogrebne"},
        "notes": [SITE_NOTE, "In force on adoption, applied from 1. 2. 2023 (čl. 5 st. (2)); it ends the use of U-V-12-19-7/12 and U-V-12-43-6/14."]},
    "pravilnik-o-blizim-uvjetima-glede-prostora-opreme-i-kadra-za-ljekarnicku-djelatnost": {
        "title": "Pravilnik o bližim uvjetima glede prostora, opreme i kadra, kriterijima za osnivanje i obavljanje ljekarničke djelatnosti u svim "
                 "organizacijskim oblicima, kao i načinu i postupku njihove verifikacije",
        "issues": ["13/21", "38/23", "15/24", "2/25"], "count": 57, "cut": {"title": "O BLIŽIM UVJETIMA"},
        "notes": [ARCHIVE_NOTE,
                  "Rulebook of the Minister of Health, Labour and Social Welfare, 13/21 (item 311, 14. 6. 2021; Broj: 08-209/21), changed by 38/23 (item 824, 22. 11. 2023; "
                  "Broj: 08-247/23), 15/24 (item 479, 8. 7. 2024; Broj: 08-226/24) and 2/25 (item 57, 23. 1. 2025; Broj: 08-421-2/24); each in force on the eighth day "
                  "after publication.",
                  "38/23 deletes the Chamber's opinion from the papers of čl. 41 to 45, 15/24 puts it back, 2/25 rewords it. The later letters were not renumbered by 38/23, "
                  "so each point returns to its place. 38/23 prints two articles 6 (the first, with a paragraph '(2)' alone, changes čl. 45); 2/25 prints two articles 8.",
                  "15/24 čl. 2 writes the restored indent of čl. 42 st. (2) c) as '12) …'; the indents carry no number, so it is set with their dash, as 2/25 does.",
                  "Transitional rule of 2/25, second čl. 8: the Zavod za javno zdravstvo and the Chamber adopt the general acts of čl. 47 st. (5) within 30 days of its entry into force.",
                  "As printed: čl. 2 ends 'd) internacionalnim ljekarnama i' with nothing after it; čl. 41's third paragraph is numbered '(4)'; čl. 43 st. (3), čl. 46 st. (3) and "
                  "čl. 41 st. (4) cite 'stavak (1)' where the papers are in stavak (2); čl. 50 st. (3) has '(2).'; words without a space ('jeosiguran', 'pistilipatene', "
                  "'Ljekarnei'); the divisions go from II to IV. A stray soft-hyphen sign (¬) inside words is left out, and the raised 0 of 'C' is written '°'.",
                  LATER + "no later change. 10/26 and 11/26 hold a new 'Pravilnik o sadržaju i načinu vođenja registra verificiranih ljekarni' (čl. 53), not open to guests yet."]},
    "pravilnik-o-nacinu-ostvarivanja-prava-na-slobodan-izbor-doktora-medicine-i-doktora-stomatologije": {
        "title": "Pravilnik o načinu ostvarivanja prava na slobodan izbor doktora medicine i doktora stomatologije primarne zdravstvene zaštite",
        "issues": ["6/08"], "count": 14, "position": True,
        "cut": {"title": "SLOBODAN IZBOR", "drop": ((46, False, 235), (46, True, 235)), "first": "OPĆE ODREDBE"}, "emphasis": ("doktora Zavoda",),
        "form": ("IZJAVA O IZBORU/PROMJENI IZABRANOG DOKTORA", 49),
        "notes": [ARCHIVE_NOTE,
                  "Item 195 of 6/08 (30. 4. 2008): the Minister of Health, Labour and Social Welfare, 24. 4. 2008, Broj: 08-600/08. In force on the day of adoption (čl. 14).",
                  "**Probably no longer in force.** 14/26 (10. 6. 2026) publishes a rulebook of the same title, and the Ministry's public call of 3. 11. 2026 (Broj: 08-1-37-220/26) is "
                  "based on its čl. 4 st. (1). The text of 14/26 is not open to guests until June 2027 and was found nowhere else, so whether and from when it ends this "
                  "rulebook was not read. Do not cite this text as the law in force after June 2026.",
                  "The paragraphs carry no number; the rulebook cites them by position ('članka 4. stavka 1.'). The first division is printed without 'I.'.",
                  "The form printed with the rulebook (čl. 5 st. 6) is the entry 'Obrazac': blanks are '___', and the numbered reasons of its last table are one line each."]},
    "instrukcija-o-mrtvozornickoj-sluzbi-zupanije-zapadnohercegovacke": {
        "title": "Instrukcija o mrtvozorničkoj službi Županije Zapadnohercegovačke",
        "issues": ["24/22"], "count": 23, "cut": {"title": "o mrtvozorničkoj službi"},
        "notes": [ARCHIVE_NOTE,
                  "Item 550 of 24/22 (25. 8. 2022): the Minister of Health, Labour and Social Welfare, 19. 8. 2022, Broj: 08-171-6/22. In force on the day after publication (čl. 23).",
                  "No act changes it: the items of 33/22, 19/23 and 24/25 on the examination of the dead are decisions appointing examiners (rješenja), read for this check.",
                  "As printed: two divisions are numbered VII; 'jedincima' (čl. 7), 'Narodim' (čl. 23); čl. 1 is titled '(Predmet Odluke)'.",
                  LATER + "no later instruction."]},
}

FORM = [
    "ZAVOD ZA ZDRAVSTVENO OSIGURANJE ŽUPANIJE ZAPADNOHERCEGOVAČKE\n___\nIme i prezime osigurane osobe\nDatum, ___ M.P. ___\nPotpis ovlaštene osobe",
    "Ja ___\nIme, prezime, adresa prebivališta, odnosno boravišta osigurane osobe J M B G",
    "Izjavljujem i svojim potpisom potvrđujem da će od ___ moj izabrani doktor\nDan, mjesec i godina\nprimarne zdravstvene zaštite za ___ biti ___,\n"
    "Naziv djelatnosti ime i prezime doktora\na do tada je bio ___, ___\nime i prezime do tada izabranog doktora naziv zdravstvene ustanove\n"
    "U ___, 20___. ___\nPotpis podnositelja izjave-zakonskog zastupnika / skrbnika",
    "1. PODACI O IZABRANOM / NOVOIZABRANOM DOKTORU\n___\nIme i prezime izabranog doktora šifra izabranog doktora šifra zdravstvene ustanove\n"
    "ili ordinacija privatne prakse\n___\nNaziv djelatnosti broj osiguranih osoba ugovorenih za tim\nM.P. ___\nPOTPIS I FAKSIMIL IZABRANOG DOKTORA",
    "2. RAZLOG IZBORA / PROMJENE IZABRANOG DOKTORA**\n___\nUpisati naziv razloga izbora /promjene izabranog doktora šifra razloga",
    "* za maloljetnu osobu ili osobu pod skrbništvom upisuju se njezini podaci",
    "** šifra razloga; Naziv razloga izbora/promjene izabranog doktora\n01 Prvi izbor - novorođeni\n02 Prvi izbor- neopredijeljena osigurana osoba\n"
    "03 Promjena /izbor unutar roka od godine dana –prestanak rada izabranog doktora medicine u ugovornoj zdravstvenoj ustanovi ili promjena sjedišta ordinacije\n"
    "04 Promjena unutar roka od godine dana zatražena od osigurane osobe zbog narušenih odnosa s izabranim doktorom\n"
    "05 Promjena unutar roka od godine dana zatražena od izabranog doktora zbog narušenih odnosa s osiguranom osobom\n"
    "06 Promjena adrese osigurane osobe\n07 Izbivanje iz mjesta stanovanja duže od 3 mjeseca\n08 Promjena nakon isteka godine dana\n"
    "09 Promjena unutar roka od godine dana – izabrani doktor ima u skrbi više od maksimalnog broja osiguranih osoba\n"
    "10 Promjena/izbor unutar roka od godine dana zatražena od osigurane osobe osnovom izjave da je evidentirana kod izabranog doktora",
    "Osigurana osoba i izabrani doktor ,odgovorni su, pod materijalnom i kaznenom odgovornošću za unesene podatke.\nIzjava se popunjava u 3 primjerka",
]
