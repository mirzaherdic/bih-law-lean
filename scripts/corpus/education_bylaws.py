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
  - state: the act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML).

Forms (prilozi, obrasci) printed after an act's signature are not ingested; each act's notes say so. --offline re-splits
the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import json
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
        if act.get("flat_parts"):
            flat_parts(act)
        hib.note_mixed_script(act)
    return 0


if __name__ == "__main__":
    sys.exit(main())
