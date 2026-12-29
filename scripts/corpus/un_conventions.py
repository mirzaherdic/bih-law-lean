#!/usr/bin/env python3
"""Ingests the UN conventions on the rights of the child, against torture and on racial discrimination, with their protocols (MH-2871),
and the Optional Protocol to the convention on discrimination against women (MH-2936; the convention itself: maternity_treaties.py).

  python3 scripts/corpus/un_conventions.py [--offline] [--only SLUG]

  1. The three conventions, which bind BiH by succession: the Bosnian translations posted by the UN Mission in Kosovo.
  2. The protocols to the first two and to the women's convention, each with its ratification decision (entry "odluka"): Službeni glasnik BiH – Međunarodni ugovori
     5/02 (children in armed conflict, PDF pages 2-4; women, 4-6; sale of children, 6-9), 8/08 (Convention against Torture, 171-176) and
     2/18 (communications, 115-119), Bosnian editions of the free PDFs of the whole issues.

Entries: "odluka", "preambula", the articles. Left out: the lines on adoption and entry into force under a title, closing formulas, the
number and signature of a decision. FIXES must each be found exactly the given number of times; the notes in ACTS name them.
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
from human_rights_treaties import OPEN_END, RUNNING, articles, decision  # noqa: E402
from maternity_treaties import ISSUE, TREATY, lines_of  # noqa: E402

ROOT = HERE.parents[1]
UNMIK = "https://unmik.unmissions.org/sites/default/files/regulations/05bosniak/"
MU = "Službeni glasnik BiH – Međunarodni ugovori "

CRC = "konvencija-o-pravima-djeteta"
OPAC = "fakultativni-protokol-uz-konvenciju-o-pravima-djeteta-koji-se-odnosi-na-angazovanje-djece-u-oruzanom-sukobu"
OPSC = "fakultativni-protokol-uz-konvenciju-o-pravima-djeteta-koji-se-odnosi-na-prodaju-djece-djeciju-prostituciju-i-djeciju-pornografiju"
OPIC = "fakultativni-protokol-uz-konvenciju-o-pravima-djeteta-koji-se-odnosi-na-postupak-po-predstavkama"
CAT = "konvencija-protiv-torture-i-drugih-surovih-neljudskih-ili-ponizavajucih-kazni-i-postupaka"
OPCAT = "fakultativni-protokol-uz-konvenciju-protiv-mucenja-i-drugih-okrutnih-neljudskih-ili-ponizavajucih-postupaka-ili-kaznjavanja"
OPCEDAW = "fakultativni-protokol-uz-konvenciju-o-ukidanju-svih-oblika-diskriminacije-zena"
CERD = "medjunarodna-konvencija-o-ukidanju-svih-oblika-rasne-diskriminacije"

TRANSLATION = ("Source: an unofficial Bosnian translation posted by the United Nations Interim Administration Mission in Kosovo (unmik.unmissions.org), as "
               "for the Covenant (MH-2059). It is not one of the authentic texts: wording is not to be pressed. Slips are kept. ")
UNTC = "(UN Treaty Collection, chapter IV-{}, read 2026-12-29)"
YUGOSLAV = ("The Yugoslav gazette's own text ({}; number from Serbian government copies of the ratification law) was not read.")
LISTS = ("Amendments and denunciation: the act lists of Međunarodni ugovori 2001-2026 (read 2026-12-29) name none; issues not checked: 2002: 9; 2003: 6; "
         "2008: 4, 5, 10, 11; 2012: 1, 3, 4; 2022: 9.")
LEFT_OUT = "The lines on adoption and entry into force under the title are left out."
SET = ("'Države - članice', 'države- članice' and the like, spaced unevenly by the print, are read 'države-članice'; a small letter l printed for the numeral "
       "('Član l.', 'stav l.') is read as 1. Other slips are kept. Left out: the number and signature of the decision.")

ACTS = {
    CRC: {
        "title": "Konvencija o pravima djeteta", "url": UNMIK + "BConrightsChildren.pdf", "file": "unmik-crc-bs.pdf", "articles": 54,
        "gazette": "Službeni list SFRJ – Međunarodni ugovori 15/90 (binds BiH by succession; Ustav BiH, Aneks I tač. 12; issue not read, see notes); "
                   "text read: UN Mission in Kosovo, Bosnian translation",
        "domains": ["Constitutional law and elections", "Family law", "Education", "Criminal law and procedure"],
        "notes": [
            TREATY + "BiH is bound by succession, notified on 1 September 1993 " + UNTC.format(11) + ". Aneks I tač. 12 of its Constitution lists the "
            "convention among the agreements applied in BiH. It had a reservation to čl. 9 st. 1 (separation of a child from its parents by the guardianship "
            "authority without prior judicial review), withdrawn on 16 September 2008 (same source). (MH-2871)",
            TRANSLATION + YUGOSLAV.format("Službeni list SFRJ – Međunarodni ugovori 15/90"),
            "The source prints the title 'Konvencija o pravu djeteta'; the Constitution and the gazette of BiH say 'o pravima djeteta'. It numbers čl. 40 as a "
            "second 'Član 41.' (it stands before the other one, and the English text has it as article 40): read as čl. 40.",
            "Wording that differs from the English text (read on unicef.org, 2026-12-29), kept as printed: čl. 1 'ako se … punoljetstvo stiče ranije' (unless "
            "majority is attained earlier); čl. 3 st. 1 'od primarnog značaja' (a primary consideration); čl. 7 st. 1 'pravo na staranje, državljanstvo' (the right "
            "to acquire a nationality); čl. 21 d 'one koji u tome ne učestvuju' (those involved in it).",
            "Čl. 43 st. 2: an amendment of 12 December 1995 raises the Committee from ten members to eighteen, in force since 18 November 2002; BiH is not among "
            "the states listed as having accepted it (UN Treaty Collection, chapter IV-11-a, read 2026-12-29). The text here is the original one.",
            LEFT_OUT + " So is the closing formula. In čl. 13 st. 2 and čl. 41 the point (b), printed on the line of point (a), is set on a line of its own.", LISTS]},
    OPAC: {
        "title": "Fakultativni protokol uz Konvenciju o pravima djeteta koji se odnosi na angažovanje djece u oružanom sukobu",
        "url": ISSUE.format(5, 2002), "file": "issue.pdf", "pages": (2, 4), "articles": 13, "gazette": MU + "5/02",
        "domains": ["Constitutional law and elections", "Criminal law and procedure"],
        "published": ("5/02", "2002-05-28"), "number": "Broj 01-486/02", "glase": "Tekst Protokola u prijevodu glasi",
        "head": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-486/02, 19. marta 2002. godine)",
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 19 March 2002 (consent of the Parliamentary Assembly 34/02 of 7 March 2002). "
            "Ratification was deposited on 10 October 2003 " + UNTC.format("11-b") + ", so the protocol binds BiH since 10 November 2003 (čl. 10 st. 2). (MH-2871)",
            "Declaration of BiH under čl. 3 st. 2 (same source): it will not permit voluntary recruitment into its armed forces of any person under 18.",
            "Source: Bosnian edition (the first) in the free PDF of the whole issue, item 35, pp. 160-162; its text layer is in the old YU font. The decision's title "
            "says 'angažovanje', the protocol's own 'angažiranje'. " + SET + " The decision dates the protocol '25. juni 2000'; the UN Treaty Collection says 25 May 2000.",
            "Čl. 13 st. 1 leaves English out of the list of authentic texts; čl. 17 of the protocol on the sale of children, adopted with it, has it.", LISTS]},
    OPSC: {
        "title": "Fakultativni protokol uz Konvenciju o pravima djeteta koji se odnosi na prodaju djece, dječiju prostituciju i dječiju pornografiju",
        "url": ISSUE.format(5, 2002), "file": "issue.pdf", "pages": (6, 9), "articles": 17, "gazette": MU + "5/02",
        "domains": ["Constitutional law and elections", "Criminal law and procedure"],
        "published": ("5/02", "2002-05-28"), "number": "Broj 01-487/02", "glase": "Tekst Protokola u prijevodu glasi",
        "head": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-487/02, 19. marta 2002. godine)",
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 19 March 2002 (consent of the Parliamentary Assembly 35/02 of 7 March 2002). "
            "Ratification was deposited on 4 September 2002 " + UNTC.format("11-c") + ", so the protocol binds BiH since 4 October 2002 (čl. 14 st. 2). (MH-2871)",
            "Source: Bosnian edition (the first) in the free PDF of the whole issue, item 37, pp. 164-167; its text layer is in the old YU font. " + SET +
            " Among the slips kept: 'djeeiju', 'fmansijsku', 'diserniniraju', 'stoje u najboljem interesu' (što je).", LISTS]},
    OPIC: {
        "title": "Fakultativni protokol uz Konvenciju o pravima djeteta koji se odnosi na postupak po predstavkama",
        "url": ISSUE.format(2, 2018), "file": "issue.pdf", "pages": (115, 119), "articles": 24, "gazette": MU + "2/18",
        "domains": ["Constitutional law and elections"],
        "published": ("2/18", "2018-04-12"), "number": "Broj 01-50-1-541-16/18", "glase": "Tekst Fakultativnog protokola u prijevodu glasi:",
        "head": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-50-1-541-16/18, 15. februara 2018. godine)",
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 15 February 2018 (consent of the Parliamentary Assembly 01,02-05-2-2647/17 of 31 "
            "January 2018). Ratification was deposited on 17 May 2018 " + UNTC.format("11-d") + ", so the protocol binds BiH since 17 August 2018 (čl. 19 st. 2). (MH-2871)",
            "Source: Bosnian edition (the third, after the Croatian and the Serbian) in the free PDF of the whole issue, item 46, pp. 115-119. Slips are kept. Left out: the "
            "number and signature of the decision.", LISTS]},
    CAT: {
        "title": "Konvencija protiv torture i drugih surovih, neljudskih ili ponižavajućih kazni i postupaka",
        "url": UNMIK + "BConAgainstTorture.pdf", "file": "unmik-cat-bs.pdf", "articles": 33,
        "gazette": "Službeni list SFRJ – Međunarodni ugovori 9/91 (binds BiH by succession; Ustav BiH, Aneks I tač. 10; issue not read, see notes); "
                   "text read: UN Mission in Kosovo, Bosnian translation",
        "domains": ["Constitutional law and elections", "Criminal law and procedure", "Police and internal affairs"],
        "notes": [
            TREATY + "BiH is bound by succession, notified on 1 September 1993 " + UNTC.format(9) + ", and accepted the Committee's competence for individual complaints "
            "(čl. 22) on 4 June 2003 without reservations (same source). Aneks I tač. 10 of its Constitution lists the convention among the agreements applied in BiH, "
            "as 'Konvencija protiv mučenja i drugih surovih, nehumanih ili ponižavajućih tretmana ili kažnjavanja'. (MH-2871)",
            TRANSLATION + YUGOSLAV.format("Službeni list SFRJ – Međunarodni ugovori 9/91"),
            "Wording that differs from the English text (read on un.org, 2026-12-29), kept as printed: čl. 14 st. 1 'osoba koja je izdržavala tu žrtvu' (his dependants: "
            "the persons the victim maintained); čl. 16 st. 1 'primjenu drugih dokumenata o uvođenju surovih … kazni' (other acts of cruel … punishment); čl. 27 st. 2 "
            "'trećeg dana' (the thirtieth day); čl. 33 st. 1 leaves out Chinese and English.",
            "Amendments of 8 September 1992 to čl. 17 st. 7 and čl. 18 st. 5 (the Committee's costs) are not in force (UN Treaty Collection, chapter IV-9-a, read 2026-12-29).",
            LEFT_OUT + " In čl. 21 st. 1 (h) the sub-point ii., printed on the line of i., is set on a line of its own.", LISTS]},
    OPCAT: {
        "title": "Fakultativni protokol uz Konvenciju protiv mučenja i drugih okrutnih, neljudskih ili ponižavajućih postupaka ili kažnjavanja",
        "url": ISSUE.format(8, 2008), "file": "issue.pdf", "pages": (171, 176), "articles": 37, "gazette": MU + "8/08",
        "domains": ["Constitutional law and elections", "Criminal law and procedure", "Police and internal affairs"],
        "published": ("8/08", "2008-09-15"), "number": "Broj 01-011-1496-21/08", "glase": "Tekst Fakultativnog protokola u prijevodu glasi:",
        "head": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-011-1496-21/08, 26. juna 2008. godine)",
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 26 June 2008 (consent of the Parliamentary Assembly 193/08 of 17 June 2008). "
            "Ratification was deposited on 24 October 2008 " + UNTC.format("9-b") + ", so the protocol binds BiH since 23 November 2008 (čl. 28 st. 2). (MH-2871)",
            "Declaration of BiH under čl. 24 (same source, dated 23 March 2012): it postpones its obligations under Dio IV (the national preventive mechanism) for no more than "
            "three years. An extension under čl. 24 st. 2 was not looked for.",
            "Source: Bosnian edition (the first) in the free PDF of the whole issue, item 121, pp. 171-176; its text layer is in the old YU font. Čl. 2 st. 1 calls the body "
            "'Potkomisija' once and then 'Potkomitet za sprečavanje'. Čl. 15 and čl. 21 st. 1 print 'biti pristrasna' for a person who gave information, where harm to "
            "that person must be meant: compare the English text before resting anything on it. Slips are kept. Left out: the number and signature of the decision.", LISTS]},
    CERD: {
        "title": "Međunarodna konvencija o ukidanju svih oblika rasne diskriminacije",
        "url": UNMIK + "BRacialdiscrimination.pdf", "file": "unmik-cerd-bs.pdf", "articles": 25,
        "gazette": "Službeni list SFRJ 31/67 – Međunarodni ugovori 6/67 (binds BiH by succession; Ustav BiH, Aneks I tač. 6; issue not read, see notes); "
                   "text read: UN Mission in Kosovo, Bosnian translation",
        "domains": ["Constitutional law and elections", "Equality and non-discrimination", "Criminal law and procedure"],
        "notes": [
            TREATY + "BiH is bound by succession, notified on 16 July 1993 " + UNTC.format(2) + "; that page shows no reservation of BiH and no declaration under čl. 14 "
            "(individual complaints). Aneks I tač. 6 of its Constitution lists the convention among the agreements applied in BiH, as 'o uklanjanju svih oblika rasne "
            "diskriminacije'. (MH-2871)",
            TRANSLATION + YUGOSLAV.format("Službeni list SFRJ 31/67, Međunarodni ugovori 6/67"),
            "Wording that differs from the English text (read in the copy of the Hong Kong government, cmab.gov.hk, 2026-12-29), kept as printed: the preamble dates the UNESCO "
            "convention 1969 (1960); čl. 5 d iii 'prava na narodnost' (nationality); čl. 14 st. 5 'ako ne dobije suglasnost organa' (failure to obtain satisfaction from the "
            "body); čl. 14 st. 7 a 'a da ne provjeri' (shall not consider a communication unless it has ascertained that remedies are exhausted); čl. 20 st. 1 'dvadeset "
            "dana' (ninety days).",
            "The amendment of 15 January 1992 to čl. 8 (the Committee's costs) is not in force (UN Treaty Collection, chapter IV-2-a, read 2026-12-29).",
            LEFT_OUT, LISTS]},
    OPCEDAW: {
        "title": "Fakultativni protokol uz Konvenciju o ukidanju svih oblika diskriminacije žena",
        "url": ISSUE.format(5, 2002), "file": "issue.pdf", "pages": (4, 6), "articles": 21, "gazette": MU + "5/02",
        "domains": ["Constitutional law and elections", "Equality and non-discrimination"],
        "published": ("5/02", "2002-05-28"), "number": "Broj 01-485/02", "glase": "Tekst Protokola u prijevodu glasi", "issue": "MH-2936",
        "head": "Odluka o ratifikaciji (Predsjedništvo BiH, broj 01-485/02, 19. marta 2002. godine)",
        "notes": [
            TREATY + "Entry 'odluka' is the Presidency's ratification decision of 19 March 2002 (consent of the Parliamentary Assembly 33/02 of 7 March 2002, Međunarodni ugovori "
            "3/02, title only read). Signed on 7 September 2000, ratification deposited on 4 September 2002 " + UNTC.format("8-b") + ", so the protocol binds BiH since 4 December "
            "2002 (čl. 16 st. 2). That page shows no declaration of BiH under čl. 10, so the inquiry procedure of čl. 8 and 9 applies to it too. (MH-2936)",
            "The convention it belongs to is state/konvencija-o-ukidanju-svih-oblika-diskriminacije-zena.",
            "Source: Bosnian edition (the first) in the free PDF of the whole issue, item 36, pp. 162-164; its text layer is in the old YU font. " + SET +
            " Among the slips kept: 'ovirn protokolom' (čl. 6 st. 1), 'država članica' without a hyphen in čl. 5 st. 1 and čl. 8 st. 2.",
            "Wording that differs from the English text (read in the copy of the University of Minnesota, hrlibrary.umn.edu, 2026-12-29), kept as printed: preamble 'Međunarodni pakt' (the "
            "Covenants, plural); čl. 6 st. 2 'pravne lijekove … koje može osigurati' (the remedy that may have been provided); čl. 19 st. 2 'saopćenje podneseno u skladu sa članom 2.' "
            "(communication, elsewhere 'predstavka').", LISTS]},
}
SPLIT = [("stu pa ", "stupa ", {OPAC: 8, OPSC: 5, OPCAT: 5, OPCEDAW: 4})]
FIXES = {
    CRC: [("drugih; ili (b) radi", "drugih; ili\\n(b) radi", 1), ("članice ili (b) u međunarodnom", "članice ili\\n(b) u međunarodnom", 1)],
    OPAC: [("min i mum", "minimum", 2), ("sta tus", "status", 1), ("in stru ment", "instrument", 1)],
    OPSC: [("min i mum", "minimum", 1), ("instru ment", "instrument", 1), ("administra tivne", "administrativne", 1)],
    OPCAT: [("or gan ", "organ ", 1), ("sta tus", "status", 1), ("pe riod", "period", 1), ("in stru ment", "instrument", 1)],
    CAT: [("rješenja; ii. ako", "rješenja;\\nii. ako", 1)],
    OPCEDAW: [("in stance", "instance", 1), ("instru ment", "instrument", 1)],
    OPIC: [], CERD: [],
}
HEAD = re.compile(r"(?:Član|ČLAN) (\d+)\.?")
PART = re.compile(r"DIO [IVX]+( - .+)?")
POINT = re.compile(r"(\([a-z]+\)|[ivx]+\)|[a-c]\.) \S")
MEMBER = re.compile(r"\b(držav\w*) ?- ?(članic)", re.I)


def mission(raw: bytes, slug: str) -> list[dict]:
    """A convention from the UN Mission's PDF, whose lines are its paragraphs."""
    lines = [re.sub(r"^(DIO [IVX]+)\.$", r"\1", line) for line in pdf_text.pdf_lines(raw, fetch_act.ARTICLE)]
    if slug == CRC:
        assert lines.count("Član 41.") == 2 and "Član 40." not in lines
        lines[lines.index("Član 41.")] = "Član 40."
        lines = lines[:next(i for i, p in enumerate(lines) if p.startswith("U potvrdu čega"))]
    one = lines.index("DIO I")
    recitals: list[str] = []
    for line in lines[lines.index("Države članice ove konvencije,"):one]:
        if recitals and OPEN_END.search(recitals[-1]):
            recitals[-1] = pdf_text.join(recitals[-1], line)
        else:
            recitals.append(line)
    return [{"article": "preambula", "paragraphs": recitals}] + articles(lines[one:])


