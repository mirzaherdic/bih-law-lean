#!/usr/bin/env python3
"""Ingests two RS acts that witnesses of the education candidates BIH-0317 and BIH-0320 need (MH-580).

  python3 scripts/corpus/rs_education_witnesses.py [--offline] [--only SLUG] [--list SLUG]

1. Zakon o zapošljavanju stranih državljana i lica bez državljanstva (Službeni glasnik Republike Srpske 24/09, 117/11,
   56/22): BIH-0317 needs to know whether it bars a foreigner with a permit from a teacher's post (Zakon o radu čl. 31
   refers to it). Base text: the National Assembly's adopted Latin text of 24/09 (narodnaskupstinars.net, a legacy .doc
   in a ZIP, read by doc_text.py). Amendments, applied by amend.py from scripts/corpus/amendments/rs-<slug>.json, every
   inserted text found in the amending act's text: 117/11 (the Assembly's list of adopted laws has no entry for it;
   read from the copy of the gazette page in FAOLEX, the legal database of the UN Food and Agriculture Organization,
   bih205511.pdf, Cyrillic, its insertions transliterated to Latin) and 56/22 (the Assembly's adopted Latin text).
   The act lists of Službeni glasnik Republike Srpske 2009-2026 (gazette_toc.py --match 'ZAPOSLJAVANJU STRANIH',
   'STRANIH DRZAVLJANA') show no other amending act.

2. Правилник о врсти стручне спреме наставника и стручних сарадника у средњим техничким и средњим стручним школама
   (29/12, 80/14, 83/15): the rulebook that lists, for each subject and occupation of the technical and vocational
   schools, the qualifications a teacher must have; BIH-0320 needs a qualification below 240 ECTS it admits for a
   practical-training teacher. The rulebook was made under the earlier Zakon o srednjem obrazovanju i vaspitanju
   (74/08 ... 104/11, čl. 76 st. 7) and is applied under čl. 175 of the law in force (41/18) until the rulebook of its
   čl. 104 st. 12 is made; the Ministry of Education and Culture's page of secondary-education regulations (capture of
   7 August 2025) lists it with its two amendments and no rulebook on professional profiles for these schools. Source:
   the gazette pages the Ministry posts (vladars.rs, read from the Wayback Machine). The 29/12 pages draw the annexes
   in fonts whose /ToUnicode tables give glyph names ('/g617'); glyph_names_fixed() writes a ToUnicode table from each
   font's /Differences, reading the glyph names as Times New Roman glyph ids (g570-g633 = А-я, g556-g569 = Ѐ+1 ...
   U+040E, g634-g648 = ё ... ў) and uniXXXX/afii names by the Adobe Glyph List; the text of the articles, which the
   original tables read correctly, comes out the same. Syllable spaces are dropped (pdf_text.py syllable_spaces).
"""
import argparse
import contextlib
import datetime as dt
import io
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import labour_bylaws as lb  # noqa: E402  (fetch, join_continuations, squeeze, inserted)
import pdf_text  # noqa: E402  (puts the vendored pypdf first on sys.path)
import pypdf  # noqa: E402
from pypdf.generic import DecodedStreamObject, NameObject  # noqa: E402
from fetch_act import ARTICLE, ROOT, check_sequence, count_articles, lines_of, split_articles  # noqa: E402
from rs_education import as_latin, lookalikes  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
WAYBACK = "https://web.archive.org/web/{}id_/{}"
MPK_DOCS = "https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mpk/PAO/Documents/"

