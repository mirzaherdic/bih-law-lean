#!/usr/bin/env python3
"""Ingests implementing bylaws of the tax laws in corpus/ (roadmap phase 4, tax sweep, stage 1b; MH-74).

  python3 scripts/corpus/tax_bylaws.py [--offline] [--only SLUG] [--list]

Scope: the main rulebooks of the tax laws in corpus/ whose text is freely available from an official source as text
(not a scan). The full list of bylaws looked at, with what could not be read and why, is in corpus/SOURCES.md
("Tax bylaws (MH-74)"); this file records, per ingested bylaw, its source, how the act is cut out of its source and
every correction, so the ingest can be repeated when a bylaw is amended (roadmap phase 6).

Sources:
  - state: act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML). The Indirect Taxation Authority's
    PDFs of the same acts (uino.gov.ba) are OCR'd scans ('Članl.', 'dužnrka') and are not used.
  - FBiH: the Tax Administration of FBiH's unofficial consolidated texts ('neslužbena prečišćena verzija'), PDFs with
    a text layer listed by its API (https://pufbih.ba/api/regulations/public/all, entries 'pravilnici'; see
    scripts/corpus/tax.py). Gazette pages of Službene novine FBiH need a subscription, and the Government's register
    of laws does not hold ministerial rulebooks. Not compared word by word with the amending rulebooks (the Tax
    Administration's consolidations of the laws were found to misapply some words, MH-291, MH-293); each act's notes
    say so.
  - RS: gazette pages of Službeni glasnik Republike Srpske posted by the Ministry of Finance (vladars.net
    .../mf/PAO/PublishingImages/Pages/default/ and .../mf/Documents/), read from the Wayback Machine since
    vladars.net does not answer from the runner. Each act is cut from its enacting sentence ('На основу члана …',
    kept as the entry "preambula") to its signature line ('Број: …'), as in labour_bylaws.py.

Forms and annexes (obrasci, prilozi, anexi with instructions for filling in forms) printed after an act's last article
are not ingested; each act's notes say so. --offline re-splits the originals already downloaded to
corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
import unicodedata
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws as lb  # noqa: E402  (cut, sources, continuation joins and amendments are shared)
from fetch_act import ROOT, check_sequence, count_articles, split_articles  # noqa: E402

WAYBACK = "https://web.archive.org/web/{}id_/{}"
SL = "https://www.sluzbenilist.ba/page/akt/"
PUFBIH = "https://www.pufbih.ba/v1/public/upload/zakoni/"
PUFBIH_API = "https://pufbih.ba/api/regulations/public/all"
RS_MF = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/"
RS_MF_PAO = RS_MF + "PAO/PublishingImages/Pages/default/"
# The Tax Administration's footnotes on the dates of the amending rulebooks ('1 Objavljen u "Službenim novinama
# Federacije BiH" 15.12.2023. godine – stupio na snagu …'), which pdf_text.py leaves in the text of the first page.
FBIH_FOOTNOTE = re.compile(r"^\d{1,2} Objavljen ")

STATE_SOURCE = ("Text: the act page of Službeni glasnik BiH on sluzbenilist.ba (free HTML). sluzbenilist.ba says the act "
                "'was not entered in Bosnian' ('Ovaj akt nije unešen na bosanskom jeziku'); the Latin text on the page is "
                "the one taken. The Indirect Taxation Authority posts the gazette pages (uino.gov.ba, PROPISI/…) as an "
                "OCR'd scan whose text layer misreads letters and joins words, so it was not used.")
FBIH_SOURCE = ("Text: the Tax Administration of FBiH's unofficial consolidated text ('neslužbena prečišćena verzija'), PDF "
               "with a text layer, listed by its API (" + PUFBIH_API + ", entry 'pravilnici'). It is not an official "
               "consolidation and was **not compared word by word** with the original and amending rulebooks (the Tax "
               "Administration posts them too, see source_urls); its consolidations of the tax laws misapplied some "
               "words (MH-291, MH-293). Gazette pages of Službene novine FBiH need a subscription. Footnotes of the PDF "
               "(which amending act changed a provision) are dropped by pdf_text.py.")
RS_SOURCE = ("Text: the gazette page as posted by the RS Ministry of Finance (vladars.net); vladars.net does not answer "
             "from the runner, so the PDF was read from the Wayback Machine snapshot named in source_urls. The PDF has a "
             "text layer (Cyrillic, extracted by pdf_text.py).")
RS_NO_LIST = ("Amendments: Službeni glasnik Republike Srpske has no free act lists (corpus/SOURCES.md) and the Ministry of "
              "Finance's archived folders (Wayback CDX of vladars.net/…/mf/, 2026-12-15) hold no amending act of this "
              "title, so a later amendment or repeal cannot be excluded.")
FBIH_TOC = ("Amendments: the gazette numbers are those the Tax Administration lists; the act lists of Službene novine FBiH "
            "2016–2026 (gazette_toc.py, MH-74, checked 2026-12-15; issues 2018/090, 2019/059, 2019/061, 2022/004–005 list "
            "no act and were not checked) show {}.")
STATE_TOC = ("Amendments: no amending act of this title in the act lists of Službeni glasnik BiH {} (gazette_toc.py, "
             "MH-74; issues with no act list and an inconclusive PDF not covered).")


def fbih_act(slug: str, title: str, gazette: str, law: str, url: str, start: str, end: str, notes: list[str],
             originals: list[str], **extra) -> dict:
    act = {"jurisdiction": "fbih", "slug": slug, "title": title, "gazette": gazette, "law": law, "url": url,
           "start": start, "end": end, "preamble_start": "", "consolidated": True,
           "notes": notes[:1] + [FBIH_SOURCE] + notes[1:], "also": originals,
           "layout": {"lettered_titles": True}, "drop_pattern": FBIH_FOOTNOTE}
    act.update(extra)
    return act


def rs_act(slug: str, title: str, gazette: str, law: str, snapshot: str, url: str, start: str, end: str,
           notes: list[str], **extra) -> dict:
    act = {"jurisdiction": "rs", "slug": slug, "title": title, "gazette": gazette, "law": law,
           "url": WAYBACK.format(snapshot, url), "start": start, "end": end,
           "notes": notes[:1] + [RS_SOURCE] + notes[1:] + [RS_NO_LIST]}
    act.update(extra)
    return act


ACTS = [
    {
        "jurisdiction": "state",
        "slug": "pravilnik-o-provodjenju-postupka-prinudne-naplate-indirektnih-poreza",
        "title": "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza",
        "gazette": "Službeni glasnik BiH 35/20",
        "law": "Zakon o postupku prinudne naplate indirektnih poreza čl. 23 st. 3",
        "url": SL + "9BsmhtZT82Y=",
        "start": "Na osnovu člana 15. Zakona o Upravi za indirektno oporezivanje",
        "end": "Broj 01-02-2-504-9/20",
        "notes": [
            "Bylaw of the Director of the Indirect Taxation Authority, with the consent of its Governing Board, under "
            "Zakon o postupku prinudne naplate indirektnih poreza čl. 23 st. 3 and Zakon o Upravi za indirektno "
            "oporezivanje čl. 15 (procedure of enforced collection of indirect taxes), 10 June 2020 (Broj "
            "01-02-2-504-9/20). Službeni glasnik BiH 35/20 (19. 6. 2020).",
            STATE_SOURCE,
            STATE_TOC.format("2020–2026"),
        ],
    },
    {
        "jurisdiction": "state",
        "slug": "pravilnik-o-kontroli-i-ogranicenoj-provjeri-indirektnih-poreza",
        "title": "Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza",
        "gazette": "Službeni glasnik BiH 68/16, 84/24",
        "law": "Zakon o sistemu indirektnog oporezivanja u BiH čl. 14; Zakon o postupku indirektnog oporezivanja čl. 88–91",
        "url": SL + "05gg8I2EKnc=",
        "start": "Na osnovu člana 14. Zakona o sistemu indirektnog oporezivanja",
        "end": "Broj UO 02-02-101/14",
        "notes": [
            "Bylaw of the Governing Board of the Indirect Taxation Authority under Zakon o sistemu indirektnog "
            "oporezivanja u Bosni i Hercegovini čl. 14 (limited checks under Zakon o postupku indirektnog oporezivanja "
            "čl. 88–91, and tax control), adopted at its 12th session on 2 September 2016. Službeni glasnik BiH 68/16 "
            "(13. 9. 2016).",
            STATE_SOURCE,
            "Not an official consolidated text: 68/16 with the Pravilnik o izmjenama i dopunama Pravilnika o kontroli i "
            "ograničenoj provjeri indirektnih poreza (Službeni glasnik BiH 84/24, 6. 12. 2024, Governing Board, 2 December "
            "2024; act page on sluzbenilist.ba) applied: čl. 6 replaced, a new st. 3 in čl. 12 (st. 3 and 4 renumbered 4 "
            "and 5 and reworded), words added in čl. 19 st. 2, čl. 23 st. 1 and čl. 35 st. 3. In čl. 19 st. 2 the words "
            "are put right after 'šef grupe za reviziju i kontrolu', as 84/24 čl. 3 says, before 'u regionalnom uredu'.",
            STATE_TOC.format("2016–2026 other than 84/24"),
        ],
        "amendments": [{"act": "84/24", "file": "84-24.html", "url": SL + "5qDnfmgbL40="}],
    },
    fbih_act(
        "pravilnik-o-primjeni-zakona-o-porezu-na-dohodak",
        "Pravilnik o primjeni Zakona o porezu na dohodak",
        "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, "
        "22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
        "Zakon o porezu na dohodak (FBiH)",
        "https://pufbih.ba/v1/public/upload/zakoni/04122026/"
        "04122026PRECISCENI_Pravilnik_o_primjeni_Zakona_o_porezu_na_dohodak_62-26.pdf",
        "POGLAVLJE I. OSNOVNE ODREDBE", "Broj 05-02-2- 4431/21-1",
        [
            "Bylaw of the Federal Minister of Finance implementing the Zakon o porezu na dohodak (FBiH), June 2021 "
            "(Broj 05-02-2-4431/21-1); it replaced the rulebook of 67/08 (and its amendments to 21/20), which the Tax "
            "Administration marks 'nije u primjeni'. In force on the eighth day after publication, some provisions "
            "applied later (čl. 86).",
            "Version: the Tax Administration's consolidation dated 4 December 2026, which lists 48/21 and seventeen "
            "amending rulebooks to 62/26.",
            "Annexes (ANEX 1 … with instructions for filling in the forms PK-1001, MIP-1023 and others) and the forms "
            "printed after čl. 86 are not ingested.",
            FBIH_TOC.format("exactly these seventeen amending rulebooks after 48/21 and nothing later (the amendments "
                            "listed there before 48/21, 52/16 … 21/20, are of the 67/08 rulebook)"),
        ],
        [PUFBIH + "e575a-pravilnik-o-primjeni-zakona-o-porezu-na-dohodak.pdf"],
        joins=["(Sadržaj Obračunskog lista plaća (Obrazac", "(Popisna lista dugotrajne imovine (Obrazac",
               "(Evidencija potraživanja i obaveza (Obrazac",
               "(Mjesečni izvještaj o isplaćenim plaćama, ostvarenim koristima i drugim oporezivim prihodima zaposlenika"],
    ),
    fbih_act(
        "pravilnik-o-primjeni-zakona-o-porezu-na-dobit",
        "Pravilnik o primjeni Zakona o porezu na dobit",
        "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, "
        "39/26",
        "Zakon o porezu na dobit (FBiH) čl. 60 st. 1",
        "https://pufbih.ba/v1/public/upload/zakoni/03062026%20Pravilnik%20o%20primjeni%20Zakona%20o%20porezu%20na%20"
        "dobit%2039-26.pdf",
        "I. OSNOVNE ODREDBE", "Broj 05-02-6359/16",
        [
            "Bylaw of the Federal Minister of Finance under Zakon o porezu na dobit (FBiH) čl. 60 st. 1 (the enacting "
            "sentence of 88/16 as posted by the Tax Administration), October 2016 (Broj 05-02-6359/16); in force on the "
            "eighth day after publication (čl. 126).",
            "Version: the Tax Administration's consolidation dated 3 June 2026, which lists 88/16 and eleven amending "
            "rulebooks to 39/26.",
            "Forms printed after čl. 126 are not ingested.",
            FBIH_TOC.format("exactly these eleven amending rulebooks and nothing later (36/24 is listed under the "
                            "Government of FBiH as issuing body)"),
        ],
        [PUFBIH + "cbc44-pravilnik-o-primjeni-zakona-o-porezu-na-dobit.pdf"],
    ),
    fbih_act(
        "pravilnik-o-transfernim-cijenama",
        "Pravilnik o transfernim cijenama",
        "Službene novine Federacije BiH 67/16, 92/24",
        "Zakon o porezu na dobit (FBiH)",
        PUFBIH + "ae0c4-pravilnik-o-transfernim-cijenama-preciscen-tekst.pdf",
        "I. OSNOVNE ODREDBE", "Broj 05-02-5188/16",
        [
            "Bylaw of the Federal Minister of Finance on transfer prices (Zakon o porezu na dobit (FBiH)), August 2016 "
            "(Broj 05-02-5188/16); in force on the day after publication, čl. 71–74 and 91 applied from 1 January 2018 "
            "(čl. 97).",
            "ANEX I (instructions for the annual report CBC-901) and the forms TP-900, TP-902 and CBC-901 printed after "
            "čl. 97 are not ingested.",
            "The formulas in čl. 14, 17, 23 and 26 are printed in the PDF as mathematical italic letters (U+1D400–1D7FF) "
            "laid out as fractions; the letters are mapped to plain ones (NFKC) and each formula's lines are kept in "
            "the order the PDF draws them, so a fraction's numerator and denominator follow each other on one line. "
            "Read them against the source PDF.",
            FBIH_TOC.format("67/16 and 92/24 and nothing else of this title"),
        ],
        [PUFBIH + "24bd8-pravilnik-o-transfernim-cijenama.pdf",
         PUFBIH + "80e33-pravilnik-o-izmjenama-pravilnika-o-transfernim-cijenama-92-24.pdf"],
        replace_lines=[
            ("IV. POSTUPAK DOKAZIVANJAA.", "IV. POSTUPAK DOKAZIVANJA",
             "the letter of the sub-title 'A. Dokumentacija' is drawn at the end of the chapter title"),
            ("Dokumentacija", "A. Dokumentacija", "that letter put back before the sub-title"),
            ("Princip van dohvata ruke", "A. Princip van dohvata ruke",
             "the consolidation drops the letter; the Tax Administration's copy of 67/16 prints 'III. UTVRĐIVANJE "
             "TRANSFERNIH CIJENAA.' over 'Princip van dohvata ruke', the letter drawn at the end of the chapter title"),
        ],
        math=True,
    ),
    fbih_act(
        "pravilnik-o-poreznoj-rezidentnosti",
        "Pravilnik o poreznoj rezidentnosti",
        "Službene novine Federacije BiH 33/22, 89/22, 21/24",
        "Zakon o porezu na dohodak (FBiH), Zakon o porezu na dobit (FBiH)",
        "https://pufbih.ba/v1/public/upload/zakoni/b4848-7b55c-pravilnik-o-poreznoj-rezidentnosti-precisceni-21-24.pdf",
        "I. OSNOVNE ODREDBE", "Broj 05-02-2-2805/22",
        [
            "Bylaw of the Federal Minister of Finance on tax residence (for the double taxation treaties and other "
            "purposes; Zakon o porezu na dohodak (FBiH) čl. 2, Zakon o porezu na dobit (FBiH)), April 2022 (Broj "
            "05-02-2-2805/22); in force on the eighth day after publication, applied from 1 June 2022 (čl. 35). It "
            "repealed the Pravilnik o izdavanju potvrde o rezidentnosti (15/14; čl. 34).",
            "The heading 'Član 7.' is missing from the source: the consolidated text, and the Tax Administration's copy "
            "of 33/22 (both its 'Bosnian' and 'Croatian' files), go from čl. 6 to the title of chapter III and the "
            "article title '(Određivanje rezidentnosti fizičkih lica)' and then to čl. 8. The heading 'Član 7.' is "
            "inserted above that article title (insert_before).",
            "Cut at the end of čl. 35 (signature 'Broj 05-02-2-2805/22'): the consolidated text then prints the final "
            "article of an amending rulebook ('Član 4. (Stupanje na snagu)', signature 'Broj 05-02-2-2805-2/22, Marta "
            "2024') and four annexes with instructions for the forms ZCOR-101, ZCOR-103, CON-108, CON-109; none is "
            "ingested, nor the forms.",
            FBIH_TOC.format("33/22, 89/22, 21/24 and nothing else of this title"),
        ],
        [PUFBIH + "6a572-pravilnik-o-poreznoj-rezidentnosti-33-22.pdf",
         PUFBIH + "37c2e-pravilnik-o-izmjenama-i-dopunama-pravilnika-poreznoj-rezidentnosti-89-22.pdf",
         "https://pufbih.ba/v1/public/upload/zakoni/762a3-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-poreznoj-"
         "rezidentnosti-21-24.pdf"],
        insert_before=[("(Određivanje rezidentnosti fizičkih lica)", "Član 7.")],
    ),
    {
        "jurisdiction": "fbih",
        "slug": "pravilnik-o-poreznim-prijavama",
        "title": "Pravilnik o poreznim prijavama",
        "gazette": "Službene novine Federacije BiH 36/24",
        "law": "Zakon o Poreznoj upravi Federacije BiH",
        "url": PUFBIH + "015d9-pravilnik-o-poreznim-prijavama.pdf",
        "start": "I. UVODNE ODREDBE",
        "end": "Broj 05-02-2-1448/24-1",
        "preamble_start": "",
        "also": [],
        "notes": [
            "Bylaw of the Federal Minister of Finance on tax returns and electronic filing with the Tax Administration "
            "(Zakon o Poreznoj upravi Federacije BiH), May 2024 (Broj 05-02-2-1448/24-1); in force on the eighth day "
            "after publication (čl. 38). The Tax Administration marks the earlier Pravilnik o postupku podnošenja "
            "poreznih prijava (66/02 … 87/20) 'nije u primjeni'.",
            "Text: the Tax Administration of FBiH's copy of 36/24 (PDF with a text layer, listed by its API, " + PUFBIH_API
            + "; not the gazette page, which needs a subscription; not compared with it). The Tax Administration lists "
            "no amendment.",
            "The source prints čl. 22 twice, word for word, at the foot of one page and the top of the next; the second "
            "copy is dropped (drop_repeat).",
            FBIH_TOC.format("36/24 and no amending act of this title"),
        ],
        "drop_repeat": [("Član 22.", 4)],
    },
    rs_act(
        "pravilnik-o-amortizaciji-stalnih-sredstava-u-poreske-svrhe",
        "Правилник о амортизацији сталних средстава у пореске сврхе",
        "Službeni glasnik Republike Srpske 96/17", "Zakon o porezu na dobit (RS) čl. 12a st. 8",
        "20220121164907", RS_MF_PAO + "%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D0%B0%D0%BC"
        "%D0%BE%D1%80%D1%82%D0%B8%D0%B7%D0%B0%D1%86%D0%B8%D1%98%D0%B8%20%D1%81%D1%82%D0%B0%D0%BB%D0%BD%D0%B8%D1%85%20"
        "%D1%81%D1%80%D0%B5%D0%B4%D1%81%D1%82%D0%B0%D0%B2%D0%B0%20%D1%83%20%D0%BF%D0%BE%D1%80%D0%B5%D1%81%D0%BA%D0%B5"
        "%20%D1%81%D0%B2%D1%80%D1%85%D0%B5%20%D0%A1%D0%93%20%D0%A0%D0%A1%2096-17.pdf",
        "На основу члана 12а. став 8. Закона о порезу на добит", "Број: 06.05/020-2367/17",
        [
            "Bylaw of the RS Minister of Finance under Zakon o porezu na dobit (RS) čl. 12a st. 8 (94/15, 1/17) "
            "(depreciation of fixed assets for tax purposes), 13 October 2017; in force on the eighth day after "
            "publication (čl. 11). Službeni glasnik Republike Srpske 96/17 pp. 11–12. It repealed the Правилник о "
            "примјени годишњих амортизационих стопа (47/16; čl. 10).",
            "The form ОА (Прилог, čl. 9) is not ingested.",
            "It rests on čl. 12 and 12a of the law as worded by 1/17; the law was later amended (58/19, 48/24, 114/25), "
            "and whether those amendments call for a new rulebook was not checked.",
        ],
    ),
    rs_act(
        "pravilnik-o-transfernim-cijenama-i-metodama-za-njihovo-utvrdjivanje",
        "Правилник о трансферним цијенама и методама за њихово утврђивање",
        "Službeni glasnik Republike Srpske 47/16", "Zakon o porezu na dobit (RS) čl. 35",
        "20220120131448", RS_MF_PAO + "%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D1%82%D1%80"
        "%D0%B0%D0%BD%D1%81%D1%84%D0%B5%D1%80%D0%BD%D0%B8%D0%BC%20%D1%86%D0%B8%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20"
        "%D0%B8%20%D0%BC%D0%B5%D1%82%D0%BE%D0%B4%D0%B0%D0%BC%D0%B0%20%D0%B7%D0%B0%20%D1%9A%D0%B8%D1%85%D0%BE%D0%B2%D0"
        "%BE%20%D1%83%D1%82%D0%B2%D1%80%D1%92%D0%B8%D0%B2%D0%B0%D1%9A%D0%B5%20%D0%A1%D0%93%20%D0%A0%D0%A1%2047-16.pdf",
        "На основу члана 35. Закона о порезу на добит", "Број: 06.05/020-1323/16",
        [
            "Bylaw of the RS Minister of Finance under Zakon o porezu na dobit (RS) čl. 35 (94/15) (transfer prices "
            "and methods for determining them), 2016. Službeni glasnik Republike Srpske 47/16 (gazette number from the "
            "Ministry's file name; the page header printed in the PDF is the page number only).",
            "Article titles are printed above the article headings ('Трансакције' above 'Члан 2.'; split_articles "
            "with title_above).",
            "The two-column layout draws the head of a form (the annual return of controlled transactions, 'Годишња "
            "пријава контролисаних трансакција с повезаним лицима', its table of loans from related persons) inside "
            "čl. 11 st. 3; those lines are dropped (from 'Назив пореског обвезника Адреса сједишта' to the form's column "
            "numbers '12 3 4 5 678 9 10'), and the form is not ingested.",
            "Kept as published: čl. 11 has two paragraphs numbered (4).",
        ],
        layout={"title_above": True},
        drop=[("Назив пореског обвезника Адреса сједишта", "дијаном распона")],
        joins=["(3) У случају када је релевантни финансијски индикатор, који је изведен"],
        corrections=[("са ме- дијаном", "са медијаном", "a word hyphenated at the foot of a column")],
    ),
    rs_act(
        "pravilnik-o-uslovima-i-nacinu-oporezivanja-porezom-po-odbitku",
        "Правилник о условима и начину опорезивања порезом по одбитку",
        "Službeni glasnik Republike Srpske 115/17", "Zakon o porezu na dobit (RS) čl. 52 st. 4",
        "20191017061625", RS_MF + "Documents/%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D1%83"
        "%D1%81%D0%BB%D0%BE%D0%B2%D0%B8%D0%BC%D0%B0%20%D0%B8%20%D0%BD%D0%B0%D1%87%D0%B8%D0%BD%D1%83%20%D0%BE%D0%BF%D0"
        "%BE%D1%80%D0%B5%D0%B7%D0%B8%D0%B2%D0%B0%D1%9A%D0%B0%20%D0%BF%D0%BE%D1%80%D0%B5%D0%B7%D0%BE%D0%BC%20%D0%BF%D0"
        "%BE%20%D0%BE%D0%B4%D0%B1%D0%B8%D1%82%D0%BA%D1%83%20%D0%A1%D0%93%20%D0%A0%D0%A1%20115_17.pdf",
        "На основу члана 52. став 4. Закона о порезу на добит", "Број: 06.05/020-3162/17",
        [
            "Bylaw of the RS Minister of Finance under Zakon o porezu na dobit (RS) čl. 52 st. 4 (94/15, 1/17) "
            "(withholding tax), December 2017. Službeni glasnik Republike Srpske 115/17 (23. 12. 2017).",
            "The forms (Прилог 1, Образац 10 / Form 10, and the others after the signature) are not ingested.",
        ],
        corrections=[(" 23.12.2017. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 115 35", "",
                      "the running header of p. 35, which the PDF draws at the end of čl. 4 tač. 4")],
    ),
    rs_act(
        "pravilnik-o-uslovima-nacinu-i-postupku-ostvarivanja-prava-na-oporezivanje-dohotka-iz-stranih-izvora",
        "Правилник о условима, начину и поступку остваривања права на опорезивање дохотка из страних извора",
        "Službeni glasnik Republike Srpske 98/15", "Zakon o porezu na dohodak (RS) čl. 46 st. 7",
        "20220120124720", RS_MF_PAO + "%D0%9F%D1%80%D0%B0%D0%B2%D0%B8%D0%BB%D0%BD%D0%B8%D0%BA%20%D0%BE%20%D1%83%D1%81"
        "%D0%BB%D0%BE%D0%B2%D0%B8%D0%BC%D0%B0%2c%20%D0%BD%D0%B0%D1%87%D0%B8%D0%BD%D1%83%20%D0%B8%20%D0%BF%D0%BE%D1%81"
        "%D1%82%D1%83%D0%BF%D0%BA%D1%83%20%D0%BE%D1%81%D1%82%D0%B2%D0%B0%D1%80%D0%B8%D0%B2%D0%B0%D1%9A%D0%B0%20%D0%BF"
        "%D1%80%D0%B0%D0%B2%D0%B0%20%D0%BD%D0%B0%20%D0%BE%D0%BF%D0%BE%D1%80%D0%B5%D0%B7%D0%B8%D0%B2%D0%B0%D1%9A%D0%B0"
        "%20%D0%B4%D0%BE%D1%85%D0%BE%D1%82%D0%BA%D0%B0%20%D0%B8%D0%B7%20%D1%81%D1%82%D1%80%D0%B0%D0%BD%D0%B8%D1%85%20"
        "%D0%B8%D0%B7%D0%B2%D0%BE%D1%80%D0%B0%20%D0%A1%D0%93%20%D0%A0%D0%A1%2098-15.pdf",
        "На основу члана 46. став 7. Закона о порезу на доходак", "Број: 06.05/020-2712/15",
        [
            "Bylaw of the RS Minister of Finance under Zakon o porezu na dohodak (RS) čl. 46 st. 7 (60/15) (taxation "
            "of a qualified investor's income from foreign sources), 24 November 2015; in force on the eighth day after "
            "publication (čl. 10). Službeni glasnik Republike Srpske 98/15 (1. 12. 2015) p. 2.",
            "The gazette's masthead, which the PDF draws between the enacting sentence and the title, is dropped "
            "(from 'СЛУЖБЕНИ ГЛАСНИК' to the title 'ПРАВИЛНИК').",
        ],
        drop=[("СЛУЖБЕНИ ГЛАСНИК", "ПРАВИЛНИК")],
        corrections=[(" 1.12.2015. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 98 3", "",
                      "the running header of p. 3, which the PDF draws at the end of čl. 6 st. 1 tač. 1")],
    ),
]


def unique(act: dict, lines: list[str], test, what: str) -> int:
    hits = [i for i, line in enumerate(lines) if test(line)]
    if len(hits) != 1:
        raise SystemExit(f"{act['slug']}: {what} matches {len(hits)} lines")
    return hits[0]


def prepare_lines(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The act's lines after the cut and every listed correction, and the notes recording them."""
    lines = lb.cut(act, lb.text_lines(act, lb.source(act, offline)))
    notes = []
    if act.get("drop_pattern"):
        dropped = [line for line in lines if act["drop_pattern"].match(line)]
        lines = [line for line in lines if not act["drop_pattern"].match(line)]
        if dropped:
            notes.append(f"Dropped {len(dropped)} line(s) of footnotes on the dates of the amending acts, which the "
                         f"source prints at the foot of a page and pdf_text.py leaves in the text: "
                         + " / ".join(dropped) + ".")
    for heading, count in act.get("drop_repeat", []):
        hits = [i for i, line in enumerate(lines) if line == heading]
        if len(hits) != 2 or lines[hits[0]:hits[0] + count + 1] != lines[hits[1]:hits[1] + count + 1]:
            raise SystemExit(f"{act['slug']}: drop_repeat {heading!r} does not find two equal blocks")
        del lines[hits[1]:hits[1] + count + 1]
    for old, new, why in act.get("replace_lines", []):
        i = unique(act, lines, lambda line: line == old, f"replace_lines {old!r}")
        lines[i:i + 1] = new.split("\n")
        notes.append(f"Line '{old}' replaced by '{new}' ({why}).")
    if act.get("math"):  # mathematical italic letters of the formulas → plain letters
        lines = ["".join(unicodedata.normalize("NFKC", c) if 0x1D400 <= ord(c) <= 0x1D7FF else c for c in line)
                 for line in lines]
    for before, new in act.get("insert_before", []):
        i = unique(act, lines, lambda line: line == before, f"insert_before {before!r}")
        lines.insert(i, new)
    for first in act.get("joins", []):
        i = unique(act, lines[:-1], lambda line: line.startswith(first), f"join {first!r}")
        lines[i:i + 2] = [lines[i] + " " + lines[i + 1]]
    lines, joined = lb.join_continuations(lines)
    joined += [f"'{first[:30]}' + the next line" for first in act.get("joins", [])]
    if joined:
        notes.append(f"Lines joined (a paragraph broken in the source, {len(joined)}): " + "; ".join(joined) + ".")
    for old, new, why in act.get("corrections", []):
        i = unique(act, lines, lambda line: old in line, f"correction {old!r}")
        lines[i] = lines[i].replace(old, new)
        notes.append(f"Corrected: '{old}' → '{new}' ({why}).")
    return lines, notes


def build(act: dict, offline: bool) -> None:
    lines, extra = prepare_lines(act, offline)
    notes = list(act["notes"]) + extra
    articles = split_articles(lines, preamble_start=act.get("preamble_start", act["start"]), **act.get("layout", {}))
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['slug']}: irregular article sequence: {problems}")
    if act.get("amendments"):
        log = lb.apply_amendments(act, articles, offline)
        notes.append("Amendments applied by scripts/corpus/tax_bylaws.py (amend.py, edits in scripts/corpus/amendments/"
                     f"{act['jurisdiction']}-{act['slug']}.json; every inserted text was found in the amending act): "
                     + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": "bylaw",
        "gazette": act["gazette"],
        "source_urls": [act["url"]] + act.get("also", []) + [a["url"] for a in act.get("amendments", [])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": act.get("consolidated", False),
        "articles": count_articles(articles),
        "notes": notes,
    }
    base = lb.folder(act)
    old = base / "meta.json"
    if old.exists():  # keep notes added by later stages (norms_partial)
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial",):
            if key in previous:
                meta[key] = previous[key]
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the prepared lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        if args.list:
            print("\n".join(prepare_lines(act, args.offline)[0]))
            continue
        build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
