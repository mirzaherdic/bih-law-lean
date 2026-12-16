#!/usr/bin/env python3
"""Ingests implementing bylaws of the education laws (roadmap phase 4, education sweep, stage 1b; MH-143).

  python3 scripts/corpus/education_bylaws.py [--offline] [--only SLUG] [--list]

Scope: the main bylaws of the education laws in corpus/ (MH-142, MH-240-MH-249) that are freely available from an
official source, at most about twelve acts. The survey of the four legal orders, with what could not be read and why,
is in corpus/SOURCES.md ("Education bylaws (MH-143)").

Sources:
  - RS: the rulebooks of the Minister of Education and Culture under the Zakon o srednjem obrazovanju i vaspitanju,
    as the Ministry posts them on its page of secondary-education regulations ('Средње образовање', vladars.rs). The
    site does not answer from the runner, so the PDFs are read from the Wayback Machine (snapshot URLs below; the
    page itself was read in its capture of 13 January 2026). Each PDF is the Ministry's own copy of the act, not a
    gazette page: a cover page ('РЕПУБЛИКА СРПСКА / МИНИСТАРСТВО ПРОСВЈЕТЕ И КУЛТУРЕ / ПРАВИЛНИК … / Бања Лука, …'),
    the act from its enacting sentence ('На основу члана …', kept as the entry "preambula") to the signature line
    ('Број: … МИНИСТАР …'), then annexes (forms) and the Ministry's explanatory statement (Образложење), which are cut
    off. The text layer is Cyrillic and clean (pdf_text.py).
  - state: the act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML). The HEA's accreditation criteria
    (96/16, 47/17; MH-420), printed after the decision's signature, are kept as the entry "Kriteriji" and were compared
    with the Agency's PDFs.

MH-420 added the RS rulebooks on the final and matura examinations of vocational and technical schools and of music
schools (34/25) and the rulebook on documentation and records in secondary school (71/19, with the amending rulebook
58/24 applied by amend.py), and the two state accreditation decisions; what it could not find is in corpus/SOURCES.md
("Education bylaws, part 2 (MH-420)").

Forms (prilozi, obrasci) printed after an act's signature are not ingested; each act's notes say so. --offline re-splits
the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import health_insurance_bylaws as hib  # noqa: E402  (note_mixed_script)
import labour_bylaws as lb  # noqa: E402  (source, cut, joins, corrections, amendments and the build are shared)

WAYBACK = "https://web.archive.org/web/{}id_/{}"
MPK = "https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mpk/"
MPK_NET = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpk/"
MPK_PAGE = ("https://web.archive.org/web/20260113115252/https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mpk/PAO/Pages/"
            "Srednje_obrazovanje.aspx")
SL = "https://www.sluzbenilist.ba/page/akt/"
LAW_RS = "Zakon o srednjem obrazovanju i vaspitanju (RS; corpus/rs/zakon-o-srednjem-obrazovanju-i-vaspitanju)"

RS_SOURCE = ("Text: the Ministry of Education and Culture's own copy of the act (not a gazette page), as posted on its "
             "page of secondary-education regulations (" + MPK_PAGE + ", the capture of 13 January 2026, which still "
             "lists the act); vladars.rs does not answer from the runner, so the PDF was read from the Wayback Machine "
             "snapshot named in source_urls. The PDF opens with a cover page (the Ministry, the act's title, 'Бања "
             "Лука' and a month) and ends, after the signature, with the Ministry's explanatory statement "
             "(Образложење); both are cut off. The text layer is Cyrillic (pdf_text.py). The Službeni glasnik "
             "Republike Srpske pages of the act were not found with a readable text layer (the gazette needs a login; "
             "the pages a school posts, gimnazijaprnjavor.com, have a text layer that lacks most Cyrillic letters), so "
             "the text was not checked against the gazette.")
RS_TOC = ("the act lists of Službeni glasnik Republike Srpske 2018–2026 (gazette_toc.py --gazette rs, read 2026-12-16, "
          "MH-143)")
FORMS = "The forms printed after the signature ({}) are not ingested."
NO_AMENDMENT = ("Amendments: " + RS_TOC + " list this act and no act amending or repealing it (patterns for each title, "
                "with 'OBRAZOVANJ' for every act on education); the Ministry's page of January 2026 lists none either.")


def mpk(snapshot: str, path: str, host: str = MPK) -> str:
    """A Wayback snapshot of a file under the Ministry's folder, its Cyrillic name percent-encoded."""
    return WAYBACK.format(snapshot, host + urllib.parse.quote(path, safe="/"))