FOREIGNERS = {
    "slug": "zakon-o-zaposljavanju-stranih-drzavljana-i-lica-bez-drzavljanstva",
    "title": "Zakon o zapošljavanju stranih državljana i lica bez državljanstva",
    "rank": "law",
    "gazette": "Službeni glasnik Republike Srpske 24/09, 117/11, 56/22",
    "published": {"issue": "24/09", "date": "2009-04-01",
                  "source": "act list of Službeni glasnik Republike Srpske 24/09 ('01. април 2009.', gazette_toc.py)"},
    "base": {"url": ASSEMBLY + "Zakon_o_zaposljavanju_stranih_drzavljanima_0.zip", "file": "24-09.zip"},
    "amendments": [
        {"act": "117/11", "url": "https://faolex.fao.org/docs/pdf/bih205511.pdf", "file": "117-11.pdf", "cyrillic": True,
         "start": "О ИЗМЈЕНИ И ДОПУНИ ЗАКОНА О ЗАПОШЉАВАЊУ", "end": "Број: 01-1711/11"},
        {"act": "56/22", "url": ASSEMBLY + "lat%20Zakona%20o%20dop%20Zakona%20o%20zaposljavanju%20stranih%20drzavljanja_la.zip",
         "file": "56-22.zip"},
    ],
    "notes": [
        "Not an official consolidated text: the original Zakon o zapošljavanju stranih državljana i lica bez "
        "državljanstva (Službeni glasnik Republike Srpske 24/09; adopted 11 March 2009, Broj: 01-398/09; in force on the "
        "eighth day after publication, čl. 18; published 1 April 2009) with the Zakon o izmjeni i dopuni (117/11; adopted 3 "
        "November 2011, Broj: 01-1711/11, published 25 November 2011, in force on the eighth day after publication, its "
        "čl. 3) and the Zakon o dopunama (56/22; adopted 1 "
        "June 2022, Broj: 02/1-021-573/22, published 14 June 2022, in force on the eighth day after publication, its čl. 3) "
        "applied by scripts/corpus/rs_education_witnesses.py (MH-580). No other amending act: the act lists of Službeni "
        "glasnik Republike Srpske 2009-2026 (gazette_toc.py --gazette rs --match 'ZAPOSLJAVANJU STRANIH' --match "
        "'STRANIH DRZAVLJANA', read 2026-12-18) list 24/09, 117/11, 56/22 and, every year, the Government's decision on "
        "the annual quota of work permits (čl. 5 st. 3), no other law (issues listing no act and not conclusive from "
        "their PDF: 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; "
        "2021/003; 2022/116; 2024/074, 104); the National Assembly's list of adopted laws (filters 'zapošljavanju "
        "stranih', 'stranih', 'bez državljanstva', read 2026-12-18) shows 24/09, 56/22 and the laws of the earlier act "
        "(97/04, 96/05, 123/06) that čl. 17 repealed.",
        "Sources. 24/09: the Assembly's adopted Latin text (law page 'Zakon o zapošljavanju stranih državljana i lica bez "
        "državljanstva', gazette 24/09, 'Zakon_o_zaposljavanju_stranih_drzavljanima_0.zip', a legacy Word .doc read by "
        "doc_text.py, which loses Word's list numbering: this text types its labels '(1)', 'a)' itself). Not checked "
        "against the 24/09 gazette page, which could not be found on an official site (the gazette's own database needs "
        "a login). 117/11: the Assembly's list has no page for it; its text is read from a copy of the gazette page "
        "(Cyrillic, text layer, with the promulgation decree Ukaz 01-020-3052/11) in FAOLEX, the free legal database of "
        "the UN Food and Agriculture Organization (faolex.fao.org/docs/pdf/bih205511.pdf), not a BiH official site; it "
        "was used because no official copy was found, and the 56/22 law, whose citation of the act names '24/09 i 117/11' "
        "and whose čl. 2 adds words after 'Srpske' in čl. 6 st. 1 tač. d) as 117/11 worded it, agrees with it. Its "
        "inserted text is transliterated to Latin (rs_education.as_latin) and so applied. 56/22: the Assembly's adopted "
        "Latin text (legacy .doc), not checked against its gazette page.",
        "Language as published in the adopted text: ijekavian, Latin script; list items are lettered in the Cyrillic "
        "order (a, b, v, g, d, đ, e, ž, z, i, j, k, l, lj, m, n, nj, o, p, r). Typing slips of the adopted text are kept "
        "('Repulike' in čl. 10 tač. p).",
    ],
}

