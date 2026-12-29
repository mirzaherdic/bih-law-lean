#!/usr/bin/env python3
"""Ingests the RS laws on quality assurance in higher education, on the Agency for Higher Education and on the titles
acquired by completing higher education, and the Agency's rulebooks (MH-3003).

  python3 scripts/corpus/rs_higher_education.py [--offline] [--only SLUG] [--list]

Acts and sources (records: corpus/sources/rs--education.md, "Quality assurance and the Agency (MH-3003)"):
  - Zakon o obezbjeđenju kvaliteta u visokom obrazovanju 67/20, 16/23 (repealed by 42/24 čl. 62): gazette pages of 67/20
    posted by the Faculty of Agriculture of the University of East Sarajevo; 16/23 from the Agency's copy.
  - Zakon o Agenciji za visoko obrazovanje 42/24: the Agency's copy of the adopted text.
  - Zakon o zvanjima koja se stiču završetkom visokog obrazovanja 33/14, 63/14: gazette pages posted by Univerzitet
    Apeiron. The font of the 33/14 pages has no usable Unicode map: each Cyrillic letter is drawn as a code a fixed
    distance below its own (shifted_lines), so the text is decoded before pdf_text.py looks for headings and lists.
  - the Agency's rulebooks on initial accreditation 56/25 (24/26 applied from its gazette page), on recognition of
    foreign qualifications 56/25 and on accreditation 19/26: the Agency's copies.

The build is shared with the labour bylaws (labour_bylaws.build); the SHA-256 of every file is checked. --offline
re-splits the files in corpus/rs/<slug>/raw/.
"""
import argparse
import contextlib
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import health_insurance_bylaws as hib  # noqa: E402  (note_mixed_script)
import labour_bylaws as lb  # noqa: E402
import pdf_text  # noqa: E402

AVORS = "https://avors.org/images/propisi/"
APEIRON = "https://apeiron-uni.eu/wp-content/uploads/2022/03/"
TITLE = "-zavrsetkom-visokog-obrazovanja-Sl.-glasnik-RS-"
TOC = ("table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py --gazette rs, read "
       "2026-12-29, MH-3003)")
SEARCHED = ("the act lists of Službeni glasnik Republike Srpske 2014–2026 (gazette_toc.py --gazette rs, read 2026-12-29, "
            "MH-3003; patterns 'VISOKOM OBRAZOVANJU', 'VISOKOG OBRAZOVANJA' for all years, 'VISOKO OBRAZOVANJE', "
            "'VISOKOSKOLSK', 'AKREDITACIJ' for 2014 and 2020–2026; issues listing no act and not conclusive from their "
            "PDF: 2014/39, 105, 2016/75, 99, 2018/55, 110, 2020/113, 2021/3, 2022/116, 2024/74, 104)")
AGENCY = ("Text: the Agency for Higher Education's own copy, linked on its page of regulations (avors.org, 'Прописи', read "
          "2026-12-29), with a Cyrillic text layer (pdf_text.py); it is not a gazette page, and no gazette page was found, "
          "so the text was not checked against the gazette.")


def shift(text: str) -> str:
    """The letters of the 33/14 gazette pages: codes U+0230–U+0286 stand for the Cyrillic letters U+0405–U+045D."""
    def letter(c: str) -> str:
        n = ord(c)
        if 0x230 <= n <= 0x239:
            return chr(n + 0x1D5)
        if 0x23A <= n <= 0x279:
            return chr(n + 0x1D6)
        return chr(n + 0x1D7) if 0x27A <= n <= 0x286 else c
    return "".join(map(letter, text))


def tidy(lines: list[str]) -> list[str]:
    return [re.sub(r"\s+", " ", line).strip() for line in lines if line.strip()]


def shifted_lines(raw: bytes) -> list[str]:
    """pdf_text.pdf_lines with every line decoded by shift() before headers are dropped and lines joined."""
    pages = pdf_text.page_lines(raw)
    for _, _, lines in pages:
        for line in lines:
            line.text = shift(line.text)
    with contextlib.redirect_stderr(io.StringIO()):
        kept = pdf_text.drop_footnotes(pdf_text.drop_running(pages, lb.PROTECT))
        return tidy(pdf_text.paragraphs(kept, lb.PROTECT))


