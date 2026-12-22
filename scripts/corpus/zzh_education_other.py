#!/usr/bin/env python3
"""Ingests the other education laws of Županija Zapadnohercegovačka / Zapadnohercegovački kanton (MH-795).

  python3 scripts/corpus/zzh_education_other.py [--offline] [--only SLUG] [--dump SLUG]

The laws MH-211 (zzh_education.py) left out as outside "primary, secondary and higher education"
(corpus/sources/canton-zapadnohercegovacki.md, "ŽZH: preschool, adult education, recognition and education inspection
laws (MH-795)"), each as published in Narodne novine Županije Zapadnohercegovačke, no amending act found:

  * Zakon o predškolskom odgoju i naobrazbi, 7/98 (item 59);
  * Zakon o prosvjetnoj inspekciji, 7/14 (item 78);
  * Zakon o obrazovanju odraslih, 17/15 (item 222);
  * Zakon o priznavanju inozemnih obrazovnih kvalifikacija, 17/18 (item 339).

Source: the canton's Ministry of Education, Science, Culture and Sport (mozkszzh.gov.ba) posts each law as the gazette
pages of its issue. The preschool law is a scan (one JPEG per page), transcribed by hand in scripts/corpus/transcribed/;
the paragraphs of its articles are not numbered and are cited by position. The other three are 'Microsoft: Print To
PDF' copies traced to filled paths, read glyph by glyph as in zzh_education.py (zzh_reader.py, table
outline_glyphs/zzh-narodne-novine-other-education.json), whose steps this recipe reuses.

--offline uses the files already in each act's raw/ folder; --dump prints an act's logical lines before the split.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import usk_education as usk  # noqa: E402
import zzh_education as base  # noqa: E402
import zzh_reader  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

TABLE = HERE / "outline_glyphs" / "zzh-narodne-novine-other-education.json"
UPLOADS = base.MINISTRY + "/wp-content/uploads"

# Each file read (2026-12-22): its URL in the Ministry's media library and the SHA-256 of the copy.
FILES = {
    "nn-zzh-7-1998-predskolski-odgoj.pdf": {
        "url": UPLOADS + "/2023/10/Zakon-o-predskolskom-odgoju-i-naobrazbi.pdf",
        "sha256": "ee1162b83aeb3b98d3e69bb1b80e3cf85fbec28f1399e45554469689c2cef58a"},
    "nn-zzh-7-2014-prosvjetna-inspekcija.pdf": {
        "url": UPLOADS + "/2023/10/Zakon-o-prosvjetnoj-inspekciji.pdf",
        "sha256": "d9d5c4b7053f85657486f9ab8a9465f7ac677080cd68c4c979ca410d090409a4"},
    "nn-zzh-17-2015-obrazovanje-odraslih.pdf": {
        "url": UPLOADS + "/2025/07/Zakon-o-obrazovanju-odraslih.pdf",
        "sha256": "dbcca1eb8851ce55b0a67fc20b9003ad0fd747daa92fb3bfc7cf4fcd0823dabf"},
    "nn-zzh-17-2018-priznavanje.pdf": {
        "url": UPLOADS + "/2023/10/Zakon-o-priznavanju-inozemnih-obrazovnih-kvalifikacija.pdf",
        "sha256": "fdb0d34c59e854a3c87ef7806214c95b691f7b5af3ef27f59fca329aa16b97f6"},
}
base.FILES.update(FILES)   # base.fetch looks files up there

ACTS = {
    "zakon-o-predskolskom-odgoju-i-naobrazbi": {
        "title": "Zakon o predškolskom odgoju i naobrazbi", "file": "nn-zzh-7-1998-predskolski-odgoj.pdf",
        "issue": "7/98", "item": "59", "pages": "309–316", "date": "1998-06-16",
        "masthead": "STRANICA 309 - BROJ 7 … UTORAK, 16. LIPNJA 1998.",
        "adopted": "adopted on 26. 5. 1998, Broj: 01-X-112/98, proclaimed by the Župan's Odluka Ž-340/98 of 29. 5. 1998",
        "transcribed": "canton-zapadnohercegovacki-zakon-o-predskolskom-odgoju-i-naobrazbi-7-98.txt",
    },
    "zakon-o-prosvjetnoj-inspekciji": {
        "title": "Zakon o prosvjetnoj inspekciji", "file": "nn-zzh-7-2014-prosvjetna-inspekcija.pdf",
        "issue": "7/14", "item": "78", "pages": "542–550", "date": "2014-03-21",
        "masthead": "STRANICA 542 - BROJ 7 … PETAK 21. OŽUJKA 2014.",
        "adopted": "adopted at the 40th session on 21. 3. 2014, Broj: 01-02-1-XL-270/14",
        "title_lines": ("ZAKON", "O PROSVJETNOJ INSPEKCIJI"), "compounds": [], "divided": [],
    },
    "zakon-o-obrazovanju-odraslih": {
        "title": "Zakon o obrazovanju odraslih", "file": "nn-zzh-17-2015-obrazovanje-odraslih.pdf",
        "issue": "17/15", "item": "222", "pages": "370–377", "date": "2015-07-16",
        "masthead": "STRANICA 370 - BROJ 17 … ČETVRTAK 16. SRPNJA 2015.",
        "adopted": "adopted at the 9th session on 16. 7. 2015, Broj: 01-02-1-IX-762/15",
        "title_lines": ("ZAKON", "O OBRAZOVANJU ODRASLIH"), "one_column": (8,), "compounds": ["dopisno-konzultativnom"], "divided": [],
    },
    "zakon-o-priznavanju-inozemnih-obrazovnih-kvalifikacija": {
        "title": "Zakon o priznavanju inozemnih obrazovnih kvalifikacija", "file": "nn-zzh-17-2018-priznavanje.pdf",
        "issue": "17/18", "item": "339", "pages": "1013–1016", "date": "2018-09-28",
        "masthead": "STRANICA 1013 - BROJ 17 … PETAK 28. RUJNA 2018.",
        "adopted": "adopted at the 35th session on 28. 9. 2018, Broj: 01-02-XXXV-995/18",
        "title_lines": ("ZAKON", "O PRIZNAVANJU INOZEMNIH OBRAZOVNIH", "KVALIFIKACIJA"), "compounds": [], "divided": [],
    },
}

# (first line's end, the next line): a dash that opens a printed line inside an item, not a list item of its own.
RUN_ON = {"zakon-o-prosvjetnoj-inspekciji": [("ako inspektoru ne pruži potrebne podatke i obavijesti", "- članak 12. ovoga Zakona,")]}


def run_on(lines: list[str], pairs: list[tuple[str, str]]) -> list[str]:
    """Joins each listed line to the line before it, checking that the pair is found once."""
    out = list(lines)
    for end, nxt in pairs:
        at = [i for i in range(1, len(out)) if out[i] == nxt and out[i - 1].endswith(end)]
        if len(at) != 1:
            raise SystemExit(f"run-on '{end} / {nxt}' found {len(at)} times")
        out[at[0] - 1:at[0] + 1] = [out[at[0] - 1] + " " + nxt]
    return out


def transcription(name: str) -> list[str]:
    """The transcription's logical lines: comments and page markers dropped, '+CONT+ ' lines joined."""
    out: list[str] = []
    for ln in (HERE / "transcribed" / name).read_text(encoding="utf8").splitlines():
        if not ln.strip() or ln.startswith(("#", "=== str. ")):
            continue
        if ln.startswith("+CONT+ "):
            out[-1] += " " + ln[len("+CONT+ "):]
        else:
            out.append(ln)
    return out[1:]   # after the act's title


