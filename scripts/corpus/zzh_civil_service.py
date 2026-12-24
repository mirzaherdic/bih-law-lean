#!/usr/bin/env python3
"""Ingests the civil service laws and the budget users' pay law of Županija Zapadnohercegovačka (MH-869).

  python3 scripts/corpus/zzh_civil_service.py [--offline] [--dump] [--compare] [SLUG ...]

Three acts; sources, SHA-256 and amendment checks in corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: civil service
laws and budget users' pay law (MH-869)":

  * Zakon o državnim službenicima u tijelima državne službe u ŽZH: 16/08 with 7/09, 8/12 and 8/13 (no consolidated text).
    The Ministry of Finance posts a clean text of the law as sent to the Assembly in 2008; where it differs from the
    gazette (GAZETTE: each place read in the two copies of the gazette pages, of the inspection administration and of the
    Ministry of Justice) the gazette's words are taken. The amending laws are applied by amend.py; every word an edit
    inserts is looked for in the amending law's own text layer (READ: the words that layer misreads, read on the page).
    --compare lists the words in which the finished base text differs from the inspection administration's copy.
  * Zakon o namještenicima u tijelima državne službe u ŽZH: the official consolidated text ('pročišćeni tekst') of 6/21.
  * Zakon o plaćama i naknadama korisnika Proračuna ŽZH: 14/26 (item 519), as published. Its five pay tables are written
    out here (TABLES), one line per grade, cells joined by ' | '; the words of each are checked against the page's.

The gazette's pages are read by zzh_gazette.rows and assembled by assemble(): bold 'Članak N.' starts an article, the
bold lines under it are its title, 'POGLAVLJE …' / 'IV. …' a division and 'Odjeljak …' / '1. …' a section; '(N)' starts a
paragraph when it carries the next number and stands at the first-line indent (or the page has one column), 'a)' an
item; every other line continues the one before. A line-end hyphen is kept only for the compounds in HYPHENS.
"""
import argparse
import datetime as dt
import difflib
import hashlib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import pdf_text  # noqa: E402
import zzh_gazette  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT, check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
CIVIL = "zakon-o-drzavnim-sluzbenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj"
EMPLOYEES = "zakon-o-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-zapadnohercegovackoj"
PAY = "zakon-o-placama-i-naknadama-korisnika-proracuna-zupanije-zapadnohercegovacke"

FILES = {   # name: (URL, SHA-256)
    "drzavni-sluzbenici-2008-mf.pdf": (
        "https://mfzzh.gov.ba/wp-content/uploads/2026/10/zakon-drzavni-sluzbenici-zzh-2008.pdf",
        "202350d43d14626992eb258b82284fd5297dca6e21d7b18171c1d7cf1ea51f0b"),
    "nn-zzh-16-2008-uip.pdf": (
        "https://uip-zzh.com/files/zakoni/dodatni/16-08-x.pdf",
        "3dc8e59cb3d9bfd60a75fb204235c9f817673e43846b8522cfb04bd208c3acf2"),
    "nn-zzh-drzavni-sluzbenici-mp.pdf": (
        "https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-002.pdf",
        "e9f6b89fe865ea67945484327d94938d9bba9b065e0b543227766ba66ae080bb"),
    "nn-zzh-7-2009.pdf": (
        "https://uip-zzh.com/files/zakoni/dodatni/7-09.pdf",
        "69f4d6e44e0f1e2bbd7bb03549e0d3a77644a4232dce590cf271cdc1b2fb47cf"),
    "nn-zzh-8-2012.pdf": (
        "https://uip-zzh.com/files/zakoni/56/8-12-01.pdf",
        "25713d11a4852df913f0b3aaa5a142a6d0602c21e94f4b8178e04feea29f64b9"),
    "nn-zzh-6-2021.pdf": (
        "https://uip-zzh.com/files/zakoni/23/6-21b.pdf",
        "ef6fd79fb5301d24d946b9d1572a12acb879d11efdedb2e260384b45c4ff8858"),
    "nn-zzh-14-2026.pdf": (
        "https://uip-zzh.com/Datoteke/Legislativa/6_20260629_1411_nas-zakon-o-placama-14-26.pdf",
        "ea7c7f4e197df220736ee31aee8d504ec381866f83a7704366fd7c94c40baee1"),
}

# ---------------------------------------------------------------- the 2008 law

NO_HEADING = {81, 82, 83, 84, 87, 88}
# Lines the Ministry's file breaks inside a sentence (start of the second line): joined with a space.
BROKEN = ("a) ovog Zakona, u istomu", "1. točka b) ovog Zakona, a vrši", "26. ovog Zakona, a ako takva",
          "17. stavak 5. ovog Zakona;", "Odbor za prizive).", "Zakonu o državnoj službi u Federaciji",
          "28. ovog Zakona radni odnos prestaje", "29/03, 23/04, 39/04", "OCJENA RADA I UNAPREĐENJE")
# Paragraphs printed without a number inside a numbered one: a new line of it.
CONTINUED = ("Rukovoditelj tijela državne službe u suradnji sa nadležnim izbornim",
             "Državni službenik ravnopravno surađuje", "Svi državni službenici imaju:",
             "Državni službenik može uložiti priziv Odboru", "Interni natječaj sadrži naziv",
             "Postupak pred sudom može se pokrenuti", "Radni staž osiguranja Koeficijent")
