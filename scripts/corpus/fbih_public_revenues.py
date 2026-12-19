#!/usr/bin/env python3
"""Ingests the FBiH Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine
(MH-688).

  python3 scripts/corpus/fbih_public_revenues.py [--offline] [--compare]

Why: the FBiH Zakon o porezu na dohodak čl. 37 st. 1 and 7 send the income tax 'prema mjestu prebivališta poreznog
obveznika', a place outside the Federation for some residents (čl. 2 st. 3 tač. 2, čl. 2 st. 4); whether such a payment
can be made depends on the Federal Ministry of Finance's rules on the accounts and the manner of paying public revenues.
The issue named the Pravilnik o načinu uplate javnih prihoda budžeta i vanbudžetskih fondova na teritoriji Federacije
Bosne i Hercegovine (33/16 … 98/19); this rulebook (54/20) repealed it on its entry into force (tač. 13.2).

Text: the Tax Administration of FBiH's unofficial consolidation ('neslužbena prečišćena verzija') to 84/26, from its
regulations API (entry 'JP - Javni prihodi', `pravilnici[0].main`), read with pdf_text. The rulebook has no articles: it
is divided into numbered chapters ('3. PRIHODI OD DIREKTNIH POREZA'), sections ('3.3. Porez na dohodak') and points
('3.3.10.'), and cites its points ('tačke 3.3.2. ovog pravilnika'). Entries: a chapter without sections is one entry
`čl. N` (chapters 1, 10, 11, 13), each section of the other chapters one entry `čl. N.M`, with the chapter's title as
`part` and the section's title as `heading`; the entry's paragraphs are its points in order, so `čl. 3.3 st. 10` is
tačka 3.3.10 (paragraphs_by_position). Points of a further level ('2.1.7.1.', '10.4.1.', '11.2.1.') are lines of the
point above them; text printed after a section title before its first point (the tables of 12.2 and 12.3) is the
entry's first paragraph, so in those entries `st. P` is not point P (`check_positions` lists them).

Points are found in the text layer by their expected sequence (the next point, a first sub-point or the next point of
a level above), so a reference ('tačke 3.3.2.') or a table row ('64.1. Novčarsko posredovanje') never opens one.

--compare reads the original 54/20 (the Tax Administration's Bosnian copy) the same way and prints, point by point,
which points of the consolidation differ from it, for checking against the amending acts.
Python 3 standard library and the vendored pypdf (pdf_text).
"""
import argparse
import datetime as dt
import json
import re
import sys
import urllib.parse
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from fetch_act import ROOT, USER_AGENT  # noqa: E402
from pdf_text import pdf_lines  # noqa: E402

JURISDICTION = "fbih"
SLUG = "pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine"
TITLE = "Pravilnik o načinu uplate, pripadnosti i raspodjele javnih prihoda u Federaciji Bosne i Hercegovine"
AMENDING = ["55/20-ispravka", "63/20", "88/20", "28/21", "56/21", "83/21", "1/22", "34/22", "57/22", "76/22", "93/22",
            "94/22", "10/23", "37/23", "81/23", "23/24", "36/24", "57/24", "80/24", "99/24", "29/25", "46/25", "74/25",
            "11/26", "48/26", "84/26"]
GAZETTE = "Službene novine Federacije BiH 54/20, " + ", ".join(a.replace("-ispravka", " (ispravka)") for a in AMENDING)
API = "https://pufbih.ba/api/regulations/public/all"
URL = ("https://pufbih.ba/v1/public/upload/zakoni/26102026PRECISCENI%20Pravilnik%20o%20na%C4%8Dinu%20uplate%20pripadnosti"
       "%20i%20raspodjele%20javnih%20prihoda%20u%20FBiH%20NOVI%20PRECICENI%2084-26.pdf")
ORIGINAL = ("https://www.pufbih.ba/v1/public/upload/zakoni/a111e-pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-"
            "prihoda-u-federaciji-bosne-i-hercegovine-.pdf")
