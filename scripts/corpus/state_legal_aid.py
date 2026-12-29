#!/usr/bin/env python3
"""Ingests the state law on pardon 93/05 and the state law on free legal aid 83/16 with its four bylaws (MH-2884).

  python3 scripts/corpus/state_legal_aid.py [--offline] [--only SLUG]        --offline: use the originals in raw/

The pardon law is read from the Ministry of Justice's PDF (text layer) in the Wayback Machine, tied to its SHA-256. The other acts are
read from the free act pages of sluzbenilist.ba, each line looked up in the free PDF of the issue (whitespace, dashes and quotation
marks removed). The forms of the rulebook on forms are images on its act page, transcribed in scripts/corpus/transcribed/. The amendment
29/25 is applied by amend.py. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import state_travel_document_rules as rules  # noqa: E402

PARDON = "zakon-bosne-i-hercegovine-o-pomilovanju"
LAW = "zakon-o-pruzanju-besplatne-pravne-pomoci"
RECORDS = "pravilnik-o-sadrzaju-i-nacinu-vodjenja-evidencija-o-pruzanju-besplatne-pravne-pomoci"
FORMS = "pravilnik-o-obliku-i-sadrzaju-obrazaca-potrebnih-u-postupku-ostvarivanja-prava-na-besplatnu-pravnu-pomoc"
LIST = "pravilnik-o-nacinu-prijave-vodjenju-i-azuriranju-liste-pruzalaca-besplatne-pravne-pomoci"
TARIFF = "odluka-o-tarifi-i-naknadi-troskova-krivicnog-postupka-prema-zakonu-o-pruzanju-besplatne-pravne-pomoci"

PARDON_URL = "http://www.mpr.gov.ba/biblioteka/zakoni/bs/default.aspx?id=2031&langTag=bs-BA"
PARDON_COPY = "https://web.archive.org/web/20231210083126id_/" + PARDON_URL
PARDON_SHA256 = "6262a5832775f5c3c4de3c2887bd0ee03c0f237ac1343ca2ca3163fd0d8543a9"
TRANSCRIBED = "state-pravilnik-o-obliku-i-sadrzaju-obrazaca-besplatna-pravna-pomoc-43-18-obrasci.txt"
END = re.compile(r"(?:VM )?[Bb]roj \d")
# Where the act page was typed differently from the gazette, the words of the gazette (the issue's PDF): (page, printed), each once.
PRINTED = {
    RECORDS: [("broj: 01-50-5189/18 od 16. 4. 2018. godine", "broj 01-50-5189/18 od 16.4.2018. godine"),
              ("Evidencija o pruženim uslugama besplatne pravne pomoći advokata angažiranih od Ureda, sadrži:",
               "(1) Evidencija o pruženim uslugama besplatne pravne pomoći advokata angažiranih od Ureda, sadrži:"),
              ("1) odluke o odbijanju", "l) odluke o odbijanju"),
              ("vraćenih sredstava za prijevode;", "vraćenih sredstava za prijevode.")],
    LIST: [("postupka, prema zakonu o pružanju", "postupka, prema Zakonu o pružanju")],
}

SOURCE = ("Text: the act page of sluzbenilist.ba, every line found in the free PDF of the issue (dashes, quotation marks and spaces apart). The "
          "page says 'Ovaj akt nije unešen na bosanskom jeziku' and still carries the Bosnian text.")
CHECKED = ("Amendments: the act lists of Službeni glasnik BiH {} (gazette_toc.py --gazette bih, read 2026-12-29) show {}. Issues whose page lists no "
           "act are named in corpus/sources/state--criminal-law.md (MH-2884).")

ACTS = {
    PARDON: {
        "title": "Zakon Bosne i Hercegovine o pomilovanju", "rank": "law", "issue": "93/05", "date": "2005-12-30", "articles": 23,
        "notes": [
            "Law of the Parliamentary Assembly of BiH, in force on the eighth day after publication (čl. 23), 7. 1. 2006. It covers sanctions imposed by "
            "the Court of BiH (or a court to which that Court transferred the case) and foreign sanctions executed in BiH (čl. 1, 2).",
            "Text: the Ministry of Justice's PDF (text layer) as kept by the Wayback Machine on 10. 12. 2023; mpr.gov.ba does not answer from the runner. "
            "It is a copy, not the gazette page: 93/05 has no free text on sluzbenilist.ba. The PDF names no gazette; number and date are from the act list.",
            "The earlier law 42/04 is not in corpus/: the High Representative repealed it (54/04), and the Parliamentary Assembly adopted that in 32/07. "
            "His decision in 65/05 suspended the power to pardon.",
            "Čl. 22 orders the entities and the Brčko District to bring their laws and other rules on pardon into line with this law within three months of "
            "its entry into force.",
            "The chapters are numbered without titles, as printed. Čl. 10 st. 1 has the item 'lj)' after 'l)'.",
            CHECKED.format("2005–2026", "no act that amends or repeals 93/05"),
        ]},
    LAW: {
        "title": "Zakon o pružanju besplatne pravne pomoći", "rank": "law", "akt": "swszK4T5D5Y=", "issue": "83/16", "date": "2016-11-04",
        "articles": 48,
        "notes": [
            "Law of the Parliamentary Assembly of BiH, adopted on 27. 10. 2016, Broj 01,02-02-1-1789/16; in force on the eighth day after publication "
            "(čl. 48), 12. 11. 2016. It covers free legal aid before the bodies and institutions of BiH.",
            SOURCE,
            "Kept as printed: a Cyrillic 'а' in 'Udruženjа' (čl. 34 st. 2); 'rešenja' (čl. 41 st. 1).",
            "Bylaws in corpus/state/: records and forms (43/18), list of providers (17/19, 29/25), tariff (25/19). The rulebook on the staff of the Office "
            "(čl. 9) is an internal act and was not looked for.",
            CHECKED.format("2016–2026", "no act that amends or repeals 83/16"),
        ]},
    RECORDS: {
        "title": "Pravilnik o sadržaju i načinu vođenja evidencija o pružanju besplatne pravne pomoći", "rank": "bylaw",
        "akt": "pxwTMohz4nh78h77pJ4T4=", "issue": "43/18", "date": "2018-06-26", "articles": 6,
        "notes": [
            "Bylaw of the Minister of Justice of BiH under čl. 35 st. 2 of the Zakon o pružanju besplatne pravne pomoći (corpus/state/" + LAW + "), "
            "signed 16. 4. 2018, Broj 01-50-5190/18; in force on the eighth day after publication (čl. 6), 4. 7. 2018.",
            SOURCE,
            "The page was typed differently from the gazette in four places, given here as the PDF prints them: '(1)' and the item 'l)' (page: '1)') in čl. 3, the "
            "full stop at the end of its st. 2, and the number and date in čl. 2 st. 2.",
            "Kept as printed: 'odredivanju' and '(ime. prezime' (čl. 2). Čl. 1 announces a record of issued orders ('izdanim nalozima'), for which no article gives the content.",
            CHECKED.format("2018–2026", "no act that amends or repeals it"),
        ]},
    FORMS: {
        "title": "Pravilnik o obliku i sadržaju obrazaca potrebnih u postupku ostvarivanja prava na besplatnu pravnu pomoć", "rank": "bylaw",
        "akt": "jrbkKWMh4Qg=", "issue": "43/18", "date": "2018-06-26", "articles": 10, "forms": 5,
        "notes": [
            "Bylaw of the Minister of Justice of BiH under čl. 47 of the Zakon o pružanju besplatne pravne pomoći (corpus/state/" + LAW + "), signed "
            "16. 4. 2018, Broj 01-50-5189/18; in force on the eighth day after publication (čl. 10), 4. 7. 2018.",
            SOURCE,
            "The five forms (ZOPP, ZOPP-I, ZOPP-II, N, OTS) are ten images on the act page, transcribed by hand as the entries 'Obrazac ZOPP' to 'Obrazac "
            "OTS'; they are part of the rulebook (čl. 2) and hold rules of their own (notes and instructions of ZOPP).",
            "Kept as printed: the law cited as 'Zakona o besplatnoj pravnoj pomoći' (čl. 4 st. 2, forms ZOPP-I and ZOPP-II); the quotation mark before 'Obrazac N' in čl. 8 "
            "st. 3 that is not closed; 'ostaloj imovini prihodima' (čl. 5 st. 1 g); the only paragraph of čl. 5 numbered '(1)'.",
            CHECKED.format("2018–2026", "no act that amends or repeals it"),
        ]},
    LIST: {
        "title": "Pravilnik o načinu prijave, vođenju i ažuriranju liste pružalaca besplatne pravne pomoći", "rank": "bylaw",
        "akt": "HxFaY4erzBE=", "issue": "17/19", "date": "2019-03-05", "articles": 11, "amending": {"29/25": "VMD55WtNW7g="},
        "notes": [
            "Bylaw of the Minister of Justice of BiH under čl. 25 st. 4 of the Zakon o pružanju besplatne pravne pomoći (corpus/state/" + LAW + "), signed "
            "15. 2. 2019, Broj 06-02-1646/19; in force on the day of publication (čl. 11), 5. 3. 2019.",
            "Amended by 29/25 (signed 5. 5. 2025, Broj 23-02-2-3739/25), in force on its publication (its čl. 4), 20. 5. 2025: čl. 3 st. 3, čl. 5 st. 2 to 5 and "
            "čl. 6 st. 1 (point c deleted, d is now c). It calls the rulebook '… liste pružatelja …' and cites 17/19.",
            "Before 29/25 čl. 5 gave the candidate at least 15 days, had a listed lawyer struck off for wrong data and barred a new application for three years; the "
            "new text sets no minimum time and no bar, and has no removal from the list for wrong data.",
            SOURCE + " So was every line of 29/25.",
            "In čl. 9 the page has 'zakonu' where the PDF of 17/19 prints 'Zakonu'; the PDF is followed.",
            "Kept as printed: 'saznanja daje kandidat' (čl. 5 st. 2 of the first text); čl. 8 st. 4 has a new provider appointed 'na osnovu člana 5. ovog "
            "pravilnika', but the choice of a provider is in čl. 7; the text mixes 'pružalac' and 'uslov' with 'uvjet' (29/25).",
            CHECKED.format("2019–2026", "29/25 and no other act that amends or repeals it"),
        ]},
    TARIFF: {
        "title": "Odluka o tarifi i naknadi troškova krivičnog postupka prema Zakonu o pružanju besplatne pravne pomoći", "rank": "bylaw",
        "akt": "ikQ1PoHCjL0=", "issue": "25/19", "date": "2019-04-02", "articles": 12,
        "notes": [
            "Decision of the Council of Ministers of BiH under čl. 26 (st. 4) of the Zakon o pružanju besplatne pravne pomoći (corpus/state/" + LAW + "), "
            "adopted at the 166th session on 12. 2. 2019, VM broj 34/19; in force on the eighth day after publication (čl. 12), 10. 4. 2019. One point is 3 KM (čl. 11).",
            SOURCE,
            "The title 'TARIFA I NUŽNI TROŠKOVI BRANIOCA' stands above čl. 2 and is kept as its 'part', which runs to the last article.",
            "Kept as printed: paragraphs cited as points ('u tački 1. ovog člana' in čl. 3 st. 2, 'iz tačke (1) ovog člana' in čl. 3 st. 3, 'iz tačke 1. ovog "
            "člana' in čl. 4 st. 3); 'odsjek II' and 'odsjek III' are the Court's sections for organized and for general crime.",
            CHECKED.format("2019–2026", "no act that amends or repeals it"),
        ]},
}


def pardon_lines(folder: Path, offline: bool) -> list[str]:
    data = rules.raw(folder, "pomilovanje-93-05.pdf", PARDON_COPY, offline)
    if hashlib.sha256(data).hexdigest() != PARDON_SHA256:
        raise SystemExit("93/05: not the PDF that was read (the Wayback Machine sends an HTML page while it is offline)")
    return pdf_text.pdf_lines(data)


def gazette_lines(folder: Path, akt: str, issue: str, offline: bool) -> list[str]:
    """The act's lines from the enacting words to the line before its number, each found in the PDF of the issue."""
    stem = issue.replace("/", "-")
    lines = fetch_act.lines_of(rules.raw(folder, f"akt-{stem}.html", rules.AKT + akt, offline), "akt.html", "text/html")
    start = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    lines = lines[start:next(i for i, line in enumerate(lines) if i > start and END.match(line))]
    for typed, printed in PRINTED.get(folder.name, []) if issue == ACTS[folder.name]["issue"] else []:
        if sum(line.count(typed) for line in lines) != 1:
            raise SystemExit(f"{folder.name} {issue}: {typed!r} is not on the page once")
        lines = [line.replace(typed, printed) for line in lines]
    pdf = rules.printed(rules.raw(folder, f"{stem}.pdf", rules.issue_url(issue), offline))
    missing = [line for line in lines if rules.squeeze(line) not in pdf]
    if missing:
        raise SystemExit(f"{folder.name} {issue}: not in the issue's PDF: {missing}")
    return lines


