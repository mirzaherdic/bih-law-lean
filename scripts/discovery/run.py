#!/usr/bin/env python3
"""MH-355, MH-374 (Lexifina 9, 9b): deterministic discovery on structured fee and threshold schedules.

    python3 scripts/discovery/run.py --check     # validate evidence, regenerate the Lean modules and
                                                 # the reports from the stored answers, fail on a diff
    python3 scripts/discovery/run.py --search    # also ask Lean for the answers again (needs `lake build BihLaw.Discovery.Core`)
    python3 scripts/discovery/run.py --search --time   # and measure the search and each module
    python3 scripts/discovery/run.py --search --only zjn-87 --resume   # MH-508: search a selection, skipping
                                                 # schedules whose input key (answer-inputs.json) is unchanged

A schedule (`scripts/discovery/schedules/<id>.json`) is written by hand from the corpus text: measures,
rules (a conjunction of `[op, measure, threshold]` with `op` in lt/le/gt/ge/eq, and a fixed outcome),
the domain a gap is searched in, and what the grid cannot take (`outside`). Nothing is parsed from
English or from the `action` strings of norms.jsonl. Every field is linked to evidence, and `validate`
checks the link against `corpus/` mechanically: each quote is verbatim in the cited article (and
paragraph and item); each threshold and each amount appears in the rule's quote as a KM amount in the
measure's unit; the words just before the threshold give the rule's endpoint (do/od/manja od/veća od/
jednaka ili …, negated by 'nije'); an enum outcome's label is in the quote. Rules a control alters say
so (`altered`) and skip only the endpoint check.

The search is Lean's own: the schedule is written as a probe file (outside `BihLaw/`, which may hold
no `#eval`) whose `#eval`s print the answers of `BihLaw.Threshold.checkOverlaps`/`checkGaps` and of the
probes of `BihLaw.Discovery.Core` (rule reachable, one condition implied by another). The answers are
stored in `scripts/discovery/answers.json`; the generated module `BihLaw/Discovery/<Module>.lean`
states each as a theorem proved by `decide`, so `lake build` fails if one is wrong. For each raw
collision the module also proves the priority verdict on the BiH norms: `GenuineConflictAt` at the
grid point (crossing conditions, one act) or `Settled` (one condition strictly narrower). Raw
collisions are compared with findings/findings.json (duplicates) and exported as finding drafts in
`documentation/discovery/mh-394-candidates.json`; none is written into findings.json by this script.

Finite features (MH-374): yes/no flags and small categories (`features`, each quoted from the article
that defines it) are fields of a finite type, never measures. A rule may test them (`given`: feature,
value and the words of its quote that say so), have alternatives (`or`, for 'kao i'/'odnosno'), and have
exceptions written in another provision (`unless`: feature, value, the provision and its words, and the
reading that makes it an exception). Lean runs one threshold grid per feature assignment
(`BihLaw.Discovery.FSchedule`); over the enumeration of all assignments `none` holds for every assignment
and value. When a rule has exceptions, a variant `noexc` (the provisions without them) is added
automatically, so the report shows what each exception reading removes, and the module proves that the
pairs it separates never collide (`apart_…`).

Set-valued outcomes and permissions (MH-383): with `outcome.kind = "set"` a rule names a set of conducts
(each declared value quoted from the article that establishes it, and the declared list as a whole the
`universe`), lawful by membership, and a `stance` (`duty` or `permission`) with the words of its quote that
say so ('može' for a permission; 'dužan', 'obavez…', 'provodi', 'primjenjuje' for a duty; the stance must
also agree with the norm's modality in norms.jsonl). Its `out` is `members` (each value with the words of
the quote that name it), `all_except` ('jedan od postupaka utvrđenih ovim zakonom, izuzev …': the universe
minus the named values), or `articles` ('jedan od postupaka iz čl. 25.-35.': the values established by those
articles). `also` widens a duty by a permission of another provision that names it (the duty read with
the permission: its lawful set is the union), quoted with its reading; the `noexc` variant drops it. Lean
runs the search on `Stance × List Outcome` with `PermOutcomes.oneOf`'s clash by stance, and the module's
norms are `fmnorm`s (a duty or a permission by the stance).

A threshold may come from another paragraph: an atom `[op, measure, k, {"ref", "quote", "words"}]`
(the amount is in the quote of the cited provision; the rule's `words` say which paragraph and give the
endpoint, or with `"inherit": true` take the cited provision's own endpoint). An endpoint shared by
several amounts ('manje od 50.000,00 KM, u slučaju robe i usluga, ili 80.000,00 KM') is an atom with
`{"shared": words}`: the words come before the amount in the quote with no other endpoint word between.

Bounds as a share of a measure (MH-387): with `outcome.kind = "bound"` a rule gives a stance and an upper bound
on an amount counted in the outcome's whole unit (`out.hi`): none (a permission that names no amount), a
constant (`{"const": k}`; 0 for 'ne može se zahtijevati', the conduct not allowed at all), or a share
(`{"share": "1,5%", "of": measure}`): the percentage and the measure's own words (`share_words`) must follow
each other in the rule's words, with a ceiling word ('neće preći', 'ne … u iznosu većem od') before them. The
share is rounded down to whole units, which is exact for a ceiling (`Lim.share_exact`). A prohibition ('ne
može', 'neće') states a duty. Lean searches each pair of rules with one probe whose condition is both rules'
conditions and their clash as a threshold condition (`BihLaw.Discovery.pairCond`, `clashSC`), so the shares'
derived thresholds are in the grid. `limited_by` reads a permission with a prohibition of its own paragraph
that bounds it (quoted, with the reading); the `noexc` variant drops it. A citation may name a sentence of a
paragraph (`čl. 61 st. 2 sentence 2`).

MH-394: two shares of one measure are compared exactly in Lean (`Lim.lt2`, a finite case split); shares of two
measures stay unsupported. Ceiling words also include 'ne smije prelaziti', 'ne smije biti veći od', 'ne može biti
veće od', 'ne može preći' and 'ne može … imati … koji prelazi'. A citation may name a clause of a sentence
(`čl. 94 st. 4 clause 2`: split at ', a ' and ', niti '). A measure may list several `share_words` when the act
writes it in several ways, each in one of its quotes (`evidence`, `also`), backed by its definition (`defined`).

MH-525: counted units. A measure's unit may be a counted unit of `COUNTED_UNITS` ('dan', 'radni dan', 'sedmica',
'mjesec', 'godina', 'sat', 'radnik', 'član', 'lice', 'učenik', …) or a date counted in days from the epoch the unit
states ('dan od 1.1.2000'). Its thresholds are counts in digits or number words just before a word naming the unit
(`counted_amounts`; the first number of a range 'od 400 do 600 učenika' shares the unit word), or dates of the quote,
with the counted endpoint words (`counted_endpoint`: 'najmanje', 'najviše', 'ne više od', 'duže od', 'stariji od', …,
'nije' inverting; an 'i više' after the count, `endpoint_at`). Units are never converted into each other. KM and
fening thresholds are checked exactly as before. A canton's schedule names the canton (`canton_name`).

MH-548: the accusative 'stariju od' / 'mlađu od' are counted endpoints like 'stariji od' / 'mlađi od', and a citation
may name a list item numbered '1)' (`čl. 73 st. 1 tač. 1`).

MH-862: the genitive 'starijeg od' / 'mlađeg od' ('polaznika mlađeg od 18 godina') likewise; before, 'mlađeg od' was
read as a bare 'od' (ge).

MH-1311: so are the dative 'starijem od' / 'mlađem od' and the instrumental 'starijim od' / 'mlađim od' ('s djetetom
mlađim od 15 godina').

MH-764: a count with no endpoint word ('ima jednu nedovoljnu ocjenu') is the atom `["eq", m, 1, {"exact": "ima"}]`, the
words just before the count; a band printed with a dash alone ('nosi 85-94 bodova') is `ge` and `le`.

MH-1225: so is a band written with 'do' and no 'od' ('ima 26 do 30 bodova', 'ima 21 bod do 25 bodova').

MH-732: Cyrillic text. The word patterns are Latin, so `validate` reads the act and the schedule in Latin letters
(`scripts/cyrillic.py`) before matching thresholds, units, endpoints and stances. The quotes themselves stay as
published: `check_verbatim` compares them with the act's own letters. Citations are always Latin; a list item
lettered 'б)' is cited 'tač. b' and 'ц)' 'tač. c'.
"""
import argparse
import itertools
from fractions import Fraction
import json
import os
import re
from collections import Counter
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.append(str(ROOT / "scripts"))    # last: scripts/queue.py must not hide the standard module
import findings_store  # noqa: E402
from cyrillic import is_cyrillic, read, read_all  # noqa: E402
SCHEDULES = ROOT / "scripts/discovery/schedules"
ANSWERS = ROOT / "scripts/discovery/answers.json"
RESULTS = ROOT / "documentation/discovery/mh-394-results.json"
CANDIDATES = ROOT / "documentation/discovery/mh-394-candidates.json"
COST = ROOT / "documentation/discovery/mh-394-cost.json"
INPUTS = ROOT / "scripts/discovery/answer-inputs.json"  # MH-508: input key of each schedule's stored answers
LEAN_DIR = ROOT / "BihLaw/Discovery"
PROBE_DIR = ROOT / ".lake/discovery"
ISSUE = "MH-394"
FOUND_AT = "2026-12-16"

OPS = {"lt", "le", "gt", "ge", "eq"}
UNIT_FACTOR = {"KM": 100, "fening": 1}  # fening in one unit of the measure

# ---------------------------------------------------------------- corpus and evidence


def load_schedules(directory: Path = SCHEDULES) -> list[dict]:
    return [json.loads(p.read_text(encoding="utf8")) for p in sorted(directory.glob("*.json"))]


def norm_ws(s: str) -> str:
    return re.sub(r"\s+", " ", s).strip()


def articles(act_dir: str, root: Path = ROOT) -> dict:
    out = {}
    for line in (root / "corpus" / act_dir / "articles.jsonl").read_text(encoding="utf8").splitlines():
        if line.strip():
            a = json.loads(line)
            out[a["article"]] = a["paragraphs"]
    return out


# MH-531: an article may be numbered in Roman numerals (čl. XII), as some cantonal bylaws are
# MH-692: or by its section (čl. 9.6), as the FBiH Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda is
# MH-538: a rule read a contrario from its provision carries ' (a contrario)' (docs/method/discovery.md, "Deterministic discovery")
# MH-714: a lettered sub-item of a numbered item ('čl. 10 tač. 1 c': item '1.', its sub-item 'c)')
# MH-198: a numbered sub-item of a lettered item ('čl. 101 st. 2 tač. b 3': item 'b)', its sub-item '3)')
CITE = re.compile(r"^(čl\. (?:[0-9]+(?:\.[0-9]+)*(?:lj|nj|dž|[a-zčćšđž])?|[IVXLC]+))(?: st\. ([0-9]+))?(?: tač\. ([a-zčćšđž]+(?: [0-9]+)?|[0-9]+(?: [a-zčćšđž])?))?(?: sentence ([0-9]+))?"
                  r"(?: clause ([0-9]+))?( \(a contrario\))?(?: row ([0-9]+))?$")
# MH-683: also ', odnosno ' where it joins two rules of one sentence (FBiH Zakon o porezu na dohodak čl. 23 st. 2:
# the base of every winning above 100 KM, 'odnosno' of an advertising prize-game winning above 1.000 KM)
CLAUSE_SPLIT = re.compile(r",\s+(?:a|niti|odnosno|а|нити|односно)\s+")  # MH-732: also in Cyrillic
SENTENCE_END = re.compile(r"(?<=[.;])\s+(?=[A-ZČĆŠĐŽЂЈЉЊЋЏА-Я])")


def clauses(text: str) -> list[str]:
    """A sentence's clauses (MH-394): split at ', a ' and ', niti ', which join two rules in one sentence
    ('… ne smije …, a … ne može preći …'), and (MH-683) at ', odnosno '. Citing a clause is a reading the schedule
    states; a sentence no rule cites by clause is never split."""
    return CLAUSE_SPLIT.split(text.strip())


def sentences(text: str) -> list[str]:
    """A paragraph's sentences: split after '.' or ';' before a capital letter (amounts like 100.000,00 stay)."""
    return SENTENCE_END.split(text.strip())


LETTER_ITEM = re.compile(r"^(?:lj|nj|dž|[a-zčćšđž])\)")
NUMBER_ITEM = re.compile(r"^[0-9]+\)")


DOT_ITEM = re.compile(r"^[0-9]+\.\s")  # MH-714: an item numbered '1.' ('1. do 3 tone 10,00 KM')


def item_lines(lines: list[str], item: str) -> list[str] | None:
    """A list item's lines (MH-647): its line and the lines after it up to the next item of its kind (for a lettered
    item, the next lettered one; for a numbered item, the next numbered or lettered one), so an item whose case is
    printed on the lines below its class ('a) Klasu I;' / 'Ako se upotrebljavaju …') is read whole, with its
    sub-items. MH-714: where no line starts '1)', an item numbered '1.' (the FBiH veterinary charges rulebook 51/11
    prints its tariffs so) runs to the next item numbered so, its lettered sub-items included ('1. Jaja:' / 'a) do
    1.000 kg …'); this reads only citations that found no item before."""
    heads = [read(ln[:4]) for ln in lines]  # MH-732: an item lettered 'б)' is cited 'b'
    start = next((i for i, h in enumerate(heads) if h.startswith(f"{item})")), None)
    stops: tuple = ()
    if start is None and item.isdigit():
        start = next((i for i, ln in enumerate(lines) if ln.startswith(f"{item}. ")), None)
        stops = (DOT_ITEM,)
    if start is None:
        return None
    if not stops:
        stops = (LETTER_ITEM,) if LETTER_ITEM.match(heads[start]) else (LETTER_ITEM, NUMBER_ITEM)
    out = [lines[start]]
    for ln, h in zip(lines[start + 1:], heads[start + 1:]):
        if any(p.match(h if p is LETTER_ITEM else ln) for p in stops):
            break
        out.append(ln)
    return out


def item_text(lines: list[str], item: str) -> str | None:
    """A list item's text (`item_lines` joined); 'N x' is the sub-item 'x)' of the item numbered N (MH-714), 'x N' the
    sub-item 'N)' of the lettered item 'x)' (MH-198)."""
    if " " in item:
        num, sub = item.split(" ")
        outer = item_lines(lines, num)
        got = item_lines(outer[1:], sub) if outer else None
    else:
        got = item_lines(lines, item)
    return " ".join(got) if got is not None else None


def lead_in(arts: dict, cite: str) -> str | None:
    """The lead-in of the list a cited item belongs to (MH-647): the text of its paragraph (or article) before the
    first lettered item ('Sva neinvazivna medicinska sredstva koja dolaze u kontakt s oštećenom kožom razvrstavaju
    se u:'), whose words apply to each item; for a list with no lettered item, before the first numbered one (MH-683).
    None for a citation that names no item."""
    m = CITE.match(cite)
    if not m or not m.group(3) or m.group(4) or m.group(5):
        return None
    whole = locate(arts, cite.split(" tač. ")[0])
    if whole is None:
        return None
    lines = whole.split("\n")
    # MH-683: a list numbered '1)', '2)', … with no lettered item has its lead-in before the first numbered item
    # ('Porez na dohodak ne plaća se na:', FBiH Zakon o porezu na dohodak čl. 6)
    for item in (LETTER_ITEM, NUMBER_ITEM):
        head = []
        for ln in lines:
            if item.match(read(ln.strip()[:4])):
                break
            head.append(ln.strip())
        if len(head) < len(lines):
            return " ".join(head)
    return None


def locate(arts: dict, cite: str) -> str | None:
    """The text of an article, paragraph (`st.`) or list item (`tač.`), or None if it does not exist."""
    m = CITE.match(cite)
    if not m or m.group(1) not in arts:
        return None
    paras = arts[m.group(1)]
    if not m.group(2):
        if not m.group(3):
            return " ".join(paras)
        block = paras  # MH-647: an item of an article without numbered paragraphs ('čl. 12 tač. a')
    elif not any(re.match(r"^\(\d+\)", p) for p in paras):
        # MH-647: an article whose paragraphs carry no numbers ('(1)'): 'st. 2' is its second paragraph, as norms.jsonl
        # and coverage.py count them (the FBiH professional exam rulebook 9/06)
        n = int(m.group(2))
        if not 1 <= n <= len(paras):
            return None
        block = [paras[n - 1]]
    else:
        start = next((i for i, p in enumerate(paras) if p.startswith(f"({m.group(2)})")), None)
        if start is None:
            return None
        block = [paras[start]]
        for p in paras[start + 1:]:
            if re.match(r"^\(\d+\)", p):
                break
            block.append(p)
    if not m.group(3):
        text = " ".join(block)
    else:
        lines = [ln.strip() for p in block for ln in p.split("\n")]
        text = item_text(lines, m.group(3))
    if m.group(4) and text is not None:
        ss = sentences(text)
        n = int(m.group(4))
        text = ss[n - 1] if 1 <= n <= len(ss) else None
    if m.group(5) and text is not None:
        cs = clauses(text)
        n = int(m.group(5))
        text = cs[n - 1] if 1 <= n <= len(cs) and len(cs) > 1 else None
    if m.group(7) and text is not None:
        base = cite[:cite.rindex(" row ")]
        text = table_row(text, int(m.group(7)), arts.get(TABLE_ROWS, {}).get(base))
    return text


