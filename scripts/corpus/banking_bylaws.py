#!/usr/bin/env python3
"""Ingests implementing bylaws of the banking and AML laws (roadmap phase 4, banking and AML sweep, stage 1b; MH-118).

  python3 scripts/corpus/banking_bylaws.py [--offline] [--only KEY]

  state-aml-rulebook  Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti
                      (Council of Ministers, Službeni glasnik BiH 8/26): the act page on sluzbenilist.ba.
  state-aml-npo       Uputstvo o primjeni ciljanih i proporcionalnih mjera prema rizičnim neprofitnim organizacijama …
                      (Council of Ministers, 35/26): the act page on sluzbenilist.ba.
  fbih-licence        Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke
                      (Agencija za bankarstvo FBiH, Službene novine Federacije BiH 90/17): the Agency's PDF (fba.ba).
  fbih-related        Odluka o uslovima i ograničenjima u obavljanju poslova s licima u posebnom odnosu s bankom i obavezi
                      banke o obavještavanju Agencije … (89/24): the Agency's PDF.
  rs-aml              Одлука о управљању ризиком од прања новца и финансирања терористичких активности (Агенција за
                      банкарство Републике Српске, Službeni glasnik Republike Srpske 22/24): the Agency's PDF (abrs.ba).
  rs-licence          Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају
                      дјелатност у Републици Српској (96/25), with its amendment 18/26 applied: the Agency's PDFs.
  rs-related          Одлука о пословању банака са лицима у посебном односу са банком (109/24), with its amendment 115/24
                      (a scan with no text layer, transcribed from a rendering) applied: the Agency's PDFs.

  Part 2 (MH-321):
  fbih-governance     Odluka o sistemu internog upravljanja u banci (39/21), with 35/25 applied: the Agency's PDFs.
  fbih-supervision    Odluka o superviziji banaka i postupcima Agencije za bankarstvo FBiH (90/17), with 94/21 and 35/25.
  fbih-aml            Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti (79/24): the
                      Agency's PDF is a 25-page scan; the text is the hand transcription in scripts/corpus/transcribed/.
  fbih-credit-risk    Odluka o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka (100/25): tables
                      and formulas written a row or formula per line (replace_lines).
  rs-governance       Одлука о систему управљања у банци (62/21), with 26/22 and 35/23 (scans, transcribed) and 106/25.
  rs-credit-risk      Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака (50/26): tables parsed
                      row by row ("tables"), the diagram and formula written out.
  rs-supervision      Одлука о начину провођења надзора банака и предузимању мјера надзора (96/25).

  Part 3 (MH-322):
  fbih-capital        Odluka o izračunavanju kapitala banke (98/23) with its Ispravka 13/24: 22 tables and 16 formulas
                      written a row or formula per line (scripts/corpus/fbih_capital.py); Prilog I and II as entries.
  fbih-large-exposures  Odluka o velikim izloženostima (98/25).

  Part 4 (MH-323):
  rs-capital          Одлука о израчунавању капитала банака (6/24) with 70/26 (a scan, transcribed): 22 tables and 14 formula
                      blocks written a row or formula per line (scripts/corpus/rs_capital.py); Prilog 1 and 2 as entries.
  rs-large-exposures  Одлука о великим изложеностима (106/25) with 103/26 (a scan, transcribed).

  MH-1877:
  fbih-exchange-offices  Odluka o minimalnim standardima za obavljanje mjenjačkih poslova (95/13), with 103/18 applied.

  MH-324:
  fbih-board-consents  Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno
                      imenovanje članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti (90/17); two
                      articles printed "Član 10." kept as published.

  MH-1882:
  fbih-bank-reports   Odluka o izvještajima koje banka dostavlja Agenciji za bankarstvo … u nadzorne i statističke svrhe
                      (89/24), with 98/25 and 91/26 applied.

  MH-3128 (scripts/corpus/fbih_bank_risk.py):
  fbih-liquidity, fbih-interest-risk, fbih-currency-risk, fbih-icaap, fbih-srep, fbih-systemic-buffers, fbih-systemic-banks,
  fbih-banking-groups   Eight decisions on banks' risks, capital assessment, supervisory review, systemic buffers and groups.

Scope and choice: corpus/sources/, 'Banking and AML bylaws (MH-118)', lists the bylaws found in the act lists of the
three gazettes and which were left for MH-321. Brčko District has no banking or AML bylaws of its own: its
Zakon o bankama leaves licensing and supervision to the two entity banking agencies (čl. 2, 9), whose decisions apply to
the banks they licensed, and AML is a state matter.

Texts: the state acts from their free act pages on sluzbenilist.ba (as procurement_bylaws.py). The FBiH and RS banking
agencies' decisions are published in Službene novine FBiH and Službeni glasnik Republike Srpske, whose act texts need a
subscription; the agencies post each decision as adopted by their Management Board (Upravni odbor / Управни одбор), PDFs
with a text layer, which are taken (not compared with the gazette page). The build is procurement.build_act (rank
"bylaw"); amending acts are applied by amend.py (scripts/corpus/amendments/<jurisdiction>-<slug>.json), every inserted
text looked up in the amending act. Forms, annexes and questionnaires printed after the signature are not ingested.
--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import re
import ssl
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import fbih_bank_risk  # noqa: E402
import fbih_capital  # noqa: E402
import labour_bylaws  # noqa: E402
import procurement  # noqa: E402
import rs_capital  # noqa: E402
from fetch_act import ARTICLE, USER_AGENT  # noqa: E402

SL = "https://www.sluzbenilist.ba/page/akt/"
FBA = "https://www.fba.ba"
ABRS = "https://abrs.ba/wp-content/uploads/"
BIH_TOC = "act list of the issue on sluzbenilist.ba (gazette_toc.py, MH-118)"
FBIH_TOC = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-118)"
RS_TOC = "issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, MH-118)"

SL_SOURCE = ("Text: the act page of Službeni glasnik BiH {} on sluzbenilist.ba (free HTML). The page's hidden note 'Ovaj akt "
             "nije unešen na bosanskom jeziku.' is part of the page template, not of the act; the Latin text the page shows "
             "is the one taken.")
STATE_SCOPE = ("A state bylaw of the state Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti 13/24 "
               "(corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti), which binds the "
               "obliged entities of the whole country (čl. 5): it applies in FBiH, RS and Brčko District too.")
STATE_TOC = ("Amendments: the act lists of Službeni glasnik BiH 2024–2026 (gazette_toc.py --match PRANJ --match TERORIST, "
             "read 2026-12-15, MH-118) list no act amending this one. Issues whose page lists no act and whose PDF was not "
             "conclusive are not covered: 2024/001, 030, 045, 076; 2025/019, 027, 055, 061, 080; 2026/001, 005.")
FBA_SOURCE = ("Text: the Agency's PDF of the decision as adopted by its Upravni odbor (fba.ba, 'Podzakonski akti - Banke', "
              "{}; text layer, Bosnian), not the gazette page: Službene novine Federacije BiH has no free act text. Not "
              "compared with the gazette.")
FBA_SCOPE = ("Decision of the Upravni odbor of the Agencija za bankarstvo Federacije Bosne i Hercegovine (Zakon o Agenciji za "
             "bankarstvo FBiH 75/17 čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c). It binds banks with their seat in FBiH that "
             "hold the Agency's licence; banks licensed in FBiH that work in Brčko District are supervised by the Agency "
             "under the entity law (Brčko Zakon o bankama čl. 9).")
FBA_TOC = ("Amendments: the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py, issuing body Agencija za "
           "bankarstvo FBiH, read 2026-12-15, MH-118) list {}.")
FBIH_TOC_321 = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-321)"
RS_TOC_321 = ("issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, "
              "MH-321)")
FBA_TOC_321 = ("Amendments: the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py, issuing body Agencija za "
               "bankarstvo FBiH, read 2026-12-15, MH-118 and MH-321; issues 2018/090, 2019/059, 2019/061, 2022/004 and "
               "2022/005 list no act and were not conclusive) list {}.")
ABRS_TOC_321 = ("Amendments: the tables of contents of Službeni glasnik Republike Srpske 2019–2026 (gazette_toc.py --gazette "
                "rs, issuing body Агенција за банкарство Републике Српске, read 2026-12-15, MH-321; issues 2020/113, "
                "2021/003, 2022/116, 2024/074 and 2024/104 list no act and were not conclusive) list {}; the Agency's page "
                "lists the same.")
ABRS_SOURCE = ("Text: the Agency's PDF of the decision as adopted by its Управни одбор (abrs.ba, 'Подзаконски акти - Банке', "
               "{}; text layer, Cyrillic), not the gazette page: Službeni glasnik Republike Srpske has no free act text. "
               "Not compared with the gazette.")
ABRS_SCOPE = ("Decision of the Управни одбор of the Агенција за банкарство Републике Српске (Zakon o Agenciji za bankarstvo "
              "Republike Srpske 59/13, 4/17 čl. 5 st. 1 tač. b, čl. 20 st. 2 tač. b, čl. 37). It binds banks with their "
              "seat in RS that hold the Agency's licence (and, where it says so, organisational parts of banks from FBiH "
              "and Brčko District).")
ABRS_TOC = ("Amendments: the tables of contents of Službeni glasnik Republike Srpske 2013–2026 (gazette_toc.py --gazette rs, "
            "issuing body Агенција за банкарство Републике Српске, read 2026-12-15, MH-118) list {}; the Agency's page "
            "lists the same.")

# A numbered section title on a line of its own right above an article heading (or above another such title):
# "1. Дозвола за рад банке", "1.1. Издавање дозволе за рад банке", "6.1.2. Документација …" (RS licensing decision).
SECTION = re.compile(r"^(\d+(?:\.\d+)*) ?\.\s+\S")   # "3.1 . Mинимaлнe …" (RS credit risk decision, MH-321)
# The start of a paragraph or list item ("iii. …": a sub-item, FBiH credit risk decision čl. 7, MH-321; "aaaa)" after
# "zzz)", FBiH capital decision čl. 2, MH-322); any other line
# inside a paragraph continues the line above (see agency_fix).
MARKER = re.compile(r"^(\(\d+\)|\d+\)|\d+(\.\d+)*\.\s|[a-zа-шђјљњћџ]{1,4}\)|[ivx]{1,4}\.\s|[-–•]\s?|„|\")")


# www.fba.ba sends its server certificate without the intermediate (Sectigo Public Server Authentication CA DV R36), so a
# strict client cannot verify it (MH-118). The intermediate is fetched from the URL the certificate itself names
# (Authority Information Access) and added to the system's roots: verification stays on.
FBA_INTERMEDIATE = "http://crt.sectigo.com/SectigoPublicServerAuthenticationCADVR36.crt"


def fetch(url: str) -> bytes:
    context = ssl.create_default_context()
    if url.startswith(FBA):
        with urllib.request.urlopen(FBA_INTERMEDIATE, timeout=60) as response:
            context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180, context=context) as response:
        return response.read()


# The amending acts are downloaded by labour_bylaws.apply_amendments, which calls labour_bylaws.fetch: route it here so
# the FBiH Agency's amending decisions on fba.ba are verified with the intermediate too (MH-321).
labour_bylaws.fetch = fetch


def source(act: dict, offline: bool) -> bytes:
    path = procurement.folder(act) / "raw" / "source.pdf"
    if not offline:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_bytes(fetch(act["url"]))
    return path.read_bytes()


def transcribed(act: dict) -> tuple[list[str], list[str]]:
    """The lines of a transcription in scripts/corpus/transcribed/ (format in its header): pages joined, '+CONT+'
    lines appended to the line above, [[uncertain]] readings unbracketed and listed in a note."""
    path = Path(__file__).resolve().parent / "transcribed" / act["transcription"]
    lines, uncertain, page = [], [], 0
    for line in path.read_text(encoding="utf8").split("\n"):
        if not line.strip() or line.startswith("#"):
            continue
        if line.startswith("=== str. "):
            page = int(line.split()[2])
            continue
        if line.startswith("+CONT+ "):
            lines[-1] += " " + line[len("+CONT+ "):]
        else:
            lines.append(line)
        for m in re.finditer(r"\[\[(.*?)\]\]", line):
            uncertain.append(f"page {page}: '{m.group(1)}' in '…{line[max(0, m.start() - 40):m.start()]}[[{m.group(1)}]]…'")
    lines = [re.sub(r"\[\[(.*?)\]\]", r"\1", line) for line in lines]
    notes = [f"The Agency's PDF is a scan with no text layer ({page} pages); the text was transcribed by hand from pdf.js "
             f"renderings, zoomed where the scan is damaged (scripts/corpus/transcribed/{act['transcription']}, one line "
             "per paragraph, list item or title, page by page). Spelling slips of the printed text are kept as printed; "
             "letters broken by speckle noise are read as the printed word they show."]
    if uncertain:
        notes.append("Readings the scan leaves uncertain (a narrow vertical strip of the scan wipes out single letters; "
                     "each is the only reading that fits the sentence): " + "; ".join(uncertain) + ".")
    return lines, notes


def agency_read(act: dict, offline: bool) -> tuple[list[str], list[str]]:
    """The decision's lines from the agency's PDF; scanned pages put in from their transcription ("insert": the
    transcribed lines go right before the line that starts with "before"); numbered section titles lifted out
    ("sections": True), to be put back into "section" by agency_fix."""
    raw = source(act, offline)
    notes = []
    if act.get("transcription"):   # a scan with no text layer, transcribed by hand from a rendering (MH-321)
        lines, notes = transcribed(act)
    else:
        lines = labour_bylaws.text_lines(act, raw)
    if act.get("insert"):
        before, page, text = act["insert"]
        hits = [i for i, line in enumerate(lines) if line.startswith(before)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: insert point {before!r} found {len(hits)} times")
        lines[hits[0]:hits[0]] = text
        notes.append(f"Page {page} of the PDF is a scan with no text layer; it was rendered (pdf.js) and transcribed by "
                     f"hand ({len(text)} lines, from {text[0][:40]!r} to {text[-1][:40]!r}; TRANSCRIBED_* in "
                     f"scripts/corpus/banking_bylaws.py).")
    for first in act.get("joins_division", []):   # a division title printed on two lines
        hits = [i for i, line in enumerate(lines[:-1]) if line == first]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: division line {first!r} found {len(hits)} times")
        lines[hits[0]:hits[0] + 2] = [lines[hits[0]] + " " + lines[hits[0] + 1]]
        notes.append(f"The division title {lines[hits[0]]!r} is printed on two lines; joined.")
    if act.get("join_preamble"):   # the enacting sentence, which the PDF breaks over lines: one paragraph (MH-321)
        first = next(i for i, line in enumerate(lines) if line.startswith(act["start"]))
        title = next(i for i in range(first, len(lines)) if lines[i].startswith(act["drop"][0][0]))
        if title - first > 1:
            notes.append(f"The enacting sentence is broken over {title - first} lines in the PDF; joined into one.")
        lines[first:title] = [" ".join(lines[first:title])]
    items = []
    for item in act.get("split_before", []):   # a list item the layout step ran into the line above (MH-322)
        hits = [i for i, line in enumerate(lines) if f" {item}" in line]
        if len(hits) != 1 or lines[hits[0]].count(f" {item}") != 1:
            raise SystemExit(f"{act['slug']}: split_before {item!r} found {len(hits)} times")
        k = lines[hits[0]].index(f" {item}")
        lines[hits[0]:hits[0] + 1] = [lines[hits[0]][:k], lines[hits[0]][k + 1:]]
        items.append(item.split()[0])
    if items:
        notes.append("These list items start a line of their own in the PDF, but the text layer runs each into the line "
                     "above; split off: " + ", ".join(items) + ".")
    for repl in act.get("replace_lines", []):   # formulas and tables the text layer scatters, as written in the recipe
        if repl.get("after"):   # the replaced lines start right after this line (a formula's stray glyphs; MH-322)
            first = [i + 1 for i, line in enumerate(lines) if line.startswith(repl["after"])]
        elif repl.get("exact"):   # the whole line ("Табела 1", not "Табела 10"; MH-323)
            first = [i for i, line in enumerate(lines) if line == repl["first"]]
        else:
            first = [i for i, line in enumerate(lines) if line.startswith(repl["first"])]
        if repl.get("earliest"):   # tables with the same header row: the first one still unreplaced
            first = first[:1]
        if len(first) != 1:
            raise SystemExit(f"{act['slug']}: replace_lines start {repl.get('first', repl.get('after'))!r} found "
                             f"{len(first)} times")
        if repl.get("at_count"):   # the last line is checked where the count puts it (its words recur above; MH-322)
            end = first[0] + repl["count"] - 1
            last = end if end < len(lines) and lines[end].startswith(repl["last"]) else None
        else:
            last = next((i for i in range(first[0], len(lines)) if lines[i].startswith(repl["last"])), None)
        if last is None or last - first[0] + 1 != repl["count"]:
            raise SystemExit(f"{act['slug']}: replace_lines {repl.get('first', repl.get('after'))!r}: {repl['count']} lines expected, "
                             f"{None if last is None else last - first[0] + 1} found")
        lines[first[0]:last + 1] = repl["lines"]
        notes.append(repl["why"])
    for table in act.get("tables", []):   # a table whose cells the text layer gives line by line (MH-321)
        starts = [i for i, line in enumerate(lines)
                  if (line == table["first"] if table.get("exact") else line.startswith(table["first"]))]
        if not starts:
            raise SystemExit(f"{act['slug']}: table header {table['first']!r} not found")
        i = starts[0] + table["header_lines"]
        rows = [" | ".join(table["header"])]
        while len(rows) <= table["rows"]:
            one = re.match(r"^(\d+\.) (.+) (\d+(?:,\d+)?%?)$", lines[i])
            if one:
                rows.append(f"{one.group(1)} | {one.group(2)} | {one.group(3)}")
                i += 1
            elif re.fullmatch(r"\d+\.", lines[i]) and re.fullmatch(r"\d+(?:,\d+)?%?", lines[i + 2]):
                rows.append(f"{lines[i]} | {lines[i + 1]} | {lines[i + 2]}")
                i += 3
            else:
                raise SystemExit(f"{act['slug']}: {table['where']}: unreadable row {lines[i]!r}")
            if not rows[-1].startswith(f"{len(rows) - 1}. "):
                raise SystemExit(f"{act['slug']}: {table['where']}: row {rows[-1]!r} out of order")
        lines[starts[0]:i] = rows
        notes.append(f"{table['where']}: the text layer gives the table's cells on separate lines; each row is kept as one "
                     f"line, its cells joined by ' | ', the header row first ({table['rows']} rows).")
    if act.get("mend") or act.get("rating_tables"):   # MH-3128
        lines, more = fbih_bank_risk.mend(act, lines)
        notes += more
    for line in list(lines):   # "Минималне стопе … Члaн 24." ("Члaн" with a Latin "a"): the title and the article
        hit = re.fullmatch(r"(?:(.+) )?(Чл[aа]н) (\d+)\.", line)   # heading on one line
        if act.get("cyrillic_headings") and hit and (hit.group(1) or hit.group(2) != "Члан"):
            k = lines.index(line)
            lines[k:k + 1] = ([hit.group(1)] if hit.group(1) else []) + [f"Члан {hit.group(3)}."]
            notes.append(f"'{line}': " + ("the article's title is printed on the line of its heading; split, and "
                                          if hit.group(1) else "") + ("'Члaн' is typed with a Latin 'a'; the heading "
                                                                      "is read as 'Члан'." if hit.group(2) != "Члан"
                                                                      else "the heading kept."))
    for first in act.get("append_lines", []):   # a line the PDF starts with "(7) i (8) …", a reference, not a paragraph
        hits = [i for i, line in enumerate(lines) if i and line.startswith(first)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: append_lines {first!r} found {len(hits)} times")
        lines[hits[0] - 1:hits[0] + 1] = [lines[hits[0] - 1] + " " + lines[hits[0]]]
        notes.append(f"The line '{first} …' continues the sentence above it (a reference broken at the line end), not a "
                     "new paragraph; joined.")
    split = []
    for title in act.get("split_titles", []):   # an article's title printed on the line of its first sentence
        hits = [i for i, line in enumerate(lines) if i and ARTICLE.match(lines[i - 1]) and line.startswith(title + " ")]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: title {title!r} found {len(hits)} times under an article heading")
        lines[hits[0]:hits[0] + 1] = [title, lines[hits[0]][len(title) + 1:]]
        split.append(f"{lines[hits[0] - 1]} {title!r}")
    if split:
        notes.append("The PDF prints the title of these articles on the line of the article's first sentence; split off "
                     "as the article's heading: " + "; ".join(split) + ".")
    if act.get("sections") or act.get("subtitles"):
        out, pending, act["_sections"] = [], [], {}
        above = act.get("layout", {}).get("title_above")
        missing = [t for t in act.get("subtitles", []) if lines.count(t) != 1]
        if missing:
            raise SystemExit(f"{act['slug']}: subtitles not found exactly once: {missing}")
        for k, line in enumerate(lines):
            if line in act.get("subtitles", []) or (   # an unnumbered sub-title in capitals (MH-322)
                    act.get("sections") and SECTION.match(line) and len(line) < 320
                    and not line.rstrip().endswith((";", ",", ":", "."))):
                pending.append(line)
                continue
            heading = ARTICLE.match(line)
            if pending and above and not heading and k + 1 < len(lines) and ARTICLE.match(lines[k + 1]):
                heading = ARTICLE.match(lines[k + 1])   # the article's own title stands between (RS credit risk)
            if pending and heading:
                act["_sections"][f"čl. {heading.group(3)}{heading.group(4)}"] = pending
            elif pending:   # numbered lines not above an article: list items, put back
                out += pending
            pending = []
            out.append(line)
        lines = out
    act["_annexes"] = []
    for ident, heading, until in act.get("annexes", []):   # annexes after the signature, kept as entries (MH-322)
        first = [i for i, line in enumerate(lines) if line == heading]
        last = [len(lines)] if until is None else [i for i, line in enumerate(lines) if line.startswith(until)]   # None: to the end
        if len(first) != 1 or len(last) != 1 or last[0] <= first[0]:
            raise SystemExit(f"{act['slug']}: annex {heading!r} … {until!r} not found once")
        title = heading.split(" - ", 1)[1] if " - " in heading else heading.split(" ", 2)[2]   # "ПРИЛОГ 1. …" (MH-323)
        act["_annexes"].append((ident, title, lines[first[0] + 1:last[0]]))
    return lines, notes


def agency_fix(act: dict, articles: list[dict]) -> list[str]:
    """Section titles back into "section"; titles printed on the first line of the text split off; lines of one
    sentence that the PDF breaks joined."""
    notes = []
    if act.get("sections") or act.get("subtitles"):
        path: list[str] = []
        part = None
        # the top level may be "2.1." where the chapters are Roman numerals (FBiH governance decision, MH-321)
        top = min((SECTION.match(t).group(1).count(".") for ts in act["_sections"].values() for t in ts
                   if t not in act.get("subtitles", [])), default=0)
        for a in articles:
            if a.get("part") != part:   # a new chapter (ГЛАВА) starts its own sections
                path, part = [], a.get("part")
            for title in act["_sections"].get(a["article"], []):
                depth = 1 if title in act.get("subtitles", []) else SECTION.match(title).group(1).count(".") - top + 1
                path = path[:depth - 1] + [title]
            if path:
                a["section"] = " / ".join(path)
        if act.get("sections"):
            notes.append("Numbered section titles ('1. …', '1.1. …', '1.1.1. …') are recorded in 'section', the levels "
                         "joined by ' / '.")
        if act.get("subtitles"):
            notes.append("Sub-titles printed in capitals without a number under a numbered part (" + "; ".join(
                f"'{t}'" for t in act["subtitles"]) + ") are recorded in 'section' of the articles that follow them, "
                "up to the next sub-title or part.")
    if act.get("heading_from_preamble"):   # the title of the first article, read as a second preamble line
        ident, title = act["heading_from_preamble"]
        pre, a = articles[0], next(a for a in articles if a["article"] == ident)
        if pre["article"] != "preambula" or pre["paragraphs"][-1] != title or a.get("heading"):
            raise SystemExit(f"{act['slug']}: no title {title!r} at the end of the preamble")
        a["heading"] = pre["paragraphs"].pop()
        notes.append(f"The title of {ident} ({title!r}) stands between the enacting sentence and the article; kept as "
                     "its heading, not as part of the preamble.")
    for ident in act.get("title_below_in", []):   # one article printing its title below its heading, the rest above
        a = next(a for a in articles if a["article"] == ident)
        if a.get("heading") or MARKER.match(a["paragraphs"][0]) or a["paragraphs"][0].endswith("."):
            raise SystemExit(f"{act['slug']}: {ident} has no title line under its heading")
        a["heading"] = a["paragraphs"].pop(0)
        notes.append(f"{ident} prints its title ({a['heading']!r}) below 'Члан'/'Član', unlike the other articles; kept "
                     "as its heading.")
    for ident, title in act.get("merged_titles", {}).items():   # "čl. 10#2": the second article numbered 10 (MH-324)
        name, _, nth = ident.partition("#")
        a = [a for a in articles if a["article"] == name][int(nth or 1) - 1]
        first = a.get("heading") or a["paragraphs"][0]
        if not first.startswith(title + " "):
            raise SystemExit(f"{act['slug']}: {ident} does not start with the title {title!r}: {first[:60]!r}")
        rest = first[len(title) + 1:]
        if a.get("heading"):
            a["paragraphs"].insert(0, rest)
        else:
            a["paragraphs"][0] = rest
        a["heading"] = title
    if act.get("merged_titles"):
        notes.append("The PDF prints the title of " + ", ".join(
            re.sub(r"(.+)#2$", r"the second \1", i) for i in act["merged_titles"]) + " on the line of the article's "
                     "first sentence; split off as the article's heading.")
    for ident, heading, body in act.get("_annexes", []):
        articles.append({"article": ident, "heading": heading, "paragraphs": ["\n".join(body)]})
    if act.get("_annexes"):
        notes.append("Annexes printed after the signature kept as entries after the articles (" + ", ".join(
            f"'{i}': {h}" for i, h, _ in act["_annexes"]) + "), the heading after 'PRILOG … - ' as 'heading' and the "
            "text, a line per item, as one entry of 'paragraphs'.")
    joined = []
    for a in articles:
        for k, text in enumerate(a["paragraphs"]):
            out = []
            for line in text.split("\n"):
                if out and (line.startswith(tuple(act.get("join_also", []))) or (
                        not MARKER.match(line) and not (act.get("join_lower") and not line[:1].islower())
                        and not line.startswith(tuple(act.get("keep_lines", [])))
                        and " | " not in line)):   # a table row is never the end of the line above (MH-322)
                    joined.append(f"{a['article']}: {out[-1][-25:]!r} + {line[:25]!r}")
                    out[-1] += " " + line
                else:
                    out.append(line)
            a["paragraphs"][k] = "\n".join(out)
    if joined and act.get("join_lower"):
        notes.append(f"Lines of one sentence that the PDF breaks at a page end (a line inside a paragraph that starts "
                     f"with a lower-case letter, or one listed in the recipe's 'join_also') joined with a space ({len(joined)}×): " + "; ".join(joined) + ". Lines "
                     "that start with a capital letter and no paragraph or item number ('Međutim, …', 'Pri tome …') "
                     "are the act's own unnumbered sentences after a list and stay on their own line.")
    elif joined:
        notes.append(f"Lines of one sentence or item that the PDF breaks (a line inside a paragraph that starts no "
                     f"paragraph or list item) joined with a space ({len(joined)}×): " + "; ".join(joined) + ".")
    return notes


# UO-215/25 (Službeni glasnik Republike Srpske 96/25), page 36 of the Agency's PDF: a scan with no text layer (the other
# 35 pages and the annex have one). Transcribed from a pdf.js rendering, a line per paragraph or list item.
TRANSCRIBED_96_25_P36 = [
    "(3) Издавањем сагласности Агенције за спровођење добровољне ликвидације банке престаје да важи дозвола за рад банке.",
    "(4) О захтјеву из става 2. овог члана Агенција ће одлучити у року од 60 дана од дана пријема захтјева са комплетном "
    "документацијом.",
    "18. Услови и поступак издавања претходне сагласности за продају имовине и обавеза банке или спајање банке у "
    "принудној ликвидацији",
    "Члан 41.",
    "(1) Ликвидациони управник дужан је да прибави сагласност Агенције прије спровођења продаје дијела или цјелокупне "
    "имовине и обавеза или прије продаје или спајања банке.",
    "(2) Продаја и преузимање дијела или цјелокупне имовине и обавеза банке врши се без сагласности депонената, других "
    "повјерилаца и дужника банке.",
    "(3) У случају да ликвидациони управник предложи продају банке, Агенцији доставља:",
    "1) писани извјештај о пословању банке у ликвидацији,",
    "2) приједлог елабората о економској оправданости продаје и",
    "3) приједлог одлуке о продаји банке.",
    "(4) Банка или друго лице овлашћено за обављање тих послова које купује банку у ликвидацији дужно је, уз акте "
    "ликвидационог управника из става 3. овог члана, Агенцији доставити:",
    "1) одлуку надлежног органа управљања о куповини банке у ликвидацији и",
    "2) елаборат о економској оправданости куповине са финансијском процјеном предметног правног посла, са посебним "
    "освртом утицаја куповине на њену финансијску позицију (планирани биланс стања и биланс успјеха).",
    "(5) У случају да ликвидациони управник предложи припајање или спајање банке другој банци, примјењује се у "
    "потпуности поступак и достављају потребни акти наведени у одредбама ове одлуке које регулишу статусне промјене банке.",
    "(6) Рјешење по захтјеву ликвидационог управника за продају, припајање или спајање другој банци или другом лицу "
    "овлашћеном за обављање тих послова Агенција ће донијети у року од 60 дана од дана пријема захтјева са комплетном "
    "документацијом.",
    "ГЛАВА III",
    "ЗАВРШНЕ ОДРЕДБЕ",
    "Члан 42.",
    "Ступањем на снагу ове одлуке престаје да важи Одлука о условима и поступку издавања дозвола, одобрења и сагласности "
    "банкама које обављају дјелатност у Републици Српској бр. УО-358/17, од 28.12.2017. године, УО-318/22, од 21.03.2022. "
    "године, УО-377/22, од 15.11.2022. године и УО-423/23, од 06.04.2023. године („Службени гласник Републике Српске“, "
    "бр. 4/18, 26/22, 117/22 и 35/23).",
    "Члан 43.",
    "Ова одлука ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске.“",
]

# Službeni glasnik Republike Srpske 115/24 (UO-134/24 of 25 December 2024): the Agency posts it as a one-page scan with
# no text layer (Izm1OdlPoslBanLicaPosOdnosSaBankom.pdf). Transcribed from a pdf.js rendering.
TRANSCRIBED_115_24 = (
    "На основу члана 110. Закона о банкама Републике Српске („Службени гласник Републике Српске“, бр. 4/17, 19/18, 54/19 и "
    "63/24), члана 5. став 1. тачка б, члана 20. став 2. тачка б. и члана 37. Закона о Агенцији за банкарство Републике "
    "Српске („Службени гласник Републике Српске“, број 59/13 и 4/17), члана 6. став 1. тачка б. и члана 19. став 1. тачка "
    "б. Статута Агенције за банкарство Републике Српске („Службени гласник Републике Српске“, број 63/17), Управни одбор "
    "Агенције за банкарство Републике Српске, на 13. сједници одржаној дана 25.12.2024. године доноси\n"
    "ОДЛУКУ О ИЗМЈЕНИ ОДЛУКЕ О ПОСЛОВАЊУ БАНАКА СА ЛИЦИМА У ПОСЕБНОМ ОДНОСУ СА БАНКОМ\n"
    "Члан 1.\n"
    "У Одлуци о пословању банака са лицима у посебном односу са банком („Службени гласник Републике Српске“ број 109/24) "
    "члан 3. став 1. тачка 3. мијења се и гласи:\n"
    "„3) да банка може без претходног одобрења надзорног одбора обављати пословне трансакције по основу закљученог "
    "правног посла са лицем у посебном односу које не доводе до настанка изложености банке према том лицу у току једне "
    "године у укупном износу до 100.000,00 КМ ако је у питању физичко лице или 250.000,00 КМ ако је у питању правно лице.“\n"
    "Члан 2.\n"
    "Ова одлука ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске“.\n"
    "Број: УО-134/24\nДатум, 25.12.2024. год.\nПРЕДСЈЕДНИК УПРАВНОГ ОДБОРА\nДејан Кустурић"
)

# Odluka o upravljanju kreditnim rizikom … (Službene novine FBiH 100/25): its tables, the diagram of čl. 27 st. 2 and two
# formulas, which the text layer scatters over several lines, written out a row per line (cells joined by " | "); the
# formulas linearised (MH-321). The rows were read against pdf.js renderings of pages 23–25 and 27 (Tabela 4 rows 1–5, on page 26, from the text
# layer only) and the formulas against pages 19 and 29.
FBIH_CR_TABLE_1 = [
    'R.br. | Dani kašnjenja | Minimalni očekivani kreditni gubitak',
    '1. | do 180 dana | 15%',
    '2. | od 181 do 270 dana | 25%',
    '3. | od 271 do 365 dana | 40%',
    '4. | od 366 do 730 dana | 60%',
    '5. | od 731 do 1460 dana | 80%',
    '6. | preko 1460 dana | 100%',
]
FBIH_CR_TABLE_2 = [
    'R.br. | Dani kašnjenja | Minimalni očekivani kreditni gubitak',
    '1. | do 180 dana | 15%',
    '2. | od 181 do 270 dana | 45%',
    '3. | od 271 do 365 dana | 75%',
    '4. | od 366 do 456 dana | 85%',
    '5. | preko 456 dana | 100%',
]
FBIH_CR_TABLE_3 = [
    'R.br. | Dani kašnjenja | Minimalni očekivani kreditni gubitak',
    '1. | nema kašnjenja u materijalno značajnom iznosu | 0,5%',
    '2. | do 30 dana | 2%',
    '3. | od 31 do 60 dana | 5%',
    '4. | od 61 do 90 dana | 10%',
    '5. | od 91 do 120 dana | 15%',
    '6. | od 121 do 180 dana | 50%',
    '7. | od 181 do 365 dana | 75%',
    '8. | preko 365 dana | 100%',
]
FBIH_CR_TABLE_4 = [
    'R.br. | Vrsta prihvatlјivog kolaterala | Korektivni faktor (%)',
    '1. | Stambene nekretnine - stan | 20',
    '2. | Stambene nekretnine - kuća | 30',
    '3. | Stambene nekretnine - ostale nekretnine koje se ne koriste u stambene svrhe (vikendice, apartmani i sl.) | 40',
    '4. | Poslovne nekretnine - poslovni prostor | 40',
    '5. | Poslovne nekretnine - skladišno-industrijski objekti (fabrike, skladišta, polјoprivredni objekti i sl.) | 50',
    '6. | Poslovne nekretnine - uslužni objekti (hotel i sl.) | 40',
    '7. | Građevinsko zemlјište | 40',
    '8. | Polјoprivredno zemlјište | 50',
    '9. | Pokretna imovina – građevinsko - proizvodne mašine koje se koriste za specifičnu namjenu | 90',
    '10. | Pokretna imovina - građevinsko-proizvodne mašine koje mogu imati širu namjenu | 70',
    '11. | Pokretna imovina - putnička vozila | 60',
    '12. | Pokretna imovina - teretna vozila | 70',
]
FBIH_CR_DIAGRAM = [
    "Izloženost koja nije osigurana prihvatljivim kolateralom | Očekivani gubici u skladu sa Tabelom 2 ovog člana",
    "Izloženost koja je djelimično osigurana prihvatljivim kolateralom | Neosigurani dio | Očekivani gubici u skladu sa "
    "Tabelom 2 ovog člana",
    "Izloženost koja je djelimično osigurana prihvatljivim kolateralom | Osigurani dio | Očekivani gubici u skladu sa "
    "Tabelom 1 ovog člana",
    "Izloženost koja je u cijelosti osigurana prihvatljivim kolateralom | Očekivani gubici u skladu sa Tabelom 1 ovog člana",
]
FBIH_CR_VMAX = [
    'Vmax = Med(Vavg_{i=1}^{n}) × ∑T_{n(d-12,d0)}',
    'gdje je:',
    'Vmax - ukupna maksimalno prihvatljiva tržišna vrijednost instrumenta',
    'n(d-12,d0) – broj dana u periodu između datuma odobrenja kredita (d0) i datuma koji je 12 mjeseci (365 dana) prije datuma odobrenja (d-12) za koje je tokom jednog dana napravljena barem jedna transakcija instrumentom na berzi',
    'Vavg_{i=1}^{n} – prosječna dnevna vrijednost transakcije koja se računa kao iznos prometa ostvarenog na berzi u toku jednog dana podijeljen broj transakcija obavljenih tokom istog dana',
    'Med(Vavg_{i=1}^{n}) – medijan prosječnih dnevnih vrijednosti transakcija u periodu između datuma odobrenja kredita (d0) i datuma koji je 12 mjeseci (365 dana) prije datuma odobrenja (d-12)',
    '∑T_{n(d-12,d0)} – ukupan broj transakcija trgovine instrumentom obavljenim putem berze u periodu između datuma odobrenja kredita (d0) i datuma koji je 12 mjeseci (365 dana) prije datuma odobrenja (d-12).',
]
RS_CR_DIAGRAM = [
    "Изложеност која није обезбијеђена прихватљивим колатералом | Очекивани губици у складу са Табелом 2 овог члана",
    "Изложеност која је дјелимично обезбијеђена прихватљивим колатералом | Необезбијеђени дио | Очекивани губици у "
    "складу са Табелом 2 овог члана",
    "Изложеност која је дјелимично обезбијеђена прихватљивим колатералом | Обезбијеђени дио | Очекивани губици у складу "
    "са Табелом 1 овог члана",
    "Изложеност која је у цијелости обезбијеђена прихватљивим колатералом | Очекивани губици у складу са Табелом 1 овог "
    "члана",
]
TABLE_NOTE = ("{}: the text layer gives the table's cells on separate lines; each row is kept as one line, its cells joined "
              "by ' | ', the header row first.")

# Službeni glasnik Republike Srpske 26/22 (УО-320/22 of 21 March 2022) and 35/23 (УО-418/23 of 6 April 2023): the
# Agency posts both as scans with no text layer (Izm1OdlSistUpravljUBanci.pdf, one page; Izm2OdlSistUpravljUBanci.pdf, two
# pages). Transcribed from pdf.js renderings (MH-321), a line per paragraph or item; the preambles are left out.
TRANSCRIBED_26_22 = (
    "ОДЛУКУ О ИЗМЈЕНАМА И ДОПУНИ ОДЛУКЕ О СИСТЕМУ УПРАВЉАЊА У БАНЦИ\n"
    "Члан 1.\n"
    "У Одлуци о систему управљања у банци („Службени гласник Републике Српске”, број 62/21), у члану 2. став 1. тачка "
    "29. реченица „Обрачунски период је најмање једна година.”, брише се.\n"
    "Члан 2.\n"
    "(1) У члану 49. иза става 2. додаје се нови став 3. гласи:\n"
    "„Варијабилне накнаде додјељују се на крају обрачунског периода. Обрачунски период за идентификоване запослене "
    "износи најмање годину дана. Када се оцјена успјешности односи на вишегодишњи период, обрачунски периоди се могу "
    "преклапати (нпр. на начин да нови вишегодишњи период почиње сваке године).“\n"
    "(2) Досадашњи ставови 3-5 постају ставови 4-6.\n"
    "Члан 3.\n"
    "Ова одлука ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске”.\n"
    "Број: УО-320/22\nДана: 21.03.2022. год.\nПРЕДСЈЕДНИК УПРАВНОГ ОДБОРА\nБратољуб Радуловић"
)
TRANSCRIBED_35_23 = (
    "ОДЛУКУ О ИЗМЈЕНИ И ДОПУНИ ОДЛУКЕ О СИСТЕМУ УПРАВЉАЊА У БАНЦИ\n"
    "Члан 1.\n"
    "У Одлуци о систему управљања у банци („Службени гласник Републике Српске“ бр. 62/21 и 26/22) иза члана 22. додаје "
    "се нови члан 22а. који гласи:\n"
    "„(1) Банка је дужна да одговарајућим интерним актима посебно уреди процес доношења, односно измјена њених аката "
    "којима се уређују накнаде које наплаћује за пружање услуга плаћања (у даљем тексту: тарифа), а нарочито слиједеће:\n"
    "1) процес доношења одлуке о измјени тарифе, као и сва питања која банка узима у обзир прије доношења одлуке о "
    "измјени тарифе;\n"
    "2) механизам формирања цијена за пружање услуга садржаних у тарифи;\n"
    "3) начин (методологију) на који се спроводи анализа оправданости планиране измјене тарифе;\n"
    "4) начин на који се провјерава усклађеност намјераване измјене тарифе с релевантним прописима.\n"
    "(2) Измјеном тарифе из става 1. овог члана, сматра се свака измјена важеће тарифе у складу с којом би банка "
    "наплаћивала већу накнаду за пружање услуга плаћања у односу на накнаду коју за те услуге наплаћује у складу с "
    "важећом тарифом, односно свако увођење нових накнада у односу на накнаде које су утврђене важећом тарифом.\n"
    "(3) Под услугама плаћања, у смислу овог члана, подразумијевају се све услуге плаћања у смислу закона којима се "
    "уређују те услуге, без обзира на то да ли се те услуге пружају на основу оквирног уговора о услугама плаћања или "
    "уговора о једнократној платној трансакцији у смислу тих закона, као и друге услуге које се кориснику услуга "
    "плаћања пружају у вези с платним рачуном, односно у оквиру пакета услуга повезаних с тим рачуном (нпр. обавјештења "
    "о иницираним или извршеним платним трансакцијама, промјена персонализованих сигурносних елемената платног "
    "инструмента, провјера стања на рачунима и сл.).\n"
    "(4) Банка је дужна да, прије измјене тарифе, у складу са актима из става 1. овог члана, предузме сљедеће радње:\n"
    "1) да спроведе детаљну анализу планиране измјене тарифе која минимално треба да садржи: упоредни преглед тарифе "
    "прије и послије намјераване измјене, начин обавјештења корисника услуге плаћања о намјераваној измјени тарифе, "
    "процјену оправданости планиране измјене тарифе са прецизираним разлозима за повећања важећих цијена, коришћене "
    "механизме формирања увећаних цијена, исказану детаљну структуру трошкова по врстама и промјене тих трошкова због "
    "којих банка предлаже измјену тарифе (нпр. промјена трошкова у вези са учешћем у платним системима, односно у вези "
    "са учешћем у картичним системима плаћања у смислу закона којим се уређују међубанкарске накнаде и посебна правила "
    "пословања код платних трансакција на основу платних картица), као и процјену утицаја измјена тарифе на "
    "профитабилност банке;\n"
    "2) да обезбиједи у писаној форми образложено мишљење контролне функције праћења усклађености пословања о "
    "усклађености те измјене са релевантним прописима и интерним актима банке.\n"
    "(5) Прије доношења одлуке о измјени тарифе, банка је дужна узети у обзир резултате анализе, као и мишљење "
    "контролне функције праћења усклађености пословања из става 4. овог члана.\n"
    "(6) Банка је дужна да обавијести Агенцију о измјени тарифе најкасније 45 дана прије планираног усвајања те измјене "
    "и да јој уз то обавјештење достави анализу и податке, као и мишљење контролне функције праћења усклађености "
    "пословања из става 4. овог члана (у даљем тексту: документација).\n"
    "(7) Рок из става 6. овог члана рачуна се од достављања уредне документације.\n"
    "(8) Ако је по обавјештењу из става 6. овог члана затражила допуну документације, Агенција може одредити "
    "одговарајући рок прије чијег истека банка не може доставити допуњену документацију.\n"
    "(9) Рок из става 8. овог члана не може бити дужи од шест мјесеци.“\n"
    "Члан 2.\n"
    "У члану 82. став 7. мијења се и гласи:\n"
    "„Банка је дужна обезбиједити да је члан органа управљања банке упознат са очекивањима банке везаним за временску "
    "расположивост. Банка је дужна документовати да је члан органа управљања банке спреман и у могућности да посвети "
    "довољно времена обављању своје функције.“\n"
    "Члан 3.\n"
    "Ова одлука ступа на снагу осмог дана од објављивања у „Службеном гласнику Републике Српске“.\n"
    "Број: УО-418/23\nДатум, 06.04.2023. год.\nПРЕДСЈЕДНИК УПРАВНОГ ОДБОРА\nБратољуб Радуловић"
)

# Odluka o velikim izloženostima (Službene novine FBiH 98/25), čl. 11 st. 3, Tabela 1 (page 9 of the Agency's PDF), read on a
# pdf.js rendering (MH-322).
# УО-289/26 (Službeni glasnik Republike Srpske 70/26), the Agency's PDF: a 2-page scan with no text layer. Transcribed from
# pdf.js renderings (MH-323), a line per paragraph, list item or title.
TRANSCRIBED_70_26 = (
    "На основу чл. 37. и 291а. Закона о банкама Републике Српске („Службени гласник Републике Српске“, бр. 04/17, "
    "19/18, 54/19, 63/24 и 45/25), чл. 5. став 1. тачка б, 20. став 2. тачка б. и 37. Закона о Агенцији за банкарство "
    "Републике Српске („Службени гласник Републике Српске“, бр. 59/13 и 04/17), те чл. 6. став 1. тачка б. и 19. "
    "тачка б. Статута Агенције за банкарство Републике Српске („Службени гласник Републике Српске“, број 63/17), "
    "Управни одбор Агенције за банкарство Републике Српске, на 28. сједници одржаној дана 21.07.2026. године, д о н о с и\n"
    "ОДЛУКА О ИЗМЈЕНАМА И ДОПУНАМА ОДЛУКЕ О ИЗРАЧУНАВАЊУ КАПИТАЛА БАНАКА\n"
    "Члан 1.\n"
    "У Одлуци о израчунавању капитала банака број: УО-45/23 од 26.12.2023. године („Службени гласник Републике "
    "Српске“, број 06/24) у члану 5. у ставу 1. послије ријечи и броја: „регулаторног капитала из члана 31. ове "
    "одлуке“ додају се ријечи и број: „и захтјева за одбитке када се примјењује консолидација из члана 14. ове одлуке“.\n"
    "Члан 2.\n"
    "У члану 16. у ставу 2. у тачки 16) послије ријечи: „губитака“ брише се тачка и додаје ријеч: „и“.\n"
    "Послије тачке 16) додаје се нова тачка 17) која гласи:\n"
    "„17) одредбе којима се уређују инструменти захтијевају да ће по доношењу одлуке Агенције о спровођењу отписа и "
    "конверзије у складу са Законом, бити извршен отпис главнице инструмента или да ће инструмент бити конвертован у "
    "инструменте редовног основног капитала.“\n"
    "Члан 3.\n"
    "У члану 17. у ставу 1. у тачки 1), у ставу 2. и у ставу 5. у тачки 1) број: „7,687%“ замјењује се бројем: "
    "„6,435%“.\n"
    "Члан 4.\n"
    "У члану 22. у ставу 2. у тачки 13) послије ријечи: „губитака“ брише се тачка и додаје ријеч: „и“. Послије тачке "
    "13) додаје се нова тачка 14) која гласи:\n"
    "„14) одредбе којима се уређују инструменти захтијевају да ће по доношењу одлуке Агенције о спровођењу отписа и "
    "конверзије у складу са Законом, бити извршен отпис главнице инструмента или да ће инструмент бити конвертован у "
    "инструменте редовног основног капитала.“\n"
    "Члан 5.\n"
    "(1) У члану 38. став 1. мијења се и гласи:\n"
    "„(1) Поступајући у складу са чланом 32. ове одлуке и прописаним захтјевима у вези са одступањем за мали обим "
    "пословања из књиге трговања из члана 39. ове одлуке, банка мора у сваком тренутку испуњавати сљедеће капиталне "
    "захтјеве:\n"
    "1) стопу редовног основног капитала од 5,65%,\n"
    "2) стопу основног капитала од 7,5%,\n"
    "3) стопу регулаторног капитала од 10%,\n"
    "4) стопу финансијске полуге од 5%.“\n"
    "(2) У члану 38. у ставу 4. у тачки 2) број: „8,33“ замјењује се бројем: „10“.\n"
    "Члан 6.\n"
    "У члану 44. у ст. 2. и 3. број: „6,75%“ замјењује се бројем: „5,65%“.\n"
    "Члан 7.\n"
    "У члану 45. став 4. мијења се и гласи:\n"
    "„(4) Примјена захтјева из става 3. т. 1-3. овог члана прописује се посебним актима.“\n"
    "Члан 8.\n"
    "У члану 46. иза става 10. додаје се нови став 11. који гласи:\n"
    "„(11) Сматра се да банка не испуњава захтјеве за комбиновани заштитни слој ако износ и квалитет регулаторног "
    "капитала којим банка располаже није довољан за истовремено испуњавање захтјева за комбиновани заштитни слој и "
    "захтјева из члана 38. став 1. т. 1-3. ове одлуке увећане за додатне капиталне захтјеве након поступка надзорног "
    "прегледа и оцјене банака.“\n"
    "Члан 9.\n"
    "У члану 103. у ставу 3. у Табели 14. у реду „5-15“ број: „12“ замјењује се бројем: „10“.\n"
    "Члан 10.\n"
    "У чл. 134. и 135. те члану 141. у ставу 2. број: „12%“ замјењује се бројем: „10%“.\n"
    "Члан 11.\n"
    "Ова одлука ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске“, а примјењује се "
    "од 31. децембра 2026. године.\n"
    "Број: УО-289/26\nДатум, 21.07.2026. год.\nПРЕДСЈЕДНИК УПРАВНОГ ОДБОРА\nДејан Кустурић"
)
# УО-304/26 (Službeni glasnik Republike Srpske 103/26), the Agency's PDF: a 4-page scan with no text layer. Transcribed from
# pdf.js renderings (MH-323), a line per paragraph, list item or title; italics ('према доле', 'према горе') not marked.
TRANSCRIBED_103_26 = (
    "На основу члана 109. Закона о банкама Републике Српске („Службени гласник Републике Српске“, бр. 4/17, 19/18, "
    "54/19, 63/24 и 45/25), чл. 5. став 1. тачка б, 20. став 2. тачка б. и 37. Закона о Агенцији за банкарство "
    "Републике Српске („Службени гласник Републике Српске“, бр. 59/13 и 4/17), те чл. 6. став 1. тачка б. и 19. став "
    "1. тачка б. Статута Агенције за банкарство Републике Српске („Службени гласник Републике Српске“, број 63/17), "
    "Управни одбор Агенције за банкарство Републике Српске, на 30. сједници, одржаној дана 02.11.2026. године, д о н о с и\n"
    "О Д Л У К У О ИЗМЈЕНАМА И ДОПУНАМА ОДЛУКЕ О ВЕЛИКИМ ИЗЛОЖЕНОСТИМА\n"
    "Члан 1.\n"
    "(1) У Одлуци о великим изложеностима број УО-223/25, од 03.12.2025. године („Службени гласник Републике Српске“, "
    "број 106/25) у члану 2. став 1. тачка 2. мијења се и гласи:\n"
    "„2) Група повезаних лица (клијената) – у складу са чланом 2. став 1. тачка 24. Закона о банкама Републике Српске "
    "и одредбама ове одлуке.“\n"
    "(2) У члану 2. став 1. иза тачке 7. додаје се нова тачка 8. која гласи:\n"
    "„8) Субјекти банкарства у сјени су субјекти:\n"
    "1. који нуде или обављају једну или више активности које одговарају банкарским активностима, односно имају "
    "карактер банкарских активности из члана 3. став 1. т. 1–3, 5, 7. и 9–12. Закона о банкама Републике Српске, као "
    "и друге услуге или активности које укључују трансформацију доспијећа, трансформацију ликвидности, финансијску "
    "полугу или пренос кредитног ризика, а који нису предмет одговарајућег регулаторног и бонитетног надзора у складу "
    "са прописима који се примјењују у Републици Српској и Босни и Херцеговини, односно у Европској унији или трећој "
    "земљи чији је регулаторни и надзорни оквир приближно једнак оном који се примјењује у Европској унији,\n"
    "2. који су инвестициони фондови ако су основани и послују као фондови новчаног тржишта,\n"
    "3. који су алтернативни инвестициони фондови, ако је испуњен један од сљедећих услова:\n"
    "- алтернативни инвестициони фонд је основан и послује као фонд новчаног тржишта,\n"
    "- алтернативни инвестициони фонд у значајној мјери користи финансијску полугу,\n"
    "- алтернативном инвестиционом фонду није забрањено да у оквиру редовног пословања одобрава кредите или да за "
    "властити рачун стиче изложености по основу кредитирања трећих лица на основу његових правила пословања или "
    "оснивачких аката.“\n"
    "Члан 2.\n"
    "Послије члана 3. додају се називи чланова и нови чл. 3а, 3б. и 3ц, који гласе:\n"
    "„Формирање групе повезаних лица\n"
    "Члан 3а.\n"
    "(1) Процес формирања групе повезаних лица врши се у складу са чланом 2. став 1. тачка 24. Закона о банкама "
    "Републике Српске, а по основу контроле/контролног учешћа и по основу међусобне, односно економске или финансијске "
    "повезаности.\n"
    "(2) Банка је дужна прво идентификовати групе повезаних лица по основу контроле/контролног учешћа и по основу "
    "међусобне, односно економске или финансијске повезаности, те потом утврдити требају ли претходно идентификоване "
    "групе повезаних лица бити и саме повезане у групу повезаних лица.\n"
    "(3) Када су лица која су дио различитих група над којима постоји контрола, међусобно повезана путем економске или "
    "финансијске повезаности, сва лица за која постоји пренос ризика требају бити сврстана у једну групу повезаних "
    "лица.\n"
    "(4) Везано за примјену става 3. овог члана, треба претпоставити пренос ризика према доле када је лице које је "
    "економски или финансијски зависно уједно и матично лице, те ће финансијске потешкоће датог лица вјероватно имати "
    "директан утицај и на сва лица под његовом контролом.\n"
    "(5) Везано за примјену става 3. овог члана, пренос ризика према горе на лица која контролишу економски или "
    "финансијски зависно лице треба претпоставити само када је лице које контролише друго лице такође економски или "
    "финансијски повезано са лицем на основу којег је формирана економска повезаност између двије групе формиране по "
    "основу контроле.\n"
    "(6) Банка треба формирати групу повезаних лица када су два или више њених клијената повезана по основу контроле "
    "са истим лицем или су економски или финансијски зависна од истог лица, чак и ако то лице није клијент банке.\n"
    "(7) Банка формира групу повезаних лица по основу контроле/контролног учешћа и по основу међусобне, односно "
    "економске или финансијске повезаности без обзира на то јесу ли изложености тих лица изузета из ограничења "
    "великих изложености у складу са чланом 11. ове одлуке.\n"
    "(8) Независно од дефиниције групе повезаних лица из члана 2. став 1. тачка 24. подт. 1. и 2. Закона о банкама "
    "Републике Српске, када Савјет министара Босне и Херцеговине, Влада Републике Српске, Влада Федерације Босне и "
    "Херцеговине, Влада Брчко Дистрикта Босне и Херцеговине и централне владе других земаља имају контролно "
    "учешће/контролу у правном лицу или су међусобно повезани са једним или више физичких или правних лица, група "
    "сваког од горе побројаних субјеката коју чине сва физичка или правна лица у којима они у складу са подтачком 1. "
    "наведеном у овом ставу имају контролно учешће или су у складу са подтачком 2. наведеном у овом ставу међусобно "
    "повезани са њима не мора се сматрати групом повезаних лица. Умјесто тога, постојање групе повезаних лица "
    "утврђује се појединачно за Савјет министара Босне и Херцеговине, Владу Републике Српске, Владу Федерације Босне "
    "и Херцеговине, Владу Брчко Дистрикта Босне и Херцеговине и централне владе других земаља са другим физичким или "
    "правним лицима и може се процјењивати одвојено за свако наведено лице у којем они у складу са подтачком 1. "
    "наведеном у овом ставу имају контролно учешће или са којим су у складу са подтачком 2. наведеном у овом ставу "
    "међусобно повезани и за сва физичка и правна лица у којима наведени субјекти у складу са подтачком 1. наведеном "
    "у овом ставу имају контролно учешће или који су у складу са подтачком 2. наведеном у овом ставу међусобно "
    "повезани са тим лицима.\n"
    "(9) Банка није у обавези да формира групу повезаних лица по основу контроле или међусобне повезаности (економске "
    "или финансијске) када може детаљно документовати релевантне околности које указују на то да не постоји један "
    "ризик упркос постојању односа контроле или међусобне повезаности међу лицима (нпр. правно лице је потпуно "
    "одвојено и не улази у стечајну масу, нема економске или финансијске међузависности, нема могућности трансфера "
    "средстава ни међусобних гаранција и лице је правно и финансијски изоловано од других лица и сл.).\n"
    "(10) Примјена става 9. овог члана предвиђена је у изузетним случајевима и потребно је одобрење наведеног изузетка "
    "од стране управе банке, а по унапријед утврђеним процедурама прописаним интерним актима банке.\n"
    "Групе повезаних лица по основу контроле/контролног учешћа\n"
    "Члан 3б.\n"
    "(1) Банка примјењује поступак формирања групе повезаних лица по основу контроле/контролног учешћа у складу са "
    "чланом 2. ставом 1. тачком 24. подтачком 1. Закона о банкама Републике Српске која, ако се не докаже другачије, "
    "представљају један ризик за банку.\n"
    "(2) Приликом примјене става 1. овог члана у обзир се узимају и додатни показатељи контроле/контролног учешћа, а "
    "који укључују минимално сљедеће:\n"
    "1) физичко или правно лице има право или могућност одлучивања о стратегији или усмјеравању дјелатности другог "
    "лица,\n"
    "2) физичко или правно лице има право или могућност одлучивања о кључним трансакцијама другог лица, укључујући "
    "пренос добити или губитка и\n"
    "3) физичко или правно лице има право или могућност координације управљања једног или више правних лица.\n"
    "(3) Банка претпоставља однос контроле/контролног учешћа између матичног правног лица и његових зависних правних "
    "лица који чине групу и за која се сачињавају консолидовани финансијски извјештаји у складу са прописима којима се "
    "уређују рачуноводство и ревизија.\n"
    "(4) Изузетно од става 3. овог члана, банка формира групу повезаних лица по основу контроле/контролног учешћа "
    "између матичног правног лица и његових зависних правних лица који чине групу и ако та правна лица нису обухваћена "
    "консолидованим финансијским извјештајима, али су испуњени критеријуми постојања контроле/контролног учешћа и "
    "представљају један ризик за банку.\n"
    "Групе повезаних лица по основу међусобне повезаности\n"
    "Члан 3ц.\n"
    "(1) Банка примјењује поступак формирања групе повезаних лица по основу међусобне, односно економске или "
    "финансијске повезаности у складу са чланом 2. ставом 1. тачком 24. подтачком 2. Закона о банкама Републике "
    "Српске и за која се сматра да представљају један ризик за банку.\n"
    "(2) За потребе одређивања групе повезаних лица по основу економске или финансијске повезаности банка је дужна "
    "узети у обзир минимално сљедеће околности:\n"
    "1) када је 50% или више бруто примања или бруто трошкова једног лица (на годишњем нивоу) изведено из трансакција "
    "са другим лицем које није могуће благовремено замијенити без прекомјерних додатних трошкова,\n"
    "2) када је једно лице у потпуности или дјелимично гарантовало за изложеност другог лица или је на други начин "
    "одговорно, а изложеност је толико значајна да ће вјероватно наступити статус неизмирења обавеза даваоца гаранције "
    "ако наступи захтјев за наплату потраживања,\n"
    "3) када пословање лица (нпр. произвођача) зависи од једног или мањег броја добављача и потребно је дуже вријеме "
    "да се за њих нађе замјена, односно када је знатан дио резултата рада лица (нпр. произвођача) – робе/услуге "
    "намијењен једном или мањем броју купаца, а тај однос није могуће благовремено замијенити без прекомјерних "
    "додатних трошкова,\n"
    "4) када је очекивани извор средстава за отплату кредита два или више лица исти, а нити једно од тих лица нема "
    "други, довољно велики, независан извор прихода из којег би се кредит могао сервисирати и у цјелости отплатити, а "
    "очекивани извор прихода није могуће благовремено замијенити без прекомјерних додатних трошкова,\n"
    "5) када је вјероватно да ће финансијски проблеми једног лица изазвати потешкоће за друга лица у смислу потпуне и "
    "правовремене отплате обавеза,\n"
    "6) када је вјероватно да ће се несолвентност или статус неизмирења обавеза једног лица повезивати са "
    "несолвентношћу или статусом неизмирења обавеза других лица,\n"
    "7) друге ситуације гдје су лица правно или уговорно заједнички одговорна за обавезе према банци (нпр. дужник и "
    "судужник или дужник и дужников супружник/партнер),\n"
    "8) када се два или више других лица ослањају на исти извор за већину свог финансирања и у случају статуса "
    "неизмирења обавеза заједничког извора финансирања, којег није могуће благовремено замијенити без прекомјерних "
    "додатних трошкова, проблеми финансирања једног лица вјероватно ће се проширити на нека друга лица због "
    "једносмјерне или двосмјерне зависности од истог главног извора финансирања,\n"
    "9) када се значајан дио потраживања или обавеза једног лица односи на друго лице,\n"
    "10) када лица имају заједничке власнике, акционаре или управе. На примјер, хоризонталне групе гдје је једно "
    "друштво повезано с једним или више других друштава зато што сва она имају исту акционарску структуру без једног "
    "акционара који има контролу или зато што се њима заједно управља. То управљање може се заснивати на уговору "
    "склопљеном међу друштвима или на одредбама оснивачких аката или статута тих друштава или ако су руководилачка, "
    "управљачка или надзорна тијела друштва и једног или више других друштава састављена, у већем дијелу, од истих "
    "правних или физичких лица.\n"
    "(3) Када је клијент банке економски или финансијски зависан о више лица која нису међусобно зависна, банка треба "
    "формирати засебне групе повезаних лица.“\n"
    "Члан 3.\n"
    "У члану 6. у ставу 4. број: „300%“ замјењује се бројем: „350%“.\n"
    "Члан 4.\n"
    "(1) У члану 21. иза става 1. додаје се нови став 2. који гласи:\n"
    "„(2) Поред информација из става 1. овог члана, банка је дужна достављати информације о десет највећих "
    "изложености према субјектима банкарства у сјени, као и информацију о укупном износу изложености према субјектима "
    "банкарства у сјени.“\n"
    "(2) Досадашњи став 2. постаје став 3.\n"
    "Члан 5.\n"
    "(1) Ова одлука ступа на снагу осмог дана од дана објављивања у „Службеном гласнику Републике Српске“.\n"
    "(2) Члан 1. став 1. и члан 2. ове одлуке примјењује се од 31.12.2026. године.\n"
    "Број: УО-304/26\nДатум: 02.11.2026. год.\nПРЕДСЈЕДНИК УПРАВНОГ ОДБОРА\nДејан Кустурић"
)
FBIH_LE_TABLE_1 = [
    "Kolona 1: Prekoračenje ograničenja ( na osnovu postotka osnovnog kapitala) | Kolona 2: Faktori",
    "Do 40% | 200%",
    "Od 40% do 60% | 300%",
    "Od 60% do 80% | 400%",
    "Od 80% do 100% | 500%",
    "Od 100% do 250% | 600%",
    "Više od 250% | 900%",
]
FBIH_TOC_322 = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-322)"
FBIH_TOC_324 = "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-324)"

RS_TOC_323 = ("issue list and table of contents of Službeni glasnik Republike Srpske on online.slglasnik.org (gazette_toc.py, "
              "MH-323)")
ABRS_TOC_323 = ("Amendments: the tables of contents of Službeni glasnik Republike Srpske 2023–2026 (gazette_toc.py --gazette "
                "rs, issuing body Агенција за банкарство Републике Српске, read 2026-12-15, MH-323; issues 2024/074 and "
                "2024/104 list no act and were not conclusive) list {}; the Agency's page lists the same.")
RS_LE_TABLE_1 = [
    "Колона 1. Прекорачење ограничења (на основу процента основног капитала) | Колона 2. Фактори",
    "До 40% | 200%",
    "Од 40% до 60% | 300%",
    "Од 60% до 80% | 400%",
    "Од 80% до 100% | 500%",
    "Од 100% до 250% | 600%",
    "Више од 250% | 900%",
]

ACTS = {
    "state-aml-rulebook": {
        "jurisdiction": "state",
        "rank": "bylaw",
        "slug": "pravilnik-o-provodjenju-zakona-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
        "title": "Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih aktivnosti",
        "gazette": "Službeni glasnik BiH 8/26",
        "published": {"issue": "8/26", "date": "2026-02-03", "source": BIH_TOC},
        "url": SL + "dqohz4nh78h771NRZTYCg=",
        "start": "Na osnovu člana 17. i člana 22. stav 1. Zakona o Vijeću ministara",
        "end": "VM broj 216/25",
        "layout": {"preamble_start": "Na osnovu"},
        "amendments": [],
        "notes": [
            "Bylaw of the Council of Ministers of BiH (98th session, 29 December 2025, VM broj 216/25), on the proposal of "
            "the Ministry of Security, under Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti 13/24 "
            "čl. 101 st. 1; Službeni glasnik BiH 8/26 (3. 2. 2026); in force on the eighth day after publication (čl. 48). "
            + STATE_SCOPE,
            "It replaces the Pravilnik o provođenju Zakona o sprečavanju pranja novca i finansiranja terorističkih "
            "aktivnosti 41/15 (amended 24/23), adopted under the repealed law 47/14; see its final provisions.",
            SL_SOURCE.format("8/26"),
            STATE_TOC,
        ],
    },
    "state-aml-npo": {
        "jurisdiction": "state",
        "rank": "bylaw",
        "slug": "uputstvo-o-primjeni-ciljanih-i-proporcionalnih-mjera-prema-rizicnim-neprofitnim-organizacijama-s-ciljem-"
                "sprecavanja-zloupotrebe-neprofitnih-organizacija-za-finansiranje-teroristickih-aktivnosti",
        "title": "Uputstvo o primjeni ciljanih i proporcionalnih mjera prema rizičnim neprofitnim organizacijama s ciljem "
                 "sprečavanja zloupotrebe neprofitnih organizacija za finansiranje terorističkih aktivnosti",
        "gazette": "Službeni glasnik BiH 35/26",
        "published": {"issue": "35/26", "date": "2026-05-19", "source": BIH_TOC},
        "url": SL + "d3LQnldnmaU=",
        "start": "Na osnovu člana 84. stav (2) Zakona o sprečavanju pranja novca",
        "end": "VM broj 83/26",
        "layout": {"preamble_start": "Na osnovu"},
        "amendments": [],
        "notes": [
            "Instruction of the Council of Ministers of BiH (108th session, 15 April 2026, VM broj 83/26), on the proposal "
            "of the Ministry of Justice, under Zakon o sprečavanju pranja novca i finansiranja terorističkih aktivnosti "
            "13/24 čl. 84 st. 2; Službeni glasnik BiH 35/26 (19. 5. 2026); in force on the eighth day after publication "
            "(čl. 27). " + STATE_SCOPE,
            SL_SOURCE.format("35/26"),
            "Kept as printed: čl. 13 numbers its paragraphs (1), (3), (4), (5), (6) (no (2); point h) of st. (1) is "
            "followed by st. (3)), and čl. 19 (1), (2), (3), (3), (4), (5).",
            STATE_TOC,
        ],
    },
    "fbih-licence": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-banke",
        "title": "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke",
        "gazette": "Službene novine Federacije BiH 90/17",
        "published": {"issue": "90/17", "date": "2017-11-22", "source": FBIH_TOC},
        "url": FBA + "/images/banke_podzakonski_2/Odluka_Izdavanje_i_ukidanje_bankarske_dozvole_bos.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "start": "Na osnovu člana 5. stav (1) tačka h)",
        "end": "Broj: U.O.-10-2/17",
        "drop": [("ODLUKU", "A - OPĆE ODREDBE")],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "merged_titles": {"čl. 1": "Predmet odluke", "čl. 2": "Cilj odluke", "čl. 6": "Podnošenje zahtjeva",
                          "čl. 17": "Stavljanje van snage", "čl. 18": "Stupanje na snagu"},
        "amendments": [],
        "also": [FBA + "/bs/odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-"
                       "bankebr-sluzbene-novine-federacije-bih-br9017"],
        "notes": [
            "Adopted at the session of 8 November 2017 (broj U.O.-10-2/17) under Zakon o Agenciji za bankarstvo FBiH "
            "čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c and Zakon o bankama 27/17 čl. 10, 13 and 248; Službene novine "
            "Federacije BiH 90/17 (22. 11. 2017); in force on the eighth day after publication (čl. 18). It replaced the "
            "Uputstvo za licenciranje i druge saglasnosti (čl. 17). " + FBA_SCOPE,
            FBA_SOURCE.format("page of the decision, PDF /images/banke_podzakonski_2/Odluka_Izdavanje_i_ukidanje_"
                              "bankarske_dozvole_bos.pdf"),
            "Kept as printed: čl. 7 numbers its paragraphs (1), (3), (4); the list of st. (1) ends with point r) and "
            "st. (3) follows (no (2) in the PDF).",
            "The questionnaire for candidates (Prilog 1, 'Upitnik') printed after the signature is not ingested. "
            "'lј' and 'nј' are typed with the Cyrillic 'ј' in some words ('upravlјanje', 'obavlјanje'), as in the PDF; "
            "kept.",
            "Adopted under the Zakon o bankama as it stood in 27/17; the law was amended by 22/25 and 59/26 and this "
            "decision was not amended since: where it cites the law, read it with corpus/fbih/zakon-o-bankama.",
            FBA_TOC.format("no act amending or repealing this decision"),
        ],
    },
    "fbih-related": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-uslovima-i-ogranicenjima-u-obavljanju-poslova-s-licima-u-posebnom-odnosu-s-bankom-i-obavezi-"
                "banke-o-obavjestavanju-agencije-za-bankarstvo-federacije-bosne-i-hercegovine",
        "title": "Odluka o uslovima i ograničenjima u obavljanju poslova s licima u posebnom odnosu s bankom i obavezi "
                 "banke o obavještavanju Agencije za bankarstvo Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 89/24",
        "published": {"issue": "89/24", "date": "2024-11-13", "source": FBIH_TOC},
        "url": FBA + "/upload/docs/2_odluka_o_usl_i_ogr_lica_u_pos_odnosu_i_obav_obavj_bos_05_11_24_mZG.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "start": "Na osnovu čl. 93. i 129. Zakona o bankama",
        "end": "Broj: U.O.-29-04/24",
        "drop": [("ODLUKU", "I. OPĆE ODREDBE")],
        "layout": {"preamble_start": "Na osnovu"},
        "amendments": [],
        "also": [FBA + "/bs/odluka-o-uslovima-i-ogranicenjima-u-obavljanju-poslova-s-licima"],
        "notes": [
            "Adopted at the session of 5 November 2024 (broj U.O.-29-04/24) under Zakon o bankama 27/17 čl. 93 and 129; "
            "Službene novine Federacije BiH 89/24 (13. 11. 2024); in force on the eighth day after publication, applied "
            "from 31 December 2024 (čl. 8). On that day the Odluka o poslovanju banke sa licima u posebnom odnosu s bankom "
            "81/17 ceased to apply (čl. 7). " + FBA_SCOPE,
            FBA_SOURCE.format("PDF /upload/docs/2_odluka_o_usl_i_ogr_lica_u_pos_odnosu_i_obav_obavj_bos_05_11_24_mZG.pdf"),
            "Adopted under the Zakon o bankama as it stood in 27/17 (its preamble cites 27/17 only); the law was amended by "
            "22/25 and 59/26: read the decision's references to it (čl. 2 tač. v, čl. 30, 93, 129) with "
            "corpus/fbih/zakon-o-bankama.",
            FBA_TOC.format("no act amending or repealing this decision"),
        ],
    },
    "rs-aml": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
        "title": "Одлука о управљању ризиком од прања новца и финансирања терористичких активности",
        "gazette": "Službeni glasnik Republike Srpske 22/24",
        "published": {"issue": "22/24", "date": "2024-03-08", "source": RS_TOC},
        "url": ABRS + "2024/03/OdlUprRizSPNFTA.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "start": "На основу члана 5. став 1. тачка б",
        "end": "Број: УО-60/24",
        "drop": [("ОДЛУКУ", "1. Опште одредбе")],
        "layout": {"preamble_start": "На основу", "title_below": True},
        "amendments": [],
        "also": ["https://abrs.ba/o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti/"],
        "notes": [
            "Broj УО-60/24; Službeni glasnik Republike Srpske 22/24 (8. 3. 2024). " + ABRS_SCOPE + " It implements, for the obliged entities the Agency supervises (banks, microcredit "
            "organisations, leasing companies and others it names in čl. 3), the state Zakon o sprečavanju pranja novca i "
            "finansiranja terorističkih aktivnosti 13/24 (corpus/state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-"
            "teroristickih-aktivnosti), which makes the entity banking agencies supervisors (čl. 93 of that law).",
            ABRS_SOURCE.format("'О спречавању прања новца и финансирања терористичких активности', PDF "
                               "/wp-content/uploads/2024/03/OdlUprRizSPNFTA.pdf"),
            "Article 1 lists the decision's subjects as items '(1)' … '(5)' after an introductory sentence; the items are "
            "kept as printed, each its own entry of 'paragraphs' after the sentence (the splitter reads '(n)' as a "
            "paragraph number).",
            ABRS_TOC.format("no act amending or repealing this decision"),
        ],
    },
    "rs-licence": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-uslovima-i-postupku-izdavanja-dozvola-odobrenja-i-saglasnosti-bankama-koje-obavljaju-"
                "djelatnost-u-republici-srpskoj",
        "title": "Одлука о условима и поступку издавања дозвола, одобрења и сагласности банкама које обављају дјелатност "
                 "у Републици Српској",
        "gazette": "Službeni glasnik Republike Srpske 96/25, 18/26",
        "published": {"issue": "96/25", "date": "2025-11-07", "source": RS_TOC},
        "url": ABRS + "2025/11/UO215OdlSaglLicenciranje04112025.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "insert": ("Прилог 1.", 36, TRANSCRIBED_96_25_P36),
        "sections": True,
        "start": "На основу чл. 13, 15, 20",
        "end": "Прилог 1.",
        "drop": [("ОДЛУКУ", "ГЛАВА I")],
        "joins_division": ["ИЗДАВАЊЕ, ОДБИЈАЊЕ ИЗДАВАЊА И ОДУЗИМАЊЕ ДОЗВОЛА, ОДОБРЕЊА И"],
        "layout": {"preamble_start": "На основу"},
        "amendments": [
            {"act": "18/26", "file": "18-26.pdf", "url": ABRS + "2026/03/UO254Izm1OdlSaglLicenciranje25022026.pdf"},
        ],
        "also": ["https://abrs.ba/category/podzakonski-akti/pod-banke/izdavanje-dozvole-za-rad/"],
        "notes": [
            "Decision of the Agency's Управни одбор (21st session, 4 November 2025, broj УО-215/25) under Zakon o bankama "
            "Republike Srpske čl. 13, 15, 20 … 267; Službeni glasnik Republike Srpske 96/25 (7. 11. 2025); in force on the "
            "eighth day after publication (čl. 43). It replaced the decision of the same title 4/18, 26/22, 117/22, 35/23 "
            "(čl. 42). " + ABRS_SCOPE,
            ABRS_SOURCE.format("'О условима и поступку издавања дозвола, одобрења и сагласности банкама', PDFs "
                               "/wp-content/uploads/2025/11/UO215OdlSaglLicenciranje04112025.pdf and, for the amendment, "
                               "/2026/03/UO254Izm1OdlSaglLicenciranje25022026.pdf"),
            "The questionnaire (Прилог 1, 'Упитник') printed after the articles is not ingested. In the PDF it stands "
            "between čl. 40 and the scanned last page; the order of the text is kept as the act numbers it.",
            "Not an official consolidated text: the Одлука о измјенама … (УО-254/26 of 25 February 2026; Službeni glasnik "
            "Republike Srpske 18/26, 3. 3. 2026, the act list naming it among the Agency's acts of that issue; in force on "
            "the eighth day after publication, its čl. 3) applied by scripts/corpus/banking_bylaws.py (amend.py).",
            ABRS_TOC.format("only the amending decision 18/26"),
            "Not applied: the Одлука о измјенама … broj УО-324/26, Službeni glasnik Republike Srpske 125/26 (29. "
            "12. 2026; the issue's act list). This text may be out of date from that amendment's entry into "
            "force, a day not known; which articles it changes is not known either. Its text was on no free "
            "official source on 2027-01-01 (MH-3137; what was searched: corpus/sources/rs--finance.md).",
        ],
    },
    "rs-related": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-poslovanju-banaka-sa-licima-u-posebnom-odnosu-sa-bankom",
        "title": "Одлука о пословању банака са лицима у посебном односу са банком",
        "gazette": "Službeni glasnik Republike Srpske 109/24, 115/24",
        "published": {"issue": "109/24", "date": "2024-12-17", "source": RS_TOC},
        "url": ABRS + "2024/12/OdlPoslBanLicaPosOdnosSaBankom.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "start": "На основу члана 110. Закона о банкама",
        "end": "Број: УО-124/24",
        "drop": [("О Д Л У К У", "Предмет")],
        "layout": {"preamble_start": "На основу", "title_above": True},
        "heading_from_preamble": ("čl. 1", "Предмет"),
        "amendments": [
            {"act": "115/24", "file": "115-24.pdf", "url": ABRS + "2025/01/Izm1OdlPoslBanLicaPosOdnosSaBankom.pdf",
             "transcription": TRANSCRIBED_115_24},
        ],
        "also": ["https://abrs.ba/category/podzakonski-akti/pod-banke/"],
        "notes": [
            "Decision of the Agency's Управни одбор (broj УО-124/24 of 10 December 2024) under Zakon o bankama Republike "
            "Srpske čl. 110; Službeni glasnik Republike Srpske 109/24 (17. 12. 2024); in force on the eighth day after "
            "publication, applied from 31 December 2024; from then the decision of the same subject 15/18, 99/20 ceased to "
            "apply (čl. 5). " + ABRS_SCOPE,
            ABRS_SOURCE.format("'О пословању банака са лицима у посебном односу са банком', PDF "
                               "/wp-content/uploads/2024/12/OdlPoslBanLicaPosOdnosSaBankom.pdf"),
            "Not an official consolidated text: the Одлука о измјени … (УО-134/24 of 25 December 2024; Službeni glasnik "
            "Republike Srpske 115/24, 30. 12. 2024; in force on the eighth day after publication) applied by "
            "scripts/corpus/banking_bylaws.py (amend.py). The Agency posts it as a one-page scan with no text layer "
            "(/wp-content/uploads/2025/01/Izm1OdlPoslBanLicaPosOdnosSaBankom.pdf); it was rendered and transcribed "
            "(TRANSCRIBED_115_24), and the inserted text checked against that transcription.",
            "Reading of 115/24: its čl. 1 replaces 'члан 3. став 1. тачка 3.' as a whole ('мијења се и гласи') with a "
            "single point; so the old point 3 with its two sub-points (1. transactions up to 100.000,00 / 250.000,00 KM, "
            "2. co-financing contracts with a person in a special relationship) is replaced and the second sub-point is "
            "gone.",
            ABRS_TOC.format("only the amending decision 115/24"),
        ],
    },
    "rs-governance": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-sistemu-upravljanja-u-banci",
        "title": "Одлука о систему управљања у банци",
        "gazette": "Službeni glasnik Republike Srpske 62/21, 26/22, 35/23, 106/25",
        "published": {"issue": "62/21", "date": "2021-07-05", "source": RS_TOC_321},
        "url": ABRS + "2023/10/OdlSistUpravljUBanci.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "join_preamble": True,
        "sections": True,
        "cyrillic_headings": True,
        "replace_lines": [
            {"first": line, "last": line, "count": 1, "lines": parts,
             "why": "The numbered section title(s) and the title of the article below are printed on one line: "
                    + " | ".join(repr(p) for p in parts) + "; split."}
            for line, parts in (
                ("1. Опште одредбе Предмет одлуке", ["1. Опште одредбе", "Предмет одлуке"]),
                ("2. Систем управљања у банци 2.1. Општи захтјеви Систем управљања у банци",
                 ["2. Систем управљања у банци", "2.1. Општи захтјеви", "Систем управљања у банци"]),
                ("2.2. Организациона структура Општи захтјеви", ["2.2. Организациона структура", "Општи захтјеви"]),
                ("2.3. Систем управљања ризицима Општи захтјеви", ["2.3. Систем управљања ризицима", "Општи захтјеви"]),
                ("2.4. Систем унутрашњих контрола и контролне функције банке Општи захтјеви",
                 ["2.4. Систем унутрашњих контрола и контролне функције банке", "Општи захтјеви"]),
                ("2.5. Политике и праксе накнада 2.5.1. Доношење и примјена Политике накнада",
                 ["2.5. Политике и праксе накнада", "2.5.1. Доношење и примјена Политике накнада"]),
                ("3. Савјесно поступање чланова органа банке 3.1. Основна правила савјесног поступања Професионални и "
                 "етички стандарди", ["3. Савјесно поступање чланова органа банке",
                                      "3.1. Основна правила савјесног поступања", "Професионални и етички стандарди"]),
                ("4.1. Захтјеви за банку Примјена", ["4.1. Захтјеви за банку", "Примјена"]),
            )
        ],
        "start": "На основу члана 5. став 1. тачка. б, члана 20. став 2. тачка б. и члана 37.",
        "end": "Број: УО-233/21",
        "drop": [("ОДЛУКУ", "Предмет одлуке")],   # the section title above is lifted out first
        "heading_from_preamble": ("čl. 1", "Предмет одлуке"),
        "title_below_in": ["čl. 84"],
        "join_also": ["8. и 9. овог члана, цијени"],   # "ст." at a line end, the paragraph numbers on the next line
        "layout": {"preamble_start": "На основу", "title_above": True},
        "amendments": [
            {"act": "26/22", "file": "26-22.pdf", "url": ABRS + "2023/10/Izm1OdlSistUpravljUBanci.pdf",
             "transcription": TRANSCRIBED_26_22},
            {"act": "35/23", "file": "35-23.pdf", "url": ABRS + "2023/10/Izm2OdlSistUpravljUBanci.pdf",
             "transcription": TRANSCRIBED_35_23},
            {"act": "106/25", "file": "106-25.pdf", "url": ABRS + "2025/12/UO224Izm3OdlSistUpravljUBanci03122025.pdf"},
        ],
        "also": ["https://abrs.ba/o-sistemu-upravljanja-u-banci/"],
        "notes": [
            "Decision of the Agency's Управни одбор (broj УО-233/21 of 15 June 2021) under Zakon o Agenciji za "
            "bankarstvo Republike Srpske čl. 5 st. 1 tač. b, čl. 20 st. 2 tač. b, čl. 37 and Zakon o bankama Republike "
            "Srpske; Službeni glasnik Republike Srpske 62/21 (5. 7. 2021); in force on the eighth day after publication; "
            "banks to comply by 31 December 2021 (čl. 86). It replaced five decisions of 2017 (on risk management, "
            "internal controls, remuneration, conduct and assessment of board members; čl. 86 st. 2). " + ABRS_SCOPE,
            ABRS_SOURCE.format("'О систему управљања у банци', PDF /wp-content/uploads/2023/10/OdlSistUpravljUBanci.pdf; "
                               "the amending decisions /2023/10/Izm1OdlSistUpravljUBanci.pdf (26/22) and "
                               "/2023/10/Izm2OdlSistUpravljUBanci.pdf (35/23), both scans with no text layer, and "
                               "/2025/12/UO224Izm3OdlSistUpravljUBanci03122025.pdf (106/25, text layer)"),
            "Not ingested: Прилог 1 (Правила за управљање тржишним ризиком), Прилог 2 (… оперативним ризиком) and "
            "Прилог 3 (… осталим ризицима), printed after the signature; so 106/25 čl. 15, which changes a number in "
            "Прилог 1 st. 7 ('113.' to '117.'), is not applied. The questionnaire the Agency posts with the decision "
            "(Упитник за процјену подобности цјелокупног састава органа управљања, an Excel file) is not ingested.",
            "The text layer types some words with Latin letters that look like Cyrillic ones, as the Agency's file "
            "does; kept as in the file (MH-118 did the same).",
            "Not an official consolidated text: the Одлука о измјенама и допуни … (УО-320/22 of 21 March 2022; Službeni "
            "glasnik Republike Srpske 26/22), the Одлука о измјени и допуни … (УО-418/23 of 6 April 2023; 35/23) and the "
            "Одлука о измјенама и допунама … (УО-224/25 of 3 December 2025; 106/25), each in force on the eighth day "
            "after publication, applied by scripts/corpus/banking_bylaws.py (amend.py). 26/22 and 35/23 are scans; they "
            "were rendered and transcribed (TRANSCRIBED_26_22, TRANSCRIBED_35_23), and the inserted text checked against "
            "the transcriptions.",
            "Readings of the amendments: 26/22 čl. 1 deletes the sentence 'Обрачунски период је најмање једна година.', "
            "printed as its own line after čl. 2 st. 1 tač. 29; 26/22 čl. 2 quotes the new st. 3 of čl. 49 without its "
            "number, numbered (3) as its st. 2 renumbers the rest; 35/23 čl. 1 inserts 'члан 22а.' (id čl. 22a) with no "
            "title; 35/23 čl. 2 quotes the new čl. 82 st. 7 without its number, kept as (7); 106/25 čl. 7 st. 1 deletes "
            "'овим' in čl. 39 st. 6 tač. 11 ('у складу са законом'); 106/25 čl. 13 st. 3 deletes the 'и' right after "
            "'Политике накнада' in čl. 67 st. 12 tač. 1, where the new words go; 106/25 čl. 9 adds čl. 44 st. 7 as "
            "printed, its second sentence on a line of its own.",
            ABRS_TOC_321.format("26/22, 35/23 and 106/25 as the only acts amending this decision"),
        ],
    },
    "rs-credit-risk": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-upravljanju-kreditnim-rizikom-i-utvrdjivanju-ocekivanih-kreditnih-gubitaka",
        "title": "Одлука о управљању кредитним ризиком и утврђивању очекиваних кредитних губитака",
        "gazette": "Službeni glasnik Republike Srpske 50/26",
        "published": {"issue": "50/26", "date": "2026-06-05", "source": RS_TOC},
        "url": ABRS + "2026/06/UO274OdlUpravljanjeKreditnimRizikom27052026.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "sections": True,
        "cyrillic_headings": True,
        "join_preamble": True,
        "keep_lines": ["гдје је:"],
        "join_also": ["POCI имовини."],   # a page break before a word in Latin capitals
        "replace_lines": [
            {"first": "Do =", "last": "NPVo-NPVt NPVo", "count": 2, "lines": ["Do = (NPVo-NPVt) / NPVo"],
             "why": "čl. 21 st. 7: the formula is printed as a fraction (NPVo-NPVt over NPVo); written on one line as "
                    "'Do = (NPVo-NPVt) / NPVo', the parentheses and '/' standing for the fraction bar."},
            {"first": "Изложеност која није обезбијеђена прихватљивим колатералом", "last": "Изложеност која је у "
             "цијелости обезбијеђена", "count": 6, "lines": RS_CR_DIAGRAM,
             "why": "čl. 26 st. 2: the 'дијаграм' is a table with merged cells (the partly secured exposure split into "
                    "its unsecured and secured part, each with its loss rate); written as one line per case, the cells "
                    "joined by ' | ', a merged cell repeated on each row it spans (read on a pdf.js rendering of page "
                    "25)."},
        ],
        "tables": [
            {"where": "čl. 26 st. 1, Табела 1", "first": "Р. бр. Дaни кaшњeњa", "header_lines": 2, "rows": 6,
             "header": ["Р. бр.", "Дaни кaшњeњa", "Mинимaлни oчeкивaни крeдитни губитaк"]},
            {"where": "čl. 26 st. 1, Табела 2", "first": "Р. бр. Дaни кaшњeњa", "header_lines": 2, "rows": 5,
             "header": ["Р. бр.", "Дaни кaшњeњa", "Mинимaлни oчeкивaни крeдитни губитaк"]},
            {"where": "čl. 27 st. 1, Табела 3", "first": "Р. бр. Дaни кaшњeњa", "header_lines": 2, "rows": 8,
             "header": ["Р. бр.", "Дaни кaшњeњa", "Mинимaлни oчeкивaни крeдитни губитaк"]},
            {"where": "čl. 30 st. 4, Табела 4", "first": "Р. бр.", "exact": True, "header_lines": 3, "rows": 12,
             "header": ["Р. бр.", "Врста прихватљивог колатерала", "Корективни фактор (%)"]},
        ],
        "start": "На основу чл. 89. и 90. Закона о банкама Републике Српске",
        "end": "Број: УО-274/26",
        "drop": [("О Д Л У К У", "Предмет одлуке")],   # the section title above is lifted out first
        "heading_from_preamble": ("čl. 1", "Предмет одлуке"),
        "layout": {"preamble_start": "На основу", "title_above": True},
        "amendments": [],
        "also": ["https://abrs.ba/o-upravljanju-kreditnim-rizikom-i-utvrdjivanju-ocekivanih-kreditnih-gubitaka/"],
        "notes": [
            "Decision of the Agency's Управни одбор (broj УО-274/26 of 27 May 2026) under Zakon o bankama Republike "
            "Srpske čl. 89 and 90; Službeni glasnik Republike Srpske 50/26 (5. 6. 2026); in force on the eighth day after "
            "publication, applied from 1 July 2026 (čl. 35 st. 1). From then the decision of the same title 48/19, "
            "109/19, 73/21, 35/23, 101/23, 106/25 ceased to apply (čl. 35 st. 3). " + ABRS_SCOPE,
            ABRS_SOURCE.format("'О управљању кредитним ризиком и утврђивању очекиваних кредитних губитака', PDF "
                               "/wp-content/uploads/2026/06/UO274OdlUpravljanjeKreditnimRizikom27052026.pdf"),
            "Tables, the diagram and the formula are kept as printed in content (every word, number and symbol), only "
            "their layout is written on lines: see the notes below.",
            "Not ingested: ПРИЛОГ 1 ('Сигнали потенцијалног погоршања кредитног квалитета') printed after the signature.",
            "The text layer types many words with Latin letters that look like Cyrillic ones ('Taбeлa', 'дaнa'), as "
            "the Agency's file does; kept as in the file (MH-118 did the same).",
            ABRS_TOC_321.format("no act amending or repealing this decision"),
        ],
    },
    "rs-supervision": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-nacinu-provodjenja-nadzora-banaka-i-preduzimanju-mjera-nadzora",
        "title": "Одлука о начину провођења надзора банака и предузимању мјера надзора",
        "gazette": "Službeni glasnik Republike Srpske 96/25",
        "published": {"issue": "96/25", "date": "2025-11-07", "source": RS_TOC},
        "url": ABRS + "2025/11/UO204OdlNadzorBan04112025.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "join_preamble": True,
        "sections": True,
        "replace_lines": [
            {"first": f"{n}. {sec} {art}", "last": f"{n}. {sec} {art}", "count": 1, "lines": [f"{n}. {sec}", art],
             "why": f"The numbered section title '{n}. {sec}' and the title of the article below it ('{art}') are "
                    "printed on one line; split."}
            for n, sec, art in ((1, "Опште одредбе", "Опште одредбе"), (2, "Начин обављања надзора", "Обављање надзора"),
                                (3, "Мјере надзора", "Предузимање мјера надзора"),
                                (4, "Надзор банкарске групе на консолидованој основи", "Надзор на консолидованој основи"))
        ],
        "start": "На основу члана 183. Закона о банкама Републике Српске",
        "end": "Број: УО-204/25",
        "drop": [("OДЛУКУ", "Опште одредбе")],   # the section title above is lifted out first
        "heading_from_preamble": ("čl. 1", "Опште одредбе"),
        "layout": {"preamble_start": "На основу", "title_above": True},
        "amendments": [],
        "also": ["https://abrs.ba/o-nadzoru-banaka-_/"],
        "notes": [
            "Decision of the Agency's Управни одбор (broj УО-204/25 of 4 November 2025) under Zakon o bankama Republike "
            "Srpske čl. 183; Službeni glasnik Republike Srpske 96/25 (7. 11. 2025); in force on the eighth day after "
            "publication (čl. 23 st. 1). It replaced the decision of the same title 116/17, 103/21, 43/25 (УО-334/17, "
            "УО-262/21, УО-170/25; čl. 23 st. 2). " + ABRS_SCOPE,
            ABRS_SOURCE.format("'О надзору банака', PDF /wp-content/uploads/2025/11/UO204OdlNadzorBan04112025.pdf"),
            "The text layer types many words with Latin letters that look like Cyrillic ones ('Aгeнциja', 'нaдзoр'), as "
            "the Agency's file does; kept as in the file (MH-118 did the same).",
            ABRS_TOC_321.format("no act amending or repealing this decision"),
        ],
    },
    "fbih-aml": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti",
        "title": "Odluka o upravljanju rizikom od pranja novca i finansiranja terorističkih aktivnosti",
        "gazette": "Službene novine Federacije BiH 79/24",
        "published": {"issue": "79/24", "date": "2024-10-09", "source": FBIH_TOC},
        "url": FBA + "/upload/docs/6bos_scen_odluka_o_upravljanju_rizikom_od_pranja_novca_i_finansiranja_teroristickih_"
                     "aktivnosti_pDl.pdf",
        "transcription": "fbih-odluka-o-upravljanju-rizikom-od-pranja-novca-79-24.txt",
        "join_preamble": True,
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "start": "Na osnovu čl. 93. i 101. Zakona o sprečavanju pranja novca",
        "end": "Broj: U.O.-28-02/24",
        "drop": [("ODLUKU", "I. Opšte odredbe")],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "amendments": [],
        "also": [FBA + "/bs/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti-"
                       "sluzbene-novine-federacije-bih-broj-7924"],
        "notes": [
            "Adopted at the session of 2 October 2024 (broj U.O.-28-02/24) under the state Zakon o sprečavanju pranja "
            "novca i finansiranja terorističkih aktivnosti 13/24 čl. 93 and 101 (corpus/state/zakon-o-sprecavanju-pranja-"
            "novca-i-finansiranja-teroristickih-aktivnosti), Zakon o Agenciji za bankarstvo FBiH čl. 5 st. 1 tač. i, "
            "čl. 19 st. 1 tač. c and the Agency's Statut; Službene novine Federacije BiH 79/24 (9. 10. 2024); in force "
            "on the eighth day after publication (čl. 48). It applies to the obliged entities ('obveznici') the Agency "
            "supervises under that law (čl. 93 of the law makes the entity banking agencies supervisors). " + FBA_SCOPE,
            "Which decision of this title is in force: 79/24. Its čl. 47 st. 2 repeals the decision of the same title "
            "in Službene novine Federacije BiH 10/24 (7. 2. 2024) on the day 79/24 enters into force; the act lists show "
            "no later act of this title or amending 79/24.",
            FBA_SOURCE.format("page of the decision, PDF /upload/docs/6bos_scen_odluka_o_upravljanju_rizikom_od_pranja_"
                              "novca_i_finansiranja_teroristickih_aktivnosti_pDl.pdf").replace(
                "text layer, Bosnian", "a 25-page scan with no text layer, Bosnian"),
            "Kept as printed (the transcription checked each on a zoomed rendering): čl. 1 'uravljanje' (for 'upravljanje') and no colon after "
            "'Ovom odlukom se propisuju'; čl. 12 st. 6 cites 'stava (4)' for the notice duty of st. 5; čl. 17 st. 1 "
            "'obveznci'; čl. 19 st. 1 'Pojednostavljenje mjere'; čl. 37 st. 5 'prikupit pisano odobrenja'; čl. 44 "
            "st. 1 'trasfera'; čl. 45 st. 2–3 'procijeni'/'procijenom rizika'.",
            FBA_TOC_321.format("no act amending this decision"),
        ],
    },
    "fbih-credit-risk": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-upravljanju-kreditnim-rizikom-i-utvrdjivanju-ocekivanih-kreditnih-gubitaka",
        "title": "Odluka o upravljanju kreditnim rizikom i utvrđivanju očekivanih kreditnih gubitaka",
        "gazette": "Službene novine Federacije BiH 100/25",
        "published": {"issue": "100/25", "date": "2025-12-31", "source": FBIH_TOC},
        "url": FBA + "/upload/docs/1_odl_o_upr_kr_23_12_25_za_uo_bos_Omt.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "start": "Na osnovu čl. 80. stav (5) i 81. stav (15) Zakona o bankama",
        "join_preamble": True,
        "end": "Broj: U.O.-42-06/25",
        "drop": [("ODLUKU", "1. Opće odredbe")],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "split_titles": ["Kreditni proces", "Proces raspoređivanja izloženosti u nivoe kreditnog rizika",
                         "Minimalne stope očekivanih kreditnih gubitaka za nivo kreditnog rizika 2",
                         "Prihvatlјiv kolateral", "Stupanje na snagu"],
        "keep_lines": ["gdje je:", "n(d-12,d0) – "],
        "join_also": ["POCI imovini iz stava (1) ovog člana, pri čemu",   # a page break before a capital
                      "4. do 17. ove odluke."],   # "čl." at a line end, the article numbers on the next line
        "replace_lines": [
            {"first": "NPVo-NPVt", "last": "Do = NPVo gdje je:", "count": 2,
             "lines": ["Do = (NPVo-NPVt) / NPVo", "gdje je:"],
             "why": "čl. 21 st. 8: the formula is printed as a fraction (NPVo-NPVt over NPVo); written on one line as "
                    "'Do = (NPVo-NPVt) / NPVo', the parentheses and '/' standing for the fraction bar."},
            {"first": "R.br. Dani kašnjenja", "earliest": True, "last": "6. preko 1460 dana", "count": 7, "lines": FBIH_CR_TABLE_1,
             "why": TABLE_NOTE.format("čl. 27 st. 1, Tabela 1")},
            {"first": "R.br. Dani kašnjenja", "earliest": True, "last": "5. preko 456 dana", "count": 6, "lines": FBIH_CR_TABLE_2,
             "why": TABLE_NOTE.format("čl. 27 st. 1, Tabela 2")},
            {"first": "Izloženost koja nije osigurana prihvatljivim kolateralom", "last": "Osigurani dio", "count": 4,
             "lines": FBIH_CR_DIAGRAM,
             "why": "čl. 27 st. 2: the 'dijagram' is a table with merged cells (the partly secured exposure split into "
                    "its unsecured and secured part, each with its loss rate); written as one line per case, the cells "
                    "joined by ' | ', a merged cell repeated on each row it spans."},
            {"first": "R.br. Dani kašnjenja", "earliest": True, "last": "8. preko 365 dana", "count": 11, "lines": FBIH_CR_TABLE_3,
             "why": TABLE_NOTE.format("čl. 28 st. 1, Tabela 3")},
            {"first": "R.br. Vrsta prihvat", "last": "12. Pokretna imovina - teretna vozila", "count": 22,
             "lines": FBIH_CR_TABLE_4, "why": TABLE_NOTE.format("čl. 31 st. 4, Tabela 4")},
            {"first": "𝑉𝑚𝑎𝑥 = ", "last": "∑𝑇𝑛(𝑑−12,𝑑0) – ", "count": 11, "lines": FBIH_CR_VMAX,
             "why": "čl. 33 st. 1 tač. h alineja 3): the formula and its symbols are set as mathematics (italic "
                    "letters, sub- and superscripts), which the text layer breaks over several lines in mathematical "
                    "italic letters (U+1D400 block); written in plain letters on one line each, a subscript after '_' "
                    "and a superscript after '^' in braces: 'Vmax = Med(Vavg_{i=1}^{n}) × ∑T_{n(d-12,d0)}'."},
        ],
        "amendments": [],
        "also": [FBA + "/bs/odluka-o-upravljanju-kreditnim-rizikom-i-utvrdivanju-ocekivanih-kreditnih-gubitaka-sluzbene-"
                       "novine-federacije-bih-broj-10025-napomena-primjena-odluke-od"],
        "notes": [
            "Adopted at the session of 23 December 2025 (broj U.O.-42-06/25) under Zakon o bankama 27/17, 22/25 čl. 80 "
            "st. 5 and 81 st. 15, Zakon o Agenciji za bankarstvo FBiH čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c; Službene "
            "novine Federacije BiH 100/25 (31. 12. 2025); in force on the eighth day after publication, applied from "
            "30 June 2026 (čl. 37). From then the decision of the same title 44/19, 37/20, 35/25 ceased to apply "
            "(čl. 36 st. 3). " + FBA_SCOPE,
            FBA_SOURCE.format("PDF /upload/docs/1_odl_o_upr_kr_23_12_25_za_uo_bos_Omt.pdf"),
            "Tables, the diagram and the formulas are kept as printed in content (every word, number and symbol), "
            "only their layout is written on lines: see the notes below.",
            "Not ingested: Prilog 1 ('Signali potencijalnog smanjenja kreditnog boniteta', a list of 20 signals) printed "
            "after the signature, to which čl. 9 st. 3 refers.",
            "'lј' and 'nј' are typed with the Cyrillic 'ј' in many words ('upravlјanje', 'slјedeća'), as in the PDF; kept.",
            FBA_TOC_321.format("no act amending or repealing this decision"),
        ],
    },
    "fbih-governance": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-sistemu-internog-upravljanja-u-banci",
        "title": "Odluka o sistemu internog upravljanja u banci",
        "gazette": "Službene novine Federacije BiH 39/21, 35/25",
        "published": {"issue": "39/21", "date": "2021-05-19", "source": FBIH_TOC_321},
        "url": FBA + "/upload/docs/2_odluka_o_sistemu_internog_upravljanja_u_banci_uo_12_05_21_bos_final_uVz.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "start": "Na osnovu čl. 48., 63., 64., 80, 81, 83., 131. i 140.",
        "join_preamble": True,
        "end": "Broj: U.O.-60-02/21",
        "drop": [("ODLUKU", "I. OPĆE ODREDBE")],
        "sections": True,
        "joins_division": ["IV. PROCJENA ISPUNJAVANJA USLOVA ZA ČLANOVE ORGANA BANKE I"],
        "append_lines": ["(7) i (8) i 8. stav (2) Odluke o uslovima i postupku"],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "amendments": [
            {"act": "35/25", "file": "35-25.pdf",
             "url": FBA + "/upload/docs/4_odluka_o_izmj_i_dop_odluke_o_sist_int_upr_za_uo_bos_ve0.pdf"},
        ],
        "also": [FBA + "/bs/odluka-o-sistemu-internog-upravljanja-u-banci-sluzbene-novine-federacije-bih-broj-3921"],
        "notes": [
            "Adopted at the session of 12 May 2021 (broj U.O.-60-02/21) under Zakon o bankama 27/17 čl. 48, 63, 64, 80, "
            "81, 83, 131 and 140 st. 1 tač. f, Zakon o Agenciji za bankarstvo FBiH čl. 5 st. 1 tač. h, čl. 19 st. 1 "
            "tač. c; Službene novine Federacije BiH 39/21 (19. 5. 2021); in force on the eighth day after publication, "
            "applied from 31 December 2021 (čl. 90). From then six decisions of 2017 (81/17: risk management, internal "
            "controls, control functions, remuneration, conduct; 90/17: assessment of board members) ceased to apply "
            "(čl. 89 st. 1). " + FBA_SCOPE,
            FBA_SOURCE.format("PDF /upload/docs/2_odluka_o_sistemu_internog_upravljanja_u_banci_uo_12_05_21_bos_final_"
                              "uVz.pdf; the amending decision /upload/docs/4_odluka_o_izmj_i_dop_odluke_o_sist_int_upr_za_"
                              "uo_bos_ve0.pdf"),
            "Not an official consolidated text: the Odluka o izmjeni i dopunama … (U.O.-34-04/25 of 6 May 2025; Službene "
            "novine Federacije BiH 35/25, 14. 5. 2025; in force on the eighth day after publication, its čl. 5) applied "
            "by scripts/corpus/banking_bylaws.py (amend.py).",
            "Reading of 35/25 čl. 3: the words to replace are quoted with a leading space ('„ čl. 48. stav (6) i 64. "
            "Zakona“'); matched without it. Its čl. 1 cites the decision as 'Odluci o sistemu internog upravljanje u banci' "
            "(sic).",
            FBA_TOC_321.format("35/25 as the only act amending this decision"),
        ],
    },
    "fbih-supervision": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-superviziji-banaka-i-postupcima-agencije-za-bankarstvo-federacije-bosne-i-hercegovine",
        "title": "Odluka o superviziji banaka i postupcima Agencije za bankarstvo Federacije Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 90/17, 94/21, 35/25",
        "published": {"issue": "90/17", "date": "2017-11-22", "source": FBIH_TOC_321},
        "url": FBA + "/images/banke_podzakonski_2/Odluka_o_superviziji_FBA_bos.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "start": "Na osnovu člana 5. stav (1) tačka h) i člana 19. stav (1) tačka c)",
        "join_preamble": True,
        "end": "Broj: U.O.-10-6/17",
        "drop": [("ODLUKU", "I. OPĆE ODREDBE")],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "split_titles": ["Oduzimanje dozvole za rad", "Izricanje novčane kazne", "Stupanje na snagu"],
        "amendments": [
            {"act": "94/21", "file": "94-21.pdf",
             "url": FBA + "/upload/docs/odluka_o_izmj_i_dop_odluke_o_superviziji_banaka_bos_uo_19_11_21_B68.pdf"},
            {"act": "35/25", "file": "35-25.pdf",
             "url": FBA + "/upload/docs/2_odluka_o_izm_i_dop_odluke_o_superviziji_banaka_za_uo_bos_1QE.pdf"},
        ],
        "also": [FBA + "/bs/odluka-o-superviziji-banaka-i-postupcima-agencije-za-bankarstvo-fbihbr-sluzbene-novine-"
                       "federacije-bih-br9017"],
        "notes": [
            "Adopted at the session of 8 November 2017 (broj U.O.-10-6/17) under Zakon o Agenciji za bankarstvo FBiH "
            "čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c and Zakon o bankama 27/17 čl. 138 st. 3, 164 and 248; Službene "
            "novine Federacije BiH 90/17 (22. 11. 2017); in force on the eighth day after publication (čl. 26). It "
            "replaced the decision of the same title 3/03 (čl. 25). " + FBA_SCOPE,
            FBA_SOURCE.format("page of the decision, PDF /images/banke_podzakonski_2/Odluka_o_superviziji_FBA_bos.pdf; "
                              "the amending decisions /upload/docs/odluka_o_izmj_i_dop_odluke_o_superviziji_banaka_bos_"
                              "uo_19_11_21_B68.pdf and /upload/docs/2_odluka_o_izm_i_dop_odluke_o_superviziji_banaka_"
                              "za_uo_bos_1QE.pdf"),
            "Not an official consolidated text: the Odluka o izmjenama i dopunama … (U.O.-67-03/21 of 19 November 2021; "
            "Službene novine Federacije BiH 94/21, 24. 11. 2021) and the Odluka o izmjeni i dopuni … (U.O.-34-02/25 of 6 "
            "May 2025; 35/25, 14. 5. 2025), each in force on the eighth day after publication, applied by "
            "scripts/corpus/banking_bylaws.py (amend.py).",
            "Kept as printed: čl. 24 numbers its paragraphs (1), (2), (2), (4), (5).",
            "Readings of the amendments: 94/21 čl. 2 adds the words to čl. 4 st. 1 tač. c, which 35/25 čl. 1 then "
            "relabels d) when it inserts a new c); 35/25 čl. 2 replaces the word 'upozorenja' in čl. 18 st. 1 ('iz "
            "pisanog upozorenja' → 'iz pisanog naloga'), not 'upozorenjem' earlier in the sentence.",
            FBA_TOC_321.format("94/21 and 35/25 as the only acts amending this decision"),
        ],
    },
    "fbih-capital": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-izracunavanju-kapitala-banke",
        "title": "Odluka o izračunavanju kapitala banke",
        "gazette": "Službene novine Federacije BiH 98/23, 13/24",
        "published": {"issue": "98/23", "date": "2023-12-20", "source": FBIH_TOC_322},
        "url": FBA + "/upload/docs/pb102_odluka_o_izracunavanju_kapitala_banke_15_12_23_za_uo_bos_3ns.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "start": "Na osnovu čl. 27., 28., 80., 81. i 95. Zakona o bankama",
        "join_preamble": True,
        "end": "Broj: U.O.-17-02/23",
        "drop": [("ODLUKU", "Član 1.")],
        "split_titles": ["Neto pozicije u dužničkim instrumentima"],
        "split_before": [f"{label}) {words}" for label, words in (
            ("aa", "Multilateralne"), ("dd", "Finansijska institucija"), ("ee", "Nezavisni procjenitelj"),
            ("ff", "Smanjenje kreditnog"), ("gg", "Materijalna kreditna"), ("hh", "Nematerijalna kreditna"),
            ("ii", "Instrument koji"), ("jj", "Vrednovanje po"), ("kk", "Tržišna vrijednost"), ("ll", "Stambena"),
            ("mm", "Poslovna nekretnina"), ("nn", "Izloženosti u statusu"), ("oo", "Mala i srednja"),
            ("zz", "Finansijski derivati"), ("aaa", "Osnovni instrument"), ("bbbb", "Kreator tržišta"),
            ("eeee", "Zemlje članice"))],
        "replace_lines": fbih_capital.REPLACE,
        "annexes": [("Prilog I", "PRILOG I - KLASIFIKACIJA VANBILANSNIH STAVKI", "PRILOG II - "),
                    ("Prilog II", "PRILOG II - VRSTE FINANSIJSKIH DERIVATA", "PRILOG III - ")],
        "keep_lines": fbih_capital.KEEP_LINES,
        "append_lines": ["2) ove tačke;"],
        "join_also": ["European Atomic Energy Community", "3. koji odgovora kreditnoj procjeni",
                      "17. i dijela relevantnog pokazatelja", "BiH) je banka.", "SME) - su lica"],
        "joins_division": ["II. FINANSIJSKA POLUGA, ZAŠTITNI SLOJEVI KAPITALA I MJERE ZA"],
        "subtitles": ["FINANSIJSKA POLUGA", "ZAŠTITNI SLOJEVI KAPITALA", "MJERE ZA OČUVANJE KAPITALA",
                      "PRIZNAVANJE MATERIJALNE KREDITNE ZAŠTITE", "PRIZNAVANJE NEMATERIJALNE KREDITNE ZAŠTITE",
                      "ZAHTJEVI ZA MATERIJALNU ZAŠTITU", "NEMATERIJALNA KREDITNA ZAŠTITA",
                      "IZRAČUN EFEKATA CRM-A KOD MATERIJALNE KREDITNE ZAŠTITE",
                      "IZRAČUN EFEKATA CRM-A KOD NEMATERIJALNE KREDITNE ZAŠTITE", "ZAHTJEV ZA KNJIGU TRGOVANJA",
                      "KAPITALNI ZAHTJEV ZA POZICIJSKI RIZIK", "SPECIFIČNI RIZIK", "KAPITALNI ZAHTJEV ZA VALUTNI RIZIK",
                      "KAPITALNI ZAHTJEV ZA ROBNI RIZIK"],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "amendments": [
            {"act": "13/24", "file": "13-24.pdf",
             "url": FBA + "/upload/docs/ispravke_odluke_o_izracunu_kapitala_za_sl_n_13_02_24_bos_lc9.pdf"},
        ],
        "also": [FBA + "/bs/odluka-o-izracunavanju-kapitala-banke-sluzbene-novine-federacije-bih-broj-9823"],
        "notes": [
            "Adopted at the session of 15 December 2023 (broj U.O.-17-02/23) under Zakon o bankama 27/17 čl. 27, 28, 80, "
            "81 and 95, Zakon o Agenciji za bankarstvo FBiH čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c and the Agency's "
            "Statut čl. 7 st. 1 tač. h, čl. 12 tač. d; Službene novine Federacije BiH 98/23 (20. 12. 2023); in force on "
            "the eighth day after publication, applied from 30 June 2024 (čl. 150). From that day the decision of the "
            "same title 81/17, 50/19, 37/20, 81/20 ceased to apply (čl. 149 st. 6 as corrected by the Ispravka 13/24). "
            + FBA_SCOPE,
            FBA_SOURCE.format("page of the decision, PDF /upload/docs/pb102_odluka_o_izracunavanju_kapitala_banke_15_12_"
                              "23_za_uo_bos_3ns.pdf (99 pages); the Ispravka /upload/docs/ispravke_odluke_o_izracunu_"
                              "kapitala_za_sl_n_13_02_24_bos_lc9.pdf"),
            "Ispravka (Director of the Agency, broj 01-704/24 of 13 February 2024; Službene novine Federacije BiH 13/24, "
            "16. 2. 2024, the act list naming it among the Agency's acts of that issue): after comparing the adopted "
            "text with the one published in 98/23 it corrects a technical error, replacing in čl. 149 st. 6 'Stupanjem "
            "na snagu ove odluke prestaju' with 'Danom početka primjene ove odluke prestaje'; applied (amend.py). So the "
            "old decision ceased to apply on 30 June 2024, not when this one entered into force.",
            "Tables and formulas are kept as printed in content (every word, number and symbol); only their layout is "
            "written on lines, each read on a pdf.js rendering of its page: see the notes below and "
            "scripts/corpus/fbih_capital.py. Tabela 16 (čl. 109 st. 1), a one-column list, is kept as the text layer "
            "gives it, a line per item.",
            "Annexes: Prilog I (classification of off-balance-sheet items into risk classes, which čl. 41 st. 12 and "
            "čl. 49 st. 1 turn into conversion factors; also cited by čl. 91, 92, 96 and 99) and Prilog II (types of "
            "financial derivatives, cited by čl. 2, 38, 39, 41, 49, 50 and 91) are short and normative and are ingested as the entries 'Prilog I' and 'Prilog "
            "II'. Not ingested: Prilog III (recognised exchanges and clearing houses, four pages of names and market "
            "identifier codes copied from EU and ESMA lists, with their sources in footnotes) and Prilog IV (third "
            "countries whose rules the EU Commission's decision 2021/1753 deems equivalent, a list of names whose "
            "note tells banks to use the Commission's current list instead); čl. 149 st. 2 makes the Agency publish "
            "web sources for both.",
            "Kept as printed: čl. 16 numbers its paragraphs (1), (2), (3), (6); 'Član 94' has no full stop (read as "
            "čl. 94); čl. 149 has no title; čl. 41 st. 12 tač. a "
            "'vanbilasne'; čl. 60 st. 1, 67 st. 3 and 68 'odgovora' (for 'odgovara'); the sub-title 'SPECIFIČNI "
            "RIZIK' stands above čl. 129, and čl. 130 to 140 (general risk, equities, funds) follow it with no other "
            "sub-title.",
            "Adopted under the Zakon o bankama as it stood in 27/17; the law was amended by 22/25 and 59/26 and this "
            "decision was not amended since: where it cites the law, read it with corpus/fbih/zakon-o-bankama.",
            "Amendments: the act lists of Službene novine FBiH 2023–2026 (gazette_toc.py --gazette fbih --match "
            "'IZRACUNAVANJU KAPITALA', read 2026-12-15, MH-322; 101, 104, 100 and 97 issues, none left unchecked) list "
            "the decision (98/23) and no act amending or repealing it; the Agency's only act titled 'ISPRAVKA' after it "
            "is 13/24, applied here.",
        ],
    },
    "fbih-large-exposures": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-velikim-izlozenostima",
        "title": "Odluka o velikim izloženostima",
        "gazette": "Službene novine Federacije BiH 98/25",
        "published": {"issue": "98/25", "date": "2025-12-24", "source": FBIH_TOC_322},
        "url": FBA + "/upload/docs/1_odl_o_velikim_izlozenostima_16_12_25_za_uo_bos_YDJ.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "start": "Na osnovu čl. 89. i 90. Zakona o bankama",
        "join_preamble": True,
        "end": "Broj: U.O.-41-02/25",
        "drop": [("ODLUKU", "Član 1.")],
        "joins_division": ["POGLAVLJE III. UTVRĐIVANJE UKUPNE IZLOŽENOSTI PREMA JEDNOM LICU",
                           "POGLAVLJE III. UTVRĐIVANJE UKUPNE IZLOŽENOSTI PREMA JEDNOM LICU ILI GRUPI POVEZANIH LICA U "
                           "VEZI SA TRANSAKCIJAMA SA ODNOSNOM",
                           "POGLAVLJE IV. UPRAVLJANJE VELIKIM IZLOŽENOSTIMA I IZVJEŠTAVANJE"],
        "join_also": ["Undertakings for Collective Investment"],   # "(engl." at a line end
        "replace_lines": [
            {"first": "Kolona 1: Prekoračenje ograničenja", "last": "Do 40% 200%", "count": 3, "lines": FBIH_LE_TABLE_1,
             "why": "čl. 11 st. 3, Tabela 1: the text layer gives the column headers on two lines and all six rows on one; "
                    "written a row per line, the cells joined by ' | ', the header row first (read on a pdf.js rendering "
                    "of page 9)."},
        ],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "amendments": [],
        "also": [FBA + "/bs/odluka-o-velikim-izlozenostima-sluzbene-novine-federacije-bih-broj-9825"],
        "notes": [
            "Adopted at the session of 16 December 2025 (broj U.O.-41-02/25) under Zakon o bankama 27/17, 22/25 čl. 89 "
            "and 90, Zakon o Agenciji za bankarstvo FBiH čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c and the Agency's "
            "Statut čl. 12 st. 1 tač. d; Službene novine Federacije BiH 98/25 (24. 12. 2025); in force on the eighth "
            "day after publication (čl. 27). On that day the decision of the same title 81/17, 35/25 ceased to apply "
            "(čl. 26 st. 3). " + FBA_SCOPE,
            FBA_SOURCE.format("page of the decision, PDF /upload/docs/1_odl_o_velikim_izlozenostima_16_12_25_za_uo_bos_"
                              "YDJ.pdf"),
            "It applies the Odluka o izračunavanju kapitala banke (corpus/fbih/odluka-o-izracunavanju-kapitala-banke) "
            "for exposure values, credit risk mitigation and the trading book (čl. 2, 7, 11, 13, 14), citing it "
            "sometimes as 'Odluke o izračunavanju kapitala banaka'.",
            "Kept as printed: čl. 2 tač. n cites 'tač. a), b), c), e), g.), i), …' of Zakon o bankama čl. 74 st. 1; "
            "čl. 11 st. 1 'stav 3. tačke b)' and 'stav (3) tačke a)'.",
            "Amendments: the act lists of Službene novine FBiH 2025–2026 (gazette_toc.py --gazette fbih --match "
            "'VELIKIM IZLOZENOSTIMA', read 2026-12-15, MH-322; none left unchecked) list the decision (98/25) and no act "
            "amending or repealing it.",
        ],
    },
    "rs-capital": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-izracunavanju-kapitala-banaka",
        "title": "Одлука о израчунавању капитала банака",
        "gazette": "Službeni glasnik Republike Srpske 6/24, 70/26",
        "published": {"issue": "6/24", "date": "2024-01-23", "source": RS_TOC_323},
        "url": ABRS + "2024/01/OdlIzrKapBanN.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "join_preamble": True,
        "cyrillic_headings": True,
        "sections": True,
        "replace_lines": rs_capital.REPLACE,
        "keep_lines": rs_capital.KEEP_LINES,
        "split_before": ["4) ванбилансних ставки из става 12. овог члана."],
        "join_also": ["- фактор износи 0,2,", "- фактор износи 0,4,", "UTP).", "ЦББиХ), централним",
                      "European Atomic Energy Community),", "ЕУ (AIFMD);", "Табеле 19. из става 4. овог члана. Затим"],
        "annexes": [("Prilog 1", "ПРИЛОГ 1. КЛАСИФИКАЦИЈА ВАНБИЛАНСНИХ СТАВКИ", "ПРИЛОГ 2. "),
                    ("Prilog 2", "ПРИЛОГ 2. ФИНАНСИЈСКИ ИНСТРУМЕНТИ", "ПРИЛОГ 3. ")],
        "start": "На основу члана 37. Закона о банкама Републике Српске",
        "end": "Број: УО-45/23",
        "drop": [("О Д Л У К У", "ГЛАВА I")],
        "layout": {"preamble_start": "На основу", "title_above": True},
        "amendments": [
            {"act": "70/26", "file": "70-26.pdf", "url": ABRS + "2026/08/Izm1OdlIzrKapBanN21072026-1.pdf",
             "transcription": TRANSCRIBED_70_26},
        ],
        "also": ["https://abrs.ba/o-izracunavanju-kapitala-banaka-i-izvjestavanju-_/"],
        "notes": [
            "Decision of the Agency's Управни одбор (broj УО-45/23 of 26 December 2023) under Zakon o bankama Republike "
            "Srpske čl. 37, Zakon o Agenciji za bankarstvo Republike Srpske čl. 5 st. 1 tač. b, čl. 20 st. 2 tač. b, čl. "
            "37 and the Agency's Statut čl. 6 st. 1 tač. b, čl. 19 tač. b; Službeni glasnik Republike Srpske 6/24 "
            "(23. 1. 2024); in force on the eighth day after publication, banks to comply by 30 June 2024 (čl. 149 st. 1, "
            "2). From the start of its application the decision of the same title 74/17, 114/17, 48/19, 114/20, 120/21, "
            "26/22 ceased to apply (čl. 149 st. 3). " + ABRS_SCOPE,
            ABRS_SOURCE.format("'О израчунавању капитала банака и извјештавању', PDF /wp-content/uploads/2024/01/"
                               "OdlIzrKapBanN.pdf (95 pages); the amending decision /2026/08/Izm1OdlIzrKapBanN21072026-1."
                               "pdf (70/26), a scan with no text layer"),
            "Not an official consolidated text: the Одлука о измјенама и допунама Одлуке о израчунавању капитала банака "
            "(УО-289/26 of 21 July 2026; Službeni glasnik Republike Srpske 70/26, 28. 7. 2026) is applied by "
            "scripts/corpus/banking_bylaws.py (amend.py). It is a 2-page scan; it was rendered (pdf.js) and transcribed "
            "(TRANSCRIBED_70_26), and the inserted text checked against the transcription. It entered into force on the "
            "eighth day after publication but applies from 31 December 2026 (its čl. 11): until then banks apply the "
            "rates it replaces (CET1 6,75%, Tier 1 9%, own funds 12%, leverage 6% in čl. 38 st. 1; 7,687% in čl. 17; "
            "6,75% in čl. 44; 8,33 in čl. 38 st. 4; 12% in Табела 14 and čl. 134, 135, 141 st. 2), which this text no "
            "longer shows.",
            "Readings of 70/26: its čl. 2 and čl. 4 delete the full stop after 'губитака' at the end of čl. 16 st. 2 tač. "
            "16 and čl. 22 st. 2 tač. 13, add 'и' and the new point on its own line; čl. 3 replaces '7,687%' twice in čl. "
            "17 st. 1 tač. 1 (in both of its sub-points 1. and 2.), once in st. 2 and once in st. 5 tač. 1; čl. 9 changes "
            "the row '5-15' of Табела 14 (written '5-15 | 12' here) to '5-15 | 10'.",
            "Tables and formulas are kept as printed in content (every word, number and symbol); only their layout is "
            "written on lines, each read on a pdf.js rendering of its page: see the notes below and "
            "scripts/corpus/rs_capital.py. Табела 16 (čl. 109 st. 1), a one-column list, is kept as the text layer gives "
            "it, a line per item.",
            "Annexes: ПРИЛОГ 1 (classification of off-balance-sheet items into risk classes, which čl. 41 st. 12 turns into "
            "conversion factors; also cited by čl. 49, 91, 92, 96 and 99) and ПРИЛОГ 2 (financial instruments; cited by "
            "čl. 2, 38, 39, 41, 49, 50 and 91) are short and normative and are ingested as the entries 'Prilog 1' and 'Prilog 2'. Not "
            "ingested: ПРИЛОГ 3 (recognised exchanges and clearing houses, lists of names) and ПРИЛОГ 4 (third countries "
            "whose rules are deemed equivalent, a list of names); čl. 149 st. 7 makes the Agency publish web sources for "
            "both. Separate acts posted on the same page of abrs.ba are not part of this decision and not ingested: the "
            "ECAI mapping tables (TabelaECAI2022.pdf), the instructions on reporting, on including profit in CET1 and on "
            "prudential valuation of software, and the old decision 74/17 … 26/22 with its amendments.",
            "Section titles: the chapters III, VI and IX are divided into numbered sections printed in bold italics ('1. "
            "Финансијска полуга', …), recorded in 'section'. ГЛАВА X prints no chapter title in capitals: the line under "
            "it, 'Прелазне и завршне одредбе', is kept as the title of čl. 149 (it may also name the chapter).",
            "Kept as printed: čl. 91 st. 7 'За потребе из ст. 5. и 6.' — the PDF prints 'из' struck through (a deletion "
            "mark left in the adopted text; the text layer has the word), so the word is kept and this note marks it; "
            "Табела 12's title 'Остали колатерали или врсте изложеност'; čl. 46 st. 3 'из става 2. ове одлуке'. Other "
            "struck-through words were not searched for page by page.",
            "Lines: the text layer's paragraph lines are kept as pdf_text.py gives them; a sentence that starts on a new "
            "line after a full stop stays on its own line even where the PDF's line above is a full (justified) line, "
            "as in the other acts of this recipe (about 20 places, e.g. čl. 132 st. 4 'Наведено се спроводи …', čl. 148 "
            "st. 1 'Физичка залиха робе …'); the text is complete either way.",
            "Adopted under the Zakon o bankama Republike Srpske as it stood in 4/17, 19/18, 54/19; the law was amended "
            "by 63/24 and 45/25 (corpus/rs/zakon-o-bankama-republike-srpske; 70/26 cites it with them).",
            "The text layer types some words with Latin letters that look like Cyrillic ones ('Банкa', 'мјесецa'), as the "
            "Agency's file does; kept as in the file (MH-118 did the same).",
            ABRS_TOC_323.format("the decision (6/24) and 70/26 as the only act amending it"),
        ],
    },
    "fbih-board-consents": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-uslovima-i-postupku-za-izdavanje-i-odbijanje-izdavanja-saglasnosti-za-izbor-odnosno-imenovanje-"
                "clanova-nadzornog-odbora-i-uprave-banke-i-ukidanje-izdatih-saglasnosti",
        "title": "Odluka o uslovima i postupku za izdavanje i odbijanje izdavanja saglasnosti za izbor odnosno imenovanje "
                 "članova nadzornog odbora i uprave banke i ukidanje izdatih saglasnosti",
        "gazette": "Službene novine Federacije BiH 90/17",
        "published": {"issue": "90/17", "date": "2017-11-22", "source": FBIH_TOC_324},
        "url": FBA + "/images/banke_podzakonski_2/Odluka_Izbor_no_i_uprava_bos.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "start": "Na osnovu člana 5. stav (1) tačka h)",
        "end": "Broj: U.O.-10-3/17",
        "drop": [("ODLUKU", "A - OPĆE ODREDBE")],
        "joins_division": ["B - PRETHODNA SAGLASNOST ZA IZBOR ČLANOVA NADZORNOG ODBORA",
                           "C - PRETHODNA SAGLASNOST ZA IMENOVANJE PREDSJEDNIKA I ČLANOVA",
                           "D - UKIDANJE I PRESTANAK VAŽENJA RJEŠENJA O PRETHODNOJ",
                           "D - UKIDANJE I PRESTANAK VAŽENJA RJEŠENJA O PRETHODNOJ SAGLASNOSTI ZA IMENOVANJE ČLANOVA "
                           "NADZORNOG ODBORA I"],
        "subtitles": ["C1 – Prethodna saglasnost za imenovanje predsjednika uprave banke",
                      "C2 – Prethodna saglasnost za imenovanje članova uprave banke"],
        "append_lines": ["Agencija).", "Zakona;", "Zakona."],   # after "(u daljem tekstu:", "iz člana 67.", "68."
        "numbered_twice": ["čl. 10"],   # build_act still checks the rest of the sequence
        "layout": {"preamble_start": "Na osnovu", "title_below": True, "allow_irregular": True},
        "merged_titles": {"čl. 1": "Predmet odluke", "čl. 2": "Cilj odluke", "čl. 10#2": "Stavljanje van snage",
                          "čl. 11": "Stupanje na snagu"},
        "amendments": [],
        "also": [FBA + "/bs/odluka-o-uslovima-i-postupku-za-izdavanje-i-odbijanje-izdavanja-saglasnosti-za-izbor-odnosno-"
                       "imenovanje-clanova-nadzornog-odbora-i-uprave"],
        "notes": [
            "Adopted at the session of 8 November 2017 (broj U.O.-10-3/17) under Zakon o Agenciji za bankarstvo FBiH 75/17 "
            "čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c and Zakon o bankama 27/17 čl. 48, 51, 63, 64, 65, 66 and 248; "
            "Službene novine Federacije BiH 90/17 (22. 11. 2017); in force on the eighth day after publication (the "
            "second čl. 10, 'Stupanje na snagu', printed 'Član 11.'). It replaced the Uputstvo za licenciranje i druge "
            "saglasnosti 37/15 (the second čl. 10). " + FBA_SCOPE,
            FBA_SOURCE.format("page of the decision, PDF /images/banke_podzakonski_2/Odluka_Izbor_no_i_uprava_bos.pdf"),
            "Two articles numbered 10, kept as published: 'Član 10.' (Ukidanje i prestanak važenja saglasnosti za upravu "
            "banke, part D) and again 'Član 10.' (Stavljanje van snage, part E), followed by 'Član 11.' (Stupanje na "
            "snagu). articles.jsonl has two entries 'čl. 10', in this order; the second has no numbered paragraphs, so "
            "its norm is 'čl. 10' (id #cl-10) and the first one's are 'čl. 10 st. P …'.",
            "Still in force: the Odluka o sistemu internog upravljanja u banci 39/21, 35/25 (corpus/fbih/odluka-o-sistemu-"
            "internog-upravljanja-u-banci) cites it by this title as a source of conditions for members of a bank's "
            "organs (čl. 77 st. 1) and its čl. 89 st. 1 tač. f repealed only the Odluka o procjeni ispunjavanja uslova "
            "za članove nadzornog odbora i uprave banke 90/17, a different decision of the same issue. The first čl. 10 "
            "st. 1 tač. a still cites the 'Odluke o procjeni ispunjavanja uslova za članove organa banke' (sic), "
            "presumably that repealed decision; kept as printed.",
            "Kept as printed: 'izdavanje odbijanje izdavanja' without a comma (čl. 1), 'za članove nadzornog diploma' "
            "(čl. 6 st. 7, a word missing), 'za člana za nadzornog odbora' (čl. 6 st. 14 tač. e), 'suglasnost' (čl. 9 "
            "st. 1 tač. d), '(4)Smatra' without a space (čl. 7 st. 4), the full stop missing after 'stava (7)' (čl. 7 st. "
            "8), and čl. 7 st. 14 and čl. 8 st. 4 ending with ';'. 'lј' and 'nј' are typed with the Cyrillic 'ј' in some "
            "words ('slјedeće', 'obavlјanje'), as in the PDF; kept.",
            "The questionnaire for candidates (Prilog 1, 'Upitnik', 19 items and a signed statement) printed after the "
            "signature is a form and is not ingested; čl. 6 st. 4, 6, 8 and 14 and čl. 7 st. 9 and 12 refer to it "
            "(tačka 5: professional training). Read it in the Agency's PDF.",
            "Adopted under the Zakon o bankama as it stood in 27/17; the law was amended by 22/25 and 59/26 and this "
            "decision was not amended since: where it cites the law, read it with corpus/fbih/zakon-o-bankama.",
            "Amendments: the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py --gazette fbih --match "
            "'SAGLASNOSTI ZA IZBOR' --match 'CLANOVA NADZORNOG ODBORA I UPRAVE' --match 'AGENCIJ\\w* ZA BANKARSTVO', "
            "read 2026-12-16, MH-324; issues 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and were "
            "not conclusive) list the decision (90/17) and no act amending or repealing it; the Agency's page of bylaws "
            "lists it with no amendment.",
        ],
    },
    "rs-large-exposures": {
        "jurisdiction": "rs",
        "rank": "bylaw",
        "slug": "odluka-o-velikim-izlozenostima",
        "title": "Одлука о великим изложеностима",
        "gazette": "Službeni glasnik Republike Srpske 106/25, 103/26",
        "published": {"issue": "106/25", "date": "2025-12-05", "source": RS_TOC_323},
        "url": ABRS + "2025/12/UO223OdlVelIzlozenosti03122025.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "join_preamble": True,
        "replace_lines": [
            {"first": "Колона 1.", "last": "До 40% 200%", "count": 5, "lines": RS_LE_TABLE_1,
             "why": "čl. 8 st. 3, Табела 1: the text layer gives the column headers on four lines and all six rows on "
                    "one; written a row per line, the cells joined by ' | ', the header row first, the lines of one "
                    "header cell joined by a space (read on a pdf.js rendering of page 5)."},
        ],
        "start": "На основу члана 109. Закона о банкама Републике Српске",
        "end": "Број: УО-223/25",
        "drop": [("О Д Л У К У", "Предмет")],
        "heading_from_preamble": ("čl. 1", "Предмет"),
        "join_also": ["Закона о банкама Републике Српске, када Савјет", "УО-312/17 од 19.09.2017.",
                      "Одлуке о израчунавању капитала банака који се односи на изложености у облику",
                      "Одлуке о израчунавању капитала банака класификоване као ванбилансне"],
        "layout": {"preamble_start": "На основу", "title_above": True},
        "amendments": [
            {"act": "103/26", "file": "103-26.pdf", "url": ABRS + "2026/11/UO304Izm1OdlVelIzlozenosti02112026.pdf",
             "transcription": TRANSCRIBED_103_26},
        ],
        "also": ["https://abrs.ba/o-velikim-izlozenostima/"],
        "notes": [
            "Decision of the Agency's Управни одбор (broj УО-223/25 of 3 December 2025) under Zakon o bankama Republike "
            "Srpske čl. 109; Službeni glasnik Republike Srpske 106/25 (5. 12. 2025); in force on the eighth day after "
            "publication and applied as Zakon o bankama čl. 292a provides (čl. 22 st. 1). On its entry into force the "
            "decision of the same title 89/17, 117/17 (УО-312/17, УО-340/17) ceased to apply (čl. 22 st. 3). "
            + ABRS_SCOPE,
            ABRS_SOURCE.format("'О великим изложеностима', PDF /wp-content/uploads/2025/12/UO223OdlVelIzlozenosti03122025."
                               "pdf; the amending decision /2026/11/UO304Izm1OdlVelIzlozenosti02112026.pdf (103/26), a "
                               "scan with no text layer"),
            "Not an official consolidated text: the Одлука о измјенама и допунама Одлуке о великим изложеностима "
            "(УО-304/26 of 2 November 2026; Službeni glasnik Republike Srpske 103/26, 3. 11. 2026) is applied by "
            "scripts/corpus/banking_bylaws.py (amend.py). It is a 4-page scan; it was rendered (pdf.js) and transcribed "
            "(TRANSCRIBED_103_26), and the inserted text checked against the transcription. It entered into force on "
            "the eighth day after publication, but its čl. 1 st. 1 (the new čl. 2 st. 1 tač. 2) and čl. 2 (the new čl. "
            "3a, 3b and 3c) apply from 31 December 2026 (its čl. 5 st. 2): until then the text here is not yet the one "
            "banks apply in those provisions. The amending act is not named in MH-323; it was found on the Agency's "
            "page and in the gazette's table of contents.",
            "It applies the Одлука о израчунавању капитала банака (corpus/rs/odluka-o-izracunavanju-kapitala-banaka) "
            "for the core capital, exposure classes and the trading book (čl. 2, 8 and elsewhere).",
            "The text layer types many words with Latin letters that look like Cyrillic ones ('кaдa', 'Банкa'), as the "
            "Agency's file does; kept as in the file (MH-118 did the same).",
            ABRS_TOC_323.format("the decision (106/25) and 103/26 as the only act amending it"),
        ],
    },
    # MH-1877: the Agency's decision on exchange offices (Zakon o deviznom poslovanju čl. 47, 48, 50)
    "fbih-exchange-offices": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-minimalnim-standardima-za-obavljanje-mjenjackih-poslova",
        "title": "Odluka o minimalnim standardima za obavljanje mjenjačkih poslova",
        "gazette": "Službene novine Federacije BiH 95/13, 103/18",
        "published": {"issue": "95/13", "date": "2013-11-29", "source": "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-1877)"},
        "url": FBA + "/images/banke_podzakonski_2/Odluka_o_minimalnim_standardima_obavljanja_mjenjackih_poslova_bos.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "join_also": ["Odluka) bliže se propisuju", "58/10 i 49/11)."],
        "start": "Na osnovu čl. 4, 9. i 25.",
        "end": "Broj: U.O.-01V-5/13",
        "drop": [("ODLUKU O MINIMALNIM STANDARDIMA ZA", "Član 1.")],
        "layout": {"preamble_start": "Na osnovu"},
        "amendments": [
            {"act": "103/18", "file": "103-18.pdf",
             "url": FBA + "/images/banke_podzakonski_2/odluka_o_izmjenama_odluke_o_mjenj_posl_-26_12_18_bos.pdf"},
        ],
        "repealed": {
            "čl. 30": {"by": "103/18 čl. 1", "footnote": "Član 30. Odluke o minimalnim standardima za obavljanje mjenjačkih "
                                                         "poslova (\"Službene novine Federacije BiH\", br. 95/13 i 99/13) se briše."},
            "čl. 31": {"by": "103/18 čl. 2", "footnote": "Član 31., briše se."},
        },
        "also": [FBA + "/bs/odluka-o-minimalnim-standardima-obavljanja-mjenjackih-poslovabr-sluzbene-novine-fbih",
                 FBA + "/bs/odluka-o-izmjenama-odluke-o-minimalnim-standardima-za-obavljanje-mjenjackih-poslova-brsluzbene-novine-fbih-br-10318",
                 FBA + "/images/banke_podzakonski_2/Ispravka_Odluke_Mjenjacki_poslovi_bos.pdf"],
        "notes": [
            "Decision of the Upravni odbor of the Agencija za bankarstvo Federacije Bosne i Hercegovine of 19 November 2013 (broj "
            "U.O.-01V-5/13) under the Zakon o deviznom poslovanju 47/10 čl. 47, 48 and 50, the Zakon o Agenciji za bankarstvo then in force "
            "(9/96 … 77/12) and the Zakon o bankama then in force (39/98 …). In force on the day of publication, 29. 11. 2013 (čl. 32).",
            FBA_SOURCE.format("PDFs /images/banke_podzakonski_2/Odluka_o_minimalnim_standardima_obavljanja_mjenjackih_poslova_bos.pdf and "
                              "odluka_o_izmjenama_odluke_o_mjenj_posl_-26_12_18_bos.pdf"),
            "Not an official consolidated text: the Odluka o izmjenama … of 17 December 2018 (U.O.-28-08/18; Službene novine Federacije BiH "
            "103/18, 26. 12. 2018; in force on the eighth day after publication, its čl. 3) deleted čl. 30 (the daily reports to the Agency) and "
            "čl. 31 (the annexes) without renumbering.",
            "Ispravka/dopuna 99/13 (Director of the Agency, 10 December 2013) belongs to this decision, although the Agency's site titles it as "
            "the correction of the Odluka o postupku kontrole obavljanja mjenjačkih poslova: its text adds Prilog 1 and Prilog 2, the forms of "
            "the two daily reports of čl. 30, which 95/13 had left out, and 103/18 čl. 1 cites this decision as '95/13 i 99/13'. It changes no "
            "article. The forms served only čl. 30 and 31, deleted by 103/18; they are not ingested.",
            "Still in force as far as the act lists show (gazette_toc.py --gazette fbih --from 2010 --to 2026 --match MJENJAC --match 'MINIMALNIM "
            "STANDARDIMA' --match 'IZVJESTAJIMA KOJE' --match 'DEVIZNIM? POSLOV', read 2026-12-25 up to issue 100/26; issues 2012/072, 2018/090, "
            "2019/059, 061, 2022/004 and 005 not conclusive): 103/18 is the only amending act, and no act repeals the decision. The Agency's "
            "page still posts it. The Zakon o deviznom poslovanju 47/10, on which it rests, is in force (amended by 35/26).",
            "čl. 2 takes its terms from the law and from the Government's Odluka o uslovima i načinu obavljanja mjenjačkih poslova 58/10, 49/11, "
            "which a decision in 91/26 ended; the exchange-office rules are now čl. 26 to 39 of the Uredba o provođenju pojedinih odredbi Zakona o "
            "deviznom poslovanju 91/26. The Uredba neither names nor repeals this decision. Whether the reference passes to the Uredba is a "
            "question of interpretation, not settled by any text read.",
            "Kept as printed: 'blagajničko mjestu' (čl. 2), 'softwer', 'menjačkih' (čl. 13 st. 2), '- pojavi krivotvorenih novčanica …' printed as an "
            "item of its own though it continues the item above (čl. 13 st. 2), 'novčanica koje nisu u opticaju' (čl. 19 st. 3), '(4)Potvrda' "
            "without a space (čl. 19 st. 4).",
        ],
    },
    # MH-1882: the reports a bank sends to the Agency, with the reports on exchange operations (Zakon o deviznom poslovanju čl. 47)
    "fbih-bank-reports": {
        "jurisdiction": "fbih",
        "rank": "bylaw",
        "slug": "odluka-o-izvjestajima-koje-banka-dostavlja-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine-u-"
                "nadzorne-i-statisticke-svrhe",
        "title": "Odluka o izvještajima koje banka dostavlja Agenciji za bankarstvo Federacije Bosne i Hercegovine u "
                 "nadzorne i statističke svrhe",
        "gazette": "Službene novine Federacije BiH 89/24, 98/25, 91/26",
        "published": {"issue": "89/24", "date": "2024-11-13",
                      "source": "act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-1882)"},
        "url": FBA + "/upload/docs/1_odluka_o_izvjestajima_necorep_bos_05_11_24_vps.pdf",
        "read": agency_read,
        "fix": agency_fix,
        "join_lower": True,
        "join_also": ["(ITR1),", "(INC5),"],
        "append_lines": ["28) i 29) ovog člana, koji se dostavljaju"],
        "start": "Na osnovu čl. 129. i 130. Zakona o bankama",
        "end": "Broj: U.O.-29-03/24",
        "drop": [("ODLUKU", "Član 1.")],
        "layout": {"preamble_start": "Na osnovu", "title_below": True},
        "amendments": [
            {"act": "98/25", "file": "98-25.pdf",
             "url": FBA + "/upload/docs/3_odl_o_izm_i_dop_za_nadz_i_stat_izvj_16_12_25_za_uo_bos_pnE.pdf"},
            {"act": "91/26", "file": "91-26.pdf",
             "url": FBA + "/upload/docs/odluka_izmjenama_i_dopunama_odluke_o_izvjestajima_koje_banka_dostavlja_agenciji_u_"
                          "nadzorne_i_statisticke_svrhe_STv.pdf"},
        ],
        "notes": [
            "Decision of the Upravni odbor of the Agencija za bankarstvo Federacije Bosne i Hercegovine of 5 November 2024 (broj "
            "U.O.-29-03/24) under Zakon o bankama 27/17 čl. 129 and 130, Zakon o deviznom poslovanju 47/10 čl. 47 and Zakon o "
            "Agenciji za bankarstvo FBiH 75/17 čl. 5 st. 1 tač. h, čl. 19 st. 1 tač. c; Službene novine Federacije BiH 89/24 "
            "(13. 11. 2024); in force on the eighth day after publication, applied from the reports with the financial date 31. 12. "
            "2024 (čl. 11). It replaced the decision of the same title 86/20, 43/22, 103/22, 98/23, except its čl. 2 st. 1 tač. 27) "
            "to 31), applied until 30. 6. 2025 (čl. 10).",
            FBA_SOURCE.format("PDFs /upload/docs/1_odluka_o_izvjestajima_necorep_bos_05_11_24_vps.pdf, "
                              "3_odl_o_izm_i_dop_za_nadz_i_stat_izvj_16_12_25_za_uo_bos_pnE.pdf and odluka_izmjenama_i_dopunama_"
                              "odluke_o_izvjestajima_koje_banka_dostavlja_agenciji_u_nadzorne_i_statisticke_svrhe_STv.pdf"),
            "Not an official consolidated text: the decisions on amendments U.O.-41-03/25 of 16 December 2025 (98/25, 24. 12. 2025) "
            "and U.O.-51-04/26 of 5 November 2026 (91/26, 18. 11. 2026), each in force on the eighth day after publication, applied by "
            "scripts/corpus/banking_bylaws.py (amend.py). 98/25 čl. 5 has the forms BA 53.00 to BA 56.00 (čl. 2 st. 1 tač. 40 to 43) "
            "apply from the financial date 31. 3. 2026 and those of čl. 7a from 30. 6. 2026; 91/26 names no other day of application.",
            "Readings of the amendments: 98/25 čl. 4 names 'stav (1)' of čl. 8, which has one unnumbered paragraph; 98/25 čl. 2 numbers "
            "two of its paragraphs (3); 91/26 čl. 3 st. 4 adds '(TPP-2)' after the words 'pravnim licima' of čl. 6 st. 2 tač. 2, which "
            "reads 'pravnih lica': added after those words. The list items inserted by 98/25 čl. 2 st. 1 push the old tač. 40) to 64) to "
            "44) to 68); it corrects the references in čl. 1 st. 5 and čl. 2 st. 2, 3 and 4 accordingly.",
            "Kept as printed: 'za praćenje kreditne aktivnosti banke i mjerama usmjerenim na dužnike' (čl. 7a st. 1).",
            "The forms (obrasci) and the Director's instructions for filling them in (čl. 8) are not part of the decision's PDF and are "
            "not ingested.",
            "Amendments: the act lists of Službene novine FBiH 2020–2026 (gazette_toc.py --gazette fbih --match 'IZVJESTAJIMA KOJE' "
            "--match 'STATISTICKE SVRHE', read 2026-12-25 up to issue 100/26, MH-1882; issues 2022/004 and 2022/005 list no act and "
            "were not conclusive) list 98/25 and 91/26 as the only acts amending this decision, and none repealing it.",
        ],
    },
}
# MH-3128: liquidity, interest and currency risk, ICAAP and ILAAP, SREP, systemic buffers and banks, banking groups
ACTS.update({key: {**act, "read": agency_read, "fix": agency_fix}
             for key, act in fbih_bank_risk.acts(FBA, FBA_SOURCE, FBA_SCOPE).items()})


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=sorted(ACTS))
    args = parser.parse_args()
    for key, act in ACTS.items():
        if args.only in (None, key):
            procurement.build_act(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
