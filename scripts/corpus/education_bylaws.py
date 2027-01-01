#!/usr/bin/env python3
"""Ingests implementing bylaws of the education laws (roadmap phase 4, education sweep, stage 1b; MH-143).

  python3 scripts/corpus/education_bylaws.py [--offline] [--only SLUG] [--list]

Scope: the main bylaws of the education laws in corpus/ (MH-142, MH-240-MH-249) that are freely available from an
official source, at most about twelve acts. The survey of the four legal orders, with what could not be read and why,
is in corpus/sources/ ("Education bylaws (MH-143)").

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
58/24 applied by amend.py), and the two state accreditation decisions; what it could not find is in corpus/sources/
("Education bylaws, part 2 (MH-420)").

MH-427 added the RS rulebook on the 40-hour working week in secondary school (82/21, with its amending rulebooks 74/22,
70/23 and 80/25 applied by amend.py), the rulebook on norms and standards for financing secondary schools (109/23, with
the Исправка 5/24 applied) and the Government's Уредба о педагошким нормативима за средње образовање (4/11, still applied
under čl. 175 of the law). The Uredba's PDF is a copy of the gazette pages whose every glyph is drawn as an outline (no
text layer): it was transcribed by hand from renderings (scripts/corpus/transcribed/, read by
health_insurance_bylaws.transcribed). The 40-hour rulebook's text layer writes its article headings 'Члaн' with a Latin
'a': latin_a_lines keeps the three that open a page (pdf_text.py would drop them as running headers), and a correction
writes them in Cyrillic so that the article splitter reads them.

MH-3166 added the four rulebooks under the Zakon o visokom obrazovanju 67/20 (fields of education 64/21, Register 71/21,
records 88/21, licensing 102/21) with their annexes: rs_ministry_higher_education_bylaws.py holds their data and annex reader.

MH-3165 added the RS bylaws on primary schools (director 70/23, school board 72/23, hiring 74/23: gazette pages a primary
school posts as scans, transcribed by hand; excursions 83/24: the Ministry's copy, posted by another school) and on adult
education (50/23, 51/23: gazette pages with a text layer, posted by the Institute for Adult Education). A page of those
can hold other acts, which the start and end lines cut off.

Forms (prilozi, obrasci) printed after the signature of an act are not ingested, except those of MH-3166; each act's notes
say so. --offline re-splits
the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import contextlib
import io
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import health_insurance_bylaws as hib  # noqa: E402  (note_mixed_script)
import pdf_text  # noqa: E402  (latin_a_lines)
import rs_ministry_higher_education_bylaws as heb  # noqa: E402  (the acts of MH-3166)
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


# MH-484: the RS rulebook on election to academic titles (Zakon o visokom obrazovanju čl. 87), from the gazette pages of
# 69/23 posted by the University of East Sarajevo's Faculty of Orthodox Theology and the Ministry's signed copy of 53/24.
IZBOR_SLUG = "pravilnik-o-uslovima-za-izbor-u-naucno-nastavna-umjetnicko-nastavna-nastavna-i-saradnicka-zvanja"
IZBOR_69_23 = ("https://www.bogoslovski.ues.rs.ba/wp-content/uploads/2024/02/"
               "Sluzbeni-glasnik-RS-69-23-pravilnik-objasnjenja-za-izbor-u-zvanje.pdf")
IZBOR_53_24 = "https://www.ues.rs.ba/wp-content/uploads/2025/09/13.1.-Pravilnik-o-izmjenama-izbor-u-zvanja.pdf"
LAW_HE = "Zakon o visokom obrazovanju (RS; corpus/rs/zakon-o-visokom-obrazovanju)"
RS_TOC_HE = ("the act lists of Službeni glasnik Republike Srpske 2020–2026 (gazette_toc.py --gazette rs, read 2026-12-17, "
             "MH-484)")


def mpk(snapshot: str, path: str, host: str = MPK) -> str:
    """A Wayback snapshot of a file under the Ministry's folder, its Cyrillic name percent-encoded."""
    return WAYBACK.format(snapshot, host + urllib.parse.quote(path, safe="/"))


def rs_act(slug: str, title: str, gazette: str, law: str, url: str, start: str, end: str, notes: list[str],
           source: str = RS_SOURCE, **extra) -> dict:
    act = {"jurisdiction": "rs", "slug": slug, "title": title, "gazette": gazette, "law": law, "url": url,
           "start": start, "end": end, "notes": notes[:1] + [source] * bool(source) + notes[1:]}
    act.update(extra)
    return act


LATIN_A_ARTICLE = re.compile(lb.PROTECT.pattern + r"|^Члaн \d+\.$")


def latin_a_lines(raw: bytes) -> list[str]:
    """lb.text_lines for a PDF whose article headings are written 'Члaн' with a Latin 'a' (the 40-hour rulebook 82/21,
    MH-427): pdf_text.py keeps a line from being dropped as a running header only if it reads as an article heading,
    so the headings that open a page ('Члaн 12.', 'Члaн 16.', 'Члaн 22.') would be lost."""
    with contextlib.redirect_stderr(io.StringIO()):
        lines = pdf_text.pdf_lines(raw, LATIN_A_ARTICLE)
    return [re.sub(r"\s+", " ", line).strip() for line in lines if line.strip()]


