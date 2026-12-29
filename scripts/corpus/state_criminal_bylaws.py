#!/usr/bin/env python3
"""Ingests three state bylaws of criminal procedure and execution of sanctions (MH-2907).

  python3 scripts/corpus/state_criminal_bylaws.py [--offline] [--only SLUG]        --offline: use the originals in raw/

The decision on the costs of criminal procedure 44/05 with 62/10, 80/12 and 90/24, the rulebook on DNA samples 35/07 and the
rulebook on prisoners' requests and complaints 42/05. The base texts are the Ministry of Justice's PDFs (text layer) in the Wayback
Machine, each tied to its SHA-256; the amendments are the free act pages of sluzbenilist.ba, each line looked up in the free PDF
of its issue, applied by amend.py. Each printed paragraph is one entry. Python 3 standard library and the vendored pypdf.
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
import yu_font  # noqa: E402

COSTS = "odluka-o-naknadi-troskova-krivicnog-postupka-prema-zakonu-o-krivicnom-postupku-bosne-i-hercegovine"
DNA = "pravilnik-o-nacinu-prikupljanja-i-uzimanja-uzoraka-bioloskog-materijala-za-potrebe-analize-dezoksiribonukleinske-kiseline-u-krivicnom-postupku"
COMPLAINTS = ("pravilnik-o-upucivanju-molbi-zalbi-i-drugih-podnesaka-zatvorenika-i-pritvorenika-u-zavodima-za-izvrsenje-krivicnih-sankcija-"
              "pritvora-i-drugih-mjera-bosne-i-hercegovine")

ARCHIVE = "https://web.archive.org/web/"
ARTICLE = re.compile(r"Član (\d+)\.?$")
PART = re.compile(r"[IVX]+ - [A-ZČĆŽŠĐ]|[A-ZČĆŽŠĐ ]+$")
ITEM = re.compile(r"[a-z]\)|[a-z]\. |•")
NUMBERED = re.compile(r"\d\. ")
YU_FONT = {"62/10"}   # the issue's PDF draws its letters on ASCII code points (Latin YU font, yu_fonts.py)
END = re.compile(r"V\.?M\.? broj \d")

COPY = ("Text: the Ministry of Justice's PDF (text layer) as kept by the Wayback Machine; mpr.gov.ba does not answer from the runner. It is a retyped copy, "
        "not the gazette page: the act lists give the number and date, sluzbenilist.ba has no free text of {}. Its text layer was read twice, with "
        "pdf_text.py and with pypdf's own extraction, and the letters agree.")
CHECKED = ("Amendments: the act lists of Službeni glasnik BiH 2005–2026 (gazette_toc.py --gazette bih, read 2026-12-29) show {}. Issues whose page lists no "
           "act are named in corpus/sources/state--criminal-law.md (MH-2907).")

ACTS = {
    COSTS: {
        "title": "Odluka o naknadi troškova krivičnog postupka prema Zakonu o krivičnom postupku Bosne i Hercegovine",
        "issue": "44/05", "articles": 38,
        "copy": "20180712211949id_/http://www.mpr.gov.ba:80/biblioteka/podzakonski_akti/44_05_BJ_Odluka%20o%20troskovima%20ZKP.pdf",
        "amending": {"62/10": "gLPQQDWTYig=", "80/12": "WWOv2A6MsQA=", "90/24": "ohz4nh78h77ohz4nh78h77QDQtoXZohz4nh78h77g="},
        # Lines the PDF breaks inside a sentence or title, and letters of the old YU font left in capitals (']' is 'Ć').
        "joins": ["VI - TROŠKOVI TEHNIČKOG PREGLEDA", "Kad oštećenom, odnosno njegovom zakonskom zastupniku"],
        "fixes": [("OP]E ODREDBE", "OPĆE ODREDBE"), ("OŠTE]ENOG", "OŠTEĆENOG")],
        "continues": ["Organ koji vodi krivični postupak dužan je da sve troškove"],
        "titles": ["Sastavljanje podnesaka", "Učešće branioca u prethodnom postupku (istrazi)", "Odbrana optuženog na glavnom pretresu",
                   "Pritvorski predmeti", "Učešće branioca u pregovorima o krivnji i u zaključivanju sporazuma o priznavanju krivnje",
                   "Izjašnjenje o krivnji", "Pravni lijekovi", "Zastupanje više osoba", "Naknada troškova", "Način određivanja vrijednosti boda"],
        "sections": {"Isplata troškova": range(24, 27)},
    },
    DNA: {
        "title": "Pravilnik o načinu prikupljanja i uzimanja uzoraka biološkog materijala za potrebe analize dezoksiribonukleinske kiseline u krivičnom postupku",
        "issue": "35/07", "articles": 13,
        "copy": "20080908062436id_/http://www.mpr.gov.ba:80/userfiles/file/Biblioteka/akti/bh/Pravilnik%20DNK%20-%2035-07.pdf",
        "joins": ["(6) Kartica s ličnim podacima"],
    },
    COMPLAINTS: {
        "title": "Pravilnik o upućivanju molbi, žalbi i drugih podnesaka zatvorenika i pritvorenika u zavodima za izvršenje krivičnih sankcija, pritvora i "
                 "drugih mjera Bosne i Hercegovine",
        "issue": "42/05", "articles": 21,
        "copy": "20081119033234id_/http://www.mpr.gov.ba/userfiles/file/Biblioteka/akti/bh/Pravilnik%20o%20upucivanju%20molbi,%20zalbi%2042-05.pdf",
        "joins": ["Ovlašteni zavodski službenik"],
    },
}
TEXTS = json.loads((HERE / "state_criminal_bylaws_notes.json").read_text(encoding="utf8"))


def split(lines: list[str], spec: dict) -> list[dict]:
    """The articles, one entry per printed paragraph; items ('a)', 'a. ', '•', and '1. ' after a colon) stay with their paragraph."""
    first = next(i for i, line in enumerate(lines) if ARTICLE.match(line))
    first -= "ODREDBE" in lines[first - 1]
    joined: list[str] = []
    for i, line in enumerate(lines[first:], first):
        if i > first and any(lines[i - 1].startswith(start) for start in spec["joins"]):
            joined[-1] += " " + line
        else:
            joined.append(line)
    articles: list[dict] = []
    part, heading, listing = "", "", False
    for line in joined:
        m = ARTICLE.match(line)
        if m:
            entry = {"article": f"čl. {m[1]}"}
            section = next((t for t, span in spec.get("sections", {}).items() if int(m[1]) in span), "")
            entry.update({k: v for k, v in (("part", part), ("section", section), ("heading", heading)) if v})
            articles.append({**entry, "paragraphs": []})
            heading, listing = "", False
        elif PART.match(line):
            part = line
        elif line in spec.get("titles", []):
            heading = line
        elif line in spec.get("sections", {}):
            continue
        elif not articles[-1]["paragraphs"] and re.match(r"\( ?[A-ZČĆŽŠĐ][^)]*\)$", line):
            articles[-1]["heading"] = line
        else:
            paragraphs = articles[-1]["paragraphs"]
            listing = listing and bool(NUMBERED.match(line))
            if paragraphs and (listing or ITEM.match(line) or any(line.startswith(s) for s in spec.get("continues", []))):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs.append(line)
                listing = line.endswith(":") and not NUMBERED.match(line)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, spec["articles"] + 1)]:
        raise SystemExit(f"unexpected articles: {[a['article'] for a in articles]}")
    return articles


def base(folder: Path, slug: str, offline: bool) -> list[str]:
    spec = ACTS[slug]
    data = rules.raw(folder, spec["issue"].replace("/", "-") + ".pdf", ARCHIVE + spec["copy"], offline)
    if hashlib.sha256(data).hexdigest() != TEXTS[slug]["sha256"]:
        raise SystemExit(f"{spec['issue']}: not the PDF that was read (the Wayback Machine sends an HTML page while it is offline)")
    lines = pdf_text.pdf_lines(data, protect=ARTICLE)
    text = "\n".join(next((lines[:i] for i, line in enumerate(lines) if END.match(line)), lines)).replace("\uf0b7", "•")
    for old, new in spec.get("fixes", []):
        if text.count(old) != 1:
            raise SystemExit(f"{spec['issue']}: {old!r} is not there once")
        text = text.replace(old, new)
    return text.split("\n")


def amendment(folder: Path, akt: str, issue: str, offline: bool) -> str:
    """The amending act's text, squeezed, each line of its page found in the PDF of the issue."""
    stem = issue.replace("/", "-")
    lines = fetch_act.lines_of(rules.raw(folder, f"akt-{stem}.html", rules.AKT + akt, offline), "akt.html", "text/html")
    start = next(i for i, line in enumerate(lines) if line.startswith("Na osnovu"))
    lines = lines[start:next(i for i, line in enumerate(lines) if i > start and END.match(line))]
    pdf = rules.printed(rules.raw(folder, f"{stem}.pdf", rules.issue_url(issue), offline))
    if issue in YU_FONT:
        pdf = rules.squeeze(yu_font.decode(pdf))
    missing = [line for line in lines if rules.squeeze(line) not in pdf]
    if missing:
        raise SystemExit(f"{issue}: not in the issue's PDF: {missing}")
    return rules.squeeze(" ".join(lines))