RULEBOOK = {
    "slug": "pravilnik-o-vrsti-strucne-spreme-nastavnika-i-strucnih-saradnika-u-srednjim-tehnickim-i-srednjim-strucnim-skolama",
    "title": "Правилник о врсти стручне спреме наставника и стручних сарадника у средњим техничким и средњим "
             "стручним школама",
    "rank": "bylaw",
    "gazette": "Službeni glasnik Republike Srpske 29/12, 80/14, 83/15",
    "published": {"issue": "29/12", "date": "2012-03-29",
                  "source": "act list of Službeni glasnik Republike Srpske 29/12 ('29. март 2012.', gazette_toc.py)"},
    "base": {"url": WAYBACK.format("20260113", MPK_DOCS + "Pravilnik%20o%20vrsti%20ss%20nastavnika%20i%20strucnih%20"
                                   "saradnika%20u%20srednjim%20teh%20i%20ss%20skolama%202012.pdf"),
             "file": "29-12.pdf", "start": "На основу члана 76. став 7. Закона о средњем образовању",
             "end": "Прилог број 1."},
    "amendments": [
        {"act": "80/14", "url": WAYBACK.format("20260113", MPK_DOCS + "Pravilnik%20o%20izmjeni%20Pravilnika%20o%20vrsti"
                                               "%20ss%20nastavnika%20i%20strucnih%20saradnika%20u%20srednjim%20teh%20i"
                                               "%20ss%20skolama%202014.pdf"),
         "file": "80-14.pdf", "start": "На основу члана 75. став 6.", "end": "Број: 07.04/020-2163/14"},
        {"act": "83/15", "url": WAYBACK.format(
            "20260113", MPK_DOCS + "%d0%9f%d1%80%d0%b0%d0%b2.%20%d0%be%20%d0%b8%d0%b7%d0%bc%d1%98.%20%d0%b8%20%d0%b4%d0%be"
            "%d0%bf.%20%d0%9f%d1%80%d0%b0%d0%b2.%20%d0%be%20%d0%b2%d1%80%d1%81%d1%82%d0%b8%20%d1%81%d1%82%d1%80%d1%83%d1"
            "%87.%20%d1%81%d0%bf%d1%80%d0%b5%d0%bc%d0%b5%20%d0%bd%d0%b0%d1%81%d1%82%d0%b0%d0%b2.%20%d0%b8%20%d1%81%d1%82"
            "%d1%80%d1%83%d1%87.%20%d1%81%d0%b0%d1%80%d0%b0%d0%b4.%20%d1%83%20%d1%81%d1%80%d0%b5%d0%b4%d1%9a%d0%b8%d0%bc"
            "%20%d1%82%d0%b5%d1%85%d0%bd.%20%d0%b8%20%d1%81%d1%82%d1%80%d1%83%d1%87.%20%d1%88%d0%ba%202015.pdf"),
         "file": "83-15.pdf", "start": "На основу члана 76. став 6.", "end": "Број: 07.042/020-2097/15"},
    ],
    # the annexes ingested from 29/12, with the line that opens each; Прилог број 1 (general subjects) was replaced by
    # 80/14 and again by 83/15 and is not ingested
    "annexes": [(n, f"Прилог број {n}.") for n in range(2, 15)],
    "corrections": [
        # a justified last line whose letters the gazette spaces apart (syllable_spaces keeps them)
        ("министар просвјете и култ у р е д о н о с и", "министар просвјете и културе доноси"),
    ],
    "notes": [
        "Bylaw of the RS Minister of Education and Culture under the Zakon o srednjem obrazovanju i vaspitanju "
        "(74/08, 106/09, 104/11) čl. 76 st. 7, dated 28 December 2011 (Број: 07.021/020-715/11), Službeni glasnik "
        "Republike Srpske 29/12 (29 March 2012); in force on the eighth day after publication (čl. 23); it repealed the "
        "rulebook 91/09 (čl. 22). Amended by the Правилник о измјени (80/14, 22 August 2014, Број: 07.04/020-2163/14: replaces Прилог "
        "број 1) and the Правилник о измјени и допуни (83/15, 23 September 2015, Број: 07.042/020-2097/15: replaces "
        "Прилог број 1 again and adds čl. 20a), both made under the same law as amended by 33/14.",
        "Which act applies: the law in force, Zakon o srednjem obrazovanju i vaspitanju 41/18, calls for a rulebook on the "
        "professional profiles and titles of teachers and professional associates in technical and vocational schools "
        "(čl. 104 st. 12; its čl. 104 st. 4 and čl. 105 st. 3 refer to it). No such rulebook was found: the Ministry's "
        "page of secondary-education regulations (capture of 7 August 2025) lists this rulebook with its two amendments "
        "and the profiles rulebook for the gymnasium (120/20) only, and the act lists of Službeni glasnik Republike "
        "Srpske 2012-2026 (gazette_toc.py --match 'VRSTI STRUCNE SPREME' --match 'PROFILIMA', read 2026-12-18) show none, "
        "and no amending act of this rulebook but 80/14 and 83/15 (the rulebooks on the profiles of teachers 'и "
        "васпитача' 77/09 ... 76/15, on the qualifications in the gymnasium 34/15, 83/15 and on the profiles in the "
        "gymnasium 120/20 are other acts; issues listing no act and not conclusive: 2012/050, 080, 108; 2014/039, 105; "
        "2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104). Under čl. 175 of the law the "
        "bylaws made under the earlier law apply until the new ones are made, where they do not conflict with it.",
        "Sources: the gazette pages the Ministry of Education and Culture posts on its page 'Средње образовање' "
        "(vladars.rs, not reachable from the runner; read from the Wayback Machine): 29/12 (the issue's pages from "
        "the decision before the rulebook to the end of its annexes), 80/14 p. 3 ff., 83/15 p. 18 ff. The pages of "
        "29/12 draw the annexes in fonts whose /ToUnicode tables are broken (glyph names as text); they are read "
        "through tables rebuilt from the fonts' /Differences (glyph_names_fixed): the first-time reading of a glyph-id "
        "font, checked on the words it gives (ЗАНИМАЊЕ, ГЕОЛОГИЈА, ЖЕЉЕЗНИЧКОГ, њемачки) and on the articles, which "
        "come out letter for letter as the original tables read them.",
        "Annexes. Прилог број 2 to 14 (the qualifications for the subjects of each field of occupations, čl. 6-18) are "
        "entries 'Prilog 2' ... 'Prilog 14' after the articles; their heading is the field's title. Each is a table of "
        "three columns (ЗАНИМАЊЕ / ПРЕДМЕТ / ВРСТА СТРУЧНЕ СПРЕМЕ): the text layer gives its cells line by line in "
        "reading order, and the entry keeps those lines as paragraphs, one per line; where the layer sets the end of "
        "one cell and the start of the next on one line (a qualification and the next subject's name: '- дипломирани "
        "ветеринар Практична настава'), the line is kept as it comes. Occupation names broken over several lines in "
        "their narrow column ('ТЕХНИЧАР / ЕЛЕКТРО- / ЕНЕРГЕТИ- / КЕ') stay so. Прилог број 1 (general-education "
        "subjects, čl. 4) is not ingested: it was replaced by 80/14 and again by 83/15, and no candidate needs it.",
        "Annexes, checked in MH-3013: the glyph of 'џ' in the fonts of 29/12 was read as 'ў' ('менаўер', 'Менаўмент' in Prilog 11 and Prilog 12) and is now read as 'џ' (glyph_char: the font has no U+045D); corrected in the entries by hand, as the Wayback Machine refused the PDF (HTTP 429) on 2026-12-29. Prilog 14 keeps, between two rows of occupation 1, a notice of the Republički zavod za statistiku printed on the same gazette page ('Републички завод за статистику' to 'Др Радмила Чичковић, с.р.'): it is not part of this rulebook and has no norm.",
        "Language as published: ijekavian, Cyrillic.",
    ],
}

