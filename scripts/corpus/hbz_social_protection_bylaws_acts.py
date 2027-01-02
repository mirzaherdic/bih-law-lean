"""The bylaws under the social protection law that hbz_social_protection.py also builds (MH-3304): files, acts and notes."""
BASE = "https://www.vladahbz.com/sadrzaj"
MINISTRY = BASE + "/dokumenti/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih"
ARCHIVE = "https://www.vladahbz.com/narodne-novine/"
# "pages": the pages read of a whole issue (from 1); "top": where the running header ends, in points from the foot of the page
BYLAW_FILES = {
    "2/12": {"url": MINISTRY + "/2018/Pravilnik%20o%20uvjetima%20i%20na%C4%8Dinu%20ostvarivanja%20prava%20na%20osposobljavnje...%20.pdf",
        "date": "2012-05-14", "sha256": "17e0c6dd2decc027b61b93eefa2950110290cab841fc10b0ca604955b91f9281",
        "dated_by": "the running header, 'Broj 2' and '14. svibnja 2012.'"},
    "8/18": {"url": BASE + "/slike/objave/2024/10/Izmjena-Pravilnika-osposobljavanje_NN-broj-8-18.pdf",
        "date": "2018-11-21", "sha256": "1e11080d91c6b46d0cdf07fa65a2bde984ee964c3da87a578804fd14f544ed61", "top": 790,
        "dated_by": "the running header, 'Broj 8' and '21. studenog 2018.'"},
    "2/13": {"url": BASE + "/slike/objave/2024/10/Pravilnik-uvjeti-u-CZSS-NN_2_13.pdf",
        "date": "2013-03-11", "sha256": "82a39dfcdd2523904583d03cfa4ff1a9826511726fdac1f1114c253967c91aee",
        "dated_by": "the running header, 'Broj 2' and '11. ožujka 2013.'"},
    "4/24 centri": {"url": BASE + "/slike/objave/2024/10/Izmjena-Pravilnika-o-uvjetima-CZSS_NN-4_24.pdf",
        "date": "2024-05-03", "sha256": "c4f2e6dc1f99e72727980819cda4fc3ef29886d9a013bf4920faae8045ee21b8",
        "dated_by": "the running header, 'Broj 4' and '3. svibnja 2024.'"},
    "5/24": {"url": BASE + "/slike/objave/2024/07/narodne-novine-5-1_pdftodo_f4zq0iw33q4jlzjwgp4hr2ve_compressed-1.pdf", "archive": True,
        "date": "2024-07-09", "sha256": "116ab2a178e7f54cb361bc8e66690e55bbb23e1e7d59afb226148a26ae3cda9a", "pages": (159, 160),
        "dated_by": "the running header, 'Broj 5' and '9. srpnja 2024.'"},
    "8/25": {"url": BASE + "/slike/objave/2025/10/narodne-novine-8-compressed.pdf", "archive": True,
        "date": "2025-09-26", "sha256": "51fd5b87e4a1763c8627d1a6f48446afef0f2f4b6c05847040a3b740fc12bdf0", "pages": (192, 193),
        "dated_by": "the running header, 'Broj 8' and '26. rujna 2025.'"},
    "2/19 domovi": {"url": BASE + "/slike/objave/2024/10/Pravilnik-Domovi-za-starije_NN_2-19.pdf",
        "date": "2019-03-04", "sha256": "be16910343e179b8ec1dcd6e2760b1c9b01e75614b7eb0dd2a4994982dfda027", "top": 790,
        "dated_by": "the running header, 'Broj 2' and '04. ožujka 2019.'"},
    "2/19 naknade": {"url": BASE + "/slike/objave/2024/10/Odluka-o-visini-naknade-za-otvaranje-ustanova-socijalne-skrbi_NN_-2-19.pdf",
        "date": "2019-03-04", "sha256": "a6ff75cc4f44f4601c91064e8f5fe556cbd07bdbc08ae99813ab23a69e1144ba", "top": 790,
        "dated_by": "the running header, 'Broj 2' and '04. ožujka 2019.'"},
    "5/15": {"url": BASE + "/slike/objave/2024/10/Pravilnik-o-Javnom-pozivu-udruge_NN-broj_5_15.pdf",
        "date": "2015-08-26", "sha256": "e3d5a89164f383337264ae0e87b888589fde9017e0ce2808070a0f09fe33c3c2",
        "dated_by": "the running header, 'Broj 5' and '26. kolovoz 2015.'"},
}


def numbers(last: int) -> list[str]:
    return [str(n) for n in range(1, last + 1)]


