#!/usr/bin/env python3
"""Ingests the FBiH rulebooks on jobs with increased risk and on injury reports (MH-1092).

  python3 scripts/corpus/fbih_increased_risk.py [hours|examinations|injuries …] [--offline]

- hours: 24/21, shortening of working time on jobs with increased risk;
- examinations: 9/23, assignment to such jobs and medical examinations, with 29/25 applied; Prilozi I–III are entries after the articles;
- injuries: 9/23, reports of injuries at work and occupational diseases.
Sources: PDFs of the gazette pages (Bosnian text, text layer) kept by the employers' association UPFBiH; the text of 29/25 is the one
the news portal Akta.ba printed, the same words as the gazette page (MH-1097). 29/25 is applied by amend.py from
scripts/corpus/amendments/fbih-<slug>.json, the text put in being looked up in the amending act. The forms (obrasci) are left out.
--offline reads the files in raw/. Python 3 standard library only.
"""
import argparse
import datetime as dt
import html
import json
import re
import sys
import urllib.parse
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fbih_register_bylaws import squeeze  # noqa: E402
from fbih_register_bylaws_2 import folder, lines_of, raw_file  # noqa: E402
from fbih_register_bylaws_3 import fixed, marked  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

UP = "https://helpdesk.upfbih.ba/assets/zakonska_regulativa/"
AKTA = ("https://www.akta.ba/legislativa/190237/prethodni-i-periodicni-ljekarski-pregledi-za-radnike-na-poslovima-sa-povecanim-rizikom")
# the gazette page of 29/25 (a scan without a text layer, read by eye in MH-1097; not read by this script)
SCAN = "https://api.fmrsp.gov.ba/files/d4940a49-8f22-4127-8997-1d61fe1c2193"
DATED = "the act list of Službene novine FBiH (sluzbenilist.ba)"
LAW = "Zakon o zaštiti na radu (79/20)"
SOURCE = ("Source: the gazette pages on the site of the employers' association UPFBiH (helpdesk.upfbih.ba, not an official site; a facsimile with "
          "a text layer), Bosnian text. ")
LISTS = ("Later amendments: {} in the act lists of Službene novine FBiH 2020–2026 (gazette_toc.py --gazette fbih, 2026-12-23); issues 2022/004 "
         "and 005 list no act and are not covered.")
SAFETY = "DIO PRVI – OSNOVNE ODREDBE"
FEBRUARY = {"issue": "9/23", "date": "2023-02-08", "source": DATED}

