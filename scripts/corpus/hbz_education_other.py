#!/usr/bin/env python3
"""Ingests the preschool, adult education, recognition, education inspection and research laws of Kanton 10 /
Hercegbosanska županija (roadmap phase 5; MH-827).

  python3 scripts/corpus/hbz_education_other.py [--offline] [--only SLUG] [--dump SLUG]

The canton's education laws outside primary, secondary and higher education (hbz_education.py, MH-229), each in its
current version (corpus/sources/canton-10.md, "Kanton 10: preschool, adult education, recognition, education
inspection and research laws (MH-827)"):

  * Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji, Narodne novine HBŽ 8/09;
  * Zakon o obrazovanju odraslih, 1/17;
  * Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava, 11/06, with 5/09 applied by amend.py;
  * Zakon o prosvjetnoj inspekciji, 9/14, with 10/26 applied;
  * Zakon o znanstvenoistraživačkoj djelatnosti, 5/99.

Sources: the gazette pages the Ministry of Science, Education, Culture and Sport posts ('Propisi ministarstva'), PDFs
with a real text layer; the same pages are in the whole issues of the Government's archive. 10/26 is posted as two page
images (the 2026 issues need a subscription) and was transcribed by hand (scripts/corpus/transcribed/).

Reading. The issues set two columns; build_lines() joins lines by their place: a line at the column's edge continues
the paragraph above, an indented one starts a paragraph or list item. 9/14 does not indent its paragraphs, which it
numbers: there '(N)' at the edge starts a paragraph when N is the article's next number and a capital letter follows.
Division titles ('II. …' in capitals), numbered sub-titles ('1. …' before an article heading) and article titles in
parentheses go to part, section and heading. What the layout cannot settle is listed per act ("breaks": lines that
start a paragraph at the column's edge; "joins": lines beginning with a dash that continue the line above;
"splits": a paragraph or item printed inside a line). Line-end hyphens:
zdk_health.dehyphenate, with the words of the act's pages and of the other acts in corpus/.

5/99 is set in a Latin YU font (yu_font.decode: '`' ž, '~' č) except in places typed on another keyboard, where the
text layer gives code page 1250 letters read as 1252 ('ð' đ, 'è' č, 'æ' ć, 'È' Č); its list bullets are glyph B7 of
SymbolMT ('•'). Words it prints with a division hyphen left inside a line ('zna-nja') are joined, as listed.
"""
import argparse
import collections
import dataclasses
import datetime as dt
import functools
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import hbz_education  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import yu_font  # noqa: E402
import zdk_health  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402
from hbz_education_other_notes import AMENDMENT_CHECK, NOTES  # noqa: E402

JURISDICTION = "canton-10"
GAZETTE = "Narodne novine Hercegbosanske županije"
MINISTRY = "https://www.vladahbz.com/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/"
SCAN_10_26 = ("https://www.vladahbz.com/sadrzaj/slike/objave/2026/08/"
              "Zakon-o-izmjenama-i-dopunama-Zakona-o-prosvjetnoj-inspekciji.pdf")
TRANSCRIPT_10_26 = "canton-10-zakon-o-izmjenama-i-dopunama-zakona-o-prosvjetnoj-inspekciji-10-26.txt"

