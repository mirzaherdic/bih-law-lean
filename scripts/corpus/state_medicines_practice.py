#!/usr/bin/env python3
"""Ingests the state bylaws on medicines under the Zakon o lijekovima i medicinskim sredstvima 58/08 (MH-3090):
clinical trials, adverse reactions, manufacture, wholesale, quality, waste and inspection.

  python3 scripts/corpus/state_medicines_practice.py [--offline] [--only SLUG]

Twelve acts come from the act pages of Službeni glasnik BiH on sluzbenilist.ba, the two rulebooks of 97/09 from the
Agency's copies on almbih.gov.ba (the gazette gives no text of 97/09). Each act page says "Ovaj akt nije unešen na
bosanskom jeziku" but carries the Bosnian edition. Each was compared, line by line with whitespace, hyphens and quotation
marks removed, and then for word spaces, with the text layer of the free whole-issue PDF (pdf_text.py; the 2010 and 2011
issues decoded with yu_font.decode). `fixes` holds what was corrected ("old", "new"; "old" must occur exactly once);
the word spaces of 52/26 are in transcribed/state-klinicke-studije-52-26-razmaci.json (line, old, new).
fetch_act.py's splitter runs in-process; --offline re-splits the originals already in raw/.
"""
import argparse
import datetime as dt
import html
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import fetch_act  # noqa: E402

ROOT = HERE.parent.parent
AKT = "https://www.sluzbenilist.ba/page/akt/"
PDF = "https://www.sluzbenilist.ba/page/PdfDownload?BrojIzdanja={n}&NivoIzdavanja_FK=1&GodinaIzdanja={y}"
ALMBIH = "https://almbih.gov.ba/wp-content/uploads/"
TRANSCRIBED = HERE / "transcribed"

CHECK = ("Amendment check (2026-12-29, MH-3090): the act lists of Službeni glasnik BiH 2008-2026 (gazette_toc.py --gazette "
         "bih, by title and by issuing body, 2026 to its 89th issue) show no {found}. The issues listing no act are named in "
         "corpus/sources/state--medicines-practice.md.")
PAGE = ("Source: the act page {url}, which says 'Ovaj akt nije unešen na bosanskom jeziku' but carries the Bosnian edition. "
        "Compared line by line, whitespace, hyphens and quotation marks removed, and then for word spaces, with the text layer "
        "of the free issue PDF ({pdf}): {result}.")
COPY = ("Source: the Agency's retyped copy {url}, headed 'Godina XIII Utorak, 15. prosinca/decembra 2009. … bosanski jezik'. "
        "NOT the gazette page: sluzbenilist.ba lists the title in 97/09 without a text, and its issue PDF needs a "
        "subscription. Quote its words for a finding only with this caveat.")
LAW = "Zakon o lijekovima i medicinskim sredstvima 58/08"
MINISTER = "Adopted by the Minister of Civil Affairs on the proposal of the Agency's Expert Council under "
COUNCIL = "Adopted by the Agency's Expert Council on the director's proposal under "
NONE = "no difference"

