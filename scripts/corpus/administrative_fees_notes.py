"""Sources, text fixes and meta.json notes of administrative_fees.py (MH-1395)."""
REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
PUFBIH = "https://pufbih.ba/v1/public/upload/zakoni/"

FBIH_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 6/98 (9. 3. 1998), in force on the eighth day after "
    "publication (čl. 22: 17. 3. 1998). Amended by 8/00 (15. 3. 2000; in force 23. 3. 2000), 45/10 (29. 7. 2010), 43/13 (5. 6. 2013) and 98/17 (20. 12. 2017). The later "
    "laws name it 'Zakon o federalnim upravnim taksama i Tarifi federalnih upravnih taksi' (45/10: '… administrativnim taksama …'): "
    "the same law, its Bosnian title.",
    "Not an official consolidated text: 8/00 čl. 1 and 2 and 43/13 čl. 1 to 10 are applied here (amend.py). 45/10, 98/17 and the rest of "
    "8/00 and 43/13 change the tariff only.",
    "The tariff (Tar. br. 1 to 57), a part of the law by čl. 1, is not ingested. Of use for the articles: Tar. br. 1 sets 5 KM on requests "
    "and other submissions with no fee of their own, Tar. br. 3 15 KM on an appeal against a decision, Tar. br. 6 5 KM on a reminder "
    "to pay, as the Tax Administration's consolidation prints them.",
    "Text of 6/98: the PDF of the Tax Administration of FBiH (pufbih.ba, 'Z10 - Takse'), retyped, not a gazette page. The Government's "
    "register has the same words without diacritics (compared), but for the range in čl. 7 (next note). 8/00 is read from the register "
    "too, whose page has no diacritics: they are set here as in the Tax Administration's consolidation. 43/13 from the register's "
    "Bosnian page.",
    "Čl. 7, 'tar. br. 1-6': so only the Tax Administration's PDF of 6/98. Both register pages (Bosnian, Croatian) and the Tax Administration's "
    "consolidation print 'tar. br. 16'. Read as 1-6: the sentence is on the 'opće pristojbe', which are Tar. br. 1 to 6 (chapter 1 of the "
    "tariff), while 16 is on contracts of foreign trade, and the register's page drops other hyphens too ('poklon paketa', 'IIIOSLOBADJANJE'). "
    "The gazette page was not read: check it before a finding rests on this range.",
    "How the amendments were read. 43/13 čl. 5 changes 'tačka 9.' of čl. 7 at the words 'izbjeglice' and 'lica', which stand in item 10 since "
    "8/00 (item 9 is on demobilised soldiers): applied to item 10, as the consolidation does. 43/13 čl. 6 writes the new items 5 and 9 of "
    "čl. 8 with a small first letter and a full stop; kept so. The paragraphs 43/13 adds are quoted without their numbers: the numbers "
    "are set here (čl. 2, 4, 5, 10). 43/13 calls the paragraphs of čl. 4 'tačke'.",
    "The Tax Administration's consolidation ('Prečišćena neslužbena verzija teksta', 6/98 to 98/17) was compared with this text (--compare): "
    "beside the range in čl. 7, the differences are of spelling and labels. 'za pet godine' (čl. 12 st. 1) is what 43/13 čl. 8 gives, which "
    "replaces only the word 'dvije'. 'boračkoinvalidske' and 'matarijalnog' (čl. 8) are as in the copies.",
    "Paragraphs are numbered '1.', '2.', … and cited as 'stav'; the numbered lines of čl. 7 and 8 are items ('tačka').",
    "Mixed terms, as published: 'pristojba' and 'taksa' for the same fee, 'osoba' and 'lice'.",
    "Amendment check: the act lists of Službene novine FBiH 1996 to 2026 on sluzbenilist.ba (gazette_toc.py, read 2026-12-24) and the "
    "Tax Administration's list give 6/98, 8/00, 45/10, 43/13 (5. 6. 2013) and 98/17 (20. 12. 2017), no other law. Six issues have no readable "
    "act list: 72/12, 90/18, 59/19, 61/19, 4/22 and 5/22. 108/12 is an amendment of the state law on administrative fees.",
]

