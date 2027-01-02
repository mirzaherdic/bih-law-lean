"""Titles, places and notes of the ŽZH rulebooks on exams, staff qualifications, gifted pupils and pupils with difficulties (MH-3498);
read by zzh_school_exams.py.

ACTS: slug -> title, issues (the first is the base text), pages (one entry per issue), cut (item number, page of the file), articles (the
numbers as printed), title_row (a printed row that stands in for an item number that is missing or not bold), part (the
division before the first article), divisions, joined, starts (see zzh_education_bylaws_notes.py), rows (page -> printed row and its correction),
fixes (article, text, correction, once each; \n parts lines, ¶ paragraphs), by_position (unnumbered paragraphs), numbers_apart (subject
numbers drawn apart from their text, sub-items '1.1.Title'), hyphens (words the setting hyphenates at a line end), program (pages of an annex set over the whole width), annexes (name in transcribed/)."""

GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
MINISTRY = "https://mozkszzh.gov.ba/wp-content/uploads/"
ISSUES = {  # date of the masthead, SHA-256, path of the Ministry's file (None: the Assembly's archive)
    "4/08": ("2008-03-19", "bad655d5a0d9762f10798290b9de5ad2ca454a3ce154d3ef3327674c58beb1a6", None),
    "3/09": ("2009-03-03", "97f49c73afb80f6636e18a00c72f9a381d378f172f4419cc99f1f575e6ba094e", None),
    "7/12": ("2012-04-06", "8f6c10a20fe42b1ed185128603e9d516db228635792116fa249d20405b22381a", None),
    "11/12": ("2012-06-27", "77f2da559e2a055ad2575b38d2a490409e37ebdfba6d26b74f8b79246ff2e029", None),
    "17/13": ("2013-10-16", "f0ae3aceea811744be9d0da027f5049eaf96c92df74466a1644868bb3ce5ce64", None),
    "15/14": ("2014-08-01", "eb41c4ebd3650d62f652a36e7f2546e26192a63432768d7e04dbf4a783701d9e", None),
    "4/23": ("2023-02-01", "a439d2dac894d245ed31675fa02a45a6a47238c6cd24d90c4cd6c186d3f55c64", None),
    "5/25": ("2025-03-05", "efa5d5df62bea8e1a77109a2623cea23e6bc6dff96ea0d1976e8183add6e0185", None),
    "21/26": ("2026-10-13", "df4c873a4603376a810bdbe7c0724d68bed60996ed6e7be1e6e32f5854b0b0fc",
              "2026/10/Pravilnik-o-osnovnoskolskom-i-srednjoskolskom-odgoju-i-obrazovanju-ucenika-s-teskocama-u-razvoju.pdf"),
}


LATER = ("Amendment check (2027-01-02): the gazette's yearly indexes of 2008 to 2019 and the full text of the issues 1/13 to 23/13 and 1/16 to 27/25 have no "
         "later act that changes or replaces it. Issues of 2026 need a subscription; the Ministry's list of files (to December 2026) shows none.")
KEPT = ("The {law} of 20/17 ({place}) keeps the earlier by-laws in use until new ones are issued, unless they are contrary to it. No new one was found.")
PRIMARY = KEPT.format(law="law on primary schools", place="čl. 103 st. (3)")
SECONDARY = KEPT.format(law="law on secondary schools", place="čl. 112 st. (3)")


def span(last: int) -> list[int]:
    return list(range(1, last + 1))


