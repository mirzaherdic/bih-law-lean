#!/usr/bin/env python3
"""Ingests the spatial planning and construction law of Bosansko-podrinjski kanton Goražde (roadmap phase 5; MH-190)
from Službene novine Bosansko-podrinjskog kantona Goražde.

  python3 scripts/corpus/bpk_spatial.py [--offline]

  * Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde, Prečišćeni tekst 7/13 (item 521a;
    established by the Assembly's Ustavna i zakonodavno-pravna komisija on 28. 5. 2013 from the law 15/09 and the
    amending law 4/13), with the amending laws 16/13, 6/15, 7/17, 8/22, 11/24 and 7/26 applied by amend.py
    (scripts/corpus/amendments/canton-bosansko-podrinjski-zakon-o-prostornom-uredjenju-i-gradjenju.json). No
    consolidated text after 7/13 has been published.

The issues are read as zdk_education.py reads the issues of Službene novine ZDK (MH-175): the text layer, running
headers dropped, lines joined into paragraphs, each hyphen at a line end decided (kept for a compound, dropped for a
word division), the act cut from its title to the signature, split into articles, every word of the cut text checked
to be in the articles in order, and every text an edit inserts checked word for word against the amending act in its
issue. Issues 7/17 and 8/22 print the Assembly's acts in Cyrillic only: their text is transliterated to Latin
(Serbian Cyrillic to Bosnian Latin, letter by letter) before the inserted words are looked up.

--offline uses the issues already in the act's raw/ folder.
"""
import argparse
import dataclasses
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402
from fetch_act import count_articles  # noqa: E402

ROOT = HERE.parents[1]
JURISDICTION = "canton-bosansko-podrinjski"
SLUG = "zakon-o-prostornom-uredjenju-i-gradjenju"
GAZETTE_NAME = "Službene novine Bosansko-podrinjskog kantona Goražde"
LISTING = "https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/"
ASSEMBLY = "https://bpkg.gov.ba/skupstina/3145/zakoni/"

# Each issue: its URL in the Government's archive, its date and masthead (as the first page prints them).
ISSUES = {
    "7/13": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-07-13.pdf", "2013-05-30",
             "Godina XVI–Broj 7, 30.maj/svubanj 2013."),
    "16/13": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-16-13.pdf", "2013-12-31",
              "Godina XVI–Broj 16, 31.decembar/prosinac 2013."),
    "6/15": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-06-151.pdf", "2015-06-25",
             "Godina XVIII–Broj 6, 25. jun/lipanj 2015."),
    "7/17": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-7-17.pdf", "2017-07-04",
             "Година XX–Број 7, 04.јул/српањ 2017."),
    "8/22": ("https://www.bpkg.gov.ba/media/images/2022/10/novine-08-22.pdf", "2022-09-16",
             "Година XXV–Број 8, 16. септембар/рујан 2022."),
    "11/24": ("https://bpkg.gov.ba/media/images/2024/12/Broj-11-2.pdf", "2024-12-10",
              "Godina XXVII–Broj 11, 10. decembar/prosinac 2024."),
    "7/26": ("https://bpkg.gov.ba/media/images/2026/06/novine-7-26.pdf", "2026-06-04",
             "Godina XXIX–Broj 7, 4. jun/lipanj 2026."),
}
CYRILLIC_ISSUES = ("7/17", "8/22")
# The Assembly's copy of the consolidated text 7/13 (its list of laws, ASSEMBLY): the same text set in other lines,
# used to decide line-end hyphens (resolve_hyphens). Not the gazette: its enacting clause leaves the session's date
# blank ('na sjednici održanoj dana ________2013. godine').
ASSEMBLY_COPY = ("https://www.bpkg.gov.ba/media/images/2011/05/Zakon-o-prostornom-ure%C4%91enju-i-gra%C4%91enju-BPK-"
                 "Gora%C5%BEde-Pre%C4%8Di%C5%A1%C4%87eni-tekst-Sl-novine-BPK-7_13.pdf", "assembly-copy-7-13.pdf")

