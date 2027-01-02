"""Notes of the acts ingested by fbih_transplantation_bylaws.py (MH-3343): legal basis, dates, version of the text, amendments, slips kept."""
from fbih_health_services_notes import GAZETTE, KS, POSITION

LAW = "Zakon o transplantaciji organa i tkiva u svrhu liječenja (75/09, fbih/zakon-o-transplantaciji-organa-i-tkiva-u-svrhu-lijecenja)"
MISSING = ("Searched on 2027-01-02 (MH-3343), besides the searches of MH-3092: fmoh.gov.ba (the law's page, the transplantation centre's page, the "
           "list of regulations of 20. 7. 2023), mz.ks.gov.ba (nodes 7540–7625), uip-zzh.com and web search.")
ANNEX = "a page image in the file, is transcribed by hand: one paragraph per printed line or table row, cells joined by ' | ', '___' for a blank"


def rulebook(articles: str, number: str, day: str, issue: str, published: str, force: str, final: str) -> str:
    return (f"Rulebook of the Federal Minister of Health under {articles} of the {LAW}, no. {number} of {day}, {GAZETTE} {issue} of {published}, "
            f"in force on the eighth day after publication ({final}), {force}.")


def act_lists(found: str) -> str:
    return (f"Amendments: {found} in the act lists of Službene novine FBiH 2012–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match "
            "TRANSPLANT --match MATIČNIH --match TKIV --match MOŽDAN --match PRESAĐIV; read 2027-01-02, MH-3343). Not conclusive: 2012/072, "
            "2018/090, 2019/059, 061, 2022/004, 005. The lists give titles only, so a repeal inside another act would not show.")


def text(compared: str) -> str:
    return f"Text: gazette pages with a Unicode text layer posted by {KS}, the Bosnian version. {compared}"