ACTS = {
    "zakon-o-predskolskom-odgoju-i-obrazovanju": {
        "title": "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji",
        "url": MINISTRY + "Zakon%20o%20pred%C5%A1kolskom%20odgoju%20i%20obrazovanju.pdf",
        "sha256": "b1160486e1bb8a7e00bd72f01a1fb5a5b85a212383f7b9657855fa3302fb2dbf",
        "issue": "8/09", "date": "2009-10-23", "masthead": "Str. 288 - Broj 8 NARODNE NOVINE 23. listopada 2009.",
        "start": ("ZAKON", "o predškolskom odgoju i obrazovanju u Her-", "cegbosanskoj županiji"), "expected": 82,
        "breaks": ["Prijavu za upis u sudski registar osnivač", "Rok iz stavka (2) ne odnosi se",
                   "Stručnim aktivom upravlja predsjednik", "(2) Mjerila, uvjete i načine osiguravanja"],
        "by_position": True, "divisions": ["odgojnoobra-zovne", "os-novnioj"], "compounds": ["odgojno-obrazovnog"],
    },
    "zakon-o-obrazovanju-odraslih": {
        "title": "Zakon o obrazovanju odraslih",
        "url": MINISTRY + "Zakon%20o%20obrazovanju%20odraslih.pdf",
        "sha256": "c1f58647f7e7ddc52d7496eb75976ad69c711511db7a08aecbc0cb1e4a4855f6",
        "issue": "1/17", "date": "2017-01-31", "masthead": "Str. 8 - Broj 1 31. siječnja 2017.",
        "start": ("ZAKON O OBRAZOVANJU ODRASLIH",), "expected": 43,
        "divisions": ["dono-siorganizator"], "joins": ["- djelatnost od posebnog"],
        "splits": [("čl. 2", "1) vještine predstavljaju"), ("čl. 2", "m) kompetencije su sposobnost"),
                   ("čl. 22", "(8)Naziv, sadržaj"), ("čl. 28", "b) broju kandidata")],
    },
    "zakon-o-nostrifikaciji-i-ekvivalenciji-obrazovnih-isprava": {
        "title": "Zakon o nostrifikaciji i ekvivalenciji obrazovnih isprava",
        "url": MINISTRY + "Zakon%20o%20nostrifikaciji%20i%20ekvivalenciji%20obrazovnih%20isprava.pdf",
        "sha256": "05f10cdd675f8210fe4e808fef71589f7a322f79f5ae1227a6268737717cd65a",
        "issue": "11/06", "date": "2006-10-16", "masthead": "Str. 334 - Broj 11 NARODNE NOVINE 16. listopada 2006.",
        "start": ("ZAKON", "o nostrifikaciji i ekvivalenciji obrazovnih is-", "prava"), "expected": 34,
        "by_position": True, "amendments": ["5/09"],
        "divisions": ["nos-trifakacije"],
    },
    "zakon-o-prosvjetnoj-inspekciji": {
        "title": "Zakon o prosvjetnoj inspekciji",
        "url": MINISTRY + "Zakon%20o%20prosvjetnoj%20inspekciji.pdf",
        "sha256": "d85176e1f740942cec6b342e339a1c5ef349505a04ebf29ec24d67d037ecd07c",
        "issue": "9/14", "date": "2014-06-27", "masthead": "27. lipnja 2014. NARODNE NOVINE Str. 671 - Broj 9",
        "start": ("ZAKON", "o prosvjetnoj inspekciji"), "expected": 38, "amendments": ["10/26"],
        "divisions": ["izuze-tu"], "compounds": ["odgojno-obrazovnim", "odgojno-obrazovnih", "odgojno-obrazovnoj"],
        "splits": [("čl. 15", "(2) Ako se naredba")], "joins": ["- članak 30. stavak (2) ovoga Zakona,"],
    },
    "zakon-o-znanstvenoistrazivackoj-djelatnosti": {
        "title": "Zakon o znanstvenoistraživačkoj djelatnosti",
        "url": MINISTRY + "Zakon%20o%20znanstveno%20istra%C5%BEiva%C4%8Dkoj%20djelatnosti.pdf",
        "sha256": "b8520f267e186b9a22f713b2ac92cdfb3f83728df2b3cde414e4e3d2f587abc8",
        "issue": "5/99", "date": "1999-05-10", "masthead": "10. svibnja 1999. NARODNE NOVINE Str. 157 - Broj 5",
        "start": ("ZAKON", "o znanstvenoistraživačkoj djelatnosti"), "expected": 48,
        "by_position": True, "yu": True, "divisions": ["savjet-nikom", "namjen-jana"],
        "inline": ["istraži-vačko", "mo-gu", "obavlja-ju", "objav-ljivanje", "odgovara-jućem", "povjere-nstvima",
                   "završa-vanje", "zna-nja", "znan-stven", "znanstve-noistraživački"],
    },
}

HEADING = re.compile(r"^Članak\.? ([\dl]+)\.?$")
DIVISION = re.compile(r"^[IVX]+\. [A-ZČĆŽŠĐ]{3}")
SUBTITLE = re.compile(r"^\d{1,2}\. [A-ZČĆŽŠĐ]")
CAPITALS = re.compile(r"^[A-ZČĆŽŠĐ ,.\]^-]+$")
ITEM = re.compile(r"^(?:[a-zčćđšž]{1,2}\)|\([a-zčćđšž]\)|\d{1,2}\.|[-–•])\s?\S")
NUMBERED = re.compile(r"^\(([\dl]+)\)\s?")
RUNNING = re.compile(r"^(?:(?:Str\. \d+ - Broj \d+)?\s*(?:\d+\. [a-zčćđšž]+ \d{4}\.)?\s*(?:NARODNE NOVINE)?\s*"
                     r"(?:Str\. \d+ - Broj \d+)?\s*(?:\d+\. [a-zčćđšž]+ \d{4}\.)?|HERCEGBOSANSKE ŽUPANIJE)$")