ACTS = {a["slug"]: a for a in (FOREIGNERS, RULEBOOK)}


def folder(act: dict) -> Path:
    return ROOT / "corpus" / "rs" / act["slug"]


def raw_file(act: dict, source: dict, offline: bool) -> bytes:
    path = folder(act) / "raw" / source["file"]
    if offline:
        return path.read_bytes()
    raw = lb.fetch(source["url"])
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


# --- glyph-name fonts (29/12) -------------------------------------------------------------------------------------

AGL = {f"afii{10017 + k}": chr(0x410 + k) for k in range(6)}
AGL["afii10023"] = "Ё"
AGL.update({f"afii{10024 + k}": chr(0x416 + k) for k in range(26)})
AGL.update({f"afii{10051 + k}": chr(0x402 + k) for k in range(13)})
AGL.update({f"afii{10065 + k}": chr(0x430 + k) for k in range(6)})
AGL["afii10071"] = "ё"
AGL.update({f"afii{10072 + k}": chr(0x436 + k) for k in range(26)})
AGL.update({f"afii{10099 + k}": chr(0x452 + k) for k in range(12)})
AGL.update({"afii10145": "Џ", "afii10193": "џ", "space": " ", "hyphen": "-", "period": ".", "comma": ",", "at": "@",
            "zero": "0", "one": "1", "two": "2", "three": "3", "four": "4", "five": "5", "six": "6", "seven": "7",
            "eight": "8", "nine": "9", "parenleft": "(", "parenright": ")", "colon": ":", "semicolon": ";",
            "slash": "/", "quotedblleft": "“", "quotedblright": "”", "quotedbl": "\"", "endash": "–", "emdash": "—",
            "odieresis": "ö"})


