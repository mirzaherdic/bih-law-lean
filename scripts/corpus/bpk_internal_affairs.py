#!/usr/bin/env python3
"""Ingests the internal affairs laws of Bosansko-podrinjski kanton Goražde (roadmap phase 5; MH-188) from Službene
novine Bosansko-podrinjskog kantona Goražde.

  python3 scripts/corpus/bpk_internal_affairs.py [--offline] [--only SLUG]

The canton's laws on internal affairs and police officials, each in its current version:

  * Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde, 6/15 (no amending act; bylaws and decisions
    cite it as "broj: 6/15" through 2026);
  * Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde, 13/19, with the corrections of misprints
    7/20 and 2/21 (Ispravka štamparske greške, by the Secretary of the Assembly) and the amending law 11/21 applied by
    amend.py (cited in 2026 as "broj: 13/19, 7/20, 2/21 i 11/21").

Edit list: scripts/corpus/amendments/canton-bosansko-podrinjski-<slug>.json.

Source and layout: the whole issues the Government posts on bpkg.gov.ba ('Službene novine BPK Goražde'), read with
the functions of zdk_education.py (lines rejoined, hyphens at line ends decided from the act's own text or from lists
read on the page, the act cut from its title to its signature, split into articles and checked word for word against
the cut text). The running header of every page ("Broj 13 – strana 1786", "05. novembar/studeni 2019.", on one line
or two) and the masthead block of each issue's first page ("Godina XXII–Broj 13", the date, "GORAŽDE", the price of
the subscription), which the text layer gives inside the first column's text, are dropped. The two base laws are
printed in Bosnian only; 2/21 and 11/21 are printed in Cyrillic only (the Serbian edition), so the text those two
insert is in Cyrillic, as the amending act prints it (corpus/README.md: inserted text keeps the amendment's wording).

--offline uses the issues already in each act's raw/ folder.
"""
import argparse
import dataclasses
import io
import datetime as dt
import json
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
sys.path.insert(0, str(HERE))

import amend  # noqa: E402
import fetch_act  # noqa: E402
import pdf_text  # noqa: E402
import usk_education as usk  # noqa: E402
import zdk_education as zed  # noqa: E402
from fetch_act import check_sequence, count_articles, split_articles  # noqa: E402

JURISDICTION = "canton-bosansko-podrinjski"
GAZETTE_NAME = "Službene novine Bosansko-podrinjskog kantona Goražde"
LISTING = "https://bpkg.gov.ba/sluzbene-novine/7102/sluzbene-novine-bpk-gorazde/"

# Each issue: its URL on bpkg.gov.ba (as the listing links it), its date and its masthead (as printed), and the
# pages of the file read here (first, last; 1-based), which hold the act or the correction.
ISSUES = {
    "6/15": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-06-151.pdf", "2015-06-25",
             "Godina XVIII–Broj 6, 25. jun/lipanj 2015.", (1, 31)),
    "13/19": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-13-19.pdf", "2019-11-05",
              "Godina XXII–Broj 13, 05. novembar/studeni 2019.", (1, 57)),
    "7/20": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-07-20.pdf", "2020-06-19",
             "Godina XXIII–Broj 7, 19. jun/lipanj 2020.", (222, 223)),
    "2/21": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-02-21-1.pdf", "2021-02-26",
             "Година XXIV–Број 2, 26. фебруар/вељача 2021.", (301, 302)),
    "11/21": ("https://www.bpkg.gov.ba/media/images/2011/07/novine-11-21.pdf", "2021-11-19",
              "Година XXIV– Брoj 11, 19. новембар/студени 2021.", (1, 6)),
}

MONTH = r"[a-zčćžšđа-яђјљњћџ]+/[a-zčćžšđа-яђјљњћџ]+"
PAGE = r"(Broj|Број|Брoj) \d+ – (strana|страна) \d+"
DATE = r"\d{1,2}\. " + MONTH + r" \d{4}\.?"
# The running header (page number and date, on one line or two, in either order).
HEADER = re.compile(rf"^({PAGE}|{DATE}|{PAGE} {DATE}|{DATE} {PAGE})$")
# The masthead block of an issue's first page, which the text layer gives after the first column's text.
MASTHEAD = re.compile(r"^(Godina|Година) [XVIL]+\s*[–-]\s*(Broj|Број|Брoj) \d+$")
MASTHEAD_END = re.compile(r"40 (KM|КМ)$")


def read_pages(raw: bytes, pages: tuple[int, int]) -> list:
    """pdf_text.page_lines (white glyphs dropped) of the pages first to last only: the issues run to 300 pages,
    and the acts read here take a few of them."""
    reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
    interpreter = pdf_text.PageReader(reader, None, True)
    out = []
    for page in reader.pages[pages[0] - 1:pages[1]]:
        box = page.mediabox
        out.append((float(box.bottom), float(box.top), pdf_text.to_lines(interpreter.page(page))))
    return out