# start: the opening words of the preamble; end: the first words after the articles; fixes: hyphens and dashes the text layer loses
ACTS = {
    "hours": {
        "slug": "pravilnik-o-postupku-skracivanja-radnog-vremena-na-poslovima-sa-povecanim-rizikom",
        "name": "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom",
        "issues": "24/21", "published": {"issue": "24/21", "date": "2021-03-26", "source": DATED}, "articles": 25,
        "url": UP + "Pravilnik20o20postupku20skraC487ivanja20radnog20vremena20na20poslovima20sa20poveC487anim20rizikom.pdf",
        "start": "Na osnovu člana 72. stav (3)", "end": "\nBroj 03-02/3-2901/20",
        "parts": [SAFETY, "DIO DRUGI – UVJETI KOJE MORAJU ISPUNJAVATI OVLAŠTENE ORGANIZACIJE ZA IZRADU STRUČNOG NALAZA",
                  "DIO TREĆI – POSTUPAK IZDAVANJA I ODUZIMANJA DOZVOLE", "DIO ČETVRTI – POSTUPAK SKRAĆIVANJA RADNOG VREMENA",
                  "DIO PETI – PRIJELAZNE I ZAVRŠNE ODREDBE"],
        "fixes": [("penzijskoinvalidskog", "penzijsko-invalidskog"), ("\ngravimetrijsko-", "\n- gravimetrijsko-")],
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy under čl. 72 st. 3 of the {LAW}. It replaces the rulebook of "
                  "Službeni list SRBiH 2/91 on the same matter (čl. 24). (MH-1092)",
                  SOURCE + "Published 24/21 (26. 3. 2021), in force on the day after publication (čl. 25).",
                  LISTS.format("none"),
                  "Not ingested: the forms of the two registers (Obrasci 1–6).",
                  "Nine dashes of čl. 10 st. 1 a) and b) are soft hyphens in the text layer; they are written as dashes, each on its own line, like the others. "
                  "Printed as they are: 'okloniti' (čl. 19 i), 'cijelinu' (čl. 10 st. 2)."],
    },
    "examinations": {
        "slug": "pravilnik-o-rasporedjivanju-na-poslove-sa-povecanim-rizikom-i-ljekarskim-pregledima-radnika",
        "name": "Pravilnik o postupku raspoređivanja radnika na poslove sa povećanim rizikom i o postupku prethodnih i periodičnih ljekarskih "
                "pregleda radnika koji obavljaju poslove sa povećanim rizikom",
        "issues": "9/23, 29/25", "published": FEBRUARY, "articles": 17,
        "url": UP + "Pravilnik20o20postupku20rasporeC491ivanja20radnika20na20poslove20sa20poveC487anim20rizikom2092023.pdf",
        "start": "Na osnovu člana 60. stav (1)", "end": "\nBroj 03- 02/3- 3469/22",
        "parts": [SAFETY, "DIO DRUGI – UVJETI RADA I POSTUPAK RASPOREĐIVANJA RADNIKA NA POSLOVE SA POVEĆANIM RIZIKOM",
                  "DIO TREĆI – POSTUPAK PRETHODNIH I PERIODIČNIH LJEKARSKIH PREGLEDA RADNIKA KOJI OBAVLJAJU POSLOVE SA POVEĆANIM RIZIKOM",
                  "DIO ČETVRTI – PRIJELAZNE I ZAVRŠNE ODREDBE"],
        "fixes": [],
        "annex_end": "\nURED ZA REVIZIJU INSTITUCIJA U",
        "annexes": [("Prilog I", "PRILOG I – POPIS RIZIKA"),
                    ("Prilog II", "PRILOG II – OPĆI DIO PROGRAMA PRETHODNIH I PERIODIČNIH PREGLEDA RADNIKA KOJI OBAVLJAJU POSLOVE SA POVEĆANIM RIZIKOM"),
                    ("Prilog III", "PRILOG III – SPECIFIČNI DIO PROGRAMA PRETHODNIH I PERIODIČNIH PREGLEDA RADNIKA KOJI OBAVLJAJU POSLOVE SA "
                                   "POVEĆANIM RIZIKOM")],
        "annex_fixes": [("sportaobavezno", "sporta-obavezno", 2)],
        "amendment": {"issue": "29/25", "name": "29-25.html", "url": AKTA, "scan": SCAN},
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy with the Minister of Health under čl. 60 st. 1 and čl. 71 st. 3 of the "
                  f"{LAW}. It ends the application of the rulebook of Službeni list SRBiH 2/91 on jobs with special working conditions (čl. 16). "
                  "(MH-1092)",
                  SOURCE + "Published 9/23 (8. 2. 2023), in force on the day after publication (čl. 17).",
                  "29/25 (18. 4. 2025), which replaces čl. 11 st. 3, applied. The text is the one the news portal Akta.ba printed, in full; "
                  "MH-1097 read the gazette page (Federal Ministry of Labour's scan, corpus/sources/fbih.md) and found the same words. "
                  "Its own final article (in force on the day after publication) is not applied.",
                  LISTS.format("only 29/25"),
                  "Prilozi I–III (parts of the rulebook under čl. 11 st. 2) are entries after the articles: Prilog I one paragraph per risk, Prilog III "
                  "one paragraph per risk with its lists. Titles the page runs on with the text before them ('Prethodni pregled:', 'Rok za provjeru "
                  "zdravstvenog stanja') start a line. Not ingested: the forms (Obrasci 1–4).",
                  "Printed as they are: 'stava (5) ovog pravilnika' (čl. 7 st. 6, čl. 8 st. 6); čl. 10 st. 2 cites 'člana 10. stav (1)' for the general "
                  "and specific examination, which čl. 11 st. 1 sets; 'piroze' for 'pirolize' (Prilog III, 12), 'buldožderi' (53), 'Laboratoriski' (57)."],
    },
    "injuries": {
        "slug": "pravilnik-o-sadrzaju-i-nacinu-podnosenja-izvjestaja-o-povredi-na-radu-i-profesionalnom-oboljenju",
        "name": "Pravilnik o sadržaju i načinu podnošenja izvještaja o povredi na radu i profesionalnom oboljenju",
        "issues": "9/23", "published": FEBRUARY, "articles": 8,
        "url": UP + "Pravilnik20o20sadrC5BEaju20i20naC48Dinu20podnoC5A1enja20izvjeC5A1taja20o20povredi20na20radu20i20profesionalnom20oboljenju.pdf",
        "start": "Na osnovu člana 62. stav (2)", "end": "\nBroj 03-02/3-2743/22",
        "parts": [SAFETY, "DIO DRUGI – SADRŽAJ I NAČIN PODNOŠENJA IZVJEŠTAJA O POVREDI NA RADU I PROFESIONALNOM OBOLJENJU",
                  "DIO ČETVRTI – ZAVRŠNA ODREDBA"],
        "fixes": [],
        "notes": [f"Issued by the Federal Minister of Labour and Social Policy with the Minister of Health under čl. 62 st. 2 of the {LAW}. (MH-1092)",
                  SOURCE + "Published 9/23 (8. 2. 2023), in force on the day after publication (čl. 8).",
                  LISTS.format("none"), "Not ingested: the forms of the two reports (Obrasci 1 and 2).",
                  "The gazette numbers the last part 'DIO ČETVRTI' and prints no part three. Printed as it is: 'povređeni' (čl. 6 st. 3)."],
    },
}
ITEM = re.compile(r"(?:[a-z]\)|-) ")
RISK = re.compile(r"(\d+)\. Rizik: ")
LABELS = r"(?:Prethodni pregled:|Vanredni pregled:|Rok za provjeru|Provjera zdravstvenog|Kontraindikacija za rad:|Uslovi koje moraju|Specijalista medicine rada ili)"