MIXED = str.maketrans({"è": "č", "æ": "ć", "ð": "đ", "È": "Č", "Æ": "Ć", "·": "•"})


@functools.lru_cache(maxsize=1)
def corpus_words() -> "collections.Counter":
    """hbz_health.corpus_words without this recipe's own acts, so that a second run reads what the first one did:
    every word of the other cantonal acts in corpus/, lower case, and under '#' each part of a hyphenated word; a
    hyphenated word whose joined form is printed more often is left out as a whole."""
    tokens: collections.Counter = collections.Counter()
    for path in sorted((ROOT / "corpus").glob("canton-*/*/articles.jsonl")):
        if path.parent.parent.name == JURISDICTION and path.parent.name in ACTS:
            continue
        for line in path.read_text(encoding="utf8").splitlines():
            for paragraph in json.loads(line)["paragraphs"]:
                tokens.update(token.strip(zdk_health.PUNCTUATION).lower() for token in paragraph.split())
    words: collections.Counter = collections.Counter()
    for token, n in tokens.items():
        if "-" not in token.strip("-") or tokens[token.replace("-", "")] <= n:
            words[token] += n
        for part in token.split("-"):
            words["#" + part] += n
    return words


def fetch(slug: str, offline: bool) -> bytes:
    path = ROOT / "corpus" / JURISDICTION / slug / "raw" / f"{slug}.pdf"
    if not (offline and path.exists()):
        request = urllib.request.Request(ACTS[slug]["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=180) as r:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(r.read())
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != ACTS[slug]["sha256"]:
        raise SystemExit(f"{slug}: SHA-256 {digest}, not {ACTS[slug]['sha256']}: the file changed")
    return data


def read_pages(raw: bytes, act: dict) -> list:
    pages = pdf_text.page_lines(raw, skip_white=True)
    if act.get("yu"):
        pages = [(b, t, [dataclasses.replace(line, text=yu_font.decode(line.text).translate(MIXED)) for line in lines])
                 for b, t, lines in pages]
    return pages


def page_body(pages: list, dropped: list[str]) -> list[tuple[float, str]]:
    """(indent from the column's edge, text) of every line; the running header (the first lines of a page) dropped."""
    out = []
    for _bottom, _top, lines in pages:
        right = [line.x0 for line in lines if 305 < line.x0 < 322]
        edges = (min(57.0, 57.0), min(right) if right else 315.0)
        high = max((line.y for line in lines), default=0) - 24
        for line in lines:
            if line.y > high and RUNNING.match(line.text.strip()):
                dropped.append(line.text)
                continue
            out.append((line.x0 - edges[0 if line.x0 < 300 else 1], line.text.strip()))
    return out


def cut(body: list[tuple[float, str]], act: dict) -> list[tuple[float, str]]:
    n = len(act["start"])
    starts = [i for i in range(len(body)) if tuple(t for _, t in body[i:i + n]) == act["start"]]
    if len(starts) != 1:
        raise SystemExit(f"{act['title']}: title found {len(starts)} times")
    body = body[starts[0] + n:]
    end = next(i for i, (_, t) in enumerate(body) if t == "Bosna i Hercegovina")
    return body[:end]


def build_lines(body: list[tuple[float, str]], act: dict) -> tuple[list[tuple[str, str]], list]:
    """[(kind, text)], kind one of article, part, section, heading, paragraph, item; and the line-end hyphens."""
    out: list[tuple[str, str]] = []
    hyphens: list[tuple[str, str]] = []
    breaks = list(act.get("breaks", ()))
    number = 0          # the last printed paragraph number in the article

    def add(text: str) -> None:
        kind, old = out[-1]
        out[-1] = (kind, usk.join(old, text, hyphens))

    for i, (indent, text) in enumerate(body):
        kind = out[-1][0] if out else ""
        soon = any(HEADING.match(t) for _, t in body[i + 1:i + 5])
        m = NUMBERED.match(text)
        n = int(m.group(1).replace("l", "1")) if m else 0
        if HEADING.match(text):
            out.append(("article", HEADING.match(text).group(1).replace("l", "1")))
            number = 0
        elif DIVISION.match(text) and soon:
            out.append(("part", text))
        elif SUBTITLE.match(text) and soon and not text.endswith((".", ",", ";")) and kind != "article":
            out.append(("section", text))
        elif kind in ("part", "section"):
            add(text)
        elif kind == "article" and text.startswith("("[:1]) and not m:
            out.append(("heading", text))
        elif kind == "heading" and out[-1][1].count("(") > out[-1][1].count(")"):
            add(text)
        elif kind in ("article", "heading"):
            out.append(("paragraph", text))
            number = n
        elif any(text.startswith(b) for b in breaks):
            breaks = [b for b in breaks if not text.startswith(b)]
            out.append(("paragraph", text))
        elif m and n == number + 1 and re.match(r"[A-ZČĆŽŠĐ]", text[m.end():]):
            out.append(("paragraph", text))
            number = n
        elif any(text.startswith(j) for j in act.get("joins", ())):
            add(text)
        elif indent > 5 and ITEM.match(text) and not out[-1][1].endswith(("članka", "stavka", "od")):
            out.append(("item", text))
        elif indent > 5 and indent < 22 and re.match(r"[A-ZČĆŽŠĐ]", text) and not (kind == "item" and indent > 25) \
                and re.search(r"[.:;!,]$|[a-zčćđšž]$|\)$", out[-1][1]) and not act.get("numbered_only"):
            out.append(("paragraph", text))
        else:
            add(text)
    if breaks:
        raise SystemExit(f"{act['title']}: breaks not found: {breaks}")
    return out, hyphens


def structure(lines: list[tuple[str, str]]) -> list[dict]:
    articles: list[dict] = []
    part = section = ""
    for kind, text in lines:
        if kind == "part":
            part, section = text, ""
        elif kind == "section":
            section = text
        elif kind == "article":
            article = {"article": f"čl. {text}"}
            if part:
                article["part"] = part
            if section:
                article["section"] = section
            articles.append(article | {"paragraphs": []})
        elif kind == "heading":
            paragraphs = articles[-1].pop("paragraphs")
            articles[-1] |= {"heading": text, "paragraphs": paragraphs}
        elif kind == "paragraph":
            articles[-1]["paragraphs"].append(text)
        else:
            articles[-1]["paragraphs"][-1] += "\n" + text
    return articles


def act_articles(slug: str, offline: bool) -> tuple[list[dict], dict]:
    act = ACTS[slug]
    dropped: list[str] = []
    pages = read_pages(fetch(slug, offline), act)
    lines, hyphens = build_lines(cut(page_body(pages, dropped), act), act)
    text = "\n".join(t for _, t in lines).replace(pdf_text.SOFT_HYPHEN, "")
    for old in act.get("inline", ()):       # a division hyphen left inside a printed line
        if old not in text:
            raise SystemExit(f"{slug}: {old!r} not found")
        text = text.replace(old, old.replace("-", ""))
    hyphens = [(a, b) for a, b in hyphens]
    for old in act.get("inline", ()):
        new = old.replace("-", "")
        hyphens = [(a.replace(old, new), b.replace(old, new)) for a, b in hyphens]
    words = zdk_health.inline_words(pages) + corpus_words()
    joined, divisions, compounds = zdk_health.dehyphenate(text.split("\n"), hyphens, words, act)
    lines = [(kind, t) for (kind, _), t in zip(lines, joined, strict=True)]
    # 1/17 types the paragraph number (1) with a small L in čl. 22 and 42
    articles = structure([(kind, re.sub(r"^\(l\)", "(1)", t)) for kind, t in lines])
    for ident, old in act.get("splits", ()):    # a paragraph or item printed inside a line
        entry = next(a for a in articles if a["article"] == ident)
        hits = [i for i, p in enumerate(entry["paragraphs"]) if p.count(" " + old) == 1]
        if len(hits) != 1:
            raise SystemExit(f"{slug} {ident}: split {old!r}: {len(hits)} places")
        before, after = entry["paragraphs"][hits[0]].split(" " + old)
        entry["paragraphs"][hits[0]:hits[0] + 1] = (
            [before, old + after] if NUMBERED.match(old) else [before + "\n" + old + after])
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles; {problems}")
    return articles, {"divisions": divisions, "compounds": compounds, "dropped": len(dropped)}


def amending_text(number: str, offline: bool) -> str:
    if number == "10/26":
        lines = (HERE / "transcribed" / TRANSCRIPT_10_26).read_text(encoding="utf8").splitlines()
        return " ".join(line for line in lines if not line.startswith(("#", "===")))
    slug = "zakon-o-nostrifikaciji-i-ekvivalenciji-obrazovnih-isprava"
    act = {"title": "Zakon o izmjenama i dopunama Zakona o nostrifikaciji (5/09)",
           "start": ("ZAKON", "o izmjenama i dopunama Zakona o nostrifika-", "ciji i ekvivalenciji obrazovnih isprava")}
    pages = read_pages(fetch(slug, offline), act)
    lines, hyphens = build_lines(cut(page_body(pages, []), act), act)
    words = zdk_health.inline_words(pages) + corpus_words()
    return " ".join(zdk_health.dehyphenate([t for _, t in lines], hyphens, words, act)[0])


def build(slug: str, offline: bool, dump: bool) -> None:
    act = ACTS[slug]
    articles, report = act_articles(slug, offline)
    log: list[str] = []
    numbers = act.get("amendments", [])
    if numbers and not dump:
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        # 10/26 names a paragraph by its number and quotes most texts without it
        bare = [e | {"text": NUMBERED.sub("", e["text"])} if "text" in e else e for e in edits]
        bare = [e | {"old": "", "new": e["new"][len(e["old"]):]}
                if e["op"] == "replace" and e["new"].startswith(e["old"]) else e for e in bare]
        hbz_education.check_inserted(bare, {n: amending_text(n, offline) for n in numbers})
        log = amend.apply(articles, edits)
    if dump:
        for a in articles:
            print(a["article"], "|", a.get("part", ""), "|", a.get("section", ""), "|", a.get("heading", ""))
            print("\n".join("    " + p.replace("\n", "\n        ") for p in a["paragraphs"]))
        print(report, file=sys.stderr)
        return
    meta = {
        "title": act["title"], "jurisdiction": JURISDICTION, "rank": "law",
        "gazette": f"{GAZETTE} " + ", ".join([act["issue"], *numbers]),
        "published": {"issue": act["issue"], "date": act["date"],
                      "source": f"the running header of the issue's pages ('{act['masthead']}')"},
        "source_urls": [act["url"]] + ([SCAN_10_26] if "10/26" in numbers else []),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": not numbers,
    }
    if not numbers:
        meta["consolidation"] = {"status": "as_published", "by": f"{GAZETTE} {act['issue']}",
                                 "by_bs": f"{GAZETTE} {act['issue']}", "evidence": f"As published in {act['issue']}"}
    meta["articles"] = count_articles(articles)
    if act.get("by_position"):
        meta["paragraphs_by_position"] = True
    meta["notes"] = NOTES[slug] + [
        "Text as extracted (scripts/corpus/hbz_education_other.py) from the text layer of the gazette pages the "
        "Ministry of Science, Education, Culture and Sport posts (Ministarstvo znanosti, prosvjete, kulture i športa, "
        "'Propisi ministarstva'; SHA-256 " + act["sha256"][:12] + "…): lines joined by their indents, running headers "
        "dropped, the enacting clause above the title and the signature block below the last article left out. "
        "Hyphens at line ends: a word divided there is joined where its joined form is printed inside a line of these "
        "pages or of the other acts in corpus/ and the hyphenated one is not, otherwise as read in its sentence; "
        f"compounds kept ({len(report['compounds'])}): " + (", ".join(report["compounds"]) or "none")
        + f"; words joined: {len(report['divisions'])}.",
        AMENDMENT_CHECK]
    if log:
        meta["notes"].append("Edits applied: " + "; ".join(log) + ".")
    folder = ROOT / "corpus" / JURISDICTION / slug
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        meta |= {k: previous[k] for k in ("norms_partial", "validity") if k in previous}
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{slug}: {count_articles(articles)} articles; {len(log)} edits")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the files in each act's raw/ folder")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", choices=sorted(ACTS), help="print the act's articles instead of writing them")
    args = parser.parse_args()
    for slug in [args.dump or args.only] if args.dump or args.only else ACTS:
        build(slug, args.offline, bool(args.dump))
    return 0


if __name__ == "__main__":
    sys.exit(main())