NOTES = {
    "premises": [
        rulebook("čl. 41 st. 3 with čl. 58 st. 1 alineja 9", "01-37-1755/14", "10. 3. 2014", "21/14", "19. 3. 2014", "27. 3. 2014", "čl. 44"),
        text("The script checks on every run that the Croatian version in the same file has the same articles, paragraphs, list items and numbers; in "
             "čl. 25 st. 3 tač. 1 it runs on where the Bosnian one begins a new line."),
        "Amendment applied by amend.py: 22/16 (no. 01-37-1564/16 of 14. 3. 2016, published 23. 3. 2016, in force 31. 3. 2016, its čl. 2), čl. 43 st. 1: "
        "'24' mjeseca replaced by '48'. The first period had ended on 27. 3. 2016. The copy of 22/16 has its letters drawn as outlines; it was "
        "rendered (render_outlines.py) and its Bosnian version typed into scripts/corpus/transcribed/fbih-transplantacija-22-16-37-18.txt.",
        act_lists("22/16, no other act"),
        "Čl. 14, 16, 18, 21, 24 and 26 are one sentence with three lists, each numbered from 1): departments, premises ('u pogledu prostora mora "
        "imati'), constant availability ('te osiguranu stalnu dostupnost'). The leads stand on lines of their own, as printed.",
        "Kept as printed: 'biopsija jetre' in čl. 24 tač. 7, on the heart programme; 'prvi hirurgu najmanje' (čl. 20), 'kao i postupku verifikacije' "
        "(čl. 1), 'podudarosti' (čl. 31), 'fiologija' (čl. 34), 'iz stava (1) alineja 1)' for "
        "numbered items (čl. 10 st. 3, čl. 36 st. 4, čl. 37), 'alineje 11) stava (1)' in čl. 36 st. 4, although the documents are listed in st. 3, "
        "'iz st. (2) i (3) ovog pravilnika' (čl. 41 st. 4), 'uvjeta prostora, opreme i za obavljanje' (čl. 38 st. 5). Čl. 5 st. 2 tač. 1 cites 59/13 by the "
        "title of the rulebook 61/04, which 59/13 repealed.",
    ],
    "brain_death": [
        rulebook("čl. 28 st. 2 with čl. 58 st. 1 alineja 6", "01-37-4084/13", "24. 7. 2013", "59/13", "31. 7. 2013", "8. 8. 2013", "čl. 23")
        + " Čl. 22 repeals the rulebook 61/04.",
        "NOT the text in force: the amendment 42/19 of 19. 6. 2019 ('Pravilnik o izmjeni Pravilnika …') was not found in a free source, so "
        "what it changes is not known. " + MISSING + " Read no provision as the law after June 2019 without it.",
        text("The script checks on every run that the Croatian version, which the file has up to čl. 10, has the same paragraphs, list items and "
             "numbers in čl. 1 to 9."),
        "Not ingested: Obrazac broj 1, 'Zapisnik o utvrđivanju moždane smrti' (čl. 21), which is not in the file.",
        act_lists("42/19, no other act"),
        "The raised zero of '35 °C' (čl. 9) and '36,5 °C' (čl. 12), in the text layer '35 0 C' and '36,50 C', is written as a degree sign. Two "
        "sections are numbered '2.' ('Klinički pregled', 'Potvrdni testovi'). Kept as printed: 'mmHh', 'Pa CO2' (čl. 12), 'apneja testa' beside 'apnea "
        "testa', 'Guilian-Barreovog sindrom', a lead numbered '(1)' before '(2)' in čl. 18 and 19.",
    ],
    "tissue": [
        rulebook("čl. 41 st. 3 with čl. 36 and čl. 58 st. 1 alineja 9", "01-37-4770/12", "10. 8. 2012", "69/12", "17. 8. 2012", "25. 8. 2012", "čl. 68"),
        text("The file has no other version to compare with.") + f" Prilog 1 (čl. 60 st. 2), the compliance report of a tissue bank, {ANNEX}; the three "
        "columns of the table in section A are one paragraph each, their tick boxes separated by '; '.",
        act_lists("no amendment"),
        POSITION + " Kept as printed: 'propisuju se o bliži uvjeti' (čl. 1), 'uvjetim propisanim' (čl. 2), 'iz tačke b. stav 1.' (čl. 40), 'tačka c).' "
        "(čl. 42), 'usklađenostt' (čl. 27), 'dijagnosticianje' (čl. 48), 'izviještaj' (čl. 61), '7m2' (čl. 11).",
    ],
    "banks": [
        rulebook("čl. 55 st. 5 with čl. 58 st. 1 alineja 19", "01-37-6318/12", "11. 10. 2012", "90/12", "24. 10. 2012", "1. 11. 2012", "čl. 51"),
        text("The script checks on every run that the Croatian version, which the file has up to čl. 6, has the same paragraphs, list items and "
             "numbers in čl. 1 to 5."),
        act_lists("no amendment"),
        "Two hyphens printed inside a line are taken out ('pohranji-vanja' in čl. 5, 'pogre-šno' in čl. 16). Kept as printed: 'Cº' (čl. 7), 'freez-drying' "
        "(čl. 7), 'Pristup u banku tkivu' (čl. 30), 'unutar propisanih, prije dozvole' (čl. 36), where a word is missing. The lists are dashes, '-' or '–' as printed.",
    ],
    "exchange": [
        rulebook("čl. 49 alineja 6 with čl. 58 st. 1 alineja 16", "01-37-7190/13", "13. 12. 2013", "101/13", "20. 12. 2013", "28. 12. 2013", "čl. 21"),
        text("The file has no other version to compare with.") + f" Prilog 1, the certificate form of čl. 13 st. 5, {ANNEX}; its tick boxes are left out.",
        act_lists("no amendment"),
        "A hyphen lost at a line end is restored ('X-zračenja', čl. 15). Kept as printed: 'odredbe člana 11.' on notification (čl. 16 st. 2), although "
        "notification is in čl. 13, as čl. 18 st. 3 cites it; 'strandarde' (čl. 6), 'iz stavka (1)' (čl. 18), 'Republiku Bosnu i Hercegovinu' (čl. 13 and the form), "
        "'eksplantacionog centra' beside 'donorski centar'.",
    ],
    "cells": [
        rulebook("čl. 27 st. 3 with čl. 58 st. 1 alineja 5", "01-37-4771/12", "10. 8. 2012", "69/12", "17. 8. 2012", "25. 8. 2012", "čl. 40"),
        "NOT the text in force since November 2026: the supplement 88/26 of 11. 11. 2026 ('Pravilnik o dopuni Pravilnika …') was not found in "
        "a free source. " + MISSING,
        text("The script checks on every run that the Croatian version, which the file has up to čl. 9, has the same paragraphs, list items and "
             "numbers in čl. 1 to 9."),
        "Amendment applied by amend.py: 37/18 (no. 01-37-2829/18 of 8. 5. 2018, published 16. 5. 2018, in force 24. 5. 2018, its čl. 2), a new čl. 38. "
        "The copy of 37/18 has its letters drawn as outlines; it was rendered (render_outlines.py --text) and typed into "
        "scripts/corpus/transcribed/fbih-transplantacija-22-16-37-18.txt.",
        act_lists("37/18 and 88/26, no other act"),
        "Čl. 1 st. 3 leaves cord blood to the rulebook 65/10, which is not in the corpus: no free text was found.",
        POSITION + " The raised letters 'o' of čl. 10 are written as degree signs ('-80 °C do -196 °C'). Two divisions are numbered IV. Kept as printed: "
        "'darovalaca' (čl. 38, from 37/18) beside 'darivatelja'.",
    ],
}