def glyph_char(name: str) -> "str | None":
    m = re.fullmatch(r"g(\d+)", name)
    if m:   # Times New Roman glyph ids
        n = int(m.group(1))
        if 556 <= n <= 569:   # the font has no U+040D and U+045D: Ў, Џ and ў, џ follow Ќ and ќ (MH-3013)
            return "ЎЏ"[n - 568] if n >= 568 else chr(0x400 + n - 555)
        if 570 <= n <= 633:
            return chr(0x410 + n - 570)
        if 634 <= n <= 647:
            return "ўџ"[n - 646] if n >= 646 else chr(0x451 + n - 634)
        return None
    if re.fullmatch(r"uni[0-9A-F]{4}", name):
        return chr(int(name[3:], 16))
    if len(name) == 1:
        return name
    return AGL.get(name)


def glyph_names_fixed(raw: bytes) -> bytes:
    """The PDF with a ToUnicode table built from /Differences for every simple font that names glyphs 'gNNN'."""
    writer = pypdf.PdfWriter(clone_from=pypdf.PdfReader(io.BytesIO(raw)))
    unknown = set()
    for page in writer.pages:
        for font in page["/Resources"].get("/Font", {}).values():
            font = font.get_object()
            enc = font.get("/Encoding")
            enc = enc.get_object() if enc is not None else None
            if not hasattr(enc, "get") or "/Differences" not in enc:
                continue
            diffs = list(enc["/Differences"])
            if not any(isinstance(x, str) and re.fullmatch(r"/g\d+", x) for x in diffs):
                continue
            code, table = 0, {}
            for x in diffs:
                if isinstance(x, int):
                    code = x
                    continue
                char = glyph_char(str(x)[1:])
                if char is None:
                    unknown.add(str(x))
                else:
                    table[code] = char
                code += 1
            body = ["/CIDInit /ProcSet findresource begin", "12 dict begin", "begincmap",
                    "/CIDSystemInfo << /Registry (Adobe) /Ordering (UCS) /Supplement 0 >> def",
                    "/CMapName /Fixed def", "/CMapType 2 def", "1 begincodespacerange", "<00> <FF>", "endcodespacerange"]
            items = sorted(table.items())
            for i in range(0, len(items), 100):
                chunk = items[i:i + 100]
                body += [f"{len(chunk)} beginbfchar"] + [f"<{c:02X}> <{ord(u):04X}>" for c, u in chunk] + ["endbfchar"]
            body += ["endcmap", "CMapName currentdict /CMap defineresource pop", "end", "end"]
            stream = DecodedStreamObject()
            stream.set_data("\n".join(body).encode())
            font[NameObject("/ToUnicode")] = writer._add_object(stream)
    if unknown:
        raise SystemExit(f"glyph names not read: {sorted(unknown)}")
    out = io.BytesIO()
    writer.write(out)
    return out.getvalue()