def page_lines(raw: bytes, pages: tuple[int, int], bare: tuple[str, ...] = ()) -> list:
    """The issue's pages as pdf_text.page_lines gives them, the running header and the first page's masthead block
    (from 'Godina … Broj N' to the price line '… – 40 KM') dropped. `bare`: article headings printed without the word
    'Član' (6/15: '81.' on a line of its own), each a line found once in the issue, read as 'Član 81.' before lines are
    joined (otherwise the number would be joined to the article's title)."""
    out = []
    found = {b: 0 for b in bare}
    for n, (bottom, top, lines) in enumerate(read_pages(raw, pages), pages[0] - 1):
        kept, skipping = [], False
        for line in lines:
            if n == 0 and MASTHEAD.match(line.text):
                skipping = True
            if skipping:
                skipping = not MASTHEAD_END.search(line.text)
                continue
            if HEADER.match(line.text):
                continue
            if line.text in found:
                found[line.text] += 1
                line = dataclasses.replace(line, text="Član " + line.text)
            kept.append(line)
        if n == 0 and skipping:
            raise SystemExit("the masthead block has no price line")
        out.append((bottom, top, kept))
    if any(k != 1 for k in found.values()):
        raise SystemExit(f"bare article headings not found once: {found}")
    return out


DIVISION = re.compile(r"^(DIO|POGLAVLJE) ")


def join_titles(lines: list[str], hyphens: list) -> tuple[list[str], list[str]]:
    """A division title printed over several lines ('POGLAVLJE X – (PRELAZNE I ZAVR-' / 'ŠNE ODREDBE)') is one title:
    the lines in capitals after a line that starts with DIO or POGLAVLJE, up to the next article, section
    ('Odjeljak …') or division, are joined to it (a hyphen at a line end decided as in the text, resolve_hyphens)."""
    out: list[str] = []
    joined = []
    in_title = False
    for line in lines:
        if DIVISION.match(line):
            in_title = True
            out.append(line)
            continue
        if in_title and line.upper() == line and not fetch_act.ARTICLE.match(line):
            joined.append(f"{out[-1]!r} / {line!r}")
            out[-1] = usk.join(out[-1], line, hyphens)
            continue
        in_title = False
        out.append(line)
    return out, joined


def raw_name(number: str) -> str:
    return ISSUES[number][0].rsplit("/", 1)[1]


def fetch(number: str, folder: Path, offline: bool) -> bytes:
    return usk.fetch(ISSUES[number][0], folder / "raw" / raw_name(number), offline)


TITLES = ("Z A K O N", "З А К О Н")
SIGNATURE = re.compile(r"^(Broj|Број|Брoj):")


def cut(lines: list[str], act: dict) -> list[str]:
    """The act from its title (the first title line after its item number) to the line before its signature."""
    # the item number is a line of its own, or the layout step joined it to the enacting clause after it ('327 Na osnovu
    # poglavlja IV, …')
    item = next(i for i, line in enumerate(lines) if line == act["item"] or line.startswith(act["item"] + " Na osnovu"))
    start = next(i for i in range(item, len(lines)) if lines[i] in TITLES)
    end = next(i for i in range(start, len(lines)) if SIGNATURE.match(lines[i]))
    return lines[start:end]


def check_words(lines: list[str], articles: list[dict], act: dict) -> None:
    """zdk_education.check_words, the cut text read from its first division title (6/15 opens with 'POGLAVLJE I',
    13/19 with 'DIO PRVI') or article."""
    first = next(i for i, line in enumerate(lines) if line.startswith(("DIO ", "POGLAVLJE ", "Član ")))
    zed.check_words(["Član "] + lines[first:], articles, act)


def prepared(raw: bytes, act: dict) -> tuple[list[str], list, list[str]]:
    """The act's lines, joined and cut, before its line-end hyphens are decided."""
    lines, hyphens = usk.joined_lines(page_lines(raw, ISSUES[act["issue"]][3], act.get("bare_headings", ())))
    lines = cut(lines, act)
    lines, dropped, joined = usk.rejoin(lines, hyphens)
    lines, titles = join_titles(lines, hyphens)
    return lines, hyphens, joined + titles


