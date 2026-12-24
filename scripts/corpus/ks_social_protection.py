#!/usr/bin/env python3
"""Ingests the social protection law of Kanton Sarajevo (MH-1529) from Službene novine Kantona Sarajevo.

  python3 scripts/corpus/ks_social_protection.py [--offline] [--base] [--dump ISSUE]

Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom: the official consolidated text
38/14 with the amending laws 38/16, 44/17, 28/18, 52/21, 40/22 and 13/25 applied by amend.py from
scripts/corpus/amendments/canton-sarajevo-<slug>.json (corpus/sources/canton-sarajevo.md, MH-1529).

Source: the gazette pages of each act in the list of the canton's Ministry for Labour and Social Policy
(https://mrsri.ks.gov.ba/propisi, page 0). Their text layers differ:

  * 38/14, 44/17, 28/18: the old YU font (YU), columns set tightly (word gaps from GAP em);
  * 38/16: the same font behind a mirrored code page: the character with the cp1250 byte b is drawn for the YU byte
    0x120 - b (mirrored());
  * 52/21, 40/22: Type 3 fonts without Unicode maps (type3_text.py, the glyph table of MH-808 with two bold letters added);
  * 13/25: proper Unicode.

The law numbers no paragraph and cites them by position ("stav 2. ovog člana"): split_articles(line_paragraphs=True).
Every text an edit writes is checked against the amending law it names (check_inserted).

--offline uses the files in the act's raw/ folder; --base prints the articles of 38/14 before the edits; --dump prints
the lines of one issue's act.
"""
import argparse
import datetime as dt
import hashlib
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import type3_text  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402
from ks_internal_affairs import RUNNING, YU, normal  # noqa: E402
from ks_social_protection_notes import NOTES  # noqa: E402

JURISDICTION = "canton-sarajevo"
SLUG = "zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodice-sa-djecom"
TITLE = "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG
EDITS = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
TABLE = HERE / "outline_glyphs" / "ks-sluzbene-novine-type3.json"
MRSRI = "https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/"
READ = "2026-12-24"
GAP = 0.05

FILES = {   # issue: (file, SHA-256, kind of text layer, number of the act)
    "38/14": ("38_14.pdf", "1d965dfcc4f1d2f711fe0d44f11b0740dc5cb7561b51e1ab712b9700f968e7bb", "yu", "Vlada Kantona Sarajevo"),
    "38/16": ("sl_novine_kantona_sarajevo_broj_38-16.pdf", "fa11199c06dcd5f8a00cb16d0a23a05b42a9ead315ace8609d293057fe6bc496", "mirrored", "Broj 01-02-27194/16"),
    "44/17": ("44_17.pdf", "e9bbaedc90e1ed24508b990578aca76fa9b6bc715b14326e167ae66a81aae351", "yu", "Broj 01-02-32176/17"),
    "28/18": ("zakon_broj28.vp_-_pdfdownload.pdf", "65acf1836c5076a1aedc1c403f8c95d599cc3e4f37ff26ec008d4b1fa19f7c90", "yu", "Broj 01-02-26144/18"),
    "52/21": ("52_21.pdf", "38f3268388ee986a82acab006e2b344382ca5ef8a3cc03c2e8b4040b78725cfa", "type3", "Broj 01-31-47819/21"),
    "40/22": ("40-22.pdf", "3f3323ed8e65f12bbe24fab8344601196b82cdeb501cbba180a727b88bef4412", "type3", "Broj 01-02-40903/22"),
    "13/25": ("Zakon-13_25.pdf", "d5eb469b5a61c3564859358405fedffced7913bd2df3ce6b2e9bb09ada737c20", "unicode", "Broj 01-02-10359/25"),
}
MASTHEAD = re.compile(r"^(Godina X+[IVX]* [–-] Broj \d+|Četvrtak, \d+\. [^ ]+ \d{4}\. godine|S ?A ?R ?A ?J ?E ?V ?O( ISSN 1512-7052)?"
                      r"|ISSN 1512-7052|SLUŽBENE NOVINE|Broj \d+ [–-] Strana \d+ KANTONA SARAJEVO .*"
                      r"|Četvrtak, .* KANTONA SARAJEVO Broj \d+ [–-] Strana \d+)$")