def note_mixed_summary(act: dict) -> None:
    """hib.note_mixed_script for a text layer that writes most words with Latin twins of Cyrillic letters (the 40-hour
    rulebook, MH-427: a list of every word would run to some 18 000 characters): the number of such words, the articles
    they occur in and the Latin letters used, so that a reader searching the text knows to fold them."""
    base = lb.folder(act)
    count, where, letters = 0, [], set()
    for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines():
        a = json.loads(line)
        words = [w for p in a["paragraphs"] for w in hib.MIXED.findall(p) + hib.LATIN_TWIN.findall(p)]
        if words:
            count += len(words)
            where.append(a["article"])
            letters |= {c for w in words for c in w if "a" <= c.lower() <= "z"}
    if not count:
        return
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["notes"].append(f"Cyrillic words with Latin letters of the same shape in the text layer, kept as published: "
                         f"{count} words, in {', '.join(where)}; the Latin letters are {', '.join(sorted(letters))}. A "
                         f"search of the text should fold them to their Cyrillic twins.")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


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
            "order (corpus/sources/state.md, 'Education bylaws (MH-143)'); the page as read on 2026-12-16 (MH-420) prints "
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
    rs_act(
        "pravilnik-o-40-casovnoj-radnoj-sedmici-u-srednjoj-skoli",
        "Правилник о 40-часовној радној седмици у средњој школи",
        "Službeni glasnik Republike Srpske 82/21, 74/22, 70/23, 80/25", LAW_RS + " čl. 114 st. 4",
        mpk("20260113123014", "PAO/PublishingImages/Pages/Srednje_obrazovanje/"
                              "Правилник о 40-часовној радној седмици у средњој школи.pdf"),
        "Нa oснoву члaнa 114. стaв 4.", "Број: 07.05/020-2640/21",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 114 st. 4 (the 40-hour working "
            "week of teachers and professional associates in secondary school), 1 September 2021 (број "
            "07.05/020-2640/21); in force on the eighth day after publication (čl. 26). Službeni glasnik Republike Srpske "
            "82/21 (10. 9. 2021; " + RS_TOC.replace("MH-143", "MH-427") + "). It repealed the Правилник о 40-часовној "
            "радној недјељи наставника и стручних сарадника у средњој школи, 64/09, 74/09, 75/10, 92/10 and 71/14 (čl. "
            "25).",
            "Amended by three rulebooks of the Minister, each the Ministry's own copy as linked on the same page (a "
            "cover page cut off; no explanatory statement): the Правилник о измјенама и допунама Правилника о "
            "40-часовној радној седмици у средњој школи of 25 July 2022 (број 07.05/020-1834/22; Službeni glasnik "
            "Republike Srpske 74/22, 5. 8. 2022), the Правилник о измјенама и допунама … of 27 July 2023 (its enacting "
            "sentence; 70/23, 8. 8. 2023) and the Правилник о измјени … of 27 August 2025 (број 07.051/020-2421/25; "
            "80/25, 16. 9. 2025), each in force on the eighth day after publication; all three applied here. The "
            "number and date of each amending act's issue are those of the act lists, and each signature date (for "
            "70/23 the date of its enacting sentence) falls one to three weeks before its issue. The Ministry's copy "
            "of 70/23 is unsigned: its signature line reads 'Број: МИНИСТАР Датум:' with no number and no date, "
            "the Minister's name below; it was applied all the same (whether its words are those of the gazette could "
            "not be checked; its čl. 1, which added a paragraph to čl. 12, was itself replaced by 80/25 čl. 1).",
            "Amendments: " + RS_TOC.replace("2018–2026", "2015–2026").replace("MH-143", "MH-427") + " list the act "
            "(82/21) and the three amending acts (74/22, 70/23, 80/25) and none repealing it (patterns '40-CASOVN', "
            "'40 CASOVN'; issues whose page lists no act and whose PDF was not conclusive are not covered: 2016/075, "
            "099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104); the Ministry's page of January 2026 "
            "links the same four.",
            "Kept as published: the text layer writes many Cyrillic words with Latin letters of the same shape "
            "(counted below); the amending acts' inserted texts are taken as their own text layers write them.",
        ],
        source=RS_SOURCE.replace(" and ends, after the signature, with the Ministry's explanatory statement "
                                 "(Образложење); both are cut off", ", which is cut off, and ends with the signature"),
        reader=latin_a_lines,
        mixed_summary=True,
        append_to_previous=["Закона о републичкој управи"],
        corrections_all=[("Члaн ", "Члан ", "the article headings are written 'Члaн' with a Latin 'a', which the article "
                          "splitter does not read as a heading")],
        amendments=[
            {"act": "74/22", "file": "74-22.pdf",
             "url": mpk("20260113122313", "PAO/PublishingImages/Pages/Srednje_obrazovanje/Правилник о измјенама и "
                                          "допунама Прaвилника o 40-чaсoвнoj рaднoj седмици у срeдњoj шкoли.pdf"),
             "start": "Нa oснoву члaнa 114. стaв 4.", "end": "Број: 07.05/020-1834/22"},
            {"act": "70/23", "file": "70-23.pdf",
             "url": mpk("20260113120500", "PAO/PublishingImages/Pages/Srednje_obrazovanje/Правилник о измјенама и "
                                          "допунама Правилника о 40-часовној радној седмици у средњој школи.pdf"),
             "start": "На основу члана 114. став 4.", "end": "Број: МИНИСТАР"},
            {"act": "80/25", "file": "80-25.pdf",
             "url": mpk("20260113120634", "PAO/Documents/Правилник о измјени Правилника о 40-часовној радној седмици "
                                          "у средњој школи.pdf"),
             "start": "На основу члана 114. став 4.", "end": "Број:07.051/020-2421/25"},
        ],
    ),
    rs_act(
        "pravilnik-o-normativima-i-standardima-za-finansiranje-srednjih-skola",
        "Правилник о нормативима и стандардима за финансирање средњих школа",
        "Službeni glasnik Republike Srpske 109/23, 5/24 (Исправка)", LAW_RS + " čl. 158 st. 7",
        mpk("20260113123059", "PAO/PublishingImages/Pages/Srednje_obrazovanje/"
                              "Правилник о нормативима и стандардима за финансирање средњих школа.pdf"),
        "На основу члана 158. став 7.", "Број: М И Н И С Т А Р",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_RS + " čl. 158 st. 7 (norms and standards "
            "for financing secondary schools), 4 December 2023 (the date of its enacting sentence); published in "
            "Službeni glasnik Republike Srpske 109/23 (19. 12. 2023; " + RS_TOC.replace("MH-143", "MH-427") + ") and "
            "in force on 1 January 2024 (čl. 38). It repealed the Правилник о финансирању средњих школа, 116/08, 56/09 "
            "and 75/10 (čl. 37).",
            "The Ministry's copy is unsigned: its signature line reads 'Број: М И Н И С Т А Р' and 'Датум: Жељка "
            "Стојичић', with no number and no date. It is the published text: the Исправка 5/24 (below) states that "
            "the text published in 109/23 reads '3.' where the original has '2.' in čl. 11 st. 1–3, and this copy reads "
            "'3.' there. Whether the rest of it is word for word the gazette text could not be checked.",
            "Corrected by the Исправка Правилника о нормативима и стандардима за финансирање средњих школа (the "
            "Ministry's secretary, 4 January 2024, број 07.05/020-2514-3/23, under čl. 77 and 78 of the Правила за "
            "израду закона и других прописа Републике Српске; Službeni glasnik Republike Srpske 5/24, 19. 1. 2024), "
            "from the Ministry's copy linked on the same page, applied here: in čl. 11 st. 1, 2 and 3 'чланом 9. ст. 3.' "
            "becomes 'ст. 2.' (the paragraph of čl. 9 that lists the coordinator of practical training).",
            "Amendments: " + RS_TOC.replace("MH-143", "MH-427") + " list the act (109/23) and the Исправка (5/24) and no "
            "act amending or repealing it (patterns 'FINANSIRANJE SREDNJIH', 'NORMATIV.*SREDNJ'; issues listing no act "
            "with no conclusive PDF uncovered, as for the act lists of 2018–2026 above: 2018/055, 110, 2020/113, "
            "2021/003, 2022/116, 2024/074, 104); the Ministry's page of January 2026 links the same two.",
            "Kept as published: čl. 2 st. 1 'буџета Републике Српска'; čl. 4 st. 1 tač. 8 closes the quotation after the "
            "issue number ('„Службени гласник Републике Српске, број 82/22“'); čl. 7 st. 2 tač. 3 and čl. 32 st. 1 tač. 4 "
            "end without punctuation; čl. 7 st. 8 'ст. 2. т) 5.'; čl. 12 'из ст. 9.' (for 'члана 9.'); čl. 25 st. 1 tač. 6 'дежурство' without a comma; čl. 32 st. 3 "
            "'критерујимима'; čl. 35 tač. 3 ends with a comma.",
        ],
        amendments=[{"act": "5/24", "file": "5-24.pdf",
                     "url": mpk("20260113120357", "PAO/PublishingImages/Pages/Srednje_obrazovanje/Исправка Правилника о "
                                                  "нормативима и стандардима за финансирање средњих школа.pdf"),
                     "start": "Након упоређивања изворног текста", "end": "Број: 07.05/020-2514-3/23"}],
    ),
    rs_act(
        "uredba-o-pedagoskim-normativima-za-srednje-obrazovanje",
        "Уредба о педагошким нормативима за средње образовање",
        "Službeni glasnik Republike Srpske 4/11",
        "Zakon o srednjem obrazovanju i vaspitanju 74/08, 106/09 (repealed) čl. 14 st. 4; applied under " + LAW_RS +
        " čl. 175 (its čl. 16 st. 2)",
        mpk("20260113121748", "PAO/Documents/Уредба о педагошким нормативима за средње образовање и васпитање.pdf"),
        "На основу члана 14. став 4.", "Број: 04/1-012-2-2714/10",
        [
            "Decree of the Government of Republika Srpska under čl. 14 st. 4 of the Zakon o srednjem obrazovanju i "
            "vaspitanju 74/08 and 106/09 (not in corpus/) and čl. 43 st. 2 of the Zakon o Vladi Republike Srpske, adopted "
            "at its session of 28 December 2010 (број 04/1-012-2-2714/10); in force on the eighth day after publication "
            "(čl. 16). Službeni glasnik Republike Srpske 4/11 (21. 1. 2011), act 47. 'Закон' in it (čl. 3 st. 2) is that "
            "law; the 'Уредба о педагошким стандардима' it names (čl. 3 st. 2: the Уредба о педагошким стандардима за средње "
            "образовање, 5/10, amended 76/11, 70/13 and 120/14 according to the act lists of 2010–2014, pattern "
            "'PEDAGOSKIM STANDARDIMA') is not ingested. The tables of norms "
            "čl. 10 and 11 st. 2 refer to were to be published in a separate publication and are not in the gazette.",
            "Text: Službeni glasnik Republike Srpske 4/11, pages 1–2, as the Ministry of Education and Culture posts "
            "them on its page of secondary-education regulations (" + MPK_PAGE + ", the capture of 13 January 2026, "
            "which links the PDF as 'Уредба о педагошким нормативима за средње образовање и васпитање'); vladars.rs "
            "does not answer from the runner, so the PDF was read from the Wayback Machine snapshot named in "
            "source_urls. The title is the gazette's ('… за средње образовање'). The PDF was printed with 'Microsoft: "
            "Print To PDF' and draws every glyph as an outline, so it has no text layer; outline_text.py does not read "
            "it (its outline blocks hold whole words, not single glyphs).",
            "Still applied: the current " + LAW_RS + " (41/18) requires the Government to adopt a new Уредба о "
            "педагошким нормативима за средње образовање и васпитање (čl. 16 st. 2, within a year: čl. 172 st. 1) and "
            "until then applies the bylaws adopted under the law 74/08 that are not contrary to it (čl. 175). The act "
            "lists of Službeni glasnik Republike Srpske 2010–2026 (gazette_toc.py --gazette rs, pattern 'PEDAGOSKIM "
            "NORMATIVIMA', read 2026-12-16, MH-427) list no new decree and no act amending or "
            "repealing this one (issues whose page lists no act and whose PDF was not conclusive are not covered: 2010/045, "
            "048, 051, 130, 2012/050, 080, 108, 2014/039, 105, 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, "
            "2022/116, 2024/074, 104); the Ministry's page of January 2026 still links it. Whether a provision is contrary to "
            "the 2018 law is a question for norm extraction, not decided here.",
        ],
        source="",
        read=hib.transcribed,
        transcription="rs-uredba-o-pedagoskim-normativima-za-srednje-obrazovanje-4-11.txt",
        transcription_note="Transcribed by hand from renderings of the two gazette pages (render_outlines.py, MH-427)",
    ),
    rs_act(
        IZBOR_SLUG,
        "Правилник о условима за избор у научно-наставна, умјетничко-наставна, наставна и сарадничка звања",
        "Službeni glasnik Republike Srpske 69/23, 53/24", LAW_HE + " čl. 87 st. 1",
        IZBOR_69_23, "На основу члана 87. став 1. Закона о високом образовању", "Број: 19.040/020-1863-4/23",
        [
            "Bylaw of the RS Minister for Scientific-Technological Development, Higher Education and Information Society "
            "under " + LAW_HE + " čl. 87 st. 1 (and čl. 76 st. 2 of the Zakon o republičkoj upravi), 19 July 2023 (број "
            "19.040/020-1863-4/23); in force on the eighth day after publication (čl. 41). Službeni glasnik Republike "
            "Srpske 69/23 (2. 8. 2023; " + RS_TOC_HE + "), act 1706. It is the rulebook čl. 87 st. 1 of the law requires "
            "and from whose entry into force čl. 138 st. 3 of the law applies the law's minimum conditions for election "
            "(čl. 81–85). It repealed the first rulebook of the same title, 2/22 (17. 1. 2022), on its entry into force "
            "(čl. 40); 2/22 is not ingested (no official copy found; corpus/sources/rs.md, MH-484).",
            "Text: Službeni glasnik Republike Srpske 69/23, the issue's pages with acts 1702–1707, as posted by the "
            "Faculty of Orthodox Theology of the University of East Sarajevo (bogoslovski.ues.rs.ba, a public "
            "university; the gazette's own site needs a login), with a Cyrillic text layer (pdf_text.py); the act is "
            "cut from its enacting sentence (kept as 'preambula') to its signature line.",
            "Amended by the Правилник о измјенама и допунама Правилника о условима за избор у научно-наставна, "
            "умјетничко-наставна, наставна и сарадничка звања (Službeni glasnik Republike Srpske 53/24, 18. 6. 2024; the "
            "Minister for Scientific-Technological Development and Higher Education, 13 June 2024, број "
            "19.040/020-1863-7/23, under čl. 87 st. 1 of the law; in force on the eighth day after publication, its "
            "čl. 5), applied here from the Ministry's own signed copy as posted by the University of East Sarajevo "
            "(ues.rs.ba, '13.1. Pravilnik o izmjenama izbor u zvanja'; a cover page, then the act and the signature), "
            "not a gazette page: no gazette page of 53/24 was found, so its text was not checked against the gazette. "
            "It adds item 5) to čl. 29 and item 4) to čl. 30 st. 1, replaces čl. 34 and čl. 36 st. 3.",
            "53/24 čl. 1 and 2 add an item 'after item 4)' (čl. 29) and 'after item 3)' (čl. 30 st. 1) with 'додаје се "
            "запета' and quote the new item without final punctuation; the full stop that closed the list is moved to "
            "the end of the new item, the comma put in its place. 53/24 čl. 1 says 'у ставу 1.' of čl. 29, which has "
            "a single unnumbered paragraph: read as that paragraph.",
            "Amendments: " + RS_TOC_HE + " list the first rulebook (2/22), this rulebook (69/23) and one act amending it "
            "(53/24), and no later act amending or repealing it (patterns 'IZBOR U NAUCNO', 'SARADNICKA ZVANJA', 'IZBOR "
            "U ZVANJ', 'KATEGORIZACIJ.*CASOPIS', 'VISOKOM OBRAZOVANJU'; issues listing no act whose PDF was not "
            "conclusive are not covered: 2020/113, 2021/003, 2022/116, 2024/074, 104).",
        ],
        source="",
        published={"issue": "69/23", "date": "2023-08-02",
                   "source": "issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org "
                             "(gazette_toc.py --gazette rs --from 2020 --to 2026, read 2026-12-17, MH-484)"},
        corrections=[
            ("умјетничконаставна", "умјетничко-наставна",
             "čl. 6 st. 2: the compound is broken at a line end, where pdf_text.py drops the hyphen; every other "
             "occurrence in the act is printed 'умјетничко-наставна'"),
            ("са нај- мање 240", "са најмање 240",
             "čl. 17: 'најмање' hyphenated at the foot of a column, which pdf_text.py does not join"),
        ],
        amendments=[{"act": "53/24", "file": "53-24.pdf", "url": IZBOR_53_24,
                     "start": "На основу члана 87. став 1. Закона о високом образовању",
                     "end": "Број: 19.040/020-1863-7/23"}],
        post=["izbor_titles", "izbor_validity"],
    ),
]


