#!/usr/bin/env python3
"""Ingests the education laws of Bosansko-podrinjski kanton Goražde (roadmap phase 5; MH-184, MH-759) from Službene novine
Bosansko-podrinjskog kantona Goražde.

  python3 scripts/corpus/bpk_education.py [--offline] [--only SLUG]

The canton's laws on primary, secondary, higher, preschool and adult education, each in its current version:

  * Zakon o osnovnom odgoju i obrazovanju, 5/16 (item 270, Serbian edition), with the amending laws 9/20 (item 562),
    8/23 (item 587) and 6/25 (item 494) applied by amend.py;
  * Zakon o srednjem obrazovanju i odgoju, 10/11 (item 431), with the amending laws 5/16 (item 272, Serbian edition),
    9/20 (item 564), 4/24 (item 424) and 6/25 (item 496) applied by amend.py;
  * Zakon o visokom obrazovanju, 3/26 (item 167), as published (no amending act);
  * Zakon o predškolskom odgoju i obrazovanju, 15/09 (item 1329, Bosnian), with the amending law 7/14 (item 316,
    Croatian) applied by amend.py (MH-759);
  * Zakon o obrazovanju odraslih, 5/15 (item 264, Serbian), with the amending laws 12/19 (item 502, Serbian) and 7/26
    (item 628, Bosnian) applied by amend.py (MH-759).

Službene novine Bosansko-podrinjskog kantona Goražde prints each act in one or more of the canton's official languages:
10/11, 9/20, 8/23, 4/24 and 3/26 print these laws in Serbian only, in Cyrillic; 5/16 prints the primary law and the
amendment of the secondary law in Serbian and then in Bosnian ('(српски језик)', '(босански језик)' in its table of
contents); 6/25 prints its two laws in Croatian only, in Latin. The Serbian edition is read throughout, so that each
act is in one script except the two articles 6/25 adds (corpus/README.md: inserted text keeps the amendment's wording).

Source: the whole issues the Government of the canton posts on bpkg.gov.ba ('Službene novine BPK Goražde', one PDF
per issue). The recipe

  1. reads the issue's text layer (usk_education.joined_lines: lines joined into paragraphs, every hyphen at a line
     end kept and recorded) and reads Latin look-alike letters that the gazette types inside Cyrillic words ('Зaкoн',
     'Члaн'; 9/20 sets most of its text so) as Cyrillic (look_alikes);
  2. cuts the act from its title ('З А К О Н' and the title words) to the signature ('Број:');
  3. drops the issue's masthead lines, rejoins lines that the layout step broke at a column or page end
     (usk_education.rejoin with tk_education's transliterating rules) and decides every hyphen at a line end: the
     gazette divides words at line ends ('об-' / 'разовања') and also breaks compounds after their hyphen
     ('одгојно-' / 'образовни'); a hyphen is kept where the issue prints the same compound with its hyphen inside a
     line, dropped where it prints the joined word inside a line, and otherwise decided by the act's lists
     "compounds" and "divided" (read on the page); any hyphen left undecided stops the run;
  4. splits the act with fetch_act.split_articles (an article lettered in Cyrillic, 'Члан 26а.', has the Latin id
     'čl. 26a'), applies the edit list (scripts/corpus/amendments/canton-bosansko-podrinjski-<slug>.json), checking
     that every text an edit inserts is in the amending act it names, and writes
     corpus/canton-bosansko-podrinjski/<slug>/{meta.json,articles.jsonl}.

--offline uses the issues already in each act's raw/ folder.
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
import tk_education as tk  # noqa: E402  (patches usk_education.broken to read Cyrillic lines transliterated)
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-bosansko-podrinjski"
GAZETTE_NAME = "Službene novine Bosansko-podrinjskog kantona Goražde"
LISTING = "https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/"

# Each issue: its file on bpkg.gov.ba (the listing links it as '…/ocms/../media/images/…'), its date and masthead
# (the first page: 'Година XIX– Брoj 5' and the date line printed on every page), and the SHA-256 of the file read.
ISSUES = {
    "15/09": ("https://www.bpkg.gov.ba/dokumenti/sluzbene_novine/2009/novine-15-09.pdf", "2009-12-29",
              "Godina XII–Broj 15, 29.decembar/prosinac 2009.",
              "04bdf40404d99a7918944ab37b4817e79f71eba008ff6c008af0d3fc0ef1aa15"),
    "7/14": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-07-14.pdf", "2014-04-30",
             "Godina XVII–Broj 7, 30.april/travanj 2014.",
             "957d0acd88a0466a19ca54db1dc717085542991f4bef3f52c18b3311bdb22a23"),
    "5/15": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-5-151.pdf", "2015-05-13",
             "Година XVIII– Брoj 05, 13. мај /свибањ 2015.",
             "cc6c7504809b58c0f6a2e05d01af0caa8871eb24f21479cb088696dc33acf7b1"),
    "12/19": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-12-19.pdf", "2019-09-17",
              "Година XXII– Брoj 12, 17. септембар/рујан 2019.",
              "1117b63146d4d274d3bd2e550c75a1ee4c498c6af363eef66e9f34ad03bc9765"),
    "7/26": ("https://bpkg.gov.ba/media/images/2026/06/novine-7-26.pdf", "2026-06-04",
             "Godina XXIX–Broj 7, 4. jun/lipanj 2026.",
             "a66666cc5a2e6128edd65b8466a8ade07c1cab8cf5e51f09322514e17f6e48a6"),
    "10/11": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-10-11-1.pdf", "2011-07-04",
              "Година XIV – Брoj 10, 04.јул/српањ 2011",
              "f3472ca793a0ca8829982fa5ccba5bcb42f1cbe854cafc252a99040eb7a440a3"),
    "5/16": ("https://www.bpkg.gov.ba/media/images/2011/07/sluzbene-novine-5-16.pdf", "2016-04-28",
             "Година XIX– Брoj 5, 28. април/травањ 2016.",
             "b48f8516a36de205d90be8eb69559a6da2bdcec729d369ee97f32444fae2cb9f"),
    "9/20": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-9-20-1.pdf", "2020-07-24",
             "Година XXIII– Брoj 9, 24. јул/српањ 2020.",
             "36fb7d8d683ce1067c5b2232d865b7b670afedb7b2005bee76550d1d3c476701"),
    "8/23": ("https://www.bpkg.gov.ba/media/images/2011/07/Broj-8.pdf", "2023-06-30",
             "Година XXVI– Брoj 8, 30. јун/липањ 2023.",
             "538e18de9d53b09e94642799c5f2f31ee2916f0388b77f345b42bfad01b3f95d"),
    "4/24": ("https://bpkg.gov.ba/media/images/2011/07/Broj-4.pdf", "2024-04-30",
             "Година XXVII– Брoj 4, 30. април/травањ 2024.",
             "be7a2062e64eee58a00d817d2fcf4e2f1d1c1e895a913f97fa61e120579a3be9"),
    "6/25": ("https://bpkg.gov.ba/media/images/2025/06/Broj-6.pdf", "2025-06-04",
             "Godina XXVIII–Broj 6, 4. jun/lipanj 2025.",
             "7cbbb169f34ca63259772ebee307764bf25f8f1c79b2a458fa6e7d03ab135790"),
    "3/26": ("https://bpkg.gov.ba/media/images/2011/07/novine-3-26-2-1.pdf", "2026-02-19",
             "Година XXIX– Брoj 3, 19. фебруар/вељача 2026.",
             "ee093ef0523687c87c6637ed73d89719ad86a36047aa48b77d49de94c3757073"),
}

ACTS: dict = {}          # filled below the helpers
TITLE = re.compile(r"^(З ?А ?К ?О ?Н|Z ?A ?K ?O ?N)$")
SIGNATURE = re.compile(r"^(Број|Broj)\s*:")
# The issue's masthead and running lines: 'Година XIX– Број 5', 'Г О Р А Ж Д Е', the line on the subscription
# ('Аконтација за II квартал …'), the page line 'Број 5 – страна 821' and the date line '28. април/травањ 2016.'
MASTHEAD = re.compile(r"^(Година|Godina) [XVIL]+\s*[–-]\s*(Бр[оo]ј|Broj) \d+$|^Г О Р А Ж Д Е$|^G O R A Ž D E$"
                      r"|^(Бр[оo]ј|Broj) \d+\s*[–-]\s*(страна|strana) \d+$"
                      r"|^\d{1,2}\.\s?\S+ ?/\S+\s\d{4}\.?$|^(Аконтација за|Akontacija z[aа]) ")

CYRILLIC = re.compile(r"[Ѐ-ӿ]")
# (lower-case m as м too: 9/20 prints 'mинистaр', čl. 3 of its primary amendment)
LOOK_ALIKE = str.maketrans("aoejcpxymAOEJCPXYKMHTB", "аоејсрхумАОЕЈСРХУКМНТВ")


def look_alikes(line: str) -> tuple[str, int]:
    """Reads Latin letters that look like Cyrillic ones as Cyrillic inside a word that holds Cyrillic letters ('Зaкoн',
    'Члaн'), and the one- and two-letter words 'a', 'o', 'e', 'je' and a list label 'a)' that stand between Cyrillic
    words (9/20 sets most of its Cyrillic text with Latin a, o, e, j, M, T …). Words of Latin letters only
    ('online', Roman numerals) stay. Returns the line and the count of letters read so."""
    count = 0

    def word(m: re.Match) -> str:
        nonlocal count
        w = m.group(0)
        if CYRILLIC.search(w) and any(c.isalpha() and c.isascii() for c in w) and all(
                not c.isascii() or c in "aoejcpxymAOEJCPXYKMHTB-" for c in w):
            count += sum(c.isalpha() and c.isascii() for c in w)
            return w.translate(LOOK_ALIKE)
        return w

    # a word divided at a line end ('тра-je') is read as one, the hyphen kept for decide_hyphens
    line = re.sub(r"[^\W\d_]+(?:-[^\W\d_]+)*", word, line)

    def small(m: re.Match) -> str:
        nonlocal count
        count += len(m.group(2))
        return m.group(1) + m.group(2).translate(LOOK_ALIKE)

    if CYRILLIC.search(line):
        line = re.sub(r"(^|(?<=[\s(„“\"]))(a|o|e|je|ja|A|O)(?=[\s,.;:)]|$)", small, line)
        line = re.sub(r"(^|(?<=\s))([aecopxy])(?=\)\s)", small, line)
    return line, count


# Lines that never continue the line before: the masthead and running lines (MASTHEAD), which the layout step would
# otherwise join to a word divided at the foot of a column ('об-' / 'Година XIX– Број 5' / 'разовања').
BREAKS = ("Година ", "Godina ", "Број ", "Брoj ", "Broj ", "Brој ", "Г О Р А Ж Д Е", "G O R A Ž D E", "Аконтација",
          "Akontacija")


def issue_lines(raw: bytes, number: str = "") -> tuple[list[str], list[tuple[str, str]], int]:
    date = ISSUES[number][2].split(", ", 1)[1].rstrip(".") if number else ""
    breaks = BREAKS + ((date, date.replace(". ", ".", 1)) if date else ())
    lines, hyphens = usk.joined_lines(raw, breaks=breaks)
    out, count = [], 0
    for line in lines:
        line, n = look_alikes(line)
        out.append(line)
        count += n
    hyphens = [(look_alikes(a)[0], look_alikes(b)[0]) for a, b in hyphens]
    return out, hyphens, count


def find_act(lines: list[str], key: str, which: int = 0) -> tuple[int, int]:
    """The act's title ('З А К О Н' with the key in the title lines below it) and its signature line."""
    starts = [i for i, line in enumerate(lines) if TITLE.match(line.strip())
              and re.search(key, " ".join(lines[i + 1:i + 6]).upper())]
    if len(starts) <= which:
        raise SystemExit(f"no act {key!r} ({which}) in the issue: {len(starts)} found")
    start = starts[which]
    end = next(k for k in range(start, len(lines)) if SIGNATURE.match(lines[k]))
    return start, end


