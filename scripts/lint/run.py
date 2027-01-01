#!/usr/bin/env python3
"""Mechanical-error linter over corpus/*/*/articles.jsonl (MH-258, MH-259).

  python3 scripts/lint/run.py [--issue MH-123] [--dry-run] [--show unresolved|hits|future|deadlines|points|rules|sections]
                              [ACT_PATH ...]

Reports cross-references that cannot be right, read from the text alone:

- broken_internal_ref: "člana 312 ovog zakona" where the act has no čl. 312; "stav 4. ovog člana" where the article
  has three paragraphs; "stava 1. tačka g) ovog člana" where st. 1 lists points a) to f);
- ref_to_deleted: a reference to an article whose whole text is "(brisano)" / "(brisan …)" / "Član brisan …", or that is printed without
  text and whose repeal a footnote of the source states, recorded in meta.json 'repealed' (MH-271: FBiH Constitution),
  or that another act repealed (meta.json 'repealed' with "kind": "act", MH-392: Brčko Zakon o registru zemljišta);
  the repealing clause itself, where its act is in corpus/ and cites the articles it repeals, is not reported (MH-668);
- broken_external_ref: "člana 12. Zakona o …" where that act is in corpus/ (same legal order, title matched
  exactly) and has no čl. 12.

A reference to an article that an excerpt leaves out (meta.json 'excerpt', MH-584: RS Krivični zakonik) is counted as
unresolved and not reported. So is a citation that stands only in the draft an act's text had to be taken from
(meta.json 'draft_refs', MH-867: the ŽZH police pay law).

In the same pass, scripts/lint/text.py (MH-259) reports impossible_date, expired_at_publication and repeated_word,
and lists future_break candidates for review (--show future; not recorded).

A reference is only resolved when its chain ends in an anchor: "ovog člana", "ovog zakona" (the noun must name the
act's own kind: zakona, statuta, pravilnika, uredbe, …) or the exact title of another corpus act. Everything else is
counted as unresolved and not reported, unless an anchor rule reads it as this act (MH-263, Linter.unanchored: penal
provisions, the FBiH Constitution's own ids, the act's own title, "Ustava" in a constitution). Points (tačka) and
indents (alineja) are checked against the list items of the cited paragraph when those are regularly labelled (the top
level of a nested list, MH-262, MH-269), and a point cited in a paragraph that prints no item of its kind is reported
as probable (MH-269, see items_of, label_kinds, check_items and unlisted_items).

Some state laws cite their own provisions in a short form, the paragraph in parentheses right after the article and
the point after it (MH-421, refs.Parser.short_form: "člana 41. (1) a) ovog zakona", "čl. 21. (1), 23. i 53. (1) a)"):
read as "člana N. stav (P) tačka t)". "(1)" of an article with one unnumbered paragraph is that paragraph ("člana 2.
(1) n)" where čl. 2 lists its points a) to z) without a number), so nothing is reported for it.

Croatian texts cite "članka 19. stavak 2. točka 9. ovog Zakona", "stavka 1. ovoga članka" (refs.KW, MH-495, MH-521).
An act whose meta.json sets 'paragraphs_by_position' (unnumbered paragraphs cited by position, one entry each) has
"stavak N" read as its N-th entry and the points of that entry checked (MH-521); otherwise lines printed "1.", "2.", …
might be paragraphs, so a paragraph is reported only beyond every reading and points of such an article stay unchecked.

Writes findings/lint/<act>.json, one file per linted act with an error (ids kept for entries already there; new ones
reserved, scripts/lint_store.py), and findings/lint.json, which holds all of them, and then regenerates the Lean certificates with gen_lean.py. With ACT_PATH arguments only those acts are re-linted; the
entries of other acts are kept as they are.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from dataclasses import dataclass, field
from datetime import date
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from refs import Parser, act_nouns, latin, read  # noqa: E402
import text as textchecks  # noqa: E402
sys.path.append(str(Path(__file__).resolve().parents[1]))
import lint_store  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
LINT = ROOT / "findings" / "lint.json"
AMENDMENTS = ROOT / "scripts" / "corpus" / "amendments"
# "(brisano)", "(brisan Amandmanom C)", and "Član brisan odredbama člana 23 Zakona o izmjenama …" (Brčko, MH-79)
# "Briše se." (USK Zakon o prostornom uređenju i građenju 8/25 čl. 112, MH-154)
DELETED = re.compile(r"^\(?\s*(?:(?:član|članak|члан)\s+(?:\d+\w?\s+)?)?(brisan|brisano|брисан|брисано|briše se)\b.*\)?\.?$", re.I)


@dataclass
class Article:
    id: str
    paragraphs: list[str]
    count: int           # paragraphs as the act numbers them
    numbered: bool       # every paragraph carries its number, 1..n in order
    deleted: str | None  # the deletion note when the whole text is "(brisano)" / "(brisan …)", or the footnote
    repealed: dict | None = None  # meta.json 'repealed' entry (by, footnote) of an article printed without text (MH-271)
    items: list["Items"] = field(default_factory=list)  # the list items of each entry of `paragraphs`
    by_position: bool = False  # unnumbered paragraphs that the act cites by position: the entries (MH-521)
    closing: bool = False  # the paragraphs are numbered "1)", "2)", … (FBiH Zakon o inspekcijama, MH-540)


@dataclass
class Items:
    """The list items of one paragraph (lines after its first, as corpus/README.md keeps them).

    `kind` is "number" (points "1)", "1.", "(1)"), "letter" ("a)", "a.", "(a)") or "indent" (alineje "-", "–", "•",
    labelled by position "1", "2", …), with the labels in order; `kind` is None when the paragraph has no usable list,
    and `why` says why (no items, irregular numbering, the paragraph itself is an item). In a nested list (MH-269) the
    labels are those of the top level: the lines in the style of the first item line; lines in other styles are
    sub-items of the item above them. `kinds` are the kinds of item labels the paragraph prints at any level, as lines
    or in its text outside citations (MH-269): a point of a kind not among them cannot be in the paragraph."""
    kind: str | None
    labels: list[str]
    why: str | None = None
    raw: bool = False    # the paragraph has item lines at all (usable or not)
    nested: bool = False  # the labels are the top level of a list with sub-items in other styles
    kinds: frozenset = frozenset()


# Item styles at the start of a line (on transliterated text). Order matters: "(1)" before "1)".
# "let." also without a space before a word: FBiH Zakon o radu prints "k.otkaznom roku" (čl. 24, 25, 16; MH-270).
# A letter may be doubled ("aa)", "(bb)"): lists that run past the alphabet's last letter go on so (MH-377).
ITEM_STYLES = [("(num)", r"\((\d+)\)\s"), ("(let)", r"\(((?P<l1>[a-zčćžšđ])(?P=l1)?)\)\s"), ("num)", r"(\d+)\)\s"),
               ("let)", r"((?P<l2>[a-zčćžšđ])(?P=l2)?)\)\s"), ("num.", r"(\d+)\.\s"), ("let.", r"([a-zčćžšđ])\.(?:\s|(?=[a-zčćžšđ]{2}))"),
               ("LET", r"\(?([A-ZČĆŽŠĐ])[).]\s"), ("dash", r"([-–—•])\s*\S")]
STYLE_KIND = {"(num)": "number", "num)": "number", "num.": "number", "(let)": "letter", "let)": "letter",
              "let.": "letter", "dash": "indent", "LET": None}


def item_style(line: str) -> tuple[str, str, str] | None:
    """(style, label transliterated, label as printed) of a list item line, or None."""
    orig = line.strip()
    q = len(orig) - len(orig.lstrip("„“\""))   # an item an unofficial consolidation quotes as amended: „e) …“ (MH-73)
    s = latin(orig)[q:]
    for style, rx in ITEM_STYLES:
        m = re.match(rx, s + " ")
        if m:
            return style, m.group(1), orig[q + m.start(1):q + m.end(1)]
    return None


def script(text: str) -> str | None:
    """"latin", "cyrillic", "mixed" (letters of both) or None (no letters)."""
    cyr = any("\u0400" <= ch <= "\u04ff" for ch in text)
    lat = any(ch.isalpha() and not "\u0400" <= ch <= "\u04ff" for ch in text)
    return "mixed" if cyr and lat else "cyrillic" if cyr else "latin" if lat else None


def main_script(text: str) -> str | None:
    """The script most letters of a text are in."""
    cyr = sum("\u0400" <= ch <= "\u04ff" for ch in text)
    lat = sum(ch.isalpha() and not "\u0400" <= ch <= "\u04ff" for ch in text)
    return None if not cyr and not lat else "cyrillic" if cyr > lat else "latin"


# Letter labels follow one of these orders: the Latin alphabet, the one BiH lists use (without q, w, x, y), with the
# letters with diacritics, or the Cyrillic azbuka transliterated (а, б, в, г, д, ђ, е, … as a, b, v, g, d, đ, e, …).
ALPHABETS = ["abcdefghijklmnopqrstuvwxyz", "abcdefghijklmnoprstuvz", "abcčćdđefghijklmnoprsštuvzž",
             "abvgdđežzijklľmnňoprstćufhcčǆš"]


def consecutive(labels: list[str]) -> bool:
    """Letters a, b, c, … from "a", each the next letter of the one before in one of ALPHABETS (MH-269: a gap, as
    "a, b, d, e" or "k, m" where an "l)" is misprinted "1)", leaves the list unread). A list that reaches the last
    letter of an alphabet may go on with that alphabet's letters doubled, in order: "…, v, z, aa, bb, cc" (FBiH Zakon o
    bankama čl. 2), "…, x, y, z, aa, bb" (FBiH Odluka o izračunavanju kapitala banke čl. 2; MH-377)."""
    singles = [x for x in labels if len(x) == 1]
    doubles = labels[len(singles):]
    if not singles or singles[0] != "a" or not all(
            any(x in a and a.index(x) + 1 < len(a) and a[a.index(x) + 1] == y for a in ALPHABETS)
            for x, y in zip(singles, singles[1:])):
        return False
    # the single letters are a whole alphabet, the doubles that alphabet's first letters doubled
    return not doubles or any(singles == list(a) and doubles == [c + c for c in a[:len(doubles)]] for a in ALPHABETS)


# Item labels inside a line ("… kako slijedi: a) x, b) y"), read outside citations (MH-269).
INLINE_LABEL = re.compile(r"(?<![\wčćžšđ.,])\(?(?:(?P<let>(?P<l>[a-zčćžšđ])(?P=l)?)|(?P<num>\d+))\)")


def inline_items(tail: str, labels: list[str]) -> list[str]:
    """The labels a letter list goes on with inside its last item's line(s) (MH-385): from the last item line on, the
    labels printed inside a line and outside citations that continue the run exactly (each the next label after the
    list and those already added, `consecutive`), in the order printed. KS Zakon o prostornom uređenju čl. 95 prints
    "c) izvedbeni projekat i d) projekat izvedenog stanja." in one line, so its list is a) to d); the state procurement
    Uputstvo za pripremu modela tenderske dokumentacije čl. 20 st. 1 prints "z) …, aa) …, bb) …" in one line (MH-377).
    A label that does not continue the run (a sub-item "a)" inside item "c)", "tačka d) člana 5.") is passed over, and
    so is a label that starts a line (a sub-item line of the last item, in another style: "(c) …" under "b)")."""
    lat = read(tail)
    spans = [(c.start, c.end) for c in Parser([], set()).chains(lat)]
    added: list[str] = []
    for m in INLINE_LABEL.finditer(lat):
        lab = m.group("let")
        starts_line = not lat[lat.rfind("\n", 0, m.start()) + 1:m.start()].strip(" \t„“\"")
        if lab and not starts_line and not any(a <= m.start() < b for a, b in spans) \
                and consecutive(labels + added + [lab]):
            added.append(lab)
    return added


def own_styles(closing: bool) -> tuple[str, ...]:
    """Styles in which a paragraph's first line prints its own number: "(2)", "2.", and "2)" in an article whose
    paragraphs are numbered so (`closing`, MH-540)."""
    return ("(num)", "num.", "num)") if closing else ("(num)", "num.")


def label_kinds(paragraph: str, own_number: bool, closing: bool = False) -> frozenset:
    """The kinds of item labels a paragraph prints (MH-269): those of its item lines at any level, and those of labels
    like "a)", "(a)", "2)", "(2)" inside its text that are not part of a citation ("tačka d) i e) ovog člana"). The
    first line's "(2)" / "2." (or "2)", `closing`) is the paragraph's own number when `own_number`. Capital letters
    count as letters."""
    lines = [ln for ln in paragraph.split("\n") if ln.strip()]
    kinds = set()
    for k, ln in enumerate(lines):
        st = item_style(ln)
        if st and not (k == 0 and own_number and st[0] in own_styles(closing)):
            kinds.add(STYLE_KIND[st[0]] or "letter")
    lat = read(paragraph)
    start = 0
    if own_number and (m := re.match(r"\s*(?:\(\d+\)|\d+\.%s)\s" % (r"|\d+\)" if closing else ""), lat)):
        start = m.end()
    spans = [(c.start, c.end) for c in Parser([], set()).chains(lat)]
    for m in INLINE_LABEL.finditer(lat, start):
        if not any(a <= m.start() < b for a, b in spans):
            kinds.add("letter" if m.group("let") else "number")
    return frozenset(kinds)


def one_list(found: list[tuple[str, str, str]]) -> list[tuple[str, str, str]]:
    """The items of a list "a)", "b)", with a single item printed "(c)" read as "c)" when it continues the run exactly (MH-2030, FBiH
    Zakon o zaštiti od klevete čl. 7, which cites it as "tačka c)"). "(a)" and "(i)" can open a list of sub-items: left alone."""
    odd = [x for x in found if x[0] == "(let)"]
    if len(odd) != 1 or odd[0][1] in ("a", "i") or not consecutive([x[1] for x in found if x[0] in ("let)", "(let)")]):
        return found
    return [("let)", *x[1:]) if x is odd[0] else x for x in found]


def items_of(paragraph: str, own_number: bool = True, closing: bool = False) -> Items:
    """The list items of a paragraph, when they are labelled regularly (1, 2, 3, … or a, b, c, … in alphabet order);
    otherwise none, with the reason. A list with sub-items in other styles is read by its top level (MH-269). With
    `closing` the first line's "3)" is the paragraph's number, so items "1)" … "10)" below it are its list, "3)"
    included (FBiH Zakon o inspekcijama čl. 90 st. 3, MH-540)."""
    kinds = label_kinds(paragraph, own_number, closing)
    lines = [ln for ln in paragraph.split("\n") if ln.strip()]
    if not lines:
        return Items(None, [], "no items", kinds=kinds)
    found = [st for ln in lines[1:] if (st := item_style(ln))]
    if not found:
        return Items(None, [], "no items", kinds=kinds)
    first = item_style(lines[0])
    if first and first[0] not in own_styles(closing and own_number):  # "(2) …" / "2. …" is the paragraph's own number
        return Items(None, [], "the paragraph itself is an item", True, kinds=kinds)
    top = found[0][0]
    if top == "let)":
        found = one_list(found)
    nested = any(st != top for st, _, _ in found)
    found = [x for x in found if x[0] == top]
    kind = STYLE_KIND[top]
    labels = [lab for _, lab, _ in found]
    if kind == "letter" and script("".join(o for _, _, o in found)) != main_script(paragraph):
        # "а)", "с)" printed in Cyrillic among Latin items (Izborni zakon BiH čl. 3.6): transliterated they would
        # read "a", "s", so letters in another script than the paragraph's leave the list unread
        return Items(None, [], "item letters in another script than the text", True, kinds=kinds)
    if kind == "number" and labels != [str(k) for k in range(1, len(labels) + 1)]:
        return Items(None, [], "irregular numbering", True, kinds=kinds)
    if kind == "letter" and not consecutive(labels):
        return Items(None, [], "irregular numbering", True, kinds=kinds)
    if kind == "letter":
        last = max(k for k, ln in enumerate(lines) if (st := item_style(ln)) and (st[0] == top or st[1:] == found[-1][1:]))
        labels = labels + inline_items("\n".join(lines[last:]), labels)
    if kind == "indent":
        labels = [str(k) for k in range(1, len(labels) + 1)]
    if kind is None:
        return Items(None, [], "capital-letter items", True, kinds=kinds)
    return Items(kind, labels, None, True, nested, kinds)


class Act:
    def __init__(self, path: Path):
        self.dir = path.parent
        self.rel = str(self.dir.relative_to(ROOT / "corpus"))
        self.meta = json.loads((self.dir / "meta.json").read_text(encoding="utf8"))
        self.entries = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines() if line.strip()]
        self.edits = None   # the act's edit list, read from scripts/corpus/amendments/ when needed
        self.index(touched_articles(self.rel))

    @classmethod
    def from_data(cls, rel: str, meta: dict, entries: list[dict], edits: list[dict] | None) -> "Act":
        """An act held in memory, not read from corpus/ (a snapshot before or after an amendment, MH-353). `edits` are
        the amend.py edits its text went through (None: none), which the linter reads as scripts/corpus/amendments/."""
        self = cls.__new__(cls)
        self.dir, self.rel, self.meta, self.entries, self.edits = None, rel, meta, entries, edits
        self.index(None if edits is None else edited_articles(edits))
        return self

    def index(self, touched: set[str] | None) -> None:
        self.articles: dict[str, Article] = {}
        for e in self.entries:
            if not e["article"].startswith("čl. ") or e["article"] in self.articles:
                continue
            self.articles[e["article"]] = article_facts(e, bool(self.meta.get("paragraphs_by_position")))
        apply_repealed(self)
        self.touched = touched
        self.sections = {e["article"]: e["section"] for e in self.entries if e.get("section")}

    def resolve(self, label: str) -> tuple[str, str | None]:
        """The article a printed label names, and how it was read when not as an id (MH-263).

        The FBiH Constitution sometimes cites the numbered subsection between chapter (and section letter) and
        article: "IV.5.17.a" is čl. IV.A.17a in subsection "5. Definicija vitalnog interesa", "V.4.11" is čl. V.11 in
        "4. Kantonalno sudstvo" (meta.json notes; Amendment CXXVI cites "IV.6.18.a" and "V.2.7b" so too). Such a
        label is resolved when exactly one article of that chapter (and letter) with that number is in a subsection
        of that number."""
        ident = "čl. " + label
        if ident in self.articles:
            return ident, None
        m = re.fullmatch(r"([IVXL]+)(?:\.([A-Z]))?\.(\d+)\.(\d+[a-z]?)", label)
        if not m or not self.sections:
            return ident, None
        chap, letter, sec, num = m.groups()
        rx = re.compile(r"čl\. %s\.%s%s" % (chap, re.escape(letter) + r"\." if letter else r"(?:[A-Z]\.)?", num))
        found = [a for a in self.articles if rx.fullmatch(a) and self.sections.get(a, "").startswith(sec + ".")]
        if len(found) != 1:
            return ident, (f"'{label}' is no article id; read as chapter {chap}{', section ' + letter if letter else ''}, "
                           f"subsection {sec}, article {num}, it matches {len(found)} articles")
        return found[0], (f"'{label}' is no article id; it is read as chapter {chap}{', section ' + letter if letter else ''}, "
                          f"subsection {sec}, article {num}: {found[0]} is article {num} of subsection "
                          f"'{self.sections[found[0]]}', the only such article")

    @property
    def amended_by_us(self) -> bool:
        return self.touched is not None


def left_out(act: "Act", ident: str) -> bool:
    """Whether the article is one that the act's excerpt leaves out: meta.json 'excerpt' 'left_out' lists ranges of
    article numbers [from, to] (an article lettered after one of them, '156a', is left out too; MH-584)."""
    m = re.fullmatch(r"čl\. (\d+)[a-zđž]*", ident)
    ranges = (act.meta.get("excerpt") or {}).get("left_out", [])
    return bool(m) and any(lo <= int(m.group(1)) <= hi for lo, hi in ranges)


def other_gazette(target: "Act", after: str) -> bool:
    """The title is followed by a gazette parenthesis with none of the target's issues ("Zakona o zdravstvenoj zaštiti
    ("Službene novine Federacije BiH", broj 29/97)", where corpus/ has the later law 46/10): another act of that title (MH-3092)."""
    m = re.match(r"\s*\(\s*[\"„“”]?\s*služben\w* [^()]*\)", after, re.I)
    issue = r"\b(\d{1,3})/(\d{2})\b"
    cited = re.findall(issue, m[0]) if m else []
    own = re.findall(issue, target.meta.get("gazette", ""))
    return bool(cited and own) and not {(int(n), y) for n, y in cited} & {(int(n), y) for n, y in own}


