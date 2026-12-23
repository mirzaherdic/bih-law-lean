#!/usr/bin/env python3
"""Ingests the FBiH civil service law, the law on employees (namještenici) in civil service bodies (MH-792), the law
on pay and allowances in the bodies of government (MH-864) and the law on pay and allowances of police officers (MH-896).

  python3 scripts/corpus/fbih_civil_service.py [--offline] [--only KEY]

  civil-service  Zakon o državnoj službi u Federaciji Bosne i Hercegovine (Službene novine FBiH 29/03), with 39/04,
                 54/04 (the text the High Representative had enacted as 23/04), 67/05, 8/06 and 4/12 applied. The
                 amending law 99/15 is not applied: the Constitutional Court of FBiH found it as a whole not in
                 conformity with the Constitution (U-13/16, 9/17).
  employees      Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine (49/05), with 103/21
                 applied (the Parliament's PDF of the law as adopted; the register has no page of it).
  pay            Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (45/10), with 111/12 and
                 20/17 applied. Its pay tables (čl. 9, 20, 21, 47, 48) are written one row per line, cells joined by " | ".
  police-pay     Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (45/10), never amended.

Texts: the Government of FBiH's old register of laws (fbih_register.py), Bosnian pages. The build is procurement.py's
(build_act); the edits are in scripts/corpus/amendments/fbih-<slug>.json. Python 3 standard library only.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402

REGISTER = "https://fbihvlada.gov.ba/bosanski/zakoni/"
PARLIAMENT = "https://parlamentfbih.gov.ba/v2/userfiles/file/"

ACT_LISTS = (
    "Amendment check: the act lists of Službene novine FBiH 2003–2026 on sluzbenilist.ba (gazette_toc.py, 22 December 2026) "
    "show no other amending act; six issues list no act and stay unchecked (72/12, 90/18, 59/19, 61/19, 4/22, 5/22). The "
    "Government's registers of laws 2003–2026 name none either.")
JUDGMENT = (
    "The Constitutional Court of FBiH (U-31/18, 26 March 2019, 22/19 of 5 April 2019) found the provisions on "
    "corresponding application (čl. 74 of the Zakon o državnoj službi, čl. 73 of the Zakon o namještenicima) not in "
    "conformity with the Constitution as regards the Constitutional Court of the Federation; the text is unchanged")

SERVICE_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 29/03, in force on the day after "
    "publication (čl. 77; čl. 67 st. 1, as 8/06 replaced it, names 1 July 2003). It governs the status of civil servants "
    "in the administrative bodies of the Federation. As first enacted it also covered the cantons, cities and "
    "municipalities (čl. 1 st. 1).",
    "Cantons: the Constitutional Court of FBiH found the words 'kantona, grada i općine' in čl. 1 st. 1 not in conformity "
    "with the Constitution (U-27/09, 20 April 2010, 34/10; its decision of 22 February 2011 says the judgment had not been "
    "executed), and 4/12 removed the cantons, cities and municipalities from čl. 1, 2, 7, 9, 11, 72 and 74 and added čl. "
    "74a: 'Odredbe ovog zakona mogu se primjenjivati u kantonima u skladu sa zakonima kantona.' So the law binds a "
    "cantonal body only where a law of the canton applies it. Mentions of the cantonal, city and municipal level that 4/12 "
    "did not touch stay in the text (čl. 5 st. 2 to 4, čl. 11 st. 2 and its title, čl. 61, čl. 64 st. 6).",
    "Text: the Government of FBiH's old register of laws, Bosnian pages (fbihvlada.gov.ba/bosanski/zakoni/2003/zakoni/"
    "34bos.htm and the pages of the amending laws below), its copies of the laws as published, not gazette pages. "
    "Consolidated by this project (scripts/corpus/fbih_civil_service.py); no official consolidated text was found.",
    "How the amendments were read: 23/04 is the High Representative's decision of 20 April 2004 enacting čl. 35a, which the "
    "Parliament adopted as 54/04; čl. 35a has 54/04's Bosnian wording (the decision's text on ohr.int numbers its "
    "paragraphs 1 to 3 and is in Croatian; same content). 8/06 čl. 8 replaces čl. 67 whole. 4/12 deletes čl. 31 st. 2 "
    "without renumbering the paragraphs after it, so čl. 31 has st. 1, 3, 4, 5 and 6; it deletes čl. 38 to 46 (pay), "
    "whose titles are kept over '(brisano)'; in čl. 1 st. 1 and čl. 2 st. 2 the comma before the deleted words is taken out "
    "too. 4/12 čl. 6 deletes 'i glavni kantonalni' in st. 1 of čl. 11, not in its title.",
    "Not applied: the Zakon o izmjenama i dopunama 99/15. The Constitutional Court of FBiH (U-13/16, 7 December 2016, "
    "9/17 of 8 February 2017) found that law as a whole 'nije suglasan sa Ustavom Federacije Bosne i Hercegovine'. The "
    "text here is the one before 99/15. The judgment's operative part does not itself say that the earlier wording "
    "applies again; that reading is this project's.",
    "The Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (45/10, čl. 69) ended the "
    "application of this law's provisions on pay and allowances before 4/12 deleted them. The Constitutional Court of FBiH "
    "also found the exception for divided municipalities in čl. 2 st. 2 not in conformity with the Constitution (U-16/06, "
    "77/06); 4/12 čl. 2 deleted it.",
    JUDGMENT + ". It cites this law as '29/03, 23/04, 39/04, 54/04, 67/05, 8/06 i 4/12', without 99/15, which agrees with "
    "the reading above.",
    ACT_LISTS,
    "Kept as published: 'V. poglavlju ovog zakona' in čl. 18 st. 1 tač. c) and d), a chapter 4/12 deleted; čl. 36 st. 3 "
    "tač. d) cites čl. 45, deleted by 4/12; čl. 22a st. 3 cites the rulebook of 'stava 2. član 46.', deleted too; čl. 52 st. "
    "2 cites 'st. 1., 2., i 3. ovog člana', of which 4/12 left one; čl. 65 st. 2 and čl. 24 as before 8/06; 'pianu' (čl. 17 "
    "st. 2), 'držane službe' (čl. 21, 37), 'Odbora za prizive' (čl. 65 st. 9), 'Ravnatelj' (čl. 64 st. 4), 'sankcija sankcija' (čl. 74), 'POGLAVJE', "
    "'POGLACLJE'.",
]
EMPLOYEE_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 49/05, in force on the eighth day after "
    "publication (čl. 81). It governs the status of employees (namještenici) in the administrative bodies of the "
    "Federation, the cantons, cities and municipalities (čl. 1) and told the cantons to repeal their own laws on them "
    "(čl. 79). The judgment U-27/09 (34/10) of the Constitutional Court of FBiH concerns only čl. 1 st. 1 of the Zakon o "
    "državnoj službi; neither it nor 4/12 changed this law's scope.",
    "Pay: the Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (45/10, čl. 69) ended the "
    "application of 'odredbi Zakona o namještenicima … koje se odnose na plaće i naknade namještenika', without naming the "
    "articles (chapter VI, čl. 40 to 47, is on pay and allowances). The text is kept as it stands; the norms of čl. 40 to "
    "47, čl. 74 tač. 10 and čl. 77, and since MH-864 čl. 39 st. 4 (severance pay), carry the condition. 45/10 is in corpus/ "
    "(fbih/zakon-o-placama-i-naknadama-u-organima-vlasti-federacije-bosne-i-hercegovine).",
    "Text: the Government of FBiH's old register of laws, Bosnian page (fbihvlada.gov.ba/bosanski/zakoni/2005/zakoni/"
    "32bos.htm), compared word by word with the copy the Ministry of the Interior of Bosansko-podrinjski kanton posts "
    "(mup.bpkg.gov.ba/media/uploads_mup/2017/08/namjestenici.pdf): no difference but punctuation, one capital and slips of "
    "the PDF. 103/21 is applied from the Parliament's PDF of the law as adopted, not from a gazette page; consolidated by "
    "this project (scripts/corpus/fbih_civil_service.py).",
    JUDGMENT + ".",
    ACT_LISTS,
    "Paragraphs are not numbered; the act cites them by position ('stava 1. ovog člana'), so 'st. P' is the P-th "
    "paragraph.",
    "Kept as published: 'tesktu' (čl. 15 st. 1); čl. 39 st. 4 cites čl. 47 for the severance pay čl. 46 sets; čl. 32 st. 2 "
    "speaks of employees with 'srednje školske spreme' whose service runs from acquiring 'više školske spreme'; čl. 6 cites "
    "the Zakon o državnoj službi to 54/04; čl. 70 st. 1 tač. 4) and tač. 9) as 103/21 worded them (tač. 4 holds two "
    "sentences and ends with a comma); čl. 81 ends without a full stop.",
]

PAY_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 45/10 (29 July 2010), in force on the "
    "day after publication (čl. 70). It governs the pay and allowances of elected officials, holders of executive functions "
    "and their advisers, of civil servants and employees of the Federation's civil service bodies, of the federal attorney, "
    "the court police and the prison guards, and (čl. 57 to 63) sets the frame for the cantons, cities and municipalities.",
    "Text: the Government of FBiH's old register of laws, Bosnian pages (fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/"
    "35bos.html, 2012/zakoni/40bos.html, 2017/zakoni/6.html), its copies of the laws as published, not gazette pages. "
    "Consolidated by this project (scripts/corpus/fbih_civil_service.py); no official consolidated text was found. The "
    "numbers of 45/10 agree with the register's Croatian page (35hrv.html), and where the Bosnian pages of 111/12 and 20/17 "
    "break a line inside a paragraph, the paragraphs were read with the Croatian pages.",
    "How the amendments were read: 111/12 (26 December 2012, in force on the eighth day) replaces čl. 59 and 60, whose titles stay; "
    "20/17 (17 March 2017, in force on the day after publication) replaces čl. 3 tač. 3), čl. 5 and 6 with new titles (printed in "
    "parentheses) and čl. 8 st. 5.",
    "Constitutional Court of FBiH: U-31/18 (26 March 2019, 22/19 of 5 April 2019) found in čl. 20 the words 'sekretari "
    "Ustavnog suda' (pay grade II) and 'savjetnik u Ustavnom sudu Federacije' (pay grade IV) not in conformity with the "
    "Constitution; its ruling of 9 December 2020 says the judgment has not been executed, because the words must be deleted. "
    "No later amending law was found, so the words stay in the text and the norms on them carry a condition. U-30/11 (28 "
    "February 2012) found that the words 'te primjena ovog zakona u kantonima, gradovima i općinama u Federaciji' in čl. 1 "
    "are not contrary to the Constitution. U-34/19 (26 February 2020, čl. 23 st. 1, first indent) and U-25/17 (24 January "
    "2023, its other indents) found no breach of local self-government, because čl. 23 st. 1 does not bind municipalities and "
    "cities: they set their own supplements (čl. 62 st. 2). The Court's pages searched are listed in corpus/sources/fbih.md.",
    "Constitutional Court of BiH, U-12/23 (28 September 2023, Službeni glasnik BiH 74/23 of 27 October 2023; "
    "MH-238): in čl. 20, pay grade IV, the entry 'stručni sudski savjetnici u Vrhovnom sudu Federacije' is "
    "not in conformity with čl. II/4 of the Constitution of BiH; the Parliament of FBiH had six months to "
    "give them the yearly correction of the basic pay, and on 27 March 2025 the Court found that it had not "
    "carried out the decision (the Court's overview of rulings on FBiH acts, ustavnisud.ba, read 2026-12-23)."
    " The decision orders a change and annuls no words, so the text and its norms "
    "stay. The Court cites this law as '45/10, 111/12, 20/17, 22/19 i 94/20'; 22/19 is the judgment "
    "U-31/18, and 94/20 is not an amending act in the act lists.",
    "Amendment check: the act lists of Službene novine FBiH 2010–2026 on sluzbenilist.ba (gazette_toc.py, 22 December 2026) "
    "show no other amending act; six issues list no act and stay unchecked (72/12, 90/18, 59/19, 61/19, 4/22, 5/22).",
    "Paragraphs are not numbered; the act cites them by position ('stava 1. ovog člana'), so 'st. P' is the P-th "
    "paragraph. A pay table is the first paragraph of its article, as the act counts it (čl. 47 cites the paragraph under the "
    "table as 'stava 2.'): one row per line, the cells joined by ' | '; the posts of one cell, printed on lines of their "
    "own, are joined by spaces.",
    "Kept as published: '3.80' and '3.30' (čl. 47), 'komisija' (čl. 41 st. 1); the section "
    "title '3. Naknade plaće' over čl. 51, with no 1 and 2; čl. 28 refers to 'čl. 30. do 44.' though čl. 29 grants paid "
    "leave; čl. 46 st. 1 speaks of the 'policijskog službenika', whom this law does not otherwise cover; čl. 65 cites čl. 6 "
    "for setting pay by post; čl. 5 cites its paragraphs as 'st. (1) i (2)' and 'stava 1.' (20/17).",
]

NO_TITLE = "(bez naslova)"


def read_service(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The page's lines. čl. 73 and 74 have no title: a placeholder keeps the splitter from reading their text as one."""
    lines = procurement.reader(act)(labour_bylaws.source(act, offline))
    for number in ("73", "74"):
        i = lines.index(f"Član {number}.")
        lines.insert(i + 1, NO_TITLE)
    return lines, []