def rs_act(slug: str, title: str, gazette: str, law: str, url: str, start: str, end: str, notes: list[str],
           **extra) -> dict:
    act = {"jurisdiction": "rs", "slug": slug, "title": title, "gazette": gazette, "law": law, "url": url,
           "start": start, "end": end, "notes": notes[:1] + [RS_SOURCE] + notes[1:]}
    act.update(extra)
    return act



HEA_DOCS = "https://hea.gov.ba/Content/Read/dokumenti-akreditacije"


def state_criteria(slug: str, title: str, gazette: str, page: str, end: str, notes: list[str],
                   differences: list[tuple[str, str]]) -> dict:
    """A decision of the HEA director whose criteria follow the signature as an annex ('KRITERIJI …'), kept as the
    entry "Kriteriji" (MH-420)."""
    return {
        "jurisdiction": "state", "slug": slug, "title": title, "gazette": gazette,
        "law": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini čl. 48 al. 1",
        "url": SL + page, "start": "Na osnovu člana 61. Zakona o upravi", "end": end,
        "annex": {"entry": "Kriteriji", "first": "KRITERIJI", "until": "Pretplatnici imaju dodatne pogodnosti"},
        "notes": notes + [
            "Text: the act page of Službeni glasnik BiH on sluzbenilist.ba (free HTML), which says the act 'was not "
            "entered in Bosnian' ('Ovaj akt nije unešen na bosanskom jeziku') and shows the Latin text taken here. The "
            "criteria printed after the signature ('KRITERIJI …', made part of the decision by čl. 1 st. 2) are kept "
            "as the entry 'Kriteriji' after the articles: 'heading' the title in capitals as printed, 'paragraphs' the "
            "opening sentence and then one entry per numbered criterion, its points (one per line) joined by "
            "newlines.",
            "The criteria were compared word for word with the Agency's own PDF of the decision (" + HEA_DOCS +
            ", read 2026-12-16): the same criteria in the same order. MH-143 had found the page printing them out of "
            "order (corpus/SOURCES.md, 'Education bylaws (MH-143)'); the page as read on 2026-12-16 (MH-420) prints "
            "them in order, both in its HTML and in its text. Differences between the page (kept) and the PDF: " +
            "; ".join(f"{where}: {what}" for where, what in differences) + ".",
            "Amendments: the act lists of Službeni glasnik BiH 2011–2026 (gazette_toc.py --gazette bih, patterns "
            "'AKREDIT' and 'VISOKOSKOL', read 2026-12-16, MH-420) list the act and no act amending or repealing it (issues "
            "whose page lists no act and whose PDF was not conclusive, 1–13 a year, are not covered); the Agency's page "
            "of accreditation documents lists none either.",
        ],
    }


def annex(act: dict, offline: bool) -> None:
    """The annex printed after the signature, from the line act["annex"]["first"] (the title, continued on the next
    line) to the line starting with "until" (exclusive): an entry after the articles whose paragraphs are the opening
    sentence and one per criterion ('1. …'), the points ('1)', '1.1.') and other lines joined to it by newlines."""
    spec = act["annex"]
    lines = lb.text_lines(act, lb.source(act, True))
    first = [i for i, line in enumerate(lines) if line == spec["first"]]
    if len(first) != 1:
        raise SystemExit(f"{act['slug']}: annex title {spec['first']!r} found {len(first)} times")
    last = next(i for i in range(first[0], len(lines)) if lines[i].startswith(spec["until"]))
    heading = lines[first[0]] + " " + lines[first[0] + 1]
    body = lines[first[0] + 2:last]
    paragraphs = [body[0]]
    for line in body[1:]:
        if re.match(r"\d+\. \S", line):
            paragraphs.append(line)
        elif len(paragraphs) == 1:
            raise SystemExit(f"{act['slug']}: annex line before the first criterion: {line[:60]!r}")
        else:
            paragraphs[-1] += "\n" + line
    base = lb.folder(act)
    with (base / "articles.jsonl").open("a", encoding="utf8") as f:
        f.write(json.dumps({"article": spec["entry"], "heading": heading, "paragraphs": paragraphs},
                           ensure_ascii=False) + "\n")
    print(f"{act['slug']}: annex {spec['entry']!r}, {len(paragraphs) - 1} criteria")


