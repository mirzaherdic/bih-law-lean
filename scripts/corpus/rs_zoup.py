#!/usr/bin/env python3
"""Builds the RS Zakon o opštem upravnom postupku (MH-57): the 2002 gazette text with its amendments applied.

  python3 scripts/corpus/rs_zoup.py [--offline] [--compare]

No official consolidated text exists, so this recipe:
  1. reads the Latin edition of Službeni glasnik Republike Srpske 13/02 (vladars.net, from the Wayback
     Machine; old YU font, decoded by yu_font.py), corrects the layout artefacts listed in CORRECTIONS and
     splits it with fetch_act.split_articles;
  2. applies the edits in scripts/corpus/amendments/rs-zakon-o-opstem-upravnom-postupku.json with amend.py:
     the correction 87/07, then 50/10 and 66/18 (National Assembly's adopted texts), in that order;
  3. writes corpus/rs/zakon-o-opstem-upravnom-postupku/{meta.json,articles.jsonl} ("consolidated": false).

--offline uses the originals already in the act's raw/ folder. --compare also reads the Cyrillic copy of
13/02 published by an RS ministry and prints, article by article, where its words differ from the decoded
Latin gazette text (transliterated, case and punctuation ignored); it checks the decoding and the
paragraphing, and is how the notes on the base text were found.
"""
import argparse
import datetime as dt
import difflib
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
from fetch_act import USER_AGENT, count_articles, is_title, split_articles  # noqa: E402
from yu_font import decode_counts, gazette_paragraphs  # noqa: E402

SLUG = "zakon-o-opstem-upravnom-postupku"
FOLDER = ROOT / "corpus" / "rs" / SLUG
EDITS = HERE / "amendments" / f"rs-{SLUG}.json"
WAYBACK = "https://web.archive.org/web/{snapshot}id_/{url}"
VLADARS = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva"
SOURCES = {
    "13/02": {"url": f"{VLADARS}/mper/PAO/Documents/ZakonOp%C5%A1tiUpravniPostupak1302.pdf",
              "snapshot": "20260106220523", "file": "ZakonOpstiUpravniPostupak1302.pdf"},
    "13/02 cyr": {"url": f"{VLADARS}/mirl/DJEL/Documents/Zakon%20o%20opstem%20upravnom%20postupku.pdf",
                  "snapshot": "20260209104621", "file": "Zakon_o_opstem_upravnom_postupku_cyr.pdf"},
    "87/07": {"url": f"{VLADARS}/mper/PAO/Documents/IzmeneZakonOp%C5%A1tiUpravniPostupak8707.pdf",
              "snapshot": "20260106203807", "file": "IzmeneZakonOpstiUpravniPostupak8707.pdf"},
    "50/10 gazette": {"url": f"{VLADARS}/mper/PAO/Documents/IzmenaZakonOp%C5%A1tiUpravniPostupak5010.pdf",
                      "snapshot": "20260106203807", "file": "IzmenaZakonOpstiUpravniPostupak5010.pdf"},
    "50/10": {"url": "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
                     "Zakon_o_opstem_upravnom_postupku_0.zip", "file": "Zakon_o_opstem_upravnom_postupku_0.zip"},
    "66/18": {"url": "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
                     "Zak%20izmj%20dop%20Zak%20oup_la.zip", "file": "Zak_izmj_dop_Zak_oup_la.zip"},
}

# Layout artefacts of the 13/02 gazette pages, corrected before splitting (each becomes a meta.json note).
MASTHEAD = " JP Službeni glasnik Republike Srpske, Banja Luka"   # the issue's masthead, printed inside čl. 9
SIGNATURE = " Broj: 01-165/02 Predsednik"                         # run into the last paragraph of čl. 277


