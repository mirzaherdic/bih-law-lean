#!/usr/bin/env python3
"""Ingests the spatial planning and construction laws of Županija Zapadnohercegovačka / Zapadnohercegovački kanton
(roadmap phase 5; MH-217).

  python3 scripts/corpus/zzh_spatial.py [--offline] [--only SLUG] [--dump SLUG]

The canton has two laws where most cantons have one (as Hercegovačko-neretvanski kanton, MH-208), both adopted on
22. 3. 2024 and published in Narodne novine Županije Zapadnohercegovačke 7/24, each amended in 23/25
(corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: spatial planning and construction (MH-217)"):

  * Zakon o građenju, 7/24 (item 266, pp. 274–298), with the Zakon o izmjenama i dopunama 23/25 (item 662) applied
    by amend.py;
  * Zakon o prostornom uređenju, 7/24 (item 267, pp. 298–318), with the Zakon o izmjenama i dopunama 23/25 (item 663)
    applied by amend.py.

Source: the canton's inspection administration (Uprava za inspekcijske poslove ŽZH, uip-zzh.com, 'Legislativa') posts
each law as the gazette pages of 7/24 and the amending laws as pages of 23/25. The 7/24 files are 'Microsoft: Print
To PDF' copies of scanned pages traced to filled paths, the same trace as the education laws the Ministry of Education
posts (MH-211): read glyph by glyph by zzh_reader.py with the shapes of the MH-211 table and the few these files add
(scripts/corpus/outline_glyphs/zzh-narodne-novine-7-24.json). The 23/25 files have a text layer (pdf_text.py); their
list labels are drawn after the item's first line and are put back by zzh_health.relabel. The recipe

  1. reads the base law's pages into logical lines and joins the printed lines of each (zzh_education.join: line-end
     hyphens decided by the acts' own spelling inside lines, or by the lists "compounds" and "divided");
  2. reads a closing quotation mark '”' where the reader gives '„' (the two are one shape, told apart only by their
     height on the line, which the reader does not use): a '„' right after a character other than a space or '(' is a
     closing mark (the issue prints both '„…“' and '“…”');
  3. applies the fixes listed for the act (FIXES, each read on the page), cuts the act from its title to the signature
     and splits it with fetch_act.split_articles;
  4. applies the edit list scripts/corpus/amendments/canton-zapadnohercegovacki-<slug>.json, checking that every text
     an edit inserts is in the amending act it names (quotation marks and whitespace aside), and writes
     corpus/canton-zapadnohercegovacki/<slug>/{meta.json,articles.jsonl}.

--offline uses the files already in each act's raw/ folder; --dump prints an act's lines before the split.
"""
import argparse
import datetime as dt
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
import usk_education as usk  # noqa: E402
import zzh_education as ze  # noqa: E402
import zzh_health as zh  # noqa: E402
import zzh_reader  # noqa: E402
from fetch_act import USER_AGENT, check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-zapadnohercegovacki"
GAZETTE = "Narodne novine Županije Zapadnohercegovačke"
SITE = "https://uip-zzh.com"
TABLE = HERE / "outline_glyphs" / "zzh-narodne-novine-7-24.json"

# Each file read (2026-12-21): its URL on the inspection administration's site and the SHA-256 of the copy.
FILES = {
    "nn-zzh-7-2024-gradjenje.pdf": {
        "url": SITE + "/files/zakoni/202410/7-24.pdf",
        "sha256": "d3ce41cc6542da4763bc5d8135f46397c92c1b8e0b439b18bef16b463457adce"},
    "nn-zzh-7-2024-prostorno-uredjenje.pdf": {
        "url": SITE + "/files/zakoni/202410/7-24a.pdf",
        "sha256": "b8814fd9274a80b6acd31e7e32a20f69f4a65614fd4d464836f0a62158588054"},
    "nn-zzh-23-2025-gradjenje.pdf": {
        "url": SITE + "/Datoteke/Legislativa/3_20251117_1332_izmjene-i-dopune-zakona-o-gradjenju.pdf",
        "sha256": "84935f32dfcad14263b5ddaf3ab2627f5b500c778d87a3f98b5665151ab69598"},
    "nn-zzh-23-2025-prostorno-uredjenje.pdf": {
        "url": SITE + "/Datoteke/Legislativa/3_20251117_1330_izmjene-i-dopune-zakona-o-prostornom-uredjenju-23-25.pdf",
        "sha256": "2a64fc5b8d6c2663e038937cad208209781461292b8b9bf2d1530f33daf1229b"},
}