def section(text: str, start: str, end: str) -> str:
    """The text from the only line that begins with `start` to the line `end`."""
    if ("\n" + text).count("\n" + start) != 1:
        raise SystemExit(f"{start!r}: not once in the file")
    text = text[("\n" + text).index("\n" + start):]
    return text[:text.index(end)].strip()


def dashes(raw: bytes) -> list[tuple[str, str]]:
    """The words around each list dash that čl. 10 of 24/21 draws as a soft hyphen: pdf_text leaves two spaces in its place
    (the ninth opens a line: 'fixes')."""
    found = re.findall(r"(\S+ \S+)  (\S+ \S+(?: \S+)?)", "\n".join(pdf_text.pdf_lines(raw)))
    if len(found) != 8:
        raise SystemExit(f"{len(found)} dashes, expected 8: {found}")
    return found


def titled(line: str) -> tuple[str, str]:
    """'(Title) Text' as title and text."""
    depth = 0
    for i, char in enumerate(line):
        depth += (char == "(") - (char == ")")
        if depth == 0:
            return line[:i + 1], line[i + 1:].strip()
    raise SystemExit(f"title not closed: {line[:80]}")


def split(text: str, act: dict) -> list[dict]:
    head, body = text.split("\n@part ", 1)
    preamble, title = head.split("\nPRAVILNIK\n", 1)
    if squeeze("PRAVILNIK " + title).lower() != squeeze(act["name"]).lower():
        raise SystemExit(f"title not as expected: {title}")
    articles = [{"article": "preambula", "paragraphs": [preamble.replace("\n", " ")]}]
    part = ""
    for line in filter(None, (piece.strip() for piece in ("@part " + body).split("\n"))):
        paragraphs = articles[-1]["paragraphs"]
        if line.startswith("@part "):
            part = line[6:]
        elif found := re.fullmatch(r"Član (\d+)\.", line):
            articles.append({"article": f"čl. {found[1]}", "part": part, "heading": "", "paragraphs": []})
        elif not articles[-1].get("heading"):
            articles[-1]["heading"], rest = titled(line)
            paragraphs += [rest] if rest else []
        elif re.match(r"\(\d+\) ", line) or not paragraphs:
            paragraphs.append(line)
        else:
            paragraphs[-1] += ("\n" if ITEM.match(line) else " ") + line
    return articles