WORD = re.compile(r"[^\W\d_]+(?:-[^\W\d_]+)*")


def vocabulary(lines: list[str], hyphens: list[tuple[str, str]]) -> tuple[dict, dict]:
    """Counts of each word and each hyphenated compound printed inside a line in the issue, in lower case: every
    occurrence in the issue's lines, less one for each hyphen a line end left (those are what is to be decided)."""
    words: dict[str, int] = {}
    compounds: dict[str, int] = {}
    for line in lines:
        for w in WORD.findall(line):
            target = compounds if "-" in w else words
            target[w.lower()] = target.get(w.lower(), 0) + 1
    for a, b in hyphens:
        for token in WORD.findall(f"{a}-{b}"):
            if "-" in token:
                compounds[token.lower()] = compounds.get(token.lower(), 0) - 1
    return words, compounds


def decide_hyphens(lines: list[str], hyphens: list[tuple[str, str]], words: dict, compounds_seen: dict,
                   act: dict) -> tuple[list[str], list[str], list[str]]:
    """Every hyphen a line end left in the act's lines is kept (a compound) or dropped (a divided word): returns the
    lines and the compounds kept and the words joined. The act's lists 'compounds' and 'divided' settle what the
    issue's own words do not."""
    text = "\n".join(lines)
    kept, divided, undecided = set(), set(), set()
    listed_c, listed_d = set(act.get("compounds", ())), set(act.get("divided", ()))
    decisions = {}
    for a, b in hyphens:
        if f"{a}-{b}" not in text:
            continue
        ca, cb = re.split(r"[^\w]", a)[-1], re.split(r"[^\w]", b)[0]   # the words either side of the hyphen
        if not ca or not cb:
            continue
        core = f"{ca}-{cb}"
        whole = (a, b)
        if core in listed_c:
            decisions[whole] = True
        elif core in listed_d:
            decisions[whole] = False
        else:
            inline_h = compounds_seen.get(core.lower(), 0)
            joined_form = (ca + cb).lower()
            inline_j = words.get(joined_form, 0) + compounds_seen.get(joined_form, 0)
            if inline_h > inline_j:
                decisions[whole] = True
            elif inline_j > inline_h:
                decisions[whole] = False
            elif words.get(ca.lower()) and words.get(cb.lower()) and len(ca) > 2:
                undecided.add(core)           # both parts are words of their own: read on the page
            else:
                decisions[whole] = False      # the gazette divides words at line ends
    if undecided:
        raise SystemExit(f"{act['title']}: hyphens at line ends not decided ({len(undecided)}): "
                         + ", ".join(sorted(undecided)))
    unused = (listed_c | listed_d) - {re.split(r"[^\w]", a)[-1] + "-" + re.split(r"[^\w]", b)[0] for a, b in decisions}
    if unused:
        raise SystemExit(f"{act['title']}: listed hyphens not found at a line end: {sorted(unused)}")
    for (a, b), keep in sorted(decisions.items(), key=lambda x: -len(x[0][0] + x[0][1])):
        if keep:
            kept.add(re.split(r"[^\w]", a)[-1] + "-" + re.split(r"[^\w]", b)[0])
        else:
            text = text.replace(f"{a}-{b}", a + b)
            divided.add(f"{a}-{b}")
    return text.split("\n"), sorted(kept), sorted(divided)


