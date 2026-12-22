#!/usr/bin/env python3
"""Ingests the Ministry of Civil Affairs' instructions under the state research framework law (43/09; MH-886).

  python3 scripts/corpus/state_research_instructions.py [--offline] [--only SLUG]

Four instructions (uputstva) of the Minister of Civil Affairs of BiH under the Okvirni zakon o osnovama
naučnoistraživačke djelatnosti … (Službeni glasnik BiH 43/09) čl. 12 st. 1 and čl. 13 st. 3, from the free act pages of
sluzbenilist.ba, compared with the free whole-issue PDFs (47/12, 17/15, 10/18):

  - 47/12, classification of scientific fields: 5 articles and the OECD document that čl. 2 st. 2 makes part of the act
    (the entry "Aneks 1", its last table, "ANEX 2", transcribed from the page's image);
  - 47/12, minimum conditions for election to scientific titles: 12 articles; the tables of čl. 7 and čl. 9 st. 1 are
    images on the page and in the print and are transcribed (scripts/corpus/transcribed/state-research-*.txt);
  - 17/15, minimum conditions for research activity: 7 articles;
  - 10/18, the research information system: 8 articles.

A table's rows are lines of the paragraph (or list item) it stands under, cells joined by " | ", an empty cell "—", a
cell printed over several rows repeated or set as a line of its own (each act's notes say which). Subscripts are written
on the line ("R41"). Every line of the act between "Član 1." and the signature is checked to be in articles.jsonl.
--offline re-splits the originals in raw/.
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

ROOT = HERE.parent.parent
AKT = "https://www.sluzbenilist.ba/page/akt/"
PDF = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={n}&NivoIzdavanja_FK=1&GodinaIzdanja={y}"
LAW = ("the Okvirni zakon o osnovama naučnoistraživačke djelatnosti i koordinaciji unutrašnje i međunarodne "
       "naučnoistraživačke saradnje Bosne i Hercegovine (43/09; corpus/state/okvirni-zakon-o-osnovama-"
       "znanstvenoistrazivacke-djelatnosti-…, Croatian edition)")
CHECK = ("Amendments: the act lists of Službeni glasnik BiH 2008–2026 (gazette_toc.py --gazette bih, patterns "
         "'NAU.NOISTRA', 'ISTRA.IVA.K', 'NAUCN'; 1,902 issues, MH-730, 2026-12-21) list the four instructions and no act "
         "amending or repealing any of them; issues whose page lists no act and whose PDF was not conclusive are not covered.")
PAGE = ("Source: the act page {url} (free HTML), which says 'Ovaj akt nije unešen na bosanskom jeziku' but carries the "
        "Bosnian edition. Compared, whitespace removed, with the Bosnian edition in the free whole-issue PDF ({pdf}): ")

ACTS = {
    "uputstvo-o-metodoloskom-okviru-i-principima-za-izradu-pravilnika-o-klasifikaciji-naucnih-oblasti-polja-i-grana": {
        "title": "Uputstvo o metodološkom okviru i principima za izradu pravilnika o klasifikaciji naučnih oblasti, polja i grana",
        "issue": ("47", "2012"), "date": "2012-06-18", "akt": "zLkRrro8820=", "articles": 5,
        "end": "UPRAVA ZA ZNANOST, TEHNOLOGIJU I INDUSTRIJU",
        "fixes": [],
        "notes": [
            "Issued by the Minister of Civil Affairs of BiH on the proposal of the Council for Science of BiH under čl. 12 "
            "st. (1) of " + LAW + "; signed 8. 6. 2012 (Broj 10-33-16-1293/12). In force on the day after publication "
            "(čl. 5), 19. 6. 2012. (MH-886)",
            PAGE + "the articles are identical. The page prints the signature after the annex; the print has it after čl. 5.",
            "'Aneks 1': the OECD document 'Revidirana klasifikacija oblasti nauke i tehnologije' that čl. 2 st. 2 makes part "
            "of the instruction, printed after the articles in Croatian in the Bosnian edition too. The whole document is one "
            "entry, one paragraph per printed line (list lines joined to the line above); its own 'ANEX 1' (the classification: "
            "fields, disciplines, branches) and 'ANEX 2' (a comparison table) are inside it. The table of 'ANEX 2' is an image "
            "on the page, transcribed by hand (scripts/corpus/transcribed/state-research-classification-47-12.txt), the lines "
            "of a cell joined by '; '. The image cuts off a line below 4.4 in the last column, and 3.5 ends 'Ostale medicinske'; "
            "both are left as they can be read.",
            "Only parts of 'Aneks 1' could be compared with the print (the text layer of two of its pages is out of order). "
            "Differences found there: the print has 'primjenjena matematika' where the page has 'primijenjena matematika'; the page "
            "lacks the list dash before 'Šest osnovnih polja' and before 'Izražena briga'; the page runs 'Kemijsko inženjerstvo' "
            "into the line below it (split here, as printed); the footnote mark '1 @@*' of the page is written '1', and the "
            "footnote follows the table as the last paragraph.",
            "Kept as published: 'klasiflkacijskim' (čl. 1); in the annex '(informatika?)', '(prijevod?)', 'MST1', 'DST1', the "
            "numbers 5.3 and 5.7 printed twice in 'ANEX 2', and unnumbered disciplines in fields 1 to 3.",
        ],
    },
    "uputstvo-o-metodoloskom-okviru-i-principima-za-izradu-pravilnika-o-minimalnim-uvjetima-za-izbor-u-naucna-zvanja": {
        "title": "Uputstvo o metodološkom okviru i principima za izradu pravilnika o minimalnim uvjetima za izbor u naučna zvanja",
        "issue": ("47", "2012"), "date": "2012-06-18", "akt": "jibHK9Cf85c=", "articles": 12,
        "end": "Broj 10-33-16-1294/12",
        "fixes": [
            ("čl. 9", 1, "R @@%4 @@%1-R @@%4 @@%5, R @@%5 @@%1 @@% i ili R @@%5 @@%2", "R41-R45, R51 i ili R52"),
            ("čl. 9", 1, "R @@%4 @@%1-R @@%4 @@%5, R @@%5 @@%1 ili R @@%5 @@%2", "R41-R45, R51 ili R52"),
            ("čl. 9", 1, "R @@%1 @@%5, R1 @@%6, R @@%4 @@%6 i R @@%4 @@%7", "R15, R16, R46 i R47"),
            ("čl. 9", 1, "R @@%1 @@%0 i R @@%4 @@%0", "R10 i R40"),
            ("čl. 9", 2, "\nb) četiri", "\n(b) četiri"),
            ("čl. 9", 2, "\nc) pet", "\n(c) pet"),
            ("čl. 9", 2, "\nd) šest", "\n(d) šest"),
        ],
        "notes": [
            "Issued by the Minister of Civil Affairs of BiH on the proposal of the Council for Science of BiH under čl. 12 "
            "st. (1) of " + LAW + "; signed 8. 6. 2012 (Broj 10-33-16-1294/12). In force on the day after publication "
            "(čl. 12), 19. 6. 2012. (MH-886)",
            PAGE + "identical up to čl. 7; from čl. 8 on the PDF's text layer is out of order, so page 26 was rendered and read "
            "against the page. From the print: the subscripts of čl. 9 st. 1, which the page garbles ('R @@%4 @@%1-R @@%4 @@%5' = "
            "R41-R45), and the item labels '(b)', '(c)', '(d)' of čl. 9 st. 2 (page 'b)', 'c)', 'd)').",
            "Tables: the coefficients of čl. 7 and the minimum points of čl. 9 st. 1 tač. a, b, c are images on the page and in the "
            "print. They were transcribed by hand from the page's images (scripts/corpus/transcribed/state-research-titles-47-12.txt) "
            "and reread against the rendered pages 23 to 26 of the print. A row is a line of the paragraph or item it stands under, "
            "cells joined by ' | ', an empty cell '—', subscripts on the line ('R11'). Čl. 7: a group of works is a line of two cells "
            "(group | mark), then one line per kind (kind | R | value for group (1) | (2) | (3) of čl. 5). Čl. 9: the title printed "
            "beside its three rows is repeated in each row; the second cell is the number of the printed 'donja tabela' (1 or 2), "
            "'—' for the total. Not transcribed as marks of their own: the italics of R36 and the divisions of the tables at page ends.",
            "Kept as published: 'daje publiciran' (čl. 9 st. 1 tač. a, for 'da je'), 'R51 i ili R52', 'kvantitativih' (čl. 6), "
            "'disertscije' (R99), 'recenziranog i prihvaćeno' (R81), 'za datu vrstu rad' (čl. 9 st. 2 tač. d). No value is printed "
            "for R65 in groups (1) and (2) and for R91 to R93 in group (3).",
        ],
    },
    "uputstvo-o-metodoloskim-okvirima-i-principima-za-izradu-pravilnika-o-minimalnim-uvjetima-za-obavljanje-naucnoistrazivacke-djelatnosti-i-bavljenje-naucnoistrazivackim-radom": {
        "title": "Uputstvo o metodološkim okvirima i principima za izradu pravilnika o minimalnim uvjetima za obavljanje "
                 "naučnoistraživačke djelatnosti i bavljenje naučnoistraživačkim radom",
        "issue": ("17", "2015"), "date": "2015-03-02", "akt": "LGyWRo3X1tw=", "articles": 7,
        "end": "Broj 10-02-2-106/15",
        "fixes": [("čl. 2", 2, "Uz zahtijev", "Uz zahtjev")],
        "notes": [
            "Issued by the Minister of Civil Affairs of BiH on the proposal of the Council for Science of BiH under čl. 12 "
            "st. (1) of " + LAW + "; signed 22. 1. 2015 (Broj 10-02-2-106/15). In force on the day after publication "
            "(čl. 7), 3. 3. 2015. (MH-886)",
            PAGE + "one difference, čl. 2 st. 2 'zahtjev' (page 'zahtijev'; corrected from the print).",
            "Kept as published: 'organizcije' (čl. 4 tač. c); čl. 5 has one paragraph, numbered '(1)'.",
        ],
    },
    "uputstvo-o-osnovnim-elementima-sadrzaju-obliku-i-nacinu-rada-naucnoistrazivackog-informacionog-sistema-u-bosni-i-hercegovini": {
        "title": "Uputstvo o osnovnim elementima, sadržaju, obliku i načinu rada naučnoistraživačkog informacionog sistema u "
                 "Bosni i Hercegovini",
        "issue": ("10", "2018"), "date": "2018-02-09", "akt": "PaDxdHATDBI=", "articles": 8,
        "end": "Broj 10-33-9-2272/17",
        "fixes": [("čl. 3", 5, "uredjeni", "uređeni"), ("čl. 5", 1, "za međunarodne nastupe\n", "za međunarodne nastupe.\n")],
        "notes": [
            "Issued by the Minister of Civil Affairs of BiH on the recommendation of the Council for Science of BiH under čl. 13 "
            "st. (3) of " + LAW + "; signed 26. 1. 2018 (Broj 10-33-9-2272/17). In force on the day after publication "
            "(čl. 8), 10. 2. 2018. (MH-886)",
            PAGE + "two differences, both corrected from the print: čl. 3 st. 5 'uređeni' (page 'uredjeni') and the full stop "
            "after 'nastupe' (čl. 5 tač. f).",
            "Kept as published: 'elemnte' (čl. 1), 'projekatima' (čl. 2, 3), 'projekata.koji' (čl. 2 st. 4), 'Evroposke' and 'naučnim is "
            "stručnim' (čl. 5), 'u u pretraživaču' (čl. 6); čl. 5 tač. i says 'na tri obrasca' and lists five (IR-1, IR-2, IR-3, "
            "BIIR, INOV).",
        ],
    },
}


def transcribed(name: str) -> dict[str, str]:
    """{section: rows joined by newlines} of a file under transcribed/ with '=== <section>' markers."""
    out, key = {}, ""
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        if line.startswith("=== "):
            key = line[4:]
            out[key] = []
        elif line:
            out[key].append(line)
    return {k: "\n".join(v) for k, v in out.items()}


def squeeze(text: str) -> str:
    return re.sub(r"\s+", "", text)


def titles(articles: dict[str, dict]) -> None:
    """Puts back the lines the splitter takes for a section title (čl. 2 tač. b, c) and adds the tables."""
    for article in articles.values():
        article.pop("section", None)
    a = articles["čl. 2"]["paragraphs"]
    if a != ["Naučna zvanja za rad u naučnim ustanovama su:\na) Naučni saradnik"]:
        raise SystemExit(f"čl. 2: {a}")
    a[0] += "\nb) Viši naučni saradnik\nc) Naučni savjetnik"
    tables = transcribed("state-research-titles-47-12.txt")
    articles["čl. 7"]["paragraphs"][0] += "\n" + tables["čl. 7"]
    lines = articles["čl. 9"]["paragraphs"][0].split("\n")
    out = []
    for line in lines:
        out.append(line)
        if re.match(r"[abc]\) ", line):
            out.append(tables[f"čl. 9 {line[0]}"])
    articles["čl. 9"]["paragraphs"][0] = "\n".join(out)


def annex(lines: list[str]) -> dict:
    """'Aneks 1' of the classification instruction."""
    start = lines.index("UPRAVA ZA ZNANOST, TEHNOLOGIJU I INDUSTRIJU KOMITET ZA POLITIKU U ZNANOSTI I TEHNOLOGIJI")
    sign = lines.index("Broj 10-33-16-1293/12")
    note = next(line for line in lines[sign:] if line.startswith("1 Ovo uključenje"))
    out = []
    for line in lines[start:sign]:
        line = line.replace("vjerovatnoća 1 @@*;", "vjerovatnoća 1;")
        if line.startswith("Kemijsko inženjerstvoKemijsko"):
            out += ["Kemijsko inženjerstvo", "- " + line[len("Kemijsko inženjerstvo"):]]
        else:
            out.append(line)
    paragraphs = []
    for line in out:
        if line.startswith("- ") and paragraphs:
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    table = transcribed("state-research-classification-47-12.txt")["Anex 2"]
    paragraphs += ["ANEX 2\nPOREĐENJE REVIDIRANE KLASIFIKACIJE SA ONOM U FM 2002\n" + table, note]
    return {"article": "Aneks 1", "heading": "REVIDIRANO PODRUČJE ZNANOSTI I TEHNOLOGIJE (FOS) KLASIFIKACIJA PO "
                                            "FRASCATI-JEVOM PRIRUČNIKU", "paragraphs": paragraphs}


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    raw_file = folder / "raw" / "akt.html"
    url = AKT + spec["akt"]
    if not offline:
        raw_file.parent.mkdir(parents=True, exist_ok=True)
        raw_file.write_bytes(fetch_act.download(url)[0])
    lines = [line.replace("\x02", "")   # control characters the page puts around footnote marks and subscripts
             for line in fetch_act.lines_of(raw_file.read_bytes(), "akt.html", "text/html")]
    first = lines.index("Član 1.")
    last = next(i for i, line in enumerate(lines) if i > first and line.startswith(spec["end"]))
    articles = fetch_act.split_articles(lines[:last])   # čl. 5 of the classification act would swallow the annex
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, spec["articles"] + 1)]:
        raise SystemExit(f"{slug}: unexpected articles")
    by_id = {a["article"]: a for a in articles}
    if slug.endswith("izbor-u-naucna-zvanja"):
        titles(by_id)
    text = squeeze("".join(a.get("heading", "") + "".join(a["paragraphs"]) for a in articles))
    for line in lines[first:last]:
        if not re.fullmatch(r"Član \d+\.", line) and squeeze(line) not in text:
            raise SystemExit(f"{slug}: line lost by the splitter: {line!r}")
    for art, n, old, new in spec["fixes"]:
        paragraphs = by_id[art]["paragraphs"]
        if paragraphs[n - 1].count(old) != 1:
            raise SystemExit(f"{slug} {art} st. {n}: expected {old!r} once")
        paragraphs[n - 1] = paragraphs[n - 1].replace(old, new)
    if slug.endswith("polja-i-grana"):
        articles.append(annex(lines))
    if "@@" in json.dumps(articles):
        raise SystemExit(f"{slug}: page mark-up left in the text")
    issue, year = spec["issue"]
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    pdf = PDF.format(n=issue, y=year)
    gazette = f"{issue}/{year[2:]}"
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw", "gazette": f"Službeni glasnik BiH {gazette}",
        "source_urls": [url, pdf],
        "fetched_at": old["fetched_at"] if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": gazette, "date": spec["date"], "source": f"the masthead or running header of the issue's PDF ({pdf})"},
        "notes": [n.replace("{url}", url).replace("{pdf}", pdf) for n in spec["notes"]] + [CHECK],
    }
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