# MH-3165: RS bylaws on primary schools and adult education.
LAW_PRIMARY = "Zakon o osnovnom vaspitanju i obrazovanju (RS; corpus/rs/zakon-o-osnovnom-vaspitanju-i-obrazovanju)"
LAW_ADULT = "Zakon o obrazovanju odraslih (RS; corpus/rs/zakon-o-obrazovanju-odraslih)"
JJZMAJ = "https://jjzmaj.com/images/dokumenti/"
MPOO = "https://www.mpoo.org/?wpdmdl="
TOC_3165 = ("the act lists of Službeni glasnik Republike Srpske (gazette_toc.py --gazette rs): 2004–2026 read 2026-12-29 "
            "(MH-3005), 2023–2026 read again 2027-01-01 (MH-3165)")
UNAMENDED_3165 = ("Amendments: " + TOC_3165 + " list this act and no act amending or repealing it (issues whose page lists no "
                  "act are not covered: 2024/074, 104).")


def scan(file: str, pages: str, turned: str = "") -> str:
    return (f"Text: {pages} of the gazette issue as posted by JU OŠ 'Jovan Jovanović Zmaj', a public primary school "
            f"(jjzmaj.com, page /oglasna-tabla/dokumenta-za-preuzimanje, file {file}); the gazette's own site needs a login. "
            f"The PDF is a scan without a text layer{turned}: the act was transcribed by hand from enlarged renderings of its "
            f"images. No second copy of the act was found to compare the transcription with.")