ZZH_NOTES = [
    "Law of the Assembly of Županija Zapadnohercegovačka (41st session, 16. 4. 2014, Broj: 01-02-1-XLI-443/14), Narodne novine Županije "
    "Zapadnohercegovačke 8/14 of 16. 4. 2014, item 85, pp. 606-620; in force on the eighth day after publication (čl. 24: 24. 4. 2014). "
    "Amended by 25/19 of 25. 10. 2019 (item 442, pp. 758-760; in force 2. 11. 2019), 29/21 of 13. 12. 2021 (item 525, pp. 1581-1583; in "
    "force 21. 12. 2021) and 23/25 of 21. 10. 2025 (item 665, pp. 1972-1973; in force 29. 10. 2025).",
    "Not an official consolidated text: 25/19 čl. 1 and 2 and 23/25 čl. 1 to 4 are applied here (amend.py). 29/21 and the rest of 25/19 and "
    "23/25 change the tariff only.",
    "The tariff (Tarifni broj 1 to 52), a part of the law by čl. 2 st. (2), is not ingested. Of use for the articles: Tarifni broj 1 sets "
    "3,00 KM on requests and other submissions with no fee of their own, 3 5,00 KM on an appeal against a decision, 6 5,00 KM on a "
    "reminder to pay (8/14, p. 609; no later law changes these three).",
    "Text: one file of the Ministry of Justice and Administration with the gazette pages of all four laws, a scan with recognised text. "
    "The pages with articles of the law and with the edits to them (606 to 609, 758, 1972, 1973) were rendered and read; the "
    "misread words are set to the page (scripts/corpus/administrative_fees_notes.py).",
    "How the amendments were read: 25/19 čl. 2 prints the new čl. 19 without a title; the title '(Nadzor)' is kept. 23/25 čl. 3 "
    "deletes the number '(1)' of the only paragraph of čl. 10. The new item c) of čl. 9 st. (1) has no semicolon at its end, as printed.",
    "References 23/25 left behind, as printed: čl. 20 st. (1) b) punishes a missing statement of the paid fee and cites 'članak 12. stavak "
    "(4)', which since 23/25 is on electronic payment (the duty is now st. (5)). Its item c) cites st. (6) for the proof of payment in "
    "the file, which was st. (5) in 8/14 and is st. (6) since 23/25.",
    "Provisions of the amending laws that change no text, kept out of the articles: 25/19 čl. 17, 29/21 čl. 8 and 23/25 čl. 10 (a fee whose "
    "obligation arose before the amending law is charged as set at that time); 29/21 čl. 7 (ends two decisions on driving schools, 14/07).",
    "Amendment check (2026-12-24): the Ministry's list of laws (mpiuzzh.gov.ba/Zakoni.aspx) gives 8/14, 25/19, 29/21 and 23/25. The "
    "gazette's own lists need a login and were not read.",
]

# What the recognition misreads in pp. 606-609, set to the page
ZZH_FIXES = [
    ("za podneske, - u trenutku", "za podneske – u trenutku"),
    ("m irovinskog", "mirovinskog"),
    ("\n1) spise i radnje u postupku za ostvarivanje", "\nl) spise i radnje u postupku za ostvarivanje"),
    ("(2) Bilježi se", "(2) Biljezi se"),
    ("do 500.00 KM", "do 500,00 KM"),
    ("do 1.500.00 KM", "do 1.500,00 KM"),
    ("koj a j e oslobođena od plaćanj a pristoj be", "koja je oslobođena od plaćanja pristojbe"),
    ("važili Zakon", "važiti Zakon"),
    ("„N arodnim novinam a Županije", "„Narodnim novinama Županije"),
]

