#!/usr/bin/env python3
"""Ingests the FBiH rulebooks on professional exams in architecture, civil, electrical and mechanical engineering
and transport (MH-636): the repealed one of 2006 and the one in force since 2018.

  python3 scripts/corpus/fbih_professional_exams.py [--offline]

Both are the Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i
saobraćaja of the Federal Minister of Physical Planning, under the FBiH Zakon o prostornom planiranju i korištenju
zemljišta na nivou Federacije Bosne i Hercegovine čl. 30 st. 2:

  - 9/06, amended by 6/08, 4/10, 42/11, 65/11 and 14/17, repealed by 41/18 čl. 30 from 31. 5. 2018
    (corpus/fbih/<slug>-9-06; USK Zakon o prostornom uređenju i građenju čl. 96 cites it as '9/06 i 6/08');
  - 41/18, amended by 77/19, 1/22 and 76/22 (corpus/fbih/<slug>).

Sources (the Federal Ministry of Physical Planning, fmpu.gov.ba, which adopted both; Službene novine FBiH texts and
issue PDFs need a subscription on sluzbenilist.ba):
  - 9/06: the Ministry's own copy, a Word-made PDF headed 'Službene novine Federacije BiH, broj 9/06 četvrtak,
    02.03.2006.' (download/stucniispiti/pravilnik_o_strucnim_ispitima.pdf, Wayback capture of 23. 12. 2016), not the
    gazette page; its fonts map č, Č, ž, Ž, đ to 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' (translated here), and the article headings at
    the top of a page would be dropped as running headers unless protected (they are);
  - 6/08: the Ministry's copy, retyped (download/stucniispiti/izmjene_pravilnika_strucni.pdf);
  - 4/10, 42/11, 65/11, 14/17: gazette pages (download/pravilnici/Pravilnik_o_polaganju_strucnih_ispita_izmjene_*.pdf;
    4/10, 42/11, 65/11 in the Latin YU font, read with yu_font.decode);
  - 41/18, 77/19, 1/22: gazette pages in one PDF (wp-content/uploads/2022/04/Pravilnik-o-polaganju-strucnih-ispita.pdf,
    live), the Bosnian edition of 41/18 read here; 76/22: gazette page (wp-content/uploads/2022/10/…76-22.pdf, live).
The amending acts' edits are data in scripts/corpus/amendments/ (amend.py), one file per rulebook; the raw files of
the amending acts are kept in raw/ for the reader.

Article 27 of 9/06 and article 26 of 41/18 (the exam programme) are divided into numbered sub-sections ('1. Osnovna
koncepcija', '2. Pismeni rad-projektni zadatak', '3.' (41/18) or '5.' (9/06, which prints no 3. and 4.) 'Usmeni dio
ispita', the last with 'A. Posebni dio ispita' and 'B. Opći dio ispita'), and the paragraphs of each sub-section are
numbered anew in 41/18; the amending acts cite them as 'odjeljak 2 … stav 2'. Each sub-section is one entry of
'paragraphs', its title the first line and each of its paragraphs (and list items) a further line: 'čl. 26 st. 3' is
'2. Pismeni rad-projektni zadatak' (st. 1 is the introductory sentence), and a paragraph '(2)' inside it is its line
'(2) …'.

--offline re-splits the originals already in raw/.
"""
import argparse
import datetime as dt
import json
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402

ROOT = HERE.parent.parent
TITLE = ("Pravilnik o polaganju stručnih ispita iz oblasti arhitekture, građevinarstva, elektrotehnike, mašinstva i "
         "saobraćaja")
SLUG = "pravilnik-o-polaganju-strucnih-ispita-iz-oblasti-arhitekture-gradjevinarstva-elektrotehnike-masinstva-i-saobracaja"
WB = "https://web.archive.org/web/{}id_/{}"
FMPU = "https://fmpu.gov.ba/wp-content/uploads/"
OLD_DL = "http://fmpu.gov.ba:80/download/pravilnici/Pravilnik_o_polaganju_strucnih_ispita_izmjene_{}.pdf"