ACTS = {
    "zakon-o-gradjenju": {
        "title": "Zakon o građenju",
        "file": "nn-zzh-7-2024-gradjenje.pdf",
        "issue": "7/24", "item": "266", "pages": "274–298", "signature": "Broj: 01-02-2-XIV-343/24",
        "date": "2024-03-22", "masthead": "STRANICA 274 - BROJ 7 … PETAK 22. OŽUJKA 2024.",
        "title_lines": ("ZAKON O GRAĐENJU",),
        "amendments": [{"issue": "23/25", "item": "662", "file": "nn-zzh-23-2025-gradjenje.pdf",
                        "title": "ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O GRAĐENJU",
                        "signature": "Broj: 01-02-1-XXIII-1228/25", "date": "2025-10-21",
                        "masthead": "STRANICA 1966 - BROJ 23 UTORAK 21. LISTOPADA 2025."}],
        # two adjectives joined, read in their sentences (pages 275, 282, 297)
        "compounds": ["građevinsko-zanatske", "oblikovno-funkcionalna", "arhitektonsko-urbanističkih"], "divided": [],
    },
    "zakon-o-prostornom-uredjenju": {
        "title": "Zakon o prostornom uređenju",
        "file": "nn-zzh-7-2024-prostorno-uredjenje.pdf",
        "issue": "7/24", "item": "267", "pages": "298–318", "signature": "Broj: 01-02-1-XIV-342/24",
        "date": "2024-03-22", "masthead": "STRANICA 298 - BROJ 7 … PETAK 22. OŽUJKA 2024.",
        "title_lines": ("ZAKON", "O PROSTORNOM UREĐENJU"),
        "amendments": [{"issue": "23/25", "item": "663", "file": "nn-zzh-23-2025-prostorno-uredjenje.pdf",
                        "title": "ZAKON O IZMJENAMA I DOPUNAMA ZAKONA O PROSTORNOM UREĐENJU",
                        "signature": "Broj: 01-02-1-XXIII-1229/25", "date": "2025-10-21",
                        "masthead": "STRANICA 1966 - BROJ 23 UTORAK 21. LISTOPADA 2025."}],
        "compounds": [], "divided": [],
    },
}

# Word spaces the reader gets wrong and other slips of the reading, each read on the page: (old, new, count).
FIXES: dict[str, list[tuple[str, str, int]]] = {
    "zakon-o-gradjenju": [
        # a citation of points wrapped to a new line in čl. 44 st. (1) item l) ('točke l), m),' / 'n), o) i p) ovog
        # Zakona,', page 285), read by the reader as an item 'n)'
        ("točke l), m),\nn), o) i p) ovog Zakona,", "točke l), m), n), o) i p) ovog Zakona,", 1),
    ],
    "zakon-o-prostornom-uredjenju": [
        # a stray mark the typesetter left inside the word (page 299, čl. 5 st. (1)): a mid-line hyphen, dropped
        ("osigu¬ravaju", "osiguravaju", 1),
        # the heading of čl. 24 divides the word at a line end with no hyphen ('za j' / 'edinicu lokalne', page 303)
        ("za j edinicu lokalne", "za jedinicu lokalne", 1),
        # item o) of čl. 7 st. (2) wraps before its dash ('stanja' / '– programske smjernice,', page 299): one item
        ("stanja\n– programske smjernice,", "stanja – programske smjernice,", 1),
    ],
}

CLOSING = re.compile(r"(?<=[^\s(])„")


def fetch(name: str, folder: Path, offline: bool) -> bytes:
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
        raise SystemExit(f"{name}: SHA-256 {digest}, not {FILES[name]['sha256']}: the file on the site changed")
    return data


