#!/usr/bin/env python3
"""Ingests the state bylaws of 2025-2026 on data of foreigners and passengers and on video surveillance at the border (MH-2854, MH-2917).

  python3 scripts/corpus/state_foreigners_data_bylaws.py [--offline] [--only SLUG]

  - Odluka o obavezi davanja biometrijskih podataka stranaca, 37/25;
  - Pravilnik o registrovanju biometrijskih podataka stranaca, 46/25 (its form, a picture after the signature, is left out);
  - Pravilnik o Centralnoj bazi podataka o strancima, 46/25 (MH-2917);
  - Pravilnik o sadržaju, načinu vođenja i korištenja službenih evidencija o strancima, 46/25 (MH-2917);
  - Pravilnik o pravilima vođenja, korištenja i pristupa podacima o putnicima …, 6/26, with the correction 27/26 applied by amend.py;
  - Pravilnik o postavljanju i upotrebi tehničke opreme i videonadzora, 17/26.

Text: the free act pages of sluzbenilist.ba, every line from the first article on looked up in the free PDF of the whole issue
(whitespace, dashes and quotation marks removed). The functions are those of state_travel_document_rules.py. --offline
re-splits the originals in raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402

DECISION = "odluka-o-obavezi-davanja-biometrijskih-podataka-stranaca"
BIOMETRIC = "pravilnik-o-registrovanju-biometrijskih-podataka-stranaca"
DATABASE = "pravilnik-o-centralnoj-bazi-podataka-o-strancima"
RECORDS = "pravilnik-o-sadrzaju-nacinu-vodjenja-i-koristenja-sluzbenih-evidencija-o-strancima"
PASSENGERS = ("pravilnik-o-pravilima-vodjenja-koristenja-i-pristupa-podacima-o-putnicima-te-mehanizmima-zastite-i-tehnicke-obrade-podataka-"
              "koji-se-obradjuju-i-rokovima-cuvanja-podataka")
VIDEO = "pravilnik-o-postavljanju-i-upotrebi-tehnicke-opreme-i-videonadzora"
CORRECTION = ("hpGnY4jLXMg=", "27/26")
END = re.compile(r"(?:VM )?[Bb]roj \d")
FIRST = re.compile(r"POGLAVLJE I\b|Član 1\.?$")
# A line that goes on with the sentence or the citation above it, and a list item printed "(1)" like a paragraph
GOES_ON = re.compile(r"[a-zčćžšđ]{2,} |Zakona\.$|\(2\) tač\. ")
ITEM = re.compile(r"\(\d+\) (?:[a-zčćžšđ]|JIB/ID |JMB/ID )")
MARK = "\u2060"
UNCHECKED = ("Issues whose page lists no act and whose PDF was not conclusive are not covered; corpus/sources/state--registers-and-travel.md (MH-2854) "
             "lists them.")
CHECKED = "Amendments: the act lists of Službeni glasnik BiH 2009–2026 (gazette_toc.py --gazette bih, read 2026-12-29) show {}. " + UNCHECKED
SOURCE = ("Text: the act page of sluzbenilist.ba, every line from the first article on found in the free PDF of the issue (Bosnian edition). The page "
          "says 'Ovaj akt nije unešen na bosanskom jeziku' and still carries the Bosnian text.")

ACTS = {
    DECISION: {
        "title": "Odluka o obavezi davanja biometrijskih podataka stranaca", "akt": "4UwWrj3wQf0=", "issue": "37/25", "date": "2025-06-20",
        "articles": 4,
        "notes": [
            "Decision of the Council of Ministers of BiH under čl. 122 st. 7 and čl. 141 st. 10 of the Zakon o strancima (corpus/state/zakon-o-strancima), "
            "adopted at the session of 27. 5. 2025, VM broj 62/25. Čl. 4: in force on the day it was adopted (27. 5. 2025), before its publication on "
            "20. 6. 2025; it applies from 1. 10. 2025. It sets the day from which foreigners must give biometric data under čl. 122 of the law. It repeals nothing.",
            SOURCE,
            CHECKED.format("no act that amends or repeals 37/25 and no earlier decision of this title"),
        ]},
    BIOMETRIC: {
        "title": "Pravilnik o registrovanju biometrijskih podataka stranaca", "akt": "cvyJgCppUB8=", "issue": "46/25", "date": "2025-08-01",
        "articles": 21,
        "notes": [
            "Bylaw of the Ministry of Security of BiH under čl. 131 st. 1 and čl. 142 st. 1 tač. f of the Zakon o strancima (corpus/state/zakon-o-strancima) and "
            "čl. 80 st. 3 of the Zakon o azilu (corpus/state/zakon-o-azilu), signed 23. 7. 2025, Broj 06-02-1-2547-39/24. In force on the eighth day after "
            "publication (čl. 21), 9. 8. 2025.",
            "Čl. 20 repealed the Pravilnik o registrovanju biometrijskih karakteristika stranaca 55/16 (act page CLIGFhBIwy8=), whose čl. 19 had repealed the "
            "rulebook of the same title 62/14 (act page u68JKQQEx9A=). Neither is in corpus/.",
            "Four provisions wait for technical conditions to be met, with no date: čl. 9 st. 2 (by čl. 9 st. 4), čl. 10 st. 2 (by čl. 10 st. 4), čl. 15 "
            "st. 3 (by čl. 15 st. 4) and čl. 19 (by its own words). Nothing read says whether they are met.",
            SOURCE + " Obrazac 1 (čl. 12, 'Daktiloskopski karton', a fingerprint card in three languages) is a picture after the signature; it was looked at and "
            "left out: it has fields only, no rule.",
            "Kept as printed: the parenthesis of čl. 19 that is not closed.",
            "Čl. 18 st. 2 leaves access, use and protection of the data to the Pravilnik o Centralnoj bazi podataka o strancima (46/25 too, act page "
            "Ok1N7FjcdIU=; corpus/state/pravilnik-o-centralnoj-bazi-podataka-o-strancima).",
            CHECKED.format("62/14, 55/16, 46/25 and no act that amends or repeals 46/25"),
        ]},
    DATABASE: {
        "title": "Pravilnik o Centralnoj bazi podataka o strancima", "akt": "Ok1N7FjcdIU=", "issue": "46/25", "date": "2025-08-01",
        "articles": 57, "tidy": True, "by": "MH-2917",
        "notes": [
            "Bylaw of the Ministry of Security of BiH under čl. 131 st. 2 and čl. 142 st. 2 tač. c, with čl. 129 st. 1 and 2, of the Zakon o strancima "
            "(corpus/state/zakon-o-strancima) and čl. 80 st. 3 of the Zakon o azilu (corpus/state/zakon-o-azilu), signed 23. 7. 2025, Broj "
            "06-02-1-7788-50/23. In force on the eighth day after publication (čl. 57), 9. 8. 2025.",
            "Čl. 56 repealed the Pravilnik o centralnoj bazi podataka o strancima 19/17 (act page iYVrgje5lxs=), whose čl. 61 had repealed the rulebook "
            "25/09 with its amendment 78/13. None is in corpus/.",
            "Provisions that wait for technical conditions, with no date: čl. 7 st. 3 (by čl. 7 st. 5) and čl. 41 st. 1 tač. g (by čl. 41 st. 5). Instructions "
            "of the minister due within three months of entry into force: čl. 6 st. 6, 38 st. 2, 48 st. 2, 53 (time limits for keeping and deleting data) and "
            "55. The act lists show none of them; whether they were adopted is not known.",
            SOURCE,
            "Kept as printed: čl. 21 has paragraphs (1), (2), (3), (5), (6); čl. 33 prints (3) twice; čl. 38 st. 1 tač. a cites an instruction from 'stava (6) "
            "ovog člana', but čl. 38 has three paragraphs (the instruction is in st. 2); čl. 50 st. 3 cites 'člana 4. stav (1)', whose text is not numbered; in "
            "čl. 22 st. 1 tač. c the item after 3) is printed '(4)' and stays an item of the list; čl. 16 st. 1 prints item 8) after an item closed with a full stop. The word "
            "'odobrenjе' (čl. 50 st. 5) has a Cyrillic letter. Slips: 'oganičenju' (čl. 44), 'graniči prelaz' (čl. 37), 'pravilinika' (čl. 47).",
            CHECKED.format("25/09, 78/13, 19/17, 46/25 and no act that amends or repeals 46/25").replace("(MH-2854)", "(MH-2854, MH-2917)"),
        ]},
    RECORDS: {
        "title": "Pravilnik o sadržaju, načinu vođenja i korištenja službenih evidencija o strancima", "akt": "3YgUl3RJw6U=", "issue": "46/25",
        "date": "2025-08-01", "articles": 64, "tidy": True, "by": "MH-2917",
        "page_slips": {"(e) odgovorna osoba obrazovne ustanove/udruzenja/organizacije,": "(e) odgovorna osoba obrazovne ustanove/udruzenjaorganizacije,"},
        "notes": [
            "Bylaw of the Ministry of Security of BiH under čl. 131 st. 2 and čl. 142 st. 2 of the Zakon o strancima (corpus/state/zakon-o-strancima) and "
            "čl. 81 st. 5 of the Zakon o azilu (corpus/state/zakon-o-azilu), signed 23. 7. 2025, Broj 06-02-1-7788-52/23. In force on the eighth day after "
            "publication (čl. 64), 9. 8. 2025.",
            "Čl. 63 repealed the rulebook of the same title 51/16 (act page lLb0vek7Lxg=), whose čl. 61 had repealed 50/13 (5TKyohz4nh78h77Mx8S4k=), whose čl. 44 had "
            "repealed 73/10 (0ptK3Zd0uhM=). None is in corpus/.",
            "Čl. 7 st. 3 allows the transfer of personal data abroad 'na način propisan članom 18. Zakona o zaštiti ličnih podataka' and names no gazette. In the law "
            "in corpus/state/zakon-o-zastiti-licnih-podataka (12/25) čl. 18 is the right to rectification: a lead for the extraction and the candidate search.",
            "Čl. 5 st. 3 leaves the register of certain foreigners (ROS) to an instruction of the minister due within three months of entry into force; the act lists do "
            "not show it. Čl. 47 st. 2 and čl. 55 st. 1 tač. g enter the central database once technical conditions are met, with no date (čl. 47 st. 10, čl. 55 st. 9).",
            SOURCE + " One line differs by a stroke: čl. 17 st. 2 tač. c item 4 (e), 'ustanove/udruzenja/organizacije' on the page, 'ustanove /udruzenjaorganizacije' in the PDF.",
            "Four sentences and one citation broken over two lines by the page (čl. 32 st. 6 and 7, čl. 37 st. 1, čl. 60 st. 8) are joined. The items printed '(1)' to '(12)' "
            "under čl. 47 st. 2 tač. g item 5 are items, not paragraphs.",
            "Kept as printed: čl. 12 st. 3 cites 'stava (1) tačka 22)', an item of tač. d; čl. 32 st. 3 is the list 'Detalji zahtjeva' that continues st. 2; "
            "čl. 53 st. 4 'stav tačka ee)' without the paragraph's number; čl. 38 st. 1 'Pravilnika' without 'ovog'; the title of čl. 12 without 'o'. Slips: "
            "'osguranja', 'osigaranja', 'osiguaranja', 'podatake', 'zahjevu', 'oganičenju'.",
            CHECKED.format("73/10, 50/13, 51/16, 46/25 and no act that amends or repeals 46/25").replace("(MH-2854)", "(MH-2854, MH-2917)"),
        ]},
    PASSENGERS: {
        "title": "Pravilnik o pravilima vođenja, korištenja i pristupa podacima o putnicima, te mehanizmima zaštite i tehničke obrade podataka koji se "
                 "obrađuju i rokovima čuvanja podataka",
        "akt": "HsIfM4KHnBM=", "issue": "6/26", "date": "2026-01-27", "articles": 22,
        "notes": [
            "Bylaw of the director of the Border Police of BiH under čl. 21 st. 5 and čl. 82 st. 6 of the Zakon o graničnoj kontroli 7/25 "
            "(corpus/state/zakon-o-granicnoj-kontroli), signed 9. 1. 2026, Broj 17-05-1-04-3-4464-98/22. In force on the eighth day after publication (čl. 22), "
            "4. 2. 2026. Data on air passengers sent in advance ('API podaci'). It repeals nothing, and the act lists of 2009–2026 show no earlier rulebook with 'PUTNICIMA' in its title.",
            "The correction 27/26 (17. 4. 2026, act page hpGnY4jLXMg=, Broj 17-05-1-04-3-4464-10/22; the act list prints the Ministry of Security as its body, the "
            "text the Border Police) only renumbers the two last chapters: 6/26 printed 'POGLAVLJE III' twice. It changes no article.",
            SOURCE + " So was every line of the correction.",
            "Kept as printed: čl. 19 st. 4 counts the year for which logs are kept from the time limit of 'člana 12. stava (3)' (a transfer that failed for "
            "technical reasons); the ordinary time limits for deletion are in čl. 16. Čl. 14 is titled 'Pristup evidenciji i razmjena podataka' and "
            "speaks of access only; exchange is in čl. 15. Slips: 'sekundardnih' (čl. 1), 'tip i i troslovna' (čl. 6), 'zrakopolov' (čl. 8), 'informcionog' (čl. 20), "
            "'članka' (čl. 19 st. 6).",
            CHECKED.format("6/26, its correction 27/26 and no other act that amends or repeals it"),
        ]},
    VIDEO: {
        "title": "Pravilnik o postavljanju i upotrebi tehničke opreme i videonadzora", "akt": "HdYxs0D9KBw=", "issue": "17/26", "date": "2026-03-03",
        "articles": 15,
        "notes": [
            "Bylaw of the director of the Border Police of BiH under čl. 77 st. 4 of the Zakon o graničnoj kontroli 7/25 "
            "(corpus/state/zakon-o-granicnoj-kontroli), signed 9. 2. 2026, Broj 17-03-1-02-1-9937-162/19. In force on the eighth day after publication (čl. 15), "
            "11. 3. 2026.",
            "Čl. 15 st. 2 repealed the Pravilnik o postavljanju i upotrebi tehničkih pomagala te fotografisanju, snimanju i korištenju videonadzora na graničnim "
            "prijelazima uz državnu granicu 5/10 (act page PZSRSkCUVCI=), which is not in corpus/. The act list gives it in the Croatian wording ('uporabi', "
            "'fotografiranju').",
            "The rulebook sets no time for which recordings are kept: that is čl. 77 st. 3 of the law (60 days at most).",
            SOURCE,
            "Kept as printed: čl. 6 st. 2 and čl. 10 st. 2 cite 'člana 3. stav (1)' for the equipment and the video surveillance, but čl. 3 holds the definitions, "
            "without paragraphs; the lists are čl. 4 st. 1 and 2. Čl. 3 tač. b and čl. 15 st. 2 have Cyrillic letters inside Latin words ('fizičkоg licа', "
            "'Pravilnik о'), in the PDF too. Čl. 12 st. 4 cites an 'Instrukcija o korištenju sistema videonadzora', which the act lists do not show.",
            CHECKED.format("5/10, 17/26 and no act that amends or repeals 17/26"),
        ]},
}


def tidy(lines: list[str]) -> list[str]:
    """Joins a sentence the page breaks over two lines; marks a list item printed '(1)', so that it does not open a paragraph."""
    out: list[str] = []
    for line in lines:
        if out and GOES_ON.match(line):
            out[-1] += " " + line
        else:
            out.append(MARK + line if ITEM.match(line) else line)
    return out


def page(folder: Path, akt: str, issue: str, offline: bool, opening: str, slips: dict[str, str] | None = None) -> list[str]:
    """The act's lines from the one that opens it to the line before its number; stops when one is not in the PDF of the issue."""
    stem = issue.replace("/", "-")
    lines = fetch_act.lines_of(rules.raw(folder, f"akt-{stem}.html", rules.AKT + akt, offline), "akt.html", "text/html")
    start = next(i for i, line in enumerate(lines) if line.startswith(opening))
    end = next(i for i, line in enumerate(lines) if i > start and END.match(line))
    lines = lines[next(i for i in range(start, end) if FIRST.match(lines[i])):end]
    pdf = rules.printed(rules.raw(folder, f"{stem}.pdf", rules.issue_url(issue), offline))
    missing = [line for line in lines if rules.squeeze((slips or {}).get(line, line)) not in pdf]
    if missing:
        raise SystemExit(f"{folder.name} {issue}: not in the issue's PDF: {missing}")
    # 'Član 22.(Stupanje na snagu)' (6/26) and 'Član 1' without a full stop
    return [part for line in lines for part in re.sub(r"^(Član \d+)\.?(?:(\(.+\)))?$", r"\1." + "\n" + r"\2", line).strip().split("\n")]


