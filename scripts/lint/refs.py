"""Cross-reference parsing for the corpus linter (MH-258). Python 3 standard library only.

A reference is a chain of groups (articles, paragraphs, points, indents) followed by an anchor that says which
provision or act it is in: "ovog člana" (this article), "ovog zakona" / "ovog statuta" / "ovog pravilnika" … (this
act, when the noun names the act's own kind) or the title of another act. A chain without such an anchor is not
resolved here; run.py applies its anchor rules to it (MH-263) or counts it as unresolved and never reports it.

Groups are named by keywords ("člana 5. stav 2. tačka a)") or, in the short form of some state laws, by position: a
paragraph in parentheses right after the article and the points after it ("člana 41. (1) a)", MH-421, short_form).

Cyrillic is transliterated one character for one character before matching (`read`: Cyrillic letters slipped into
Latin text by shape, the rest by sound), so offsets into the original text stay valid and quotes are copied from the
original.
"""
from __future__ import annotations

import re
from dataclasses import dataclass, field

CYR = dict(zip(
    "абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
    "abvgdđežzijklľmnňoprstćufhcčǆšABVGDĐEŽZIJKLĽMNŇOPRSTĆUFHCČǅŠ",
))
CYR_TABLE = str.maketrans(CYR)
CYRILLIC = re.compile("[\u0400-\u04ff]")


def latin(text: str) -> str:
    """Transliterates Cyrillic letter by letter (lj, nj, dž become one placeholder letter each)."""
    return text.translate(CYR_TABLE)


# Cyrillic letters that look like Latin ones. Latin texts slip them in ("člana 1.8а, 1.8b ili 1.8с", Izborni zakon
# BiH čl. 1.10, with Cyrillic а and с): by sound с would read "s", by shape it is "c".
HOMOGLYPHS = dict(zip("аеорсухіјкмтАВЕКМНОРСТХІЈ", "aeopcyxijkmtABEKMHOPCTXIJ"))
HOMOGLYPH_TABLE = str.maketrans(HOMOGLYPHS)


def read(text: str) -> str:
    """The text the parser reads (MH-263): in a text written mostly in Latin letters, a Cyrillic letter that looks
    like a Latin one is read as that Latin letter (by shape); the rest is transliterated by `latin`. One character
    for one, so offsets stay valid."""
    cyr = len(CYRILLIC.findall(text))
    if not cyr:
        return text   # nothing to transliterate
    lat = sum(ch.isalpha() and not "\u0400" <= ch <= "\u04ff" for ch in text)
    if lat > cyr:
        text = text.translate(HOMOGLYPH_TABLE)
    return latin(text)