def fetch(key: str, offline: bool) -> bytes:
    source = SOURCES[key]
    path = FOLDER / "raw" / source["file"]
    if offline:
        return path.read_bytes()
    url = WAYBACK.format(snapshot=source["snapshot"], url=source["url"]) if "snapshot" in source else source["url"]
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        raw = response.read()
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def base_lines(paragraphs: list[tuple[str, bool]]) -> tuple[list[str], dict[str, str], list[str]]:
    """The act's lines from the gazette paragraphs, its article headings (number -> heading) and notes."""
    notes = []
    start = next(i for i, (t, c) in enumerate(paragraphs) if t == "ZAKON" and c)
    notes.append(f"The text is read from the line 'ZAKON'; the President's promulgation decree (ukaz) before it "
                 f"({start} lines) is left out.")
    paragraphs = paragraphs[start:]
    # The masthead of the issue's first page is drawn after the first paragraph of čl. 9 in reading order.
    i = next(i for i, (t, _) in enumerate(paragraphs) if MASTHEAD in t)
    j = next(j for j in range(i, len(paragraphs)) if paragraphs[j][0] == "REPUBLIKE SRPSKE")
    head = paragraphs[i][0][:paragraphs[i][0].index(MASTHEAD)]
    paragraphs = paragraphs[:i] + [(head, False)] + paragraphs[j + 1:]
    notes.append(f"The issue's masthead ('JP Službeni glasnik Republike Srpske, Banja Luka …' to 'SLUŽBENI GLASNIK "
                 f"REPUBLIKE SRPSKE', {j - i + 1} lines), which the PDF draws after the first paragraph of čl. 9, "
                 f"is left out.")
    i = next(i for i, (t, _) in enumerate(paragraphs) if SIGNATURE in t)
    paragraphs = paragraphs[:i] + [(paragraphs[i][0][:paragraphs[i][0].index(SIGNATURE)], False)]
    notes.append("The text ends with čl. 277; the signature (Broj: 01-165/02, President of the National Assembly "
                 "Dr Dragan Kalinić) and the next act in the issue (Zakon o standardizaciji u Republici Srpskoj) are "
                 "left out.")
    out = []
    for t, c in paragraphs:
        if re.match(r"^\d{1,2}\.[A-ZČĆŽŠĐ]", t):
            spaced = re.sub(r"^(\d{1,2}\.)", r"\1 ", t)
            notes.append(f"Section title {t!r} is printed without a space after the number; read as {spaced!r}.")
            t = spaced
        out.append((t, c))
    paragraphs = out
    # Article titles: centred lines right above "Član N." that are not division or section titles. A title
    # can take two lines ("Načelo dvostepenosti u rešavanju" / "(Pravo na žalbu)").
    headings: dict[str, str] = {}
    lines: list[str] = []
    pending: list[str] = []
    for t, c in paragraphs:
        m = re.match(r"^Član (\d+[a-z]?)\.$", t)
        if m and pending:
            headings[m.group(1)] = " ".join(pending)
            pending = []
        elif c and not m and not is_title(t):
            pending.append(t)
            continue
        lines.extend(pending)
        pending = []
        lines.append(t)
    lines.extend(pending)
    notes.append("Article titles are the centred lines right above an article heading that are not division or section "
                 "titles: those of čl. 1-16 (Glava I) and 'Uverenje' above čl. 159 inside section '2. Isprave', which may "
                 "also be meant to cover čl. 160 (also on certificates) but is recorded as čl. 159's title.")
    return lines, headings, notes


def with_headings(articles: list[dict], headings: dict[str, str]) -> list[dict]:
    out = []
    for a in articles:
        number = a["article"].removeprefix("čl. ")
        if number in headings:
            b = {k: v for k, v in a.items() if k != "paragraphs"}
            b["heading"] = headings.pop(number)
            b["paragraphs"] = a["paragraphs"]
            a = b
        out.append(a)
    if headings:
        raise SystemExit(f"headings without an article: {headings}")
    return out


# Words the layout step joined wrongly: a dash at the end of a line, taken for hyphenation (found by --compare).
BASE_FIXES = [("čl. 41", "nemaju svojstvo pravnog licapreko", "nemaju svojstvo pravnog lica-preko")]
# Items numbered "(1)", "(2)" (tačke of the first paragraph, as 50/10 cites "član 234. stav 1. tačka 3.") are
# not paragraphs: they are joined to the paragraph that introduces them with ":".
ITEM = re.compile(r"^\(\d+\) ")