ACTS = {
    "fbih": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-federalnim-upravnim-pristojbama-i-tarifi-federalnih-upravnih-pristojbi",
        "title": "Zakon o federalnim upravnim pristojbama i Tarifi federalnih upravnih pristojbi",
        "gazette": "Službene novine Federacije BiH 6/98, 8/00, 45/10, 43/13, 98/17",
        "published": {"issue": "6/98", "date": "1998-03-09",
                      "source": "act list of Službene novine FBiH 6/98 on sluzbenilist.ba (gazette_toc.py, MH-1395)"},
        "paragraphs_by_position": True,
        "files": {
            "6-98.pdf": ("https://www.pufbih.ba/v1/public/upload/zakoni/b0009-zakon-o-fed.upr_.tak_i-tarifi-fed.upr_taksa_06_98.pdf",
                         "f456c13c961a1cc6a529292441c11c96497b806a31d95b8beeeccb735bd26965"),
            "6-98-register.htm": (REGISTER + "1998/zakoni/9%20zakon%20b%20o%20fed%20upravnim%20postrojbama%20i%20tarifi.htm",
                                  "8134dd230198e727d85511902125d723bc097fae161ca656ddea2e053a863996"),
            "8-00-register.htm": (REGISTER + "2000/zakoni/6%20b%20o%20izmjen%20i%20dop%20zak%20fed%20uprav%20pris%20i%20tar.htm",
                                  "8d787fbeebc46fa33e3cd92565e174096523fb80075d0b09b00c79078b982111"),
            "43-13-register.html": (REGISTER + "2013/zakoni/12bos.html",
                                    "24ec4137bd637387e417d0d71b19c673059b04ee2cd88e144c14e8f0e9dd3e07"),
            "consolidation.pdf": (PUFBIH + "d061a-zakon-o-federalnim-upravnim-pristojbama-i-tarifi-federalnih-upravnih-pristojbi-"
                                  "precisceni-tekst.pdf", "fdee8dab5586524841911d01547c44bd514cc56600dbfd11c8347a703c842b7f"),
        },
        "base": "6-98.pdf", "base_articles": 22,
        "first": "I - OPĆE ODREDBE", "last": "Predsjedavajući Doma naroda",
        "fixes": [("siromaš nom", "siromašnom"), ("poklon- paketa", "poklon-paketa")],
        "amending": {"8/00": ("8-00-register.htm", (0, None)), "43/13": ("43-13-register.html", (0, None))},
        "read_on_page": ("4", "5", "2", "3"),      # the numbers of the paragraphs 43/13 quotes without them
        "witnesses": {"6-98-register.htm": True, "consolidation.pdf": False},
        "notes": FBIH_NOTES,
    },
    "zzh": {
        "jurisdiction": "canton-zapadnohercegovacki",
        "slug": "zakon-o-upravnim-pristojbama-s-tarifom-upravnih-pristojbi-zupanije-zapadnohercegovacke",
        "title": "Zakon o upravnim pristojbama s Tarifom upravnih pristojbi Županije Zapadnohercegovačke",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 8/14, 25/19, 29/21, 23/25",
        "published": {"issue": "8/14", "date": "2014-04-16",
                      "source": "the masthead of the gazette page ('STRANICA 606 - BROJ 8 … SRIJEDA 16. TRAVNJA 2014.')"},
        "files": {
            "8-14-25-19-29-21-23-25.pdf": ("https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/zakon-upr.prist.-8-14_25-19_29-21_23-25.pdf",
                                           "1b4f241c727167a4938a2baeb829dacd4e89b58c792e30533306b3cb381e5b2c"),
        },
        "base": "8-14-25-19-29-21-23-25.pdf", "base_articles": 24,
        "first": "POGLAVLJE I.", "last": "Bosna i Hercegovina",
        "fixes": ZZH_FIXES,
        "amending": {"25/19": ("8-14-25-19-29-21-23-25.pdf", (683, 725)),
                     "23/25": ("8-14-25-19-29-21-23-25.pdf", (1178, None))},
        "read_on_page": (),
        "notes": ZZH_NOTES,
    },
}