# Keyword forms (on transliterated text, case-insensitive). A word form must end there ("(?!" + END + ")"): without it
# "članak 38." was read as "člana" followed by "k 38." and "stavkom 2." as "stavka" followed by "m 2." (MH-521).
END = r"[^\W\d_]"  # a letter: "člana5." (a missing space) still reads
KW = {
    # Croatian texts (MH-495, MH-521): "članak", "članka", "članku", "člankom", "članci", "članaka", "člancima".
    "art": r"(?:član(?:ovima|ovi|ova|ove|om|a|u)?|članak|člank(?:om|a|u)|članaka|člancima|članci)(?!%s)|čl\." % END,
    # "stav. 4." (FBiH Zakon o radu čl. 171) only before a number; "t." for tačka (RS laws: "stav 1. t. 1) i 2)") only
    # before a label closed by ")", so that "t.j." and other abbreviations are not read as points (MH-270).
    # Croatian: "stavak", "stavka", "stavku", "stavkom", "stavci", "stavaka", "stavcima"; "točka" … "točkama", "toč.".
    "par": r"stav(?:ovima|ovi|ova|ove|om|ka|ku|ak|a|u)?\.(?=[ \t]\d)"
           r"|(?:stav(?:ovima|ovi|ova|ove|om|a|u)?|stavak|stavk(?:om|a|u)|stavaka|stavcima|stavci)(?!%s)|st\." % END,
    "pt": r"(?:tačk(?:ama|om|a|e|i|u)|točk(?:ama|om|a|e|i|u))(?!%s)|tač\.|toč\.|t\.(?=\s*(?:\d+|[a-z]{1,2})\))" % END,
    "al": r"alinej(?:ama|om|a|e|i|u)(?!%s)|al\." % END,
}
KW_RE = re.compile(r"(?<![\wčćžšđ])(?:(?P<art>%s)|(?P<par>%s)|(?P<pt>%s)|(?P<al>%s))" % (KW["art"], KW["par"], KW["pt"], KW["al"]), re.I)
# Separators inside a group stay on one line: a list item of the citing text ("…(član 74. stav 3.),\n51. …") must
# not be read as a further number. Only "do" may end a line: a range cannot stop there, so the number on the next line
# is its end ("čl. 80. do\n86.", FBiH ZUP čl. 87). "do." (RS Zakon o radu čl. 65: "čl. 60. do. 62.") is a range;
# "f)i g)" (KS čl. 169) a list (MH-270).
SEP_RE = re.compile(r"[ \t]*(?:,[ \t]*(?:i|ili)[ \t]+|,[ \t]*|[ \t]+i/ili[ \t]+|[ \t]+i[ \t]+|[ \t]+ili[ \t]+"
                    r"|(?<=\))(?:i|ili)[ \t]+|do\.?[ \t]*\n[ \t]*|[ \t]*(?:do\.?|–|-)[ \t]*)", re.I)
LEVEL = {"art": 0, "par": 1, "pt": 2, "al": 3}
RANGE_RE = re.compile(r"\s*(?:do\.?|–|-)\s*$", re.I)
GROUP_GAP = re.compile(r"\s*,?\s*")
# Anchors after a chain. "zakona" etc. are matched against the act's own kind (see act_nouns).
ANCHOR_RE = re.compile(r"\s*,?\s*(?:ovog|ovoga|ove)\s+([a-zčćžšđ]+)", re.I)
# "ovih Opštih uslova": an act titled in the plural (FERK's general conditions for supplying electricity, MH-1456).
PLURAL_RE = re.compile(r"\s*,?\s*ovih\s+opštih\s+uslova\b", re.I)
PREV_RE = re.compile(r"\s*,?\s*(?:prethodnog|prethodnih|narednog|sljedećeg|slijedećeg|istog|tog|navedenog)\b", re.I)
# What may follow a paragraph printed "N)" (MH-540): another such label of a list ("st. 1), 2) i 3)", "st. 2) i 3)"), a
# point or indent keyword, an article keyword ("stava 1) člana 5."), or an anchor ("ovog člana", "ovog zakona").
PAR_CLOSE_NEXT = (r"[ \t]*,[ \t]*(?:i[ \t]+|ili[ \t]+|odnosno[ \t]+)?\d+\)|[ \t]+(?:i/ili|ili|i|do|odnosno)[ \t]+\d+\)"
                  r"|[ \t]*(?:do|–|-)[ \t]*\d+\)"
                  r"|[ \t]+(?:ovog|ovoga|ove|tačk|tač\.|točk|toč\.|t\.|alinej|al\.|član|čl\.)")
QUOTES = [("„", "“"), ("„", "”"), ("“", "”"), ("\"", "\""), ("«", "»"), ("»", "«"), ("‘", "’")]


def act_nouns(title: str) -> set[str]:
    """Genitive nouns by which an act refers to itself ("ovog zakona"), from its title."""
    t = title.lower()
    nouns = set()
    for start, noun in (("zakon", "zakona"), ("okvirni zakon", "zakona"), ("izborni zakon", "zakona"), ("statut", "statuta"),
                        ("ustav", "ustava"), ("pravilnik", "pravilnika"), ("uredba", "uredbe"), ("odluka", "odluke"),
                        ("uputstvo", "uputstva"), ("upustvo", "uputstva"), ("drugi fakultativni protokol", "protokola"),
                        ("protokol", "protokola"), ("krivični zakonik", "zakonika")):
        if t.startswith(start) or latin(t).startswith(start):
            nouns.add(noun)
    if t.startswith("opšti uslovi"):
        nouns.add("opštih uslova")  # matched as a phrase, PLURAL_RE
    if t.startswith("okvirni zakon"):
        nouns.add("okvirnog")  # "ovog okvirnog zakona" is matched as noun "okvirnog" followed by "zakona"
    return nouns