def fix_service(act: dict, articles: list[dict]) -> list[str]:
    """Takes the placeholder titles out again."""
    if sum(a.get("heading") == NO_TITLE for a in articles) != 2:
        raise SystemExit(f"{act['slug']}: the placeholder titles of čl. 73 and 74 are not where expected")
    for a in articles:
        if a.get("heading") == NO_TITLE:
            del a["heading"]
    return []


PAY_SECTIONS = ("Plaća", "Naknade", "Osnovna plaća", "Dodaci na plaću", "Plaće za pripravnike i naknade za volontere",
                "Obračun i isplata plaće", "Plaće")
PAY_PART = re.compile(r"^[IV]+ ?[-–] ?[A-ZČĆŽŠĐ]")


def read_pay(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The page's lines, each pay table one row per line ("I | Predsjednik Federacije | 10,00"). čl. 42, 65 and 66 have
    no title: a placeholder keeps the splitter from reading their text as one."""
    out: list[str] = []
    row: list[str] = []
    table = False
    for line in procurement.reader(act)(labour_bylaws.source(act, offline)):
        if line.strip() == "Platni razred":
            table = True
        if not table:
            out.append(line)
            continue
        row.append(line.strip())
        if row[-1] == "Koeficijent" or (len(row) > 2 and re.fullmatch(r"\d{1,2}([.,]\d{1,2})?", row[-1])):
            out.append(" | ".join((row[0], " ".join(row[1:-1]), row[-1])))
            row = []
        elif len(row) == 1 and not re.fullmatch(r"[IVX]+|Platni razred", row[0]):   # the line after the last row
            out.append(row.pop())
            table = False
    for number in ("42", "65", "66"):
        out.insert(out.index(f"Član {number}.") + 1, NO_TITLE)
    return out, []


def fix_pay(act: dict, articles: list[dict]) -> list[str]:
    """Moves division and section titles from the end of an article to the articles they stand over; keeps lists whole."""
    part, section, seen = articles[0]["part"], None, []
    for a in articles:
        a.pop("part", None)
        old = a.pop("section", None)
        if old:   # "3. Naknade plaće", the one numbered section title
            section = old
        body, titles = a["paragraphs"], []
        while body and (body[-1] in PAY_SECTIONS or PAY_PART.match(body[-1])):
            titles.insert(0, body.pop())
        if a["article"] in ("čl. 57", "čl. 64", "čl. 65", "čl. 66"):   # division titles the splitter took itself
            part, section = act["parts"][a["article"]], None
        new = {"article": a["article"], "part": part}
        if section:
            new["section"] = section
        if a.get("heading") and a["heading"] != NO_TITLE:
            new["heading"] = a["heading"]
        table = [p for p in body if re.match(r"([IVX]+|Platni razred) \| ", p)]
        if table:
            body = ["\n".join(table)] + body[len(table):]
        if a["article"] in ("čl. 2", "čl. 52"):   # a list whose items have no label the splitter knows
            body = ["\n".join(body)]
        new["paragraphs"] = [p.replace("potpredsjednici Federacije; članovi Vlade", "potpredsjednici Federacije;\nčlanovi Vlade")
                             for p in body]
        a.clear()
        a.update(new)
        for title in titles:
            seen.append(title)
            if PAY_PART.match(title):
                part, section = title, None
            else:
                section = title
    return ["Division and section titles read over the articles they precede: " + "; ".join(repr(t) for t in seen)
            + "; the two items of čl. 2 tač. 2) keep their lines."]


POLICE_PAY_NOTES = [
    "Law of the Parliament of the Federation of BiH, Službene novine Federacije BiH 45/10 (29 July 2010), in force on the "
    "day after publication (čl. 41). It governs the pay and allowances of the police officers of the Federation's interior "
    "bodies, and (čl. 31 to 35) sets the frame for the cantons' own rules on the pay of cantonal police officers.",
    "Text: the Government of FBiH's old register of laws, Bosnian page (fbihvlada.gov.ba/bosanski/zakoni/2010/zakoni/"
    "39bos.html), its copy of the law as published, not a gazette page. The numbers of every article agree with the "
    "register's Croatian page (39hrv.html).",
    "Constitutional Court of FBiH: U-36/11 (17 April 2012) found that the words 'te primjena ovog zakona u kantonima' in čl. 1 "
    "and čl. 31 to 35 are not contrary to the Constitution: the law gives the cantons a frame of principles only, and čl. 34 "
    "leaves the amount of the supplements and allowances to the cantonal government.",
    "Amendment check: the act lists of Službene novine FBiH 2010–2026 on sluzbenilist.ba (gazette_toc.py, 22 December 2026) "
    "show no amending act and no act that repeals the law; six issues list no act and stay unchecked (72/12, 90/18, 59/19, 61/19, "
    "4/22, 5/22). A working group for amendments (12/22, 17/22) led to no act in the lists; the Government's consents to the "
    "agreements on the base (33/22, 101/22, 8/24, 7/25, 8/26) show the law applied in 2026.",
    "Paragraphs are not numbered; the act cites them by position ('stava 1. ovog člana'), so 'st. P' is the P-th "
    "paragraph. The pay table of čl. 9 is one row per line, the cells joined by ' | '. The section titles of part IV are "
    "numbered on the page only in part ('3.', '4.', '6.', '9.', '10.'); each stands over the articles that follow it.",
    "čl. 24: the Bosnian page runs its two paragraphs together; they are split before 'Pravo na regres iz stava 1. ovog "
    "člana', as the Croatian page prints them and as the words need.",
    "Kept as published: 'transparetnost' (čl. 4), 'netoiznosu' (čl. 5), 'sližbenika' (čl. 10 st. 1), 'kantonalnihministarstava' "
    "(čl. 32), a decimal point in the coefficients (čl. 9), the first two items of čl. 38 numbered and the other three not; "
    "čl. 19 st. 3 cites the funeral costs 'iz stava 1.' and st. 5 the allowance 'iz stava 2.'.",
]

POLICE_PAY_SECTIONS = {
    "14": "Naknada zbog bolesti ili invalidnosti",
    "16": "Naknada za prekovremeni rad, rad u neradne dane, noćni rad i rad u dane državnih praznika",
    "17": "3. Naknada za privremeni interni premještaj",
    "18": "4. Otpremnina u slučaju otpusta zbog viška policijskih službenika",
    "19": "Naknada za troškove sahrane i za slučaj smrti",
    "21": "6. Pravo na osiguranje od posljedica nesretnog slučaja",
    "22": "Troškovi javnog prijevoza na posao i sa posla",
    "23": "Naknada za obrok (bonovi za ručak)",
    "24": "9. Regres",
    "25": "10. Otpremnina",
    "26": "Naknada za službeni put",
    "27": "Naknada za odvojeni život od porodice i smještaj u mjestu rada",
    "28": "Druge naknade",
}
POLICE_PAY_PARTS = {
    "1": "I - OSNOVNE ODREDBE", "5": "II - PLAĆE I DODACI", "12": "III - OBRAČUN I ISPLATA PLAĆE", "13": "IV – NAKNADE",
    "29": "V - DONOŠENJE RJEŠENJA I PRAVILNIKA O PLAĆAMA", "31": "VI - PRIMJENA ZAKONA U KANTONIMA",
    "36": "VII - NADZOR NAD PRIMJENOM OVOG ZAKONA", "37": "VIII - KAZNENE ODREDBE", "39": "IX - PRIJELAZNE I ZAVRŠNE ODREDBE",
}


ITEM_BREAK = " ¶ "


def read_police_pay(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The page's lines without the division and section titles (fix_police_pay sets them), the table of čl. 9 one row per
    line, čl. 24 in its two paragraphs, the unlabelled items of čl. 38 marked."""
    lines = procurement.reader(act)(labour_bylaws.source(act, offline))
    for titles in (POLICE_PAY_SECTIONS, POLICE_PAY_PARTS):   # a section title stands right above its article
        for number, title in titles.items():
            i = lines.index(f"Član {number}.")
            if number == "1":
                continue   # act["start"]
            if lines[i - 1] != title:
                raise SystemExit(f"{act['slug']}: {title!r} is not above čl. {number}: {lines[i - 1]!r}")
            del lines[i - 1]
    i, j = lines.index("PLATNI RAZRED"), lines.index("Član 10.")
    cells = lines[i:j]
    if len(cells) != 36:
        raise SystemExit(f"{act['slug']}: the table of čl. 9 has {len(cells)} cells, not 12 rows of 3")
    lines[i:j] = [" | ".join(cells[k:k + 3]) for k in range(0, 36, 3)]
    second = " Pravo na regres iz stava 1. ovog člana"
    k = next(k for k, line in enumerate(lines) if second in line)
    lines[k:k + 1] = [part.strip() for part in lines[k].replace(second, "\n" + second).split("\n")]
    for item in ("ne donese rješenje o plaći", "odredi naknade suprotno", "ne donese pravilnik"):   # unlabelled items of čl. 38
        k = next(k for k, line in enumerate(lines) if line.startswith(item) and k > lines.index("Član 38."))
        lines[k - 1:k + 1] = [lines[k - 1] + ITEM_BREAK + lines[k]]   # keeps unwrap() from joining them by a space
    return lines, []


def fix_police_pay(act: dict, articles: list[dict]) -> list[str]:
    """Sets the titles taken out by read_police_pay; keeps the table and the lists without labels in one paragraph."""
    part = section = None
    for a in articles:
        number = a["article"].removeprefix("čl. ")
        if number in POLICE_PAY_PARTS:
            part, section = POLICE_PAY_PARTS[number], None
        section = POLICE_PAY_SECTIONS.get(number, section)
        body = a["paragraphs"]
        if number in ("2", "4", "9", "37", "38", "40"):   # one sentence and its list or table
            body = ["\n".join(body).replace(ITEM_BREAK, "\n")]
        a.clear()
        a.update({"article": f"čl. {number}", "part": part, **({"section": section} if section else {}), "paragraphs": body})
    return []


ACTS = {
    "civil-service": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o državnoj službi u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 29/03, 23/04, 39/04, 54/04, 67/05, 8/06, 4/12",
        "url": REGISTER + "2003/zakoni/34bos.htm",
        "published": {"issue": "29/03", "date": "2003-06-30",
                      "source": "act list of Službene novine FBiH 29/03 on sluzbenilist.ba (gazette_toc.py, MH-792)"},
        "reader": "fbih_register",
        "read": read_service,
        "fix": fix_service,
        "start": "POGLAVLJE I. - OSNOVNE ODREDBE",
        "end_line": "Predsjedavajući",
        "layout": {"numbered_paragraphs": True, "title_below": True},
        "amendments": [
            {"act": "54/04", "file": "54-04.html", "url": REGISTER + "2004/zakoni/38bos.htm"},
            {"act": "39/04", "file": "39-04.html", "url": REGISTER + "2004/zakoni/28bos.htm"},
            {"act": "67/05", "file": "67-05.html", "url": REGISTER + "2005/zakoni/35bos.htm"},
            {"act": "8/06", "file": "8-06.html", "url": REGISTER + "2006/zakoni/8bos.htm"},
            {"act": "4/12", "file": "4-12.html", "url": REGISTER + "2012/zakoni/3.html"},
        ],
        "also": [
            "https://www.ohr.int/odluka-kojom-se-donosi-zakon-o-izmjenama-i-dopunama-zakona-o-drzavnoj-sluzbi-u-federaciji-bosne-i-hercegovine-2/",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=135",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=95",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=419",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=588",
            REGISTER + "2015/zakoni/27.html",
            REGISTER + "2010/zakoni/35bos.html",
        ],
        "notes": SERVICE_NOTES,
    },
    "employees": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine",
        "title": "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 49/05, 103/21",
        "url": REGISTER + "2005/zakoni/32bos.htm",
        "published": {"issue": "49/05", "date": "2005-08-08",
                      "source": "act list of Službene novine FBiH 49/05 on sluzbenilist.ba (gazette_toc.py, MH-792)"},
        "reader": "fbih_register",
        "start": "I. OSNOVNE ODREDBE",
        "end_line": "PREDSJEDAVAJUĆI PREDSJEDAVAJUĆI",
        "layout": {"line_paragraphs": True},
        "amendments": [
            {"act": "103/21", "file": "103-21.pdf",
             "url": PARLIAMENT + "Usvojeni%20materijali_2021/Zakon%20o%20izmjenama%20i%20dopuni%20Zakona%20o%20namjestenicima-bos.pdf"},
        ],
        "also": ["https://www.mup.bpkg.gov.ba/media/uploads_mup/2017/08/namjestenici.pdf",
                 "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=588",
                 REGISTER + "2010/zakoni/35bos.html"],
        "notes": EMPLOYEE_NOTES,
    },
    "pay": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-placama-i-naknadama-u-organima-vlasti-federacije-bosne-i-hercegovine",
        "title": "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 45/10, 111/12, 20/17",
        "url": REGISTER + "2010/zakoni/35bos.html",
        "published": {"issue": "45/10", "date": "2010-07-29",
                      "source": "act list of Službene novine FBiH 45/10 on sluzbenilist.ba (gazette_toc.py, MH-864)"},
        "reader": "fbih_register",
        "read": read_pay,
        "fix": fix_pay,
        "parts": {"čl. 57": "V - PRIMJENA ZAKONA U KANTONIMA, OPĆINAMA I GRADOVIMA U FEDERACIJI",
                  "čl. 64": "VI - NADZOR NAD PRIMJENOM OVOG ZAKONA", "čl. 65": "VII- KAZNENE ODREDBE",
                  "čl. 66": "VIII - PRIJELAZNE I ZAVRŠNE ODREDBE"},
        "start": "I – OSNOVNE ODREDBE",
        "end_line": "PREDSJEDAVAJUĆI",
        "layout": {"line_paragraphs": True, "title_below": True},
        "amendments": [
            {"act": "111/12", "file": "111-12.html", "url": REGISTER + "2012/zakoni/40bos.html"},
            {"act": "20/17", "file": "20-17.html", "url": REGISTER + "2017/zakoni/6.html"},
        ],
        "also": [
            REGISTER + "2010/zakoni/35hrv.html",
            REGISTER + "2012/zakoni/40hrv.html",
            REGISTER + "2017/zakoni/6h.html",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=234",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=588",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=684",
            "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=796",
        ],
        "notes": PAY_NOTES,
    },
    "police-pay": {
        "jurisdiction": "fbih",
        "slug": "zakon-o-placama-i-naknadama-policijskih-sluzbenika-federacije-bosne-i-hercegovine",
        "title": "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 45/10",
        "url": REGISTER + "2010/zakoni/39bos.html",
        "published": {"issue": "45/10", "date": "2010-07-29",
                      "source": "act list of Službene novine FBiH 45/10 on sluzbenilist.ba (gazette_toc.py, MH-896)"},
        "reader": "fbih_register",
        "read": read_police_pay,
        "fix": fix_police_pay,
        "start": "I - OSNOVNE ODREDBE",
        "end_line": "PREDSJEDAVAJUĆI",
        "layout": {"line_paragraphs": True},
        "dash_space": True,
        "amendments": [],
        "also": [REGISTER + "2010/zakoni/39hrv.html", "https://www.ustavnisudfbih.ba/bs/open_page_nw.php?l=bs&pid=240"],
        "notes": POLICE_PAY_NOTES,
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