def act_articles(raw: bytes, act: dict) -> tuple[list[dict], dict]:
    lines, hyphens, joined = prepared(raw, act)
    lines, decided = zed.resolve_hyphens(lines, hyphens, act)
    for wrong, right in act.get("fixes", ()):
        if sum(line.count(wrong) for line in lines) != 1:
            raise SystemExit(f"{act['title']}: {wrong!r} not found once")
        lines = [line.replace(wrong, right) for line in lines]
        joined.append(f"{wrong!r} read as {right!r}")
    articles = usk.unmask(split_articles(usk.mask(lines)))
    headings = zed.split_headings(articles)
    # an article title printed without its closing parenthesis (13/19 čl. 40 '(Evidencije', čl. 42 '(Dužnost
    # zaprimanja prijava'), which the splitter leaves in the text: moved to the heading, as printed
    for article, title in act.get("open_headings", {}).items():
        a = next(a for a in articles if a["article"] == article)
        first = a["paragraphs"][0]
        if "heading" in a or not (first == title or first.startswith(title + " ")):
            raise SystemExit(f"{act['title']}: {article} does not open with {title!r}")
        rest = first[len(title):].strip()
        paragraphs = ([rest] if rest else []) + a.pop("paragraphs")[1:]
        a["heading"] = title
        a["paragraphs"] = paragraphs
        headings.append(f"{article} (printed without ')')")
    for article, a_end, b_start in act.get("rejoin", ()):
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if f"{a_end}\n{b_start}" in p]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: no line break {a_end!r} / {b_start!r} in {article}")
        a["paragraphs"][found[0]] = a["paragraphs"][found[0]].replace(f"{a_end}\n{b_start}", f"{a_end} {b_start}")
        joined.append(f"{article}: {a_end!r} / {b_start!r}")
    # lines the layout step joined to the line before, each read on the page as a line of its own: the rows of a table
    # (13/19 čl. 124 st. (2), the table of fines) and list items with a label it does not know as one ('ž)', 'š)',
    # 'nj)': 6/15 čl. 8, 22, 49)
    for article, rows in act.get("line_breaks", {}).items():
        a = next(a for a in articles if a["article"] == article)
        for row in rows:
            found = [k for k, p in enumerate(a["paragraphs"]) if p.count(" " + row) == 1]
            if len(found) != 1:
                raise SystemExit(f"{act['title']}: the row {row!r} not found once in {article}")
            a["paragraphs"][found[0]] = a["paragraphs"][found[0]].replace(" " + row, "\n" + row)
            joined.append(f"{article}: a line of its own starts at {row!r}")
    unnumbered = zed.split_unnumbered(articles) if act.get("split_unnumbered") else []
    check_words(lines, articles, act)
    # a word divided at a line end whose second part the layout step left on a line of its own (13/19 čl. 36 st. (1)
    # tač. b), 'EU-' / 'ROPOL;'): joined after the word check (which reads the divided word as two)
    for article, broken, whole in act.get("divided_lines", ()):
        a = next(a for a in articles if a["article"] == article)
        found = [k for k, p in enumerate(a["paragraphs"]) if p.count(broken) == 1]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: {broken!r} not found once in {article}")
        a["paragraphs"][found[0]] = a["paragraphs"][found[0]].replace(broken, whole)
        joined.append(f"{article}: {broken!r} read as {whole!r}")
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{act['title']}: {problems[:5]}")
    return articles, {"joined": joined, "hyphens": decided, "headings": headings, "unnumbered": unnumbered}


def amending_texts(act: dict, folder: Path, offline: bool) -> dict:
    """The text of each amending act or correction, from its item number (or, '~…', from the line that holds the
    words after '~': a correction has no item number) to its signature. Each text is given twice, joined by ' ||| ': with the hyphens at line ends kept, and with
    them dropped."""
    texts = {}
    for number, anchor in act["amendments"]:
        raw = fetch(number, folder, offline)
        lines, hyphens = usk.joined_lines(page_lines(raw, ISSUES[number][3]))
        found = [i for i, line in enumerate(lines) if (anchor[1:] in line if anchor.startswith("~") else line == anchor)]
        if len(found) != 1:
            raise SystemExit(f"{act['title']}: the start of {number} ({anchor!r}) not found once")
        start = found[0]
        end = next(i for i in range(start, len(lines)) if SIGNATURE.match(lines[i]))
        body, _, _ = usk.rejoin(lines[start:end], hyphens)
        kept = " ".join(" ".join(body).split())
        dropped = kept
        for a, b in hyphens:
            dropped = dropped.replace(f"{a}-{b}", a + b)
        texts[number] = kept + " ||| " + dropped
    return texts


