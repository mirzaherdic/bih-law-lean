#!/usr/bin/env python3
"""Ingests the RS Banking Agency's decisions on risks, capital assessment, supervision and groups, part 1 (MH-3158).

  python3 scripts/corpus/rs_banking_risks.py [--offline] [--only KEY]

Same source and machinery as banking_bylaws.py: the PDFs the Агенција за банкарство Републике Српске posts on abrs.ba
(WordPress categories 60, 61, 64). Scans are read from scripts/corpus/transcribed/rs-abrs-*.txt; amending decisions are
applied by amend.py from scripts/corpus/amendments/rs-<slug>.json. "patches" repair single places of a text layer (a title
run into the line above, a formula or table whose parts are scattered), each checked to occur once. The source record, also
on what the pages hold besides, is corpus/sources/rs--banking.md. --offline re-splits the originals in corpus/rs/<slug>/raw/.
Standard library only.
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import banking_bylaws as bb  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import rs_bank_restructuring  # noqa: E402,F401  (sets the curl fetch abrs.ba answers)
from rs_banking_customers import lines_of  # noqa: E402

TOC = ("issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, "
       "MH-3158)")
DATES = {"101/17": "2017-11-06", "89/17": "2017-09-27", "116/17": "2017-12-25", "117/17": "2017-12-27",
         "117/18": "2018-12-19", "48/19": "2019-06-12", "114/20": "2020-11-16", "127/20": "2020-12-24", "6/24": "2024-01-23",
         "45/24": "2024-05-28", "109/24": "2024-12-17", "96/25": "2025-11-07", "106/25": "2025-12-05", "9/26": "2026-02-06"}
PAGES = {"capital": "https://abrs.ba/wp-json/wp/v2/posts?categories=60&per_page=100",
         "risks": "https://abrs.ba/wp-json/wp/v2/posts?categories=61&per_page=100",
         "supervision": "https://abrs.ba/wp-json/wp/v2/posts?categories=64&per_page=100"}
CHECKED = ("Amendments: the tables of contents of Službeni glasnik Republike Srpske 2017–2026 (gazette_toc.py --gazette rs, titles "
           "matched on bank, risk, capital and outsourcing, read 2027-01-01, MH-3158; issues 2018/055, 2018/110, 2020/113, 2021/003, 2022/116, "
           "2024/074 and 2024/104 list no act and were not conclusive) list {}; the Agency's page lists the same.")
NONE = "no act amending or repealing this decision"
SOURCE = ("Text: the Agency's PDF of the decision as adopted by its Управни одбор (abrs.ba, {}), not the gazette page: Službeni "
          "glasnik Republike Srpske has no free act text. Not compared with the gazette.")
APPLIED = ("Not an official consolidated text: {} applied by scripts/corpus/rs_banking_risks.py (amend.py); each in force on the "
           "eighth day after publication.")
FORMULA = ("The text layer scatters the parts of the formula of {}; it was read on a pdf.js rendering of the page and is written on "
           "one line, fractions with '/' and a sum from i = 1 to n as '∑(i=1..n)'.")


def read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """banking_bylaws.agency_read on the PDF's lines after the act's "patches" (old lines, new lines)."""
    plain = labour_bylaws.text_lines

    def patched(one: dict, raw: bytes) -> list[str]:
        text = "\n" + "\n".join(plain(one, raw)) + "\n"
        for old, new in act.get("patches", []):
            if text.count(old) != 1:
                raise SystemExit(f"{act['slug']}: patch {old[:60]!r} found {text.count(old)} times")
            text = text.replace(old, new)
        return text.strip("\n").split("\n")

    labour_bylaws.text_lines = patched
    try:
        return bb.agency_read(act, offline)
    finally:
        labour_bylaws.text_lines = plain


def fix(act: dict, articles: list[dict]) -> list[str]:
    """banking_bylaws.agency_fix, then the annex the act makes part of itself ("entry")."""
    notes = bb.agency_fix(act, articles)
    if act.get("entry"):
        articles.append(act["entry"])
    return notes


def amending(number: str, url: str, transcription: str = "") -> dict:
    act = {"act": number, "file": number.replace("/", "-") + ".pdf", "url": bb.ABRS + url}
    if transcription:
        act["transcription"] = "\n".join(lines_of(transcription))
    return act


def decision(slug: str, title: str, issue: str, page: str, url: str, number: str, first: str, drop: str, notes: list,
             amendments: tuple = (), applied: str = "", amended: str = NONE, **more) -> dict:
    """One decision: 'first' is the title of čl. 1, printed above it; 'drop' the line that opens the decision's title."""
    act = {
        "jurisdiction": "rs", "rank": "bylaw", "slug": slug, "title": title,
        "gazette": "Službeni glasnik Republike Srpske " + ", ".join([issue, *(a["act"] for a in amendments)]),
        "published": {"issue": issue, "date": DATES[issue], "source": TOC},
        "url": bb.ABRS + url, "read": read, "fix": fix, "join_lower": True, "join_preamble": True, "cyrillic_headings": True,
        "start": "На основу ", "end": f"Број: {number}", "drop": [(drop, first or "Члан 1.")],
        "layout": {"preamble_start": "На основу", "title_above": True, **more.pop("layout", {})},
        "amendments": list(amendments), "also": [PAGES[page]],
        "notes": [*notes, SOURCE.format("PDF /wp-content/uploads/" + url), CHECKED.format(amended)],
    }
    if applied:
        act["notes"].insert(1, APPLIED.format(applied))
    if first:
        act["heading_from_preamble"] = ("čl. 1", first)
    act.update(more)
    return act