ACTS = {
    "pravilnik-o-klinickim-studijama-lijeka": {
        "title": "Pravilnik o kliničkim studijama lijeka", "gazette": "52/26", "akt": "cscaphfDuK8=", "articles": 89,
        "date": "2026-07-24", "tables": 1, "fixes": [("Član 53,", "Član 53.")], "annexes": r"ANEKS ([IVX]+) - (.+)", "annex_name": "Aneks",
        "joins": ["savjetuje o kliničkim, etičkim", "obzir sve karakteristike kliničkog", "koje je sprovedeno u BiH. Obez",
                  "o kliničkim ispitivanjima lijekovima. U tu", "ispitivanja s tim proizvodom ili aktivnom",
                  "aktivnoj supstanci, naručilac ispitivanja odabraće", "i lijeka komparatora ili placeba;"],
        "line_fixes": "state-klinicke-studije-52-26-razmaci.json",
        "result": "no difference of substance; about a hundred places where the page's text recognition lost or added a word space "
                  "or misread a letter ('lij ek', 'da je' run together, 'rn' read as 'm') are corrected from the print",
        "found": "amendment",
        "notes": [
            MINISTER + "čl. 56 st. (4) of the " + LAW + "; signed 26. 6. 2026. In force and applied from the eighth day after "
            "publication (čl. 89), 1. 8. 2026. It transposes Regulation (EU) 536/2014.",
            "Transition: the provisions on the portal and database apply within 6 months of the notice under čl. 81 st. (2) (čl. "
            "86). Clinical trials approved under 4/10 continue under 4/10 for up to one year after entry into force (čl. 87), "
            "i.e. to 1. 8. 2027. Čl. 88 repeals čl. 3 to 33 of 4/10 'koje uređuju kliničko ispitivanje lijeka'; the rules of "
            "4/10 on medical devices stay.",
            "The entries 'Aneks I' to 'Aneks VI' are the six annexes, each with articles numbered anew from 1: one paragraph per "
            "annex article ('Član N.' with its lines), chapter and section titles as paragraphs of their own, the rows of Tabela 1 "
            "(Aneks I) with ' | ' between cells. Cite them as 'Aneks I, čl. 5'.",
            "Printed as in the gazette (not corrected): 'stoje', 'defmisan' (for 'definisan'), 'regulatome', 'štavljenje', 'Aneksane', "
            "'IINFORMISANI'; the heading of čl. 53 ends in a comma ('Član 53,')."],
    },
    "pravilnik-o-klinickom-ispitivanju-lijeka-i-medicinskog-sredstva": {
        "title": "Pravilnik o kliničkom ispitivanju lijeka i medicinskog sredstva", "gazette": "4/10", "akt": "bSgzrtnIre0=",
        "articles": 42, "date": "2010-01-19",
        "result": "no difference, setting aside the letters q, w and x, which the YU font decoder misreads",
        "found": "amendment; čl. 3 to 33 were repealed in part by 52/26 čl. 88",
        "notes": [
            MINISTER + "čl. 56 st. (4) and čl. 120 st. (6) of the " + LAW + "; signed 10. 12. 2009. Čl. 42: in force 'danom "
            "donošenja', i.e. 10. 12. 2009, before its publication on 19. 1. 2010. Čl. 41 ends the entity rulebooks FBiH 61/04, "
            "56/05 and RS 64/05, 23/07.",
            "Partly repealed: 52/26 čl. 88 repeals, from 1. 8. 2026, čl. 3 to 33 'koje uređuju kliničko ispitivanje lijeka'. Trials of "
            "medicines approved under this rulebook continue under it until at most 1. 8. 2027 (52/26 čl. 87), and its rules on trials "
            "of medical devices stay in force. The text is therefore kept whole: before using čl. 3 to 33 as current law, "
            "check that the norm concerns a medical device or a trial already running.",
            "Annexes not in the gazette: Aneksi I to VI (forms, documentation, the Helsinki declaration) are printed neither in 4/10 "
            "nor on the act page. The Agency's copy (" + ALMBIH + "2023/09/klinicka_bos.pdf) adds them; not ingested."],
    },
    "pravilnik-o-nacinu-prijavljivanja-prikupljanja-i-pracenja-nezeljenih-reakcija-na-lijekove": {
        "title": "Pravilnik o načinu prijavljivanja, prikupljanja i praćenja neželjenih reakcija na lijekove",
        "gazette": "27/26", "akt": "9KOYSbw2pgo=", "articles": 29, "date": "2026-04-17", "repeated": ("Član 19.", "Član 23."),
        "result": "no difference, except that the page prints čl. 19 to 22 twice in the same words and the print once; the "
                  "repetition is left out",
        "found": "amendment",
        "notes": [
            COUNCIL + "čl. 72 st. (3) of the " + LAW + "; signed 27. 3. 2026. In force on the day of publication (čl. 29), "
            "17. 4. 2026. Čl. 28 repeals the rulebook of the same title 58/12, also in the corpus.",
            "Printed as in the gazette (not corrected): 'neželjeni događaj je je' (čl. 2 st. (1) tač. e)."],
    },
    "pravilnik-o-nacinu-prijavljivanja-prikupljanja-i-pracenja-nezeljenih-reakcija-na-lijekove-58-12": {
        "title": "Pravilnik o načinu prijavljivanja, prikupljanja i praćenja neželjenih reakcija na lijekove (58/12)",
        "gazette": "58/12", "akt": "URZ5zfvxAu8=", "articles": 17, "date": "2012-07-30",
        "joins": ["upozorenja ili mjere opreza, smanjenje", "pri primjeni lijeka, i to bez odgode."],
        "fixes": [("(Predmet pravilnika)", "(Predmet Pravilnika)"),
                  ("(Izmjene i dopune pravilnika)", "(Izmjene i dopune Pravilnika)")],
        "result": "two differences, corrected from the print: the capital in 'Pravilnika' in the headings of čl. 1 and 15",
        "found": "amendment; it was replaced by 27/26",
        "notes": [
            "No longer in force: repealed by čl. 28 of the rulebook of the same title 27/26 from 17. 4. 2026. In force from 7. 8. 2012 "
            "(čl. 17, the eighth day after publication) to 16. 4. 2026.",
            COUNCIL + "čl. 72 of the " + LAW + "; signed 6. 7. 2012. Čl. 16 ends the rulebook on collecting adverse effects of "
            "medicines 97/09, which is not ingested.",
            "Annexes not transcribed: the reporting forms (Prilog 1 and following), five images on the act page."],
    },
    "pravilnik-o-uslovima-za-proizvodnju-lijeka": {
        "title": "Pravilnik o uslovima za proizvodnju lijeka", "gazette": "73/14", "akt": "xQsbT37er24=", "articles": 30,
        "date": "2014-09-15", "fixes": [("entitetsko Ministarstavo zdravlja", "entitetsko ministarstvo zdravlja")],
        "result": "one difference, corrected from the print: 'entitetsko ministarstvo zdravlja', where the page has 'Ministarstavo'",
        "found": "amendment",
        "notes": [
            MINISTER + "čl. 58 st. (9) of the " + LAW + "; signed 22. 8. 2014. In force the eighth day after publication (čl. 30), "
            "23. 9. 2014. It ends the entity and Brčko District rulebooks on the subject, without naming them.",
            "Annex not transcribed: Prilog 1, the application form for the manufacturing licence, two images on the act page."],
    },
    "pravilnik-o-dobroj-proizvodnoj-praksi-gmp-za-lijekove": {
        "title": "Pravilnik o dobroj proizvodnoj praksi (GMP) za lijekove", "gazette": "24/10", "akt": "cUtPHUKohz4nh78h77ojk=",
        "articles": 24, "date": "2010-03-29", "tables": 4, "annexes": "gmp", "joins": ["održavanje;", "granične vrijednosti za kritične promjenljive"],
        "fixes": [("od jednog m\ufffd za zone", "od jednog m³ za zone"), ("jedna čestica/m\ufffd.", "jedna čestica/m³."),
                  ("iznad 70\ufffdC", "iznad 70°C"), ("za čestice veličine 0,5 mm.", "za čestice veličine 0,5 µm."),
                  ("veličine 5 mm ili većih od 5 mm.", "veličine 5 µm ili većih od 5 µm.")],
        "cells": [("0,5 mm (d)", "0,5 µm (d)"), ("5 mm", "5 µm"), ("čestica3 jednak", "čestica/m³ jednak")],
        "result": "no difference in the articles, setting aside q and w, which the YU font decoder misreads; in Dodatak 1 the page "
                  "loses signs that are restored from the print: 'm³' and '°C' (unreadable characters), 'µm' for particle sizes (the page "
                  "has 'mm'), 'čestica/m³' in the head of the particle table (so in the Croatian and Serbian editions; the Bosnian one "
                  "prints 'čestica³') and '<1' in the row for class A of the table of microbiological limits (empty on the page)",
        "found": "amendment or later rulebook on good manufacturing practice for medicines (49/18 is for medical gases only)",
        "notes": [
            MINISTER + "čl. 58 st. (9) of the " + LAW + "; signed 8. 3. 2010. In force the eighth day after publication (čl. 24), "
            "6. 4. 2010, and applied until the rules transposing the EU directives are adopted.",
            "The title 'POGLAVLJE I - Kontrola primjene Pravilnika' is printed under the heading 'Član 3.'; it is recorded as the "
            "chapter of čl. 3.",
            "The annex is ingested: 'Prilog 1' (Načela i smjernice GMP, chapters I to IX), 'Dodatak 1' to 'Dodatak 14' and 'Rječnik' "
            "(the glossary after the supplements; those of Dodaci 10 and 11 stay in them). One printed line is one paragraph, list "
            "items stay with the paragraph they belong to, table rows have ' | ' between cells. It is a translation of the EU GMP guide "
            "as of its time.",
            "Tabela 1 and Tabela 2 of Dodatak 9 (labels of medicines for clinical trials; release of batches) are three images on the act "
            "page, transcribed by eye from them (scripts/corpus/transcribed/state-dobra-proizvodna-praksa-24-10-tabele.txt). '[prazno]' "
            "stands for an empty cell; ' / ' separates the lines of a cell, which in rows e) and f) belong to the cases listed in the "
            "first cell in an order that the print does not make clear."],
    },
    "pravilnik-o-dobroj-proizvodjackoj-praksi-za-medicinske-gasove": {
        "title": "Pravilnik o dobroj proizvođačkoj praksi za medicinske gasove", "gazette": "49/18", "akt": "TkGRSaDgtv0=",
        "articles": 52, "date": "2018-07-17",
        "fixes": [("primjenjeni proces", "primijenjeni proces"), ("koji se štampaju.", "koji se štampaju,"), ("posuda i njihov serijski broj.", "posuda i njihov serijski broj,"),
                  ("(4) koliko nije", "(4) Ukoliko nije"), ("ispod-1500C", "ispod -1500C"), ("mogu\x1fću", "moguću")],
        "result": "six small differences, corrected from the print: 'primijenjeni proces', 'štampaju,', 'serijski broj,', '(4) Ukoliko "
                  "nije', and the word break in 'ispod -1500C' and 'moguću'",
        "found": "amendment",
        "notes": [
            COUNCIL + "čl. 16 st. (1) tač. f) of the " + LAW + ", session of 14. 6. 2018; signed 29. 6. 2018. In force the eighth day "
            "after publication (čl. 52), 25. 7. 2018. Čl. 50 gives the entity ministries of health 90 days to set the conditions "
            "for premises and staff; čl. 51 gives manufacturers 180 days to align.",
            "In čl. 2 the degree sign is a raised '0', flat in the source: '+ 200C', '+ 500C', 'ispod -1500C' and '-500C' stand for 20, 50, "
            "-150 and -50 °C."],
    },
    "pravilnik-o-uslovima-za-obavljanje-prometa-lijekova-na-veliko": {
        "title": "Pravilnik o uslovima za obavljanje prometa lijekova na veliko", "gazette": "49/14", "akt": "FXekVc4waYA=",
        "articles": 33, "date": "2014-06-24", "result": NONE, "found": "amendment",
        "notes": [
            MINISTER + "čl. 65 st. (2) of the " + LAW + "; signed 10. 6. 2014. In force the eighth day after publication (čl. 33), "
            "2. 7. 2014. It ends, with exceptions, the entity rulebooks FBiH 45/03, 10/05 and RS 9/08.",
            "Annex not transcribed: Prilog 1, the application form for the wholesale licence with its list of documents, two images on "
            "the act page."],
    },
    "pravilnik-o-dobroj-distributivnoj-praksi-gdp-lijekova-za-humanu-upotrebu": {
        "title": "Pravilnik o dobroj distributivnoj praksi (GDP) lijekova za humanu upotrebu", "gazette": "75/13",
        "akt": "MfOrD95jhMU=", "articles": 50, "date": "2013-09-30",
        "first_article": "state-dobra-distributivna-praksa-75-13-cl-1.txt",
        "fixes": [("snadbijevanje", "snabdijevanje"), ("obavijesititi", "obavijestiti"), ("farmacutskog", "farmaceutskog")],
        "result": "the page lacks čl. 1, which is taken from the text layer of the PDF; three spellings are corrected from the print "
                  "('snabdijevanje', 'obavijestiti', 'farmaceutskog'); čl. 37 st. (3) to (6) are on the page but not in the Bosnian print (see "
                  "the note on čl. 37)",
        "found": "amendment",
        "notes": [
            COUNCIL + "čl. 47 st. (3) of the " + LAW + ", 19th session of 17. 7. 2013; signed 19. 9. 2013. In force the eighth day "
            "after publication (čl. 50), 8. 10. 2013. Čl. 49 ends the entity rulebooks FBiH 38/02 and RS 81/02.",
            "Čl. 37: the text layer of the Bosnian print has only st. (1) and (2) and goes on with Poglavlje VIII; the act page has six "
            "paragraphs, and so have the Croatian and Serbian prints of the same issue, in the same sense. St. (3) to (6) are kept from "
            "the act page: say so in a finding that quotes them."],
    },
    "pravilnik-o-nacinu-kontrole-kvaliteta-lijeka": {
        "title": "Pravilnik o načinu kontrole kvaliteta lijeka", "gazette": "97/09",
        "url": ALMBIH + "2023/09/pravilnik_o_nacinu_kontrole_kvaliteta_bos.pdf", "date": "2009-12-15",
        "ids": [*range(1, 45), 10, 11, 12], "end": "Broj: 01-07-2877-1/09",
        "joins": ["prihvaćenom u postupku izdavanja odobrenja,"],
        "item_lines": True,
        "found": "amendment",
        "notes": [
            COUNCIL + "čl. 16 and čl. 79 st. (5) of the " + LAW + ", 6th session of 1. 10. 2009; signed 17. 11. 2009. In force 'danom "
            "donošenja' (last article), before its publication on 15. 12. 2009; whether the adoption is the session or the signature, "
            "the text does not say.",
            "The final articles after čl. 44 are numbered 10, 11 and 12 again, as printed (in the ids of the coverage: 'čl. 10@2', "
            "'čl. 11@2', 'čl. 12@2').",
            "Layout only: lettered items that the copy runs on in one line (čl. 39 and 41) each have a line of their own, and a "
            "sentence broken over two lines (čl. 38 tač. d) is joined.",
            "Annexes not transcribed: Prilozi 1 to 3, forms for requesting a quality control.",
            "Printed as in the copy (not corrected): čl. 33 numbers its fourth paragraph '(2)'; čl. 4 has a last paragraph without a "
            "number; 'kavaliteta', 'paramertima', 'ipodnosioca', 'institucija Brčko Distrikta. .'; quotation marks around references "
            "('„iz stava 1. ovoga člana“'), some of them unpaired."],
    },
    "pravilnik-o-nacinu-pracenja-neispravnosti-u-kvalitetu-lijeka": {
        "title": "Pravilnik o načinu praćenja neispravnosti u kvalitetu lijeka", "gazette": "97/09",
        "url": ALMBIH + "2023/09/pravilnik_o_nacinu_pracenja_neispravnosti_u_kvalitetu_bos.pdf", "articles": 12,
        "date": "2009-12-15", "end": "Broj:01-07-2878-1/09",
        "joins": ["će biti dostupna zdravstvenim", "člana 5. stav (1) ovoga pravilnika“ zabraniti", "će Ministarstvu civilnih",
                  "posljedice po zdravlje, ali"],
        "found": "amendment",
        "notes": [
            COUNCIL + "čl. 16 and čl. 79 st. (5) of the " + LAW + ", 6th session of 1. 10. 2009; signed 17. 11. 2009. In force 'danom "
            "donošenja' (čl. 12), before its publication on 15. 12. 2009; whether the adoption is the session or the signature, the "
            "text does not say.",
            "Layout only: four sentences that the copy breaks over two lines (čl. 6, 7 and 9) are joined.",
            "Annex not transcribed: Prilog 1, the form for reporting a quality defect.",
            "Printed as in the copy (not corrected): 'kavalitetu', 'njerama'; čl. 9 numbers its only paragraph '(1)'."],
    },
    "pravilnik-o-zbrinjavanju-farmaceutskog-otpada": {
        "title": "Pravilnik o zbrinjavanju farmaceutskog otpada", "gazette": "23/11", "akt": "XRjnRGc2DoY=", "articles": 19,
        "date": "2011-03-29", "result": NONE, "found": "amendment",
        "notes": [
            MINISTER + "čl. 94 and 123 of the " + LAW + "; signed 21. 2. 2011. In force the eighth day after publication (čl. 19), "
            "6. 4. 2011; 60 days to align."],
    },
    "pravilnik-o-nacinu-provodjenja-farmaceutsko-inspekcijskog-nadzora": {
        "title": "Pravilnik o načinu provođenja farmaceutsko-inspekcijskog nadzora", "gazette": "23/11", "akt": "rOChhos1hbs=",
        "articles": 42, "date": "2011-03-29", "result": NONE, "found": "amendment",
        "notes": [
            MINISTER + "čl. 124 st. (3) of the " + LAW + "; signed 3. 3. 2011. In force the eighth day after publication (čl. 42), "
            "6. 4. 2011."],
    },
    "pravilnik-o-polaganju-ispita-za-farmaceutskog-inspektora": {
        "title": "Pravilnik o polaganju ispita za farmaceutskog inspektora", "gazette": "59/11", "akt": "781tosUcgG0=",
        "articles": 13, "date": "2011-07-25", "result": NONE, "found": "amendment",
        "notes": [
            MINISTER + "čl. 125 st. (2) of the " + LAW + "; signed 6. 7. 2011. In force the eighth day after publication (čl. 13), "
            "2. 8. 2011."],
    },
}