PUBLISHED = {"issue": "54/20", "date": "2020-08-07",
             "source": "act list of Službene novine FBiH 54/20 [7.8.2020.] on sluzbenilist.ba (gazette_toc.py --gazette "
                       "fbih, MH-688): 'PRAVILNIK O NAČINU UPLATE, PRIPADNOSTI I RASPODJELE JAVNIH PRIHODA U FEDERACIJI "
                       "BOSNE I HERCEGOVINE', Federalno ministarstvo finansija/financija"}
SECTIONED = {2, 3, 4, 5, 6, 7, 8, 9, 12}   # chapters divided into sections 'N.M.'
HEADER_END = "- neslužbena prečišćena verzija-"
HEADER_END_SEEN = "\0consolidation"   # marks the consolidation's lines (FIXES apply to it, not to the original)
FOOTNOTE = re.compile(r"^1 Objavljen u \"Službenim novinama Federacije BiH\" 27\.03\.2024\.")
SIGNATURE = re.compile(r"^Broj 05-02-2-4155/20 ")
# Layout: the text layer draws these titles inside the table before them; each is moved to just before the line named.
MOVES = [("12.1.2. Računi budžeta kantona", "Rbr NAZIV KANTONA NAZIV BANKE BROJ RAČUNA"),
         ("12.1.3. Računi budžeta jedinica lokalne samouprave", "Rbr NAZIV")]
# The consolidation's own slips, corrected to the amending act (each: printed, corrected, why). Applied once.
FIXES = [("8.5.3. Prilikom uplate prihoda iz tačke 8.5.2. ovog pravilnika u platnom nalogu se u polje 14 - Općina unosi "
          "šifra općine na čijoj teritoriji je učinjen prekršaj.",
          "8.3.3. Prilikom uplate prihoda iz tačke 8.3.2. ovog pravilnika u platnom nalogu se u polje 14 - Općina unosi "
          "šifra općine na čijoj teritoriji je učinjen prekršaj.",
          "57/24 tač. 2 adds tač. 8.3.3 after 8.3.2 with these words; the consolidation prints the point 57/24 tač. 3 adds "
          "after 8.5.2 a second time in its place")]
LABEL = re.compile(r"(?:(?<=^)|(?<=\s))(\d{1,2}(?:\.\d{1,2}){0,3})(?:\.(?=\s|[A-ZČĆŽŠĐ])|(?=\s[A-ZČĆŽŠĐ]))")
CAPS_TITLE = re.compile(r"\s*([A-ZČĆŽŠĐ][A-ZČĆŽŠĐ ,-]{3,}?)\s*(?=$|\d{1,2}\.1\.)")
NOT_AFTER = re.compile(r"\b(tačk[aeiu]|tačkom|tač\.|rbr\.?|br\.|broj|brojem|pod|i|do|od|iz|u|polje)\s*$", re.I)