# Where the gazette (16/08) has other words than the Ministry's file: article, the file's words, the gazette's.
GAZETTE = [
    ("čl. 4", "profesionalne nepristrasnosti", "profesionalne nepristranosti"),
    ("čl. 5", "zamjenici općinskog pravobranitelja nisu državni službenici i njihov radno-pravni",
     "zamjenici općinskog pravobranitelja nisu državni službenici i njihov radnopravni"),
    ("čl. 5", "gradonačelnici nisu državni službenici i njihov radnopravni",
     "gradonačelnici nisu državni službenici i njihov radno-pravni"),
    ("čl. 76", "u svezi radnopravnog statusa", "u svezi radno-pravnog statusa"),
    ("čl. 18", "\na) na stalni", "\nc) na stalni"), ("čl. 18", "\nb) na odsustvo", "\nd) na odsustvo"),
    ("čl. 18", "\nc) da bude", "\ne) da bude"), ("čl. 18", "\nd) na plaću", "\nf) na plaću"),
    ("čl. 18", "\ne) na podršku", "\ng) na podršku"), ("čl. 18", "\nf) na zaštitu", "\nh) na zaštitu"),
    ("čl. 18", "\ng) da se", "\ni) da se"), ("čl. 18", "\nh) da osnuje", "\nj) da osnuje"),
    ("čl. 18", "\ni) na štrajk", "\nk) na štrajk"),
    ("čl. 18", "profesionalno udruženje, sukladno zakonu;", "profesionalno udruženje, sukladno zakonu."),
    ("čl. 19", "državnom službeniku privremeno prestaje", "državnom službeniku prestaje"),
    ("čl. 42", "za obavljanje izvanrednih,", "za obavljanje vanrednih,"),
    ("čl. 44", "tijela državne službe, a općinsko i gradsko vijeće za državne službenike općine odnosno grada, sukladno",
     "tijela državne službe, sukladno"),
    ("čl. 44", "utvrđenim u članku 6. stavak 1.", "utvrđena u članku 6. stavak 1."),
]
AMENDMENTS = {"7/09": ("nn-zzh-7-2009.pdf", "O IZMJENI ZAKONA O DRŽAVNIM", "Broj: 01-XXIV-278/09"),
              "8/12": ("nn-zzh-8-2012.pdf", "O IZMJENAMA ZAKONA", None),
              "8/13": ("nn-zzh-drzavni-sluzbenici-mp.pdf", "O IZMJENAMA I DOPUNAMA ZAKONA", "ZAKON O ŠUMAMA")}
READ: set[str] = set()   # words of the edits that the amending laws' text layers misread, read on the page

# ---------------------------------------------------------------- the pages of 6/21 and 14/26

