#!/usr/bin/env python3
"""Ingests the education laws of Bosansko-podrinjski kanton Goražde (roadmap phase 5; MH-184) from Službene novine
Bosansko-podrinjskog kantona Goražde.

  python3 scripts/corpus/bpk_education.py [--offline] [--only SLUG]

The canton's laws on primary, secondary and higher education, each in its current version:

  * Zakon o osnovnom odgoju i obrazovanju, 5/16 (item 270, Serbian edition), with the amending laws 9/20 (item 562),
    8/23 (item 587) and 6/25 (item 494) applied by amend.py;
  * Zakon o srednjem obrazovanju i odgoju, 10/11 (item 431), with the amending laws 5/16 (item 272, Serbian edition),
    9/20 (item 564), 4/24 (item 424) and 6/25 (item 496) applied by amend.py;
  * Zakon o visokom obrazovanju, 3/26 (item 167), as published (no amending act).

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
                      r"|^\d{1,2}\.\s?\S+/\S+\s\d{4}\.?$|^(Аконтација|Akontacija) за ")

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
    body = lines[start:end]
    drop = list(act.get("drop", ()))
    for line in drop:
        if line not in body:
            raise SystemExit(f"{act['title']}: no line {line[:60]!r} to drop")
        body.remove(line)
    masthead = [line for line in body if MASTHEAD.match(line)]
    body = [line for line in body if not MASTHEAD.match(line)]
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
    for wrong, right in act.get("fixes", ()):
        if sum(line.count(wrong) for line in body) != 1:
            raise SystemExit(f"{act['title']}: {wrong!r} not found once")
        body = [line.replace(wrong, right) for line in body]
    articles = usk.unmask(split_articles(usk.mask(body[1:])))
    first_part = first_division(body, articles)
    split_paragraphs = numbered_lines(articles)
    suffixed = tk.latin_ids(articles)
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"dropped": dropped + masthead + drop, "joined": joined, "kept": kept, "divided": divided,
                      "suffixed": suffixed, "looked": looked, "first_part": first_part,
                      "split_paragraphs": split_paragraphs}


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
            SOURCE_NOTE,
            EDITIONS_NOTE,
        ] + act["notes"] + [
            "Text as extracted (scripts/corpus/bpk_education.py): the issue's text layer; running headers, page numbers "
            "and the masthead dropped; the enacting clause above the title and the signature after the last article "
            "are left out.",
            f"Latin look-alike letters read as Cyrillic inside Cyrillic words and as the words 'а', 'о', 'је' and list "
            f"labels ({report['looked']} letters in the issue; bpk_education.look_alikes).",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}).",
            f"Hyphens at line ends: the gazette divides words at line ends, so a hyphen there is kept only where it "
            f"joins the two words of a compound ({len(report['kept'])}: " + ", ".join(report["kept"])
            + f") and dropped where it divides a word ({len(report['divided'])}).",
            act["check"],
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
        "published": {"issue": act["issue"], "date": ISSUES[act["issue"]][1],
                      "source": f"the issue's masthead and date line ('{ISSUES[act['issue']][2]}')"},
    }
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
        # hyphens at line ends the issue's own words leave open, read on the page
        "compounds": ("Босанско-подрињском", "одгојно-образовног"),
        "divided": ("задржа-ти", "квалитет-но", "одвија-ње", "под-стичу", "прописа-но", "распоред-ити", "сјед-ишта",
                    "ужива-ју", "узев-ши"),
        "notes": [], "check": "",
    },
    "zakon-o-srednjem-obrazovanju-i-odgoju": {
        "title": "Закон о средњем образовању и одгоју",
        "issue": "10/11", "item": "431", "key": "СРЕДЊЕМ ОБРАЗОВАЊУ", "expected": 183,
        "amendments": [("5/16", "СРЕДЊЕМ ОБРАЗОВАЊУ", 0), ("9/20", "СРЕДЊЕМ ОБРАЗОВАЊУ", 0),
                       ("4/24", "СРЕДЊЕМ ОБРАЗОВАЊУ", 0), ("6/25", "SREDNJEM", 0)],
        # čl. 136 item в): 'члан IX.' / '(1). Устава …' at a line end, which the splitter reads as a paragraph '(1)'
        "rejoin": (("на које се односи члан IX.", "(1). Устава"),),
        "compounds": ("образовно-одгојног", "одгојно-образовног", "одгојно-образовном", "стручно-теоријску"),
        "divided": ("власти-ти", "дома-ће", "донесен-ом", "избор-ом", "опште-образовним", "осуђива-но", "пла-нови",
                    "под-стицања", "положен-им", "представља-ња", "примјерен-ог", "септе-мбру", "усмјерава-ња"),
        "notes": [], "check": "",
    },
    "zakon-o-visokom-obrazovanju": {
        "title": "Закон о високом образовању",
        "issue": "3/26", "item": "167", "key": "ВИСОКОМ ОБРАЗОВАЊУ", "expected": 161,
        "amendments": [],
        # čl. 34 st. (5): 'у тачкама а),' / 'б) и е) став (1)' at a line end, which the splitter reads as an item б)
        "rejoin": (("утврђених у тачкама а),", "б) и е) став (1)"),),
        "compounds": ("умјетничко-наставна", "умјетничко-наставне"),
        "divided": ("већ-им", "високо-образовног", "врше-ни", "кре-дити", "надзори-ма", "наставља-ње", "поло-женим",
                    "положе-ним", "прилаго-ђавања", "уписа-ним", "уписа-ног", "успјешно-сти"),
        "notes": [], "check": "",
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