# MH-234: the rows a schedule declares for a table printed as one run of cells (`table_rows`), kept with the articles
TABLE_ROWS = "\x00table_rows"


def table_row(text: str, n: int, declared: list[str] | None = None) -> str | None:
    """MH-216: row N of a table printed in a paragraph as lines of cells joined by ' | ' (the ŽZH police officers'
    law čl. 101 st. 2, 'Godine radnog iskustva | Radni dani'): the N-th line with cells after the first, which is the
    header. MH-234: a table the text layer gave as one run of cells (the Kanton 10 police officers' law čl. 101 st. 2,
    'Godine radnog staža Radni dani od 6 mjeseci do 2 godine 20 …') has no such lines; its rows are those the schedule
    declares (`table_rows`, checked by `declare_table_rows` to make up the run exactly). None if the paragraph has no
    such row."""
    rows = [ln.strip() for ln in text.split("\n") if " | " in ln]
    if not rows and declared:
        rows = declared
    return rows[n] if 1 <= n < len(rows) else None


def declare_table_rows(sch: dict, arts: dict) -> list[str]:
    """MH-234: `table_rows` names a paragraph whose table is one run of cells, its header and its rows in order. The
    header and the rows, joined by spaces, must be exactly the paragraph's last line (whitespace aside), and the
    paragraph may have no row printed as cells joined by ' | '; then 'row N' cites the N-th declared row. MH-1099: or the
    header and each row are the paragraph's last lines, one line each with no mark between the cells (the Tuzlanski police
    officers' law čl. 107 st. 2, 'од 2 до 5 година 24')."""
    problems, declared = [], {}
    for t in sch.get("table_rows", []):
        label = f"{sch['id']}: table_rows {t.get('article')}"
        m = CITE.match(t.get("article", ""))
        text = locate(arts, t.get("article", "")) if m and not m.group(7) else None
        if text is None:
            problems.append(f"{label}: not a paragraph of the act")
            continue
        lines = [ln.strip() for ln in text.split("\n") if ln.strip()]
        if any(" | " in ln for ln in lines):
            problems.append(f"{label}: the table is printed as lines of cells; cite its rows without table_rows")
        elif not t.get("rows") or (
                norm_ws(" ".join([t.get("header", "")] + t["rows"])) != norm_ws(lines[-1])
                and [norm_ws(x) for x in [t.get("header", "")] + t["rows"]]
                != [norm_ws(ln) for ln in lines[-len(t["rows"]) - 1:]]):
            problems.append(f"{label}: header and rows do not make up the paragraph's last line, nor its last lines one by one")
        else:
            declared[t["article"]] = [t["header"]] + t["rows"]
    if declared:
        arts[TABLE_ROWS] = declared
    return problems


# MH-508: '2.000.000, 00 KM' as printed (a space after the comma); MH-531: whole amounts without decimals
# ('preko 30.000 KM', 'od 200.000 KM do 499.999 KM'), as many acts print them; MH-538: the currency written out
# ('veće od 800 konvertibilnih maraka'), as the state PDV pravilnik prints it
KM = re.compile(r"(?<![\d.,])(\d{1,3}(?:\.\d{3})*)(?:, ?(\d{2}))? (?:KM\b|konvertibiln(?:ih|e|a) mar(?:aka|ke|ka)\b)")


def km_amounts(text: str) -> list[tuple[int, int]]:
    """Each KM amount in the text: (value in fening, start offset)."""
    return [(int(m.group(1).replace(".", "")) * 100 + int(m.group(2) or 0), m.start()) for m in KM.finditer(text)]


INVERT = {"ge": "lt", "gt": "le", "lt": "ge", "le": "gt", "eq": None}


def endpoint(before: str) -> str | None:
    """The endpoint the words just before an amount give, or None if they give none we know."""
    w = norm_ws(before.lower())
    w = re.sub(r"\b(u iznosu|iznosa|iznosu) (većem|veći|veća|manjem|manji|manja) od$", r"\2 od", w)
    # MH-683: also the nominative 'iznos od' ('ne prelazi iznos od 100,00 KM', FBiH Zakon o porezu na dohodak čl. 23 st. 1)
    stripped = re.sub(r"\s*\b(u )?(iznos|iznosa|iznosu) od$", "", w)
    if stripped != w and re.search(r"(veća|veće|većem|veći|više|prelazi|manja|manje|manjem|manji|niža|ispod)( od)?$", stripped):
        w = stripped
    pats = [("ge", r"jednaka ili veća od$|jednak ili veći od$|(^|\s)i više od$"),
            ("le", r"jednaka ili manja od$|jednak ili manji od$"),
            ("gt", r"(veća|veće|većem|veći|više|prelazi)( od)?$|(^|\s)(preko|iznad)$"),  # MH-508: 'preko X' is above X; MH-1780: so is 'iznad X'
            ("lt", r"(manja|manje|manjem|manji|niža|ispod)( od)?$"),
            ("ge", r"(^|\s)od$"),
            ("le", r"(^|\s)do$")]
    for op, pat in pats:
        m = re.search(pat, w)
        if m:
            negated = re.search(r"\bnije( jednaka ili)?( jednak ili)? ?$", w[:m.start()].strip() + " ") is not None
            # MH-683: 'ne prelazi' (does not exceed) is at most: 'dobitaka čija pojedinačna vrijednost ne prelazi iznos od'
            negated = negated or (op == "gt" and re.search(r"\bne prelazi( od)?$", w) is not None)
            return INVERT[op] if negated else op
    return None


def to_fening(k: int, unit: str) -> int:
    return k * UNIT_FACTOR[unit]


# MH-525: counted whole units. A measure counted in one of these units (or in days from a stated epoch, a date) has
# its thresholds checked as counts written in digits ('10', '1.000') or in number words ('deset', 'dvadeset i pet')
# just before a word that names the unit. Units are never converted into each other: a calendar day is not a
# working day ('radni dan'), a month is not 30 days. The KM path above is unchanged.
COUNTED_UNITS = {
    "dan": r"(?:kalendarsk(?:i|a|ih|og|om)\s+)?dan(?:a|u|e|i)?",  # calendar days ('15 dana', '15 kalendarskih dana')
    "radni dan": r"radn(?:i|a|ih|og|om|im)\s+dan(?:a|u|e|i)?",
    "sedmica": r"sedmic(?:a|e|u|i|ama)|nedjelj(?:a|e|u|i|ama)",
    "mjesec": r"mj?esec(?:a|i|u|e|ima)?",
    "godina": r"godin(?:a|e|u|i|ama)",
    # MH-764: also 'nastavnih časova' ('više od 25 nastavnih časova'), counted like the bare 'časova' of the same act
    "sat": r"sat(?:a|i|u|ima)?|(?:nastavn(?:i|a|og|ih)\s+)?čas(?:a|ova|u|ovi|ovima)?",
    "radnik": r"radni(?:k|ka|ke|ku|ci|cima)|zaposlen(?:i|ih|ima|ik|ika|ike|ici)",
    "član": r"član(?:a|ova|ovi|u|om|ove)?",
    "lice": r"lic(?:e|a|u|ima)|osob(?:a|e|u|i|ama)",
    "učenik": r"učeni(?:k|ka|ke|ci|cima)",
    # MH-3494: children as the preschool standards count them ('Od 25 do 75 djece')
    "dijete": r"dijete|djetet(?:a|u|om)|djec(?:a|e|i|u|om)",
    "student": r"student(?:a|i|e|ima)?|studenata",  # MH-221: the genitive plural ('za preko 100 studenata')
    "predstavnik": r"predstavni(?:k|ka|ke|ci|cima)",
    "glas": r"glas(?:a|ova|ovi)?",
    "poslanik": r"poslani(?:k|ka|ke|ci|cima)",
    "delegat": r"delegat(?:a|i|e)?",
    "zastupnik": r"zastupni(?:k|ka|ke|ci|cima)",
    "sudija": r"sudij(?:a|e|u|ama)",
    "mjesto": r"mjest(?:o|a|ima)",
    "krevet": r"krevet(?:a|i|e)?",
    "bod": r"bod(?:a|ova|ovi)?",
    # MH-714: mass and volume as the FBiH veterinary charges rulebooks count them, each in its own unit (a tonne is
    # never 1.000 kg here); whole counts only, so a band written '2,5 t' is not read
    "kg": r"kg|kilogram(?:a|i|u|ima)?",
    "tona": r"ton(?:a|e|u|i|ama)?|t",
    "litra": r"lit(?:ar|ra|re|ri|ru|ara|rima)",
    # MH-176: failing grades as the ZDK primary law counts them ('jednu ili dvije nedovoljne ocjene', 'ocjena
    # nedovoljan (1)', 'tri i više nedovoljnih ocjena', 'dvije nedovoljne zaključne brojčane ocjene'); MH-3014: also
    # 'tri ili više zaključnih ocjena nedovoljan (1)' (the Brčko school law)
    "nedovoljna ocjena": r"(?:zaključn\w*\s+)?ocjen(?:a|e|u|i|ama)\s+nedovoljan|nedovoljn(?:a|e|ih|u|im|ima)\s+"
                         r"(?:(?:zaključn|brojčan)\w*\s+){0,2}ocjen(?:a|e|u|i|ama)",
    # MH-230: school subjects as the Kanton 10 school laws count failing ones ('iz najviše dva predmeta', 'iz tri ili
    # više predmeta', 'iz najviše jednog nastavnog predmeta', 'iz najviše dva nastavna predmeta')
    "predmet": r"(?:nastavn(?:i|a|og|ih|im|ima)\s+)?predmet(?:a|i|u|e|om|ima)?",
}
EPOCH_UNIT = re.compile(r"^dan od (\d{1,2})\.(\d{1,2})\.(\d{4})$")  # a date: days counted from the stated epoch
NUM_ONES = {"jedan": 1, "jedna": 1, "jedno": 1, "jednog": 1, "jednu": 1, "jedne": 1, "jednoj": 1, "jednom": 1,
            "dva": 2, "dvije": 2, "dvaju": 2, "tri": 3, "triju": 3, "četiri": 4, "pet": 5, "šest": 6, "sedam": 7,
            "osam": 8, "devet": 9}
NUM_TEENS = {"deset": 10, "jedanaest": 11, "dvanaest": 12, "trinaest": 13, "četrnaest": 14, "petnaest": 15,
             "šesnaest": 16, "sedamnaest": 17, "osamnaest": 18, "devetnaest": 19}
NUM_TENS = {"dvadeset": 20, "trideset": 30, "četrdeset": 40, "pedeset": 50, "šezdeset": 60, "sedamdeset": 70,
            "osamdeset": 80, "devedeset": 90}
NUM_HUNDREDS = {"sto": 100, "stotinu": 100, "dvjesto": 200, "dvjesta": 200, "tristo": 300, "trista": 300,
                "četiristo": 400, "petsto": 500, "šeststo": 600, "sedamsto": 700, "osamsto": 800, "devetsto": 900}
NUM_WORDS = {**NUM_ONES, **NUM_TEENS, **NUM_TENS, **NUM_HUNDREDS}


def _alt(d: dict) -> str:
    return r"\b(?:" + "|".join(sorted(d, key=len, reverse=True)) + r")\b"


_O, _TEEN, _T, _H = _alt(NUM_ONES), _alt(NUM_TEENS), _alt(NUM_TENS), _alt(NUM_HUNDREDS)
_SEP = r"\s+(?:i\s+)?"
_BELOW100 = rf"(?:{_T}(?:{_SEP}{_O})?|{_TEEN}|{_O})"
NUMBER_WORDS = rf"(?:{_H}(?:{_SEP}{_BELOW100})?|{_BELOW100})"
# MH-951: '7. 500 kg', a thousands point printed with a stray space, is 7500
NUMBER_DIGITS = r"(?:\d{1,3}(?:\.\d{3})+|\d{1,3}\. \d{3}(?!\d)|\d+)(?![.,]\d)"
MONTHS = ["januara", "februara", "marta", "aprila", "maja", "juna", "jula", "augusta", "septembra", "oktobra",
          "novembra", "decembra"]
DATE = re.compile(r"(?<![\d.])(\d{1,2})\.\s*(?:(\d{1,2})\.|(" + "|".join(MONTHS) + r"))\s*((?:19|20)\d{2})\b", re.I)


def number_value(s: str) -> int:
    """'1.000' -> 1000; 'dvadeset i pet' -> 25 (the grammar of NUMBER_WORDS: the parts add up)."""
    s = norm_ws(s.lower())
    if s[0].isdigit():
        return int(s.replace(".", "").replace(" ", ""))
    return sum(NUM_WORDS[t] for t in s.split(" ") if t != "i")


def known_unit(unit: str) -> bool:
    return unit in UNIT_FACTOR or unit in COUNTED_UNITS or EPOCH_UNIT.match(unit or "") is not None


def counted_amounts(text: str, unit: str) -> list[tuple[int, int]]:
    """Each count of `unit` in the text: (value, start offset). A count is a number in digits or words followed by a
    word naming the unit ('deset časova', '180 časova', 'najmanje pet članova'; 'navršenih'/'punih' may stand between);
    a date unit ('dan od 1.1.2000') takes each calendar date of the text as the days from that epoch."""
    import datetime
    m = EPOCH_UNIT.match(unit)
    if m:
        epoch = datetime.date(int(m.group(3)), int(m.group(2)), int(m.group(1)))
        out = []
        for d in DATE.finditer(text):
            month = int(d.group(2)) if d.group(2) else MONTHS.index(d.group(3).lower()) + 1
            try:
                day = datetime.date(int(d.group(4)), month, int(d.group(1)))
            except ValueError:
                continue
            if day >= epoch:
                out.append(((day - epoch).days, d.start()))
        return out
    counts = list(count_re(unit).finditer(text))
    out = [(number_value(x.group(1)), x.start()) for x in counts]
    # the first number of a range whose unit word follows the second ('od 400 do 600 učenika', '18 i 30 godina'),
    # unless it starts inside a count ('dvadeset i pet dana' is 25, not a range from 20 to 5)
    out += [(number_value(x.group(1)), x.start()) for x in range_re(unit).finditer(text)
            if not any(c.start() <= x.start() < c.end() for c in counts)]
    return sorted(out, key=lambda vp: vp[1])


_NUM = rf"({NUMBER_DIGITS}|{NUMBER_WORDS})"
_QUAL = r"(?:(?:navršen|pun)\w*\s+)?"
# MH-176: an 'i više' / 'ili više' between the count and its unit word ('tri i više nedovoljnih ocjena', 'jednu ili
# više ocjena nedovoljan'); the endpoint it gives is read by `endpoint_at`
_INFIX = r"(?:(?:i|ili)\s+(više|manje)\s+)?"


# MH-209: a count in digits restated in words in brackets ('najmanje 3 (tri) godine iskustva'); the digits are the count
_RESTATED = rf"(?:\s*\((?:{NUMBER_DIGITS}|{NUMBER_WORDS})\))?"


def count_re(unit: str) -> re.Pattern:
    """A count of a counted unit: a number (its words in brackets may follow, '3 (tri)'), then (after
    'navršenih'/'punih') a word naming the unit."""
    return re.compile(rf"(?<![\w.,]){_NUM}{_RESTATED}\s+{_INFIX}{_QUAL}(?:{COUNTED_UNITS[unit]})\b", re.I)


def range_re(unit: str) -> re.Pattern:
    """A range whose unit word follows only its second number: group 1 is the first number."""
    return re.compile(rf"(?<![\w.,]){_NUM}(?:\s*[-–]\s*|\s+(?:do|i|ili)\s+)(?=(?:{NUMBER_DIGITS}|{NUMBER_WORDS})\s+{_QUAL}"
                      rf"(?:{COUNTED_UNITS[unit]})\b)", re.I)


# An endpoint written after the count ('za 15 godina penzijskog staža i više'): at most three words between.
POSTFIX_ENDPOINT = re.compile(r"(?:\s+[a-zčćšđž]+){0,3}?\s+i\s+(više|duže|starij\w*|manje|kraće|mlađ\w*)\b", re.I)