def outlived(act: "Act", target: "Act") -> bool:
    """An act that no longer applies (`validity.ends` has a day) cites a title whose text in corpus/ was published after the
    last words of the act: it cited the earlier act of that title, whose numbering the later one does not keep (FBiH measures
    on interest rates 79/22 … 98/25, ended 30. 6. 2026, and the credit risk decision 100/25; MH-3131). An act that still
    applies is not excused: its reference now reaches the later text."""
    validity = act.meta.get("validity") or {}
    written = [r["published"].get("date") for r in [act.meta, *validity.get("provisions", [])] if r.get("published")]
    later = (target.meta.get("published") or {}).get("date")
    return bool((validity.get("ends") or {}).get("date") and later and written and all(written)) and max(written) < later


def draft_ref(act: "Act", citing: str, quote: str) -> bool:
    """Whether the citation is one that meta.json 'draft_refs' records for this article: words of a bill, used where the
    gazette page was not read, that cite an article the act as published does not have (MH-867)."""
    return any(r["article"] == citing and r["quote"] == quote for r in act.meta.get("draft_refs", []))


def repealing_clause(t, para: str) -> bool:
    """`para` is the clause another act repealed article `t` by: meta.json 'repealed' (with "kind": "act") keeps that
    clause's words as its 'footnote' (MH-392), and they are all in `para` (MH-668)."""
    rep = t.repealed or {}
    return rep.get("kind") == "act" and " ".join(rep["footnote"].split()) in " ".join(para.split())


