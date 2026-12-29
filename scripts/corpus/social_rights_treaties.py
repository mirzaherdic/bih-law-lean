#!/usr/bin/env python3
"""Ingests six human rights treaties that bind BiH (MH-2872).

  python3 scripts/corpus/social_rights_treaties.py [--offline]

  1. Covenant on Economic, Social and Cultural Rights, and the First Optional Protocol to the Covenant on Civil and Political Rights:
     the Bosnian translations posted by the UN Mission in Kosovo.
  2. Optional Protocol to the first of them: Službeni glasnik BiH – Međunarodni ugovori 10/11, Bosnian edition, PDF pages 181-185.
  3. Convention on the Rights of Persons with Disabilities and its Optional Protocol: 11/09, Bosnian edition, PDF pages 76-87. One
     ratification decision covers both; it is the entry "odluka" of the Convention.
  4. European Convention for the Prevention of Torture as amended by its Protocols 1 and 2: the Council of Europe's Bosnian text.

Entries: "odluka", "preambula", the articles, "Dodatak". Closing formulas and the footnotes of 10/11 are left out. FIXES must each be found
exactly the given number of times. --offline uses the originals in raw/. Python 3 standard library and the vendored pypdf.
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
from human_rights_treaties import LISTS, RUNNING, after, before, decision  # noqa: E402
from maternity_treaties import ISSUE, TREATY, lines_of  # noqa: E402

ROOT = HERE.parents[1]
UNMIK = "https://unmik.unmissions.org/sites/default/files/regulations/05bosniak/"
COVENANT = "medjunarodni-pakt-o-ekonomskim-socijalnim-i-kulturnim-pravima"
COVENANT_OP = "fakultativni-protokol-uz-medjunarodni-pakt-o-ekonomskim-socijalnim-i-kulturnim-pravima"
CIVIL_OP = "fakultativni-protokol-uz-medjunarodni-pakt-o-gradjanskim-i-politickim-pravima"
DISABILITY = "konvencija-o-pravima-osoba-s-invaliditetom"
DISABILITY_OP = "opcioni-protokol-uz-konvenciju-o-pravima-osoba-s-invaliditetom"
TORTURE = "evropska-konvencija-o-sprecavanju-mucenja-i-neljudskog-ili-ponizavajuceg-postupanja-ili-kaznjavanja"

UNOFFICIAL = ("Source: an unofficial Bosnian translation posted by the United Nations Interim Administration Mission in Kosovo (unmik.unmissions.org), as for the "
              "Covenant on Civil and Political Rights (MH-2059). It is no gazette text and wording is not to be pressed: the authentic texts are those named in the "
              "last article. ")
READ_LISTS = LISTS.replace("2026-12-25", "2026-12-29")
STATUS = "(UN Treaty Collection, chapter {}, read 2026-12-29)"
G1109 = {"issue": "Međunarodni ugovori 11/09", "date": "2009-12-30", "source": "the header of the issue's pages (sluzbenilist.ba PDF, MH-2872)"}
G1011 = {"issue": "Međunarodni ugovori 10/11", "date": "2011-12-22", "source": "the header of the issue's pages (sluzbenilist.ba PDF, MH-2872)"}

ACTS = {
    COVENANT: {
        "title": "Međunarodni pakt o ekonomskim, socijalnim i kulturnim pravima", "url": UNMIK + "BIntCovEcSocCulRights.pdf", "file": "unmik-icescr-bs.pdf",
        "gazette": "no publication by BiH found (binds by succession; Ustav BiH, Aneks I tač. 8; see notes); text read: UN Mission in Kosovo, Bosnian translation",
        "articles": 31,
        "notes": [
            TREATY + "BiH is bound by succession, notified on 1 September 1993 " + STATUS.format("IV-3") + ". Aneks I tač. 8 of its Constitution lists the Covenant "
            "among the agreements applied in BiH. (MH-2872)",
            UNOFFICIAL + "The Yugoslav gazette's text was not looked for.",
            "Slips are kept ('mininalno', 'uzajamnog interese', 'ovih paktom', 'konslutirao', 'preporuka, a usvojenim', 'intrumenta'). Wording to compare with the "
            "authentic text before a finding rests on it: čl. 5 st. 1 ('neku državu, grupaciju'), čl. 7 tač. (a) (i) ('za rad i iste vrijednosti'), čl. 8 st. 1 tač. (a) "
            "('uz jedini uvjet da pravila budu utvrđena'), čl. 12 st. 1 ('psihičko i mentalno zdravlje', English 'physical and mental'), čl. 13 st. 3.",
            "Čl. 10 has a lead-in ('priznaju da:') before the paragraphs printed '1.' to '3.', which are cited as st. 1 to 3. The lines on adoption and entry into force "
            "under the title are left out.", READ_LISTS]},
    COVENANT_OP: {
        "title": "Fakultativni protokol uz Međunarodni pakt o ekonomskim, socijalnim i kulturnim pravima", "url": ISSUE.format(10, 2011), "file": "issue.pdf",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 10/11", "pages": (181, 185), "articles": 22, "published": G1011,
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 24 August 2011; the Parliamentary Assembly's consent is in Međunarodni ugovori 4/11. BiH "
            "ratified on 18 January 2012; the Protocol is in force since 5 May 2013 " + STATUS.format("IV-3-a") + ". Declarations under čl. 10 and 11 were not looked for. "
            "(MH-2872)",
            "Source: Bosnian edition in the free PDF of the whole issue, text layer in the old YU font; the same issue prints the Croatian and the Serbian (Cyrillic) "
            "edition after it. The resolution of the General Assembly that opens the Protocol for signature, printed between the decision and the preamble, is the first "
            "part of 'preambula'. Left out: two footnotes with resolution numbers, the number and signature of the decision.",
            "Slips are kept ('Ujedinjnih', 'neprihvaljiva', 'instumenta', 'fondovim').", READ_LISTS]},
    CIVIL_OP: {
        "title": "Fakultativni protokol uz Međunarodni pakt o građanskim i političkim pravima", "url": UNMIK + "Boptional1IntCovCivilPoliticalRights.pdf",
        "file": "unmik-iccpr-op1-bs.pdf",
        "gazette": "no publication by BiH found (Ustav BiH, Aneks I tač. 7; see notes); text read: UN Mission in Kosovo, Bosnian translation", "articles": 14,
        "notes": [
            TREATY + "BiH signed and ratified the Protocol on 1 March 1995 " + STATUS.format("IV-5") + ". Aneks I tač. 7 of its Constitution lists it with the Covenant "
            "among the agreements applied in BiH. (MH-2872)",
            UNOFFICIAL + "The lines on adoption and entry into force under the title are left out (the first misprints the year 1966 as 1996).",
            "Slips are kept ('protkol', 'skuptšina', 'obaviještava', 'ma koga od prava').", READ_LISTS]},
    DISABILITY: {
        "title": "Konvencija o pravima osoba s invaliditetom", "url": ISSUE.format(11, 2009), "file": "issue.pdf",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 11/09", "pages": (76, 87), "articles": 50, "published": G1109,
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 18 December 2009 (consent of the Parliamentary Assembly 454/09 of 15 December 2009), "
            "which also covers the Optional Protocol. BiH ratified on 12 March 2010 " + STATUS.format("IV-15") + ". (MH-2872)",
            "Source: Bosnian edition in the free PDF of the whole issue (the third of the three, after the Croatian and the Serbian), text layer in the old YU font. The "
            "decision writes 'osoba sa invaliditetom', the text's own title 'osoba s invaliditetom'. Left out: the closing formula, the number and signature of the decision.",
            "'Države potpisnice' (signatories) stands for the English 'States Parties'. Čl. 2 and other articles without numbers have their paragraphs by position. Kept as printed: čl. 5 numbers its second paragraph '2' without a stop; čl. 23 st. 1 has two points '(b)' and no '(c)'; "
            "čl. 31 st. 1 opens its first point 'a)'; čl. 1 prints 'uključujući' where a verb is needed ('include' in English); čl. 30 st. 1 'osobamaa'.",
            READ_LISTS]},
    DISABILITY_OP: {
        "title": "Opcioni protokol uz Konvenciju o pravima osoba s invaliditetom", "url": ISSUE.format(11, 2009), "file": "issue.pdf",
        "gazette": "Službeni glasnik BiH – Međunarodni ugovori 11/09", "pages": (76, 87), "articles": 18, "published": G1109,
        "notes": [
            TREATY + "Ratified by the decision kept with the Convention (state/" + DISABILITY + ", entry 'odluka'). BiH ratified on 12 March 2010 " + STATUS.format("IV-15-a")
            + ". A declaration under čl. 8 was not looked for. (MH-2872)",
            "Source: Bosnian edition in the free PDF of the whole issue, as for the Convention. Slips are kept ('njezinog pravnoj'). The closing formula is left out.",
            READ_LISTS]},
    TORTURE: {
        "title": "Evropska konvencija o sprečavanju mučenja i neljudskog ili ponižavajućeg postupanja ili kažnjavanja", "url": "https://rm.coe.int/16806dbaa0",
        "file": "cpt-inf-c-2002-1-bih.pdf",
        "gazette": "no publication by BiH found (Ustav BiH, Aneks I tač. 11; see notes); text read: Council of Europe, CPT/Inf/C (2002) 1, Bosnian edition",
        "articles": 23,
        "notes": [
            TREATY + "Aneks I tač. 11 of the BiH Constitution lists the Convention among the agreements applied in BiH. The date of BiH's ratification was not read: the "
            "Council of Europe's treaty office refuses automated requests, and the act lists of Službeni glasnik BiH 1997-2003 (2000: 25 not checked) and of Međunarodni "
            "ugovori name no decision on it. (MH-2872)",
            "Source: the Bosnian edition published by the Council of Europe's committee (ETS 126), with the amendments of Protocols 1 and 2 (ETS 151 and 152), in force "
            "1 March 2002. The English and French texts are authentic: wording is not to be pressed. Spaces the PDF sets inside words before and after č, ć and đ are "
            "closed. Slips are kept ('licnom', 'onakvee', 'perida', 'zasnivaju na posjetama').",
            "'Dodatak' is the appendix on privileges and immunities (čl. 16). Left out: the closing formula and the explanatory report printed after the appendix.",
            READ_LISTS]},
}
FIXES = {
    TORTURE: [("ponižavaju ćeg", "ponižavajućeg", 1), ("sarađ ivati", "sarađivati", 1), ("već inom", "većinom", 2), ("č lanova,", "članova,", 1),
              ("periodič nih", "periodičnih", 1), ("započ eti", "započeti", 1), ("utvr đenom", "utvrđenom", 1), ("u čestvuje", "učestvuje", 1),
              ("ogranič ava", "ograničava", 1), ("Vijeć e", "Vijeće", 1), ("č lanovima", "članovima", 1), ("okon čan", "okončan", 1)],
}
# Paragraphs without a number that follow a list or a numbered paragraph; every other line there continues what stands before it.
UNNUMBERED = ("Zaposlene majke", "Kod svakog spornog pitanja", "Kada se bira član", "Zvanična prepiska")
ARTICLE = re.compile(r"Član (\d+)\.")
WORD_GAP = 0.12   # the tightly set lines of both issues lose spaces at pdf_text.SPACE_GAP
ITEM = re.compile(r"\([a-z]+\) |[a-z]\) ")
CITING = re.compile(r"\b(član|stav|tačk)\w*$")   # a line that ends so is followed by a number it cites
FOOTNOTE_MARK = re.compile("\ue000[12]\ue001")   # a superscript, as pdf_text marks it
PART = re.compile(r"DIO [IVX]+|Poglavlje \d+")


def wide(lines: list) -> list[tuple[str, bool]]:
    """Each line's text and whether it is set further in than both the line above and the line below, as a paragraph's first line is."""
    out = []
    for i, line in enumerate(lines):
        near = [n for n in lines[max(0, i - 1):i + 2] if n is not line and abs(n.x0 - line.x0) < 60]
        out.append((re.sub(r"\s+", " ", line.text).strip(), bool(near) and all(line.x0 > n.x0 + 4 for n in near)))
    return out


def articles(lines: list[tuple[str, bool]], title: str = "", wrapped: bool = False) -> list[dict]:
    """The articles. `title`: "caps" (lines in capitals) or "line" (the first line) under each number. `wrapped`: the lines are the print's."""
    out: list[dict] = []
    part, count, last = "", 1, 0
    for text, indented in lines:
        if PART.fullmatch(text):
            part = text
            continue
        if (m := ARTICLE.fullmatch(text)) and int(m[1]) == last + 1:
            out.append({"article": f"čl. {m[1]}"} | ({"part": part} if part else {}) | ({"heading": ""} if title else {}) | {"paragraphs": []})
            count, last = 1, last + 1
            continue
        entry = out[-1]
        body = entry["paragraphs"]
        if title and not body and (not entry["heading"] or (title == "caps" and text == text.upper())):
            entry["heading"] = pdf_text.join(entry["heading"], text).strip()
        elif body and CITING.search(body[-1]):
            body[-1] = pdf_text.join(body[-1], text)
        elif re.match(rf"{count}(\.( |$)| [A-ZČĆŠŽĐ])", text) and (count > 1 or not body or body[-1].endswith(":")):
            body.append(text)
            count += 1
        elif not body:
            body.append(text)
        elif ITEM.match(text):
            body[-1] += (" " if re.fullmatch(r"\d+\.", body[-1]) else "\n") + text
        elif text.startswith(UNNUMBERED):
            body[-1] += "\n" + text
        elif count == 1 and re.search(r"[.:]$", body[-1]) and (indented or not wrapped or text[0] == '"'):
            body.append(text)
        else:
            body[-1] = pdf_text.join(body[-1], text)
    return out