ITEM = re.compile(r"^([a-zčćđšž]{1,2}\))\s*(\S.*)$")
NUMBER = re.compile(r"^\((\d+)\)$")
HYPHENS = {EMPLOYEES: ("informativno-dokumentacijske",), PAY: ()}
UNLABELLED = "za glavne županijske inspektore i županijske inspektore"   # 14/26 čl. 26 st. (1): its one item, no label
ONE_COLUMN = {EMPLOYEES: (), PAY: (4, 6, 7, 8, 12, 13)}
HEAD = "Platni razred | Radno mjesto | Koeficijent"
TABLES = {
    "čl. 10": [HEAD,
               "I. | - Predsjednik Skupštine, - Predsjednik Vlade. | 9,80",
               "II. | - Dopredsjednik Vlade | 9,50",
               "III. | - Ministri | 9,00",
               "IV. | - Pravobranitelj | 7,60",
               "V. | - Zamjenik pravobranitelja - Dopredsjednik Skupštine, - Zamjenik predsjednika Skupštine | 7,00",
               "VI. | - Ravnatelj Županijskog zavoda za pravnu pomoć - Predsjednik kluba u Skupštini - Predsjednik "
               "radnog tijela u Skupštini - Zamjenik predsjednika radnog tijela u Skupštini | 6,20",
               "VII. | - Zastupnik | 6,00",
               "VIII. | - Branitelj Županijskog zavoda za pravnu pomoć | 5,70",
               "IX. | - Savjetnik predsjednika Skupštine, - Savjetnik zamjenika predsjednika Skupštine, - Savjetnik "
               "predsjednika Vlade, - Savjetnik ministra, - Savjetnik rukovoditelja samostalne uprave i samostalne "
               "upravne organizacije. | 5,50"],
    "čl. 23": [HEAD,
               "I. | - Tajnik Skupštine, - Tajnik Vlade. | 6,50",
               "II. | - Rukovoditelj samostalne županijske uprave i samostalne županijske upravne organizacije, - "
               "Rukovoditelj ureda i službe koju osniva Vlada, - Tajnik ministarstva, - Tajnik Općinskog suda, -Tajnik "
               "Županijskog suda, - Tajnik Županijskog tužiteljstva, - Tajnik samostalne županijske uprave. | 6,20",
               "III. | - Pomoćnik ministra, - Pomoćnik ravnatelja samostalne županijske uprave, - Rukovoditelj "
               "temeljne ustrojbene jedinice pravosudnog tijela, -Šef zemljišno – knjižnog ureda, - Tajnik samostalne "
               "županijske upravne organizacije, | 5,70",
               "IV. | - Ravnatelj županijske uprave i županijske upravne organizacije koja se nalazi u sastavu "
               "županijskog ministarstva, - Glavni županijski inspektor, - Pomoćnik tajnika Vlade, - Pomoćnik tajnika "
               "Skupštine, - Pomoćnici rukovoditelja u uredima i službama koje osniva Vlada, Pomoćnik ravnatelja "
               "samostalne županijske upravne organizacije. | 5,20",
               "V. | - Pomoćnik ravnatelja županijske uprave i županijske upravne organizacije koja se nalazi u "
               "sastavu županijskog ministarstva | 4,85",
               "VI. | - Šef unutarnje ustrojbene jedinice | 4,50",
               "VII. | - Županijski inspektor | 4,30",
               "VIII. | - Stručni savjetnik | 4,10",
               "IX. | - Viši stručni suradnik | 3,90",
               "X. | - Stručni suradnik | 3,70"],
    "čl. 24": [HEAD,
               "I. | Šef unutarnje ustrojbene jedinice (VŠS) | 3,20",
               "II. | Viši samostalni referent (VŠS) | 3,10",
               "III. | Samostalni referent(VŠS) | 3,00",
               "IV. | Šef unutarnje ustrojbene jedinice (SSS) | 2,80",
               "V. | Viši referent (SSS) i VKV radnik | 2,70",
               "VI. | Referent (SSS) i KV radnik III i IV stupnja | 2,60",
               "VII. | Pomoćni radnik i nekvalificirani radnik (NK radnik) | 1,85"],
    "čl. 47": [HEAD,
               "I. | Ravnatelj | VSS - VII/1., drugi ciklus visokog obrazovanja – magistar struke; VŠS- VI/1. | 5,20",
               "II. | Pomoćnik ravnatelja | VSS - VII/1., drugi ciklus visokog obrazovanja – magistar struke | 4,40",
               "III. | Učitelj | VSS VII/1, drugi ciklus visokog obrazovanja – magistar struke; VŠS- VI/1 | 4,30",
               "IV. | Pedagog, psiholog, defektolog, edukacijski rehabilitator, logoped, socijalni radnik, knjižničar, "
               "tajnik | VSS-VII/1 drugi ciklus visokog obrazovanja- magistar struke | 4,30",
               "V. | Računovođa, koordinator za e-maticu, pomoćnik u nastavi | VSS-VII/1 drugi ciklus visokog "
               "obrazovanja- magistar struke | 4,20",
               "VI. | Pomoćnik ravnatelja | VŠS - VI/1 | 3,90",
               "VII. | Knjižničar, tajnik | VŠS- VI/1 | 3,80",
               "VIII. | Pomoćnik u nastavi, računovođa, koordinator za e-maticu | VŠS- VI/1 | 3,70",
               "IX. | Računovođa, tajnik, koordinator za e-maticu | IV/1 | 3,20",
               "X. | Domar, ložač, portir, noćni čuvar | VKV (V/1), VKV, SSS/KV, PK/NSS | 2,60",
               "XI. | Spremačice | NK/NSS | 2,30"],
    "čl. 48": [HEAD,
               "I. | Ravnatelj | Visoka stručna sprema – VII/1., Drugi ciklus visokog obrazovanja - Magistar | 5,20",
               "II. | Pomoćnik ravnatelja / voditelj smjene | Visoka stručna sprema – VII/1., Drugi ciklus visokog "
               "obrazovanja - Magistar | 4,60",
               "III. | Nastavnik | Visoka stručna sprema – VII/1., Drugi ciklus visokog obrazovanja - Magistar | 4,50",
               "IV. | Pedagog, psiholog, defektolog, socijalni radnik, edukacijski rehabilitator, koordinator praktične "
               "nastave, tajnik, knjižničar | Visoka stručna sprema – VII/1., Drugi ciklus visokog obrazovanja – "
               "Magistar | 4,40",
               "V. | Knjigovođa, pomoćnik u nastavi, koordinator za e-maticu | Visoka stručna sprema – VII/1., Drugi "
               "ciklus visokog obrazovanja – Magistar | 4,20",
               "VI. | Tajnik, knjižničar | Viša stručna sprema – VI/1. | 3,80",
               "VII. | Knjigovođa, strukovni učitelj i koordinator za e – maticu | Viša stručna sprema – VI/1. | 3,70",
               "VIII. | Strukovni učitelj, suradnik u nastavi | Visokokvalificirani radnik – V. stupanj | 3,40",
               "IX. | Knjigovođa, tajnik, rizničar, operater na računalu i koordinator za e – maticu | Srednja stručna "
               "sprema – SSS-IV/1. | 3,20",
               "X. | Kućni majstor, domar, ložač, portir, noćni čuvar | VKV (V/1.), SSS/KV, PK/NSS | 2,60",
               "XI. | Spremačice | NK/NSS | 2,30"],
}


def fetch(name: str, slug: str, offline: bool) -> bytes:
    url, sha = FILES[name]
    path = ROOT / "corpus" / JURISDICTION / slug / "raw" / name
    if not (offline and path.exists()):
        req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=120) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != sha:
        raise SystemExit(f"{name}: SHA-256 {digest}, not {sha}: the file changed")
    return data


def lines_of(raw: bytes) -> list[str]:
    """pdf_text's lines; a 'Članak 7.' at the head of a page is no running header."""
    return pdf_text.pdf_lines(raw, protect=ARTICLE)