def build(slug: str, offline: bool) -> None:
    spec, log = ACTS[slug], []
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    lines = page(folder, spec["akt"], spec["issue"], offline, "Na osnovu", spec.get("page_slips"))
    articles = rules.split(tidy(lines) if spec.get("tidy") else lines)
    for article in articles:
        article["paragraphs"] = [text.replace(MARK, "") for text in article["paragraphs"]]
    if len(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {len(articles)} articles, expected {spec['articles']}")
    urls, gazette = [rules.AKT + spec["akt"], rules.issue_url(spec["issue"])], spec["issue"]
    if slug == PASSENGERS:
        akt, issue = CORRECTION
        text = rules.squeeze(" ".join(page(folder, akt, issue, offline, "U Pravilniku")).replace("ʺ", ""))
        edits = json.loads((HERE / "amendments" / f"state-{slug}.json").read_text(encoding="utf8"))
        if any(rules.squeeze(edit["text"]) not in text for edit in edits):
            raise SystemExit(f"{slug}: an edit is not in {issue}")
        log = amend.apply(articles, edits)
        urls += [rules.AKT + akt, rules.issue_url(issue)]
        gazette += f", {issue} (ispravka)"
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw", "gazette": "Službeni glasnik BiH " + gazette, "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": spec["issue"], "date": spec["date"],
                      "source": f"act list of Službeni glasnik BiH {spec['issue']} on sluzbenilist.ba (gazette_toc.py, {spec.get('by', 'MH-2854')})"},
        "notes": spec["notes"] + ([f"Correction applied (edits in scripts/corpus/amendments/state-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS), action="append", help="build this act only")
    args = parser.parse_args()
    for slug in args.only or ACTS:
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