def act_lines(raw: bytes, act: dict) -> list[str]:
    """The act's logical lines from its title to the signature, printed lines still joined by '\\n'."""
    table = zzh_reader.load(TABLE, raw)
    lines = zzh_reader.logical_lines(zzh_reader.printed_lines(raw, table))
    title = "\n".join(act["title_lines"])
    starts = [i for i, ln in enumerate(lines) if ln == title]
    if len(starts) != 1:
        raise SystemExit(f"{act['title']}: title found {len(starts)} times")
    body = lines[starts[0] + 1:]
    tail = next((i for i, ln in enumerate(body) if re.search(r"(^|\n)(Bosna i Hercegovina|Broj:)", ln)), None)
    if tail is None or act["signature"] not in "\n".join(body[tail:tail + 4]):
        raise SystemExit(f"{act['title']}: no signature {act['signature']!r} after the last article")
    for i, ln in enumerate(body):   # the signature block can continue the last paragraph's logical line
        cut = re.search(r"\n(Bosna i Hercegovina|Broj:)", ln)
        if cut:
            body = body[:i] + [ln[:cut.start()], ln[cut.start() + 1:]]
            break
    end = next((i for i, ln in enumerate(body) if ln.startswith(("Bosna i Hercegovina", "Broj:"))), None)
    if end is None:
        raise SystemExit(f"{act['title']}: no signature found")
    body = body[:end]
    bad = [ln for ln in body if zzh_reader.UNKNOWN in ln]
    if bad:
        raise SystemExit(f"{act['title']}: unlabelled glyphs in {bad[:3]}")
    return body


_CACHE: dict = {}


def act_lines_cached(slug: str) -> list[str]:
    if slug not in _CACHE:
        act = ACTS[slug]
        folder = ROOT / "corpus" / JURISDICTION / slug / "raw"
        _CACHE[slug] = act_lines(fetch(act["file"], folder, True), act)
    return _CACHE[slug]


def amending_text(raw: bytes, amendment: dict) -> str:
    """The amending law in its issue, from its title to its signature, as one string (list labels put back, the
    running header of each page left out)."""
    pages, _ = zh.relabel(pdf_text.page_lines(raw))
    lines = [ln for ln in pdf_text.paragraphs(pdf_text.drop_running(pages)) if not zh.RUNNING.match(ln)]
    text = re.sub(r"\s+", " ", "\n".join(lines))
    start = text.find(amendment["title"])
    if start < 0:
        raise SystemExit(f"{amendment['issue']}: title {amendment['title']!r} not found")
    end = text.find(amendment["signature"], start)
    if end < 0:
        raise SystemExit(f"{amendment['issue']}: signature not found")
    return text[start:end]


def check_inserted(edits: list[dict], texts: dict) -> None:
    """Every text an edit inserts is in the amending act it names (its issue: the 'by' before ' čl.'), quotation marks
    and whitespace aside (zzh_education.bare). What a replace inserts is `new` without the characters it shares with
    `old` at its start and end, so that a list item appended after the last one ('iza točke r) dodaje se nova točka
    s)') is checked too."""
    for e in edits:
        issue = e["by"].split(" čl.")[0]
        source = ze.bare(texts[issue])
        pieces = list(e.get("paragraphs", [])) + [e.get("text")]
        if e["op"] == "replace":
            old, new = e["old"], e["new"]
            i = 0
            while i < min(len(old), len(new)) and old[i] == new[i]:
                i += 1
            j = 0
            while j < min(len(old), len(new)) - i and old[-1 - j] == new[-1 - j]:
                j += 1
            pieces.append(new[i:len(new) - j])
        if e["op"] == "insert_article":
            pieces += e["article"].get("paragraphs", []) + [e["article"].get("heading")]
        for piece in pieces:
            for chunk in (piece or "").split("\n"):
                if ze.bare(chunk) and ze.bare(chunk) not in source:
                    raise SystemExit(f"{e['by']}: inserted text not in {issue}: {chunk[:80]!r}")


def build(slug: str, offline: bool, dump: bool = False) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug / "raw"
    raws = {name: fetch(name, folder, offline) for name in [act["file"]] + [a["file"] for a in act["amendments"]]}
    lines = list(act_lines_cached(slug))
    inline = "\n".join("\n".join(act_lines_cached(s)) for s in ACTS)
    lines, hyphens = ze.join(lines, act, inline)
    closing = sum(len(CLOSING.findall(ln)) for ln in lines)
    lines = [CLOSING.sub("”", ln) for ln in lines]
    lines = ze.fixed(lines, FIXES[slug])
    if dump:
        print("\n".join(lines))
        print(f"\nhyphens kept: {hyphens['kept']}\nhyphens dropped: {hyphens['dropped']}\nclosing marks: {closing}",
              file=sys.stderr)
        return 0
    articles = usk.unmask(split_articles(usk.mask(lines)))
    check_sequence(articles)
    return write(slug, act, articles, raws, hyphens, closing)


