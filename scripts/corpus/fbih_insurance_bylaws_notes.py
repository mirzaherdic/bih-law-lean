"""Notes of the acts ingested by fbih_insurance_bylaws.py (MH-3096): legal basis, dates, version of the text, amendments, slips kept."""
from fbih_health_services_notes import FMOH, GAZETTE, KS, POSITION, UIP

LAW = "Zakon o zdravstvenom osiguranju (30/97, fbih/zakon-o-zdravstvenom-osiguranju)"
SEARCHED = (f"the pages of {FMOH}, {KS}, {UIP}, the Federal insurance institute (zzofbih.ba) and the ten cantonal insurance institutes, "
            "and web search, standard and extended (2026-12-30, MH-3096)")


def act_lists(found: str) -> str:
    return (f"Amendments: {found} in the act lists of Službene novine FBiH 2002–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih, "
            "matched by title words, read 2026-12-30, MH-3096). Not conclusive: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005. The "
            "lists give titles only, so a repeal inside another act would not show.")


def compared(where: str) -> str:
    return f"The script checks on every run that the Croatian version ({where}) has the same paragraphs, list items and numbers in every article."


NOTES = {
    "abroad": [
        f"Rulebook of the Federal Minister of Health under čl. 41 st. 1 and 3 of the {LAW}, no. 01-37-6509/13 of 18. 11. 2013, {GAZETTE} "
        "93/13 of 22. 11. 2013, in force on the eighth day after publication, 30. 11. 2013, applied from 1. 2. 2014 (čl. 34).",
        f"Text: gazette pages with a text layer posted by {KS}, the Bosnian version. " + compared(f"file of {UIP}"),
        "Amendments applied by amend.py, each in force on the eighth day after publication: 102/15 (31. 12. 2015, no. 01-37-7983/15, in force "
        "8. 1. 2016), čl. 5 st. 2 tač. 3 and new tač. 11; 16/19 (15. 3. 2019, no. 01-37-1452-1/19, in force 23. 3. 2019), new tač. 12; 22/19 "
        "(5. 4. 2019, no. 01-37-1821-1/19, in force 13. 4. 2019), new čl. 8.",
        "Provisions of the amendments that are not in this text: 102/15 čl. 2 and 16/19 čl. 2, the Federal institute sets the medical criteria "
        "for the added diseases within 15 days, with the minister's consent; 22/19 čl. 2, appointments and dismissals begun under the earlier "
        "rules end under this rulebook.",
        "The Federal insurance institute posts an unofficial consolidated text (Croatian, 2022). The script checks that it has the same tač. 11 "
        "and 12 and the numbers of the new čl. 8. It leaves out 'sajber i tribun' in čl. 5 st. 2 tač. 3, which 102/15 čl. 1 inserts.",
        "22/19 čl. 1 replaces only čl. 8 and writes of several commissions ('stručne komisije'); every other article still says 'Stručna komisija'.",
        "Not ingested: Prilog 1, the blank form of the commission's opinion (čl. 30 st. 1).",
        act_lists("102/15, 16/19, 22/19, no other act"),
        "Kept as printed: 'od četiri godine (4) godine' (čl. 8 st. 3, 22/19), full stops after tač. 10 and 11 of čl. 5, 'člana 6. stava (1) "
        "alineja 1)' (čl. 7), 'Stručnu komisiju iz člana 7.' (čl. 27, formed under čl. 8), 'u Federacije BiH' (čl. 5 st. 1), 'člana 4. stav (2)' in čl. 3 st. 3, "
        "although čl. 4 has one paragraph (LINT-00553). Hyphens lost at "
        "line ends are restored: 'ambulantno-polikliničko', 'stručno-medicinske', 'tkiva-donora'.",
    ],
    "stay": [
        f"Rulebook of the Federal Minister of Health under čl. 41 st. 2 and 3 of the {LAW}, no. 01-37-3366/02 of 28. 6. 2002, {GAZETTE} 31/02 "
        "of 12. 7. 2002, in force on the eighth day after publication, 20. 7. 2002.",
        "**Not the text in force since 28. 12. 2024**: 'Pravilnik o izmjenama i dopunama Pravilnika …', "
        f"{GAZETTE} 101/24 of 20. 12. 2024, was found by title only, not on {SEARCHED}. Which articles it changes is not known, and the date "
        "assumes the usual eighth day. Check it before citing any article.",
        f"Text: a retyped copy posted by {KS}, not a gazette page. One version was read; no comparison with another. Compare the wording with "
        "the gazette page before a finding quotes it.",
        "Čl. 2 has five list items whose marks the text layer gives as a control code; they are written '- ' here, and the articles cite them as "
        "'alineja prva' to 'alineja peta'.",
        "Not ingested: Obrazac 1, 1a and 2 (čl. 23), which are not in the copy.",
        act_lists("101/24, no other act"),
        "Paragraphs are not numbered and are cited by position. Repaired: four words split by a line-end hyphen left in the copy. Kept: "
        "'korišćenje' (čl. 22), 'Obrazci'.",
    ],
    "card": [
        f"Instruction of the Federal Minister of Health under čl. 53 st. 3 of the {LAW}, no. 01-37-3421/14 of 22. 5. 2014, {GAZETTE} 43/14 of "
        "30. 5. 2014, in force on the eighth day after publication, 7. 6. 2014. It repeals the instruction 11/00 with 8/13 (tačka 13).",
        "**Points, not articles**: the act has points 1 to 16, which it cites as 'tačka'. They are 'čl. 1' to 'čl. 16' here.",
        f"Text: gazette pages with a text layer posted by {UIP}, the Bosnian version. " + compared("same file"),
        "Amendment: 47/15 (19. 6. 2015, no. 01-37-3829/15 of 15. 6. 2015, in force 27. 6. 2015) replaces the annex 'Elektronska zdravstvena "
        "legitimacija' whole. Its annex is Prilog 1 here, under the title it prints, 'Elektronska zdravstvena iskaznica'.",
        f"Prilog 1 is a page image in the file of {KS}: it was typed from it into "
        "scripts/corpus/transcribed/fbih-zdravstvena-legitimacija-47-15-prilog.txt ('___' is an empty cell). The drawings of the card are not "
        "described. Compare the wording with the page before a finding quotes it.",
        "Not ingested: the form of the printed card (page images of 43/14), which tačka 3 makes part of the instruction.",
        act_lists("47/15, no other act"),
        POSITION + " Kept as printed: in Prilog 1 'PROMIJENJIVE', 'd.d.mm.ggg', and the same colour values for PANTONE Reflex Blue C and 116 C.",
    ],
    "amounts": [
        f"Decision of the Parliament of the Federation of BiH under čl. 90 of the {LAW}, adopted on 18. 11. 2008 and 19. 3. 2009, {GAZETTE} "
        "21/09 of 1. 4. 2009, in force on the day after publication (tačka IX), 2. 4. 2009.",
        "**Points, not articles**: the act has points I to IX, which it cites as 'tačka'. They are 'čl. I' to 'čl. IX' here.",
        f"Text: a retyped copy posted by {KS}, the Bosnian version, not a gazette page. " + compared(f"gazette page, file of {UIP}"),
        "The table (Prilog) is a page image in the same copy, typed into scripts/corpus/transcribed/fbih-participacija-21-09-prilog.txt, one "
        "paragraph per row: number, service, highest amount in KM. **Rows 1 to 114** were compared by eye with the Croatian gazette page; "
        "**rows 116 to 159 rest on the retyped copy alone**, because the gazette file ends there. Numbers 16, 109, 115, 122, 144, 146 and "
        "150 do not occur in the table. Compare an amount with the gazette page before a finding relies on it.",
        "Tačka V: the copy prints a list mark before 'Od plaćanja participacije oslobođena su osigurana lica koja boluju'. The gazette page "
        "has a new paragraph there, and so has this text (V st. 2).",
        act_lists("no other act amending this decision") + " The list of 21/09 itself names only the decision on the basic package "
        "(fbih/odluka-o-utvrdjivanju-osnovnog-paketa-zdravstvenih-prava).",
        "Tačka VI cites the rulebook on the use of rights from compulsory health insurance, 31/02 "
        "(fbih/pravilnik-o-nacinu-ostvarivanja-prava-iz-obaveznog-zdravstvenog-osiguranja), not the rulebook on stay abroad in the same gazette.",
        "Paragraphs are not numbered and are cited by position. Kept as in the copy: 'iseminacija', 'inzuloovisnog', 'citstoskopija', 'lanometrija'.",
    ],
    "reproduction": [
        "Rulebook of the Federal Minister of Health under čl. 59 st. 3 of the Zakon o liječenju neplodnosti biomedicinski potpomognutom "
        "oplodnjom (59/18, 44/22, fbih/zakon-o-lijecenju-neplodnosti-biomedicinski-potpomognutom-oplodnjom), no. 02-02-4009-1/24 of 11. 9. "
        f"2024, {GAZETTE} 73/24 of 18. 9. 2024, in force on the eighth day after publication, 26. 9. 2024.",
        "It replaces the rulebooks named in the inventory: 50/20 with 21/22 and 78/22 was followed by 4/23 (20. 1. 2023), and čl. 16 here repeals 4/23 "
        f"with 26/23 and 99/23. The text of 50/20 was not found on {SEARCHED}.",
        "The right is paid from the budget of the Federation since the law's amendment 44/22, not from compulsory health insurance.",
        f"Text: gazette pages with a text layer posted by {FMOH}, the Bosnian version. " + compared("same file"),
        act_lists("no act after 73/24"),
        "Kept as printed: an opening quotation mark without a closing one before 'Transfera Vlade' (čl. 2 st. 1), 'do laboratorijskim uvjetima "
        "D5/6' (čl. 9), 'sa Komisije' (čl. 14 st. 2). Repaired: a missing space in 'reosiguranja Federacije'.",
    ],
}