def forms() -> list[dict]:
    """The printed forms as entries after the articles, one paragraph per line of the transcription (its head says how)."""
    out: list[dict] = []
    for line in (HERE / "transcribed" / TRANSCRIBED).read_text(encoding="utf8").splitlines():
        if line.startswith("=== "):
            entry, _, heading = line[4:].partition(": ")
            out.append({"article": entry, "heading": heading, "paragraphs": []})
        elif not line.startswith("#"):
            out[-1]["paragraphs"].append(line)
    return out


def build(slug: str, offline: bool) -> None:
    spec, log = ACTS[slug], []
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    if slug == PARDON:
        urls, lines = [PARDON_COPY, PARDON_URL], pardon_lines(folder, offline)
    else:
        urls = [rules.AKT + spec["akt"], rules.issue_url(spec["issue"])]
        lines = gazette_lines(folder, spec["akt"], spec["issue"], offline)
    articles = rules.split(lines)
    entries = articles + (forms() if spec.get("forms") else [])
    if len(articles) != spec["articles"] or len(entries) != len(articles) + spec.get("forms", 0):
        raise SystemExit(f"{slug}: {len(articles)} articles, {len(entries)} entries")
    amending = spec.get("amending", {})
    if amending:
        texts = {issue: rules.squeeze(" ".join(gazette_lines(folder, akt, issue, offline))) for issue, akt in amending.items()}
        edits = json.loads((HERE / "amendments" / f"state-{slug}.json").read_text(encoding="utf8"))
        rules.check_edits(edits, texts)
        log = amend.apply(articles, edits)
        urls += [url for issue, akt in amending.items() for url in (rules.AKT + akt, rules.issue_url(issue))]
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": spec["rank"],
        "gazette": "Službeni glasnik BiH " + ", ".join([spec["issue"], *amending]), "source_urls": urls,
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(entries),
        "published": {"issue": spec["issue"], "date": spec["date"],
                      "source": f"act list of Službeni glasnik BiH {spec['issue']} on sluzbenilist.ba (gazette_toc.py, MH-2884)"},
        "notes": spec["notes"] + ([f"Amendment applied (edits in scripts/corpus/amendments/state-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {len(articles)} articles, {spec.get('forms', 0)} forms, {len(log)} edits")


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
