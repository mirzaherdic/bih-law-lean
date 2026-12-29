#!/usr/bin/env python3
"""Ingests the RS laws on scientific research and technological development and on innovation (MH-3002).

  python3 scripts/corpus/rs_research.py [--offline] [--compare]

  zakon-o-naucnoistrazivackoj-djelatnosti-i-tehnoloskom-razvoju   6/12, amended 33/14, 66/18, 84/19
  zakon-o-inovacionoj-djelatnosti-republike-srpske                62/25

The University of East Sarajevo posts the gazette pages of every one of these laws and an unofficial consolidation of the
first ("Zakoni", ues.rs.ba). The text of 6/12 is its gazette page, whose text layer spaces the words into syllables ("За кон
о на уч но"). Every letter and mark is the gazette's; only the word spaces and line breaks come from a clean Latin copy of
the same law (oikosinstitut.org), aligned with the page article by article (respace). The run stops if the result is not the
gazette page once spaces and hyphens are left out. The amending laws are applied by amend.py from
amendments/rs-<slug>.json; every text they insert is looked up in the gazette text (84/19 is a scan: its transcription in
transcribed/). --compare prints where the result differs from the University's consolidation. Python 3 standard library only.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, split_articles  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402
from rs_zoup import latin  # noqa: E402

UES = "https://www.ues.rs.ba/wp-content/uploads/"
RESEARCH = "zakon-o-naucnoistrazivackoj-djelatnosti-i-tehnoloskom-razvoju"
INNOVATION = "zakon-o-inovacionoj-djelatnosti-republike-srpske"
AMENDING = "Измјене-и-допуне-Закона-о-научноистраживачкој-дјелатности-и-технолошком-развоју"
SOURCES = {
    RESEARCH: {
        "06-12.pdf": UES + "2020/10/Закон-о-научноистраживачкој-дјелатности-и-технолошком-развоју-26.01.2012..pdf",
        "33-14.pdf": UES + f"2020/10/1.1.-{AMENDING}-30.04.2014..pdf",
        "66-18.pdf": UES + f"2020/10/1.2.-{AMENDING}-17.07.2018..pdf",
        "84-19.pdf": UES + f"2020/10/1.3.-{AMENDING}-10.10.2019..pdf",
        "33-14-ministry.pdf": UES + "2017/10/uis-zakon-o-izmjenama-i-dopunama-zakona-o-naucnoistrazivackoj-djelatnosti-i-"
                                    "tehnoloskom-razvoju.pdf",
        "consolidated.pdf": UES + "2020/10/Закон-о-научно-истраживачкој-дјелатности-неслужбени-пречишћени-текст.pdf",
        "06-12-latin.pdf": "http://oikosinstitut.org/wp-content/uploads/2016/11/zakon_o_nausnoistrazivackoj_djelatnosti.pdf",
    },
    INNOVATION: {"62-25.pdf": UES + "2025/09/2.-Zakon-o-inovacionoj-djelatnosti-RS-SG-62-25-2.pdf"},
}
HEADING = re.compile(r"(?=^(?:Члан|Član) \d+\.\s*$)", re.M)
RUNNING = re.compile(r"^.*СЛУ ?ЖБЕ ?НИ ГЛА ?СНИК РЕ ?ПУ ?БЛИ ?КЕ СРП ?СКЕ.*Број.*\n", re.M)


def text_of(slug: str, name: str) -> str:
    raw = (ROOT / "corpus/rs" / slug / "raw" / name).read_bytes()
    return "\n".join(pdf_lines(raw, ARTICLE)) + "\n"


def download(offline: bool) -> None:
    for slug, files in SOURCES.items():
        for name, url in files.items():
            path = ROOT / "corpus/rs" / slug / "raw" / name
            if offline and path.exists():
                continue
            path.parent.mkdir(parents=True, exist_ok=True)
            request = urllib.request.Request(urllib.parse.quote(url, safe=":/%"), headers={"User-Agent": USER_AGENT})
            with urllib.request.urlopen(request, timeout=60) as response:
                path.write_bytes(response.read())


def squeeze(text: str) -> str:
    return re.sub(r"[\s\u00ad–-]", "", text)


def key(char: str) -> str:
    return latin(char).lower()


def respace(page: str, copy: str) -> str:
    """The page's letters and marks with the copy's spaces, hyphens and line breaks (both are one article)."""
    letters = [c for c in page if squeeze(c)]
    units, gaps, gap = [], [], ""     # the copy's letters (nj, lj, dž as one) and what stands before each
    i = 0
    while i < len(copy):
        c = copy[i]
        if not squeeze(c):
            gap += c
            i += 1
            continue
        pair = copy[i:i + 2]
        size = 2 if pair.lower() in ("nj", "lj", "dž") else 1
        units.append(copy[i:i + size].lower())
        gaps.append(gap)
        gap = ""
        i += size
    keys = [key(c) for c in letters]
    out = [""] * len(letters)
    for op, a1, a2, b1, b2 in difflib.SequenceMatcher(None, keys, units, autojunk=False).get_opcodes():
        if op == "delete":
            word = "".join(letters[a1:a2])
            if word == "се":            # a word the copy puts elsewhere
                out[a1] = " "
            continue
        for k in range(min(a2 - a1, b2 - b1)):
            out[a1 + k] = gaps[b1 + k]
        if op == "insert" and a1 < len(letters) and any(gaps[b1:b2]):
            out[a1] = "\n" if any("\n" in g for g in gaps[b1:b2]) else " "
    return "".join(g + c for g, c in zip(out, letters))


# Spaces the alignment cannot place, because the copy words the passage otherwise: (as aligned, as read on the page).
SPACES = [
    ("у везиса истраживачким", "у вези са истраживачким"),
    ("капацитета зас провођење", "капацитета за спровођење"),
    ("Јавне установеАкадемска", "Јавне установе Академска"),
    ("т. а), б), г) и\nд) овог члана", "т. а), б), г) и д) овог члана"),
    ("х резултата.\nОсновна истраживања откривају", "х резултата. Основна истраживања откривају"),
    ("еђеног циља.\nПримијењена истраживања су, према", "еђеног циља. Примијењена истраживања су, према"),
    ("(у даљем тексту:\nКомисија)", "(у даљем тексту: Комисија)"),
]
LOOKALIKES = str.maketrans("aeopcxyjABEKMHOPCTXJ", "аеорсхујАВЕКМНОРСТХЈ")


def cyrillic_words(text: str) -> str:
    """Latin letters of the same shape inside Cyrillic words read as Cyrillic (corpus/README.md)."""
    def fix(match: re.Match) -> str:
        word = match[0]
        return word.translate(LOOKALIKES) if re.search("[Ѐ-ӿ]", word) else word
    return re.sub(r"[^\W\d_]+", fix, text)


def replaced(text: str, pairs: list[tuple[str, str]]) -> str:
    for old, new in pairs:
        if text.count(old) != 1:
            raise SystemExit(f"{old!r} found {text.count(old)} times")
        text = text.replace(old, new)
    return text


def research_base() -> list[dict]:
    page = text_of(RESEARCH, "06-12.pdf")
    page = RUNNING.sub("", page[page.index("ЗА КОН\n"):page.index("Број: 01-2009")])
    copy = text_of(RESEARCH, "06-12-latin.pdf")
    copy = copy[:copy.rindex("Broj: 01-2009")]
    pages, copies = HEADING.split(page), HEADING.split(copy)
    if len(pages) != len(copies) or len(pages) != 116:
        raise SystemExit(f"articles: page {len(pages) - 1}, copy {len(copies) - 1}")
    text = "".join(respace(a, b).strip() + "\n" for a, b in zip(pages, copies))
    # a list item the copy prints on the line of the one before it
    text = re.sub(r"(?<=[,;и]) (?=[ђжљњћ]\) (?!овог))", "\n", text)
    text = replaced(text, SPACES)
    if squeeze(text) != squeeze(page):
        raise SystemExit("6/12: the text is not the gazette page")
    text = re.sub(r"^([IVX]+) (?=[А-ЯЂЈЉЊЋЏ]{3})", r"\1 - ", text, flags=re.M)
    return split_articles(cyrillic_words(text).splitlines())


def amending_texts() -> dict[str, str]:
    from shifted_cyrillic import decode  # noqa: PLC0415
    gazette = decode(text_of(RESEARCH, "33-14.pdf"))
    first = gazette[gazette.index("број 6/12), у члану 17."):gazette.index("Број: 01-557/14")]
    second = text_of(RESEARCH, "66-18.pdf")
    second = second[second.index("бр. 6/12 и 33/14) у члану 2."):second.index("Број: 02/1-021-744/18")]
    third = (HERE / "transcribed/rs-research-84-19.txt").read_text(encoding="utf8")
    return {"33/14": RUNNING.sub("", first), "66/18": RUNNING.sub("", second), "84/19": third}


def loose(text: str) -> str:
    text = re.sub(r"\b[ao]\b", lambda m: m[0].translate(LOOKALIKES), text)   # 66/18 čl. 22: 'правилнике o: a)' in Latin
    return re.sub(r"[\W_]", "", cyrillic_words(text)).lower()


def check_insertions(edits: list[dict]) -> None:
    """Every text an edit puts in is in the amending law, letter for letter, but for the words that stay around it."""
    texts = {act: loose(text) for act, text in amending_texts().items()}
    for edit in edits:
        act = edit["by"].split()[0]
        if edit["op"] == "replace":
            old, new = (re.findall(r"\w+|\W", edit[k]) for k in ("old", "new"))
            matcher = difflib.SequenceMatcher(None, old, new, autojunk=False)
            pieces = ["".join(new[j1:j2]) for op, _, _, j1, j2 in matcher.get_opcodes()
                      if op in ("insert", "replace")]
            if edit["by"] == "84/19 čl. 14":
                pieces = []
        else:
            pieces = [edit.get("text", "")] + edit.get("paragraphs", []) + edit.get("article", {}).get("paragraphs", [])\
                if edit["op"] == "insert_article" else [edit.get("text", "")] + edit.get("paragraphs", [])
        for piece in pieces:
            for line in piece.replace("V - ", "").replace("(брисано)", "").split("\n"):
                found = loose(re.sub(r"^\(1\) (?=Резултати)", "", line))
                if found and found not in texts[act]:
                    raise SystemExit(f"{edit['by']} {edit.get('article')}: not in {act}: {line[:90]!r}")


def compare(articles: list[dict]) -> None:
    """The differences from the University's unofficial consolidation, word by word."""
    parts = HEADING_ANY.split(cyrillic_words(text_of(RESEARCH, "consolidated.pdf")))
    theirs = {"čl. " + latin(parts[i]): parts[i + 1] for i in range(1, len(parts), 2)}
    for article in articles:
        ours = re.findall(r"\w+", " ".join(article["paragraphs"]))
        other = re.findall(r"\w+", theirs.pop(article["article"], ""))
        for op, a1, a2, b1, b2 in difflib.SequenceMatcher(None, ours, other, autojunk=False).get_opcodes():
            if op != "equal":
                print(article["article"], op, " ".join(ours[max(0, a1 - 2):a1]), "| ours:", " ".join(ours[a1:a2])[:200],
                      "| theirs:", " ".join(other[b1:b2])[:200])
    print("left:", list(theirs))


