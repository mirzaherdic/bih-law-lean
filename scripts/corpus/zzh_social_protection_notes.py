"""The acts of zzh_social_protection.py: titles, issues, where each starts on its page, and the notes of meta.json (MH-3052)."""
GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
PAGE_8_26_URL = "https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1422_zakon-o-proracunima-8-26.pdf"
BILL_URL = ("https://www.skupstina-zzh.ba/Documents/2026/7061/Prijedlog%20Zakona%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20socijalnoj%20za%c5%a1titi,"
            "%20za%c5%a1titi%20civilnih%20%c5%bertava%20rata%20i%20za%c5%a1titi%20obitelji%20s%20djecom.PDF")
SOCIAL = "Zakon o izmjenama (i dopunama) Zakona o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom, " + GAZETTE
FROM = (f"Source: whole issues of {GAZETTE} from the Assembly's archive (skupstina-zzh.ba), open to guests for issues older than 365 days; text layer, "
        "read against the gazette's own lines.")
LATER = ("Amendment check (2026-12-29, MH-3052): contents of the issues of 2020 to 27/25 in the archive, and Paragraf's register of the gazette's contents "
         "from 2020 to 25/26 (4. 12. 2026): ")

CHILD_TITLE = "Odluka o utvrđivanju visine dodatka za treće i svako sljedeće dijete u obitelji"
MOTHER_TITLE = "Odluka o utvrđivanju visine novčane potpore ženi-majci koja nije u radnom odnosu"
EQUIP_TITLE = "Odluka o utvrđivanju visine jednokratne novčane potpore za opremu novorođenog djeteta"
CHILD, MOTHER, EQUIP = ("odluka-o-utvrdjivanju-visine-dodatka-za-trece-i-svako-sljedece-dijete-u-obitelji",
                        "odluka-o-utvrdjivanju-visine-novcane-potpore-zeni-majci-koja-nije-u-radnom-odnosu",
                        "odluka-o-utvrdjivanju-visine-jednokratne-novcane-potpore-za-opremu-novorodjenog-djeteta")
CUTS = {CHILD: "O UTVRĐIVANJU VISINE DODATKA", MOTHER: "O UTVRĐIVANJU VISINE NOVČANE", EQUIP: "O UTVRĐIVANJU VISINE JEDNOKRATNE"}
NEW_2026 = ("**Probably no longer in force**: 1/26 carries a decision with the same title (Paragraf's register of contents); its text and amount were not found "
            "(the gazette's issues of the last 365 days are for subscribers; one web search). Do not state an amount for 2026 from this act.")


def decision(slug: str, title: str, issue: str, count: int, notes: list[str]) -> tuple[str, dict]:
    return f"{slug}-{issue.replace('/', '-')}", {
        "title": f"{title} ({issue})", "rank": "bylaw", "issues": (issue,), "cut": (CUTS[slug], "Članak 1."), "count": count,
        "notes": notes + [FROM, "As published; no act amending it was found in the two registers named in the law's `meta.json`."]}