ACTS = {
    "pravilnik-o-polaganju-predmetnih-i-razrednih-ispita-u-osnovnoj-skoli": {
        "title": "Pravilnik o polaganju predmetnih i razrednih ispita u osnovnoj školi",
        "issues": ["17/13"], "pages": ["506-508 (item 264)"], "cut": ("264", 30), "articles": span(23),
        "fixes": [("čl. 5", "do\n01. rujna", "do 01. rujna")],
        "notes": [
            "Broj: 07-01-940/13 of 27. 8. 2013. In force on the eighth day after publication (čl. 23).", PRIMARY,
            "It repeals the rulebook of 6/98 alone (čl. 22). The yearly index lists another rulebook of the same name in 18/09 (p. 1270), which čl. 21 and 22 do "
            "not mention; it was not ingested.",
            "Printed so and kept: 'u ovom zakonu' (čl. 1 st. (2)), 'Pravilnku' (čl. 21). A hyphen of an earlier setting inside 'kandidata' (čl. 10) is removed.",
            LATER],
    },
    "pravilnik-o-polaganju-mature-i-zavrsnog-ispita": {
        "title": "Pravilnik o polaganju mature i završnog ispita",
        "issues": ["17/13"], "pages": ["508-510 (item 265)"], "cut": ("265", 32), "articles": span(19) + [17, 18, 19, 20, 21],
        "notes": [
            "Broj: 07-01-1058/13 of 26. 9. 2013. In force on the eighth day after publication. Made under the earlier law on secondary schools (6/04), whose čl. 61 "
            "its čl. 13 cites.", SECONDARY,
            "Article numbers are printed twice: after čl. 19 (composition of the final exam) come čl. 17, 18, 19, 20 and 21 again. Both are kept as printed; the "
            "second čl. 17 to 19 are on the entry of marks, supervision and pending procedures.",
            "Printed so and kept: 'školamana' (čl. 1), 'u ovom zakonu' (čl. 1 st. (2)), 'svjedožba' (čl. 6), 'najakasnije' (čl. 11), 'Pravilnku' (second čl. 19). A "
            "hyphen of an earlier setting inside 'mature' (čl. 11 st. (3)) is removed.", LATER],
    },
    "pravilnik-o-polaganju-strucnog-ispita-u-osnovnoj-i-srednjoj-skoli": {
        "title": "Pravilnik o polaganju stručnog ispita učitelja i stručnih suradnika u osnovnoj školi te nastavnika, stručnih suradnika i "
                 "suradnika u nastavi u srednjoj školi",
        "issues": ["4/23"], "pages": ["95-122 (item 72)"], "cut": ("72", 43), "articles": span(40),
        "part": "DIO PRVI - OPĆE ODREDBE",
        "divisions": ("DIO DRUGI - OSTVARIVANJE", "DIO TREĆI - POSTUPAK I NAČIN", "DIO ČETVRTI – PRIJELAZNE"), "joined": ("- hrvatski jezik",), "program": (50, 52, "PROGRAM PRIPRAVNIČKOG STAŽA UČITELJA I STRUČNIH SURADNIKA U OSNOVNOJ ŠKOLI TE NASTAVNIKA, STRUČNIH SURADNIKA I "
                            "SURADNIKA U NASTAVI U SREDNJOJ ŠKOLI"),
        "fixes": [("čl. 5", "Prilogu\n1. ovog", "Prilogu 1. ovog"), ("čl. 15", "metodičkodidaktičku", "metodičko-didaktičku")],
        "notes": [
            "Broj: 07-06-02-17-3/22 of 27. 1. 2023. In force on the eighth day after publication. Repeals 11/21, 28/21 and 1/22 (čl. 39).",
            "Prilog 1 (the programme, pp. 102-104) is the last entry. The blank forms SI-1 to SI-9 (Prilozi 2 to 10, pp. 105-122) are left out.",
            "As printed: čl. 14 st. (1) ('nakon isteka godine dana od završetka pripravničkog staža … položiti'); čl. 38 cites 4/10 without a closing quotation mark.",
            LATER],
    },
    "pravilnik-o-polaganju-strucnog-ispita-i-pripravnickom-stazu-u-predskolskim-ustanovama": {
        "title": "Pravilnik o polaganju stručnog ispita i pripravničkom stažu odgojitelja i stručnih suradnika u predškolskim ustanovama",
        "issues": ["4/08", "7/12", "11/12"], "pages": ["80 (item 99)", "115-116", "234 (item 189)"], "cut": ("99", 36), "articles": span(28),
        "by_position": True,
        "fixes": [("čl. 6", "stavka\n2. (u", "stavka 2. (u"), ("čl. 10", " Pripravnik je obvezan", "¶Pripravnik je obvezan"),
                  ("čl. 11", " Pripravnici i stručni", "¶Pripravnici i stručni"), ("čl. 15", "ispit\n- predsjednik", "ispit - predsjednik"),
                  ("čl. 18", " U privitku", "¶U privitku"), ("čl. 22", " Usmeni dio", "¶Usmeni dio")],
        "notes": [
            "Base text 4/08 (Broj: 07-10-251/07 of 1. 10. 2007); 7/12 (Broj: 07-10-477-03/11 of 10. 1. 2012, in force on the eighth day after publication) and 11/12 "
            "(Broj: 07-10-201/12 of 18. 6. 2012, in force on adoption) applied with amend.py. No official consolidated text.",
            "The base text has no paragraph numbers, so paragraphs are counted by position. The breaks follow the first-line indents of the print; in čl. 18 the "
            "count agrees with 7/12 čl. 4, which finds its four indents in st. (3). The new čl. 21 and 22 carry printed numbers.",
            "Left out: the blank forms PO-1 to PO-7, and 7/12 čl. 10, which changes one word in them.",
            "After 7/12 čl. 4 the application no longer needs the trainee's programme (čl. 18, third paragraph).",
            "Printed so and kept: 'Zupanije' (čl. 3), 'suranik' (čl. 7), 'utvriđenim' (čl. 8), 'ministar, obrazovanja' (čl. 16).", LATER],
    },
    "pravilnik-o-nacinu-obrazovanja-pracenja-i-poticanja-darovitih-ucenika": {
        "title": "Pravilnik o načinu obrazovanja, praćenja i poticanja darovitih učenika u Županiji Zapadnohercegovačkoj",
        "issues": ["5/25"], "pages": ["303-306 (item 293)"], "cut": ("293", 7), "articles": span(24),
        "notes": [
            "Broj: 07-06-02-1-4/25 of 26. 2. 2025. In force on the day after publication. Repeals the rulebooks on gifted pupils of primary (12/99) and secondary "
            "schools (3/09).",
            "Printed so and kept: 'darovitih učeniku' (čl. 6), 'iz djela programa' (čl. 11), 'Opravdanosti' (čl. 12), 'specijaliziranim programa' (čl. 14); čl. 14 "
            "st. (2) ends without a full stop.", LATER],
    },
    "pravilnik-o-odgoju-i-obrazovanju-ucenika-s-teskocama-u-razvoju": {
        "title": "Pravilnik o osnovnoškolskom i srednjoškolskom odgoju i obrazovanju učenika s teškoćama u razvoju",
        "issues": ["21/26"], "pages": ["2030-2044 (item 750)"], "cut": ("750", 1), "title_row": "PRAVILNIK", "articles": span(23),
        "rows": {4: [("(Pro\ufffdesionalno usmjeravanje prije i nakon nastavka", "(Profesionalno usmjeravanje prije i nakon nastavka")],
                 5: [("razrednom odjelu, u sklad\ufffd s rješenjem o primjerenom", "razrednom odjelu, u skladu s rješenjem o primjerenom")],
                 8: [("(Pro\ufffdesionalna potpora u školovanju učenika)", "(Profesionalna potpora u školovanju učenika)")]},
        "annexes": "prilozi-ucenici-s-teskocama-21-26",
        "notes": [
            "Broj: 07-06-02-31-10/26 of 8. 9. 2026. In force on the day after publication. Repeals the rulebook of 8/06 (čl. 22).",
            "Source: issues of 2026 need a subscription. The Ministry posts pp. 2030-2044 as a file whose letters are traced outlines (its own title is 'nn 21 26.pdf'), "
            "read glyph by glyph with the tables of the earlier files; three letters they do not know are in the recipe's row corrections. Prilog I (kinds of "
            "difficulties) and Prilog II (form of the commission's opinion) were transcribed by eye from renderings; blanks are '___'.",
            "As printed: from čl. 5 on the text speaks of 'Ured', but only the commission is defined (čl. 4 st. (2)); čl. 4 st. (2) and (4) say the same twice; "
            "Prilog I has 1.2.1 'od 0,1 do 0,3 i manje'.",
            "Amendment check (2027-01-02): the Ministry's list of files to December 2026 shows no later act; the issues after 21/26 were not seen."],
    },
    "pravilnik-o-strucnoj-spremi-ucitelja-i-strucnih-suradnika-u-osnovnoj-skoli": {
        "title": "Pravilnik o stručnoj spremi i pedagoško-psihološkom obrazovanju učitelja i stručnih suradnika u osnovnoj školi",
        "issues": ["15/14"], "pages": ["1202-1209 (item 222)"], "cut": ("222", 14), "articles": span(14),
        "starts": ("Učitelj katoličkoga vjeronauka", "Orkestar (gudački"),
        "fixes": [("čl. 2", "kultura - profesor glazbene", "kultura\n- profesor glazbene"), ("čl. 2", "pedagog - dipl. defektolog", "pedagog\n- dipl. defektolog"),
                  ("čl. 4", "muziciranje Zbor", "muziciranje\nZbor"), ("čl. 4", "knjižničar i voditelj\n", "knjižničar i voditelj zbirke glazbala\n"),
                  ("čl. 4", "za knjižničara zbirke glazbala", "za knjižničara"), ("čl. 8", " (1) Učitelji predmetne", "¶(1) Učitelji predmetne")],
        "notes": [
            "Broj: 07-01-799-01/14 of 29. 7. 2014. In force on adoption (čl. 14), before its publication. Repeals 3/09, 8/09, 15/09 and 2/10.", PRIMARY,
            "Each subject or post is a line 'N.', each accepted qualification a line '-'.",
            "Set right from the print: in čl. 2 items 20 and 28 the first qualification, and in čl. 4 item 21 'Zbor', stand on the title's line and have a line of their "
            "own here; in čl. 4 item 24 the end of the title ('zbirke glazbala') is printed after the last qualification.",
            "Printed so and kept: in čl. 3 the titles of items 2 and 4 and a qualification of item 4 have words that belong to other lines; item 11 has the role 'u ulozi "
            "rehabilitatora' as an indent; čl. 8 numbers both paragraphs (1); 'završiladvopredmetni' (čl. 6), 'ustanovislušala' (čl. 9).", LATER],
    },
    "pravilnik-o-strucnoj-spremi-nastavnika-i-strucnih-suradnika-u-srednjoj-skoli": {
        "title": "Pravilnik o stručnoj spremi i pedagoško-psihološkom obrazovanju nastavnika i stručnih suradnika u srednjoj školi",
        "issues": ["3/09"], "pages": ["94-141 (item 58)"], "cut": ("58", 26), "title_row": "PRAVILNIK", "articles": span(62),
        "numbers_apart": True, "starts": (*(f"{n}. " for n in range(100, 200)), "Patologija s patofiziologijom"),
        "hyphens": {"društvenohumanističkog": "društveno-humanističkog", "pomorskoribarska": "pomorsko-ribarska",
                    "prirodoslovnommatematičkim": "prirodoslovnom-matematičkim", "tekstilnoodjevni": "tekstilno-odjevni",
                    "zdravstvenolaboratorijsk": "zdravstveno-laboratorijsk"},
        "fixes": [("čl. 27", "ili prof.¶strojarstva", "ili prof. strojarstva"), ("čl. 9", "motori ing. aero", "motori\ning. aero"), ("čl. 27", "Psihologija - prof.", "Psihologija\n- prof."),
                  ("čl. 25", "materijala dipl. ing. teh", "materijala\ndipl. ing. teh"), ("čl. 54", "graditeljstvu dipl.", "graditeljstvu\ndipl."),
                  ("čl. 47", "metale)\n2. godina", "metale) 2. godina"),
                  ("čl. 50", " Odgovarajućom stručnom spremom stručnog suradnika", "¶Odgovarajućom stručnom spremom stručnog suradnika"),
                  ("čl. 50", "zanimanja- dipl.", "zanimanja\n- dipl.")],
        "notes": [
            "Broj: 07-01-131/09 of 25. 2. 2009. In force on the eighth day after publication. Repeals 2/00. The Ministry posts these 48 pages without naming the issue; "
            "it is 3/09.", SECONDARY,
            "Each subject is a line 'N.' (or 'N.N.'), each accepted qualification a line '-'.",
            "Set right from the print: where the number of a subject is drawn apart from its words (čl. 2, 3, 27, 29 …) the line is 'number, words'; 'Patologija s "
            "patofiziologijom' (čl. 37) has no number; five qualifications without a dash or on the title's line have a line of their own (čl. 9, 25, 27, 50, 54).",
            "Printed so and kept: čl. 32 st. (1) cites čl. 32 where čl. 31 is meant; 'slijedeća'; 'odgovrajuću' (čl. 32).", LATER],
    },
}