TRAINING = "pravilnik-o-uvjetima-i-nacinu-ostvarivanja-prava-na-osposobljavanje-za-samostalan-zivot-i-rad"
CENTRES = "pravilnik-o-uvjetima-glede-prostora-opreme-i-djelatnika-centra-za-socijalnu-skrb-i-podruznice"
HOMES = "pravilnik-o-blizim-uvjetima-za-osnivanje-i-rad-domova-za-starije-i-nemocne-osobe"
FEES = "odluka-o-visini-naknada-za-otvaranje-ustanova-socijalne-skrbi"
CALLS = "pravilnik-o-javnom-pozivu-kriterijima-i-nacinu-ocjenjivanja-projekata-udruga-gradjana"
ROMAN_PART = r"^[IVX]+\. [A-ZČĆŽŠĐ]"
# "labels": read by parse_labelled: a printed "(1)" opens a paragraph, a line that matches the pattern an item
BYLAWS = {
    TRAINING: {
        "title": "Pravilnik o uvjetima i načinu ostvarivanja prava na osposobljavanje za samostalan život i rad, o sastavu i načinu rada "
                 "stručnih povjerenstava u postupku ostvarivanja prava iz socijalne skrbi i o razvrstavanju i evidenciji djece sa smetnjama "
                 "u psihofizičkom razvoju",
        "base": "2/12", "title_end": "zičkom razvoju", "expected": numbers(47),
        "divisions": ("socijalnoa-namnestičkim", "živča-nom", "zbog-kojih", "defektologij-ske", "opismenjava-nja,", "socijalizi-rati",
                      "defekto-logijske", "osoba-nije"),
        "labels": r"^(?:[a-z]\) |\d{1,2}\. |- )", "part": ROMAN_PART, "section": r"^\d\. [A-ZČĆŽŠĐ]{3}",
        "plain_headings": ("Oštećenje vida", "Oštećenje govorno-glasovne komunikacije", "Tjelesna oštećenja", "Više vrsta oštećenja",
                           "Psihičke bolesti", "Potpuna nesposobnost za samostalan život", "Prijeka potreba pomoći i njege"),
        "lines": tuple(("7", f"za osobe {who}") for who in ("s oštećenjem vida", "s oštećenjem sluha", "s oštećenjem govorno", "s tjelesnim",
                                                            "sa psihičkom", "s više vrsta", "psihičke")),
        "amendments": {"8/18": {"title_end": "FIZIČKOM RAZVOJU"}}},
    CENTRES: {
        "title": "Pravilnik o uvjetima glede prostora, opreme i potrebnih stručnih i drugih djelatnika centra za socijalnu skrb i podružnice",
        "base": "2/13", "title_end": "skrb i podružnice", "compounds": ("likvidatora-blagajnika",), "expected": numbers(32), "labels": r"^$", "part": ROMAN_PART,
        "amendments": {"4/24 centri": {"title_end": "SOCIJALNU SKRB I PODRUŽNICE"}, "5/24": {"title_end": "SKRB I PODRUŽNICE"},
                       "8/25": {"title_end": "SOCIJALNU SKRB I PODRUŽNICE"}}},
    HOMES: {
        "title": "Pravilnik o bližim uvjetima glede prostora, opreme i stručnog kadra za osnivanje i rad domova za starije i nemoćne osobe",
        "base": "2/19 domovi", "title_end": "NEMOĆNE OSOBE", "compounds": ("sanitamo-tehničkim", "ministar-rada,"), "expected": numbers(31), "labels": r"^(?:[a-z1]\) |- )",
        "part": r"^\d\. [A-ZČĆŽŠĐ]{3}", "section": r"^\d\.\d\. ", "annexes": "canton-10-domovi-za-starije-2-19-prilozi.txt"},
    FEES: {
        "title": "Odluka o visini naknada za otvaranje ustanova socijalne skrbi u Hercegbosanskoj županiji",
        "base": "2/19 naknade", "title_end": "socijalne skrbi u Hercegbosanskoj županiji", "expected": ["I", "II", "III", "IV", "V"],
        "labels": r"^- ", "by_position": True, "lines": (("II", "Za domove socijalne skrbi:"),),
        "opens": (("II", "Za svaki naknadni izlazak"), ("II", "Za centre za pomoć i njegu:")),
        "line_ends": (("09-01- 35-52/09", "09-01-35-52/09"),)},
    CALLS: {
        "title": "Pravilnik o Javnom pozivu, kriterijima i načinu ocjenjivanja projekata udruga građana iz oblasti rada, zdravstva, socijalne "
                 "skrbi i prognanih koji će se sufinancirati iz Proračuna Hercegbosanske županije",
        "base": "5/15", "title_end": "županije", "compounds": ("područjima-broj",), "expected": numbers(18), "labels": r"^(?:[a-z]|\d)\) ",
        "part": r"^\d\. [A-ZČĆŽŠĐ]", "annexes": "canton-10-javni-poziv-udruge-5-15-obrazac.txt",
        "line_ends": (("www. vladahbz.com", "www.vladahbz.com"), ("i/ ili", "i/ili"))},
}