# The running header of every page: "30. maj/svibanj 2013." and "Broj 7 – strana 1194", on lines of their own or
# together on one line; in the Cyrillic issues "16. септембар/рујан 2022." and "Број 8 – страна 1971". The masthead
# of an issue's first page ("Godina XVIII–Broj 6", "GORAŽDE", "Akontacija za II kvartal …") is dropped too: only the
# amending acts 6/15 and 11/24 run over a first page.
_NUMBER = r"(Broj|Број) \d+\s*[–-]\s*(strana|страна) \d+"
_DATE = r"\d{1,2}\.\s?[a-zčćšžđа-шђјљњћџ]+\s?/\s?[a-zčćšžđа-шђјљњћџ]+ \d{4}\."
HEADER = re.compile(rf"^(?=\S)(({_NUMBER}|{_DATE})\s*)+$|^(Godina|Година) [XVIL]+\s*[–-]\s*(Broj|Број) \d+$"
                    r"|^(GORAŽDE|ГОРАЖДЕ)$|^(Akontacija|Аконтација) za |^uključujući i pretplatu za ")

zdk.HEADER = HEADER
# A running header the text layer puts on the line of a column's first line ('… čiji Broj 7 – strana 1194', čl. 188):
# cut off that line's end or start.
INLINE_HEADER = re.compile(rf"\s+({_NUMBER}|{_DATE})$|^({_NUMBER}|{_DATE})\s+")
INLINE: list[str] = []
_page_lines = zdk.page_lines


def page_lines(raw, pictures, translate):
    out = []
    for bottom, top, lines in _page_lines(raw, pictures, translate):
        kept = []
        for line in lines:
            text = INLINE_HEADER.sub("", line.text)
            if text != line.text:
                INLINE.append(line.text)
                line = dataclasses.replace(line, text=text)
            kept.append(line)
        out.append((bottom, top, kept))
    return out


zdk.page_lines = page_lines


def cut(lines: list[str], act: dict) -> list[str]:
    """The act from its title (the first title line after its item number) to the line before the next item's
    number: the consolidated text ends with its last article, with no signature."""
    item = lines.index(act["item"])
    start = next(i for i in range(item, len(lines)) if lines[i] in zdk.TITLES)
    end = lines.index(act["next_item"], start)
    return lines[start:end]


zdk.cut = cut
zdk.TITLES = zdk.TITLES + ("Z A K O N",)
# zdk_education.broken joins a line that starts "N. " to a line ending in a comma (a citation going on: "(član 65.,"
# / "70. i 73. …"); this act prints numbered list items after items that end in a comma ("urbanističke
# saglasnosti," / "2. dokaz o pravu građenja …", čl. 114, 129, 139): such a line starts an item.
_zdk_broken = usk.broken


def broken(a: str, b: str) -> bool:
    if re.search(r"\bstavovi$", a) and re.match(r"^\(\d+\) i \(\d+\)", b):   # 'članu 95. stavovi' / '(2) i (3) i …' (čl. 98)
        return True
    if a.endswith(",") and re.match(r"^\d{1,2}\.\s+(?!(i|ili|do|od|stav\w*|godine)\b)[a-zčćšžđ]{2,}", b):
        return False
    return _zdk_broken(a, b)


usk.broken = broken
zdk.SIGNATURE = re.compile(r"^(Broj|Број):")   # the amending acts' signature, also in the Cyrillic issues

CHECK = (
    "Amendment check (2026-12-20): the text of every issue of Službene novine BPK Goražde in the Government's archive "
    "from 2009 to 15/26 (15. 12. 2026; 257 files) was searched for 'prostorn… uređenj…' with 'zakon' nearby, for "
    "amending laws naming the law ('Zakon o izmjen…/dopun… … prostornom uređenju', in the issues' tables of contents "
    "and texts) and, in the Cyrillic issues, for the edits of čl. 188: it holds the law 15/09, the amending law 4/13, "
    "the consolidated text 7/13, the amending laws 16/13, 6/15, 7/17, 8/22, 11/24 and 7/26, the Assembly's decisions "
    "on the amendments proposed to the drafts (5/13, 1/14, 7/15) and the drafts in the Government's work programmes "
    "(4/14, 5/17; in Cyrillic 6/12, 7/17), searched in Cyrillic too ('Закон о измјенама … просторном уређењу'). Each "
    "amending law cites the ones before it ('7/13 - prečišćeni tekst, 16/13 i 6/15, 7/17, 8/22 i 11/24', 7/26 čl. 1). "
    "The judgment of the Constitutional Court of the FBiH U-55/23 of 13. 12. 2024 (1/25, item 1) holds that čl. 149 "
    "and 151 ('Prečišćeni tekst … broj: 7/13, 16/13, 6/15, 7/17 i 8/22') do not violate the City of Goražde's right "
    "to local self-government ('nije povrijeđeno pravo na lokalnu samoupravu Grada Goražde') and changes no text. No "
    "other amending law, authentic interpretation or judgment on the law. Not checked: issues after 15/26.")