def fix_base(articles: list[dict]) -> list[str]:
    notes = []
    for ident, old, new in BASE_FIXES:
        a = next(a for a in articles if a["article"] == ident)
        hits = [i for i, p in enumerate(a["paragraphs"]) if old in p]
        if len(hits) != 1:
            raise SystemExit(f"base fix {old!r} in {ident}: found in {len(hits)} paragraphs")
        a["paragraphs"][hits[0]] = a["paragraphs"][hits[0]].replace(old, new)
        notes.append(f"{ident}: the layout step read the line-end dash in {new!r} as hyphenation; restored "
                     f"(the Cyrillic copy has the two words).")
    joined = []
    for a in articles:
        out: list[str] = []
        for p in a["paragraphs"]:
            if out and ITEM.match(p) and (out[-1].endswith(":") or ITEM.match(out[-1].split("\n")[-1])):
                out[-1] += "\n" + p
                if a["article"] not in joined:
                    joined.append(a["article"])
            else:
                out.append(p)
        a["paragraphs"] = out
    if joined:
        notes.append(f"Items numbered '(1)', '(2)' … after a paragraph ending with ':' are kept in that paragraph as "
                     f"its points (tačke), as the amendments cite them ('član 234. stav 1. tačka 3.'): "
                     f"{', '.join(joined)}.")
    return notes


def base_articles(raw: bytes) -> tuple[list[dict], list[str]]:
    paragraphs = gazette_paragraphs(raw)
    lines, headings, notes = base_lines(paragraphs)
    articles = with_headings(split_articles(lines, line_paragraphs=True), headings)
    notes += fix_base(articles)
    return articles, notes


CYRILLIC = dict(zip("абвгдђежзијклљмнњопрстћуфхцчџшАБВГДЂЕЖЗИЈКЛЉМНЊОПРСТЋУФХЦЧЏШ",
                    ["a", "b", "v", "g", "d", "đ", "e", "ž", "z", "i", "j", "k", "l", "lj", "m", "n", "nj", "o", "p",
                     "r", "s", "t", "ć", "u", "f", "h", "c", "č", "dž", "š", "A", "B", "V", "G", "D", "Đ", "E", "Ž",
                     "Z", "I", "J", "K", "L", "Lj", "M", "N", "Nj", "O", "P", "R", "S", "T", "Ć", "U", "F", "H", "C",
                     "Č", "Dž", "Š"]))


def latin(text: str) -> str:
    return "".join(CYRILLIC.get(c, c) for c in text)


def words(text: str) -> list[str]:
    return re.findall(r"\w+", latin(text).casefold())


def compare(articles: list[dict], cyrillic_raw: bytes) -> None:
    from fetch_act import lines_of  # noqa: PLC0415
    lines = lines_of(cyrillic_raw, "cyr.pdf", "")
    cyr = split_articles(lines, allow_irregular=True, line_paragraphs=True)
    cyr = [a for a in cyr if a["article"].startswith("čl. ")]
    print(f"gazette: {len(articles)} articles, Cyrillic copy: {len(cyr)} (compared by position)")
    for a, b in zip(articles, cyr):
        x = words(" ".join(a["paragraphs"]))
        y = words(" ".join(b["paragraphs"]))
        if x == y:
            continue
        ops = [op for op in difflib.SequenceMatcher(None, x, y, autojunk=False).get_opcodes() if op[0] != "equal"]
        shown = "; ".join(f"{' '.join(x[i1:i2]) or '∅'} | {' '.join(y[j1:j2]) or '∅'}" for _, i1, i2, j1, j2 in ops[:6])
        print(f"{a['article']} ({b['article']} in the copy): {shown}")


def squeeze(text: str) -> str:
    """Text for comparing an inserted provision with its source: Latin script, lower case, without whitespace,
    dashes, hyphens and quotation marks (the 50/10 gazette page extracts with spaces and hyphens inside words)."""
    return re.sub(r"[\s\-–—\u00ad„“”\"']", "", latin(text)).casefold()