ACTS = {
    "zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-obitelji-sa-djecom": {
        "title": "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom", "rank": "law",
        "issues": ("16/01", "11/02", "4/04", "9/05", "21/12", "13/14", "14/16", "9/22", "22/22", "8/26"),
        "cut": ("O SOCIJALNOJ ZAŠTITI, ZAŠTITI CIVIL", "I. TEMELJNE ODREDBE"), "layout": {"indented": True}, "count": 203,
        "repealed": (
            (33, 40, f"{SOCIAL} 13/14, čl. 1", "Članci 33., 34., 35., 36., 37., 38., 39., 40. i 40.a brišu se."),
            (63, 69, f"{SOCIAL} 9/22, čl. 6", "Članci 63., 64., 65., 66., 67., 68. i 69. brišu se."),
            (168, 189, f"{SOCIAL} 22/22, čl. 4", "Članci 168. do 189a. brišu se."),
            (190, 192, f"{SOCIAL} 22/22, čl. 6", "Članci 190., 191. i 192. brišu se."),
            (196, 196, f"{SOCIAL} 9/22, čl. 10", "Članak 196. briše se.")),
        "notes": [
            "**Not an official consolidated text.** 16/01 of 28. 12. 2001 (item 213; Assembly, 7th session, 18. 12. 2001; in force on the eighth day after publication, čl. 203) with nine amending laws applied by hand: "
            "11/02 (item 148), 4/04 (item 28), 9/05 (item 232), 21/12 (item 405), 13/14 (item 177), 14/16, 9/22, 22/22 (item 503; applied from 1. 9. 2022) and 8/26 (item 397; Assembly, 25th session, 9. 4. 2026; in force on the eighth day after publication).",
            "**8/26 is in part the Government's bill, not the gazette.** Read in the gazette (p. 563): its čl. 1 (čl. 9), čl. 2 (čl. 83) and čl. 3 down to čl. 84 st. (5) item b), 'dokaz vlasništva ili'. "
            "Read only in the bill (pp. 4–6 of the file, a scan): the rest of čl. 84, čl. 85, čl. 88 st. (2) and (3), čl. 194 st. (2), čl. 195 st. (3) and (4). The bill and the gazette agree word for word where both were read; the Assembly's minutes "
            "(25th session, item 5) record three committees accepting the bill, a vote of 21 to 0 and no amendment. Issues of the last 365 days are for subscribers. Do not certify a finding on the bill's part before p. 564 is read.",
            "**No longer covers families with children**: 22/22 (čl. 1–10) deleted chapter IV (čl. 168 to 192) and the words on it; the subject is in the Zakon o zaštiti obitelji s djecom 22/22. The title of the law was not changed.",
            "22/22 čl. 1 deletes 'zaštita obitelji s djecom' in čl. 1 to 4, where the law prints other case forms ('zaštite obitelji sa djecom'); read as meant, with the 'i' before it, as its own čl. 8 does for čl. 193. "
            "The title of chapter V likewise (čl. 7).",
            "**Changes to provisions deleted later are not applied one by one** (the deletion covers them), so this text does not give the earlier wording of: čl. 33 to 40a (11/02 čl. 2; 21/12 čl. 6–11; deleted by 13/14); čl. 182, 182a, 183, 184a, 189, 189a "
            "(11/02 čl. 4; 4/04 čl. 3; 9/05; 21/12; 14/16; 9/22 čl. 7–8; deleted by 22/22); čl. 195 st. (3)–(5) of 21/12 and čl. 195a of 14/16 (both deleted by 22/22). For a case from before 1. 9. 2022 read those issues.",
            "**The act numbers no paragraphs and cites them by position**; the amending laws from 2012 on write '(1)', '(2)', so an article changed by them mixes both (čl. 20, 24, 88, 194, 195).",
            "Transitional rules that bind on their own: 9/22 čl. 11–12 (foster carers may go on for up to 18 months; pending cases under the old law; mothers finish a right begun under the decision they have); 22/22 čl. 11 and 12 (pending cases, and the bylaws in use until new ones); 8/26 čl. 8–9 (pending cases under the old law; the minister aligns the Pravilnik 12/09 on social care homes within 15 days), the last from the bill.",
            "Čl. 9 as amended names the 'Ministarstvo zdravstva, rada, obitelji i socijalne politike'; 8/26 quotes the old name with a comma the law does not print.",
            "References left behind by the amendments: the section title 'a) 2. Novčana naknada za pomoć i njegu od strane druge osobe' stands over deleted articles (čl. 33 to 40), čl. 21 item 2) still lists that benefit, and čl. 19 item 3) still says 'smještaj u drugu obitelj', and čl. 83 st. (7) of 8/26 cites the ministry's decision as 'iz stavka (6)' where st. (5) speaks of it (st. (6) is on the action against it).",
            "Printed so and kept: 'nemogu' (čl. 11, 73), 'stavk', 'oiguraju' (čl. 13), 'nemože' (čl. 15), '/žena, koja' (čl. 16), 'ovog Zakona. su', 'pomoću kući' (čl. 19), čl. 32 st. 1 (words missing before 'koji ostvaruje prihod'), 'uvjetim' (čl. 48), 'Ministartsvo' (čl. 55), 'toč. 1. do 6.ovog' (čl. 80), "
            "'organizacijeske' (čl. 95), 'rehabilitecije' (čl. 108), 'specijalnoig' (čl. 115), 'opsnosti' (čl. 128), 'nisi državljani' (čl. 132), 'prapisa' (čl. 146), 'Minstarstvo' (čl. 151), 'Osobana' (čl. 159), 'stupanjana' (čl. 199), the unclosed quotation of čl. 203. Čl. 95 is headed 'Članak 95' without a stop.",
            "Čl. 129: the six groups are set as lines of st. 1; čl. 136: the table is written one row per line, cells joined by ' | '. Hyphens at line ends are dropped.",
            FROM, LATER + "no later law changes this one."]},
    "zakon-o-zastiti-obitelji-s-djecom": {
        "title": "Zakon o zaštiti obitelji s djecom", "rank": "law", "issues": ("22/22", "14/23", "2/25"),
        "cut": ("O ZAŠTITI OBITELJI S DJECOM", "DIO I "), "count": 55,
        "notes": [
            "**Not an official consolidated text.** 22/22 of 2. 8. 2022 (item 502; Assembly, 31st session, Broj: 01-02-1-XXXI-790/22; in force on the eighth day after publication, applied from 1. 9. 2022, čl. 55) with 14/23 (item 448, 28. 4. 2023: čl. 15 new st. (2)) "
            "and 2/25 (item 50, 23. 1. 2025: čl. 16 st. (2), 70 to 50) applied by hand.",
            "**2/25 is missing from the labour and social welfare ministry's page**, which lists 22/22 and 14/23 alone: the floor of the supplement for the third and each later child is 50 %, no longer 70 %, of the lowest net wage in the Federation.",
            "14/23 čl. 2: cases not finished when it entered into force go on under the law as it was before.",
            "Printed so and kept: 'ovoga Zakona..' (čl. 15 st. (4)), 'obavljane' (čl. 50 st. (1) c)), 'DIO II' beside 'DIO TREĆI'. In čl. 20 a) and čl. 50 b) the label stands after the item's first word in the text layer; put in front.",
            FROM, LATER + "no later law changes this one."]},
    "naputak-o-postupku-ostvarivanja-prava-iz-zakona-o-zastiti-obitelji-s-djecom": {
        "title": "Naputak o postupku ostvarivanja prava iz Zakona o zaštiti obitelji s djecom", "rank": "bylaw", "issues": ("24/22", "16/23"),
        "cut": ("O POSTUPKU OSTVARIVANJA PRAVA IZ", "DIO PRVI"), "count": 25,
        "notes": [
            "**Not an official consolidated text.** 24/22 of 25. 8. 2022 (item 551; minister, 22. 8. 2022, Broj: 08-2-359-3/22; in force on publication, applied from 1. 9. 2022, čl. 25) with 16/23 (item 483, 9. 5. 2023, Broj: 08-2-255/23: čl. 5 new st. (3)) applied by hand.",
            "Its legal basis is čl. 36 of the law. It replaced the Naputak 19/16, 11/22 (čl. 24).",
            "Printed so and kept: 'u obitelji Naputka teče' (čl. 21 st. (5)), 'da su da su' (st. (3)), st. (6) ending in a comma ('odnosno od poroda,'), 'stavka (1) točke c) ovoga Naputka' in čl. 6 st. (5) (meant: st. (2) c)).",
            FROM, LATER + "no later instruction changes this one."]},
    **dict([
        decision(CHILD, CHILD_TITLE, "3/25", 4, ["500,00 KM a month, applied from 1. 1. 2025. Government, 59th session, 31. 1. 2025; item 63. It ended the decision 24/22 (čl. 3).", NEW_2026]),
        decision(CHILD, CHILD_TITLE, "24/22", 3, ["500,00 KM a month. Government, 133rd session, 16. 8. 2022, Broj: 01-870-1/22-133; item 545. **Ended**: applied from 1. 9. 2022 to 31. 12. 2024; replaced by 3/25 (its čl. 3)."]),
        decision(MOTHER, MOTHER_TITLE, "3/25", 4, ["550,00 KM a month, applied from 1. 1. 2025. Government, 59th session, 31. 1. 2025, Broj: 01-89-1/25-59; item 62. It ended the decision 24/22 (čl. 3).", NEW_2026]),
        decision(MOTHER, MOTHER_TITLE, "24/22", 3, ["350,00 KM a month. Government, 133rd session, 16. 8. 2022, Broj: 01-871-1/22-133; item 541. **Ended**: applied from 1. 9. 2022 to 31. 12. 2024; replaced by 3/25 (its čl. 3)."]),
        decision(EQUIP, EQUIP_TITLE, "12/23", 4, ["500 KM for every mother, applied from 1. 4. 2023. Government, 151st session, 15. 3. 2023, Broj: 01-269-1/23-151; item 409. It ended the decision 24/22 (čl. 3).",
                                                  "No later decision with this title stands in the registers up to 25/26 (4. 12. 2026)."]),
        decision(EQUIP, EQUIP_TITLE, "24/22", 3, ["500 KM for a mother not in employment, 300 KM for one in employment. Government, 133rd session, 16. 8. 2022, Broj: 01-872-1/22-133; item 542. **Ended**: applied from 1. 9. 2022 to 31. 3. 2023; replaced by 12/23 (its čl. 3)."]),
    ]),
    "zakon-o-dopunskim-pravima-branitelja-i-clanova-njihovih-obitelji": {
        "title": "Zakon o dopunskim pravima branitelja i članova njihovih obitelji", "rank": "law", "issues": ("3/20", "17/20", "9/22", "22/22"),
        "cut": ("O DOPUNSKIM PRAVIMA BRANITELJA", "POGLAVLJE I "), "count": 61,
        "layout": {"tails": ("koji imaju prebivalište na području Županije", "Pod sudjelovanjem u obrani Bosne")},
        "notes": [
            "**Not an official consolidated text.** 3/20 of 14. 2. 2020 (item 105; Assembly, 14th session, Broj: 01-02-2-XIV-146/20; in force on the eighth day after publication, čl. 61) with 17/20 (item 273: čl. 41 st. (1) new item g)), "
            "9/22 (item 220: čl. 28, 36, 42) and 22/22 (item 504: čl. 36 st. (1), 55 to 53 years) applied by hand. It ended the law 9/06, 12/11 (čl. 60).",
            "22/22 lowers the age for the subsistence benefit to 53 in čl. 36 st. (1); 9/22 gives it to the spouse of a deceased demobilised defender up to 57 years; 17/20 ends it at 57 for everyone (čl. 41 st. (1) g)).",
            "9/22 čl. 3 changes 'kvartalno' to 'polugodišnje' in čl. 42 st. (3) and (4). Its čl. 4: the ministry aligns its bylaws within 30 days.",
            "17/20 adds item g) after item f) of čl. 41 st. (1); item f) runs into the condition on income ('ukoliko po svemu navedenom …'), which speaks of every item before it, so g) stands after that condition here as in the amended text.",
            "No chapter IV is printed (III is followed by V). Čl. 3 cites 'stavka (1)' though it numbers no paragraph. In čl. 3 the defined words stand before their labels in the text layer ('Braniteljem a)'); the label is put first.",
            "Printed so and kept: 'odbrane' (čl. 3), 'jedinca lokalne' (čl. 32), commas after a space (čl. 2, 10, 14 and others), 'a koje je angažirano' (čl. 3 a)), 'Dobitnik …, smatra se' (čl. 8).",
            FROM, LATER + "no later law changes this one; the Government's decisions on the coefficient of the subsistence benefit (čl. 42 st. (3)) were not ingested."]},
}