ACT = {
    "title": "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    "issue": "7/13", "item": "521a)", "next_item": "522", "expected": None,
    # line-end hyphens that neither the act's text nor the Assembly's copy decides (read on the page): 'radio-' /
    # 'postrojenja' (čl. 9; the copy prints 'radio postrojenja'); 'urbanisti-čko-' / 'građevinsku', printed so inside
    # a line, the second hyphen at the line end
    "compounds": ("radio-postrojenja", "čko-građevinsku"),
    # word divisions the copy does not print joined inside a line (it breaks them too, or words them otherwise);
    # 'or-' / 'anu' and 'podniije-' / 'lo' are printed so ('oranu' for 'organu', 'podniijelo')
    "divided": ("urbanisti-čko", "formulis-anjem", "im-ovinskopravni", "in-žinjerskim", "mo-ntažu", "or-anu", "podniije-lo",
                "prostornoin-formacionog", "slje-dećih", "vodosna-bdijevanje", "vodosnab-dijevanje", "za-snovanim"),
    # lines of one sentence that the layout left apart, rejoined (article, end of the line, start of the next; read in
    # the issue): a citation or date going on ('br.' / '25/06)', 'do 10.11.' / '2000. godine', 'tačkama b, c. i' / 'd. stava (2)', 'alineje' / '4. ovoga'),
    # and a dash that goes on with the sentence, not a list item ('organizaciju' / '– Zavod', 'zemljišta' / '-
    # prostora', 'tehnologije rada' / '– ako se radi', 'nadležnim organima' / '– upravama', 'projektanata' / '-
    # inžinjerskoj komori.')
    "rejoin": (("čl. 18", "br.", "25/06)"), ("čl. 41", "stručno-upravnu organizaciju", "– Zavod"),
               ("čl. 63", "tačkama b, c. i", "d. stava (2)"), ("čl. 66", "tehnologije rada", "– ako se radi"),
               ("čl. 78", "nadležnim organima", "– upravama"), ("čl. 80", "korištenja zemljišta", "- prostora"),
               ("čl. 100", "individualnih projektanata", "- inžinjerskoj komori."),
               ("čl. 157", "alineje", "4. ovoga"), ("čl. 135", "do 10.11.", "2000. godine")),
    # (issue, item number of the act in the issue)
    "amendments": [("16/13", "1035"), ("6/15", "325"), ("7/17", "432"), ("8/22", "716"), ("11/24", "1298"),
                   ("7/26", "630")],
}

CYRILLIC = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
                    ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p",
                     "r", "s", "t", "ć", "u", "f", "h", "c", "č", "dž", "š",
                     "A", "B", "V", "G", "D", "Đ", "E", "Ž", "Z", "I", "J", "K", "L", "Lj", "M", "N", "Nj", "O", "P",
                     "R", "S", "T", "Ć", "U", "F", "H", "C", "Č", "Dž", "Š"]))


def latin(text: str) -> str:
    return "".join(CYRILLIC.get(c, c) for c in text)


def unhyphenated(text: str) -> str:
    """Text with every hyphen between two letters dropped: the amending acts' text keeps the gazette's line-end
    hyphens (word divisions and compounds alike), so inserted words are looked up in both texts without them."""
    return re.sub(r"(?<=[^\W\d_])-\s?(?=[^\W\d_])", "", text)


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """usk_education.check_inserted on the texts without hyphens between letters."""
    usk.check_inserted([json.loads(unhyphenated(json.dumps(e, ensure_ascii=False))) for e in edits],
                       {n: unhyphenated(t) for n, t in texts.items()})


def raw_name(number: str) -> str:
    return ISSUES[number][0].rsplit("/", 1)[1]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    return usk.fetch(ISSUES[number][0], folder / "raw" / raw_name(number), offline)