ACTS = {
    "zakon-o-unutrasnjim-poslovima-bosansko-podrinjskog-kantona-gorazde": {
        "title": "Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde",
        "issue": "6/15", "item": "327", "expected": 86, "bare_headings": ("81.",),
        "line_breaks": {"čl. 8": ("ž) upravni i drugi",), "čl. 22": ("š) podnosi informacije",),
                        "čl. 49": ("nj) diskriminacija pri",)},
        # a hyphen printed inside a line (the title of POGLAVLJE IX, 'ORGANIMA UP-RAVE U BIH)'), read as the word
        "fixes": (("UP-RAVE", "UPRAVE"),),
        "compounds": ("Bonn-Petersburgu", "Bosansko-podrinjskog"),
        "divided": (# in the division titles
                    "IMENOVA-NJE", "MI-NISTARSTVA", "MINI-STARSTVIMA", "MINISTARST-VA", "NAGRA-ĐIVANJE",
                    "OBRAZO-VANJE", "ODNO-SI", "OR-GANIZACIJA", "ORGA-NIMA", "POS-LOVI", "POSL-OVE", "ZAVR-ŠNE",
                    "ŽAL-BE",
                    # in the text
                    "bu-du", "de-set", "di-stribuiraju", "Direkci-jom", "dje-lokruga", "djelo-kruga", "do-stavalja",
                    "do-stupna", "done-šena", "dos-tavljeni", "držav-ljanstvo", "držav-ne",
                    "državl-janstvo", "Fe-dederacije", "fu-nkcionisanje", "gla-sala", "go-dišnji",
                    "im-enovati", "im-plementira", "inte-rnu", "istraživ-ačkim", "iz-mjene",
                    "iz-ricanju", "iz-vršioci", "izjav-ljenih", "izješ-tava", "izv-ještavanja",
                    "izv-ršavanjem", "izvr-šavaju", "izvrš-ioci", "izvrši-oci",
                    "kandi-dati", "kažnjav-anja", "ko-nkursu", "kona-čno", "konsti-tuirajuću",
                    "konti-nuirana", "li-šene", "materija-lno", "mje-sto", "mjes-tu",
                    "na-dležnostima", "na-redbi", "nacionaln-og", "nadležn-om", "nadležnos-tima",
                    "nakasni-je", "navede-ne", "ne-ophodnih", "neo-phodnih", "nespo-soban",
                    "nesposob-an", "Nezavis-nim", "njego-ve", "ob-jektivno", "obje-ktivnog",
                    "objekt-ivne", "odjavljiva-nja", "omet-anje", "omogu-ćava",
                    "osloba-đanje", "osm-og", "osob-ne", "ospo-sobljavanjem", "ovlaš-tena",
                    "penzio-nisanje", "po-dacima", "po-dnesenim", "po-dnosioca",
                    "po-drazumijeva", "podnesci-ma", "podu-zima", "poli-tičkih", "poslj-ednjih",
                    "poslje-dnjih", "poslovni-kom", "povje-renih", "povje-riti", "pr-opisom",
                    "pr-osljeđuje", "pre-dloženo", "pre-dvidenih", "predsje-davajućeg", "presu-dom",
                    "pri-mjenjuju", "prigo-vora", "prim-ljene", "primje-njuju", "primjenji-vat",
                    "prizna-njima", "priznanj-ima", "promijenjen-im", "proslje-đuje", "ra-dne",
                    "raspo-laganja", "raz-mjeni", "razli-ke", "re-gulisanja", "reo-rganizaciji",
                    "ruko-vodećih", "rukovodio-cima", "sa-mouprave", "sa-rađuju", "sara-đivati",
                    "situ-aciji", "skladište-nja", "slje-dećih", "služ-benu", "specijalizaci-ju",
                    "spora-zumima", "spr-ovođenje", "St-av", "ta-kav", "tač-kom", "teh-nologija",
                    "tijeli-ma", "troškovi-ma", "un-utrašnji", "unaprije-dilo", "up-oslenik",
                    "up-ućuje", "usa-glašavanja", "Ustav-nog", "vez-ane", "vještač-enja",
                    "vl-adinim", "za-snivaju", "zainteresi-rana", "zastuplje-nosti",
                    "zastupljeno-sti", "zat-ražiti", "zaš-tite", "zva-nja", "či-ju"),
        "amendments": [],
        "check": "interior",
    },
    "zakon-o-policijskim-sluzbenicima-bosansko-podrinjskog-kantona-gorazde": {
        "title": "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
        "issue": "13/19", "item": "607", "expected": 148,
        "open_headings": {"čl. 40": "(Evidencije", "čl. 42": "(Dužnost zaprimanja prijava"},
        # layout breaks inside a paragraph (article, end of the line, start of the next; read on the page)
        "rejoin": (("čl. 59", "tačke a), b), c), f),", "i) ovog Zakona"), ("čl. 75", "tačke a) i", "b) ovog člana"),
                   ("čl. 112", "od a) do", "o) stava 2.")),
        "line_breaks": {"čl. 124": ("10 do 14 kazna", "15 do 19 kazna", "20 do 24 kazna", "25 ili više od")},
        "divided_lines": (("čl. 36", "EU-\nROPOL;", "EUROPOL;"),),
        "compounds": ("Bosansko-podrinjskog",),
        "divided": ("ak-tima", "akci-jama", "aktiv-nost", "ang-ažovanja", "be-splatni", "blagda-nima", "bo-duje",
                    "br-ani", "bri-sanja", "bri-sati", "brisa-nju", "cer-tifikacije", "dani-ma",
                    "Disciplins-kom", "dist-ribuiraju", "dj-elatnostima", "dje-limična",
                    "dje-lujući", "djelova-njem", "do-nesenim", "dod-atka", "dokumen-tacijom",
                    "donošenj-em", "dostav-nicom", "dostoja-nstvo", "dr-ugačiji", "dr-ugoga",
                    "druš-tveno", "drž-avne", "efek-at", "efekt-ivno", "eks-plozivne", "ekster-nog",
                    "entitets-ko", "fizi-čkim", "foto-grafski", "gledi-šta", "gu-bitak",
                    "humanitarn-im", "iden-tifikovanje", "in-formacijama", "infor-maciju",
                    "institu-cija", "invalidno-sti", "is-ključuje", "is-palatu", "is-plaćuje",
                    "is-punjavaju", "isk-ljučen", "isklj-učuje", "iskorište-ni", "ispla-tu",
                    "ispla-ćuje", "iz-mijenjen", "izazi-va", "izd-aju", "izda-vaoca", "izdava-nja",
                    "izuzi-maju", "ja-vnoj", "je-su", "jed-nostrukom", "jedi-nstvenoj",
                    "jedinstveno-sti", "jednak-im", "ka-detu", "kampa-nje", "karij-ere",
                    "ko-misiji", "ko-mpletan", "ko-nslultacije", "kolektiv-nim", "kom-isiji",
                    "komentari-sati", "komu-nikacijskog", "konti-nuirano", "kri-terije",
                    "kri-teriji", "krimi-nala", "krite-rije", "li-šene", "ličn-om", "ljeka-rskim",
                    "me-đunarodne", "međuna-rodne", "Međunarod-nog", "mog-ućnošću",
                    "na-dležnostima", "na-knadi", "na-nošenja", "na-stale", "na-stane", "na-vesti",
                    "nad-okandi", "nado-knadit", "nadok-nađena", "nadokn-ađuje", "nadprosje-čne",
                    "nano-si", "nanoše-nja", "nare-dne", "nasta-la", "nastav-nim", "nav-oda",
                    "navede-nom", "ne-go", "ne-plaćeno", "nebla-govremeno", "neophodn-im",
                    "neov-laštenih", "nepo-dobnim", "nepo-srednoj", "nepo-znate", "nespo-sobni",
                    "nesposob-na", "nesre-ća", "nesvrsishod-no", "njego-vo", "novča-nih",
                    "ob-aviješten", "oba-vještajnim", "obavješta-vanja", "obez-bjeđenja",
                    "obj-ekta", "obo-ljenja", "obra-zovnim", "obra-đivane", "obra-đivača",
                    "obrazlože-njem", "od-bitaka", "od-ređena", "odbije-na", "odg-ađanje",
                    "odo-brenje", "odu-zetih", "og-lašena", "ogl-ašavanjem", "omogu-ćiti",
                    "omoguć-iti", "onesposob-ljenim", "op-tužnica", "operati-vnim", "opravdan-im",
                    "opredjelje-nja", "optičk-im", "orga-nizaciju", "os-loboditi", "os-novana",
                    "osm-og", "osno-vici", "osova-ma", "ost-varenih", "osvo-jenih",
                    "Ov-og", "ozbilj-na", "penzi-onisanje", "pi-sani", "pl-ovilo", "po-duzete",
                    "po-stizanja", "po-većanog", "po-zicije", "po-ziv", "po-časnoj", "podn-esaka",
                    "podne-saka", "poj-edinačna", "pokre-tima", "pola-žu", "pom-ogao", "poma-gati",
                    "ponište-ne", "popu-njavanjem", "poro-dici", "posljednj-em", "posti-zanja",
                    "postu-pcima", "postup-iti", "postupci-ma", "potv-rđivanje", "poveza-no",
                    "povjeren-oj", "pozi-vanja", "pr-avosudnih", "pr-ivrednu", "pr-osljeđuje",
                    "pr-užiti", "pra-vedan", "pra-vilima", "pravilni-ka", "predsta-vnika",
                    "prekida-njem", "prekršaj-ne", "prekršaji-ma", "pret-hodne", "prethod-na",
                    "prev-oženja", "pri-jevozu", "pri-mijeniti", "pribavlje-no",
                    "prij-em", "prikup-lja", "primi-jenjeno", "principi-ma", "prisus-tvovati",
                    "prisust-vo", "priv-esti", "pro-cjenama", "pro-uzrokovana", "propi-sani",
                    "provo-đenja", "pru-žati", "put-nika", "ra-zličitom", "rad-iti", "raspi-sana",
                    "ravnoprav-nosti", "raz-rađuju", "raz-reda", "raz-rješava", "raz-vrstani",
                    "razlik-ama", "razliko-vati", "razmje-na", "razre-da", "razre-de",
                    "re-gulisati", "redo-slijedu", "redo-vnih", "regu-lirano", "reguli-še",
                    "rele-vantnog", "ro-du", "rodite-lji", "ru-kovanje", "sa-moozljeđivanje",
                    "samoozlje-đivanje", "samoozljeđi-vanje", "sazna-nju", "sedmič-nog",
                    "sindik-at", "situa-cija", "sl-užbom", "slje-dećoj", "smj-etnja", "smješ-taj",
                    "spri-ječiti", "st-rukturi", "sta-nje", "stanov-anja", "staro-sti", "stran-ka",
                    "stupanj-em", "stva-rne", "sud-skog", "suspe-ndovan", "suspendo-van", "sv-oju",
                    "sveč-ane", "ta-kođer", "ta-kvo", "ta-kvog", "te-lekomunikacijskog", "tr-ajno",
                    "tren-utno", "trud-ne", "tu-žilaštvo", "ugovo-ri", "ugrože-nosti", "ujed-no",
                    "umi-šljajem", "umiš-ljajem", "umjet-ničkim", "unutrašnj-em", "up-otrebljava",
                    "upotrijeb-ljena", "us-mena", "usavrša-vati", "usvo-jitelji", "usvoj-eno",
                    "uv-idom", "uz-rokovanih", "uzd-ržavati", "uče-stvuju", "uči-nio", "vanred-ni",
                    "ve-zana", "veza-na", "vezi-vanje", "veziva-nje", "vi-sine", "visi-nom",
                    "vl-astitih", "vri-jema", "za-htjevaju", "zabilje-žiti", "zadrža-vanje",
                    "zak-onodavstvu", "zakonoda-vstvom", "zamjeni-ke", "zaposleni-cima",
                    "zapoš-ljavati", "zapri-mi", "zasniv-anja", "zasnov-anih", "zauzi-mati",
                    "zbirka-ma", "zloupotri-jebio", "činj-enicu", "ša-lje", "štiće-na"),
        "amendments": [("7/20", "~07-01-45-2316"), ("2/21", "~07-01-942/21"), ("11/21", "869")],
        "check": "police",
    },
}