def apply_repealed(act: "Act") -> None:
    """Marks as deleted the articles meta.json 'repealed' records (MH-271): printed with a heading and no text, their
    repeal stated only in a footnote of the source (FBiH Constitution čl. IV.B.6, IV.B.8, …). A recorded article that
    is missing or has text is an error in meta.json."""
    for ident, rep in act.meta.get("repealed", {}).items():
        art = act.articles.get(ident)
        if art is None or any(p.strip() for p in art.paragraphs):
            raise ValueError(f"{act.rel}: meta.json 'repealed' names {ident}, which "
                             + ("is not in articles.jsonl" if art is None else "has text"))
        art.deleted, art.repealed = rep["footnote"], rep


def article_facts(e: dict, by_position: bool = False) -> Article:
    art = numbering(e, by_position)
    # the first line's "(2)" / "2." is the paragraph's number unless the article's paragraphs are not numbered and
    # its entries are list items themselves
    own = art.numbered or art.count == len(art.paragraphs)
    art.items = [items_of(p, own, art.closing) for p in art.paragraphs]
    return art


def numbering(e: dict, by_position: bool = False) -> Article:
    paras = e["paragraphs"]
    text = " ".join(paras).strip()
    deleted = text if len(paras) == 1 and DELETED.match(text) else None
    labels = [re.match(r"\((\d+)\)", p) for p in paras]
    if paras and all(labels) and [int(m.group(1)) for m in labels] == list(range(1, len(paras) + 1)):
        return Article(e["article"], paras, len(paras), True, deleted)
    dots = [re.match(r"(\d+)\.\s", p) for p in paras]
    if len(paras) > 1 and all(dots) and [int(m.group(1)) for m in dots] == list(range(1, len(paras) + 1)):
        return Article(e["article"], paras, len(paras), True, deleted)
    # "1) …", "2) …", … (FBiH Zakon o inspekcijama, MH-540): every entry opens with its number and a ")", in order, so
    # the entries are the paragraphs and the lines "1)" … under one are its items ("3) Nalog … sadrži:\n1) …\n3) …")
    closing = [re.match(r"(\d+)\)\s", p) for p in paras]
    if len(paras) > 1 and all(closing) and [int(m.group(1)) for m in closing] == list(range(1, len(paras) + 1)):
        return Article(e["article"], paras, len(paras), True, deleted, closing=True)
    if by_position and len(paras) > 1:
        # meta.json 'paragraphs_by_position' (MH-521): the act numbers no paragraph and cites them by position
        # ("stavak 2. ovog članka"), and its entries were split as the source prints paragraphs (Word paragraphs, not
        # list items: canton-posavski/zakon-o-zdravstvenoj-zastiti), so "stavak N" is the N-th entry. Lines printed "1.",
        # "2.", … inside an entry are its list items, not further paragraphs.
        return Article(e["article"], paras, len(paras), False, deleted, by_position=True)
    # Not numbered (or not all): take the largest count any reading of the printed text gives, so that only a
    # reference beyond every reading is reported: entries, "(N)" labels, lines that are not list items, and
    # top-level items printed "N)" or "N." (some acts number paragraphs so, e.g. FBiH Constitution čl. V.7a).
    lines = [ln for p in paras for ln in p.split("\n") if ln.strip()]
    plain = [ln for ln in lines if not re.match(r"\s*(\(?\d+[).]|\(?([a-zčćžšđ])\2?\)|[-–•]|\d+\.)", ln)]
    nums = [int(m.group(1)) for m in labels if m]
    items = [int(m.group(1)) for ln in lines if (m := re.match(r"\s*\(?(\d+)[).]\s", ln))]
    run = 0
    for n in items:  # only a run 1, 2, 3, … counts (a line may start with a year: "2006. godine")
        if n == run + 1:
            run = n
    nums.append(run)
    count = max([len(paras), len(plain)] + nums)
    if count == 1:
        # one paragraph by every reading (a sentence, perhaps with lettered items): nothing to number
        return Article(e["article"], paras, 1, True, deleted)
    return Article(e["article"], paras, count, False, deleted)