NOTES = [
    "Bylaw of the Federal Ministry of Finance (Federalno ministarstvo finansija/financija), Službene novine Federacije "
    "BiH 54/20 of 7. 8. 2020, in force on the day after publication (tač. 13.3). It sets the kinds of public revenues, the "
    "deposit accounts at banks and the manner of paying, assigning and distributing public revenues in the Federation "
    "(tač. 1.1). On its entry into force the Pravilnik o načinu uplate javnih prihoda budžeta i vanbudžetskih fondova na "
    "teritoriji Federacije Bosne i Hercegovine (33/16, 89/16, 9/17, 33/17, 67/17, 9/18, 27/18, 55/18, 105/18, 18/19, "
    "41/19 i 98/19) ceased to apply (tač. 13.2); that rulebook was not ingested.",
    "Text: the Tax Administration of FBiH's unofficial consolidation to 84/26, headed '- neslužbena prečišćena verzija-' "
    "(pufbih.ba regulations API, entry 'JP - Javni prihodi', read 2026-12-19), not a gazette page; split by "
    "scripts/corpus/fbih_public_revenues.py. Its footnotes 1-11 give the publication and entry into force of 23/24 to "
    "84/26 (e.g. 80/24: published 11.10.2024, in force 12.10.2024, applied from 01.11.2024); they are left out of the "
    "text. The signature (Broj 05-02-2-4155/20, Juli 2020. godine, Ministrica Jelka Milićević) is left out.",
    "Structure: no articles; numbered chapters, sections and points, cited as points ('tačke 3.3.2. ovog pravilnika'). "
    "A chapter without sections is the entry 'čl. N' (1, 10, 11, 13), each section of the other chapters the entry "
    "'čl. N.M'; 'part' is the chapter's title, 'heading' the section's. The entry's paragraphs are its points in order "
    "(paragraphs_by_position), so 'čl. 3.3 st. 10' is tačka 3.3.10; points of a further level (2.1.7.1, 10.4.1-10.4.5, "
    "11.2.1-11.2.4) are lines of the point above them. Where a section prints text before its first point (the tables of "
    "12.2 Šifre općina and 12.3 Organizacioni kodovi), that text is the entry's first paragraph, so there 'st. P' is not "
    "point P (POSITION_NOTE).",
    "Corrected in the consolidation: FIXES_NOTE.",
    "Tables (kinds of revenue with their codes, accounts with bank and number, municipality codes, organisational codes) "
    "are kept as the text layer reads them, one row per line where it gives one; rows the layer wraps over two or three "
    "lines ('3. BOSANSKI' / 'PETROVAC' / bank, number) and two rows it puts on one line ('Breza 016 Kakanj 043', 'Čapljina "
    "021 Čitluk 023' in 12.2) are kept so. Two section titles the layer draws inside the table above them were moved "
    "before their own table (layout only): '12.1.2. Računi budžeta kantona' and '12.1.3. Računi budžeta jedinica lokalne "
    "samouprave'. The account tables of 12.1 (changed by most amending acts) and the organisational codes of 12.3 were "
    "not compared with the amending acts and are extracted only as one norm per table (MH-691), no number quoted: do not "
    "quote an account number from them without reading the amending act that last changed it.",
    "Compared with the original 54/20 (the Tax Administration's Bosnian copy, read the same way; fbih_public_revenues.py "
    "--compare, MH-688): tač. 1.1-1.4, 3.3.1-3.3.11, 10.1, 12.2 (the municipality codes) and 13.1-13.3 are word for word "
    "54/20; tač. 3.3.12 is word for word the point 80/24 tač. 1 adds after 3.3.11 (applied from 01.11.2024, 80/24 tač. 5); "
    "tač. 10.2 differs from 54/20 only in the field 10 item 3, where 57/24 tač. 4 replaces '11.10.2.' by '11.11.' (the "
    "consolidation prints '11.11.'), and tač. 10.4-10.4.5 are the points 36/24 adds after 10.3. No amending act names "
    "tač. 1.1-1.4, 3.3.1-3.3.11, 12.2 or 13 (each of the 25 amending acts read on the Tax Administration's copy; most "
    "change only account numbers in 12.1). The rest of the text is as consolidated.",
    "Amending acts: AMENDMENT_CHECK",
    "Layout of the text layer found while extracting (MH-691; the text is kept as read, the norms say where each "
    "piece belongs): the account tables of tač. 5.5.3, 5.5.4.3 and 5.5.6 are printed after tač. 5.5.7 (čl. 5.5 st. 7) "
    "and that of tač. 5.5.7 after the cantonal concession laws of tač. 5.6.1 (čl. 5.6 st. 1), assigned by order; rows "
    "68-80 of the local self-government accounts of tač. 12.1.3 and then the Kanton Sarajevo and Kanton 10 rows of "
    "the health insurance institutes are printed inside tač. 12.1.4 (čl. 12.1 st. 4); row 4 of tač. 2.3.2 wraps onto "
    "a line starting '4. Zakona'; the dash lines in tač. 4.2.3 are '– prečišćeni tekst' of two law titles.",
]
AMENDMENT_CHECK = (
    "the Tax Administration lists 54/20 with 55/20-ispravka and 25 amending rulebooks to 84/26 (regulations API, read "
    "2026-12-19), and links copies of the 25 (not of the correction 55/20). The act lists of Službene novine FBiH "
    "2020-2026 on sluzbenilist.ba (gazette_toc.py --gazette fbih --match 'NACINU UPLATE' --match 'UPLATE, PRIPADNOSTI' "
    "--match 'JAVNIH PRIHODA', read 2026-12-19, MH-688) list 54/20 (7.8.2020) and 23 of the amending rulebooks, the last "
    "84/26 (23.10.2026); they list neither 46/25 (the Tax Administration's copy is the gazette page 'Broj 46 - Strana 2 "
    "… Petak, 20. 6. 2025.') nor the correction in 55/20, whose list names no act of the Ministry (a list can be "
    "incomplete); issues 2022/004 and 005 list no act and were not checked. No later amending act or repeal was found."
)