SOURCE_NOTE = (
    "Source: the whole issues of Službene novine Bosansko-podrinjskog kantona Goražde that the Government of the "
    "canton posts on bpkg.gov.ba ('Službene novine BPK Goražde', " + LISTING + ": one PDF per issue, under a heading "
    "per year). The Assembly's list of laws (https://bpkg.gov.ba/skupstina/3145/zakoni/) and the Ministry of Internal "
    "Affairs' 'Zakoni i propisi' (https://mup.bpkg.gov.ba/ministarstvo/819/zakoni-i-propisi) link the same issue for "
    "the interior law (6/15) and, for the police officials law, only the repealed law of 2006 and its amending laws; "
    "the issues are the official text.")

_CHECK = (
    "Amendment check (2026-12-20): the text of every issue of Službene novine Bosansko-podrinjskog kantona Goražde in "
    "the Government's archive (2005 to 15/26 of 15. 12. 2026, and the few scanned pages a year the archive holds for "
    "1997–2004; the text extracted for MH-186) was searched for every citation of the law with its gazette numbers and "
    "for corrections ('ISPRAVK…', 'I S P R A V K…', 'ИСПРАВК…', 'И С П Р А В К…' followed by the law's name), in Latin "
    "and Cyrillic, and the list of law headings MH-186 drew from it ('ZAKON', 'Z A K O N', 'З А К О Н' with the next "
    "lines) was read for acts on the law. {found} "
    "Not searchable: the 2005 issues set in fonts without a Unicode map and the scanned pages of 2016 nos. 4 and 7 "
    "(both before or not about this law). Not checked: issues after 15/26.")