def act_articles(issue: str, raw: bytes, act: dict, base: bool = True) -> tuple[list[dict], dict]:
    lines, hyphens, looked = issue_lines(raw, issue)
    start, end = find_act(lines, act["key"], act.get("which", 0))
    words, compounds_seen = vocabulary(lines, hyphens)
    for w in act.get("witness_words", ()):   # words another official copy prints whole (bpk_civil_service.py, MH-934)
        words[w] = words.get(w, 0) + 1
    body = lines[start:end]
    drop = list(act.get("drop", ()))
    for line in drop:
        if line not in body:
            raise SystemExit(f"{act['title']}: no line {line[:60]!r} to drop")
        body.remove(line)
    masthead = [line for line in body if MASTHEAD.match(line)]
    body = [line for line in body if not MASTHEAD.match(line)]
    if act.get("unnumbered"):
        body, dropped, joined = rejoin_plain(body, hyphens)
    else:
        body, dropped, joined = usk.rejoin(body, hyphens)
    for a_end, b_start in act.get("rejoin", ()):
        k = next((k for k in range(len(body) - 1) if body[k].endswith(a_end) and body[k + 1].startswith(b_start)), None)
        if k is None:
            raise SystemExit(f"{act['title']}: no line break {a_end!r} / {b_start!r}")
        joined.append(f"{body[k][-25:]!r} / {body[k + 1][:25]!r}")
        body[k:k + 2] = [body[k] + " " + body[k + 1]]
    for before, after in act.get("split", ()):
        k = next((k for k, line in enumerate(body) if before + " " + after in line), None)
        if k is None:
            raise SystemExit(f"{act['title']}: no {before!r} {after!r} to split")
        x, y = body[k].split(before + " " + after, 1)
        body[k:k + 1] = [x + before, after + y]
    # a list item lettered twice ('аа) Студиј …', 3/26 čl. 2), which the layout step joins to the item before as it
    # reads only single letters as labels: it starts a line of its own
    body = [part for line in body for part in re.split(r"(?<=[.;,]) (?=([а-шђјљњћџ])\1\) )", line)
            if part is not None and not re.fullmatch(r"[а-шђјљњћџ]", part)]
    body, kept, divided = decide_hyphens(body, hyphens, words, compounds_seen, act)
    # Words the gazette breaks at a line end with no hyphen ('сту' / 'дената', 'ЕЦ' / 'ТС'), or whose letters the text
    # layer spaces apart ('образо вања'), read on the page: the space is taken out (whitespace only)
    respaced = []
    for words, count in act.get("spaces", ()):
        found = sum(line.count(words) for line in body)
        if found != count:
            raise SystemExit(f"{act['title']}: {words!r} found {found} times, expected {count}")
        body = [line.replace(words, words.replace(" ", "")) for line in body]
        respaced.append(words)
    for wrong, right in act.get("fixes", ()):
        if sum(line.count(wrong) for line in body) != 1:
            raise SystemExit(f"{act['title']}: {wrong!r} not found once")
        body = [line.replace(wrong, right) for line in body]
    if act.get("unnumbered"):
        articles = split_plain(body[1:], act.get("untitled", ()))
    else:
        articles = usk.unmask(split_articles(usk.mask(body[1:])))
    first_part = first_division(body, articles)
    split_paragraphs = numbered_lines(articles)
    suffixed = tk.latin_ids(articles)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"dropped": dropped + masthead + drop, "joined": joined, "kept": kept, "divided": divided,
                      "suffixed": suffixed, "looked": looked, "first_part": first_part, "respaced": respaced,
                      "split_paragraphs": split_paragraphs}


PLAIN_LABEL = re.compile(r"^([a-zčćđšž][).]\s|\d{1,2}\.\s|[-–]\s?\S)")
PLAIN_DIVISION = re.compile(r"^DIO [IVX]+\s?[-–]\s?\S")


def rejoin_plain(lines: list[str], hyphens: list[tuple[str, str]]) -> tuple[list[str], list[str], list[str]]:
    """usk.rejoin for the law 15/09, whose articles print their titles with no brackets and their paragraphs with no
    number: only a line that starts in lower case and is no list label, or a line after a hyphen, continues the line
    before (usk.broken would join a title to the paragraph under it). split_plain checks the other breaks."""
    merged: list[str] = []
    joined: list[str] = []
    for line in lines:
        if merged and not PLAIN_LABEL.match(line) and (line[:1].islower() or merged[-1].endswith("-")):
            joined.append(f"{merged[-1][-25:]!r} / {line[:25]!r}")
            merged[-1] = usk.join(merged[-1], line, hyphens)
        else:
            merged.append(line)
    return merged, [], joined