def touched_articles(rel: str) -> set[str] | None:
    """Articles our own consolidation (amend.py) changed, or None when the act has no edit list."""
    path = AMENDMENTS / (rel.replace("/", "-", 1) + ".json")
    if not path.exists():
        return None
    return edited_articles(json.loads(path.read_text(encoding="utf8")))


def edited_articles(edits: list[dict]) -> set[str]:
    """The articles an amend.py edit list changes ("*": the whole act, where an edit there changes a number)."""
    out: set[str] = set()
    for e in edits:
        if e.get("field") == "section":
            continue  # a section title renamed ("2. Osnovna plata", RS Zakon o radu 119/21 čl. 3) edits no provision
        art = e.get("article")
        if isinstance(art, dict):
            out.add(art["article"])
        elif art == "*":
            if re.search(r"\d", json.dumps([e.get("old"), e.get("new")], ensure_ascii=False)):
                out.add("*")
        elif art:
            out.add(art)
    return out


def norm_title(t: str) -> str:
    return re.sub(r"\s+", " ", latin(t).lower()).strip()


GEN = [("zakona o", "zakon o"), ("pravilnika o", "pravilnik o"), ("uredbe o", "uredba o"), ("odluke o", "odluka o"),
       ("statuta", "statut"), ("ustava", "ustav"), ("okvirnog zakona o", "okvirni zakon o"),
       ("izbornog zakona", "izborni zakon")]