CHECKS = {
    "interior": _CHECK.format(found=(
        "No act amends, corrects or interprets the law: no heading names it after 6/15 (item 327, promulgated by the Ukaz of item 326), and bylaws and "
        "decisions cite it as 'broj: 6/15' alone through 2016–2026 (e.g. 2/16, 11/17, 6/23, 2/24, 11/24 and, in "
        "Cyrillic, 3/26). Its čl. 85 repealed the earlier Zakon o unutrašnjim poslovima BPK 9/10, which had replaced "
        "the law of 2002 (2/02, 8/02, 10/02 i 3/03).")),
    "police": _CHECK.format(found=(
        "The law (13/19, item 607, promulgated by the Ukaz of item 606) was followed by the Secretary of the "
        "Assembly's corrections of misprints 7/20 (čl. 57 st. (1) tač. b)) and 2/21 (čl. 46 st. (1) tač. d)), each "
        "printed under 'ISPRAVKE' without an item number, and the amending law 11/21 (item 869, promulgated by the "
        "Ukaz of item 868); no later act names it. Bylaws and decisions cite it as '13/19, 7/20, 2/21 i 11/21' from "
        "2022 to 2026 (7/22, 15/23, 3/24, 9/24, 6/25, 2/26, 4/26; 4/23 prints '13/19, 2/20, 7/20 i 11/21', 9/22 "
        "'13/19, 7/20 i 11/21'; 1/22 '13/19, 7/20 – ispravka, 2/21 – ispravka i 11/21'). Its čl. 146 repealed the earlier Zakon o policijskim službenicima BPK (12/06, 13/07, "
        "8/08, 17/08, 7/09 i 10/18).")),
}