def inserted_texts(edit: dict) -> list[str]:
    if edit["op"] in ("insert_paragraph", "replace_paragraph"):
        return [edit["text"]]
    if edit["op"] == "insert_article":
        new = edit["article"]
        return [t for t in [new.get("heading", ""), new.get("section", "")] if t] + new["paragraphs"]
    return []


def verify_insertions(edits: list[dict], sources: dict[str, str]) -> list[str]:
    """Checks that every paragraph, title and article an edit inserts appears word for word in the amending
    act's text (sources: act -> text). Returns the problems found."""
    problems = []
    squeezed = {act: squeeze(text) for act, text in sources.items()}
    for edit in edits:
        act = edit["by"].split()[0]
        if act not in squeezed:
            continue
        for text in inserted_texts(edit):
            if squeeze(text) not in squeezed[act]:
                problems.append(f"{edit['by']}: not found in {act}: {text[:60]!r}")
    return problems


def amending_texts(offline: bool) -> dict[str, str]:
    """The texts the inserted provisions are checked against: the 50/10 gazette page and the 66/18 adopted text."""
    from fetch_act import lines_of  # noqa: PLC0415
    from pdf_text import pdf_lines  # noqa: PLC0415
    gazette = "\n".join(pdf_lines(fetch("50/10 gazette", offline)))
    start = gazette.index("ОПШТЕМ") if "ОПШТЕМ" in gazette else 0
    adopted_66 = "\n".join(lines_of(fetch("66/18", offline), SOURCES["66/18"]["file"], ""))
    fetch("50/10", offline)   # kept in raw/ with the others; 50/10 inserted text is checked against the gazette
    fetch("87/07", offline)
    return {"50/10": gazette[start:], "66/18": adopted_66}