ITEM = re.compile(r"^([-–•]\s*|\(?[a-zčćžšđ]\)|\(?\d{1,2}\)|[IVX]+\.\s|[IVX]+\)\s)")
DIVISION = re.compile(r"^(POGLAVLJE|ODJELJAK) ")


def one(lines: list[str], test) -> int:
    hits = [i for i, line in enumerate(lines) if test(line)]
    if len(hits) != 1:
        raise SystemExit(f"expected one line, found {hits}")
    return hits[0]


def replace_once(lines: list[str], old: str, new: str) -> None:
    i = one(lines, lambda line: old in line)
    if lines[i].count(old) != 1:
        raise SystemExit(f"{old!r} is repeated in its line")
    lines[i] = lines[i].replace(old, new)


def tables(lines: list[str], raw: bytes, spec: dict) -> None:
    """Replaces the lines of each HTML table (one per cell) by its rows, cells joined by " | "."""
    found = re.findall(r"(?is)<table.*?</table>", raw.decode("utf-8"))
    if len(found) != spec["tables"]:
        raise SystemExit(f"{len(found)} tables")
    for table in found:
        flat = fetch_act.lines_of(table.encode("utf-8"), "t.html", "text/html")
        at = [i for i in range(len(lines)) if lines[i:i + len(flat)] == flat]
        if len(at) != 1:
            raise SystemExit(f"table {flat[:3]} found {len(at)} times")
        rows = []
        for row in re.findall(r"(?is)<tr.*?</tr>", table):
            cells = [" ".join(html.unescape(re.sub(r"<[^>]+>", " ", c)).split())
                     for c in re.findall(r"(?is)<t[dh][^>]*>(.*?)</t[dh]>", row)]
            if cells[0] == "A" and len(cells) == 5 and not any(cells[1:]):
                cells[1:] = ["<1"] * 4   # Dodatak 1 of 24/10: printed, empty on the page
            for old, new in spec.get("cells", []):
                cells = [new if c == old else c.replace(old, new) if len(old) > 12 else c for c in cells]
            cells = [c.replace("IĆH-a", "ICH-a") for c in cells]
            if any(cells):
                rows.append(" | ".join(c for c in cells if c))
        lines[at[0]:at[0] + len(flat)] = rows


