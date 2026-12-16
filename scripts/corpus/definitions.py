#!/usr/bin/env python3
"""Scope-aware definition dependency graph and circularity triage (MH-349, pilot). Read-only.

  definitions.py [--domain procurement|labour|indirect-tax] [ACT_DIR ...]   Markdown report on stdout
  definitions.py --json [...]                            the same as JSON

Adapted from Lexifina's `tools/defs.py` (pinned commit in docs/lexifina.md): there, two "means" definitions of one
term with nested scopes are a candidate. Here every definition of the domain's acts is read with its scope, a graph
of which definition uses which is built, its strongly connected components (circles) are found, and each circle and
each pair of definitions of one term is sorted for a reader. Nothing here is a finding; nothing is certified.

**Definitions read** (on the text with Cyrillic transliterated to Latin; quotes are the printed line):

- glossary items under a lead-in ("Pojedini pojmovi koji se koriste u ovom zakonu imaju sljedeća značenja:",
  "U smislu ovog zakona:"): "a) TERM je|su|znači|označava|podrazumijeva|odnosi se na|predstavlja|obuhvata BODY",
  '"TERM" - BODY', a numbered sub-item "1) TERM koji|kojem … BODY" (one-word term: a relative definition, as ZJN
  čl. 2 st. 1 tač. c defines ponuđač, kandidat, dobavljač), "1) ADJ - BODY" under "TERM može biti:" (term
  "ADJ TERM"). A glossary item whose body ends in ":" takes its sub-items into its body.
- standalone: "TERM, u smislu ovog X, je|su|znači|smatra se …" (either order), "Pod TERM se podrazumijeva …", and a
  sentence-initial "TERM znači|podrazumijeva|odnosi se na|obuhvata …"; an article whose heading is "(TERM)" and
  whose text opens "TERM je …" defines TERM by the whole article (verb `heading`).
- an article headed "Definicije", "Pojmovi", "Izrazi", "Tumačenje" or "Značenje …" is a glossary from its first line,
  with no lead-in ('"Poreski obveznik" ima značenje dato članom 12.', "Poreski obveznik je svako lice …", ZPDV čl. 12
  and 71); 'pojam "TERM" znači|odnosi se na …' with or before a scope phrase; "jeste" and "ima značenje" are
  defining verbs (MH-370).
- aliases "(u daljnjem tekstu: X)" are listed (verb `alias`) and are not graph nodes.

**Key** of a definition: legal order (jurisdiction), act, article (with paragraph and item), scope, version (the
gazette numbers of the text read, meta.json). Scope: `act` ("u ovom zakonu", "u smislu ovog pravilnika", a glossary
lead-in), `article` ("u smislu ovog člana"), `paragraph` ("ovog stava"), `item` ("ove tačke"). A standalone
definition with no scope phrase is `act`, marked `scope_inferred`.

**Terms** are compared by a cautious key: Cyrillic transliterated, lower case, quotes, labels and parentheticals
dropped, whitespace collapsed. Nothing else is folded (uslov/uvjet, ekavian/ijekavian forms stay apart); a
`variant` key with "ije" read as "e" only flags coincidences in the report.

**Uses** of a term in a body: each word of the term matched with its own case ending replaced by any case ending
(`ugovorni organ` matches "ugovornih organa"); at each position the longest term wins. A use is resolved:

1. `explicit`: the term is followed by "iz člana N", "iz čl. N. i M.", "definiran u tač. a) … ovog stava" and the
   cited article defines it (an article of this act, or of the parent law when "Zakona" follows in a bylaw);
2. `name`: otherwise, to every definition of that key visible from the citing one: the act's `act`-scope
   definitions, `article`/`paragraph`/`item` definitions of the same provision, and, for a bylaw, the `act`-scope
   definitions of the laws of the same legal order whose title it cites. Never another legal order. A use with two
   or more targets is `ambiguous`.

Article references that resolve to no definition are listed per definition (`refs`): `resolved` (the article
exists), `missing` (it does not), `external` (an act by title, in the corpus or not, or "posebnim zakonom").

**Position** of a use: `negated` ("nije", "osim", "izuzev", "ne obuhvata", "ne smatra", "isključ…" earlier in its
clause), `genus` (the first words of the body, or the head of a body sub-item), else `mention` (a related thing).
A self-use is counted only in the body's first sentence or when explicit: the sentences after it are further
provisions about the term, not its definition.

**Circles** (Tarjan's strongly connected components; simple cycles up to length 4 listed). Triage classes, after
Lexifina's `Logic/Schemes/Definitions.lean`; each is a question for a reader, not a result:

- `no_meaning?`: a cycle with an odd number of negated uses (Lexifina `excludingRestriction`, `selfDenial`:
  `Paradox`, no meaning satisfies the definitions for a thing with both properties);
- `multiple_meanings?`: an even, non-zero number of negated uses (`exclusion`), or only `genus` uses (`restriction`,
  `self`): `Circular`, more than one meaning satisfies them;
- `harmless_recursion?`: only `mention` uses, between two or more terms: the circle runs through things of another
  kind (an authority, the procedure it conducts); the natural reading fixes one meaning;
- `needs_interpretation`: anything else (`genus` with `mention`, a self-use by mention, an `ambiguous` use).

**Same-term pairs** within one legal order: `same_scope` (one act, both `act` scope, bodies differ: a candidate),
`narrower_special` (one act, one scope inside the other: a control, never compared), `bylaw_own_scope` (a bylaw
redefining a term of its parent law for itself: a control), `other_act` (two acts' own scopes: a control). Across
legal orders, same keys are listed as `other_legal_order` controls only.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CORPUS = ROOT / "corpus"

DOMAINS = {
    # public procurement and concessions (MH-110, MH-111, MH-305–MH-309); one regex on the act directory's name
    "procurement": r"nabav|koncesi|ugovorn|e-aukcij|tendersk|garancije-za|ponuda|direktnog-sporazuma",
    # the four Zakon o radu and their bylaws (MH-48, MH-68, MH-256; MH-370)
    "labour": r"zakon-o-radu|radni-odnos|mladji-radnik|radnoj-knjizici|kolektivnih-ugovora|ugovora-o-radu|"
              r"obracuna-plate|sindikalnih-organizacija|prisustvu-radnika|internom-premjestaju|porodiljsko-odsustvo",
    # state indirect taxation: VAT, excise, the ITA system and procedure laws and their bylaws (MH-370)
    "indirect-tax": r"indirekt|akciz|dodatu-vrijednost",
}
DOMAIN_TITLES = {"procurement": "public procurement and concessions", "labour": "labour (Zakon o radu and bylaws)",
                 "indirect-tax": "indirect taxation"}

CYR = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
               ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p",
                "r", "s", "t", "ć", "u", "f", "h", "c", "č", "dž", "š",
                "A", "B", "V", "G", "D", "Đ", "E", "Ž", "Z", "I", "J", "K", "L", "Lj", "M", "N", "Nj", "O", "P",
                "R", "S", "T", "Ć", "U", "F", "H", "C", "Č", "Dž", "Š"]))


def latin(text: str) -> str:
    return "".join(CYR.get(c, c) for c in text)


def term_key(term: str) -> str:
    t = latin(term).lower()
    t = re.sub(r"\([^)]*\)", " ", t)
    t = re.sub(r"[\"“”„'’«»]", " ", t)
    t = re.sub(r"\s+", " ", t).strip(" ,.;:-–")
    return t


def variant_key(key: str) -> str:
    return key.replace("ije", "e")


# ---------------------------------------------------------------- parsing

VERBS = r"ima značenje|imaju značenje|jeste|je|su|znači|znace|označava|označavaju|podrazumijeva|podrazumijevaju|podrazumeva|podrazumevaju|" \
        r"odnosi se na|odnose se na|predstavlja|predstavljaju|obuhvata|obuhvataju"
SCOPE_PHRASE = r"u smislu ov(?:og|e|ih)\s+(?P<sw>zakona|pravilnika|uputstva|odluke|uredbe|člana|stava|tačke|poglavlja|dijela|glave)"
SCOPE_OF = {"zakona": "act", "pravilnika": "act", "uputstva": "act", "odluke": "act", "uredbe": "act",
            "člana": "article", "stava": "paragraph", "tačke": "item", "poglavlja": "act", "dijela": "act", "glave": "act"}
LEAD = re.compile(r"(?:pojmovi|izrazi|pojam|izraz)[^:]{0,120}(?:ima|imaju)\s+(?:sljedeć|slijedeć|sledeć)\w*\s+značenj"
                  r"|^u smislu ov(?:og|e)\s+(?:zakona|pravilnika|uputstva|odluke)\s*:", re.I)
LABEL = re.compile(r"^\s*(?:\(?\d{1,3}\)|\(?[a-zčćđšž]{1,2}\)|\d{1,3}\.(?!\d))\s*")
SUBLABEL = re.compile(r"^\s*\d{1,3}\)\s*")
BAD_START = re.compile(r"^(?:ovaj|ova|ovo|ovim|ovom|ako|kada|kad|u|na|za|iz|sa|s|i|ili|te|da|svi|sve|to|tom|taj|"
                       r"izuzetno|pored|nakon|prije|osim|odredbe|ugovorni organ je dužan)\b", re.I)
REL = r"koji|koja|koje|kojem|kojoj|kojim|čiji|čija|čije"


def clean_term(t: str) -> str:
    t = re.sub(r"\([^)]*\)", " ", t)
    t = re.sub(r"[\"“”„]", " ", t)
    return re.sub(r"\s+", " ", t).strip(" ,.;:-–")


def plausible(term: str) -> bool:
    k = term_key(term)
    if not k or len(k.split()) > 8 or re.search(r"\d", k) or BAD_START.match(k):
        return False
    if re.search(rf"\b(?:{REL}|je|su|se|može|mogu|mora|dužan)\b", k):
        return False
    return True


def scope_from(text: str) -> tuple[str | None, str]:
    m = re.search(SCOPE_PHRASE, latin(text), re.I)
    return (SCOPE_OF[m.group("sw").lower()], m.group(0)) if m else (None, "")


GLOSS = re.compile(rf"^[\"“„]?(?P<term>[^\"“”„:;]{{1,120}}?)[\"”“]?\s*(?:\((?:u dalj\w* tekstu)[^)]*\)\s*)?,?\s*"
                   rf"(?:{SCOPE_PHRASE},?\s*)?(?<![\wčćžšđ])(?P<verb>{VERBS}|-|–)(?:\s+|(?=:))(?P<body>.*)$", re.I)
STAND = re.compile(rf"(?:^|(?<=\.\s))(?P<term>[A-ZČĆŽŠĐ][^,.:;()]{{1,100}}?)\s*(?:\([^)]*\)\s*)?,?\s*{SCOPE_PHRASE},?\s*"
                   rf"(?P<verb>{VERBS}|smatra se|smatraju se)(?:\s+|(?=:))(?P<body>.*)$")
STAND2 = re.compile(rf"(?:^|(?<=\.\s))(?P<term>[A-ZČĆŽŠĐ][^,.:;()]{{1,100}}?)\s+(?P<verb>jeste|je|su),?\s*{SCOPE_PHRASE},?\s*(?P<body>.*)$")
POD = re.compile(r"(?:^|(?<=\.\s))Pod\s+(?P<term>[^,.:;]{2,80}?)\s+(?:se\s+)?(?P<verb>podrazumijeva\w*|podrazumeva\w*|smatra\w*)"
                 r"(?:\s+se)?\s+(?P<body>.*)$")
# 'pojam "TERM" znači …', 'U smislu ovog zakona, pojam "TERM" odnosi se na …' (MH-370: ZSIO čl. 1, ZPIO čl. 6, ZPDV čl. 44)
POJAM = re.compile(rf"(?:^|(?<=\.\s))(?:{SCOPE_PHRASE},?\s*)?(?:[Pp]ojam|[Ii]zraz|[Tt]ermin)\s+[\"“„](?P<term>[^\"“”„]{{1,80}})[\"”“]"
                   rf",?\s*(?P<verb>{VERBS})\s+(?P<body>.*)$", re.I)
# an article headed "Definicije", "Pojmovi", "Tumačenje", "Značenje izraza" … is a glossary from its first line (MH-370:
# ZPDV čl. 12 "Poreski obveznik je …" and čl. 71 '"Poreski obveznik" ima značenje …' have no lead-in)
GLOSS_HEADING = re.compile(r"^(?:definicij[ae]|pojmovi|izrazi|tumačenje|značenje(?: \w+){0,2}|definicija pojmova|"
                           r"pojmovi i definicije|definicije pojmova)$", re.I)
INIT = re.compile(r"(?:^|(?<=\.\s))(?P<term>[A-ZČĆŽŠĐ][\wčćžšđ]*(?: [\wčćžšđ]+){0,6}?)\s+"
                  r"(?P<verb>znači|podrazumijeva|podrazumijevaju|odnosi se na|obuhvata)\s+(?P<body>.*)$")


def read_act(act_dir: Path) -> dict:
    meta = json.loads((act_dir / "meta.json").read_text(encoding="utf-8"))
    arts = [json.loads(line) for line in (act_dir / "articles.jsonl").read_text(encoding="utf-8").splitlines() if line.strip()]
    return {"id": f"{act_dir.parent.name}/{act_dir.name}", "dir": act_dir, "title": meta.get("title", act_dir.name),
            "jurisdiction": meta.get("jurisdiction", act_dir.parent.name), "rank": meta.get("rank", ""),
            "version": meta.get("gazette", ""), "articles": arts}


def para_label(p: str, i: int) -> str:
    m = re.match(r"^\s*\((\d+)\)", p) or re.match(r"^\s*(\d+)\.\s", p)
    return f"st. {m.group(1)}" if m else (f"¶{i + 1}" if i else "")


def where(article: str, para: str, item: str) -> str:
    return " ".join(x for x in (article, para, item) if x)


def extract(act: dict) -> list[dict]:
    out = []

    def add(term, verb, body, art, para, item, scope, scope_inferred, line, how):
        if "(" in term and not term.lstrip().startswith("("):
            term = term[:term.index("(")]
        term = clean_term(term)
        if not plausible(term):
            return
        out.append({"act": act["id"], "title": act["title"], "jurisdiction": act["jurisdiction"], "rank": act["rank"],
                    "version": act["version"], "article": art, "provision": where(art, para, item),
                    "term": term, "key": term_key(term), "verb": verb.lower(), "how": how,
                    "scope": scope, "scope_inferred": scope_inferred,
                    "body": body.strip(), "quote": line.strip()[:400]})

    for a in act["articles"]:
        art = a["article"]
        paras = a.get("paragraphs", [])
        heading = clean_term((a.get("heading") or "").strip().strip("()"))
        heading_gloss = bool(GLOSS_HEADING.match(latin(heading)))
        in_gloss, gloss_scope = heading_gloss, "act"
        for pi, p in enumerate(paras):
            pl = para_label(p, pi)
            lines = p.split("\n")
            parent = None   # the glossary item whose body takes sub-items
            for li, raw in enumerate(lines):
                text = latin(raw)
                labelm = LABEL.match(text)
                label = labelm.group(0).strip() if labelm else ""
                body_text = text[labelm.end():] if labelm else text
                body_text = re.sub(r"^\(\d+\)\s*", "", body_text)
                for m in re.finditer(r"\((?:u dalj\w* tekstu|skraćeno)\s*:\s*([^)]{1,80})\)", text, re.I):
                    alias = clean_term(m.group(1))
                    if alias:
                        out.append({"act": act["id"], "title": act["title"], "jurisdiction": act["jurisdiction"],
                                    "rank": act["rank"], "version": act["version"], "article": art,
                                    "provision": where(art, pl, ""), "term": alias, "key": term_key(alias),
                                    "verb": "alias", "how": "alias", "scope": "act", "scope_inferred": True,
                                    "body": text[max(0, m.start() - 80):m.start()].strip(), "quote": raw.strip()[:400]})
                if LEAD.search(body_text):
                    in_gloss = True
                    gloss_scope = scope_from(body_text)[0] or "act"
                    parent = None
                    continue
                item = "" if (not label or label.startswith("(") or label.endswith(".")) else (
                    f"tač. {label.rstrip(')')}" if not label[0].isdigit() else label)
                if in_gloss:
                    sub = bool(SUBLABEL.match(text)) and parent is not None
                    if sub:
                        parent["body"] += "\n" + body_text
                        m = re.match(rf"^(?P<term>[\wčćžšđ]+)\s+(?P<verb>{REL}|kojem)\s+(?P<body>.*)$", body_text, re.I)
                        if m and parent.get("_lead_kao"):
                            add(m.group("term"), "relative", m.group("verb") + " " + m.group("body"), art, pl,
                                f"{parent['_item']} {item}".strip(), gloss_scope, False, raw, "glossary")
                            continue
                        m = re.match(r"^(?P<adj>[\wčćžšđ]+)\s*[-–]\s*(?P<body>.*)$", body_text)
                        if m and parent.get("_lead_biti"):
                            add(f"{m.group('adj')} {parent['term'].lower()}", "-", m.group("body"), art, pl,
                                f"{parent['_item']} {item}".strip(), gloss_scope, False, raw, "glossary")
                            continue
                    m = GLOSS.match(body_text)
                    if m and plausible(clean_term(m.group("term"))):
                        sc = SCOPE_OF[m.group("sw").lower()] if m.group("sw") else gloss_scope
                        add(m.group("term"), m.group("verb"), m.group("body"), art, pl,
                            (f"{parent['_item']} {item}" if sub else item).strip(), sc, False, raw, "glossary")
                        if not sub and out and out[-1]["quote"] == raw.strip()[:400]:
                            parent = out[-1]
                            parent["_item"] = item
                            b = m.group("body").rstrip()
                            parent["_lead_kao"] = b.endswith("kao:")
                            parent["_lead_biti"] = bool(re.search(r"može biti:$|mogu biti:$", b))
                        continue
                    if not sub and not label and li == 0 and pi > 0 and not heading_gloss:
                        in_gloss = False   # a new numbered paragraph without a definition ends the glossary
                    if not sub and (label or li > 0) and not (heading_gloss and li == 0):
                        parent = None if not label else parent
                        continue
                # standalone definitions
                for rx, how in ((STAND, "scope_phrase"), (STAND2, "scope_phrase"), (POJAM, "pojam"), (POD, "pod"),
                                (INIT, "initial")):
                    m = rx.search(body_text)
                    if not m:
                        continue
                    term, verb, body = m.group("term"), m.group("verb"), m.group("body")
                    sc, _ = scope_from(m.group(0)[:len(m.group(0)) - len(body)])
                    rest = "\n".join(lines[li + 1:]) if body.rstrip().endswith(":") else ""
                    add(term, verb, body + ("\n" + latin(rest) if rest else ""), art, pl, item, sc or "act",
                        sc is None, raw, how)
                    break
                else:
                    if heading and pi == 0 and li == 0 and term_key(body_text).startswith(term_key(heading) + " je"):
                        first = latin(paras[0])
                        pred = first[first.lower().find(" je ") + 4:]
                        # later paragraphs belong to the definition only when they repeat its predicate's first two
                        # words (ZJN čl. 5 st. 2 "… obveznik je primjene"); others are further provisions
                        w2 = [w.lower() for w in re.findall(r"[\wčćžšđ]+", pred)[:2]]
                        more = [latin(q) for q in paras[1:] if w2 and all(w in latin(q).lower() for w in w2)]
                        add(heading, "heading", "\n".join([pred] + more), art, "", "", "act", True, raw, "heading")
        in_gloss = False
    for d in out:
        for k in [k for k in d if k.startswith("_")]:
            del d[k]
    return out


# ---------------------------------------------------------------- uses

ENDINGS = sorted(["a", "e", "i", "o", "u", "om", "em", "ima", "ama", "ih", "im", "og", "oj", "ega", "eg", "ome",
                  "omu", "emu", "ov", "ova", "ove", "ovi", "ovima", "ovа", "ije", "iju", "ija", "ji", "ju", "je"],
                 key=len, reverse=True)
END_RX = "(?:" + "|".join(ENDINGS) + ")?"


def stem(word: str) -> str:
    for e in ENDINGS:
        if word.endswith(e) and len(word) - len(e) >= 4:
            return word[:-len(e)]
    return word


def term_pattern(key: str) -> re.Pattern:
    words = key.split()
    parts = []
    for w in words:
        if len(w) <= 3 or not w.isalpha():
            parts.append(re.escape(w))
        else:
            parts.append(re.escape(stem(w)) + END_RX)
    return re.compile(r"(?<![\wčćžšđ])" + r"\s+".join(parts) + r"(?![\wčćžšđ])", re.I)


ART_REF = re.compile(r"\s*(?:iz|u|sa|s|prema|definiran\w*\s+u|definisan\w*\s+u|utvrđen\w*\s+u|navedenih\s+u|navedeni\w*\s+u)?\s*"
                     r"(?:člana|članu|članom|članovima|članova|čl\.)\s+(?P<nums>\d+[a-z]?\.?(?:\s*(?:,|i|do|-|–)\s*\d+[a-z]?\.?)*)"
                     r"(?P<sub>(?:\s*(?:stav|st\.|stava|stavom)\s*\(?\d+\)?\.?)?(?:\s*(?:tačka|tačke|tač\.|tačkom)\s*[a-z0-9]+\)?)?)"
                     r"\s*(?P<anchor>ovog\s+\w+|ove\s+\w+|zakona|Zakona(?:\s+o\s+[\wčćžšđ -]{3,80})?|propisa)?", re.I)
SELF_REF = re.compile(r"\s*(?:iz\s+|definiran\w*\s+u\s+|definisan\w*\s+u\s+)?(?:tač\.|tačk\w*|stav\w*|alinej\w*)\s*[^.;]{0,30}?\s+ov(?:og|e)\s+(stava|člana|tačke)", re.I)
NEG = re.compile(r"\b(?:nije|nisu|osim|izuzev|ne obuhvata|ne obuhvataju|ne smatra|ne smatraju|ne podrazumijeva|"
                 r"ne podrazumijevaju|isključ\w*|ne uključuje)\b", re.I)
GENUS_SKIP = re.compile(r"^(?:\s*(?:svaki|svaka|svako|sve|svi|je|su|onaj|ona|ono|any|:|-|–))*\s*", re.I)


def art_nums(nums: str) -> list[str]:
    out = []
    parts = re.findall(r"\d+[a-z]?|do|-|–", nums)
    prev = None
    i = 0
    while i < len(parts):
        p = parts[i]
        if p in ("do", "-", "–") and prev is not None and i + 1 < len(parts) and parts[i + 1][0].isdigit():
            a, b = int(re.match(r"\d+", prev).group()), int(re.match(r"\d+", parts[i + 1]).group())
            out += [f"čl. {n}" for n in range(a + 1, b + 1)]
            prev = parts[i + 1]
            i += 2
            continue
        if p[0].isdigit():
            out.append(f"čl. {p}")
            prev = p
        i += 1
    return out


def position(body: str, start: int, self_use: bool) -> str | None:
    clause_start = max(body.rfind(c, 0, start) for c in (";", ".", "\n", ":"))
    clause = body[clause_start + 1:start]
    if NEG.search(clause):
        return "negated"
    head = body[:start]
    line_start = body.rfind("\n", 0, start) + 1
    line_head = LABEL.sub("", body[line_start:start])
    if not GENUS_SKIP.sub("", head).strip() or (line_start and not GENUS_SKIP.sub("", line_head).strip()):
        return "genus"
    return "mention"


def build(acts: list[dict]) -> dict:
    defs = []
    for act in acts:
        defs += extract(act)
    nodes = [d for d in defs if d["verb"] != "alias"]
    for i, d in enumerate(nodes):
        d["id"] = f"D{i + 1:03d}"
    by_act_key = defaultdict(list)
    for d in nodes:
        by_act_key[(d["act"], d["key"])].append(d)
    acts_by_id = {a["id"]: a for a in acts}
    laws = [a for a in acts if a["rank"] == "law"]

    def parents(act):
        if act["rank"] == "law":
            return []
        text = latin(" ".join(" ".join(x.get("paragraphs", [])) for x in act["articles"]))
        out = []
        for law in laws:
            if law["jurisdiction"] != act["jurisdiction"]:
                continue
            words = latin(law["title"]).split()
            rx = r"\b" + re.escape(words[0][:-1]) + r"\w*\s+" + r"\s+".join(re.escape(w) for w in words[1:])
            if re.search(rx, text, re.I):
                out.append(law["id"])
        return out

    parent_of = {a["id"]: parents(a) for a in acts}

    def visible(d, key):
        """Definitions of `key` visible from definition d."""
        out = []
        for act_id in [d["act"]] + parent_of[d["act"]]:
            for e in by_act_key.get((act_id, key), []):
                if e["scope"] == "act" or (act_id == d["act"] and e["article"] == d["article"] and (
                        e["scope"] == "article" or e["provision"] == d["provision"])):
                    out.append(e)
        return out

    keys_by_juris = defaultdict(set)
    for d in nodes:
        keys_by_juris[d["jurisdiction"]].add(d["key"])
    patterns = {k: term_pattern(k) for ks in keys_by_juris.values() for k in ks}

    edges, refs = [], defaultdict(list)
    for d in nodes:
        body = d["body"]
        low = body
        cand_keys = sorted({k for a in [d["act"]] + parent_of[d["act"]] for (x, k) in by_act_key if x == a},
                           key=len, reverse=True)
        taken = []
        first_sentence_end = re.search(r"\.\s+[A-ZČĆŽŠĐ]|\n(?!\s*(?:[a-zčćđšž]{1,2}|\d{1,3})\))", body)
        fse = first_sentence_end.start() if first_sentence_end else len(body)
        for k in cand_keys:
            for m in patterns[k].finditer(low):
                if any(m.start() < e and s < m.end() for s, e in taken):
                    continue
                taken.append((m.start(), m.end()))
                after = body[m.end():m.end() + 90]
                targets, resolution = [], "name"
                am = ART_REF.match(after)
                sm = SELF_REF.match(after) or re.match(r"^\s*(?:definiran\w*|definisan\w*|navedeni\w*)?\s*u\s+(?:tač\.|tačk\w*)[^.;]{0,30}ov(?:og|e)\s+(stava|člana)", after, re.I)
                if am and am.group("nums"):
                    anchor = (am.group("anchor") or "").lower()
                    target_act = d["act"] if (anchor.startswith("ovog") or anchor.startswith("ove") or not anchor) else (
                        parent_of[d["act"]][0] if anchor == "zakona" and parent_of[d["act"]] else None)
                    if target_act:
                        cited = set(art_nums(am.group("nums")))
                        targets = [e for e in by_act_key.get((target_act, k), []) if e["article"] in cited]
                        if targets:
                            resolution = "explicit"
                elif sm:
                    targets = [e for e in by_act_key.get((d["act"], k), []) if e["article"] == d["article"]]
                    if targets:
                        resolution = "explicit"
                if not targets:
                    targets = visible(d, k)
                is_self = any(t is d for t in targets)
                if is_self and resolution == "name" and m.start() > fse:
                    targets = [t for t in targets if t is not d]
                for t in targets:
                    pos = position(body, m.start(), t is d)
                    edges.append({"from": d["id"], "to": t["id"], "term": k, "at": m.start(),
                                  "words": body[m.start():m.end()], "position": pos, "resolution": resolution,
                                  "ambiguous": len(targets) > 1})
        for am in ART_REF.finditer(body):
            if not am.group("nums"):
                continue
            anchor = (am.group("anchor") or "").strip()
            al = anchor.lower()
            if al.startswith("ovog") or al.startswith("ove") or not anchor:
                act = acts_by_id[d["act"]]
                have = {a["article"] for a in act["articles"]}
                for n in art_nums(am.group("nums")):
                    refs[d["id"]].append({"ref": f"{n} ({act['title']})", "status": "resolved" if n in have else "missing"})
            elif al == "zakona" and parent_of[d["act"]]:
                law = acts_by_id[parent_of[d["act"]][0]]
                have = {a["article"] for a in law["articles"]}
                for n in art_nums(am.group("nums")):
                    refs[d["id"]].append({"ref": f"{n} ({law['title']})", "status": "resolved" if n in have else "missing"})
            else:
                refs[d["id"]].append({"ref": re.sub(r"\s+", " ", am.group(0).strip())[:100], "status": "external"})
        for m in re.finditer(r"posebn\w+ zakon\w*|propis\w* kojim se uređuj\w*[^,;.]{0,60}|"
                             r"(?<!člana \d\. )(?<![\wčćžšđ])Zakon\w*\s+o\s+[\wčćžšđ -]{3,80}", body):
            refs[d["id"]].append({"ref": m.group(0)[:100], "status": "external"})

    # strongly connected components (Tarjan, iterative)
    ids = [d["id"] for d in nodes]
    adj = defaultdict(list)
    for e in edges:
        adj[e["from"]].append(e)
    index, low_, on, stack, sccs, counter = {}, {}, set(), [], [], [0]

    def strong(v):
        work = [(v, iter(adj[v]))]
        index[v] = low_[v] = counter[0]
        counter[0] += 1
        stack.append(v)
        on.add(v)
        while work:
            node, it = work[-1]
            for e in it:
                w = e["to"]
                if w not in index:
                    index[w] = low_[w] = counter[0]
                    counter[0] += 1
                    stack.append(w)
                    on.add(w)
                    work.append((w, iter(adj[w])))
                    break
                if w in on:
                    low_[node] = min(low_[node], index[w])
            else:
                work.pop()
                if work:
                    low_[work[-1][0]] = min(low_[work[-1][0]], low_[node])
                if low_[node] == index[node]:
                    comp = []
                    while True:
                        w = stack.pop()
                        on.discard(w)
                        comp.append(w)
                        if w == node:
                            break
                    sccs.append(sorted(comp))

    for v in ids:
        if v not in index:
            strong(v)
    circles = []
    for comp in sccs:
        cs = set(comp)
        inner = [e for e in edges if e["from"] in cs and e["to"] in cs]
        if len(comp) == 1 and not inner:
            continue
        cycles = simple_cycles(comp, inner)
        for c in cycles:
            c["class"] = classify(c["edges"], len(c["nodes"]))
        order = ["no_meaning?", "multiple_meanings?", "needs_interpretation", "harmless_recursion?"]
        worst = min((c["class"] for c in cycles), key=order.index) if cycles else "needs_interpretation"
        circles.append({"nodes": comp, "class": worst, "cycles": cycles})

    pairs, controls = [], []
    by_juris_key = defaultdict(list)
    for d in nodes:
        by_juris_key[(d["jurisdiction"], d["key"])].append(d)
    for (j, k), ds in sorted(by_juris_key.items()):
        for i in range(len(ds)):
            for jj in range(i + 1, len(ds)):
                a, b = ds[i], ds[jj]
                if a["act"] == b["act"]:
                    if a["scope"] == "act" and b["scope"] == "act":
                        same_words = re.sub(r"\W+", " ", a["body"].lower())[:80] == re.sub(r"\W+", " ", b["body"].lower())[:80]
                        kind = "same_text" if same_words else "same_scope"
                    else:
                        kind = "narrower_special"
                elif a["rank"] != b["rank"] and (b["act"] in parent_of[a["act"]] or a["act"] in parent_of[b["act"]]):
                    kind = "bylaw_own_scope"
                else:
                    kind = "other_act"
                pairs.append({"key": k, "jurisdiction": j, "a": a["id"], "b": b["id"], "kind": kind})
    keys_orders = defaultdict(set)
    for d in nodes:
        keys_orders[d["key"]].add(d["jurisdiction"])
    for k, js in sorted(keys_orders.items()):
        if len(js) > 1:
            controls.append({"key": k, "orders": sorted(js),
                             "definitions": [d["id"] for d in nodes if d["key"] == k], "kind": "other_legal_order"})
    variants = defaultdict(set)
    for d in nodes:
        variants[(d["jurisdiction"], variant_key(d["key"]))].add(d["key"])
    variant_rows = [{"jurisdiction": j, "keys": sorted(ks)} for (j, _), ks in sorted(variants.items()) if len(ks) > 1]
    return {"acts": [{"id": a["id"], "title": a["title"], "jurisdiction": a["jurisdiction"], "rank": a["rank"],
                      "version": a["version"], "parents": parent_of[a["id"]]} for a in acts],
            "definitions": nodes, "aliases": [d for d in defs if d["verb"] == "alias"], "edges": edges,
            "refs": dict(refs), "circles": circles, "pairs": pairs, "controls": controls, "variants": variant_rows}


def simple_cycles(comp: list[str], inner: list[dict], max_len: int = 4, limit: int = 50) -> list[dict]:
    out_edges = defaultdict(list)
    for e in inner:
        out_edges[e["from"]].append(e)
    found, seen = [], set()
    for s in comp:
        def dfs(v, path, used):
            if len(found) >= limit:
                return
            for e in out_edges[v]:
                w = e["to"]
                if w == s:
                    cyc = used + [e]
                    sig = (tuple(sorted(x["from"] for x in cyc)), tuple(sorted((x["from"], x["to"], x["term"], x["position"]) for x in cyc)))
                    if sig not in seen:
                        seen.add(sig)
                        found.append({"nodes": path[:], "edges": cyc})
                elif w not in path and w > s and len(path) < max_len:
                    dfs(w, path + [w], used + [e])
        dfs(s, [s], [])
    return found


def classify(cyc: list[dict], n: int) -> str:
    neg = sum(1 for e in cyc if e["position"] == "negated")
    if neg % 2 == 1:
        return "no_meaning?"
    if neg:
        return "multiple_meanings?"
    if any(e["ambiguous"] for e in cyc):
        return "needs_interpretation"
    pos = {e["position"] for e in cyc}
    if pos == {"genus"}:
        return "multiple_meanings?"
    if pos == {"mention"} and n > 1:
        return "harmless_recursion?"
    return "needs_interpretation"


# ---------------------------------------------------------------- report

def short(text: str, n: int = 160) -> str:
    t = re.sub(r"\s+", " ", text).strip()
    return (t[:n] + " …") if len(t) > n else t


def markdown(g: dict, title: str = "the acts given") -> str:
    by_id = {d["id"]: d for d in g["definitions"]}

    def name(i):
        d = by_id[i]
        return f"{i} «{d['term']}» ({d['jurisdiction']}, {d['title']}, {d['provision']}, scope `{d['scope']}`)"

    L = [f"# Definition graph: {title} (generated by `scripts/corpus/definitions.py`)", "",
         "Generated, read-only triage for a reader (MH-349). Classes end in `?`: they are questions, not results; "
         "nothing here is a finding.", ""]
    L += ["## Acts", "", "| Act | Order | Rank | Version read | Parent laws seen | Definitions |", "|---|---|---|---|---|---|"]
    cnt = defaultdict(int)
    for d in g["definitions"]:
        cnt[d["act"]] += 1
    for a in g["acts"]:
        L.append(f"| {a['title']} | {a['jurisdiction']} | {a['rank']} | {a['version']} | "
                 f"{', '.join(p.split('/')[1] for p in a['parents']) or '—'} | {cnt[a['id']]} |")
    ne = defaultdict(int)
    for e in g["edges"]:
        ne[e["resolution"] + ("/ambiguous" if e["ambiguous"] else "")] += 1
    nref = defaultdict(int)
    for rs in g["refs"].values():
        for r in rs:
            nref[r["status"]] += 1
    L += ["", f"{len(g['definitions'])} definitions, {len(g['aliases'])} aliases, {len(g['edges'])} uses "
          f"({', '.join(f'{k} {v}' for k, v in sorted(ne.items()))}); article references not resolved to a definition: "
          f"{', '.join(f'{k} {v}' for k, v in sorted(nref.items())) or 'none'}.", ""]
    L += ["## Circles", ""]
    if not g["circles"]:
        L.append("None.")
    for i, c in enumerate(g["circles"], 1):
        L.append(f"### C{i}: `{c['class']}`")
        L.append("")
        for n in c["nodes"]:
            L.append(f"- {name(n)}: “{short(by_id[n]['quote'], 200)}”")
        L.append("")
        for cy in c["cycles"]:
            path = " → ".join(f"{e['from']} –[{e['position']}{', ambiguous' if e['ambiguous'] else ''}, {e['resolution']}: "
                              f"“{e['words']}”]" for e in cy["edges"]) + f" → {cy['edges'][-1]['to']}"
            L.append(f"  - `{cy['class']}`: {path}")
        L.append("")
    L += ["## Same term, one legal order", "", "| Term | Order | A | B | Kind |", "|---|---|---|---|---|"]
    for p in g["pairs"]:
        a, b = by_id[p["a"]], by_id[p["b"]]
        L.append(f"| {p['key']} | {p['jurisdiction']} | {p['a']} {a['title'][:40]} {a['provision']} (`{a['scope']}`) | "
                 f"{p['b']} {b['title'][:40]} {b['provision']} (`{b['scope']}`) | `{p['kind']}` |")
    L += ["", "## Same term, other legal orders (controls, never compared)", "", "| Term | Orders | Definitions |", "|---|---|---|"]
    for c in g["controls"]:
        L.append(f"| {c['key']} | {', '.join(c['orders'])} | {', '.join(c['definitions'])} |")
    if g["variants"]:
        L += ["", "Spelling variants (ije/e) seen as different terms: " +
              "; ".join(f"{v['jurisdiction']}: {' / '.join(v['keys'])}" for v in g["variants"]) + "."]
    L += ["", "## Definitions", "", "| Id | Term | Order | Act | Provision | Scope | Verb | Uses | Unresolved refs |",
          "|---|---|---|---|---|---|---|---|---|"]
    uses = defaultdict(set)
    for e in g["edges"]:
        uses[e["from"]].add(e["to"])
    for d in g["definitions"]:
        un = [r["ref"] for r in g["refs"].get(d["id"], []) if r["status"] != "resolved"]
        L.append(f"| {d['id']} | {d['term']} | {d['jurisdiction']} | {d['title'][:50]} | {d['provision']} | "
                 f"{d['scope']}{' (inferred)' if d['scope_inferred'] else ''} | {d['verb']} | "
                 f"{', '.join(sorted(uses[d['id']])) or '—'} | {'; '.join(un) or '—'} |")
    return "\n".join(L) + "\n"


def domain_acts(domain: str) -> list[Path]:
    rx = re.compile(DOMAINS[domain])
    return sorted(p.parent for p in CORPUS.glob("*/*/articles.jsonl") if rx.search(p.parent.name)
                  and (p.parent / "meta.json").exists())


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("acts", nargs="*", type=Path)
    ap.add_argument("--domain", default="procurement", choices=sorted(DOMAINS))
    ap.add_argument("--json", action="store_true")
    args = ap.parse_args(argv)
    dirs = args.acts or domain_acts(args.domain)
    g = build([read_act(d.resolve()) for d in dirs])
    if args.json:
        json.dump(g, sys.stdout, ensure_ascii=False, indent=1)
        print()
    else:
        sys.stdout.write(markdown(g, "the acts given" if args.acts else DOMAIN_TITLES[args.domain]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