def base_articles(lines: list[str]) -> list[dict]:
    """The Ministry's text of the 2008 law, line by line."""
    start = lines.index("I. TEMELJNE ODREDBE")
    end = next(i for i in range(start, len(lines)) if lines[i] == "Bosna i Hercegovina")
    joined: list[str] = []
    used = set()
    for ln in lines[start:end]:
        hit = next((b for b in BROKEN if ln.startswith(b)), None)
        if hit:
            joined[-1] += " " + ln
            used.add(hit)
        else:
            joined.append(ln)
    articles: list[dict] = []
    part, want_heading = "", False
    for ln in joined:
        m = re.match(r"^Članak (\d+)\.$", ln)
        if m:
            articles.append({"article": f"čl. {m.group(1)}", "part": part, "paragraphs": []})
            want_heading = int(m.group(1)) not in NO_HEADING
            continue
        if re.match(r"^[IVX]+(\.| –) [A-ZČĆĐŠŽ, ]+$", ln):
            part = ln
            continue
        a = articles[-1]
        if want_heading:
            a["heading"], want_heading = ln, False
            continue
        hit = next((c for c in CONTINUED if ln.startswith(c)), None)
        if hit:
            used.add(hit)
        if hit or re.match(r"^([a-z]|\d)\) ", ln):
            a["paragraphs"][-1] += "\n" + ln
        elif re.match(r"^\d+\.? ", ln) or not a["paragraphs"]:
            a["paragraphs"].append(ln)
        else:
            raise SystemExit(f"{a['article']}: line to place: {ln[:80]!r}")
    if missing := (set(BROKEN) | set(CONTINUED)) - used:
        raise SystemExit(f"not met: {missing}")
    by_id = {a["article"]: a for a in articles}
    for ident, old, new in GAZETTE:
        a = by_id[ident]
        text = "\x00".join(a["paragraphs"])
        if text.count(old) != 1:
            raise SystemExit(f"{ident}: {old!r} found {text.count(old)} times")
        a["paragraphs"] = text.replace(old, new).split("\x00")
    return articles


def words(text: str) -> list[str]:
    return re.findall(r"\w+", text.replace("ñ", "đ").replace("Ñ", "Đ"))


def compare(articles: list[dict], other: str) -> None:
    mine = words("\n".join(f"{a.get('heading', '')}\n" + "\n".join(a["paragraphs"]) for a in articles))
    theirs = words(re.sub(r"(?m)^Članak \d+\.$", "", other))
    for tag, i, j, k, m in difflib.SequenceMatcher(None, mine, theirs, autojunk=False).get_opcodes():
        if tag != "equal":
            print(f"{tag}: {' '.join(mine[max(0, i - 3):i])} [{' '.join(mine[i:j])}] ~ [{' '.join(theirs[k:m])}]")


def check_edits(edits: list[dict], texts: dict[str, str]) -> None:
    """Every word an edit inserts is in the amending law it names (a misread one is in READ)."""
    missing: dict[str, set] = {}
    for e in edits:
        issue = e["by"].split(" čl.")[0]
        known = set(words(texts[issue])) | READ
        pieces = list(e.get("paragraphs", [])) + [e.get("text") or ""]
        if e["op"] == "replace":
            pieces.append(e["new"] if not e["old"].startswith("\n") else "")
            known |= set(words(e["old"]))
        if e["op"] == "insert_article":
            pieces += e["article"]["paragraphs"] + [e["article"].get("heading", "")]
        for w in words("\n".join(pieces)):
            if w not in known:
                missing.setdefault(issue, set()).add(w)
    if missing:
        raise SystemExit(f"words of the edits not in the amending laws: {missing}")


def build_civil(offline: bool, show: bool) -> list[dict]:
    text = lines_of(fetch("drzavni-sluzbenici-2008-mf.pdf", CIVIL, offline))
    articles = base_articles(text)
    if len(articles) != 88:
        raise SystemExit(f"{len(articles)} articles in the base text")
    if show:
        compare(articles, "\n".join(lines_of(fetch("nn-zzh-16-2008-uip.pdf", CIVIL, offline))))
    texts = {}
    for issue, (name, start, end) in AMENDMENTS.items():
        whole = "\n".join(lines_of(fetch(name, CIVIL, offline)))
        i = whole.index(start)
        texts[issue] = whole[i:whole.index(end, i) if end else None]
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{CIVIL}.json").read_text(encoding="utf8"))
    check_edits(edits, texts)
    amend.apply(articles, edits)
    return articles


# ---------------------------------------------------------------- gazette pages

def join(line: str, text: str, slug: str, log: dict) -> str:
    if re.search(r"\w-$", line):
        word = re.search(r"([\w-]+-)$", line).group(1) + re.match(r"\w*", text).group(0)
        if word not in HYPHENS[slug]:
            log["hyphens"].append(word)
        return line + text
    return line + " " + text