SOURCE_NOTE = (
    "Source: the gazette pages as the canton's inspection administration (Uprava za inspekcijske poslove Županije "
    "Zapadnohercegovačke, uip-zzh.com, page 'Legislativa') posts them. The gazette's own archive (skupstina-zzh.ba, "
    "NarodneNovineApp) needs a subscriber's login. The 7/24 file is a 'Microsoft: Print To PDF' copy of the scanned "
    "pages traced to filled paths, with no text layer and no font (the same trace as the education laws of MH-211): "
    "read glyph by glyph (scripts/corpus/zzh_reader.py) with each shape labelled once "
    "(scripts/corpus/outline_glyphs/zzh-narodne-novine-7-24.json, tied to the files' SHA-256). Every word of the "
    "reading not in the corpus's vocabulary, and every pair of words the corpus joins (or word it splits), was checked "
    "on renderings of the page; the reader's fixes are listed in the recipe (FIXES). The amending law of 23/25 is read "
    "from its text layer (pdf_text.py).")

NOTES: dict[str, list[str]] = {
    "zakon-o-gradjenju": [
        "Printed as published (each read on the page): 'kulturno-povjesne' (čl. 14 st. (1) and (2), čl. 83 st. (4), "
        "beside 'kulturno-povijesnog' in čl. 14 st. (1)); 'može sadržavat i više vrsta projekata' (čl. 34 st. (3)); "
        "'primjenju se' (čl. 43 st. (2)); 'uvijeti' (čl. 56 st. (1)); 'i kaznit će se' (čl. 93 st. (1)); "
        "'urbanističko - tehničkim' with spaces (čl. 96 st. (2)); čl. 2 lists its definitions a) to z), aa), bb), cc); "
        "the signature reads 'Široki Brijeg, 22. ožujka godine' (no year). Item l) of čl. 44 st. (1) cites 'točke l), "
        "m), n), o) i p)' across a line break that the reader took for an item 'n)' (FIXES).",
        "23/25 (Zakon o izmjenama i dopunama Zakona o građenju): čl. 1 replaces čl. 43 st. (1); čl. 2 adds item s) "
        "to čl. 44 st. (1) and st. (9) to (11); čl. 3 replaces čl. 47 (st. (1) only changes: no colon after "
        "'građevine', item a) 1) extended by the reconstruction of road structures and junctions on the main road, "
        "item b) 1) '30 MW' → '50 MW'); čl. 4 adds čl. 56 st. (7) to (10); čl. 5 changes čl. 65 st. (5) and (7); čl. 6 "
        "adds čl. 81 st. (3); čl. 7 adds items h) and i) to čl. 82 st. (1) and st. (4); čl. 8 adds items d) and e) to "
        "čl. 83 st. (1); čl. 9 replaces čl. 86 st. (1) and adds st. (8); čl. 10 inserts čl. 93a; čl. 11 and 12 "
        "replace čl. 94 and 97 (their headings kept); čl. 13 is its own entry into force. Items added after the last "
        "item of a list (čl. 44 st. (1) r), čl. 82 st. (1) g), čl. 83 st. (1) c)) leave that item's full stop as "
        "printed, as the amending law does not change it. The new čl. 93a prints '81.,82.,83.,84. i 85.ovog' (as in "
        "23/25, read on the page). The new čl. 94 and 97 replace 'do stupanja na snagu ovog Zakona' / 'prije stupanja "
        "na snagu' by 'u roku od tri godine od dana stupanja na snagu ovog Zakona', 'ovog Zakona' being, read in the "
        "text, the Zakon o građenju 7/24.",
        "Amendment check: the inspection administration lists the law as '7/24 i 23/25'; 23/25 cites the base as "
        "'7/24' alone; the Assembly's session invitations and press releases from the 18th session (2. 12. 2024) to "
        "the 3rd session of the new term (invitation of 16. 12. 2026) show no other amending law (read 2026-12-21; the "
        "press release of the 23rd session, 21. 10. 2025, names the articles 23/25 changes). The gazette's own lists "
        "need a login and were not read.",
    ],
    "zakon-o-prostornom-uredjenju": [
        "Printed as published (each read on the page): 'arhitektonskourbanističkog' (čl. 30 st. (1) item c), beside "
        "'arhitektonsko-urbanističkog' in st. (2)); 'urbanističko - arhitektonskih' with spaces (čl. 55 st. "
        "(1) item j)); čl. 7 st. (2) lists items a) to r) with 'q)'; chapter IX is titled 'POGLAVLJE IX. NADZOR' on one "
        "line. Read over (FIXES): a stray mark inside 'osigu¬ravaju' (čl. 5 st. (1)); the heading of čl. 24 dividing "
        "'j' / 'edinicu' at a line end without a hyphen; item o) of čl. 7 st. (2) wrapping before its dash.",
        "23/25 (Zakon o izmjenama i dopunama Zakona o prostornom uređenju): čl. 1 replaces čl. 32 (plan parcelacije; "
        "11 paragraphs become 13); čl. 2 inserts čl. 48a; čl. 3 replaces čl. 50 (st. (3) item b): '5 hektara' → '25 "
        "hektara', twice); čl. 4 adds 'izuzev za građevine prometa' after 'parcelama,' in čl. 51 st. (2) item a) (after "
        "the comma, as the amending law says); čl. 5 adds 'i plana parcelacije' after 'uređenja' in čl. 78 st. (2) and "
        "(3) item a); čl. 6 and 7 replace čl. 86 and 88 (their headings kept); čl. 8 is its own entry into force. The "
        "new čl. 86 and 88 count 'u roku od tri godine od dana stupanja na snagu ovog Zakona', 'ovog Zakona' being, "
        "read in the text, the Zakon o prostornom uređenju 7/24.",
        "Čl. 89 ends the earlier Zakon o prostornom uređenju ('Narodne novine Županije Zapadnohercegovačke', broj 4/99, "
        "15/01, 10/03 i 18/11; not ingested). Amendment check as for the Zakon o građenju: the inspection "
        "administration lists '7/24 i 23/25', 23/25 cites '7/24' alone, and the Assembly's session pages (2. 12. 2024 "
        "to 16. 12. 2026) show no other amending law; the gazette's own lists need a login and were not read.",
    ],
}


