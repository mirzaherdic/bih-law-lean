"""Notes for the meta.json files that hbz_education_bylaws.py writes (MH-3196)."""

GAZETTE = "Narodne novine Hercegbosanske županije "
CHECK = ("Amendment check (2027-01-01, MH-3196): the text layers of the free issues of the gazette archive (vladahbz.com, 'Narodne "
         "novine'), 2001 to 2025, were searched for acts that name this one; {found} Not searched, for want of a text layer: 3/10 and "
         "8/10 (scans), parts of 7/14, 1/18, 3/20, 6/20 and 9/25. Not available: 7/09 (the archive's file holds 8/09), 10/21 and 11/21 "
         "(not on the archive's page) and the issues of 2026 (subscription).")
NONE = "none amends, corrects or annuls it."
REPEAL = (" It repeals the Pravilnik o srednjoškolskom obrazovanju odraslih 5/05, which the Zakon o obrazovanju odraslih 1/17 čl. 41 "
          "had already repealed.")
ADULT = "issued by the ministry on 30. 12. 2021, Broj {broj}; in force on the day it was adopted, before publication ({art})."
POSITION = "The rulebook numbers no paragraph, or not all: a paragraph without a printed number is counted by position."
PRINTED = "Printed as in the gazette (not corrected): "

NOTES = {
    "pravilnik-o-standardima-i-normativima-za-organizatore-obrazovanja-odraslih": [
        GAZETTE + "3/22 (28 February 2022, from p. 284), " + ADULT.format(broj="06-01-02-3156/21", art="čl. 35") + " Made under čl. 9 "
        "st. 2 of the Zakon o obrazovanju odraslih 1/17." + REPEAL,
        CHECK.format(found=NONE), POSITION,
        PRINTED + "'prozrači vanje', 'prostome', 'dmgo', 'pošlo vodni', 'klasifikacij i/', 'tri pita', 'IVA/ razred', 'standardni "
        "izvođenja', 'gimnazijskog programa', '2, 5 m2'. The ligature 'fi', which the text layer gives as 'i', is restored."],
    "pravilnik-o-evidencijama-u-obrazovanju-odraslih": [
        GAZETTE + "3/22 (28 February 2022, item 100, from p. 290), " + ADULT.format(broj="06-01-02-1982/21", art="čl. 27") + " Made "
        "under čl. 29 st. 2 of the Zakon o obrazovanju odraslih 1/17." + REPEAL,
        CHECK.format(found=NONE),
        PRINTED + "'intemetu', 'izdavanj a j avne i sprave', item '1)' where l) is meant, čl. 11 begins with '2)', čl. 17 has item 'i)' "
        "where f) is meant and a second (4), 'stava 1. ovog člana'. The ligature 'fi', which the text layer gives as 'i', is restored."],
    "pravilnik-o-trajanju-izvodjenja-programa-za-obrazovanje-odraslih": [
        GAZETTE + "3/22 (28 February 2022, item 101, from p. 295), " + ADULT.format(broj="06-01-02-3157/21", art="čl. 9") + REPEAL,
        "Corrected in 4/22 (29 April 2022, item 146, p. 345; 21. 3. 2022): the correction changes only the preamble, which names the "
        "legal basis ('članak 22. stavak 8.' becomes 'članak 23. stavak 6.' of the Zakon o obrazovanju odraslih); no article changes.",
        CHECK.format(found="the correction in 4/22 is the only one."), POSITION],
    "pravilnik-o-nazivu-sadrzaju-i-obliku-javnih-isprava-iz-podrucja-obrazovanja-odraslih": [
        GAZETTE + "3/22 (28 February 2022, item 102, from p. 296), " + ADULT.format(broj="06-01-02-1984/21", art="čl. 20") + " Made "
        "under čl. 22 st. 8 of the Zakon o obrazovanju odraslih 1/17." + REPEAL,
        "To be read with the Pravilnik o sadržaju i postupku izdavanja javnih isprava u obrazovanju odraslih 4/22, which regulates the "
        "same documents and does not repeal this one: both are kept as in force.",
        CHECK.format(found=NONE),
        PRINTED + "'uvjerenj a o usavršavanj', 'djelo vodni', the language levels 'BI' and 'Cl' (B1, C1), čl. 11 numbered (3) to (5). "
        "The title of čl. 7 speaks of the matura, its text of subject exams."],
    "pravilnik-o-sadrzaju-i-postupku-izdavanja-javnih-isprava-u-obrazovanju-odraslih": [
        GAZETTE + "4/22 (29 April 2022, item 147, from p. 345), issued by the ministry on 21. 3. 2022, Broj 06-01-02-1982/21 (the number "
        "the records rulebook of 3/22 also carries); in force on the day it was adopted, before publication (čl. 17)." + REPEAL,
        "To be read with the Pravilnik o nazivu, sadržaju i obliku javnih isprava iz područja obrazovanja odraslih 3/22, which regulates "
        "the same documents and is not repealed here: both are kept as in force.",
        CHECK.format(found=NONE),
        PRINTED + "'uvj eta za polaganj e', 'voditelj a/ice', 'isparava', the language levels 'BI' and 'Cl' (B1, C1). The quotation in "
        "čl. 3 f) is not closed."],
    "pravilnik-o-postupku-akreditacije-visokoskolskih-ustanova-i-studijskih-programa": [
        GAZETTE + "2/13 (11 March 2013, item 57, from p. 90), issued by the ministry on 7. 2. 2013, Broj 06-01-02-316/13; in force on the "
        "eighth day after publication.",
        CHECK.format(found=NONE),
        PRINTED + "čl. 4 numbers its paragraphs (1), (1), (2), (1) and čl. 19 starts at (2); 'samoevaulacija', 'akerditaciji', "
        "'institucionaln,u', 'Bosni 1 Hercegovini'. A citation of a paragraph of čl. 4 is therefore ambiguous."],
    "pravilnik-o-formi-i-sadrzaju-diplome-i-dodatka-diplomi": [
        GAZETTE + "1/10 (2 February 2010, item 21, from p. 13), issued by the ministry on 25. 1. 2010, Broj 06-01-38-158/10; in force 8 "
        "days after publication (čl. 13).",
        CHECK.format(found=NONE)],
    "pravilnik-o-visini-naknade-za-troskove-postupka-nostrifikacije-i-ekvivalencije-stranih-obrazovnih-isprava": [
        GAZETTE + "5/09 (29 June 2009, item 122, p. 171), issued by the ministry on 29. 6. 2009, Broj 06-01-02-1533/09, under čl. 27 of "
        "the Zakon o nostrifikaciji i ekvivalenciji stranih obrazovnih isprava (11/06, 5/09); in force on the day it was adopted (čl. 6). "
        "Amended by 4/21 (20 May 2021, item 122, pp. 240 and 241; 2. 3. 2021), which replaces čl. 3 and is in force on the day it was "
        "adopted. No official consolidated text: 4/21 is applied here.",
        "4/21 čl. 1 reads '(1) Članak 3. mijenja se i glasi visina naknade … (2) Postupak nostrifikacija …', without quotation marks. Its "
        "st. 2 makes sense only as a rule of the amended rulebook, so both are read as the new text of čl. 3, in two paragraphs. Printed "
        "so: 'visina' with a small letter, 'te odijelu', 'Postupak nostrifikacija'. The ministry's copy of 4/21 is a scan; the text of "
        "the archive's issue was compared with it and is the same.",
        CHECK.format(found="the only one is 4/21. No act on this fee stands in 4/22; the archive keeps 4/21 in a folder named 2022/05."),
        POSITION],
    "pravilnik-o-nacinu-i-uvjetima-polaganja-strucnog-ispita-odgojitelja-i-strucnih-suradnika-u-djecjem-vrticu": [
        GAZETTE + "5/10 (18 June 2010, item 120, pp. 251 to 254), issued by the ministry on 21. 5. 2010, Broj 06-01-02-980/10, under čl. "
        "37 st. 6 of the preschool law 8/09; in force on the day it was adopted (čl. 27). It repeals the rulebook of 4/01 (čl. 26).",
        "Not in articles.jsonl: the forms SI-1 to SI-5 that čl. 23 makes part of the rulebook (from p. 255), which the ministry's copy "
        "leaves out.",
        CHECK.format(found=NONE),
        "The rulebook numbers no paragraph: paragraphs are counted by position, as the page sets them. In čl. 4 the sentence 'Vježbenikom "
        "iz stavka 1. ovog članka' begins a line that is not set in; it is read as st. 2, since it cites st. 1. In čl. 7 ('- planiranje') and čl. 14 ('- od 1. listopada') the gazette prints a "
        "second item on the line of the one before; each is an item here, as čl. 14 st. 2 ('alineja 1. i 2.') counts them.",
        PRINTED + "'kojaje' (čl. 24), 'vremenu i mjestu' without 'o' (čl. 13), čl. 22 ends without "
        "a stop. čl. 8, 13, 15 and 22 speak of the school and of teachers, as the school rulebook 2/09 does."],
    "pravilnik-o-polaganju-ispita-za-stjecanje-dopunskog-pedagosko-psiholoskog-obrazovanja": [
        GAZETTE + "5/10 (18 June 2010, item 121, p. 265), issued by the ministry on 21. 5. 2010, Broj 06-01-02-978/10; in force on the day "
        "it was adopted (čl. 7). It repeals the rulebook of 4/01 (čl. 6).",
        CHECK.format(found=NONE)],
    "pravilnik-o-polaganju-strucnog-ispita-nastavnika-i-strucnih-suradnika-u-skolama": [
        GAZETTE + "2/09 (20 February 2009, item 26, pp. 97 to 102), issued by the ministry on 5. 2. 2009, Broj 06-01-02-205/09; in force on "
        "the day it was adopted (čl. 38). It repeals the rulebook 5/05 and its amendment 3/06 (čl. 37).",
        "Not in articles.jsonl: the forms SI-1 to SI-5 that čl. 33 makes part of the rulebook (pp. 103 to 114, images). They are blank "
        "forms; SI-3 item 8 also lists what is enclosed, among it papers čl. 15 does not name (a certificate of work experience, proof of "
        "paid costs).",
        CHECK.format(found=NONE + " Collective agreements of 2017, 2020 and 2024 refer to it by name."),
        POSITION,
        PRINTED + "čl. 16 cites 'članka 16.' (itself; the conditions are in čl. 15), 'Tiskanica 81-2' (SI-2), 'SI-l', 'programIma', "
        "'snOSI', 'usmeno me', 'odgoj noj', 'izviješće'."],
}