def cover_lines(raw: bytes) -> list[str]:
    """The Agency's rulebooks: the cover's last line runs into the enacting sentence ('Бања Лука, јун 2025. године На
    основу члана 32. …'), which starts a line of its own here."""
    with contextlib.redirect_stderr(io.StringIO()):
        lines = tidy(pdf_text.pdf_lines(raw, lb.PROTECT))
    return [part for line in lines for part in re.split(r"(?<=\S) (?=На основу члана \d+\. став 1\. Закона о Агенцији)", line)]


def published(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date, "source": TOC}


def dates(day: str, article: str, words: str) -> dict:
    """in_force and applies_from of an act in force on the eighth day after publication that names no other day."""
    force = {"date": day, "evidence": "reckoned", "rule": "published_plus_8", "article": article, "words": words}
    return {"in_force": force, "applies_from": dict(force, rule="from_in_force", note="the act names no other day of "
                                                    "application: applied from its entry into force")}


QA = "zakon-o-obezbjedjenju-kvaliteta-u-visokom-obrazovanju-republike-srpske"
AGENCY_LAW = "zakon-o-agenciji-za-visoko-obrazovanje-republike-srpske"
TITLES = "zakon-o-zvanjima-koja-se-sticu-zavrsetkom-visokog-obrazovanja"
INITIAL = "pravilnik-o-pocetnoj-akreditaciji-visokoskolskih-ustanova-i-studijskih-programa"
RECOGNITION = "pravilnik-o-postupku-priznavanja-strane-visokoskolske-kvalifikacije"
ACCREDITATION = "pravilnik-o-akreditaciji-visokoskolskih-ustanova-i-studijskih-programa"
LAW_WORDS = "Овај закон ступа на снагу осмог дана од дана објављивања"
RULE_WORDS = "Овај правилник ступа на снагу осмог дана од дана објављивања"

