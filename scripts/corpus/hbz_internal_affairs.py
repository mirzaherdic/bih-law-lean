#!/usr/bin/env python3
"""Ingests the internal affairs laws of Kanton 10 / Hercegbosanska županija (roadmap phase 5; MH-233).

  python3 scripts/corpus/hbz_internal_affairs.py [--offline] [--only SLUG] [--dump]

The canton's laws on internal affairs and police officials, each in its current version
(corpus/sources/canton-10--police-and-weapons.md,
"Kanton 10: internal affairs laws (MH-233)" and "internal affairs laws, amendments of 10/26 (MH-1686)"):

  * Zakon o unutarnjim poslovima Kantona 10, Narodne novine Hercegbosanske županije 11/23 (22 December 2023, item 505,
    pp. 1179-1199), with 10/26 applied;
  * Zakon o policijskim službenicima Kantona 10, 11/23 (item 506, pp. 1199-1237), with 10/26 applied.

The amending laws of 10/26 are scans: transcription, edits, dates and notes in hbz_internal_affairs_amendments.py.

Both replaced earlier laws (Zakon o unutarnjim poslovima Kantona 10, 3/02 … 1/05; Zakon o policijskim službenicima
Kantona 10, 4/07, 8/08, 7/18), which are not ingested.

Source: the whole issue in the Government's gazette archive (https://www.vladahbz.com/narodne-novine/; the issues of
1996-2025 are free, 2026 needs a subscription). The issue is an InDesign file (Times New Roman, Identity-H with a
ToUnicode map) whose glyph ids are the font's standard ones (glyph id + 29 = the ASCII code for every Latin letter and
digit), so the text layer is what the page prints. The laws' text was typeset from an OCR-like source: the page prints
slips such as 'Bili' for 'BiH', 'I Icrcegovini' for 'Hercegovini', 'stavka (I)' for 'stavka (1)', 'ureduju' for
'uređuju'; they are kept as printed (corpus/README.md: text exactly as published) and listed in meta.json notes.

Reading: pdf_text.page_lines on the issue's pages 95-153 (pp. 1179-1237), lines joined as in the other cantonal
recipes (usk_education.joined_lines, rejoin; zdk_education.resolve_hyphens decides each hyphen at a line end), the act
cut from its title to its signature ('Broj: 01-02-…'), split into articles and checked word for word against the cut
text (zdk_education.check_words).

--offline uses the issue already in the act's raw/ folder; --dump prints the cut lines before splitting.
"""
import argparse
import collections
import datetime as dt
import hashlib
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import hbz_internal_affairs_amendments as amendments  # noqa: E402
import pdf_text  # noqa: E402  (loads the vendored pypdf)
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402
import zdk_health  # noqa: E402
import fetch_act  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402
from pypdf import PdfReader, PdfWriter  # noqa: E402

JURISDICTION = "canton-10"
GAZETTE_NAME = "Narodne novine Hercegbosanske županije"
ARCHIVE = "https://www.vladahbz.com/narodne-novine/"
ISSUE = {"number": "11/23", "url": "https://www.vladahbz.com/sadrzaj/slike/objave/2024/01/Narodne-novine-11.pdf",
         "file": "Narodne-novine-11-2023.pdf", "date": "2023-12-22",
         "sha256": "1886e964c9779c70a5a216e5faf978dc8b1c1de85b5dc900888d57bb1d615fbf",
         "dated_by": "the masthead, 'GODIŠTE XXVIII BROJ 11 LIVNO, 22. PROSINCA 2023. godine'"}
# The laws' pages in the file (0-based page indexes of the issue's pp. 1179-1237).
PAGES = range(94, 153)

