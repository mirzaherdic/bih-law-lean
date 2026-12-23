#!/usr/bin/env python3
"""Ingests the education laws of Kanton 10 / Hercegbosanska županija (roadmap phase 5; MH-229).

  python3 scripts/corpus/hbz_education.py [--offline] [--only SLUG] [--dump SLUG] [--diffs SLUG]

The canton's laws on primary, secondary and higher education, each in its current version
(corpus/sources/canton-10.md, "Kanton 10: education laws (MH-229)"):

  * Zakon o osnovnom školstvu, Narodne novine Hercegbosanske županije 12/04, with the Zakon o izmjenama i dopunama
    Zakona o osnovnom školstvu 12/08 applied by amend.py;
  * Zakon o srednjem školstvu, 12/04, with the Zakon o izmjenama i dopunama zakona o srednjem školstvu 12/08 applied;
  * Zakon o visokom obrazovanju, 9/09, no amending act found.

Sources. The Ministry of Science, Education, Culture and Sport (vladahbz.com, 'Propisi ministarstva') posts the
school laws as the gazette pages of 12/04 (with those of 12/08 after them): 12/04 is a scan (CCITT images) with an
invisible OCR text layer made by Adobe Acrobat that drops most č, ć, đ and misreads many letters. The Government's
gazette archive (vladahbz.com/narodne-novine) has 12/04 as images only, and has 7/04, 12/08 and 9/09 as PDFs with a
real text layer. 7/04 publishes the Decisions of the High Representative 292/04 and 293/04, which enacted both school
laws 'na privremenom temelju, sve dok ga Skupština Kantona 10 ne usvoji u istom obliku'; the Assembly then adopted
them, with changes, in 12/04, the text in force. The recipe

  1. takes each school law's text from 7/04 (pdf_text: diacritics and letters exact), renumbers its articles where
     7/04 prints a number twice ('renumber_from_duplicate'), and applies the readings listed in
     scripts/corpus/hbz_readings/<slug>.json: every place where the 12/04 page differs from 7/04, each read on the
     scan (g4.py renderings), as edits (old -> new);
  2. checks the result against the 12/04 OCR layer: both are tokenised, č/ć/đ folded to c/d (the OCR drops them),
     and aligned (difflib); every difference left must be listed in the file's 'ocr_noise' (OCR misreadings checked on
     the scan: dropped list dashes and words 'i', letters misread, specks read as punctuation), and every listed one
     must still occur, so a changed reading or source stops the run;
  3. splits the text (fetch_act.split_articles, line_paragraphs: the laws number no paragraph and cite them by
     position) and applies the edit list scripts/corpus/amendments/canton-10-<slug>.json of the 12/08 amending
     law, each inserted text checked against that law's text layer, then the repeal by the Zakon o obrazovanju
     odraslih 1/17 čl. 41 (MH-882: REPEAL_WORDS, checked against that act in corpus/, and recorded in meta.json 'repealed');
  4. reads the higher education law from 9/09 (pdf_text), joins the lines its text layer breaks at column ends
     (VO_JOINS, VO_DIVIDED), and splits it.

--dump prints an act's lines before the split; --diffs prints the differences of step 2 that are not listed.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import io
import json
import re
import sys
import urllib.request
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import pypdf  # noqa: E402  (the vendored wheel, put on sys.path by pdf_text)
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-10"
GAZETTE = "Narodne novine Hercegbosanske županije"
SITE = "https://www.vladahbz.com"
MINISTRY = SITE + "/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/"
ARCHIVE = SITE + "/sadrzaj/dokumenti/narodne-novine/"

# Each file read (2026-12-21): its URL and the SHA-256 of the copy.
FILES = {
    "mzpks-zakon-o-osnovnom-skolstvu.pdf": {
        "url": MINISTRY + "Zakon%20o%20osnovnom%20%C5%A1kolstvu.pdf",
        "sha256": "35eaaf170553feb456727e44d262d1864a7362256fdf5e77baf60be3c6fce16c"},
    "mzpks-zakon-o-srednjem-skolstvu.pdf": {
        "url": MINISTRY + "Zakon%20o%20srednjem%20%C5%A1kolstvu.pdf",
        "sha256": "068c2e0bc54abae13d7e2e65c2cc6cef040f5e2c7b29d251a6c6559995cf3eb5"},
    "NN_07_2004.pdf": {"url": ARCHIVE + "2004/NN_07_2004.pdf",
                       "sha256": "514d13f62804477facba428cebbf386b9694b82419e15a90317c65c85c9f3e77"},
    "NN_12_2008.pdf": {"url": ARCHIVE + "2008/NN_12_2008.pdf",
                       "sha256": "fefb6358d0b7801625477965a11b758640823e7098842f3c5623472211e812d9"},
    "NN_09_2009.pdf": {"url": ARCHIVE + "2009/NN_09_2009.pdf",
                       "sha256": "e7bbb938f29102a2451b7ea83720d6cd0d2e679fb7cad400ea41ec0c8ba4e013"},
}

ACTS = {
    "zakon-o-osnovnom-skolstvu": {
        "title": "Zakon o osnovnom školstvu",
        "kind": "school", "scan": "mzpks-zakon-o-osnovnom-skolstvu.pdf",
        "hr_title": "o osnovnom školstvu", "ocr_title": "O OSNOVNOM ŠKOLSTVU", "last": "100",
        "issue": "12/04", "item": None, "date": "2004-12-31", "signature": "Broj: 01-02-146.5/04",
        "masthead": "31. prosinca 2004. NARODNE NOVINE HERCEGBOSANSKE ŽUPANIJE Str. 327 - Broj 12",
        "hr": {"issue": "7/04", "decision": "Odluka Visokog predstavnika broj 292/04", "item": "91"},
        "amendments": [{"issue": "12/08", "item": "325", "file": "NN_12_2008.pdf",
                        "title": "o izmjenama i dopunama Zakona o osnovnom školstvu",
                        "signature": "Broj: 01-02-78.2/08"}],
    },
    "zakon-o-srednjem-skolstvu": {
        "title": "Zakon o srednjem školstvu",
        "kind": "school", "scan": "mzpks-zakon-o-srednjem-skolstvu.pdf",
        "hr_title": "o srednjem školstvu", "ocr_title": "O SREDNJEM ŠKOLSTVU", "last": "119",
        "issue": "12/04", "item": None, "date": "2004-12-31", "signature": "Broj: 01-02-146.5/04",
        "masthead": "31. prosinca 2004. NARODNE NOVINE HERCEGBOSANSKE ŽUPANIJE Str. 343 - Broj 12",
        "hr": {"issue": "7/04", "decision": "Odluka Visokog predstavnika broj 293/04", "item": "93"},
        "amendments": [{"issue": "12/08", "item": "326", "file": "NN_12_2008.pdf",
                        "title": "o izmjenama i dopunama zakona o srednjem školstvu",
                        "signature": "Broj: 01-02-78.3/08"}],
    },
    "zakon-o-visokom-obrazovanju": {
        "title": "Zakon o visokom obrazovanju",
        "kind": "digital", "file": "NN_09_2009.pdf", "hr_title": "o visokom obrazovanju",
        "issue": "9/09", "item": "211", "date": "2009-11-20", "signature": "Broj: 01-02-44.2/09",
        "masthead": "20. studenog 2009. NARODNE NOVINE Str. 331 - Broj 9",
        "amendments": [],
    },
}

# The repeal of the adult education articles (MH-882): the repealing act, its article and its words on the two laws.
REPEAL_ACT = "zakon-o-obrazovanju-odraslih"
REPEAL_BY = "1/17 čl. 41"
REPEAL_WORDS = (
    "Stupanjem na snagu ovoga Zakona stavlja se izvan snage članak 75. i članak 76. Zakona o osnovnom školstvu "
    "(„Narodne novine Hercegbosanske županije”, broj:12/04. i 12/08.), članak 46., članak 47., članak 48. i članak 49. "
    "Zakona o srednjem školstvu („Narodne novine Hercegbosanske županije”, broj: 12/04. i 12/08.)")

FOLD = str.maketrans("čćđČĆĐ", "ccdCCD")
HEADER_LINES = ("HERCEGBOSANSKE ŽUPANIJE", "HERCEGBOSANSKEŽUPANIJE")


def fetch(name: str, offline: bool, slug: str) -> bytes:
    folder = ROOT / "corpus" / JURISDICTION / slug / "raw"
    path = folder / name
    if not offline or not path.exists():
        req = urllib.request.Request(FILES[name]["url"], headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=180) as r:
            data = r.read()
        folder.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != FILES[name]["sha256"]:
        raise SystemExit(f"{name}: SHA-256 {digest}, not {FILES[name]['sha256']}: the file changed")
    return data


def tokens(text: str) -> list[str]:
    return re.findall(r"\w+|[^\w\s]", text)


def cut_act(lines: list[str], title: str, end: str) -> list[str]:
    """The lines after the title line 'ZAKON' + `title` up to the first line starting with `end`."""
    starts = [i for i in range(1, len(lines)) if lines[i].strip() == title and lines[i - 1].strip() == "ZAKON"]
    if len(starts) != 1:
        raise SystemExit(f"{title}: title found {len(starts)} times")
    body = lines[starts[0] + 1:]
    stop = next((i for i, ln in enumerate(body) if ln.startswith(end)), None)
    if stop is None:
        raise SystemExit(f"{title}: no {end!r} after the title")
    return body[:stop]


# --- the school laws: 7/04 text, readings, check against the 12/04 OCR layer -------------------------------------


def renumber(lines: list[str], dup: str | None) -> list[str]:
    """7/04 prints 'Članak <dup>.' twice; 12/04 numbers the second one dup+1 and every later article one higher."""
    if not dup:
        return lines
    out, shift = [], 0
    for ln in lines:
        m = re.match(r"^Članak (\d+)\.$", ln)
        if m:
            n = int(m.group(1))
            if not shift and n == int(dup) and f"Članak {dup}." in out:
                shift = 1
            ln = f"Članak {n + shift}."
        out.append(ln)
    if not shift:
        raise SystemExit(f"no second 'Članak {dup}.' to renumber from")
    return out


def apply_readings(text: str, readings: list[dict]) -> str:
    for r in readings:
        if text.count(r["old"]) != 1:
            raise SystemExit(f"reading {r['old'][:60]!r}: found {text.count(r['old'])} times, not once")
        text = text.replace(r["old"], r["new"])
    return text


def ocr_lines(raw: bytes, title: str, last: str) -> list[str]:
    """The 12/04 OCR layer as lines, column by column (each page's right column starts at the leftmost x shared
    by three or more lines in the middle of the page), pieces on one baseline joined; running headers left out."""
    reader = pypdf.PdfReader(io.BytesIO(raw))
    out = []
    for pi, (bottom, top, lines) in enumerate(pdf_text.page_lines(raw)):
        width = float(reader.pages[pi].mediabox.width)
        body = [ln for ln in lines if ln.y <= top - 60 and ln.text.strip() not in HEADER_LINES]
        margins = Counter(round(ln.x0 / 4) * 4 for ln in body if 0.38 * width < ln.x0 < 0.6 * width)
        split = min([k for k, v in margins.items() if v >= 3] or [width / 2]) - 8
        rows: dict = {}
        for ln in body:
            col = 0 if ln.x0 < split else 1
            key = next((k for k in rows if k[0] == col and abs(k[1] - ln.y) < 3), None)
            rows.setdefault(key or (col, ln.y), []).append(ln)
        for (col, y), pieces in sorted(rows.items(), key=lambda kv: (kv[0][0], -kv[0][1])):
            out.append(" ".join(p.text for p in sorted(pieces, key=lambda p: p.x0)))
    start = [i for i, ln in enumerate(out) if ln.strip() == title]
    if len(start) != 1:
        raise SystemExit(f"OCR: title {title!r} found {len(start)} times")
    heads = [i for i, ln in enumerate(out) if re.match(rf"^[CČ]lanak {last}\.", ln)]
    end = next(i for i in range(heads[-1], len(out)) if out[i].startswith("Bosna i Hercegovina"))
    return out[start[0] + 1:end]


def residual(text: str, ocr: list[str]) -> list[dict]:
    a, b = tokens(text), tokens(" ".join(ocr))
    sm = difflib.SequenceMatcher(None, [t.translate(FOLD) for t in a], [t.translate(FOLD) for t in b],
                                 autojunk=False)
    return [{"t704": " ".join(a[a1:a2]), "ocr": " ".join(b[b1:b2]), "ctx": " ".join(a[max(0, a1 - 5):a1])}
            for op, a1, a2, b1, b2 in sm.get_opcodes() if op != "equal"]


def school_lines(slug: str, offline: bool, show: bool = False) -> tuple[list[str], dict]:
    act = ACTS[slug]
    data = json.loads((HERE / "hbz_readings" / f"{slug}.json").read_text(encoding="utf8"))
    hr = cut_act(pdf_text.pdf_lines(fetch("NN_07_2004.pdf", offline, slug), ARTICLE), act["hr_title"], "***")
    text = apply_readings("\n".join(renumber(hr, data["renumber_from_duplicate"])), data["readings"])
    left = residual(text, ocr_lines(fetch(act["scan"], offline, slug), act["ocr_title"], act["last"]))
    key = lambda d: (d["t704"], d["ocr"], d["ctx"])  # noqa: E731
    listed = Counter(key(d) for d in data["ocr_noise"])
    found = Counter(key(d) for d in left)
    if show:
        for d in left:
            if key(d) not in listed:
                print(f"[..{d['ctx']}] text={d['t704']!r} OCR={d['ocr']!r}")
        return [], data
    if found != listed:
        new = [k for k in found if found[k] > listed[k]]
        gone = [k for k in listed if listed[k] > found[k]]
        raise SystemExit(f"{slug}: OCR check: {len(new)} differences not listed (first {new[:2]}), "
                         f"{len(gone)} listed ones gone (first {gone[:2]}); see --diffs")
    return text.split("\n"), data


# --- the higher education law: 9/09 --------------------------------------------------------------------------------

# Words divided at a column end that the text layer leaves apart (each 'head-' at a line end, 'tail' next line).
VO_DIVIDED = ["nadlež-nom", "us-pjehu", "knji-ge", "vi-sokoškolskoj", "et-ničko", "predstavnič-kog"]
# Lines the text layer starts on their own that continue the line above: lowercase starts (joined automatically),
# '(3) ovog članka' after '… iz stavka', and the unnumbered sentences inside articles that number their paragraphs.
VO_JOINS = [
    "- R(97)1, Preporuci o pristupu",
    "ISSN).",
    "Natječaj se objavljuje u javnom tisku.",
    "Nakon isteka tog razdoblja visokoškolska ustanova dužna je zaključiti",
    "Statut donosi visokoškolska ustanova, na prijedlog studentskog",
    "Visokoškolska ustanova će jednom godišnje provjeravati status",
    "Odluku o raspodjeli financijskih sredstva donosi",
    "Dva člana povjerenstva i njihove zamjenike iz redova studenata",
    "Studentski pravobranitelj može imati jednog' ili više zamjenika.",
    "Postotak usvojenog znanja, vještina i kompetencija studenta izražava se",
    "Navedeni dužnosnici kojima je istekao mandat",
    "Zakonu, osim ako nisu u suprotnosti",
]


# Article headings the text layer lacks: 'Članak 8.' (the numbers run 7, 9, and the paragraphs start again at (1)).
VO_HEADINGS = [("(1) Visokoškolska ustanova organizira i izvodi studije", "Članak 8.")]


def vo_lines(offline: bool) -> tuple[list[str], dict]:
    raw = fetch(ACTS["zakon-o-visokom-obrazovanju"]["file"], offline, "zakon-o-visokom-obrazovanju")
    lines = cut_act(pdf_text.pdf_lines(raw, ARTICLE), "o visokom obrazovanju", "Bosna i Hercegovina Federacija")
    log = {"joined": [], "divided": []}
    out: list[str] = []
    used = set()
    for ln in lines:
        prev = out[-1] if out else ""
        m = re.search(r"(\w+)-$", prev)
        div = m and re.match(r"\w+", ln) and f"{m.group(1)}-{re.match(r'\w+', ln).group(0)}"
        if div and div in VO_DIVIDED:
            out[-1] = prev[:-1] + ln
            log["divided"].append(div)
            used.add(div)
            continue
        if m and re.match(r"\w+", ln):
            if prev.endswith("umjetničko-") and ln.startswith("nastavno"):
                out[-1] = prev + ln   # a compound: 'umjetničko-nastavno vijeće'
                log["joined"].append(ln[:40])
                continue
            raise SystemExit(f"9/09: undecided hyphen at a line end: {prev[-30:]!r} / {ln[:20]!r}")
        joins = next((j for j in VO_JOINS if ln.startswith(j)), None)
        if re.match(r"\(\d+\) ovog", ln) and re.search(r"(stavka|stavku|stavkom|stavak|st\.)$", prev):
            joins = "(N) ovog članka"   # '… iz stavka' / '(3) ovog članka …': the citation runs on
            used.add(joins)
        if out and (joins or re.match(r"[a-zčćđšž]", ln) and not re.match(r"[a-zčćđšž]{1,2}\) ", ln)):
            out[-1] = prev + " " + ln
            log["joined"].append(ln[:40])
            if joins:
                used.add(joins)
            continue
        out.append(ln)
    for start, heading in VO_HEADINGS:
        at = [i for i, ln in enumerate(out) if ln.startswith(start)]
        if len(at) != 1 or out[at[0] - 1] == heading:
            raise SystemExit(f"9/09: heading {heading!r}: {len(at)} places")
        out.insert(at[0], heading)
    missing = [j for j in VO_JOINS + VO_DIVIDED + ["(N) ovog članka"] if j not in used]
    if missing:
        raise SystemExit(f"9/09: joins not used: {missing}")
    return out, log


# --- amending acts -----------------------------------------------------------------------------------------------

QUOTES = re.compile(r"[„“”\"˝’‘']|,,")


def bare(text: str) -> str:
    return re.sub(r"\s+", "", QUOTES.sub("", text))


def amending_text(raw: bytes, amendment: dict) -> str:
    lines = pdf_text.pdf_lines(raw, ARTICLE)
    text = re.sub(r"\s+", " ", "\n".join(lines))
    start = text.find(amendment["title"])
    end = text.find(amendment["signature"], start)
    if start < 0 or end < 0:
        raise SystemExit(f"{amendment['issue']}: amending law not found")
    return text[start:end]


def added(old: str, new: str) -> str:
    a, b = old.split(" "), new.split(" ")
    i = 0
    while i < min(len(a), len(b)) and a[i] == b[i]:
        i += 1
    j = 0
    while j < min(len(a), len(b)) - i and a[-1 - j] == b[-1 - j]:
        j += 1
    return " ".join(b[i:len(b) - j])


def check_inserted(edits: list[dict], texts: dict) -> None:
    """Every text an edit inserts is in the amending act it names (whitespace and quotation marks aside); an edit
    marked 'unquoted' writes what the amending act states in other words (a renumbering, a case form)."""
    for e in edits:
        if e.get("unquoted") or e["op"] in ("delete_article", "renumber_article", "delete_paragraph", "repeal"):
            continue
        source = bare(texts[e["by"].split(" čl.")[0]])
        pieces = [added(e["old"], e["new"]) if e["op"] == "replace" else None, e.get("text")] \
            + list(e.get("paragraphs", []))
        for piece in pieces:
            for chunk in (piece or "").split("\n"):
                if bare(chunk) and bare(chunk) not in source:
                    raise SystemExit(f"{e['by']}: inserted text not in the amending law: {chunk[:80]!r}")


def repealed(edits: list[dict]) -> dict:
    """meta.json 'repealed' for the articles the 'repeal' edits empty; the words must stand in the repealing act."""
    path = ROOT / "corpus" / JURISDICTION / REPEAL_ACT / "articles.jsonl"
    acts = [json.loads(line) for line in path.read_text(encoding="utf8").splitlines()]
    article = REPEAL_BY.split(" ", 1)[1]
    if REPEAL_WORDS not in next(a for a in acts if a["article"] == article)["paragraphs"][0]:
        raise SystemExit(f"{REPEAL_BY}: the words recorded in meta.json 'repealed' are not in {path}")
    out = {}
    for e in (e for e in edits if e["op"] == "repeal"):
        if e["by"] != REPEAL_BY:
            raise SystemExit(f"repeal by {e['by']}: no words recorded")
        first, last = (int(e[k].split()[1]) for k in ("article", "through"))
        for n in range(first, last + 1):
            out[f"čl. {n}"] = {"by": f"{REPEAL_BY} (Zakon o obrazovanju odraslih, {GAZETTE} 1/17 of 31. 1. 2017, in force on "
                                     "the eighth day after publication, its čl. 43: 8. 2. 2017)",
                               "footnote": REPEAL_WORDS, "kind": "act"}
    return out


# --- writing -------------------------------------------------------------------------------------------------------

SOURCE_NOTE = {
    "school": (
        "Source: the gazette pages of 12/04 and 12/08 as the Ministry of Science, Education, Culture and Sport of "
        "Hercegbosanska županija (Ministarstvo znanosti, prosvjete, kulture i športa) posts them ('Propisi "
        "ministarstva', vladahbz.com/sadrzaj/dokumenti/ministarstvo-znanosti-prosvjete-kulture-i-sporta/2021/…): 12/04 "
        "is a scan (CCITT images) with an invisible OCR layer (Adobe Acrobat) that drops most č, ć and đ; 12/08 has a "
        "text layer. The Government's gazette archive (vladahbz.com/narodne-novine) has 12/04 as images only and 7/04, "
        "12/08 and 9/09 with a text layer. The text is that of 7/04, where the High Representative's Decision enacted "
        "the law 'na privremenom temelju, sve dok ga Skupština Kantona 10 ne usvoji u istom obliku', with every "
        "difference of the Assembly's 12/04 text read on the 12/04 scan and applied as an edit "
        "(scripts/corpus/hbz_readings/<slug>.json, each with its page); the result is aligned with the 12/04 OCR "
        "layer and each difference left is an OCR misreading listed after it was checked on the scan "
        "(scripts/corpus/hbz_education.py, step 2). Diacritics: where a word of 12/04 matches 7/04 with č, ć, đ folded, "
        "the 7/04 spelling is used (the OCR cannot tell č from ć from c); words 12/04 adds were read on the scan."),
    "digital": (
        "Source: the gazette issue 9/09 in the Government's archive (vladahbz.com/sadrzaj/dokumenti/narodne-novine/"
        "2009/NN_09_2009.pdf; the Ministry posts the same pages, made with ABBYY PDF Transformer). The file has a text "
        "layer and no image of the page, so its words are the published text as the file gives it, including slips "
        "of its conversion ('ka1endarom', 'v1jednovanja', 'Gedan)' for '(jedan)'), kept as they stand."),
}

NOTES = {
    "zakon-o-osnovnom-skolstvu": [
        "Printed as published in 12/04 (read on the scan): stray full stops ('razvitka;.', 'razloga. budu', "
        "'Osnovna. škola', 'osnovna škola. se', 'potreba. za', 'osnovnog. obrazovanja', 'za. studente', 'razreda. "
        "koji', 'u roku. od', 'obrazovnim. potrebama. stječu', 'razreda. izvode', 'izabrana. osoba', 'oblika. "
        "usavršavanja'), 'poslovnu-sposobnost', 'Broj učenika 1 razrednih odjela' (čl. 17), 'do 3,49,dovoljan' (čl. 47), "
        "'Odluku a tome' (čl. 36), 'Nastavu od 1. do IX. razreda.' (čl. 66), 'Novčanom kaznom do 500,00 - 2000,00 KM' "
        "(čl. 95). 7/04 numbers two articles 'Članak 62.'; 12/04 numbers them 62 and 63, and every later article one "
        "higher (100 articles).",
        "Hyphens at line ends of 12/04 kept as compounds where the act prints the compound with its hyphen inside a "
        "line: 'odgojno-obrazovnim' (čl. 55), 'obrazovno-odgojnog' and 'obrazovno-odgojnom' (čl. 87, 88).",
        "12/08 is applied by edits that name its articles; it amends by phrases such as 'umjesto riječi … dodaju se "
        "riječi …' and 'mijenja se i glasi' without always quoting the new text: each edit writes what the article "
        "states, and where 12/08 quotes no paragraph number for a new sentence the edit says so in its 'note'. 12/08 "
        "čl. 19 is its own final article (not applied to the text).",
        "Čl. 75 and 76 (part VI, primary schooling of adults) were repealed by the Zakon o obrazovanju odraslih, 1/17 "
        "čl. 41, from 8. 2. 2017 and are kept without text ('repealed'; MH-882). 1/17 čl. 42 lets participants who had "
        "started under the earlier rules finish under them. Čl. 1 st. 3 still counts 'školovanje odraslih osoba' as part of "
        "primary schooling.",
    ],
    "zakon-o-srednjem-skolstvu": [
        "Printed as published in 12/04 (read on the scan; article numbers as amended by 12/08): 'upoznajući i. "
        "uvažavajući druge- i drugačije' (čl. 4), '- gimazje,' (čl. 15), 'Nastavni plani program' (the section title over "
        "čl. 12), 'planovima 1 programima' (čl. 19), 'radi napredovanje' and 'zak1jučnih ocjena' (čl. 70), 'realiziran "
        "ju' (čl. 72), 'ka-tonalnim' ('ka' at a line end, '-tonalnim' at the start of the next, čl. 56), 'stječ pravo' "
        "(čl. 84), '2004.12005.' (čl. 118); čl. 11 prints the paragraph on what the programmes give twice, the first "
        "time with 'sposobnosti rada i nastavnik školovanja'; čl. 72 prints its items b) to d) with the labels shifted "
        "('… strani podržavanje aktivnog sudjelovanja …', 'c) izvješćivanje … o stavovima', 'd) roditeljskog vijeća, "
        "…'). In 12/04, čl. 45 repeated the text of the last paragraph of čl. 44 (now čl. 43); 12/08 čl. 12 replaced it.",
        "12/08 čl. 3 deletes čl. 15 and renumbers čl. 16 to 119 as 15 to 118; its other articles cite the numbers of "
        "12/04 (čl. 21 'Bliži propis o sadržaju i načinu polaganja prijamnog ispita i mature', čl. 45 the repeated "
        "paragraph), so they are applied before the renumbering, and the numbers inside the text (e.g. 'članku 64.' in "
        "the transitional provisions) are kept as printed. 12/08 čl. 32 is its own final article.",
        "Repeal by the Zakon o obrazovanju odraslih, 1/17 čl. 41, from 8. 2. 2017 (MH-882): it names 'članak 46., članak 47., "
        "članak 48. i članak 49.' of this law, cited with 12/04 and 12/08, and is applied as printed to the numbers in force "
        "since 12/08: čl. 46 to 49 are kept without text ('repealed'). The numbers do not fit the purpose: in 12/04 the "
        "part on adult education (III) was čl. 46–49, but 12/08 čl. 3 made it čl. 45–48. Read literally, čl. 45 (what adult "
        "secondary education covers; the Ministry prescribes its conditions) stays in force and čl. 49, the first article of "
        "part IV, on the school's statute, ends. Read by its purpose (the numbers of 12/04), čl. 45–48 end and čl. 49 "
        "stays. No correction of 1/17 was found in the issues to 2025; which reading holds is for a court or the "
        "legislator, so no finding should rest on čl. 45 being in force or on čl. 49 being repealed without saying so.",
        "Čl. 49 before the repeal: 'Temeljni akt srednje škole je statut.' / 'Statut donosi školski odbor, uz prethodnu "
        "suglasnost Ministarstva.' / 'Statutom se uređuju: unutarnje ustrojstvo, način obavljanja djelatnosti, upravljanje "
        "školom, prava i dužnosti učenika i nastavnika, te ostala pitanja važna za rad škole u skladu s ovim Zakonom.' "
        "Čl. 9, 60, 62, 65, 66, 74, 82 and 93 still refer to the statute. 1/17 čl. 42 lets participants who had started under "
        "the earlier rules finish under them.",
    ],
    "zakon-o-visokom-obrazovanju": [
        "The text layer breaks some lines at column ends: a line continuing the one above (a lowercase start, '(3) "
        "ovog članka' after 'iz stavka', and the unnumbered sentences printed on their own line inside articles that "
        "number their paragraphs, and 'ISSN).' after '(ISBN i', listed in the recipe as VO_JOINS) is joined to it, and six words divided at a column "
        "end are joined (VO_DIVIDED). The text layer has no heading 'Članak 8.': the numbers run 7, 9 and the "
        "paragraphs start again at '(1) Visokoškolska ustanova organizira i izvodi studije', where the heading is "
        "restored (VO_HEADINGS). čl. 118 prints its second paragraph '2)'.",
        "Amendment check: the act lists of the issues of 2010–2025 in the Government's archive name no amending act "
        "of this law (corpus/sources/canton-10.md); 2026 issues need a subscription and were not read.",
    ],
}


def write(slug: str, articles: list[dict], log: list[str], extra: list[str], ended: dict) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    numbers = [act["issue"]] + [a["issue"] for a in act["amendments"]]
    if act["kind"] == "school":
        sources = [FILES[act["scan"]]["url"], FILES["NN_07_2004.pdf"]["url"], FILES["NN_12_2008.pdf"]["url"]]
        base = (f"No consolidated text: the base is the law as the Assembly of Hercegbosanska županija adopted it on "
                f"30. 11. 2004 and published it in {act['issue']} ({act['signature']}; the Ministry's pages do not include the "
                f"issue's list of contents, so the item number is not given; masthead "
                f"'{act['masthead']}'), read as described below; the Zakon o izmjenama i dopunama "
                f"{act['amendments'][0]['issue']} (item {act['amendments'][0]['item']}, "
                f"{act['amendments'][0]['signature']}) was applied by scripts/corpus/amend.py from "
                f"scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each inserted text checked against the "
                f"amending law's text layer (edits marked 'unquoted' write what it states without quoting it).")
    else:
        sources = [FILES[act["file"]]["url"]]
        base = (f"The law as the Assembly of Hercegbosanska županija adopted it on 10. 11. 2009 ({act['signature']}) "
                f"and published it in {act['issue']} (item {act['item']}; masthead '{act['masthead']}'); no amending act found.")
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE} " + ", ".join(numbers),
        "source_urls": sources,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [base, SOURCE_NOTE[act["kind"]]] + NOTES[slug] + extra
                 + (["Edits applied: " + "; ".join(log) + "."] if log else []),
        "published": {"issue": act["issue"], "date": act["date"],
                      "source": f"the masthead of the issue's pages ('{act['masthead']}')"},
    }
    if act["kind"] == "school":
        meta["paragraphs_by_position"] = True
    if ended:
        meta["repealed"] = ended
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
    print(f"{slug}: {count_articles(articles)} articles; {len(log)} edits")


def fix_titles(slug: str, articles: list[dict]) -> None:
    """Titles split_articles cannot place: OS prints the section title '3. Pravo djeteta … prava.' with a full
    stop (read as a paragraph of čl. 3); SS prints 'GIMNAZIJE', 'STRUKOVNE ŠKOLE', 'UMJETNIČKE ŠKOLE' under '4. Vrste
    srednjih škola' (read as parts replacing part II)."""
    by_id = {a["article"]: a for a in articles}
    if slug == "zakon-o-osnovnom-skolstvu":
        title = "3. Pravo djeteta na obrazovanje i značaj dječjih prava."
        if by_id["čl. 3"]["paragraphs"][-1] != title:
            raise SystemExit("OS: section title of čl. 4 not found")
        by_id["čl. 3"]["paragraphs"].pop()
        for n in range(4, 8):
            by_id[f"čl. {n}"]["section"] = title
    if slug == "zakon-o-srednjem-skolstvu":
        part = by_id["čl. 16"]["part"]
        for a in articles:
            if a.get("part") in ("GIMNAZIJE", "STRUKOVNE ŠKOLE", "UMJETNIČKE ŠKOLE"):
                sub = a["part"]
                a["part"] = part
                a["section"] = a["section"] if a.get("section") else f"4. Vrste srednjih škola / {sub}"