ACTS = [
    {
        "slug": QA, "rank": "law", "title": "Закон о обезбјеђењу квалитета у високом образовању Републике Српске",
        "gazette": "Službeni glasnik Republike Srpske 67/20, 16/23",
        "url": "https://www.pof.ues.rs.ba/Dokumenti/Zakon-o-obezbjedjenju-kvaliteta-u-visokom-obrazovanju.pdf",
        "sha256": "91b9b6f70343de2c34cf1d9ab645be4b7f71b4d10def3f6624d2953586ad429b",
        "start": "О ОБЕЗБЈЕЂЕЊУ КВАЛИТЕТА", "end": "Број: 02/1-021-601/20", "preamble_start": "",
        "append_to_previous": ["European Network of Information", "т. 8) и 9) овог закона"],
        "corrections": [("Члaн 12.", "Члан 12.", "the heading is typed with a Latin 'a'"),
                        ("Члaн 13.", "Члан 13.", "the heading is typed with a Latin 'a'"),
                        ("рецензију сту- дијских", "рецензију студијских")],
        "published": published("67/20", "2020-07-10"),
        "amendments": [{"act": "16/23", "file": "16-23.pdf", "article": "čl. 3", "number": "02/1-021-102/23",
                        "title": "Закон о измјени и допуни Закона о обезбјеђењу квалитета у високом образовању Републике "
                                 "Српске",
                        "sha256": "b5d22d4acde70c19ae6acf259ab8ad112e87f774fd1c47eb674892eaef3ec00f",
                        "url": AVORS + "Zakon_o_izmjeni_i_dopuni_Zakona_o_obezbjedjenju_kvaliteta_u_visokom%20"
                                       "_obrazovanju_2_23.pdf"}],
        "notes": [
            "Repealed: the Zakon o Agenciji za visoko obrazovanje Republike Srpske (42/24, corpus/rs/" + AGENCY_LAW +
            ") čl. 62 ended this law on its own entry into force, 25. 5. 2024. It is kept because bylaws and decisions of "
            "2020–2024 rest on it; 42/24 čl. 59 st. 4 keeps its bylaws until new ones are adopted, where they are not "
            "contrary to 42/24, and čl. 60 continues pending proceedings under 42/24.",
            "Text: the pages of Službeni glasnik Republike Srpske 67/20 with this law, posted by the Faculty of "
            "Agriculture of the University of East Sarajevo (pof.ues.rs.ba; the gazette's own site needs a login), text "
            "layer read by pdf_text.py. Compared word by word with two other copies: the issue's pages posted by the "
            "Faculty of Medicine in Foča (mef.ues.rs.ba, ZAKONI-2020.pdf; no difference) and the Agency's adopted text "
            "(avors.org, archive of regulations), which differs only in two typing slips of its own ('закононом', "
            "'вискоког').",
            "Amended by 16/23 (20. 2. 2023, in force 28. 2. 2023), applied from the Agency's copy of the adopted text "
            "(8 February 2023), not a gazette page. 16/23 čl. 2 says 'Досадашњи став 7. постаје став 8.' and replaces "
            "the former st. 8, now st. 9.",
            "Amendments: " + SEARCHED + " list 16/23 as the only amendment.",
        ],
    },
    {
        "slug": AGENCY_LAW, "rank": "law", "title": "Закон о Агенцији за високо образовање Републике Српске",
        "gazette": "Službeni glasnik Republike Srpske 42/24",
        "url": AVORS + "Zakon_o_Agenciji_za_visoko_obrazovanje_RS.pdf",
        "sha256": "06a1221f2c9eec427d3ae03015af4bdb5fc7da3ff07708cf6601bb539ec9553b",
        "start": "О АГЕНЦИЈИ ЗА ВИСОКО", "end": "Број:02/1-021-276/24", "preamble_start": "",
        "append_to_previous": ["Савјет).", "67/20 и 16/23)."],
        "published": published("42/24", "2024-05-17"),
        "notes": [
            "In force since 25. 5. 2024 (čl. 63). It repealed the Zakon o obezbjeđenju kvaliteta u visokom obrazovanju "
            "Republike Srpske 67/20, 16/23 (čl. 62; corpus/rs/" + QA + ").",
            AGENCY + " The same file is posted by the University of Banja Luka and its Faculty of Medicine. The act was "
            "adopted on 14 March 2024.",
            "The same issue of the gazette lists an 'Одлука о постојању општег интереса за одређивање повратног дејства "
            "одредбе Закона о Агенцији за високо образовање Републике Српске'. Its text was not found, so which provision "
            "it concerns is not known; čl. 60 (pending proceedings) is the likely one, a guess, not a reading.",
            "Amendments: " + SEARCHED + " list no act amending or repealing it.",
        ],
    },
    {
        "slug": TITLES, "rank": "law", "title": "Закон о звањима која се стичу завршетком високог образовања",
        "gazette": "Službeni glasnik Republike Srpske 33/14, 63/14",
        "url": APEIRON + "1.4-Zakon-o-zvanjima-koja-se-sticu" + TITLE + "33-14.pdf",
        "sha256": "bd421f2a564aa65f8efe94d46994699d2feac549c75ed2f8b0e454dfb6170b6d",
        "reader": shifted_lines, "start": "О ЗВАЊИМА", "end": "Број: 01-555/14", "preamble_start": "",
        "drop": [("СЛУЖБЕНИ ГЛАСНИК", "2 СЛУЖБЕНИ ГЛАСНИК")],
        "published": published("33/14", "2014-04-30"),
        "amendments": [{"act": "63/14", "file": "63-14.pdf", "article": "čl. 2", "number": "01-991/14",
                        "title": "Закон о измјени Закона о звањима која се стичу завршетком високог образовања",
                        "start": "О ИЗМЈЕНИ ЗАКОНА О ЗВАЊИМА", "end": "Број: 01-991/14",
                        "sha256": "348ceedfd540d77e4ce7566505e8773f69a74ad5844657080ff6a43e708b4b4d",
                        "url": APEIRON + "1.4.1-Zakon-o-izmjeni-Zakona-o-zvanjima-koja-se-sticu" + TITLE + "63-14.pdf"}],
        "notes": [
            "Still in force: " + SEARCHED + " list one amendment, 63/14, and no repeal; the draft of 2015 to amend it "
            "(conclusion in 76/15) led to no law in the lists. The Zakon o visokom obrazovanju 67/20 was adopted later.",
            "Text: the pages of Službeni glasnik Republike Srpske 33/14 (30. 4. 2014) and 63/14 (18. 7. 2014) with these "
            "laws, posted by Univerzitet Apeiron (apeiron-uni.eu). The text layer of the 33/14 pages gives every Cyrillic "
            "letter as a code a fixed distance below its own; decoded by rs_higher_education.shift.",
            "Compared word by word with the adopted texts posted by the University of Banja Luka (unibl.org, "
            "'Zakon_o_zvanjima.pdf', 'Zakon_o_izmjenama_zakona_o_zvanjima.pdf'): 33/14 differs only in 'правилник' / "
            "'Правилник' (čl. 13 st. 6, 26), 'коришћењу' / 'кориштењу' (čl. 18) and 'годину дана' / 'године дана' (čl. "
            "27); the gazette's wording is kept.",
        ],
    },
    {
        "slug": INITIAL, "rank": "bylaw",
        "title": "Правилник о почетној акредитацији високошколских установа и студијских програма",
        "gazette": "Službeni glasnik Republike Srpske 56/25, 24/26",
        "url": AVORS + "Pravilnik_o_pocetnoj_akreditaciji_visokoskolskih_ustanova_i_studijskih_programa25.pdf",
        "sha256": "e25eedeab3572da38538af0efe7e01401d084008c466178c5c67523efcdcad45",
        "reader": cover_lines, "start": "На основу члана 32. став 1.", "end": "Број: 1-02-2-150/25",
        "first_part": "I ОПШТЕ ОДРЕДБЕ", "append_to_previous": ["Mинистарство), достављањем", "АВОРС 02)."],
        "published": published("56/25", "2025-07-02"),
        "corrections": [("Члан.17", "Члан 17.", "the heading is misprinted 'Члан.17'")],
        "amendments": [{"act": "24/26", "file": "24-26.pdf", "article": "čl. 7", "number": "1-02-2-101/26",
                        "title": "Правилник о измјенама и допунама Правилника о почетној акредитацији високошколских "
                                 "установа и студијских програма",
                        "start": "О ИЗМЈЕНАМА И ДОПУНАМА ПРАВИЛНИКА О", "end": "Број: 1-02-2-101/26", "sha256": "4d3b4fdd04081f037f608a2ca71edba4a335cdc04c567826dd10ed39053931ab",
                        "url": AVORS + "Pravilnik_o_izmjeni_Pravilnika_PA.pdf"}],
        "notes": [
            "Bylaw of the director of the Agency for Higher Education under the Zakon o Agenciji za visoko obrazovanje "
            "Republike Srpske čl. 32 st. 1; in force 10. 7. 2025.",
            AGENCY,
            "Amended by 24/26 (20. 3. 2026, in force 28. 3. 2026), applied from its gazette page, posted by the Agency. "
            "Where it deletes words that stand between commas (čl. 7 st. 2, 18 st. 1 and 3), the comma that opened "
            "them is deleted too, and in čl. 18 st. 3 the closing one. Its čl. 5 adds 'став 2' to čl. 22 without a printed number. Its čl. 6 "
            "calls the new čl. 23 with the words 'који гласи' after the renumbering clause.",
            "Layout: čl. 17 st. 2 prints item '6)' on the line of item 5), set on a line of its own here; čl. 20 st. 1 is a "
            "table of three levels, its cells joined by ' | '. The forms the rulebook names (ОБ-П АВОРС …) are not in the file.",
            "Amendments: " + SEARCHED + " list 24/26 as the only amendment.",
        ],
    },
    {
        "slug": RECOGNITION, "rank": "bylaw",
        "title": "Правилник о поступку признавања стране високошколске квалификације",
        "gazette": "Službeni glasnik Republike Srpske 56/25",
        "url": AVORS + "Pravilnik_o_postupku_priznavanja_strane_visokoskolske_kvalifikacije25.pdf",
        "sha256": "de1e9352640bb1d692f75068d3c85e569c26b010b8d4a95d3d06c5c1c03d2c51",
        "reader": cover_lines, "start": "На основу члана 54. став 1.", "end": "Број: 1-02-2-151/25",
        "append_to_previous": ["Агенција).", "Правилник о накнадама).", "ЦИП)."],
        "published": published("56/25", "2025-07-02"),
        "notes": [
            "Bylaw of the director of the Agency for Higher Education under the Zakon o Agenciji za visoko obrazovanje "
            "Republike Srpske čl. 54 st. 1; in force 10. 7. 2025. It repealed the rulebook of the same title of 7 April "
            "2023 (čl. 14), which is not ingested.",
            AGENCY,
            "Amendments: " + SEARCHED + " list no amendment.",
        ],
    },
    {
        "slug": ACCREDITATION, "rank": "bylaw",
        "title": "Правилник о акредитацији високошколских установа и студијских програма",
        "gazette": "Službeni glasnik Republike Srpske 19/26",
        "url": AVORS + "Pravilnik_o_akreditaciji_VSU_SP_10_3_26.pdf",
        "sha256": "e99c1209892151c2b6a604219da804b40df0abf9efbdc715d9a80c80f9432e7a",
        "reader": cover_lines, "start": "На основу члана 43. став 1.", "end": "Број: 1-02-2-73/26", "title_above": True,
        "first_part": "I ОПШТЕ ОДРЕДБЕ", "flat_parts": "II ПОСЕБНИ ДИО / ",
        "append_to_previous": ["Стандарди за студијске програме).", "Комисија стручњака).", "ОБ АВОРС 13.", "АВОРС 14.",
                               "Регистар), који води Агенција."],
        "published": published("19/26", "2026-03-06"),
        "notes": [
            "Bylaw of the director of the Agency for Higher Education under the Zakon o Agenciji za visoko obrazovanje "
            "Republike Srpske čl. 43 st. 1; in force 14. 3. 2026. It repealed the rulebook of 30 December 2021 and its "
            "amendment of 26 December 2022 (čl. 46 st. 2), which are not ingested; the Agency's page still links the "
            "latter.",
            AGENCY,
            "Kept as published: čl. 40 has one paragraph, numbered '(1)'. Čl. 31 st. 1 is a table of four levels, its "
            "cells joined by ' | '. The forms the rulebook names (ОБ АВОРС …) are not in the file.",
            "Amendments: " + SEARCHED + " list no amendment.",
        ],
    },
]