ZUP = "zakon-o-unutarnjim-poslovima-kantona-10"
ZPS = "zakon-o-policijskim-sluzbenicima-kantona-10"
ACTS = {
    ZUP: {"title": "Zakon o unutarnjim poslovima Kantona 10", "item": "505", "pages": "1179-1199",
          "start": "O UNUTARNJIM POSLOVIMA", "signature": "Broj: 01-02-40.2/23",
          # read in their sentences: 'glaso-vanju' (čl. 32), 'jrolici-jski' (čl. 39, the page's slip for 'policijski', printed 'jrolicijski' inside
          # a line in čl. 43) are divisions; 'drugiH-poslova' (čl. 25: 'obavljanje drugiH-' / 'poslova') is the page's
          # one token 'drugiHposlova' divided by the typesetting (no space before or after the hyphen), kept as one token
          # 'protu-elektronske' (čl. 12) was a compound by the corpus's count in MH-233, which other acts' texts have changed since
          "compounds": ("protu-elektronske",), "divisions": ("glaso-vanju", "jrolici-jski", "drugiH-poslova"),
          "continues": (), "breaks": (),
          # section titles the layout step put at the end of a paragraph (čl. 36 st. (10): 'javnosti' / 'Odjeljak B.
          # Postupak izbora, …', the title printed in bold over two lines after the paragraph's last word) or that the
          # splitter kept in the paragraph before because the title ends with a full stop (after čl. 75)
          "sections": ("Odjeljak B. Postupak izbora, imenovanje i mandat policijskog komesara",
                       "Odjeljak B. Međusobni odnosi i suradnja u kaznenim stvarima Uprave policije s drugim policijskim "
                       "tijelima i agencijama za provođenje zakona u Bosni i Hercegovini."),
          "rejoin": (),
          # a paragraph whose printed number is misprinted '(.2)' (čl. 22; read on the page: a line of its own after
          # st. (1)), so the splitter kept it in st. (1); an entry of its own
          "paragraphs": (("čl. 22", "(.2) Ukoliko ministar"),)},
    ZPS: {"title": "Zakon o policijskim službenicima Kantona 10", "item": "506", "pages": "1199-1237",
          "start": "O POLICIJSKIM SLUŽBENICIMA", "signature": "Broj: 01-02-43.2/23",
          # read in their sentences: '(benifici-rani staž)' and 'pravedan i trans-parenlan.' (the page's slip for
          # 'transparentan') are divisions; 'u Bosni i Hercegovini-' / 'danom saznanja' (the item on the end of the
          # employment of a candidate for public office) keeps the hyphen the page prints with no space around it: the
          # typesetting breaks a line at a hyphen in the text, never between two words
          "compounds": ("Hercegovini-danom",), "divisions": ("(benifici-rani", "trans-parenlan."),
          "continues": (), "breaks": (), "sections": (),
          # a citation broken at a line end before '(a)' (čl. 5 st. (2): 'članku III. I.' / '(a) Ustava Federacije …')
          "rejoin": (("članku III. I.", "(a) Ustava Federacije"),),
          # paragraphs whose printed number is misprinted '(3 ' (čl. 69) and '(5 )' (čl. 80), each on a line of its own
          # after the paragraph before, so the splitter kept them in it; entries of their own
          "paragraphs": (("čl. 69", "(3 Policijski službenici sudjeluju"), ("čl. 80", "(5 )Vlada će"))},
}

RUNNING = re.compile(r"^(NARODNE NOVINE|HERCEGBOSANSKE ŽUPANIJE|Str\. \d+ - Broj \d+|\d{1,2}\. prosinca 2023\.)$")