def adult(what: str) -> str:
    return ("Text: the gazette page(s) as posted by the Institute for Adult Education (Завод за образовање одраслих, mpoo.org, "
            "page /novi-pravilnici-u-obrazovanju-odraslih/, the file named in source_urls), Cyrillic text layer "
            "(pdf_text.py)" + what + ".")


def published_3165(issue: str, date: str) -> dict:
    return {"issue": issue, "date": date,
            "source": "issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org "
                      "(gazette_toc.py --gazette rs --from 2023 --to 2026, read 2027-01-01, MH-3165)"}


ACTS += [
    rs_act(
        "pravilnik-o-uslovima-i-postupku-izbora-i-razrjesenja-direktora-osnovne-skole",
        "Правилник о условима и поступку избора и разрјешења директора основне школе",
        "Službeni glasnik Republike Srpske 70/23", LAW_PRIMARY + " čl. 154 st. 2",
        JJZMAJ + "pravilnik-izbor-direktora.pdf", "На основу члана 154. став 2.", "Број: 07.041/020-163/23",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_PRIMARY + " čl. 154 st. 2 (conditions and "
            "procedure for the election and dismissal of the director of a primary school), 24 July 2023 (број "
            "07.041/020-163/23); in force on the eighth day after publication (čl. 9). Službeni glasnik Republike Srpske "
            "70/23 (8. 8. 2023), act 1736. It repealed the rulebook of the same title, 49/18 (čl. 8).",
            scan("pravilnik-izbor-direktora.pdf", "pages 18–19"),
            "Kept as published: čl. 5 st. 3 '(у даљем текст: Влада)'.",
            UNAMENDED_3165,
        ],
        source="", read=hib.transcribed, published=published_3165("70/23", "2023-08-08"),
        transcription="rs-pravilnik-izbor-direktora-osnovne-skole-70-23.txt",
        transcription_note="Transcribed by hand from renderings of the gazette pages (MH-3165)",
    ),
    rs_act(
        "pravilnik-o-radu-i-postupku-izbora-i-razrjesenja-clanova-skolskog-odbora",
        "Правилник о раду и поступку избора и разрјешења чланова школског одбора",
        "Službeni glasnik Republike Srpske 72/23", LAW_PRIMARY + " čl. 147 st. 19",
        JJZMAJ + "pravilnik-skolski-odbor.pdf", "На основу члана 147. став 19.", "Број: 07.041/020-162/23",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_PRIMARY + " čl. 147 st. 19 (work of the school "
            "board of a primary school, election and dismissal of its members), 4 August 2023 (број 07.041/020-162/23); in "
            "force on the eighth day after publication (čl. 21). Službeni glasnik Republike Srpske 72/23 (15. 8. 2023), act "
            "1820. It repealed the rulebook of the same title, 28/18 (čl. 20).",
            scan("pravilnik-skolski-odbor.pdf", "pages 5–6"),
            UNAMENDED_3165,
        ],
        source="", read=hib.transcribed, published=published_3165("72/23", "2023-08-15"),
        transcription="rs-pravilnik-skolski-odbor-72-23.txt",
        transcription_note="Transcribed by hand from renderings of the gazette pages (MH-3165)",
    ),
    rs_act(
        "pravilnik-o-proceduri-prijema-kriterijumima-za-prijem-u-radni-odnos-i-nacinu-bodovanja-kandidata-u-osnovnoj-skoli",
        "Правилник о процедури пријема, критеријумима за пријем у радни однос и начину бодовања кандидата у основној школи",
        "Službeni glasnik Republike Srpske 74/23", LAW_PRIMARY + " čl. 127 st. 5",
        JJZMAJ + "pravilnik-radni-odnos-2023.pdf", "На основу члана 127. став 5.", "Број: 07.041/020-2678/22",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_PRIMARY + " čl. 127 st. 5 (hiring in primary "
            "schools: procedure, criteria and scoring), 2 August 2023 (број 07.041/020-2678/22); in force on the eighth day "
            "after publication (čl. 25). Službeni glasnik Republike Srpske 74/23 (21. 8. 2023), act 1851. It repealed the "
            "rulebook of the same title, 74/18 and 26/19 (čl. 24).",
            scan("pravilnik-radni-odnos-2023.pdf", "pages 2–6", ", its pages turned by 90°"),
            "Kept as published: čl. 5 tač. 6 names the certificate ('увјерење да против њега није покренут кривични "
            "поступак …') where tač. 1–5 name conditions.",
            UNAMENDED_3165,
        ],
        source="", read=hib.transcribed, published=published_3165("74/23", "2023-08-21"),
        transcription="rs-pravilnik-prijem-u-radni-odnos-osnovna-skola-74-23.txt",
        transcription_note="Transcribed by hand from renderings of the gazette pages (MH-3165)",
    ),
    rs_act(
        "pravilnik-o-nacinu-organizovanja-ekskurzija-izleta-i-skola-u-prirodi",
        "Правилник о начину организовања екскурзија, излета и школа у природи",
        "Službeni glasnik Republike Srpske 83/24", LAW_PRIMARY + " čl. 61 st. 8",
        "https://www.osdesankam-trn.org/wp-content/uploads/2025/10/pravilnik_ekskurzije_i_izleti.pdf",
        "На основу члана 61. став 8.", "Број: 07.041/020-2855-2/22",
        [
            "Bylaw of the RS Minister of Education and Culture under " + LAW_PRIMARY + " čl. 61 st. 8 (excursions, day trips "
            "and school in nature in primary schools), 17 September 2024 (број 07.041/020-2855-2/22); in force on the eighth "
            "day after publication (čl. 18). Službeni glasnik Republike Srpske 83/24 (24. 9. 2024). It ended the Правилник о "
            "начину организовања проширеног програма (37/19, 13/20, 72/21; not in corpus/) as to excursions, day trips and "
            "school in nature (čl. 17).",
            "Text: the Ministry of Education and Culture's own copy of the act (not a gazette page), as posted by a public "
            "primary school (osdesankam-trn.org), Cyrillic text layer (pdf_text.py). Its cover page, which writes the title "
            "'… излета и школе у природи', is cut off. No gazette page of the act was found, so the text was not checked "
            "against the gazette.",
            "Kept as published: čl. 3 has two paragraphs numbered (4) and no (7), so its seven paragraphs end with (6); "
            "čl. 8 st. 3 tač. 5 'рзавоја'; čl. 13 st. 3 'аранжамана'; čl. 17 'број 37/19, 13/20 и 72/21'.",
            UNAMENDED_3165,
        ],
        source="", published=published_3165("83/24", "2024-09-24"),
        joins=["(2) Школе требају да прије"],
        corrections=[(" 3)начин плаћања, 4)број понуђених", "\n3)начин плаћања,\n4)број понуђених",
                      "čl. 12 st. 12: points 3) and 4), printed on lines of their own without a space after the label, which "
                      "pdf_text.py joins to point 2)")],
    ),
    rs_act(
        "pravilnik-o-postupku-izbora-organizatora-obrazovanja-odraslih",
        "Правилник о поступку избора организатора образовања одраслих",
        "Službeni glasnik Republike Srpske 50/23", LAW_ADULT + " čl. 12 st. 6",
        MPOO + "62", "ПРАВИЛНИК", "Број: 07.032/020-1162/23",
        [
            "Bylaw of the RS Minister of Education and Culture, on a proposal of the Institute for Adult Education, under "
            + LAW_ADULT + " čl. 12 st. 6 (choice of the providers of adult education programmes), 8 May 2023 (број "
            "07.032/020-1162/23); in force on the eighth day after publication (čl. 10). Službeni glasnik Republike Srpske "
            "50/23 (7. 6. 2023). It repealed the rulebook of the same title, 77/10 (čl. 9).",
            adult(", page 30. The file starts with the act's title: its enacting sentence, printed above it, is not in the "
                  "file, so there is no 'preambula' and the provision of the law it rests on is taken from the law (čl. 12 "
                  "st. 6, čl. 52 tač. 1), not from the act"),
            UNAMENDED_3165,
        ],
        source="", published=published_3165("50/23", "2023-06-07"),
        preamble_start=None,   # not in the file: nothing above čl. 1 is an enacting sentence
    ),
    rs_act(
        "pravilnik-o-nacinu-rada-ispitnih-komisija-i-postupku-sprovodjenja-ispita",
        "Правилник о начину рада испитних комисија и поступку спровођења испита",
        "Službeni glasnik Republike Srpske 50/23", LAW_ADULT + " čl. 38 st. 9",
        MPOO + "60", "На основу члана 38. став 9.", "Број: 07.032/020-1166/23",
        [
            "Bylaw of the RS Minister of Education and Culture, on a proposal of the Institute for Adult Education, under "
            + LAW_ADULT + " čl. 38 st. 9 (examination commissions and examinations in the Institute's Examination Centre), 8 "
            "May 2023 (број 07.032/020-1166/23); in force on the eighth day after publication (čl. 11). Službeni glasnik "
            "Republike Srpske 50/23 (7. 6. 2023), act 1290. It repealed the Правилник о формирању испитних комисија, начину "
            "рада и спровођењу испита, 77/10 (čl. 10).",
            adult(", pages 30–31; the decisions printed after the act are cut off"),
            "Kept as published: čl. 5 st. 1 cites čl. 4 st. 6, but čl. 4 has five paragraphs (the date of the examination is "
            "set in st. 5); čl. 10 'Правилних'.",
            UNAMENDED_3165,
        ],
        source="", published=published_3165("50/23", "2023-06-07"),
        append_to_previous=["Завод) подносе непосредно"],
    ),
    rs_act(
        "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-organizatora-obrazovanja-odraslih",
        "Правилник о садржају и начину вођења Регистра организатора образовања одраслих",
        "Službeni glasnik Republike Srpske 51/23", LAW_ADULT + " čl. 16 st. 3",
        MPOO + "64", "На основу члана 16. став 3.", "Број: 07.032/020-1163/23",
        [
            "Bylaw of the RS Minister of Education and Culture, on a proposal of the Institute for Adult Education, under "
            + LAW_ADULT + " čl. 16 st. 3 (register of adult education providers), 8 May 2023 (број 07.032/020-1163/23); in "
            "force on the eighth day after publication (čl. 13). Službeni glasnik Republike Srpske 51/23 (9. 6. 2023), act "
            "1312. It repealed the Правилник о садржају и начину вођења Регистра организатора образовања, 49/10 (čl. 12).",
            adult(", pages 22–23"),
            FORMS.format("Прилог 1: the register's form, čl. 2 st. 1"),
            UNAMENDED_3165,
        ],
        source="", published=published_3165("51/23", "2023-06-09"),
        corrections=[("11) подаци о промјенама, 9.6.2023. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 51 23",
                      "11) подаци о промјенама,", "the running header of page 23, which pdf_text.py joins to the last line of "
                      "page 22")],
    ),
    rs_act(
        "pravilnik-o-formi-i-sadrzaju-javnih-isprava-u-obrazovanju-odraslih",
        "Правилник о форми и садржају јавних исправа у образовању одраслих",
        "Službeni glasnik Republike Srpske 51/23", LAW_ADULT + " čl. 37 st. 5",
        MPOO + "56", "На основу члана 37. став 5.", "Број: 07.032/020-1165/23",
        [
            "Bylaw of the RS Minister of Education and Culture, on a proposal of the Institute for Adult Education, under "
            + LAW_ADULT + " čl. 37 st. 5 (form and content of certificates and diplomas in adult education), 8 May 2023 (број "
            "07.032/020-1165/23); in force on the eighth day after publication (čl. 25). Službeni glasnik Republike Srpske "
            "51/23 (9. 6. 2023). It repealed the rulebook of the same title, 75/10 (čl. 24).",
            adult(""),
            FORMS.format("Прилози 1–7, Обрасци 1–7: the certificates and diplomas, čl. 17 st. 2"),
            "Kept as published: čl. 6 tač. 7 'предмете'; čl. 11 st. 4 'На средини свједочанства' in the article on the "
            "diploma; čl. 13 st. 4 'Увјерење о оспособљености, боју, величине је 210 mm …' (the colour is missing); čl. 15 "
            "st. 5 'У горењем дијелу'.",
            UNAMENDED_3165,
        ],
        source="", published=published_3165("51/23", "2023-06-09"),
    ),
]