def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=120) as response:
        return response.read()


def folder() -> Path:
    return ROOT / "corpus" / JURISDICTION / SLUG


def source(name: str, url: str, offline: bool) -> bytes:
    path = folder() / "raw" / name
    if offline:
        return path.read_bytes()
    raw = fetch(url)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def body_lines(raw: bytes) -> list[str]:
    """The consolidation's lines after its header, without the footnote line and the signature, titles moved (MOVES)."""
    lines = [line.strip() for line in pdf_lines(raw)]
    if HEADER_END in lines:
        lines = [HEADER_END_SEEN] + lines[lines.index(HEADER_END) + 1:]
    else:   # the original 54/20 has no such header: start at its first chapter
        lines = lines[next(i for i, line in enumerate(lines) if line.startswith("1. OPĆE ODREDBE")):]
    lines = [line for line in lines if line and not FOOTNOTE.match(line)]
    for i, line in enumerate(lines):
        if SIGNATURE.match(line):
            lines = lines[:i]
            break
    if HEADER_END_SEEN in lines:
        lines.remove(HEADER_END_SEEN)
        for printed, corrected, _ in FIXES:
            i = lines.index(printed)
            lines[i] = corrected
    for title, before in MOVES:
        if title in lines and before in lines:
            lines.remove(title)
            lines.insert(lines.index(before), title)
    return lines


def candidates(path: tuple[int, ...]) -> list[tuple[int, ...]]:
    """Labels that may follow `path`: its first sub-point, then the next (or the one after next, a skipped number) at
    each level from the deepest up."""
    out = [path + (1,)] if len(path) < 4 else []
    for j in range(len(path) - 1, -1, -1):
        out += [path[:j] + (path[j] + 1,), path[:j] + (path[j] + 2,)]
    return out


def segments(lines: list[str]) -> list[tuple[tuple[int, ...], str]]:
    """The text cut at each point label found in sequence: (label, text from the label to the next one). Text before
    the first label is dropped (there is none after the header). Line breaks inside a segment are kept."""
    text = "\n".join(lines)
    out: list[tuple[tuple[int, ...], int]] = []
    path: tuple[int, ...] = ()
    for m in LABEL.finditer(text):
        label = tuple(int(x) for x in m.group(1).split("."))
        if path and label not in candidates(path):
            continue
        if not path and label != (1,):
            continue
        if NOT_AFTER.search(text[text.rfind("\n", 0, m.start()) + 1:m.start()]):   # a reference on the same line
            continue
        if len(label) == 1 and not CAPS_TITLE.match(text, m.end()):
            continue        # a chapter's title is in capitals; a table row '4. Porez …' is not a chapter
        if len(label) == 1 and not text[m.start() - 1:m.start()] in ("", "\n"):
            continue
        out.append((label, m.start()))
        path = label
    result = []
    for k, (label, start) in enumerate(out):
        end = out[k + 1][1] if k + 1 < len(out) else len(text)
        result.append((label, text[start:end].strip()))
    return result


def title_and_rest(label: tuple[int, ...], seg: str) -> tuple[str, str]:
    """A chapter's or section's title (the rest of its first line) and any text after it."""
    head = re.sub(r"^\d{1,2}(?:\.\d{1,2})*\.?\s*", "", seg, count=1)
    first, _, rest = head.partition("\n")
    return first.strip(), rest.strip()