def build(slug: str, offline: bool, dump: bool = False, diffs: bool = False) -> None:
    act = ACTS[slug]
    if act["kind"] == "school":
        lines, data = school_lines(slug, offline, show=diffs)
        if diffs:
            return
        extra = [f"Readings of 12/04 applied to the 7/04 text: {len(data['readings'])}; OCR misreadings checked and "
                 f"listed: {len(data['ocr_noise'])} (scripts/corpus/hbz_readings/{slug}.json)."]
    else:
        lines, vlog = vo_lines(offline)
        extra = [f"Lines joined: {len(vlog['joined'])}; words joined at a column end: "
                 + ", ".join(vlog["divided"]) + "."]
    if dump:
        print("\n".join(lines))
        return
    articles = split_articles(lines, line_paragraphs=act["kind"] == "school")
    check_sequence(articles)
    fix_titles(slug, articles)
    log: list[str] = []
    ended: dict = {}
    if act["amendments"]:
        texts = {a["issue"]: amending_text(fetch(a["file"], offline, slug), a) for a in act["amendments"]}
        edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{slug}.json").read_text(encoding="utf8"))
        check_inserted(edits, texts)
        log = amend.apply(articles, edits)
        check_sequence(articles)
        ended = repealed(edits)
    write(slug, articles, log, extra, ended)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", choices=sorted(ACTS))
    parser.add_argument("--diffs", choices=sorted(ACTS))
    args = parser.parse_args()
    if args.dump or args.diffs:
        build(args.dump or args.diffs, args.offline, dump=bool(args.dump), diffs=bool(args.diffs))
        return 0
    for slug in ACTS:
        if not args.only or args.only == slug:
            build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
