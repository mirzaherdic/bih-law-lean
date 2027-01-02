#!/usr/bin/env python3
"""Ingests Kanton Sarajevo's law on employment mediation and the social security of the unemployed (MH-3299).

  python3 scripts/corpus/ks_unemployed.py [--offline] [--dump]

Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba u Kantonu Sarajevo: 4/04 with 29/09, 18/13 and
23/24 applied by amend.py from amendments/; every inserted text is checked to be in the amending law. The files are those of the
labour ministry's list (mrsri.ks.gov.ba/propisi). Letters: 4/04 and 29/09 give đ as ñ; 18/13 is in the Latin YU font
(yu_font.py); 23/24 gives č, Č, ž, Ž, đ as ĉ, Ĉ, ţ, Ţ, Ċ. --offline uses the files in the act's raw/ folder. --dump prints the
articles before the amendments. Sources: corpus/sources/canton-sarajevo--social-protection.md.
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
import usk_education as usk  # noqa: E402
import yu_font  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
SLUG = "zakon-o-posredovanju-u-zaposljavanju-i-socijalnoj-sigurnosti-nezaposlenih-osoba-u-kantonu-sarajevo"
TITLE = "Zakon o posredovanju u zapošljavanju i socijalnoj sigurnosti nezaposlenih osoba u Kantonu Sarajevo"
READ = "2027-01-02"
MRSRI = "https://mrsri.ks.gov.ba/sites/mrsri.ks.gov.ba/files/"
FILES = {   # issue: (address, SHA-256)
    "4/04": (MRSRI + "Z04-04.pdf", "75ff3b74d01b5a771c6a912a09befa7d8ff4cb278d4d82ae13349b9e7f857aa0"),
    "29/09": (MRSRI + "Z29-09.pdf", "b095d79dba586b5a171210d3639149e0b7139f9455d64d57f329f2c59bf9ef30"),
    "18/13": (MRSRI + "broj_18_13.pdf", "055e701e263ce746a59ba3fcb4b4153256f8b7c17f9540f21ab4de6b3bf9df8e"),
    "23/24": (MRSRI + "23_24_0.pdf", "aa6bc387667b7b69d405675a17e3a4cc2ded5b83dfb70b5f4ecb09b5c1c95c25"),
}
LETTERS = {"4/04": ("ñ", "đ"), "29/09": ("ñ", "đ"), "23/24": ("ĉĈţŢĊ", "čČžŽđ")}
ENDS = {"4/04": "Broj 01-02-2002/04", "29/09": "Broj 01-02-26153/09", "18/13": "Broj 01-02-10768/13", "23/24": "Broj 01-02-32272/24"}
RUNNING = re.compile(r"S L U Ž B E N E N O V I N E|Četvrtak, 9\. maja 2013\. KANTONA SARAJEVO Broj 18 – Strana 3")
# Words the ministry's retyped copy of 4/04 leaves divided inside a line ("Kan- tonalne"), as the gazette's columns divided them.
DIVIDED = ("nez- aposlenih", "brani- teljskih", "dokvali- fikacije", "Kan- tonalne", "Kantonal- na", "specijali- zaciju",
           "osposob- ljavanje", "organizo- vanje", "zapos- lenje", "nezapos- lenih")
FIXES = (("domo-vinskog", "domovinskog"),   # divided at a line end
         ("( u daljem tekstu:\nMinistarstvo)", "( u daljem tekstu: Ministarstvo)"), ("dužinu\nčekanja", "dužinu čekanja"),
         ("člana 19.\nZakona", "člana 19. Zakona"), ("Član 1\n", "Član 1.\n"))
REPEALED = {
    "čl. 8": {"by": "29/09 čl. 5", "footnote": "Član 8. briše se."},
    "čl. 27": {"by": "23/24 čl. 2", "footnote": "Čl. 27. i 28., se brišu."},
    "čl. 28": {"by": "23/24 čl. 2", "footnote": "Čl. 27. i 28., se brišu."},
}
NOTES = [
    "Made by the Assembly of Kanton Sarajevo (Broj 01-02-2002/04; the enacting clause names the session of 29. 1. 2004, the signature 5. 2. 2004), published on "
    "5. 2. 2004, in force on the eighth day after publication (čl. 43).",
    "Amendments applied: 29/09 (22. 10. 2009; Broj 01-02-26153/09), in force on the eighth day after publication; 18/13 (9. 5. 2013; Broj 01-02-10768/13), in "
    "force the day after publication; 23/24 (13. 6. 2024; Broj 01-02-32272/24), in force the day after publication. Not an official consolidated text.",
    "Transitional rules of 18/13, not part of the consolidated text: the first appointment of a director under čl. 40a is the one after its entry into force; "
    "the cantonal ministry makes the rulebook of čl. 40a, and the employment service aligns its acts, within 30 days (čl. 3).",
    "Paragraphs carry no numbers and are cited by position. 23/24 speaks of 'stav (1)' and adds 'st. (2) i (3)' to čl. 6 in text that prints no numbers: none is added.",
    "Left by the amendments: čl. 10 speaks of 'kriterijima iz člana 9.', which since 29/09 puts the criteria in the Program; čl. 9's own introduction of the "
    "short name 'Ministarstvo' moved to čl. 4 st. 2 (29/09 čl. 1). After 23/24 deleted čl. 27 and 28, the law says nothing on refusing an offered job. "
    "čl. 6 indent 2 reads 'žena, i drugih', as the words 'pripravnika, volontera' were deleted; the indents 29/09 rewords (čl. 5 "
    "indent 6, čl. 6 indent 7, čl. 39 indent 6) end without a comma, as it quotes them.",
    "Wordings that existed between the amendments: 29/09 čl. 7 replaces in čl. 27 st. 2 'ne može ponovno biti', where 4/04 prints 'ponovo', and its new words are plural "
    "('mogu se') after 'Osoba'; 29/09 čl. 8 deletes two reasons in čl. 28 st. 2, with the comma before them here. Both articles are now deleted.",
    "Kept as printed: 'iz člana 38.' in čl. 36 (the request is regulated by čl. 34), 'potsticajnih' (čl. 10), 'odnosa odnosno, zaključivanja' (čl. 11), 'obavezne' (čl. 22), "
    "'eventalno' (čl. 40a), 'ocijene' (čl. 40b), 'a koje se negativno odražava' (čl. 40b, 40d).",
    "Text: the ministry's copies of 4/04 and 29/09 are retyped, not gazette pages; 18/13 and 23/24 are gazette pages. In 4/04 ten words divided by a hyphen inside a line "
    "are joined, the indents, which the copy draws as bullets, are written '-', as 29/09 quotes them, and the title 'Novčana naknada' above čl. 32 is that "
    "article's heading. The indents of čl. 40a to 40d are '–', as 18/13 prints them. The text layer's 'Bach e lor' is 'Bachelor' on the page.",
    "Amendment check (2027-01-02, MH-3299): the act lists of every issue of Službene novine Kantona Sarajevo 2001 to the end of 2026 (scripts/corpus/gazette_toc.py --gazette ks) "
    "searched for 'POSREDOVANJ', 'NEZAPOSLEN', 'ZAPOSLJAVANJ', 'NEUPOSLEN' and 'ISPRAVK': 4/04, 29/09, 18/13, 23/24 and no other act amending, correcting or repealing the "
    "law. Issues that list no act, so unchecked: 12/05, 15/06, 9/07, 18/08, 14, 15 and 17/09, 31/10, 14/13, 26 to 53/14, 5, 27, 36 to 43, 45, 46 and 49/15, 28 and 29/16, 20, 28 and "
    "40/17, 28 and 43/18, 8/19, 3/21; 23/24 itself names only 4/04, 29/09 and 18/13 as the law's issues, which settles those before it. A working group "
    "for a draft new law was changed on 24. 4. 2025 (16/25); no new law is listed.",
]


def text_of(issue: str, folder: Path, offline: bool) -> str:
    """The law's text in an issue, from the line after its title to its number."""
    url, sha = FILES[issue]
    raw = usk.fetch(url, folder / "raw" / f"{issue.replace('/', '-')}.pdf", offline)
    if hashlib.sha256(raw).hexdigest() != sha:
        raise SystemExit(f"{issue}: the file is not the one read on {READ}")
    if issue == "18/13":
        text = RUNNING.sub("", "\n".join(yu_font.gazette_lines(raw)).replace("Bach e lor", "Bachelor"))
    else:
        text = "\n".join(usk.joined_lines(usk.translated(pdf_text.page_lines(raw), LETTERS[issue]))[0])
    title = list(re.finditer(r"NEZAPOSLENIH\s+OSOBA\s+U\s+KANTONU\s+SARAJEVO\n", text[:text.index(ENDS[issue])]))[-1]
    return text[title.end():text.index(ENDS[issue])]