ARTICLE = re.compile(r"Članak (\d+)\.$")
DIVISION = re.compile(r"[IVX]+\. [A-ZČĆŽŠĐ ]+$")
SUBTITLE = re.compile(r"\d\. [A-ZČĆŽŠĐ][^.;,]*$")


def scanned_articles(lines: list[str]) -> list[dict]:
    """The preschool law's articles: division titles ('I. OPĆE ODREDBE'), numbered titles over articles
    ('1. Osnivanje dječjeg vrtića'), and one entry per printed paragraph, its list items joined to it."""
    out: list[dict] = []
    part = section = ""
    for i, ln in enumerate(lines):
        follows = i + 1 < len(lines) and (ARTICLE.match(lines[i + 1]) or SUBTITLE.match(lines[i + 1]))
        if DIVISION.match(ln):
            part, section = ln, ""
        elif SUBTITLE.match(ln) and follows:
            section = ln
        elif ARTICLE.match(ln):
            entry = {"article": f"čl. {ARTICLE.match(ln).group(1)}", "part": part}
            if section:
                entry["section"] = section
            out.append({**entry, "paragraphs": []})
        elif re.match(r"(- |\d\. )", ln):
            out[-1]["paragraphs"][-1] += "\n" + ln
        else:
            out[-1]["paragraphs"].append(ln)
    return out


