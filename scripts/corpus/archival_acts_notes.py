"""The notes of the acts archival_acts.py builds (MH-2107, MH-2111). Python 3 standard library only."""

KS_URL = ("https://web.archive.org/web/20220724175042id_/https://propisi.ks.gov.ba/sites/propisi.ks.gov.ba/files/"
          "zakon_o_arhivskoj_djelatnosti_50-16.pdf")
FBIH_LISTS = ("Amendment check: the act lists of Službene novine FBiH 1996-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih "
              "--match ARHIV, read 2026-12-25) {}. Issues 2012/072, 2018/090, 2019/059, 061, 2022/004, 005 were not conclusive. A change made by an act of "
              "another title was not searched.")
POSITION = "Paragraphs are not numbered and are cited by position ('stava 2. ovog člana'); list items are printed '1.'."
DEGREES = ("{}: the file prints the temperature as '100 - 15o C', the degree signs lost from their raised position. Restored to '10° - 15° C'; the Croatian "
           "text of decree 22/03, which has the same provision, prints '10o - 15oC'.")
COPY = ("Text: the Archive of the Federation's own file (arhivfbih.gov.ba, Internet Archive's copy; the site no longer serves it), "
        "a copy, not a gazette page.")

LEGAL_PERSONS = [
    "Decree of the Government of the Federation of BiH under the Zakon o arhivskoj građi FBiH (45/02).",
    COPY + " It has no preamble, no gazette number and no forms: the forms čl. 10, 25 and 27 call its integral part (obrazac 1 to 3) are missing. "
    "Issue and date are those of the act list of 12/03, which titles the decree '… U PRAVNIM OSOBAMA …' (Croatian edition).",
    "Capital 'Č' printed for 'č' in 15 places ('naČin', 'Čuvanja', 'Čini', 'Čijem') put right.",
    DEGREES.format("čl. 32 st. 2"),
    "Kept as printed, wrong cross-references: čl. 22 'u skladu sa članom 5.' (registry units are formed under čl. 21; decree 22/03 čl. 21 cites its "
    "own čl. 20), čl. 25 'iz stava 1. ovog člana' (the article has one paragraph; 22/03 čl. 24 cites čl. 20), čl. 35 st. 3 'iz stava 1. ove uredbe', "
    "čl. 37 st. 3 'čl. 37. i 38.' (22/03 čl. 35 cites the three articles after it). The gazette page, which would settle them, needs a subscription.",
    FBIH_LISTS.format("name no act amending or repealing this decree"),
    POSITION,
]

ADMINISTRATION = [
    "Decree of the Government of the Federation of BiH under čl. 13, čl. 16 st. 2 and čl. 20 of the Zakon o arhivskoj građi FBiH (45/02).",
    COPY + " The forms (obrazac 1 to 3, čl. 9, 24, 26) are missing.",
    "Compared with the Croatian text on the courts' portal (portalfo1.pravosudje.ba, file 97054, headed 'Službene novine Federacije BiH, broj 22/03', with the "
    "three forms): the same 41 articles, and the same numbers and cross-references in each.",
    DEGREES.format("čl. 31 st. 2"),
    "A line broken inside čl. 12 st. 2 ('1941 do / 1945.') joined; the chapter number 'V III' read as 'VIII'.",
    "Kept as printed: čl. 21 'formirane u skladu člana 20.', čl. 3 st. 2 'u skladu ovoj uredbi'.",
    FBIH_LISTS.format("name no act amending or repealing this decree"),
    POSITION,
]

EXAM = [
    "Decree of the Government of the Federation of BiH, V. broj 724/2020 of 5. 6. 2020. It repeals the decree on the same exam of 12/03, 41/09 and 91/14 "
    "(čl. 33); that is another act of issue 12/03 than the decree on archival work in legal persons.",
    COPY + " The forms (obrazac 1 to 3, čl. 32) are missing.",
    "Machine-reading errors put right, each against the sense and the file of the decree it replaced: 'Član l.' (čl. 1), 'Član4.', 'ispila' (ispita, "
    "čl. 12), 'sricanja' (sticanja, čl. 2), 'prograrn' (program, čl. 31), 'l vrste' (I vrste, čl. 22); a line broken inside čl. 31 st. 2 joined.",
    "čl. 2: the file runs 'Pod drugim institucijama …' on from the second paragraph. It is given as st. 3, because čl. 19 cites the persons who pay for "
    "themselves as 'stava (4) člana 2.', which fits only then. In čl. 3, 4, 7, 25 and 31 too several sentences stand in one paragraph; they are left so, and "
    "the gazette may divide them.",
    "Kept as printed: the preamble cites the Law as 'broj 91/14' (the Law is 45/02; 91/14 is the earlier decree on the exam); čl. 1 'sticanja stručnih znanja' "
    "(the title has 'zvanja'); čl. 26 st. 6 'rješenja iz stava (4)' (the decision is in st. 5); čl. 27 'zajedno više stručno zvanje' (za jedno); "
    "čl. 31 st. 2 'člana 31. stav (1)', a reference to itself.",
    FBIH_LISTS.format("name no act amending or repealing this decree after 37/20"),
    POSITION.replace("'stava 2. ovog člana'", "'stava (2) ovog člana'"),
]