class Linter:
    def __init__(self, acts: list[Act]):
        self.acts = acts
        self.by_title: dict[tuple[str, str], list[Act]] = {}
        for a in acts:
            self.by_title.setdefault((a.meta["jurisdiction"], norm_title(a.meta["title"])), []).append(a)
        self.stats: Counter = Counter()
        self.unresolved: list[str] = []
        self.future: list[str] = []
        self.deadline_log: list[str] = []
        self.points_log: list[str] = []
        self.section_log: list[str] = []
        self.rule_log: list[str] = []
        # every reference that resolved to an article with text: (citing act, citing article, quote, target act,
        # target article, cited paragraph or None); scripts/lint/amendment.py follows them across an amendment (MH-353)
        self.refs: list[tuple] = []
        # every point or indent such a reference names in a regularly labelled list: (citing act, citing article,
        # quote, target act, target article, paragraph, kind "number"/"letter"/"indent", label); amendment.py follows
        # them across an amendment as it follows paragraphs (MH-365)
        self.item_refs: list[tuple] = []

    def external(self, act: Act, lat: str, end: int) -> tuple[Act, int] | None:
        """The corpus act whose title follows a chain, in the same legal order, matched exactly up to the end of
        a title (a gazette parenthesis, punctuation or end of sentence). This may be the citing act itself (MH-263),
        also with "BiH" for "Bosne i Hercegovine" in its title ("Izbornog zakona BiH")."""
        rest = lat[end:]
        m = re.match(r"\s*,?\s*", rest)
        rest_l = rest[m.end():].lower()
        own = norm_title(act.meta["title"])
        titles = list(self.by_title.items())
        if "bosne i hercegovine" in own:
            titles.append(((act.meta["jurisdiction"], own.replace("bosne i hercegovine", "bih")), [act]))
        for gen, nom in GEN:
            if not rest_l.startswith(gen):
                continue
            for (jur, title), found in titles:
                if jur != act.meta["jurisdiction"] or not title.startswith(nom):
                    continue
                tail = title[len(nom):]
                cand = rest_l[len(gen):len(gen) + len(tail)]
                after = rest_l[len(gen) + len(tail):len(gen) + len(tail) + 3]
                if cand == tail and (after == "" or re.match(r"[\s(\"„“,.;:)]", after)):
                    if after.strip().startswith(("u ", "i ")) or re.match(r"\s+[a-zčćžšđ]", after) and not re.match(r"\s+\(", after):
                        # the title may go on ("Zakona o radu u institucijama …"): only accept a clean end
                        nxt = re.match(r"\s+([a-zčćžšđ]+)", rest_l[len(gen) + len(tail):])
                        if nxt and nxt.group(1) not in ("i", "ili", "kojim", "koji", "koja", "kojom", "a", "te"):
                            continue
                    if len(found) == 1:
                        return found[0], end + m.end() + len(gen) + len(tail)
        return None

    def lint_act(self, act: Act) -> list[dict]:
        nouns = act_nouns(act.meta["title"])
        parser = Parser(list(act.articles), nouns)
        out = []
        for e in act.entries:
            if not e["article"].startswith("čl. "):
                continue
            here = act.articles.get(e["article"])
            if here is None or here.deleted:
                continue
            for para in e["paragraphs"]:
                lat = read(para)
                for ch in parser.chains(para):
                    self.stats["chains"] += 1
                    out += self.check(act, e["article"], para, lat, ch)
        out += self.text_checks(act, parser)
        return out

    def text_checks(self, act: Act, parser: Parser) -> list[dict]:
        """impossible_date, expired_at_publication, repeated_word (MH-259); future_break listed for review."""
        out = []
        pub = textchecks.publication(act.meta)
        edited = act.touched or set()
        sunset: dict[str, tuple[str, date]] = {}
        for e in act.entries:
            art = e["article"]
            for n, para in enumerate(e["paragraphs"], 1):
                for d in textchecks.dates(para):
                    self.stats["dates"] += 1
                    if not textchecks.exists(d.day, d.month, d.year):
                        out.append(self.date_entry(act, art, para, d))
                for dl in textchecks.deadlines(para):
                    self.stats["deadlines"] += 1
                    quote = textchecks.strip_end(para, dl.start, dl.end)
                    if (act.rel, art, quote) in textchecks.PERIOD_ENDS:
                        self.stats["deadlines left out"] += 1
                        self.unresolved.append(f"{act.rel} {art}: deadline left out: end of a period {quote!r}")
                        continue
                    if pub is None:
                        self.stats["unresolved: deadline in an act with no publication date"] += 1
                        self.unresolved.append(f"{act.rel} {art}: deadline, no publication date: {quote!r}")
                        continue
                    self.stats["deadlines dated"] += 1
                    self.deadline_log.append(f"{act.rel} {art}: {quote!r} -> {dl.due} (published {pub[0]} {pub[1]})")
                    if dl.due < pub[1]:
                        out.append(self.deadline_entry(act, art, quote, dl, pub, art in edited or "*" in edited))
                found, skipped = textchecks.repeats(para)
                for why in skipped:
                    self.stats["repetitions left out"] += 1
                    self.unresolved.append(f"{act.rel} {art}: repetition left out: {why}")
                for r in found:
                    cell = (act.rel, art, f"{r.word} {r.word}")
                    if cell in textchecks.TABLE_CELLS:
                        self.stats["repetitions left out"] += 1
                        self.unresolved.append(f"{act.rel} {art}: repetition left out: table cells {cell[2]!r}")
                        continue
                    if cell in textchecks.TWO_WORDS:
                        self.stats["repetitions left out"] += 1
                        self.unresolved.append(f"{act.rel} {art}: repetition left out: two words {cell[2]!r}")
                        continue
                    out.append(self.repeat_entry(act, art, para, n, r))
                if art.startswith("čl. "):
                    for off, when in textchecks.sunsets(para):
                        ends = [m.end() for m in re.finditer(r"[.;:]\s+(?=[A-ZČĆŽŠĐЀ-Я(])", para[:off])]
                        sentence = para[(ends[-1] if ends else 0):off]
                        for ch in parser.chains(sentence):
                            if ch.anchor == "act":
                                for g in ch.subs:
                                    nums = [x for x in g.get("art").items] if "art" in g else []
                                    if len(nums) == 2 and nums[0].isdigit() and nums[1].isdigit() and \
                                            re.search(r"\d\.?\s*(-|–|do)\s*" + nums[1], sentence):
                                        nums = [str(k) for k in range(int(nums[0]), int(nums[1]) + 1)]
                                    for x in nums:
                                        sunset["čl. " + x] = (art, when)
        for e in act.entries:  # future_break: who cites a provision with a sunset date (review only)
            if not e["article"].startswith("čl. ") or e["article"] in sunset:
                continue
            for para in e["paragraphs"]:
                for ch in parser.chains(para):
                    if ch.anchor != "act" and not (ch.anchor == "paren"):
                        continue
                    for g in ch.subs:
                        for x in (g["art"].items if "art" in g else []):
                            if "čl. " + x in sunset and sunset["čl. " + x][0] != e["article"]:
                                by, when = sunset["čl. " + x]
                                self.stats["future_break candidates (review only, not recorded)"] += 1
                                self.future.append(f"{act.rel} {e['article']} cites čl. {x}, which {by} says stops "
                                                   f"applying on {when}: {para[ch.start:ch.end]!r}")
        return out

    def date_entry(self, act: Act, art: str, para: str, d) -> dict:
        quote = textchecks.strip_end(para, d.start, d.end)
        year = f" {d.year}." if d.year is not None else ""
        if not 1 <= d.month <= 12:
            why = f"there is no month {d.month}"
        elif d.year is None and d.month == 2:
            why = "February never has more than 29 days"
        else:
            why = f"{textchecks.days_in(d.year, d.month)} days in month {d.month}" + (f" of {d.year}" if d.year else "")
        return {"category": "impossible_date", "act": act.rel, "article": art, "quote": quote,
                "target": f"{d.day}. {d.month}.{year}", "date": {"day": d.day, "month": d.month, "year": d.year},
                "evidence": f"{quote!r} reads as day {d.day} of month {d.month}{' of ' + str(d.year) if d.year else ''}; "
                            f"{why}.", "certainty": "certain" if d.form == "named" else "probable"}

    def deadline_entry(self, act: Act, art: str, quote: str, dl, pub, edited: bool) -> dict:
        issue, when, where = pub
        evidence = (f"The deadline is {dl.due.isoformat()} ({dl.reading}); the act was first published in issue {issue} "
                    f"of {when.isoformat()} ({where}), after the deadline.")
        if edited or act.meta.get("consolidated"):
            evidence += (" The provision may come from a later amendment; that issue is later still, so the deadline "
                         "was past then too.")
        return {"category": "expired_at_publication", "act": act.rel, "article": art, "quote": quote,
                "target": f"deadline {dl.due.isoformat()} before publication {when.isoformat()}",
                "deadline": dl.due.isoformat(), "published": {"issue": issue, "date": when.isoformat()},
                "evidence": evidence, "certainty": "certain"}

    def repeat_entry(self, act: Act, art: str, para: str, n: int, r) -> dict:
        quote = f"{r.word} {r.word}"
        where = textchecks.GAZETTE_CHECKED.get((act.rel, art, quote))
        evidence = f"{quote!r} in {art}" + (f" st. {n}" if n > 1 else "") + ", the same word twice in a row."
        evidence += f" Checked: {where}." if where else " Not checked against the gazette page."
        return {"category": "repeated_word", "act": act.rel, "article": art, "quote": quote,
                "target": f"{r.word!r} twice", "word": r.word, "paragraph": n, "offset": r.start,
                "evidence": evidence, "certainty": "certain" if where else "probable"}

    def check(self, act: Act, citing: str, para: str, lat: str, ch) -> list[dict]:
        quote_end = ch.end
        target_act = act
        category = "broken_internal_ref"
        if ch.ambiguous:
            return self.skip(act, citing, para, ch, "ambiguous chain")
        anchor = ch.anchor
        if anchor is None or anchor == "other":
            ext = self.external(act, lat, ch.end) if all("art" in g for g in ch.subs) else None
            if ext and ext[0] is act:
                if re.match(r"\s*\(|\s*[\"„“]?\s*služben", lat[ext[1]:], re.I):
                    # "članom 12. Zakona o radu („Službene novine …“)" in the Zakon o radu: an earlier act of the
                    # same title, cited with its gazette
                    return self.skip(act, citing, para, ch, "own title followed by a gazette")
                anchor, quote_end = "title", ext[1]
            elif ext:
                if other_gazette(ext[0], lat[ext[1]:]):
                    return self.skip(act, citing, para, ch, "title followed by the gazette of another act")
                if outlived(act, ext[0]):
                    return self.skip(act, citing, para, ch, "act no longer applied, title of a later act")
                target_act, quote_end = ext
                category = "broken_external_ref"
                self.stats["external"] += 1
                target_parser = Parser(list(target_act.articles), set())
                if not all(re.fullmatch(target_parser.art_num, x) for g in ch.subs for x in g["art"].items):
                    return self.skip(act, citing, para, ch, "numbering style of the other act")
            else:
                rule = self.unanchored(act, citing, para, lat, ch) if anchor is None else None
                if not rule:
                    return self.skip(act, citing, para, ch, "no anchor" if anchor is None else "other anchor")
                anchor, quote_end = rule
            if anchor in RULES:
                self.stats["resolved by rule: " + anchor] += 1
                self.rule_log.append(f"{act.rel} {citing}: {anchor}: {para[ch.start:quote_end]!r}")
        quote = para[ch.start:quote_end]
        if draft_ref(act, citing, quote):
            return self.skip(act, citing, para, ch, "citation of the draft text")
        if anchor == "paren" and (offence_list(lat[:ch.start]) or code_offences(lat[:ch.start])):
            return self.skip(act, citing, para, ch, "article of the criminal code in a list of offences")
        if anchor == "paren" and CODE_AFTER.match(lat[ch.end:]):
            return self.skip(act, citing, para, ch, "article of the criminal code named after the parenthesis")
        if anchor == "paren" and applied_provisions(lat[:ch.start]):
            return self.skip(act, citing, para, ch, "article of another law in a list of its provisions that apply")
        if anchor == "paren":
            quote = para[ch.start - 1:para.index(")", ch.end) + 1]
        hits = []
        if anchor == "article":
            if any("art" in g for g in ch.subs):
                return self.skip(act, citing, para, ch, "article group with 'ovog člana'")
            self.stats["resolved"] += 1
            art = act.articles[citing]
            for g in ch.subs:
                self.refs += [(act.rel, citing, quote, act.rel, citing, int(p)) for p in g["par"].items] if "par" in g \
                    else [(act.rel, citing, quote, act.rel, citing, None)]
                bad = [p for p in (g["par"].items if "par" in g else []) if not 1 <= int(p) <= art.count]
                for p in bad:
                    hits.append(self.entry(act, citing, quote, "broken_internal_ref", target_act, citing, int(p)))
                if not bad:
                    hits += self.check_items(act, citing, para, ch, quote, "broken_internal_ref", target_act, citing, g,
                                             anchor)
            return hits
        if not all("art" in g for g in ch.subs):
            return self.skip(act, citing, para, ch, "paragraphs with an act anchor")
        self.stats["resolved"] += 1
        for g in ch.subs:
            arts = g["art"].items
            for a in arts:
                ident, read_as = target_act.resolve(a)
                if read_as:
                    self.stats["subsection-qualified ids"] += 1
                    self.section_log.append(f"{act.rel} {citing}: {para[ch.start:quote_end]!r}: {read_as}")
                t = target_act.articles.get(ident)
                if t is None and left_out(target_act, ident):
                    # an article of a chapter that an excerpt leaves out (meta.json 'excerpt', RS Krivični zakonik,
                    # MH-584): not ingested, so it cannot be checked
                    self.skip(act, citing, para, ch, "article left out of an excerpt")
                elif t is None:
                    hits.append(self.entry(act, citing, quote, category, target_act, ident, None, anchor, note=read_as))
                elif t.deleted and repealing_clause(t, para):
                    # the clause that repeals the article, citing it (71/12 čl. 18 on the Pravilnik o medicinskim
                    # sredstvima 4/10, MH-668): the article had its text when the clause was enacted
                    self.stats["references by the clause that repeals them"] += 1
                elif t.deleted:
                    hits.append(self.entry(act, citing, quote, "ref_to_deleted", target_act, ident, None, anchor,
                                           note=read_as))
                elif not t.paragraphs and ("par" in g or "pt" in g or "al" in g):
                    # an article printed without text and not recorded in meta.json 'repealed' (MH-271): a
                    # paragraph of it cannot be checked
                    self.skip(act, citing, para, ch, "paragraph of an article without text")
                elif len(arts) > 1:
                    self.refs.append((act.rel, citing, quote, target_act.rel, ident, None))
                    if "pt" in g or "al" in g:
                        self.skip_items(act, citing, para, ch, "points of several articles")
                else:
                    self.refs += [(act.rel, citing, quote, target_act.rel, ident, int(p)) for p in g["par"].items] \
                        if "par" in g else [(act.rel, citing, quote, target_act.rel, ident, None)]
                    bad = [p for p in (g["par"].items if "par" in g else []) if not 1 <= int(p) <= t.count]
                    for p in bad:
                        hits.append(self.entry(act, citing, quote, category, target_act, ident, int(p), anchor,
                                               note=read_as))
                    if not bad:
                        hits += self.check_items(act, citing, para, ch, quote, category, target_act, ident, g, anchor,
                                                 read_as)
        return hits

    def unanchored(self, act: Act, citing: str, para: str, lat: str, ch) -> tuple[str, int] | None:
        """An anchor rule for a chain of articles with no anchor (MH-263), as (rule, end of the quote), or None.

        - penal: the citing article sets a fine (a penal provision) and the chain ends its clause (";", ")", "]",
          end of line, or ", u vezi s …"), with no act named before it on that line: "suprotno odredbi člana 58
          stava 3;" is read as this act, as the parenthesis rule reads "(član 49. stav 2.)"; not when an act's
          abbreviation closes the parenthesis (ABBREVIATED_AFTER);
        - roman_self: in the FBiH Constitution (ids "IV.C.10"), an id with more than one part ("članom IV. C. 10.
          (1)") followed by no capitalised word (an act's name) is its own article: no other act in the corpus
          numbers so;
        - ustava: in a constitution's own text, "Ustava" with no qualifier after the chain ("čl. 85. do 89. Ustava
          o predsjedniku Republike", RS Constitution) is that constitution; a misprinted "Ustava Fedracije" (Constitution
          of Unsko-sanski kanton čl. V.A.14, MH-2311) keeps its qualifier."""
        if not all("art" in g for g in ch.subs):
            return None
        rest = lat[ch.end:]
        labels = [x for g in ch.subs for x in g["art"].items]
        if act.meta.get("rank") == "constitution" and norm_title(act.meta["title"]).startswith("ustav"):
            u = re.match(r"[ \t]*,?[ \t]*Ustava\b(?![ \t\n]+(?:Bosne|BiH|Fed\w+|FBiH|Republike|RS|Brčko|SFRJ|SRBiH|"
                         r"Socijalističke|entiteta|kantona|Srbije|Hrvatske))", rest)
            if u:
                return "ustava", ch.end + u.end()
        if any(re.fullmatch(r"čl\. [IVXL]+\.[A-Z]\.\d+[a-z]?", a) for a in act.articles) and \
                all("." in x for x in labels) and not ACT_AFTER.match(rest):
            return "roman_self", ch.end
        text = " ".join(next(e["paragraphs"] for e in act.entries if e["article"] == citing))
        if PENAL.search(read(text)):
            line = lat[lat.rfind("\n", 0, ch.start) + 1:ch.start]
            if re.match(r"[ \t]*(?:[;)\]]|,[ \t]*u vezi s|,?[ \t]*(?:\n|$))", rest) and not ACT_NAME.search(line) \
                    and not ABBREVIATED_AFTER.match(rest):
                return "penal", ch.end
        return None

    def check_items(self, act: Act, citing: str, para: str, ch, quote: str, category: str, target_act: Act,
                    ident: str, g: dict, anchor: str | None = None, note: str | None = None) -> list[dict]:
        """Points (tačka) and indents (alineja) of one sub-chain whose article (and paragraph) exist (MH-262).

        The cited paragraph's list must be regularly labelled (items_of; the top level of a nested list); a point cited
        by number is looked up among numbered points, by letter among lettered ones, an indent by its position among
        dashes. A point of a kind the paragraph prints nowhere goes to unlisted_items (MH-269).
        Without a cited paragraph the article's only paragraph, or its only paragraph with a list, is meant."""
        if "pt" not in g and "al" not in g:
            return []
        if "pt" in g and "al" in g:
            return self.skip_items(act, citing, para, ch, "indent of a point")
        t = target_act.articles[ident]
        if "par" in g:
            if len(g["par"].items) != 1:
                return self.skip_items(act, citing, para, ch, "points of several paragraphs")
            n, how = int(g["par"].items[0]), None
            if not t.numbered and t.count != len(t.paragraphs):
                return self.skip_items(act, citing, para, ch, "paragraphs not all numbered, entries and count differ")
            if not 1 <= n <= len(t.paragraphs):
                return self.skip_items(act, citing, para, ch, "paragraph beyond the entries")
        elif len(t.paragraphs) == 1:
            n, how = 1, f"{ident} " + ("has a single paragraph" if t.count == 1 else "is printed as a single paragraph")
        else:
            listed = [k for k, it in enumerate(t.items, 1) if it.raw]
            if len(listed) != 1:
                return self.skip_items(act, citing, para, ch, "no paragraph cited, article has %s lists"
                                       % ("no" if not listed else "several"))
            n, how = listed[0], f"no paragraph cited; st. {listed[0]} is the only paragraph of {ident} with a list"
        it = t.items[n - 1]
        grp = g["al"] if "al" in g else g["pt"]
        if "al" in g:
            kind = "indent" if all(x.isdigit() for x in grp.items) else None
        else:
            kinds = {"number" if x.isdigit() else "letter" if re.fullmatch(r"([a-zčćžšđ])\1?", x) else None for x in grp.items}
            kind = kinds.pop() if len(kinds) == 1 else None
        if kind in ("number", "letter") and kind not in it.kinds:
            return self.unlisted_items(act, citing, para, ch, quote, category, target_act, ident, g, grp, kind, n,
                                       how, anchor, note)
        if it.kind is None:
            return self.skip_items(act, citing, para, ch, it.why)
        if kind is None:
            return self.skip_items(act, citing, para, ch, "labels of mixed or unknown kind")
        if kind != it.kind:
            return self.skip_items(act, citing, para, ch, f"{kind} cited, paragraph lists {it.kind} items"
                                   + (" (the other kind only in sub-items)" if kind in it.kinds else ""))
        if kind == "letter":
            # a Cyrillic "с" in a Latin chain ("tačka с)", Izborni zakon BiH čl. 3.6) transliterates to "s": letters
            # are compared only when the chain and the cited list are in one script
            cited = script(re.sub(r"\s", "", para[ch.start:ch.end]))
            listed = main_script(t.paragraphs[n - 1])
            if cited != listed:
                return self.skip_items(act, citing, para, ch, "letter cited in another script than the list")
        self.stats["points checked"] += 1
        self.points_log.append(f"{act.rel} {citing}: {para[ch.start:ch.end]!r} -> {target_act.rel} {ident} st. {n} "
                               f"{kind} {grp.items} in {it.labels}")
        by_position = "par" in g and not t.numbered  # "stav 2" read as the 2nd entry of an unnumbered article
        self.item_refs += [(act.rel, citing, quote, target_act.rel, ident, n, kind, x) for x in grp.items]
        return [self.entry(act, citing, quote, category, target_act, ident, n, anchor, (kind, x, by_position), how,
                           note) for x in grp.items if x not in it.labels]

    def unlisted_items(self, act: Act, citing: str, para: str, ch, quote: str, category: str, target_act: Act,
                       ident: str, g: dict, grp, kind: str, n: int, how: str | None, anchor: str | None,
                       note: str | None) -> list[dict]:
        """A point cited in a paragraph that prints no item of its kind at any level (MH-269): no items at all
        ("stava (2) tačke d) i e)" where st. 2 is one sentence), or items of the other kind only ("tačka b)" into a
        list numbered 1) to 8)). Every label cited is missing, whatever it is, so each is reported; probable, since
        such a reference is often a paragraph or article number left over from an amendment.

        Only when the paragraph is cited or the article has a single paragraph: without a cited paragraph, "tačka"
        may name a paragraph (Brčko ZUP čl. 274 cites "članu 59 tačkama 3 i 4" for čl. 59 st. 3 and 4), and so may a
        number no greater than the article's paragraph count."""
        t = target_act.articles[ident]
        if "par" not in g and len(t.paragraphs) != 1:
            return self.skip_items(act, citing, para, ch, f"{kind} cited, no paragraph cited, article has several "
                                   "paragraphs (tačka may name a paragraph)")
        if "par" not in g and kind == "number" and all(int(x) <= t.count for x in grp.items):
            return self.skip_items(act, citing, para, ch, "number cited, no paragraph cited, within the paragraph count "
                                   "(tačka may name a paragraph)")
        self.stats["points checked"] += 1
        self.stats["points checked: no item of the kind cited"] += 1
        self.points_log.append(f"{act.rel} {citing}: {para[ch.start:ch.end]!r} -> {target_act.rel} {ident} st. {n} "
                               f"{kind} {grp.items}: no {kind} items (kinds printed: {sorted(t.items[n - 1].kinds)})")
        by_position = "par" in g and not t.numbered
        return [self.entry(act, citing, quote, category, target_act, ident, n, anchor, (kind, x, by_position, True),
                           how, note) for x in grp.items]

    def skip_items(self, act, citing, para, ch, why) -> list:
        self.stats["points unresolved"] += 1
        self.stats["unresolved: points: " + why] += 1
        self.unresolved.append(f"{act.rel} {citing}: points: {why}: {para[ch.start:ch.end + 40]!r}")
        return []

    def skip(self, act, citing, para, ch, why) -> list:
        self.stats["unresolved"] += 1
        self.stats["unresolved: " + why] += 1
        self.unresolved.append(f"{act.rel} {citing}: {why}: {para[ch.start:ch.end + 40]!r}")
        return []

    def entry(self, act: Act, citing: str, quote: str, category: str, target_act: Act, art: str, par: int | None,
              anchor: str | None = None, item: tuple | None = None, how: str | None = None,
              note: str | None = None) -> dict:
        t = target_act.articles.get(art)
        tname = art + (f" st. {par}" if par is not None else "")
        if item:
            tname += (" al. " if item[0] == "indent" else " tač. ") + item[1]
        if category == "broken_external_ref":
            tname = f"{target_act.rel} {tname}"
        ids = list(target_act.articles)
        certainty = "certain"
        if t is None:
            evidence = (f"{target_act.rel} has {len(ids)} numbered articles, {ids[0]} to {ids[-1]}, and no {art} "
                        f"(article list: {target_act.rel}/articles.jsonl).")
        elif t.repealed and t.repealed.get("kind") == "act":   # repealed by another act (MH-392)
            evidence = (f"{target_act.rel} {art} was repealed by {t.repealed['by']}, which reads "
                        f"{t.repealed['footnote']!r}; it is kept without text (meta.json 'repealed').")
        elif t.repealed:
            evidence = (f"{target_act.rel} {art} is printed with its heading and no text; the source's footnote on it "
                        f"reads {t.repealed['footnote']!r} (repealed by {t.repealed['by']}; meta.json 'repealed', read "
                        f"in {target_act.meta['source_urls'][0]}).")
        elif t.deleted:
            evidence = f"{target_act.rel} {art} reads only {t.deleted!r}."
            by = deleting_edit(target_act, art)
            if by:
                evidence += f" Deleted by {by}."
        elif item and len(item) > 3 and item[3]:
            its = t.items[par - 1]
            word = {"number": "numbered points", "letter": "lettered points"}[item[0]]
            evidence = (f"{target_act.rel} {art} st. {par}" + (f" ({how})" if how else "") +
                        f" prints no {word} at any level, as lines or in its text, so it has no point {item[1]}")
            if its.kind:
                other = {"number": "numbered points", "letter": "lettered points", "indent": "indents"}[its.kind]
                evidence += f"; its list has {len(its.labels)} {other} ({', '.join(its.labels)})"
            elif its.kinds:
                evidence += f"; it prints only {' and '.join(sorted(its.kinds))} items"
            evidence += (". A point cited in a paragraph without points of that kind is often a paragraph or article "
                         "number left over from an amendment; the reference is wrong as printed, but what was meant "
                         "is a reading.")
            certainty = "probable"
        elif item:
            its = t.items[par - 1]
            word = {"number": "numbered points", "letter": "lettered points", "indent": "indents"}[item[0]]
            one = {"number": "point", "letter": "point", "indent": "indent"}[item[0]]
            level = " at the top level of a nested list" if its.nested else ""
            evidence = (f"{target_act.rel} {art} st. {par}" + (f" ({how})" if how else "") +
                        f" lists {len(its.labels)} {word}{level} ({', '.join(its.labels)}) and no {one} {item[1]}.")
            if item[2]:
                certainty = "probable"
                evidence += (f" The article's paragraphs are not all numbered; st. {par} is read as its {par}. "
                             f"paragraph as printed.")
        else:
            if t.count == 1 and t.numbered:
                how = "a single paragraph, " + ("numbered (1)" if t.paragraphs[0].startswith("(1)") else "unnumbered")
            elif t.numbered:
                how = f"numbered 1 to {t.count}"
            elif t.by_position:
                how = ("not numbered; the act cites its paragraphs by position and they are the entries of "
                       "articles.jsonl, meta.json 'paragraphs_by_position'")
            else:
                how = "not all numbered; the largest count any reading of the printed text gives"
            evidence = f"{target_act.rel} {art} has {t.count} paragraph(s) ({how})."
            if not t.numbered:
                certainty = "probable"
        if anchor in RULES:
            certainty = "probable"
            evidence += " " + RULES[anchor]
        if note:
            certainty = "probable"
            evidence += f" The cited {note}."
        touched = target_act.touched or set()
        if target_act.amended_by_us and ("*" in touched or art in touched or citing in (act.touched or set())):
            certainty = "probable"
            evidence += " Text consolidated by scripts/corpus/amend.py; the provision was edited there."
        out = {"category": category, "act": act.rel, "article": citing, "quote": quote, "target": tname,
               "target_act": target_act.rel, "target_article": art, "target_paragraph": par,
               "evidence": evidence, "certainty": certainty}
        if item:
            out["target_item"] = {"kind": item[0], "label": item[1]}
        return out


