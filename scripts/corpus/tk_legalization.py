#!/usr/bin/env python3
"""Ingests the legalisation law of Tuzlanski kanton (roadmap phase 5; MH-740, follow-up of MH-172) from Službene novine
Tuzlanskog kantona.

  python3 scripts/corpus/tk_legalization.py [--offline]

  * Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina, prečišćeni tekst: the consolidated text
    the Assembly's Legislative Commission (Zakonodavno-pravna komisija) established on 13. 2. 2026 and published in
    3/26 (item 260, Croatian edition). It covers the law 3/06 and the amending laws 1/07, 5/08, 10/11, 7/17, 11/18,
    8/20, 10/21, 16/22, 17/23 and 5/25 (its čl. 28); no amending law follows it in 4/26–14/26. Taken as published:
    no edit list.

The issue is read as tk_education.py reads them (MH-166): the issue's text layer joined into paragraphs with every
hyphen at a line end kept, the act cut from its title ('Z A K O N') to the next heading of the issue, lines broken at
a column or page end rejoined, and the articles split. The Assembly's site answered again on 2026-12-21 (after its
proof-of-work page of 2026-12-20, tk_spatial.py); the file it served is byte for byte the Wayback Machine's capture
of the same URL (20260520042410), and meta.json names both.

--offline uses the issue already in the act's raw/ folder.
"""
import argparse
import datetime as dt
import hashlib
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import tk_education as tk  # noqa: E402
from fetch_act import count_articles  # noqa: E402

usk = tk.usk
SLUG = "zakon-o-uvjetima-i-postupku-legalizacije-bespravno-izgradjenih-gradjevina"
ISSUE = "3/26"
FILE = "2026/Sluzbene_novine_TK_BR_3-2026.pdf"
# the first page prints no masthead in the text layer (no image either: drawn as outlines); the running head of the
# act's pages gives the date
# ('Broj 3 - Strana 262 SLUŽBENE NOVINE TUZLANSKOG KANTONA Četvrtak, 26.02.2026. god.' on even pages, the parts in the
# other order on odd ones)
HEAD = ("Broj 3 - Strana", "SLUŽBENE NOVINE TUZLANSKOG KANTONA", "Četvrtak, 26.02.2026. god.")
SHA256 = "ec0710c7feca1885190fe201ef4ba1ea626a7e4eed04966b23d117b6002df7cf"
WAYBACK = "https://web.archive.org/web/20260520042410/"

ACT = {
    "title": "Zakon o uvjetima i postupku legalizacije bespravno izgrađenih građevina",
    "issue": ISSUE, "item": "260", "next": "261", "expected": 29,
    # the next heading of the issue, three lines above the next item number ('KOMISIJA ZA IZBOR I' / 'IMENOVANJA …')
    "end": "KOMISIJA ZA IZBOR I",
    # čl. 7 st. (2): a reference the layout broke before an article number, which it reads as a list item '8.'
    "rejoin": (("ukoliko su ispunjeni uvjeti iz članaka", "8. i 9. ovog zakona."),),
}
# The title's lines, which rejoin joins into one with the first division's title below them: the division's title is
# put back as `part` of the articles above the next division (čl. 1, 2), and these two joins are not text joins.
TITLE_LINES = ("o uvjetima i postupku legalizacije bespravno izgrađenih građevina", "(prečišćeni tekst)")
FIRST_PART = ("I. Opće odredbe", "čl. 1", "čl. 2")


def head_on_act_pages(raw: bytes) -> bool:
    """Whether every page that names the act ('legalizacije bespravno') carries the running head HEAD."""
    import io
    pdf_text = usk.pdf_text
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, True)
    found = []
    for page in reader.pages:
        texts = [line.text for line in pdf_text.to_lines(interpreter.page(page))]
        if any("legalizacije bespravno" in t for t in texts):
            found.append(any(all(part in t for part in HEAD) for t in texts))
    return bool(found) and all(found)