# (raw name, URL actually fetched, official URL it is a capture of or None)
OLD_SOURCES = [
    ("9-06.pdf", WB.format("20161223150642", "http://www.fmpu.gov.ba/download/stucniispiti/pravilnik_o_strucnim_ispitima.pdf")),
    ("6-08.pdf", WB.format("20161223150824", "http://www.fmpu.gov.ba/download/stucniispiti/izmjene_pravilnika_strucni.pdf")),
    ("4-10.pdf", WB.format("20170519095541", OLD_DL.format("4-10"))),
    ("42-11.pdf", WB.format("20170519095546", OLD_DL.format("42-11"))),
    ("65-11.pdf", WB.format("20170519095551", OLD_DL.format("65-11"))),
    ("14-17.pdf", WB.format("20170519095536", OLD_DL.format("14-17"))),
]
NEW_SOURCES = [
    ("41-18-77-19-1-22.pdf", FMPU + "2022/04/Pravilnik-o-polaganju-strucnih-ispita.pdf"),
    ("76-22.pdf", FMPU + "2022/10/Pravilnika-o-polaganju-stru%C4%8Dnih-ispita-76-22.pdf"),
]
# The Ministry's own consolidated text of 41/18 (to 76/22, without 1/22), read to cross-check the consolidation only.
CONSOLIDATED_PT = FMPU + "precisceni/Pravilnik_o_strucnim_ispitima-PT.docx"

TRANSLATE_9_06 = str.maketrans("ĉĈţŢĊ", "čČžŽđ")

PROGRAMME = {
    # act: (article, titles of the sub-sections in order, as printed)
    "9-06": ("čl. 27", ["1. Osnovna koncepcija", "2. Pismeni rad-projektni zadatak", "5. Usmeni dio ispita"]),
    "41-18": ("čl. 26", ["1. Osnovna koncepcija", "2. Pismeni rad-projektni zadatak", "3. Usmeni dio ispita"]),
}
# Compounds whose hyphen pdf_text.py drops at a line end (41/18; the Ministry's consolidated text and the article's
# other occurrences write them with it): (article, wrong, right)
HYPHENS_41_18 = [("čl. 26", "arhitektonskoinžinjerski", "arhitektonsko-inžinjerski"),
                 ("čl. 26", "pismenog radaprojektnog zadatka", "pismenog rada-projektnog zadatka"),
                 ("čl. 17", "pismenog radaprojektnog zadatka", "pismenog rada-projektnog zadatka"),
                 ("čl. 17", "pismeni radprojektni zadatak", "pismeni rad-projektni zadatak")]
# Line breaks the splitter keeps inside a paragraph after 'u daljem tekstu:' / 'u daljem' (joined with a space).
LINE_BREAKS_41_18 = [("čl. 6", "(u daljem tekstu:\nMinistarstvo)"), ("čl. 7", "(u daljem\ntekstu: federalni ministar)")]


def fetch(sources, raw_dir: Path, offline: bool) -> dict[str, bytes]:
    out = {}
    for name, url in sources:
        path = raw_dir / name
        if offline:
            out[name] = path.read_bytes()
        else:
            raw, _, _ = fetch_act.download(url)
            if not raw.startswith(b"%PDF"):
                raise SystemExit(f"{url}: not a PDF")
            raw_dir.mkdir(parents=True, exist_ok=True)
            path.write_bytes(raw)
            out[name] = raw
    return out


def lines_9_06(raw: bytes) -> list[str]:
    pages = pdf_text.page_lines(raw)
    for _, _, lines in pages:
        for line in lines:
            line.text = line.text.translate(TRANSLATE_9_06)
    return pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages, fetch_act.ARTICLE)),
                               fetch_act.ARTICLE)


def programme(article: dict, titles: list[str]) -> None:
    """Joins the programme's sub-sections into one entry each (module docstring)."""
    paras = article["paragraphs"]
    out = [paras[0]]
    for p in paras[1:]:
        title = next((t for t in titles if p == t or p.startswith(t + " ")), None)
        if title is not None:
            out.append(title if p == title else title + "\n" + p[len(title) + 1:])
        else:
            if len(out) == 1:
                raise SystemExit(f"{article['article']}: text before the first sub-section: {p[:60]!r}")
            out[-1] += "\n" + p
    found = [o.split("\n", 1)[0] for o in out[1:]]
    if found != titles:
        raise SystemExit(f"{article['article']}: sub-sections {found}")
    article["paragraphs"] = out


def split_lines(article: dict, index: int, joined: str, parts: list[str]) -> None:
    """A line the PDF reader joined ('Arhitektura Odsjeci:') written as the lines printed."""
    text = article["paragraphs"][index]
    if text.count(joined) != 1:
        raise SystemExit(f"{article['article']}: expected {joined!r} once")
    article["paragraphs"][index] = text.replace(joined, "\n".join(parts))