def split_plain(lines: list[str], untitled: tuple[str, ...]) -> list[dict]:
    """The articles of an act that numbers its paragraphs only in some articles and as '1.', '2.' (15/09). The line under
    'Član N.' is the article's title unless it ends a sentence or opens a list (the act names the articles in `untitled`,
    checked). Each line is a paragraph of its own, except list items (letters, dashes, and numbers 'N.' in a list
    opened by a line ending in ':'), which stay with the paragraph above them; a number 'N.' that opens the article or
    follows a finished paragraph numbers a paragraph. Every line of the text is kept."""
    articles: list[dict] = []
    part, found_untitled, numbered = "", [], False
    start = next(i for i, line in enumerate(lines) if PLAIN_DIVISION.match(line))
    for line in lines[start:]:
        heading = re.match(r"^Član (\d+)\.$", line)
        if PLAIN_DIVISION.match(line):
            part = line
            continue
        if heading:
            articles.append({"article": f"čl. {heading[1]}", "part": part, "paragraphs": []})
            numbered = False
            continue
        a = articles[-1]
        paragraphs = a["paragraphs"]
        if not paragraphs and "heading" not in a and f"čl. {a['article'][4:]}" not in found_untitled:
            if re.search(r"[.:;]$", line) or re.match(r"^1\. ", line):
                found_untitled.append(a["article"])
            else:
                a["heading"] = line
                continue
        number = re.match(r"^(\d{1,2})\.\s", line)
        if number and (number[1] == "1" and not (paragraphs and paragraphs[-1].endswith(":")) and not (
                paragraphs and re.search(r"\n[a-z]\) [^\n]*:$", paragraphs[-1]))):
            numbered = True
        if paragraphs and PLAIN_LABEL.match(line) and not (number and numbered):
            paragraphs[-1] += "\n" + line
        else:
            paragraphs.append(line)
    if tuple(found_untitled) != tuple(untitled):
        raise SystemExit(f"articles with no title: {found_untitled}, expected {untitled}")
    return articles


def numbered_lines(articles: list[dict]) -> list[str]:
    """A line '(2) За прекршаје …' inside a paragraph (a number in brackets and a capital) starts a paragraph of its own:
    fetch_act.split_articles reads it as a number carried over when the line before ends without a full stop (an item
    of a penal list ending '(члан 79. став 1.)', or a paragraph printed with a wrong number, '(5)' for '(1)')."""
    done = []
    for a in articles:
        out = []
        for p in a["paragraphs"]:
            lines = p.split("\n")
            current = [lines[0]]
            for line in lines[1:]:
                if re.match(r"^\(\d+\)\s*(и|или|[а-шђјљњћџ])", line) and not re.search(r"[.:;!?]$", current[-1]):
                    # '… из ставова' / '(1) и (2) овог члана …', '… недовољан' / '(1) није пролазна.': a reference or
                    # a grade broken before its number in brackets continues the line
                    current[-1] += " " + line
                    done.append(f"{a['article']}: joined {line[:20]!r}")
                elif re.match(r"^\(\d+ ?\)\s+[A-ZА-ЯЂЈЉЊЋЏČĆŠŽĐ„“]", line):
                    out.append("\n".join(current))
                    current = [line]
                    done.append(f"{a['article']}: {line[:30]!r}")
                else:
                    current.append(line)
            out.append("\n".join(current))
        a["paragraphs"] = out
    return done


FIRST_DIVISION = re.compile(r"^[IVX]+\.?\s*[-–]?\s*[А-ЯЂЈЉЊЋЏ][А-ЯЂЈЉЊЋЏ ,]+$")


def first_division(body: list[str], articles: list[dict]) -> str:
    """The first division title ('I ОСНОВНЕ ОДРЕДБЕ', 'I - ОПШТЕ ОДРЕДБЕ'), printed right under the act's title, where
    fetch_act.split_articles keeps only a title marked in Latin letters: given to the articles before the next
    division, after checking that the line right above 'Члан 1.' prints it."""
    k = next((i for i, line in enumerate(body) if re.match(r"^(Члан|Član) 1\.$", line)), None)
    if k is None:
        return ""
    if not FIRST_DIVISION.match(body[k - 1]):
        return ""
    title = body[k - 1]
    for a in articles:
        if a.get("part"):
            break
        a["part"] = title
        a.update({key: a.pop(key) for key in ("section", "heading", "paragraphs") if key in a})
    return title


def amending_text(raw: bytes, key: str, which: int = 0, number: str = "") -> str:
    """The amending law in its issue, from its title to its signature, whitespace collapsed (the check below compares
    words squeezed of hyphens and spaces)."""
    lines, hyphens, _ = issue_lines(raw, number)
    start, end = find_act(lines, key, which)
    body = [line for line in lines[start:end] if not MASTHEAD.match(line)]
    return " ".join(" ".join(body).split())


def squeeze(text: str) -> str:
    """Words with spaces, hyphens, commas and quotation marks taken out: an inserted text is checked against the
    amending act so, since the act divides words at line ends and quotes its new text ('“(2) … школе”.')."""
    return re.sub(r"[\s\-\u00ad„“”\"‘’,]", "", text)


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    for edit in edits:
        number = edit["by"].split()[0]
        if edit.get("inflected"):
            continue
        for words in usk.inserted(edit):
            if squeeze(words) not in squeeze(texts[number]):
                raise SystemExit(f"edit {edit['by']} {edit.get('article')}: {words!r} not in the text of {number}")


def raw_name(number: str) -> str:
    n, y = number.split("/")
    return f"sluzbene-novine-bpk-{int(n):02d}-20{y}.pdf"


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(ISSUES[number][0], folder / "raw" / raw_name(number), offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUES[number][3]:
        raise SystemExit(f"{number}: SHA-256 {digest} differs from the file read in MH-184 ({ISSUES[number][3]})")
    return raw


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(act["issue"], raw, act)
    if count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    texts = {}
    for number, key, which in act["amendments"]:
        texts[number] = amending_text(fetch(number, folder, offline), key, which, number)
    log = []
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if edits_path.exists():
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        check_inserted(edits, texts)
        log = amend.apply(articles, edits)
        tk.latin_ids(articles)
    print(f"{slug}: {count_articles(articles)} articles; joined {len(report['joined'])}; kept {len(report['kept'])}; "
          f"divided {len(report['divided'])}; look-alike letters {report['looked']}; {len(log)} edits")
    numbers = [act["issue"]] + [a[0] for a in act["amendments"]]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [ISSUES[n][0] for n in numbers],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [
            (f"No consolidated text: the base is the law as the Assembly of Bosansko-podrinjski kanton Goražde adopted "
             f"it and published it in {act['issue']} ({ISSUES[act['issue']][2]}), item {act['item']}"
             + (f"; the later amending acts were applied by scripts/corpus/amend.py from "
                f"scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each edit checked against the amending act's "
                "text in its issue (every inserted text found word for word, hyphens and spaces aside)."
                if act["amendments"] else "; no amending act was found (see the amendment check).")),
            act.get("source_note", SOURCE_NOTE),
            act.get("editions_note", EDITIONS_NOTE),
        ] + act["notes"] + [
            "Text as extracted (scripts/corpus/bpk_education.py): the issue's text layer; running headers, page numbers "
            "and the masthead dropped; the enacting clause above the title and the signature after the last article "
            "are left out.",
        ] + ([
            f"Latin look-alike letters read as Cyrillic inside Cyrillic words and as the words 'а', 'о', 'је' and list "
            f"labels ({report['looked']} letters in the issue; bpk_education.look_alikes)."] if report["looked"] else []) + [
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])})."
            + (" Words the gazette breaks at a line end without a hyphen, or whose letters the text layer spaces apart, "
               "read as one word: " + ", ".join(f"'{w}'" for w in report["respaced"]) + "." if report["respaced"] else ""),
            f"Hyphens at line ends: the gazette divides words at line ends, so a hyphen there is kept only where it "
            f"joins the two words of a compound ({len(report['kept'])}: " + ", ".join(report["kept"])
            + f") and dropped where it divides a word ({len(report['divided'])}).",
            act["check"],
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
        "published": {"issue": act["issue"], "date": ISSUES[act["issue"]][1],
                      "source": f"the issue's masthead and date line ('{ISSUES[act['issue']][2]}')"},
    }
    if act.get("unnumbered"):
        meta["paragraphs_by_position"] = True
    if act.get("repealed"):
        meta["repealed"] = act["repealed"]
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