def unwrapped(lines: list[str]) -> list[str]:
    """The lines with the words divided at a line end made whole; the hyphen of 'država-članica', 'djeca-žrtve' stays."""
    out: list[str] = []
    for line in lines:
        if out and re.search(r"\w ?-$", out[-1]):
            last = re.sub(r" ?-$", "", out[-1])
            compound = re.search(r"\b(držav\w*|djec\w|djetet\w)$", last, re.I) and re.match(r"članic|žrt", line)
            out[-1] = last + ("-" if compound else "") + line
        else:
            out.append(line)
    return out


def protocol(lines: list[str]) -> list[dict]:
    """Preamble and articles of a protocol set in wrapped lines; a title in capitals under "ČLAN N" is the article's heading."""
    out: list[dict] = [{"article": "preambula", "paragraphs": []}]
    part: list[str] = []
    title = False       # whether lines in capitals are a title
    count = 1
    for line in lines:
        text = out[-1]["paragraphs"]
        if m := HEAD.fullmatch(line):
            out.append({"article": f"čl. {m[1]}"} | ({"part": " – ".join(part)} if part else {}) | {"heading": "", "paragraphs": []})
            title, count = True, 1
        elif PART.fullmatch(line):
            part, title = [line], True
            out.append({"article": "", "paragraphs": []})
        elif title and line == line.upper():
            if out[-1]["article"]:
                out[-1]["heading"] = (out[-1]["heading"] + " " + line).strip()
            else:
                part[1:] = [" ".join([*part[1:], line])]
        elif out[-1]["article"] == "preambula":
            # A recital ends with a comma, but not every line that does ends a recital: the next one opens with a capital letter.
            if text and not (text[-1].endswith(",") and line[0].isupper() and RECITAL.match(line)):
                text[-1] += " " + line
            else:
                text.append(line)
        else:
            title = False
            if line.startswith(f"{count}. ") and (count > 1 or not text):
                text.append(line)
                count += 1
            elif text and POINT.match(line):
                text[-1] += "\n" + line
            elif text:
                text[-1] += " " + line
            else:
                text.append(line)
    return [{k: v for k, v in e.items() if v != ""} for e in out if e["article"]]