def base_articles(folder: Path, offline: bool) -> list[dict]:
    text = text_of("4/04", folder, offline)
    for words in DIVIDED:
        if text.count(words) != 1:
            raise SystemExit(f"{words!r} found {text.count(words)} times")
        text = text.replace(words, words.replace("- ", ""))
    for old, new in FIXES:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    text = re.sub(r"^• ?", "- ", text, flags=re.M)
    articles = split_articles(text.strip().split("\n"), line_paragraphs=True)
    for a in articles:
        if a["article"] == "čl. 31" and a["paragraphs"][-1].endswith("Novčana naknada"):
            last = a["paragraphs"].pop().removesuffix("Novčana naknada").rstrip()
            a["paragraphs"] += [last] if last else []
            next(b for b in articles if b["article"] == "čl. 32")["heading"] = "Novčana naknada"
    def squeeze(words: str) -> str:
        return "".join(words.split())
    titles = list(dict.fromkeys(a.get("part", "") for a in articles))
    kept = squeeze("".join(p for a in articles for p in a["paragraphs"]) + "".join(a.get("heading", "") for a in articles) + "".join(titles))
    given = squeeze(re.sub(r"^Član \d+\.$", "", text, flags=re.M))
    if sorted(kept) != sorted(given):
        raise SystemExit("words lost between the text and the articles")
    return articles


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--dump", action="store_true", help="print the articles before the amendments")
    args = parser.parse_args()
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    articles = base_articles(folder, args.offline)
    if args.dump:
        for a in articles:
            print(f"== {a['article']} | {a.get('part', '')} | {a.get('section', '')} | {a.get('heading', '')}")
            print(*(f"[{i}] {p}" for i, p in enumerate(a["paragraphs"], 1)), sep="\n")
        return 0
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    usk.check_inserted(edits, {n: " ".join(text_of(n, folder, args.offline).split()) for n in FILES if n != "4/04"})
    log = amend.apply(articles, edits)
    if check_sequence(articles) != [f"{a} has no text" for a in REPEALED] or count_articles(articles) != 47:
        raise SystemExit(f"{count_articles(articles)} articles, {check_sequence(articles)}")
    meta = {
        "title": TITLE, "jurisdiction": JURISDICTION, "rank": "law", "gazette": f"Službene novine Kantona Sarajevo {', '.join(FILES)}",
        "published": {"issue": "4/04", "date": "2004-02-05", "source": "the gazette's masthead in the ministry's copy ('Četvrtak, 5. februara 2004. godine') and the act list"},
        "source_urls": [url for url, _ in FILES.values()],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles), "paragraphs_by_position": True, "repealed": REPEALED,
        "notes": NOTES + ["Extracted by scripts/corpus/ks_unemployed.py; enacting clause, title, running headers and signature left out.",
                          "Edits applied: " + "; ".join(log) + ".",
                          f"Read {READ}. SHA-256: " + "; ".join(f"{i} {sha}" for i, (_, sha) in FILES.items()) + "."],
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(a, ensure_ascii=False) + "\n" for a in articles), encoding="utf8")
    print(f"{SLUG}: {meta['articles']} articles, {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