def check_words(lines: list[str], articles: list[dict], act: dict) -> None:
    """zdk_education.check_words, counting from the line after the title's last line ('KANTONA GORAŽDE (Prečišćeni
    tekst)'): the first division title, 'OPĆE ODREDBE', comes before 'Član 1.'."""
    lines = lines[next(i for i, line in enumerate(lines) if line.endswith("(Prečišćeni tekst)")) + 1:]

    def words(text):
        return re.findall(r"[^\W_]+", text.replace("Član", " "))
    expected = [w for w in words(" ".join(lines)) if not w.isdigit()]
    got = []
    previous: list[str] = []
    for a in articles:
        path = [t for t in a.get("part", "").split(" / ") if t]
        for level, title in enumerate(path):
            if path[:level + 1] != previous[:level + 1]:
                got += words(title)
        previous = path
        if a.get("section"):
            got += words(a["section"])
        got += words(a["article"].removeprefix("čl. "))
        got += words(a.get("heading", ""))
        for p in a["paragraphs"]:
            got += words(p)
    got = [w for w in got if not w.isdigit()]
    if expected != got:
        import difflib
        for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(a=expected, b=got, autojunk=False).get_opcodes():
            if tag != "equal":
                print(tag, expected[max(0, i1 - 3):i2 + 3], got[max(0, j1 - 3):j2 + 3], file=sys.stderr)
        raise SystemExit(f"{act['title']}: the articles do not hold the cut text word for word")


zdk.check_words = check_words

# The act's parts: "N. dio" on a line of its own and the part's title in capitals on the lines below (before
# 'Član 1.' the unnumbered 'OPĆE ODREDBE'); inside a part, chapters "I - NAČELA", "I. KRIVIČNA DJELA", numbered anew
# in each part. split_articles reads neither "N. dio" nor a title line that starts with "I " ('SISTEM PLANIRANJA' /
# 'I UREĐENJA PROSTORA'), so the part titles are taken out before the split and put back as the first level of
# "part" ("1. dio SISTEM PLANIRANJA I UREĐENJA PROSTORA / I - OSNOVNI PRINCIPI PROSTORNOG PLANIRANJA").
PART_NUMBER = re.compile(r"^\d\. dio$")
CHAPTER_LINE = re.compile(r"^[IVX]+\s*[-–.]\s")
_split_articles = zdk.split_articles


def split_articles(lines: list[str], **kwargs) -> list[dict]:
    kept: list[str] = []
    parts: dict[str, str] = {}   # article heading line ("Član 62.") → the part that starts there
    pending: list[str] = []
    i = 0
    while i < len(lines):
        line = lines[i]
        if PART_NUMBER.match(line) or (line == "OPĆE ODREDBE" and not any(k.startswith("Član ") for k in kept)):
            title = [line]
            i += 1
            while i < len(lines) and zdk_is_caps(lines[i]) and not CHAPTER_LINE.match(lines[i]):
                title.append(lines[i])
                i += 1
            pending = title
            continue
        if pending and re.match(r"^Član \d+[a-z]?\.$", line):
            parts[line] = " ".join(pending)
            pending = []
        kept.append(line)
        i += 1
    articles = _split_articles(kept, **kwargs)
    part, raw_before, current = "", "", ""
    for a in articles:
        line = "Član " + a["article"].removeprefix("čl. ") + "."
        if line in parts:
            part, current = parts[line], ""
        raw = a.get("part", "")
        # a chapter starts where split_articles' title changes; a part without chapters (4. dio, 5. dio) drops the
        # chapter split_articles carries over from the part before
        if raw != raw_before:
            current = raw
        raw_before = raw
        chapter = current
        if part:
            a["part"] = part + (" / " + chapter if chapter else "")
        # "part" first, as split_articles writes it
        order = ["article", "part", "section", "heading", "paragraphs"]
        items = sorted(a.items(), key=lambda kv: order.index(kv[0]) if kv[0] in order else 99)
        a.clear()
        a.update(items)
    return articles


def zdk_is_caps(line: str) -> bool:
    letters = [c for c in line if c.isalpha()]
    return len(letters) >= 3 and all(c.isupper() for c in letters)


zdk.split_articles = split_articles

_split_headings = zdk.split_headings


def split_headings(articles: list[dict]) -> list[str]:
    """zdk_education.split_headings (an article title printed over two lines and read into the text), except for an
    article whose text starts with a paragraph number ('(1) Zakonom o prostornom uređenju …'): no heading (as
    zdk_spatial.py)."""
    numbered = [a for a in articles if "heading" not in a and a["paragraphs"]
                and re.match(r"^\(\d+\) ", a["paragraphs"][0])]
    for a in numbered:
        a["heading"] = None
    moved = _split_headings(articles)
    for a in numbered:
        del a["heading"]
    return moved


