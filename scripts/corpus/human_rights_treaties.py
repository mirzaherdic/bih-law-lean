#!/usr/bin/env python3
"""Ingests the general human rights treaties that bind BiH, and the Kanton 10 public order law of 2007 (MH-2059).

  python3 scripts/corpus/human_rights_treaties.py [--offline]

  1. Konvencija za zaštitu ljudskih prava i osnovnih sloboda as amended by Protocols 11, 14 and 15, and Protocols 1, 4 and 7: the
     Bosnian translation of the European Court of Human Rights (Convention_BOS.pdf). Službeni glasnik BiH 6/99 has no free text.
  2. Protocol 12: Službeni glasnik BiH – Međunarodni ugovori 8/03, Bosnian edition, PDF pages 114-115; Protocol 16: 9/20, PDF pages
     51-52. Each with its ratification decision (entry "odluka").
  3. Međunarodni pakt o građanskim i političkim pravima: the Bosnian translation posted by the UN Mission in Kosovo.
  4. Zakon o javnom redu i miru of Kanton 10, Narodne novine 4/07, ended by 6/23, whose čl. 47 keeps it for earlier misdemeanours.

Protocols 6 and 13 are in corpus/ (death_penalty_protocols.py). Protocols 11, 14 and 15 only amend the Convention.
Entries: "odluka", "preambula", the articles. Closing formulas are left out. A paragraph the source prints without a number under a
numbered one stays part of it, on a line of its own. FIXES must each be found exactly the given number of times.
--offline uses the originals in raw/. Python 3 standard library and the vendored pypdf.
"""
import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
from maternity_treaties import ISSUE, TREATY, lines_of, preamble  # noqa: E402

ROOT = HERE.parents[1]
COURT = "https://www.echr.coe.int/documents/d/echr/Convention_BOS"
ARTICLE = re.compile(r"(?:Član|Članak|[ČĆ]LAN) (\d+)\.")
ITEM = re.compile(r"(\([a-z]+\)|[a-z]\)|[a-z]\.) \S")
OPEN_END = re.compile(r"[^.;:,)”\"]$|\b(st|čl|br)\.$")
RUNNING = re.compile(r"^(Strana \d+ MEĐUNARODNI UGOVORI|Стр\./Str\. \d+ )")

CONVENTION = "konvencija-za-zastitu-ljudskih-prava-i-osnovnih-sloboda"
P1 = "protokol-uz-konvenciju-za-zastitu-ljudskih-prava-i-osnovnih-sloboda"
P4 = "protokol-broj-4-uz-konvenciju-za-zastitu-ljudskih-prava-i-osnovnih-sloboda"
P7 = "protokol-broj-7-uz-konvenciju-za-zastitu-ljudskih-prava-i-osnovnih-sloboda"
P12 = "protokol-broj-12-uz-konvenciju-za-zastitu-ljudskih-prava-i-osnovnih-sloboda"
P16 = "protokol-broj-16-uz-konvenciju-za-zastitu-ljudskih-prava-i-osnovnih-sloboda"
COVENANT = "medjunarodni-pakt-o-gradjanskim-i-politickim-pravima"
ORDER = "zakon-o-javnom-redu-i-miru-4-07"

DIRECT = ("BiH Constitution čl. II st. 2: the rights of the Convention and its protocols apply directly in BiH and have priority over all other law. "
          "Čl. III st. 3 b binds the entities and their subdivisions to it. ")
TRANSLATION = ("Source: the Bosnian translation published by the European Court of Human Rights, 'Neslužbeni prijevod; samo engleska i francuska verzija "
               "Konvencije su vjerodostojne'. The text of Službeni glasnik BiH 6/99 needs a subscription and was not read: wording is not to be pressed. ")
LISTS = ("Amendments and denunciation: the act lists of Međunarodni ugovori 2001-2026 (read 2026-12-25) name none that is not already in this text; issues not "
         "checked: 2002: 9; 2003: 6; 2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9.")