LEVELS = "Ниво испуњености захтјева стандарда"
NO_PROOF = "Нема доказа или постоје непотпуни и/или неодговарајући докази "
# Tables and items the text layer runs together: (article, paragraph, printed lines, the same words as rows).
LAYOUT = {
    INITIAL: [
        ("čl. 17", 2, [" 10. и 6) Измјене"], [" 10. и", "6) Измјене"]),
        ("čl. 20", 1, [LEVELS, "Опис Критеријум за оцјену нивоа испуњености захтјева",
                       "ꟾ Захтјев није испуњен " + NO_PROOF + "о испуњености захтјева",
                       "ꟾ ꟾ Захтјев дјелимично испуњен Захтјев дјелимично спроведен",
                       "ꟾ ꟾ ꟾ Захтјев у потпуности испуњен Захтјев је планиран и спроведен"],
         [LEVELS + " | Опис | Критеријум за оцјену нивоа испуњености захтјева",
          "ꟾ | Захтјев није испуњен | " + NO_PROOF + "о испуњености захтјева",
          "ꟾ ꟾ | Захтјев дјелимично испуњен | Захтјев дјелимично спроведен",
          "ꟾ ꟾ ꟾ | Захтјев у потпуности испуњен | Захтјев је планиран и спроведен"])],
    ACCREDITATION: [
        ("čl. 31", 1, [LEVELS, "Опис", "Критеријуми за оцјену нивоа испуњености захтјева",
                       "I захтјев није испуњен", NO_PROOF + "испуњености захтјева",
                       "II захтјев дјелимично испуњен", "Захтјев је планиран, документован и/или дјелимично спроведен",
                       "III захтјев је претежно испуњен", "Захтјев је планиран, спроведен и прате се ефекти",
                       "IV захтјев у потпуности испуњен",
                       "Захтјев је планиран и спроведен и прате се ефекти и врше унапређења"],
         [LEVELS + " | Опис | Критеријуми за оцјену нивоа испуњености захтјева",
          "I | захтјев није испуњен | " + NO_PROOF + "испуњености захтјева",
          "II | захтјев дјелимично испуњен | Захтјев је планиран, документован и/или дјелимично спроведен",
          "III | захтјев је претежно испуњен | Захтјев је планиран, спроведен и прате се ефекти",
          "IV | захтјев у потпуности испуњен | Захтјев је планиран и спроведен и прате се ефекти и врше "
          "унапређења"])],
}