def pdf_lines(raw: bytes) -> list[str]:
    with contextlib.redirect_stderr(io.StringIO()):
        lines = pdf_text.pdf_lines(raw, ARTICLE, syllable_spaces=True)
    return [re.sub(r"\s+", " ", line).strip() for line in lines if line.strip()]


def between(lines: list[str], start: str, end: str, what: str) -> list[str]:
    first = [i for i, line in enumerate(lines) if line.startswith(start)]
    if len(first) != 1:
        raise SystemExit(f"{what}: start {start!r} found {len(first)} times")
    last = [i for i in range(first[0], len(lines)) if lines[i].startswith(end)]
    if not last:
        raise SystemExit(f"{what}: end {end!r} not found")
    return lines[first[0]:last[0] + 1]


# --- amendments ---------------------------------------------------------------------------------------------------

def amending_text(act: dict, amendment: dict, offline: bool) -> str:
    raw = raw_file(act, amendment, offline)
    lines = pdf_lines(raw) if raw[:4] == b"%PDF" else lines_of(raw, amendment["file"], "")
    if amendment.get("start"):
        lines = between(lines, amendment["start"], amendment["end"], amendment["act"])
    text = "\n".join(lines)
    if amendment.get("cyrillic") and act["slug"] == FOREIGNERS["slug"]:
        text = as_latin(text)
    return text


def apply_amendments(act: dict, articles: list[dict], offline: bool) -> list[str]:
    texts = {a["act"]: lb.squeeze(amending_text(act, a, offline)) for a in act["amendments"]}
    edits = json.loads((HERE / "amendments" / f"rs-{act['slug']}.json").read_text(encoding="utf8"))
    problems = []
    for edit in edits:
        for text in lb.inserted(edit):
            bare = re.sub(r"^\(\d+\)\s*", "", text)
            if text and lb.squeeze(bare) not in texts[edit["by"].split()[0]]:
                problems.append(f"{edit['by']}: not in the amending act: {text[:70]!r}")
    if problems:
        raise SystemExit("\n".join(problems))
    try:
        return amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(f"{act['slug']}: {e}")


# --- builds -------------------------------------------------------------------------------------------------------

def foreigners_articles(act: dict, offline: bool) -> list[dict]:
    lines = lines_of(raw_file(act, act["base"], offline), act["base"]["file"], "")
    first = [i for i, line in enumerate(lines) if line == "Član 1."]
    last = [i for i, line in enumerate(lines) if line.startswith("Broj: 01-398/09")]
    if len(first) != 1 or len(last) != 1:
        raise SystemExit(f"{act['slug']}: cannot find the act's first article and closing line")
    return split_articles(lines[first[0]:last[0]])