zdk.split_headings = split_headings

REPEATED: list[str] = []
_resolve_hyphens = zdk.resolve_hyphens


def assembly_words(raw: bytes) -> set[str]:
    """The words of the Assembly's copy of the consolidated text (ASSEMBLY_COPY) printed inside a line, lower case,
    with their hyphens: the word before a hyphen at a line end, and the first word of a line that starts with a
    hyphen, are left out."""
    words: set[str] = set()
    broken = False   # the line before ended in a hyphen
    for page in pdf_text.page_lines(raw, skip_white=True):
        for line in page[2]:
            tokens = line.text.split()
            if tokens and (broken or tokens[0].startswith("-")):
                tokens = tokens[1:]
            broken = bool(tokens) and tokens[-1].endswith("-")
            if broken:
                tokens = tokens[:-1]
            words.update(m.group(0).lower() for t in tokens for m in re.finditer(r"[^\W\d_]+(-[^\W\d_]+)*", t))
    # and the parts of a hyphenated word ('web-akcesibilni' holds 'akcesibilni', which 7/13 breaks 'web-akce-' /
    # 'sibilni')
    words.update(part for w in list(words) if "-" in w for part in w.split("-"))
    return words


ASSEMBLY_WORDS: set[str] = set()
BY_ASSEMBLY: dict[str, list[str]] = {"compound": [], "divided": []}


def resolve_hyphens(lines, hyphens, act):
    """zdk_education.resolve_hyphens, with two additions.

    A hyphen the gazette repeats at the start of the next line, as old typesetting did ('do-' / '-kumenta'):
    usk_education.join drops the second hyphen and lists the break twice, once marked 'REPEATED'; the break is then
    decided like any other.

    7/13 divides some 500 words at line ends that it prints nowhere else inside a line, joined or with the hyphen.
    The Assembly's copy of the same consolidated text breaks its lines elsewhere: a break the act's own text does not
    decide is a word division where that copy prints the joined word inside a line and not the hyphenated one, and a
    compound's hyphen where it prints the hyphenated word and not the joined one (BY_ASSEMBLY). The rest are in the
    act's lists, read on the page."""
    REPEATED.extend(f"{a[9:]}-{b}" for a, b in hyphens if a.startswith("REPEATED "))
    text = "\n".join(lines)
    # only the breaks of this act: the fragment as a whole token of its text (hyphens lists the whole issue's
    # breaks, and 'ko-rist' of an earlier act would match the start of 'ko-ristiti' here)
    hyphens = [(a, b) for a, b in hyphens if not a.startswith("REPEATED ")
               and re.search(r"(?<!\S)" + re.escape(f"{a}-{b}") + r"(?![^\W\d_])", text)]
    compounds, divided = list(act.get("compounds", ())), list(act.get("divided", ()))
    breaks: dict[str, int] = {}
    for a, b in hyphens:   # the breaks inside the act, counted as zdk_education.resolve_hyphens counts them
        head, tail = re.search(zdk.WORD + "$", a), re.match(zdk.WORD, b)
        if head and tail:
            word = f"{head.group(0)}-{tail.group(0)}"
            breaks[word] = breaks.get(word, 0) + 1
    for word, n in sorted(breaks.items()):
        if word in compounds or word in divided:
            continue
        printed = len(re.findall(r"(?<![^\W\d_])" + re.escape(word) + r"(?![^\W\d_])", text))
        joined = len(re.findall(r"(?<![^\W\d_])" + re.escape(word.replace("-", "")) + r"(?![^\W\d_])", text))
        if printed > n or joined:
            continue
        in_copy, joined_in_copy = word.lower() in ASSEMBLY_WORDS, word.replace("-", "").lower() in ASSEMBLY_WORDS
        if in_copy and not joined_in_copy:
            BY_ASSEMBLY["compound"].append(word)
        elif joined_in_copy and not in_copy:
            BY_ASSEMBLY["divided"].append(word)
    act = dict(act, compounds=tuple(compounds + BY_ASSEMBLY["compound"]),
               divided=tuple(divided + BY_ASSEMBLY["divided"]))
    # passed as one text: zdk_education replaces each dropped hyphen line by line, which for 500 words and 2 000
    # lines takes minutes; on the joined text the counts and replacements are the same
    out, decided = _resolve_hyphens(["\n".join(lines)], hyphens, act)
    return out[0].split("\n"), decided