HEADING_ANY = re.compile(r"^Члан (\d+[а-я]?)\.\s*$", re.M)


def innovation() -> list[dict]:
    text = text_of(INNOVATION, "62-25.pdf")
    text = text[text.index("ЗАКОН\nО ИНОВАЦИОНОЈ"):text.index("Број: 02/1-021-840/25")]
    # words and sentences the text layer breaks at a column's or a page's end; the ligature of 'spin-off'
    text = replaced(RUNNING.sub("", text), [
        ("закљу-\nчити", "закључити"), ("међу-\nнародне", "међународне"), ("коришћење\nзнања", "коришћење знања"),
        ("spin-oﬀ )", "spin-off)")])
    return split_articles(cyrillic_words(text).splitlines())


def write(slug: str, meta: dict, articles: list[dict]) -> None:
    base = ROOT / "corpus/rs" / slug
    old = json.loads((base / "meta.json").read_text(encoding="utf8")) if (base / "meta.json").exists() else {}
    stamp = old.get("fetched_at") or dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    body = {"title": meta["title"], "jurisdiction": "rs", "rank": "law", "gazette": meta["gazette"],
            "published": meta["published"], "source_urls": list(SOURCES[slug].values()), "fetched_at": stamp,
            "consolidated": False, "articles": sum(a["article"].startswith("čl.") for a in articles),
            "notes": meta["notes"]}
    (base / "meta.json").write_text(json.dumps(body, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (base / "articles.jsonl").open("w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"rs/{slug}: {body['articles']} articles")


ACT_LIST = "act list of Službeni glasnik Republike Srpske (gazette_toc.py, online.slglasnik.org): "
META = {
    RESEARCH: {
        "title": "Закон о научноистраживачкој дјелатности и технолошком развоју",
        "gazette": "Službeni glasnik Republike Srpske 6/12, 33/14, 66/18, 84/19",
        "published": {"issue": "6/12", "date": "2012-01-26", "source": ACT_LIST + "'006/2012 [26. јануар 2012.]'"},
        "notes": [
            "Not an official consolidated text: the law of 15 December 2011 (6/12, Број: 01-2009/11) with 33/14 (30 April "
            "2014), 66/18 (17 July 2018) and 84/19 (10 October 2019) applied by hand (MH-3002), edit by edit in "
            "scripts/corpus/amendments/rs-zakon-o-naucnoistrazivackoj-djelatnosti-i-tehnoloskom-razvoju.json, rebuilt by "
            "scripts/corpus/rs_research.py. Each law entered into force on the eighth day after publication.",
            "Sources: the gazette pages of all four laws, posted by the University of East Sarajevo (ues.rs.ba, page 'Zakoni'). "
            "6/12: every letter and mark is the gazette page's; its text layer spaces words into syllables, so the word spaces, "
            "hyphens and line breaks come from a Latin copy of the same law (oikosinstitut.org). The two differ in about 80 "
            "letters, words or commas, and the gazette is followed. 33/14 and 66/18: text layer. 84/19: no text layer, "
            "transcribed by eye (scripts/corpus/transcribed/rs-research-84-19.txt). Every inserted text was found in the "
            "amending law letter for letter. Latin letters of the same shape inside Cyrillic words are read as Cyrillic.",
            "Compared word by word with the University's 'Неслужбени пречишћени текст' (rs_research.py --compare). It agrees "
            "but for small wordings of 6/12 (plural verbs in čl. 32-34, 39, 45, 47, 51, 52, 90 and the like), where it has the "
            "words of the Latin copy and not those of the gazette page, and its own typing slips. No amendment is read "
            "otherwise there.",
            "How the amendments were read. 33/14 čl. 21, 66/18 čl. 12 and 84/19 čl. 23 leave the 'и' and commas of the lists as "
            "they stood, except where a deletion took the 'и' with it. 84/19 čl. 14 deletes the word 'научноистраживачка' in "
            "čl. 63-68: read as the word before 'организација' and 'установа'; 'обављање научноистраживачке дјелатности' in "
            "čl. 64 st. 1 stays, as in the new čl. 62 st. 1 and in the University's text. 84/19 čl. 9 deletes 'удружење' in "
            "čl. 30 st. 1, with the comma before it. Čl. 34 and 40 keep the number '(1)' of their only paragraph.",
            "References left behind by the amendments, kept as published: čl. 59 st. 1 cites čl. 57 st. 3, which 84/19 deleted; "
            "čl. 112 tač. а cites čl. 7 st. 2 (now st. 3), tač. н čl. 62 st. 2 (now st. 3), tač. о čl. 91 st. 3 (now st. 4); "
            "čl. 112 tač. м still says 'центра изузетних вриједности'. 'Овог закона' in čl. 70 st. 8, 110а, 112а and 112б means "
            "the amending law that added them.",
            "Act lists of Službeni glasnik Republike Srpske 2012-2026 (gazette_toc.py --gaz"
            "ette rs, read 2026-12-29; not conclusive: 2012/050, 080, 108, 2014/039, 105, 2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104): no other law on this act. "
            "Decisions of the Constitutional Court of Republika Srpska were not searched for.",
            "Deleted articles read '(брисано)': čl. 19, 36, 38, 58, 93, 94, 109. Čl. 114 repealed the law on scientific research "
            "48/02, 63/02, 97/04, 68/07, 13/10, which is not ingested.",
        ],
    },
    INNOVATION: {
        "title": "Закон о иновационој дјелатности Републике Српске",
        "gazette": "Službeni glasnik Republike Srpske 62/25",
        "published": {"issue": "62/25", "date": "2025-07-18",
                      "source": "page header of the issue ('Број 62 18.7.2025.') on the copy at ues.rs.ba"},
        "notes": [
            "The original law of 3 July 2025 (62/25, act 1496, Број: 02/1-021-840/25), in force on the eighth day after "
            "publication (čl. 43). It repeals nothing. No amendment in the act lists 2025-2026, every issue read "
            "(gazette_toc.py --gazette rs, 2026-12-29; MH-3002).",
            "Source: the gazette page with a text layer, posted by the University of East Sarajevo (ues.rs.ba, page 'Zakoni'); "
            "recipe scripts/corpus/rs_research.py. Latin letters of the same shape inside Cyrillic words ('Члaн 21') are read "
            "as Cyrillic; words broken at a column's end were joined.",
        ],
    },
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--compare", action="store_true", help="compare with the University's consolidation")
    args = parser.parse_args()
    download(args.offline)
    articles = research_base()
    edits = json.loads((HERE / "amendments" / f"rs-{RESEARCH}.json").read_text(encoding="utf8"))
    check_insertions(edits)
    amend.apply(articles, edits)
    if args.compare:
        compare(articles)
    write(RESEARCH, META[RESEARCH], articles)
    write(INNOVATION, META[INNOVATION], innovation())
    return 0


if __name__ == "__main__":
    sys.exit(main())