SOURCE_NOTE = (
    "Source: the whole issues of Službene novine Bosansko-podrinjskog kantona Goražde that the Government of the canton "
    "posts on bpkg.gov.ba ('Službene novine BPK Goražde', " + LISTING + ", one PDF per issue, 2005–2026). The cantonal "
    "Ministry for Education, Youth, Science, Culture and Sport (mo.bpkg.gov.ba, 'Zakoni i propisi') posts Word-made "
    "copies in Latin (the secondary law 10/11 'Osnovni tekst', the primary law 5/16, a draft of 4/24), not gazette "
    "pages; they were not used.")
SOURCE_NOTE_759 = (
    "Source: the whole issues of Službene novine Bosansko-podrinjskog kantona Goražde that the Government of the canton "
    "posts on bpkg.gov.ba ('Službene novine BPK Goražde', " + LISTING + ", one PDF per issue, 2005–2026). The copies on "
    "the Ministry's and the Assembly's lists of laws were not used.")
EDITIONS_NOTE = (
    "Language and script: the gazette prints each act in one or more of the canton's official languages, marked in "
    "its table of contents ('(српски језик)', '(босански језик)'). The Serbian edition, in Cyrillic, is read: it is the "
    "only edition of 10/11, 9/20, 8/23, 4/24 and 3/26, and 5/16 prints it first. 6/25 prints its laws in Croatian "
    "only, in Latin: the articles it adds keep its words. Article ids are Latin ('Члан 26а.' is čl. 26a); list "
    "items keep their printed letters.")