SARAJEVO = [
    "Law of the Assembly of Kanton Sarajevo, Broj 01-02-34431/16 of 5. 12. 2016. It ended the application of the Zakon o arhivskoj djelatnosti 2/00 and 3/05 (čl. 57).",
    "Text: the text layer of the gazette's issue 50/16 on the canton's register of regulations (propisi.ks.gov.ba, Internet Archive's copy; the site no longer "
    "serves the file). The old YU font is decoded and the running headers are left out. The same pages, machine-read, are at spomenici-sa.ba.",
    "Lines the gazette's page and column breaks split are joined (čl. 2 j) and m), 14, 28, 32, 43, 50); the chapter title 'I-OPĆEODREDBE' is spaced.",
    "Kept as printed: 'ovjerene prepiše' (čl. 42 st. 1 k)), 'osposobljavnje' (n)), 'donose' (čl. 45 st. 1 h)). čl. 2 g) and čl. 31 st. 4 each go on in a "
    "second, unnumbered paragraph.",
    "Amendment check: the act lists of Službene novine Kantona Sarajevo 2016-2026 on sluzbenilist.ba (gazette_toc.py --gazette ks --match ARHIV, read 2026-12-25) name "
    "no act amending or repealing this law. Issues 2019/008 and 2021/003 were not conclusive. A change made by an act of another title was not searched.",
    "Bylaws named by the lists, not ingested: the Government's decree on services and prices and five rulebooks of the Ministry of Culture and Sport, all 40/18.",
]

SREDNJA_BOSNA = [
    "Law of the Assembly of the Srednjobosanski kanton, Broj 01-02-362/01 of 12. 7. 2001, item 130 of issue 10/01, pp. 432-440; in force on the eighth day after publication (čl. 47).",
    "Text: a scan of the gazette's pages on the old site of the Federal Ministry of Culture and Sports, with no text layer. The Bosnian column was transcribed by hand "
    "(scripts/corpus/transcribed/sbk-zakon-o-arhivskoj-gradji-10-01.txt); the Croatian column was read where the Bosnian is doubtful.",
    "Kept as printed: 'duge mjere' (čl. 15), 'propis u načinu' (čl. 19), no full stop after čl. 21 st. 2, '10.000.00' (čl. 43). čl. 9 gives private holders their material "
    "'ukoliko je nastala u obavljanju javnih ovlaštenja'; the sense asks for 'nije nastala', and the Croatian column has the same. čl. 42 t. 3 cites 'član 12 tačka 2', "
    "though čl. 12 has no points; the Croatian column does too.",
    "Amendments were not searched: no act list of the canton's gazette covers 2001 to 2012, and the issues posted (2013 on) were not read for this. "
    "The Federal Ministry's page of the canton's laws names no amending law.",
    "The law names no form of organisation for the Kantonalni arhiv: ch. III (čl. 31 to 40) lists its tasks and its staff ('direktor', 'službenici'), and no article founds it.",
    "Paragraphs are not numbered and are cited by position ('stava 1 ovoga člana'); list items are printed '1.'.",
]

SCAN = ("Text: a scan of the gazette's pages on the old site of the Federal Ministry of Culture and Sports, with no text layer, transcribed by hand "
        "(scripts/corpus/transcribed/{}).")

GORAZDE = [
    "Law of the Assembly of the Bosansko-podrinjski kanton Goražde, Broj 01-02-705/03 of 26. 12. 2003, item 417 of issue 11/03, pp. 399-406; in force on the "
    "eighth day after publication (čl. 46).",
    SCAN.format("canton-bosansko-podrinjski-zakon-o-arhivskoj-gradji-11-03.txt"),
    "Kept as printed: 'njene odabere' (čl. 10 t. 1), 'svaraoca' (čl. 7), 'smo na osnovu' (čl. 11), 'Svaraoci' and 'od dna prijema' (čl. 26), 'da privati ponudu' and "
    "'Arhiva Kanona' (čl. 27), 'regisraturna' (čl. 28), 'za arhivsku djelatnosti', 'zakorišćenje', 'obrazovnje, usavršavnje' and 'prvnih' (čl. 31), 'stručni "
    "arhivističkim ispit' (čl. 36), 'Stučna zvanja' (čl. 38), 'arhivkse' (čl. 39), 'nevrati' and 'arhivske iz registraturne građe' (čl. 42).",
    "Amendment check: the canton's gazette 2005 to 15/26 and the yearly volumes 1997 to 2004 (read 2026-12-25) show no act amending or repealing this law. Not "
    "conclusive: the 2004 volume holds only part of its issues, some issues of 2005 have no readable text, and most of 4/16 and 7/16 is scanned.",
    "The law names no form of organisation for the Arhiv Kantona: ch. III (čl. 31 to 40) lists its tasks and its staff ('direktor', 'službenici'), and no article founds it.",
    "Paragraphs are not numbered and are cited by position; list items are printed '1.'.",
]

