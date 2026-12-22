#!/usr/bin/env python3
"""Ingests the textbook law of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (MH-865).

  python3 scripts/corpus/zzh_textbooks.py [--offline]

Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Zapadnohercegovačkoj, Narodne
novine Županije Zapadnohercegovačke 3/09 (item 57, pp. 78-82), with the Zakon o izmjenama i dopunama 11/24 (item 366).

The base law's gazette pages are annexed, as a scan, to the Government's bill of the amending law, which the Assembly posts
with the call to its 15th session (skupstina-zzh.ba, Documents/2024/6948/, PDF pages 9-13); they are transcribed by hand in
scripts/corpus/transcribed/. The Ministry of Justice's file of the local self-government law ends with p. 78 of the same
issue and has an OCR text layer: the transcription of p. 78 is compared with it, word for word (OCR_SLIPS lists the
places where the OCR misreads the page). 11/24 is read from the text layer of the Ministry of Education's copy and applied
by amend.py from scripts/corpus/amendments/, each inserted text checked against it (as in zzh_education.py, whose steps
this recipe reuses). --offline uses the files already in the act's raw/ folder.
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

import amend  # noqa: E402
import pdf_text  # noqa: E402
import zzh_education as base  # noqa: E402
import zzh_education_other as other  # noqa: E402
from fetch_act import check_sequence, count_articles  # noqa: E402

SLUG = "zakon-o-udzbenicima-i-drugim-nastavnim-sredstvima-za-osnovne-i-srednje-skole-u-zupaniji-zapadnohercegovackoj"
TITLE = "Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Zapadnohercegovačkoj"
TRANSCRIBED = "canton-zapadnohercegovacki-zakon-o-udzbenicima-3-09.txt"
MASTHEAD = "STRANICA 78 - BROJ 3 … UTORAK, 3. OŽUJKA 2009."

BILL, JUSTICE, AMENDING = "prijedlog-2024-nn-zzh-3-2009.pdf", "nn-zzh-3-2009-str-70-78.pdf", "nn-zzh-11-2024-udzbenici.pdf"
FILES = {
    BILL: {
        "url": "https://www.skupstina-zzh.ba/Documents/2024/6948/Prijedlog%20Zakona%20o%20izmjenama%20i%20dopunama%20Zakona"
               "%20o%20Udzbenicima%20i%20drugim%20nastavnim%20sredstvima%20za%20osnovn...pdf",
        "sha256": "c0770c6e0e676b452ce665098c208f3e882175d448be6f3829b678388185b319"},
    JUSTICE: {
        "url": "https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-011.pdf",
        "sha256": "e7e182db54fb5b6d841029ccf73c7b24d734f74343be04ccedb708107501235d"},
    AMENDING: {
        "url": base.MINISTRY + "/wp-content/uploads/2024/08/Zakon-o-izmjenama-i-dopunama-zakona-o-udzbenicima.pdf",
        "sha256": "8f4f3e7d62ebba5fdc7aa6d83944325c5616f0ea8dd7ae1418ab658a39d5cd67"},
}
base.FILES.update(FILES)   # base.fetch looks files up there

AMENDMENT = {"issue": "11/24", "title": "ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O UDŽBENICIMA",
             "signature": "Broj: 01-02-1-XV-678/24"}

# (the OCR layer of p. 78, the page as printed)
OCR_SLIPS = [("U koliko", "Ukoliko")]

ARTICLE = re.compile(r"Članak (\d+)\.$")


def split(lines: list[str]) -> list[dict]:
    """Articles with their chapter ('POGLAVLJE …'), heading ('(…)'), and numbered or single paragraphs; items 'a)' joined."""
    out: list[dict] = []
    part = ""
    for i, ln in enumerate(lines):
        if ln.startswith("POGLAVLJE "):
            part = ln
        elif ARTICLE.match(ln):
            out.append({"article": f"čl. {ARTICLE.match(ln).group(1)}", "part": part})
        elif ARTICLE.match(lines[i - 1]) and re.fullmatch(r"\((?!\d+\)).*\)", ln):
            out[-1]["heading"] = ln
        elif re.match(r"[a-z]\) ", ln):
            out[-1]["paragraphs"][-1] += "\n" + ln
        else:
            out[-1].setdefault("paragraphs", []).append(ln)
    return out


def letters(text: str) -> str:
    """Letters and digits only: dashes, spaces and punctuation differ between the OCR and the page."""
    return re.sub(r"[\W_]", "", text)


def check_page_78(raw: bytes) -> None:
    """The transcription's first page against the OCR layer of the Ministry of Justice's copy."""
    text = "\n".join(pdf_text.paragraphs(pdf_text.drop_running(pdf_text.page_lines(raw))))
    text = text[text.index("POGLAVLJE I. OPĆE ODREDBE"):]
    ocr = text[:text.index("STRANICA 430")]
    for wrong, right in OCR_SLIPS:
        if ocr.count(wrong) != 1:
            raise SystemExit(f"OCR slip {wrong!r} found {ocr.count(wrong)} times")
        ocr = ocr.replace(wrong, right)
    page = (HERE / "transcribed" / TRANSCRIBED).read_text(encoding="utf8").split("=== str. 78\n")[1].split("=== str. 79")[0]
    ours, theirs = letters(page.split("\n", 1)[1]), letters(ocr)
    if ours != theirs:
        at = next((i for i, (a, b) in enumerate(zip(ours, theirs)) if a != b), min(len(ours), len(theirs)))
        raise SystemExit(f"p. 78 differs from the OCR layer: {ours[at - 30:at + 30]!r} / {theirs[at - 30:at + 30]!r}")


NOTES = [
    "No consolidated text: the base is the law as the Assembly of Županija Zapadnohercegovačka adopted it on 27. 2. 2009 "
    f"(Broj: 01-XXII-118/09) and published it in 3/09 (pages 78–82, item 57; masthead '{MASTHEAD}'); the Zakon o izmjenama i "
    "dopunama 11/24 of 28. 5. 2024 (item 366, Broj: 01-02-1-XV-678/24) was applied by scripts/corpus/amend.py from "
    f"scripts/corpus/amendments/canton-zapadnohercegovacki-{SLUG}.json, each inserted text checked against the amending act's "
    "text layer (quotation marks and whitespace aside; edits marked 'unquoted' write a case form or a paragraph number the "
    "amending act states but does not quote).",
    "Source of 3/09: the gazette pages annexed as a scan to the Government's bill of the amending law, posted by the Assembly "
    "with the call to its 15th session (skupstina-zzh.ba, Opsirnije.aspx?id=6948; PDF pages 9 to 13), transcribed by hand from "
    f"renderings of each column (scripts/corpus/transcribed/{TRANSCRIBED}). Only the annexed pages of the gazette were used, "
    "not the bill. Page 78 is also the last page of 3/09 in the Ministry of Justice's file of the local self-government law "
    "(mpiuzzh.gov.ba), with an OCR text layer: the letters and digits of the two agree. Source of 11/24: the gazette pages "
    "posted by the Ministry of Education (mozkszzh.gov.ba), a text layer. The gazette's own archive needs a subscriber's login.",
    "11/24 čl. 1 replaces 'program' by 'kurikul' 'kroz cijeli tekst Zakona' in the matching case: seven places (čl. 2, 7, 9 and 14 "
    "of 3/09), each case form an edit of its own; 11/24's own inserted text has no such word. 11/24 prints two articles "
    "numbered 5: the first replaces čl. 6, the second amends čl. 7 (named '11/24 čl. 5 (second)' in the edits). 11/24 čl. 2 "
    "st. 1 adds 'i ishoda učenja' after 'znanja' in čl. 2 st. (1), where the word stands twice: read as the second, 'standarda "
    "znanja i ishoda učenja utvrđenih …'. 11/24 čl. 5 (second) and čl. 6 quote 'prosvjeta' and 'školstvo' in the nominative: the "
    "genitive and accusative of the text are inflected. 11/24 čl. 8 st. 1 adds 'ishodima učenja' after 'rada' without a comma "
    "or conjunction (čl. 14 st. (1)): kept so. 11/24 čl. 11 st. 2 quotes the new čl. 29 st. (1) without its number, which is "
    "kept.",
    "11/24 čl. 12 and 13 are its own final provisions, not applied to the text: the minister adopts the Pravilnik o udžbeničkom "
    "standardu of čl. 3 st. (1) within six months of 11/24's entry into force (čl. 12, which cites 'članka 3. stavka (1) ovoga "
    "članka'), and 11/24 enters into force on the eighth day after publication (čl. 13).",
    "11/24 čl. 7 deletes 'za usklađivanje udžbeničke politike' in čl. 9 st. (5) only; čl. 8 and čl. 9 st. (4) keep the Council's "
    "full name. 11/24 čl. 11 replaces the heading and st. (1) of čl. 29, whose six months run from 'dana stupanja na snagu ovog "
    "Zakona', the words of 2009.",
    "Printed as published: 'slijedeća' (čl. 2 st. (4)), 'stavka dva' (čl. 7 st. (4)), 'nastavnih sredstva' (čl. 9 st. (2), čl. 11 "
    "st. (1)), 'nastavih sredstava' (čl. 12 st. (4)), 'recezenta' (čl. 14 st. (2)), 'određenima školama' (čl. 17), 'dva primjeraka' "
    "(čl. 22 f)), 'ovog člana' (čl. 24 st. (3), čl. 27 st. (2)), 'ako se primjeni' (čl. 26 st. (1) b)); čl. 14 st. (8) ends "
    "without a full stop; čl. 14 st. (7) defines the related person 'u smislu odredbe stavka 2. ovoga članka', though st. (6) "
    "holds that definition. 'b )objaviti' (čl. 22) is normalised to 'b) objaviti'; compounds print their dash with or without "
    "spaces ('odgojno – obrazovnih', 'likovno- grafičkog'), kept. Čl. 4 to 7, 11, 12, 16, 19, 20, 23, 25, 28 and 32 have no "
    "heading.",
    "Amendment check (2026-12-22): 11/24 cites the law as 3/09 alone, so no act amended it between 2009 and 2024 (a bill of "
    "2019, Documents/2019/560/ of the Assembly's site, is not cited); the Ministry's media library lists no later act. Not "
    "verified against the gazette's registers after 2024 (login).",
    "Text as read (scripts/corpus/zzh_textbooks.py): the running header, the enacting clause above the title and the signature "
    "after the last article left out; printed lines joined into paragraphs and list items. Hyphens at line ends kept as the "
    "hyphen of a compound: likovno-grafički, likovno-grafičkog.",
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    folder = ROOT / "corpus" / base.JURISDICTION / SLUG
    raws = {name: base.fetch(name, folder / "raw", args.offline) for name in FILES}
    check_page_78(raws[JUSTICE])
    articles = split(other.transcription(TRANSCRIBED))
    check_sequence(articles)
    edits = json.loads((HERE / "amendments" / f"{base.JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    base.check_inserted(edits, {"11/24": base.amending_text(raws[AMENDING], AMENDMENT)})
    log = amend.apply(articles, edits)
    meta = {
        "title": TITLE, "jurisdiction": base.JURISDICTION, "rank": "law", "gazette": f"{base.GAZETTE} 3/09, 11/24",
        "source_urls": [FILES[n]["url"] for n in (BILL, JUSTICE, AMENDING)],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": NOTES + ["Edits applied: " + "; ".join(log) + "."],
        "published": {"issue": "3/09", "date": "2009-03-03", "source": f"the masthead of the issue's pages ('{MASTHEAD}')"},
    }
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        meta.update({k: previous[k] for k in ("norms_partial", "validity") if k in previous})
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {count_articles(articles)} articles; {len(log)} edits")
    return 0


if __name__ == "__main__":
    sys.exit(main())