# How a reference that names no act by "ovog zakona" (or its kind) is read; entries so read are probable (MH-258, MH-263).
RULES = {
    "paren": "The reference names no act (a parenthesis in a penal provision); read as this act.",
    "penal": "The reference names no act; it is in a penal provision (the article sets a fine) and ends its clause, "
             "so it is read as this act, as a parenthesis in a penal provision is.",
    "roman_self": "The reference names no act; an id of chapter, section letter and article is this Constitution's "
                  "own numbering (no other act in the corpus numbers so), so it is read as this act.",
    "title": "The act cites itself by its own title; an earlier act of the same title would be cited with its gazette.",
    "ustava": "The reference names 'Ustava' with no qualifier in the Constitution's own text; read as this "
              "Constitution.",
}
# An act named after a chain ("članu II Ustava Bosne i Hercegovine", "Dejtonskog sporazuma"): not this act.
ACT_AFTER = re.compile(r"\s*,?\s*(?:Ustava|Zakona|Aneksa|Amandmana|Sporazuma|Konvencije|Evropske|Deklaracije|Pakta|"
                       r"Protokola|Statuta|Povelje|Okvirnog|Opšteg|Općeg|Međunarodn\w*|[A-ZČĆŽŠĐ]\w*skog)\b")
# A penal provision: the article sets a fine ("Novčanom kaznom … kaznit će se …").
PENAL = re.compile(r"novčan\w* kazn|kazn(?:it|i)[ \t]*će se|kazniće se|kaznom (?:od|u iznosu)", re.I)
# An act named on the line before a chain ("suprotno Zakonu o …, članu 5;"): the penal rule does not apply.
ACT_NAME = re.compile(r"\b(?:Zakon|Pravilnik|Uredb|Odluk|Statut|Ustav|Konvencij|Sporazum|Protokol|Uputstv)\w*")
# "(čl. 48. i 202, u vezi s članom 3. ZCPBiH)": the abbreviation of another act closes the parenthesis and names the act of every
# article in it (MH-2203, state Zakon o carinskim prekršajima čl. 6, 7).
ABBREVIATED_AFTER = re.compile(r",[ \t]*u vezi s[^();\n]*[ \t][A-ZČĆŽŠĐ]{2,}\w*[ \t]*\)")