KEPT_HYPHENS = {("informativno", "propagandnih")}   # compounds broken at a line end after their own hyphen
IXA = "IXa - KAZNENE ODREDBE"
UNNUMBERED = {   # titles without a number, printed over the article: made the section of the articles they head
    "Supervizija": ("čl. 108", "čl. 109", "čl. 112"),
    "Uvjeti za imenovanje i razrješenje direktora, predsjednika i članova upravnog odbora, predsjednika i članova nadzornog "
    "odbora": ("čl. 112", "čl. 113", "čl. 116"),
}
BROKEN = {   # lines the layout step broke after 'čl. 27.', 'br.' or joined: (article, as given, as printed)
    "čl. 18": [("članom 27.", " ", "Zakona o socijalnoj"), ("Sarajevo\" br.", " ", "16/02, 8/03")],
    "čl. 174": [("članom 37.", " ", "Federalnog zakona.")],
    "čl. 177": [("iz člana 4.", " ", "Zakona o socijalnoj")],
}
LISTS = [("čl. 89", "prosjake, 2. Služba", "prosjake,\n2. Služba"), ("čl. 104", "stanja, 2. prijedlog", "stanja,\n2. prijedlog"),
         ("čl. 104", "nedostataka i 3. prijedlog", "nedostataka i\n3. prijedlog")]


def mirrored() -> dict[int, str]:
    """38/16: cp1250 character of byte b -> the letter the YU font draws for byte 0x120 - b."""
    yu, out = str.maketrans(*YU), {}
    for b in range(0x21, 0x100):
        try:
            out[ord(bytes([b]).decode("cp1250"))] = bytes([0x120 - b]).decode("cp1250").translate(yu)
        except UnicodeDecodeError:
            continue
    return out


def fetch(issue: str, offline: bool) -> bytes:
    name, sha, _, _ = FILES[issue]
    raw = usk.fetch(MRSRI + name, FOLDER / "raw" / name, offline)
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{issue}: the file is not the one read on {READ}")
    return raw


def act_lines(issue: str, offline: bool) -> tuple[list[str], list[str]]:
    """The act's paragraph lines from below its title to its number (38/14: to the next act), and the words divided
    at a line end."""
    raw, kind = fetch(issue, offline), FILES[issue][2]
    if kind == "type3":
        pages = type3_text.page_lines(raw, json.loads(TABLE.read_text(encoding="utf8")))
    else:
        table = {"yu": str.maketrans(*YU), "mirrored": mirrored(), "unicode": {}}[kind]
        pages = pdf_text.page_lines(raw, pdf_text.SPACE_GAP if kind == "unicode" else GAP, skip_white=True)
        for _, _, lines in pages:
            for line in lines:
                line.text = line.text.translate(table)
    pages = [(bottom, top, [line for line in lines if not RUNNING.match(line.text.strip()) and not MASTHEAD.match(line.text.strip())])
             for bottom, top, lines in pages]
    lines, hyphens = usk.joined_lines(pages)
    end = next(i for i, line in enumerate(lines) if line.startswith(FILES[issue][3]))
    if issue == "38/14":
        start = lines.index("(Prečišćeni tekst)") + 1
    else:
        start = max(i for i, line in enumerate(lines[:end]) if line == "Član 1.")
    lines, dropped, _ = usk.rejoin(lines[start:end], hyphens)
    if dropped:
        raise SystemExit(f"{issue}: masthead lines dropped: {dropped}")
    divided = []
    for a, b in hyphens:
        if (a, b) in KEPT_HYPHENS or not any(f"{a}-{b}" in line for line in lines):
            continue
        lines = [line.replace(f"{a}-{b}", a + b) for line in lines]
        divided.append(a + b)
    return lines, divided