def assemble(rows: list, slug: str) -> tuple[list[dict], dict]:
    edges = zzh_gazette.column_edges(rows)
    articles: list[dict] = []
    log: dict[str, list] = {"hyphens": [], "cited": [], "ends": [], "dashes": []}
    titles = {"part": "", "section": ""}
    state, pending = "title", ""
    previous, table = None, None
    for r in rows:
        text = " ".join(r.text.split())
        if table is not None:   # inside a pay table: collect its words until '(2)'
            if r.label == "(2)":
                printed = sorted(words(" ".join(table)))
                mine = sorted(words(" ".join(TABLES[articles[-1]["article"]])))
                if printed != mine:
                    raise SystemExit(f"{articles[-1]['article']}: table words differ: "
                                     f"{[w for w in printed if w not in mine]} {[w for w in mine if w not in printed]}")
                articles[-1]["paragraphs"][-1] += "\n" + "\n".join(TABLES[articles[-1]["article"]])
                table = None
            else:
                table.append(r.full)
                continue
        elif articles and articles[-1]["article"] in TABLES and slug == PAY and r.bold and text.startswith("Platni") \
                and articles[-1]["paragraphs"]:
            table = [text]
            continue
        if r.bold:
            m = zzh_gazette.ARTICLE.match(text)
            if m:
                a = {"article": f"čl. {m.group(1)}{m.group(2)}", "part": titles["part"]}
                if titles["section"]:
                    a["section"] = titles["section"]
                articles.append(a | {"paragraphs": []})
                state = "heading"
            elif state == "heading":
                a = articles[-1]
                a["heading"] = join(a["heading"], text, slug, log) if "heading" in a else text
            elif re.match(r"^(POGLAVLJE [IVX]+|[IVX]+)\.( |$)", text):
                titles.update(part=text, section="")
                state, pending = "title", "part"
            elif re.match(r"^(Odjeljak [A-Z]|\d+)\. ", text):
                titles["section"] = text
                state, pending = "title", "section"
            else:
                titles[pending] = join(titles[pending], text, slug, log)
            previous = None
            continue
        a, state = articles[-1], "body"
        paragraphs, label = a["paragraphs"], r.label
        left, right = edges[(r.page, 0 if (r.label_x or r.x0) < 290 else 1)]
        if not label and (m := ITEM.match(text)):
            label, text = m.groups()
        if label == "-":   # a dash at the start of a wrapped line of an item, printed '–' (both read on the page)
            log["dashes"].append(f"{a['article']}: {text[:40]}")
            text, label = f"– {text}", ""
        if m := NUMBER.match(label):
            last = NUMBER.match(paragraphs[-1].split(" ")[0]) if paragraphs else None
            following = int(m.group(1)) == (int(last.group(1)) if last else 0) + 1
            if not (following and (r.page in ONE_COLUMN[slug] or 10 < r.label_x - left < 18)):
                log["cited"].append(f"{a['article']} x={r.label_x - left:.0f}: {label} {text[:40]}")
                text, label = f"{label} {text}", ""
        if NUMBER.match(label):
            paragraphs.append(f"{label} {text}")
        elif label:
            paragraphs[-1] += f"\n{label} {text}"
        elif not paragraphs:
            paragraphs.append(text)
        elif text.startswith(UNLABELLED):
            paragraphs[-1] += f"\n{text}"
        else:
            if previous is not None and re.search(r"[.:;,]$", previous.text) and previous.x1 < right - 15:
                log["ends"].append(f"{a['article']} p.{r.page} x={r.x0:.0f}/{left:.0f}: {text[:60]}")
            head, sep, tail = paragraphs[-1].rpartition("\n")
            paragraphs[-1] = head + sep + join(tail, text, slug, log)
        previous = r
    return articles, log


def cut(rows: list, slug: str) -> list:
    if slug == EMPLOYEES:
        start = next(i for i, r in enumerate(rows) if r.bold and r.text == "(PROČIŠĆENI TEKST)") + 1
        end = next(i for i, r in enumerate(rows) if r.bold and r.text == "204")
    else:
        start = next(i for i, r in enumerate(rows) if r.bold and r.text == "KORISNIKA PRORAČUNA ŽUPANIJE") + 2
        end = next(i for i in range(start, len(rows)) if rows[i].text.startswith("Broj: 01-02-1-XXVI-668/26"))
        end = max(i for i in range(start, end) if rows[i].text.startswith("Bosna i Hercegovina"))
    return rows[start:end]


def build_gazette(slug: str, offline: bool, show: bool) -> list[dict]:
    name = {EMPLOYEES: "nn-zzh-6-2021.pdf", PAY: "nn-zzh-14-2026.pdf"}[slug]
    articles, log = assemble(cut(zzh_gazette.rows(fetch(name, slug, offline)), slug), slug)
    if show:
        print(json.dumps(log, ensure_ascii=False, indent=1))
    elif log["hyphens"]:
        raise SystemExit(f"line-end hyphens to read on the page: {log['hyphens']}")
    if slug == EMPLOYEES:
        a = next(a for a in articles if a["article"] == "čl. 38")
        if a["paragraphs"] != ["Brisan"]:
            raise SystemExit(f"čl. 38: {a['paragraphs']}")
    return articles


PAY_END_CIVIL = (
    "Pay provisions displaced for the cantonal bodies: the Zakon o plaćama i naknadama korisnika Proračuna Županije "
    "Zapadnohercegovačke (14/26, in corpus/), čl. 57 st. (1) f): 'Danom primjene ovoga Zakona prestaju važiti: … odredbe "
    "Zakona o državnim službenicima … koje se odnose na plaće i naknade državnih službenika u županijskim tijelima državne "
    "službe', applied from 1. 6. 2026 (its čl. 60). It lists no articles and speaks of cantonal bodies only, so the "
    "provisions (chapter V, čl. 43 to 53, and čl. 41 st. 3) stay in the text for the municipal and city bodies and their "
    "norms carry the condition.")
PAY_END_EMPLOYEES = (
    "Pay provisions displaced for the cantonal bodies: the Zakon o plaćama i naknadama korisnika Proračuna Županije "
    "Zapadnohercegovačke (14/26, in corpus/), čl. 57 st. (1) h), ends from 1. 6. 2026 'odredbe Zakona o namještenicima … "
    "koje se odnose na plaće i naknade namještenika u županijskim tijelima državne službe'. It lists no articles and speaks "
    "of cantonal bodies only, so the provisions (chapter VI, čl. 40 to 47) stay in the text for the municipal and city "
    "bodies and their norms carry the condition.")