UNREPEALED = {"unrepealed": SEARCHED + " list no act repealing it"}
VALIDITY = {
    QA: dict(dates("2020-07-18", "čl. 51", LAW_WORDS), ends={
        "date": "2024-05-25", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 63", "words": LAW_WORDS,
        "repealed_by": {"act": "rs/" + AGENCY_LAW, "article": "čl. 62",
                        "words": "Ступањем на снагу овог закона престаје да важи Закон о обезбјеђењу квалитета у високом "
                                 "образовању Републике Српске",
                        "published": published("42/24", "2024-05-17")}},
             provisions=[dict({"provisions": ["čl. 16 st. 3", "čl. 16 st. 4", "čl. 24 st. 6", "čl. 24 st. 7",
                                              "čl. 24 st. 9"], "by": "16/23", "published": published("16/23", "2023-02-20")},
                              **dates("2023-02-28", "čl. 3", LAW_WORDS),
                              note="16/23 inserts čl. 16 st. 3 and 4 and čl. 24 st. 7, and replaces čl. 24 st. 6 and the "
                                   "former st. 8, now st. 9; the other paragraphs of both articles only change number")]),
    AGENCY_LAW: dict(dates("2024-05-25", "čl. 63", LAW_WORDS), ends=UNREPEALED),
    TITLES: dict(dates("2014-05-08", "čl. 28", LAW_WORDS), ends=UNREPEALED,
                 provisions=[dict({"provisions": ["čl. 6"], "by": "63/14", "published": published("63/14", "2014-07-18")},
                                  **dates("2014-07-26", "čl. 2", LAW_WORDS), note="63/14 čl. 1 replaces čl. 6")]),
    INITIAL: dict(dates("2025-07-10", "čl. 24", RULE_WORDS), ends=UNREPEALED,
                  provisions=[dict({"provisions": ["čl. 7 st. 2", "čl. 7 st. 3", "čl. 9", "čl. 16 st. 1", "čl. 18 st. 1",
                                                   "čl. 18 st. 3", "čl. 22 st. 2", "čl. 23"], "by": "24/26",
                                    "published": published("24/26", "2026-03-20")},
                                   **dates("2026-03-28", "čl. 7", RULE_WORDS),
                                   note="24/26 čl. 6 inserts čl. 23; the former čl. 23 is now čl. 24, its text unchanged")]),
    RECOGNITION: dict(dates("2025-07-10", "čl. 15", RULE_WORDS), ends=UNREPEALED),
    ACCREDITATION: dict(dates("2026-03-14", "čl. 46", "Правилник ступа на снагу осмог дана од дана објављивања"),
                        ends=UNREPEALED),
}