def build(slug: str, offline: bool) -> None:
    spec, text, log = ACTS[slug], TEXTS[slug], []
    folder = fetch_act.ROOT / "corpus" / "state" / slug
    articles = split(base(folder, slug, offline), spec)
    amending = spec.get("amending", {})
    if amending:
        edits = json.loads((HERE / "amendments" / f"state-{slug}.json").read_text(encoding="utf8"))
        rules.check_edits(edits, {issue: amendment(folder, akt, issue, offline) for issue, akt in amending.items()})
        log = amend.apply(articles, edits)
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw",
        "gazette": "Službeni glasnik BiH " + ", ".join([spec["issue"], *amending]),
        "source_urls": [ARCHIVE + spec["copy"]] + [u for issue, akt in amending.items() for u in (rules.AKT + akt, rules.issue_url(issue))],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at") else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": spec["issue"], "date": text["date"],
                      "source": f"act list of Službeni glasnik BiH {spec['issue']} on sluzbenilist.ba (gazette_toc.py, MH-2907)"},
        "notes": [*text["notes"], COPY.format(spec["issue"]), CHECKED.format(text["amendments"])]
        + ([f"Amendments applied (edits in scripts/corpus/amendments/state-{slug}.json): " + "; ".join(log) + "."] if log else []),
    }
    if text.get("by_position"):
        meta["paragraphs_by_position"] = True
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as out:
        for entry in articles:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    print(f"corpus/state/{slug}: {len(articles)} articles, {len(log)} edits")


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