# MH-1446: the alternative just after the unit word ('od tri mjeseca ili manje', 'rok … tri mjeseca ili kraći'): at most three.
POSTFIX_OR = re.compile(r"\s+ili\s+(više|duž[iaeu]|manje|krać[iaeu])\b(?!\s+od\b)", re.I)


def counted_endpoint(before: str) -> str | None:
    """The endpoint the words just before a count give (MH-525): 'najmanje', 'najkraće', 'ne manje od' (ge); 'najviše', 'najduže', 'ne više
    od', 'do' (le); 'više od', 'duže od', 'stariji od', 'preko', 'nakon' (gt); 'manje od', 'kraće od', 'mlađi od',
    'prije', 'nema'/'nemaju' (lt, MH-538); 'od' (ge); 'navršio'/'napunio' (ge, and lt after 'nije', MH-971); the dative 'dužem od'/'kraćem od' ('u trajanju dužem od tri
    mjeseca', MH-167) and the accusative 'dužu od'/'kraću od' ('kaznu zatvora dužu od deset godina', MH-1317) like 'duže od'/'kraće od'; the Croatian 'dulje od' (MH-832) like 'duže od', with its dative 'duljem od' (MH-987). 'ne' or 'nije' just before the word inverts it ('nije stariji od' is le), and
    so does 'ne može biti'/'ne smije biti' before 'duže od'/'dulje od' ('ne može biti duže od' is le, MH-1004)."""
    w = norm_ws(before.lower())
    if re.search(r"(^|\s)sa navršenih$", w):  # MH-1054: 'sa navršenih 14 godina' is from the completed 14th year on
        return "ge"
    w = re.sub(r"(?<=\b[od][od]) navršenih$", "", w)  # MH-1052: 'do navršenih 14 godina', 'od navršenih 14 godina'
    if re.search(r"jednak\w* ili (već|manj)\w* od$", w):
        return endpoint(before)
    m = re.search(r"jednak\w* ili (krać|duž)\w* od$", w)  # MH-1100: 'jednak ili kraći od tri mjeseca' is at most three
    if m:
        got = "le" if m.group(1) == "krać" else "ge"
        return INVERT[got] if re.search(r"(^|\s)(ne|nije|nisu)$", w[:m.start()].rstrip()) else got
    pats = [("ge", r"(^|\s)(najmanje|najkraće)$"),
            ("le", r"(^|\s)(najviše|najduže|najdulje)$"),  # MH-732: 'najduže 30 dana'
           
            ("gt", r"(^|\s)(duž(?:[iaeu]|em)|dulj(?:[iae]|em)|starij(?:[iaeu]|eg|em|im)|više|već[iae]|većem|preko|iznad|nakon|poslije)( od)?$"),
            ("lt", r"(^|\s)(krać(?:[iaeu]|em)|mlađ(?:[iaeu]|eg|em|im)|manj[iae]|manjem|niž[iae]|ispod|prije)( od)?$"),
            ("lt", r"(^|\s)nema(ju)?$"),  # MH-538: 'koja … nemaju 30 godina radnog iskustva' (fewer than 30)
            # MH-971: a reached age: 'nije navršio tri godine starosti' is below three (inverted by 'nije' below)
            ("ge", r"(^|\s)(navrši|napuni)(o|la|lo|li)$"),
            ("ge", r"(^|\s)od$"),
            ("le", r"(^|\s)do$"),
            ("le", r"(^|\s)od \d[\d.]*\s*[-–]$")]  # MH-714: the upper end of 'od 50 - 100 t'
    # MH-732: before or after a period runs out ('i prije isteka roka od 24 sata, odnosno poslije isteka roka od 48 sati')
    m = re.search(r"(^|\s)(prije|poslije|nakon) isteka (roka )?od$", w)
    if m:
        return "lt" if m.group(2) == "prije" else "gt"
    for op, pat in pats:
        m = re.search(pat, w)
        if m:
            head = w[:m.start()].rstrip()
            negated = re.search(r"(^|\s)(ne|nije|nisu)$", head) is not None
            # MH-1004: 'ne može biti duže od dvanaest mjeseci' is a ceiling, like 'ne duže od'. Only for a length:
            # rs-zor-192 writes 'ne može biti kraći od' as the prohibited side (lt).
            if re.match(r"\s?(duž|dulj)", m.group(0)):
                negated = negated or re.search(r"(^|\s)ne (može|mogu|smije|smiju) biti$", head) is not None
            return INVERT[op] if negated else op
    return None


def unit_amounts(text: str, unit: str) -> list[tuple[int, int]]:
    """The amounts of `unit` in the text: KM amounts in fening for KM and fening (unchanged), counts otherwise."""
    return km_amounts(text) if unit in UNIT_FACTOR else counted_amounts(text, unit)


def unit_value(k: int, unit: str) -> int:
    """A threshold as `unit_amounts` gives it: fening for KM and fening, the count itself otherwise."""
    return to_fening(k, unit) if unit in UNIT_FACTOR else k


def unit_endpoint(before: str, unit: str) -> str | None:
    return endpoint(before) if unit in UNIT_FACTOR else counted_endpoint(before)


def endpoint_at(text: str, pos: int, unit: str) -> str | None:
    """The endpoint of the amount at `pos`: the words before it (KM as before; counted units by `counted_endpoint`),
    or for a count with none before it, an 'i više' / 'i manje' just after its unit word (MH-525). An 'ili manje' /
    'ili kraći' / 'ili više' just after the unit word also completes a bare 'od' ('od tri mjeseca ili manje', MH-1446)."""
    if unit in UNIT_FACTOR:
        return endpoint(text[:pos][-60:])
    got = counted_endpoint(text[:pos][-60:])
    if not EPOCH_UNIT.match(unit) and (got is None or got == "ge" and re.search(r"(?<!najmanje )\bod\s+$", text[:pos], re.I)):
        m = count_re(unit).match(text, pos)
        alt = POSTFIX_OR.match(text, m.end()) if m and not m.group(2) else None
        if alt:
            return "le" if re.match(r"manje|krać", alt.group(1), re.I) else "ge"
    if got is None and not EPOCH_UNIT.match(unit):
        m = count_re(unit).match(text, pos)
        post = POSTFIX_ENDPOINT.match(text, m.end()) if m else None
        if m and m.group(2):  # MH-176: 'tri i više nedovoljnih ocjena', 'jednu ili više ocjena …'
            got = "le" if m.group(2).lower() == "manje" else "ge"
        elif post:
            got = "le" if re.match(r"manje|kraće|mlađ", post.group(1), re.I) else "ge"
        elif m is None and re.match(rf"{_NUM}\s+ili\s+(?:{NUMBER_DIGITS}|{NUMBER_WORDS})\s+{_QUAL}"
                                    rf"(?:{COUNTED_UNITS[unit]})\b", text[pos:], re.I):
            got = "ge"  # MH-176: the lower end of a whole-count alternative 'jednu ili dvije ocjene' (1 to 2)
        elif re.search(rf"(?<![\w.,]){_NUM}\s+ili\s+$", text[:pos], re.I):
            got = "le"  # … and its upper end
        elif m is None and re.match(rf"{NUMBER_DIGITS}\s*[-–]\s*{NUMBER_DIGITS}\s+{_QUAL}(?:{COUNTED_UNITS[unit]})\b", text[pos:], re.I):
            got = "ge"  # MH-764: the lower end of a band printed with a dash alone ('nosi 85-94 bodova')
        elif m and re.search(rf"(?<![\w.,])(?:{NUMBER_DIGITS})\s*[-–]\s*$", text[:pos]):
            got = "le"  # … and its upper end
        elif re.match(rf"{NUMBER_DIGITS}(?:\s+(?:{COUNTED_UNITS[unit]}))?\s+do\s+{NUMBER_DIGITS}\s+{_QUAL}(?:{COUNTED_UNITS[unit]})\b",
                      text[pos:], re.I):
            got = "ge"  # MH-1225: the lower end of a band without 'od' ('ima 26 do 30 bodova', '21 bod do 25 bodova')
    return got


def features(sch: dict) -> list[dict]:
    return sch.get("features", [])


def feature_values(ft: dict) -> list:
    return [False, True] if ft["kind"] == "bool" else [v["ctor"] for v in ft["values"]]


def assignments(sch: dict) -> list[tuple]:
    """Every assignment of the features, in a fixed order (the order of `assignments` in Lean)."""
    return list(itertools.product(*[feature_values(ft) for ft in features(sch)]))


def alternatives(rule: dict) -> list[dict]:
    """The rule's conditions as alternatives: its own `given`/`when`/`evidence`, then each of `or`."""
    return [{"given": rule.get("given", []), "when": rule["when"], "evidence": rule["evidence"]}] + rule.get("or", [])


def atom_parts(atom) -> tuple[str, str, int, dict]:
    """An atom of a `when`: endpoint, measure, threshold and its optional source (`ref` or `shared`)."""
    return atom[0], atom[1], atom[2], (atom[3] if len(atom) > 3 else {})


ENDPOINT_WORD = re.compile(r"\b(do|od|manj\w*|već\w*|viš\w*|niž\w*|ispod|prelazi|jednak\w*|nije)\b")
REF_PHRASE = re.compile(r"\bvrijednost\w*\s+(?:nabavke\s+)?iz\b")
COUNTED_ENDPOINT_WORD = re.compile(r"\b(do|od|najmanje|najviše|najduže|najdulje|najkraće|manj\w*|već\w*|viš\w*|niž\w*|ispod|iznad|preko|duž\w*|"
                                   r"krać\w*|starij\w*|mlađ\w*|nakon|poslije|prije|prelazi|jednak\w*|nije)\b")


def cite_parts(cite: str) -> tuple[str, str | None]:
    m = CITE.match(cite)
    return (m.group(1), m.group(2)) if m else (cite, None)


def check_atom(op: str, measure: str, k: int, src: dict, q: str, arts: dict, cite: str, units: dict,
               altered: bool, label: str) -> list[str]:
    """The evidence of one threshold: in the quote (with its endpoint words before it, or shared with an
    earlier amount), or in another provision the quote refers to. KM and fening thresholds are KM amounts of the
    text; a counted unit's (MH-525) are counts of that unit (`counted_amounts`, `counted_endpoint`)."""
    problems = []
    unit = units[measure]
    if not known_unit(unit):
        return [f"{label}: unit '{unit}' of {measure} is not a known unit (KM, fening, a counted unit or a date)"]
    f = unit_value(k, unit)
    if src.get("ref"):
        rt = locate(arts, src["ref"])
        if rt is None:
            return [f"{label}: referenced provision {src['ref']} not found in the corpus"]
        rq, words = src.get("quote", ""), src.get("words", "")
        if norm_ws(rq) not in norm_ws(rt):
            problems.append(f"{label}: the quote of {src['ref']} is not verbatim")
        if norm_ws(words) not in norm_ws(q):
            problems.append(f"{label}: the words referring to {src['ref']} are not in the quote")
        hits = [pos for v, pos in unit_amounts(rq, unit) if v == f]
        if not hits:
            problems.append(f"{label}: threshold {k} {unit} is not an amount of the quote of {src['ref']}")
        art, para = cite_parts(src["ref"])
        if art == cite_parts(cite)[0]:
            if para and f"({para})" not in words:
                problems.append(f"{label}: the words '{words}' do not name st. {para}")
        elif art.split(" ")[1] not in words:
            problems.append(f"{label}: the words '{words}' do not name {art}")
        if altered:
            return problems
        if src.get("inherit") and src.get("shared"):
            problems += check_atom(op, measure, k, {"shared": src["shared"]}, rq, arts, src["ref"], units, False,
                                   f"{label} (in {src['ref']})")
        elif src.get("inherit"):
            if hits and not any(endpoint_at(rq, pos, unit) == op for pos in hits):
                problems.append(f"{label}: endpoint {op} for {k} {unit} not what the words of {src['ref']} say")
        else:
            m = REF_PHRASE.search(words)
            got = unit_endpoint(words[:m.start()] + " ", unit) if m else None
            if got != op:
                problems.append(f"{label}: endpoint {op} for {k} {unit} not what the words say ({got})")
        return problems
    hits = [pos for v, pos in unit_amounts(q, unit) if v == f]
    if not hits:
        return [f"{label}: threshold {k} {unit} is not an amount of the quote"]
    if altered:
        return []
    if op == "eq":  # MH-764: a count with no endpoint word ('ima jednu nedovoljnu ocjenu') is exactly that count
        words = src.get("exact")
        if not words or not any(norm_ws(q[:pos]).endswith(norm_ws(words)) and endpoint_at(q, pos, unit) is None for pos in hits):
            problems.append(f"{label}: an exact count of {k} {unit} needs `exact`, the words just before a count with no endpoint word")
        return problems
    if src.get("shared"):
        words = src["shared"]
        between = ENDPOINT_WORD if unit in UNIT_FACTOR else COUNTED_ENDPOINT_WORD
        ok = False
        for pos in hits:
            i = q.rfind(words, 0, pos)
            if i >= 0 and not between.search(q[i + len(words):pos].lower()):
                ok = True
        if not ok or unit_endpoint(words + " ", unit) != op:
            problems.append(f"{label}: endpoint {op} for {k} {unit} is not shared from '{words}'")
    elif not any(endpoint_at(q, pos, unit) == op for pos in hits):
        got = sorted({str(endpoint_at(q, pos, unit)) for pos in hits})
        problems.append(f"{label}: endpoint {op} for {k} {unit} not what the words say ({', '.join(got)})")
    return problems


PERMISSION_WORDS = re.compile(r"(?<!\bne )\bmo(že|gu)\b")
# MH-209: 'mora'/'moraju' ('investitor mora povjeriti') state a duty; 'ne mora' (need not) does not
# MH-230: 'upućuje se' / 'upućuju se' ('upućuju se na popravni ispit': the pupil is sent to the exam) state a duty,
# as the present indicative of 'provodi' does
DUTY_WORDS = re.compile(r"\b(dužan|dužna|dužni|obavez\w*|provodi|provode|primjenjuje|primjenjuju|upućuj[eu] se)\b"
                        r"|(?<!\bne )\bmora(ju)?\b")
PROHIBITION_WORDS = re.compile(r"\bne (može|mogu|smije|smiju)\b|\bneće\b|\b[Zz]abranjeno je\b")  # MH-538: 'Zabranjeno je'
# MH-538: 'može biti najviše do 15%' sets a maximum: a ceiling with a prohibition's modality, read as a duty, not a permission
MAXIMUM_WORDS = re.compile(r"\bmo(že|gu) biti najviše\b")
CEILING_WORDS = re.compile(r"\bneće preći\b"
                           r"|\bne (smije|smiju|može|mogu) (preći|prelaziti)\b"  # MH-394: 'ne smije prelaziti', 'ne može preći'
                           r"|\bne (smije|smiju|može|mogu) biti već(i|a|e) od\b"  # 'ne smije biti veći od', 'ne može biti veće od'
                           r"|\bne (može|mogu) se \w+ u iznosu većem od\b"
                           r"|\bne (može|mogu)\b[^.;%]*\bkoj[iae] prelaz[ie]\b"  # 'ne može … imati … učešće … koji prelazi'
                           r"|\b[Zz]abranjeno je\b[^.;%]*\bkoj[iae] prelaz[ie]\b"  # MH-538: 'Zabranjeno je … ima … učešće … koje prelazi'
                           r"|\bnajviše\b")
PERCENT = re.compile(r"^(\d+)(?:,(\d+))?%$")
RANGE = re.compile(r"čl\.\s*(\d+)\.?\s*-\s*(\d+)\.?")


def set_kind(sch: dict) -> bool:
    return sch["outcome"]["kind"] == "set"


def bound_kind(sch: dict) -> bool:
    return sch["outcome"]["kind"] == "bound"


def stanced(sch: dict) -> bool:
    """Rules carry a stance (duty or permission): set-valued (MH-383) and bound (MH-387) outcomes."""
    return set_kind(sch) or bound_kind(sch)


def check_stance(rule: dict, q: str, label: str) -> list[str]:
    """The stance against the words of the quote: 'može' (not 'ne može') for a permission; 'dužan', 'obavez…',
    'provodi', 'primjenjuje', or a prohibition ('ne može', 'ne smije', 'neće') for a duty."""
    stance, words = rule.get("stance"), rule.get("stance_words", "")
    if stance not in ("duty", "permission"):
        return [f"{label}: a rule with a stanced outcome needs a stance (duty or permission)"]
    if not words or norm_ws(words) not in norm_ws(q):
        return [f"{label}: the stance words are not in the quote"]
    maximum = MAXIMUM_WORDS.search(words) is not None  # MH-538: 'može biti najviše do' is a duty
    if stance == "permission" and (not PERMISSION_WORDS.search(words) or PROHIBITION_WORDS.search(words) or maximum):
        return [f"{label}: a permission needs 'može' in its stance words ('{words}'), not a maximum ('može biti najviše')"]
    if stance == "duty" and not maximum and (PERMISSION_WORDS.search(words) or not (DUTY_WORDS.search(words) or PROHIBITION_WORDS.search(words))):
        return [f"{label}: '{words}' do not state a duty"]
    return []