NOTES = [
    "Not an official consolidated text: no consolidated text of this act was found on an official site, so the text is "
    "the original act (Službeni glasnik Republike Srpske 13/02) with its amendments applied by hand (MH-57), as recorded "
    "edit by edit in scripts/corpus/amendments/rs-zakon-o-opstem-upravnom-postupku.json and rebuilt by "
    "scripts/corpus/rs_zoup.py. Applied, in this order: the correction 87/07 (ispravka), the Zakon o izmjenama i dopunama "
    "50/10 (33 articles) and the Zakon o izmjenama i dopunama 66/18 (16 articles). The National Assembly's list of adopted "
    "laws (checked 2026-12-13, newest entry August 2026) shows no later amendment.",
    "Sources. 13/02: the Latin edition of the gazette pages (Službeni glasnik Republike Srpske 13/02, 18 March 2002, pp. 1-28), "
    "posted by the RS Government (vladars.net, ministry mper), read from the Wayback Machine snapshot 20260106220523 because "
    "vladars.net does not answer from the runner. Its text layer uses an old YU font, decoded by scripts/corpus/yu_font.py "
    "({counts}). The decoded text was compared word by word with the Cyrillic copy of 13/02 posted by another RS ministry "
    "(mirl, snapshot 20260209104621): apart from the copy's own typing errors and its numbering slip (two articles '193', the "
    "second being 195) they agree; the differences that are slips of the gazette text are kept as published (see below). "
    "Paragraph breaks are taken from the gazette's first-line indents (yu_font.py); they agree with its extra spacing "
    "between paragraphs at all 2 928 line breaks inside the act's columns. "
    "87/07: the gazette page (Wayback snapshot 20260106203807). 50/10: the National Assembly's adopted text (Latin, "
    "narodnaskupstinars.net), with the inserted provisions checked against the gazette page (Cyrillic, Wayback snapshot "
    "20260106203807) and worded as the gazette prints them where the two differ (see below). 66/18: the National Assembly's "
    "adopted text only; the vladars.net file named for 66/18 holds pages 34-35 of issue 66/18 with a different act "
    "(Zakon o izmjenama i dopunama Zakona o izvršnom postupku), so the gazette wording of 66/18 is not verified.",
    "Language as published: the 2002 text is ekavian (rešenje, mesto), the provisions inserted or reworded by 50/10 and 66/18 "
    "are ijekavian (rješenje, mjesto), so amended articles mix both. Inserted articles keep the amendments' Latin text; the "
    "Cyrillic 50/10 gazette page was transliterated only to check it.",
    "50/10 čl. 1 (global replacements 'u cijelom tekstu Zakona u odgovarajućem padežu'): every occurrence of 'državni organ' in "
    "the 2002 text was replaced by 'republički organ uprave' in the same case and number (čl. 1 st. 1, 4, 20 st. 1 t. 2, 39 st. 2, "
    "40 st. 1, 41 st. 2, 3 and 4, 68 st. 5, 79 section title and st. 1 and 3, 83 st. 1, 211 st. 2), and every occurrence of "
    "'preduzeće' by 'privredno društvo' (čl. 1 st. 2, 4, 20 st. 1 t. 3 twice, 79 section title and st. 1 and 3, 80 st. 3, 83 st. 1, "
    "152 st. 1 and 2, 154 st. 1, 156, 174 st. 2, 213 st. 4). The case of 'preduzeća' was read from the context: nominative plural "
    "in čl. 1 st. 2 ('privredna društva, ustanove i druge organizacije'), genitive singular elsewhere. Only the words themselves "
    "were replaced: 'drugi državni organ' (čl. 4) became 'drugi republički organ uprave' although čl. 4 already names 'organ "
    "uprave'; 'poslove državne uprave' (čl. 1 st. 2), 'preduzetnik' and the verb 'preduzeti' are other words and stay. Article and "
    "section titles were included ('u cijelom tekstu'). Text inserted by 50/10 and 66/18 already uses the new terms.",
    "50/10 čl. 7: 'javni' was deleted before 'pravobranilac' (čl. 40, 211) and before 'tužilac' in every case (čl. 40, 46, 211, "
    "235, 247, 249, 253). Where 'Javni' began the sentence the next word now begins it, capitalised: 'Tužilac, pravobranilac i "
    "drugi republički organi uprave …' (čl. 40 st. 1, 211 st. 2), 'Tužilac može …' (čl. 235 st. 4).",
    "Doubts in applying 50/10, read literally: (1) čl. 2 inserts čl. 20 st. 1 t. 4 as quoted, without the ';' that ends the other "
    "points, and renumbers the old t. 4-6 to 5-7, but t. 7 (old t. 6) still says 'po odredbama tač. 1. do 5. ovog člana' (now t. 1 "
    "to 6 hold the rules): kept as published. (2) čl. 13 replaces the word 'pribiti' in čl. 74 and 83; čl. 74 st. 1 also has "
    "'saopštenje pribio na vrata', another form of the verb, which the amendment does not name: kept. (3) čl. 26 deletes 'ili u "
    "postupku po privrednom prestupu' in čl. 234 st. 1 t. 3 and čl. 237 st. 1 t. 2; čl. 237 st. 1 t. 2 keeps 'odnosno za gonjenje "
    "za privredni prestup', which the amendment does not name. In čl. 237 the comma before the deleted words is dropped with them. "
    "(4) čl. 32 inserts čl. 276a and 276b after čl. 276, the last article of Glava XVIII (section '2. Privremeni zaključak o "
    "obezbeđenju'), with no title of their own; they carry that part and section, as does 66/18's čl. 276v. (5) čl. 19 (čl. 173): "
    "st. 4 was reworded and st. 3 deleted, so the reworded paragraph is now st. 3.",
    "Wording of the 50/10 gazette page used where the Assembly's adopted text differs: commas in 'opštine, odnosno grada' and "
    "'načelnik, odnosno gradonačelnik' (čl. 26 st. 2), 'rukovodilac, odnosno starješina' (čl. 31a st. 1, 31b st. 1 and 3, 189a "
    "st. 3, 199 st. 1), 'unište, po potrebi' (čl. 189a st. 1), no comma in 'zahtjeva stranka podnese' (čl. 114 st. 2), the full stop "
    "ending čl. 240 st. 3 and 264 st. 3, 'Član 57a.' (the adopted text has '57a.') and 'sprovođenjem' in čl. 276a (adopted text: "
    "'provođenjem'). In čl. 31b st. 2 the gazette's dash between 'spreme' and 'odgovarajućeg smjera' is written '–' as in the "
    "adopted text.",
]