NOTES = {
    "zakon-o-unutrasnjim-poslovima-bosansko-podrinjskog-kantona-gorazde": [
        "The law enters into force on the eighth day after its publication (čl. 86); čl. 85 repeals the earlier Zakon "
        "o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde ('broj: 9/10').",
        "The law names the head of the Police Administration 'policijski komesar'.",
        "As printed: the heading of čl. 81 is printed '81.' without the word 'Član' (read as the heading; the article "
        "falls between čl. 80 and čl. 82); POGLAVLJE III has the sections 'Odjeljak A.' and 'Odjeljak C' and no "
        "'Odjeljak B'; the title of POGLAVLJE IX prints 'UP-RAVE' with a hyphen inside a line (read as 'UPRAVE'); "
        "kept as printed: 'Nazavisni odbor', 'Fedederacije', 'nakasnije' (čl. 28), 'dostavalja' (čl. 44), 'propisma' "
        "(čl. 8, 16, 21, 84), 'Bosanasko-podrinjskog' (čl. 86).",
    ],
    "zakon-o-policijskim-sluzbenicima-bosansko-podrinjskog-kantona-gorazde": [
        "The law enters into force on the eighth day after its publication (čl. 148); čl. 146 repeals the earlier Zakon "
        "o policijskim službenicima Kantona ('broj: 12/06, 13/07, 8/08, 17/08, 7/09 i 10/18'). 11/21 enters into force "
        "on the eighth day after its publication (its čl. 27), i.e. on 27. 11. 2021; its čl. 24 to 26 (new disciplinary "
        "commission, prosecutor and Police Board within 30 days; pending disciplinary proceedings; bylaws aligned "
        "within 60 days) are provisions of the amending law only, not applied.",
        "Corrections of misprints: 13/19 prints čl. 46 st. (1) tač. d) cut off ('… rad Uprave policije bez od') and "
        "čl. 57 st. (1) tač. b) cut off ('… 180 ECTS studijskih bod'). 7/20 (Bosnian) completes čl. 57 st. (1) tač. "
        "b) ('iza riječi „studijskih“ dodaju se riječi: „bodova ili VII stepen stručne spreme koju predlaže "
        "ministar“'), applied with the cut word 'bod' read as the start of 'bodova'; 11/21 čl. 2 then replaced items "
        "a) and b). 2/21 (Cyrillic) completes čl. 46 st. (1) tač. d) ('изa риjeчи „бeз“ дoдajу сe риjeчи "
        "„oдoбрeњa пoлициjскoг кoмeсaрa“'); 11/21, which cites the law as '13/19 и 7/20 - исправка', replaces the "
        "words 'без од' of 13/19 with 'без одобрења полицијског комесара' (its čl. 1). Only 11/21 čl. 1 is applied: "
        "both give the same words, and applying both would print them twice.",
        "2/21 and 11/21 are printed in Cyrillic only (the issues' Serbian edition; 13/19 and 7/20 in Bosnian only), so "
        "the words 11/21 inserts or substitutes are in Cyrillic, as it prints them, inside the Latin text of 13/19 "
        "(e.g. čl. 57 st. (1) tač. a) and b), čl. 122 st. (3), (4), (6), čl. 138 st. (3) and (5)). Item labels and "
        "the capital letter of čl. 77 st. (1) are written in the Latin letters of the list or sentence they belong to "
        "(the law prints 'а)', 'б)', 'м)', 'н) до хх)', 'О'): the list of čl. 119 st. (1) runs a) … l), m) "
        "(inserted before 'upotreba sredstava prisile'), n) … hh), čl. 136 ends with m).",
        "11/21 applied as written: čl. 66 gets a new st. (2) while its first paragraph keeps no number; čl. 89 st. (5) "
        "gets 'и подкритерија' after 'kriterijma' (11/21 quotes 'критеријима'); čl. 136 tač. c) loses 'u skladu s "
        "članom 69.' (11/21 quotes 'у складу са чланом 69.'); čl. 139 st. (2) reads 'u roku od 30 дана dana' (11/21 "
        "replaces '7 (седам)' with '30 дана' and leaves the 'dana' after it); čl. 112 st. (8) (the former (9)) gets 'су' "
        "for 'нису', which stands in the unnumbered line printed after the former st. (9) ('Na prijedlog policijskog "
        "komesara ministar određuje vrstu i visinu troškova koji nisu troškovi za putovanje.'), kept in that "
        "paragraph; čl. 122: 11/21 prints a stray '(4)' before the clause renumbering st. (4) to (10). Provisions "
        "11/21 did not change still cite the earlier numbering: čl. 119 st. (2) gives points for items 'l) do r)' "
        "and 's) do gg)' of st. (1), whose items m) to gg) 11/21 relettered n) to hh); čl. 112 st. (8) and (9) cite "
        "'stava (4)', '(7)' and '(8)' as before the deletion of st. (3).",
        "As printed: the titles of čl. 40 '(Evidencije' and čl. 42 '(Dužnost zaprimanja prijava' have no closing "
        "parenthesis (moved to the heading as printed); čl. 146 has an unnumbered first paragraph followed by '(1)', "
        "'(2)'; the table of fines of čl. 124 st. (2) is printed as three column headings and five rows, each row a "
        "line (the last row prints '25 ili više od 20% za 6 mjeseci' without 'kazna'); kept as printed: 'skaldu' "
        "(čl. 46), 'intersa' (čl. 57), 'Uprave policiješto' (čl. 119), 'ispalatu' (čl. 132), 'намјање' (11/21 in čl. "
        "122 st. (3)).",
    ],
}