def old_articles(raw: bytes) -> list[dict]:
    lines = lines_9_06(raw)
    start, end = lines.index("I OPĆE ODREDBE"), lines.index("FEDERALNI MINISTAR")
    articles = fetch_act.split_articles(lines[start:end], line_paragraphs=True)
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, 31)]:
        raise SystemExit("9/06: expected articles 1-30")
    art = articles[26]
    programme(art, PROGRAMME["9-06"][1])
    for field in ("Arhitektura", "Građevinarstvo", "Elektrotehnika", "Mašinstvo", "Saobraćaj"):
        kind = "Smjerovi:" if field == "Građevinarstvo" else "Odsjeci:"
        split_lines(art, 2, f"\n{field} {kind}\n", ["", field, kind, ""])
    return articles


NOTES_OLD = [
    "Repealed: by the Pravilnik of the same title, Službene novine FBiH 41/18 (corpus/fbih/" + SLUG + ", its čl. 30: "
    "'Danom stupanja na snagu ovog pravilnika prestaje da važi Pravilnik … (\"Službene novine Federacije BIH\", broj "
    "9/06, 6/08, 4/10, 42/11, 65/11 i 14/17)'), which entered into force the day after its publication on 30. 5. 2018 "
    "(41/18 čl. 31), so on 31. 5. 2018. 41/18 has no rule keeping this rulebook for exams already applied for. Ingested "
    "because the USK Zakon o prostornom uređenju i građenju čl. 96 (8/25 prečišćeni tekst) requires the professional exam "
    "'u skladu sa Pravilnikom o polaganju stručnih ispita … (\"Službene novine Federacije BiH\", broj: 9/06 i 6/08)', "
    "for BIH-0550 (MH-636).",
    "Original text: Službene novine FBiH 9/06 (četvrtak, 2. 3. 2006), adopted by the Federal Minister of Physical "
    "Planning and Environment (federalni ministar prostornog uređenja i okoliša) under čl. 30 st. 2 of the Zakon o "
    "prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i Hercegovine (2/06); signed 21. 2. 2006 "
    "(Broj: 05/1-02-3-119/06); in force the day after publication (čl. 30). It repealed the Pravilnik o stručnim "
    "ispitima iz oblasti urbanizma, arhitekture, građevinarstva, mašinstva i elektrotehnike (Službeni list SRBiH "
    "19/90; čl. 29).",
    "Text: the Federal Ministry of Physical Planning (fmpu.gov.ba), which adopted the rulebook, posted it as "
    "download/stucniispiti/pravilnik_o_strucnim_ispitima.pdf, read from the Wayback Machine capture of 23. 12. 2016: a "
    "PDF made from Word, headed on every page 'Službene novine Federacije BiH, broj 9/06 četvrtak, 02.03.2006.' and "
    "'strana N od 10' (dropped), not the gazette page; Službene novine FBiH act texts and issue PDFs need a "
    "subscription and were not read. The PDF's fonts draw č, Č, ž, Ž, đ on the code points 'ĉ', 'Ĉ', 'ţ', 'Ţ', 'Ċ' "
    "(translated); the headings 'Član 7.', 'Član 25.' and 'Član 29.' are the first line of a page and are kept (not "
    "running headers). The forms printed after the signature (UVJERENJE O POLOŽENOM STRUČNOM ISPITU, ZAPISNIK, "
    "REGISTAR IZDATIH UVJERENJA, the annexes čl. 17, 25 and 26 refer to as 'u prilogu ovog pravilnika') are blanks to "
    "fill in and are not part of articles.jsonl. The Wayback copy's SHA-256 is in raw/ only.",
    "Amendments, applied by scripts/corpus/amend.py from scripts/corpus/amendments/fbih-" + SLUG + "-9-06.json, each "
    "read in full: 6/08 (6. 2. 2008; the Ministry's retyped copy download/stucniispiti/izmjene_pravilnika_strucni.pdf, "
    "headed 'Službene novine Federacije Bosne i Hercegovine broj: 6/08 od 06.02.2008.'): čl. 1 deletes 'i okoliša' in "
    "the preamble (not in articles.jsonl), čl. 6 st. 1 and čl. 7 st. 1; čl. 2 'pet godina' → 'dvije godine' in čl. 2. "
    "4/10 (27. 1. 2010, gazette page, Latin YU font; adopted by the Prime Minister 'po ovlaštenju Vlade'): adds '5. "
    "geotehnika' under 'Građevinarstvo' in odjeljak 2 st. 2 of čl. 27. 42/11 (13. 7. 2011, gazette page): adds čl. 23 "
    "st. 2 (request to postpone the exam) and čl. 28 st. 2 (a second field: only the special part). 65/11 (5. 10. "
    "2011, gazette page): čl. 10 st. 2 'četiri' → 'tri' and a new st. 3 (the chairman's substitute), its text as the "
    "amendment quotes it, without a closing full stop. 14/17 (24. 2. 2017, gazette page, three editions; the Bosnian "
    "one read): čl. 2 'dvije godine' → 'jednom godinom'; '4. Arhitektura - opći smjer' under 'Arhitektura' in odjeljak "
    "2 st. 2 of čl. 27. The pages of 4/10, 42/11, 65/11 and 14/17 are the Ministry's files "
    "download/pravilnici/Pravilnik_o_polaganju_strucnih_ispita_izmjene_<NN-YY>.pdf (Wayback captures of 19. 5. 2017). "
    "The act lists of Službene novine FBiH 2006–2026 (gazette_toc.py --match 'POLAGANJU STRUCNIH ISPITA', MH-636; "
    "issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004-005 unchecked) list 9/06, 6/08, 4/10, 65/11, 14/17 and "
    "41/18 but not 42/11, whose gazette page (Broj 42, 13. 7. 2011, item 969, Federalno ministarstvo prostornog "
    "uređenja) was read; 41/18 čl. 30 lists all six. No official consolidated text.",
    "42/11 inserts čl. 23 st. 2 without renumbering: the old st. 4 'u roku određenom u stavu 3. ovog člana' (now st. 5) "
    "still points to st. 3, which after the insertion is 'Komisija odlučuje o odlaganju ispita.' (the deadline is in "
    "the new st. 4). Kept as the amendments leave it.",
    "čl. 27 (the exam programme) is printed in sub-sections '1. Osnovna koncepcija', '2. Pismeni rad-projektni zadatak' "
    "and '5. Usmeni dio ispita' (no 3. and 4. are printed), the last with 'A. Posebni dio ispita' and 'B. Opći dio "
    "ispita'. Each sub-section is one entry of 'paragraphs', its title the first line and its paragraphs and list "
    "lines the further lines (scripts/corpus/fbih_professional_exams.py): 'čl. 27 st. 3' is sub-section 2, whose "
    "second line-paragraph 'Kandidat dobija zadatak …' is what 4/10 and 14/17 call 'odjeljak 2 … stav 2'. The field "
    "titles ('Arhitektura', 'Odsjeci:', …) are on lines of their own as printed. The other articles number no "
    "paragraph and cite them by position ('stava 1. ovog člana'); each printed paragraph is one entry. "
    "Printed as in the source: 'u dačljem tekstu' (čl. 1), 'ocjenuje' (čl. 19), 'dugogodnjišnjim' (čl. 11), 'vodi se "
    "Ministarstvu' (čl. 26), 'Zakon o prostornom prostornom planiranju' (čl. 27), 'zahjev' (42/11 in čl. 28).",
]