LAW = "Zakon o bankama Republike Srpske"
FORCE = "in force on the eighth day after publication"

OUTSOURCING_P15 = [
    "6) контролно окружење код пружаоца услуга и/или подизвођача путем непосредне провјере, гдје је то примјењиво, узимајући у "
    "обзир одредбе члана 12. ове одлуке.",
    "(3) Спољна ревизија банке дужна је узети у обзир екстернализоване активности и њихову значајност и утицај на пословање банке, "
    "те у складу с тим сачинити план ревизије и ефикаснији приступ ревизији.",
    "Ступање на снагу", "Члан 18.",
    "(1) Ова одлука ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске”.",
    "(2) Банке су дужне ускладити своје пословање са одредбама ове одлуке најкасније до 31.03.2021. године.",
    "(3) Банке су дужне ускладити постојеће уговоре о екстернализацији са одредбама ове одлуке до 31.12.2021. године.",
    "(4) Ступањем на снагу ове одлуке престаје да важи Одлука о управљању екстернализацијом („Службени гласник Републике Српске”, "
    "број 75/17).",
    "Број: УО-188/20"]
ILAAP_P7 = [
    "(3) Приручник садржи потпуне и ажурне податке о статусу пратеће документације (нпр. датум усвајања, датум примјене, датум "
    "посљедњих измјена или допуна, обим измјена или допуна у односу на претходни документ, датум посљедњег прегледа од стране "
    "интерне ревизије и слично).",
    "Улога контролних функција у ILAAP-у", "Члан 14.",
    "(1) Банка је дужна да у оквиру функције управљања ризицима проводи анализу, праћење и извјештавање о ILAAP-у, те провјеру и "
    "преиспитивање ILAAP-а и његових компонената.",
    "(2) Банка је дужна да у оквиру функције праћења усклађености пословања проводи провјеру усклађености ILAAP-а и његових "
    "компонената са законом, овом одлуком те интерним актима донесеним у складу са овом одлуком.",
    "(3) Банка је дужна да у оквиру функције интерне ревизије проводи оцјену ILAAP-а и његових компонената.",
    "(4) Контролне функције банке наведене у ст. 1. до 3. овог члана, дужне су да спроведу активности у вези с ILAAP-ом најмање "
    "једном годишње.",
    "Извјештавање Агенције", "Члан 15.",
    "(1) Банка је дужна доставити Агенцији Извјештај о ILAAP-у у штампаној и у електронској форми са стањем на дан 31.12. претходне "
    "године најкасније до 30.4. текуће године.",
    "(2) Садржај и форма Извјештаја о ILAAP-у утврђени су у Прилогу 1, који чини саставни дио ове одлуке.",
    "(3) Агенција има право затражити додатне информације и документацију у вези с ILAAP-ом поред оних достављених од стране банке.",
    "(4) Адекватност успостављеног ILAAP-а у банци предмет је супервизорског прегледа и оцјене, на основу којег Агенција по потреби "
    "доноси одлуку о даљим надзорним мјерама у складу са законским и подзаконским прописима Агенције.",
    "Информациона подршка ILAAP-у", "Члан 16.",
    "Банка је дужна да у оквиру стратегије развоја информационог система банке дефинише и адекватну информациону подршку ILAAP-у, "
    "која обезбјеђује свеобухватну, поуздану, благовремену и тачну обраду података, односно информациону основу за адекватно "
    "спровођење ILAAP-а и извјештавање Агенције о ILAAP-у.",
    "Ступање на снагу", "Члан 17.",
    "(1) Ова одлука ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске”.",
    "(2) Банка је дужна доставити Агенцији први Извјештај о ILAAP-у у штампаној и у електронској форми са стањем на дан 31.12.2019. "
    "године најкасније до 30.4.2020. године, а попратну документацију дужна је доставити у електронској форми.",
    "Број: УО-83/19"]


def scanned_page(page: int, lines: list[str]) -> str:
    return (f"Page {page} of the PDF is a scan with no text layer; it was rendered (pdf.js) and transcribed by hand ({len(lines)} "
            "lines, in scripts/corpus/rs_banking_risks.py).")


def sums(names: list[str]) -> str:
    return " + ".join(f"{n}ij / ∑(i=1..n) {n}ij" for n in names)


def scattered(names: list[str]) -> str:
    """The same quotients as the text layer gives them, a '+' line between two."""
    return "\n+\n".join(f"{n}𝑖𝑗 ∑ {n}𝑖𝑗\n𝑛 𝑖=1" for n in names)