def fetch(folder: Path, offline: bool) -> bytes:
    raw = usk.fetch(ISSUE["url"], folder / "raw" / ISSUE["file"], offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != ISSUE["sha256"]:
        raise SystemExit(f"{ISSUE['number']}: SHA-256 {digest}, expected {ISSUE['sha256']}")
    return raw


def law_pages(raw: bytes) -> bytes:
    """The issue's pages with the two laws, as a PDF of their own (reading the whole 164-page issue is slow)."""
    reader, writer = PdfReader(io.BytesIO(raw)), PdfWriter()
    for i in PAGES:
        writer.add_page(reader.pages[i])
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


def lines_of(raw: bytes) -> tuple[list[str], list[tuple[str, str]], collections.Counter, list]:
    """The joined lines, the line-end hyphens kept by usk_education.join, and the words printed inside a line of the
    laws' pages (zdk_health.inline_words), and the bold article titles (bold_headings)."""
    pages = pdf_text.page_lines(law_pages(raw), skip_white=True)
    pages = [(top, bottom, [line for line in lines if not RUNNING.match(line.text.strip())])
             for top, bottom, lines in pages]
    lines, hyphens = usk.joined_lines(pages)
    return lines, hyphens, zdk_health.inline_words(pages), bold_headings(pages)


ARTICLE_LINE = re.compile(r"^Članak (\d+) ?\.$")


def bold(line) -> bool:
    return "Bold" in line.font_start and "Bold" in line.font_end


def bold_headings(pages: list) -> list[list[tuple[int, list[str]]]]:
    """The article titles as the pages set them: the bold lines right after each bold 'Članak N.' line, as words. The
    police officials law prints its titles without parentheses ('Predmet Zakona'), so the layout step joins a title to
    the first line of the text after it; the bold face tells them apart. Returns one list per run of articles numbered
    from 1 (the acts on the pages, in order), each a list of (N, the title's words); act_articles takes the one run
    whose numbers are the act's."""
    runs: list[list[tuple[int, list[str]]]] = []
    current = None
    for _top, _bottom, lines in pages:
        for line in lines:
            if line.y > 760:   # the running header, over which a title continues onto the next page (čl. 69)
                continue
            m = ARTICLE_LINE.match(line.text.strip())
            if m and bold(line):
                if int(m.group(1)) == 1 or not runs:
                    runs.append([])
                runs[-1].append((int(m.group(1)), []))
                current = runs[-1][-1][1]
            elif current is not None and bold(line) and not fetch_act.DIVISION.match(line.text):
                current.extend(re.findall(r"[^\W_]+", line.text))
            else:
                current = None
    return runs


def set_headings(articles: list[dict], titles: list[tuple[int, list[str]]], act: dict) -> list[str]:
    """Each article's title (bold_headings) becomes its heading: a heading split_articles already took (a title in
    parentheses) must hold the same words; otherwise the title's words are taken from the start of the first paragraph
    (a line of its own, or joined to the text). Returns the articles whose title was taken from the text."""
    numbered = [a for a in articles if re.fullmatch(r"čl\. \d+", a["article"])]
    if [n for n, _ in titles] != [int(a["article"][4:]) for a in numbered]:
        raise SystemExit(f"{act['title']}: the bold titles do not match the articles")
    moved = []
    for a, (_n, words) in zip(numbered, titles):
        if not words:
            raise SystemExit(f"{act['title']}: {a['article']} has no bold title")
        if "heading" in a:
            if "".join(re.findall(r"[^\W_]+", a["heading"])) != "".join(words):   # a title may divide a word
                raise SystemExit(f"{act['title']}: {a['article']} heading {a['heading']!r} is not the bold title {words}")
            continue
        first = a["paragraphs"][0]
        target, got, cut_at = "".join(words), "", None
        for m in re.finditer(r"[^\W_]+", first):   # the words of the text up to the title's letters (a title may divide a word)
            got += m.group(0)
            if not target.startswith(got):
                break
            if got == target:
                cut_at = m.end()
                break
        if cut_at is None:
            raise SystemExit(f"{act['title']}: {a['article']} does not open with its title {words}: {first[:80]!r}")
        heading, rest = first[:cut_at].strip(), first[cut_at:].strip()
        if "\n" in heading:
            raise SystemExit(f"{act['title']}: {a['article']} title runs over a list line")
        paragraphs = a.pop("paragraphs")
        a["heading"] = heading
        a["paragraphs"] = ([rest] if rest else []) + paragraphs[1:]
        moved.append(a["article"])
    return moved


def join_title_divisions(lines: list[str]) -> tuple[list[str], list[str]]:
    """A chapter title in capitals divided at a line end ('POGLAVLJE V - DISCIPLINSKA ODGOVO-' / 'RNOST POLICIJSKOG
    KOMESARA', the interior law before čl. 48): the next line is joined to it without the hyphen."""
    out, joined = [], []
    for line in lines:
        if out and re.match(r"^POGLAVLJE\b.*[A-ZČĆŽŠĐ]-$", out[-1]) and re.match(r"^[A-ZČĆŽŠĐ]{2,}", line):
            joined.append(f"{out[-1][-25:]!r} / {line[:25]!r} (a chapter title, hyphen dropped)")
            out[-1] = out[-1][:-1] + line
        else:
            out.append(line)
    return out, joined


def split_sections(lines: list[str], act: dict) -> list[str]:
    """Each listed section title printed at the end of a paragraph line goes on a line of its own."""
    out = []
    for line in lines:
        for title in act["sections"]:
            if line.endswith(" " + title):
                out.append(line[:-len(title) - 1])
                line = title
                break
        out.append(line)
    return out


def move_sections(articles: list[dict], act: dict) -> list[str]:
    """A listed section title the splitter left as the last line of an article's last paragraph becomes the last
    part ('Odjeljak …') of the articles after it, until the next title of a division."""
    moved = []
    for i, a in enumerate(articles):
        if not a["paragraphs"]:
            continue
        last = a["paragraphs"][-1].split("\n")
        if last[-1] not in act["sections"]:
            continue
        title = last[-1]
        a["paragraphs"][-1] = "\n".join(last[:-1])
        old = a.get("part", "")
        for b in articles[i + 1:]:
            if b.get("part", "") != old:
                break
            parts = b["part"].split(" / ")
            b["part"] = " / ".join((parts[:-1] if parts[-1].startswith("Odjeljak") else parts) + [title])
        moved.append(f"{a['article']}: {title}")
    for title in act["sections"]:
        if not any(title in m for m in moved) and not any(a.get("part", "").endswith(title) for a in articles):
            raise SystemExit(f"{act['title']}: section title {title!r} not placed")
    return moved


def split_paragraphs(articles: list[dict], act: dict) -> list[str]:
    """A line listed in the act's "paragraphs" (a paragraph whose printed number is misprinted, on a line of its own)
    starts an entry of its own."""
    done = []
    for article, start in act.get("paragraphs", ()):
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if f"\n{start}" in p]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: no single line {start!r} in {article}")
        k = found[0]
        head, tail = a["paragraphs"][k].split(f"\n{start}", 1)
        a["paragraphs"][k:k + 1] = [head, start + tail]
        done.append(f"{article}: '{start[:12]}…'")
    return done