@dataclass
class Group:
    kind: str                      # art | par | pt | al
    items: list[str]               # labels as printed, normalised (e.g. "17a", "IV.B.7", "2", "a")
    ranges: list[tuple[str, str]] = field(default_factory=list)


@dataclass
class Chain:
    start: int
    end: int                       # end of the citing words (after the anchor, if any)
    subs: list[dict[str, Group]]   # one or more chains sharing the anchor ("člana 5 stav 2 i člana 7 stav 1 ovog zakona")
    anchor: str | None             # "article" | "act" | "paren" | "other" | None
    ambiguous: bool = False


CLOSING = dict(reversed(QUOTES))   # an opening mark listed twice closes as its first entry says
OPENING = re.compile("|".join(re.escape(o) for o, _ in QUOTES))


def quoted_spans(text: str) -> list[tuple[int, int]]:
    """Spans inside quotation marks: amending instructions and definitions quote other texts."""
    spans = []
    m = OPENING.search(text)
    while m:
        i = m.start()
        j = text.find(CLOSING[m.group()], i + 1)
        if j != -1 and j - i < 2000:
            spans.append((i, j + 1))
            i = j
        m = OPENING.search(text, i + 1)
    return spans


class Parser:
    # points after a parenthesised paragraph (MH-421): "a)", "nn)", "12)"
    PT_LABEL = re.compile(r"(?P<p>\d+|(?P<l>[a-zčćžšđ])(?P=l)?)\)")
    BARE_PT = re.compile(r"[ \t]+(?P<p>\d+|(?P<l>[a-zčćžšđ])(?P=l)?)\)")
    # "a) b) i c)", "h) i) i j)" (Zakon o azilu čl. 20, 54): a comma left out between two labels
    PT_SEP = re.compile(r"[ \t]*,[ \t]*(?:i[ \t]+|ili[ \t]+)?|[ \t]+(?:i/ili|ili|i)[ \t]+|(?<=\))(?:i|ili)[ \t]+"
                        r"|[ \t]*(?:do|–|-)[ \t]*|[ \t]+", re.I)

    def __init__(self, article_ids: list[str], nouns: set[str]):
        dotted = any(re.fullmatch(r"čl\. \d+\.\d+[a-z]?", a) for a in article_ids)
        roman = any(re.fullmatch(r"čl\. [IVXL]+(\..*)?", a) for a in article_ids)
        # A letter after a dot is the article's letter when a dot or a space follows it, not a ")" ("IX.11.a." and
        # "1.7.a ovog zakona" are čl. IX.11a and čl. 1.7a; "IV.C.6. b)" is point b of čl. IV.C.6).
        if roman:
            # FBiH Constitution: chapter, section letter, article ("IV.C.10"); the source also cites the numbered
            # subsection before the article ("IV.5.17.a", "V.4.11", "IV.B.3.7"), resolved by run.py. A numeral is read
            # whole ("IV" is never "I").
            self.art_num = (r"[IVXL]+(?![IVXL])(?:\.\s?[A-Z])?(?:\.\s?\d+(?!\d))?(?:\.\s?\d+(?!\d))?"
                            r"(?:[a-z]|\.\s?[a-z](?=\.))?(?![\w.]\w)")
        elif dotted:
            self.art_num = r"\d+\.\d+(?:[a-zčćžšđ]|\.[a-z](?![\w)]))?(?![\wčćžšđ])"
        else:
            # "čl. 6, 86.c, 86.d i 86.e ovog zakona" (Zakon o radu u institucijama BiH čl. 86f, MH-274): in an act
            # numbered 1, 2, 3, … a letter after a dot is the article's letter only when a separator or an anchor
            # follows it, so that "5.a)" stays a point and "5.i 6." (a missing space) is not read as an article
            self.art_num = (r"\d+(?:[a-zčćžšđ]|\.[a-z](?=[ \t]*,|[ \t]+(?:i/ili|ili|i|do|odnosno)[ \t]|[ \t]*[–-]"
                            r"|\s+(?:ovog|ovoga|ove)\s))?(?![\wčćžšđ])")
        self.nouns = nouns
        self.roman = roman

    def num_re(self, kind: str) -> re.Pattern:
        # Stray dots after a label are read over (MH-270): "članom 73.. ovog zakona", "stav (1). ovog zakona",
        # "tačka g). ovog člana"; lettered points are also printed with a dot ("tačka a.", "tač. g., h. i l.").
        if kind == "art":
            return re.compile(r"(%s)\.?\.?" % self.art_num)
        if kind == "par":
            # A paragraph printed "1)" (FBiH Zakon o inspekcijama: "stava 1) ovog člana", "st. 1), 2) i 3)", "stav 2)
            # tačka 1)", MH-540) only when another label "N)", a lower keyword, "člana" or an anchor follows: a ")" that
            # closes a parenthesis around the chain ("(član 49. stav 2)") is not the label's.
            return re.compile(r"\((\d+)\)\.?|(\d+)\)(?=%s)|(\d+)(?!\d)\.?" % PAR_CLOSE_NEXT)
        if kind == "pt":
            # a number in quotation marks: "tačkama 1, 6, 7, 8 i “10” ovog zakona" (Brčko ZUP čl. 231)
            # a doubled letter: "tačka nn) ove odluke" (FBiH capital decision čl. 65; MH-377)
            # "u" before "članu" is the preposition: "navedenim u tačkama u članu 46. stav (1) ove uredbe" (FBiH state aid decree
            # 27/18 čl. 47, MH-2206)
            # a number in parentheses: "stava 1) tačka (2) ovog člana" (FBiH Zakon o inspekcijama čl. 62, MH-540)
            return re.compile(r"\((\d+)\)\.?|(\d+|(?P<l>[a-zčćžšđ])(?P=l)?)\)\.?|(\d+)(?![\d)])\.?|[“„\"](\d+)[”“\"]"
                              r"|(?!u[ \t]+(?:članu|članovima|čl\.|stavu|stavovima|st\.))([a-z])(?![\wčćžšđ])\.?")
        return re.compile(r"(\d+|[a-z])\)|(\d+)(?![\d)])\.?|([a-z])(?![\wčćžšđ])")

    @staticmethod
    def label(kind: str, printed: str) -> str:
        """A label as printed, without spaces; an article's letter loses the dot before it ("IX.11.a" -> "IX.11a")."""
        label = re.sub(r"\s+", "", printed)
        return re.sub(r"\.(?=[a-zčćžšđ]$)", "", label) if kind == "art" else label

    def parse_group(self, text: str, pos: int, kind: str) -> tuple[Group, int] | None:
        rx = self.num_re(kind)
        start = re.compile(r"\s*").match(text, pos).end()
        # "tačke od 6. do 11.", "tač. od g) do k)" (MH-270): "od" is read only when a range follows
        od = re.compile(r"od[ \t]+", re.I).match(text, start)
        m = rx.match(text, od.end() if od else start)
        if not m:
            return None
        items = [self.label(kind, next(g for g in m.groups() if g))]
        ranges: list[tuple[str, str]] = []
        i = m.end()
        while True:
            s = SEP_RE.match(text, i)
            if not s:
                break
            rng = bool(RANGE_RE.search(text[i:s.end()]))
            at = s.end()
            k = KW_RE.match(text, at)
            if k:
                # "člana 81. do člana 85." (RS Zakon o visokom obrazovanju čl. 86): a range naming its kind twice
                if not (rng and k.lastgroup == kind):
                    break
                at = re.compile(r"\s*").match(text, k.end()).end()
            nm = rx.match(text, at)
            if not nm:
                break
            # "član 114. stav (5) i 115. ove odluke" (FBiH capital decision čl. 39, MH-322): after a paragraph printed
            # in parentheses, a bare number is not another paragraph of the list (it is an article); the group ends
            if kind == "par" and m.group(1) and nm.group(3):
                break
            # "tačka 1) i (8) tačka 2) Zakona" (FBiH Pravilnik o primjeni Zakona o porezu na dohodak čl. 74), "tač. od a)
            # do d) i (4) Zakona": a point "(N)" after one printed otherwise, or the reverse, is a paragraph of another
            # chain, not the next point of the list (MH-540)
            if kind == "pt" and bool(m.group(1)) != bool(nm.group(1)):
                break
            label = self.label(kind, next(g for g in nm.groups() if g))
            if rng:
                ranges.append((items[-1], label))
            items.append(label)
            i = nm.end()
        if od and not ranges:
            return None
        return Group(kind, items, ranges), i

    def bare_points(self, lat: str, i: int, sub: dict[str, Group]) -> int:
        """Points printed right after a paragraph in parentheses, without "tačka": "(1) a)", "(1) a), b) i d)",
        "(2) c) do f)", "(1) a) b) i c)" (MH-421). Only labels closed by ")" are read, so a bare number after them ("d) i 54. (2)") is
        left for the next article."""
        m = self.BARE_PT.match(lat, i)
        if not m:
            return i
        items, ranges = [m.group("p")], []
        i = m.end()
        while (s := self.PT_SEP.match(lat, i)) and (n := self.PT_LABEL.match(lat, s.end())):
            if RANGE_RE.search(lat[i:s.end()]):
                ranges.append((items[-1], n.group("p")))
            items.append(n.group("p"))
            i = n.end()
        sub["pt"] = Group("pt", items, ranges)
        return i

    def short_form(self, lat: str, i: int, subs: list[dict[str, Group]]) -> int:
        """A paragraph in parentheses right after an article number, without "stav" (MH-421 for the plain form).

        Brčko Statute: "članu 45(1)"; FBiH Constitution: "članom IV. C. 10. (1)"; state laws (Zakon o azilu): "člana
        41. (1) a)", "člana 42. (1) i (2)", "čl. 21. (1), 23. i 53. (1) a)", "čl. 41. (1) d) i 54. (2)", "čl. 41., 43. (5)"
        (the paragraph of the last article listed). Each is read
        as "člana N. stav (P) tačka t)". Further articles of the list follow with their own paragraph, or bare ("23."
        above) when another article or an anchor follows them, as only an article can stand there. A paragraph
        separated by a space is read only up to two digits ("člana 5. (2008)" is no paragraph)."""
        par = (r"[ \t]?\((\d+)\)" if self.roman else r"\((\d+)\)|[ \t]\((\d{1,2})\)")
        pm = re.compile(par).match(lat, i)
        if not pm:
            return i
        pars = [next(g for g in pm.groups() if g)]
        i = pm.end()
        arts = subs[-1]["art"].items
        if len(arts) > 1:
            # "čl. 41., 43. (5) i (6)": the paragraph is the last article's
            subs.append({"art": Group("art", [arts.pop()])})
        while (pm := re.compile(r"\s?\(([a-z])\)").match(lat, i)):
            i = pm.end()
        # "(1) i (2)", "(1), (2) i (4)"
        while (pm := re.compile(r"(?:[ \t]*,[ \t]*(?:i[ \t]+|ili[ \t]+)?|[ \t]+(?:i|ili)[ \t]+)\((\d{1,2})\)", re.I).match(lat, i)):
            pars.append(pm.group(1))
            i = pm.end()
        subs[-1]["par"] = Group("par", pars)
        i = self.bare_points(lat, i, subs[-1])
        # "članova 46(3) i 47(1)": further articles with their paragraph in parentheses
        # (FBiH Constitution: "članom IV. C. 10. (3) i članom IV. C. 10. (4)"; Zakon o azilu: "41. (1) d) i 54. (2)")
        gap = r"\.?[ \t]?" if self.roman else r"\.?\.?[ \t]?"
        sep = r"(?:\s*,\s*(?:i\s+|ili\s+)?|\s+i\s+|\s+ili\s+)"
        while True:
            nm = re.compile(r"%s(?:član\w*\s+)?(%s)%s(?=\()" % (sep, self.art_num, gap), re.I).match(lat, i)
            if nm:
                sub = {"art": Group("art", [self.label("art", nm.group(1))])}
                subs.append(sub)
                pm = re.compile(r"\((\d+)\)").match(lat, nm.end())
                pars = [pm.group(1)]
                i = pm.end()
                while not self.roman and (pm := re.compile(r"%s\((\d{1,2})\)" % sep, re.I).match(lat, i)):
                    pars.append(pm.group(1))
                    i = pm.end()
                sub["par"] = Group("par", pars)
                if not self.roman:
                    i = self.bare_points(lat, i, sub)
                continue
            if self.roman:
                break
            # a bare article ("23." in "čl. 21. (1), 23. i 53. (1) a)") only when another article or an anchor follows
            nm = re.compile(r"[ \t]*,[ \t]*(?:i[ \t]+|ili[ \t]+)?|[ \t]+(?:i|ili)[ \t]+", re.I).match(lat, i)
            tsep = r"(?:[ \t]*,[ \t]*(?:i[ \t]+|ili[ \t]+)?|[ \t]+i[ \t]+|[ \t]+ili[ \t]+)"
            am = nm and re.compile(r"(%s)\.?\.?(?=%s\d|\s+(?:ovog|ovoga|ove)\s)" % (self.art_num, tsep), re.I).match(lat, nm.end())
            if not am:
                break
            subs.append({"art": Group("art", [self.label("art", am.group(1))])})
            i = am.end()
        return i

    def chains(self, text: str) -> list[Chain]:
        lat = read(text)
        quotes = quoted_spans(lat)
        out: list[Chain] = []
        pos = 0
        while True:
            m = KW_RE.search(lat, pos)
            if not m:
                break
            if any(a <= m.start() < b for a, b in quotes):
                pos = m.end()
                continue
            start = m.start()
            subs: list[dict[str, Group]] = [{}]
            i = start
            ambiguous = False
            last = None
            gap = ""
            while True:
                k = KW_RE.match(lat, i)
                if not k:
                    break
                kind = k.lastgroup
                g = self.parse_group(lat, k.end(), kind)
                if not g:
                    break
                grp, j = g
                cur = subs[-1]
                listed = bool(re.fullmatch(r"\s*,\s*(?:i/ili\s+|ili\s+|i\s+|odnosno\s+(?:iz\s+)?)?|\s+(?:i/ili|ili|i|odnosno)\s+", gap, re.I))
                if kind in cur:
                    # A keyword met again after a list separator starts a new sub-chain: parse_group reads a plain list
                    # ("člana 5., 6. i 7.") itself and stops only before a keyword, so the repetition marks a new
                    # chain. "člana 7.2a, člana 7.3 stav (1) tačka 3)" (Izborni zakon BiH čl. 6.4, MH-273): the
                    # paragraph and points belong to čl. 7.3 alone. A chain that begins below the article keeps one
                    # list ("stava 1. i stava 2. člana 5.": the article that follows is the article of both).
                    if last == kind and listed and kind != "art" and next(iter(cur)) == kind:
                        cur[kind].items += grp.items
                        cur[kind].ranges += grp.ranges
                    elif listed:
                        # "članom 179. stav 1. tačka 2) i stav 2.": a lower level repeated after a chain that began
                        # higher up keeps the higher groups (stav 2 of čl. 179); a repeated article keeps nothing
                        first = next(iter(cur))
                        keep = {k: v for k, v in cur.items() if LEVEL[k] < LEVEL[kind]} if LEVEL[first] < LEVEL[kind] else {}
                        subs.append({**keep, kind: grp})
                    else:
                        ambiguous = True
                        break
                else:
                    cur[kind] = grp
                last = kind
                i = j
                if kind == "art" and "par" not in subs[-1] and (len(grp.items) == 1 or not grp.ranges):
                    i = self.short_form(lat, i, subs)
                elif kind == "par" and re.search(r"\(\d+\)$", lat[k.end():i]) and "pt" not in subs[-1]:
                    # "stava (1) a), b) ovog člana" (state Zakon o azilu, MH-421): points without "tačka"
                    i = self.bare_points(lat, i, subs[-1])
                    if "pt" in subs[-1]:
                        last = "pt"  # "stava (1) a) i stava (2)": the second paragraph starts its own chain
                # ", odnosno" (FBiH ZUP čl. 294: "stava 2., odnosno stava 4. ovog člana", MH-270)
                gm = re.compile(r"[ \t]*,[ \t]*(?:i/ili[ \t]+|ili[ \t]+|i[ \t]+|odnosno[ \t]+)?|[ \t]+(?:i/ili|ili|i|odnosno)[ \t]+|[ \t]*", re.I).match(lat, i)
                # ", odnosno iz" right before an article keyword starts a second chain with the same anchor (state ZUP
                # čl. 139a: "iz člana 208. stav (1), odnosno iz člana 235. stav (1) ovog zakona", MH-274); "i uvjerenja
                # iz" and the like are not read: there the first chain belongs to another noun
                om = re.compile(r"[ \t]*,[ \t]*odnosno[ \t]+iz[ \t]+", re.I).match(lat, i)
                if om and (k := KW_RE.match(lat, om.end())) and k.lastgroup == "art":
                    gm = om
                if KW_RE.match(lat, gm.end()):
                    gap = lat[i:gm.end()]
                    i = gm.end()
                    continue
                break
            groups = subs[0]
            if not groups:
                pos = m.end()
                continue
            anchor = None
            end = i
            a = ANCHOR_RE.match(lat, i)
            if a:
                noun = a.group(1).lower()
                if noun in ("člana", "članka"):   # "ovog članka" in Croatian texts (MH-495)
                    anchor = "article"
                elif noun in self.nouns:
                    anchor = "act"
                    if noun == "okvirnog":
                        z = re.compile(r"\s+zakona\b", re.I).match(lat, a.end())
                        anchor = "act" if z else "other"
                else:
                    anchor = "other"
                end = a.end() if anchor != "other" else i
            elif "opštih uslova" in self.nouns and PLURAL_RE.match(lat, i):
                anchor = "act"
                end = PLURAL_RE.match(lat, i).end()
            elif PREV_RE.match(lat, i):
                anchor = "other"
            elif re.search(r"\(\s*$", lat[max(0, start - 3):start]) and re.match(r"\.?\s*\)", lat[i:]):
                # "(član 49. stav 2.)": a parenthesis holding nothing but the chain, as penal provisions cite the
                # article a fine is for. No act is named, so it is read as this act; reported as probable. A law named
                # right after the parenthesis is the chain's act ("(članak 40. stavak (5)); Zakona o policijskim
                # službenicima Tuzlanskog kantona (… broj: 6/06), a brisano …", TK 7/22 čl. 141, MH-170): not this act. So is
                # a constitution ("Amandmanom XIX (član 11a.) Ustava Kantona Sarajevo", KS 40/22 čl. 5, MH-2042).
                after = re.match(r"\.?\s*\)\s*[;,]?\s*", lat[i:])
                anchor = "other" if re.match(r"(?:zakon\w*\s+o|ustav(?:a|u|om))\b", lat[i + after.end():], re.I) else "paren"
            out.append(Chain(start, end, [x for x in subs if x], anchor, ambiguous))
            pos = max(i, m.end())
        return out