def build(slug: str, offline: bool) -> int:
    act = ACTS[slug]
    folder = ROOT / "corpus" / JURISDICTION / slug
    raw = fetch(act["issue"], folder, offline)
    articles, report = act_articles(raw, act)
    texts = amending_texts(act, folder, offline)
    log: list[str] = []
    edits_path = HERE / "amendments" / f"{JURISDICTION}-{slug}.json"
    if edits_path.exists():
        edits = json.loads(edits_path.read_text(encoding="utf8"))
        usk.check_inserted(edits, texts)
        log = amend.apply(articles, edits)
    if act["expected"] and count_articles(articles) != act["expected"]:
        raise SystemExit(f"{slug}: {count_articles(articles)} articles, expected {act['expected']}")
    problems = check_sequence(articles)
    if problems:
        raise SystemExit(f"{slug}: {problems[:5]}")
    print(f"{slug}: {count_articles(articles)} articles; joined {len(report['joined'])}; "
          f"hyphens {[(k, len(v)) for k, v in report['hyphens'].items()]}; {len(log)} edits")
    numbers = [act["issue"]] + [n + (" – ispravka" if n in ("7/20", "2/21") else "") for n, _ in act["amendments"]]
    hyphens = report["hyphens"]
    kept = sorted(set(hyphens["compound (printed inside a line)"] + hyphens["compound (listed)"]))
    dropped = sorted(set(hyphens["divided (joined word inside a line)"] + hyphens["divided (listed)"]), key=str.lower)
    issue = ISSUES[act["issue"]]
    item = act["item"]
    base = (
        f"No consolidated text: the base is the law as the Assembly of Bosansko-podrinjski kanton Goražde adopted it "
        f"(7th regular session, 31.10.2019) and published it in {act['issue']} ({issue[2]}), item {item}; the "
        f"correction 7/20 and the amending law 11/21 (21st regular session, 15.11.2021) were applied by "
        f"scripts/corpus/amend.py from scripts/corpus/amendments/{JURISDICTION}-{slug}.json, each edit checked "
        "against the text of the act it names in its issue (every inserted text found word for word); the correction "
        "2/21 was read and is not applied as an edit of its own (11/21 čl. 1 writes the same words; notes below)."
        if act["amendments"] else
        f"The law as the Assembly of Bosansko-podrinjski kanton Goražde adopted it and published it in "
        f"{act['issue']} ({issue[2]}), item {item}; no act has amended it (amendment check below).")
    fixes = [f"{w!r} as {r!r}" for w, r in act.get("fixes", ())]
    meta = {
        "title": act["title"],
        "jurisdiction": JURISDICTION,
        "rank": "law",
        "gazette": f"{GAZETTE_NAME} " + ", ".join(numbers),
        "source_urls": [ISSUES[act["issue"]][0]] + [ISSUES[n][0] for n, _ in act["amendments"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": False,
        "articles": count_articles(articles),
        "notes": [base, SOURCE_NOTE] + NOTES[slug] + [
            "Text as extracted (scripts/corpus/bpk_internal_affairs.py, with the functions of zdk_education.py and "
            "usk_education.py): the issue's text layer; running headers and the first page's masthead block dropped; "
            "the enacting clause above the title and the signature after the last article are left out.",
            f"Lines rejoined where the layout step broke a paragraph at a column or page end, and other layout "
            f"fixes ({len(report['joined'])}): " + "; ".join(report["joined"]) + ".",
            f"Hyphens at line ends: the gazette divides words at a line end, often irregularly ('Up-rave', "
            f"'policijsk-im'), and also breaks compounds after their hyphen. Kept as the hyphen of a compound "
            f"({len(kept)}): " + ", ".join(kept) + f"; dropped as a word division ({len(dropped)}): "
            + ", ".join(dropped) + ". A hyphen is dropped where the act prints the joined word inside a line; the "
            "others were read on the page (lists in the recipe)."
            + (" A hyphen printed inside a line, read as the word: " + ", ".join(fixes) + "." if fixes else ""),
        ] + ([f"Article titles moved to the heading: " + ", ".join(report["headings"]) + "."]
             if report["headings"] else [])
          + [CHECKS[act["check"]]]
          + (["Edits applied: " + "; ".join(log) + "."] if log else []),
        "published": {"issue": act["issue"], "date": issue[1], "source": f"the issue's masthead ('{issue[2]}')"},
    }
    folder.mkdir(parents=True, exist_ok=True)
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    old = folder / "meta.json"
    if old.exists():
        previous = json.loads(old.read_text(encoding="utf8"))
        for key in ("norms_partial", "validity"):
            if key in previous and key not in meta:
                meta[key] = previous[key]
    old.write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    return 0


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true")
    parser.add_argument("--only")
    args = parser.parse_args()
    for slug in ACTS:
        if not args.only or slug == args.only:
            build(slug, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