BY_COURT = ("Službeni glasnik BiH 6/99 (publication of the Convention with its protocols; text not read, see notes); text read: Council of Europe / "
            "European Court of Human Rights, Bosnian translation")
UNREAD = "no norms yet except those one comparison needed: "

ACTS = {
    CONVENTION: {
        "title": "Konvencija za zaštitu ljudskih prava i osnovnih sloboda", "gazette": BY_COURT, "url": COURT, "file": "Convention_BOS.pdf",
        "articles": 59, "partial": UNREAD + "čl. 7 (MH-2059)",
        "notes": [
            TREATY + DIRECT + "(MH-2059)",
            TRANSLATION + "It prints the title 'Konvencija o zaštiti ljudskih prava i osnovnih sloboda'; the BiH Constitution says 'za zaštitu'.",
            "The text holds the amendments of Protocols 11, 14 and 15 (in force 1 August 2021); BiH ratified 14 (Međunarodni ugovori 4/06, 6/06) and 15 "
            "(1/20, 8/20). These protocols are not kept as acts of their own.",
            "Kept as printed: the preamble lacks its second recital's opening ('Uzimajući u obzir Univerzalnu deklaraciju …'), so 'Generalna skupština … "
            "proglasila' stands without it; čl. 4 st. 3 c repeats a phrase after 'icc'; čl. 46 st. 3 'he', st. 4 'konacnon'; čl. 47 st. 2 'Dijelom i "
            "Konvencijom'; čl. 38 'ugovorenih', and other slips. The heading 'ĆLAN 30.' is read as čl. 30.",
            "The closing formula is left out.", LISTS]},
    P1: {
        "title": "Protokol uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda (Protokol broj 1)", "gazette": BY_COURT, "url": COURT,
        "file": "Convention_BOS.pdf", "articles": 6,
        "notes": [TREATY + DIRECT + "(MH-2059)", TRANSLATION + "'VijećaEvrope' is read as two words. Čl. 1, 4 and 6 have paragraphs without numbers.", LISTS]},
    P4: {
        "title": "Protokol broj 4 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda, kojim se osiguravaju određena prava i slobode koje nisu "
                 "uključene u Konvenciju i Prvi protokol uz nju",
        "gazette": BY_COURT, "url": COURT, "file": "Convention_BOS.pdf", "articles": 7,
        "notes": [TREATY + DIRECT + "(MH-2059)", TRANSLATION.strip(), LISTS]},
    P7: {
        "title": "Protokol broj 7 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda", "gazette": BY_COURT, "url": COURT,
        "file": "Convention_BOS.pdf", "articles": 10,
        "notes": [TREATY + DIRECT + "(MH-2059)", TRANSLATION + "Slips are kept ('nacionlane', 'otrkrivena', 'tertorije').", LISTS]},
    P12: {
        "title": "Protokol broj 12 uz Konvenciju za zaštitu ljudskih prava i osnovnih sloboda", "url": ISSUE.format(8, 2003), "file": "issue.pdf",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 8/03", "pages": (114, 115), "articles": 6,
        "published": {"issue": "Međunarodni ugovori 8/03", "date": "2003-06-30", "source": "the header of the issue's pages (sluzbenilist.ba PDF, MH-2059)"},
        "notes": [
            TREATY + DIRECT + "Entry 'odluka' is the Presidency's ratification decision of 28 May 2003 (consent of the Parliamentary Assembly 43/03 of 23 April "
            "2003). (MH-2059)",
            "Source: Bosnian edition in the free PDF of the whole issue, item 40. Its text layer is in the old YU font; 'lnstrumenti' (small L) is read as "
            "'Instrumenti'. Left out: the closing formula, the number and signature of the decision.", LISTS]},
    P16: {
        "title": "Protokol broj 16 uz Evropsku konvenciju za zaštitu ljudskih prava i temeljnih sloboda", "url": ISSUE.format(9, 2020), "file": "issue.pdf",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 9/20", "pages": (51, 52), "articles": 11,
        "published": {"issue": "Međunarodni ugovori 9/20", "date": "2020-07-16", "source": "the header of the issue's pages (sluzbenilist.ba PDF, MH-2059)"},
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 13 May 2020 (consent of the Parliamentary Assembly 01,02-05-2-2093/18 of 23 "
            "January 2020). The protocol lets the highest courts ask the Court for advisory opinions; which courts of BiH may do so depends on a declaration under "
            "čl. 10, which was not looked for. (MH-2059)",
            "Source: Bosnian edition in the free PDF of the whole issue. Left out: the closing formula, the number and signature of the decision.", LISTS]},
    COVENANT: {
        "title": "Međunarodni pakt o građanskim i političkim pravima",
        "url": "https://unmik.unmissions.org/sites/default/files/regulations/05bosniak/BIntCovCivilPoliticalRights.pdf", "file": "unmik-iccpr-bs.pdf",
        "gazette": "Službeni list SFRJ – Međunarodni ugovori 7/71 (binds BiH by succession; Ustav BiH, Aneks I tač. 7; issue not read, see notes); text read: "
                   "UN Mission in Kosovo, Bosnian translation",
        "articles": 53, "partial": UNREAD + "čl. 15 (MH-2059)",
        "notes": [
            TREATY + "BiH is bound by succession, notified on 1 September 1993, with a declaration under čl. 41 and no reservation (UN Treaty Collection, "
            "chapter IV-4, read 2026-12-25). Aneks I tač. 7 of its Constitution lists the Covenant among the agreements applied in BiH. (MH-2059)",
            "Source: an unofficial Bosnian translation posted by the United Nations Interim Administration Mission in Kosovo (unmik.unmissions.org), as for the "
            "women's convention (MH-1970). The authentic texts are those of čl. 53: wording is not to be pressed. Slips are kept.",
            "The Yugoslav gazette's own text was read only in a reprint by the Serbian textbook institute with OCR faults (zuov.gov.rs), so it is not the text here. "
            "It agrees on čl. 15 st. 1, third sentence: 'Ako kasnije, posle izvršenja dela, zakonskom odredbom bude predviđena primena lakše kazne, prestupnik će se "
            "time koristiti.'",
            "The lines on adoption and entry into force under the title are left out.", LISTS]},
    ORDER: {
        "folder": "canton-10", "title": "Zakon o javnom redu i miru (4/07)", "gazette": "Narodne novine Hercegbosanske županije 4/07",
        "url": "https://www.vladahbz.com/sadrzaj/dokumenti/narodne-novine/2007/NN_04_2007.pdf", "file": "nn-hbz-4-07.pdf", "articles": 46,
        "published": {"issue": "4/07", "date": "2007-06-15", "source": "the issue's masthead ('Broj 4 Livno, 15. lipnja 2007. godine')"},
        "partial": UNREAD + "čl. 9 st. 2, čl. 26 (MH-2059)",
        "notes": [
            "No longer in force: ended by the Zakon o javnom redu i miru 6/23 (čl. 48), in force since 2 August 2023. Kept because čl. 47 of that law applies this one "
            "to misdemeanours committed before that day (MH-2059).",
            "Source: the canton's own PDF of the issue (item 64, pp. 130-137), text layer. The act lists of the free issues to 6/23 were not read for amendments; 6/23 čl. "
            "47 and 48 cite the law as '4/07' only. Slips are kept ('daljnjem. tekstu', 'kaznom. od'). Paragraphs have no numbers.",
            "The enacting clause and the signature are left out."]},
}
FIXES = {
    P1: [("VijećaEvrope", "Vijeća Evrope", 3)],
    P7: [("na osnovu člana 15.\\nKonvencije.", "na osnovu člana 15. Konvencije.", 1)],
    P12: [("lnstrumenti", "Instrumenti", 1)],
}