zdk.resolve_hyphens = resolve_hyphens


def build(offline: bool) -> int:
    act = ACT
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = fetch(act["issue"], folder, offline)
    ASSEMBLY_WORDS.update(assembly_words(usk.fetch(ASSEMBLY_COPY[0], folder / "raw" / ASSEMBLY_COPY[1], offline)))
    articles, report = zdk.act_articles(raw, act)
    texts = {}
    for number, item in act["amendments"]:
        text = zdk.amending_text(fetch(number, folder, offline), item)
        texts[number] = latin(text) if number in CYRILLIC_ISSUES else text
    log: list[str] = []
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
    if edits_path.exists():
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    print(f"{SLUG}: {count_articles(articles)} articles; joined {len(report['joined'])}; "
          f"hyphens {[(k, len(v)) for k, v in report['hyphens'].items()]}; {len(log)} edits")
    hyphens = report["hyphens"]
    kept = sorted(set(hyphens["compound (printed inside a line)"] + hyphens["compound (listed)"]))
    dropped = len(set(hyphens["divided (joined word inside a line)"] + hyphens["divided (listed)"]))
    issue = ISSUES[act["issue"]]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} 7/13 (Prečišćeni tekst of 15/09 and 4/13), "
                   + ", ".join(n for n, _ in act["amendments"]),
        "source_urls": [ISSUES[act["issue"]][0]] + [ISSUES[n][0] for n, _ in act["amendments"]] + [ASSEMBLY_COPY[0]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [
            "Base: the official consolidated text ('Prečišćeni tekst') that the Assembly's Ustavna i zakonodavno-pravna "
            "komisija established on 28. 5. 2013 (under čl. 36 and 168–173 of the Assembly's Poslovnik) from the Zakon o "
            "prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde 15/09 and the Zakon o izmjenama i "
            f"dopunama 4/13, published in 7/13 ({issue[2]}), item 521 (the commission's decision) and 521a) (the text). "
            "The amending laws 16/13, 6/15, 7/17, 8/22, 11/24 and 7/26 were applied by scripts/corpus/amend.py from "
            f"scripts/corpus/amendments/{JURISDICTION}-{SLUG}.json, each inserted text checked against the amending "
            "act in its issue; no consolidated text after 7/13 has been published.",
            "Source: the whole issues of Službene novine Bosansko-podrinjskog kantona Goražde in the Government's "
            f"archive ({LISTING}: one PDF per issue, 2005–2026; one file a year for 1997–2004). The Assembly's list of "
            f"laws ({ASSEMBLY}) posts the consolidated text 7/13 and the amending laws 16/13, 6/15, 7/17 and 8/22 as "
            "extracts of the issues (7/17 and 8/22 as Cyrillic pages), not 11/24 or 7/26. Its copy of the consolidated "
            "text (a separate file, not the gazette: its enacting clause leaves the session's date blank, 'na sjednici "
            "održanoj dana ________2013. godine', and its wording differs from the gazette's in some hundred places, "
            "e.g. 'okoliš' for 'okolina', 'nasljeđa' for 'naslijeđa', 'Sl. novine' for 'Službene novine') was used only "
            "to decide line-end hyphens (below); the text is the gazette's.",
            "Issues 7/17 and 8/22 print the Assembly's acts in Cyrillic only (the issues alternate scripts). Their "
            "single edits (the date in čl. 188 st. (1)) are written in the Latin script of the act, 'do 31.12.2018. "
            "godine' and 'do 31.12.2023. godine' for 'до 31.12.2018. године' and 'до 31.12.2023. године'; the recipe "
            "checks them against the issues' text transliterated letter by letter.",
            "Dates: the law 15/09 (published 29. 12. 2009, Godina XII–Broj 15) entered into force on the eighth day "
            "after its publication (its čl. 194), 6. 1. 2010; its čl. 193 repealed the Zakon o prostornom uređenju "
            "Bosansko-podrinjskog kantona Goražde 8/04 and the Zakon o građenju. The consolidated text does not reprint "
            "those two articles: its čl. 193 names the laws it holds 'u kojima je naznačen dan stupanja na snagu tih "
            "zakona' and its čl. 194 ('Ovaj Zakon stupa na snagu danom objavljivanja …') is the consolidated text's "
            "own. Each amending law enters into force on the eighth day after its publication (its last article): "
            "16/13 published 31. 12. 2013, 6/15 25. 6. 2015, 7/17 4. 7. 2017, 8/22 16. 9. 2022, 11/24 10. 12. 2024, "
            "7/26 4. 6. 2026 (the issues' mastheads).",
            "16/13 čl. 1 inserts čl. 118a (temporary connection of buildings built without a permit to the "
            "electricity distribution network), čl. 2 adds st. (3) to čl. 180. 6/15 čl. 1 adds a sentence at the end "
            "of čl. 115 st. (7); čl. 2 replaces the first indent of čl. 156 st. (1); čl. 3 replaces the first indent of "
            "čl. 157 st. (1) and inserts a new second one ('Dosadašnje alineje 2, 3, 4, 5. i 6. postaju alineje 3, 4, "
            "5, 6. i 7.': the indents are not numbered in print); čl. 4 replaces čl. 188. 7/17, 8/22, 11/24 čl. 2 and "
            "7/26 čl. 2 each move the deadline of čl. 188 st. (1), now 'do 31. 12. 2027. godine'; 11/24 quotes the "
            "words it replaces as 'do 31. 12. 2023. godine', which 8/22 wrote without the spaces after the dots "
            "(whitespace only). 11/24 čl. 1 adds st. (5) to čl. 109 (solar panels on roofs need no building permit); "
            "7/26 čl. 1 then replaces the whole of čl. 109, where that case is st. (5) tač. p).",
            "6/15 čl. 1 (the sentence added to čl. 115 st. (7)) cites 'člana 109. stav (1) alineja 5.' (garages, "
            "storerooms and woodsheds) and 'alineje 8' (prefabricated objects and kiosks), the indents of čl. 109 st. "
            "(1) as 7/13 printed it; since 7/26 čl. 109 st. (1) has two items, a) (those auxiliary buildings) and b) "
            "(prefabricated objects and kiosks), and the citation was not changed. Kept as printed.",
            "Kept as printed: the gazette prints no chapter title over čl. 125 to 128, where the Assembly's copy "
            "prints 'VII. GRADILIŠTE' (the chapters of the 3. dio run VI, VIII); typing errors 'urešenja' (čl. 3), "
            "'podniijelo' (čl. 68), 'oranu' (čl. 73, for 'organu'), 'gađenje' (čl. 156 st. (1)), 'Novačnom' (čl. 180 "
            "st. (1)). 'urbanisti-čko-' / 'građevinsku' (čl. 94), printed with a hyphen inside the word and a line break "
            "after the second, is read 'urbanističko-građevinsku'.",
            "Text as extracted (scripts/corpus/bpk_spatial.py, reading the issue as scripts/corpus/zdk_education.py "
            "reads the issues of Službene novine ZDK): the issue's text layer; running headers ('30. maj/svibanj "
            "2013.', 'Broj 7 – strana 1194', also where the text layer puts one on the line of a column's first line) "
            "dropped; the decision of the commission and the title are left out. The parts ('1. dio' and the part's "
            "title below it; 'OPĆE ODREDBE' over čl. 1 and 2) are the first level of 'part', the chapters ('I - "
            "NAČELA', numbered anew in each part) the second.",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end: {len(report['joined'])}: "
            + "; ".join(report["joined"]) + ".",
            f"Hyphens at line ends: the gazette divides words at a line end, sometimes repeating the hyphen at the "
            f"start of the next line ({len(set(REPEATED))}: " + ", ".join(sorted(set(REPEATED))) + "), and breaks "
            f"compounds after their hyphen. Kept as the hyphen of a compound ({len(kept)}): " + ", ".join(kept)
            + f"; dropped as a word division: {dropped}. A hyphen is kept where the act prints the compound with its "
            "hyphen inside a line too, dropped where it prints the joined word inside a line; of the rest, "
            f"{len(BY_ASSEMBLY['divided'])} were dropped and {len(BY_ASSEMBLY['compound'])} kept "
            "(" + ", ".join(BY_ASSEMBLY["compound"]) + ") because the Assembly's copy of the text prints the word "
            "joined, or with the hyphen, inside a line, and the others were read on the page (lists in the recipe).",
            CHECK,
        ] + (["Edits applied: " + "; ".join(log) + "."] if log else []),
        "published": {"issue": "15/09", "date": "2009-12-29",
                      "source": "the masthead of issue 15/09 ('Godina XII–Broj 15', '29.decembar/prosinac 2009.'), "
                                "the issue that first published the law"},
    }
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


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