CHECK = (
    "Amendment check (MH-3304, 2027-01-02): the text layers of 302 files of the Government's gazette archive (issues and announcement "
    "supplements, 1996 to 10/25) were searched for this act's title: {found}. Not searched: the issues without a text layer (1, 13, 14, "
    "15/1999; 1, 2, 3, 10-13/2001; 7/2002; 15/2003; 5/2005; 2/2006; 3 and 8/2010), all older than this act, and the "
    "issues of 2026, which are for subscribers; the ministry's page, read the same day, lists no later amendment. Decisions of the "
    "Constitutional Court of the Federation were not searched.")

BYLAW_NOTES = {
    TRAINING: [
        "Original text: Narodne novine Hercegbosanske županije 2/12 of 14. 5. 2012 (item 13, pp. 48-56; the minister, 'Broj:09-01-35-57/12' of "
        "24. 1. 2012); in force on the eighth day after publication (čl. 47). Amended by 8/18 of 21. 11. 2018 (item 336, p. 562; in force on "
        "the day after publication): čl. 24 st. 2, the ministry also pays the first-instance commissions. No official consolidated text: "
        "8/18, which prints the whole paragraph anew, is applied here (scripts/corpus/amend.py).",
        "Left out: the forms (obrasci br. 1 to 12) that čl. 45 makes part of the rulebook. The issue prints them on the scanned pages after p. 56 (to "
        "p. 113), and the ministry posts them as a RAR file. Three pages were looked at (forms 1, 8 and 12): blanks for data of the person "
        "and for findings, with no rule of their own. The other pages were not read.",
        "Adopted under čl. 70 st. 2 and čl. 171 of the law of 5/98. The law was amended by 6/23 (among others its čl. 68 on this right) and the "
        "rulebook was not adapted; decisions founding the commissions still cite it as 2/12 and 8/18 (5/20, p. 385; 10/23, p. 1082).",
        "Printed as published: čl. 6 has only a paragraph '(2)'; in čl. 7 the groups of members stand under unnumbered lines 'za osobe …', each "
        "list starting again at 1; čl. 1 'socijalne srbi', čl. 5 'cenatra', čl. 24 'zdravstva socijalne', čl. 31 "
        "'zbogkojih' and 'osposobljavane', čl. 34 'dugotrajni poremećaji poremećaji ponašanja', čl. 39 'osobanije'.",
        CHECK.format(found="only 8/18 amends it"),
    ],
    CENTRES: [
        "Original text: Narodne novine Hercegbosanske županije 2/13 of 11. 3. 2013 (item 59, pp. 95-99; the minister, 'Broj: 09-01-35-76/12' of 25. "
        "5. 2012; the signature block names the ministry of science by mistake); in force on the eighth day after publication (čl. 32). Amended by "
        "4/24 of 3. 5. 2024 (p. 314; čl. 12 st. 2, 'do 8.000 stanovnika') and by 8/25 of 26. 9. 2025 (item 460, pp. 1132-1133; new čl. 28a to 28e "
        "on the procedure for establishing that the conditions are met), each in force on the eighth day after publication. No official "
        "consolidated text: the amendments are applied here (scripts/corpus/amend.py).",
        "5/24 of 9. 7. 2024 (item 296, p. 503) prints the amendment of 4/24 a second time, with the same date (26. 4. 2024), another number "
        "('09-04-02-4/23' for '09-04-02-4/24') and the citation '2/13', which 4/24 misprints as '2713'. It changes nothing more; no edit is recorded for it. "
        "8/25 cites the rulebook as '2/13 i 4/24'.",
        "8/25 was not on the ministry's page, which lists only 2/13 and 4/24 (read on 2. 1. 2027); it was found in the whole issue. Its čl. 1 and 2 "
        "name the new chapters 'lll.a.' and 'IILb.' and print them 'III.a - PODNOŠENJE ZAHTJEVA' and 'III. b NAČIN I POSTUPAK ODLUČIVANJA'. Its own "
        "čl. 3 (entry into force) is not part of the rulebook; it has no transitional rule for centres already working.",
        "Printed as published: čl. 5 'računali ma', čl. 7 'prostoru kojem', čl. 18 st. 5 'računovodstveno-financijskim' and 'do 14' beside '14 i više', čl. 23 '1000 m.', čl. 28d "
        "st. 2 'prostora, oprema' and st. 3 'izdano rješenjem'. Čl. 15 speaks of the first-instance commission of the training rulebook (2/12).",
        CHECK.format(found="only 4/24, 5/24 and 8/25 amend it"),
    ],
    HOMES: [
        "Original text: Narodne novine Hercegbosanske županije 2/19 of 4. 3. 2019 (item 37, pp. 55-65; the minister, 'Broj: 09-01-35-63/19' of 24. 1. "
        "2019); in force on the day after publication (čl. 31). The issue's table of contents adds 'u Hercegbosanskoj županiji' to the title.",
        "Prilog I and Prilog II (staff per number of residents, pp. 64 and 65) are printed as images: transcribed by eye "
        "(scripts/corpus/transcribed/canton-10-domovi-za-starije-2-19-prilozi.txt). One paragraph per printed row, cells joined by ' | ', lines "
        "of a cell kept one under the other. Where a cell lists several workers and the next several ratios, the table has no rule between them: "
        "which ratio belongs to which worker is read from their order and height. In the row of technical jobs the heights do not match (five workers "
        "after the 'ekonom', five ratios), so the order is the only guide.",
        "Printed as published: čl. 28 st. 1 'postupku utvrđenom člankom ovoga Pravilnika', with no number; čl. 29 st. 1 cites 'rješenje iz članka 30.', "
        "while the decision is in čl. 28; čl. 27 st. 2 cites 'stavka ovoga članka', with no number; the item 'l)' of čl. 5 is set as '1)'; 'daje osiguran' (čl. 2), 'sanitamo-tehničkim', 'intemetskog' "
        "(čl. 3), 'pružatelj em' (čl. 5), 'zajelo' (čl. 7), 'naj manj e j edanput' (čl. 9), 'multidisciplinamu' (čl. 11), 'uslugeobroci' (čl. 12), 'pmža' (čl. 18), 'i si..' (čl. 20, 22), 'primame' (čl. 16, 17), 'TY-prijemnik' (čl. 7), 'lješenjem' (čl. 27). Čl. 17 st. 2 mentions "
        "'smještaja u obiteljskom domu', a service the rulebook does not otherwise regulate.",
        CHECK.format(found="none amends it"),
    ],
    FEES: [
        "Text: Narodne novine Hercegbosanske županije 2/19 of 4. 3. 2019 (item 39, pp. 66-67; the minister, 'Broj: 09-01-35-64/19' of 25. 1. 2019); in "
        "force on the day it was adopted (točka IV). It ends the application of the ministry's decision 09-01-35-52/09 of 9. 1. 2009 (točka V), "
        "not found in the gazette.",
        "Paragraphs carry no numbers. In točka II the lines 'Za domove socijalne skrbi:' (kept in the first paragraph, whose list it opens) and 'Za centre "
        "za pomoć i njegu:' (the third paragraph) are printed in bold. The text layer doubles the dash of each item; one is kept.",
        "For comparison: for each repeated visit it sets 600 KM for homes and 300 KM for centres for help and care, half of the first visit in both "
        "cases. Čl. 26 k) of the rulebook on homes of the same issue has the same half ('polovinu') for homes; for the centres no such rule was found.",
        CHECK.format(found="none amends it"),
    ],
    CALLS: [
        "Original text: Narodne novine Hercegbosanske županije 5/15 of 26. 8. 2015 (item 198, pp. 527-533; the minister, 'Broj: 09-01-14-136/15' of 18. 6. "
        "2015); in force on the day the Government consents (čl. 18); the consent is item 167 of the same issue. A rulebook of the same title was "
        "printed in 12/14 of 25. 7. 2014 (item 304, p. 890); 5/15 neither amends nor repeals it in words.",
        "Ingested because it states general rules (who may apply, what is not financed, the limits of 10 % and 20 %, the points) and not a single call. "
        "Use: the ministry's decisions of 2017 (8/17), 2018 (5/18, 8/18) and 2019 (6/19, 8/19) apply it; no later issue to 10/25 names it, and the ministry's "
        "page still lists it on 2. 1. 2027. No act ending it was found.",
        "Obrazac P-1 (čl. 17) is printed as an image on p. 532, its third column cut off at the edge ('Prosj…'), followed on p. 533 by the "
        "text on the points: transcribed together (scripts/corpus/transcribed/canton-10-javni-poziv-udruge-5-15-obrazac.txt). That text sets "
        "thresholds the articles do not have: under 10 points in section 1 or under 18 in section 2 the project is excluded; only those "
        "over 50 points are considered.",
        "Printed as published: the item 'l)' of čl. 3 is set as '1)'; čl. 12 has two items 'd)' and the points of each item start again at 1; čl. 7 "
        "'ne upućuje se'; 'uvijete' (čl. 10, 12); 'P-l' for the form that is titled 'P1' (čl. 13, 17). Čl. 12 st. 1 repeats čl. 11 st. 1 on who appoints the "
        "commission.",
        CHECK.format(found="none amends it"),
    ],
}