def rejoin_listed(articles: list[dict], act: dict) -> list[str]:
    """Line breaks listed in the act's "rejoin" (each read on the page: a sentence that goes on) are joined."""
    joined = []
    for a_end, b_start in act["rejoin"]:
        found = [(a, k) for a in articles for k, p in enumerate(a["paragraphs"]) if f"{a_end}\n{b_start}" in p]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: no single line break {a_end!r} / {b_start!r}")
        a, k = found[0]
        a["paragraphs"][k] = a["paragraphs"][k].replace(f"{a_end}\n{b_start}", f"{a_end} {b_start}")
        joined.append(f"{a['article']}: {a_end[-25:]!r} / {b_start[:25]!r}")
    return joined


# A citation broken at a line end before a paragraph number ('iz članka 23. stavak' / '(1) točka b) ovog Zakona', the
# interior law čl. 11, 21, 25; the police officials law čl. 87, 119, 130, 131): the next line opens with '(N)' and was
# read as a paragraph or a line of its own.
CITATION_END = re.compile(r"\b(stav(ak|ka|ku|kom|ci|aka|cima|kama)|st\.)$")


def rejoin_citations(articles: list[dict]) -> list[str]:
    joined = []
    for a in articles:
        paragraphs = a["paragraphs"]
        k = 0
        while k < len(paragraphs) - 1:
            if CITATION_END.search(paragraphs[k]) and re.match(r"\(\d+\)", paragraphs[k + 1]):
                joined.append(f"{a['article']}: {paragraphs[k][-25:]!r} / {paragraphs[k + 1][:25]!r}")
                paragraphs[k] = paragraphs[k] + " " + paragraphs.pop(k + 1)
            else:
                k += 1
        for k, p in enumerate(paragraphs):
            lines = p.split("\n")
            m = 0
            while m < len(lines) - 1:
                if CITATION_END.search(lines[m]) and re.match(r"\(\d+\)", lines[m + 1]):
                    joined.append(f"{a['article']}: {lines[m][-25:]!r} / {lines[m + 1][:25]!r}")
                    lines[m] = lines[m] + " " + lines.pop(m + 1)
                else:
                    m += 1
            paragraphs[k] = "\n".join(lines)
    return joined