def rulebook_articles(act: dict, offline: bool, listing: bool = False) -> list[dict]:
    raw = glyph_names_fixed(raw_file(act, act["base"], offline))
    page = pdf_lines(raw)
    lines = between(page, act["base"]["start"], act["base"]["end"], act["slug"])[:-1]
    for old, new in act["corrections"]:
        hits = [i for i, line in enumerate(lines) if old in line]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: correction {old!r} matches {len(hits)} lines")
        lines[hits[0]] = lines[hits[0]].replace(old, new)
    lines, joined = lb.join_continuations(lines)
    if joined:
        act["notes"].append("Lines joined (a paragraph broken in the source): " + "; ".join(joined) + ".")
    if listing:
        print("\n".join(lines))
    articles = split_articles(lines, preamble_start="На основу члана 76. став 7.")
    # the annexes: from 'Прилог број N.' to the next annex; Прилог број 14 runs to the end of the posted pages
    starts = {n: [i for i, line in enumerate(page) if line == opener] for n, opener in act["annexes"]}
    for n, hits in starts.items():
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: annex {n} opens {len(hits)} times")
    order = [starts[n][0] for n, _ in act["annexes"]]
    for k, (n, _) in enumerate(act["annexes"]):
        body = page[order[k] + 1:order[k + 1] if k + 1 < len(order) else len(page)]
        if listing:
            print(f"=== Prilog {n}", *body, sep="\n")
        title = []
        while body and body[0] == body[0].upper() and not body[0].startswith(("Ред.", "ЗАНИМАЊЕ")):
            title.append(body.pop(0))
        header = ["Ред. бр.", "Ред. број", "ЗАНИМАЊЕ ПРЕДМЕТ ВРСТА СТРУЧНЕ СПРЕМЕ"]
        while body and body[0] in header:
            body.pop(0)
        if not title or not body:
            raise SystemExit(f"{act['slug']}: annex {n}: no title or no rows")
        articles.append({"article": f"Prilog {n}", "heading": " ".join(title), "paragraphs": body})
    # Latin letters the page types for their Cyrillic look-alikes inside Cyrillic words ('односe') read as Cyrillic
    found = []
    for a in articles:
        fixed = []
        for p in a["paragraphs"]:
            text, words = lookalikes(p)
            fixed.append(text)
            found += [f"{w} ({a['article']})" for w in words]
        a["paragraphs"] = fixed
    if found:
        act["notes"].append("Latin look-alike letters inside Cyrillic words read as Cyrillic (rs_education.lookalikes): "
                            + ", ".join(found) + ".")
    return articles


def build(act: dict, offline: bool, listing: bool = False) -> None:
    notes = list(act["notes"])
    act = dict(act, notes=notes)
    if act is not None and act["slug"] == FOREIGNERS["slug"]:
        articles = foreigners_articles(act, offline)
    else:
        articles = rulebook_articles(act, offline, listing)
    numbered = [a for a in articles if a["article"].startswith("čl.")]
    problems = check_sequence(numbered)
    if problems:
        raise SystemExit(f"{act['slug']}: irregular article sequence: {problems}")
    log = apply_amendments(act, articles, offline)
    notes.append("Amendments applied by scripts/corpus/rs_education_witnesses.py (amend.py, edits in scripts/corpus/"
                 f"amendments/rs-{act['slug']}.json; every inserted text was found in the amending act): "
                 + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": "rs",
        "rank": act["rank"],
        "gazette": act["gazette"],
        "published": {k: v for k, v in act["published"].items() if v is not None},
        "source_urls": [act["base"]["url"]] + [a["url"] for a in act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": notes,
        **({"norms_partial": act["norms_partial"]} if act.get("norms_partial") else {}),
    }
    base = folder(act)
    base.mkdir(parents=True, exist_ok=True)
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles, {len(articles)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--only", choices=list(ACTS), help="build one act")
    parser.add_argument("--list", action="store_true", help="print the rulebook's cut-out lines")
    args = parser.parse_args()
    for slug, act in ACTS.items():
        if not args.only or args.only == slug:
            build(act, args.offline, args.list)
    return 0


if __name__ == "__main__":
    sys.exit(main())