def act_lines(raw: bytes, act: dict) -> list[str]:
    """zzh_education.act_lines with this recipe's table and one-column pages."""
    table = zzh_reader.load(TABLE, raw)
    lines = zzh_reader.logical_lines(zzh_reader.printed_lines(raw, table, one_column=act.get("one_column", ())))
    title = "\n".join(act["title_lines"])
    starts = [i for i, ln in enumerate(lines) if ln == title]
    if len(starts) != 1:
        raise SystemExit(f"{act['title']}: title found {len(starts)} times")
    body = lines[starts[0] + 1:]
    for i, ln in enumerate(body):
        cut = re.search(r"(?:^|\n)(Bosna i Hercegovina(?:\n|$)|Broj:)", ln)
        if cut:
            body = body[:i] + ([ln[:cut.start()]] if cut.start() else [])
            break
    else:
        raise SystemExit(f"{act['title']}: no signature found")
    # the closing '”' and the opening '„' are one shape: after a character other than a space or '(' it closes
    body = [re.sub(r"(?<=[^\s(])„", "”", ln) for ln in body]
    bad = [ln for ln in body if zzh_reader.UNKNOWN in ln]
    if bad:
        raise SystemExit(f"{act['title']}: unlabelled glyphs in {bad[:3]}")
    return body


SITE = ("Source: the gazette pages of the act's issue as the Ministry of Education, Science, Culture and Sport of Županija "
        "Zapadnohercegovačka (Ministarstvo obrazovanja, znanosti, kulture i športa) posts them in its WordPress media "
        "library (mozkszzh.gov.ba, /wp-content/uploads/…). The gazette's own archive (skupstina-zzh.ba, NarodneNovineApp) "
        "needs a subscriber's login. ")
SCAN = SITE + ("The file is a scan (one page image per gazette page, no text layer), transcribed by hand from renderings of "
               "each column (scripts/corpus/transcribed/{name}).")
TRACE = SITE + (
    "The file is a 'Microsoft: Print To PDF' copy of the pages traced to filled paths: read glyph by glyph "
    "(scripts/corpus/zzh_reader.py) with each shape labelled once "
    "(scripts/corpus/outline_glyphs/zzh-narodne-novine-other-education.json, tied to the files' SHA-256).")
UNAMENDED = (
    "Amendment check (2026-12-22): the Ministry's page 'Zakoni i podzakonski akti' and its media library list no act amending "
    "this law{extra}. Not verified against the gazette's registers or its later issues (the archive needs a login).")

EXTRA = {
    "zakon-o-predskolskom-odgoju-i-naobrazbi":
        ", and the canton's Pravilnik o pedagoškim standardima predškolskog odgoja (item 209, Government session of "
        "27. 6. 2007) cites it as 7/98 alone",
}