def build_entries(segs: list[tuple[tuple[int, ...], str]]) -> list[dict]:
    entries: list[dict] = []
    chapter_title = ""
    entry = None
    for label, seg in segs:
        n = label[0]
        if len(label) == 1:
            chapter_title, rest = title_and_rest(label, seg)
            chapter_title = f"{n}. {chapter_title}"
            if rest:
                raise SystemExit(f"text after the title of chapter {n}: {rest[:80]!r}")
            entry = None
            if n not in SECTIONED:
                entry = {"article": f"čl. {n}", "heading": chapter_title[len(f'{n}. '):], "paragraphs": []}
                entries.append(entry)
            continue
        if n in SECTIONED and len(label) == 2:
            title, rest = title_and_rest(label, seg)
            entry = {"article": f"čl. {n}.{label[1]}", "part": chapter_title, "heading": title, "paragraphs": []}
            if rest:
                entry["paragraphs"].append(rest)
            entries.append(entry)
            continue
        if entry is None:
            raise SystemExit(f"point {'.'.join(map(str, label))} outside an entry")
        depth = 2 if n not in SECTIONED else 3     # a point of the entry; deeper labels are lines of the point above
        if len(label) == depth:
            entry["paragraphs"].append(seg)
        else:
            if not entry["paragraphs"]:
                raise SystemExit(f"sub-point {label} before any point")
            entry["paragraphs"][-1] += "\n" + seg
    return entries


def check_positions(entries: list[dict]) -> list[str]:
    """Entries whose paragraph P does not open with point N.M.P (or N.P)."""
    out = []
    for e in entries:
        ident = e["article"][len("čl. "):]
        for i, p in enumerate(e["paragraphs"]):
            if not p.startswith(f"{ident}.{i + 1}"):
                out.append(f"{e['article']} ¶{i + 1}: {p[:40]!r}")
                break
    return out


def points(raw: bytes) -> dict[str, str]:
    return {".".join(map(str, label)): " ".join(seg.split()) for label, seg in segments(body_lines(raw))}


def compare(offline: bool) -> None:
    cons = points(source("consolidation-84-26.pdf", URL, offline))
    orig = points(source("original-54-20.pdf", ORIGINAL, offline))
    for key in sorted(set(cons) | set(orig), key=lambda s: [int(x) for x in s.split(".")]):
        if cons.get(key) != orig.get(key):
            state = "added" if key not in orig else "not in the consolidation" if key not in cons else "differs"
            print(f"{key}: {state}")


def build(offline: bool) -> None:
    raw = source("consolidation-84-26.pdf", URL, offline)
    entries = build_entries(segments(body_lines(raw)))
    off = check_positions(entries)
    position_note = ("entries whose paragraph P is not point P: " + "; ".join(off)) if off else "none"
    notes = [n.replace("AMENDMENT_CHECK", AMENDMENT_CHECK).replace("POSITION_NOTE", position_note)
             .replace("FIXES_NOTE", "; ".join(f"'{p[:40]} …' printed for '{c[:40]} …' ({why})" for p, c, why in FIXES))
             for n in NOTES]
    meta = {
        "title": TITLE,
        "jurisdiction": JURISDICTION,
        "rank": "bylaw",
        "gazette": GAZETTE,
        "source_urls": [URL, ORIGINAL, API],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "consolidation": {"status": "unofficial", "by": "Tax Administration of FBiH", "by_bs": "Porezna uprava Federacije BiH",
                          "label": "neslužbena prečišćena verzija",
                          "evidence": "the Tax Administration of FBiH's unofficial consolidation to 84/26, headed '- neslužbena prečišćena verzija-'"},
        "articles": len(entries),
        "paragraphs_by_position": True,
        "notes": notes,
    }
    base = folder()
    if (base / "meta.json").exists():   # keep what later stages added
        old = json.loads((base / "meta.json").read_text(encoding="utf8"))
        for k in ("norms_partial", "validity"):
            if old.get(k):
                meta[k] = old[k]
    meta["published"] = PUBLISHED
    base.mkdir(parents=True, exist_ok=True)
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for e in entries:
            f.write(json.dumps(e, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {len(entries)} entries; positions: {position_note}")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="read the PDFs in raw/ instead of downloading them")
    parser.add_argument("--compare", action="store_true", help="list the points that differ from the original 54/20")
    args = parser.parse_args()
    if args.compare:
        compare(args.offline)
    else:
        build(args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