RECITAL = re.compile(r"(Podst|Ponov|Uznemirene|Osuđujući|Konstatirajući|Smatrajući|Uvjerene|Pozdravljajući|Podsjećajući|Naglašavajući|Imajući|Potvrđujući|Svjesne|Saglasile|Ozbiljno|Duboko|"
                     r"Priznajući|Zabrinute|Vjerujući|Ohrabrene|Pridajući|Sporazumjele|Shvaćajući|Dogovorile|Napominjući)")


def gazette(raw: bytes, act: dict) -> list[dict]:
    """The ratification decision and the protocol in its čl. 2."""
    lines = [re.sub(r"\s+", " ", line.text).strip() for page in lines_of(raw, act, 0.15 if act["gazette"].endswith("2/18") else 0.08) for line in page]
    spaced = re.compile(r"S L U Ž B E N I|M E Đ U N A R O D N I|СЛУЖБЕНИ ГЛАСНИК")
    lines = [line for line in lines if not RUNNING.match(line) and not spaced.search(line)]
    lines = [re.sub(r"(?<![\w.])l(?=[.,]| ovog)", "1", line) for line in lines]
    lines = [re.sub(r"^Član (\d) \.$", r"Član \1.", line) for line in lines]
    lines = [MEMBER.sub(r"\1-\2", line) for line in unwrapped(lines)]
    number = next(i for i, line in enumerate(lines) if line == act["number"])
    at = max(i for i in range(number) if lines[i] == act["glase"])
    start = max(i for i in range(at) if lines[i].startswith("Na osnovu člana V"))
    three = max(i for i in range(number) if lines[i] == "Član 3.")
    body = lines[next(i for i in range(at, three) if re.match(r"Države.* ovog", lines[i])):three]
    return [decision(act["head"], lines[start:at], "Na osnovu člana V", lines[three + 1:number], act["glase"])] + protocol(body)