CHECKED = (
    "Amendment check (2026-12-22, MH-869): {found} The Assembly's session posts after 10. 6. 2026 show no later amending "
    "law (MH-797, sources/canton-zapadnohercegovacki.md). The gazette's own lists need a login and were not read.")

ACTS: dict[str, dict] = {
    CIVIL: {
        "title": "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13",
        "files": ["nn-zzh-drzavni-sluzbenici-mp.pdf", "nn-zzh-16-2008-uip.pdf", "drzavni-sluzbenici-2008-mf.pdf",
                  "nn-zzh-7-2009.pdf", "nn-zzh-8-2012.pdf"],
        "published": {"issue": "16/08", "date": "2008-11-10",
                      "source": "the masthead of the gazette page ('STRANICA 602 - BROJ 16 … PONEDJELJAK, 10. STUDENOG 2008.')"},
        "consolidated": False,
        "repealed": {"čl. 20": {"by": "8/12 čl. 2", "footnote": "Članak 20. briše se."},
                     "čl. 25": {"by": "8/12 čl. 3", "footnote": "Članak 25. briše se."}},
        "notes": [
            "Original text: 16/08 of 10. 11. 2008 (item 593, pp. 602-615; adopted at the Assembly's 18th session, 3. 11. "
            "2008, Broj: 01-XVIII-803/08); in force on the eighth day after publication (čl. 88: 18. 11. 2008). Amended by "
            "7/09 of 30. 4. 2009 (p. 774, Broj: 01-XXIV-278/09; 'narednog dana od dana objave', 1. 5. 2009), 8/12 of 23. 4. "
            "2012 (item 85, p. 134, Broj: 01-02-1-XIV-378/12; eighth day, 1. 5. 2012) and 8/13 of 29. 4. 2013 (item 101, pp. "
            "218-221, Broj: 01-02-1-XXVII-481/13; eighth day, 7. 5. 2013). No official consolidated text was found: the "
            "three laws are applied here (scripts/corpus/amend.py, 35 edits; every inserted word found in the amending law).",
            "Source of the words: two copies of the gazette pages (the canton's Ministry of Justice, a scan with a text layer "
            "of all four issues; the inspection administration, uip-zzh.com, a retyped copy of 16/08 and the amending laws) "
            "and a clean text of the law as sent to the Assembly in 2008, posted by the canton's Ministry of Finance. The "
            "clean text was taken and set to the gazette's words where the two gazette copies agree against it: čl. 4 e) "
            "'nepristranosti' (not 'nepristrasnosti'), čl. 5 st. 2 'radnopravni' and st. 3 'radno-pravni', the letters of čl. "
            "18 st. 1 (below), čl. 19 c) without 'privremeno' before 'prestaje radni odnos', čl. 42 st. 1 'vanrednih', čl. 44 "
            "st. 3 without 'a općinsko i gradsko vijeće za državne službenike općine odnosno grada', čl. 76 'radno-pravnog'. A "
            "comparison of every word with the inspection administration's copy leaves only that copy's reading errors "
            "(zzh_civil_service.py --compare). The inspection administration's file of 8/13 lacks page 219 (čl. 7 to 12); it "
            "was read in the Ministry of Justice's scan.",
            "How the amending laws were read: 8/13 čl. 4 st. (1) reletters the items of čl. 18 st. 1, which 16/08 prints as c) "
            "to k), to a) to i). 8/13 čl. 6 changes the full stop of čl. 27 st. 1 to a comma and adds the exception. 8/13 čl. 8 "
            "changes the reference of čl. 29 to '2.a' and leaves 'stavak' out. 8/13 cites single-paragraph articles by "
            "'stavak (1)' (čl. 28). 8/12 cites the law as '13/08 i 7/9', a misprint for 16/08 and 7/09: it names the law by its "
            "full title, and 8/13 cites it as '16/08, 7/09 i 8/12'. The new čl. 24, 33, 61, 62 and 63 bring headings in brackets.",
            "Provisions of 8/13 that change no text, kept out of the articles: čl. 7 st. (2): 'Osoba sa završenim prvim "
            "ciklusom bolonjskog sustava studiranja koji se vrednuje sa 180 ECTS bodova može se postaviti isključivo, na radno "
            "mjesto stručnog suradnika.'; čl. 17 (Donošenje propisa i općih akata): '(1) Vlada Županije i županijska tijela "
            "uprave koji su ovim Zakonom ovlašteni za donošenje podzakonskih propisa, dužni su te propise donijeti odnosno "
            "postojeće uskladiti u roku od tri mjeseca od dana stupanja na snagu ovog Zakona. (2) Rukovoditelji tijela "
            "državne službe, dužni su u roku od tri mjeseca od dana donošenja propisa iz stava (1) ovog članka uskladiti svoje "
            "pravilnike o unutarnjem ustrojstvu.'; čl. 18, its own entry into force.",
            "References the amending laws left behind (as in the text, not corrected): čl. 36 st. 8 cites čl. 73 for the "
            "appeal against dismissal; čl. 35 st. 5 cites čl. 34 st. 3 for the reserve list, which is in st. 2; čl. 75 st. 5 "
            "and 6 cite its st. 4 for the competition, which is in st. 3; čl. 74 st. 1 still names the 'stegovno povjerenstvo' "
            "(8/13 has the Stegovno vijeće); čl. 62 st. (4) sends the appeal to the 'Povjerenstvo za prizive državne službe', "
            "the temporary body of čl. 84 st. 5, while čl. 21, 33 and 73 name the Odbor za prizive; čl. 59 st. 2 has 'žalbu' "
            "and 'Priziv' for the same remedy.",
            "Printed as published: čl. 2 numbers its first paragraph '1' without a full stop; čl. 7 st. 2 'odgovora'; čl. 27 "
            "st. 2 'na temelju spola o postupku'; čl. 34 st. 3 'tijela držane službe'; čl. 37 st. 1 'u drugomu tijela'; čl. 38 "
            "st. 1 'tijela države službe'; čl. 40 st. 3 c) 'privremeno umirovljenje' after 'prijevremeno' in b); čl. 44 st. 3 "
            "'utvrđena'; čl. 72 'stručnog usavršavanja osposobljavanja'; čl. 74 st. 4 a) 'podliježu svakom preispitivanju'; "
            "čl. 33 'uvijete' and čl. 63 'slijedeće' (8/13). Paragraphs printed without a number after a numbered one or "
            "inside an item (čl. 19 c), 36 st. 1, 6 and 8, 38 st. 2, 74 st. 4 a)) are lines of that paragraph. The table of čl. "
            "78 st. 2 is one line per row. čl. 81 to 84, 87 and 88 have no headings.",
            PAY_END_CIVIL,
            CHECKED.format(found="the inspection administration lists the law with 16/08, 7/09, 8/12 and 8/13, and the Zakon o "
                                 "plaćama i naknadama korisnika Proračuna of 10. 6. 2026 (čl. 57 st. (1) f)) cites the same four "
                                 "issues."),
            "Constitutional Court of FBiH (MH-1152; the Court's old page in the Internet Archive's copy, read "
            "2026-12-24): U-30/08 of 9 February 2010 found the law (16/08) not contrary to the FBiH Constitution: "
            "the canton may regulate the status of its civil servants itself; no provision changed.",
        ],
    },
    EMPLOYEES: {
        "title": "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)",
        "files": ["nn-zzh-6-2021.pdf"],
        "published": {"issue": "6/21", "date": "2021-03-31",
                      "source": "the masthead of the page with the decision ('STRANICA 656 - BROJ 6 … SRIJEDA 31. OŽUJKA 2021.')"},
        "consolidated": True,
        "consolidation": {
            "status": "official",
            "by": "Assembly of Županija Zapadnohercegovačka (its Povjerenstvo za Ustav, Poslovnik i zakonodavstvo)",
            "by_bs": "Povjerenstvo za Ustav, Poslovnik i zakonodavstvo Skupštine Županije Zapadnohercegovačke",
            "label": "PROČIŠĆENI TEKST",
            "evidence": "Official consolidated text (title '(PROČIŠĆENI TEKST)')"},
        "repealed": {"čl. 38": {"by": "6/20 čl. 21", "footnote": "Brisan"}},
        "notes": [
            "Official consolidated text (title '(PROČIŠĆENI TEKST)'): 6/21 of 31. 3. 2021 (item 203, from p. 656; established "
            "by the Assembly's Povjerenstvo za Ustav, Poslovnik i zakonodavstvo on 30. 3. 2021, Broj: 01-01-6-XXI-309-4/21). "
            "It covers the law 16/08 of 10. 11. 2008 (Broj: 01-XVIII-804/08; in force 18. 11. 2008) and its amendments 14/13 of "
            "24. 7. 2013 (in force 1. 8. 2013) and 6/20 of 11. 3. 2020 (in force 19. 3. 2020); čl. 67 lists the three.",
            "Source: the issue's pages 657 to 667 with a text layer (the canton's inspection administration, uip-zzh.com); the "
            "decision on p. 656 and the three laws were read in the scans of the canton's Ministry of Justice "
            "(mpiuzzh.gov.ba). Text as read (scripts/corpus/zzh_civil_service.py): printed lines joined, the line-end hyphen "
            "of 'informativno-dokumentacijske' (čl. 6 st. (2)) kept; '(1)' in čl. 15 st. (2) and '(3)' in čl. 39 st. (4) at a "
            "line's start are citations. čl. 38 is printed 'Brisan'.",
            "Where the consolidated text departs from the amending law 6/20 (read; the consolidated text is kept): čl. 25 st. "
            "(1) cites the list of successful candidates 'iz članka 25. stavak (5)', where 6/20 čl. 12 has '24a. stavak (5)'; čl. "
            "29 st. (1) cites the reserve list 'iz članka 26. stavak (5)', where 6/20 čl. 15 has '25. stavak (5)' (the list is in "
            "čl. 25 st. (5)). As in the laws: čl. 39 st. (4) cites čl. 47 for the severance pay, which čl. 46 "
            "regulates (so already in 16/08); čl. 51 st. (2) and (3) keep the amending law's words about deleted and renumbered articles; čl. 57 "
            "e) punishes taking over an employee without an internal competition, which čl. 22 has allowed since 14/13; čl. 24a st. (4) has 'internog "
            "natječaja' for the public competition of that article; čl. 68 'primjenjuje od dana' (without 'se').",
            PAY_END_EMPLOYEES,
            CHECKED.format(found="the inspection administration lists the law with 6/21 alone, and the Zakon o plaćama i "
                                 "naknadama korisnika Proračuna of 10. 6. 2026 (čl. 57 st. (1) h)) cites '6/21 - pročišćeni tekst' "
                                 "alone."),
        ],
    },
    PAY: {
        "title": "Zakon o plaćama i naknadama korisnika Proračuna Županije Zapadnohercegovačke",
        "gazette": "Narodne novine Županije Zapadnohercegovačke 14/26",
        "files": ["nn-zzh-14-2026.pdf"],
        "published": {"issue": "14/26", "date": "2026-06-10",
                      "source": "the masthead of the issue's pages ('STRANICA 842 - BROJ 14 SRIJEDA 10. LIPNJA 2026.')"},
        "consolidated": False,
        "notes": [
            "The law as the Assembly of Županija Zapadnohercegovačka adopted it at its 26th session on 10. 6. 2026 (Broj: "
            "01-02-1-XXVI-668/26) and published it in 14/26 of the same day (item 519). In force on the eighth day after "
            "publication (18. 6. 2026) and, by its čl. 60, applied from 1. 6. 2026, i.e. from a day before its publication.",
            "Source: the gazette pages 831 to 846 with a text layer, posted by the canton's inspection administration "
            "(uip-zzh.com, 'Legislativa'): the end of the amendments to the budget law, this law, and the start of the police pay "
            "law (item 520). The amended budget law on p. 831 sets the base of čl. 5 at 680,00 KM gross and the point at 1,00 "
            "(1,10 for employees) from the day this law applies (čl. 29 st. (2) of the budget execution law for 2026, in corpus/, "
            "MH-993).",
            "Text as read (scripts/corpus/zzh_civil_service.py): printed lines joined; the pay tables of čl. 10, 23, 24, 47 and "
            "48 are one line per pay grade, the cells joined by ' | ', their words checked against the page's text layer and the "
            "rows of čl. 47 on the page's image. In čl. 47 grades I and III have two cells of qualifications under each other "
            "(joined here by '; ') and one coefficient. '(3)' and '(2)' at a line's start in čl. 55 st. (2) c) are citations.",
            "Printed as published: the heading of čl. 9 without its opening bracket; čl. 2 st. (1) h) closes with a quotation "
            "mark and a full stop; čl. 3 a) 'imaju pravu'; čl. 8 st. (1) 'zavodu za pravnu pomoć'; čl. 26 st. (1) 'posebnih "
            "uvjeta radi iznosi :' with one item without a label; čl. 53 c) cites čl. 20 for the decision on pay, which for civil "
            "servants and employees is in čl. 44; čl. 47 has grades III and IV with the same coefficient (4,30); čl. 53 and 54 "
            "end without a full stop.",
            "What it ends from the day it applies (čl. 57 st. (1)): čl. 31 of the Zakon o unutarnjim poslovima; the pay "
            "provisions, for the cantonal bodies, of the Zakon o državnim službenicima and of the Zakon o namještenicima (all "
            "three in corpus/, each with a note); čl. 125 st. (4) and (5) of the Zakon o organizaciji tijela uprave (in corpus/, "
            "MH-948); čl. 40 of the Zakon o inspekcijama (in corpus/, MH-992); čl. 4 to 23 of the Zakon o pravima izabranih "
            "dužnosnika, nositelja izvršnih funkcija i savjetnika (in corpus/, MH-993); and provisions of laws and decisions "
            "that are not in corpus/ (Zakon o pravobraniteljstvu, Zakon o županijskom Zavodu za pravnu pomoć, Zakon o zaštiti i "
            "spašavanju …). By čl. 57 st. (2) other provisions on the calculation of pay contrary to it end too.",
            CHECKED.format(found="the inspection administration lists the law with 14/26 alone."),
        ],
    },
}