# "krivičnih djela: Ubistvo (član 166.), Otmica (član 180.)": a list of offences names each by its title in the criminal
# code and that code's article, so the parenthesis is not this act's (MH-1289, FBiH Zakon o krivičnom postupku čl. 98, 131;
# with ';' between the offences: MH-92, Brčko Zakon o krivičnom postupku čl. 84, 117).
OFFENCES = re.compile(r"(?:krivičn|kaznen)\w*[ \t]+dj?el\w*", re.I)
OFFENCE_TITLE = re.compile(r"(?:[:)]|\n[a-z]\))[ \t]*[,;]?[ \t\n]*[A-ZČĆŽŠĐ][^():;\n]*\([ \t]*$")


# "Glavi XX, Krivična djela protiv časti i ugleda (čl. od 213. do 220.) Krivičnog zakona Federacije …": the act is named right after
# the parenthesis (MH-2030, FBiH Zakon o zaštiti od klevete čl. 16).
CODE_AFTER = re.compile(r"[ \t]*\)[ \t]*(?:Krivičnog|Kaznenog)[ \t]+zakon(?:a|ika)\b", re.I)


# "… krivična djela iz Glave XIX … Krivičnog zakona Federacije …, a to su:\na) silovanje (član 203.),": the introduction names the
# code, and each item is an offence in small letters with that code's article (MH-2824, FBiH register of sexual offenders, čl. 2).
CODE_LIST = re.compile(r"[^\n]*\b(?:krivičn|kaznen)\w*[ \t]+dj?el[^\n]*\b(?:Krivičnog|Kaznenog)[ \t]+zakon(?:a|ika)\b[^\n]*:[ \t]*\n"
                       r"(?:[a-z]\)[^\n]*\n)*[a-z]\)[^():;\n]*\([ \t]*$", re.I)