def base_text(offline: bool) -> tuple[list[dict], list[str]]:
    lines, divided = act_lines("38/14", offline)
    articles = split_articles(lines, line_paragraphs=True)
    at = {a["article"]: i for i, a in enumerate(articles)}
    for title, (before, first, last) in UNNUMBERED.items():
        if articles[at[before]]["paragraphs"].pop() != title:
            raise SystemExit(f"{before} does not end with the title {title!r}")
        for a in articles[at[first]:at[last] + 1]:
            a["section"] = title
    if articles[at["čl. 172"]]["paragraphs"].pop() != IXA:
        raise SystemExit("čl. 172 does not end with the title of part IXa")
    for number in ("173", "174", "175"):
        articles[at["čl. " + number]]["part"] = IXA
    for article, breaks in BROKEN.items():
        paragraphs = articles[at[article]]["paragraphs"]
        for end, glue, start in breaks:
            k = next(k for k, p in enumerate(paragraphs) if p.endswith(end) and paragraphs[k + 1].startswith(start))
            paragraphs[k] += glue + paragraphs.pop(k + 1)
    for article, old, new in LISTS:
        paragraphs = articles[at[article]]["paragraphs"]
        k = next(k for k, p in enumerate(paragraphs) if old in p)
        paragraphs[k] = paragraphs[k].replace(old, new)
    words = lambda texts: "".join("".join(texts).split())   # noqa: E731
    printed = words(line for line in lines if not re.match(r"^Član \d+\.$", line))
    kept, titles = "", {}
    for a in articles:
        for field in ("part", "section"):
            if a.get(field) and titles.get(field) != a[field]:
                kept += words([a[field]])
            titles[field] = a.get(field)
        kept += words(a["paragraphs"])
    if kept != printed:
        k = next((i for i, (x, y) in enumerate(zip(kept, printed)) if x != y), min(len(kept), len(printed)))
        raise SystemExit(f"the articles are not the text read: …{kept[k - 40:k + 40]!r} / …{printed[k - 40:k + 40]!r}")
    return articles, divided


def squeeze(text: str) -> str:
    """Quotation marks alike, no spaces: an article number is printed 'Član 58 a.' and 'Član 58a.'."""
    return "".join(normal(text).split())


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit writes stands in the amending act. An edit whose act describes the change in words (a case
    ending, a punctuation mark) names what the act prints in "printed"."""
    for edit in edits:
        for words in edit.get("printed") or ([edit["text"]] if edit["op"] == "set_title" else usk.inserted(edit)):
            for line in words.split("\n"):
                if squeeze(line) not in texts[edit["by"].split()[0]]:
                    raise SystemExit(f"{edit['by']} {edit.get('article')}: {line[:90]!r} is not in the amending act")


def build(offline: bool) -> int:
    articles, divided = base_text(offline)
    count = count_articles(articles)
    texts = {issue: squeeze(" ".join(act_lines(issue, offline)[0])) for issue in FILES if issue != "38/14"}
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    repealed = {}
    for edit in edits:
        if edit["op"] != "repeal":
            continue
        if squeeze(edit["footnote"]) not in texts[edit["by"].split()[0]]:
            raise SystemExit(f"{edit['by']}: {edit['footnote']!r} is not in the amending act")
        repealed[edit["article"]] = {"by": edit["by"], "footnote": edit["footnote"]}
    problems = check_sequence([a if a["paragraphs"] or a["article"] not in repealed else {**a, "paragraphs": ["-"]} for a in articles])
    if problems:
        raise SystemExit(f"after the amendments: {problems[:5]}")
    print(f"{SLUG}: {count} articles in 38/14, {count_articles(articles)} after {len(log)} edits, {len(repealed)} repealed")
    meta = {
        "title": TITLE, "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), " + ", ".join(list(FILES)[1:]),
        "published": {"issue": "38/14", "date": "2014-09-25",
                      "source": "the issue's masthead ('Godina XIX – Broj 38, Četvrtak, 25. septembra 2014. godine')"},
        "source_urls": [MRSRI + name for name, _, _, _ in FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "paragraphs_by_position": True,
        "notes": NOTES + [
            "Text as extracted (scripts/corpus/ks_social_protection.py). Words divided at a line end in 38/14, joined: " + ", ".join(divided)
            + "; the compound 'informativno-propagandnih' keeps its hyphen.",
            f"Read {READ}. SHA-256: " + "; ".join(f"{issue} {sha}" for issue, (_, sha, _, _) in FILES.items()) + ".",
            "Edits applied: " + "; ".join(log) + "."],
        "repealed": repealed,
    }
    path = FOLDER / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    FOLDER.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as out:
        for a in articles:
            out.write(json.dumps(a, ensure_ascii=False) + "\n")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--base", action="store_true")
    parser.add_argument("--dump", choices=FILES)
    args = parser.parse_args()
    if args.dump:
        print(*act_lines(args.dump, args.offline)[0], sep="\n")
        return 0
    if args.base:
        for a in base_text(args.offline)[0]:
            print(json.dumps(a, ensure_ascii=False))
        return 0
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
