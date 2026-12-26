"""Sources and notes of the acts hnk_government_constitution.py ingests (MH-1326)."""
JURISDICTION = "canton-hercegovacko-neretvanski"
FMKS = "https://fmks.gov.ba/kultura/legislativa/kantoni/hnk/"
ASSEMBLY = "https://skupstina-hnz-k.ba/wp-content/uploads/2022/05/"

ACTS = {
    "government": {
        "slug": "zakon-o-vladi-hercegovacko-neretvanskog-kantona", "rank": "law",
        "title": "Zakon o Vladi Hercegovačko-neretvanskog kantona",
        "gazette": "Službene novine Hercegovačko-neretvanskog kantona 3/07, 5/09",
        "files": [("sn-hnk-3-2007.pdf", FMKS + "17.pdf", "c5e12a7cb8ff2a304b67224c486c789839458128bd020c9a4c143809b2997d55"),
                  ("sn-hnk-5-2009.pdf", FMKS + "18.pdf", "b1af1046cf1f9439c516077c31f239fa0b697a39b5d836ff2b61425c1a28d164")],
        "text": "canton-hercegovacko-neretvanski-zakon-o-vladi-3-07.txt",
        "amending": "canton-hercegovacko-neretvanski-zakon-o-dopuni-zakona-o-vladi-5-09.txt",
        "base_articles": 22,
        "published": {"issue": "3/07", "date": "2007-05-07",
                      "source": "the running header of the gazette pages ('7. maja 2007. … Broj 3 - Strana 119')"},
        "notes": [
            "3/07 of 7. 5. 2007 (item 52, pp. 119-121; Assembly, 27. 4. 2007, Broj: 02-01-III-064/07), in force on the day of "
            "publication (čl. 22). It replaced the law of 2/98 and 3/01 (čl. 21). Amended by 5/09 of 13. 7. 2009 (item 184, p. 1; "
            "Assembly, 22. 6. 2009, Broj: 02-01-XX-115/09; in force on the eighth day after publication, 21. 7. 2009), which added "
            "čl. 3 st. (4). No official consolidated text was found: 5/09 is applied here (scripts/corpus/amend.py).",
            "Source: scans of the gazette pages (Bosnian edition, no text layer) on the site of the Federal Ministry of Culture and "
            "Sport. Rendered by g4.py, transcribed by eye and read a second time against the pages. Enacting clauses and "
            "signatures left out; line-end hyphens joined.",
            "The words added by 5/09 are printed without a paragraph number ('dodaje se stav 4. koji glasi'); '(4)' was not "
            "supplied, so the paragraph is cited by its place, as 5/09 names it.",
            "Čl. 7 st. (3) says ministers have no deputies, and st. (1) gives the nomination of the prime minister to the chair of the "
            "Assembly. The canton's Constitution still speaks of deputy ministers (čl. 48, 49) and of a governor who appoints "
            "the Government (čl. 45, 49): see its notes.",
            "Amendment check (2026-12-24, MH-1326): the Assembly's yearly lists of acts 1998-2024 name no change but 5/09; its posts of "
            "2020-2026 name none; acts of the canton of 2024 and 2025 cite the law as '3/07 i 5/09'. The list of 2007 puts item 52 "
            "under the heading of 4/07; the gazette page has 3. Not checked: the gazette issues themselves (no free archive).",
        ],
    },
    "constitution": {
        "slug": "ustav-hercegovacko-neretvanskog-kantona", "rank": "constitution",
        "title": "Ustav Hercegovačko-neretvanskog kantona",
        "gazette": ("Službene novine Hercegovačko-neretvanskog kantona 2/98, 3/98, 4/00, 7/04; "
                    "Službene novine Federacije BiH 56/18 (presuda Ustavnog suda FBiH U-48/17)"),
        "files": [("ustav-bs.pdf", ASSEMBLY + "ustav-bs.pdf", "6d2f2c3da4ae0162a2dbdcf91f3a67e4fc34f7af403e9da8b4b7a65f2e72b7b2")],
        "more_urls": [ASSEMBLY + "Ustav-i-amandmani-na-Ustav-HNZ.pdf"],
        "first_line": "I. USPOSTAVLJANJE KANTONA", "end": "Broj: III-01-027-01/96 Predsjednik Skupštine",
        "base_articles": 90, "by_position": True,
        "published": {"issue": "2/98", "date": "1996-12-23",
                      "source": "the Constitution's own date (adopted 23. 12. 1996, Broj: III-01-027-01/96, in force at midnight that "
                                "day, čl. 90); the page of the gazette was not seen"},
        "notes": [
            "Original text: adopted 23. 12. 1996, in force at midnight that day (čl. 90), published only in 2/98 (item 15). "
            "Amendment I: 13. 9. 1997, 3/98 (item 42). II: 27. 6. 2000, 4/00 (item 51). III-XII: 7. 10. 2004, 7/04 (item 466). "
            "XIII-XVIII: 2. 8. 2021 (Broj: 02-01-170/21); their issue is not confirmed, so it is not among the issues named above: the "
            "Assembly's list of 2021 has them as items 338-339, where the heading with the number of the issue is missing.",
            "Source of the words: the text layer of the Assembly's Bosnian file, which prints the text of 1996 and after it the "
            "amendments; a retyped copy, not the gazette page. The Assembly's Croatian file was used to compare, and gives the dates "
            "and numbers of the amendments. Neither is a consolidated text: the amendments are applied here (scripts/corpus/amend.py; "
            "every inserted word is in an amendment). An older Bosnian copy (fmks.gov.ba, to Amendment XII) differs in many words.",
            "Not carried by the edit list because later amendments replaced or deleted them: the words Amendment I added to čl. 20 "
            "(IV replaced the article), čl. 42 st. 4 (deleted by V), chapters V.A and V.B with čl. 64a and 64b (VII, VIII).",
            "The High Representative enacted the content of Amendments III-VIII by Decision 180/04 of 28. 1. 2004 "
            "(1/04, item 333), provisionally from 15. 3. 2004 until the Assembly adopted them (read on ohr.int). "
            "The Constitutional Court of FBiH, U-11/98 of 8. 7. 1998 (5/98, item 88), found čl. 64a (3) st. 3, "
            "64b (1) and 64b (3) st. 2 of Amendment I in conformity with the FBiH Constitution; Amendments VII "
            "and VIII replaced those articles. U-32/05 of 9. 5. 2006 found čl. 35 (decisions by a majority of "
            "those present) not contrary to it.",
            "Constitutional Court of FBiH, Presuda U-48/17 of 16 May 2018 (Službene novine Federacije BiH 56/18, "
            "18 July 2018; MH-1152): čl. 1, čl. 7 st. 2, čl. 8 st. 1 and 2, čl. 18 st. 2, čl. 37 st. 1-3, čl. 48 "
            "st. 3, čl. 52 st. 4 and čl. 85 st. 1 are not in conformity with Amendments XXVII, XXVIII st. 2 and "
            "XXIX st. 1 of the FBiH Constitution, which apply directly until the canton amends its text; čl. 8 "
            "st. 3, čl. 37 st. 4-6 and čl. 48 st. 1 and 2 are in conformity. Amendments XIII-XVIII (2021) rewrote "
            "the others; čl. 37 st. 1-3 and čl. 48 st. 3 were not amended. By čl. IV.C.12 b) of the FBiH "
            "Constitution they are not applied, and the Court's ruling of 19 November 2019 on the judgment's "
            "execution says so ('ne primjenjuju od 18.07.2018. godine'), so each reads '(ne primjenjuje se)' here "
            "(amend.py, not_applied) and the other paragraphs keep their numbers. The words left out: čl. 37 st. "
            "1 'Odluke koje se tiču vitalnih interesa bilo kog od konstitutivnih naroda u Kantonu zahtijevaju "
            "saglasnost većine poslanika u Skupštini, uključujući većinu bošnjačkih i većinu hrvatskih "
            "poslanika.'; st. 2 'Primjena odredbe iz stava 1. ovog člana može se zahtijevati većinom glasova "
            "bošnjačkih ili hrvatskih poslanika prisutnih na sjednici.'; st. 3 'Ukoliko je većina preostalih "
            "poslanika protiv primjene odredbe iz stava 1. ovog člana osnovaće se zajednička komisija bošnjačkih "
            "i hrvatskih poslanika radi razrješenja tog pitanja.'; čl. 48 st. 3 'Vladu čine jednak broj članova "
            "iz reda bošnjačkog i hrvatskog naroda kao i određeni broj članova koje čine ostali.' Operative part "
            "and ruling: the Court's page in the Internet Archive's copy, read 2026-12-24 (ustavnisudfbih.ba, "
            "pid=545), in amending_acts.jsonl.",
            "Amendment VIII's chapter 'V.A. Organizacija Mostara' has eight numbered points and no article number. It stands here as "
            "'čl. V.A', like čl. VI.C of the FBiH Constitution, whose content it follows; the name is ours.",
            "Readings of the amendments, applied to the letter: Amendment I adds 'gradova' and 'grad' before 'i općina' without a "
            "conjunction or comma ('Organi Kantona gradova i općina', čl. 13; 'Organi Kantona grad i općina', čl. 14). For čl. 14 it says "
            "'(3x)', but 'i općina' stands there twice; the third place, 'Kantona ili općine', is left as it was. The same amendment "
            "gives 'na gradsku općinsku ili federalnu vlast' (čl. 36 b)). Amendment III gives "
            "'u svakoj gradu ili općini' (čl. 9 b)). Amendment XIV deletes the full stop of čl. 7 st. 2 and adds none. Amendment X deletes "
            "čl. 71 c) without relettering. Amendment XI replaces the whole of čl. 76, so its second paragraph goes. Amendment XVI "
            "prints no full stop at the end of čl. 85 st. 1.",
            "Provisions no amendment touched, though the FBiH Constitution has since changed on their subjects: the governor "
            "and deputy governor (čl. 36, 38-47, 49, 50, 53, 62), two-year terms of the Assembly (čl. 24), the appointment of "
            "judges by the Assembly (čl. 39, 62, 82), majorities counted by the votes of Bosniaks and Croats only (čl. 36, 37, 41). "
            "Whether they still bind is not said here.",
            "Kept as printed: 'Službeno naziv' (čl. 5), 'Sva organi' (čl. 12), 'U skladu sa Ustavu' (čl. 16), 'članka 16.' and "
            "'seostvarivati' (čl. 17), 'delegirati federalnu vlast' (čl. 18), 'većinom prisustvo' (čl. 35), 'guverner Kanton' (čl. 38), "
            "'dluku' (čl. 57), 'sudaija' (čl. 61), 'Općine je nadležne' (čl. 67) and 'županije' in the titles of chapter V.",
            "Amendment check (2026-12-24, MH-1326): the Assembly's yearly lists of acts 1998-2024 and its posts of 2020-2026 name no "
            "other amendment. Not checked: the gazette issues themselves (no free archive).",
            "Constitutional Court of FBiH, U-12/99 of 29. 3. 2000 (48/00), on the request of the Premier of the Federation: "
            "the use of the names 'županija' and 'župan' in the Croatian text of this Constitution (2/98), and of 'guverner' "
            "and 'zamjenik guvernera' in its Bosnian text (2/98), is not in conformity with the FBiH Constitution. For the "
            "Bosnian text, the one held here, it names čl. 36 c), 38 st. 1 and 3 to 5, 39 b), 40, the title V.B.1, čl. 41, "
            "42, 43 st. 1 and 2, 44 to 47, 49 st. 1, 50, 53, 62, 85 st. 1 and Amendment I (čl. 42 st. 4). The judgment is "
            "about the names, not the powers, and gives no other name; later amendments took the words out of čl. 42 st. 4 "
            "(V) and čl. 85 st. 1 (XVI) only, so elsewhere they stay as printed. The Constitutional Court of BiH refused the "
            "Assembly's appeal (decision U 39/00 of 4. 5. 2001). U-12/99 itself was not read: its operative part is quoted in"
            " that decision (Bilten Ustavnog suda BiH 2001, pp. 417 ff., ustavnisud.ba, read 2026-12-26, MH-1822).",
        ],
    },
}