USK_10_03 = """U članu 44. Zakona o arhivskoj djelatnosti ("Službeni glasnik Unsko-sanskog kantona" br. 6/99) riječ "pet" zamjenjuje s riječju "tri", a u stavu 3. riječ
"dva" zamjenjuje s riječju "jednog" i riječ "biraju" treba da stoji "imenuje".
U članu 46. stav 2. mijenja se i glasi: "Arhivski ispit se polaže pred komisijom koju imenuje ministar Kantonalnog ministarstva obrazovanja, nauke, kulture i
sporta Unsko-sanskog kantona"."""

UNA_SANA = [
    "Law of the Assembly of the Unsko-sanski kanton, Broj 01-1-50/99 of 24. 5. 1999, item 158 of issue 6/99 of 10. 8. 1999, pp. 245-251; in force on the day of publication (čl. 51).",
    SCAN.format("canton-unsko-sanski-zakon-o-arhivskoj-djelatnosti-6-99.txt"),
    "Amending law 10/03 of 15. 9. 2003 (item 829, Broj 01-1-78/03 of 31. 7. 2003; in force on the eighth day after publication), from the issue's text layer, whose old "
    "font loses 'š' and 'ž'; the inserted words are transcribed in the recipe. Its word changes are applied to the letter, so čl. 44 reads 'ima tri članova' and "
    "'Jednog člana upravnog odbora imenuje se'.",
    "Not inserted, because 10/03 čl. 3 is a provision of its own: 'Ispit iz prethodnog člana se polaže prema programu kojeg donosi ministar Kantonalnog ministarstva "
    "obrazovanja, nauke, kulture i sporta Unsko-sanskog kantona.'",
    "Kept as printed: 'popisi o arhivskoj djelatnosti' (čl. 2), 'registrature građe' (čl. 4), 'kao i propisima' (čl. 12), 'posjednik Arhiva' (čl. 14), 'ona ostala' (čl. 22), "
    "'popis predsjednika' (čl. 27), 'registaturne' (čl. 38), 'Arhiv može početi' (čl. 40); no full stop after čl. 48 st. 3.",
    "čl. 42 st. 4 has the director appoint and dismiss the management board with the Government's consent; čl. 44 st. 2 has the Government do it. Both are as printed.",
    "Amendment check: the canton's gazette to 28/26 (issue texts read 2026-12-25; 60 of 697 files are scans without text) shows no other amendment and no repeal. Acts of "
    "2026 still cite the law as '6/99 i 10/03'.",
    "Paragraphs are not numbered and are cited by position; list items are printed '1)' or with a dash.",
]

ZENICA_DOBOJ = [
    "Law of the Assembly of the Zeničko-dobojski kanton, Broj 01-02-5787/06 of 17. 3. 2006, item 118 of issue 4/06, pp. 302-308; in force on the eighth day after publication (čl. 57).",
    SCAN.format("canton-zenicko-dobojski-zakon-o-arhivskoj-gradji-4-06.txt") + " It is a fax copy with a white streak through the left column; the places it hides were read in the "
    "gazette's own scan of the issue on zdk.ba (fileId 7060). List numbers and dashes printed without a space after them are spaced.",
    "Kept as printed: 'bezbijednom' (čl. 14), 'Hecegovine' (čl. 38 t. 18), 'evidencije o arhivi' and 'upustva' (čl. 41), 'arhivskom poslovima' (čl. 43), 'te predaje osnivaču "
    "Kantona' (čl. 46), '500, 00' (čl. 51), 'kaznit će fizičko lice' (čl. 53, 54). čl. 51 t. 4 cites čl. 36, though the conditions for starting work are in čl. 37.",
    "Amendment check: the canton's gazette 2012 to 29/26 and its yearly registers 2007 to 2025 (read 2026-12-25) show no act amending or repealing this law; 8/22 and 5/25 still "
    "cite it as '4/06'. Not checked: the rest of 2006 after 4/06, except 10/06 (scans, no register).",
    "Paragraphs are not numbered and are cited by position; list items are printed '1.', 'a.' or with a dash.",
]
