#!/usr/bin/env python3
"""Ingests the internal affairs laws of Kanton Sarajevo (roadmap phase 5; MH-224) from Službene novine Kantona
Sarajevo.

  python3 scripts/corpus/ks_internal_affairs.py [--offline] [--only SLUG] [--dump]

The canton's laws on internal affairs and police officials, each in its current version
(corpus/sources/canton-sarajevo.md, "Kanton Sarajevo: internal affairs laws (MH-224)"):

  * Zakon o unutrašnjim poslovima Kantona Sarajevo, 1/16, with the amending laws 26/19, 31/19, 39/20 and 18/26
    applied by amend.py (18/26 čl. 1 cites it as "br. 1/16, 26/19, 31/19 i 39/20"); the Assembly's authentic
    interpretation of čl. 47 (6/19) is recorded in meta.json, not written into the text;
  * Zakon o policijskim službenicima Kantona Sarajevo, 38/18, with the amending laws 26/19, 39/20 and 18/26 applied
    by amend.py (18/26 čl. 1 cites it as "br. 38/18, 26/19 i 39/20").

Edit lists: scripts/corpus/amendments/canton-sarajevo-<slug>.json.

Sources: gazette pages posted by the Ministry of Internal Affairs of the canton (mup.ks.gov.ba, 'Propisi MUP'),
one file per law or amending law, some holding the pages of the amending laws of both acts. The ministry's file of
the 18/26 amending law of the interior law answers 404 since its list was last updated; the file of the 18/26
police law (gazette pages 1–5 of 18/26: the end of the weapons law, the police law's amending law and the first
articles of the interior law's) is read from the Wayback Machine. Of the interior law's amending law 18/26 that file
holds čl. 1 to the start of čl. 8; the rest (čl. 8 to 18) is taken from the Government's proposal on the Assembly's
site (skupstina.ks.gov.ba), whose čl. 1 to 8 agree word for word with the gazette (checked here), and every edit
taken from it says so.

Layout: issues of 2016–2019 draw their text in the old YU font ('CC-TimesRoman', a Latin face; yu_fonts.py): its
single-letter code points are replaced by the letters they draw (nj, lj and dž are spelled with two letters, 'w',
'q', 'x' stay), and their tightly justified columns need word gaps from 0.08 em (as ks_spatial.py reads 24/17).
39/20 draws č, Č, ž, Ž, đ on wrong code points ('ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ'), corrected; 18/26 and the 2026 proposal
have proper Unicode. Lines are joined, broken lines rejoined and line-end hyphens decided as in ks_education.py
(usk_education.joined_lines and rejoin, zdk_education.resolve_hyphens), the act is cut from its title to its
signature, split into articles and checked word for word against the cut text.

--offline uses the files already in each act's raw/ folder; --dump prints the amending acts' texts.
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
import usk_education as usk  # noqa: E402
import zdk_education as zdk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-sarajevo"
GAZETTE_NAME = "Službene novine Kantona Sarajevo"
YU = ("~`{}|^@[]\\", "čžšćđČŽŠĆĐ")
WRONG_CODE_POINTS = ("ĉĈţŢĊ", "čČžŽđ")
SPACE_GAP = 0.08
MUP = "https://mup.ks.gov.ba/sites/default/files/2023-05/"
WAYBACK_18_26 = ("https://web.archive.org/web/20261028153427id_/https://mup.ks.gov.ba/sites/mup.ks.gov.ba/files/"
                 "2026-09/Zakon%20o%20izmjenama%20i%20dopunama%20Zakona%20o%20policijskim%20slu%C5%BEbenicima%20"
                 "Kantona%20Sarajevo.pdf")

# Each file read (2026-12-21): its URL, its name in raw/, the SHA-256 of the copy read, how its text layer is drawn.
FILES: dict[str, dict] = {
    "1/16": {"url": MUP + "zakon_o_unutr._poslovima.pdf", "file": "mup-ks-zakon-o-unutr-poslovima-1-16.pdf",
             "font": YU},
    "26/19 zup": {"url": MUP + "zakon_o_unutrasnjim_poslovima_ks_26-19.pdf",
                  "file": "mup-ks-zakon-o-unutrasnjim-poslovima-26-19.pdf", "font": YU},
    "31/19": {"url": MUP + "31-19_0.pdf", "file": "mup-ks-31-19.pdf", "font": YU},
    "39/20 zup": {"url": MUP + "zakon_o_izmjenama_i_dopunama_zakona_o_unutrasnjim_poslovima_ks_39-20_0.pdf",
                  "file": "mup-ks-zakon-o-izmjenama-i-dopunama-zakona-o-unutrasnjim-poslovima-39-20.pdf",
                  "font": WRONG_CODE_POINTS},
    "6/19": {"url": MUP + "autenticno_tumacenje_clana_47._zakona_o_unutrasnjim_poslovima_kantona_sarajevo.pdf",
             "file": "mup-ks-autenticno-tumacenje-clana-47-6-19.pdf", "font": YU},
    "38/18": {"url": MUP + "zakon_o_policijskim_sluzbenicima.pdf", "file": "mup-ks-zakon-o-policijskim-sluzbenicima-38-18.pdf",
              "font": YU},
    "26/19 zps": {"url": MUP + "zakon_o_izmjena_i_dopunama_zakona_o_polic.sluzb__0.pdf",
                  "file": "mup-ks-zakon-o-izmjena-i-dopunama-zakona-o-polic-sluzb-26-19.pdf", "font": YU},
    "39/20 zps": {"url": MUP + "zakon_o_izmjenama_i_dopunama_zakona_o_policijskim_sluzbenicima_ks_0.pdf",
                  "file": "mup-ks-zakon-o-izmjenama-i-dopunama-zakona-o-policijskim-sluzbenicima-39-20.pdf",
                  "font": WRONG_CODE_POINTS},
    "18/26": {"url": WAYBACK_18_26, "file": "mup-ks-zakon-o-izmjenama-i-dopunama-zps-18-26-wayback.pdf", "font": None},
    "prijedlog 18/26": {"url": "https://skupstina.ks.gov.ba/sites/default/files/2026-04/zakon-unutrasnji-poslovi.pdf",
                        "file": "skupstina-ks-prijedlog-zakona-o-izmjenama-zup-2026.pdf", "font": None},
}

ACTS = {
    "zakon-o-unutrasnjim-poslovima-kantona-sarajevo": {
        "title": "Zakon o unutrašnjim poslovima Kantona Sarajevo",
        "plain_headings": (("čl. 94", "Podzakonski propisi koje donosi ministar"),),
        "file": "1/16", "start": "O UNUTRAŠNJIM POSLOVIMA KANTONA", "signature": "Broj 01-02-33323/15",
        "compounds": (), "divided": ("ra-dio",), "rejoin": (),
        "amendments": ["26/19", "31/19", "39/20", "18/26"],
        "sources": ["1/16", "26/19 zup", "31/19", "39/20 zup", "18/26", "prijedlog 18/26", "6/19"],
    },
    "zakon-o-policijskim-sluzbenicima-kantona-sarajevo": {
        "title": "Zakon o policijskim službenicima Kantona Sarajevo",
        "drop": ("Četvrtak, 13. septembra 2018. godine", "SARAJEVO ISSN 1512-7052"),
        # a sentence the page sets so tightly that the text layer has no word gap wider than SPACE_GAP (read on the page)
        "spaces": (("čl. 89", "Ocjenaradaseutvrđujerješenjem.", "Ocjena rada se utvrđuje rješenjem."),),
        "file": "38/18", "start": "O POLICIJSKIM SLUŽBENICIMA KANTONA", "signature": "Broj 01-02-31665/18",
        "compounds": (), "divided": ('zakon-skim', 'geograf-skih', 'demokrat-ske', 'daktiloskopi-ranje', ), "rejoin": (),
        "amendments": ["26/19", "39/20", "18/26"],
        "sources": ["38/18", "26/19 zps", "39/20 zps", "18/26"],
    },
}

# The amending acts: the file, the line their title starts with ("O IZMJENAMA …"), the signature after them.
AMENDING = {
    "zakon-o-unutrasnjim-poslovima-kantona-sarajevo": {
        "26/19": {"files": ["26/19 zup"], "start": "UNUTRAŠNJIM POSLOVIMA KANTONA SARAJEVO",
                  "signature": "Broj 01-02-24857/19"},
        "31/19": {"files": ["31/19"], "start": "UNUTRAŠNJIM POSLOVIMA KANTONA SARAJEVO", "signature": "Broj 01-02-29256/19"},
        "39/20": {"files": ["39/20 zup"], "start": "UNUTRAŠNJIM POSLOVIMA KANTONA SARAJEVO",
                  "signature": "Broj 01-02-37667/20"},
        "18/26": {"files": ["18/26"], "start": "UNUTRAŠNJIM POSLOVIMA KANTONA SARAJEVO", "signature": None},
    },
    "zakon-o-policijskim-sluzbenicima-kantona-sarajevo": {
        "26/19": {"files": ["26/19 zps"], "start": "POLICIJSKIM SLUŽBENICIMA KANTONA", "signature": "Broj 01-02-24858/19"},
        "39/20": {"files": ["39/20 zps"], "start": "POLICIJSKIM SLUŽBENICIMA KANTONA", "signature": "Broj 01-02-37666/20"},
        "18/26": {"files": ["18/26"], "start": "POLICIJSKIM SLUŽBENICIMA KANTONA", "signature": "Broj 01-02-24418/26"},
    },
}


# Line-end hyphens of the amending acts and the 2026 proposal that the act text does not decide (read on the page).
# 'policijsko-sigurnosnim' (18/26 čl. 7, the new čl. 26 st. (2)) is broken at a line end in both the gazette and the
# proposal; kept as a compound, as the framework wording prints it inside a line in another canton's law (Županija
# Posavska, Zakon o unutarnjim poslovima čl. 28).
AMENDING_COMPOUNDS: dict[str, tuple[str, ...]] = {
    'zakon-o-unutrasnjim-poslovima-kantona-sarajevo 18/26': ('policijsko-sigurnosnim',),
    'prijedlog 18/26': ('policijsko-sigurnosnim',),
}
AMENDING_DIVIDED: dict[str, tuple[str, ...]] = {
    'zakon-o-unutrasnjim-poslovima-kantona-sarajevo 26/19': ('ime-novanjima',),
    'zakon-o-unutrasnjim-poslovima-kantona-sarajevo 18/26': ('kan-tonalnih', 'nji-hove', 'po-žara', 'vazdu-ha', 'vodo-privrede'),
    'zakon-o-policijskim-sluzbenicima-kantona-sarajevo 18/26': ('krimino-logije',),
}


for _key, _digest in {
    "1/16": "4914467352ec1a75658aea9f4e44e1b4dea8b1158b7777d3988f3bb772eaaa1c",
    "26/19 zup": "9e841f198c571ba09c095250630e81fe6326306c8016faeeb01f4bc6acce8ee4",
    "31/19": "e5ec443a95f8beafabd4ef9df7b4d2da1ef874bf5d3a94fd5bd8d26a866a10c0",
    "39/20 zup": "7f8775846ebab193b6920dd4b4b5256ff045348aebf8d79e0e2819c93c1002f5",
    "6/19": "25dd41af91f59ada92dd9a26377f84c57f8d3a9ccd3ee2d28ce59c3971dce35e",
    "38/18": "af0e45c59fbe4b57fab6636c0670a37953fdfbb2d37db84617b4d6202ac1c060",
    "26/19 zps": "db4ee766b502780b8761434d2f695ad2c034992581011d312580b8c1a4a6cc28",
    "39/20 zps": "741bf5a252579385be3ecb6726f80fbdb11b4515b9347f1a7cbdcb9de4e7f58b",
    "18/26": "3d3592bc0db4799e5250fd4932aeb8d945d351cad9f5413b49994c612d539498",
    "prijedlog 18/26": "0a2de41fbdff6e2d75132d857d5b7a4258ce3a674d2c75c0d15c301933febe9e",
}.items():
    FILES[_key]["sha256"] = _digest


def fetch(key: str, folder: Path, offline: bool) -> bytes:
    info = FILES[key]
    raw = usk.fetch(info["url"], folder / "raw" / info["file"], offline)
    if hashlib.sha256(raw).hexdigest() != info["sha256"]:
        raise SystemExit(f"{key}: SHA-256 {hashlib.sha256(raw).hexdigest()}, expected {info['sha256']}")
    return raw


# The running headers over each page ('Četvrtak, 7. januara 2016. KANTONA SARAJEVO Broj 1 – Strana 219', 'Broj 1 –
# Strana 220 KANTONA SARAJEVO Četvrtak, 7. januara 2016.') and the gazette's name letter-spaced above them, dropped
# from each page before lines are joined (pdf_text.drop_running misses some, the 2016 header sits low on the page).
RUNNING = re.compile(r"^(S L U Ž B E N E N O V I N E|Broj \d+ [–-] Strana \d+ KANTONA SARAJEVO .*\d{4}\.?"
                     r"|.*\d{4}\.? KANTONA SARAJEVO Broj \d+ [–-] Strana \d+)$")


def lines_of(raw: bytes, font) -> tuple[list[str], list[tuple[str, str]]]:
    gap = SPACE_GAP if font == YU else pdf_text.SPACE_GAP
    pages = usk.translated(pdf_text.page_lines(raw, gap, skip_white=True), font)
    pages = [(top, bottom, [line for line in lines if not RUNNING.match(line.text.strip())])
             for top, bottom, lines in pages]
    return usk.joined_lines(pages)


def act_articles(raw: bytes, act: dict, font) -> tuple[list[dict], dict]:
    lines, hyphens = lines_of(raw, font)
    start = lines.index(act["start"]) - 1
    if lines[start] != "ZAKON":
        raise SystemExit(f"{act['title']}: no 'ZAKON' above the title")
    end = lines.index(act["signature"])
    lines = lines[start:end]
    for masthead in act.get("drop", ()):   # the issue's masthead, which the PDF draws inside the act
        lines.remove(masthead)
    lines, dropped, joined = usk.rejoin(lines, hyphens)
    if dropped:
        print(f"{act['title']}: masthead lines dropped: {dropped}", file=sys.stderr)
    lines, decided = zdk.resolve_hyphens(lines, hyphens, act)
    for article, old, new in act.get("spaces", ()):   # article named for the reader; the text occurs once in the act
        found = [k for k, line in enumerate(lines) if old in line]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: {old!r} not once in the act ({article})")
        lines[found[0]] = lines[found[0]].replace(old, new)
    articles = usk.unmask(split_articles(usk.mask(lines)))
    headings = zdk.split_headings(articles)
    chapters = move_chapter_titles(articles)
    joined += rejoin_citations(articles)
    items, lines_joined = fix_lines(articles)
    joined += lines_joined
    for article, text in act.get("plain_headings", ()):
        a = next(a for a in articles if a["article"] == article)
        if a["paragraphs"][0] != text or "heading" in a:
            raise SystemExit(f"{act['title']}: {article} does not open with {text!r}")
        a["heading"] = a["paragraphs"].pop(0)
        a["paragraphs"] = a.pop("paragraphs")    # the heading before the paragraphs, as split_articles writes it
    for article, a_end, b_start in act["rejoin"]:
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if f"{a_end}\n{b_start}" in p]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: no line break {a_end!r} / {b_start!r} in {article}")
        a["paragraphs"][found[0]] = a["paragraphs"][found[0]].replace(f"{a_end}\n{b_start}", f"{a_end} {b_start}")
        joined.append(f"{article}: {a_end[-25:]!r} / {b_start[:25]!r}")
    first = next(i for i, line in enumerate(lines) if i and line.startswith(("POGLAVLJE", "DIO", "Član")))
    zdk.check_words(["Član 0."] + lines[first:], articles, act)
    problems = check_sequence(articles)
    if problems:
        print(f"{act['title']}: sequence: {problems[:8]}", file=sys.stderr)
    return articles, {"joined": joined, "hyphens": decided, "headings": headings, "dropped": dropped,
                      "chapters": chapters, "items": items}


DIACRITIC_ITEM = re.compile(r"; ((?:dž|lj|nj|[čćđšž])\) )")
YEAR_LINE = re.compile(r"\n(\d{4}\. godin)")


def fix_lines(articles: list[dict]) -> tuple[list[str], list[str]]:
    """List items with a diacritic label ('š)', 'ž)'), which the layout step does not read as a line start, put on
    a line of their own (1/16 čl. 8, čl. 23 st. (3)); a year broken off at a line end ('popisu stanovništva iz' /
    '1991. godine', 1/16 čl. 64 st. (3)), read as a numbered line, joined back."""
    items, joined = [], []
    for a in articles:
        for k, p in enumerate(a["paragraphs"]):
            for m in DIACRITIC_ITEM.finditer(p):
                items.append(f"{a['article']} {m.group(1).strip()}")
            for m in YEAR_LINE.finditer(p):
                joined.append(f"{a['article']}: {p[max(0, m.start() - 20):m.start()]!r} / {m.group(1)!r}")
            a["paragraphs"][k] = YEAR_LINE.sub(r" \1", DIACRITIC_ITEM.sub(r";\n\1", p))
    return items, joined


CITATION_END = re.compile(r"\b(st|tač|čl)\.$")


def rejoin_citations(articles: list[dict]) -> list[str]:
    """A citation broken at a line end ('… iz st.' / '(1) i (2) ovog člana.', 1/16 čl. 31, 39, 80; 38/18 čl. 110):
    the next line opens with '(1)' and was read as a paragraph or a list line of its own; joined back."""
    joined = []
    for a in articles:
        paragraphs = a["paragraphs"]
        k = 0
        while k < len(paragraphs) - 1:
            if CITATION_END.search(paragraphs[k]) and paragraphs[k + 1].startswith("("):
                joined.append(f"{a['article']}: {paragraphs[k][-25:]!r} / {paragraphs[k + 1][:25]!r}")
                paragraphs[k] = paragraphs[k] + " " + paragraphs.pop(k + 1)
            else:
                k += 1
        for k, p in enumerate(paragraphs):
            lines = p.split("\n")
            m = 0
            while m < len(lines) - 1:
                if CITATION_END.search(lines[m]):
                    joined.append(f"{a['article']}: {lines[m][-25:]!r} / {lines[m + 1][:25]!r}")
                    lines[m] = lines[m] + " " + lines.pop(m + 1)
                else:
                    m += 1
            paragraphs[k] = "\n".join(lines)
    return joined


def move_chapter_titles(articles: list[dict]) -> list[str]:
    """A chapter title the layout step joined to the last paragraph of the article before it (1/16: 'POGLAVLJE IX -
    MEĐUSOBNI ODNOSI …' printed over five lines after čl. 77 st. (3)) becomes the chapter ('part') of the articles
    after it, until the next chapter."""
    moved = []
    for i, a in enumerate(articles):
        last = a["paragraphs"][-1] if a["paragraphs"] else ""
        k = last.find("\nPOGLAVLJE ")
        if k < 0:
            continue
        title = " ".join(last[k + 1:].split("\n"))
        a["paragraphs"][-1] = last[:k]
        old = a.get("part", "").split(" / ")[0]
        for b in articles[i + 1:]:
            parts = b.get("part", "").split(" / ")
            if parts[0] != old:
                break
            b["part"] = " / ".join([title] + parts[1:])
        moved.append(f"{a['article']}: {title}")
    return moved


def amending_text(slug: str, number: str, folder: Path, offline: bool) -> str:
    """The amending act from the line after its title to its signature (or the end of the file), running headers
    dropped, whitespace collapsed; the quotation marks the gazette prints in two forms read as '"'."""
    spec = AMENDING[slug][number]
    key = spec["files"][0]
    lines, hyphens = lines_of(fetch(key, folder, offline), FILES[key]["font"])
    starts = [i for i in range(2, len(lines)) if lines[i] == spec["start"] and lines[i - 2] == "ZAKON"]
    if len(starts) != 1:
        raise SystemExit(f"{slug} {number}: {len(starts)} starts")
    body = lines[starts[0]:]
    if spec["signature"]:
        end = next(i for i, line in enumerate(body) if spec["signature"] in line)
        body = body[:end] + [body[end].split(spec["signature"])[0]]
    body, _ = zdk.resolve_hyphens(body, hyphens, {"title": f"{slug} {number}",
                                  "compounds": AMENDING_COMPOUNDS.get(f"{slug} {number}", ()),
                                  "divided": AMENDING_DIVIDED.get(f"{slug} {number}", ())})
    return normal(" ".join(body))


def normal(text: str) -> str:
    return " ".join(re.sub(r"[“”„\u201f]", '"', text).replace("’", "'").split())


def proposal_text(folder: Path, offline: bool) -> str:
    """The Government's proposal of the 18/26 amending law of the interior law (skupstina.ks.gov.ba), from its čl. 1
    to the signature block before its statement of reasons."""
    lines, hyphens = lines_of(fetch("prijedlog 18/26", folder, offline), None)
    lines, _ = zdk.resolve_hyphens(lines, hyphens, {"title": "prijedlog 18/26", "compounds": AMENDING_COMPOUNDS.get("prijedlog 18/26", ()),
                                                    "divided": AMENDING_DIVIDED.get("prijedlog 18/26", ())})
    start = lines.index("Član 1.")
    end = next(i for i, line in enumerate(lines) if line.startswith("Predsjedavajući Skupštine Kantona Sarajevo"))
    return normal(" ".join(lines[start:end]))


def check_proposal(gazette: str, proposal: str) -> str:
    """The proposal's čl. 1 to the end of what the gazette file prints of the amending law (it stops inside čl. 8)
    must be the gazette text word for word (quotation marks and spaces aside)."""
    g = gazette[gazette.index("Član 1."):]
    for printed, proposed in PROPOSAL_DIFFERS:
        if g.count(printed) != 1 or proposal.count(proposed) != 1:
            raise SystemExit(f"18/26: the known difference {printed!r} / {proposed!r} is not where expected")
        proposal = proposal.replace(proposed, printed)
    words_g, words_p = re.findall(r"[^\W_]+", g), re.findall(r"[^\W_]+", proposal)
    if words_p[:len(words_g)] != words_g:
        k = next(i for i, (a, b) in enumerate(zip(words_g, words_p)) if a != b)
        raise SystemExit(f"18/26: the proposal differs from the gazette at word {k}: {words_g[k-5:k+5]} / {words_p[k-5:k+5]}")
    return (f"the {len(words_g)} words the gazette file prints of it (čl. 1 to the end of page 5, inside čl. 8 tačka b)) "
            f"agree with the proposal word for word except " + "; ".join(f"'{a}' where the proposal has '{b}'"
                                                                       for a, b in PROPOSAL_DIFFERS) + " (čl. 3, the new čl. 18 st. (2))")


# Words the gazette prints otherwise than the Government's proposal, in the part of 18/26 both give.
PROPOSAL_DIFFERS = (("koja djeluje", "koje djeluju"),)


def check_inserted(edits: list[dict], texts: dict[str, str]) -> None:
    """Every text an edit inserts is in the amending act it names; an edit taken from the 2026 proposal says so
    ("source": "prijedlog") and is checked against the proposal's text."""
    for edit in edits:
        key = "prijedlog 18/26" if edit.get("source") == "prijedlog" else edit["by"].split()[0]
        for words in usk.inserted(edit):
            if normal(words) not in texts[key]:
                raise SystemExit(f"edit {edit['by']} {edit.get('article')}: {words[:80]!r} not in the text of {key}")


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    articles, report = act_articles(fetch(act["file"], folder, offline), act, FILES[act["file"]]["font"])
    base_count = count_articles(articles)
    texts = {n: amending_text(slug, n, folder, offline) for n in act["amendments"]}
    checked = None
    if slug == "zakon-o-unutrasnjim-poslovima-kantona-sarajevo":
        texts["prijedlog 18/26"] = proposal_text(folder, offline)
        checked = check_proposal(texts["18/26"], texts["prijedlog 18/26"])
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    edits = json.loads(edits_path.read_text(encoding="utf8")) if edits_path.exists() else []
    check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    # An article an amending law deletes without renumbering ('Član 130a. briše se.', 39/20 čl. 25) stays as an empty
    # entry under meta.json "repealed", its words checked in the amending law's text (as zdk_internal_affairs.py does).
    repealed = {}
    for edit in edits:
        if edit["op"] == "repeal":
            footnote = f"Član {edit['article'].split()[1]}. briše se."
            if footnote not in texts[edit["by"].split()[0]]:
                raise SystemExit(f"{slug}: {footnote!r} not in the text of {edit['by'].split()[0]}")
            repealed[edit["article"]] = {"by": edit["by"], "footnote": footnote}
    problems = check_sequence([a if a["paragraphs"] or a["article"] not in repealed else {**a, "paragraphs": ["-"]}
                               for a in articles])
    if problems:
        raise SystemExit(f"{slug}: after the amendments: {problems[:5]}")
    print(f"{slug}: {base_count} articles in the base text, {count_articles(articles)} after {len(log)} edits; "
          f"joined {len(report['joined'])}" + (f"; {checked}" if checked else ""))
    write(slug, act, articles, report, log, checked, repealed)
    return 0


def write(slug, act, articles, report, log, checked, repealed=None) -> None:
    folder = ROOT / "corpus" / JURISDICTION / slug
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join([act["file"]] + act["amendments"]),
        "source_urls": sorted({FILES[k]["url"] for k in act["sources"]}),
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": NOTES.get(slug, []) + [
            "Text as extracted (scripts/corpus/ks_internal_affairs.py): " + TEXT_NOTES.get(act["file"], ""),
            f"Lines rejoined where the layout step broke a paragraph at a column or page end or inside a citation "
            f"({len(report['joined'])}): " + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends were read as word divisions and dropped (" + ", ".join(
                sorted(set(sum(report["hyphens"].values(), [])))) + "); the act prints no compound broken at a line end.",
        ] + ([f"Article titles printed on the line of the text, moved to the heading: " + ", ".join(report["headings"]) + "."]
             if report["headings"] else [])
          + ([f"List items with a diacritic label printed on a line of their own but read by the layout step "
              f"onto the line before, put back on a line of their own: " + ", ".join(report["items"]) + "."]
             if report["items"] else [])
          + ([f"A chapter title the layout step joined to the article before it, made the chapter of the articles after it: "
              + "; ".join(report["chapters"]) + "."] if report["chapters"] else [])
          + AMENDMENT_NOTES.get(slug, []) + (["The 2026 proposal against the gazette: " + checked + "."] if checked else [])
          + (["Edits applied: " + "; ".join(log) + "."] if log else []),
    }
    if repealed:
        meta["repealed"] = repealed
    meta.update(EXTRA.get(slug, {}))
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

