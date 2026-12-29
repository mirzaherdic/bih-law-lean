#!/usr/bin/env python3
"""Ingests six state bylaws under the law on the execution of criminal sanctions, detention and other measures (MH-2906).

  python3 scripts/corpus/state_sanctions_bylaws.py [--offline] [--only SLUG]        --offline: use the originals in raw/

The acts are read from the free act pages of sluzbenilist.ba. Every line, and every join between two lines, is looked up in the free PDF of the
issue (whitespace, dashes and quotation marks removed); where the page was typed differently, the PDF is followed (PRINTED). The joins show a
paragraph number the page dropped. The record annexed to the rulebook on testing is three images, transcribed in scripts/corpus/transcribed/.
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
import state_travel_document_rules as rules  # noqa: E402

ASSIGNMENT = "pravilnik-o-kriterijima-za-upucivanje-osudjenih-lica-na-izdrzavanje-kazne-zatvora"
PAY = "pravilnik-o-naknadama-za-rad-pritvorenika-i-zatvorenika-u-zavodu-za-izvrsenje-krivicnih-sankcija-pritvora-i-drugih-mjera"
COMMON_GOOD = "pravilnik-o-vrsti-i-uslovima-za-izvrsenje-krivicne-sankcije-rada-za-opce-dobro-na-slobodi"
TREATMENT = "pravilnik-o-izvrsenju-mjera-sigurnosti-obaveznog-psihijatrijskog-lijecenja-i-obaveznog-lijecenja-od-ovisnosti"
TESTING = "pravilnik-o-testiranju-pritvorenika-i-zatvorenika-na-zarazne-bolesti-ili-uzimanja-opojnih-droga-ili-psihoaktivnih-sredstava"
MONEY = "uputstvo-o-principima-vodjenja-blagajne-novcanog-depozita-pritvorenih-osoba"
LAW = "corpus/state/zakon-bosne-i-hercegovine-o-izvrsenju-krivicnih-sankcija-pritvora-i-drugih-mjera"
RECORD = "state-pravilnik-o-testiranju-pritvorenika-73-13-zapisnik.txt"

END = re.compile(r"Broj \d\d-")
ITEM = re.compile(r"- |\d+[.)] ?\S")   # list items of the acts whose paragraphs carry no numbers
POINT = re.compile(r"(\d+)\. (?=\S)")
# The letters the Latin YU font of 2010 gives in the PDF's text layer.
YU = str.maketrans({"~": "č", "}": "ć", "{": "š", "`": "ž", "|": "đ", "^": "Č", "]": "Ć", "[": "Š", "@": "Ž", "\\": "Đ"})
# Where the page was typed differently from the gazette: (page, printed, how many times).
PRINTED = {
    PAY: [("za radno angažovanje zatvorenika", "za radno anažovanje zatvorenika", 5)],
    TESTING: [("moguću zloupotrebu sredstava ovisnosti od opojnih droga.", "moguću zloupotrebu sredstava ovisnosti od opojnih droga,", 1),
              ("(1) Kada se od", "(2) Kada se od", 1), ("(2) U slučaju testiranja na virus", "(3) U slučaju testiranja na virus", 1),
              ("(3) Testiranje pritvorenika ili zatvorenika u pravilu", "(4) Testiranje pritvorenika ili zatvorenika u pravilu", 1),
              ("(4) Smještaj u posebnu", "(5) Smještaj u posebnu", 1), ("podvrgane testu", "podvrgne testu", 1),
              ("sastavnog djela zapisnika", "sastavnog dijela zapisnika.", 1), ("Pritvorenik ili Zatvorenik može", "Pritvorenik ili zatvorenik može", 1)],
}
SOURCE = ("Text: the act page of sluzbenilist.ba, every line found in the free PDF of the issue (dashes, quotation marks and spaces apart). The "
          "page says 'Ovaj akt nije unešen na bosanskom jeziku' and still carries the Bosnian text.")
CHECKED = ("Amendments: the act lists of Službeni glasnik BiH {}–2026 (gazette_toc.py --gazette bih, to 89/26, read 2026-12-29) show no act that amends or "
           "repeals it, and the later rulebooks on the same prisons that were read (15/20, 22/23, 28/21, 50/25, 85/26) do not repeal it. Issues whose "
           "page lists no act are named in corpus/sources/state--criminal-law.md (MH-2906).")
OLD_NUMBERS = ("It cites the law on execution by the consolidated text 12/10. The law in force is the consolidated text 22/16 (" + LAW + "), whose articles "
               "have other numbers: {}")
POSITION = "The paragraphs carry no numbers and are cited by position ('stav 1. ovog člana'); each entry of 'paragraphs' is one paragraph, its list items included."

ACTS = {
    ASSIGNMENT: {
        "title": "Pravilnik o kriterijima za upućivanje osuđenih lica na izdržavanje kazne zatvora", "akt": "JCx1m3pMCuQ=", "issue": "103/12",
        "date": "2012-12-25", "articles": 30, "position": True, "from": "2012",
        "domains": ["Criminal law and procedure"],
        "notes": [
            "Bylaw of the Minister of Justice of BiH, signed 12. 9. 2012, Broj 06-02-2-9041/12; in force on the eighth day after publication (čl. 30), "
            "2. 1. 2013. It replaced the consolidated text 47/09 and its amendment 37/11 (čl. 29).",
            SOURCE, POSITION,
            OLD_NUMBERS.format("čl. 126, 156 and 184 there have the rules this act repeats in čl. 20, 15 and 16."),
            "Čl. 13 and 14 send the choice of the prison to the entities' rulebooks FBiH 34/11 and RS 34/11. Both have successors by title in the act "
            "lists (FBiH 29/21, RS 77/19; corpus/sources/several--criminal-bylaws.md, MH-2829), no text of which was found.",
            "Kept as printed: 'za vrijeme izdržavanje' (čl. 15), 'izvršvat' (čl. 25), a pritvorenik 'za vrijeme izdržavanja kazne zatvora' (čl. 20), "
            "the appeal against the 'rješenja iz stava 1.' (čl. 16 st. 5; the decision is in st. 2), no full stop at the end of čl. 27 and 29.",
        ]},
    PAY: {
        "title": "Pravilnik o naknadama za rad pritvorenika i zatvorenika u Zavodu za izvršenje krivičnih sankcija, pritvora i drugih mjera Bosne i "
                 "Hercegovine", "akt": "zux6F3Yohz4nh78h773m4=", "issue": "8/25", "date": "2025-02-18", "articles": 24, "from": "2025",
        "domains": ["Criminal law and procedure", "Labour"],
        "notes": [
            "Bylaw of the Minister of Justice of BiH under čl. 107 of the law on execution 22/16 (" + LAW + "), signed 31. 1. 2025, Broj 07-02-735/25; in "
            "force on the day of publication (čl. 24), 18. 2. 2025. It replaced 50/05 (čl. 23).",
            SOURCE,
            "The page has 'angažovanje' where the PDF prints 'anažovanje' in the title of the director's rulebook (čl. 4 st. 3 and 8, čl. 5 st. 3 and 4, "
            "čl. 22); the PDF is followed.",
            "Kept as printed: čl. 4 has no paragraph (5); its st. 1 and 4 cite the groups of jobs of 'člana 4.', which are in čl. 5 and 6; 'tešk uslovi' "
            "(čl. 5 st. 3 a); čl. 12 st. 2, a sentence without a verb; 'Naknada za rad mjesečne naknade za rad' (čl. 2 st. 4); 'krivičnog organa' (čl. 2 st. 5).",
        ]},
    COMMON_GOOD: {
        "title": "Pravilnik o vrsti i uslovima za izvršenje krivične sankcije rada za opće dobro na slobodi", "akt": "t3JrZJMWgztz5k76kjn45hjo=",
        "issue": "97/15", "date": "2015-12-21", "articles": 45, "position": True, "from": "2015", "label": "PREČIŠĆENI TEKST",
        "domains": ["Criminal law and procedure", "Labour"],
        "notes": [
            "Consolidated text the Minister of Justice of BiH established, printed as 'PREČIŠĆENI TEKST' (15. 12. 2015, Broj 07-02-2-11763/15), of the "
            "rulebook 18/06, 43/10 and 18/14; in force on the day of publication (čl. 45), 21. 12. 2015. Its čl. 44 also repeals the three.",
            SOURCE, POSITION,
            OLD_NUMBERS.format("work for the common good is in čl. 230 and 231. Čl. 31 st. 2 cites 'člana 132. stav (3) i (4)' of the text 12/10 for the grounds to "
                               "postpone; čl. 146 is the article on that in 22/16."),
            "Two articles of the first text stand in it with periods long past: čl. 41 (bylaws within three months), čl. 42 (contracts and commissioners "
            "within 90 days).",
            "Kept as printed: čl. 7 st. 2 has '90 dana' where čl. 3 has working days; čl. 31 st. 4 'Molba sadržava izvršavanje' beside st. 6 'Molba zadržava "
            "izvršavanje'; čl. 26 st. 3 cites the appeal of 'stava (2)', which is in st. 1; čl. 38 st. 3 the contract "
            "of čl. 21 'stav (5)', which is in st. 3 and 4; 'ne zadržavaizvršenje' (čl. 26), 'administativno' (čl. 13).",
        ]},
    TREATMENT: {
        "title": "Pravilnik o izvršenju mjera sigurnosti obaveznog psihijatrijskog liječenja i obaveznog liječenja od ovisnosti u Zavodu za izvršenje "
                 "krivičnih sankcija, pritvora i drugih mjera Bosne i Hercegovine", "akt": "de7rPIY4jHM=", "issue": "20/12", "date": "2012-03-13",
        "articles": 90, "position": True, "from": "2012", "label": "PREČIŠĆENI TEKST",
        "domains": ["Criminal law and procedure", "Health care and health insurance"],
        "notes": [
            "Consolidated text the Minister of Justice of BiH established, printed as 'PREČIŠĆENI TEKST' (22. 2. 2012, Broj 06-02-3-2109/12), of the "
            "rulebook 65/05, 58/10 and 2/11; official from its publication (čl. 90), 13. 3. 2012.",
            SOURCE, POSITION,
            OLD_NUMBERS.format("security measures are in čl. 232 to 241, most of which the law 100/13 added after this text (corpus/notes/state--criminal-law.md)."),
            "It rests on acts that no longer stand: čl. 51 st. 3 on the rulebook 20/05, whose parts IV and V 22/23 ended and whose parts on clothing and food "
            "were not read; čl. 66 st. 5 and čl. 82 on 42/05 and 67/09.",
            "Kept as printed: a Cyrillic 'о' in 'о svom trošku' (čl. 10, item 9); 'Član 85' without a full stop; 'ustnova' (čl. 85); 'suđenje za najteža krivična "
            "djela' (čl. 42 st. 5); čl. 87 st. 1 has a prison sentence of at most six months, the criminal code čl. 43 st. 1 one year.",
        ]},
    TESTING: {
        "title": "Pravilnik o testiranju pritvorenika i zatvorenika na zarazne bolesti ili uzimanja opojnih droga ili psihoaktivnih sredstava u Zavodu za "
                 "izvršenje krivičnih sankcija, pritvora i drugih mjera Bosne i Hercegovine", "akt": "dyvohz4nh78h77bFvJhhc=", "issue": "73/13",
        "date": "2013-09-23", "articles": 9, "record": True, "from": "2013",
        "domains": ["Criminal law and procedure", "Health care and health insurance"],
        "notes": [
            "Bylaw of the Minister of Justice of BiH, signed 9. 9. 2013, Broj 06-02-2-6524/13; in force on the eighth day after publication (čl. 9), 1. 10. 2013.",
            SOURCE,
            "The page was typed differently from the gazette, which is followed: in čl. 3 it numbers the paragraphs (1), (1), (2), (3), (4), the PDF (1) to (5); "
            "'opojnih droga.' in item a), 'podvrgane' (čl. 3), 'sastavnog djela' without a full stop (čl. 5) and 'Zatvorenik' (čl. 8) are the page's.",
            OLD_NUMBERS.format("its čl. 76 on testing is čl. 85, its čl. 100 on breaches of discipline is čl. 112. The house rules it cites (55/09, 4/12) were replaced by 15/20."),
            "The record is part of the rulebook (čl. 5 st. 2). It is three images on the act page, transcribed by hand as the entry 'Obrazac ZAPISNIK'; the last two "
            "paragraphs, on HIV and hepatitis C, are on the third image, which has no title.",
            "Kept as printed: 'protvorenika' (čl. 5 st. 5); čl. 3 st. 2 cites the breach as 'tačke 2. alineja 3.', čl. 7 st. 4 as "
            "'tačka 2. alineja c.'.",
        ]},
    MONEY: {
        "title": "Uputstvo o principima vođenja blagajne novčanog depozita pritvorenih osoba u Pritvorskoj jedinici i Zavodu za izvršenje krivičnih sankcija na "
                 "državnom nivou", "akt": "XYEBxkIjYh0=", "issue": "35/10", "date": "2010-05-03", "articles": 21, "points": True, "from": "2010",
        "domains": ["Criminal law and procedure", "Public finance"],
        "notes": [
            "Instruction of the Minister of Justice of BiH, signed 21. 4. 2010, Broj 06-02-2-2708/10; in force on the 30th day after publication (point 21), 2. 6. 2010.",
            SOURCE + " The PDF's text layer is in a Latin YU font, decoded letter by letter.",
            "The act has no articles but points numbered 1. to 21.; point N is the entry 'čl. N'.",
            OLD_NUMBERS.format("it was made under čl. 61 of the text 12/10 and čl. 15 of the house rules 55/09, which 15/20 replaced."),
            "It was written for the detention unit and a prison under construction ('Zavoda u izgradnji'); the Council of Ministers set the first day of work "
            "of the prison in 54/19. No act was found that ends the instruction.",
            "Kept as printed: 'upustvu' (point 19).",
        ]},
}


def act_lines(folder: Path, spec: dict, offline: bool) -> list[str]:
    """The act's lines from the enacting words to the line before its number, checked against the PDF of the issue."""
    stem = spec["issue"].replace("/", "-")
    lines = fetch_act.lines_of(rules.raw(folder, f"akt-{stem}.html", rules.AKT + spec["akt"], offline), "akt.html", "text/html")
    start = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    lines = lines[start:next(i for i, line in enumerate(lines) if i > start and END.match(line))]
    for typed, printed, count in PRINTED.get(folder.name, []):
        if sum(line.count(typed) for line in lines) != count:
            raise SystemExit(f"{folder.name}: {typed!r} is not on the page {count} times")
        lines = [line.replace(typed, printed) for line in lines]
    pdf = rules.printed(rules.raw(folder, f"{stem}.pdf", rules.issue_url(spec["issue"]), offline))
    if spec.get("points"):
        pdf = pdf.translate(YU)
    squeezed = [rules.squeeze(line) for line in lines]
    missing = [line for line, bare in zip(lines, squeezed) if bare not in pdf]
    if missing:
        raise SystemExit(f"{folder.name}: not in the issue's PDF: {missing}")
    for before, after in zip(squeezed, squeezed[1:]):
        if before[-25:] + after[:25] not in pdf:
            print(f"  look at the page: {before[-40:]} | {after[:40]}")
    return lines


