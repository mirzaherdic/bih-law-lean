#!/usr/bin/env python3
"""Ingests the state law on restricting the disposal of assets against terrorism 31/26, the decision it ended, 18/24, and the law
on international restrictive measures 25/06, which it left in force in part (MH-3127).

  python3 scripts/corpus/state_asset_freezing.py [--offline]        --offline: use the originals in raw/

31/26 and 18/24 are the free act pages of Službeni glasnik BiH on sluzbenilist.ba; every line is looked up in the free PDF of the issue. 25/06 is the
Ministry of Justice's retyped copy from the Wayback Machine; its articles and paragraphs are counted against the High Representative's English translation.
Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402

LAW = ("zakon-o-ogranicavanju-raspolaganja-imovinom-s-ciljem-sprecavanja-terorizma-finansiranja-terorizma-i-finansiranja-sirenja-"
       "oruzja-za-masovno-unistenje")
DECISION = ("odluka-o-nacinu-provodjenja-ciljanih-finansijskih-sankcija-vijeca-sigurnosti-ujedinjenih-naroda-povezanih-s-finansiranjem-"
            "terorizma-i-finansiranjem-sirenja-oruzja-za-masovno-unistenje")
MEASURES = ("zakon-o-primjeni-odredjenih-privremenih-mjera-radi-efikasnog-provodjenja-mandata-medjunarodnog-krivicnog-suda-za-bivsu-jugoslaviju-"
            "te-drugih-medjunarodnih-restriktivnih-mjera")
LIBRARY = ("https://web.archive.org/web/20220120192009id_/http://www.mpr.gov.ba/biblioteka/zakoni/bs/"
           "Zakon%20o%20primjeni%20odredjenih%20privremenih%20mjera%20radi%20efikasnog%20.pdf")
ENGLISH = ("https://www.ohr.int/ohr-dept/legal/laws-of-bih/pdf/007%20-%20ICTY/"
           "BH%20Law%20on%20Application%20of%20Certain%20Temporary%20Measures%2025-06.pdf")
TOC = "act list of Službeni glasnik BiH {} on sluzbenilist.ba (gazette_toc.py, MH-3127)"
END = re.compile(r"(VM b|B)roj \d")
# A line break of the page inside a sentence: the start of the line that continues the one before.
CONTINUED = {LAW: ["UN-a osnovane relevantnim rezolucijama", "UN-om, dužno je pismeno obrazložiti"],
             MEASURES: ["MKSJ.", "(Značaj privremenih mjera) stava (3) ovog Zakona.", "216. (Naredba o provođenju istrage)", "Međunarodne restriktivne mjere).",
                        "NJIHOVIH POMAGAČA", "PRED MKSJ I NJIHOVIH POMAGAČA"]}

TEXT = ("Text: the act page of sluzbenilist.ba (Bosnian edition), every line found in the free PDF of the issue (dashes, quotation marks and spaces apart). "
        "The page says 'Ovaj akt nije unešen na bosanskom jeziku' and still carries the text.")
OLD_LAW = "the law on temporary measures in support of the ICTY mandate and other international restrictive measures 25/06 (corpus/state/" + MEASURES + ")"
LISTS = ("the act lists of Službeni glasnik BiH (gazette_toc.py --gazette bih, read 2027-01-01: 2001–2026 for the words teror-, restriktivn-, raspolaganj-, sankcij-; "
         "2024–2026 also for zamrzav-, smjernic-, obraz-, izuze-; every act of the Ministry of Security of 2026)")
OLD_IN_FORCE = "Ovaj Zakon stupa na snagu osmog dana od dana objavljivanja u \"Službenom glasniku BiH\"."
IN_FORCE = "Ovaj zakon stupa na snagu osmog dana od dana objavljivanja u \"Službenom glasniku BiH\"."

ACTS = {
    LAW: {
        "title": "Zakon o ograničavanju raspolaganja imovinom s ciljem sprečavanja terorizma, finansiranja terorizma i finansiranja širenja oružja za masovno uništenje",
        "rank": "law", "issue": "31/26", "akt": "wnoOv6nfqWY=", "date": "2026-05-05", "articles": 42,
        "validity": {
            "in_force": {"date": "2026-05-13", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 42", "words": IN_FORCE},
            "applies_from": {"date": "2026-05-13", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 42", "words": IN_FORCE},
            "ends": {"unrepealed": "act lists of Službeni glasnik BiH 2026 read 2027-01-01 (MH-3127): no act amending or ending the law; 2026/001 and 005, "
                                   "not conclusive, are earlier than the law"},
            "note": "Duties with a date of their own are deadlines, not days of application: čl. 40 st. 2 gives obliged entities six months to bring their acts into line.",
            "issue": "MH-3127"},
        "notes": [
            "Law of the Parliamentary Assembly of BiH (House of Representatives 16 March 2026, House of Peoples 4 May 2026, broj 01,02-02-1-1223/26); in force on the "
            "eighth day after publication (čl. 42), 13. 5. 2026. It applies to the whole country (čl. 1 st. 4 and 7).",
            TEXT,
            "What it ended (čl. 41): the decision 18/24 (corpus/state/" + DECISION + ") is repealed (st. 2). Of " + OLD_LAW + ", the provisions stop applying so far as that "
            "law is the legal basis for targeted financial sanctions linked to terrorism, its financing and the financing of the spread of weapons of mass destruction "
            "(st. 1); its provisions on persons indicted before the ICTY, their helpers and restrictive measures that are not financial stay in force (st. 3). Financial "
            "measures for other reasons (Somalia, Iraq) are named in neither paragraph.",
            "Implementing acts it asks for and not found in " + LISTS + ": guidelines of the Council of Ministers in 7 days (čl. 4 st. 8), public guidelines of the Ministry of "
            "Security on requests to lift measures, to be printed in the gazette too (čl. 15 st. 10), the form for reports in 15 days (čl. 17 st. 14), the bylaw on requests for exemption in 30 days (čl. 26 st. 7), "
            "guidelines in 30 days (čl. 29), standing working groups in 60 days (čl. 36), a decision on European Union sanctions (čl. 39). The "
            "Ministry's site (msb.gov.ba) does not answer from the runner, so acts published only there were not seen.",
            "Amendments: none in the same lists.",
            "Two sentences the page breaks in the middle (čl. 3 tač. z, čl. 6 st. 8, before 'UN-a' and 'UN-om') were joined.",
            "Kept as printed: 'člana 3. stav (1)' cited for the definitions, though čl. 3 has one unnumbered paragraph; 'stava 10.' without brackets (čl. 12 st. 12); 'tê evidencije' "
            "(čl. 12 st. 11); a stray quotation mark after 'DNFBP)' (čl. 3 tač. bb); 'Vijeća ministara BiH zadržava' (čl. 28 st. 9); a full stop after "
            "tač. v of čl. 3, with z, aa and bb still to come.",
        ]},
    DECISION: {
        "title": "Odluka o načinu provođenja ciljanih finansijskih sankcija Vijeća sigurnosti Ujedinjenih naroda povezanih s finansiranjem terorizma i finansiranjem širenja oružja za masovno uništenje",
        "rank": "bylaw", "issue": "18/24", "akt": "M1sl2LlObMY=", "date": "2024-03-15", "articles": 33,
        "validity": {
            "in_force": {"unknown": "čl. 33 puts the decision in force 'danom donošenja', 14. 2. 2024, a month before its publication on 15. 3. 2024",
                         "decided_by": "a court or a rule on whether a decision of the Council of Ministers can bind before it is published"},
            "applies_from": {"date": "2024-02-14", "evidence": "text", "article": "čl. 33",
                             "words": "Ova odluka stupa na snagu danom donošenja i objavljuje se u \"Službenom glasniku BiH\"."},
            "ends": {"date": "2026-05-13", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 42", "words": IN_FORCE,
                     "repealed_by": {"act": "state/" + LAW, "article": "čl. 41",
                                     "words": "Danom stupanja na snagu ovog zakona prestaje da važi Odluka o načinu provođenja ciljanih finansijskih sankcija Vijeća "
                                              "sigurnosti UN-a povezanih s finansiranjem terorizma i finansiranjem širenja oružja za masovno uništenje",
                                     "published": {"issue": "31/26", "date": "2026-05-05", "source": TOC.format("31/26")}}},
            "note": "applies_from is the day of adoption the act names; it was published on 15. 3. 2024. 13. 5. 2026 is the first day it no longer applies.",
            "issue": "MH-3127"},
        "notes": [
            "NO LONGER IN FORCE: repealed by the law 31/26 čl. 41 st. 2 (corpus/state/" + LAW + ") from 13. 5. 2026. Ingested as the earlier version of the same rules.",
            "Decision of the Council of Ministers of BiH, VM broj 37/24 of 14 February 2024, under the Zakon o Vijeću ministara čl. 17 and čl. 2 of " + OLD_LAW + ".",
            TEXT,
            "What it ended (čl. 32): the decisions 103/11 with 51/20 (Al-Qaida, Taliban), 88/16 (Resolution 1373) and 58/16 (Resolution 2231, Iran).",
            "Amendments: none in " + LISTS + ".",
            "Kept as printed: '1267 (1999),)' (čl. 11, 12), '2083 (2021)' for the resolution of 2012 (čl. 13 st. 2), 'zatjeva' (čl. 8 st. 2), 'eniteta' (čl. 28), 'Obaveštenje' "
            "(čl. 13 st. 2), 'podleže' (čl. 27), 'Zakonom o sprečavanju pranja novca i finansiranja terorizma' (čl. 2 tač. b).",
        ]},
    MEASURES: {
        "title": "Zakon o primjeni određenih privremenih mjera radi efikasnog provođenja mandata Međunarodnog krivičnog suda za bivšu Jugoslaviju te drugih "
                 "međunarodnih restriktivnih mjera",
        "rank": "law", "issue": "25/06", "date": "2006-04-04", "articles": 20, "urls": [LIBRARY, ENGLISH],
        "domains": ["Banking and anti-money laundering", "Criminal law and procedure"],
        "validity": {
            "in_force": {"date": "2006-04-12", "evidence": "reckoned", "rule": "published_plus_8", "article": "čl. 20", "words": OLD_IN_FORCE},
            "applies_from": {"date": "2006-04-12", "evidence": "reckoned", "rule": "from_in_force", "article": "čl. 20", "words": OLD_IN_FORCE},
            "ends": {"unrepealed": "act lists of Službeni glasnik BiH 2006-2026 read 2027-01-01 (MH-3127): no act ends the law as a whole; the law 31/26 čl. 41 st. 1 ends "
                                   "its application in part (see note); issues not conclusive are named in corpus/sources/state--asset-freezing.md"},
            "note": "From 13. 5. 2026 its provisions no longer apply so far as they are the legal basis for targeted financial sanctions linked to terrorism, its financing "
                    "and the financing of the spread of weapons of mass destruction (31/26 čl. 41 st. 1). That is a limit of scope and names no article, so no provision is listed.",
            "issue": "MH-3127"},
        "notes": [
            "Law of the Parliamentary Assembly of BiH (House of Representatives 7 March 2006, House of Peoples 27 March 2006, PS BiH broj 288/06; the sessions and number are "
            "read in the High Representative's translation); in force on the eighth day after publication (čl. 20), 12. 4. 2006.",
            "IN FORCE IN PART since 13. 5. 2026: the law 31/26 (corpus/state/" + LAW + ") čl. 41 st. 1 ends its application as the legal basis for targeted financial sanctions "
            "linked to terrorism, its financing and the financing of the spread of weapons of mass destruction. čl. 41 st. 3 keeps the provisions on persons indicted "
            "before the ICTY, their helpers and restrictive measures that are not financial. Financial measures for other reasons (čl. 2 st. 4: Somalia, Iraq) "
            "are named in neither paragraph.",
            "Text: a retyped copy of the Bosnian edition in the library of the Ministry of Justice of BiH (mpr.gov.ba), read from the Wayback Machine (snapshot of 20. 1. 2022). It "
            "names no gazette and leaves out the enacting words and signatures. NOT COMPARED WITH THE GAZETTE: sluzbenilist.ba lists 25/06 without a text and its PDF "
            "needs a subscription. The translation on ohr.int has the same articles, paragraphs and fines. Compare the wording before certifying a finding on it.",
            "Amendments: none in " + LISTS + "; a working group for one was named in 90/17.",
            "Lines the copy breaks in the middle (čl. 3 tač. b, čl. 6 st. 2, čl. 11 st. 2 and 4, two chapter titles) were joined.",
            "Kept as printed: 'ovlašenja' (čl. 17 st. 2); a closing quotation mark without an opening one (čl. 19).",
        ]},
}


def numbering(lines: list[str], heading: str) -> list[int]:
    """How many numbered paragraphs each article has; '(1) of this Law' opens a broken line of the translation, not a paragraph."""
    counts: list[int] = []
    for line in lines:
        if re.match(heading + r" \d+\b", line):
            counts.append(0)
        elif counts and (m := re.match(r"\((\d+)\) (?!of this)", line)) and int(m[1]) == counts[-1] + 1:
            counts[-1] += 1
    return counts


def library_lines(folder: Path, offline: bool) -> list[str]:
    lines = pdf_text.pdf_lines(rules.raw(folder, "25-06.pdf", LIBRARY, offline))
    lines = lines[lines.index("POGLAVLJE I. OPĆE ODREDBE"):]
    english = pdf_text.pdf_lines(rules.raw(folder, "25-06-en.pdf", ENGLISH, offline))
    if numbering(lines, "Član") != numbering(english, "Article"):
        raise SystemExit(f"25/06: paragraphs {numbering(lines, 'Član')}, in the translation {numbering(english, 'Article')}")
    return lines


def lines_of(slug: str, folder: Path, offline: bool) -> list[str]:
    if slug == MEASURES:
        return join(slug, library_lines(folder, offline))
    spec = ACTS[slug]
    stem = spec["issue"].replace("/", "-")
    lines = fetch_act.lines_of(rules.raw(folder, f"akt-{stem}.html", rules.AKT + spec["akt"], offline), "akt.html", "text/html")
    start = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    lines = lines[start:next(i for i, line in enumerate(lines) if i > start and END.match(line))]
    pdf = rules.printed(rules.raw(folder, f"{stem}.pdf", rules.issue_url(spec["issue"]), offline))
    if missing := [line for line in lines if rules.squeeze(line) not in pdf]:
        raise SystemExit(f"{slug}: not in the issue's PDF: {missing}")
    return join(slug, lines)


def join(slug: str, lines: list[str]) -> list[str]:
    for opening in CONTINUED.get(slug, []):
        at = [i for i, line in enumerate(lines) if line.startswith(opening)]
        if len(at) != 1:
            raise SystemExit(f"{slug}: {opening!r} starts {len(at)} lines, not one")
        lines[at[0] - 1:at[0] + 1] = [lines[at[0] - 1] + " " + lines[at[0]]]
    return lines


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    articles = rules.split(lines_of(slug, folder, offline))
    if len(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {len(articles)} articles")
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": spec["rank"], "gazette": f"Službeni glasnik BiH {spec['issue']}",
        "source_urls": spec.get("urls") or [rules.AKT + spec["akt"], rules.issue_url(spec["issue"])],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": spec["articles"],
        "published": {"issue": spec["issue"], "date": spec["date"], "source": TOC.format(spec["issue"])},
        "validity": spec["validity"], "notes": spec["notes"],
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    (folder / "domains.json").write_text(json.dumps({"domains": spec.get("domains", ["Banking and anti-money laundering"]), "reviewed_in": "MH-3127"}, indent=2) + "\n", encoding="utf8")
    print(f"corpus/state/{slug}: {len(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    for slug in ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