def percent_fraction(pc: str) -> Fraction | None:
    """'1,5%' -> 3/200; None if it is not a percentage as the text writes it."""
    m = PERCENT.match(pc)
    if not m:
        return None
    dec = m.group(2) or ""
    return Fraction(int(m.group(1) + dec), 10 ** len(dec)) / 100


def check_bound_out(sch: dict, spec: dict, text: str, stance: str | None, label: str) -> list[str]:
    """A bound outcome's evidence in `text`: no upper end (a permission naming no amount), a constant, or a share
    of a declared measure whose percentage and words follow each other after a ceiling word."""
    oc = sch["outcome"]
    words = spec.get("words", "") if isinstance(spec, dict) else ""
    if not isinstance(spec, dict) or "hi" not in spec:
        return [f"{label}: a bound outcome needs hi (null, const or share)"]
    if not words or norm_ws(words) not in norm_ws(text):
        return [f"{label}: the words of the bound are not in the quote"]
    hi = spec["hi"]
    if hi is None:
        if stance != "permission":
            return [f"{label}: only a permission may name no upper end"]
        if "%" in words or km_amounts(words):
            return [f"{label}: the words name an amount, but the bound has no upper end"]
        return []
    if "const" in hi:
        k = hi["const"]
        if k == 0:
            if stance != "duty" or not PROHIBITION_WORDS.search(words):
                return [f"{label}: a bound of 0 is a prohibition ('ne može se zahtijevati') of a duty"]
            return []
        f = to_fening(k, oc["unit"])
        hits = [pos for v, pos in km_amounts(words) if v == f]
        if not hits or not CEILING_WORDS.search(words[:hits[0]]):
            return [f"{label}: the bound {k} {oc['unit']} is not an amount after a ceiling word in the words"]
        return []
    if "share" in hi:
        problems = []
        ms = {m["field"]: m for m in sch["measures"]}
        m = ms.get(hi.get("of"))
        frac = percent_fraction(hi["share"])
        if m is None:
            return [f"{label}: the share is of an undeclared measure {hi.get('of')}"]
        if frac is None or frac <= 0:
            problems.append(f"{label}: '{hi['share']}' is not a percentage")
        if m["unit"] != oc["unit"]:
            problems.append(f"{label}: the share of {m['field']} ({m['unit']}) is not in the outcome's unit ({oc['unit']})")
        sws = share_words(m)
        own = [norm_ws(e["quote"]) for e in measure_quotes(m)]
        if not sws or not all(any(norm_ws(sw) in q for q in own) for sw in sws):
            problems.append(f"{label}: measure {m['field']} has no share_words in its own quote")
        if len(sws) > 1 and not m.get("defined"):
            problems.append(f"{label}: measure {m['field']} has several share_words but no definition (defined)")
        pos = norm_ws(words).find(f"{hi['share']} ")
        tail = norm_ws(words)[pos + len(hi["share"]) + 1:] if pos >= 0 else ""
        if pos < 0 or not any(tail.startswith(sw) or tail.startswith(f"od {sw}") for sw in sws):
            problems.append(f"{label}: the words do not give {hi['share']} of '{' / '.join(sws)}'")
        elif not CEILING_WORDS.search(norm_ws(words)[:pos]):
            problems.append(f"{label}: no ceiling word ('neće preći', 'ne … u iznosu većem od') before {hi['share']}")
        return problems
    return [f"{label}: hi must be null, const or share"]


def share_words(m: dict) -> list[str]:
    """The words a share of the measure follows ('1,5% procijenjene vrijednosti ugovora'): one string, or a list
    when the act writes the measure in several ways ('njenog regulatornog kapitala', 'priznatog kapitala banke';
    MH-394), each in one of the measure's quotes and the list backed by the definition (`defined`)."""
    sw = m.get("share_words")
    return [sw] if isinstance(sw, str) and sw else list(sw or [])


def measure_quotes(m: dict) -> list[dict]:
    """The measure's evidence, the further quotes of its share words (`also`) and its definition (`defined`)."""
    return [m["evidence"]] + list(m.get("also", [])) + ([m["defined"]] if m.get("defined") else [])


def bound_lean(sch: dict, spec: dict) -> str:
    """A bound outcome in Lean (`SBound`): lower end 0, the upper end none, a constant or a share."""
    hi = spec["hi"]
    if hi is None:
        return "⟨0, none⟩"
    if "const" in hi:
        return f"⟨0, some (.const {to_fening(hi['const'], sch['outcome']['unit'])})⟩"
    frac = percent_fraction(hi["share"])
    i = [m["field"] for m in sch["measures"]].index(hi["of"])
    return f"⟨0, some (.share {i} {frac.numerator} {frac.denominator})⟩"


def bound_doc(sch: dict, spec: dict) -> str:
    hi = spec["hi"]
    unit = sch["outcome"]["unit"]
    if hi is None:
        return "any amount (no upper end)"
    if "const" in hi:
        return "no amount (0)" if hi["const"] == 0 else f"at most {hi['const']} {unit}"
    m = next(m for m in sch["measures"] if m["field"] == hi["of"])
    f = percent_fraction(hi["share"])
    return f"at most {hi['share']} of {m['name']} (⌊x·{f.numerator}/{f.denominator}⌋ {unit})"


def rule_bound(rule: dict) -> dict:
    """The bound a rule gives: its own, or for a permission limited by a prohibition, the prohibition's."""
    return rule["limited_by"]["out"] if rule.get("limited_by") else rule["out"]


def check_bound_rule(sch: dict, rule: dict, arts: dict, label: str) -> list[str]:
    q = rule["evidence"]
    problems = check_stance(rule, q, label)
    problems += check_bound_out(sch, rule["out"], q, rule.get("stance"), label)
    lim = rule.get("limited_by")
    if lim:
        lt = locate(arts, lim.get("cite", ""))
        if rule.get("stance") != "permission" or rule["out"].get("hi") is not None:
            problems.append(f"{label}: only a permission naming no amount is limited (limited_by)")
        if lt is None:
            return problems + [f"{label}: limiting provision {lim.get('cite')} not found in the corpus"]
        if cite_parts(lim["cite"]) != cite_parts(rule["cite"]) or lim["cite"] == rule["cite"]:
            problems.append(f"{label}: a limit must be another sentence of the rule's own paragraph")
        if norm_ws(lim.get("words", "")) not in norm_ws(lt) or not lim.get("words"):
            problems.append(f"{label}: the words of limit {lim['cite']} are not verbatim")
        elif not PROHIBITION_WORDS.search(lim["words"]):
            problems.append(f"{label}: the limit {lim['cite']} is not a prohibition ('ne može', 'neće')")
        if not lim.get("reading"):
            problems.append(f"{label}: a limit needs the reading that makes it one")
        problems += check_bound_out(sch, lim.get("out", {}), lim.get("words", ""), "duty", f"{label} (limit)")
    return problems


def value_article(v: dict) -> int:
    return int(re.match(r"čl\. (\d+)", v["evidence"]["article"]).group(1))


def out_set(sch: dict, spec: dict, text: str, label: str) -> tuple[list[str], list[str]]:
    """The members an `out` names (in the declared order) and the problems of its evidence in `text`."""
    values = sch["outcome"]["values"]
    ctors = [v["ctor"] for v in values]
    problems, chosen = [], set()
    if not isinstance(spec, dict) or sum(k in spec for k in ("members", "all_except", "articles")) != 1:
        return [], [f"{label}: a set outcome is one of members, all_except or articles"]
    for key in ("members", "all_except"):
        for c, words in spec.get(key, []):
            if c not in ctors:
                problems.append(f"{label}: outcome {c} is not a declared value")
            elif norm_ws(words) not in norm_ws(text):
                problems.append(f"{label}: the words for outcome {c} ('{words}') are not in the quote")
            chosen.add(c)
    if "all_except" in spec or "articles" in spec:
        if norm_ws(spec.get("words", "")) not in norm_ws(text) or not spec.get("words"):
            problems.append(f"{label}: the words of the outcome set are not in the quote")
    if "members" in spec:
        members = [c for c in ctors if c in chosen]
    elif "all_except" in spec:
        members = [c for c in ctors if c not in chosen]
    else:
        lo, hi = spec["articles"]
        m = RANGE.search(spec.get("words", ""))
        if not m or (int(m.group(1)), int(m.group(2))) != (lo, hi):
            problems.append(f"{label}: the words do not name čl. {lo}–{hi}")
        members = [v["ctor"] for v in values if lo <= value_article(v) <= hi]
    if not members:
        problems.append(f"{label}: the outcome set is empty")
    return members, problems


def rule_members(sch: dict, rule: dict) -> list[str]:
    """The lawful set of a set-valued rule: its own `out`, widened by each `also`."""
    own, _ = out_set(sch, rule["out"], rule["evidence"], "")
    extra = set()
    for w in rule.get("also", []):
        extra |= set(out_set(sch, w["out"], w["words"], "")[0])
    return [v["ctor"] for v in sch["outcome"]["values"] if v["ctor"] in set(own) | extra]


def check_set_rule(sch: dict, rule: dict, arts: dict, label: str) -> list[str]:
    q = rule["evidence"]
    stance = rule.get("stance")
    if stance not in ("duty", "permission"):
        return [f"{label}: a set-valued rule needs a stance (duty or permission)"]
    problems = check_stance(rule, q, label)
    _, ps = out_set(sch, rule["out"], q, label)
    problems += ps
    for w in rule.get("also", []):
        wt = locate(arts, w["cite"])
        if stance != "duty":
            problems.append(f"{label}: only a duty is widened by a permission (also)")
        if wt is None:
            problems.append(f"{label}: widening {w['cite']} not found in the corpus")
            continue
        if norm_ws(w["words"]) not in norm_ws(wt):
            problems.append(f"{label}: the words of widening {w['cite']} are not verbatim")
        if not PERMISSION_WORDS.search(w["words"]):
            problems.append(f"{label}: the widening {w['cite']} is not a permission ('može')")
        art, para = cite_parts(rule["cite"])
        if cite_parts(w["cite"])[0] == art and para and f"({para})" not in w["words"]:
            problems.append(f"{label}: the widening {w['cite']} does not name st. {para}")
        if w["cite"] == rule["cite"] or not w.get("reading"):
            problems.append(f"{label}: a widening needs another provision and the reading that makes it one")
        _, ps = out_set(sch, w["out"], w["words"], label)
        problems += ps
    return problems


def check_literal(lit, fts: dict, label: str) -> list[str]:
    field, value = lit[0], lit[1]
    if field not in fts:
        return [f"{label}: undeclared feature {field}"]
    if value not in feature_values(fts[field]) or (fts[field]["kind"] == "bool") != isinstance(value, bool):
        return [f"{label}: {value!r} is not a value of feature {field}"]
    return []


def check_rule(rule: dict, arts: dict, units: dict, outcome: dict, label: str, fts: dict | None = None,
               sch: dict | None = None) -> list[str]:
    fts = fts or {}
    problems = []
    text = locate(arts, rule["cite"])
    if text is None:
        return [f"{label}: {rule['cite']} not found in the corpus"]
    contra = contrario(rule)
    if contra:
        problems += check_contrario(rule, outcome, label)
    elif rule.get("contrario"):
        problems.append(f"{label}: a rule read a contrario needs ' (a contrario)' in its citation")
    for alt in alternatives(rule):
        q = alt["evidence"]
        if norm_ws(q) not in norm_ws(text):
            problems.append(f"{label}: evidence is not verbatim in {rule['cite']}")
        refs = {atom_parts(a)[3].get("ref") for a in alt["when"]} - {None}
        for lit in alt["given"]:
            lp = check_literal(lit, fts, label)
            problems += lp
            if lp:
                continue
            if len(lit) > 3 and lit[3] == "lead-in":  # MH-647: the words of the lead-in of the item's list
                li = lead_in(arts, rule["cite"])
                if li is None:
                    problems.append(f"{label}: the words for {lit[0]} = {lit[1]!r} cite the lead-in, but {rule['cite']} names no item of a list with one")
                elif norm_ws(lit[2]) not in norm_ws(li):
                    problems.append(f"{label}: the words for {lit[0]} = {lit[1]!r} ('{lit[2]}') are not in the lead-in of {rule['cite']}")
            elif len(lit) > 3:  # the words are in a provision a threshold of this alternative refers to
                lt = locate(arts, lit[3]) if lit[3] in refs else None
                if lt is None:
                    problems.append(f"{label}: the words for {lit[0]} = {lit[1]!r} cite {lit[3]}, which no threshold of the alternative refers to")
                elif norm_ws(lit[2]) not in norm_ws(lt):
                    problems.append(f"{label}: the words for {lit[0]} = {lit[1]!r} ('{lit[2]}') are not in {lit[3]}")
            elif norm_ws(lit[2]) not in norm_ws(q):
                problems.append(f"{label}: the words for {lit[0]} = {lit[1]!r} ('{lit[2]}') are not in the quote")
        for atom in alt["when"]:
            op, measure, k, src = atom_parts(atom)
            if op not in OPS:
                problems.append(f"{label}: unknown endpoint {op}")
                continue
            if measure not in units:
                problems.append(f"{label}: undeclared measure {measure}")
                continue
            if contra and INVERT[op] is None:
                problems.append(f"{label}: an equality cannot be read a contrario")
                continue
            # MH-538: read a contrario, each threshold's endpoint is the opposite of the one the words give
            problems += check_atom(INVERT[op] if contra else op, measure, k, src, q, arts, rule["cite"], units,
                                   bool(rule.get("altered")), label)
    for ex in rule.get("unless", []):
        lp = check_literal([ex["field"], ex["is"]], fts, label)
        problems += lp
        et = locate(arts, ex["cite"])
        if et is None:
            problems.append(f"{label}: exception {ex['cite']} not found in the corpus")
        elif norm_ws(ex["words"]) not in norm_ws(et):
            problems.append(f"{label}: the words of exception {ex['cite']} are not verbatim")
        if ex["cite"] == rule["cite"] or not ex.get("reading"):
            problems.append(f"{label}: an exception needs another provision and the reading that makes it one")
    q = rule["evidence"]
    amounts = km_amounts(q)
    if outcome["kind"] == "set":
        problems += check_set_rule({"outcome": outcome}, rule, arts, label)
        if rule.get("limited_by"):
            problems.append(f"{label}: limits need a bound outcome (kind bound)")
    elif outcome["kind"] == "bound":
        problems += check_bound_rule(sch or {"outcome": outcome, "measures": []}, rule, arts, label)
        if rule.get("also"):
            problems.append(f"{label}: widenings need a set outcome (kind set)")
    elif rule.get("stance") or rule.get("also") or rule.get("limited_by"):
        problems.append(f"{label}: stances, widenings and limits need a set or bound outcome")
    elif outcome["kind"] == "amount":
        if not any(v == rule["out"] for v, _ in amounts):
            problems.append(f"{label}: outcome {rule['out']} fening is not an amount of the quote")
    elif contra:
        pass  # check_contrario: the outcome the words state is the other value's
    else:
        labels = {v["ctor"]: v["label"] for v in outcome["values"]}
        # MH-647: a value the act prints in several ways ('Klasu IIb', 'Klasu IIB', 'Klasu II b') lists the others in
        # `spellings`; each is matched as a whole word, so 'Klasu I' is not found in 'Klasu IIa'
        spell = {v["ctor"]: v.get("spellings", []) for v in outcome["values"]}
        # MH-647: an item's outcome may be named in the lead-in of its list ('Kontrola kvaliteta lijekova koju obavlja
        # Kontrolna laboratorija Agencije je: … c) …')
        ql = q + " " + norm_ws(lead_in(arts, rule["cite"]) or "")
        if rule["out"] not in labels:
            problems.append(f"{label}: outcome {rule['out']} is not a declared value")
        elif spell[rule["out"]] and not any(re.search(re.escape(w) + r"(?![A-Za-z])", ql) for w in [labels[rule["out"]]] + spell[rule["out"]]):
            problems.append(f"{label}: no spelling of outcome '{labels[rule['out']]}' is in the quote or its lead-in")
        elif not spell[rule["out"]] and labels[rule["out"]] not in ql:
            problems.append(f"{label}: outcome label '{labels[rule['out']]}' is not in the quote or its lead-in")
    return problems


def contrario(rule: dict) -> bool:
    """MH-538: the rule is read a contrario from its provision ('čl. 94 st. 5 (a contrario)')."""
    m = CITE.match(rule.get("cite", ""))
    return bool(m and m.group(6))


