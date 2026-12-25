"""Notes on the FBiH laws on bills of exchange and cheques (fbih_bills_cheques.py, MH-1964)."""
DIACRITICS = (
    "The page prints no letter with a diacritic ('Clan', 'placanje', 'odredjeno'). They were restored here word by word with a fixed table "
    "(scripts/corpus/fbih_bills_cheques_words.json: the spelling most used in the corpus, words the corpus does not have by hand; 'sadrzi "
    "potpise' in Zakon o mjenici čl. 108 st. 2 by its sense); every other letter is the page's. So č, ć, š, ž and đ are the project's reading, "
    "not the source's; a quotation that turns on one of them needs the gazette page.")
SOURCE = ("Text: the Government of FBiH's old page of laws of 2000, Bosnian version, as the Wayback Machine kept it (the live site answers scripts "
          "with a browser check), not the gazette page. Names under the act (Predsjedatelj Doma naroda, Predsjedatelj Zastupničkog doma) are left out.")
LISTS = ("Act lists of Službene novine FBiH 1996 to 100/26 (sluzbenilist.ba, read 2026-12-25): no other amending or repealing act; the lists of 2012/072, "
         "2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 could not be read.")
BILL_NOTES = [
    "Zakon o mjenici, Službene novine Federacije BiH 32/00 (30. 8. 2000), in force on the eighth day after publication (čl. 112); it ended the application in "
    "the Federation of the Zakon o mjenici, Službeni list RBiH 2/92 (čl. 111 st. 1).",
    SOURCE, DIACRITICS,
    "Amended by 28/03 (26. 6. 2003, in force the day after publication), the Government's page of 2003: one new article, 111a ('111.a'). " + LISTS,
    "Checked against the Government's Croatian page of the same law (source_urls): the same articles and numbers except these: čl. 83 cites čl. 55 (Croatian 53), "
    "čl. 108 st. 3 cites čl. 31. do 33. (Croatian 31 to 35), and the Croatian page numbers the last paragraph of čl. 45 (6).",
    "As the page prints it: čl. 14 has st. 1 and st. 3 and no st. 2; čl. 45 has two paragraphs numbered (5), so the sixth paragraph is 'st. 5' too; čl. 52 has "
    "one paragraph, numbered (1). Misprints kept, among them 'Transirana mjenica' (čl. 2), 'izdvanja' (čl. 24), 'utanoviti' (čl. 26), 'opsanost' (čl. 43), "
    "'transanta' (čl. 46), 'indonsant' (čl. 47), 'Intervenijet' (čl. 56), 'potest' (čl. 72), 'trigodine' (čl. 80), 'nastale mjenice' for 'nestale' (čl. 87 st. 2), "
    "'potrazivana' (čl. 88), 'svhu' (čl. 89), 'oredjeno' (čl. 109), '30 od dana' (čl. 111 st. 3).",
]
CHEQUE_NOTES = [
    "Zakon o čeku, Službene novine Federacije BiH 32/00 (30. 8. 2000), in force on the eighth day after publication (čl. 33); it repealed the Zakon o čeku, "
    "Službeni list RBiH 2/92 (čl. 32 st. 1). Čl. 26 applies named articles of the Zakon o mjenici to the cheque.",
    SOURCE, DIACRITICS,
    "Amended by 77/15 (7. 10. 2015, in force the day after publication), the Parliament's text as adopted: new fines in čl. 28 and 30, čl. 29 deleted. The "
    "amending act cites the old fines as '1.000,00', the page prints '1.000 KM'; the new ones are set as the amending act writes them. " + LISTS,
    "Checked against the Government's Croatian page of the same law (the same articles and numbers) and, word by word, against a law office's copy with diacritics "
    "(used only for comparison).",
    "Misprints of the page kept, among them 'postrazivanja' (čl. 3), 'obavaljanje' (čl. 15), 'dukcije' and 'podnosoenja' (čl. 25), 'tasant' (čl. 26 tač. 9). In čl. 6 st. 2 "
    "the page says 'trasantovog imena' where that copy has 'trasatovog': kept as the page has it.",
]
