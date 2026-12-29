#!/usr/bin/env python3
"""Ingests three state bylaws on personal data (MH-2855): biometric data for identity cards, exchange of data between the
Agency for Identification Documents (IDDEEA) and the authorities, and the records of the Court Police of BiH.

  python3 scripts/corpus/state_identity_data_bylaws.py [--offline] [--only SLUG]

  - Pravilnik o načinu uzimanja biometrijskih podataka u postupku izdavanja ličnih karata, 102/12 with 96/14;
  - Uputstvo o načinu razmjene podataka između Agencije … i nadležnih organa, 8/13;
  - Pravilnik o vođenju evidencija i korištenju ličnih podataka … u Sudskoj policiji BiH, 63/11 with 85/12.

Text: the free act pages of sluzbenilist.ba, every line found in the free PDF of the issue. 63/11 is set in a YU font (yu_font.py).
Page 13 of the PDF of 102/12 is drawn in vertical strips that repeat the letters at their edges: strips() puts them together.
Amendments are applied by amend.py from scripts/corpus/amendments/state-<slug>.json; the functions are those of
state_travel_document_rules.py. --offline re-splits the originals in raw/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import io
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402
import yu_font  # noqa: E402

BIOMETRIC = "pravilnik-o-nacinu-uzimanja-biometrijskih-podataka-u-postupku-izdavanja-licnih-karata"
EXCHANGE = "uputstvo-o-nacinu-razmjene-podataka-izmedju-agencije-za-identifikacione-dokumente-i-nadleznih-organa"
COURT_POLICE = "pravilnik-o-vodjenju-evidencija-i-koristenju-licnih-podataka-u-sudskoj-policiji-bosne-i-hercegovine"
YU_ISSUES = {"63/11"}
STRIPS = {"102/12": (13, 297.0)}  # page drawn in strips, and the x between its two columns

CHECKED = (
    "Amendments: the act lists of Službeni glasnik BiH 2001–2026 (gazette_toc.py --gazette bih, patterns 'LICN\\w* KART', 'BIOMETRI', "
    "'IDENTIFIKACION', 'SUDSK\\w* POLICIJ', 'RAZMJEN\\w* PODATAK', read 2026-12-29) show {found}. Issues whose page lists no act and whose PDF "
    "was not conclusive are not covered; corpus/sources/state--registers-and-travel.md (MH-2855) lists them.")
PAGE = "Text: the act page{s} of sluzbenilist.ba, every line found in the free PDF of the issue (Bosnian edition){more}."

ACTS = {
    BIOMETRIC: {
        "title": "Pravilnik o načinu uzimanja biometrijskih podataka u postupku izdavanja ličnih karata",
        "issue": "102/12", "date": "2012-12-24", "akt": "Tdc5juKce38=", "amending": {"96/14": "vhe8yUgAa8A="}, "articles": 7,
        # The drawing, a picture on the act page; read from it. One paragraph per drawing.
        "annexes": [{"article": "Prilog 1", "paragraphs": [
            "Osvjetljenje za izbjegavanje sjenke u pozadini; Osvjetljenje lica; Osvjetljenje lica; Nivo očiju (Eye Level); Ugao < 45°; 1,2 – 2,5 m",
            "Reflektor; Osvjetljenje; < 45°; Kamera; Ravni reflektor; Okomiti reflektor; Siva pozadina; 1,2 – 2,5 m"]}],
        "notes": [
            "Bylaw of the Ministry of Civil Affairs of BiH under the Zakon o ličnoj karti državljana Bosne i Hercegovine (corpus/state/zakon-o-"
            "licnoj-karti-drzavljana-bosne-i-hercegovine). Signed 14. 12. 2012, Broj 06-30-2-3402/12. In force on the eighth day after publication, "
            "1. 1. 2013; applied 'od dana donošenja Odluke o početku izdavanja ličnih karata sa elektronskim memorijskim elementom' (čl. 7). That "
            "decision (13/13, https://www.sluzbenilist.ba/page/akt/s3cWemqWvRo=, read 2026-12-29, not in corpus/) was made on 6. 2. 2013 and has "
            "the issuing begin on 1. 3. 2013.",
            "IN FORCE as far as the act lists show. The later bylaws on identity cards do not touch it: 46/21 (rJeCYFYBVok=) replaced only the instruction "
            "on the content of the card's memory element (8/13), and 10/26 (rlnC4tvq97g=) amends only the instruction on certificates applied for "
            "electronically (8/13); both texts were opened on 2026-12-29.",
            "96/14 (Decembra 2014, Broj 06-1-30-2-6561/14; published 15. 12. 2014, in force 23. 12. 2014) added čl. 2 st. 3 and 4 and replaced čl. 5. "
            "Čl. 5 of 102/12 had taken the prints of both index fingers and both thumbs; since 96/14 only of the index fingers.",
            "Both preambles cite čl. 40 st. 2 tač. e) of the law. 18/12, in force earlier, made that item d), and the law as it stands has no tač. e).",
            PAGE.format(s="s", more="; page 13 of the PDF of 102/12 is drawn in strips, put together before comparing"),
            "Prilog 1 (čl. 4 st. 3: 'Prilogu broj 1') is two drawings of the place where the photograph is taken, a picture on the act page. Its printed "
            "words and measures are transcribed, one paragraph per drawing, joined by ';'; what the drawings show beside them is not.",
            "Kept as printed: 'rezlutat', 'ISO/IEC 1979-4', 'iz st. 2. i 3 ovog člana' (čl. 5), and the items of čl. 4 st. 2, some of which begin 'biti' "
            "and some with a verb in the present.",
        ],
        "found": "102/12, 96/14 and no later act that amends or repeals the rulebook"},
    EXCHANGE: {
        "title": "Uputstvo o načinu razmjene podataka između Agencije za identifikacione dokumente, evidenciju i razmjenu podataka Bosne i "
                 "Hercegovine i nadležnih organa",
        "issue": "8/13", "date": "2013-02-04", "akt": "LAr6nYpeBSU=", "articles": 4,
        "notes": [
            "Bylaw of the director of the Agency for Identification Documents, Registers and Data Exchange of BiH (IDDEEA) under čl. 19 st. 2 tač. a of the "
            "Zakon o Agenciji (56/08) and čl. 40 st. 3 tač. d of the Zakon o ličnoj karti, both in corpus/state/. Signed 23. 1. 2013, Broj 15-01/02-2-89/13. "
            "In force on the eighth day after publication, 12. 2. 2013; applied from the day of the decision on the start of the electronic identity card "
            "(čl. 4), which was made on 6. 2. 2013 (13/13, https://www.sluzbenilist.ba/page/akt/s3cWemqWvRo=, not in corpus/), before that entry into force.",
            "čl. 3 applies the Pravilnik o načinu pristupa evidencijama i razmjeni podataka, cited as 35/09; 55/15 amended it later "
            "(corpus/state/pravilnik-o-nacinu-pristupa-evidencijama-i-razmjeni-podataka).",
            PAGE.format(s="", more=""),
            "Kept as printed: the stray apostrophe after the closing quotation mark in čl. 4.",
        ],
        "found": "no act that amends or repeals the instruction; of the other instructions of 8/13, that on the content of the memory element was replaced "
                 "by 46/21, that on certificates amended by 10/26, that on transport followed by 81/17 (title only read)"},
    COURT_POLICE: {
        "title": "Pravilnik o vođenju evidencija i korištenju ličnih podataka iz Upisnika naredbi i Evidencije zadržanih lica u Sudskoj policiji Bosne i "
                 "Hercegovine",
        "issue": "63/11", "date": "2011-08-08", "akt": "m9gFcGsSPY0=", "amending": {"85/12": "ohz4nh78h77gGIqvrRBiA="}, "articles": 12,
        "notes": [
            "Bylaw of the Minister of Justice of BiH under čl. 24 with čl. 5 of the Zakon o sudskoj policiji Bosne i Hercegovine (3/03, 21/03, later amended by "
            "18/13; not in corpus/) and čl. 4 of the earlier Zakon o zaštiti ličnih podataka (49/06). Juli 2011, Broj 05-02-3-7744/11. In force on the "
            "eighth day after publication (čl. 12), 16. 8. 2011; records to be aligned within 60 days (čl. 11).",
            "The Zakon o zaštiti ličnih podataka 12/25 (corpus/state/zakon-o-zastiti-licnih-podataka) ended the law of 49/06 when it began to apply. Its čl. 119 "
            "st. 2 names the bylaws that ended with that law; this rulebook is not among them, so it is read as in force. Its references to the earlier "
            "law (čl. 5 st. 2, čl. 9: transfer abroad under čl. 18) and to the Pravilnik 67/09 (čl. 7 st. 5), which čl. 119 st. 2 ended, are left as printed.",
            "85/12 (Oktobar 2012, Broj 05-02-3-9037/12; published 29. 10. 2012, in force 6. 11. 2012) added a third book, the Upisnik zadržanih lica. How it "
            "was read: čl. 2 and 4 put 'Upisnik zadržanih lica' before 'Upisnik naredbi' in čl. 3 st. 1 and čl. 7 st. 2 without a comma; the comma "
            "is added here. The title of the rulebook, čl. 6 st. 2 and the other provisions that name only the two older books were not amended.",
            PAGE.format(s="s", more="; that of 63/11 is in a YU font, decoded"),
            "The three forms (čl. 2 st. 5), pictures on the act page of 85/12, are left out. They were looked at: the columns are those of čl. 2 st. 2 to 4, "
            "but the form of the Evidencija zadržanih lica is made out for one day and shift and also has the total number of persons held during the shift, a "
            "note and the signature of the officer on duty ('Dežurni pritvora'), which čl. 2 does not mention.",
            "Kept as printed: čl. 5 st. 1 cites the rulebook on official secrets as 87/07, while the act list has it in 89/07; the head of the Court Police is "
            "'zapovjednik' in čl. 3 st. 3 and 'komandir' in čl. 8; 'koji, izvršava naredbu' (čl. 2 st. 2).",
        ],
        "found": "63/11, 85/12 and no later act that amends or repeals the rulebook"},
}


def strips(data: bytes, number: int, middle: float) -> str:
    """The text of a page drawn in vertical strips: each column's glyphs by line and place, a letter repeated at a strip's edge once."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(data))
    pieces = pdf_text.PageReader(reader).page(reader.pages[number - 1])
    text = ""
    for right in (False, True):
        last = None
        for p in sorted((p for p in pieces if (p.x0 >= middle) == right and p.text.strip()), key=lambda p: (-round(p.y), p.x0)):
            if not (last and last.text == p.text and round(last.y) == round(p.y) and abs(last.x0 - p.x0) < 1):
                text += p.text
            last = p
    return rules.squeeze(text)