def check_hash(path: Path, expected: str) -> None:
    digest = hashlib.sha256(path.read_bytes()).hexdigest()
    if digest != expected:
        raise SystemExit(f"{path}: SHA-256 {digest}, expected {expected}")


def lay_out(act: dict) -> None:
    """Applies LAYOUT (line breaks and cell marks only) and takes a division title off the next one of its own level."""
    path = lb.folder(act) / "articles.jsonl"
    articles = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines()]
    for name, number, old, new in LAYOUT.get(act["slug"], []):
        paragraphs = next(a for a in articles if a["article"] == name)["paragraphs"]
        if paragraphs[number - 1].count("\n".join(old)) != 1:
            raise SystemExit(f"{act['slug']}: layout of {name} st. {number} not found")
        paragraphs[number - 1] = paragraphs[number - 1].replace("\n".join(old), "\n".join(new))
    for a in articles:
        if act.get("flat_parts") and a.get("part", "").startswith(act["flat_parts"]):
            a["part"] = a["part"][len(act["flat_parts"]):]
    path.write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")


def finish(act: dict) -> None:
    """The rank of a law, the validity dates and the final articles of the amending acts."""
    base = lb.folder(act)
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["rank"] = act["rank"]
    meta["notes"] = [n.replace("scripts/corpus/labour_bylaws.py", "scripts/corpus/rs_higher_education.py")
                     for n in meta["notes"]]
    meta["validity"] = dict(VALIDITY[act["slug"]], issue="MH-3003")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    rows = []
    for a in act.get("amendments", []):
        raw = (base / "raw" / a["file"]).read_bytes()
        lines = lb.text_lines(act, raw)
        if a.get("start"):
            lines = lines[next(i for i, line in enumerate(lines) if line.startswith(a["start"])):]
        final = lines.index(f"Члан {a['article'].split()[1]}.")
        rows.append({"act": a["act"], "title": a["title"], "number": a["number"], "article": a["article"],
                     "paragraphs": [lines[final + 1]], "source": a["url"] + ", text layer (pdf_text.py)",
                     "issue": "MH-3003"})
    if rows:
        (base / "amending_acts.jsonl").write_text("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows),
                                                  encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the files in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the cut-out lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        act["jurisdiction"] = "rs"
        if args.list:
            print("\n".join(lb.source_lines(act, args.offline)))
            continue
        lb.build(act, args.offline)
        raw = lb.folder(act) / "raw"
        check_hash(raw / "source.pdf", act["sha256"])
        for a in act.get("amendments", []):
            check_hash(raw / a["file"], a["sha256"])
        lay_out(act)
        finish(act)
        hib.note_mixed_script(act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