_CORPUS_WORDS: list = []


def corpus_words() -> collections.Counter:
    """Every word of the other acts in corpus/ (their texts are dehyphenated), counted as zdk_health.inline_words
    counts the issue's: lower case, outer punctuation stripped, and under '#' each part of a hyphenated word. A
    hyphenated word whose joined form those acts print more often is left out as a whole word (a division left in
    another text). As the Kanton 10 health recipe reads 11/05 (MH-231): the pages alone settle few of the divisions."""
    if _CORPUS_WORDS:
        return _CORPUS_WORDS[0]
    tokens = collections.Counter()
    for path in sorted((ROOT / "corpus").glob("*/*/articles.jsonl")):
        if path.parent.parent.name == JURISDICTION and path.parent.name in ACTS:
            continue
        for line in path.read_text(encoding="utf8").splitlines():
            for paragraph in json.loads(line)["paragraphs"]:
                for token in paragraph.split():
                    tokens[token.strip(zdk_health.PUNCTUATION).lower()] += 1
    words = collections.Counter()
    for token, n in tokens.items():
        if "-" not in token.strip("-") or tokens[token.replace("-", "")] <= n:
            words[token] += n
        for part in token.split("-"):
            words["#" + part] += n
    _CORPUS_WORDS.append(words)
    return words


def combined_words(words: collections.Counter, hyphens: list[tuple[str, str]]) -> collections.Counter:
    """The issue's words and the corpus's; where the issue itself prints one form of a word divided at a line end
    inside a line and not the other ('radnopravni', čl. 39 and 63, where other acts print 'radno-pravni' too), the
    corpus's count of the other form is left out: the act's own spelling decides."""
    combined = words + corpus_words()
    for a, b in hyphens:
        hyphenated = f"{a}-{b}".strip(zdk_health.PUNCTUATION).lower()
        joined = (a + b).strip(zdk_health.PUNCTUATION).lower()
        if words[joined] and not words[hyphenated]:
            combined[hyphenated] = 0
        elif words[hyphenated] and not words[joined]:
            combined[joined] = 0
    return combined


def cut(lines: list[str], act: dict) -> list[str]:
    starts = [i for i in range(1, len(lines)) if lines[i] == act["start"] and lines[i - 1] == "ZAKON"]
    if len(starts) != 1:
        raise SystemExit(f"{act['title']}: {len(starts)} starts")
    start = starts[0] - 1
    end = next(i for i in range(start, len(lines)) if lines[i].startswith(act["signature"]))
    block = end - 2   # the signature block, joined into one line by the layout step, and 'SKUPŠTINA'
    if lines[block] != "Bosna i Hercegovina Federacija Bosne i Hercegovine Hercegbosanska županija" or (
            lines[end - 1] != "SKUPŠTINA"):
        raise SystemExit(f"{act['title']}: no signature block above {act['signature']!r}: {lines[block:end]}")
    return lines[start:block]