def offence_list(before: str) -> bool:
    """Whether a parenthesis opened at the end of `before` follows an offence's title in a list of criminal offences."""
    title = OFFENCE_TITLE.search(before)
    return bool(title and OFFENCES.search(before[:title.start() + 1]) or CODE_LIST.match(before))


# "Na ček se primjenjuju sljedeće odredbe Zakona o mjenici (…):" and a list "5) o plaćanju (član 42.),": the introduction
# names the act the articles in parentheses are of (MH-1964, FBiH Zakon o čeku čl. 26; in the RS law in ekavian Cyrillic, whose њ is read ň,
# MH-3155). "odredbe ovog zakona o trasiranoj mjenici" are this act's own.
APPLIED = re.compile(r"[^\n]*primj?e(?:nj|ň)uj\w*[^\n:]*\bodred[^\n:]*(?<!\bovog)[ \t]Zakona[ \t]+o\b[^\n]*:[ \t]*\n", re.I)


def applied_provisions(before: str) -> bool:
    """Whether `before` opens with the introduction of a list of another act's provisions that apply here."""
    return bool(APPLIED.match(before))


# "za krivična djela propisana Krivičnim zakonikom Republike Srpske …:" and a list "1. teško ubistvo (član 125. stav 2),": the
# introduction names the code the articles in parentheses are of (MH-2825, RS laws 65/18 čl. 2, 39/16 čl. 13).
# The list may also run on in the introduction's own line, or open inside an item (MH-2826, RS laws on pardon čl. 4 and amnesty čl. 5).
CODE_OFFENCES = re.compile(r"^(?![^\n]*\bov(?:og|oga|im)[ \t]+zakon)[^\n]*\b(?:krivičn|kaznen)\w*[ \t]+dj?el\w*[ \t]+propisan\w*[ \t]+"
                           r"(?:Krivičn|Kaznen)\w*[ \t]+zakon\w*[^\n]*:", re.I | re.M)


def code_offences(before: str) -> bool:
    """Whether `before` holds the introduction of a list of offences the criminal code prescribes."""
    return bool(CODE_OFFENCES.search(before))


def deleting_edit(act: Act, art: str) -> str | None:
    path = AMENDMENTS / (act.rel.replace("/", "-", 1) + ".json")
    edits = act.edits if act.dir is None else json.loads(path.read_text(encoding="utf8")) if path.exists() else None
    if edits:
        for e in edits:
            if e.get("article") == art and e.get("op") in ("replace_article", "replace_paragraph") and \
                    DELETED.match(" ".join(e.get("paragraphs") or [e.get("text", "")])):
                return f"{e['by']} ({act.meta.get('gazette', '')})"
    if act.meta.get("consolidated"):
        return f"shown so in the consolidated text ({act.meta.get('gazette', '')})"
    return None


def load_acts() -> list[Act]:
    return [Act(p) for p in sorted((ROOT / "corpus").glob("*/*/articles.jsonl"))]


REF_FIELDS = ["target_act", "target_article", "target_paragraph", "target_item"]
OPTIONAL = {"target_item"}  # only on references to a point or indent (MH-262)
FIELDS = {"broken_internal_ref": REF_FIELDS, "ref_to_deleted": REF_FIELDS, "broken_external_ref": REF_FIELDS,
          "impossible_date": ["date"], "expired_at_publication": ["deadline", "published"],
          "repeated_word": ["word", "paragraph", "offset"]}


def key(e: dict) -> tuple:
    """An entry's identity. The quote is compared in Latin, so that an entry keeps its id when its act is rewritten in
    the script its gazette prints (RS Zakon o stvarnim pravima, MH-412: LINT-00065)."""
    return (e["category"], e["act"], e["article"], latin(e["quote"]), e["target"])


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("acts", nargs="*", help="corpus paths (e.g. rs/zakon-o-radu) to re-lint; default all")
    ap.add_argument("--issue", default="", help="issue id recorded as found_in for new entries")
    ap.add_argument("--dry-run", action="store_true", help="print counts, write nothing")
    ap.add_argument("--show", choices=["unresolved", "hits", "future", "deadlines", "points", "sections", "rules"],
                    help="print unresolved chains, hits, future_break candidates, every dated deadline, the chains "
                         "resolved by an anchor rule (rules), subsection-qualified ids (sections) or "
                         "every checked point/indent reference")
    args = ap.parse_args()
    if args.issue and args.acts:   # an ingest or a change of these acts: each has its legal domains (MH-955)
        sys.path.insert(0, str(ROOT / "scripts" / "corpus"))
        import legal_domains
        if legal_domains.main(["check", *args.acts]):
            return 1
    try:
        old = lint_store.load(ROOT)
        problems = [] if args.dry_run else lint_store.input_problems(ROOT, writing=True)
    except lint_store.StoreError as e:
        problems = str(e).splitlines()
    if problems:
        print("\n".join(problems) + "\nnothing was linted")
        return 1
    acts = load_acts()
    linter = Linter(acts)
    chosen = [a for a in acts if not args.acts or a.rel in [x.strip("/").removeprefix("corpus/") for x in args.acts]]
    hits: list[dict] = []
    for act in chosen:
        hits += linter.lint_act(act)
    # one entry per (citing provision, quote, target)
    seen, uniq = set(), []
    for h in hits:
        if key(h) not in seen:
            seen.add(key(h))
            uniq.append(h)
    relinted = {a.rel for a in chosen}
    kept = [e for e in old if e["act"] not in relinted]
    by_key = {key(e): e for e in old}
    # An entry whose quote changed because its act was moved to another language version (the FBiH Pravilnik o bližim
    # uvjetima prostora, opreme i kadra from its Croatian to its Bosnian text, MH-524: LINT-00081) keeps its id when it
    # is the only unmatched entry of that category, provision and target on both sides.
    matched = {key(h) for h in uniq if key(h) in by_key}
    loose = lambda e: (e["category"], e["act"], e["article"], e["target"])
    orphans: dict[tuple, list[dict]] = {}
    for e in old:
        if e["act"] in relinted and key(e) not in matched:
            orphans.setdefault(loose(e), []).append(e)
    newcomers: dict[tuple, list[dict]] = {}
    for h in uniq:
        if key(h) not in by_key:
            newcomers.setdefault(loose(h), []).append(h)
    for k, hs in newcomers.items():
        if len(hs) == 1 and len(orphans.get(k, [])) == 1:
            by_key[key(hs[0])] = orphans[k][0]
    ids = iter(lint_store.reserve(ROOT, sum(key(h) not in by_key for h in uniq), args.issue or "unknown",
                                  keep=not args.dry_run))
    result = list(kept)
    for h in uniq:
        prev = by_key.get(key(h))
        if prev:
            h = {**h, "id": prev["id"], "found_in": prev["found_in"]}
        else:
            h = {**h, "id": next(ids), "found_in": args.issue or "unknown"}
        result.append(h)
    result.sort(key=lambda e: e["id"])
    for e in result:
        e["lean"] = lean_name(e)
    result = [{k: e[k] for k in ["id", "category", "act", "article", "quote", "target"] + FIELDS[e["category"]]
               + ["evidence", "certainty", "lean", "found_in"] if k in e or k not in OPTIONAL} for e in result]
    if args.show == "unresolved":
        print("\n".join(linter.unresolved))
    if args.show == "future":
        print("\n".join(linter.future))
    if args.show == "deadlines":
        print("\n".join(linter.deadline_log))
    if args.show == "points":
        print("\n".join(linter.points_log))
    if args.show == "rules":
        print("\n".join(linter.rule_log))
    if args.show == "sections":
        print("\n".join(linter.section_log))
    if args.show == "hits":
        for e in result:
            if e["act"] in relinted:
                print(f"{e['id']} {e['category']} {e['certainty']} {e['act']} {e['article']}: {e['quote']!r} -> {e['target']}")
    s = linter.stats
    print(f"acts {len(chosen)}, chains {s['chains']}, resolved {s['resolved']} (to another act {s['external']}), "
          f"unresolved {s['unresolved']}; dates {s['dates']}, deadlines {s['deadlines']} (dated {s['deadlines dated']}); "
          f"errors {len(uniq)} ({', '.join(f'{k} {v}' for k, v in sorted(Counter(h['category'] for h in uniq).items()))})")
    for k, v in sorted(s.items()):
        if k.startswith(("unresolved: ", "future_break", "repetitions", "points ", "resolved by rule", "subsection")):
            print(f"  {k} {v}")
    if args.dry_run:
        return 0
    lint_store.save(ROOT, result, relinted)
    import gen_lean
    gen_lean.main([])
    return 0


def lean_name(e: dict) -> str:
    from gen_lean import module_name
    return f"BihLaw.Lint.Generated.{module_name(e['act'])}.lint_{e['id'].split('-')[1]}"


if __name__ == "__main__":
    sys.exit(main())