NOTES: dict[str, list[str]] = {
    "zakon-o-predskolskom-odgoju-i-naobrazbi": [
        "The articles' paragraphs are not numbered: cited by position. Čl. 11's third indent runs on with 'osigurana "
        "novčana sredstva' without a dash of its own.",
        "Printed as published: 'donešenim' (čl. 11), 'siguronosna' (čl. 24), 'osnivala' (čl. 35), 'će donijet "
        "akt' (čl. 41), 'zatečne' (čl. 50), 'opće skte' (čl. 51). Čl. 31 st. 2 ends without a full stop. "
        "Two places are normalised in the transcription: words printed without a visible space ('Dječjemvrtiću', čl. 12) "
        "are separated, and čl. 37 'Dječji vrtićima statut' is read 'Dječji vrtić ima statut' (the same letters).",
        "Čl. 48 sets the fines in DEM; čl. 49 calls the acts under čl. 13 st. 1 and 2 'provedbeni propisi'. The law predates "
        "the state Framework Law on preschool education (88/07) and is kept as adopted.",
    ],
    "zakon-o-prosvjetnoj-inspekciji": [
        "Printed as published: 'Zapadnhercegovačke' (čl. 3), 'Prosvjeta inspekcija' (čl. 4), 'odgojno-obrazovanog' (čl. 29), "
        "'u tijelima državne u Županiji' with a word missing (čl. 31). Čl. 9, 14, 18, 34, 35 and 36 have no heading. "
        "List items follow the Croatian alphabet, with dž printed before đ in čl. 14 st. (1). In čl. 33 st. (1) a) the "
        "printed line that opens with '- članak 12. ovoga Zakona' continues the item.",
    ],
    "zakon-o-obrazovanju-odraslih": [
        "The Ministry's upload is dated 2025; the pages are those of issue 17/15 of 16. 7. 2015. The page headings 'II. "
        "NADZOR, PRAĆENJE I RAZVOJ OBRAZOVANJA ODRASLIH' and 'III. FINANCIRANJE OBRAZOVANJA ODRASLIH' are printed "
        "between POGLAVLJE V. and POGLAVLJE VI. without the word 'POGLAVLJE'.",
        "Printed as published: čl. 4 item f) opens 'f) f) omogućavati'; 'međugenercijsku' (čl. 4 j)); 'iz članka (1) ovog "
        "članka' (čl. 23 st. (2)); 'Zapadnohercegovake' (čl. 33 st. (1)); 'ovoga članaka' (čl. 37 st. (2)).",
    ],
    "zakon-o-priznavanju-inozemnih-obrazovnih-kvalifikacija": [
        "Čl. 3 numbers its six paragraphs (1), (2), (3), (6), (7), (8) on the page: no paragraph is missing from the text. "
        "The items of čl. 7 and 11 are printed without punctuation at their ends.",
        "The Ministry posts two copies (uploads of 2023 and 2025, the second titled 'Narodne novine 17 18.pdf'): the same "
        "pages of 17/18; their glyphs were aligned and no letter differs.",
    ],
}


def build(slug: str, offline: bool, dump: bool = False) -> None:
    act = ACTS[slug]
    folder = ROOT / "corpus" / base.JURISDICTION / slug
    raw = base.fetch(act["file"], folder / "raw", offline)
    hyphens: dict = {"kept": [], "dropped": []}
    if "transcribed" in act:
        lines = transcription(act["transcribed"])
        articles = scanned_articles(lines)
    else:
        lines = act_lines(raw, act)
        lines, hyphens = base.join(lines, act, "\n".join(lines))
        lines = run_on(lines, RUN_ON.get(slug, []))
        articles = [] if dump else usk.unmask(split_articles(usk.mask(lines)))
    if dump:
        print("\n".join(lines))
        print(f"\nhyphens kept: {hyphens['kept']}\nhyphens dropped: {hyphens['dropped']}", file=sys.stderr)
        return
    check_sequence(articles)
    kept, dropped = sorted(set(hyphens["kept"])), sorted(set(hyphens["dropped"]))
    meta = {
        "title": act["title"], "jurisdiction": base.JURISDICTION, "rank": "law",
        "gazette": f"{base.GAZETTE} {act['issue']}", "source_urls": [FILES[act["file"]]["url"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": count_articles(articles),
        "notes": [
            f"The law as the Assembly of Županija Zapadnohercegovačka adopted it and published it in {act['issue']} (pages "
            f"{act['pages']}, item {act['item']}; masthead '{act['masthead']}'; {act['adopted']}); no amending act found "
            "(amendment check below).",
            SCAN.format(name=act["transcribed"]) if "transcribed" in act else TRACE,
            UNAMENDED.format(extra=EXTRA.get(slug, "")),
        ] + NOTES[slug] + [
            "Text as read (scripts/corpus/zzh_education_other.py): the running header, the enacting clause above the title "
            "and the signature after the last article left out; printed lines joined into paragraphs and list items."
            + (" Hyphens at line ends kept as the hyphen of a compound: " + ", ".join(kept) + "." if kept else "")
            + (" Dropped as a word division: " + ", ".join(dropped) + "." if dropped else ""),
        ],
        "published": {"issue": act["issue"], "date": act["date"],
                      "source": f"the masthead of the issue's pages ('{act['masthead']}')"},
    }
    if "transcribed" in act:
        meta["paragraphs_by_position"] = True
    path = folder / "meta.json"
    if path.exists():
        previous = json.loads(path.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    path.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{slug}: {count_articles(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only", choices=sorted(ACTS))
    parser.add_argument("--dump", choices=sorted(ACTS))
    args = parser.parse_args()
    for slug in ACTS:
        if (args.dump or args.only or slug) == slug:
            build(slug, args.offline, dump=bool(args.dump))
    return 0


if __name__ == "__main__":
    sys.exit(main())