DEPOSITS, TRANSFERS, SECURITIES = ["ДБНБИ", "КБНБИ", "НД"], ["ВМБПТ", "ДПС", "КПС"], ["ДХОВ", "ОНР", "ПНР"]
WEIGHTS = [   # Табела 1 of the methodology: criterion | weight | indicator | weight
    "Табела 1. Критеријуми, показатељи и пондери за утврђивање системски значајних банака",
    "Критеријуми | Пондер | Показатељи | Пондер",
    "Величина | 25% | Укупна изложеност (укупна нето билансна актива) | 25%",
    "Повезаност са осталим учесницима у финансијском сектору | 25% | Депозити домаћих банака, банкарских и небанкарских "
    "финансијских институција | 8,33%",
    "Повезаност са осталим учесницима у финансијском сектору | 25% | Кредити банкама, банкарским и небанкарским финансијским "
    "институцијама | 8,33%",
    "Повезаност са осталим учесницима у финансијском сектору | 25% | Неосигурани депозити (изузев депозита Владе, депозита домаћих "
    "банака и небанкарских финансијских институција) | 8,33%",
    "Замјењивост у финансијском сектору | 25% | Вриједност међубанкарских безготовинских платних трансакција | 8,33%",
    "Замјењивост у финансијском сектору | 25% | Депозити приватног сектора | 8,33%",
    "Замјењивост у финансијском сектору | 25% | Кредити приватног сектора | 8,33%",
    "Сложеност пословања | 25% | Дужничке хартије од вриједности (резиденти) | 8,33%",
    "Сложеност пословања | 25% | Обавезе према нерезидентима | 8,33%",
    "Сложеност пословања | 25% | Потраживања од нерезидената | 8,33%"]