def build(slug: str, offline: bool, show: bool, comparing: bool) -> None:
    act = ACTS[slug]
    articles = build_civil(offline, comparing) if slug == CIVIL else build_gazette(slug, offline, show)
    deleted = act.get("repealed", {})
    if slug == EMPLOYEES:   # 'Brisan': deleted by 6/20 čl. 21 (meta.json "repealed")
        next(a for a in articles if a["article"] == "čl. 38")["paragraphs"] = []
    problems = check_sequence([a for a in articles if a["paragraphs"]] if not deleted else
                              [a if a["paragraphs"] else a | {"paragraphs": ["(brisan)"]} for a in articles])
    if problems or {a["article"] for a in articles if not a["paragraphs"]} != set(deleted):
        raise SystemExit(f"{slug}: {problems}")
    if show:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']} | {a.get('section')}] {a.get('heading')}"] + a["paragraphs"]))
        return
    folder = ROOT / "corpus" / JURISDICTION / slug
    meta = {"title": act["title"], "jurisdiction": JURISDICTION, "rank": "law", "gazette": act["gazette"],
            "source_urls": [FILES[f][0] for f in act["files"]],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": act["consolidated"], "articles": count_articles(articles), "notes": act["notes"],
            "published": act["published"]}
    meta |= {k: act[k] for k in ("consolidation", "repealed") if k in act}
    path = folder / "meta.json"
    if path.exists():
        before = json.loads(path.read_text(encoding="utf8"))
        meta |= {k: before[k] for k in ("norms_partial", "validity") if k in before}
    order = ("article", "part", "section", "heading", "paragraphs")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if k in a}, ensure_ascii=False) + "\n")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{slug}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("slugs", nargs="*", metavar="SLUG", help="default: all three acts")
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles and the assembly's decisions")
    parser.add_argument("--compare", action="store_true", help="the 2008 law: list the words that differ between the copies")
    args = parser.parse_args()
    for slug in args.slugs or ACTS:
        build(slug, args.offline, args.dump, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