ACTS = [
    rs_act(
        "pravilnik-o-ocjenjivanju-ucenika-u-nastavi-i-polaganju-ispita-u-srednjoj-skoli",
        "Правилник о оцјењивању ученика у настави и полагању испита у средњој школи",
        "Službeni glasnik Republike Srpske 24/19", LAW_RS + " čl. 78 st. 11",
        mpk("20260113123713", "Documents/Pravilnik o ocjenjivanju - srednje 2019.pdf"),
        "На основу члана 78. став 11.", "Број: 07.042/020-372/19",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 78 st. 11 (assessment of "
            "pupils and examinations in secondary school), 12 March 2019 (број 07.042/020-372/19); in force on the "
            "eighth day after publication (čl. 48). Službeni glasnik Republike Srpske 24/19 (22. 3. 2019; " + RS_TOC +
            "). It repealed the rulebook of the same title, 73/13 (čl. 47).",
            "The Ministry's explanatory statement printed after the act (cut off) describes 49 articles and a repeal of "
            "the rulebook 28/01 and 22/02, while the act it follows has 48 and repeals 73/13: the statement was written "
            "for an earlier draft. The ingested text is the signed act; whether it is word for word the gazette text "
            "could not be checked.",
            "Kept as published: čl. 7 st. 1 tač. 1 is labelled '1' without the closing parenthesis the other points "
            "have (as the text layer gives it; the page was not rendered).",
            NO_AMENDMENT,
        ],
    ),
    rs_act(
        "pravilnik-o-postupku-za-prijem-u-radni-odnos-u-srednjoj-skoli-i-nacinu-bodovanja-kriterijuma-za-prijem",
        "Правилник о поступку за пријем у радни однос у средњој школи и начину бодовања критеријума за пријем",
        "Službeni glasnik Republike Srpske 24/19", LAW_RS + " čl. 108 st. 5",
        mpk("20260113132523", "Documents/Pravilnik o postupku prijema u radni odnos u srednj. skolama.pdf"),
        "На основу члана 108. став 5.", "Број: 07.042/052-8961/18",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 108 st. 5 (the procedure for "
            "hiring in secondary schools and the scoring of the hiring criteria), 1 March 2019 (број "
            "07.042/052-8961/18; the cover page says 'март 2018'); in force on the eighth day after publication (čl. "
            "25). Službeni glasnik Republike Srpske 24/19 (22. 3. 2019; " + RS_TOC + "). It repealed the Правилник о "
            "процедури и критеријумима пријема радника у радни однос у средњој школи, 102/14 and 42/16 (čl. 24).",
            "čl. 108 of the law now has 11 paragraphs (amended by 55/23 and 59/26, corpus/rs/zakon-o-srednjem-"
            "obrazovanju-i-vaspitanju); the rulebook was adopted under its 2018 wording and has not been amended since "
            "(below).",
            "Kept as published: čl. 6 st. 2 tač. 4 'у складу у складу са правилником'.",
            NO_AMENDMENT,
        ],
    ),
    rs_act(
        "pravilnik-o-upisu-i-nacinu-polaganja-ispita-vanrednih-ucenika",
        "Правилник о упису и начину полагања испита ванредних ученика",
        "Službeni glasnik Republike Srpske 98/19", LAW_RS + " čl. 98 st. 5",
        mpk("20260113122709", "PAO/Documents/Правилник о упису и начину полагања испита ванредних ученика.pdf"),
        "На основу чланa 98. став 5.", "Број: 07.042/020-3355/19",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 98 st. 5 (enrolment and "
            "examinations of part-time pupils, ванредни ученици), 11 November 2019 (број 07.042/020-3355/19); in force "
            "on the eighth day after publication (čl. 15). Službeni glasnik Republike Srpske 98/19 (20. 11. 2019; " +
            RS_TOC + "). It names no act it repeals.",
            "Kept as published: čl. 15 ends without a full stop.",
            NO_AMENDMENT,
        ],
    ),
    rs_act(
        "pravilnik-o-nacinu-obrazovanja-ucenika-u-dualnom-sistemu-obrazovanja-i-prakticnoj-nastavi-kod-poslodavca",
        "Правилник о начину образовања ученика у дуалном систему образовања и практичној настави код послодавца",
        "Službeni glasnik Republike Srpske 5/24", LAW_RS + " čl. 46 st. 5",
        mpk("20260215074712", "PAO/PublishingImages/Pages/Srednje_obrazovanje/Правилник о начину образовања ученика у "
                              "дуалном систему образовања и практичној настави код послодавца.pdf"),
        "На основу члана 46. став 5.", "Број: 07. 05 020-1734/23",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 46 st. 5 (education of pupils "
            "in the dual system and practical training at an employer), 27 December 2023 (број 07. 05 020-1734/23); in "
            "force on the eighth day after publication (čl. 20). Službeni glasnik Republike Srpske 5/24 (19. 1. 2024; " +
            RS_TOC + ").",
            "It names no act it repeals. The earlier Правилник о начину образовања ученика код послодавца (65/19, "
            "amended 12/21), adopted under the 2018 wording of the same čl. 46 st. 5, is not repealed by name; the "
            "Ministry's page of January 2026 lists only this act.",
            FORMS.format("Прилог 1: the pupil's identification card, čl. 18 st. 2"),
            "Kept as published: čl. 11 st. 2 ends without a full stop.",
            NO_AMENDMENT,
        ],
        append_to_previous=["115/18, 111/21, 15/22, 56/22, 132/22 и 90/23)"],
        corrections=[("Члaн 1.", "Члан 1.", "the heading of čl. 1 printed with a Latin 'a', which the article splitter does not "
                      "read as a heading")],
    ),
    rs_act(
        "pravilnik-o-postupku-sprovodjenja-strucno-pedagoskog-nadzora-u-srednjoj-skoli",
        "Правилник о поступку спровођења стручно-педагошког надзора у средњој школи",
        "Službeni glasnik Republike Srpske 6/21", LAW_RS + " čl. 166 st. 4",
        mpk("20260113115500", "PAO/PublishingImages/Pages/Srednje_obrazovanje/"
                              "Правилник о спровођењу стручно-педагошког надзора у средњој школи.pdf"),
        "На основу члана 166. став 4.", "Број: 07.05/020-4091/20",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 166 st. 4 (the procedure of "
            "professional-pedagogical supervision in secondary school), on a proposal of the Republic Pedagogical "
            "Institute (Републички педагошки завод), 12 January 2021 (број 07.05/020-4091/20); in force on the eighth "
            "day after publication (čl. 13). Službeni glasnik Republike Srpske 6/21 (28. 1. 2021; " + RS_TOC + "). It "
            "repealed the Правилник о школском надзору, 4/04 (čl. 12).",
            "The title is that of the act (its heading, and the gazette's act list); the Ministry's page links it as "
            "'Правилник о спровођењу стручно-педагошког надзора у средњој школи', and the cover page omits the "
            "hyphen ('СТРУЧНО ПЕДАГОШКОГ').",
            NO_AMENDMENT,
        ],
        append_to_previous=["2021. године, доноси"],
    ),
    rs_act(
        "pravilnik-o-sadrzaju-i-nacinu-polaganja-maturskog-ispita-u-gimnaziji",
        "Правилник о садржају и начину полагања матурског испита у гимназији",
        "Službeni glasnik Republike Srpske 34/25", LAW_RS + " čl. 80 st. 12",
        mpk("20260113135610", "PAO/PublishingImages/Pages/Srednje_obrazovanje/"
                              "Правилник о садржају и начину полагања матурског испита у гимназији.pdf"),
        "На основу члана 80. став 12.", "Број: 07.050/020-2847/24",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 80 st. 12 (content and "
            "conduct of the matura examination in the gymnasium), 10 March 2025 (број 07.050/020-2847/24); in force on "
            "the eighth day after publication (its last article). Službeni glasnik Republike Srpske 34/25 (15. 4. 2025; "
            + RS_TOC + "). It repealed the rulebook of the same title, 86/10 and 12/14.",
            "Kept as published: čl. 19 st. 11 tač. 2 ends 'литературу,,' (two commas).",
            NO_AMENDMENT,
        ],
    ),
    rs_act(
        "pravilnik-o-standardima-rada-nastavnika-i-strucnih-saradnika-u-srednjoj-skoli",
        "Правилник о стандардима рада наставника и стручних сарадника у средњој школи",
        "Službeni glasnik Republike Srpske 75/23", LAW_RS + " čl. 105 st. 6",
        mpk("20260113123525", "PAO/PublishingImages/Pages/Srednje_obrazovanje/"
                              "Правилник о стандардима рада наставника и стручних сарадника у средњој школи.pdf"),
        "На основу члана 105. став 6.", "Број : 07.05/052-5382/23",
        joins=["На основу члана 105. став 6."],
        notes=[
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 105 st. 6 (work standards of "
            "teachers and professional associates in secondary school), on a proposal of the Republic Pedagogical "
            "Institute, 1 August 2023 (број 07.05/052-5382/23); in force on the eighth day after publication (its last "
            "article). Službeni glasnik Republike Srpske 75/23 (25. 8. 2023; " + RS_TOC + "). It repealed the "
            "Правилник о стандардима рада педагога, психолога, социјалног радника и дефектолога у васпитно-образовним "
            "установама Републике Српске (its čl. 12).",
            "Not ingested: Прилог 1 (čl. 4 st. 3), printed after the signature, about 600 lines: for each occupation "
            "(teacher, pedagogue, psychologist, coordinator of practical training, social worker, librarian, special "
            "educator) a description of the "
            "occupation and, per key task of čl. 5–11, the competences as indicators of work done well (a descriptive "
            "framework, čl. 4 st. 2). The articles list the groups of tasks and key tasks.",
            NO_AMENDMENT,
        ],
    ),
    rs_act(
        "pravilnik-o-sadrzaju-i-nacinu-polaganja-zavrsnog-i-maturskog-ispita-u-srednjim-strucnim-i-tehnickim-skolama",
        "Правилник о садржају и начину полагања завршног и матурског испита у средњим стручним и техничким школама",
        "Službeni glasnik Republike Srpske 34/25", LAW_RS + " čl. 80 st. 12",
        mpk("20260113120844", "PAO/PublishingImages/Pages/Srednje_obrazovanje/Правилник о садржају и начину полагања "
                              "матурског и завршног испита у средњим стручним и техничким школама.pdf"),
        "На основу члана 80. став 12.", "Број: 07.05/020- 2849/24",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 80 st. 12 (content and "
            "conduct of the final examination, завршни испит, of three-year vocational schools and of the matura "
            "examination of four-year technical schools), 18 March 2025 (број 07.05/020-2849/24); in force on the "
            "eighth day after publication (its last article, numbered 37). Službeni glasnik Republike Srpske 34/25 "
            "(15. 4. 2025; " + RS_TOC + ", MH-420). It repealed the rulebook of the same title, 9/09 and 69/13 (its "
            "article numbered 36).",
            "The title is that of the act (its heading, and the gazette's act list); the Ministry's page links the "
            "PDF as '… матурског и завршног испита …'.",
            "The Ministry's explanatory statement printed after the act (cut off) numbers the articles from the "
            "theme of the written Serbian examination on one higher than the act (the repeal is its 'član 37', entry "
            "into force 'član 38'): it was written for a draft. The act as signed has no 'Члан 21.': čl. 20 runs on "
            "with paragraphs (4)–(16) (the written examination, conduct during the examinations) and the next "
            "article is 'Члан 22.'. Whether the gazette prints the same numbering could not be checked. čl. 26 cites "
            "'члана 21. овог правилника' for the pupils exempted from the examination, whom čl. 25 st. 1 exempts "
            "(findings/lint.json LINT-00071, MH-420).",
            NO_AMENDMENT.replace("MH-143", "MH-420"),
        ],
        append_to_previous=["115/18, 111/21, 15/22, 56/22, 132/22 и 90/23), министар", "2025. године, доноси"],
        skipped_numbers=[("čl. 21", "the Ministry's copy of the signed act has no 'Члан 21.': čl. 20 has paragraphs "
                          "(1)–(16) and is followed by 'Члан 22.'")],
    ),
    rs_act(
        "pravilnik-o-sadrzaju-i-nacinu-polaganja-maturskog-ispita-u-muzickim-skolama",
        "Правилник о садржају и начину полагања матурског испита у музичким школама",
        "Službeni glasnik Republike Srpske 34/25", LAW_RS + " čl. 80 st. 12",
        mpk("20260113120633", "PAO/PublishingImages/Pages/Srednje_obrazovanje/"
                              "Правилник о садржају и начину полагања матурског испита у музичким школама.pdf"),
        "На основу члана 80. став 12.", "Број: 07.050/020-2848/24",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 80 st. 12 (content and "
            "conduct of the matura examination in music schools, for the occupations music associate – theorist and "
            "music performer), 18 March 2025 (број 07.050/020-2848/24); in force on the eighth day after publication "
            "(čl. 34). Službeni glasnik Republike Srpske 34/25 (15. 4. 2025; " + RS_TOC + ", MH-420). It repealed "
            "the Правилник о садржају и начину полагања матурског испита у средњим музичким умјетничким школама, 33/10 "
            "(čl. 33).",
            NO_AMENDMENT.replace("MH-143", "MH-420"),
        ],
        append_to_previous=["– концерт у трајању до 30 минута"],
        corrections=[("ученикакандидата", "ученика-кандидата", "čl. 12 st. 6: the compound 'ученика-кандидата' broken after "
                      "its hyphen at a line end ('ученика-' / 'кандидата.'), which pdf_text.py joins as a hyphenated "
                      "word, dropping the hyphen")],
    ),
    rs_act(
        "pravilnik-o-sadrzaju-i-nacinu-vodjenja-dokumentacije-i-evidencije-i-obrascima-javnih-isprava-u-srednjoj-skoli",
        "Правилник о садржају и начину вођења документације и евиденције и обрасцима јавних исправа у средњој школи",
        "Službeni glasnik Republike Srpske 71/19, 58/24", LAW_RS + " čl. 151 st. 5",
        mpk("20260113121218", "Documents/Dokumentacija - srednje 2019.pdf"),
        "На основу члана 151. став 5.", "Број: 07.04/020- 1577 /19",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 151 st. 5 (the content and "
            "keeping of the pedagogical documentation and records of secondary schools and the forms of the public "
            "documents they issue), 18 July 2019 (број 07.04/020-1577/19); in force on the eighth day after "
            "publication (čl. 32). Službeni glasnik Republike Srpske 71/19 (29. 8. 2019; " + RS_TOC + ", MH-420). It "
            "repealed the rulebook of the same title, 72/14 (čl. 31).",
            "Amended by the Правилник о измјенама и допунама Правилника о садржају и начину вођења документације и "
            "евиденције и обрасцима јавних исправа у средњој школи (Službeni glasnik Republike Srpske 58/24, 28. 6. "
            "2024; the Minister, 17 May 2024, број 07.051/020-1490/24, under čl. 151 st. 6 of the law as amended "
            "by 55/23; in force on the eighth day after publication, its čl. 9), applied here from the Ministry's "
            "own copy of it (the page of secondary-education regulations, the capture of 13 January 2026; the same "
            "kind of copy as the act, its explanatory statement cut off). Its čl. 8 ('Прилози из чл. 15а. и 15б. "
            "овог правилника објављују се у посебној публикацији') does not amend the act's text and is not applied; "
            "the forms it names are not ingested.",
            FORMS.format("the forms (обрасци) in the annexes (прилози) named in čl. 5–28, which the Ministry's copy "
                         "does not print"),
            "Amendments: " + RS_TOC.replace("MH-143", "MH-420") + " list the act (71/19) and one act amending it "
            "(58/24) and none repealing it (patterns for its title and 'OBRAZOVANJ'); the Ministry's page of January "
            "2026 links the same two.",
        ],
        amendments=[{"act": "58/24", "file": "58-24.pdf",
                     "url": mpk("20260113121325", "PAO/PublishingImages/Pages/Srednje_obrazovanje/Правилник о измјенама "
                                                  "и допунама Правилника о садржају и начину вођења документације у "
                                                  "средњој школи.pdf"),
                     "start": "На основу члана 151. став 6.", "end": "Број: 07.051/020-1490/24"}],
    ),
    {
        "jurisdiction": "state",
        "slug": "pravilnik-o-vodjenju-drzavnog-registra-akreditiranih-visokoskolskih-ustanova-u-bosni-i-hercegovini",
        "title": "Pravilnik o vođenju Državnog registra akreditiranih visokoškolskih ustanova u Bosni i Hercegovini",
        "gazette": "Službeni glasnik BiH 87/24, 36/26",
        "law": "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini čl. 49 al. 8",
        "url": SL + "hKFMvvX1USg=",
        "start": "Na temelju člana 16. Zakona o upravi",
        "end": "Broj 05-02-2-579-1/24",
        "amendments": [{"act": "36/26", "file": "36-26.html", "url": SL + "sYtRAbN1J6Y="}],
        "flat_parts": "I. OPŠTI DIO",
        "notes": [
            "Bylaw of the director of the Agency for Development of Higher Education and Quality Assurance of BiH "
            "(Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta) under the Okvirni zakon o visokom "
            "obrazovanju u Bosni i Hercegovini (corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-"
            "hercegovini) čl. 49 al. 8 (the Agency keeps the state register of accredited higher education "
            "institutions), with the consent of its Management Board of 3 October 2024, 17 October 2024 (broj "
            "05-02-2-579-1/24); in force 60 days after its adoption (čl. 15 st. 1). Službeni glasnik BiH 87/24 (17. 12. "
            "2024). It repealed the Pravilnik o vođenju Državnog registra akreditiranih visokoškolskih ustanova u Bosni "
            "i Hercegovini, 91/11 (čl. 15 st. 2).",
            "Text: the act page of Službeni glasnik BiH on sluzbenilist.ba (free HTML). sluzbenilist.ba says the act "
            "'was not entered in Bosnian' ('Ovaj akt nije unešen na bosanskom jeziku'); the Latin text the page shows "
            "is the one taken (its wording mixes Bosnian and Croatian forms: 'Na temelju', 'suglasnost', 'Član'). The "
            "Agency posts the same act as a PDF (hea.gov.ba, 'Dokumenti akreditacije', /Content/Open/101945).",
            "The page prints the Agency's explanatory statement (Obrazloženje) after the signature; it is cut off. The "
            "annexes čl. 5 st. 3 names (the register's layout and the instructions for filling it in) and the forms "
            "(Obrazac broj 1 and 2, čl. 7 st. 1 and čl. 13 st. 1) are not on the page and are not ingested.",
            "Amended by the Pravilnik o izmjeni Pravilnika … (Službeni glasnik BiH 36/26, 22. 5. 2026; act page on "
            "sluzbenilist.ba; the director, with the Management Board's consent of 5 May 2026, 14 May 2026, broj "
            "05-02-2-579-5/24; in force on the eighth day after publication, its čl. 2), applied here: its čl. 1 replaces "
            "the time limit for the electronic register in čl. 15 st. 3. It names the act 'Pravilnik o vođenju Državnog "
            "registra akreditovanih visokoškolskih ustanova' ('akreditovanih' for the act's own 'akreditiranih').",
            "Amendments: the act lists of Službeni glasnik BiH 2024–2026 (gazette_toc.py --gazette bih, read 2026-12-16, "
            "MH-143) list 87/24 and 36/26 and no other act amending it; issues whose page lists no act and whose PDF was "
            "not conclusive (2–5 a year) are not covered.",
        ],
    },
    state_criteria(
        "odluka-o-kriterijima-za-akreditaciju-visokoskolskih-ustanova-u-bosni-i-hercegovini",
        "Odluka o kriterijima za akreditaciju visokoškolskih ustanova u Bosni i Hercegovini",
        "Službeni glasnik BiH 96/16", "lM3kmAcmKeI=", "Broj 05-33-1-720-1/16",
        [
            "Decision of the director of the Agency for Development of Higher Education and Quality Assurance of BiH "
            "(Agencija za razvoj visokog obrazovanja i osiguranje kvaliteta) under the Okvirni zakon o visokom "
            "obrazovanju u Bosni i Hercegovini (corpus/state/okvirni-zakon-o-visokom-obrazovanju-u-bosni-i-"
            "hercegovini) čl. 48 al. 1 (the Agency sets the criteria for accrediting higher education institutions) "
            "and the Zakon o upravi čl. 61, with the consent of its Management Board given at its 35th session on 23 "
            "November 2016; adopted 23 November 2016 (broj 05-33-1-720-1/16) and in force on the day of its adoption "
            "(čl. 3 st. 1). Službeni glasnik BiH 96/16 (29. 12. 2016). It repealed the Odluka o kriterijima za akreditaciju visokoškolskih ustanova u Bosni i "
            "Hercegovini, 75/10 and 44/13 (čl. 3 st. 2).",
            "Kept as published (the HEA's PDF has the same): criterion 1 point 4 'oosiguranje', the title of criterion 4 "
            "'certificaranje', criterion 6 point 4 without its closing comma.",
        ],
        [
            ("enacting sentence", "the HEA's copy '\"Službeni glasnik BiH\" , br. 57/07'"),
            ("čl. 3 st. 1", "the HEA's copy 'u Službenom glasniku Bosne i Hercegovine.' for 'u \"Službenom glasniku "
                            "BiH\".'"),
            ("čl. 3 st. 2", "the HEA's copy prints the quotation marks „…“"),
            ("signature", "the HEA's copy gives 'Broj: … Datum: 23.11.2016. godine' and 'Prof. dr. Enver Halilović, "
                          "s.r.'"),
            ("criterion 8 point 2", "the HEA's copy 'itd),' for 'itd.),'"),
        ],
    ),
    state_criteria(
        "odluka-o-kriterijima-za-akreditaciju-studijskih-programa-prvog-i-drugog-ciklusa-studija-u-bosni-i-hercegovini",
        "Odluka o kriterijima za akreditaciju studijskih programa prvog i drugog ciklusa studija u Bosni i Hercegovini",
        "Službeni glasnik BiH 47/17", "BUAcCwtuagc=", "Broj 05-33-1-152-1/17",
        [
            "Decision of the director of the Agency for Development of Higher Education and Quality Assurance of BiH "
            "under the Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (corpus/state/okvirni-zakon-o-"
            "visokom-obrazovanju-u-bosni-i-hercegovini) čl. 48 al. 1 and the Zakon o upravi čl. 61, 16 February 2017 "
            "(broj 05-33-1-152-1/17); in force on the eighth day after publication (čl. 3). Službeni glasnik BiH "
            "47/17 (27. 6. 2017). It names no act it repeals.",
            "The annex opens 'I) Kriteriji … su:' and has no part II).",
        ],
        [
            ("enacting sentence", "the HEA's copy 'broj 32/02', '\"Službeni glasnik BiH\" , br. 59/07', 'br. 13/08', "
                                  "'br. 86/09' where the page has 'br. 32/02', 'br. 59/07', 'broj 13/08', 'broj 86/09'"),
            ("čl. 3", "the HEA's copy 'u Službenom glasniku Bosne i Hercegovine.' for 'u \"Službenom glasniku BiH\".'"),
            ("signature", "the HEA's copy gives 'Broj: … Datum: 16.02.2017. godine' and no 's. r.'"),
            ("4.2 'podrazumijeva'", "the HEA's copy 'podrazumjeva'"),
            ("5.3 'radu, posebno'", "the HEA's copy 'radu , posebno'"),
            ("10.2", "the HEA's copy numbers it '10. 2.'"),
        ],
    ),
]


def flat_parts(act: dict) -> None:
    """The act's first division title, 'I. OPŠTI DIO', is read by fetch_act.Titles as a part ('DIO') and the next ones
    ('II. FORMA I SADRŽAJ REGISTRA', …) as its chapters; all six are titles of one level, numbered I.–VI. The part of
    the articles under II.–VI. is set to their own title."""
    base = lb.folder(act)
    prefix = act["flat_parts"] + " / "
    articles = [json.loads(line) for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    changed = [a["article"] for a in articles if a.get("part", "").startswith(prefix)]
    if not changed:
        raise SystemExit(f"{act['slug']}: flat_parts {act['flat_parts']!r} prefixes no part")
    for a in articles:
        if a.get("part", "").startswith(prefix):
            a["part"] = a["part"][len(prefix):]
    (base / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles),
                                         encoding="utf8")
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["notes"].append(f"The division titles I.–VI. are of one level: '{act['flat_parts']}' was dropped from the part "
                         f"of {changed[0]}–{changed[-1]}, which fetch_act.py read as its chapters (it reads 'DIO' as a "
                         f"part).")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the cut-out lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        if args.list:
            print("\n".join(lb.source_lines(act, args.offline)))
            continue
        lb.build(act, args.offline)
        if act.get("annex"):
            annex(act, args.offline)
        if act.get("flat_parts"):
            flat_parts(act)
        hib.note_mixed_script(act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