ACTS += heb.ACTS   # MH-3166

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


def izbor_titles(act: dict) -> None:
    """The chapter titles of the rulebook on election to academic titles (MH-484) break the compounds 'НАУЧНО-НАСТАВНА',
    'УМЈЕТНИЧКО-НАСТАВНА' and 'УМЈЕТНИЧКО-САРАДНИЧКА' at a line end after the hyphen; split_articles joins the title's
    lines with a space. The space after such a hyphen is removed."""
    base = lb.folder(act)
    articles = [json.loads(line) for line in (base / "articles.jsonl").read_text(encoding="utf8").splitlines()]
    fixed = set()
    for a in articles:
        if "part" in a:
            new = re.sub(r"(?<=[А-Я]-) (?=[А-Я])", "", a["part"])
            if new != a["part"]:
                fixed.add(new.split(" - ")[0])
                a["part"] = new
    if not fixed:
        raise SystemExit(f"{act['slug']}: izbor_titles changed no title")
    (base / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles),
                                         encoding="utf8")
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["notes"].append("Chapter titles printed over several lines and broken after the hyphen of a compound "
                         "('НАУЧНО-' / 'НАСТАВНА'): joined without a space (" + ", ".join(sorted(fixed)) + ").")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


def izbor_validity(act: dict) -> None:
    """meta.json validity and amending_acts.jsonl of the RS rulebook on election to academic titles (MH-484): in force
    on the eighth day after publication of 69/23 (čl. 41), the provisions 53/24 wrote from the eighth day after its
    publication (its čl. 5, read in the Ministry's signed copy). The words are copied from the texts, which write some
    letters of the final articles in Latin."""
    base = lb.folder(act)
    articles = {a["article"]: a for a in map(json.loads, (base / "articles.jsonl").read_text(encoding="utf8").splitlines())}
    final = articles["čl. 41"]["paragraphs"][0]
    lines = lb.text_lines(act, (base / "raw" / "53-24.pdf").read_bytes())
    start = next(i for i, line in enumerate(lines) if line == "Члан 5.")
    final_53 = lines[start + 1]
    if "осмoг" not in final_53 and "осмог" not in final_53.replace("o", "о"):
        raise SystemExit(f"53/24 čl. 5 not found: {final_53!r}")
    toc = ("issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org "
           "(gazette_toc.py --gazette rs --from 2020 --to 2026, read 2026-12-17, MH-484)")
    in_force = {"date": "2023-08-10", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 41",
                "words": final}
    in_force_53 = {"date": "2024-06-26", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 5",
                   "words": final_53}
    applied = "the act names no other day of application: applied from its entry into force"
    validity = {
        "in_force": in_force,
        "applies_from": dict(in_force, rule="from_in_force", note=applied),
        "ends": {"unrepealed": "the act lists of Službeni glasnik Republike Srpske 2020–2026 (gazette_toc.py --gazette "
                               "rs, read 2026-12-17, MH-484) list the amending rulebook 53/24 and no act repealing this "
                               "one (patterns 'IZBOR U NAUCNO', 'SARADNICKA ZVANJA', 'IZBOR U ZVANJ'; issues 2020/113, "
                               "2021/003, 2022/116, 2024/074 and 104 not conclusive)"},
        "provisions": [{
            "provisions": ["čl. 29", "čl. 30 st. 1", "čl. 34", "čl. 36 st. 3"],
            "by": "53/24",
            "published": {"issue": "53/24", "date": "2024-06-18", "source": toc},
            "in_force": in_force_53,
            "applies_from": dict(in_force_53, rule="from_in_force", note=applied),
            "note": "53/24 čl. 1 adds item 5) to čl. 29 (one unnumbered paragraph), čl. 2 adds item 4) to čl. 30 st. 1, "
                    "čl. 3 replaces čl. 34, čl. 4 replaces čl. 36 st. 3",
        }],
        "note": "čl. 138 st. 3 of the Zakon o visokom obrazovanju applies its minimum conditions for election from the "
                "entry into force of the rulebook of its čl. 87; this rulebook (in force 10. 8. 2023) replaced the first "
                "one, 2/22 (17. 1. 2022), whose text was not found on an official site (corpus/sources/rs.md, MH-484)",
        "issue": "MH-484",
    }
    meta = json.loads((base / "meta.json").read_text(encoding="utf8"))
    meta["validity"] = validity
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    amending = {"act": "53/24", "title": "Правилник о измјенама и допунама Правилника о условима за избор у "
                "научно-наставна, умјетничко-наставна, наставна и сарадничка звања", "number": "19.040/020-1863-7/23",
                "article": "čl. 5", "paragraphs": [final_53],
                "source": "the Ministry's signed copy as posted by the University of East Sarajevo (" + IZBOR_53_24 +
                          "), text layer (pdf_text.py)", "issue": "MH-484"}
    (base / "amending_acts.jsonl").write_text(json.dumps(amending, ensure_ascii=False) + "\n", encoding="utf8")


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
        for step in act.get("post", []):
            (step if callable(step) else globals()[step])(act)
        (note_mixed_summary if act.get("mixed_summary") else hib.note_mixed_script)(act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
