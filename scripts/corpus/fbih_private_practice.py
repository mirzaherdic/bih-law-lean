#!/usr/bin/env python3
"""Ingests the rulebook on the conditions for private practice in health care, Službene novine FBiH 104/13, 16/14, 66/15,
1/26 (MH-1844).

  python3 scripts/corpus/fbih_private_practice.py [--offline] [--dump]

Sources
  104-13.pdf     gazette pages posted by the Ministry of Health of Kanton Sarajevo: the end of the Serbian text, the
                 whole Bosnian text, the Croatian one up to čl. 6. The Bosnian text is taken.
  104-13-hr.pdf  the next gazette pages posted by the Government of Kanton 10 (Wayback capture): the whole Croatian text.
  16-14.pdf      gazette p. 107 (same site, Wayback capture), Bosnian and Croatian.
  66-15.pdf      gazette pp. 14-15 (Kanton Sarajevo), drawn as vector outlines: read from render_outlines.py and transcribed in
                 transcribed/fbih-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-uvjetima-za-obavljanje-privatne-prakse-66-15.txt.
  1-26.pdf       a typed copy posted by the dental chamber of the Federation, Bosnian.

Every run compares the Bosnian and Croatian texts of 104/13 (articles, paragraphs, list items, numbers; known differences
in KNOWN) and the edits with the texts of the amending acts. Python 3 standard library and the vendored pypdf.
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
import pdf_text  # noqa: E402
from fbih_forests import fetch  # noqa: E402
from fbih_pharmacy_rulebooks import fix_once, shape, squash  # noqa: E402
from fetch_act import ROOT, check_sequence, count_articles  # noqa: E402

SLUG = "pravilnik-o-uvjetima-za-obavljanje-privatne-prakse-grupne-privatne-prakse"
TITLE = ("Pravilnik o uvjetima za obavljanje privatne prakse, grupne privatne prakse, kao i uvjetima za obavljanje privatne "
         "prakse na osnovu posebnog ugovora sa zdravstvenom ustanovom")
KS = "https://mz.ks.gov.ba/sites/mz.ks.gov.ba/files/2023-08/"
K10 = "http://www.vladahbz.com/sadrzaj/dokumenti/ministarstvo-rada-zdravstva-socijalne-skrbi-i-prognanih/"
URLS = {
    "104-13.pdf": KS + "grupna%2520praksa.pdf",
    "104-13-hr.pdf": "https://web.archive.org/web/20210927163747id_/" + K10 + "Pravilnik%20o%20privatnoj%20praksi%20104-13.pdf",
    "16-14.pdf": "https://web.archive.org/web/20210927153135id_/" + K10 + "broj%2016-14.pdf",
    "66-15.pdf": KS + "broj-izmjene_66.pdf.pdf",
    "1-26.pdf": "https://stomatoloskakomora.ba/wp-content/uploads/2026/01/Pravilnik-privatna-praksa-izmjena-2026-3.pdf",
}
PAGE = "https://mz.ks.gov.ba/node/7554"
SHA_66_15 = "201e5125c7b316b8c78ea40ebf6cfffbb375ae7e56c3ab58637d4e651239756f"   # the file the transcription was read from
TRANSCRIPT = HERE / "transcribed" / ("fbih-pravilnik-o-izmjenama-i-dopunama-pravilnika-o-uvjetima-za-obavljanje-privatne-"
                                     "prakse-66-15.txt")
# Hyphens of compounds printed at a line end, which pdf_text drops (old, new); each must occur exactly once.
FIXES = [
    ("ordinaciju ili medicinskobiohemijski laboratorij", "ordinaciju ili medicinsko-biohemijski laboratorij"),
    ("mikrobiološkoparazitološkog", "mikrobiološko-parazitološkog"),
    ("pribor za uzimanje uzoraka za medicinskobiohemijske", "pribor za uzimanje uzoraka za medicinsko-biohemijske"),
    ("za mikrobiološke i medicinskobiohemijske", "za mikrobiološke i medicinsko-biohemijske"),
    ("testtablete", "test-tablete"),
    ("fizioterapeuttehničar", "fizioterapeut-tehničar"),
    ("medicinskotehničke", "medicinsko-tehničke"),
]
KNOWN = {"čl. 13": "st. 1: the Croatian text prints 'iz članka 2. stavak ovoga pravilnika' without '(2)'"}
HEADING = re.compile(r"(?:Član|Članak) (\d+)\.")
PART = re.compile(r"[IVX]+ - [A-ZČĆŽŠĐ].*")
PARAGRAPH = re.compile(r"\(\d+\) ")
ITEM = re.compile(r"(?:\d+\) |- )")


def lines_of(text: str, article: str) -> list[str]:
    """The lines of one language version of 104/13, from its first chapter title to its number, continuation lines joined."""
    start = text.index(f"\nI - OPĆE ODREDBE\n{article} 1.\n") + 1
    # A title and the article heading under it come out as one line.
    block = re.sub(r"(?m)^(.+) (Član(?:ak)? \d+\.)$", r"\1\n\2", text[start:text.index("\nBroj 01-37-7850/13", start)])
    out: list[str] = []
    for line in block.split("\n"):
        before = out[-1] if out else ""
        joined = out and not HEADING.fullmatch(line) and not HEADING.fullmatch(before) and (
            PART.fullmatch(before) and line.isupper() and not PART.fullmatch(line)
            or re.search(r"(?:\bi|\bčl\.|\bbr\.|\btač\.|\btoč\.|\d\),)$", before) and re.match(r"\d", line)
            or re.match(r"(?:Zakona\.|Pravilnika o )", line) and re.search(r"(?:član\w*|člank\w*) \d+\.$", before)
            or re.search(r"(?:član\w*|člank\w*|stav\w*)$", before) and re.match(r"\d+\. |\(\d+\) ", line)
            or line[0].islower() and not re.match(r"[a-z]\) ", line))
        if joined:
            out[-1] += " " + line
        else:
            out.append(line)
    return out


def split(lines: list[str]) -> list[dict]:
    articles: list[dict] = []
    part = heading = ""
    for i, line in enumerate(lines):
        if PART.fullmatch(line):
            part = line
        elif m := HEADING.fullmatch(line):
            articles.append({"article": f"čl. {m[1]}", "part": part, **({"heading": heading} if heading else {}), "paragraphs": []})
            heading = ""
        elif i + 1 < len(lines) and HEADING.fullmatch(lines[i + 1]) and line[-1] not in ".,;:":
            heading = line
        elif articles[-1]["paragraphs"] and not PARAGRAPH.match(line):
            if not ITEM.match(line) and not articles[-1]["paragraphs"][-1].endswith("."):
                raise SystemExit(f"{articles[-1]['article']}: neither a paragraph nor an item: {line[:60]!r}")
            articles[-1]["paragraphs"][-1] += "\n" + line
        else:
            articles[-1]["paragraphs"].append(line)
    return articles


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every edit is what the amending act says, white space apart."""
    for e in edits:
        act, article = e["by"].split(" ", 1)
        text = squash(texts[act])
        if e["op"] == "insert_article":
            new = e["article"]
            want = [f"Član{new['article'][4:]}." + squash(new["heading"] + "".join(new["paragraphs"]))]
        elif e["op"] == "replace":
            want = [squash(f'U članu {e["article"][4:]}. riječi: "{e["old"].strip()}" brišu se.')]
        elif e["paragraphs"] == ["(brisano)"]:
            want = [squash(f"član {e['article'][4:]}. se briše.")]
        else:
            want = [squash(f"lan {e['article'][4:]}. mijenja se i glasi:" + '"' + "".join(e["paragraphs"]) + '"')]
        for w in want:
            if w not in text:
                raise SystemExit(f"{e['by']}: not in the amending act as given: {w[:80]}")