ACTS: dict[str, dict] = {
    "fx": decision(
        "odluka-o-minimalnim-standardima-za-upravljanje-deviznim-rizikom-banaka",
        "Одлука о минималним стандардима за управљање девизним ризиком банака", "96/25", "risks",
        "2025/11/UO203OdlMinStandUprDevRiz04112025.pdf", "УО-203/25", "Предмет одлуке", "ОДЛУКУ",
        [f"Broj УО-203/25 of 4 November 2025 under {LAW} čl. 89 and 90; Službeni glasnik Republike Srpske 96/25; {FORCE}, applied "
         "'in accordance with čl. 292a st. 1' of that law (čl. 5 st. 1); from then the decision 12/03, 53/03, 85/04, 74/17, 56/20 "
         "ceases to apply."]),
    "irrbb": decision(
        "odluka-o-upravljanju-kamatnim-rizikom-u-bankarskoj-knjizi", "Одлука о управљању каматним ризиком у банкарској књизи",
        "6/24", "risks", "2024/01/OdlUprKamRizN.pdf", "УО-44/23", "Предмет одлуке", "ОДЛУКУ",
        [f"Broj УО-44/23 of 26 December 2023 under {LAW} čl. 89 and 90; {FORCE}, applied from 30 June 2025 (čl. 21); from then the "
         "decision 75/17 ceased to apply.",
         "The Agency's instruction on the standardised approaches (July 2024, changed on 6. 2. 2026) and the reporting forms are not "
         "ingested."],
        [amending("96/25", "2025/11/UO205Izm1OdlUprKamRizN04112025.pdf")],
        "the decision УО-205/25 of 4 November 2025 (96/25, applied from 31 December 2025)",
        "96/25 as the only act amending this decision, and none repealing it",
        sections=True, patches=[("\n1. Опште одредбе Предмет одлуке\n", "\n1. Опште одредбе\nПредмет одлуке\n")]),
    "ilaap": decision(
        "odluka-o-postupku-interne-procjene-adekvatnosti-likvidnosti-u-banci",
        "Одлука о поступку интерне процјене адекватности ликвидности у банци", "48/19", "risks",
        "2023/10/OdlInternaProcjenaAdekvLikvidnosti.pdf", "УО-83/19", "Предмет Одлуке", "О Д Л У К У",
        [f"Broj УО-83/19 of 28 May 2019 under {LAW} čl. 100; {FORCE} (čl. 17).", scanned_page(7, ILAAP_P7),
         "117/22 adds st. 2 and 3 to čl. 12 without numbering its one paragraph, which stands unnumbered before them.",
         "Прилог 1, the form and content of the report (čl. 15 st. 2), is the entry 'Prilog 1', one line per title, instruction or "
         "item. A footnote of its page 9 is left out of the entry: 'Банка обезбјеђује усклађеност и конзистентност између ILAAP-а и "
         "планова опоравка у погледу показатеља раног упозорења, показатеља ликвидности и процеса информисања и доношења одлука у "
         "случају достизања нивоа дефинисаних показатеља.'"],
        [amending("117/22", "2023/10/OdlukaDopunaOdlukeILAAP.pdf", "rs-abrs-117-22-ilaap-dopuna.txt"),
         amending("106/25", "2025/12/UO228Izm2OdlInternaProcjenaAdekvLikvidnosti03122025.pdf")],
        "the decisions УО-383/22 of 15 November 2022 (117/22, a one-page scan, transcribed) and УО-228/25 of 3 December 2025 "
        "(106/25)", "only the amending decisions 117/22 and 106/25",
        patches=[("\nПРИЛОГ 1.\nИЗВЈЕШТАЈ О ПОСТУПКУ ИНТЕРНЕ ПРОЦЈЕНЕ\nАДЕКВАТНОСТИ ЛИКВИДНОСТИ (ILAAP)\n",
                  "\n" + "\n".join(ILAAP_P7) + "\nПРИЛОГ 1. ИЗВЈЕШТАЈ О ПОСТУПКУ ИНТЕРНЕ ПРОЦЈЕНЕ АДЕКВАТНОСТИ ЛИКВИДНОСТИ (ILAAP)\n")],
        annexes=[("Prilog 1", "ПРИЛОГ 1. ИЗВЈЕШТАЈ О ПОСТУПКУ ИНТЕРНЕ ПРОЦЈЕНЕ АДЕКВАТНОСТИ ЛИКВИДНОСТИ (ILAAP)", None)],
        join_also=["ILAAP-а,", "ILAAP-у,", "Агенција) о провођењу"]),
    "icaap": decision(
        "odluka-o-postupku-interne-procjene-adekvatnosti-kapitala-u-bankama",
        "Одлука о поступку интерне процјене адекватности капитала у банкама", "127/20", "capital",
        "2023/10/OdlIntProcjAdekvKap-1.pdf", "УО-202/20", "Предмет Одлуке", "О Д Л У К У",
        [f"Broj УО-202/20 of 16 December 2020 under {LAW} čl. 100; {FORCE}.",
         "The report forms the Agency posts as 'Прилози (ICAAP)' (2023/10/ICAAPobrasci.docx) are not ingested."],
        [amending("106/25", "2025/12/UO226Izm1OdlIntProcjAdekvKap03122025.pdf")],
        "the decision УО-226/25 of 3 December 2025 (106/25)", "106/25 as the only act amending this decision, and none repealing it"),
    "outsourcing": decision(
        "odluka-o-upravljanju-eksternalizacijom", "Одлука о управљању екстернализацијом", "114/20", "risks",
        "2023/10/OdlukaUprEksternalizacijom.pdf", "УО-188/20", "Предмет", "О Д Л У К У",
        [f"Broj УО-188/20 of 29 October 2020 under {LAW} čl. 114; {FORCE}; it replaced the decision 75/17 (čl. 18).",
         scanned_page(15, OUTSOURCING_P15)],
        [amending("26/22", "2023/10/Izm1OdlukaUprEksternalizacijom.pdf", "rs-abrs-26-22-eksternalizacija-izmjena.txt")],
        "the decision УО-321/22 of 21 March 2022 (26/22, a one-page scan, transcribed; its čl. 9 st. 4 tač. 3 has no label in the "
        "amending act, '3)' is put before it)", "only the amending decision 26/22", append_page=OUTSOURCING_P15,
        join_also=["Закона о банкама,"]),
    "long-term-loans": decision(
        "odluka-o-ukljucivanju-posebnih-uslova-za-ugovaranje-dugorocnih-nenamjenskih-i-zamjenskih-kredita-fizickim-licima-u-sistem-"
        "upravljanja-rizicima-u-banci",
        "Одлука о укључивању посебних услова за уговарање дугорочних ненамјенских и замјенских кредита физичким лицима у систем "
        "управљања ризицима у банци", "101/17", "risks", "2023/10/OdlUslovUgovarNenamjZamjDugKredFLRiz.pdf", "УО-322/17", "Увод",
        "О Д Л У К У",
        [f"Broj УО-322/17 of 2 November 2017 under {LAW} čl. 89 st. 3; {FORCE}.",
         "The form НЗК printed after the signature belonged to the old čl. 4, which 120/21 deleted; not ingested."],
        [amending("120/21", "2023/10/Izm1OdlUslovUgovarNenamjZamjDugKredFLRiz.pdf", "rs-abrs-120-21-nenamjenski-krediti-izmjena.txt"),
         amending("6/24", "2024/01/Izm2OdlUslovUgovarNenamjZamjDugKredFLRiz.pdf")],
        "the decisions УО-283/21 of 27 December 2021 (120/21, a one-page scan, transcribed; it deletes čl. 4 and renumbers čl. 5 and "
        "6) and УО-42/23 of 26 December 2023 (6/24, applied from 30 June 2024)", "only the amending decisions 120/21 and 6/24",
        join_also=["Агенција) квартално"]),
    "osii": decision(
        "odluka-o-zastitnom-sloju-kapitala-za-sistemski-znacajne-banke",
        "Одлука о заштитном слоју капитала за системски значајне банке", "109/24", "capital",
        "2024/12/OdlZastSlojKapitalaZaSistemskiZnacajneBanke.pdf", "УО-121/24", "Предмет Одлуке", "О Д Л У К У",
        [f"Broj УО-121/24 of 10 December 2024 under {LAW} čl. 37 st. 9 tač. 3 and čl. 187; {FORCE}, applied from 30 June 2025 (čl. 5).",
         FORMULA.format("čl. 3 st. 2"), "Kept as in the file: 'pjeшење' with Latin letters (čl. 3 st. 7)."],
        join_also=["Одлука) прописује"],
        patches=[("\nКСЗБ = (пондер 1 ×\n" + "\n) × 10000 + (пондер 2 ×\n".join(
            f"{n}𝑖𝑗 ∑ {n}𝑖𝑗\n𝑛 𝑖=1" for n in ("Величина", "Повезаност")) + "\n) × 10000 +\n(пондер 3 ×\n" +
            "\n) × 10000 + (пондер 4 ×\n".join(f"{n}𝑖𝑗 ∑ {n}𝑖𝑗\n𝑛 𝑖=1" for n in ("Замјењивост", "Сложеност")) + "\n) × 10000\n",
            "\nКСЗБ = " + " + ".join(f"(пондер {k} × {sums([n])}) × 10000" for k, n in enumerate(
                ("Величина", "Повезаност", "Замјењивост", "Сложеност"), 1)) + "\n")]),
    "osii-method": decision(
        "odluka-o-metodologiji-za-utvrdjivanje-sistemski-znacajnih-banaka-i-zastitnog-sloja-kapitala-za-sistemski-znacajne-banke",
        "Одлука о методологији за утврђивање системски значајних банака и заштитног слоја капитала за системски значајне банке",
        "109/24", "capital", "2024/12/MetodologijaZastSlojKapitalaZaSistemskiZnacajneBanke.pdf", "УО-122/24", "Предмет", "ОДЛУКУ",
        [f"Broj УО-122/24 of 10 December 2024 under {LAW} čl. 37 st. 9 tač. 3 and čl. 187 and čl. 3 st. 3 of the decision on the "
         f"buffer for systemically important banks; {FORCE}, applied from 30 June 2025 (čl. 5).",
         FORMULA.format("čl. 2 st. 4"),
         "Табела 1 (čl. 2 st. 2) and Табела 2 (čl. 4 st. 2), whose cells the text layer runs together, were read on a rendering: a "
         "line per row, cells joined by ' | '. A criterion and its weight, printed once beside its three indicators, are repeated "
         "in each of their rows.",
         "The indices of the symbols (УИij) are subscripts in the PDF. Kept as in the file: 'i-tе', 'oдлуке' with Latin letters."],
        patches=[
            ("\nТабела 1. Критеријуми, показатељи и пондери за утврђивање системски значајних банака\nКритеријуми Пондер Показатељи "
             "Пондер\nВеличина 25% Укупна изложеност (укупна нето билансна актива) 25%\nПовезаност са осталим учесницима у финансијском "
             "сектору\n25%\nДепозити домаћих банака, банкарских и небанкарских финансијских институција\n8,33%\nКредити банкама, "
             "банкарским и небанкарским финансијским институцијама\n8,33%\nНеосигурани депозити (изузев депозита Владе, депозита "
             "домаћих банака и небанкарских финансијских институција)\n8,33%\nЗамјењивост у финансијском сектору\n25%\nВриједност "
             "међубанкарских безготовинских платних трансакција\n8,33%\nДепозити приватног сектора 8,33% Кредити приватног сектора "
             "8,33%\nСложеност пословања\n25%\nДужничке хартије од вриједности (резиденти) 8,33% Обавезе према нерезидентима 8,33% "
             "Потраживања од нерезидената 8,33%\n", "\n" + "\n".join(WEIGHTS) + "\n"),
            ("\nКСЗБ = (0,25 ×\n" + scattered(["УИ"]) + "\n) × 10000 + [0,0833 × (\n" + scattered(DEPOSITS) + "\n)] × 10000\n+[0,0833 "
             "× (\n" + scattered(TRANSFERS) + "\n)] × 10000\n+[0,0833 × (\n" + scattered(SECURITIES) + "\n)] × 10000\n",
             "\nКСЗБ = (0,25 × " + sums(["УИ"]) + ") × 10000 + [0,0833 × (" + sums(DEPOSITS) + ")] × 10000 + [0,0833 × (" +
             sums(TRANSFERS) + ")] × 10000 + [0,0833 × (" + sums(SECURITIES) + ")] × 10000\n"),
            ("институција iте банке у j-том периоду КБНБИij", "институција i-те банке у j-том периоду\nКБНБИij"),
            (" ДБНБИij –", "\nДБНБИij –"), (" НДij –", "\nНДij –"), (" ВМБПТij –", "\nВМБПТij –"),
            ("i-те банке у j-том\nпериоду ДПСij –", "i-те банке у j-том периоду\nДПСij –"), (" КПСij –", "\nКПСij –"),
            (" ДХоВij –", "\nДХоВij –"), (" ОНРij –", "\nОНРij –"), (" ПНРij –", "\nПНРij –"), (" n – број", "\nn – број"),
            ("\nБрој поена Стопа заштитног слоја капитала за системски значајне банке\n0-999 0,50% 1000-1499 1,00% 1500-1999 1,50% "
             "2000-2499 2,00% 2500-2999 2,50% ≥ 3000 3,00%\n",
             "\nБрој поена | Стопа заштитног слоја капитала за системски значајне банке\n0-999 | 0,50%\n1000-1499 | 1,00%\n1500-1999 | "
             "1,50%\n2000-2499 | 2,00%\n2500-2999 | 2,50%\n≥ 3000 | 3,00%\n")],
        keep_lines=["УИij", "КБНБИij", "ДБНБИij", "НДij", "ВМБПТij", "ДПСij", "КПСij", "ДХоВij", "ОНРij", "ПНРij", "n – број",
                    "гдје је:"]),
    "systemic-risk": decision(
        "odluka-o-zastitnom-sloju-kapitala-za-sistemski-rizik", "Одлука о заштитном слоју капитала за системски ризик", "6/24",
        "capital", "2024/01/OdlZastSlojKapitalaZaSistemskiRizik.pdf", "УО-46/23", "Предмет Одлуке", "О Д Л У К У",
        [f"Broj УО-46/23 of 26 December 2023 under {LAW} čl. 37 st. 9 tač. 3; {FORCE}, applied from 30 June 2024 (čl. 7).",
         "The formula of čl. 4 st. 5, set in a mathematical font whose parts the text layer scatters, was read on a pdf.js rendering "
         "of the page and is written on one line; '∑(i)' is the sum over i, and the subscripts of the symbols are written beside them "
         "in plain letters (BSR, rT, ET, ri, Ei).",
         "The Agency's explanation for introducing the buffer (24. 1. 2024) is not ingested."],
        patches=[("\n𝐵𝑆𝑅 = 𝑟𝑇 ∗ 𝐸𝑇 + ∑𝑟𝑖\n𝑖\n∗ 𝐸𝑖\n", "\nBSR = rT ∗ ET + ∑(i) ri ∗ Ei\n"), ("\n𝐵𝑆𝑅 = ", "\nBSR = "),
                 ("\n𝑟𝑇 = ", "\nrT = "), ("\n𝐸𝑇 = ", "\nET = "), ("\n𝑖 = индекс", "\ni = индекс"), ("\n𝑟𝑖 = ", "\nri = "),
                 ("изложености 𝑖,", "изложености i,"), ("\n𝐸𝑖 = ", "\nEi = "), ("изложености 𝑖.", "изложености i.")],
        keep_lines=["гдје је:", "rT = ", "i = индекс", "ri = "], join_also=["Одлуке о израчунавању капитала банака."]),
    "systemic-rate": decision(
        "odluka-o-stopi-i-nacinu-odrzavanja-zastitnog-sloja-kapitala-za-strukturni-sistemski-rizik",
        "Одлука о стопи и начину одржавања заштитног слоја капитала за структурни системски ризик", "45/24", "capital",
        "2024/05/OdlStopaNacinOdrzavanjaZastSlojaKapZaSistRizik21052024.pdf", "УО-74/24", "Предмет Одлуке", "О Д Л У К У",
        [f"Broj УО-74/24 of 21 May 2024 under {LAW} čl. 37 st. 9 tač. 3 and čl. 5 of the decision on the systemic risk buffer 6/24; "
         f"{FORCE}, applied from 30 June 2024 (čl. 5).",
         "The table of čl. 3 st. 6 is written a line per row, cells joined by ' | '. It does not say what applies at exactly 5% or 65%.",
         "The symbols of čl. 4 st. 1 (BSR, rT, ET) are printed with subscripts."],
        patches=[("\nСтопа NPL-а (%)\nСтопа покривености\nNPL-а са ECL-ом\n(%)\nСтопа заштитног слоја капитала за структурни системски "
                  "ризик (%)\n< 5% > 65% 0%\n< 5% < 65% 1%\n> 5% > 65% 1%\n> 5% < 65% 2%\n",
                  "\nСтопа NPL-а (%) | Стопа покривености NPL-а са ECL-ом (%) | Стопа заштитног слоја капитала за структурни системски "
                  "ризик (%)\n< 5% | > 65% | 0%\n< 5% | < 65% | 1%\n> 5% | > 65% | 1%\n> 5% | < 65% | 2%\n"),
                 (" rT = стопа заштитног слоја капитала", "\nrT = стопа заштитног слоја капитала"), (" ET = укупан", "\nET = укупан")],
        keep_lines=["гдје је:", "rT = "]),
    "capital-reports": decision(
        "odluka-o-izvjestavanju-o-adekvatnosti-kapitala-banke", "Одлука о извјештавању о адекватности капитала банке", "116/17",
        "capital", "2023/10/OdlIzvAdekvKap.pdf", "УО-333/17", "Предмет", "ОДЛУКУ",
        [f"Broj УО-333/17 of 11 December 2017 under {LAW} čl. 179 st. 4; {FORCE}; first reports as of 31 December 2017 (čl. 10).",
         "Readings of 48/19: the new text of čl. 6 st. 1 tač. 3 podtač. 2 and tač. 4 podtač. 2 has no labels in the amending act; '2.' "
         "is put before each, and '(3)' before the new čl. 9 st. 3. Kept as printed there: the form 'ТР-СП-РПДХОВ (земља)' for tač. 4, "
         "on ownership securities, where the act had 'ТР-СП-РПВХОВ (земља)'.",
         "The forms (Excel) and the instruction on filling them in (24. 12. 2026) are not ingested. Kept as printed: 'из става 1. ове "
         "одлуке' (čl. 2, 4, 5, 8) for 'овог члана', 'Изјештај' (čl. 2 st. 1 tač. 5)."],
        [amending("48/19", "2023/10/Izm1OdlIzvAdekvKap.pdf", "rs-abrs-48-19-izvjestavanje-kapital-izmjena.txt"),
         amending("45/24", "2024/05/Izm2OdlIzvAdekvKap21052024.pdf")],
        "the decisions УО-86/19 of 28 May 2019 (48/19, a one-page scan, transcribed) and УО-75/24 of 21 May 2024 (45/24)",
        "only the amending decisions 48/19 and 45/24",
        patches=[("\nКР-ПО,\n", " КР-ПО,\n"), ("\nGBP, HRK", " GBP, HRK"), ("\nCHF, TRY", " CHF, TRY"),
                 ("члана 6. став 1. т.\n1. и 2, квартално", "члана 6. став 1. т. 1. и 2, квартално")]),
    "reserves": decision(
        "odluka-o-uslovima-za-ukljucenje-formiranih-rezervi-za-kreditne-gubitke-u-redovni-osnovni-kapital-banke",
        "Одлука о условима за укључење формираних резерви за кредитне губитке у редовни основни капитал банке", "117/18", "capital",
        "2024/02/Odluk%D0%B0UslUkljFormRKGuRedOsnKap.pdf", "УО-56/18", "", "О Д Л У К У",
        [f"Broj УО-56/18 of 13 December 2018 under the law on the Agency; {FORCE}. It refers to the capital decision 74/17, 114/17 and "
         "the credit risk decision 49/13, 1/14, 117/17, both replaced since (by 6/24 and by the later credit risk decisions); no act "
         "repealing this one was found."]),
    "group": decision(
        "odluka-o-zahtjevima-na-konsolidovanoj-osnovi-za-bankarsku-grupu",
        "Одлука о захтјевима на консолидованој основи за банкарску групу", "106/25", "supervision",
        "2025/12/UO229OdlZahtjKonsolidOsnZaBankGrupu03122025.pdf", "УО-229/25", "Oпштe oдрeдбe", "O Д Л У К У",
        [f"Broj УО-229/25 of 3 December 2025 under {LAW} čl. 219; {FORCE}.",
         "The text layer types many words with Latin letters that look like Cyrillic ones ('Oпштe oдрeдбe'), as the Agency's file does; "
         "kept as in the file (as in MH-118). The Agency's page titles the act 'на консолидованом основу'.",
         "Прилог 1, the report forms (composition of the group, members), is not ingested."],
        join_also=["Закона о банкама Републике Српске", "Зaкoнa o бaнкaмa Републике Српске", "Oдлукe o изрaчунaвaњу кaпитaлa",
                   "106–111. Зaкoнa", "106–112. Зaкoнa"]),
    "placements": decision(
        "odluka-o-kupoprodaji-plasmana-banaka", "Одлука о купопродаји пласмана банака", "89/17", "supervision",
        "2023/10/OdlKupoprodPlasmana.pdf", "УО-314/17", "Предмет одлуке", "О Д Л У К У",
        [f"Broj УО-314/17 of 19 September 2017 under {LAW} čl. 116 and 118; {FORCE}."],
        [amending("96/25", "2025/11/UO214Izm1OdlKupoprodPlasmana04112025.pdf", "rs-abrs-96-25-kupoprodaja-plasmana-izmjena.txt")],
        "the decision УО-214/25 of 4 November 2025 (96/25, a one-page scan, transcribed)",
        "96/25 as the only act amending this decision, and none repealing it"),
    "audit": decision(
        "odluka-o-obavljanju-spoljne-revizije-u-bankama", "Одлука о обављању спољне ревизије у банкама", "116/17", "supervision",
        "2023/10/OdlObavljSpoljneRevizijeBanka.pdf", "УО-330/17", "Предмет одлуке", "О Д Л У К У",
        [f"Broj УО-330/17 of 11 December 2017 under {LAW} čl. 170, 172, 175 and 178; {FORCE}; first audits for 2018 (čl. 15).",
         "Readings: '(7)' is put before the new čl. 8 st. 7 of 109/24, which prints none.",
         "The instruction on the audit of the information system (100/19) is not ingested."],
        [amending("117/18", "2023/12/Izm1OdlObavljSpoljneRevizijeBanka.pdf"),
         amending("109/24", "2024/12/Izm2OdlObavljSpoljneRevizijeBanka.pdf")],
        "the decisions УО-57/18 of 13 December 2018 (117/18) and УО-123/24 of 10 December 2024 (109/24)",
        "only the amending decisions 117/18 and 109/24", sections=True,
        patches=[("\n1. Опште одредбе Предмет одлуке\n", "\n1. Опште одредбе\nПредмет одлуке\n"),
                 ("\n3. Размјена информација између спољног ревизора и Агенције Однос између",
                  "\n3. Размјена информација између спољног ревизора и Агенције\nОднос између"),
                 ("\n6. Објављивање извјештаја банке Објављивање извјештаја о",
                  "\n6. Објављивање извјештаја банке\nОбјављивање извјештаја о"),
                 ("\n7. Прелазне и завршне одредбе Прелазне и завршне одредбе\n",
                  "\n7. Прелазне и завршне одредбе\nПрелазне и завршне одредбе\n")]),
    "disclosure": decision(
        "odluka-o-objavljivanju-podataka-i-informacija-banke", "Одлука о објављивању података и информација банке", "89/17",
        "supervision", "2023/10/OdlObjPodInfBan.pdf", "УО-317/17", "Предмет одлуке", "О Д Л У К У",
        [f"Broj УО-317/17 of 19 September 2017 under {LAW} čl. 180; {FORCE}.",
         "The text layer types many words with Latin letters that look like Cyrillic ones; kept as in the file. The instruction on the "
         "forms (15. 4. 2019) is not ingested."],
        join_also=["ILAAP),", "2. oвoг члaнa, кao и дoдaтнe"]),
    "recovery": decision(
        "odluka-o-planovima-oporavka-banke-i-bankarske-grupe", "Одлука о плановима опоравка банке и банкарске групе", "116/17",
        "supervision", "2023/10/OdlPlanOporavkaBankeBankGrupe.pdf", "УО-329/17", "", "О Д Л У К У",
        [f"Broj УО-329/17 of 11 December 2017 under {LAW} čl. 101–105; {FORCE}.",
         "Readings of 26/22: čl. 4 st. 2 names 'члан 6. став 6. тачка 1.' but gives the lead-in and points 1–4, the whole of st. 6, which "
         "is replaced; '(5)', '(6)' and '(10)' are put before paragraphs it prints without a number; ' ,односно' is written ', односно'. "
         "čl. 5 st. 1 reads 'ревидирања, односно ревидирања' after the word change of čl. 3, as written.",
         "Прилог 1, the indicators, is the entry 'Prilog 1' in the table 26/22 čl. 9 put in place of the first one ('___' for a cell "
         "the bank fills in). Прилози 2–5 (overviews of critical functions, key activities, options and scenarios) are empty forms, "
         "not ingested."],
        [amending("26/22", "2023/10/Izm1OdlPlanOporavkaBankeBankGrupe.pdf", "rs-abrs-26-22-planovi-oporavka-izmjena.txt"),
         amending("35/23", "2023/10/Izm2OdlPlanOporavkaBankeBankGrupe.pdf", "rs-abrs-35-23-planovi-oporavka-izmjena.txt")],
        "the decisions УО-319/22 of 21 March 2022 (26/22, a three-page scan, transcribed; for the plans due by 30 September 2022) and "
        "УО-419/23 of 6 April 2023 (35/23, a one-page scan, transcribed)", "only the amending decisions 26/22 and 35/23",
        join_also=["Закона о банкама Републике Српске"]),
    "advisers": decision(
        "odluka-o-uslovima-imenovanja-i-obavljanja-poslova-savjetnika-u-banci",
        "Одлука о условима именовања и обављања послова савјетника у банци", "117/17", "supervision",
        "2023/10/OdlUslImenSavjBanke.pdf", "УО-337/17", "Опште одредбе", "ОДЛУКУ",
        [f"Broj УО-337/17 of 11 December 2017 under {LAW} čl. 205; {FORCE}."],
        [amending("96/25", "2025/11/UO202Izm1OdlUslImenSavjBanke04112025.pdf")],
        "the decision УО-202/25 of 4 November 2025 (96/25)", "96/25 as the only act amending this decision, and none repealing it"),
    "temporary-administration": decision(
        "odluka-o-uslovima-uvodjenja-i-obavljanja-privremene-uprave-u-banci",
        "Одлука о условима увођења и обављања привремене управе у банци", "117/17", "supervision", "2023/10/OdlUslUvodjPU.pdf",
        "УО-336/17", "Опште одредбе", "ОДЛУКУ", [f"Broj УО-336/17 of 11 December 2017 under {LAW} čl. 210; {FORCE}."]),
    "liquidation": decision(
        "odluka-o-postupku-utvrdjivanja-potrazivanja-i-raspodjele-imovine-i-utvrdjivanja-i-izvrsavanja-obaveza-banke-u-postupku-"
        "likvidacije",
        "Одлука о поступку утврђивања потраживања и расподјеле имовине и утврђивања и извршавања обавеза банке у поступку "
        "ликвидације", "116/17", "supervision", "2023/10/OdlPostRaspImovObavBanLikv.pdf", "УО-335/17", "Опште одредбе", "ОДЛУКУ",
        [f"Broj УО-335/17 of 11 December 2017 under {LAW} čl. 267 st. 9; {FORCE}."]),
    "tariff": decision(
        "odluka-o-jedinstvenoj-tarifi-po-kojoj-se-naplacuju-naknade-od-banaka-za-obavljanje-poslova-agencije-za-bankarstvo-"
        "republike-srpske",
        "Одлука о јединственој тарифи по којој се наплаћују накнаде од банака за обављање послова Агенције за банкарство Републике "
        "Српске", "9/26", "supervision", "2026/02/UO241OdlJedTarifeBan25122025.pdf", "УО-241/25", "", "О Д Л У К У",
        [f"Broj УО-241/25 of 24 December 2025 under the law on the Agency čl. 33 and 35; {FORCE}; it replaced 73/21, 104/23.",
         "Kept as printed: '0,18 промила (један од хиљаду)' (čl. 3 st. 1 tač. 1 podtač. 2)."],
        transcription="rs-abrs-9-26-tarifa-banke.txt"),
}
# the scanned last page of the outsourcing decision goes after the last line of its text layer
ACTS["outsourcing"]["patches"] = [
    ("\n5) адекватност праћења и управљања екстернализованим активностима,\n",
     "\n5) адекватност праћења и управљања екстернализованим активностима,\n" + "\n".join(ACTS["outsourcing"].pop("append_page")) +
     "\n")]
TABLE = lines_of("rs-abrs-26-22-planovi-oporavka-izmjena.txt")
TABLE = TABLE[TABLE.index("Прилог 1."):]
ACTS["recovery"]["entry"] = {"article": "Prilog 1", "heading": TABLE[1], "paragraphs": TABLE[2:]}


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