def build(slug: str, offline: bool, got: dict[str, bytes]) -> list[str]:
    act = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    (folder / "raw").mkdir(parents=True, exist_ok=True)
    raw = folder / "raw" / act["file"]
    if not offline:
        if act["url"] not in got:
            got[act["url"]] = fetch_act.download(act["url"])[0]
        raw.write_bytes(got[act["url"]])
    entries = gazette(raw.read_bytes(), act) if "pages" in act else mission(raw.read_bytes(), slug)
    text = "\n".join(json.dumps(e, ensure_ascii=False) for e in entries) + "\n"
    problems = []
    for old, new, times in FIXES[slug] + [(o, n, t[slug]) for o, n, t in SPLIT if slug in t]:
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
    if "published" in act:
        meta["published"] = {"issue": "Međunarodni ugovori " + act["published"][0], "date": act["published"][1],
                             "source": f"the header of the issue's pages (sluzbenilist.ba PDF, {act.get('issue', 'MH-2871')})"}
    meta["notes"] = act["notes"]
    meta |= {k: old_meta[k] for k in ("norms_partial",) if k in old_meta}
    meta_file.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    (folder / "articles.jsonl").write_text(text, encoding="utf8")
    domains = {"domains": act["domains"], "reviewed_in": act.get("issue", "MH-2871")}
    (folder / "domains.json").write_text(json.dumps(domains, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"corpus/state/{slug}: {len(entries)} entries, {len(numbers)} articles, {len(problems)} problems")
    return problems


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", action="append", choices=list(ACTS), metavar="SLUG", help="only this act (repeatable)")
    args = parser.parse_args()
    got: dict[str, bytes] = {}
    problems = [p for slug in args.only or ACTS for p in build(slug, args.offline, got)]
    print("\n".join(problems))
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
