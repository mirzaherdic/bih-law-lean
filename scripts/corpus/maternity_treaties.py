#!/usr/bin/env python3
"""Ingests the treaties on maternity protection at work that bind BiH (MH-1970).

  python3 scripts/corpus/maternity_treaties.py [--offline]

  1. Evropska socijalna povelja (revidirana) with its Dodatak: Službeni glasnik BiH – Međunarodni ugovori 8/08, first (Bosnian)
     edition, pp. 185-198; the ratification decision lists the provisions BiH accepted.
  2. Konvencija MOR-a broj 183 o zaštiti materinstva: Međunarodni ugovori 8/09, Bosnian edition (the third), pp. 276-278. The same
     decision ratifies Recommendation 191, which is left out: a recommendation binds no state.
  3. Konvencija o ukidanju svih oblika diskriminacije žena (CEDAW), which binds BiH by succession and stands in Aneks I of its
     Constitution; the gazette printed no text that was found, so the Bosnian text is the one the UN Mission in Kosovo posts.

The issues' free PDFs have a text layer in the old YU font (its single letters only). FIXES lists what the reading of the glyphs
gives wrong (words set with wide letter gaps, footnotes run into the text) and must each be found exactly the given number of times.
Entries: "odluka" (the ratification decision), "preambula", the articles, and for the Charter "dio-I" (the rights without article
numbers), "dio-II" (its lead-in) and "Dodatak" (part of the Charter by its čl. N). Closing formulas are left out. --offline uses the originals in raw/.
Python 3 standard library and the vendored pypdf.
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
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import yu_font  # noqa: E402
from pdf_text import MARK_CLOSE as CLOSE, MARK_OPEN as OPEN, pypdf  # noqa: E402

ROOT = HERE.parents[1]
YU = str.maketrans({c: t for c, t in yu_font.SIMPLE.items() if c not in "wqx"})
ISSUE = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={}&NivoIzdavanja_FK=7&GodinaIzdanja={}"
HEAD = re.compile(r"^(Dio [IVX]+|DIO [IVX]+|Član (?:\d+\.?|[A-O]))$")
FURNITURE = re.compile(r"SLUŽBENI ?GLASNIK ?BiH|^(Str\./Str\.|Broj/Broj) ?\d+$")
TREATY = ("This is an international treaty: it stands under the legal order that ratified it, with rank 'law' (corpus/README.md, MH-244). ")

ESL = "evropska-socijalna-povelja-revidirana"
C183 = "konvencija-mor-broj-183-o-zastiti-materinstva"
CEDAW = "konvencija-o-ukidanju-svih-oblika-diskriminacije-zena"
FIXES = {
    ESL: [("stan dard", "standard", 3), ("pe riod", "period", 4), ("leg is la tive", "legislative", 1), ("min i mum", "minimum", 1),
          ("trans fer", "transfer", 1), ("podsta vo - vima", "podstavovima", 1), ("ge ne ral - nom", "generalnom", 1),
          ("in stru ment", "instrument", 1), ("konsultativni sta tus", "konsultativni status", 1), ("sta - tus", "status", 1),
          ("bračni sta tus", "bračni status", 1), ("pro tokolu", "protokolu", 1), ("stu pa", "stupa", 2), ("met ro pol i tan", "metropolitan", 2),
          ("or gan ", "organ ", 1), ("nadležni or gan,", "nadležni organ,", 1), ("mi grant", "migrant", 1), ("pol ja", "polja", 1), ("ter mini", "termini", 1), ("Ter mini", "Termini", 2),
          ("pe - riod", "period", 1), ("pitanjimazapošljavanja", "pitanjima zapošljavanja", 1), ("(pripravništva)i ", "(pripravništva) i ", 1),
          (f"eksperata{OPEN}1{CLOSE} će", "eksperata će", 1),
          (f"članova{OPEN}2{CLOSE} izabranih", "članova izabranih", 1), (f"skupštine{OPEN}3{CLOSE} ", "skupštine ", 1)],
    C183: [], CEDAW: [],
}
ACTS = {
    ESL: {
        "title": "Evropska socijalna povelja (revidirana)", "gazette": "Službeni glasnik BiH – Međunarodni ugovori 8/08",
        "url": ISSUE.format(8, 2008), "file": "issue.pdf", "pages": (185, 198), "articles": 46,
        "published": {"issue": "Međunarodni ugovori 8/08", "date": "2008-09-15",
                      "source": "the header of the issue's pages (sluzbenilist.ba PDF, MH-1970)"},
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 16 July 2008 (consent of the Parliamentary Assembly 206/08 of 17 June "
            "2008). Its čl. 3 names the provisions BiH accepted: čl. 1, 2, 4 st. 3, 5, 6, 7, 8, 9, 11, 12 st. 1-2, 13 st. 1-3, 14, 16, 17, 20, 21, "
            "22, 23, 28. The other articles of Dio II (3, 10, 15, 18, 19, 24-27, 29-31, and čl. 4 st. 1, 2, 4, 5, čl. 12 st. 3-4, čl. 13 st. 4) do "
            "not bind BiH as undertakings (čl. A st. 1 b and c). (MH-1970)",
            "In force for BiH since 1 December 2008: ratified on 7 October 2008 (Council of Europe, factsheet on BiH and the Charter), and čl. K "
            "st. 3 counts the first day of the month after one month. BiH has not accepted collective complaints (čl. D).",
            "Entry 'dio-I' is Dio I (31 rights, declared as aims: čl. A st. 1 a), 'dio-II' the sentence over the articles of Dio II. 'Dodatak' is the appendix, part of the Charter by čl. N; the "
            "exceptions to čl. 8 st. 2 stand there. Its Dio III says that the Charter holds obligations of international character, subject only "
            "to the supervision of Dio IV. Čl. 1-31 and A-O: a paragraph printed '2 …' is 'st. 2'.",
            "The gazette prints 'Dio IV' only over the quoted text inside čl. C; čl. C and D are Part IV (the Dodatak and the English original). "
            "Čl. C and D quote the control procedure of the 1961 Charter as amended (čl. 21-29) and the Collective Complaints Protocol (čl. "
            "1-12): these stay paragraphs of čl. C and D.",
            "Source: Bosnian edition (the first) in the free PDF of the whole issue, pp. 185-198. Three footnotes to the quoted čl. 25 are left "
            "out (the committee's name since 1998; twelve members, later fifteen; its election by the Committee of Ministers), and the closing "
            "formula. Slips of the print are kept ('Porodicai', 'eskperata', 'I riječi').",
            "Amendments and denunciation: none in the act lists of Međunarodni ugovori 2001-2026 (read 2026-12-25); issues not checked: 2002: 9; "
            "2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9."],
        "partial": "only čl. 8 (maternity) with its exceptions in the Dodatak, and čl. 20 a (equal treatment in dismissal) (MH-1970)"},
    C183: {
        "title": "Konvencija Međunarodne organizacije rada broj 183 o zaštiti materinstva, 2000.",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 8/09",
        "url": ISSUE.format(8, 2009), "file": "issue.pdf", "pages": (276, 279), "articles": 21,
        "published": {"issue": "Međunarodni ugovori 8/09", "date": "2009-09-03",
                      "source": "the header of the issue's pages (sluzbenilist.ba PDF, MH-1970)"},
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 12 August 2009 (consent of the Parliamentary Assembly 401/09 of "
            "13 July 2009). It also ratifies Recommendation 191, whose text is left out: a recommendation of the ILO binds no state. (MH-1970)",
            "In force for BiH since 18 January 2011, twelve months after the ratification was registered on 18 January 2010 (čl. 15 st. 3; dates: "
            "Dutch treaty database, treatydatabase.overheid.nl, treaty 010507). By the same source BiH declared (čl. 4 st. 2) a leave of one "
            "year, from 28 days before the birth, and 18 months for twins and later children.",
            "The convention revises Convention 103 (čl. 13), which bound BiH by succession.",
            "Source: Bosnian edition (the third) in the free PDF of the whole issue, pp. 276-278. Slips of the print are kept ('zašite "
            "materinstva', 'siguranosti'). The gazette calls maternity leave 'trudničko bolovanje' and benefits 'doprinosi'.",
            "Amendments and denunciation: none in the act lists of Međunarodni ugovori 2001-2026 (read 2026-12-25); issues not checked: 2002: 9; "
            "2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9."],
        "partial": "only the provisions on leave, dismissal, discrimination, nursing breaks and their scope: čl. 1, 2, 4-6, 8-10, 13 (MH-1970)"},
    CEDAW: {
        "title": "Konvencija o ukidanju svih oblika diskriminacije žena",
        "gazette": "no publication by BiH found (binds by succession; Ustav BiH, Aneks I tač. 9; see notes); text read: UN Mission in Kosovo, "
                   "Bosnian translation",
        "url": "https://unmik.unmissions.org/sites/default/files/regulations/05bosniak/BConEliminationDiscriminationWomen.pdf",
        "file": "unmik-cedaw-bs.pdf", "articles": 30,
        "notes": [
            TREATY + "BiH is bound by succession, notified on 1 September 1993, without a reservation (UN Treaty Collection, chapter IV-8), and Aneks I "
            "tač. 9 of its Constitution lists the convention among the agreements applied in BiH. Only the Optional Protocol has a ratification "
            "of BiH (Međunarodni ugovori 5/02). (MH-1970)",
            "Source: an unofficial Bosnian translation posted by the United Nations Interim Administration Mission in Kosovo (unmik.unmissions.org); "
            "no text printed by a gazette of BiH was found, and the texts of the UN and of the Ministry of Human Rights and Refugees could not be "
            "reached. The authentic texts are those of čl. 30: wording is not to be pressed. Slips are kept ('konvecija', 'eventulnim').",
            "The line on adoption and entry into force under the title and the closing formula are left out."],
        "partial": "only the provisions on maternity and work: čl. 4, 11, 12 st. 2, 23 (MH-1970)"},
}


def lines_of(pdf: bytes, act: dict, gap: float) -> list[list]:
    """The lines of each page, decoded, without the running headers; only the pages named."""
    if "pages" in act:
        reader, writer = pypdf.PdfReader(io.BytesIO(pdf)), pypdf.PdfWriter()
        for page in reader.pages[act["pages"][0] - 1:act["pages"][1]]:
            writer.add_page(page)
        cut = io.BytesIO()
        writer.write(cut)
        pdf = cut.getvalue()
    with contextlib.redirect_stderr(io.StringIO()):
        pages = [lines for _, _, lines in pdf_text.page_lines(pdf, gap)]
    for lines in pages if "pages" in act else []:
        for line in lines:
            line.text = line.text.translate(YU)
    return [[line for line in lines if not FURNITURE.search(line.text)] for lines in pages]


def between(items: list[str], start: str, end: str) -> list[str]:
    """The items from the one after `start` up to, not including, the next that begins with `end`."""
    i = items.index(start) + 1
    return items[i:next(j for j in range(i, len(items)) if items[j].startswith(end))]


def grouped(paragraphs: list[str]) -> list[str]:
    """Lettered and dashed points on lines of their own under the paragraph they belong to."""
    out: list[str] = []
    for p in paragraphs:
        if out and re.match(r"(\([a-z]\)|[a-z]|–) \S", p) and not re.match(r"i [a-z]", p):
            out[-1] += "\n" + p
        else:
            out.append(p)
    return out


def charter(pages: list[list]) -> list[dict]:
    text = []
    for p, centred in yu_font.paragraphs(pages, HEAD):
        # A line of a dashed point is hung so far in that it looks centred.
        if text and re.match(r"– ", text[-1]) and centred and not HEAD.match(p):
            text[-1] = pdf_text.join(text[-1], p)
        else:
            text.append(p)
    first = next(i for i, p in enumerate(text) if p.startswith("Na osnovu člana V. 3.") and "206/08" in p)
    end = next(i for i, p in enumerate(text) if p.startswith("Temeljem članka V. 3."))
    text = text[first:end]
    note = next(i for i, p in enumerate(text) if " 1 Od 1998, " in p)
    text[note] = re.sub(r" 1 Od 1998, .*? od strane Ministarskog komiteta\. ", " ", text[note])
    open_, treaty = text.index("Član 1."), text.index("Preambula")
    close = next(i for i, p in enumerate(text) if p == "Član 3." and text[i + 1].startswith("Saglasno Dijelu III"))
    accept, last, number = text[close + 1:], text.index("Član 4."), next(i for i, p in enumerate(text) if p.startswith("Broj 01-"))
    decision = {"article": "odluka", "heading": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-011-1697-22/08, 16. jula 2008. godine)",
                "paragraphs": [text[0], " ".join(text[1:open_]), "Član 1.\n" + text[open_ + 1], "Član 2.\n" + text[open_ + 3],
                               "Član 3.\n" + "\n".join(accept[:last - close - 1]), "Član 4.\n" + " ".join(text[last + 1:number])]}
    body = text[treaty + 1:close]
    annex = next(i for i, p in enumerate(body) if p.startswith("DODATAK NA EVROPSKU"))
    out = [decision, {"article": "preambula", "paragraphs": []}]
    expected = [str(n) for n in range(1, 32)] + list("ABCDEFGHIJKLMNO")
    part = None
    for p in body[:annex]:
        letter = (m := re.fullmatch(r"Član (\d+|[A-O])", p)) and m[1]
        if re.fullmatch(r"Dio [IVX]+", p) and not (p == "Dio IV" and expected[0] == "D"):
            part = p
            if p in ("Dio I", "Dio II"):
                out.append({"article": p.replace("Dio ", "dio-"), "part": part, "paragraphs": []})
        elif expected and letter == expected[0]:
            expected.pop(0)
            out.append({"article": f"čl. {letter}", "part": "Dio IV" if letter in "CD" else part, "paragraphs": []})
        elif p.startswith("Svjedočeći o tome"):
            break
        else:
            out[-1]["paragraphs"].append(p)
    for e in out[4:]:
        title = 1   # the lines before the text; a title has no closing mark
        while not re.search(r"[.:;,]$", e["paragraphs"][title]) and not re.match(r"\d+ ", e["paragraphs"][title]):
            title += 1
        e["heading"] = " ".join(e["paragraphs"][:title])
        e["paragraphs"] = grouped(e["paragraphs"][title:])
    out[2]["paragraphs"] = grouped(out[2]["paragraphs"])
    rest = body[annex:]
    out.append({"article": "Dodatak", "heading": " ".join(rest[:2]), "paragraphs": grouped(rest[2:])})
    return [{k: e[k] for k in ("article", "part", "heading", "paragraphs") if k in e} for e in out]


def numbered(lines: list[str], sections: tuple[str, ...] = ()) -> list[dict]:
    """Articles of a text whose paragraphs read "1. …" and whose points read "(a) …"; `sections`: titles over groups of articles."""
    out: list[dict] = []
    part = None
    for line in lines:
        if m := re.fullmatch(r"Član (\d+)\.", line):
            out.append({"article": f"čl. {m[1]}"} | ({"part": part} if part else {}) | {"paragraphs": []})
            count = 1
        elif line in sections or HEAD.match(line):
            part = line
        elif not out:
            raise SystemExit(f"text before the first article: {line!r}")
        elif line.startswith(f"{count}. "):
            out[-1]["paragraphs"].append(line)
            count += 1
        elif re.match(r"\([a-z]\) ", line):
            out[-1]["paragraphs"][-1] += "\n" + line
        elif out[-1]["paragraphs"]:
            out[-1]["paragraphs"][-1] = pdf_text.join(out[-1]["paragraphs"][-1], line)
        else:
            out[-1]["paragraphs"].append(line)
    return out


def preamble(lines: list[str], start: str) -> dict:
    out: list[str] = []
    for line in lines:
        if out and not re.match(start, line):
            out[-1] = pdf_text.join(out[-1], line)
        else:
            out.append(line)
    return {"article": "preambula", "paragraphs": out}


SECTIONS = ("OBIM", "ZDRAVSTVENA ZAŠTITA", "TRUDNIČKO BOLOVANJE", "ODSUSTVO U SLUČAJU BOLESTI ILI KOMPLIKACIJA", "DOPRINOSI",
            "ZAŠTITA I NEDISKRIMINACIJA U ZAPOŠLJAVANJU", "MAJKE-DOJILJE", "PERIODIČNA REVIZIJA", "SPROVEDBA", "ZAVRŠNE ODREDBE")


def convention183(pages: list[list]) -> list[dict]:
    text = [line.text for lines in pages for line in lines]
    first = next(i for i, p in enumerate(text) if p.startswith("Na osnovu člana V 3.") and "401/09" in " ".join(text[i:i + 3]))
    text = text[first:]
    one, glase = text.index("Član 1."), text.index("Tekstovi Konvencije i Preporuke u prijevodu glase:")
    rec = next(i for i, p in enumerate(text) if p.startswith("PREPORUKA O ZAŠTITI"))
    end = next(i for i in range(rec, len(text)) if text[i] == "Član 3.")
    number = next(i for i in range(end, len(text)) if text[i].startswith("Broj 01-"))
    two = text.index("Član 2.")
    title = text.index("ODLUKU")
    decision = {"article": "odluka", "heading": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-011-2157-25/09, 12. augusta 2009. godine)",
                "paragraphs": [" ".join(text[:title]), " ".join(text[title:one]), "Član 1.\n" + " ".join(text[one + 1:two]),
                               "Član 2.\n" + text[glase], "Član 3.\n" + " ".join(text[end + 1:number])]}
    body = text[next(i for i, p in enumerate(text) if p.startswith("Opšta konferencija")):rec]
    start = body.index("OBIM")
    return [decision, preamble(body[:start], r"sazvana u|napominjući|uzimajući|odlučivši|utvrdivši|usvaja,")] + numbered(body[start:], SECTIONS)


def cedaw(pages: list[list]) -> list[dict]:
    text = [line.text for lines in pages for line in lines if not re.fullmatch(r"\d+", line.text)]
    text = text[next(i for i, p in enumerate(text) if p.startswith("Države članice ove konvencije")):]
    text = text[:next(i for i, p in enumerate(text) if p.startswith("U potvrdu čega"))]
    start = text.index("DIO I")
    return [preamble(text[:start], r"Konstatirajući|Imajući|Zabrinute|Podsjećajući|Uvjerene|Naglašavajući|Potvrđujući|Odlučne|Svjesne|Riješene|Saglasile")] \
        + numbered(text[start:])


def build(slug: str, offline: bool) -> list[str]:
    act = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    raw = folder / "raw" / act["file"]
    if not offline:
        raw.write_bytes(fetch_act.download(act["url"])[0])
    pages = lines_of(raw.read_bytes(), act, 0.08 if slug != CEDAW else pdf_text.SPACE_GAP)
    entries = {ESL: charter, C183: convention183, CEDAW: cedaw}[slug](pages)
    text = "\n".join(json.dumps(e, ensure_ascii=False) for e in entries) + "\n"
    problems = []
    for old, new, times in FIXES[slug]:
        if text.count(old) != times:
            problems.append(f"{slug}: {old!r} found {text.count(old)} times, not {times}")
        text = text.replace(old, new)
    entries = [json.loads(line) for line in text.splitlines()]
    count = sum(e["article"].startswith("čl. ") for e in entries)
    if count != act["articles"]:
        problems.append(f"{slug}: {count} articles, not {act['articles']}")
    meta_file = folder / "meta.json"
    old_meta = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": "law", "gazette": act["gazette"], "source_urls": [act["url"]],
            "fetched_at": old_meta.get("fetched_at", now) if offline else now, "consolidated": False, "articles": count}
    meta |= {"published": act["published"]} if "published" in act else {}
    meta |= {"notes": act["notes"], "norms_partial": act["partial"]}
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text(text, encoding="utf8")
    print(f"corpus/state/{slug}: {len(entries)} entries, {count} articles, {len(problems)} problems")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    problems = [p for slug in ACTS for p in build(slug, args.offline)]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