def recitals(lines: list[str], start: str) -> dict:
    out: list[str] = []
    for line in lines:
        if out and not re.match(start, line):
            out[-1] = pdf_text.join(out[-1], line)
        else:
            out.append(line)
    return {"article": "preambula", "paragraphs": out}


def plain(lines: list[str]) -> list[tuple[str, bool]]:
    return [(line, False) for line in lines]


def unmik(raw: bytes, first: str) -> list[dict]:
    lines = pdf_text.pdf_lines(raw, fetch_act.ARTICLE)
    lines = lines[lines.index(first):]
    one = next(i for i, p in enumerate(lines) if p in ("DIO I", "Član 1."))
    return [{"article": "preambula", "paragraphs": lines[:one]}] + articles(plain(lines[one:]))


def gazette(raw: bytes, slug: str) -> list[tuple[str, bool]]:
    return [line for page in lines_of(raw, ACTS[slug], WORD_GAP) for line in wide([x for x in page if not RUNNING.match(x.text)])]


def index(lines: list[tuple[str, bool]], start: str, at: int = 0) -> int:
    return next(i for i in range(at, len(lines)) if lines[i][0].startswith(start))


def ratified(lines: list[tuple[str, bool]], title: str, glase: str, number: str, head: str) -> tuple[dict, int, int]:
    """The decision, and where the treaties' text begins and ends."""
    text = [t for t, _ in lines]
    name = next(i for i in range(len(text)) if text[i] == "ODLUKU" and text[i + 1] == title)
    first = max(i for i in range(name) if text[i].startswith("Na osnovu člana V"))
    start = text.index(glase, name)
    end = index(lines, number, start)
    three = max(i for i in range(end) if text[i] == "Član 3.")
    return decision(head, text[first:start], "Na osnovu člana V", text[three + 1:end], glase), start + 1, three