ACTS.update({
    "zakon-o-osnovnom-odgoju-i-obrazovanju": {
        "title": "Закон о основном одгоју и образовању",
        "issue": "5/16", "item": "270", "key": "ОСНОВНОМ ОДГОЈУ", "expected": 113,
        "amendments": [("9/20", "ОСНОВНОМ ОДГОЈУ", 0), ("8/23", "ОСНОВНОМ ОДГОЈУ", 0), ("6/25", "OSNOVNOM", 0)],
        # čl. 104: the sentence on the responsible person printed on its own line after item ј), which ends without a
        # full stop ('(члан 55. и 59.)'), so the layout step joins it to the item
        "split": (("(члан 55. и 59.)", "За прекршаје из претходног"),),
        "spaces": (("људс ких", 1), ("образо вања", 1)),
        # hyphens at line ends the issue's own words leave open, read on the page
        "compounds": ("Босанско-подрињском", "одгојно-образовног"),
        "divided": ("задржа-ти", "квалитет-но", "одвија-ње", "под-стичу", "прописа-но", "распоред-ити", "сјед-ишта",
                    "ужива-ју", "узев-ши"),
        "notes": [
            "Applying 9/20 (Serbian edition, Cyrillic; 'Закон о измјенама и допуни Закона о основном одгоју и образовању', item 562; in force on the eighth day after publication on 24. 7. 2020): čl. 1 (čl. 28: new st. (6), '„online“ настава'), čl. 2 (čl. 30 replaced, title kept), čl. 3 (čl. 31 replaced, title kept); čl. 4 (entry into force) not applied. 9/20 sets most of its Cyrillic text with Latin look-alike letters, read as Cyrillic.",
            "Applying 8/23 (Serbian, Cyrillic; item 587; in force on the eighth day after publication on 30. 6. 2023, applied from the school year 2023/24): čl. 1 (čl. 68 replaced, new title '(Документација и евиденција)'), čl. 2 (new čl. 68a, id čl. 68a; its st. (2) prints the items а) and б) inside the sentence, kept so), čl. 3 (čl. 88 replaced), čl. 4 (čl. 89 item ц) replaced; the new item ends in a full stop inside the list), čl. 5 (čl. 90 replaced, new title '(Именовање директора школе)'), čl. 6 (čl. 92: new item м) after л), printed without punctuation at its end; the former item љ) becomes н)), čl. 7 (čl. 94 st. (1): 'може разријешити' becomes 'дужан је року од 30 дана разријешити', as printed, without 'у'; new item к) after ј), the former к) becomes л)), čl. 8 (čl. 95 st. (1): 'чланом 98.' becomes 'чланом 94.'); čl. 9 (mandates of directors in office), čl. 10 (bylaws 2/17 cease to apply) and čl. 11 not applied.",
            "Applying 6/25 (Croatian edition, Latin; 'Zakon o dopuni Zakona o osnovnom odgoju i obrazovanju', item 494; in force on the eighth day after publication on 4. 6. 2025, applied from the school year 2025/2026): čl. 1 (new čl. 26a '(Kurikulum)', in Croatian and Latin script as printed); čl. 2 not applied.",
            "Correction 6/16 (item in 'ISPRAVKE', Assembly's secretary, 6. 6. 2016) concerns only the law 'objavljenom na latiničnom pismu' (the Bosnian edition): its čl. 113 is to read 'a primjenjuje se od početka školske 2016/2017. godine'. The Serbian edition read here already prints 'а примјењује се од почетка школске 2016/2017. године'; nothing to apply. Later acts cite the law as '5/16, 6/16, 9/20 i 8/23' (6/25) and '05/16, 06/16, 09/20, 08/23, 06/25' (2025 and 2026 bylaws).",
            "Compared with the Bosnian edition in the same issue (pp. 856–894): same 113 articles and the same paragraph structure, except where the Serbian edition misprints a number (below) and lays some unnumbered sentences on lines of their own.",
            "Kept as printed (Serbian edition): čl. 11 numbers its st. (4) and goes on with '(5) маће и страно …' inside the word 'домаће' (the paragraphs after it run (6)–(15); the Bosnian edition numbers (1)–(14)); čl. 105 numbers its first paragraph '(5)' and then '(2)'; čl. 102 st. (1) letters its last item 'х)' after 'е)'; čl. 98 st. (2) has a Latin 'q)' among the Cyrillic labels; čl. 92 lets 'љ)' follow 'л)' (relabelled н) by 8/23); čl. 67 st. (2) item ф) prints the grades 'vi до iX' in Latin letters; čl. 105 item ц) 'цне донесе'; čl. 6 st. (1) 'лие'; čl. 86 st. (4) 'навише'."],
        "check": "Amendment check (2026-12-20): every issue of Službene novine BPK Goražde on bpkg.gov.ba from 2009 to 15/26 (257 issues) was read as text (pdf_text.py; eight issues whose layout step failed in raw mode) and searched, in Latin and Cyrillic, for every law, correction, authentic interpretation or judgment whose title names primary, secondary or higher education. Two issues are mostly scanned pages with no text layer (4/16, 7/16) and could not be searched; the citations below show that neither holds an amending act of these laws. Found for this law: 9/20 (item 562), 8/23 (item 587) and 6/25 (item 494), applied here, and the correction 6/16 (see the notes). The law 5/16 repealed the Zakon o osnovnom odgoju i obrazovanju 5/04, 6/09, 1/15 (čl. 112; the acts on a primary education law in the issues of 2009–2015 concern that earlier law). Later acts cite it as '5/16, 6/16, 9/20 i 8/23' (6/25) and '05/16, 06/16, 09/20, 08/23, 06/25' (2025–2026 bylaws). The Government's work programmes of 2024–2026 plan a new primary law (draft), not adopted in the issues read. Not checked: issues after 15/26.",
    },
    "zakon-o-srednjem-obrazovanju-i-odgoju": {
        "title": "Закон о средњем образовању и одгоју",
        "issue": "10/11", "item": "431", "key": "СРЕДЊЕМ ОБРАЗОВАЊУ", "expected": 183,
        "amendments": [("5/16", "СРЕДЊЕМ ОБРАЗОВАЊУ", 0), ("9/20", "СРЕДЊЕМ ОБРАЗОВАЊУ", 0),
                       ("4/24", "СРЕДЊЕМ ОБРАЗОВАЊУ", 0), ("6/25", "SREDNJEM", 0)],
        # 5/16 čl. 6 deletes division VIII with its articles, without renumbering: kept with their titles, emptied
        "repealed": {f"čl. {n}": {"by": "5/16 čl. 6", "footnote": (
            "Дио VIII. СРЕДЊЕ СТРУЧНО ОБРАЗОВАЊЕ И ОБУКА ОДРАСЛИХ са члановима 70,71, 72, 73, 74. и 75. се брише.")}
            for n in range(70, 76)},
        # čl. 136 item в): 'члан IX.' / '(1). Устава …' at a line end, which the splitter reads as a paragraph '(1)'
        "rejoin": (("на које се односи члан IX.", "(1). Устава"),),
        "compounds": ("образовно-одгојног", "одгојно-образовног", "одгојно-образовном", "стручно-теоријску"),
        "divided": ("власти-ти", "дома-ће", "донесен-ом", "избор-ом", "опште-образовним", "осуђива-но", "пла-нови",
                    "под-стицања", "положен-им", "представља-ња", "примјерен-ог", "септе-мбру", "усмјерава-ња"),
        "notes": [
            "Applying 5/16 (Serbian edition, Cyrillic, printed first, the Bosnian edition after it; 'Закон о измјенама и допунама Закона о средњем образовању и одгоју', item 272; in force on the eighth day after publication on 28. 4. 2016): čl. 1 (čl. 4 st. (2): item б) 'општа гимназија' added, 'досадашња тачка б) постаје тачка ц)': the list was lettered in the Cyrillic order а)–д) and now runs а), б), ц), в), г), д)), čl. 2 (čl. 41 st. (1): 'од 25%' becomes 'од 20%'; st. (4) keeps 25%), čl. 3 (čl. 43 st. (2), (3), (5) replaced; the new st. (5) is printed under the number '(4)', the Bosnian edition prints '(5)'), čl. 4 (čl. 44 st. (1), (3)), čl. 5 (čl. 50 st. (3), (4)), čl. 6 (division VIII with čl. 70–75 deleted, without renumbering: the articles are kept with their titles and emptied, meta.json 'repealed'), čl. 7 (čl. 81 st. (1): '(4,00)' deleted), čl. 8 (čl. 85 st. (1)), čl. 9 (čl. 96 st. (2)), čl. 10 (čl. 100 st. (1): two changes), čl. 11 (čl. 110 st. (3) item б)), čl. 12 (čl. 114: st. (2) replaced, new st. (3)), čl. 13 (čl. 118: new st. (5), st. (5), (6) become (6), (7); the new st. (7) still cites 'тачке (5)', which now names the new st. (5)), čl. 14 (čl. 121 st. (3): 'дванаест' becomes 'девет'), čl. 15 (čl. 122 replaced with a new title), čl. 16 (čl. 123: words added in st. (1), st. (3) replaced, new st. (5)), čl. 17 (čl. 124 st. (4): 'професора' deleted with its comma), čl. 18 (čl. 126 st. (2): words added after 'послове'), čl. 19 (čl. 127 st. (1): the words from ', а у циљу провјере' deleted; 5/16 quotes them with 'стандард' where 10/11 prints 'стандарде'), čl. 20 (čl. 128 st. (2) item б): words added after 'примјене'), čl. 21 (čl. 133 st. (4)), čl. 22 (čl. 152: new st. (4)), čl. 23 (čl. 175 st. (1) and (4): words added at the end); čl. 24 not applied.",
            "Applying 9/20 (Serbian, Cyrillic; item 564; in force on the eighth day after publication on 24. 7. 2020): čl. 1 (čl. 44: st. (3) replaced, new st. (8)), čl. 2 (čl. 48 replaced, title kept; the article had one unnumbered paragraph, now four); čl. 3 not applied.",
            "Applying 4/24 (Serbian, Cyrillic; item 424; in force on the eighth day after publication on 30. 4. 2024): čl. 1 (čl. 58: st. (3), (4) replaced, new st. (5); 10/11 printed st. (4) as '4) У гимназији …' at the end of st. (3), which goes with st. (3)), čl. 2 (čl. 66 replaced, title kept), čl. 3 (čl. 67 replaced, new title '(Феријална пракса)'), čl. 4 (čl. 97: st. (1) replaced, st. (3) deleted, st. (4)–(6) become (3)–(5)), čl. 5 (čl. 108 replaced, new title '(Документација и евиденција)'), čl. 6 (new čl. 108a; it prints 'уп-отребом' with a hyphen inside a line, read 'употребом'), čl. 7 (new čl. 117a), čl. 8 (new čl. 129a, printed with no title); čl. 9 not applied.",
            "Applying 6/25 (Croatian edition, Latin; 'Zakon o dopuni Zakona o srednjem obrazovanju i odgoju', item 496; in force on the eighth day after publication on 4. 6. 2025, applied from the school year 2025/2026): čl. 1 (new čl. 41a '(Kurikulum)', in Croatian and Latin script as printed); čl. 2 not applied. 3/26 and the bylaws of 2026 cite the law as '10/11, 05/16, 09/20, 04/24, 06/25'.",
            "Kept as printed: čl. 26 st. (1) prints its lead-in as an item 'а) Школа престаје са радом:' and its items б)–ж); čl. 57 st. (1) prints 'з) школа посебне намјене (пол-' and goes on 'и) ицијска и друга школа), …' (the label и) inside the word 'полицијска'); čl. 62 numbers its two sentences '1)' and '2 )'; čl. 6 numbers st. '(12 )' with a space (not reached as st. 12); čl. 136 item в) 'члан IX.' / '(1). Устава …' at a line end (rejoined); čl. 145 numbers its last paragraph '(5)' again; čl. 181 numbers (1), (2), (3), (5); čl. 128 st. (2) has a Latin 'j)' among Cyrillic labels; čl. 18 st. (3) and čl. 38 letter in the Latin order (ц)) inside a law otherwise lettered in the Cyrillic order."],
        "check": "Amendment check (2026-12-20): every issue of Službene novine BPK Goražde on bpkg.gov.ba from 2009 to 15/26 (257 issues) was read as text (pdf_text.py; eight issues whose layout step failed in raw mode) and searched, in Latin and Cyrillic, for every law, correction, authentic interpretation or judgment whose title names primary, secondary or higher education. Two issues are mostly scanned pages with no text layer (4/16, 7/16) and could not be searched; the citations below show that neither holds an amending act of these laws. Found for this law: 5/16 (item 272), 9/20 (item 564), 4/24 (item 424) and 6/25 (item 496), applied here. Each cites the ones before ('10/11' in 5/16, '10/11 и 5/16' in 9/20, '10/11, 5/16 и 9/20' in 4/24, '10/11, 5/16, 9/20 i 4/24' in 6/25), and 3/26 cites the law as '10/11, 05/16, 09/20, 04/24, 06/25'. The law 10/11 repealed the Zakon o srednjoj školi 5/04 (čl. 182). The Government's work programmes of 2024–2026 plan a new secondary law and amendments (drafts), not adopted in the issues read. Not checked: issues after 15/26.",
    },
    "zakon-o-predskolskom-odgoju-i-obrazovanju": {
        "title": "Zakon o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde",
        "issue": "15/09", "item": "1329", "key": "PREDŠKOLSKOM", "expected": 79,
        "amendments": [("7/14", "PREDŠKOLSKOM", 0)], "unnumbered": True,
        "untitled": tuple(f"čl. {n}" for n in (1, 22, 23, 24, 25, 26, 41, 42, 59, 66, 67, 72, 73, 74, 79)),
        "divided": ("obli-kom", "pregleda-na"),
        "compounds": ("socio-ekonomske",),
        # čl. 3: a column break before a capital; čl. 73: the sentence on the responsible person printed on the line of
        # item 5
        "rejoin": (("u BiH i Ustavom", "BPK-a Goražde, obavezni"),),
        "split": (("nadzora", "Za prekršaj iz prethodnog"),),
        "drop": ("GORAŽDE", "GORAŽDE"),
        "source_note": SOURCE_NOTE_759,
        "editions_note": "Language and script: 15/09 prints the law once, in Bosnian, and 7/14 the amending law once, in Croatian, both in Latin; the words 7/14 writes keep its forms ('osoba', 'stupanj', 'utemeljitelj', 'stavka', 'točke').",
        "notes": [
            "Applying 7/14 (Croatian, Latin; 'Zakon o izmjenama i dopunama Zakona o predškolskom odgoju i obrazovanju Bosansko-podrinjskog kantona Goražde', item 316; Assembly, 31st session, 29. 4. 2014; in force on the eighth day after publication on 30. 4. 2014): čl. 1 (čl. 19, first indent: 'najmanje dvije' becomes 'minimalno jedne'), čl. 2 (čl. 33: new item g) in st. 1, printed after the full stop of item f); st. 2 replaced), čl. 3 (čl. 47: the first three paragraphs replaced), čl. 4 (čl. 49, first paragraph replaced), čl. 5 (čl. 57 replaced, title kept), čl. 6 (čl. 78 st. 3: '20 godina' becomes '15 godina'); čl. 7 (entry into force) not applied.",
            "Paragraphs: most articles number none and cite them by position ('stava 1. ovog člana'); some print '1.', '2.' (čl. 33, 35, 38, 40, 43, 44, 53, 63, 66, 76–78), and čl. 55 and 74 mix both. Each paragraph is one entry; list items (letters, dashes, numbers under a line ending in ':') stay with the paragraph above (bpk_education.split_plain). The titles under 'Član N.' are printed without brackets; čl. 1, 22–26, 41, 42, 59, 66, 67, 72–74 and 79 have none.",
            "The law is in force since the day after its publication on 29. 12. 2009 (čl. 79) and repealed the Zakon o predškolskom odgoju i obrazovanju 8/99.",
            "Kept as printed: 'stava I ovog člana' (čl. 28); misprints such as 'odgovorajućem' (čl. 6), 'konvecijom' (čl. 10), 'Standardina', 'ustavnove' (čl. 19), 'psihofiziki' (čl. 35), 'nenaslino' (čl. 38), 'Ministartsvu' (čl. 45), 'trenutnku' (čl. 55), 'oragnizaciji' (čl. 56), 'directora' (čl. 58), 'zathjev' (čl. 60), 'elektirčne' (čl. 63)."],
        "check": "Amendment check (2026-12-22): the text of every issue of Službene novine BPK Goražde on bpkg.gov.ba from 2005 to 15/26 (and the scanned yearly files 1997–2004) was searched, transliterated to Latin, for every law, amending law, correction, authentic interpretation or judgment on preschool education or adult education and for every citation of the canton's laws on them. Two issues are mostly scanned pages with no text layer (4/16, 7/16) and could not be searched; the citations show that neither holds an amending act. Found for this law: 7/14 (item 316), applied here. Later acts cite the law as '15/09, 7/14' from 2014 on, the last in 10/26. Not checked: issues after 15/26.",
    },
    "zakon-o-obrazovanju-odraslih": {
        "title": "Закон о образовању одраслих Босанско-подрињског кантона Горажде",
        "issue": "5/15", "item": "264", "key": "ОДРАСЛИХ", "expected": 79,
        "amendments": [("12/19", "ОДРАСЛИХ", 0), ("7/26", "ODRASLIH", 0)],
        "divided": ("донесе-ном", "квали-фикационе", "ниво-ом", "полазник-ом", "поједин-ом", "при-ступање",
                    "припре-мају"),
        # čl. 73 ends '… одобрено из средстава' / 'ЕУ / ИПА.'; čl. 77 st. (3) breaks inside its list of articles
        "rejoin": (("одобрено из средстава", "ЕУ / ИПА."), ("чланова 69, 70,", "71. 72. и 73. намијењена")),
        "spaces": (("дјелат ности", 1), ("подр учју", 1), ("одговорн ости", 1)),
        "source_note": SOURCE_NOTE_759,
        "editions_note": "Language and script: 5/15 and 12/19 print their laws once, in Serbian, in Cyrillic; 7/26 prints its amending law once, in Bosnian, in Latin, and the three paragraphs it writes (čl. 4 st. (2), čl. 47 st. (2), čl. 66 st. (1)) keep its words and script. List items keep their printed letters (in the Latin order: а), б), ц), д) …).",
        "notes": [
            "Applying 12/19 (Serbian, Cyrillic; 'Закон о измјенама и допунама Закона о образовању одраслих Босанско-подрињског кантона Горажде', item 502; Assembly, 6th regular session, 10. 9. 2019; in force on the eighth day after publication on 17. 9. 2019): čl. 1 (čl. 8 st. (3)), čl. 2–8 (čl. 15–21 replaced, with new titles of čl. 15, 17 and 18: 'организатор образовања одраслих' for 'установа'), čl. 9 (čl. 25 st. (1)), čl. 10 (čl. 27 st. (3)), čl. 11 (čl. 28 st. (1)), čl. 12 (čl. 31: new item х) after the full stop of item г)), čl. 13 (čl. 37: announced as a replacement, worded as a substitution of 'установе које', applied so; the verbs stay in the plural), čl. 14 (čl. 47 st. (4), (5)), čl. 15 (čl. 50 st. (2)), čl. 16 (čl. 53 st. (1)), čl. 17 (čl. 54 st. (1)); čl. 18 (entry into force) not applied. In čl. 18 as replaced, a sentence on a line of its own after st. (3) has no number, so st. (5) cites the decision of st. (4) as 'става (5)'.",
            "Applying 7/26 (Bosnian, Latin; 'Zakon o izmjenama i dopuni Zakona o obrazovanju odraslih na području Bosansko-podrinjskog kantona Goražde', item 628; Assembly, 23rd regular session, 2. 6. 2026; in force on the eighth day after publication on 4. 6. 2026): čl. 1 (čl. 4: new st. (2), after its one unnumbered paragraph), čl. 2 (čl. 47 st. (2)), čl. 3 (čl. 66 st. (1)); čl. 4 not applied.",
            "The decree of promulgation (item 263) and 7/26 call the law 'Zakon o obrazovanju odraslih na području Bosansko-podrinjskog kantona Goražde'; the law's own title has no 'na području'.",
            "Kept as printed: čl. 55 numbers its two sentences '1)' and '2)'; čl. 4 labels one item with a Latin 'q)'; 'Захтијев', 'кандитата', 'потебе' (čl. 55), 'кандитада' (čl. 56), 'испунајвати' (čl. 44), 'усвршавања' (čl. 34), 'регисар' (čl. 19, from 12/19); čl. 77 prints '71. 72. и 73.' without a comma."],
        "check": "Amendment check (2026-12-22): the text of every issue of Službene novine BPK Goražde on bpkg.gov.ba from 2005 to 15/26 (and the scanned yearly files 1997–2004) was searched, transliterated to Latin, for every law, amending law, correction, authentic interpretation or judgment on preschool education or adult education and for every citation of the canton's laws on them. Two issues are mostly scanned pages with no text layer (4/16, 7/16) and could not be searched; the citations show that neither holds an amending act. Found for this law: 12/19 (item 502) and 7/26 (item 628), applied here. Later acts cite it as '5/15 i 12/19' (2020–2026) and '05/15, 12/19, 07/26' (8/26). Not checked: issues after 15/26.",
    },
    "zakon-o-visokom-obrazovanju": {
        "title": "Закон о високом образовању",
        "issue": "3/26", "item": "167", "key": "ВИСОКОМ ОБРАЗОВАЊУ", "expected": 161,
        "amendments": [],
        # čl. 34 st. (5): 'у тачкама а),' / 'б) и е) став (1)' at a line end, which the splitter reads as an item б)
        "rejoin": (("утврђених у тачкама а),", "б) и е) став (1)"),),
        "spaces": (("ЕЦ ТС", 3), ("сту дената", 1), ("ди ректора", 1), ("нас тавне", 1), ("утврђе ним", 1),
                   ("из међу", 1)),
        "compounds": ("умјетничко-наставна", "умјетничко-наставне"),
        "divided": ("већ-им", "високо-образовног", "врше-ни", "кре-дити", "надзори-ма", "наставља-ње", "поло-женим",
                    "положе-ним", "прилаго-ђавања", "уписа-ним", "уписа-ног", "успјешно-сти"),
        "notes": [
            "The law repeals the earlier Zakon o visokom obrazovanju ('2/10, 12/14 и 10/17', čl. 159 st. (1)); it enters into force on the eighth day after its publication (čl. 161).",
            "Kept as printed: čl. 2 runs its definitions а)–з) and then аа)–нн) (the doubled labels follow the item before on the same line in the text layer and are put on lines of their own); 'IV ПОГЛАВЉЕ III' as the division title over čl. 35–39; misprints such as 'комиција' (čl. 2 фф)), 'недостаке' (čl. 22), 'драгим' (čl. 51, 72), 'секретер' (čl. 58), 'намање' (čl. 81), 'рецензет' (čl. 95); hyphens printed inside a line ('иденти-фиковане', 'предложе-их', 'еме-ритусу', 'успо-- стављању'); čl. 107 st. (8) 'ставка (6) овог чланка' in Croatian forms."],
        "check": "Amendment check (2026-12-20): every issue of Službene novine BPK Goražde on bpkg.gov.ba from 2009 to 15/26 (257 issues) was read as text (pdf_text.py; eight issues whose layout step failed in raw mode) and searched, in Latin and Cyrillic, for every law, correction, authentic interpretation or judgment whose title names primary, secondary or higher education. Two issues are mostly scanned pages with no text layer (4/16, 7/16) and could not be searched; the citations below show that neither holds an amending act of these laws. Found for this law: none; 3/26 is the new law (it repeals 2/10, 12/14 and 10/17, the earlier law and its two amending laws, also found in the issues), and the bylaws of 2026 cite it as '3/26' (12/26). Not checked: issues after 15/26.",
    },
})


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only")
    args = parser.parse_args()
    for slug in ACTS:
        if args.only and slug != args.only:
            continue
        if build(slug, args.offline):
            return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