SOURCE = "act list of Službene novine FBiH {} on sluzbenilist.ba (gazette_toc.py, MH-1844)"
NOTES = [
    "Rulebook of the Federal Minister of Health under čl. 165 st. 2, 169 st. 2 and 170 st. 2 with čl. 236 st. 1 alineja 35 of the "
    "Zakon o zdravstvenoj zaštiti (46/10, 75/13), no. 01-37-7850/13 of 27. 12. 2013, Službene novine Federacije BiH 104/13 of "
    "30. 12. 2013, in force on the eighth day after publication (čl. 69), 7. 1. 2014. It is the rulebook to which čl. 135 of that "
    "law refers for the rooms and equipment of a unit let by a health care institution.",
    "Text: gazette pages with a Unicode text layer posted by the Ministry of Health of Kanton Sarajevo (mz.ks.gov.ba, node 7554), "
    "split by scripts/corpus/fbih_private_practice.py. The Bosnian text is taken; every run compares it with the whole Croatian "
    "text (gazette pages posted by the Government of Kanton 10, read in a Wayback capture of 27. 9. 2021): the same articles, "
    "paragraphs, list items and numbers, but for čl. 13 st. 1, where the Croatian text leaves out the '(2)' of 'stav (2)'. The Serbian "
    "text was not compared.",
    "Amendments applied by amend.py (scripts/corpus/amendments/fbih-<slug>.json): 16/14 (28. 2. 2014, in force 8. 3. 2014) čl. 1 "
    "deletes čl. 12 (the ban on advertising); 66/15 (28. 8. 2015, in force 5. 9. 2015) čl. 1 and 3 replace čl. 4 and 59, its čl. 2 "
    "deletes words of čl. 55; 1/26 (9. 1. 2026, in force 17. 1. 2026) čl. 1 inserts čl. 19a. No official consolidated text was found.",
    "Texts of the amending acts: 16/14 from the gazette page (text layer); 66/15 from gazette pp. 14–15 on mz.ks.gov.ba, drawn as "
    "vector outlines, read from a rendering and transcribed (scripts/corpus/transcribed/), its Bosnian text compared by eye with "
    "the Serbian one on the same pages; 1/26 from a typed copy posted by the dental chamber "
    "(Komora doktora stomatologije FBiH), not the gazette page. 66/15 čl. 4 (procedures begun before 5. 9. 2015 end under the "
    "earlier rules) is in amending_acts.jsonl.",
    "Later amendments: none in the act lists of Službene novine FBiH 2010–2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih "
    "--match 'PRIVATNE PRAKSE' --match 'PRIVATNU PRAKSU'; read 2026-12-25, MH-1844; issues whose page lists no act and whose PDF "
    "was not conclusive are not covered: 2012/072, 2018/090, 2019/059, 061, 2022/004, 005).",
    "Čl. 9, 18 st. 5, 28 and 36 cite the rulebook on space, equipment and staff of health care institutions; čl. 9 by its numbers "
    "26/12, 23/13 and 90/13, which 5/20 čl. 221 repealed from 30. 1. 2020. Its successor of the same title is 5/20 (1/26), in the "
    "corpus; the article numbers cited here were written for 26/12 and may not fit it.",
    "Corrected: hyphens of compounds printed at a line end ('medicinsko-biohemijski', čl. 13, 38, 39; 'mikrobiološko-"
    "parazitološkog', čl. 24; 'test-tablete', čl. 47; 'fizioterapeut-tehničar', čl. 48; 'medicinsko-tehničke', čl. 68). Kept as "
    "printed: 'notofikaciju' (čl. 7), 'utvrđivanje' for 'utvrđivanju' (čl. 7 st. 2), 'grupa praksa' (čl. 8 st. 2), 'intervencija' "
    "(čl. 18), 'ortoreter' (čl. 38), 'suzi sterilizator' and other slips in the lists of čl. 39 and 40, 'moraju imaju imati' (čl. 45), "
    "'+40C', '-200C', '+440C' for degrees Celsius (čl. 42), 'Ugovor iz tačke (1) ovog člana' (čl. 57 st. 5, st. 1 meant), "
    "'privatna privatna praksa' (čl. 58).",
    "Paragraphs are numbered '(1)'; items are '1)', in 66/15 'a)', or dashes. The unnumbered titles over single articles are "
    "'heading'. Čl. 35 st. 1 has the item 1) only.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading them")
    parser.add_argument("--dump", action="store_true", help="print the articles instead of writing them")
    args = parser.parse_args()
    folder = ROOT / "corpus" / "fbih" / SLUG
    raws = {}
    for name, url in URLS.items():
        path = folder / "raw" / name
        if not args.offline:
            raw, _, _ = fetch(url)
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(raw)
        raws[name] = path.read_bytes()
    if hashlib.sha256(raws["66-15.pdf"]).hexdigest() != SHA_66_15:
        raise SystemExit("66/15 is not the file the transcription was read from")
    text = {n: "\n".join(pdf_text.pdf_lines(raws[n])) for n in raws if n != "66-15.pdf"}
    # čl. 1 to 6 of the Croatian text follow in the same file, so the fixes are checked on the Bosnian part alone.
    end = text["104-13.pdf"].index("\nČlanak 1.\n")
    articles = split(lines_of(fix_once(text["104-13.pdf"][:end], FIXES), "Član"))
    croatian = split(lines_of(text["104-13-hr.pdf"], "Članak"))
    if check_sequence(articles) or len(articles) != 69 or [a["article"] for a in croatian] != [a["article"] for a in articles]:
        raise SystemExit("irregular article sequence")
    different = {a["article"]: (shape(a), shape(b)) for a, b in zip(articles, croatian) if shape(a) != shape(b)}
    if set(different) != set(KNOWN):
        raise SystemExit("\n".join(f"{k}: {v[0]}\n    hr {v[1]}" for k, v in different.items() if k not in KNOWN)
                         or f"listed in KNOWN, but no difference: {sorted(set(KNOWN) - set(different))}")
    transcript = "\n".join(x for x in TRANSCRIPT.read_text(encoding="utf8").split("\n") if not x.startswith("=== "))
    texts = {"16/14": text["16-14.pdf"], "66/15": transcript, "1/26": text["1-26.pdf"]}
    edits = json.loads((HERE / "amendments" / f"fbih-{SLUG}.json").read_text(encoding="utf8"))
    check_edits(edits, texts)
    print(f"{len(amend.apply(articles, edits))} edits applied")
    if args.dump:
        for a in articles:
            print(f"== {a['article']} | {a['part']} | {a.get('heading', '')}")
            for i, p in enumerate(a["paragraphs"], 1):
                print(f"[{i}] {p}")
        return 0
    path = folder / "meta.json"
    old = json.loads(path.read_text(encoding="utf8")) if path.exists() else {}
    meta = {
        "title": TITLE, "jurisdiction": "fbih", "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 104/13, 16/14, 66/15, 1/26",
        "source_urls": [*URLS.values(), PAGE],
        "fetched_at": old["fetched_at"] if args.offline and old else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "notes": NOTES,
        "published": {"issue": "104/13", "date": "2013-12-30", "source": SOURCE.format("104/13")},
    }
    for key in ("validity", "norms_partial"):
        if key in old:
            meta[key] = old[key]
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    lines = transcript.split("\n")
    i = lines.index("Član 4.")
    (folder / "amending_acts.jsonl").write_text(json.dumps({
        "act": "66/15", "title": "Pravilnik o izmjenama i dopunama Pravilnika o uvjetima za obavljanje privatne prakse, …",
        "number": "01-37-5021/15", "article": "čl. 4", "paragraphs": [lines[i + 1]], "source": URLS["66-15.pdf"], "issue": "MH-1844"},
        ensure_ascii=False) + "\n", encoding="utf8")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles")
    return 0


if __name__ == "__main__":
    sys.exit(main())