def grouped(lines: list[str]) -> list[str]:
    """One paragraph per line; a list item stays in the paragraph above it."""
    out: list[str] = []
    for line in lines:
        if out and ITEM.match(line):
            out[-1] += "\n" + line
        else:
            out.append(line)
    return out


def by_article(lines: list[str]) -> list[str]:
    """Annexes of 52/26: one paragraph per annex article, titles of chapters and sections apart."""
    out: list[str] = []
    fresh = True
    for line in lines:
        if DIVISION.match(line) or line.startswith("Član ") and re.fullmatch(r"Član \d+\.", line) or fresh:
            out.append(line)
        else:
            out[-1] += "\n" + line
        fresh = bool(DIVISION.match(line))
    return out


def gmp_annexes(lines: list[str]) -> list[dict]:
    pictures = (TRANSCRIBED / "state-dobra-proizvodna-praksa-24-10-tabele.txt").read_text(encoding="utf8").splitlines()
    at = one(lines, lambda line: line.startswith("(1) Ovi faktori su rezimirani"))
    lines = lines[:at] + pictures + lines[at:]
    if lines[0] != "PRILOG 1 PRAVILNIKA":
        raise SystemExit("no Prilog 1")
    starts = [0] + [i for i, line in enumerate(lines) if re.fullmatch(r"DODATAK \d+", line)]
    if len(starts) != 15:
        raise SystemExit(f"{len(starts)} parts")
    glossary = max(i for i, line in enumerate(lines) if line == "RJEČNIK")
    out = []
    for k, start in enumerate(starts):
        end = starts[k + 1] if k + 1 < len(starts) else glossary
        heading, body = lines[start + 1], lines[start + 2:end]
        while k and body and body[0] == body[0].upper() and not re.match(r"\d", body[0]):
            heading += " " + body.pop(0)
        out.append({"article": f"Dodatak {k}" if k else "Prilog 1", "heading": heading, "paragraphs": grouped(body)})
    out.append({"article": "Rječnik", "paragraphs": grouped(lines[glossary + 1:])})
    return out


