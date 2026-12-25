"""The meta.json notes of the acts scripts/corpus/office_work_rulebooks.py ingests (MH-1355)."""
FBIH_NOTES = [
    "Bylaw of the Federal Minister of Justice under čl. 153 of the Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine "
    "(35/05), Broj 01/03-49-1137/19 of 8. 4. 2019; in force on the eighth day after publication, applied from 1. 1. 2020 (čl. 100). It "
    "replaced the rulebook of the same title 73/19 (čl. 99), whose text was not found and is not in the corpus.",
    "Amendment check: act lists of Službene novine FBiH 2019–2026 (gazette_toc.py, 24. 12. 2026): 73/19, 96/19 and 91/23 only; issues "
    "2019/059, 061, 2022/004, 005 not conclusive.",
    "No consolidated text: the base is 96/19, and the Pravilnik o izmjenama i dopunama 91/23 (Broj 01-02-2-3194/23 of 16. 11. 2023, in "
    "force on the eighth day after publication, its čl. 13) was applied by scripts/corpus/amend.py from scripts/corpus/amendments/; every "
    "inserted text was found in the amending act, edits marked 'unquoted' join the quoted words to the text or carry out a renumbering.",
    "Source: the Bosnian copies of both acts on the site of the Federal Police Administration (fup.gov.ba), headed 'Službene novine "
    "Federacije BiH, broj 96/19' and '… broj 91/23', text layer; not the gazette pages, which need a subscription. The Croatian copy of "
    "96/19 (szzhnz-k.ba, 'Pravilnik o uredskom poslovanju') has the same articles and the same classification codes 01 to 45 (čl. 9).",
    "91/23 as applied: čl. 1 speaks of 'stav (1)' of čl. 2, which printed one paragraph without a number: the number was added. Čl. 4 "
    "replaces 'član 6.' in čl. 11 st. (4), which prints 'iz člana 6.': the case form is that of the text. Čl. 12 leaves the verb of čl. 97 "
    "st. (2) as 'vrši se u skladu …'. Čl. 6 adds its sentence at the end of čl. 20 st. (2).",
    "Kept as published: 'hronološkom redosljedu', 'dostavljuju', 'organizacionoj jednici', 'invensticijskih', 'tijela za', the unlettered "
    "first item of čl. 51 st. (4), 'u aktu … (npr. 03/12.05/18)', 'Document Managment System', and compounds written together "
    "('geodetskokartografske', 'stručnomedicinskog'). 'zdravstvene u stanove' (čl. 9) is read as 'ustanove'. The second sentence block of "
    "čl. 19 st. (1) and of čl. 14 st. (1) has no number and stays in its paragraph.",
    "The forms (obrasci 1 to 18, čl. 92 st. (5)) are entries 'Obrazac broj N' after the articles (MH-1739), read on renderings of pp. 36–66 of "
    "the 96/19 copy, which are images; 91/23 changes none. Table rows are joined by ' | ', '___' is a blank to fill in, empty rows are "
    "left out. The marks ('Format A-4') name no orientation. How each page is drawn (scripts/corpus/transcribed/fbih-pravilnik-o-"
    "kancelarijskom-poslovanju-96-19-obrasci.txt): vertically 7, 14, 15 and the second page of 13, horizontally the others. Form 15 has no "
    "mark. Kept as printed: 'odre|ene' (form 2), 'utvrđenim u člana 9.' and '\"VL\"vlastiti' (5), 'štembilja' (16), the unclosed bracket of "
    "form 4 item 5, 'obrazac broj 18'.",
]
ZZH_NOTES = [
    "Bylaw of the canton's Minister of Justice and Administration under čl. 131 st. (4) of the Zakon o organizaciji tijela uprave u Županiji "
    "Zapadnohercegovačkoj (9/06, 6/20), Broj: 03-04-02-967-5/20 of 31. 12. 2020; Narodne novine ŽZH 1/21 pp. 9–30, item 20; in force on "
    "the thirtieth day after publication (čl. 109). On that day the Uredba o uredskom poslovanju (11/09, 1/20) and the Naputak (14/09, "
    "6/14) ceased to apply (čl. 108, under čl. 28 st. (2) of 6/20).",
    "Source: the gazette pages posted by that Ministry (mpiuzzh.gov.ba, 'Pravilnici'), whose letters are drawn as filled outlines: read "
    "glyph by glyph (scripts/corpus/transcribed/canton-zapadnohercegovacki-pravilnik-o-sadrzaju-i-nacinu-obavljanja-uredskog-poslovanja-"
    "1-21.txt says how), every word compared with the words of the corpus and passages checked on renderings.",
    "Kept as published: 'UREDSKON POSLOVANJU' (POGLAVLJE II), 'uredskog poslovanje' (čl. 1), two items 'e)' in čl. 24 st. (1) (05 and 06), "
    "two paragraphs '(3)' in čl. 39 and two '(5)' in čl. 51, 'U cilju raspoređivanje' (čl. 46), 'njegovograda' (čl. 102), "
    "'sačinjavazapisnik' and 'članka102' (čl. 104). The last paragraph of čl. 25 has no number.",
    "Amendment check: the Ministry's list of rulebooks (24. 12. 2026) gives the act with 1/21 only; the gazette's own archive needs a "
    "login and was not read.",
    "The forms (obrasci 1 to 16, čl. 100) are entries 'Obrazac broj N' after the articles (MH-1739), read on renderings of the gazette pp. "
    "31–59. Table rows are joined by ' | ', '___' is a blank to fill in, empty rows are left out. The marks ('Format A-4') name no "
    "orientation. How each page is drawn (scripts/corpus/transcribed/, '…-1-21-obrasci.txt'): vertically the second pages of 5 and 13, "
    "horizontally the others. Kept as printed: 'podnseka', 'pravilnika..' and 'u sljedeću slobodnu novne brojeve' (form 3), 'podnistelja' "
    "(4), 'upisuju se nadnevak' (5), 'Tijelo jed.' for the unit in column 5 (1), the unclosed quotation mark of form 1 item 1; forms 3 and 4 call the journal 'urudžbeni zapisnik'.",
]
