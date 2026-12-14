#!/usr/bin/env python3
"""Ingests the High Representative's decisions amending the FBiH Constitution after the House of Representatives'
consolidated text (Amendments I–CIX, to Službene novine FBiH 88/08) (roadmap phase 3, MH-59).

  python3 scripts/corpus/fbih_constitution_amendments.py [--offline] [--only SLUG]

Each decision is its own act in corpus/fbih/<slug>/, taken from the Bosnian page of the decision on ohr.int (the
issuing authority's official site; the decisions are signed in English, and the Bosnian, Croatian and Serbian texts
published in the gazette are translations). Entries:

  "preambula"     the recitals ("Koristeći se ovlaštenjima …" up to "… donosi sljedeću odluku:"), one per paragraph
  "odluka"        the decision's operative text where it has no numbered articles (06/22)
  "čl. 1" …       the decision's numbered articles
  "Amandmani"     the heading and enacting sentence printed above the amendments ("Ustav … mijenja se i glasi:")
  "Amandman CX"   one entry per amendment: the amending instruction and the quoted new text, one line per paragraph

The place, date and signature lines are left out (recorded in the notes). Nothing is applied to the consolidated text
of the Constitution: corpus/fbih/ustav-federacije-bosne-i-hercegovine/meta.json lists, per amendment, the article it
replaces, adds or deletes. --offline re-splits the pages already downloaded to corpus/fbih/<slug>/raw/.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

from fetch_act import check_sequence, count_articles, download, html_lines  # noqa: E402

OHR = "https://www.ohr.int/"
END = "Saopćenja za javnost"   # first line of the site's footer navigation

ACTS = [
    {
        "url": OHR + "decision-enacting-amendments-to-the-constitution-of-the-federation-of-bosnia-and-herzegovina-4/",
        "slug": "odluka-kojom-se-donose-amandmani-na-ustav-federacije-bosne-i-hercegovine",
        "title": "Odluka kojom se donose amandmani na Ustav Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 79/22 (5. 10. 2022), ispravka 80/22 (7. 10. 2022)",
        "amendments": ("CX", "CXXX"),
        "notes": [
            "High Representative's Decision No. 06/22 of 2 October 2022 (Christian Schmidt), with Amendments CX–CXXX "
            "attached as its integral part. In force on publication ('stupaju na snagu odmah'), published in Službene "
            "novine FBiH 79/22 of 5 October 2022. Text: the Bosnian page of the decision on ohr.int (dated 02.10.2022); "
            "the English original is the OHR Legal Department's PDF "
            "https://www.ohr.int/ohr-dept/legal/laws-of-bih/pdf/2022/2022_HR_79-22.pdf.",
            "Correction (Službene novine FBiH 80/22, 7 October 2022; English text: OHR Legal Department, "
            "https://www.ohr.int/ohr-dept/legal/laws-of-bih/pdf/2022/2022_HR_80-22.pdf): the only change is the "
            "numeral of Amendment CXXIX, printed in the three local-language versions of 79/22 as 'CXXVIX'. The "
            "ohr.int page already reads 'Amandman CXXIX', so this text is the corrected one.",
            "The enacting sentence lists the Constitution's gazettes as '1/94, 1/94, 13/97, 13/97, 16/02, 22/02, "
            "52/02, 52/02, 63/03, 9/04, 20/04, 33/04, 71/05, 72/05, 32/07 i 88/08'; 32/07 (the HR's correction of "
            "čl. VI.C st. 7, Amendment CI) is ingested as "
            "fbih/odluka-kojom-se-ispravlja-prijevod-zvanicne-odluke-visokog-predstavnika-kojom-se-proglasavaju-"
            "izmjene-i-dopune-ustava-federacije-bosne-i-hercegovine.",
            "Quirks kept as published on ohr.int: quotation marks in Amendment CXX open before st. (1) and also close "
            "after st. (1) and st. (3), although the English original quotes st. (1)–(14) as one text; Amendment CXXIV "
            "has no closing quotation mark, and its two lists of offices (dash items '−' in the English original) "
            "have no dash (the items are joined to st. (1) and st. (4), one per line); Amendment CXXIX reads 'dodaje novi član' (without 'se') and "
            "'Općih izbora. 2022. godine'; Amendment CXXX opens the quotation twice ('“Član 11h.' and '“(1)'). A line "
            "holding only an opening quotation mark is joined to the next line ('“Član 11g.').",
            "Not checked against the gazette pages of 79/22 and 80/22 (sluzbenilist.ba: subscription). Compared with "
            "the English original amendment by amendment for structure (which article, which paragraphs), not word "
            "for word.",
        ],
    },
    {
        "url": OHR + "odluka-kojom-se-deblokira-imenovanje-vlade-federacije-bosne-i-hercegovine/",
        "slug": "odluka-kojom-se-deblokira-imenovanje-vlade-federacije-bosne-i-hercegovine",
        "title": "Odluka kojom se deblokira imenovanje Vlade Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 31/23 (28. 4. 2023)",
        "amendments": ("CXXXI", "CXXXI"),
        "notes": [
            "High Representative's Decision No. 09/23 of 27 April 2023 (Christian Schmidt), in force on publication "
            "(čl. 4), published in Službene novine FBiH 31/23 of 28 April 2023 (act lists of sluzbenilist.ba, MH-141). "
            "Text: the Bosnian page of the decision on ohr.int (dated 27.04.2023).",
            "čl. 1 and 2 deem the Government proposed on 30 March 2023 appointed and order its confirmation; they "
            "were spent in April 2023. Amendment CXXXI (attached) replaces čl. IV.B.5 st. (1) and (2) of the "
            "Constitution and adds st. (3)–(7); former st. (3) becomes st. (8). By čl. 3 st. (2) it enters into force "
            "on 1 May 2024 unless the FBiH Parliament decides otherwise before that date by amending the "
            "Constitution (čl. 3 st. (1)), or earlier on the dissolution of the Parliament or a House (čl. 3 st. (3)). "
            "The act lists of Službene novine FBiH show no constitutional amendment by the Parliament from 31/23 to "
            "the end of 2026 (MAINTENANCE.md, round 3), and the OHR lists no later decision on the FBiH Constitution: "
            "read CXXXI as in force since 1 May 2024. No official notice of its entry into force was found.",
            "Quirks kept as published on ohr.int: 'mijenjaju se glase' (for 'mijenjaju se i glase') in the "
            "instruction of Amendment CXXXI; the new paragraphs are not in quotation marks; 'potpredsjednikȃ' (a with "
            "inverted breve, U+0203) in st. (6).",
            "Not checked against the gazette page of 31/23 (sluzbenilist.ba: subscription).",
        ],
    },
    {
        "url": OHR + "odluka-kojom-se-ispravlja-prijevod-zvanicne-odluke-visokog-predstavnika-kojom-se-proglasavaju-"
                     "izmjene-i-dopune-ustava-federacije-bosne-i-hercegovine/",
        "slug": "odluka-kojom-se-ispravlja-prijevod-zvanicne-odluke-visokog-predstavnika-kojom-se-proglasavaju-"
                "izmjene-i-dopune-ustava-federacije-bosne-i-hercegovine",
        "title": "Odluka kojom se ispravlja prijevod zvanične Odluke visokog predstavnika kojom se proglašavaju izmjene "
                 "i dopune Ustava Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 32/07 (16. 5. 2007)",
        "amendments": None,
        "notes": [
            "High Representative's Decision No. 44/07 of 9 May 2007 (Christian Schwarz-Schilling), in force without "
            "delay (čl. 4), published in Službene novine FBiH 32/07 of 16 May 2007 (act list of the issue on "
            "sluzbenilist.ba, gazette_toc.py --from 2007 --to 2007 --match USTAV, checked 2026-12-14). Text: the "
            "Bosnian page of the decision on ohr.int (dated 09.05.2007).",
            "čl. 1 replaces the first sentence of čl. VI.C st. 7 of the Constitution (Organizacija Mostara, added by "
            "Amendment CI, Službene novine FBiH 9/04), correcting the translation to the English original: 'Svaki "
            "građanin Bosne i Hercegovine koji ispunjava uslove za glasanje u Gradu Mostaru može biti izabran za "
            "gradonačelnika Grada Mostara' becomes 'Samo vijećnici izabrani u Gradsko vijeće mogu biti birani za "
            "gradonačelnika Grada Mostara', deemed in force since 15 March 2004 (čl. 2). The House of Representatives' "
            "consolidated text (fbih/ustav-federacije-bosne-i-hercegovine) still prints the uncorrected sentence.",
            "Not checked against the gazette page of 32/07 (sluzbenilist.ba: subscription).",
        ],
    },
]

AMENDMENT = re.compile(r"Amandman ([CXLVI]+)$")
ARTICLE = re.compile(r"Član (\d+[a-z]?)\.$")


def roman(text: str) -> int:
    values = {"I": 1, "V": 5, "X": 10, "L": 50, "C": 100}
    total = 0
    for i, c in enumerate(text):
        v = values[c]
        total += -v if i + 1 < len(text) and values[text[i + 1]] > v else v
    return total


def join_lone_quotes(lines: list[str]) -> list[str]:
    """A line holding only an opening quotation mark belongs to the next line ('“' + 'Član 11g.')."""
    out: list[str] = []
    pending = ""
    for line in lines:
        if line.strip() in ("“", "\""):
            pending += line.strip()
            continue
        out.append(pending + line)
        pending = ""
    if pending:
        out.append(pending)
    return out


def join_list_items(paragraphs: list[str]) -> list[str]:
    """List items ('Premijer/predsjednik Vlade;') join the paragraph that introduces them, one per line, as
    corpus/README.md asks: a line that follows a line ending in ':' or ';' and opens neither a paragraph '(1)' nor a
    quotation. Amending instructions ('… mijenja se i glasi:') are always followed by a quotation or '(1)'."""
    out: list[str] = []
    for line in paragraphs:
        if out and out[-1].endswith((":", ";")) and not line.startswith(("(", "“", "\"")):
            out[-1] += "\n" + line
        else:
            out.append(line)
    return out


def split_decision(lines: list[str], title: str) -> list[dict]:
    """Splits the text of an OHR decision page (html_lines) into entries; see the module docstring."""
    try:
        start = lines.index(title)
    except ValueError:
        raise SystemExit(f"title line {title!r} not found")
    end = lines.index(END, start)
    body = lines[start + 1:end]
    if body and re.match(r"(?i)br\. ?\d+/\d+$|\d+/\d+$", body[0]):
        body = body[1:]                      # the decision number printed under the title ("Br. 06/22", "44/07")
    heading = next(i for i, line in enumerate(body) if line in ("ODLUKA", "ODLUKU"))
    entries = [{"article": "preambula", "paragraphs": body[:heading]}]
    if body[heading + 1].lower() != title.lower()[len("Odluka "):]:    # "kojom se …", repeating the title
        raise SystemExit(f"unexpected line after {body[heading]!r}: {body[heading + 1]!r}")
    signed = next(i for i, line in enumerate(body) if i > heading and line.startswith("Sarajevo,"))
    operative = body[heading + 2:signed]
    if any(ARTICLE.match(line) for line in operative):
        current = None
        for line in operative:
            m = ARTICLE.match(line)
            if m:
                current = {"article": f"čl. {m.group(1)}", "paragraphs": []}
                entries.append(current)
            elif current is None:
                raise SystemExit(f"text before the first article: {line!r}")
            else:
                current["paragraphs"].append(line)
    else:
        entries.append({"article": "odluka", "paragraphs": operative})
    rest = body[signed + 1:]
    first = next((i for i, line in enumerate(rest) if line.startswith("AMANDMAN")), None)
    if first is None:
        return entries
    titles = []
    i = first
    while rest[i].isupper():
        titles.append(rest[i])
        i += 1
    amendment = next(j for j in range(i, len(rest)) if AMENDMENT.match(rest[j]))
    entries.append({"article": "Amandmani", "heading": " ".join(titles), "paragraphs": rest[i:amendment]})
    current = None
    for line in join_lone_quotes(rest[amendment:]):
        m = AMENDMENT.match(line)
        if m:
            current = {"article": f"Amandman {m.group(1)}", "paragraphs": []}
            entries.append(current)
        else:
            current["paragraphs"].append(line)
    for entry in entries:
        if entry["article"].startswith("Amandman "):
            entry["paragraphs"] = join_list_items(entry["paragraphs"])
    return entries


def check_amendments(entries: list[dict], first: str, last: str) -> list[str]:
    found = [e["article"].split()[1] for e in entries if e["article"].startswith("Amandman ")]
    expected = [n for n in range(roman(first), roman(last) + 1)]
    problems = []
    if [roman(f) for f in found] != expected:
        problems.append(f"amendments {found} are not {first}…{last} in order")
    problems += [f"{e['article']} has no text" for e in entries if not e["paragraphs"]]
    return problems


def ingest(act: dict, offline: bool) -> None:
    folder = ROOT / "corpus" / "fbih" / act["slug"]
    raw_file = folder / "raw" / "ohr.html"
    if offline:
        raw = raw_file.read_bytes()
    else:
        raw = download(act["url"])[0]
    entries = split_decision(html_lines(raw), act["title"])
    problems = check_sequence(entries)
    if act["amendments"]:
        problems += check_amendments(entries, *act["amendments"])
    if problems:
        raise SystemExit(f"{act['slug']}: " + "; ".join(problems))
    raw_file.parent.mkdir(parents=True, exist_ok=True)
    if not offline:
        raw_file.write_bytes(raw)
    meta = {
        "title": act["title"],
        "jurisdiction": "fbih",
        "rank": "constitution",
        "gazette": act["gazette"],
        "source_urls": [act["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(entries),
        "notes": act["notes"],
    }
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for entry in entries:
            out.write(json.dumps(entry, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles, {len(entries)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="re-split the pages already in raw/")
    parser.add_argument("--only", help="ingest only the act with this slug")
    args = parser.parse_args()
    acts = [a for a in ACTS if args.only in (None, a["slug"])]
    if not acts:
        raise SystemExit(f"no act with slug {args.only!r}")
    for act in acts:
        ingest(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