def by_position(lines: list[str]) -> list[dict]:
    """The articles of an act whose paragraphs carry no numbers: one paragraph per line, list items joined to it."""
    articles = fetch_act.split_articles(lines, line_paragraphs=True, list_item=ITEM)
    articles = [a for a in articles if a["article"].startswith("čl.")]
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, len(articles) + 1)]:
        raise SystemExit("articles out of order")
    return articles


def by_points(lines: list[str]) -> list[dict]:
    """The instruction's points as entries, with the title above them as 'part'."""
    articles, part = [], ""
    for line in lines:
        if re.match(r"[IVX]+ - ", line):
            part = line
        elif part and (m := POINT.match(line)):
            articles.append({"article": f"čl. {m[1]}", "part": part, "paragraphs": [line[m.end():]]})
        elif part:
            raise SystemExit(f"not a point: {line!r}")
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, len(articles) + 1)]:
        raise SystemExit("points out of order")
    return articles


def record() -> list[dict]:
    """The annexed record as an entry, one paragraph per line of the transcription."""
    lines = [line for line in (HERE / "transcribed" / RECORD).read_text(encoding="utf8").splitlines() if not line.startswith("#")]
    name, _, heading = lines[0].removeprefix("=== ").partition(": ")
    return [{"article": name, "heading": heading, "paragraphs": lines[1:]}]


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    lines = act_lines(folder, spec, offline)
    split = by_points if spec.get("points") else by_position if spec.get("position") else rules.split
    articles = split(lines)
    if len(articles) != spec["articles"]:
        raise SystemExit(f"{slug}: {len(articles)} articles")
    entries = articles + (record() if spec.get("record") else [])
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw", "gazette": f"Službeni glasnik BiH {spec['issue']}",
        "source_urls": [rules.AKT + spec["akt"], rules.issue_url(spec["issue"])],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": "label" in spec, "articles": fetch_act.count_articles(entries),
        "published": {"issue": spec["issue"], "date": spec["date"],
                      "source": f"act list of Službeni glasnik BiH {spec['issue']} on sluzbenilist.ba (gazette_toc.py, MH-2906)"},
        "notes": spec["notes"] + [CHECKED.format(spec["from"])],
    }
    if "label" in spec:
        meta["consolidation"] = {"status": "official", "by": "Minister of Justice of Bosnia and Herzegovina", "by_bs": "Ministar pravde Bosne i Hercegovine",
                                 "label": spec["label"], "evidence": "Consolidated text the Minister of Justice of BiH established"}
    if spec.get("position"):
        meta["paragraphs_by_position"] = True
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    (folder / "domains.json").write_text(json.dumps({"domains": spec["domains"], "reviewed_in": "MH-2906"}, ensure_ascii=False, indent=2) + "\n",
                                         encoding="utf8")
    print(f"corpus/state/{slug}: {len(entries)} entries")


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