def page(folder: Path, akt: str, issue: str, offline: bool) -> list[str]:
    """The lines of an act page, each found in the PDF of the issue."""
    stem = issue.replace("/", "-")
    lines = rules.page_lines(rules.raw(folder, f"akt-{stem}.html", rules.AKT + akt, offline))
    data = rules.raw(folder, f"{stem}.pdf", rules.issue_url(issue), offline)
    if issue in YU_ISSUES:  # decode() changes 'w', 'q', 'x' on both sides alike
        pdf = rules.squeeze(yu_font.decode(" ".join(pdf_text.pdf_lines(data))))
        missing = [line for line in lines if rules.squeeze(yu_font.decode(line)) not in pdf]
    else:
        pdf = rules.printed(data)
        missing = [line for line in lines if rules.squeeze(line) not in pdf]
    if missing and issue in STRIPS:
        pdf = strips(data, *STRIPS[issue])
        missing = [line for line in missing if rules.squeeze(line) not in pdf]
    if missing:
        raise SystemExit(f"{folder.name} {issue}: not in the issue's PDF: {missing}")
    return lines


def build(slug: str, offline: bool) -> None:
    spec, log = ACTS[slug], []
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    amending = spec.get("amending", {})
    articles = rules.split(page(folder, spec["akt"], spec["issue"], offline))
    if len(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {len(articles)} articles, expected {spec['articles']}")
    if amending:
        texts = {issue: rules.squeeze(" ".join(page(folder, akt, issue, offline))) for issue, akt in amending.items()}
        edits = json.loads((HERE / "amendments" / f"state-{slug}.json").read_text(encoding="utf8"))
        rules.check_edits(edits, texts)
        log = amend.apply(articles, edits)
    articles += spec.get("annexes", [])
    acts = [(spec["issue"], spec["akt"]), *amending.items()]
    day = dt.date.fromisoformat(spec["date"])
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH " + ", ".join(issue for issue, _ in acts),
        "source_urls": [url for issue, akt in acts for url in (rules.AKT + akt, rules.issue_url(issue))],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": spec["issue"], "date": spec["date"], "source": "the act list of the issue on sluzbenilist.ba "
                      f"('broj {spec['issue']} [{day.day}.{day.month}.{day.year}.]')"},
        "notes": spec["notes"] + [CHECKED.format(found=spec["found"])]
        + ([f"Amendments applied (edits in scripts/corpus/amendments/state-{slug}.json): " + "; ".join(log) + "."] if log else []),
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