def new_articles(raw: bytes) -> list[dict]:
    lines = pdf_text.pdf_lines(raw, protect=fetch_act.ARTICLE)
    i = next(k for k, line in enumerate(lines) if line.startswith("Na osnovu člana 30. stav 2.")
             and lines[k + 1] == "PRAVILNIK" and lines[k + 2].startswith("O POLAGANJU"))
    start = lines.index("I. OPĆE ODREDBE", i)
    end = next(k for k in range(start, len(lines)) if lines[k].startswith("Broj 05-02-2-412/18-9"))
    articles = fetch_act.split_articles(lines[start:end])
    if [a["article"] for a in articles] != [f"čl. {n}" for n in range(1, 32)]:
        raise SystemExit("41/18: expected articles 1-31")
    by_id = {a["article"]: a for a in articles}
    art = by_id["čl. 26"]
    # The splitter reads the sub-section titles and the paragraphs numbered anew as paragraphs of the article; rebuild
    # from its text in order.
    flat = []
    for p in art["paragraphs"]:
        flat.extend(p.split("\n"))
    art["paragraphs"] = [flat[0]] + flat[1:]
    programme(art, PROGRAMME["41-18"][1])
    # list items the splitter joined in the field list (one line per lettered field, as printed)
    for name, wrong, right in HYPHENS_41_18:
        target = by_id[name]
        hits = [n for n, p in enumerate(target["paragraphs"]) if wrong in p]
        if len(hits) != 1 or target["paragraphs"][hits[0]].count(wrong) != 1:
            raise SystemExit(f"{name}: expected {wrong!r} once")
        target["paragraphs"][hits[0]] = target["paragraphs"][hits[0]].replace(wrong, right)
    for name, text in LINE_BREAKS_41_18:
        first = by_id[name]["paragraphs"][0]
        if first.count(text) != 1:
            raise SystemExit(f"{name}: expected {text!r} once")
        by_id[name]["paragraphs"][0] = first.replace(text, text.replace("\n", " "))
    for field in ("2. saobraćajni,\n3. hidrotehnički", "4. poštanski i\n5. telekomunikacioni."):
        text = art["paragraphs"][2]
        if text.count(field) != 1:
            raise SystemExit(f"čl. 26: expected {field!r} once")
        art["paragraphs"][2] = text.replace(field, field.replace("\n", " "))
    return articles