def annexes(text: str, act: dict) -> list[dict]:
    """Prilozi I–III: one paragraph per numbered risk, its lists and labels on lines of their own."""
    text = marked(text[:text.index(act["annex_end"])], [("annex", title) for _, title in act["annexes"]])
    for old, new, count in act["annex_fixes"]:
        if text.count(old) != count:
            raise SystemExit(f"annex fix {old!r}: {text.count(old)} places")
        text = text.replace(old, new)
    text = re.sub(rf"(?<=\S) (?={LABELS})", "\n", text)
    entries = []
    for (name, title), body in zip(act["annexes"], text.split("\n@annex ")[1:], strict=True):
        lines = body.split("\n")
        paragraphs: list[str] = []
        for line in filter(None, map(str.strip, lines[1:])):
            if RISK.match(line) or not paragraphs:
                paragraphs.append(line)
            else:
                starts = ITEM.match(line) or re.match(LABELS + "|Periodični pregled:", line)
                paragraphs[-1] += ("\n" if starts else " ") + line
        numbers = [int(found[1]) for p in paragraphs if (found := RISK.match(p))]
        if numbers != ([] if name == "Prilog II" else list(range(1, 58))):
            raise SystemExit(f"{name}: risks {numbers}")
        entries.append({"article": name, "heading": title.split(" – ")[1], "paragraphs": paragraphs})
    return entries


def build(key: str, offline: bool) -> None:
    act = ACTS[key]
    slug, amendment = act["slug"], act.get("amendment")
    raw = raw_file(slug, act["issues"].split(",")[0].replace("/", "-") + ".pdf", act["url"], offline)
    page = "\n".join(lines_of(raw, "act.pdf"))
    text = fixed(section(page, act["start"], act["end"]), act["fixes"])
    for before, after in dashes(raw) if key == "hours" else []:
        text = fixed(text, [(f"{before} {after}", f"{before}\n- {after}")])
    articles = split(marked(text, [("part", title) for title in act["parts"]]), act)
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["articles"]:
        raise SystemExit(f"irregular sequence: {problems} ({count_articles(articles)})")
    log = []
    if amendment:
        source = raw_file(slug, amendment["name"], amendment["url"], offline).decode("utf8")
        amending = squeeze(html.unescape(re.sub(r"<[^>]+>", " ", source)))
        edits = json.loads((HERE / "amendments" / f"fbih-{slug}.json").read_text(encoding="utf8"))
        for edit in edits:
            if squeeze(edit["text"]) not in amending:
                raise SystemExit(f"{edit['by']}: text not in the amending act")
        log = amend.apply(articles, edits)
    if "annexes" in act:
        articles += annexes(page[page.index(act["end"]):], act)
    meta = {
        "title": act["name"], "jurisdiction": "fbih", "rank": "bylaw", "gazette": f"Službene novine Federacije BiH {act['issues']}",
        "published": act["published"],
        "source_urls": [urllib.parse.quote(u, safe=":/%") for u in [act["url"]] + ([amendment["url"], amendment["scan"]] if amendment else [])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": act["notes"] + ([f"Amendments applied (edits in scripts/corpus/amendments/fbih-{slug}.json): " + "; ".join(log) + "."]
                                 if log else []),
    }
    with (folder(slug) / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder(slug) / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/fbih/{slug}: {meta['articles']} articles, {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("acts", nargs="*", metavar="ACT", choices=[*ACTS, []], help="hours, examinations, injuries (default: all)")
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    args = parser.parse_args()
    for key in args.acts or ACTS:
        build(key, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