def covenant_op(raw: bytes) -> list[dict]:
    lines = gazette(raw, COVENANT_OP)
    odluka, start, end = ratified(lines, "O RATIFIKACIJI FAKULTATIVNOG PROTOKOLA UZ MEĐUNARODNI PAKT O EKONOMSKIM, SOCIJALNIM I",
                                  "Tekst Protokola u prijevodu glasi:", "Broj 01-50-1-2603-47/11",
                                  "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-2603-47/11, 24. augusta 2011. godine)")
    lines = [x for x in lines[start:end] if not re.match(r"[12] Rezolucija \d", x[0])]
    one = index(lines, "Član 1.")
    head = [FOOTNOTE_MARK.sub("", t) for t, _ in lines[:one]]
    opening = r"Generalna skupština|FAKULTATIVNI|Uzevši|\d\. [UP]|Dodatak|Fakultativni Protokol|Preambula|Države|Smatrajući|Primajući|Podsjećajući da|Potvrđujući|Sporazumjele"
    return [odluka, recitals(head, opening)] + articles(lines[one:], "line", True)


def disability(raw: bytes, protocol: bool) -> list[dict]:
    lines = gazette(raw, DISABILITY)
    odluka, start, end = ratified(lines, "O RATIFIKACIJI KONVENCIJE O PRAVIMA OSOBA SA INVALIDITETOM I OPCIONOG PROTOKOLA",
                                  "Tekstovi Konvencije i Opcionog plana protokola u prijevodu glase:", "Broj 01-011-3254/09",
                                  "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-011-3254/09, 18. decembra 2009. godine)")
    lines = lines[start:end]
    first = index(lines, "OPCIONI PROTOKOL")
    lines = lines[index(lines, "Države potpisnice ovog Protokola", first):] if protocol else lines[index(lines, "PREAMBULA") + 1:first]
    lines = lines[:index(lines, "U potvrdu toga")]
    one = index(lines, "Član 1.")
    head = recitals([t for t, _ in lines[:one]], r"Države potpisnice|\([a-z]\) |Saglasile su se")
    return ([] if protocol else [odluka]) + [head] + articles(lines[one:], "" if protocol else "caps", True)