def check_contrario(rule: dict, outcome: dict, label: str) -> list[str]:
    """A rule read a contrario (MH-538): the provision states outcome `of` on one side of its thresholds ('podnosi se
    samo za iznose … veće od 800'), and the rule gives the other value on the other side. Only for a fixed outcome of
    two values; the words that make the provision exclusive ('samo', 'ne može biti manji od') are in the quote, and
    the reading that allows the a contrario argument is written."""
    c = rule.get("contrario") or {}
    if outcome.get("kind") != "enum" or len(outcome.get("values", [])) != 2:
        return [f"{label}: a contrario only for a fixed outcome of two values"]
    labels = {v["ctor"]: v["label"] for v in outcome["values"]}
    problems = []
    if c.get("of") not in labels or c.get("of") == rule.get("out") or rule.get("out") not in labels:
        problems.append(f"{label}: a contrario needs 'of', the value the words state, and the other value as out")
    # MH-171: the value the words state may be printed in one of its `spellings` ('su donesene' / 'je donesena')
    elif not any(re.search(re.escape(w) + r"(?![A-Za-z])", rule["evidence"])
                 for w in [labels[c["of"]]] + next((v.get("spellings", []) for v in outcome["values"]
                                                    if v["ctor"] == c["of"]), [])):
        problems.append(f"{label}: outcome label '{labels[c['of']]}' of the value read a contrario is not in the quote")
    if not c.get("words") or norm_ws(c["words"]) not in norm_ws(rule["evidence"]):
        problems.append(f"{label}: the words that allow the a contrario reading are not in the quote")
    if not c.get("reading"):
        problems.append(f"{label}: a contrario needs its reading")
    if len(rule.get("when", [])) != 1 or rule.get("or"):
        # the other side of one threshold; the other side of a conjunction or of alternatives is not one rule
        problems.append(f"{label}: a contrario needs exactly one threshold and no alternatives")
    return problems


IDENT = re.compile(r"^[a-z][A-Za-z0-9]*$")


def check_features(sch: dict, arts: dict) -> list[str]:
    problems = []
    names = [m["field"] for m in sch["measures"]]
    for ft in features(sch):
        label = f"{sch['id']}: feature {ft.get('field')}"
        if not IDENT.match(ft.get("field", "")) or ft["field"] in names:
            problems.append(f"{label}: field must be a new lower-case identifier")
        names.append(ft["field"])
        if ft.get("kind") not in ("bool", "enum"):
            problems.append(f"{label}: kind must be bool or enum")
            continue
        quotes = [ft["evidence"]]
        if ft["kind"] == "enum":
            ctors = [v["ctor"] for v in ft["values"]]
            if len(ctors) < 2 or len(set(ctors)) != len(ctors) or not all(IDENT.match(c) for c in ctors):
                problems.append(f"{label}: an enum needs two or more distinct lower-case constructors")
            if not re.match(r"^[A-Z][A-Za-z0-9]*$", ft.get("type", "")) or ft["type"] in ("Features", "Outcome"):
                problems.append(f"{label}: an enum needs a type name")
            for v in ft["values"]:
                quotes.append(v["evidence"])
                quotes += v.get("defined", [])  # the articles that define the category (MH-383)
                if norm_ws(v["label"]) not in norm_ws(v["evidence"]["quote"]):
                    problems.append(f"{label}: label '{v['label']}' is not in its quote")
        for e in quotes:
            text = locate(arts, e["article"])
            if text is None:
                problems.append(f"{label}: {e['article']} not found in the corpus")
            elif norm_ws(e["quote"]) not in norm_ws(text):
                problems.append(f"{label}: quote for {e['article']} is not verbatim")
    return problems


def check_outcome_set(sch: dict, arts: dict) -> list[str]:
    """A set outcome: each value quoted from the article that establishes it, and the list as a whole quoted
    with the reading that it is the act's whole list (`all_except` takes its complement)."""
    oc, problems = sch["outcome"], []
    label = f"{sch['id']}: outcome"
    ctors = [v["ctor"] for v in oc["values"]]
    if len(ctors) < 2 or len(set(ctors)) != len(ctors) or not all(IDENT.match(c) for c in ctors):
        problems.append(f"{label}: a set outcome needs two or more distinct lower-case constructors")
    uni = oc.get("universe") or {}
    if not uni.get("reading") or not uni.get("evidence"):
        problems.append(f"{label}: a set outcome needs its universe (evidence and reading)")
    quotes = list(uni.get("evidence", []))
    for v in oc["values"]:
        quotes.append(v["evidence"])
        if norm_ws(v["label"]) not in norm_ws(v["evidence"]["quote"]):
            problems.append(f"{label}: label '{v['label']}' is not in its quote")
    for e in quotes:
        text = locate(arts, e["article"])
        if text is None:
            problems.append(f"{label}: {e['article']} not found in the corpus")
        elif norm_ws(e["quote"]) not in norm_ws(text):
            problems.append(f"{label}: quote for {e['article']} is not verbatim")
    return problems


def check_outcome_bound(sch: dict, arts: dict) -> list[str]:
    """A bound outcome: an amount in a whole unit, with the rounding of shares stated and quoted."""
    oc, problems = sch["outcome"], []
    label = f"{sch['id']}: outcome"
    if oc.get("unit") not in UNIT_FACTOR:
        problems.append(f"{label}: the unit of a bound outcome must be one of {sorted(UNIT_FACTOR)}")
    rnd = oc.get("rounding") or {}
    if not rnd.get("reading") or not rnd.get("evidence"):
        problems.append(f"{label}: a bound outcome needs its rounding (evidence and reading)")
    for e in rnd.get("evidence", []):
        text = locate(arts, e["article"])
        if text is None:
            problems.append(f"{label}: {e['article']} not found in the corpus")
        elif norm_ws(e["quote"]) not in norm_ws(text):
            problems.append(f"{label}: quote for {e['article']} is not verbatim")
    if sch.get("domain"):
        problems.append(f"{label}: no gap search on bound schedules yet (give no_domain_why)")
    return problems


def norms_index(act_dir: str, root: Path = ROOT) -> dict:
    out = {}
    for line in (root / "corpus" / act_dir / "norms.jsonl").read_text(encoding="utf8").splitlines():
        if line.strip():
            n = json.loads(line)
            out[n["id"]] = n
    return out


def findings_jurisdiction(sch: dict) -> str:
    """The jurisdiction as findings.json writes it: a canton's corpus code 'canton-unsko-sanski' is 'canton:' with the
    schedule's `canton_name` ('canton:Unsko-sanski', MH-525); the others are the same."""
    j = sch["jurisdiction"]
    return f"canton:{sch.get('canton_name', '')}" if j.startswith("canton-") else j


def lean_jurisdiction(sch: dict) -> str:
    j = sch["jurisdiction"]
    return f".canton {lean_str(sch.get('canton_name', ''))}" if j.startswith("canton-") else f".{j}"


def check_verbatim(sch: dict, arts: dict) -> list[str]:
    """MH-732: the schedule's quotes against the act's own letters, for an act or a schedule with Cyrillic text (whose
    other checks run on its Latin reading). `evidence` and `quote` must stand in the provision they cite, the words
    picked from them (labels, stances, features, outcomes) somewhere in the act. Provisions that do not exist are
    reported by the other checks."""
    problems = []
    act = norm_ws(" ".join(p for name, paras in arts.items() if name != TABLE_ROWS for p in paras))

    # an outcome only an a contrario rule gives is not printed in the act ('nije donesena')
    rules = [x for v in [sch] + sch.get("variants", []) for x in v.get("rules", [])]
    stated = {x["out"] for x in rules if isinstance(x.get("out"), str) and not contrario(x)}

    def words(w) -> None:
        for x in w if isinstance(w, list) else [w]:
            if isinstance(x, str) and norm_ws(x) not in act:
                problems.append(f"{sch['id']}: '{x}' is not verbatim in the act")

    def walk(node, cite: str) -> None:
        if isinstance(node, list):
            for x in node:
                walk(x, cite)
        if not isinstance(node, dict):
            return
        own = node.get("cite") or node.get("article") or node.get("ref") or cite
        if isinstance(own, str) and is_cyrillic(own):
            problems.append(f"{sch['id']}: citation {own} is not written in Latin letters")
        for key, v in node.items():
            if key in ("evidence", "quote") and isinstance(v, str):
                text = locate(arts, own)
                if text is not None and norm_ws(v) not in norm_ws(text):
                    problems.append(f"{sch['id']}: the quote of {own} is not verbatim in the act's own letters")
            elif key in ("words", "stance_words", "shared", "exact", "share_words", "header", "rows") \
                    or key == "label" and "ctor" in node and ("evidence" in node or node["ctor"] in stated):
                words(v)
            elif key in ("given", "members", "all_except"):
                for lit in v:
                    words(lit[2] if key == "given" else lit[1])
            else:
                walk(v, own)

    walk({k: v for k, v in sch.items() if k != "known"}, "")
    return problems


def validate(sch: dict, root: Path = ROOT) -> list[str]:
    """Every link between the schedule and the corpus, checked mechanically."""
    problems = []
    arts = articles(sch["act_dir"], root)
    problems += declare_table_rows(sch, arts)
    cyrillic = is_cyrillic(json.dumps([arts, sch], ensure_ascii=False))
    if cyrillic:
        problems += check_verbatim(sch, arts)
    meta = json.loads((root / "corpus" / sch["act_dir"] / "meta.json").read_text(encoding="utf8"))
    for key in ("act", "jurisdiction", "rank", "gazette"):
        want = meta["title"] if key == "act" else meta[key]
        if sch[key] != want:
            problems.append(f"{sch['id']}: {key} '{sch[key]}' differs from meta.json '{want}'")
    if sch["jurisdiction"].startswith("canton-"):
        name = sch.get("canton_name") or ""
        # MH-176: the directory name drops the diacritics ('Zeničko-dobojski' is canton-zenicko-dobojski)
        folded = name.lower().replace(" ", "-").translate(str.maketrans("čćšžđ", "ccszd"))
        if "canton-" + folded != sch["jurisdiction"]:
            problems.append(f"{sch['id']}: a canton's schedule needs canton_name matching {sch['jurisdiction']}")
    norms = norms_index(sch["act_dir"], root)
    if cyrillic:  # the patterns below are Latin
        sch, arts, norms = read_all(sch), read_all(arts), read_all(norms)
    evid = [e for m in sch["measures"] for e in measure_quotes(m)] + [o for o in sch.get("outside", [])]
    if sch.get("domain"):
        evid.append(sch["domain"]["evidence"])
    elif not sch.get("no_domain_why"):
        problems.append(f"{sch['id']}: no domain and no no_domain_why")
    for e in evid:
        text = locate(arts, e["article"])
        if text is None:
            problems.append(f"{sch['id']}: {e['article']} not found in the corpus")
        elif norm_ws(e["quote"]) not in norm_ws(text):
            problems.append(f"{sch['id']}: quote for {e['article']} is not verbatim")
    problems += check_features(sch, arts)
    if set_kind(sch):
        problems += check_outcome_set(sch, arts)
    if bound_kind(sch):
        problems += check_outcome_bound(sch, arts)
    fts = {ft["field"]: ft for ft in features(sch)}
    fields = [m["field"] for m in sch["measures"]]
    if len(set(fields)) != len(fields):
        problems.append(f"{sch['id']}: duplicate measure field")
    for m in sch["measures"]:  # MH-525: KM, fening, a counted unit (COUNTED_UNITS) or a date ('dan od 1.1.2000')
        if not known_unit(m.get("unit", "")):
            problems.append(f"{sch['id']}: measure {m['field']} has an unknown unit '{m.get('unit')}'")
    for k in sch.get("constraints", []):
        if k["left"] not in fields or k["right"] not in fields or k["op"] not in OPS:
            problems.append(f"{sch['id']}: constraint {k} names an undeclared measure or endpoint")
    if any(v["name"] in ("text", NOEXC) for v in sch.get("variants", [])):
        problems.append(f"{sch['id']}: variant names 'text' and '{NOEXC}' are reserved")
    for name, v, rules in variant_list(sch):
        unit = v.get("unit") if v else None
        units = {m["field"]: unit or m["unit"] for m in sch["measures"]}
        cites = [r["cite"] for r in rules]
        if len(set(cites)) != len(cites):
            problems.append(f"{sch['id']}/{name}: two rules with one citation")
        for r in rules:
            label = f"{sch['id']}/{name} {r['cite']}"
            if r.get("altered") and not (v and v["kind"] == "control"):
                problems.append(f"{label}: only a control may alter a rule")
            n = norms.get(r.get("norm", ""))
            if n is None:
                problems.append(f"{label}: norm {r.get('norm')} not in norms.jsonl")
            elif not (r["cite"].startswith(n["article"]) or n["article"].startswith(r["cite"] + " ")) or norm_ws(r["evidence"])[:40] not in norm_ws(n["quote"]) + " " + norm_ws(locate(arts, r["cite"]) or ""):
                problems.append(f"{label}: norm {r['norm']} is not this provision")
            if '"' in r["cite"] or "\\" in r["cite"]:
                problems.append(f"{label}: citation may not hold quotes or backslashes")
            elif stanced(sch) and {"permission": "permission", "obligation": "duty",
                                   "prohibition": "duty"}.get(n["modality"]) != r.get("stance"):
                problems.append(f"{label}: stance {r.get('stance')} differs from the norm's modality {n['modality']}")
            problems += check_rule(r, arts, units, sch["outcome"], label, fts, sch)
    for k in sch.get("known", []):
        if not all(c in cites_of(sch) for c in k["pair"]):
            problems.append(f"{sch['id']}: known pair {k['pair']} not among the rules")
    return problems


def cites_of(sch: dict) -> list[str]:
    return [r["cite"] for r in sch["rules"]]

# ---------------------------------------------------------------- Lean text