ZUP = "zakon-o-unutrasnjim-poslovima-kantona-sarajevo"
ZPS = "zakon-o-policijskim-sluzbenicima-kantona-sarajevo"
MUP_LIST = ("the Ministry of Internal Affairs of Kanton Sarajevo (Ministarstvo unutrašnjih poslova Kantona Sarajevo), "
            "list 'Propisi MUP' (https://mup.ks.gov.ba/propisi_svi, 15 pages, read 2026-12-21)")
IN_FORCE = ("Entry into force of the amending laws (their final articles, counted from the issue dates of the act lists on "
            "sluzbenilist.ba): 26/19 (27. 6. 2019), 'osmog dana od dana objavljivanja': 5. 7. 2019; 39/20 (1. 10. 2020), "
            "the eighth day: 9. 10. 2020; 18/26 (7. 5. 2026), the eighth day: 15. 5. 2026.")
NOTES = {
    ZUP: [
        "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo adopted it on 29. 12. 2015 and "
        "published it in Službene novine Kantona Sarajevo 1/16 of 7. 1. 2016 (Broj 01-02-33323/15), with the amending laws "
        "26/19 (adopted 19. 6. 2019, Broj 01-02-24857/19), 31/19 (adopted 24. 7. 2019, Broj 01-02-29256/19), 39/20 (adopted "
        "28. 9. 2020, Broj 01-02-37667/20) and 18/26 (adopted 5. 5. 2026 at the 30th working session, Broj 01-02-24418/26) "
        "applied by scripts/corpus/amend.py from scripts/corpus/amendments/canton-sarajevo-zakon-o-unutrasnjim-poslovima-"
        "kantona-sarajevo.json (MH-224), each inserted text checked word for word against the amending law's text. 18/26 "
        "čl. 1 cites the law as 'br. 1/16, 26/19, 31/19 i 39/20'. 39/20 čl. 13 and 18/26 čl. 17 authorise the Assembly's "
        "Zakonodavno-pravna komisija to establish a consolidated text; none was published (act lists to 50/26).",
        "18/26 (Zakon o izmjenama i dopunama Zakona o unutrašnjim poslovima Kantona Sarajevo, 18 articles): the only free copy "
        "of the gazette pages found holds its čl. 1 to the middle of čl. 8 (pages 1–5 of 18/26, the file the Ministry posted "
        "for the police officials law's amending law, read from the Wayback Machine; the Ministry's own file of this law "
        "answers 404 and was not archived). The rest, čl. 8 tačka b) from 'stepen stručne spreme' on to čl. 18, is taken "
        "from the Government's proposal (Prijedlog Zakona o izmjenama i dopunama Zakona o unutrašnjim poslovima Kantona "
        "Sarajevo, April 2026, on the Assembly's site), which the Assembly adopted on 5. 5. 2026: the edits taken from it "
        "carry \"source\": \"prijedlog\" and a note in the edit list, and the norms on those provisions say 'text of the "
        "Government's proposal; the gazette page was not read' (čl. 27 st. (1) tačka b), čl. 34 st. (8), čl. 35 tačka c) "
        "and the deletion of tačka h), čl. 43 st. (2), čl. 44 st. (3), čl. 61 st. (7), čl. 64 st. (4) tačka b), čl. 71). "
        "Where both texts exist the gazette differs from the proposal in one place (below), so a later reading of the "
        "gazette page may differ in wording.",
        "The Assembly's authentic interpretation of čl. 47 (Autentično tumačenje člana 47. Zakona o unutrašnjim poslovima "
        "Kantona Sarajevo, Službene novine Kantona Sarajevo 6/19, adopted 30. 1. 2019, Broj 01-02-2266-1/19; gazette page "
        "posted by the Ministry) says that the Independent Board's access to all information it deems necessary to assess the "
        "police commissioner's work includes access to and processing of personal and classified data, which it must process "
        "under the Zakon o zaštiti ličnih podataka and the Zakon o zaštiti tajnih podataka; its point 2 makes it an integral "
        "part of the law. It is not written into the text; the norms of čl. 47 carry it as a condition.",
        "Entry into force: 1/16 čl. 99 (the eighth day after publication); the amending laws 26/19 on the eighth day after "
        "27. 6. 2019 (5. 7. 2019), 31/19 'narednog dana' after 1. 8. 2019 (2. 8. 2019), 39/20 on the eighth day after 1. 10. "
        "2020 (9. 10. 2020), 18/26 on the eighth day after 7. 5. 2026 (15. 5. 2026; its čl. 18 read in the proposal). 39/20 "
        "čl. 12 and 18/26 čl. 16 set nine-month deadlines for the bylaws.",
    ],
    ZPS: [
        "No consolidated text: the base is the law as the Assembly of Kanton Sarajevo adopted it on 6. 9. 2018 and published "
        "it in Službene novine Kantona Sarajevo 38/18 of 13. 9. 2018 (Broj 01-02-31665/18), with the amending laws 26/19 "
        "(adopted 19. 6. 2019, Broj 01-02-24858/19), 39/20 (adopted 28. 9. 2020, Broj 01-02-37666/20) and 18/26 (adopted "
        "5. 5. 2026 at the 30th working session, Broj 01-02-24418/26) applied by scripts/corpus/amend.py from "
        "scripts/corpus/amendments/canton-sarajevo-zakon-o-policijskim-sluzbenicima-kantona-sarajevo.json (MH-224), each "
        "inserted text checked word for word against the amending law's text. 18/26 čl. 1 cites the law as 'br. 38/18, "
        "26/19 i 39/20'. 39/20 čl. 28 and 18/26 čl. 32 authorise the Assembly's Zakonodavno-pravna komisija to establish a "
        "consolidated text; none was published (act lists to 50/26).",
        "38/18 čl. 133 repealed the earlier Zakon o policijskim službenicima Kantona Sarajevo (25/06, 4/08), keeping its pay provisions (čl. 84–96) until a law on the pay of police officers is adopted. čl. 130a, "
        "inserted by 26/19 čl. 21, was deleted by 39/20 čl. 25 ('Član 130a. briše se.') without renumbering: an empty entry "
        "under \"repealed\". 18/26 deleted čl. 126 tačka a) and čl. 127 tačka e) without relettering the items after them.",
        IN_FORCE + " 39/20 čl. 26 and 18/26 čl. 30 set nine-month deadlines for the bylaws; 39/20 čl. 27 and 18/26 čl. 31 keep "
        "proceedings begun before them under the law they began under.",
    ],
}
TEXT_NOTES = {
    "1/16": (
        "the gazette pages of Službene novine Kantona Sarajevo 1/16 posted by " + MUP_LIST + ", row '1/16' "
        "(the issue's pages from the end of the act before the law to the decisions after it). The text layer uses the old "
        "YU font ('CC-TimesRoman' and '-Bold', a Latin face; scripts/corpus/yu_fonts.py: latin-yu): its single-letter code "
        "points ('~' č, '`' ž, '{' š, '}' ć, '|' đ and the capitals '^', '@', '[', ']', '\\\\') are replaced by the letters "
        "they draw; nj, lj and dž are spelled with two letters. Word gaps are read from 0.08 em, as the issue's justified "
        "columns set them tightly. Running headers ('Četvrtak, 7. januara 2016. KANTONA SARAJEVO Broj 1 – Strana 219') are "
        "dropped; the enacting clause above the title and the signature after čl. 99 are left out. čl. 94 prints its title "
        "without brackets ('Podzakonski propisi koje donosi ministar'); it is the heading."),
    "38/18": (
        "the gazette pages of Službene novine Kantona Sarajevo 38/18 posted by " + MUP_LIST + ", row '38/18' "
        "(the whole issue). Old YU font as in 1/16 (latin-yu), decoded the same way; word gaps from 0.08 em. Running "
        "headers and the issue's masthead, which the PDF draws inside čl. 5 ('Godina XXIII – Broj 38', 'Četvrtak, 13. "
        "septembra 2018. godine', 'SARAJEVO ISSN 1512-7052'), are dropped; the enacting clause and the signature are left "
        "out. čl. 89 st. (2) is set so tightly that the text layer has no word gap ('Ocjenaradaseutvrđujerješenjem.'); "
        "written with its spaces, as the page shows them."),
}
AMENDMENT_NOTES = {
    ZUP: [
        "Sources of the amending laws (gazette pages posted by " + MUP_LIST + "): 26/19 in the file of row '26/19' "
        "(zakon_o_unutrasnjim_poslovima_ks_26-19.pdf: the end of the police officials law's amending law, this law's, the "
        "authentic interpretation of another act and decisions); 31/19 in row '31/19' (31-19_0.pdf); 39/20 in row '39/20' "
        "(old YU font up to 2019; 39/20 draws č, Č, ž, Ž, đ on the wrong code points 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ', corrected); "
        "18/26 as said above. Every file's SHA-256 is in the recipe.",
        "Amendment check (2026-12-21, MH-224): the act lists of every issue of Službene novine Kantona Sarajevo 1996–50/26 "
        "(scripts/corpus/gazette_toc.py --gazette ks, 1 308 issues; the issues whose lists are empty and whose PDFs were "
        "not conclusive are named in corpus/sources/canton-sarajevo.md) searched for 'UNUTRAŠNJIM POSLOVIMA', 'UNUTARNJIM "
        "POSLOVIMA' and 'POLICIJSKIM SLU': after 1/16 only the authentic interpretation 6/19 and the amending laws 26/19, "
        "31/19, 39/20 and 18/26 (the earlier hits are the replaced law 9/96 and its amending laws and decisions of the High "
        "Representative, 13/99 … 28/02). The Ministry's list posts 1/16, 26/19, 31/19, 39/20, 18/26 and 6/19.",
    ],
    ZPS: [
        "Sources of the amending laws (gazette pages posted by " + MUP_LIST + "): 26/19 in the file of row '26/19' "
        "(zakon_o_izmjena_i_dopunama_zakona_o_polic.sluzb__0.pdf: a budget law, this law's amending law and the start of the "
        "interior law's); 39/20 in row '39/20' (the issue's first pages: this law's amending law, the interior law's and a "
        "decision; wrong code points 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' corrected); 18/26: the Ministry's file of row '18/26' (pages "
        "1–5 of the issue: the end of the Zakon o nabavljanju, držanju i nošenju oružja i municije, this law's amending law "
        "complete, and čl. 1–8 of the interior law's) answers 404 since late 2026; it was read from the Wayback Machine's "
        "copy of 28. 10. 2026 (" + WAYBACK_18_26 + "). Every file's SHA-256 is in the recipe.",
        "Amendment check (2026-12-21, MH-224): the act lists of every issue of Službene novine Kantona Sarajevo 1996–50/26 "
        "(gazette_toc.py --gazette ks, 1 308 issues; unchecked issues named in corpus/sources/canton-sarajevo.md) searched "
        "for 'POLICIJSKIM SLU': after 38/18 only the amending laws 26/19, 39/20 and 18/26 (the earlier hits are the replaced "
        "law 25/06 and its amending law 4/08). The Ministry's list posts 38/18, 26/19, 39/20 and 18/26.",
    ],
}
EXTRA = {
    ZUP: {"published": {"issue": "1/16", "date": "2016-01-07",
                        "source": "the act list of Službene novine Kantona Sarajevo 1/16 on sluzbenilist.ba (7.1.2016.) and the "
                                  "running header of the gazette pages ('Četvrtak, 7. januara 2016.')"}},
    ZPS: {"published": {"issue": "38/18", "date": "2018-09-13",
                        "source": "the issue's masthead ('Godina XXIII – Broj 38', 'Četvrtak, 13. septembra 2018. godine') and "
                                  "the act list on sluzbenilist.ba (13.9.2018.)"}},
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--lines", help="print the joined lines of one file key")
    parser.add_argument("--dump", action="store_true", help="print the amending acts' texts")
    args = parser.parse_args()
    if args.lines:
        folder = ROOT / "corpus" / JURISDICTION / next(iter(ACTS))
        lines, hyphens = lines_of(fetch(args.lines, folder, args.offline), FILES[args.lines]["font"])
        print("\n".join(lines))
        print("HYPHENS", hyphens, file=sys.stderr)
        return 0
    for slug, act in ACTS.items():
        if args.only not in (None, slug):
            continue
        if args.dump:
            folder = ROOT / "corpus" / JURISDICTION / slug
            for n in act["amendments"]:
                print(f"=== {n}\n" + amending_text(slug, n, folder, args.offline))
            if slug == "zakon-o-unutrasnjim-poslovima-kantona-sarajevo":
                print("=== prijedlog 18/26\n" + proposal_text(folder, args.offline))
            continue
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