def build(offline: bool) -> int:
    raw = fetch("13/02", offline)
    articles, base_notes = base_articles(raw)
    edits = json.loads(EDITS.read_text(encoding="utf8"))
    problems = verify_insertions(edits, amending_texts(offline))
    if problems:
        raise SystemExit("inserted text not found in the amending acts:\n  " + "\n  ".join(problems))
    try:
        log = amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(str(e))
    from fetch_act import check_sequence  # noqa: PLC0415
    sequence = check_sequence(articles)
    if sequence:
        raise SystemExit("irregular article sequence after the amendments:\n  " + "\n  ".join(sequence))
    decoded = raw_text_counts(raw)
    notes = [NOTES[0], NOTES[1].format(counts=decoded)] + NOTES[2:] + [
        "Base text (13/02) as extracted: " + " ".join(base_notes),
        "Slips of the 2002 gazette text kept as published (the Cyrillic copy has the correct word): 'oragana' (čl. 26 st. 1), "
        "'zakljuka' (čl. 113), 'odredabama' (čl. 130), 'izjednačva' (čl. 152 st. 2), 'odgovriti' (čl. 166), 'reešenje' (čl. 202), "
        "'adninistrativno' (čl. 259); ijekavian 'rješenje' in čl. 205 and 227 st. 2 of the 2002 text is also as published. Where the gazette and the copy "
        "use different words that both read correctly or where it is unclear which is right, the gazette is followed: e.g. "
        "čl. 32 t. 3 'zastupnikom ili pomoćnikom stranke' (copy: 'punomoćnikom'), čl. 152 st. 3 'neispravno sastavljene' (copy: "
        "'neistinito'), čl. 164 'imovinskoj' (copy: 'materijalnoj'), čl. 268 'položi' (copy: 'naloži'). "
        "'python3 scripts/corpus/rs_zoup.py --compare' prints every difference.",
    ]
    FOLDER.mkdir(parents=True, exist_ok=True)
    meta = {
        "title": "Zakon o opštem upravnom postupku",
        "jurisdiction": "rs",
        "rank": "law",
        "gazette": "Službeni glasnik Republike Srpske 13/02, 87/07 (ispravka), 50/10, 66/18",
        "source_urls": [WAYBACK.format(**SOURCES[k]) if "snapshot" in SOURCES[k] else SOURCES[k]["url"]
                        for k in ("13/02", "87/07", "50/10", "50/10 gazette", "66/18", "13/02 cyr")],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
    }
    (FOLDER / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(FOLDER / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{FOLDER.relative_to(ROOT)}: {meta['articles']} articles ({len(log)} edits applied)")
    return 0


def raw_text_counts(raw: bytes) -> str:
    """The YU-font code points decoded in the base text, for the note on the source."""
    from pdf_text import page_lines  # noqa: PLC0415
    text = "".join(line.text for _, _, lines in page_lines(raw) for line in lines)
    letters = {"~": "č", "`": "ž", "{": "š", "}": "ć", "|": "đ", "w": "nj", "q": "lj", "x": "dž", "^": "Č", "@": "Ž",
               "[": "Š", "]": "Ć", "\\": "Đ", "W": "Nj", "Q": "Lj"}
    return "code points decoded in the issue's text layer: " + ", ".join(
        f"'{c}' {letters[c]} {n}×" for c, n in decode_counts(text).items())


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="compare the base text with the Cyrillic copy")
    parser.add_argument("--base-only", action="store_true", help="print the 2002 base text as JSON lines and stop")
    args = parser.parse_args()
    if args.compare or args.base_only:
        articles, _ = base_articles(fetch("13/02", args.offline))
        if args.compare:
            compare(articles, fetch("13/02 cyr", args.offline))
        else:
            for a in articles:
                print(json.dumps(a, ensure_ascii=False))
        return 0
    return build(args.offline)


if __name__ == "__main__":
    sys.exit(main())