def write(slug: str, act: dict, articles: list[dict], raws: dict, hyphens: dict, closing: int) -> int:
    texts = {a["issue"]: amending_text(raws[a["file"]], a) for a in act["amendments"]}
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    edits = json.loads(edits_path.read_text(encoding="utf8"))
    check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    check_sequence(articles)
    folder = ROOT / "corpus" / JURISDICTION / slug
    numbers = [act["issue"]] + [a["issue"] for a in act["amendments"]]
    kept, dropped = sorted(set(hyphens["kept"])), sorted(set(hyphens["dropped"]))
    sources = [FILES[act["file"]]["url"]] + [FILES[a["file"]]["url"] for a in act["amendments"]]
    print(f"{slug}: {count_articles(articles)} articles; {len(log)} edits")
    amendments = "; ".join(f"the Zakon o izmjenama i dopunama {a['issue']} (item {a['item']}, {a['signature']}, "
                           f"masthead '{a['masthead']}')" for a in act["amendments"])
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE} " + ", ".join(numbers),
        "source_urls": sources,
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [
            f"No consolidated text: the base is the law as the Assembly of Županija Zapadnohercegovačka adopted it on "
            f"22. 3. 2024 (14th session) and published it in {act['issue']} (pages {act['pages']}, item {act['item']}, "
            f"{act['signature']}; masthead '{act['masthead']}'); {amendments} was applied by scripts/corpus/amend.py "
            f"from scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each inserted text checked against the "
            "amending law's text layer (quotation marks and whitespace aside).",
            SOURCE_NOTE,
        ] + NOTES[slug] + [
            "Text as read (scripts/corpus/zzh_spatial.py): the running header dropped; the enacting clause above the "
            "title and the signature after the last article left out; printed lines joined into paragraphs and list "
            f"items; {closing} closing quotation marks '”' read where the reader gives '„' (one shape; the issue "
            "prints both '„…“' and '“…”', and a mark right after a word closes a quotation).",
            (f"Hyphens at line ends: kept as the hyphen of a compound ({len(kept)}): " + ", ".join(kept)
             + (f"; dropped as a word division ({len(dropped)}): " + ", ".join(dropped) if dropped else "")
             + ". A hyphen is kept where the acts print the compound with its hyphen inside a line, dropped where "
             "they print the joined word inside a line; the others are listed in the recipe.")
            if kept or dropped else "No hyphen at a line end.",
            "Edits applied: " + "; ".join(log) + ".",
        ],
        "published": {"issue": act["issue"], "date": act["date"],
                      "source": f"the masthead of the issue's pages ('{act['masthead']}')"},
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity", "consolidation"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", choices=sorted(ACTS) + ["all"])
    args = parser.parse_args()
    if args.dump:
        for slug in ACTS:
            if args.dump in ("all", slug):
                print(f"===== {slug}")
                build(slug, args.offline, dump=True)
        return 0
    for slug in ACTS:
        if not args.only or args.only == slug:
            build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
