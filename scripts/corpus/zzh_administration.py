#!/usr/bin/env python3
"""Ingests the law on the organisation of administration bodies of Županija Zapadnohercegovačka (MH-948).

  python3 scripts/corpus/zzh_administration.py [--offline] [--dump] [--compare]

Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj: 9/06 with 6/20 applied (no consolidated text).
Sources, SHA-256 and amendment check: corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: law on the organisation of
administration bodies (MH-948)".

  * 9/06: three copies with a text layer: a retyped one (inspection administration), and two recognised scans of the
    gazette pages (Ministry of Justice, Ministry of Finance). The retyped copy gives the text; FIXES sets it to the
    gazette's words where both scans agree against it. --compare lists the words that still differ from both scans.
  * 6/20: the gazette pages with a text layer, applied by amend.py (scripts/corpus/amendments/…); every word an edit
    inserts is looked for in the amending law.

Paragraphs start where the scanned page indents a line (openings()); '1)', 'a)', '-' start an item, a new line of the
paragraph. The law of 2006 numbers no paragraph and cites them by position; the amending law numbers the ones it writes.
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
import zzh_gazette  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
SLUG = "zakon-o-organizaciji-tijela-uprave-u-zupaniji-zapadnohercegovackoj"
FOLDER = ROOT / "corpus" / JURISDICTION / SLUG

FILES = {   # name: (URL, SHA-256)
    "nn-zzh-9-2006-uip.pdf": ("https://uip-zzh.com/files/zakoni/dodatni/9-06.pdf",
                              "663fde4cbdee231566e90f1daa7c0a996ae1bae4698c45efad8fd368e865f0a4"),
    "nn-zzh-9-2006-6-2020-mp.pdf": ("https://www.mpiuzzh.gov.ba/Dokumenti/ZPP/13022023-zakon-001.pdf",
                                    "9173be0f4116b2d998a0f2fad2ca4591a43789bb31707e7d6c73c84565a7e8b8"),
    "nn-zzh-9-2006-mf.pdf": (
        "https://mfzzh.gov.ba/wp-content/uploads/2026/10/zakon-organizacija-tijela-uprave-zzh-2006.pdf",
        "546a1855925b0adb379163d5634e00904f2fc28848f040cdd7558fecc7463426"),
    "nn-zzh-6-2020.pdf": (
        "https://uip-zzh.com/Datoteke/Legislativa/6_20260513_1456_zakon-o-organizaciji-6-20.pdf",
        "64b4c6004fdc28fb0807f965506104a29ebb6e6471a175633824a9e5e91f5a41"),
}

PART = re.compile(r"^[IVX]+ - [A-ZČĆĐŠŽ]")
SECTION = re.compile(r"^\d\. ?[A-ZČĆĐŠŽ]")
SUBSECTION = re.compile(r"^[a-d]\) [A-ZČĆĐŠŽ]")
ITEM = re.compile(r"^(?:\( ?)?(\d{1,2}\)|[a-e]\)|-) ?(\S.*)$")
# The retyped copy's words and the gazette's (both scans); each is met once
PLAIN_TITLE = "c) Osnivanje općinskih tijela uprave"   # the one title the retyped copy sets in plain type
FIXES: list[tuple[str, str]] = [
    ("tijela -uprave", "tijela uprave"), ("kao.i upravne", "kao i upravne"), ("propjsa", "propisa"),
    ("obrazložiti. ciljeve", "obrazložiti ciljeve"), ("koji se,predlažu", "koji se predlažu"), ("dayati", "davati"),
    ("prikupljaju'na", "prikupljaju na"), ("stavka_1.", "stavka 1."), ("upoznavanja,tih", "upoznavanja tih"),
    ("iz stavka I. ovoga", "iz stavka 1. ovoga"),
    ("4) Poduzimati", "4) poduzimati"), ("predviđene ovim zakonom", "predviđene ovim Zakonom."),
    ("upravnih.i", "upravnih i"),
    ("općinskog tijela uprave s tim", "općinskog tijela uprave, s tim"), ("upravnih upravnih", "upravnih"),
    ("koje, vode", "koje vode"), ("metoda, rada", "metoda rada"), ("nalaze te Uprave", "nalaze te uprave"),
    ("upravmh organizacija", "upravnih organizacija"), ("mogu;se", "mogu se"), ("naleze", "nalaze"),
    ("pravne osobe..", "pravne osobe."), ("okviru ustava zakona", "okviru ustava, zakona"),
    ("stavka .1 ovoga", "stavka 1. ovoga"), ("Ustavu Županije imenovalo", "Ustavu Županije, imenovalo"),
    ("županijske uprave i upravne organizacija upravlja", "županijske uprave i upravne organizacije upravlja"),
    ("iz stavka 1, ovoga", "iz stavka 1. ovoga"), ("postavljana radno", "postavlja na radno"),
    ("županijske upravne organizacije suklađno Zakonu o državnoi",
     "županijske upravne organizacije, sukladno Zakonu o državnoj"),
    ("odnosno Općinski načelnik, sukladno", "odnosno općinski načelnik, sukladno"), ("Rukovodnii", "Rukovodni"),
    ("propisa koje su zaduženi", "propisa za koje su zaduženi"), ("ža to", "za to"),
    ("državnih-službenika", "državnih službenika"), ("organizacijeili", "organizacije ili"),
    ("organizcije", "organizacije"), ("radi,koje", "radi koje"),
    ("poslove. iz stavka 1. ovoga članka, padaju",
     "poslove. Troškovi koji nastanu neposrednim obavljanjem poslova od strane županijskog "
     "tijela uprave, pod uvjetima iz stavka 1. ovoga članka, padaju"),
    ("3) Općinska tijela uprave i upravne organizacije",
     "3) općinska tijela uprave i upravne organizacije odgovorni su općinskom načelniku;"),
    ("i.upravne", "i upravne"), ("predstayljaj u državnu", "predstavljaju državnu"), ("jadnih", "radnih"),
    ("(elaborata i sl:)", "(elaborata i sl.)"), ("namještenika;,", "namještenika;"), ("n,abavku", "nabavku"),
    ("tijela , uprave", "tijela uprave"), ("zemljišteslužbene", "zemljište i službene"),
    ("organizacija,- odlučuju", "organizacija, odlučuju"), ("iskaznicu kojom", "iskaznicu, kojom"),
    ("mpruži", "pruži"), ("nadzor;.", "nadzor;"), ("iz toc.", "iz toč."),
    ("naređuje, donošenjem", "naređuje donošenjem"), ("jješenja", "rješenja"),
    ("federalnom inspektoru a ako", "federalnom inspektoru, a ako"), ("rjcšenjem", "rješenjem"),
    ("pregledima poduzetim", "pregledima i poduzetim"), ("118. ovog. Zakona", "118. ovoga Zakona"),
    ("odnosna gradska", "odnosno gradska"), ("rnaloge", "naloge"), ("stavka2. članka.122.", "stavka 2. članka 122."),
    ("iz članka. 124.", "iz članka 124."), ("administrativnoga izvršenja\n", "administrativnoga izvršenja;\n"),
    ("pomoći, građanima i pravnim osobama u upravmm", "pomoći građanima i pravnim osobama u upravnim"),
    ("pravosuđa Županije,", "pravosuđa Županije."), ("(članak 70, stavak", "(članak 70. stavak"),
    ("inspektor-obvezan", "inspektor obvezan"), ("ukazu županijski Upravni", "ukažu županijski upravni"),
    ("odnosnomu postupku", "odnosno u postupku"), ("javna« poduzeća", "javna poduzeća"), ("tijejima", "tijelima"),
    ("2.000 dd", "2.000 do"), ("rrioraju", "moraju"), ("skižbenik", "službenik"),
    ("ovoga zakona prestaje", "ovoga Zakona prestaje"), ("prijetnja,inspektor", "prijetnja, inspektor"),
]
TITLE_FIXES = [("KOJE . DONOSE", "KOJE DONOSE"), ("OMBUDSMANIMAI", "OMBUDSMANIMA I"), ("III - UREDSKO", "XIII - UREDSKO")]
# Paragraph openings the indents do not give: a new line at the column's edge (čl. 80 cites it as st. 3), a misread word
MISREAD = {"čl. 135": ["Za prekršaj iz stavka 1. ovoga"],
           "čl. 79": ["Ako gradska i općinska tijela uprave ne"], "čl. 119": ["Županijski ministri, svaki"]}
NEW: tuple[str, ...] = ()       # unindented lines that start one


def fetch(name: str, offline: bool) -> bytes:
    url, sha = FILES[name]
    path = FOLDER / "raw" / name
    if not (offline and path.exists()):
        req = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(req, timeout=60) as r:
            data = r.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(data)
    data = path.read_bytes()
    digest = hashlib.sha256(data).hexdigest()
    if digest != sha:
        raise SystemExit(f"{name}: SHA-256 {digest}, not {sha}: the file changed")
    return data


def letters(text: str) -> str:
    """The retyped copy's letters; private-use marks around some spaces are dropped."""
    text = re.sub("[\ue000-\uf8ff]", "", text)
    return " ".join(text.replace("ñ", "đ").replace("ð", "Đ").split())