def articles(lines: list[str], titled: bool = False, wrapped: bool = False, points: tuple[str, ...] = ()) -> list[dict]:
    """The articles of a text. `titled`: the first line of each is its title. `wrapped`: the lines are the print's, not paragraphs, so one
    that starts no paragraph or item continues the last. `points`: articles whose "1. …" are points under a lead-in, not paragraphs."""
    out: list[dict] = []
    part: list[str] = []
    for line in lines:
        if m := ARTICLE.fullmatch(line):
            out.append({"article": f"čl. {m[1]}"} | ({"part": " – ".join(part)} if part else {}) | {"paragraphs": []})
            count, heads = 1, False
            continue
        if re.fullmatch(r"DIO [IVX]+", line) or re.fullmatch(r"[IVX]+ [-–] [A-ZČĆŽŠĐ ]+", line):
            part, heads = [line], True
            continue
        if not out or heads:
            part.append(line)
            continue
        entry = out[-1]
        text = entry["paragraphs"]
        if titled and "heading" not in entry:
            entry["heading"] = line
            entry["paragraphs"] = entry.pop("paragraphs")   # the heading stands before the text
        elif re.match(rf"{count}\.( |$)", line) and (count > 1 or not text or entry["article"] in points):
            if entry["article"] in points:
                text[-1] += "\n" + line
            else:
                text.append(line)
            count += 1
        elif not text:
            text.append(line)
        elif ITEM.match(line):
            text[-1] += ("\n" if not re.search(r"(^|\n)\d+\.$", text[-1]) else " ") + line
        elif wrapped or OPEN_END.search(text[-1]) or line[0].islower() or (text[-1].endswith(",") and line[0].isdigit()):
            text[-1] = pdf_text.join(text[-1], line)
        elif count > 1:
            text[-1] += "\n" + line
        else:
            text.append(line)
    return out