def build(offline: bool) -> int:
    folder = tk.ROOT / "corpus" / tk.JURISDICTION / SLUG
    url = tk.SITE + FILE
    raw = usk.fetch(url, folder / "raw" / tk.raw_name(ISSUE), offline)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != SHA256:
        raise SystemExit(f"{SLUG}: {ISSUE} has SHA-256 {digest}, expected {SHA256}")
    if not head_on_act_pages(raw):
        raise SystemExit(f"{SLUG}: running head {HEAD!r} not on the pages of {ISSUE} that print the act")
    articles, report = tk.act_articles(raw, ACT)
    lines, _ = tk.issue_lines(raw, ISSUE)
    title = lines.index(TITLE_LINES[0], lines.index(ACT["item"]))
    if lines[title + 1:title + 3] != [TITLE_LINES[1], FIRST_PART[0]] or lines[title + 3] != "Članak 1.":
        raise SystemExit(f"{SLUG}: title lines {lines[title:title + 4]!r}")
    for a in articles:
        if a["article"] in FIRST_PART[1:]:
            if "part" in a:
                raise SystemExit(f"{SLUG}: {a['article']} already has part {a['part']!r}")
            a["part"] = FIRST_PART[0]
            a.update({k: a.pop(k) for k in ("heading", "paragraphs") if k in a})   # key order of split_articles
    report["joined"] = [j for j in report["joined"] if "(prečišćeni tekst)" not in j]
    if count_articles(articles) != ACT["expected"]:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected {ACT['expected']}")
    print(f"{SLUG}: {count_articles(articles)} articles; joined {len(report['joined'])}; kept {report['kept']}")
    meta = {
        "title": ACT["title"],
        "jurisdiction": tk.JURISDICTION,
        "rank": "law",
        "gazette": f"{tk.GAZETTE_NAME} {ISSUE} – prečišćeni tekst",
        "source_urls": [url, WAYBACK + url],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "consolidation": {
            "status": "official",
            "by": "Assembly of Tuzlanski kanton (its Legislative Commission, Zakonodavno-pravna komisija)",
            "by_bs": "Zakonodavno-pravna komisija Skupštine Tuzlanskog kantona",
            "label": "(prečišćeni tekst)",
            "evidence": EVIDENCE,
        },
        "articles": count_articles(articles),
        "notes": NOTES + [
            "Text as extracted (scripts/corpus/tk_legalization.py, the layout functions of tk_education.py): the "
            "issue's text layer; running headers and page numbers dropped; the Commission's enacting clause and "
            "signature above the title and the title's line '(prečišćeni tekst)' are left out.",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end ({len(report['joined'])}): "
            + "; ".join(report["joined"]) + ".",
            "Hyphens at line ends: " + (
                "no line of the act in 3/26 ends in a hyphen inside a word." if not report["kept"] else
                "kept, the gazette divides no word at a line end; compounds so joined "
                f"({len(report['kept'])}): " + ", ".join(report["kept"]) + "."),
            CHECK + tk.recheck(None),
        ],
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


EVIDENCE = ("Zakonodavno-pravna komisija Skupštine Tuzlanskog kantona, na sjednici održanoj 13.2.2026. godine, utvrdila "
            "je prečišćeni tekst")
NOTES = [
    "Official consolidated text (prečišćeni tekst): Službene novine Tuzlanskog kantona 3/26 (26. 2. 2026, Croatian "
    "text), item 260, under the heading of the Assembly's Legislative Commission. Its enacting clause: 'Na temelju "
    "članka 6. Zakona o izmjenama Zakona o uvjetima i postupku legalizacije bespravno izgrađenih građevina („Službene "
    "novine Tuzlanskog kantona“, broj: 11/18) i članaka 171. i 174. Poslovnika Skupštine Tuzlanskog kantona („Službene "
    "novine Tuzlanskog kantona“, br. 13/19 i 5/20), " + EVIDENCE + " Zakona o uvjetima i postupku legalizacije "
    "bespravno izgrađenih građevina.' (Broj: 02-02-95-2/26, signed by the Commission's president). The title is "
    "printed 'Z A K O N / o uvjetima i postupku legalizacije bespravno izgrađenih građevina / (prečišćeni tekst)'.",
    "Acts consolidated (čl. 28 of the text): the Zakon o uvjetima i postupku legalizacije bespravno izgrađenih "
    "građevina 3/06 and the amending laws 1/07, 5/08, 10/11, 7/17, 11/18, 8/20, 10/21, 16/22, 17/23 and 5/25 (MH-172 "
    "found ten of them in the Assembly's chronological registers: items 59 of 2006, 200 of 2008, 242 of 2011, 7/589, "
    "11/923, 8/822, 10/1163, 16/1699, 17/2618 and 5/321; 1/07 is not among them). The amending laws were not read "
    "here: the text is the official consolidation, taken as published.",
    "Validity: čl. 29 says the consolidated text applies ('se primjenjuje') from the day of its publication, 26. 2. "
    "2026 (the running head of the issue's pages: 'Četvrtak, 26.02.2026.'), and that the validity of its provisions is "
    "the one the consolidated laws set ('važnost njegovih odredbi utvrđena je u zakonima koji su obuhvaćeni "
    "prečišćenim tekstom'). The text keeps no article on its own entry into force (those of 3/06 and the amending laws "
    "are left out) and the amending laws were not read, so meta.json carries no 'published' record (scripts/lint "
    "reads it as the act's first publication, 3/06, whose date was not read) and the dates on which single "
    "provisions took effect are not recorded. čl. 25 and 26 count from the entry into force of the amending law 5/08.",
    "Language and script: Službene novine Tuzlanskog kantona prints each issue in one of the canton's three official "
    "languages in turn (the masthead: 'Izdanje na bosanskom / hrvatskom / srpskom jeziku'); the masthead of 3/26 is "
    "not in its text layer, but its acts are in Croatian ('Na temelju', 'Proračun'; the act: 'članak', 'stavak', "
    "'točka', 'sukladno', 'uvjet'), with words of the Bosnian amending laws the Commission kept ('rekonstruisana', "
    "'eksploatacionom', 'izdato', 'dejstvo', 'obuhvata').",
    "Source: the whole issue 3/26 of Službene novine Tuzlanskog kantona on the Assembly's site (skupstinatk.gov.ba, "
    "'Službene novine TK', /Dokumenti/sl_novine/2026/Sluzbene_novine_TK_BR_3-2026.pdf), downloaded on 2026-12-21; the "
    "site, which answered with a proof-of-work check page on 2026-12-20 (MH-172), served the file again. The Wayback "
    "Machine's capture of the same URL (20260520042410, fetched with 'id_') is the same file (SHA-256 "
    f"{SHA256}).",
    "Kept as printed: čl. 2 numbers neither its paragraph nor its four definitions (one line each, after the lead-in "
    "'U smislu ovog zakona, pojmovi imaju sljedeće značenje:'); čl. 6, 10, 22–26, 28 and 29 have no title; čl. 6 "
    "st. (6) 'privremno'; 'općinski/ gradski' (čl. 5 st. (3), čl. 12 st. (1)), 'općinski načelnik/ gradonačelnik' "
    "(čl. 7 st. (4)) and 'općinskom/ gradskom' (čl. 21 st. (3)) with the space the text layer gives after the slash; "
    "čl. 9 st. (1) cites 'članka 8. stavak (1) točke a), c) i d)', where čl. 8 has no numbered paragraph (its items "
    "a)–d) are those of its one paragraph); čl. 6 st. (3) cites the FBiH Zakon o upravnom postupku as '2/98 i 48/99'; "
    "čl. 21 st. (1) 'zahtjeva o legalizaciji'; čl. 7 st. (3) tač. b) 'inžinjersko-geodetskim'.",
    "Related act: čl. 27 refers questions this law does not regulate to the Zakon o prostornom uređenju i građenju "
    "(corpus/canton-tuzlanski/zakon-o-prostornom-uredjenju-i-gradjenju, MH-172), citing it as '6/11, 4/13, 15/13, 3/15, "
    "2/16, 4/17, 22/22 i 20/23' (7/26, published later, amends it too); čl. 2, 4, 5 st. (5) and 12 st. (3) refer to it "
    "as well.",
]
CHECK = (
    "Amendment check (2026-12-21, MH-740): the text of every issue of 2026 on the Assembly's site (1/26 to 14/26, all "
    "downloaded from the site that day; 15/26 and later not posted) was searched for 'legalizac' and 'легализац' and "
    "'bespravno izgr' / 'бесправно изгр': 3/26 holds the consolidated text; no other issue amends or repeals the law "
    "(4/26 names the 'komisija za legalizaciju' in programmes of housing aid, 5/26 a 'rješenje o legalizaciji' of "
    "weapons, 6/26 a school's legalisation costs). The consolidated text covers the amending laws to 5/25; MH-172 had found no "
    "other amending law in the chronological registers 2006–2025. Not checked: issues after 14/26.")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
