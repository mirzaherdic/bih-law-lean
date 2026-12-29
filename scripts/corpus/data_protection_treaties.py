#!/usr/bin/env python3
"""Ingests the Council of Europe treaties on personal data that BiH ratified (MH-2853).

  python3 scripts/corpus/data_protection_treaties.py [--offline]

  1. Convention 108 (ETS 108) and the amendments of 15 June 1999 that let the European Communities accede: Službeni glasnik BiH –
     Međunarodni ugovori 7/04, item 52, Bosnian edition (the first). One ratification decision prints both; each is an act here, as
     both number their articles from 1. The decision (entry "odluka") stands with the Convention.
  2. Additional Protocol on supervisory authorities and transborder data flows (ETS 181): 7/04, item 51, first edition.
  3. Amending Protocol (CETS 223) with its Dodatak: Međunarodni ugovori 7/22, item 52, first edition.

The issues' PDFs are free. 7/04 has a text layer in the old Latin YU font (single letters only); in 7/22 some fonts give č, ž, đ as
'ĉ', 'ţ', 'Ċ'. A line end inside a word reads "osno - vnih" and is closed up. "split" puts a line break where the reader ran two
printed lines together, "join" takes one out inside a sentence, "fix" corrects gaps inside words; each must be found exactly the given
number of times (once, if none is given; the Serbian edition can print the same line). Closing formulas are left out. --offline uses the originals in raw/. Python 3 standard library and the vendored pypdf.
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
from maternity_treaties import ISSUE, TREATY, YU  # noqa: E402
from pdf_text import pypdf  # noqa: E402

ROOT = HERE.parents[1]
C108 = "konvencija-za-zastitu-lica-s-obzirom-na-automatsku-obradu-licnih-podataka"
A1999 = "izmjene-i-dopune-konvencije-o-zastiti-pojedinaca-s-obzirom-na-automatsku-obradu-licnih-podataka-1999"
P181 = "dodatni-protokol-uz-konvenciju-za-zastitu-pojedinaca-s-obzirom-na-automatsku-obradu-licnih-podataka"
P223 = "protokol-kojim-se-mijenja-i-dopunjuje-konvencija-za-zastitu-pojedinaca-u-vezi-sa-automatskom-obradom-licnih-podataka"
FONT_22 = str.maketrans({"ĉ": "č", "Ĉ": "Č", "ţ": "ž", "Ţ": "Ž", "Ċ": "đ"})
CHAPTER = re.compile(r"(GLAVA|POGLAVLJE) [IVX]+ - .+")
FIXES = json.loads((HERE / "data_protection_treaties_fixes.json").read_text(encoding="utf8"))
LISTS = ("Amendments and denunciation: the act lists of Međunarodni ugovori 2001-2026 (gazette_toc.py --gazette mu --match PODATAKA, 2026-12-29) "
         "name no other act on these treaties; issues not checked: 2002: 9; 2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9.")
AUTHENTIC = ("The authentic texts are the English and the French; the English one (Council of Europe Treaty Office) was read next to this translation. ")
STATUS_223 = ("CETS 223 is not in force: it needs all Parties to the Convention or, since 11 October 2023, 38 Parties (its čl. 37 st. 1, 2); 34 had ratified by "
              "the plenary of the Convention's Committee in June 2026 (T-PD(2026)50RAPAbr, rm.coe.int), and a web search of 2026-12-29 found no later one. ")
SOURCE_04 = "Source: Bosnian edition (the first) in the free PDF of the whole issue (text layer in the old Latin YU font, decoded). "
PUB_04 = {"issue": "Međunarodni ugovori 7/04", "date": "2004-09-19",
          "source": "the gazette's act list (sluzbenilist.ba, read with gazette_toc.py --gazette mu, MH-2853)"}
ACTS = {
    C108: {
        "title": "Konvencija za zaštitu lica s obzirom na automatsku obradu ličnih podataka", "issue": (7, 2004), "pages": (21, 31),
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 7/04", "published": PUB_04, "articles": 27,
        "notes": [
            TREATY + "Council of Europe Convention 108 (ETS 108), Strasbourg, 28 January 1981. Entry 'odluka' is the Presidency's ratification decision of 21 July "
            "2004 (consent of the Parliamentary Assembly PSBiH 62/04 of 29 June 2004, Međunarodni ugovori 3/04). It also ratifies the amendments of 15 June 1999, "
            f"kept as an act of their own (state/{A1999}) because they number their articles from 1. (MH-2853)",
            "In force for BiH: the Council of Europe's page on BiH gives the signature as 2 March 2004 and '01/07/2006' under 'ratified' (as a web search quotes "
            "it; the site refuses automated requests), which fits the first day of a month that čl. 22 st. 3 prescribes for entry into force; the day of deposit was "
            "not read. Declarations of BiH under čl. 3 st. 2 or čl. 13 st. 2 were not found.",
            STATUS_223 + "This text is therefore the one in force between all Parties; BiH's early application of CETS 223 is in the notes of that act.",
            "The 1999 amendments are not applied here: by čl. 21 st. 6 they need the acceptance of every Party, and no source shows that they entered into force.",
            SOURCE_04 + AUTHENTIC + "Kept as printed: čl. 2 and čl. 5 print their points without letters (a-d and a-e in the original); čl. 12 prints '1.' twice, "
            "so the paragraph printed second '1.' is paragraph 2 of the original and the one printed '2.' is paragraph 3, whose 'stava 2.' means the second; from "
            "čl. 12 the translation changes its terms ('Strana-potpisnica' / 'strana', 'subjekat podataka' / 'predmet podataka' / 'nosilac podataka', 'Glava' / "
            "'Poglavlje', 'upravljač dosjea' / 'kontrolor').",
            "Slips to know before resting on a word: čl. 6 'krivičnim dosjeima' is 'criminal convictions'; čl. 8 d 'prepiska' is 'communication'; čl. 9 st. 2 "
            "'Narušavanje' is 'derogation'; čl. 22 st. 3 'Vijeća "
            "ministara' is 'Council of Europe'; čl. 25 'Izuzimanje od primjene' is 'reservation'. The second sentence of čl. 6 stands on a line of its own but is no separate paragraph in the original. Left out: the table of contents and the closing formula.",
            LISTS]},
    A1999: {
        "title": "Izmjene i dopune Konvencije o zaštiti pojedinaca s obzirom na automatsku obradu ličnih podataka (ETS br. 108) koje dopuštaju Evropskim "
                 "zajednicama da pristupe", "issue": (7, 2004), "pages": (21, 31),
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 7/04", "published": PUB_04, "articles": 6,
        "notes": [
            TREATY + "Adopted by the Committee of Ministers in Strasbourg on 15 June 1999; printed under the same ratification decision as Convention 108 (the entry "
            f"'odluka' of state/{C108}). (MH-2853)",
            "Not treated as in force: they need the acceptance of every Party to the Convention (its čl. 21 st. 6), and no source shows that they entered into "
            "force. CETS 223 čl. 37 st. 5 says that they lose their purpose when it enters into force. They are not applied to the Convention's text.",
            SOURCE_04 + "Each article of the act is one entry, the text it inserts quoted on lines of its own. Left out: the list of acceptances of 18 September 2002 and "
            "the explanatory memorandum printed after čl. 6. Kept as printed: the closing quotation mark missing at the end of čl. 4.",
            LISTS]},
    P181: {
        "title": "Dodatni protokol uz Konvenciju za zaštitu pojedinaca s obzirom na automatsku obradu ličnih podataka, u vezi sa nadzornim organima i "
                 "prekograničnim protokom podataka", "issue": (7, 2004), "pages": (21, 31),
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 7/04", "published": PUB_04, "articles": 3,
        "notes": [
            TREATY + "ETS 181, Strasbourg, 8 November 2001. Entry 'odluka' is the Presidency's ratification decision of 21 July 2004 (consent of the Parliamentary "
            "Assembly PSBiH 61/04 of 29 June 2004, Međunarodni ugovori 3/04). Parties treat its čl. 1 and 2 as additional articles of Convention 108 (čl. 3 st. 1). "
            "(MH-2853)",
            "In force for BiH since 2006: eucrim's table of ratifications gives 1 June 2006, while the Council of Europe's page gives 1 July 2006 for the Convention; the "
            "Treaty Office's own list refuses automated requests, so the month was not settled.",
            STATUS_223 + "Only from its entry into force does CETS 223 end this Protocol (its čl. 37 st. 4).",
            SOURCE_04 + AUTHENTIC + "Kept as printed: 'potpisivanje' for 'approval' and 'potpisnica' for 'Party'; čl. 3 st. 3 a 'st. 2. i 3.' (the original "
            "refers to paragraph 2). Left out: the closing formula.",
            LISTS]},
    P223: {
        "title": "Protokol kojim se mijenja i dopunjuje Konvencija za zaštitu pojedinaca u vezi sa automatskom obradom ličnih podataka",
        "issue": (7, 2022), "pages": (19, 27), "gazette": "Službeni glasnik BiH – Međunarodni ugovori 7/22", "articles": 40,
        "published": {"issue": "Međunarodni ugovori 7/22", "date": "2022-09-20",
                      "source": "the gazette's act list (sluzbenilist.ba, read with gazette_toc.py --gazette mu, MH-2853)"},
        "notes": [
            TREATY + "CETS 223, Strasbourg, 10 October 2018 ('Convention 108+' is Convention 108 as it amends it); BiH signed on 2 July 2020. Entry 'odluka' is the "
            "Presidency's ratification decision of 24 August 2022 (consent of the Parliamentary Assembly 01,02-21-1-977/22 of 27 July 2022, Međunarodni ugovori "
            "5/22). (MH-2853)",
            STATUS_223 + "Do not treat it as binding law in general.",
            "Early application: the Council of Europe's notice 'Bosnia and Herzegovina joins Convention 108+' (as a web search quotes it; the site refuses automated "
            "requests) says that BiH transmitted its instrument on 7 July 2023 and is 'among the five State Parties already applying the provisions of the amending "
            "Protocol'. That fits a declaration of provisional application under čl. 37 st. 3, which binds only towards Parties that made the same declaration. "
            "The declaration itself was not found: check it before a finding rests on this Protocol.",
            "It is not applied to the text of Convention 108. Each article is an entry; the text it inserts stays quoted inside the paragraph that inserts it, on lines "
            "of its own, so 'st. N' of an article here is the Protocol's own paragraph, not the amended Convention's. 'Dodatak' holds the elements for the "
            "Rules of Procedure of the Convention Committee.",
            "Source: Bosnian edition (the first) in the free PDF of the whole issue; fonts that give č, ž, đ as 'ĉ', 'ţ', 'Ċ' are read as those letters. " + AUTHENTIC
            + "Kept as printed: closing quotation marks missing or misplaced (čl. 6, 8, 10, 19, 21, 25, 26, 28, 31, 33, 34) and ekavian forms ('zamenjuje', 'primenjuje'). "
            "Čl. 31 prints no '1.' and čl. 32 no '2.' before its second paragraph. Left out: the closing formula and the certification.",
            LISTS]},
}


def print_lines(raw: bytes, pages: tuple[int, int]) -> list[str]:
    """The paragraph lines of the pages named, decoded, words divided at a line end closed up."""
    reader, writer = pypdf.PdfReader(io.BytesIO(raw)), pypdf.PdfWriter()
    for page in reader.pages[pages[0] - 1:pages[1]]:
        writer.add_page(page)
    cut = io.BytesIO()
    writer.write(cut)
    with contextlib.redirect_stderr(io.StringIO()):
        lines = pdf_text.pdf_lines(cut.getvalue())
    table = YU if pages[0] == 21 else FONT_22
    text = "\n".join(re.sub(r"(?<=[a-zčćžšđ]) - (?=[a-zčćžšđ])", "", line.translate(table)) for line in lines)
    return re.sub(r"(?<=[\"”]) (?=Član \d+\.$)", "\n", text, flags=re.M).split("\n")


def repaired(lines: list[str], slug: str, problems: list[str]) -> list[str]:
    text = "\n".join(lines)
    breaks = [((s, 1) if isinstance(s, str) else s) for s in FIXES[slug].get("split", [])]
    joins = [((s, 1) if isinstance(s, str) else s) for s in FIXES[slug].get("join", [])]
    edits = [(s, s.replace("|", ""), s.replace("|", "\n").replace(" \n", "\n"), n) for s, n in breaks]
    edits += [(s, s.replace("|", "\n"), s.replace("|", " "), n) for s, n in joins]
    edits += [(old, old, new, times) for old, new, times in FIXES[slug].get("fix", [])]
    for name, old, new, times in edits:
        if text.count(old) != times:
            problems.append(f"{slug}: {name!r} found {text.count(old)} times, not {times}")
        text = text.replace(old, new)
    return text.split("\n")


def points(paragraph: str) -> str:
    """The points a., b., … of a paragraph on lines of their own, also where the reader ran them together."""
    at, letter = 0, "a"
    while m := re.compile(rf"(?:(?<=[:;,.]) | i |\n)(?={letter}\. \S)").search(paragraph, at):
        tail = " i" if m[0].startswith(" i") else ""
        paragraph = paragraph[:m.start()] + tail + "\n" + paragraph[m.end():]
        at, letter = m.start() + 2, chr(ord(letter) + 1)
    return paragraph


def articles(lines: list[str], slug: str, titled: bool, quoting: bool) -> list[dict]:
    """The articles. `titled`: the line under each number is its title. `quoting`: an amending text, whose quoted lines stay in the
    paragraph that inserts them ("outer" in the fixes: paragraphs that start while a quotation mark was left open)."""
    out: list[dict] = []
    part, outer = None, tuple(FIXES[slug].get("outer", []))
    for line in lines:
        number = len(out) + 1
        if CHAPTER.fullmatch(line) and not quoting:
            part = line
        elif m := re.fullmatch(rf"Član {number}\.(?: ?[-–] ?(.+))?", line):
            out.append({"article": f"čl. {number}"} | ({"part": part} if part else {}) | ({"heading": m[1]} if m[1] else {}) | {"paragraphs": []})
            count, opened, again = 1, False, False
        elif not out:
            raise SystemExit(f"{slug}: text before the first article: {line!r}")
        else:
            entry = out[-1]
            text = entry["paragraphs"]
            if titled and "heading" not in entry:
                entry["heading"] = line
                entry["paragraphs"] = entry.pop("paragraphs")
                continue
            open_break = line.startswith(outer) if outer else False
            starts = re.match(rf"{count}\.? ?(?=\D)", line) and (count > 1 or not text or again) and (not opened or open_break)
            if starts or not text or open_break:
                text.append(line)
                opened = False
                count += bool(starts)
                again = slug == C108 and entry["article"] == "čl. 12" and len(text) == 1   # the print numbers two paragraphs "1."
                count -= again
            else:
                text[-1] += "\n" + line
            if quoting:
                opened ^= len(re.findall(r"[\"“”„]", line)) % 2 == 1
    return [e | {"paragraphs": [p if quoting else points(p) for p in e["paragraphs"]]} for e in out]


def index(lines: list[str], start: str, frm: int = 0) -> int:
    return next(i for i in range(frm, len(lines)) if lines[i].startswith(start))


def decision(lines: list[str], glase: int, close: int, heading: str) -> dict:
    """The ratification decision around the treaty: its opening up to the line `glase`, its čl. 3 after `close`."""
    first = max(i for i in range(glase) if lines[i].startswith("Na osnovu člana"))
    order, one, two = lines.index("ODLUKU", first), lines.index("Član 1.", first), lines.index("Član 2.", first)
    three = lines.index("Član 3.", close)
    end = index(lines, "Broj 01-", three)
    assert lines[end] in heading.replace("broj", "Broj"), (lines[end], heading)
    return {"article": "odluka", "heading": heading, "paragraphs": [
        " ".join(lines[first:order]), " ".join(lines[order:one]), "Član 1.\n" + " ".join(lines[one + 1:two]), "Član 2.\n" + lines[glase],
        "Član 3.\n" + " ".join(lines[three + 1:end])]}


def read(slug: str, raw: bytes, problems: list[str]) -> list[dict]:
    lines = repaired(print_lines(raw, ACTS[slug]["pages"]), slug, problems)
    if slug == P181:
        glase = index(lines, "Tekst Protokola glasi")
        start, one = lines.index("Preambula", glase), lines.index("Član 1.", glase)
        close = index(lines, "Dolje potpisani", one)
        head = "Odluka o ratificiranju (Predsjedništvo BiH, broj 01-1236-11/04, 21. jula 2004. godine)"
        return [decision(lines, glase, close, head), {"article": "preambula", "paragraphs": lines[start + 1:one]}] \
            + articles(lines[one:close], slug, True, False)
    if slug == P223:
        glase = index(lines, "Tekst Protokola glasi:")
        start, one = lines.index("Preambula", glase), lines.index("Član 1.", glase)
        close, annex = index(lines, "U potvrdu toga", one), index(lines, "Dodatak Protokolu", one)
        end = lines.index("Član 3.", annex)
        head = "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-2640-22/22, 24. augusta 2022. godine)"
        return [decision(lines, glase, annex, head), {"article": "preambula", "paragraphs": lines[start + 1:one]}] \
            + articles(lines[one:close], slug, False, True) + [{"article": "Dodatak", "heading": lines[annex], "paragraphs": lines[annex + 1:end]}]
    glase = index(lines, "Tekst Konvencije glasi:")
    start = lines.index("PREAMBULA", lines.index("PREAMBULA", glase) + 1)
    body = index(lines, "GLAVA I - ", start)
    amend = lines.index("IZMJENE I DOPUNE KONVENCIJE", body)
    if slug == C108:
        head = "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-1236-29/04, 21. jula 2004. godine)"
        memo = index(lines, "10. Izmjena člana 23.", amend)
        return [decision(lines, glase, memo, head), {"article": "preambula", "paragraphs": lines[start + 1:body]}] \
            + articles(lines[body:amend], slug, True, False)
    one = lines.index("Član 1.", amend)
    return articles(lines[one:index(lines, "Popis obavijesti", one)], slug, False, True)


def build(slug: str, offline: bool, got: dict) -> list[str]:
    act = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    raw, url = folder / "raw" / "issue.pdf", ISSUE.format(*act["issue"])
    if not offline:
        if url not in got:
            got[url] = fetch_act.download(url)[0]
        raw.write_bytes(got[url])
    problems: list[str] = []
    entries = read(slug, raw.read_bytes(), problems)
    numbers = [e["article"] for e in entries if e["article"].startswith("čl. ")]
    if numbers != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        problems.append(f"{slug}: articles {numbers}, not 1 to {act['articles']}")
    problems += [f"{slug}: {e['article']} is empty" for e in entries if not all(e["paragraphs"]) or not e["paragraphs"]]
    meta_file = folder / "meta.json"
    old = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": "state", "rank": "law", "gazette": act["gazette"], "source_urls": [url],
            "fetched_at": old.get("fetched_at", now) if offline else now, "consolidated": False, "articles": len(numbers),
            "published": act["published"], "notes": act["notes"]}
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text("".join(json.dumps(e, ensure_ascii=False) + "\n" for e in entries), encoding="utf8")
    print(f"corpus/state/{slug}: {len(entries)} entries, {len(numbers)} articles, {len(problems)} problems")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    args = parser.parse_args()
    got: dict[str, bytes] = {}
    problems = [p for slug in ACTS for p in build(slug, args.offline, got)]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