def after(lines: list[str], start: str, skip: int = 0) -> list[str]:
    return lines[lines.index(start) + 1 + skip:]


def before(lines: list[str], *starts: str) -> list[str]:
    return lines[:next(i for i, p in enumerate(lines) if p.startswith(starts))]


def court(raw: bytes, start: str, end: str, skip: int) -> list[dict]:
    lines = after(pdf_text.pdf_lines(raw, fetch_act.ARTICLE), start, skip)
    lines = before(lines, end)
    lines = before(lines, "U potvrdu čega", "Sačinjeno u")
    one = lines.index("ČLAN 1.")
    recitals: list[str] = []
    for line in lines[:one]:
        if recitals and OPEN_END.search(recitals[-1]):
            recitals[-1] = pdf_text.join(recitals[-1], line)
        else:
            recitals.append(line)
    return [{"article": "preambula", "paragraphs": recitals}] + articles(lines[one:], titled=True)


def decision(heading: str, lines: list[str], first: str, last: list[str], glase: str) -> dict:
    """The ratification decision: `lines` from its enacting words to the treaty's title, `last` the text of its čl. 3."""
    title, one, two = lines.index("ODLUKU"), lines.index("Član 1."), lines.index("Član 2.")
    assert lines[0].startswith(first), lines[0]
    whole = lambda part: re.sub(r"\s+", " ", " ".join(part))  # noqa: E731
    return {"article": "odluka", "heading": heading, "paragraphs": [
        whole(lines[:title]), whole(lines[title:one]), "Član 1.\n" + whole(lines[one + 1:two]), "Član 2.\n" + glase, "Član 3.\n" + whole(last)]}