def act_articles(raw: bytes, act: dict, dump: bool) -> tuple[list[dict], dict]:
    lines, hyphens, words, titles = lines_of(raw)
    lines = cut(lines, act)
    lines, dropped, joined = usk.rejoin(lines, hyphens, act["continues"], act["breaks"])
    lines, divisions, compounds = zdk_health.dehyphenate(lines, hyphens, combined_words(words, hyphens), act)
    decided = {"divisions": divisions, "compounds": compounds}
    if dump:
        print("\n".join(lines))
    lines, title_joins = join_title_divisions(lines)
    joined += title_joins
    lines = split_sections(lines, act)
    articles = usk.unmask(split_articles(usk.mask(lines)))
    sections = move_sections(articles, act)
    joined += rejoin_listed(articles, act)
    split = split_paragraphs(articles, act)
    numbers = [int(a["article"][4:]) for a in articles if re.fullmatch(r"čl\. \d+", a["article"])]
    runs = [run for run in titles if [n for n, _ in run] == numbers]
    if len(runs) != 1:
        raise SystemExit(f"{act['title']}: {len(runs)} runs of bold titles match the articles")
    headings = set_headings(articles, runs[0], act)
    joined += rejoin_citations(articles)
    first = next(i for i, line in enumerate(lines) if line.startswith(("DIO ", "POGLAVLJE", "Članak")))
    # check_words reads 'Član N.' and from the first such line on, so a dummy one goes before the first chapter title
    zdk.check_words(["Član 0."] + [re.sub(r"^Članak\b", "Član", line) for line in lines[first:]], articles, act)
    problems = check_sequence(articles)
    if problems:
        print(f"{act['title']}: sequence: {problems[:8]}", file=sys.stderr)
    return articles, {"joined": joined, "hyphens": decided, "headings": headings, "dropped": dropped,
                      "sections": sections, "split": split}


def build(slug: str, offline: bool, dump: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    articles, report = act_articles(fetch(folder, offline), act, dump)
    print(f"{slug}: {count_articles(articles)} articles; joined {len(report['joined'])}; "
          f"headings {len(report['headings'])}", file=sys.stderr)
    if dump:
        return 0
    log = amend.apply(articles, amendments.edits(slug))
    write(slug, act, articles, report, log)
    return 0


def write(slug: str, act: dict, articles: list[dict], report: dict, log: list[str]) -> None:
    folder = ROOT / "corpus" / JURISDICTION / slug
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} {ISSUE['number']}, {amendments.NUMBER}",
        "published": {"issue": ISSUE["number"], "date": ISSUE["date"], "source": f"{ARCHIVE} ({ISSUE['dated_by']})"},
        "source_urls": [ISSUE["url"], amendments.LAWS[slug]["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "validity": amendments.validity(slug),
        "notes": amendments.NOTES[slug] + NOTES.get(slug, []) + [
            f"Edits applied: {'; '.join(log)}.",
            f"Text of 11/23 as extracted (scripts/corpus/hbz_internal_affairs.py) from the whole issue {ISSUE['number']} in the "
            f"Government's gazette archive, pp. {act['pages']} (item {act['item']}).",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
        ] + ([f"Hyphens at line ends: " + "; ".join(f"{k}: {', '.join(v)}" for k, v in report["hyphens"].items() if v) + "."]
             if any(report["hyphens"].values()) else [])
          + ([f"Article titles printed without parentheses in bold and read by the layout step onto the text after them, "
              f"moved to the heading by the bold face: " + ", ".join(report["headings"]) + "."]
             if report["headings"] else [])
          + ([f"Paragraphs whose printed number is misprinted, each on a line of its own, made entries of their own "
              f"(kept as printed; coverage reads them as unnumbered paragraphs): " + "; ".join(report["split"]) + "."]
             if report["split"] else [])
          + ([f"Section titles the splitter kept in the paragraph before them, made the section of the articles after "
              f"them: " + "; ".join(report["sections"]) + "."] if report["sections"] else []),
    }
    folder.mkdir(parents=True, exist_ok=True)
    amendments.write_amending_act(slug, folder)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial",):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")


