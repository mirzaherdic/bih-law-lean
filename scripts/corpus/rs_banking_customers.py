#!/usr/bin/env python3
"""Ingests the RS Banking Agency's decisions on customers, reports, ICT, the ombudsman and the IRB (MH-3130).

  rs_banking_customers.py [--only KEY] [--offline]

Same source and machinery as banking_bylaws.py: the PDFs the Агенција за банкарство Републике Српске posts on abrs.ba. Scans
are read from scripts/corpus/transcribed/rs-abrs-*.txt; amending decisions are applied by amend.py from
scripts/corpus/amendments/rs-<slug>.json. The source record is corpus/sources/rs--banking.md. Standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import banking_bylaws as bb  # noqa: E402
import procurement  # noqa: E402

TRANSCRIBED = Path(__file__).resolve().parent / "transcribed"
TOC = ("issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, "
       "MH-3130)")
TOC_NOTE = ("Amendments: the tables of contents of Službeni glasnik Republike Srpske 2017–2026 (gazette_toc.py --gazette rs, "
            "issuing body Агенција за банкарство Републике Српске, read 2026-12-31, MH-3130; issues 2018/055, 2018/110, "
            "2020/113, 2021/003, 2022/116, 2024/074 and 2024/104 list no act and were not conclusive) list {}; the "
            "Agency's page lists the same.")
NONE = "no act amending this one"
UO = "Act of the Управни одбор of the Агенција за банкарство Републике Српске: "
PAGE = "https://abrs.ba/category/podzakonski-akti/pod-banke/"
SCAN = ("Text: the Agency's PDF of the decision as adopted (abrs.ba, {}), not the gazette page: Službeni glasnik Republike "
        "Srpske has no free act text. Not compared with the gazette.")


def lines_of(name: str) -> list[str]:
    """The lines of a transcription without its header and page marks."""
    return [line for line in (TRANSCRIBED / name).read_text(encoding="utf8").split("\n")
            if line.strip() and not line.startswith(("#", "=== str. "))]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """banking_bylaws.agency_fix, then the entry of an annex the act makes part of itself ("entry")."""
    notes = bb.agency_fix(act, articles)
    for a in articles if act.get("first_part") else []:   # the splitter drops a first division right under the act's title
        if a["article"] == act["first_part"][1]:
            break
        if a["article"] != "preambula":
            rest = {k: a.pop(k) for k in list(a) if k != "article"}
            a.update(part=act["first_part"][0], **rest)
    if act.get("entry"):
        articles.append(act["entry"])
    return notes


def decision(slug: str, title: str, gazette: str, date: str, url: str, start: str, end: str, drop: list, notes: list,
             amended: str = NONE, **more) -> dict:
    layout = {"preamble_start": start.split(" ")[0] + " основу", **more.pop("layout", {})}
    act = {"jurisdiction": "rs", "rank": "bylaw", "slug": slug, "title": title,
           "gazette": f"Službeni glasnik Republike Srpske {gazette}",
           "published": {"issue": gazette.split(",")[0], "date": date, "source": TOC},
           "url": bb.ABRS + url, "read": bb.agency_read, "fix": fix, "start": start, "end": end, "drop": drop,
           "layout": layout, "amendments": [], "also": [PAGE], "notes": list(notes)}
    act.update(more)
    source = SCAN if act.get("transcription") else bb.ABRS_SOURCE
    act["notes"] += [source.format("PDF /wp-content/uploads/" + url), TOC_NOTE.format(amended)]
    return act


def amendment(number: str, url: str, transcription: str) -> dict:
    return {"act": number, "file": number.replace("/", "-") + ".pdf", "url": bb.ABRS + url,
            "transcription": "\n".join(lines_of(transcription))}


TITLE = "О Д Л У К У"
PARTS = ("It binds banks with their seat in RS and the organisational parts in RS of banks from FBiH and Brčko District.")
FORM = ("Прилог 1 (the layout of the document, posted apart as a PDF) is not ingested: it is a form to fill in; the decision "
        "calls it its integral part ('саставни је дио ове одлуке').")

ACTS: dict[str, dict] = {
    "complaints": decision(
        "odluka-o-uslovima-i-nacinu-ostvarivanja-zastite-prava-klijenta-i-postupanja-banke-po-prigovoru-klijenta",
        "Одлука о условима и начину остваривања заштите права клијента и поступања банке по приговору клијента",
        "4/18, 1/23", "2018-01-17", "2023/10/OdlPrigKlijenata.pdf", "На основу члана 125. став 4.", "Број: УО-357/17",
        [(TITLE, "Предмет одлуке")],
        [UO + "УО-357/17 of 28 December 2017 under Zakon o bankama Republike Srpske čl. 125 st. 4 and čl. 162 st. 9; Službeni "
         "glasnik Republike Srpske 4/18 (17. 1. 2018); in force on the eighth day after publication. It replaced the decision "
         "58/10, except its čl. 9 for the reports of 2017 (čl. 10).",
         "Not an official consolidated text: the Одлука о измјенама … (УО-398/22 of 27 December 2022; 1/23, 5. 1. 2023; in force "
         "on the eighth day after publication), a one-page scan, applied by scripts/corpus/rs_banking_customers.py (amend.py): "
         "in čl. 6 st. 5 the words on legal advice and 'the comma' are deleted (the comma read as the one after 'клијента'), "
         "in čl. 6 st. 7 the bank's deadline goes from 30 to 15 days."],
        amended="only the amending decision 1/23", join_preamble=True,
        layout={"title_above": True}, heading_from_preamble=("čl. 1", "Предмет одлуке"),
        amendments=[amendment("1/23", "2023/10/Izm1OdlPostupanjuBankePrigovor.pdf", "rs-abrs-1-23-prigovor-izmjena.txt")]),
    "effective-rate": decision(
        "odluka-o-jedinstvenom-nacinu-obracuna-i-iskazivanja-efektivne-kamatne-stope-na-kredite-i-depozite",
        "Одлука о јединственом начину обрачуна и исказивања ефективне каматне стопе на кредите и депозите",
        "75/17", "2017-08-10", "2023/10/OdlJedNacObrIskEKSKredDep.pdf", "На основу члана 144. став 7.", "Број: УО-287/17",
        [(TITLE, "Члан 1.")],
        [UO + "УО-287/17 of 25 July 2017 under Zakon o bankama Republike Srpske čl. 144 st. 7 and čl. 291; Službeni glasnik "
         "Republike Srpske 75/17 (10. 8. 2017); in force on the eighth day after publication. It replaced 15/12. " + PARTS,
         "The Agency's Упутство for its application (čl. 9: the method of calculation and the least content of the repayment "
         "plan; /wp-content/uploads/2023/10/UputEKSBanke.pdf) is not ingested."],
        join_preamble=True),
    "early-repayment": decision(
        "odluka-o-uslovima-prijevremene-otplate-kredita-fizickih-lica-koji-nisu-namijenjeni-njihovoj-poslovnoj-ili-drugoj-"
        "komercijalnoj-djelatnosti",
        "Одлука о условима пријевремене отплате кредита физичких лица који нису намијењени њиховој пословној или другој "
        "комерцијалној дјелатности",
        "74/17", "2017-08-07", "2023/10/OdlUslPrijevrOtplKredFizLicaZaNekomercAkt.pdf", "На основу члана. 151.",
        "Број: УО-288/17", [(TITLE, "Члан 1.")],
        [UO + "УО-288/17 of 25 July 2017 under Zakon o bankama Republike Srpske čl. 151 and 291; Službeni glasnik Republike "
         "Srpske 74/17 (7. 8. 2017); in force on the eighth day after publication. It replaced 15/12. " + PARTS]),
    "register": decision(
        "odluka-o-evidenciji-banaka", "Одлука о евиденцији банака", "74/17", "2017-08-07", "2023/10/OdlEvidBanaka.pdf",
        "На основу члана 27. и 291.", "Број: УО-289/17", [(TITLE, "Члан 1.")],
        [UO + "УО-289/17 of 25 July 2017 under Zakon o bankama Republike Srpske čl. 27 and 291; Službeni glasnik Republike "
         "Srpske 74/17 (7. 8. 2017); in force eight days after publication (čl. 8: 'осам дана од дана објављивања')."]),
    "assets": decision(
        "odluka-o-izjavi-o-imovinskom-stanju-clanova-uprave-i-nadzornog-odbora-banke",
        "Одлука о изјави о имовинском стању чланова управе и надзорног одбора банке",
        "116/17, 62/21", "2017-12-25", "2023/10/OdlImovStanjuClanUpraveNO.pdf", "На основу члана 75. став 5.",
        "Број: УО-328/17", [(TITLE, "Члан 1.")],
        [UO + "УО-328/17 of 11 December 2017 under Zakon o bankama Republike Srpske čl. 75 st. 5; Službeni glasnik Republike "
         "Srpske 116/17 (25. 12. 2017); in force on the eighth day after publication. It replaced 12/03.",
         "Not an official consolidated text: the Одлука о измјенама … (УО-238/21 of 15 June 2021; 62/21, 5. 7. 2021; in force on "
         "the eighth day after publication), a one-page scan, applied by scripts/corpus/rs_banking_customers.py (amend.py): new "
         "čl. 4 and čl. 5 st. 3.",
         "The form 'Изјава о имовинском стању' printed after the signature of 116/17 is left out: since 62/21 the content of the "
         "statement is the Прилог 1 on the Agency's site (/wp-content/uploads/2026/12/Izjava_o_imovinskom_stanju_organa_banke."
         "pdf, read 2026-12-31: assets, income, debts and shares of the member and of the close family), a form, not ingested."],
        amended="only the amending decision 62/21",
        amendments=[amendment("62/21", "2023/10/IzmOdlIzjavaImovinStanju.pdf", "rs-abrs-62-21-imovinsko-stanje-izmjena.txt")]),
    "reports": decision(
        "odluka-o-obliku-i-sadrzaju-izvjestaja-koje-banke-dostavljaju-agenciji-za-bankarstvo-republike-srpske",
        "Одлука о облику и садржају извјештаја које банке достављају Агенцији за банкарство Републике Српске",
        "120/21, 74/22", "2021-12-30", "2023/10/OdlOblSadrIzvjestajaBanaka.pdf", "На основу члана 179. став 4.",
        "Број: УО-285/21", [(TITLE, "Предмет")],
        [UO + "УО-285/21 of 27 December 2021 under Zakon o bankama Republike Srpske čl. 179 st. 4; Službeni glasnik Republike "
         "Srpske 120/21 (30. 12. 2021); in force on the eighth day after publication. It replaced 116/17, 109/19 and 73/21 "
         "(čl. 4).",
         "Not an official consolidated text: the decision УО-363/22 of 28 July 2022 (74/22, 5. 8. 2022; in force on the eighth "
         "day after publication), a one-page scan, applied by scripts/corpus/rs_banking_customers.py (amend.py): new čl. 2 st. 1 "
         "tač. 8 and čl. 3 st. 1 and 3; the liquidity reports of tač. 8 are due from the reporting date 31. 12. 2022. The "
         "amended čl. 3 st. 3 cites 'подтачка 5.-7. и 9.-10' of tač. 8.",
         "Kept as printed: čl. 2 st. 2 'из става 1. ове одлуке' (for 'овог члана'), čl. 3 st. 1, 2 and 7 'члана 2. став 1. тачка "
         "… овог члана'; 74/22 opens the new čl. 3 st. 1 with a quotation mark it never closes.",
         "The forms (Excel workbooks on the Agency's site) are not ingested."],
        amended="only the amending decision 74/22", transcription="rs-abrs-120-21-izvjestaji.txt",
        layout={"title_above": True}, heading_from_preamble=("čl. 1", "Предмет"),
        amendments=[amendment("74/22", "2023/10/Izm1OdlOblSadrIzvjestajaBanakaN.pdf", "rs-abrs-74-22-izvjestaji-izmjena.txt")]),
    "interbank-fees": decision(
        "odluka-o-sadrzaju-rokovima-i-nacinu-dostavljanja-podataka-o-medjubankarskim-naknadama",
        "Одлука о садржају, роковима и начину достављања података о међубанкарским накнадама",
        "74/22", "2022-08-05", "2023/10/OdlDostPodOMedjubankNaknadama.pdf", "На основу члана 5. став 1.", "Број: УО-359/22",
        [(TITLE, "Члан 1.")],
        [UO + "УО-359/22 of 28 July 2022 under Zakon o međubankarskim naknadama kod platnih transakcija na osnovu platnih "
         "kartica 38/22 čl. 5 st. 9; Službeni glasnik Republike Srpske 74/22 (5. 8. 2022); in force on the eighth day after "
         "publication; first reports as of 31. 12. 2022. " + PARTS + " The form НАК-1 (Excel) is not ingested."],
        transcription="rs-abrs-74-22-medjubankarske.txt"),
    "services-list": decision(
        "odluka-o-utvrdjivanju-liste-najreprezentativnijih-usluga-povezanih-sa-platnim-racunom",
        "Одлука о утврђивању листе најрепрезентативнијих услуга повезаних са платним рачуном",
        "74/22", "2022-08-05", "2023/10/OdlUtvrdjListeNajreprezUslugaPovSaPlatniRacunom.pdf", "На основу члана 5. став 1.",
        "Број: УО-360/22", [(TITLE, "Члан 1.")],
        [UO + "УО-360/22 of 28 July 2022 under Zakon o unutrašnjem platnom prometu čl. 7a (printed '2/12'; the law is 52/12); "
         "Službeni glasnik Republike Srpske 74/22 (5. 8. 2022); in force on the eighth day after publication. " + PARTS,
         "Прилог 1, the list of ten services with their definitions, which binds the banks' wording (čl. 3 and 6), is the entry "
         "'Prilog 1': the Agency's separate PDF (text layer), a paragraph per row, its cells joined by ' | '. "
         "The first line is the table's header."],
        transcription="rs-abrs-74-22-lista-usluga.txt",
        also=[PAGE, bb.ABRS + "2023/10/Prilog1OdlUtvrdjListeNajreprezUslugaPovSaPlatniRacunom.pdf"],
        entry={"article": "Prilog 1", "heading": "Листа најрепрезентативнијих услуга повезаних са платним рачуном за кориснике "
               "финансијских услуга", "paragraphs": lines_of("rs-abrs-74-22-lista-prilog-1.txt")}),
    "fee-overview": decision(
        "odluka-o-utvrdjivanju-sadrzaja-informativnog-pregleda-usluga-i-naknada-povezanih-sa-platnim-racunom",
        "Одлука о утврђивању садржаја информативног прегледа услуга и накнада повезаних са платним рачуном",
        "74/22", "2022-08-05", "2023/10/OdlUtvrdjInformPreglUslNaknPovSaPlatRacunom.pdf", "На основу члана 5. став 1.",
        "Број: УО-361/22", [(TITLE, "Члан 1.")],
        [UO + "УО-361/22 of 28 July 2022 under Zakon o unutrašnjem platnom prometu čl. 7b and 7g (printed '2/12'; the law is "
         "52/12); Službeni glasnik Republike Srpske 74/22 (5. 8. 2022); in force on the eighth day after publication. " + PARTS,
         FORM, "Kept as printed: 'најрепрезентативнјих' (čl. 1 st. 2), 'Банка је дужна је да' (čl. 3 st. 2), 'накандама', "
         "'повезне' (čl. 5 st. 1)."],
        transcription="rs-abrs-74-22-informativni-pregled.txt"),
    "fee-report": decision(
        "odluka-o-utvrdjivanju-forme-i-sadrzaja-izvjestaja-o-naknadama-za-usluge-povezane-sa-platnim-racunom",
        "Одлука о утврђивању форме и садржаја извјештаја о накнадама за услуге повезане са платним рачуном",
        "74/22", "2022-08-05", "2023/10/OdlSadrzajFormaIzvjNaknPovSaPlatnimRacunom.pdf", "На основу члана 5. став 1.",
        "Број: УО-362/22", [(TITLE, "Члан 1.")],
        [UO + "УО-362/22 of 28 July 2022 under Zakon o unutrašnjem platnom prometu čl. 7v (printed '2/12'; the law is 52/12); "
         "Službeni glasnik Republike Srpske 74/22 (5. 8. 2022); in force on the eighth day after publication. " + PARTS, FORM],
        transcription="rs-abrs-74-22-izvjestaj-o-naknadama.txt"),
    "ombudsman-procedure": decision(
        "pravila-postupanja-ombudsmana-za-bankarski-sistem-republike-srpske-po-obavjestenju-ili-prigovoru-korisnika-"
        "finansijskih-usluga",
        "Правила поступања Омбудсмана за банкарски систем Републике Српске по обавјештењу или приговору корисника "
        "финансијских услуга",
        "76/17", "2017-08-14", "2023/11/PravilaZaPostOmb.pdf", "На основу члана 16. а у вези", "Број: УО-291/17",
        [("П Р А В И Л А", "I – ОСНОВНЕ ОДРЕДБЕ")],
        [UO + "УО-291/17 of 25 July 2017 under Zakon o Agenciji za bankarstvo Republike Srpske čl. 16 with čl. 5 st. 1 tač. i and "
         "Zakon o bankama Republike Srpske čl. 162 st. 9; Službeni glasnik Republike Srpske 76/17 (14. 8. 2017); in force on the "
         "eighth day after publication. They replaced 111/11 (čl. 26).",
         "The form printed after the signature, which čl. 11 st. 2 makes part of the rules, is the entry 'Obrazac'; its lines "
         "'ПРИЛОГ: 1 … 6' are blanks for attachments.",
         "Kept as printed: 'Обудсман' (čl. 4 st. 4), 'Присусутво' (čl. 16 st. 2)."],
        also=["https://abrs.ba/akti/"], layout={"title_above": True},
        keep_lines=["Равноправност", "Добровољност", "Повјерљивост", "Неформалност"],
        entry={"article": "Obrazac", "heading": "Приједлог за посредовањe у мирном рјешавању спорног односа", "paragraphs": [
            "1. Име, презиме и адреса / Пословно име и сједиште предлагача\nКонтакт особа\nКонтакт телефон",
            "2. Име, презиме и адреса / Пословно име и сједиште друге стране у спорном односу\nКонтакт телефон",
            "3. Предмет спорног односа (Описати спор о којем је ријеч)",
            "ПРИЛОГ:\n1 2 3 4 5 6",
            "Стављам овај приједлог Омбудсману за банкарски систем у саставу Агенције за банкарство Републике Српске ради "
            "достављања другој страни и даљег поступања.",
            "Мјесто:\nДатум:\nПОТПИС",
            "Напомена: Ова исправа сачињена је искључиво за потребе поступка посредовања и повјерљиве је природе."]}),
    "ombudsman": decision(
        "pravilnik-o-ombudsmanu-za-bankarski-sistem-republike-srpske",
        "Правилник о Омбудсману за банкарски систем Републике Српске",
        "52/26", "2026-06-10", "2026/06/PravilnikOmbBankSistRS08062026n.pdf", "На основу чл. 15. и 20.", "Број: УО-279/26",
        [("ПРАВИЛНИК", "I - ОПШТЕ ОДРЕДБЕ")],
        [UO + "УО-279/26 of 8 June 2026 under Zakon o Agenciji za bankarstvo Republike Srpske čl. 15 and 20; Službeni glasnik "
         "Republike Srpske 52/26 (10. 6. 2026); in force on the eighth day after publication. It replaced the rulebook УО 209/16 "
         "of 17. 6. 2016 (51/16, 22. 6. 2016; čl. 12), whose wording it mostly repeats.",
         "The articles number no paragraphs: each paragraph the act prints is one entry of 'paragraphs'.",
         "Kept as printed: '63//17' (preamble)."],
        also=["https://abrs.ba/akti/"], transcription="rs-abrs-52-26-ombudsman.txt", layout={"line_paragraphs": True}),
    "ict": decision(
        "odluka-o-upravljanju-informacionim-sistemom-i-rizicima-informacione-i-komunikacione-tehnologije-u-banci",
        "Одлука о управљању информационим системом и ризицима информационе и комуникационе технологије у банци",
        "42/25", "2025-05-20", "2025/05/OdlUprInfSistBanke13052025.pdf", "На основу члана 5. став 1.", "Број: УО-159/25",
        [(TITLE, "I ОПШТЕ ОДРЕДБЕ")],
        [UO + "УО-159/25 of 13 May 2025 under Zakon o Agenciji za bankarstvo Republike Srpske čl. 5, 20 and 37; Službeni glasnik "
         "Republike Srpske 42/25 (20. 5. 2025); in force on the eighth day after publication, applied from 1 April 2026; from "
         "then the decision 116/17 on information systems ceased to apply (čl. 54). It binds banks with their seat in RS that "
         "hold the Agency's licence (čl. 1 st. 2).",
         "The Agency's instructions under čl. 53 (five of 30. 10. 2025, /wp-content/uploads/2025/10/D19_… to D23_….pdf) are not "
         "ingested.",
         "Kept as printed: 'IKT' in Latin letters (čl. 2 tač. 5 and 28, čl. 8 st. 2), single Latin letters inside Cyrillic "
         "words; the end of čl. 46 st. 1 tač. 3 without a space."],
        first_part=("I ОПШТЕ ОДРЕДБЕ", "čl. 3"), join_lower=True, append_lines=["15. и 16. Одлуке о управљању"], layout={"title_above": True}),
    "irb-supervision": decision(
        "odluka-o-nacinu-provodjenja-nadzora-nad-obavljanjem-djelatnosti-primanja-novcanih-depozita-i-obavljanja-platnog-"
        "prometa-investiciono-razvojne-banke-republike-srpske",
        "Одлука о начину провођења надзора над обављањем дјелатности примања новчаних депозита и обављања платног промета "
        "Инвестиционо-развојне банке Републике Српске",
        "43/25", "2025-05-23", "2025/05/OdlNacinProvodjenjaNadzoraIRB23052025.pdf", "На основу чл. 5. став 1.",
        "Број: УО-168/25", [(TITLE, "Члан 1.")],
        [UO + "УО-168/25 of 23 May 2025 under Zakon o Investiciono-razvojnoj banci Republike Srpske čl. 20 st. 2 (56/06, 28/13, "
         "63/24) and Zakon o Agenciji za bankarstvo Republike Srpske; Službeni glasnik Republike Srpske 43/25 (23. 5. 2025, whose "
         "table of contents writes 'спровођења'); in force on the eighth day after publication. It binds the separate "
         "organisational part of the Investment-Development Bank that takes deposits and carries out payments (čl. 1 st. 2)."],
        sections=True, layout={"title_above": True},
        replace_lines=[
            {"first": "3. Управни и прекршајни поступак Управни", "last": "3. Управни", "count": 1,
             "lines": ["3. Управни и прекршајни поступак", "Управни поступак"],
             "why": "The text layer runs the title of čl. 14 into the section title above it; split."},
            {"first": "4. Прелазне и завршне одредбе Прелазне", "last": "4. Прелазне", "count": 1,
             "lines": ["4. Прелазне и завршне одредбе", "Прелазне и завршне одредбе"],
             "why": "The text layer runs the title of čl. 16 into the section title above it; split."}]),
    "irb-consent": decision(
        "odluka-o-izdavanju-saglasnosti-dozvole-investiciono-razvojnoj-banci-republike-srpske-za-obavljanje-platnog-prometa-"
        "i-primanje-novcanih-depozita",
        "Одлука о издавању сагласности/дозволе Инвестиционо-развојној банци Републике Српске за обављање платног промета и "
        "примање новчаних депозита",
        "43/25", "2025-05-23", "2025/05/OdlZaIzdavanjeSaglIRB23052025.pdf", "На основу члана 5. став 1.", "Број: УО-169/25",
        [("ОДЛУКУ", "Члан 1.")],
        [UO + "УО-169/25 of 23 May 2025 under Zakon o bankama Republike Srpske čl. 4 st. 2 and Zakon o Investiciono-razvojnoj "
         "banci Republike Srpske čl. 20 st. 2; Službeni glasnik Republike Srpske 43/25 (23. 5. 2025); in force on the eighth day "
         "after publication."],
        transcription="rs-abrs-43-25-irb-saglasnost.txt"),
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