def issue(raw: bytes, act: dict, slug: str) -> list[dict]:
    gap = 0.08 if slug == P12 else pdf_text.SPACE_GAP
    lines = [re.sub(r"\s+", " ", line.text).strip() for page in lines_of(raw, act, gap) for line in page if not RUNNING.match(line.text)]
    glase = "Tekst Protokola u prijevodu glasi" + ("" if slug == P12 else ":")
    at = lines.index(glase)
    start = max(i for i in range(at) if lines[i].startswith("Na osnovu člana V"))
    close = next(i for i in range(at, len(lines)) if lines[i].startswith(("Sačinjeno u", "Potvrđujući navedeno")))
    three = lines.index("Član 3.", close)
    number = next(i for i in range(three, len(lines)) if lines[i].startswith("Broj 01-"))
    if slug == P12:
        body, starts = lines[at + 4:close], r"Imajući|Odlučne|Potvrđujući|Sporazumjele"
        assert lines[at + 3] == "OSNOVNIH SLOBODA" and lines[number] == "Broj 01-1205-16/03", (lines[at + 3], lines[number])
        head = "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-1205-16/03, 28. maja 2003. godine)"
    else:
        body, starts = lines[at + 5:close], r"Imajući|S obzirom|Sporazumjele"
        assert lines[at + 4] == "Preambula" and lines[number] == "Broj 01-50-1-1430-41/20", (lines[at + 4], lines[number])
        head = "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-1430-41/20, 13. maja 2020. godine)"
    one = body.index("Član 1.")
    return [decision(head, lines[start:at], "Na osnovu člana V", lines[three + 1:number], glase), preamble(body[:one], starts)] \
        + articles(body[one:], titled=slug == P12, wrapped=True)


def covenant(raw: bytes) -> list[dict]:
    lines = after(pdf_text.pdf_lines(raw, fetch_act.ARTICLE), "PREAMBULA")
    one = lines.index("DIO I")
    return [{"article": "preambula", "paragraphs": lines[:one]}] + articles(lines[one:])


def order(raw: bytes) -> list[dict]:
    lines = after(pdf_text.pdf_lines(raw, fetch_act.ARTICLE), "o javnom redu i miru")
    return articles(before(lines, "Bosna i Hercegovina Federacija"), points=("čl. 2",))


READ = {
    CONVENTION: lambda raw: court(raw, "Rim, 4. novembra 1950.", "Protokol", 0),
    P1: lambda raw: court(raw, "Pariz, 20. III. 1952", "Protokol broj 4.", 0),
    P4: lambda raw: court(raw, "Strasbourg, 16. IX. 1963", "Protokol broj 6.", 0),
    P7: lambda raw: court(raw, "Strasbourg, 22. XI. 1984", "Protokol broj 12.", 0),
    P12: lambda raw: issue(raw, ACTS[P12], P12), P16: lambda raw: issue(raw, ACTS[P16], P16), COVENANT: covenant, ORDER: order,
}


def build(slug: str, offline: bool, got: dict[str, bytes]) -> list[str]:
    act = ACTS[slug]
    place = act.get("folder", "state")
    folder = ROOT / "corpus" / place / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    raw = folder / "raw" / act["file"]
    if not offline:
        if act["url"] not in got:
            got[act["url"]] = fetch_act.download(act["url"])[0]
        raw.write_bytes(got[act["url"]])
    entries = READ[slug](raw.read_bytes())
    text = "\n".join(json.dumps(e, ensure_ascii=False) for e in entries) + "\n"
    problems = []
    for old, new, times in FIXES.get(slug, []):
        if text.count(old) != times:
            problems.append(f"{slug}: {old!r} found {text.count(old)} times, not {times}")
        text = text.replace(old, new)
    numbers = [e["article"] for e in entries if e["article"].startswith("čl. ")]
    if numbers != [f"čl. {n}" for n in range(1, act["articles"] + 1)]:
        problems.append(f"{slug}: articles {numbers}, not 1 to {act['articles']}")
    problems += [f"{slug}: {e['article']} is empty" for e in entries if not e["paragraphs"]]
    meta_file = folder / "meta.json"
    old_meta = json.loads(meta_file.read_text(encoding="utf8")) if meta_file.exists() else {}
    now = dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    meta = {"title": act["title"], "jurisdiction": place, "rank": "law", "gazette": act["gazette"], "source_urls": [act["url"]],
            "fetched_at": old_meta.get("fetched_at", now) if offline else now, "consolidated": False, "articles": len(numbers)}
    meta |= {"published": act["published"]} if "published" in act else {}
    meta |= {"notes": act["notes"]} | ({"norms_partial": act["partial"]} if "partial" in act else {})
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text(text, encoding="utf8")
    print(f"corpus/{place}/{slug}: {len(entries)} entries, {len(numbers)} articles, {len(problems)} problems")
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