NOTES_NEW = [
    "Original text: Službene novine FBiH 41/18 (srijeda, 30. 5. 2018, pp. 112 ff.; item 789; the Croatian, Serbian and "
    "Bosnian editions follow one another, the Bosnian one read), adopted by the Federal Minister of Physical Planning "
    "under čl. 30 st. 2 of the Zakon o prostornom planiranju i korištenju zemljišta na nivou Federacije Bosne i "
    "Hercegovine (2/06, 72/07, 32/08, 4/10, 13/10, 45/10); signed 23. 5. 2018 (Broj 05-02-2-412/18-9); in force the day "
    "after publication (čl. 31), so on 31. 5. 2018. It repealed the rulebook of the same title 9/06, 6/08, 4/10, "
    "42/11, 65/11, 14/17 (čl. 30; corpus/fbih/" + SLUG + "-9-06).",
    "Text: the Federal Ministry of Physical Planning (fmpu.gov.ba, 'Legislativa → Pravilnici' and 'Stručni ispiti'), "
    "which adopted the rulebook, posts the gazette pages of 41/18, 77/19 and 1/22 in one PDF "
    "(wp-content/uploads/2022/04/Pravilnik-o-polaganju-strucnih-ispita.pdf, read 2026-12-19) and of 76/22 in another "
    "(…/2022/10/Pravilnika-o-polaganju-stručnih-ispita-76-22.pdf). The pages have a text layer (pdf_text.py). "
    "Corrected: 'arhitektonskoinžinjerski' → 'arhitektonsko-inžinjerski' (čl. 26), 'pismenog radaprojektnog zadatka' → "
    "'pismenog rada-projektnog zadatka' (čl. 17 st. 1, čl. 26) and 'pismeni radprojektni zadatak' → 'pismeni "
    "rad-projektni zadatak' (čl. 17 st. 4): compounds hyphenated at a line end, whose hyphen pdf_text.py drops; the act "
    "writes 'rada-projektnog' elsewhere, and the Ministry's consolidated text has the hyphens. Line breaks the "
    "splitter kept inside čl. 6 st. 1 and čl. 7 st. 1 ('u daljem tekstu:' / 'Ministarstvo') are spaces. In the "
    "field list of čl. 26 the lines '2. saobraćajni,' / '3. hidrotehnički' and '4. poštanski i' / '5. "
    "telekomunikacioni.', broken across a column, are joined into their field's line as the other fields are printed.",
    "Amendments, applied by scripts/corpus/amend.py from scripts/corpus/amendments/fbih-" + SLUG + ".json, each read "
    "in full: 77/19 (18. 10. 2019, Broj 05-02-2-412/19-18, signed 8. 10. 2019): in čl. 2, after 'planiranje' 'u šestom "
    "redu', the words 'magistri/diplomirani inžinjeri geotehnike' (with no comma before them, as the amendment says), "
    "and a new st. 2 ('Izuzetno, stručni ispit mogu polagati i lica …'); 1/22 (5. 1. 2022, Broj 05-02-2-412/18-25, "
    "signed 29. 12. 2021): in čl. 2 st. (1) after 'geotehnike' a comma and 'hortikulture i pejzažne arhitekture'; in "
    "čl. 26 odjeljak 2 st. (2), after 'f) regionalno i prostorno planiranje' (printed 'f) Regionalno i prostorno "
    "planiranje.'), the new 'g) hortilkultura i pejzažna arhitektura.' (spelled so in all three editions); 76/22 (23. "
    "9. 2022, Broj 05-02-2-412/18-32, signed 15. 9. 2022): čl. 29 st. 3 replaced. Each in force the day after "
    "publication. The inserted paragraphs carry no number, as the amendments print them ('Iza stava 1. dodaje se novi "
    "stav 2. koji glasi: \"Izuzetno, …\"'). The act lists of Službene novine FBiH 2006–2026 (gazette_toc.py --match "
    "'POLAGANJU STRUCNIH ISPITA', MH-636; issues 2012/072, 2018/090, 2019/059, 2019/061, 2022/004-005 unchecked) list "
    "41/18, 77/19, 1/22 and 76/22 and nothing later. No official consolidated text; the Ministry posts its own "
    "('Pravilnik_o_strucnim_ispitima-PT.docx', " + CONSOLIDATED_PT + ", read 2026-12-19), which has 77/19, 76/22 "
    "and the 1/22 words in čl. 2 but not the 1/22 item g) of čl. 26; compared word by word with this text (MH-636) it "
    "differs only in that item, in the division titles (kept in 'part'), spacing, quotation marks and 'željezniĉki' "
    "(its font).",
    "čl. 26 (the exam programme) is printed in sub-sections '1. Osnovna koncepcija', '2. Pismeni rad-projektni zadatak' "
    "and '3. Usmeni dio ispita' (with 'A. Posebni dio ispita' and 'B. Opći dio ispita'), whose paragraphs are numbered "
    "anew from '(1)' in each. Each sub-section is one entry of 'paragraphs', its title the first line and its "
    "paragraphs and list items the further lines (scripts/corpus/fbih_professional_exams.py): 'čl. 26 st. 3' is "
    "sub-section 2, and its line '(2) Kandidat dobija zadatak …' is what 1/22 calls 'odjeljak 2 … stav (2)'.",
]


