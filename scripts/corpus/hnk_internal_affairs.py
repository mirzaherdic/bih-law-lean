#!/usr/bin/env python3
"""Ingests the internal affairs law of Hercegovačko-neretvanski kanton (roadmap phase 5; MH-206).

  python3 scripts/corpus/hnk_internal_affairs.py [--offline]

Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona (Croatian edition: Zakon o unutarnjim poslovima
Hercegovačko-neretvanske županije-kantona), in its current version: the Ministry of Internal Affairs' unofficial
consolidated text (Bosnian, "2/98, 4/01, 3/02, 1/03, 2/06, 5/08 i 6/08") with the amending laws 5/22 and 12/25
applied by amend.py from
scripts/corpus/amendments/canton-hercegovacko-neretvanski-zakon-o-unutrasnjim-poslovima-hercegovacko-neretvanskog-kantona.json
(the Assembly's call of 5. 6. 2026 cites the law as "broj: 2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22
i 12/25").

Sources: the Ministry's site (https://mup.hnzk.ba/bs/legislative, 'Zakoni'; the table's rows come from the CMS's JSON
endpoint, TABLE below) links, for this law,
  * a Word file 'Zakon-o-unutrasnjim-poslovima-nesluzbeni-precisceni-tekst-Bos.docx': the consolidated text, typed,
    no gazette pages; its paragraphs are not numbered;
  * the gazette pages of 5/22 and 12/25 (Croatian edition, Narodne novine HNŽ), scans without a text layer,
    transcribed by hand in scripts/corpus/transcribed/ (one file each). Every text an edit inserts is checked word
    for word against the transcription (quotation marks aside).

The police officials law (Zakon o policijskim službenicima HNK, 9/07 … 12/25), which the Ministry posts as gazette
pages with an OCR text layer and scanned amending laws, is ingested by hnk_police_officials.py (MH-784).

--offline uses the files already in the act's raw/ folder.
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
import fetch_act  # noqa: E402
import usk_education as usk  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-hercegovacko-neretvanski"
SLUG = "zakon-o-unutrasnjim-poslovima-hercegovacko-neretvanskog-kantona"
TITLE = "Zakon o unutrašnjim poslovima Hercegovačko-neretvanskog kantona"
GAZETTE_NAME = "Službene novine Hercegovačko-neretvanskog kantona"
GAZETTE = "2/98, 4/01, 2/02, 3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22, 12/25"
MINISTRY_PAGE = "https://mup.hnzk.ba/bs/legislative"
TABLE = ("https://mup.hnzk.ba/api/table/org_cmnfsvlee00ec012soqo06q84_639113348808261824"
         "?domain=https%3A%2F%2Fmup.hnzk.ba&searchTerm=&page=1&pageSize=50")
ASSETS = "https://minio-t0cs4woco0wwgocowo0s8ggo.hnzk.ba/public-dev.storage.gov.cms/organizations/org_cmnfsvlee00ec012soqo06q84/assets/"
BASE = (ASSETS + "20260409_11_24-asset-639113306992108698.docx",
        "Zakon-o-unutrasnjim-poslovima-nesluzbeni-precisceni-tekst-Bos.docx",
        "1983066c88ab62afca1651102f84254d126477442a82ed361e812d5214f122c0")
# amending law -> (URL of the scan, file name, SHA-256, date of the issue, item, pages, transcription, in force)
AMENDING = {
    "5/22": (ASSETS + "20260409_11_24-asset-639113306992107073.pdf",
             "Zakon-o-izmjenama-i-dopunama-Zakona-o-unutarnjim-poslovima-HNZ.pdf",
             "868139a80d5e51a2f3b662665b6aa2e6456f0654ffd4947be61daf38393b012c", "2022-06-24", "288", "1–2",
             "canton-hercegovacko-neretvanski-zakon-o-izmjenama-i-dopunama-zakona-o-unutarnjim-poslovima-5-22.txt",
             "2. 7. 2022"),
    "12/25": (ASSETS + "20260409_11_24-asset-639113306992103854.pdf",
              "Zakon-o-izmjenama-i-dopunama-zakona-o-unutrasnjim-poslovima-HNK-SN-12-25.pdf",
              "95ca0156700bbc85ba15fc3557b5ec3841307b9585e367988999f6e0b16ec176", "2025-08-06", "545", "1–2",
              "canton-hercegovacko-neretvanski-zakon-o-izmjenama-i-dopunama-zakona-o-unutarnjim-poslovima-12-25.txt",
              "14. 8. 2025"),
}

# article headings the Word file prints irregularly (read in the file); the doubled suffixes 'ee' and 'gg' pass the
# splitter as placeholders and get their own ids afterwards
HEADINGS = {
    "Članak 19. a": "Član 19a.",
    "Član 19. b": "Član 19b.",
    "Članak 19. c": "Član 19c.",
    "Član 19. d": "Član 19d.",
    "Članak 19. e": "Član 19e.",
    "Član 19. ee": "Član 19x.",
    "Član 19. f": "Član 19f.",
    "Član 19. g": "Član 19g.",
    "Član 19. gg": "Član 19y.",
    "Član 19. h": "Član 19h.",
    "Član 19. i.": "Član 19i.",
    "Član. 33 .": "Član 33.",
    "Člana41.": "Član 41.",
    "Član 60.a": "Član 60a.",
    "Član 63. a.": "Član 63a.",
    "Član 68.a": "Član 68a.",
    "Član 79. a.": "Član 79a.",
    "Član 79. b.": "Član 79b.",
}
PLACEHOLDERS = {"čl. 19x": "čl. 19ee", "čl. 19y": "čl. 19gg"}
# a sentence the Word file breaks before its last words (čl. 79, first paragraph)
REJOIN = (("Pravilnik o unutrašnjoj organizaciji i načinu rada Ministarstva donijet će se u roku od 15", "dana od dana stupanja na snagu ovog Zakona."),)
CODE_START = "Ovo je Kodeks profesionalne etike."   # the annex the second paragraph of čl. 80 names
EXPECTED = 98   # čl. 1–80 with 19a–19i, 19ee, 19gg, 60a, 63a, 68a, 79a, 79b of the consolidation; 19j, 19k (5/22)
QUOTES = "„“”\"‘’"


def fetch(url: str, path: Path, sha: str, offline: bool) -> bytes:
    if offline or path.exists():
        raw = path.read_bytes()
    else:
        request = urllib.request.Request(url, headers={"User-Agent": fetch_act.USER_AGENT})
        with urllib.request.urlopen(request, timeout=300) as response:
            raw = response.read()
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(raw)
    digest = hashlib.sha256(raw).hexdigest()
    if digest != sha:
        raise SystemExit(f"{path.name}: SHA-256 {digest}, expected {sha} (the source changed: read it again)")
    return raw


def base_articles(raw: bytes) -> tuple[list[dict], dict]:
    lines = fetch_act.docx_lines(raw, word_numbering=True)   # the list labels '1.', '-', 'a)' are Word numbering
    start = lines.index("I. OPŠTE ODREDBE")   # above it: the gazette list and the act's title
    if lines[:start] != ["Narodne novine HNK” br. 2/98, 4/01, 3/02, 1/03, 2/06, 5/08 i 6/08", "Z A K O N",
                         "O UNUTRAŠNJIM POSLOVIMA HNK"]:
        raise SystemExit(f"unexpected lines above the first chapter: {lines[:start]}")
    lines = lines[start:]
    for old, new in HEADINGS.items():
        hits = [i for i, line in enumerate(lines) if line == old]
        if len(hits) != 1:
            raise SystemExit(f"heading {old!r}: {len(hits)} lines")
        lines[hits[0]] = new
    for end, begin in REJOIN:
        hits = [i for i in range(len(lines) - 1) if lines[i] == end and lines[i + 1] == begin]
        if len(hits) != 1:
            raise SystemExit(f"rejoin {end!r}: {len(hits)} places")
        lines[hits[0]:hits[0] + 2] = [end + " " + begin]
    hits = [i for i, line in enumerate(lines) if line.startswith(CODE_START)]
    if len(hits) != 1:
        raise SystemExit(f"Kodeks: {len(hits)} lines open it")
    code = hits[0]
    lines, code_lines = lines[:code], lines[code:]
    articles = split_articles(lines, line_paragraphs=True, list_item=re.compile(r"\d{1,2}\."))
    for a in articles:
        a["article"] = PLACEHOLDERS.get(a["article"], a["article"])
    articles.append(code_entry(code_lines))
    return articles, {"code_lines": len(code_lines)}


def code_entry(lines: list[str]) -> dict:
    """The 'Etički kodeks za profesionalne policajce' printed after čl. 80: its numbers '1.' … '9.' stand on lines of
    their own and are joined to the line after them; every other line is a paragraph."""
    paragraphs: list[str] = []
    pending = ""
    for line in lines:
        if re.fullmatch(r"\d\.", line):
            pending = line
            continue
        paragraphs.append(f"{pending} {line}" if pending else line)
        pending = ""
    if pending:
        raise SystemExit("Kodeks: a number with no text after it")
    return {"article": "Dodatak", "heading": "Etički kodeks za profesionalne policajce", "paragraphs": paragraphs}


def transcription(name: str) -> str:
    text = (HERE / "transcribed" / name).read_text(encoding="utf8")
    lines = [line for line in text.splitlines() if not line.startswith(("#", "=== str."))]
    joined = []
    for line in lines:
        if line.startswith("+CONT+ ") and joined:
            joined[-1] += " " + line[len("+CONT+ "):]
        else:
            joined.append(line)
    return "\n".join(joined)


def plain(text: str) -> str:
    return " ".join("".join(c for c in text if c not in QUOTES).split())


def check_inserted(edits: list[dict], texts: dict[str, str]) -> int:
    """Every text an edit writes into the act is in the transcription of the amending law it names, word for word
    once quotation marks are left out (the act carries a quotation's words, not the marks around them)."""
    checked = 0
    for edit in edits:
        act = edit["by"].split()[0]
        for words in usk.inserted(edit):
            if plain(words) not in plain(texts[act]):
                raise SystemExit(f"edit {edit['by']} {edit.get('article')}: {words!r} not in the text of {act}")
            checked += 1
    return checked


NOTES = [
    "No official consolidated text: the base is the Ministry of Internal Affairs' 'neslužbeni prečišćeni tekst' "
    "(unofficial consolidated text) of the law as amended by 4/01, 3/02, 1/03, 2/06, 5/08 and 6/08, a Word file in "
    "the Bosnian edition; the amending laws 5/22 and 12/25 were applied by scripts/corpus/amend.py from "
    f"scripts/corpus/amendments/{JURISDICTION}-{SLUG}.json, each edit checked against the transcription of the act it "
    "names (scripts/corpus/transcribed/; every inserted text found word for word, quotation marks aside).",
    f"Source of the base: the Ministry of Internal Affairs of Hercegovačko-neretvanski kanton ({MINISTRY_PAGE}, "
    "'Zakoni'; the table's rows come from the site's JSON endpoint " + TABLE + ") lists the law as 'Zakon o "
    "unutrašnjim poslovima HNK “Službene novine HNK” broj: (2/98, 4/01, 3/02, 1/03, 2/06, 5/08, 6/08 – neslužbeni "
    "prečišćeni tekst), 5/22, 12/25' and links three files: the consolidated text (" + BASE[0] + ", "
    "'" + BASE[1] + "'), and the gazette pages of 5/22 and 12/25. The Word file opens with the line 'Narodne novine "
    "HNK” br. 2/98, 4/01, 3/02, 1/03, 2/06, 5/08 i 6/08' and the title 'Z A K O N / O UNUTRAŠNJIM POSLOVIMA HNK', "
    "both left out. It is typed, not a copy of gazette pages; none of the issues 2/98 … 6/08 was read (the gazette "
    "has no free archive), so whether its wording agrees with them is not verified. The Assembly's lists of adopted "
    "acts name, besides the issues the consolidation lists, the High Representative's decisions on the law in 2/02 "
    "(item 176, decision of 23. 5. 2002) and 4/02 (item 226, decision of 6. 12. 2002, 'kojom se donosi Zakon o "
    "izmjenama i dopunama Zakona o unutrašnjim poslovima HNK-a'), a correction in 3/02 (item 198) and one in 2008 "
    "(item 102); 5/22 and 12/25 cite the law with the consolidation's list, the Assembly's calls of 2024 and 2026 "
    "with 2/02 and 4/02 too. The consolidation's čl. 19a–19i (police commissioner, Independent Board, EUPM) are the "
    "provisions such decisions brought in; which issue wrote each was not verified.",
    "The law enters into force on the day of its publication (čl. 80). 5/22 (Zakon o izmjenama i dopunama, adopted on "
    "15. 6. 2022, Broj: 02-01-102/22, item 288) enters into force '8 dana od dana objave' (its čl. 10), i.e. on "
    "2. 7. 2022; 12/25 (Zakon o izmjenama i dopunama, adopted on 31. 7. 2025, Broj: 01-02-651/25, item 545) on the "
    "eighth day after its publication (its čl. 7), i.e. on 14. 8. 2025.",
    "Language: the base is the Bosnian edition (Službene novine HNK); 5/22 and 12/25 were read in the Croatian edition "
    "(Narodne novine HNŽ), the only one the Ministry posts, so the provisions they wrote (čl. 19, 19a, 19b tač. 4 of the "
    "third paragraph, 19c fourth paragraph, 19g, 19gg, 19i, 19j, 19k, 61 third paragraph) are in Croatian "
    "('članak', 'stavak', 'Neovisno povjerenstvo', 'vršitelj dužnosti') and the rest in Bosnian.",
    "Quotation marks: the amending laws print the new wording in quotation marks, sometimes around a paragraph's text "
    "after its number ('(1)„Neovisno …'), sometimes closing before the full stop ('… po potrebi“.') or after a "
    "paragraph whose opening mark they do not print (19i, first and fourth paragraphs). The act carries the quoted "
    "words without the marks, the full stop after a closing mark kept, and '(1)„', '(3)Odredbe' written '(1) ', "
    "'(3) Odredbe'. Quotation marks inside the quoted text are kept ('„rukovodna pozicija u policiji“', 19c).",
    "Amendments applied where their wording does not match the Bosnian text word for word (read as the change named): "
    "12/25 čl. 1 deletes in čl. 17 third paragraph item 10 the words 'Izuzimajući one službenike i namještenike koji "
    "odgovaraju policijskom ravnatelju sukladno ovom Zakonu' (Croatian); the Bosnian text reads ', izuzimajući one "
    "službenike i namještenike koji odgovaraju policijskom komesaru, u skladu sa ovim Zakonom', deleted with the comma "
    "before it, so the item reads 'odlučuje o pravima i dužnostima službenika i namještenika Ministarstva;'. 12/25 "
    "čl. 3 names 'stavak (1)' of čl. 19f for the points b) and c), which the consolidation prints in the second "
    "paragraph (the first is 'Nezavisni odbor upravlja procesom …'): applied to the only points b) and c) of the "
    "article. 12/25 čl. 5 deletes the words 'isteka mandata' in čl. 19k first and second paragraphs: deleted with the "
    "comma and space after them ('zbog razrješenja sa dužnosti, …'). 12/25 čl. 4 deletes the first indent of čl. 19gg "
    "third paragraph and adds two indents 'iza alineje 5.' (the five indents 5/22 wrote: after the last one) and "
    "renumbers indents 2 to 7 as 1 to 6; the fifth indent keeps the full stop it ends with in 5/22. 5/22 čl. 4 "
    "replaces čl. 19g with two paragraphs and then deletes its 'stavak (3) i stavak (4)', which the new wording does "
    "not have: nothing left to delete. 5/22 čl. 3 replaces 'točka 4.' of čl. 19b third paragraph; the new item keeps "
    "the label '4.' and ends, as quoted, without the semicolon of the other items.",
    "The amending laws' own words, as printed: 'komesar policije , a' (19j first paragraph), 'konačna odluku' (19k "
    "seventh paragraph), 'članka 19.b) stavak 3. točka 4.' (19j third paragraph), 'točke 2. ,3., 4., 5., i 6.' (19f), "
    "'stava (2) ovog člana' beside 'stavka 2. ovog članka' (19j), '( isključujući period od 1.ožujka 1992.do "
    "14.prosinca 1995.godine)' (19c). 5/22 čl. 10 names the gazette 'Narodnim novinama Hercegovačko-neretvanske "
    "županije-.'",
    "Paragraphs: the consolidation numbers none and cites them by position ('stava 1. ovog člana', 'predhodnog "
    "stava'); each line of the Word file that is not a list item is a paragraph (paragraphs_by_position). The "
    "paragraphs 5/22 and 12/25 wrote are numbered '(1)', '(2)', … as printed (19c fourth paragraph '(4)', 19g, 19i, 19j, "
    "19k, 61 third paragraph '(3)'), each in its position. Lists are lines of their paragraph: numbered '1.' (čl. 2, "
    "12, 17, 19b, 33, 40, 61, 68), indents '-' (čl. 15, 19f, 19gg, 33, 78) and lettered 'a)' (19f).",
    "As printed (Word file): 'u daljenjem tekstu' (čl. 1), 'posjedovnjem', 'boravakom' (čl. 2), 'DJLOKRUG', "
    "'RUKVOĐENJE' (chapter titles), 'policijkih', 'Minstarstva' (čl. 12), 'Kantoina', 'Kanbtona', 'nadleržnosti' (čl. "
    "17), 'teroritičkog', 'minstarstvo' (čl. 14), 'koemj' (čl. 28), 'Hercegovne' (čl. 31), 'Privaranje' (čl. 32), "
    "'Djelujuči', 'namještenci' (čl. 37), 'ugrožvaju', 'licwe', 'vezivnje' (čl. 39), 'Ovlaštena … iz člana 40. Ako' "
    "(čl. 41), 'Rukovdni' (čl. 42), 'Minstarstvo' (čl. 45), 'podnjeti' (čl. 46), 'usavršavnjem' (čl. 68), "
    "'stupanja na snagu propisana' (čl. 79); '\"U Ministarstvu se uspostavlja …' with an opening quotation mark and no "
    "closing one (čl. 19a); the heading 'Članak 63.' among 'Član'; a paragraph ending ':' before item 6 of čl. 61 "
    "('ministra:'). In the Kodeks: 'službenk', 'smrtnosnu', 'korektonošću', 'neću:Gdje'.",
    "Entries: čl. 1–80 with 19a–19i, 19ee, 19gg (printed 'Član 19. ee', 'Član 19. gg'), 60a, 63a, 68a, 79a, 79b and "
    "the articles 5/22 inserted (19j, 19k); čl. 79b deleted by 5/22 čl. 9 ('Članak 79.b briše se.', kept empty under "
    "'repealed'). The 'Etički kodeks za profesionalne policajce', which čl. 80 names as the law's annex ('Dodatak "
    "Zakona je …') and prints after it, is the entry 'Dodatak'; its numbers '1.' … '9.', each on a line of its own, "
    "are joined to the line after them.",
]


def amendment_check() -> str:
    return (
        "Amendment check (2026-12-20): the Assembly's yearly lists of adopted acts 1998–2024 (skupstina-hnz-k.ba, "
        "'Popis usvojenih akata', as published in the gazette) list the law in 2/98 (item 19), amending laws in 4/01 "
        "(item 131), 1/03 (items 246 and 247), 2/06 (item 26), 5/08 (item 88) and 5/22 (item 288), the High "
        "Representative's decisions in 2/02 (item 176) and 4/02 (item 226) and corrections in 3/02 (item 198) and "
        "2008 (item 102, before the heading of 5/08 in the list); nothing else on internal affairs but the police "
        "officials law and its amending laws. The Assembly's posts (wp-json search 'unutarnjim poslovima', "
        "'unutrašnjim poslovima', 2022–2026) report the adoption of 5/22 (16. 6. 2022) and of 12/25 (31. 7. 2025) "
        "and, in its call of 5. 6. 2026 for members of the Neovisno povjerenstvo, cite the law as '2/98, 4/01, 2/02, "
        "3/02, 4/02, 1/03, 2/06, 5/08, 6/08, 5/22 i 12/25'. The Ministry lists the law with 5/22 and 12/25 as its "
        "last amendments. Not checked: the gazette issues themselves (no free archive) and acts after June 2026.")


def build(offline: bool) -> int:
    folder = ROOT / "corpus" / JURISDICTION / SLUG
    raw = fetch(BASE[0], folder / "raw" / BASE[1], BASE[2], offline)
    articles, info = base_articles(raw)
    texts = {}
    for number, (url, name, sha, *_rest, file, _force) in AMENDING.items():
        fetch(url, folder / "raw" / name, sha, offline)   # kept for the record; the text is the transcription
        texts[number] = transcription(file)
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{SLUG}.json"
    edits = json.loads(edits_path.read_text(encoding="utf8"))
    checked = check_inserted(edits, texts)
    log = amend.apply(articles, edits)
    problems = [p for p in check_sequence(articles) if "čl. 79b has no text" not in p]
    if problems:
        raise SystemExit(f"{SLUG}: {problems[:5]}")
    if count_articles(articles) != EXPECTED:
        raise SystemExit(f"{SLUG}: {count_articles(articles)} articles, expected {EXPECTED}")
    print(f"{SLUG}: {count_articles(articles)} articles; {len(log)} edits, {checked} inserted texts checked")
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} {GAZETTE}",
        "source_urls": [MINISTRY_PAGE, BASE[0]] + [AMENDING[n][0] for n in AMENDING],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "paragraphs_by_position": True,
        "notes": NOTES + [
            "Text as extracted (scripts/corpus/hnk_internal_affairs.py): the Word file's paragraphs, split by "
            "fetch_act.py with one paragraph per line (list items '1.', '-', 'a)' joined to their paragraph); the Word file's list numbering written into the text (docx_lines word_numbering: the first eight indents '-' of čl. 19f and the numbers and letters of the old čl. 19i, which 5/22 replaced, are Word numbering; every other label is typed); "
            f"headings normalised ({len(HEADINGS)}): " + "; ".join(f"'{k}'" for k in HEADINGS) + "; one sentence "
            "the file breaks before its last words rejoined (čl. 79, first paragraph: '… u roku od 15' / 'dana od "
            f"dana stupanja …'). The Kodeks: {info['code_lines']} lines of the file.",
            amendment_check(),
            "Amending issues read (Croatian edition, transcribed from the scans): " + "; ".join(
                f"{n} ({AMENDING[n][3]}), item {AMENDING[n][4]}, pp. {AMENDING[n][5]}, in force {AMENDING[n][7]}, "
                f"scripts/corpus/transcribed/{AMENDING[n][6]}" for n in AMENDING) + ".",
            "Edits applied: " + "; ".join(log) + ".",
        ],
        "repealed": {"čl. 79b": {"by": "5/22 čl. 9", "footnote": "Članak 79.b briše se."}},
    }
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
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    args = parser.parse_args()
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