def uip_rows(raw: bytes) -> list:
    """The retyped copy's lines: its page is taller than the gazette's, so no line is dropped as its header."""
    height, zzh_gazette.HEADER_Y = zzh_gazette.HEADER_Y, 9999.0
    try:
        rows = zzh_gazette.rows(raw)
    finally:
        zzh_gazette.HEADER_Y = height
    return rows


def openings(rows: list) -> dict[str, list[str]]:
    """The first lines of the paragraphs of the 2006 law, by the indent of the scanned page (two columns)."""
    lefts: dict[tuple[int, bool], list[float]] = {}
    for r in rows:
        lefts.setdefault((r.page, (r.label_x or r.x0) > 294), []).append(r.label_x or r.x0)
    out: dict[str, list[str]] = {}
    ident, before = "", ""
    for r in rows:
        if m := re.match(r"^\W*Članak[. ]+(\d+)\.?$", r.text):
            ident = f"čl. {m.group(1)}"
        elif ident:
            xs = sorted(lefts[(r.page, r.x0 > 294)])
            if not r.label and 6 < r.x0 - xs[len(xs) // 4] < 35 and re.match(r"[A-ZČĆĐŠŽ]", r.text) \
                    and re.search(r"[.;:,]$|Županije$", before):
                out.setdefault(ident, []).append(letters(r.text))
        if r.text == "Članak 141.":
            return out
        before = r.text
    raise SystemExit("čl. 141 not found in the scan")


def base_articles(rows: list, starts: dict[str, list[str]]) -> list[dict]:
    start = next(i for i, r in enumerate(rows) if letters(r.text).startswith("I - TEMELJNE ODREDBE"))
    end = next(i for i in range(start, len(rows)) if rows[i].text.startswith("Bosna i Hercegovina"))
    articles: list[dict] = []
    titles = {"part": "", "section": "", "sub": ""}
    last = ""       # the kind of the title line before, for a title set in two lines
    for r in rows[start:end]:
        text = letters(r.full)
        if text in (".", ""):
            continue
        if m := re.match(r"^Članak (\d+)\.$", text):
            a = {"article": f"čl. {m.group(1)}", "part": titles["part"]}
            section = " / ".join(t for t in (titles["section"], titles["sub"]) if t)
            articles.append(a | ({"section": section} if section else {}) | {"paragraphs": [""]})
            last = ""
            continue
        bold = r.bold or last == "part" or text.startswith(PLAIN_TITLE)
        kind = ("part" if PART.match(text) else "sub" if bold and SUBSECTION.match(text)
                else "section" if bold and SECTION.match(text) else "")
        if kind:
            titles[kind] = text
            if kind == "part":
                titles.update(section="", sub="")
            if kind == "section":
                titles["sub"] = ""
            last = kind
            continue
        if last:
            titles[last] += " " + text
            continue
        a = articles[-1]
        if (m := ITEM.match(text)) and a["paragraphs"][0]:
            a["paragraphs"][0] += f"\n{m.group(1)} {m.group(2)}"
        else:
            a["paragraphs"][0] = f"{a['paragraphs'][0]} {text}".strip()
    met = [0] * len(FIXES)
    for a in articles:
        text = a["paragraphs"][0]
        for k, (old, new) in enumerate(FIXES):
            met[k] += text.count(old)
            text = text.replace(old, new)
        at = 1
        found = starts.get(a["article"], [])
        for opening in found[bool(found and text.startswith(found[0][:30])):] + MISREAD.get(a["article"], []):
            if m := re.compile(r"(?<=[.:;,]) " + re.escape(opening[:30])).search(text, at):
                at = m.end()
                text = text[:m.start()] + "\x00" + text[m.start() + 1:]
        a["paragraphs"] = text.split("\x00")
        for kind in ("part", "section"):
            for old, new in TITLE_FIXES:
                if old in a.get(kind, ""):
                    a[kind] = a[kind].replace(old, new)
    if wrong := [(FIXES[k][0], n) for k, n in enumerate(met) if n != 1]:
        raise SystemExit(f"fixes not met once: {wrong}")
    return articles


def words(text: str) -> list[str]:
    return re.findall(r"\w+", text)


def compare(articles: list[dict], offline: bool) -> None:
    """The words of the 2006 text in which both recognised scans differ from it."""
    mine = words("\n".join("\n".join(a["paragraphs"]) for a in articles))
    changes = []
    for name in ("nn-zzh-9-2006-6-2020-mp.pdf", "nn-zzh-9-2006-mf.pdf"):
        rows = zzh_gazette.rows(fetch(name, offline))
        end = next(i for i, r in enumerate(rows) if "01-XXIII-227/06" in r.text)
        theirs = words("\n".join(letters(r.full) for r in rows[:end]))
        changes.append({(i, j): theirs[k:m] for tag, i, j, k, m in
                        difflib.SequenceMatcher(None, mine, theirs, autojunk=False).get_opcodes() if tag != "equal"})
    for (i, j), other in changes[0].items():
        if changes[1].get((i, j)) == other:
            print(f"{' '.join(mine[max(0, i - 3):i])} [{' '.join(mine[i:j])}] ~ [{' '.join(other)}]")


def check_edits(edits: list[dict], law: str) -> None:
    """Every word an edit inserts is in the amending law (or in the words it replaces)."""
    known = set(words(law))
    for e in edits:
        article = e.get("article") if isinstance(e.get("article"), dict) else {}
        new = [e.get("new", ""), e.get("text", ""), *e.get("paragraphs", []), *article.get("paragraphs", []),
               article.get("section", "")]
        if missing := {w for w in words("\n".join(new)) if w not in known} - set(words(e.get("old", ""))) - INFLECTED:
            raise SystemExit(f"{e['by']}: words not in the amending law: {missing}")


# Case forms of the replacements of 6/20 čl. 26, which gives the nominative ('u odgovarajućem licu i padežu')
INFLECTED = {"Rukovodeći", "Rukovodeće", "rukovodećih"}

NOTES = [
    "Original text: 9/06 of 29. 9. 2006 (item 136, from p. 110; adopted at the Assembly's 23rd session, 22. 9. 2006, Broj: "
    "01-XXIII-227/06); in force on the eighth day after publication (čl. 141: 7. 10. 2006). Amended by 6/20 of 11. 3. 2020 "
    "(item 149, pp. 218-220; 15th session, 11. 3. 2020, Broj: 01-02-1-XV-263/20; eighth day, 19. 3. 2020). No official "
    "consolidated text was found: 6/20 is applied here (scripts/corpus/amend.py; every inserted word is in the amending law).",
    "Source of the words: a retyped copy of 9/06 (inspection administration, uip-zzh.com) and two recognised scans of the "
    "gazette pages (Ministry of Justice and Administration, mpiuzzh.gov.ba; Ministry of Finance, mfzzh.gov.ba). The retyped copy was set "
    "to the gazette's words where both scans agree against it (FIXES in scripts/corpus/zzh_administration.py): it misreads letters and "
    "leaves out the start of čl. 80 st. 2 ('Troškovi koji nastanu …') and the end of čl. 83 item 3). The words were compared in the "
    "text layers; the page images were not rendered.",
    "The law of 2006 numbers no paragraph and cites them by position ('stavka 1. ovoga članka'); paragraphs start where the "
    "scanned page indents a line. čl. 79 has a third one at the column's edge, which čl. 80 cites as 'stavka 3. članka 79.'. The "
    "paragraphs 6/20 wrote are numbered '(1)', '(2)', …, so an amended article can mix both (čl. 45, 46, 55, 67, 103, 106).",
    "How 6/20 was read: čl. 8 st. (1) replaces the fifth indent of čl. 59 st. 1 with an item printed '5.'; čl. 9 replaces "
    "'Zakona o državnoj službi' in čl. 60, where the text has 'Zakonu', in all three places in that case; čl. 26 replaces "
    "'rukovodni državni službenici' in every case form and in the title before čl. 59. čl. 21 and 22 "
    "put 'Županijska upravna inspekcija' for the inspector and leave the predicate 'obvezan' (čl. 129, 130 st. 2).",
    "Provisions of 6/20 that change no text, kept out of the articles: čl. 27: 'Gradovi i općine dužni su svoje propise o "
    "upravi uskladiti s odredbama ovoga Zakona u roku od šest mjeseci od dana stupanja na snagu ovoga Zakona.'; čl. 28: '(1) "
    "Ministar pravosuđa i uprave Županije donijeti će pravilnik iz članka 131. stavak (4) u roku od šest mjeseci od dana "
    "stupanja na snagu ovoga Zakona. (2) Danom stupanja na snagu pravilnika iz stavka (1) ovog članka prestaje vrijediti Uredba "
    "o uredskom poslovanju tijela uprave i službi za upravu u Županiji Zapadnohercegovačkoj (…, broj: 11/09 i 1/20).'; čl. 29, "
    "its own entry into force.",
    "Ended: čl. 125 st. (4) and (5) (the inspector's pay supplement of up to 30%). The Zakon o plaćama i naknadama korisnika "
    "Proračuna Županije Zapadnohercegovačke (14/26, in corpus/), čl. 57 st. (1) b): 'Danom primjene ovoga Zakona prestaju "
    "važiti: … odredbe članka 125. stavka (4) i (5) Zakona o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj', "
    "applied from 1. 6. 2026 (its čl. 60). The text stays here and the norms carry the condition.",
    "References as printed, not corrected: čl. 42 st. 2 'članka 43.'; čl. 72 st. 1 sends to čl. 70 st. 1 for the evidence an "
    "official must obtain ex officio, which is in čl. 73 st. 1; čl. 77 st. 3 cites čl. 78 for cooperation; čl. 126 to 130 speak "
    "of the inspector and of the inspection side by side; čl. 135 item 7) cites čl. 94 st. 1 (the media) for the data a legal "
    "person must give, which čl. 93 st. 2 regulates; čl. 136 item 10) cites čl. 91 for the ombudsmen's access, which is in čl. 90.",
    "In all three text layers and kept, though probably misread there: čl. 62 st. 3 and čl. 99 'i si.' (read: 'i sl.'), čl. "
    "72 st. 2 'ako utvrdi daje osnovana' (read: 'da je').",
    "Printed as published: čl. 5 st. 2 'nadležna su da obavljaju'; čl. 48 item 1) ends with a semicolon and item 2) with a full stop; čl. "
    "55 'zato ovlasti'; čl. 67 'uvijeti' and '(2)Vrsta'; čl. 90 st. 3 'ombudsmenu'; čl. 106 'inspektore,podzakonskim'; čl. 131 "
    "'organizacije,gradske' and 'člankai postupak'; čl. 139 'Gradovi i općine i dužni' and 'šest mjeseca'.",
    "Amendment check (2026-12-22, MH-948): the Ministry of Justice and Administration and the inspection administration list the law with "
    "9/06 and 6/20, and the pay law of 10. 6. 2026 (14/26 čl. 57 st. (1) b)) cites the same two issues. The gazette's own lists "
    "need a login and were not read.",
]


def build(offline: bool, dump: bool, comparing: bool) -> None:
    retyped = uip_rows(fetch("nn-zzh-9-2006-uip.pdf", offline))
    scan = zzh_gazette.rows(fetch("nn-zzh-9-2006-6-2020-mp.pdf", offline))
    articles = base_articles(retyped, openings(scan))
    if len(articles) != 141:
        raise SystemExit(f"{len(articles)} articles in the base text")
    if comparing:
        compare(articles, offline)
        return
    law = "\n".join(r.full for r in zzh_gazette.rows(fetch("nn-zzh-6-2020.pdf", offline)))
    edits = json.loads((HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json").read_text(encoding="utf8"))
    check_edits(edits, law)
    amend.apply(articles, edits)
    if problems := check_sequence(articles):
        raise SystemExit(f"{problems}")
    if dump:
        for a in articles:
            print("\n".join([f"== {a['article']} [{a['part']} | {a.get('section')}]"] + a["paragraphs"]))
        return
    meta = {"title": "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj", "jurisdiction": JURISDICTION,
            "rank": "law", "gazette": "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20",
            "source_urls": [url for url, _ in FILES.values()],
            "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
            "consolidated": False, "paragraphs_by_position": True, "articles": count_articles(articles), "notes": NOTES,
            "published": {"issue": "9/06", "date": "2006-09-29",
                          "source": "the masthead of the gazette page ('STRANICA 110 - BROJ 9 … PETAK, 29. RUJNA 2006.')"}}
    order = ("article", "part", "section", "heading", "paragraphs")
    with (FOLDER / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps({k: a[k] for k in order if k in a}, ensure_ascii=False) + "\n")
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{SLUG}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the copies in raw/")
    parser.add_argument("--dump", action="store_true", help="print the articles")
    parser.add_argument("--compare", action="store_true", help="list the words in which both scans differ from the 2006 text")
    args = parser.parse_args()
    build(args.offline, args.dump, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