def write(folder: Path, articles: list[dict], meta: dict, offline: bool) -> None:
    old = json.loads((folder / "meta.json").read_text(encoding="utf8")) if (folder / "meta.json").exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta["fetched_at"] = old.get("fetched_at") if offline and old.get("fetched_at") else now
    meta["articles"] = len(articles)
    for key in ("validity",):
        if key in old:
            meta[key] = old[key]
    folder.mkdir(parents=True, exist_ok=True)
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {len(articles)} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()

    folder = ROOT / "corpus" / "fbih" / (SLUG + "-9-06")
    raws = fetch(OLD_SOURCES, folder / "raw", args.offline)
    articles = old_articles(raws["9-06.pdf"])
    amend.apply(articles, json.loads((HERE / "amendments" / f"fbih-{SLUG}-9-06.json").read_text(encoding="utf8")))
    write(folder, articles, {
        "title": TITLE,
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 9/06, 6/08, 4/10, 42/11, 65/11, 14/17",
        "published": {"issue": "9/06", "date": "2006-03-02",
                      "source": "act list of Službene novine FBiH 9/06 on sluzbenilist.ba (gazette_toc.py, MH-636: "
                                "'9/06 [2.3.2006.]'); the Ministry's copy is headed 'broj 9/06 četvrtak, 02.03.2006.'"},
        "source_urls": [url for _, url in OLD_SOURCES],
        "consolidated": False,
        "notes": NOTES_OLD,
    }, args.offline)

    folder = ROOT / "corpus" / "fbih" / SLUG
    raws = fetch(NEW_SOURCES, folder / "raw", args.offline)
    articles = new_articles(raws["41-18-77-19-1-22.pdf"])
    amend.apply(articles, json.loads((HERE / "amendments" / f"fbih-{SLUG}.json").read_text(encoding="utf8")))
    write(folder, articles, {
        "title": TITLE,
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "gazette": "Službene novine Federacije BiH 41/18, 77/19, 1/22, 76/22",
        "published": {"issue": "41/18", "date": "2018-05-30",
                      "source": "act list of Službene novine FBiH 41/18 on sluzbenilist.ba (gazette_toc.py, MH-636: "
                                "'41/18 [30.5.2018.]'); the page header 'Srijeda, 30. 5. 2018.'"},
        "source_urls": [url for _, url in NEW_SOURCES],
        "consolidated": False,
        "notes": NOTES_NEW,
    }, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
