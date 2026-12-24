#!/usr/bin/env python3
"""Builds Zakon o prostornom uređenju Kantona Sarajevo (MH-226): the 2017 gazette text with 1/18 applied.

  python3 scripts/corpus/ks_spatial.py [--offline] [--compare]

Kanton Sarajevo regulates spatial planning and construction (građenje) in this one law. No official
consolidated text was found, so this recipe:
  1. reads the gazette pages of Službene novine Kantona Sarajevo 24/17 posted by the competent cantonal
     ministry (mkipgo.ks.gov.ba); their text layer uses the old YU font (its single-letter codes, yu_font.SIMPLE) and sets
     justified lines with word gaps of only 0.15 em and more, so the layout step reads gaps over 0.08 em as
     spaces (pdf_text.SPACE_GAP is 0.2); list items "aa)" … "ggg)" start lines like "a)";
  2. drops the running headers and the issue's masthead, rejoins the lines the layout step broke at column
     and page ends, splits the act with fetch_act.split_articles and separates article titles that run over
     two lines from the text after them;
  3. applies the edits in scripts/corpus/amendments/canton-sarajevo-zakon-o-prostornom-uredjenju-kantona-sarajevo.json
     with amend.py: Zakon o izmjeni i dopunama 1/18, transcribed from its gazette pages (kuip.ks.gov.ba), whose
     text is drawn as vector outlines without a text layer (render_outlines.py renders them to read);
  4. writes corpus/canton-sarajevo/zakon-o-prostornom-uredjenju-kantona-sarajevo/{meta.json,articles.jsonl}.

--offline uses the originals already in the act's raw/ folder. --compare also splits the copy of 24/17 posted
by the cantonal inspection authority (kuip.ks.gov.ba, the whole issue) and reports whether its articles are
identical to the ministry's copy.
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, count_articles, split_articles  # noqa: E402
from yu_font import SIMPLE  # noqa: E402

TITLE = "Zakon o prostornom uređenju Kantona Sarajevo"
SLUG = "zakon-o-prostornom-uredjenju-kantona-sarajevo"
JURISDICTION = "canton-sarajevo"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
SOURCES = {
    "24/17": {"url": "https://mkipgo.ks.gov.ba/sites/mkipgo.ks.gov.ba/files/2022-05/broj24.pdf", "file": "broj24.pdf"},
    "24/17 kuip": {"url": "https://kuip.ks.gov.ba/sites/kuip.ks.gov.ba/files/2024-06/24-17_0.pdf", "file": "kuip_24-17_0.pdf"},
    "1/18": {"url": "https://kuip.ks.gov.ba/sites/kuip.ks.gov.ba/files/2024-06/1-18_1.pdf", "file": "kuip_1-18_1.pdf"},
}
SPACE_GAP = 0.08
# The YU font's single-letter code points. Unlike the RS gazette of 2002 (yu_font.decode), this issue spells
# nj, lj and dž with two letters and prints w, q and x as themselves ("web stranici"), so those stay.
YU = {c: t for c, t in SIMPLE.items() if c not in "wqx"}
YU_TABLE = str.maketrans(YU)
# Running headers of the issue's pages (in the PDF just below the top margin pdf_text.drop_running searches).
HEADER = re.compile(r"^(Broj 24 – Strana \d+ KANTONA SARAJEVO Četvrtak, 22\. juna 2017\."
                    r"|Četvrtak, 22\. juna 2017\. KANTONA SARAJEVO Broj 24 – Strana \d+)$")
MASTHEAD = ["Godina XXII – Broj 24", "Četvrtak, 22. juna 2017. godine", "SARAJEVO ISSN 1512-7052"]
SIGNATURE = "Broj 01-02-19541/17"
# Lines never joined to their neighbours: article headings and article titles on a line of their own.
PROTECT = re.compile(ARTICLE.pattern + r"|^\([^()]*\)$")
ITEM = re.compile(pdf_text.ITEM.pattern + r"|^[a-z]{2,3}\)\s")
LETTERED = re.compile(r"^[a-z]{1,3}\)\s")
# A line ending with a conjunction does not end a paragraph ("uvjete iz st. (1) i" / "(2) ovog člana.").
OPEN_END = re.compile(r"\s(i|ili|odnosno)$")
# Sentences that begin a line at the continuation indent of the paragraph or item before them (the gazette
# sets paragraphs with hanging indents): they go on that paragraph or item, not on a line of their own.
CONTINUED = ("Rekonstrukcijom građevine smatraju se i radovi",       # čl. 2 tačka rr)
             "Obavezno se organizuju javni skupovi sa raspravom",    # čl. 37 st. (10) tačka c)
             "Javna preduzeća, agencije i drugi subjekti")            # čl. 140 st. (1)


def fetch(key: str, offline: bool) -> bytes:
    source = SOURCES[key]
    path = FOLDER / "raw" / source["file"]
    if offline:
        return path.read_bytes()
    request = urllib.request.Request(source["url"], headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def gazette_lines(raw: bytes) -> tuple[list[str], dict[str, int]]:
    """Decoded paragraph lines of the gazette PDF (running headers dropped) and the YU code point counts."""
    pages = pdf_text.page_lines(raw, SPACE_GAP)
    counts: dict[str, int] = {}
    for _, _, lines in pages:
        for line in lines:
            for c in YU:
                counts[c] = counts.get(c, 0) + line.text.count(c)
            line.text = line.text.translate(YU_TABLE)
        lines[:] = [line for line in lines if not HEADER.match(line.text)]
    lines = pdf_text.paragraphs(pdf_text.drop_running(pages, PROTECT), PROTECT, ITEM)
    # The only superscripts in the act are the "2" of "m2" (7×), written on the line as in the act's other "m2".
    return [pdf_text.unmark(line) for line in lines], counts


# Compounds hyphenated at a line end, which the layout step joined as if the hyphen only split the word.
HYPHENS = [("čl. 2", "montažnodemontažne", "montažno-demontažne"),
           ("čl. 134", "kulturnohistorijskog", "kulturno-historijskog")]


def split_title(line: str) -> tuple[str, str] | None:
    """('(title)', 'text') when a line starts with an article title in brackets that ran over two lines."""
    if not line.startswith("(") or re.match(r"^\(\d+\)", line):
        return None
    depth = 0
    for i, c in enumerate(line):
        depth += {"(": 1, ")": -1}.get(c, 0)
        if depth == 0:
            rest = line[i + 1:].strip()
            return (line[:i + 1], rest) if rest[:1].isupper() else None
    return None


def base_articles(raw: bytes) -> tuple[list[dict], list[str]]:
    lines, counts = gazette_lines(raw)
    notes = []
    start = lines.index("ZAKON")
    end = next(i for i, line in enumerate(lines) if line.startswith(SIGNATURE))
    lines = lines[start:end]
    k = lines.index(MASTHEAD[0])
    if lines[k:k + 3] != MASTHEAD:
        raise SystemExit("masthead not where expected")
    del lines[k:k + 3]
    joined, merged = [], []
    for line in lines:
        broken = line[:1].islower() and not LETTERED.match(line)
        if merged and (broken or pdf_text.REFERENCE_END.search(merged[-1]) or OPEN_END.search(merged[-1])
                       or line.startswith(CONTINUED)):
            joined.append(f"{merged[-1][-25:]!r} / {line[:25]!r}")
            merged[-1] = pdf_text.join(merged[-1], line)
        else:
            merged.append(line)
    lines = merged
    out, titled = [], []
    for i, line in enumerate(lines):
        found = split_title(line) if i and ARTICLE.match(lines[i - 1]) else None
        if found:
            out.extend(found)
            titled.append(lines[i - 1].rstrip("."))
        else:
            out.append(line)
    articles = split_articles(out)
    for ident, old, new in HYPHENS:
        a = next(a for a in articles if a["article"] == ident)
        hits = [i for i, p in enumerate(a["paragraphs"]) if old in p]
        if len(hits) != 1:
            raise SystemExit(f"hyphen fix {old!r} in {ident}: found in {len(hits)} paragraphs")
        a["paragraphs"][hits[0]] = a["paragraphs"][hits[0]].replace(old, new)
    notes.append("Hyphens at line ends were taken as word division and removed, except in two compounds where the "
                 "layout step had removed them and they were restored: " + ", ".join(f"{i} {n!r}" for i, _, n in HYPHENS)
                 + " (the act writes 'kulturno-historijskog' with a hyphen 13 times inside lines).")
    codes = ", ".join(f"'{c}' {YU[c]} {n}×" for c, n in counts.items() if n)
    notes.append(
        "Base text (24/17) as extracted: the text layer uses the old YU font ('CC-TimesRoman' and '-Bold', a Latin face: "
        "i 274, l 274, f 328 per mille, the widths of Times, so the pages show Latin letters; Font check (MH-407, scripts/corpus/yu_fonts.py)); its single-letter code points were "
        f"replaced by the letters they draw (counts for the whole file: {codes}); 'w', 'q' and 'x' are letters in "
        "this issue ('web stranici', nj and lj are spelled with two letters) and stay; the layout step reads gaps between glyphs wider "
        f"than {SPACE_GAP} em as word spaces (the issue's justified columns set word gaps from 0.15 em, glyphs inside "
        "a word touch). The text is read from the line 'ZAKON' to the end of čl. 183; the enacting clause above it "
        f"and the signature ({SIGNATURE}, 24 May 2017, Chair of the Assembly Prof. Ana Babić) are left out, as are "
        "the running headers ('Broj 24 – Strana N KANTONA SARAJEVO Četvrtak, 22. juna 2017.') and the issue's "
        "masthead, which the PDF draws inside čl. 2 tačka g) ('Godina XXII – Broj 24', 'Četvrtak, 22. juna 2017. "
        "godine', 'SARAJEVO ISSN 1512-7052'). The superscript '2' of 'm²' (7 times; the gazette also prints 'm2' on "
        "the line) is written 'm2'.")
    notes.append(f"Lines rejoined where the layout step broke a paragraph at a column or page end, after a reference "
                 f"or a conjunction, or before a sentence that begins a line at the paragraph's continuation indent "
                 f"(the gazette sets hanging indents; čl. 2 tačka rr), čl. 37 st. (10) tačka c), čl. 140 st. (1)) "
                 f"({len(joined)}): " + "; ".join(joined) + ".")
    notes.append("Article titles that run over two lines were separated from the text after them: "
                 + ", ".join(t.replace("Član ", "čl. ") for t in titled) + ". čl. 143 has no title in the gazette.")
    return articles, notes


def build(offline: bool, compare: bool) -> int:
    raw = fetch("24/17", offline)
    fetch("1/18", offline)   # kept in raw/ with the base text; its text is transcribed in the edit list
    articles, notes = base_articles(raw)
    if compare:
        other, _ = base_articles(fetch("24/17 kuip", offline))
        same = other == articles
        print(f"24/17 kuip.ks.gov.ba copy: {'identical to' if same else 'DIFFERS from'} the mkipgo.ks.gov.ba copy, "
              f"{len(other)} articles")
        if not same:
            return 1
    base_count = len(articles)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    log = amend.apply(articles, edits)
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": "Službene novine Kantona Sarajevo 24/17, 1/18",
        "source_urls": [SOURCES[k]["url"] for k in ("24/17", "1/18", "24/17 kuip")],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [
            "Not an official consolidated text: none was found on an official site, so the text is the original act "
            "(Službene novine Kantona Sarajevo 24/17, 22 June 2017, pp. 1-29; adopted 24 May 2017, in force on the "
            "eighth day after publication) with the Zakon o izmjeni i dopunama Zakona o prostornom uređenju Kantona "
            "Sarajevo (Službene novine Kantona Sarajevo 1/18, 4 January 2018, pp. 17-18; adopted 20 December 2017, in "
            "force on the eighth day after publication) applied by hand (MH-226), as recorded edit by edit in "
            f"scripts/corpus/amendments/{EDITS.name} and rebuilt by scripts/corpus/ks_spatial.py. The law covers "
            "spatial planning and construction (građenje, odobrenje za građenje, odobrenje za upotrebu, inspekcija); "
            "Kanton Sarajevo has no separate construction law. čl. 182 repealed the earlier Zakon o prostornom "
            "uređenju (Službene novine Kantona Sarajevo 7/05); čl. 178 keeps cases pending on that day under it.",
            "Sources. 24/17: the gazette pages of the law (the PDF holds the issue's pp. 1-34, with the acts that "
            "follow the law), posted by the Ministry of Communal Economy, Infrastructure, Spatial Planning, "
            "Construction and Environmental Protection of Kanton Sarajevo (mkipgo.ks.gov.ba, list 'Propisi', row "
            "'Zakon o prostornom uređenju … 24/17'). The cantonal inspection authority (Kantonalna uprava za "
            "inspekcijske poslove, kuip.ks.gov.ba, 'Propisi') posts the whole issue 24/17 (64 pages) and 1/18; its "
            "copy of 24/17 gives articles identical to the ministry's ('ks_spatial.py --compare'). 1/18: pp. 17-18 of "
            "the issue from kuip.ks.gov.ba; the pages are drawn as vector outlines with no text layer, so the "
            "amending law was read from renderings of the pages (scripts/corpus/render_outlines.py) and transcribed "
            "into the edit list; nothing of it was machine-extracted. The Assembly's register (skupstina.ks.gov.ba/"
            "propisi) lists only the Assembly's own acts; the copy of 1/18 on propisi.ks.gov.ba that search engines "
            "list returns 404 and is not in the Wayback Machine.",
            "Applying 1/18: čl. 1 adds, in čl. 2 tačka rr), after the words it quotes as 'uvode nove instalacije ili "
            "ugrađuje nova oprema u građevinu,' the words 'osim uvođenja novih instalacija i ugradnje nove opreme u "
            "organizaciji javnih komunalnih preduzeća,'. The 2017 text separates the items of tačka rr) with ';' "
            "('u građevinu; mijenja namjena'), not the ',' the amendment quotes; the inserted words were put after "
            "'u građevinu' with the amendment's comma before them and the base text's ';' after them, so that the "
            "exception stays with the item it qualifies: '… u građevinu, osim uvođenja … javnih komunalnih "
            "preduzeća; mijenja namjena …'. čl. 2 rewords the end of čl. 152 st. 1 tačka e) (the obligation to "
            "collect the costs of removal now lies on the municipal body). čl. 3 inserts a new st. (1) in čl. 177 "
            "and makes the former text, unnumbered in 2017, st. (2); the number '(2)' was written in. čl. 4 inserts "
            "čl. 178a ('Član 178 a.' in the gazette) with the title '(Započeti postupci legalizacije)'; it takes "
            "čl. 178's part. The amending law's čl. 5 is its own entry into force.",
            "Amendment check (2026-12-14): the act lists of every issue of Službene novine Kantona Sarajevo 2017-2026 "
            "(gazette_toc.py --gazette ks, 523 issues; issues 20, 28 and 40/17, 28 and 43/18, 8/19 and 3/21 list no act "
            "and their PDFs were not conclusive) show only 24/17 and 1/18 for this law; those of Službene novine "
            "Federacije BiH 2017-2026 (1 019 issues) list no act on it, so no Constitutional Court decision on it was "
            "published there. The Government of the Canton adopted a draft amending law in February 2026 (the "
            "Assembly's work programme lists it as a draft); it had not been adopted.",
            "Constitutional Court of FBiH (MH-1152; the Court's pages in the Internet Archive's copies, read "
            "2026-12-24): U-43/17 of 26. 6. 2018 (56/18; pid=543) on čl. 20 st. 1 and 2 and čl. 25 st. 3, and "
            "U-35/21 of 11. 5. 2022 (47/22; pid=744) on čl. 33, 35, 54 and 55, found no breach of the right to "
            "local self-government; no provision changed.",
        ] + notes + ["Edits applied: " + "; ".join(log) + "."],
    }
    if count_articles(articles) != base_count + 1:
        raise SystemExit("unexpected article count after the amendments")
    FOLDER.mkdir(parents=True, exist_ok=True)
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{FOLDER.relative_to(ROOT)}: {len(articles)} articles")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="also check the kuip.ks.gov.ba copy of 24/17")
    args = parser.parse_args()
    return build(args.offline, args.compare)


if __name__ == "__main__":
    sys.exit(main())