def torture(raw: bytes) -> list[dict]:
    lines = pdf_text.pdf_lines(raw, fetch_act.ARTICLE)
    lines = lines[next(i for i, p in enumerate(lines) if p.startswith("Države članice Vijeća Evrope")):]
    one = lines.index("Poglavlje 1")
    extra = before(after(lines, "Dodatak"), "Objašnjenje konvencije")
    assert extra[:2] == ["Privilegije i imuniteti", "Član 16"], extra[:2]
    annex = articles(plain(["Član 1."] + extra[2:]))[0]["paragraphs"]
    return [{"article": "preambula", "paragraphs": lines[:one]}] + articles(plain(before(lines[one:], "U potvrdu čega"))) \
        + [{"article": "Dodatak", "heading": "Privilegije i imuniteti (Član 16)", "paragraphs": annex}]


READ = {
    COVENANT: lambda raw: unmik(raw, "Države članice ovog pakta,"), CIVIL_OP: lambda raw: unmik(raw, "Države članice ovog protokola,"), COVENANT_OP: covenant_op,
    DISABILITY: lambda raw: disability(raw, False), DISABILITY_OP: lambda raw: disability(raw, True), TORTURE: torture,
}


def build(slug: str, offline: bool, got: dict[str, bytes]) -> list[str]:
    act = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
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
    meta = {"title": act["title"], "jurisdiction": "state", "rank": "law", "gazette": act["gazette"], "source_urls": [act["url"]],
            "fetched_at": old_meta.get("fetched_at", now) if offline else now, "consolidated": False, "articles": len(numbers)}
    meta |= ({"published": act["published"]} if "published" in act else {}) | {"notes": act["notes"]}
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text(text, encoding="utf8")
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