SOURCE_NOTE = (
    "Source: the whole issue Narodne novine Hercegbosanske županije 11/23 of 22. 12. 2023 in the Government's gazette "
    "archive (https://www.vladahbz.com/narodne-novine/; the issues of 1996-2025 are free, 2026 needs a subscription). The "
    "Ministry of Internal Affairs of Kanton 10 posts no law files; its list of the laws it applies (Dokumenti, "
    "Propisi-MUP-K10-2.docx, 2024) names both laws as '11/23'. The issue is an InDesign file (Times New Roman as CID fonts "
    "with ToUnicode maps, no page image on the laws' pages) whose glyph ids are the font's standard ones, so the text layer "
    "is what the page prints.")
SLIPS_NOTE = (
    "The text was typeset from an OCR-like source and the page prints its slips; they are kept as printed (corpus/README.md: "
    "text exactly as published) and norms give the intended word where it matters: e.g. 'Bili' for 'BiH' (the glyphs B, i, "
    "l, i), 'I Icrcegovini' / 'I lercegovinc' / 'i lercegovinc' for 'Hercegovini/-e', 'ureduju' for 'uređuju', 'Upravc', "
    "'l Iprave' for 'Uprave', 'stavka (I)' for 'stavka (1)', 'jrolicijski' for 'policijski', 'ćc sc' for 'će se'.")
NOTES: dict[str, list[str]] = {
    ZUP: [
        "The base, 11/23: Zakon o unutarnjim poslovima Kantona 10, adopted by the Assembly of Hercegbosanska županija at its "
        "session of 22. 11. 2023 (preamble), published in 11/23 as item 505 (pp. 1179-1199). The signature reads 'Broj: "
        "01-02-40.2/23 Tomislavgrad, 26. rujna 2023. godine', as printed (the preamble names the session of 22. 11. 2023).",
        SOURCE_NOTE, SLIPS_NOTE,
        "Paragraph numbers as printed: čl. 22 prints its second paragraph '(.2)'; it is an entry of its own, read as an "
        "unnumbered paragraph (coverage 'čl. 22 ¶2'). The final article prints 'Hercegbosanske upanije' with no glyph for "
        "'Ž'.",
        "Entry into force: čl. 89, 'osmog dana od dana objavljivanja' (11/23 of 22. 12. 2023: 30. 12. 2023). Čl. 88 repeals "
        "the Zakon o unutarnjim poslovima Kantona 10 ('3/02. 6/03, 11/03. 1/05, i 7/18'), which is not in corpus/.",
    ],
    ZPS: [
        "The base, 11/23: Zakon o policijskim službenicima Kantona 10, adopted by the Assembly of Hercegbosanska županija at its "
        "session of 22. 11. 2023, published in 11/23 as item 506 (pp. 1199-1237; 'Broj: 01-02-43.2/23 Tomislavgrad, 22. "
        "studenog 2023. godine').",
        SOURCE_NOTE, SLIPS_NOTE,
        "Paragraph numbers as printed: the first paragraph of čl. 43, 59, 88, 109, 111 and 115 is printed '(l)', of čl. 80 "
        "'1)' and of čl. 116 '(1 )'; čl. 69 prints its third paragraph '(3 ' and čl. 80 its fifth '(5 )' (entries of their "
        "own); these are read as unnumbered paragraphs (coverage '¶'). Čl. 133 prints its paragraphs '1)' to '6)' and is one "
        "entry. The tables of čl. 101 st. (2) (annual leave) and čl. 114 st. (3) (fines by points) come out of the text "
        "layer as one run of cells and are kept so.",
        "Entry into force: čl. 136, 'osmog dana od dana objave' (11/23 of 22. 12. 2023: 30. 12. 2023). Čl. 134 repeals the "
        "Zakon o policijskim službenicima Kantona 10 (4/07, 8/08 i 7/18), which is not in corpus/.",
    ],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", action="store_true")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline, args.dump)
    return 0


if __name__ == "__main__":
    sys.exit(main())