def split(slug: str, spec: dict, raw: bytes, name: str) -> list[dict]:
    pdf = name.endswith(".pdf")
    lines = fetch_act.lines_of(raw, name, "application/pdf" if pdf else "text/html")
    if spec.get("line_fixes"):
        for n, old, new in json.loads((TRANSCRIBED / spec["line_fixes"]).read_text(encoding="utf8")):
            if lines[n - 1].count(old) != 1:
                raise SystemExit(f"{slug} line {n}: {old!r} not found once")
            lines[n - 1] = lines[n - 1].replace(old, new)
    if spec.get("tables"):
        # the fixes above touch one cell of the table of 52/26, which is matched as it stands on the page
        lines = [line.replace("zemlji ICH-a te ispitivani", "zemlji IĆH-a te ispitivani") for line in lines]
        tables(lines, raw, spec)
    lines = lines[one(lines, lambda line: re.match(r"Na (osnovu|temelju) član", line)):]
    if not pdf:
        lines = lines[:one(lines, lambda line: line.startswith("Pretplatnici imaju dodatne pogodnosti"))]
    for old, new in spec.get("fixes", []):
        replace_once(lines, old, new)
    for start in spec.get("joins", []):
        i = one(lines, lambda line: line.startswith(start))
        lines[i - 1:i + 1] = [lines[i - 1] + " " + lines[i]]
    if slug == "pravilnik-o-klinickim-studijama-lijeka":   # titles and list items run on in one line
        lines = [part for line in lines for part in re.split(r"(?<=\.) (?=(?:ODJELJAK|POGLAVLJE) [A-ZIVX]+ ?- )|(?<=;) (?=[b-z]{1,3}\) )", line)]
    if spec.get("item_lines"):   # "…; c)apoteke." and "a)Naziv …,b)Naziv …"
        lines = [part for line in lines for part in re.split(r"(?<=[;,])\s*(?=[a-n]\)[A-Za-zČĆŽŠĐ])", line)]
    if spec.get("repeated"):
        first, after = spec["repeated"]
        a, b = [i for i, line in enumerate(lines) if line == first]
        end = one(lines, lambda line: line == after)
        if lines[a:b] != lines[b:end]:
            raise SystemExit(f"{slug}: the repeated articles differ")
        lines = lines[:b] + lines[end:]
    if spec.get("first_article"):
        i = one(lines, lambda line: line == "Član 2.")
        text = (TRANSCRIBED / spec["first_article"]).read_text(encoding="utf8").splitlines()
        lines[i:i] = ["Član 1.", *text]
    if spec.get("annexes") == "gmp":
        i = one(lines, lambda line: line == "Član 3.")
        lines[i], lines[i + 1] = lines[i + 1], lines[i]
    end = one(lines, lambda line: line.startswith(spec["end"]) if spec.get("end")
              else bool(re.match(r"Broj ?\d\d-\d\d", line)))
    articles = fetch_act.split_articles(lines[:end], allow_irregular=bool(spec.get("ids")))
    expected = [f"čl. {n}" for n in spec.get("ids") or range(1, spec["articles"] + 1)]
    if [a["article"] for a in articles] != expected:
        raise SystemExit(f"{slug}: unexpected articles {[a['article'] for a in articles]}")
    tail = lines[end:]
    if spec.get("annexes") == "gmp":
        articles += gmp_annexes(tail[tail.index("PRILOG 1 PRAVILNIKA"):])
    elif spec.get("annexes"):
        starts = [(i, m) for i, line in enumerate(tail) if (m := re.fullmatch(spec["annexes"], line))]
        for k, (i, m) in enumerate(starts):
            body = tail[i + 1:starts[k + 1][0] if k + 1 < len(starts) else len(tail)]
            title, _, chapter = m[2].partition(" POGLAVLJE ")   # Aneks II runs its first chapter on in one line
            if chapter:
                body.insert(0, "POGLAVLJE " + chapter)
            articles.append({"article": f"{spec['annex_name']} {m[1]}", "heading": title, "paragraphs": by_article(body)})
    text = json.dumps(articles, ensure_ascii=False)
    if "\ufffd" in text or re.search(r"\\u00[01]", text):
        raise SystemExit(f"{slug}: unreadable character left")
    return articles