def lean_str(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def cond(when: list, fields: list[str], unit: str | dict) -> str:
    atoms = []
    for atom in when:
        op, measure, k, _ = atom_parts(atom)
        i = fields.index(measure)
        u = unit[measure] if isinstance(unit, dict) else unit
        atoms.append(f"(.atom (.cmp {i} .{op} {k} {lean_str(u)}))")
    if not atoms:
        return ".always"
    out = atoms[-1]
    for a in reversed(atoms[:-1]):
        out = f"(.and {a} {out})"
    return out


def out_lean(sch: dict, o) -> str:
    return str(o) if sch["outcome"]["kind"] == "amount" else f"Outcome.{o}"


def rule_out_lean(sch: dict, r: dict) -> str:
    """A rule's outcome in Lean: the value, or for a set outcome its stance with the members, or for a bound
    outcome its stance with the bound."""
    if bound_kind(sch):
        return f"(.{r['stance']}, {bound_lean(sch, rule_bound(r))})"
    if not set_kind(sch):
        return out_lean(sch, r["out"])
    return f"(.{r['stance']}, [{', '.join(out_lean(sch, c) for c in rule_members(sch, r))}])"


def out_type(sch: dict) -> str:
    oc = sch["outcome"]["kind"]
    return ("Nat" if oc == "amount" else "(Stance × List Outcome)" if oc == "set"
            else "(Stance × SBound)" if oc == "bound" else "Outcome")


def clash_lean(sch: dict) -> str:
    return "(PermOutcomes.oneOf Outcome).clashS" if set_kind(sch) else f"(Outcomes.exact {out_type(sch)}).clash"


def opens(sch: dict) -> list[str]:
    return ["open BihLaw.Threshold BihLaw.Discovery"] + (["open BihLaw.Search (Stance)"] if stanced(sch) else [])


def ident(cite: str) -> str:
    """A Lean identifier for a citation: 'čl. 108 st. 1 tač. f' -> 'c108_1_f'; a section 'čl. 9.6 st. 4' -> 'c9d6_4'."""
    m = CITE.match(cite)
    parts = [m.group(1)[4:].replace(".", "d")] + [g for g in m.groups()[1:3] if g] + ([f"s{m.group(4)}"] if m.group(4) else []) + \
        ([f"k{m.group(5)}"] if m.group(5) else []) + (["ac"] if m.group(6) else []) + \
        ([f"r{m.group(7)}"] if m.group(7) else [])
    tr = str.maketrans("čćšđž", "ccsdz")
    return "c" + "_".join(p.replace(" ", "").translate(tr) for p in parts)


NOEXC = "noexc"


def variant_list(sch: dict) -> list[tuple[str, dict | None, list]]:
    out = [("text", None, sch["rules"])] + [(v["name"], v, v["rules"]) for v in sch.get("variants", [])]
    if any(r.get("unless") or r.get("also") or r.get("limited_by") for r in sch["rules"]):
        doc = ("the provisions as written without the exceptions read from other provisions (`unless`): "
               "what each exception reading removes")
        if any(r.get("also") for r in sch["rules"]):
            doc = ("the provisions as written without the exceptions and widenings read from other provisions "
                   "(`unless`, `also`): what each of these readings removes")
        if any(r.get("limited_by") for r in sch["rules"]):
            doc = ("the provisions as written without the exceptions and limits read from other provisions "
                   "(`unless`, `limited_by`): what each of these readings removes")
        auto = {"name": NOEXC, "kind": "reading", "auto": True, "doc": doc}
        out.append((NOEXC, auto, [{k: v for k, v in r.items() if k not in ("unless", "also", "limited_by")}
                                  for r in sch["rules"]]))
    return out


def lean_val(ft: dict, v) -> str:
    return ("true" if v else "false") if ft["kind"] == "bool" else f".{v}"


def lit_test(sch: dict, lits: list) -> str:
    """A feature test in Lean: the conjunction of `f.field = value` (true for none)."""
    fts = {ft["field"]: ft for ft in features(sch)}
    if not lits:
        return "fun _ => true"
    return "fun f => " + " && ".join(f"decide (f.{l[0]} = {lean_val(fts[l[0]], l[1])})" for l in lits)


def assignment_lean(sch: dict, a: tuple) -> str:
    return "⟨" + ", ".join(lean_val(ft, v) for ft, v in zip(features(sch), a)) + "⟩"


def assignment_doc(sch: dict, a: tuple) -> str:
    return ", ".join(f"{ft['field']} = {v if ft['kind'] == 'enum' else str(v).lower()}" for ft, v in zip(features(sch), a)) or "no features"


def gident(cite: str) -> str:
    """The rule as the grid takes it (its exceptions applied): 'g' instead of 'c'."""
    return "g" + ident(cite)[1:]


def features_text(sch: dict) -> list[str]:
    lines = []
    for ft in features(sch):
        if ft["kind"] == "enum":
            lines += [f"/-- {ft['name']} ({ft['evidence']['article']}: \"{ft['evidence']['quote']}\"). -/",
                      f"inductive {ft['type']} where"]
            for v in ft["values"]:
                lines += [f"  /-- {v['label']} ({v['evidence']['article']}) -/", f"  | {v['ctor']}"]
            lines += ["  deriving DecidableEq, Repr", ""]
    lines += ["/-- The finite features the rules test (never measures). -/", "structure Features where"]
    for ft in features(sch):
        lines += [f"  /-- {ft['name']} ({ft['evidence']['article']}: \"{ft['evidence']['quote']}\") -/",
                  f"  {ft['field']} : {'Bool' if ft['kind'] == 'bool' else ft['type']}"]
    lines += ["  deriving DecidableEq, Repr", ""]
    asg = assignments(sch)
    for i, a in enumerate(asg):
        lines.append(f"/-- {assignment_doc(sch, a)} -/")
        lines.append(f"def a{i} : Features := {assignment_lean(sch, a)}")
    n = len(features(sch))
    if n == 0:
        proof = "by cases f; decide"
    else:
        xs = [f"x{i}" for i in range(n)]
        proof = f"by cases f with | mk {' '.join(xs)} => " + " <;> ".join(f"cases {x}" for x in xs) + " <;> decide"
    lines += ["", "/-- Every feature assignment, with the proof that the list holds them all. -/",
              "def assignments : BihLaw.Search.Enumeration Features :=",
              f"  ⟨[{', '.join(f'a{i}' for i in range(len(asg)))}], fun f => {proof}⟩", ""]
    return lines


def defs_text(sch: dict) -> str:
    """Definitions shared by the probe and the module: source, features, outcome type, measures, schedules."""
    fields = [m["field"] for m in sch["measures"]]
    oc = sch["outcome"]
    out_ty = out_type(sch)
    lines = [f"/-- The source of a provision of the {sch['act']} ({sch['gazette']}). -/",
             "def src (article : String) : Source :=",
             f"  {{ jurisdiction := {lean_jurisdiction(sch)}, rank := .{sch['rank']}, act := {lean_str(sch['act'])},",
             f"    gazette := {lean_str(sch['gazette'])}, article }}", ""]
    lines += features_text(sch)
    if oc["kind"] in ("enum", "set"):
        lines += [f"/-- {oc['doc']}. -/", "inductive Outcome where"]
        for v in oc["values"]:
            est = f" ({v['evidence']['article']}: \"{v['evidence']['quote']}\")" if oc["kind"] == "set" else ""
            lines.append(f"  /-- {v['label']}{est} -/")
            lines.append(f"  | {v['ctor']}")
        lines += ["  deriving DecidableEq, Repr", ""]
    for name, v, rules in variant_list(sch):
        unit = (v or {}).get("unit")
        units = {m["field"]: unit or m["unit"] for m in sch["measures"]}
        doc = "the provisions as written" if v is None else f"{v['kind']}: {v['doc']}"
        lines += [f"namespace {name.capitalize()}", "", f"/-! {doc[0].upper() + doc[1:]}. -/", ""]
        ms = ", ".join(f"{{ name := {lean_str(m['name'])}, unit := {lean_str(units[m['field']])} }}"
                       for m in sch["measures"])
        lines += [f"def measures : List Measure := [{ms}]", ""]
        for r in rules:
            note = f" ({r['altered']})" if r.get("altered") else ""
            alts = ", ".join(f"⟨{lit_test(sch, al['given'])}, {cond(al['when'], fields, units)}⟩" for al in alternatives(r))
            quotes = " | ".join(f"\"{al['evidence']}\"" for al in alternatives(r))
            stance = ""
            if bound_kind(sch):
                stance = f" A {r['stance']} (\"{r['stance_words']}\"): {bound_doc(sch, r['out'])} (\"{r['out']['words']}\")"
                if r.get("limited_by"):
                    lim = r["limited_by"]
                    stance += (f", limited by {lim['cite']} (\"{lim['words']}\": {lim['reading']}) to "
                               f"{bound_doc(sch, lim['out'])}")
                stance += "."
            if set_kind(sch):
                stance = f" A {r['stance']} (\"{r['stance_words']}\")"
                stance += "".join(f", widened by {w['cite']} (\"{w['words']}\": {w['reading']})" for w in r.get("also", []))
                stance += "."
            lines += [f"/-- {r['cite']}{note}, its own conditions: {quotes}{stance} -/",
                      f"def {ident(r['cite'])} : FRule Features {out_ty} :=",
                      f"  ⟨{lean_str(r['cite'])}, [{alts}], {rule_out_lean(sch, r)}⟩"]
            if r.get("unless"):
                exs = ", ".join(f"({lit_test(sch, [[e['field'], e['is']]])})" for e in r["unless"])
                why = "; ".join(f"{e['cite']}: \"{e['words']}\"" for e in r["unless"])
                lines += [f"/-- {r['cite']} as the grid takes it, minus its exceptions ({why}). -/",
                          f"def {gident(r['cite'])} : FRule Features {out_ty} := {ident(r['cite'])}.minus [{exs}]"]
            else:
                lines += [f"def {gident(r['cite'])} : FRule Features {out_ty} := {ident(r['cite'])}"]
        lines += ["", f"def rules : List (FRule Features {out_ty}) :=",
                  "  [" + ", ".join(gident(r["cite"]) for r in rules) + "]", ""]
        if not bound_kind(sch):
            lines += [f"def schedule : FSchedule Features {out_ty} :=",
                      f"  {{ measures := measures, rules := rules, clash := {clash_lean(sch)} }}", ""]
        if sch.get("domain"):
            lines += [f"/-- The domain a gap is searched in, for every feature assignment: {sch['domain']['doc']}. -/",
                      f"def domain : Condition := {cond(sch['domain']['when'], fields, units)}", ""]
        lines += [f"end {name.capitalize()}", ""]
    return "\n".join(lines)


def probe_text(sch: dict) -> str:
    ns = f"BihLaw.DiscoveryProbe.{sch['module']}"
    lines = ["import BihLaw.Discovery.Core", "", f"namespace {ns}", "",
             *opens(sch), "", defs_text(sch)]
    n = len(assignments(sch))
    for name, _, rules in variant_list(sch):
        V = name.capitalize()
        for i in range(n):
            a = f"a{i}"
            if bound_kind(sch):
                for x, y in pairs(rules):
                    lines.append(f'#eval IO.println ("ANSWER {name} pair {ident(x["cite"])} {ident(y["cite"])} {i} " ++ '
                                 f'gapsJson (checkGaps (probe {V}.measures []) (pairCond {V}.measures {V}.{gident(x["cite"])} '
                                 f'{V}.{gident(y["cite"])} {a})))')
            else:
                lines.append(f'#eval IO.println ("ANSWER {name} overlaps {i} " ++ overlapsJson (checkOverlaps ({V}.schedule.at {a})))')
            if sch.get("domain"):
                lines.append(f'#eval IO.println ("ANSWER {name} gaps {i} " ++ gapsJson (checkGaps ({V}.schedule.at {a}) {V}.domain))')
            for r in rules:
                g = gident(r["cite"])
                lines.append(f'#eval IO.println ("ANSWER {name} reach {ident(r["cite"])} {i} " ++ '
                             f'gapsJson (checkGaps (probe {V}.measures []) ({V}.{g}.cond {a})))')
            for x in rules:
                for y in rules:
                    if x is not y:
                        cx, cy = ident(x["cite"]), ident(y["cite"])
                        lines.append(f'#eval IO.println ("ANSWER {name} incl {cx} {cy} {i} " ++ '
                                     f'gapsJson (checkGaps (probe {V}.measures [{V}.{cy}.cond {a}]) ({V}.{cx}.cond {a})))')
    lines += ["", f"end {ns}", ""]
    return "\n".join(lines)


def pairs(rules: list) -> list[tuple[dict, dict]]:
    """Each unordered pair of rules once, in schedule order."""
    return [(x, y) for i, x in enumerate(rules) for y in rules[i + 1:]]


def overlaps_of_pairs(sch: dict, rules: list, pair_answers: dict, n: int) -> list[dict]:
    """The per-assignment overlap answers of a bound schedule, built from its pair probes (the format of
    `checkOverlaps`: each found pair in both orders, at its first point)."""
    out = []
    for i in range(n):
        res = [(x, y, pair_answers[f"{ident(x['cite'])} {ident(y['cite'])}"][i]) for x, y in pairs(rules)]
        bad = [r for _, _, r in res if r["result"] in ("unsupported", "tooLarge")]
        if bad:
            out.append(bad[0])
            continue
        es = []
        for x, y, r in res:
            if r["result"] == "found":
                es += [[r["points"][0], x["cite"], y["cite"]], [r["points"][0], y["cite"], x["cite"]]]
        out.append({"result": "found", "entries": es} if es else {"result": "none"})
    return out


def lake_env() -> dict:
    return dict(os.environ, PATH=str(Path.home() / ".elan/bin") + os.pathsep + os.environ.get("PATH", ""))


def run_lean(path: Path, timed: bool = False) -> tuple[str, dict]:
    cmd = ["lake", "env", "lean", str(path)]
    if timed:
        cmd = ["/usr/bin/time", "-f", "DISCOVERY %e %M"] + cmd
    t0 = time.monotonic()
    proc = subprocess.run(cmd, cwd=ROOT, env=lake_env(), capture_output=True, text=True)
    wall = time.monotonic() - t0
    if proc.returncode != 0:
        raise SystemExit(f"lean failed on {path}:\n{proc.stdout}\n{proc.stderr}")
    m = re.search(r"DISCOVERY ([\d.]+) (\d+)", proc.stderr)
    cost = {"wall_s": float(m.group(1)) if m else round(wall, 2),
            "peak_rss_mb": round(int(m.group(2)) / 1024) if m else None}
    return proc.stdout, cost


def lean_sources(start: str = "BihLaw/Discovery/Core.lean", root: Path = ROOT) -> list[Path]:
    """The Lean files a probe reads: `start` and every `BihLaw`/`Logic` module it imports, transitively."""
    seen: dict[str, Path] = {}
    todo = [root / start]
    while todo:
        p = todo.pop()
        if str(p) in seen or not p.exists():
            continue
        seen[str(p)] = p
        for m in re.findall(r"^import\s+((?:BihLaw|Logic)(?:\.\w+)+)", p.read_text(encoding="utf8"), re.M):
            rel = Path(*m.split(".")).with_suffix(".lean")
            todo.append(root / ("vendor/lexifina" if m.startswith("Logic") else "") / rel)
    return sorted(seen.values())


def input_key(sch: dict, root: Path = ROOT) -> str:
    """MH-508: what a schedule's answers depend on: its probe file, the Lean library it imports and the toolchain.
    Equal keys mean a fresh search would ask Lean the same questions of the same definitions (`--resume`)."""
    import hashlib
    h = hashlib.sha256(probe_text(sch).encode("utf8"))
    for p in [root / "lean-toolchain", *lean_sources(root=root)]:
        h.update(b"\0" + str(p.relative_to(root)).encode() + b"\0" + p.read_bytes())
    return h.hexdigest()


def select(schedules: list[dict], only: list[str] | None, acts: list[str] | None) -> list[dict]:
    """The schedules `--only` (ids) and `--act` (act dirs) name; all when neither is given."""
    if not only and not acts:
        return schedules
    ids = {s["id"] for s in schedules}
    unknown = sorted(set(only or []) - ids)
    if unknown:
        raise SystemExit(f"unknown schedule id(s): {', '.join(unknown)}")
    return [s for s in schedules if s["id"] in (only or []) or s["act_dir"] in (acts or [])]


def search(sch: dict, timed: bool = False) -> tuple[dict, dict]:
    """Ask Lean for every answer of the schedule (overlaps, gaps, reachability, inclusions)."""
    PROBE_DIR.mkdir(parents=True, exist_ok=True)
    path = PROBE_DIR / f"{sch['module']}Probe.lean"
    path.write_text(probe_text(sch), encoding="utf8")
    out, cost = run_lean(path, timed)
    n = len(assignments(sch))
    ans: dict = {}
    for line in out.splitlines():
        if not line.startswith("ANSWER "):
            continue
        parts = line.split(" ")
        variant, what = parts[1], parts[2]
        v = ans.setdefault(variant, {"overlaps": [None] * n, "reach": {}, "incl": {}})
        if what in ("overlaps", "gaps"):
            v.setdefault(what, [None] * n)[int(parts[3])] = json.loads(" ".join(parts[4:]))
        elif what == "reach":
            v["reach"].setdefault(parts[3], [None] * n)[int(parts[4])] = json.loads(" ".join(parts[5:]))
        elif what == "incl":
            v["incl"].setdefault(f"{parts[3]} {parts[4]}", [None] * n)[int(parts[5])] = json.loads(" ".join(parts[6:]))
        elif what == "pair":
            v.setdefault("pairs", {}).setdefault(f"{parts[3]} {parts[4]}", [None] * n)[int(parts[5])] = json.loads(" ".join(parts[6:]))
    if bound_kind(sch):
        for name, _, rules in variant_list(sch):
            ans[name]["overlaps"] = overlaps_of_pairs(sch, rules, ans[name].get("pairs", {}), n)
    return ans, cost

# ---------------------------------------------------------------- analysis


def lean_list_found(entries: list) -> str:
    return "[" + ",\n      ".join(f"([{', '.join(map(str, e[0]))}], {lean_str(e[1])}, {lean_str(e[2])})" for e in entries) + "]"


def lean_points(points: list) -> str:
    return "[" + ", ".join("[" + ", ".join(map(str, p)) + "]" for p in points) + "]"


def lean_gaps(g: dict) -> str:
    return ".none" if g["result"] == "none" else f".found {lean_points(g['points'])}"


def summary(results: list[dict]) -> str:
    """One answer for all assignments: no result if any assignment has none, else found if any found."""
    kinds = [r["result"] for r in results]
    for k in ("unsupported", "tooLarge"):
        if k in kinds:
            return k
    return "found" if "found" in kinds else "none"


def first_found(results: list[dict]) -> tuple[int, list] | None:
    """The first (assignment, point) of a list of per-assignment gap answers that found one."""
    return next(((i, r["points"][0]) for i, r in enumerate(results) if r["result"] == "found"), None)


def witness(sch: dict, i: int, point: list) -> dict:
    a = assignments(sch)[i]
    return {"assignment": i, "features": {ft["field"]: v for ft, v in zip(features(sch), a)}, "point": point}


def collisions(sch: dict, answers: dict, variant: str) -> list[dict]:
    """Raw collisions of a variant as unordered pairs, each with its first witness (feature assignment and
    grid point) and the verdict of the priority layer on the rules' own conditions (both rules of one act
    and rank: only specialis can settle; inclusion must hold for every assignment)."""
    a = answers[variant]
    rules = {r["cite"]: r for r in dict((n, rs) for n, _, rs in variant_list(sch))[variant]}
    seen, out = set(), []
    for i, ov in enumerate(a["overlaps"]):
        if ov["result"] != "found":
            continue
        for point, c1, c2 in ov["entries"]:
            key = tuple(sorted((c1, c2), key=list(rules).index))
            if key in seen:
                continue
            seen.add(key)
            x, y = key
            ix, iy = ident(x), ident(y)
            xy, yx = a["incl"][f"{ix} {iy}"], a["incl"][f"{iy} {ix}"]
            fxy, fyx = first_found(xy), first_found(yx)
            if fxy is None and fyx is not None:
                verdict, special = "settled", x
            elif fyx is None and fxy is not None:
                verdict, special = "settled", y
            elif fxy is not None and fyx is not None:
                verdict, special = "genuine", None
            else:
                verdict, special = "same_conditions", None
            c = {"pair": [x, y], "witness": witness(sch, i, point), "verdict": verdict, "more_specific": special,
                 "x_not_y": witness(sch, *fxy) if fxy else None, "y_not_x": witness(sch, *fyx) if fyx else None}
            c["constraints_broken"] = [f"{k}: {v}" for k in ("witness", "x_not_y", "y_not_x") if c[k]
                                       for v in broken_constraints(sch, c[k]["point"])]
            out.append(c)
    return out


CMP = {"lt": lambda a, b: a < b, "le": lambda a, b: a <= b, "gt": lambda a, b: a > b,
       "ge": lambda a, b: a >= b, "eq": lambda a, b: a == b}


def broken_constraints(sch: dict, point: list) -> list[str]:
    """The constraints between measures (`constraints`, which the grid cannot take) a point breaks."""
    fields = [m["field"] for m in sch["measures"]]
    val = dict(zip(fields, point))
    return [f"{k['left']} {k['op']} {k['right']}" for k in sch.get("constraints", [])
            if not CMP[k["op"]](val[k["left"]], val[k["right"]])]


def known_findings(root: Path = ROOT) -> list[dict]:
    return findings_store.load(root)


def by_act(findings: list[dict]) -> dict[tuple[str, str], list[tuple[dict, Counter, bool]]]:
    """(act, jurisdiction) -> the findings with a norm of that act, in order: each with how often it cites each
    provision of the act, and whether all its norms are of the act. Built once per run: most findings cite other acts."""
    out: dict[tuple[str, str], list[tuple[dict, Counter, bool]]] = {}
    for f in findings:
        cited: dict[tuple[str, str], Counter] = {}
        for n in f["norms"]:
            # MH-198: a finding cites a numbered sub-item of a lettered item as 'tač. b podtač. 1' (check_findings.py), a
            # schedule as 'tač. b 1'
            art = re.sub(r"(tač\. [a-zčćšđž]+) podtač\. ([0-9]+)$", r"\1 \2", n["article"])
            cited.setdefault((n["act"], n["jurisdiction"]), Counter())[art] += 1
        for act, arts in cited.items():
            out.setdefault(act, []).append((f, arts, len(cited) == 1))
    return out


def citing(sch: dict, pair: list[str], index: dict) -> list[tuple[dict, bool]]:
    """Findings citing both provisions of the pair in the schedule's act, each with whether all its norms are of
    that act. `index`: by_act(findings)."""
    # A finding cites a paragraph, not a sentence (MH-156): a sentence or clause of the pair (MH-216: or a table
    # row) is matched by its paragraph, and two sentences of one paragraph need that paragraph cited once for each.
    want = Counter(re.sub(r" (?:sentence|clause|row) [0-9]+", "", c) for c in pair)
    return [({"id": f["id"], "status": f["status"], "kind": f["kind"], "scope": f.get("scope")}, own)
            for f, arts, own in index.get((sch["act"], findings_jurisdiction(sch)), [])
            if all(arts[c] >= k for c, k in want.items())]


def duplicates(sch: dict, pair: list[str], index: dict) -> list[dict]:
    """Findings of the same act citing both provisions of the pair, and no provision of another act."""
    return [e for e, own in citing(sch, pair, index) if own]


def related(sch: dict, pair: list[str], index: dict) -> list[dict]:
    """Findings citing both provisions of the pair together with provisions of another act (a law against its
    bylaw, MH-394): not duplicates of an intra-act collision, but listed for the reader."""
    return [e for e, own in citing(sch, pair, index) if not own]


def analyse(schedules: list[dict], answers: dict, findings: list[dict]) -> tuple[dict, list]:
    res = {"issue": ISSUE, "schedules": []}
    cands = []
    index = by_act(findings)
    for sch in schedules:
        ans = answers[sch["id"]]
        if bound_kind(sch):
            n = len(assignments(sch))
            for name, _, rules in variant_list(sch):
                ans[name]["overlaps"] = overlaps_of_pairs(sch, rules, ans[name].get("pairs", {}), n)
        entry = {"id": sch["id"], "title": sch["title"], "module": f"BihLaw.Discovery.{sch['module']}",
                 "rules": len(sch["rules"]),
                 "features": [{"field": ft["field"], "kind": ft["kind"], "values": feature_values(ft),
                               "article": ft["evidence"]["article"]} for ft in features(sch)],
                 "assignments": len(assignments(sch)),
                 "exceptions": [{"rule": r["cite"], "exception": e["cite"], "when": {e["field"]: e["is"]},
                                 "reading": e["reading"]} for r in sch["rules"] for e in r.get("unless", [])],
                 **({"stances": {r["cite"]: r["stance"] for r in sch["rules"]},
                     "widenings": [{"rule": r["cite"], "by": w["cite"], "adds": out_set(sch, w["out"], w["words"], "")[0],
                                    "reading": w["reading"]} for r in sch["rules"] for w in r.get("also", [])]}
                    if set_kind(sch) else {}),
                 **({"stances": {r["cite"]: r["stance"] for r in sch["rules"]},
                     "bounds": {r["cite"]: bound_doc(sch, rule_bound(r)) for r in sch["rules"]},
                     "limits": [{"rule": r["cite"], "by": r["limited_by"]["cite"],
                                 "to": bound_doc(sch, r["limited_by"]["out"]), "reading": r["limited_by"]["reading"]}
                                for r in sch["rules"] if r.get("limited_by")]}
                    if bound_kind(sch) else {}),
                 "outside": [{"article": o["article"], "status": o["status"], "why": o["why"]}
                             for o in sch.get("outside", [])],
                 "variants": []}
        for name, v, rules in variant_list(sch):
            a = ans[name]
            unreachable = [r["cite"] for r in rules if summary(a["reach"][ident(r["cite"])]) == "none"]
            cols = collisions(sch, ans, name)
            for c in cols:
                c["duplicates"] = duplicates(sch, c["pair"], index) if v is None or v.get("auto") else []
                c["related"] = related(sch, c["pair"], index) if v is None or v.get("auto") else []
            gaps = a.get("gaps")
            ve = {"name": name, "kind": "text" if v is None else v["kind"],
                  "overlaps": summary(a["overlaps"]), "gaps": summary(gaps) if gaps else "not searched",
                  "gap_points": [witness(sch, i, p) for i, g in enumerate(gaps or []) if g["result"] == "found"
                                 for p in g["points"]],
                  "unreachable": unreachable, "collisions": cols}
            entry["variants"].append(ve)
            if v is None:
                for c in cols:
                    cands.append(candidate(sch, c))
        text = entry["variants"][0]
        text_pairs = {tuple(c["pair"]) for c in text["collisions"]}
        noexc = next((ve for ve in entry["variants"] if ve["name"] == NOEXC), None)
        entry["removed_by_exceptions"] = [{"pair": c["pair"], "witness": c["witness"], "verdict_without": c["verdict"]}
                                          for c in (noexc["collisions"] if noexc else [])
                                          if tuple(c["pair"]) not in text_pairs]
        known = []
        for k in sch.get("known", []):
            kv = next(ve for ve in entry["variants"] if ve["name"] == k.get("variant", "text"))
            hit = next((c for c in kv["collisions"] if set(c["pair"]) == set(k["pair"])), None)
            known.append({"finding": k["finding"], "role": k["role"], "found": hit is not None,
                          "verdict": hit["verdict"] if hit else None,
                          **({"variant": k["variant"]} if k.get("variant") else {})})
        entry["known"] = known
        res["schedules"].append(entry)
    return res, cands


def witness_doc(sch: dict, w: dict) -> str:
    vals = ", ".join(f"{m['name']} = {v} {m['unit']}" for m, v in zip(sch["measures"], w["point"]))
    feats = assignment_doc(sch, assignments(sch)[w["assignment"]]) if features(sch) else ""
    return f"{vals} ({feats})" if feats else vals


def candidate(sch: dict, c: dict) -> dict:
    rules = {r["cite"]: r for r in sch["rules"]}
    meta = json.loads((ROOT / "corpus" / sch["act_dir"] / "meta.json").read_text(encoding="utf8"))
    x, y = c["pair"]
    w = witness_doc(sch, c["witness"])
    norms = [{"jurisdiction": findings_jurisdiction(sch), "rank": sch["rank"], "act": sch["act"], "gazette": sch["gazette"],
              "article": cite, "url": meta["source_urls"][0], "quote": rules[cite]["evidence"]} for cite in (x, y)]
    dup = c["duplicates"]
    if c["constraints_broken"]:
        status_note = f"a witness breaks a constraint between measures ({'; '.join(c['constraints_broken'])}): review by hand"
    elif c["verdict"] == "settled":
        status_note = f"settled by lex specialis ({c['more_specific']} is strictly narrower): not a candidate"
    elif c["verdict"] == "genuine":
        status_note = "crossing conditions in one act: no priority rule settles it (GenuineConflictAt proved at the grid point)"
    else:
        status_note = "the two rules have the same conditions: review by hand"
    exc = [f"{r['cite']} unless {e['cite']} ({e['reading']})" for r in sch["rules"] for e in r.get("unless", [])]
    exc += [f"{r['cite']} widened by {w['cite']} ({w['reading']})" for r in sch["rules"] for w in r.get("also", [])]
    exc += [f"{r['cite']} limited by {r['limited_by']['cite']} ({r['limited_by']['reading']})" for r in sch["rules"]
            if r.get("limited_by")]
    perm = stanced(sch) and "permission" in (rules[x].get("stance"), rules[y].get("stance"))
    clash = ("one allows a conduct the other does not make lawful" if perm
             else "no conduct honours both" if stanced(sch) else "fix different outcomes")
    draft = {"title": f"{sch['title'].split(':')[0]}: {x} and {y} both apply at {w}",
             "kind": "competence" if sch["outcome"].get("type") == "Body" else "permission_conflict" if perm else "duty_conflict",
             "scope": "intra_act", "status": "candidate", "severity": "medium", "norms": norms,
             "explanation": (f"Found by the {ISSUE} threshold-grid search with finite features on {sch['id']}: at {w} "
                             f"both {x} and {y} apply and {clash}. Priority: {status_note}. Readings taken "
                             "as input: " + " ".join(sch.get("readings", []))
                             + (" Exceptions, widenings and limits read: " + "; ".join(exc) + "." if exc and stanced(sch)
                                else " Exceptions read: " + "; ".join(exc) + "." if exc else "")
                             + " Not modelled: "
                             + "; ".join(f"{o['article']} ({o['why']})" for o in sch.get("outside", [])) + "."),
             "found_in": ISSUE, "found_at": FOUND_AT}
    return {"schedule": sch["id"], "pair": c["pair"], "witness": c["witness"], "verdict": c["verdict"],
            "lean": {"module": f"BihLaw.Discovery.{sch['module']}",
                     "theorem": f"BihLaw.Discovery.{sch['module']}.{'genuine' if c['verdict'] == 'genuine' else 'settled'}_{ident(x)}_{ident(y)}"},
            "constraints_broken": c["constraints_broken"], "duplicate_of": dup,
            "new": not dup and c["verdict"] == "genuine" and not c["constraints_broken"], "finding_draft": draft}

# ---------------------------------------------------------------- module


def situation_text(sch: dict) -> list[str]:
    fields = [m["field"] for m in sch["measures"]]
    n = len(fields)
    S = sch["situation"]["name"]
    lines = [f"/-- {sch['situation']['doc']} -/", f"structure {S} where"]
    for ft in features(sch):
        lines.append(f"  /-- {ft['name']} -/")
        lines.append(f"  {ft['field']} : {'Bool' if ft['kind'] == 'bool' else ft['type']}")
    for m in sch["measures"]:
        lines.append(f"  /-- {m['name']}, in {m['unit']} -/")
        lines.append(f"  {m['field']} : Nat")
    lines += ["  deriving DecidableEq, Repr", ""]
    read = " else ".join(f"if i = {i} then s.{f}" for i, f in enumerate(fields[:-1]))
    read = (read + f" else s.{fields[-1]}") if n > 1 else f"s.{fields[0]}" if n == 1 else "0"
    if n == 0:  # MH-155: a schedule of features only; the grid has the one empty point
        proof = ["    simp [Text.measures] at hi"]
    elif n == 1:
        proof = ["    have : i = 0 := by simp [Text.measures] at hi; omega", "    subst this; rfl"]
    else:
        alts = " ∨ ".join(f"i = {i}" for i in range(n))
        pats = " | ".join("rfl" for _ in range(n))
        proof = [f"    have : {alts} := by simp [Text.measures] at hi; omega", f"    rcases this with {pats} <;> rfl"]
    defaults = [lean_val(ft, feature_values(ft)[0]) for ft in features(sch)]
    lines += [f"/-- The measures of a `{S}`, as the grid reads them (the measures of `Text`; `build` gives the",
              "features their first value). -/",
              f"def reading : Reading {S} where", "  measures := Text.measures",
              f"  read s {'i' if n > 1 else '_'} := {read}",
              f"  build x := ⟨{', '.join(defaults + [f'x {i}' for i in range(n)])}⟩",
              "  read_build x i hi := by"] + proof + [""]
    lines += [f"/-- The features of a `{S}`. -/",
              f"def feat (s : {S}) : Features := ⟨{', '.join('s.' + ft['field'] for ft in features(sch))}⟩", ""]
    return lines


def situation_lean(sch: dict, w: dict) -> str:
    a = assignments(sch)[w["assignment"]]
    return "⟨" + ", ".join([lean_val(ft, v) for ft, v in zip(features(sch), a)] + [str(v) for v in w["point"]]) + "⟩"


def module_text(sch: dict, ans: dict, results_entry: dict) -> str:
    mod = sch["module"]
    oc = sch["outcome"]
    out_ty = out_type(sch)
    norm_c = "Outcome" if set_kind(sch) else "Nat" if bound_kind(sch) else out_ty
    S = sch["situation"]["name"]
    hdr = [f"import BihLaw.Discovery.Core", "", "/-!", f"# BihLaw.Discovery.{mod}", "",
           f"**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/{sch['id']}.json` (MH-355,",
           "MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved",
           "by `decide`, so `lake build` fails if the stored answer is wrong.", "",
           f"{sch['title']}.", "",
           f"* act: {sch['act']}, {sch['gazette']}; jurisdiction `{sch['jurisdiction']}`, rank `{sch['rank']}`;",
           f"  version: {sch['version']}.",
           f"* situation: {sch['situation']['doc']}",
           "* measures: " + "; ".join(f"{m['name']} ({m['unit']}; {m['evidence']['article']}: \"{m['evidence']['quote']}\")"
                                      for m in sch["measures"]) + "."]
    for ft in features(sch):
        vals = "yes/no" if ft["kind"] == "bool" else ", ".join(f"`{v['ctor']}` ({v['label']})" for v in ft["values"])
        hdr.append(f"* feature `{ft['field']}` ({vals}): {ft['name']} ({ft['evidence']['article']}: \"{ft['evidence']['quote']}\").")
    if set_kind(sch):
        hdr.append(f"* outcomes (MH-383): sets of {oc['doc']}, lawful by membership (`PermOutcomes.oneOf`); each rule is a "
                   "duty or a permission, and the clash is by stance (two duties: no common member; a permission and a "
                   f"duty: a member the duty does not list; two permissions: never). The values: {oc['universe']['reading']}")
    if bound_kind(sch):
        hdr.append(f"* outcomes (MH-387): {oc['doc']}, in whole {oc['unit']}; each rule is a duty or a permission with an "
                   "upper bound that is none, a constant or a share of a measure (`SBound`), and the clash is by stance "
                   "(two duties: no amount within both bounds; a permission and a duty: an amount the permission allows "
                   "above the duty's bound; two permissions: never). Each pair of rules is searched with one probe "
                   "(`pairCond`): both conditions and the clash as a threshold condition (`clashSC`), whose derived "
                   "thresholds join the grid, so `none` holds for every value. Rounding: "
                   f"{oc['rounding']['reading']}")
    if features(sch):
        hdr.append(f"* the search runs once per feature assignment ({len(assignments(sch))}, `assignments`), each a threshold grid.")
    if sch.get("domain"):
        hdr.append(f"* gap domain: {sch['domain']['doc']} ({sch['domain']['evidence']['article']}: \"{sch['domain']['evidence']['quote']}\").")
    else:
        hdr.append(f"* no gap search: {sch['no_domain_why']}.")
    for r in sch["rules"]:
        for e in r.get("unless", []):
            hdr.append(f"* exception read: {r['cite']} does not apply where {e['field']} = {str(e['is']).lower() if isinstance(e['is'], bool) else e['is']} "
                       f"({e['cite']}: \"{e['words']}\"): {e['reading']}")
        for w in r.get("also", []):
            hdr.append(f"* widening read: {r['cite']} is read with {w['cite']} (\"{w['words']}\"): {w['reading']}")
        if r.get("limited_by"):
            lim = r["limited_by"]
            hdr.append(f"* limit read: {r['cite']} is read with {lim['cite']} (\"{lim['words']}\"): {lim['reading']}")
    for r in sch.get("readings", []):
        hdr.append(f"* reading: {r}")
    for k in sch.get("constraints", []):
        hdr.append(f"* constraint the grid does not take (checked on every witness by `run.py`): "
                   f"{k['left']} {k['op']} {k['right']}: {k['why']}.")
    for o in sch.get("outside", []):
        hdr.append(f"* not modelled ({o['status']}): {o['article']}, \"{o['quote']}\": {o['why']}.")
    hdr += ["", "A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding",
            "says what the articles say, and certification still needs the independent cross-check.", "-/", "",
            f"namespace BihLaw.Discovery.{mod}", "", *opens(sch), ""]
    body = [defs_text(sch), "/-! ## Answers -/", ""]
    lim = "(limit := defaultLimit)"
    for name, v, rules in variant_list(sch):
        V = name.capitalize()
        a = ans[name]
        if bound_kind(sch):
            body += bound_answers(sch, name, rules, a, lim)
        for i, ov in enumerate([] if bound_kind(sch) else a["overlaps"]):
            if ov["result"] == "none":
                body += [f"/-- {V}, a{i}: no two rules give different outcomes for any value. -/",
                         f"theorem {name}_overlaps_{i} : checkOverlaps ({V}.schedule.at a{i}) = .none := by decide", ""]
            elif ov["result"] == "found":
                body += [f"/-- {V}, a{i}: raw collisions (grid point, the two rules, each pair in both orders). -/",
                         f"theorem {name}_overlaps_{i} : checkOverlaps ({V}.schedule.at a{i}) =",
                         f"    .found {lean_list_found(ov['entries'])} := by decide", ""]
            else:
                body += [f"-- {V}, a{i}: overlap check answered {ov['result']} (no result)", ""]
        if summary(a["overlaps"]) == "none" and not bound_kind(sch):
            body += [f"/-- {V}: no overlap for any feature assignment and any value. -/",
                     f"theorem {name}_consistent : {V}.schedule.Consistent :=",
                     f"  FSchedule.consistent_of_none {lim} assignments (by decide)", ""]
        if sch.get("domain"):
            for i, g in enumerate(a["gaps"]):
                if g["result"] == "none":
                    body += [f"/-- {V}, a{i}: every value of the domain has an outcome. -/",
                             f"theorem {name}_gaps_{i} : checkGaps ({V}.schedule.at a{i}) {V}.domain = .none := by decide", ""]
                elif g["result"] == "found":
                    body += [f"/-- {V}, a{i}: values of the domain with no outcome. -/",
                             f"theorem {name}_gaps_{i} : checkGaps ({V}.schedule.at a{i}) {V}.domain = {lean_gaps(g)} := by decide", ""]
            if summary(a["gaps"]) == "none":
                body += [f"/-- {V}: no gap on the domain for any feature assignment. -/",
                         f"theorem {name}_complete : {V}.schedule.Complete {V}.domain :=",
                         f"  FSchedule.complete_of_none {lim} assignments (by decide)", ""]
        for r in rules:
            c, g = ident(r["cite"]), gident(r["cite"])
            reach = a["reach"][c]
            hit = first_found(reach)
            if summary(reach) == "none":
                body += [f"/-- {V}: {r['cite']} (exceptions applied) applies to no assignment and value. -/",
                         f"theorem {name}_unreachable_{c} : ∀ f x, ¬ {V}.{g}.Holds f x :=",
                         f"  unreachable_of_none' (ms := {V}.measures) {lim} assignments (by decide)", ""]
            elif hit is not None:
                i, pt = hit
                body += [f"theorem {name}_reach_{c} : {V}.{g}.Holds a{i} (Logic.vecFun {lean_points([pt])[1:-1]}) :=",
                         f"  reachable_of_found' (show checkGaps (probe {V}.measures []) ({V}.{g}.cond a{i}) = {lean_gaps(reach[i])} by decide)",
                         "    (List.Mem.head _)", ""]
    cols = results_entry["variants"][0]["collisions"]
    apart = results_entry["removed_by_exceptions"]
    if cols or apart:
        body += ["/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/", ""]
        body += situation_text(sch)
        oarg = "(PermOutcomes.oneOf Outcome) " if set_kind(sch) else "" if bound_kind(sch) else f"(Outcomes.exact {out_ty}) "
        fm = "fm" if set_kind(sch) else "fs" if bound_kind(sch) else "f"
        done = set()
        for c in cols + apart:
            for cite in c["pair"]:
                if cite in done:
                    continue
                done.add(cite)
                r = next(r for r in sch["rules"] if r["cite"] == cite)
                exs = ", ".join(f"(src {lean_str(e['cite'])}, {lit_test(sch, [[e['field'], e['is']]])})" for e in r.get("unless", []))
                note = ("with its exceptions " + ", ".join(e["cite"] for e in r["unless"])) if r.get("unless") else "with no exception written elsewhere"
                if r.get("also"):
                    note += ", widened by " + ", ".join(w["cite"] for w in r["also"]) + " (its lawful set includes what they allow)"
                if r.get("limited_by"):
                    note += f", limited by {r['limited_by']['cite']} (it allows {bound_doc(sch, r['limited_by']['out'])})"
                kind = r.get("stance", "duty")
                body += [f"/-- {cite}, a {kind} {note}. -/",
                         f"abbrev n_{ident(cite)} : Norm {S} {norm_c} :=",
                         f"  {fm}norm {oarg}reading feat (src {lean_str(cite)}) Text.{ident(cite)} [{exs}]", ""]
        for c in cols:
            x, y = c["pair"]
            ix, iy = ident(x), ident(y)
            w = situation_lean(sch, c["witness"])
            body += [f"theorem collide_{ix}_{iy} : Collide n_{ix} n_{iy} {w} :=",
                     f"  ({fm}collide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩", ""]
            if c["verdict"] == "genuine":
                p, q = situation_lean(sch, c["x_not_y"]), situation_lean(sch, c["y_not_x"])
                body += [f"/-- Crossing conditions of one act (a situation under {x} only, one under {y} only): no",
                         "priority rule settles the collision. -/",
                         f"theorem genuine_{ix}_{iy} : GenuineConflictAt n_{ix} n_{iy} {w} :=",
                         f"  ⟨collide_{ix}_{iy}, unsettled_within_act_of_incomparable rfl",
                         f"    (not_{fm}moreSpecific {p} (by decide) (by decide))",
                         f"    (not_{fm}moreSpecific {q} (by decide) (by decide))",
                         "    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩", ""]
            elif c["verdict"] == "settled":
                sp = c["more_specific"]
                gen = y if sp == x else x
                isp, ige = ident(sp), ident(gen)
                t = situation_lean(sch, c["y_not_x"] if sp == x else c["x_not_y"])
                body += [f"/-- {sp} is strictly narrower than {gen} for every feature assignment (one act and rank):",
                         "settled by *lex specialis*. -/",
                         f"theorem settled_{ix}_{iy} : Settled n_{isp} n_{ige} :=",
                         "  settled_specialis_within_act rfl rfl rfl",
                         f"    ({fm}moreSpecific (implies_of_none' (ms := Text.measures) {lim} assignments (by decide))",
                         f"      {t} (by decide) (by decide))",
                         "    (fun _ h => h) (fun _ h => h) (fun _ h => h)", "",
                         f"theorem not_genuine_{ix}_{iy} : ¬ GenuineConflict n_{ix} n_{iy} :=",
                         f"  BihLaw.Search.not_genuineConflict_of_settled ({'.inl' if sp == x else '.inr'} settled_{ix}_{iy})", ""]
        for c in apart:
            x, y = c["pair"]
            ix, iy = ident(x), ident(y)
            what = ("the exceptions and widenings" if any(r.get("also") for r in sch["rules"])
                    else "the exceptions and limits" if any(r.get("limited_by") for r in sch["rules"]) else "the exceptions")
            body += [f"/-- Without {what} {x} and {y} collide ({NOEXC}, {c['verdict_without']}); with them they",
                     "never do, for any feature assignment and value. -/",
                     f"theorem apart_{ix}_{iy} : ∀ s, ¬ Collide n_{ix} n_{iy} s :=",
                     f"  {'fm' if set_kind(sch) else 'fs' if bound_kind(sch) else ''}apart_of_none {lim} assignments (by decide)", ""]
    return "\n".join(hdr + body + [f"end BihLaw.Discovery.{mod}", ""])


def bound_answers(sch: dict, name: str, rules: list, a: dict, lim: str) -> list[str]:
    """The pair probes of a bound schedule as theorems, and consistency when every probe answers none."""
    V = name.capitalize()
    body = []
    for i in range(len(assignments(sch))):
        for x, y in pairs(rules):
            cx, cy = ident(x["cite"]), ident(y["cite"])
            r = a["pairs"][f"{cx} {cy}"][i]
            lhs = f"checkGaps (probe {V}.measures []) (pairCond {V}.measures {V}.{gident(x['cite'])} {V}.{gident(y['cite'])} a{i})"
            if r["result"] == "none":
                body += [f"/-- {V}, a{i}: {x['cite']} and {y['cite']} never clash where both apply, for any value. -/",
                         f"theorem {name}_pair_{cx}_{cy}_{i} : {lhs} = .none := by decide", ""]
            elif r["result"] == "found":
                body += [f"/-- {V}, a{i}: {x['cite']} and {y['cite']} both apply and clash at these grid points. -/",
                         f"theorem {name}_pair_{cx}_{cy}_{i} : {lhs} =", f"    {lean_gaps(r)} := by decide", ""]
            else:
                body += [f"-- {V}, a{i}: the probe of {x['cite']} and {y['cite']} answered {r['result']} (no result)", ""]
    if summary(a["overlaps"]) == "none":
        body += [f"/-- {V}: no two rules clash for any feature assignment and any value. -/",
                 f"theorem {name}_consistent : SConsistent {V}.rules :=",
                 f"  sconsistent_of_none (ms := {V}.measures) {lim} assignments (by decide)", ""]
    return body


def aggregator(schedules: list[dict]) -> str:
    lines = ["import BihLaw.Discovery.Core", "import BihLaw.Discovery.FeatureDemo",
             "import BihLaw.Discovery.PermissionDemo", "import BihLaw.Discovery.ShareDemo"]
    lines += [f"import BihLaw.Discovery.{s['module']}" for s in schedules]
    lines += ["", "/-!", "# BihLaw.Discovery", "",
              "MH-355, MH-374, MH-383, MH-387, MH-394 (Lexifina 9, 9b–9e): deterministic discovery on structured fee and",
              "threshold schedules, with finite yes/no and category features, set-valued outcomes and permissions, and",
              "bounds that are a share of a measure. The schedule modules are generated by `scripts/discovery/run.py`;",
              "`FeatureDemo`, `PermissionDemo` and `ShareDemo` are the hand-written fictional controls. The pilot and its",
              "review are in `documentation/discovery/mh-355.md`, `mh-374.md`, `mh-383.md`, `mh-387.md` and `mh-394.md`.",
              "Nothing here is a finding or changes one.", "-/", ""]
    return "\n".join(lines)

# ---------------------------------------------------------------- main


def dump(obj) -> str:
    return json.dumps(obj, ensure_ascii=False, indent=2) + "\n"


def outputs(schedules: list[dict], answers: dict) -> dict[Path, str]:
    res, cands = analyse(schedules, answers, known_findings())
    files = {RESULTS: dump(res), CANDIDATES: dump({"issue": ISSUE, "candidates": cands}),
             LEAN_DIR.parent / "Discovery.lean": aggregator(schedules)}
    for sch, entry in zip(schedules, res["schedules"]):
        files[LEAN_DIR / f"{sch['module']}.lean"] = module_text(sch, answers[sch["id"]], entry)
    return files


def orphans(files: dict[Path, str]) -> list[Path]:
    """Modules this script generated whose schedule is gone or names another module (MH-953). A hand-written module
    (Core, the demos) lacks the generated modules' opening line and is never listed."""
    mark = "**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/"
    return sorted(p for p in LEAN_DIR.glob("*.lean") if p not in files and mark in p.read_text(encoding="utf8"))


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--search", action="store_true", help="ask Lean for the answers again (needs lake build BihLaw.Discovery.Core)")
    ap.add_argument("--time", action="store_true", help="with --search: measure the probes and the modules")
    ap.add_argument("--check", action="store_true", help="fail if a generated file differs from the stored one")
    ap.add_argument("--only", nargs="+", metavar="ID", help="with --search: search only these schedules (MH-508)")
    ap.add_argument("--act", nargs="+", metavar="ACT_DIR", help="with --search: search only the schedules of these acts")
    ap.add_argument("--resume", action="store_true",
                    help="with --search: skip a schedule whose stored answers have the same input key (MH-508)")
    args = ap.parse_args(argv)

    schedules = load_schedules()
    problems = [p for s in schedules for p in validate(s)]
    if problems:
        print("\n".join(problems))
        return 1
    answers = json.loads(ANSWERS.read_text(encoding="utf8")) if ANSWERS.exists() else {}
    costs = {}
    if args.search:
        keys = json.loads(INPUTS.read_text(encoding="utf8")) if INPUTS.exists() else {}
        searched, skipped = [], []
        for s in select(schedules, args.only, args.act):
            key = input_key(s)
            if args.resume and keys.get(s["id"]) == key and s["id"] in answers:
                skipped.append(s["id"])
                continue
            answers[s["id"]], costs[s["id"]] = search(s, args.time)
            keys[s["id"]] = key
            searched.append(s["id"])
        ANSWERS.write_text(dump(answers), encoding="utf8")
        INPUTS.write_text(dump(dict(sorted(keys.items()))), encoding="utf8")
        print(f"searched: {', '.join(searched) or 'none'}" + (f"; unchanged, skipped: {', '.join(skipped)}" if skipped else ""))
    missing = [s["id"] for s in schedules if s["id"] not in answers]
    if missing:
        print(f"no stored answers for {', '.join(missing)}: run with --search")
        return 1
    files = outputs(schedules, answers)
    if args.check:
        stale = [str(p.relative_to(ROOT)) for p, t in files.items() if not p.exists() or p.read_text(encoding="utf8") != t]
        stale += [f"{p.relative_to(ROOT)} (its schedule is gone)" for p in orphans(files)]
        if stale:
            print("stale generated files (run scripts/discovery/run.py):\n  " + "\n  ".join(stale))
            return 1
    else:
        for p in orphans(files):
            p.unlink()
        for p, t in files.items():
            p.parent.mkdir(parents=True, exist_ok=True)
            if not p.exists() or p.read_text(encoding="utf8") != t:
                p.write_text(t, encoding="utf8")
    if args.time:
        timing = {"search": costs, "modules": {}}
        for s in schedules:
            _, timing["modules"][s["module"]] = run_lean(LEAN_DIR / f"{s['module']}.lean", True)
        COST.write_text(dump(timing), encoding="utf8")
    if args.check:
        print("discovery: evidence valid, generated files current")
        return 0
    res = json.loads(files[RESULTS])
    for e in res["schedules"]:
        for v in e["variants"]:
            print(f"{e['id']}/{v['name']} ({v['kind']}): overlaps {v['overlaps']}, gaps {v['gaps']}"
                  + (f" {v['gap_points']}" if v["gap_points"] else "")
                  + (f", unreachable {v['unreachable']}" if v["unreachable"] else "")
                  + "".join(f"\n    collision {c['pair']} at {c['witness']}: {c['verdict']}"
                            + (f", duplicate of {[d['id'] + ' (' + d['status'] + ')' for d in c['duplicates']]}" if c["duplicates"] else "")
                            + (f", related {[d['id'] + ' (' + str(d['scope']) + ')' for d in c['related']]}" if c["related"] else "")
                            for c in v["collisions"]))
        for k in e["known"]:
            print(f"  known {k['finding']} ({k['role']}): {'found, ' + k['verdict'] if k['found'] else 'MISSED'}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