def build(slug: str, offline: bool) -> None:
    spec = ACTS[slug]
    folder = ROOT / "corpus" / "state" / slug
    number, year = spec["gazette"].split("/")
    url = spec.get("url") or AKT + spec["akt"]
    name = f"{number}-20{year}" + (".pdf" if url.endswith(".pdf") else ".html")
    raw_file = folder / "raw" / name
    if not offline:
        raw_file.parent.mkdir(parents=True, exist_ok=True)
        raw_file.write_bytes(fetch_act.download(url)[0])
    articles = split(slug, spec, raw_file.read_bytes(), name)
    old = json.loads((folder / "meta.json").read_text(encoding="utf8")) if (folder / "meta.json").exists() else {}
    source = COPY.format(url=url) if spec.get("url") else PAGE.format(
        url=url, pdf=PDF.format(n=number, y="20" + year), result=spec["result"])
    meta = {
        "title": spec["title"], "jurisdiction": "state", "rank": "bylaw", "gazette": f"Službeni glasnik BiH {spec['gazette']}",
        "source_urls": [url],
        "fetched_at": old.get("fetched_at") if offline and old.get("fetched_at")
        else dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False, "articles": fetch_act.count_articles(articles),
        "published": {"issue": spec["gazette"], "date": spec["date"],
                      "source": f"act list of Službeni glasnik BiH {spec['gazette']} on sluzbenilist.ba (gazette_toc.py, MH-3090)"},
        "notes": [*spec["notes"], source, CHECK.format(found=spec["found"])],
    }
    for key in ("norms_partial", "validity"):
        if old.get(key):
            meta[key] = old[key]
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    with open(folder / "articles.jsonl", "w", encoding="utf8") as out:
        for article in articles:
            out.write(json.dumps(article, ensure_ascii=False) + "\n")
    print(f"{folder.relative_to(ROOT)}: {meta['articles']} articles, {len(articles)} entries")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in raw/")
    parser.add_argument("--only", choices=sorted(ACTS), help="one act")
    args = parser.parse_args()
    for slug in ([args.only] if args.only else ACTS):
        build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
