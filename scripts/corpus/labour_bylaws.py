#!/usr/bin/env python3
"""Ingests the implementing bylaws of the labour laws (roadmap phase 4, labour sweep, stage 1b; MH-68, MH-257).

  python3 scripts/corpus/labour_bylaws.py [--offline] [--only SLUG] [--list]

Scope: the bylaws the four labour laws in corpus/ call for ("propisuje", "pravilnikom će propisati", "donijet će
propis", "podzakonski akt koji donosi"). The full list, with what could not be read and why, is in corpus/sources/
("Labour bylaws (MH-68)"); this file records, per ingested bylaw, its source, how the act is cut out of its source
and every correction, so the ingest can be repeated when a bylaw is amended (roadmap phase 6).

Sources:
  - RS: the gazette pages of Službeni glasnik Republike Srpske posted by the Ministry of Labour and Veterans' and
    Disabled Persons' Protection (vladars.net / vladars.rs, page 'Преглед прописа … у области рада'); the site does
    not answer from the runner, so the PDFs are read from the Wayback Machine (snapshot URLs below). A gazette page
    can carry the end of the act before and the start of the act after; each act is cut from its enacting sentence
    ('На основу члана …', kept as the entry "preambula") to its signature line ('Број: …'), and lines that the
    two-column layout drew inside the act but belong to another act on the same page are dropped (`drop`).
  - state: act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML from about 2009).
  - FBiH: the Federal Administration for Inspection Affairs' consolidation of the public-sector hiring
    decree (fuzip.gov.ba PDF); the Federal Ministry of Labour's copies of the same bylaws are scanned PDFs
    with no text layer (OCR out of scope).
  - state: act pages of Službeni glasnik BiH on sluzbenilist.ba (free HTML from about 2009).

Forms (obrasci, prilozi) printed after an act's last article are not ingested; each act's notes say so.
Amendments are applied with amend.py from scripts/corpus/amendments/<jurisdiction>-<slug>.json after checking that
every inserted text appears in the amending act (same check as admin_bylaws.py). --offline re-splits the originals
already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import contextlib
import datetime as dt
import functools
import io
import json
import re
import sys
import unicodedata
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import amend  # noqa: E402
import pdf_text  # noqa: E402
from fetch_act import ARTICLE, ROOT, USER_AGENT, check_sequence, count_articles, html_lines, split_articles  # noqa: E402

WAYBACK = "https://web.archive.org/web/{}id_/{}"
RS_MPB = "https://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mpb/PAO/Documents/"
RS_MPB_RS = "https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mpb/PAO/Documents/"
RS_LIST = ("https://web.archive.org/web/20240425101015/https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mpb/PAO/Pages/"
           "Resor-za-rad.aspx")
RS_SOURCE = ("Text: the gazette page as posted by the RS Ministry of Labour and Veterans' and Disabled Persons' Protection "
             "on its page of labour regulations (" + RS_LIST + "); vladars.net/vladars.rs does not answer from the "
             "runner, so the PDF was read from the Wayback Machine snapshot named in source_urls. The PDF has a text "
             "layer (Cyrillic, extracted by pdf_text.py); the gazette number and date are those of the page's running "
             "header.")
PROTECT = re.compile(ARTICLE.pattern)
# A running header that pdf_text.py leaves in the text where a page breaks inside an act.
PAGE_HEADER = re.compile(r"^(\d+ )?(\d{1,2}\.\d{1,2}\.\d{4}\. )?СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број \d+( \d+)?( \d{1,2}\.\d{1,2}\.\d{4}\.)?$")
LOWER_CONTINUATION = re.compile(r"^[a-zčćžšđа-яђјљњћџ]")
LIST_ITEM = re.compile(r"^([a-zčćžšđа-яђјљњћџ]{1,2}|\d{1,2})[).]\s?")

RS_NO_LIST = ("Amendments: the Ministry's list (snapshot of 25 April 2024) shows no amending act; Službeni glasnik "
              "Republike Srpske has no free act lists (corpus/SOURCES.md), so a later amendment cannot be excluded.")
RS_HARMONISE = ("Zakon o radu (RS) čl. 271b, 271v and 271e (119/21, 112/23, 39/24) oblige the makers of bylaws adopted under "
                "the law to bring them into line with its čl. 49, 120, 121 and 123; the Ministry's list shows no such "
                "amendment of this act.")


def rs_act(slug: str, title: str, gazette: str, law: str, snapshot: str, file: str, start: str, end: str,
           notes: list[str], host: str = RS_MPB, **extra) -> dict:
    act = {"jurisdiction": "rs", "slug": slug, "title": title, "gazette": gazette, "law": law,
           "url": WAYBACK.format(snapshot, host + file), "start": start, "end": end,
           "notes": notes[:1] + [RS_SOURCE] + notes[1:]}
    act.update(extra)
    return act


ACTS = [
    rs_act(
        "pravilnik-o-vodjenju-evidencija-o-prisustvu-radnika-na-radu",
        "Правилник о вођењу евиденција о присуству радника на раду",
        "Službeni glasnik Republike Srpske 40/16", "Zakon o radu (RS) čl. 67 st. 8",
        "20240424185306", "Pravilnik-Evidencije-o-prisustvu.pdf",
        "На основу члана 67. став 8. Закона о раду", "Број: 16-04/2-020-11-9/16",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under Zakon o radu (RS) "
            "čl. 67 st. 8 (records of workers' attendance), 12 May 2016; in force on the eighth day after publication "
            "(čl. 10).",
            "The PDF holds Službeni glasnik Republike Srpske 40/16 pp. 6–7: the end of the Правилник о регистрацији "
            "колективних уговора (its čl. 9 and forms КУ-1, КУ-2, РКУ) and this act. The two-column layout draws "
            "those forms between čl. 3 st. 1 tač. 4 podtač. 6 and podtač. 7 of this act; they are dropped (from "
            "'ПРИЛОГ 1.' up to '7. вријеме теренског рада,'), with the page header between them.",
            "The attendance form (Прилог 1, 'саставни дио овог правилника', čl. 3 st. 2) is not on the posted pages "
            "and is not ingested.",
            RS_NO_LIST,
            RS_HARMONISE,
        ],
        drop=[("ПРИЛОГ 1.", "7. вријеме теренског рада,")],
        corrections=[("закљу- чене", "закључене")],
    ),
    rs_act(
        "pravilnik-o-poslovima-na-koje-ne-moze-biti-rasporedjen-mladji-radnik",
        "Правилник о пословима на које не може бити распоређен млађи радник",
        "Službeni glasnik Republike Srpske 86/16", "Zakon o radu (RS) čl. 103 st. 2",
        "20240413005901", "Pravilnik-Maloljetnici.pdf",
        "На основу члана 103. став 2. Закона о раду", "Број: 16-04/3-020-195/2016",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under Zakon o radu (RS) "
            "čl. 103 st. 2 (work to which a worker under 18 may not be assigned), 1 September 2016; in force on the "
            "eighth day after publication (čl. 4). Službeni glasnik Republike Srpske 86/16 p. 13 (the PDF also holds "
            "the end of the act before and acts after it, which are cut off).",
            "The annex (Прилог: the physical, chemical and biological hazards cited in čl. 3 st. 3 tač. 2 and podtač. "
            "5 and 10) is not on the posted page and is not ingested.",
            RS_NO_LIST,
            RS_HARMONISE,
        ],
        joins=["На основу члана 103. став 2. Закона о раду", "10. изложеност супстанцама"],
    ),
    rs_act(
        "pravilnik-o-sadrzaju-pismenog-obracuna-plate",
        "Правилник о садржају писменог обрачуна плате",
        "Službeni glasnik Republike Srpske 18/22, 65/22", "Zakon o radu (RS) čl. 126 st. 5 (and čl. 268a)",
        "20231213121249", "Pravilnik%20o%20sadr%C5%BEaju%20pismenog%20obra%C4%8Duna%20plate.pdf",
        "На основу члана 126. став 5. Закона о раду", "Број: 16-04/2-020-14/22",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under Zakon o radu (RS) "
            "čl. 126 st. 5 (content of the written pay calculation; čl. 268a set the time limit), 25 February 2022; "
            "in force on the eighth day after publication (čl. 5). Službeni glasnik Republike Srpske 18/22 p. 13.",
            "Amended by the Правилник о измјенама Правилника о садржају писменог обрачуна плате (Službeni glasnik "
            "Republike Srpske 65/22, p. 11, 23 June 2022; gazette page posted by the Ministry, read from the Wayback "
            "Machine): its čl. 1 deletes podtač. 2 and 3 of čl. 2 tač. 2) and renumbers podtač. 4–6 as 2–4, applied "
            "here; its čl. 2 replaces the form (Прилог 1), which is not ingested. The Ministry's list (25 April 2024) "
            "shows no other amending act; Službeni glasnik Republike Srpske has no free act lists.",
            "The form (Прилог 1, čl. 4 st. 1) is not ingested.",
        ],
        host=RS_MPB_RS,
        amendments=[{"act": "65/22", "file": "65-22-pravilnik-o-izmjenama.pdf",
                     "url": WAYBACK.format("20240424185106", RS_MPB + "Pravilnik%20o%20sadrzaju%20pismenog%20"
                                           "obracuna%20plate-Izmjena%201%20%281%29.pdf")}],
    ),
    rs_act(
        "pravilnik-o-registraciji-kolektivnih-ugovora",
        "Правилник о регистрацији колективних уговора",
        "Službeni glasnik Republike Srpske 40/16", "Zakon o radu (RS) čl. 255 st. 2",
        "20240413002555", "Pravilnik-Registracija-KU.pdf",
        "На основу члана 255. Закона о раду", "Број: 16-04/2-020-11-10/16",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under Zakon o radu (RS) "
            "čl. 255 st. 2 (content and procedure of registering collective agreements), 12 May 2016; in force on the "
            "eighth day after publication (čl. 9). Službeni glasnik Republike Srpske 40/16 pp. 5–6.",
            "The forms КУ-1, КУ-2 and РКУ (Прилог 1–3, čl. 4 st. 3, čl. 5 st. 2, čl. 8 st. 4) are not ingested.",
            RS_NO_LIST,
            RS_HARMONISE,
        ],
        joins=["На основу члана 255. Закона о раду", "(2) Уколико колективним уговором или посебним споразумом"],
    ),
    rs_act(
        "pravilnik-o-radnoj-knjizici",
        "Правилник о радној књижици",
        "Službeni glasnik Republike Srpske 31/16", "Zakon o radu (RS) čl. 260 st. 1",
        "20240424180811", "Pravilnik-Radna-knjizica.pdf",
        "На основу члана 260. став 1. Закона о раду", "Број: 16-04/2-020-11-12/16",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under Zakon o radu (RS) "
            "čl. 260 st. 1 (the form of the work booklet), 29 March 2016; in force on the eighth day after publication "
            "(čl. 9). Službeni glasnik Republike Srpske 31/16 pp. 14–15.",
            "The forms (Прилог 1: the work booklet, Образац број 1; Прилог 2: the application, Образац 2) are not "
            "ingested.",
            "Kept as published: čl. 9 'у “Служеном гласнику Републике Српске”'.",
            RS_NO_LIST,
            RS_HARMONISE,
        ],
        joins=["На основу члана 260. став 1. Закона о раду"],
        append_to_previous=["2016. године, доноси"],
        corrections=[("њего- вог", "његовог")],
    ),
    rs_act(
        "pravilnik-o-upisu-sindikalnih-organizacija-i-udruzenja-poslodavaca-u-registar",
        "Правилник о упису синдикалних организација и удружења послодаваца у Регистар",
        "Službeni glasnik Republike Srpske 31/16", "Zakon o radu (RS) čl. 212 st. 2",
        "20260110122326", "Pravilnik-Upis-sindikati-poslodavci.pdf",
        "На основу члана 212. став 2. Закона о раду", "Број:16-04/2-020-11-5/16",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under Zakon o radu (RS) "
            "čl. 212 st. 2 (register of trade unions and employers' associations), 29 March 2016; in force on the "
            "eighth day after publication (čl. 14). Službeni glasnik Republike Srpske 31/16 pp. 15–17. It repealed the "
            "Правилник о упису синдикалних организација у Регистар (101/06, 61/12; čl. 13).",
            "The forms (Прилог 1–4, Обрасци број 1–4) are not ingested.",
            RS_NO_LIST,
            RS_HARMONISE,
        ],
        host=RS_MPB_RS,
        joins=["На основу члана 212. став 2. Закона о раду"],
        append_to_previous=["2016. године, доноси"],
    ),
    rs_act(
        "pravilnik-o-registraciji-ugovora-o-radu-van-prostorija-poslodavca-i-ugovora-o-radu-kucnog-pomocnog-osoblja",
        "Правилник о регистрацији уговора о раду ван просторија послодавца и уговора о раду кућног помоћног особља",
        "Službeni glasnik Republike Srpske 18/16", "Zakon o radu (RS) čl. 47 st. 2",
        "20240413002748", "Pravilnik-Registracija-kucnog.pdf",
        "На основу члана 47. Закона о раду", "Број: 16-04/2-020-11-7/16",
        [
            "Bylaw of the RS Minister of Labour and Veterans' and Disabled Persons' Protection under Zakon o radu (RS) "
            "čl. 47 st. 2 (registration of contracts for work outside the employer's premises and for domestic "
            "staff), 1 March 2016; in force on the eighth day after publication (čl. 8). Službeni glasnik Republike "
            "Srpske 18/16 pp. 4–5.",
            "The forms (Прилог 1: the register, Образац број 1; Прилог 2: the applications, Обрасци број 2 и 3) are "
            "not ingested.",
            "Kept as published: čl. 3 st. 2 tač. 2 'овог правилник' and no full stop at its end.",
            RS_NO_LIST,
            RS_HARMONISE,
        ],
    ),
    {
        "jurisdiction": "fbih",
        "slug": "uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-federaciji-bosne-i-hercegovine",
        "title": "Uredba o postupku prijema u radni odnos u javnom sektoru u Federaciji Bosne i Hercegovine",
        "gazette": "Službene novine Federacije BiH 13/19, 9/21, 53/21",
        "url": ("https://fuzip.gov.ba/wp-content/uploads/2022/10/"
                "Uredba_o_postupku_prijema_u_radni_odnos_u_javnom_sektoru_u_fbih_sl_novine_fbih_br_13_19-2.pdf"),
        "start": "DIO PRVI - OSNOVNE ODREDBE",
        "end": "",
        "preamble_start": "",
        "consolidated": True,
        "append_to_previous": [
            "Poslodavac može pravilnikom o radu ili drugim internim aktom predvidjeti da se za određena radna mjesta "
            "za koja je kao uslov propisano srednje obrazovanje, pored razmatranja dokumentacije i usmenog ispita",
        ],
        "notes": [
            "Bylaw of the Government of FBiH under Zakon o radu (FBiH) čl. 20a st. 3 (procedure for hiring in the "
            "public sector), published 13/19; amended 9/21 and 53/21 (čl. 5 exceptions from public advertisement).",
            "Text: the Federal Administration for Inspection Affairs' consolidation (fuzip.gov.ba, file named "
            "'Sl. novine FBiH br. 13/2019, 9/2021 i 53/2021'), PDF with a text layer. Gazette pages of Službene "
            "novine FBiH need a subscription (corpus/SOURCES.md). The Federal Ministry of Labour and Social Policy "
            "posts the original and the 9/21 amending uredba as scanned PDFs (fmrsp.gov.ba/zakon-o-radu--"
            "podzakonski-akti, files 541e6b39-… and bc63fd5f-…), which have no text layer (OCR out of scope) and "
            "were not compared word by word. Kept as published: the title line 'UREDBA O POSTPUPKU PRIJEMA' "
            "(missing U in POSTUPKU) is on the source PDF but is not ingested (the cut starts at DIO PRVI).",
            "Amendments 9/21 and 53/21 are those named on the FUZIP copy and in the Government's announcements; "
            "the act lists of Službene novine FBiH list 13/19 (MH-68, gazette_toc.py).",
        ],
    },
    {
        "jurisdiction": "state",
        "slug": "pravilnik-o-internom-premjestaju-i-rasporedjivanju-zaposlenika-u-institucijama-bosne-i-hercegovine",
        "title": "Pravilnik o internom premještaju i raspoređivanju zaposlenika u institucijama Bosne i Hercegovine",
        "gazette": "Službeni glasnik BiH 19/12, 49/13",
        "url": "https://www.sluzbenilist.ba/page/akt/r9xMTgkQEu8=",
        "start": "Na osnovu člana 9. stav 2. Zakona o radu u institucijama Bosne i Hercegovine",
        "end": "VM broj 248/11",
        "amendments": [
            {"act": "49/13", "file": "49-13.html", "url": "https://www.sluzbenilist.ba/page/akt/mkWj4cZFeCI="},
        ],
        "notes": [
            "Bylaw of the Council of Ministers of BiH under Zakon o radu u institucijama Bosne i Hercegovine čl. 9 "
            "st. 2 (internal transfer and assignment of employees), 23 November 2011; in force on the eighth day "
            "after publication (čl. 15). Službeni glasnik BiH 19/12, act page on sluzbenilist.ba (free HTML).",
            "Language: sluzbenilist.ba says the act 'was not entered in Bosnian' ('Ovaj akt nije unešen na "
            "bosanskom jeziku'); the Latin text on the Bosnian and Croatian pages is the one taken.",
            "Not an official consolidated text. Amended by the Pravilnik o izmjeni Pravilnika o internom premještaju i "
            "raspoređivanju zaposlenika u institucijama Bosne i Hercegovine (Službeni glasnik BiH 49/13, 21 May 2013, "
            "VM broj 123/13; in force on the eighth day after publication), which replaces čl. 4 st. 2: a post of a "
            "higher or lower level is now the post of the next higher or lower rank with the same degree of "
            "education ('stepen stručne spreme'), no longer a post requiring a higher or lower degree of education. "
            "The amending act's page on sluzbenilist.ba carries the same 'not entered in Bosnian' notice; its Latin "
            "text is the one taken. MH-68 had missed 49/13; maintenance round 2 (MH-116) found it in the act lists.",
            "Amendments: the act lists of Službeni glasnik BiH 2009–2026 (gazette_toc.py, MH-116, 2026-12-15) show "
            "no other act amending this pravilnik (civil-service transfer rules of the Agency for Civil Service are "
            "a different act). Issues whose page lists no act and whose PDF is not free are not covered.",
        ],
    },
    {
        "jurisdiction": "state",
        "slug": "odluka-o-nacinu-i-postupku-ostvarivanja-prava-na-naknadu-za-porodiljsko-odsustvo-u-institucijama-bosne-i-hercegovine",
        "title": ("Odluka o načinu i postupku ostvarivanja prava na naknadu za porodiljsko odsustvo u institucijama "
                  "Bosne i Hercegovine"),
        "gazette": "Službeni glasnik BiH 95/10, 10/13, 44/15, 61/18",
        "law": "Zakon o radu u institucijama BiH čl. 104 st. 2",
        "url": "https://www.sluzbenilist.ba/page/akt/3eKuukaKx7I=",
        "start": "Na osnovu člana 30. stav (1) tačka e) i stava (2) Zakona o platama i naknadama",
        "end": "VM broj 274/10",
        "amendments": [
            {"act": "10/13", "file": "10-13.html", "url": "https://www.sluzbenilist.ba/page/akt/ZRdBvWzFTuI="},
            {"act": "44/15", "file": "44-15.html", "url": "https://www.sluzbenilist.ba/page/akt/5gKxal2ys7k="},
            {"act": "61/18", "file": "61-18.html", "url": "https://www.sluzbenilist.ba/page/akt/0TFBGiPXlqo="},
        ],
        "notes": [
            "Bylaw of the Council of Ministers of BiH under Zakon o radu u institucijama Bosne i Hercegovine čl. 104 "
            "st. 2 (and čl. 50 st. 1, and the Zakon o platama i naknadama čl. 30), 2 November 2010 (VM broj 274/10); "
            "in force on adoption and applied from 29 September 2010 (čl. 7). Službeni glasnik BiH 95/10.",
            "Not an official consolidated text. 10/13 (17 January 2013, VM broj 15/13) adds, in čl. 2 st. 1 after "
            "'odsustva' and in st. 2 after the words it calls 'plaće', ', izuzimajući dodatak po osnovu posebnih "
            "uslova radnog mjesta i nagrade', and deletes st. 3. The 95/10 text has 'plate', not 'plaće', in st. 2 "
            "('prosječne neto plate'); the insertion is put after that word. 44/15 (14 May 2015, VM broj 32/15) "
            "deletes both insertions, so st. 1 and st. 2 read again as 95/10, and st. 3 stays deleted. 61/18 "
            "(24 July 2018, VM broj 142/18) replaces 'posljednja tri mjeseca' with 'posljednjih dvanaest mjeseci' "
            "and 'tri mjeseca' with 'dvanaest mjeseci', and adds st. 3 on monthly alignment with the growth of "
            "average pay in Republika Srpska. 61/18 quotes the replaced st. 2 words with a leading space "
            "(' tri mjeseca') and the new words without one; the space before 'tri' is kept.",
            "An earlier decision of the same title (Službeni glasnik BiH 58/09, 17 June 2009, VM broj 169/09) cites "
            "the salary law and čl. 50 st. 1 and not čl. 104. Its text was read from the Ministry of Finance and "
            "Treasury's copy (mft.gov.ba attachment, Wayback snapshot 24 July 2022; old YU font) and is not the text "
            "taken: 95/10 does not say it repeals 58/09, and 10/13, 44/15 and 61/18 each amend 95/10 by name. The "
            "58/09 issue page lists the title only (no free act link).",
            "Language: sluzbenilist.ba says each of these acts 'was not entered in Bosnian' ('Ovaj akt nije unešen "
            "na bosanskom jeziku'); the Latin text on the page is the one taken.",
            "No later amendment in the act lists of Službeni glasnik BiH that could be read, 2010–2026 "
            "(gazette_toc.py, MH-257; 61/18 is the last hit). Some issues had no act list and a PDF that was "
            "not conclusive, so they are not covered by that check. Nothing in this decision is a form.",
        ],
    },
]


def folder(act: dict) -> Path:
    return ROOT / "corpus" / act["jurisdiction"] / act["slug"]


@functools.lru_cache(maxsize=2)   # one PDF may hold an act and all its amending laws (MH-2616)
def fetch(url: str) -> bytes:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180) as response:
        return response.read()


def source(act: dict, offline: bool) -> bytes:
    name = "source.pdf" if act["url"].lower().endswith(".pdf") else "source.html"
    path = folder(act) / "raw" / name
    if offline:
        return path.read_bytes()
    raw = fetch(act["url"])
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


def text_lines(act: dict, raw: bytes) -> list[str]:
    if raw[:4] == b"%PDF":
        with contextlib.redirect_stderr(io.StringIO()):
            lines = pdf_text.pdf_lines(raw, PROTECT)
    else:
        lines = html_lines(raw)
    return [re.sub(r"\s+", " ", line).strip() for line in lines if line.strip()]


def cut(act: dict, lines: list[str]) -> list[str]:
    starts = [i for i, line in enumerate(lines) if line.startswith(act["start"])]
    if len(starts) != 1:
        raise SystemExit(f"{act['slug']}: start line {act['start']!r} found {len(starts)} times")
    lines = lines[starts[0]:]
    if act.get("end"):
        ends = [i for i, line in enumerate(lines) if line.startswith(act["end"])]
        if not ends:
            raise SystemExit(f"{act['slug']}: end line {act['end']!r} not found")
        lines = lines[:ends[0]]
    for first, until in act.get("drop", []):
        a = [i for i, line in enumerate(lines) if line.startswith(first)]
        if len(a) != 1:
            raise SystemExit(f"{act['slug']}: drop start {first!r} found {len(a)} times")
        b = [i for i, line in enumerate(lines) if i > a[0] and line.startswith(until)]
        if not b:
            raise SystemExit(f"{act['slug']}: drop end {until!r} not found")
        lines = lines[:a[0]] + lines[b[0]:]
    return [line for line in lines if not PAGE_HEADER.match(line)]


def join_continuations(lines: list[str], keep: "re.Pattern | None" = None) -> tuple[list[str], list[str]]:
    """A line starting with a lower-case letter that is not a list item continues the line above.
    keep: lines it matches are never joined (list labels LIST_ITEM does not know, e.g. 'iii)'; MH-298)."""
    out: list[str] = []
    joined = []
    for line in lines:
        if (out and LOWER_CONTINUATION.match(line) and not LIST_ITEM.match(line)
                and not (keep and keep.match(line))):
            joined.append(f"'{out[-1][-30:]}' + '{line[:30]}'")
            out[-1] = out[-1] + " " + line
        else:
            out.append(line)
    return out, joined


def squeeze(text: str) -> str:
    # NFC: a page may write a letter decomposed ("c" + combining caron, FBiH 6/26 on fbihvlada.gov.ba; MH-129)
    text = unicodedata.normalize("NFC", text)
    return "".join(c for c in text if not c.isspace() and c not in "„“”\"").casefold()


def inserted(edit: dict) -> list[str]:
    """The text an edit puts in, to be found in the amending act; "inserts" overrides (e.g. [] for a deletion)."""
    if "inserts" in edit:
        return edit["inserts"]
    if edit["op"] in ("insert_paragraph", "replace_paragraph"):
        return [edit["text"]]
    if edit["op"] == "insert_article":
        return [edit["article"].get("heading", "")] + edit["article"]["paragraphs"]
    if edit["op"] == "replace":
        return [edit["new"]]
    return []


def apply_amendments(act: dict, articles: list[dict], offline: bool, reader=None) -> list[str]:
    """Applies the act's edit list; every inserted text must appear in the amending act's text. reader(raw) turns
    an amending act's file into lines (default text_lines; the FBiH register's windows-1250 pages need their own)."""
    texts = {}
    for amendment in act.get("amendments", []):
        path = folder(act) / "raw" / amendment["file"]
        if not offline:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_bytes(fetch(amendment["url"]))
        if amendment.get("transcription"):   # a scan with no text layer, read from a rendering (MH-118)
            texts[amendment["act"]] = squeeze(amendment["transcription"])
            continue
        lines = reader(path.read_bytes()) if reader else text_lines(act, path.read_bytes())
        if amendment.get("start"):   # a whole gazette issue: only the amending act's own text (MH-294)
            first = [i for i, line in enumerate(lines) if line.startswith(amendment["start"])]
            if len(first) != 1:
                raise SystemExit(f"{amendment['act']}: start {amendment['start']!r} found {len(first)} times")
            last = next(i for i in range(first[0], len(lines)) if lines[i].startswith(amendment["end"]))
            lines = lines[first[0]:last + 1]
        texts[amendment["act"]] = squeeze("\n".join(lines))
    edits = json.loads((HERE / "amendments" / f"{act['jurisdiction']}-{act['slug']}.json").read_text(encoding="utf8"))
    problems = []
    for edit in edits:
        for text in inserted(edit):
            bare = re.sub(r"^\(\d+\)\s*", "", text)
            if text and squeeze(bare) not in texts[edit["by"].split()[0]]:
                problems.append(f"{edit['by']}: not in the amending act: {text[:70]!r}")
    if problems:
        raise SystemExit("\n".join(problems))
    try:
        return amend.apply(articles, edits)
    except amend.EditError as e:
        raise SystemExit(f"{act['slug']}: {e}")


POINT = re.compile(r"^(\d{1,3})\.\s+(\S.*)$")


def points_as_articles(lines: list[str], heading: str) -> list[str]:
    """An act divided into numbered points ('1. Овим упутством …') instead of articles (an RS instruction, MH-395):
    each point line becomes the heading '<heading> N.' and its text, so split_articles stores point N as 'čl. N'.
    Run after the joins, so a line opening with a number inside a sentence is already joined."""
    out = []
    for line in lines:
        m = POINT.match(line)
        out += [f"{heading} {m.group(1)}.", m.group(2)] if m else [line]
    return out


ROMAN_POINT = re.compile(r"^([IVXL]+)\.$")
ROMAN = {"I": 1, "V": 5, "X": 10, "L": 50}


def roman(numeral: str) -> int:
    """'XIV' → 14."""
    values = [ROMAN[c] for c in numeral]
    return sum(-v if i + 1 < len(values) and v < values[i + 1] else v for i, v in enumerate(values))


def roman_points_as_articles(lines: list[str], heading: str, arabic: bool = False) -> list[str]:
    """An act divided into points numbered in Roman numerals, each on a line of its own ('I.', 'II.'), instead of
    articles (an FBiH decision of the Parliament, MH-400): the line becomes the heading '<heading> I.', so
    split_articles stores point I as 'čl. I'. arabic: the heading gets the number in Arabic numerals ('<heading> 14.'
    for 'XIV.', stored as 'čl. 14'), for an act whose amendments insert lettered points ('IIIa.', stored as 'čl. 3a'),
    which the tools read only after an Arabic number (MH-401)."""
    return [f"{heading} {roman(m.group(1)) if arabic else m.group(1)}." if (m := ROMAN_POINT.match(line)) else line
            for line in lines]


def source_lines(act: dict, offline: bool) -> list[str]:
    """The act's cut-out lines; act["decode"] maps each line first (old YU-font gazette pages, MH-395); act["reader"]
    turns the source into lines instead of text_lines (glyphs drawn as outlines, outline_text.py; MH-414); act["read"]
    reads them itself (a hand transcription of a page with no readable text, MH-416)."""
    if act.get("read"):
        lines = act["read"](act, offline)
    else:
        raw = source(act, offline)
        lines = act["reader"](raw) if act.get("reader") else text_lines(act, raw)
    if act.get("decode"):
        lines = [act["decode"](line) for line in lines]
    return cut(act, lines)


def build(act: dict, offline: bool) -> None:
    lines = source_lines(act, offline)
    notes = list(act["notes"])
    for first in act.get("joins", []):
        hits = [i for i, line in enumerate(lines[:-1]) if line.startswith(first)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: join {first!r} matches {len(hits)} lines")
        lines[hits[0]:hits[0] + 2] = [lines[hits[0]] + " " + lines[hits[0] + 1]]
    for first in act.get("append_to_previous", []):
        hits = [i for i, line in enumerate(lines) if i and line.startswith(first)]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: append_to_previous {first!r} matches {len(hits)} lines")
        i = hits[0]
        lines[i - 1:i + 1] = [lines[i - 1] + " " + lines[i]]
    lines, joined = join_continuations(lines)
    joined += [f"'{first[:30]}' + the next line" for first in act.get("joins", [])]
    joined += [f"the previous line + '{first[:30]}'" for first in act.get("append_to_previous", [])]
    if joined:
        notes.append("Lines joined (a paragraph broken in the source): " + "; ".join(joined) + ".")
    for old, new, *why in act.get("corrections", []):   # why: the reason, if not a hyphenated word (MH-124)
        hits = [i for i, line in enumerate(lines) if old in line]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: correction {old!r} matches {len(hits)} lines")
        lines[hits[0]] = lines[hits[0]].replace(old, new)
        reason = why[0] if why else "a word hyphenated at the foot of a column, which pdf_text.py does not join"
        notes.append(f"Corrected: '{old}' → '{new}' ({reason}).")
    for old, new, why in act.get("corrections_all", []):   # the same split on many lines (MH-395)
        count = sum(line.count(old) for line in lines)
        if not count:
            raise SystemExit(f"{act['slug']}: correction {old!r} matches no line")
        lines = [line.replace(old, new) for line in lines]
        notes.append(f"Corrected everywhere: '{old}' → '{new}', {count} times ({why}).")
    if act.get("points_as_articles"):
        lines = points_as_articles(lines, act["points_as_articles"])
    if act.get("roman_points_as_articles"):
        lines = roman_points_as_articles(lines, act["roman_points_as_articles"], act.get("roman_points_arabic", False))
    articles = split_articles(lines, allow_irregular=bool(act.get("skipped_numbers")),
                              preamble_start=act.get("preamble_start", act["start"]),
                              numbered_paragraphs=act.get("numbered_paragraphs", False),
                              line_paragraphs=act.get("line_paragraphs", False),
                              title_above=act.get("title_above", False),   # titles over the headings (MH-3003)
                              list_item=act.get("list_item"))
    checked = list(articles)
    for skipped, why in act.get("skipped_numbers", []):   # a number the act itself skips (MH-420)
        n = int(skipped.split()[1])
        before = [i for i, a in enumerate(checked) if a["article"] == f"čl. {n - 1}"]
        if len(before) != 1 or any(a["article"] == skipped for a in checked):
            raise SystemExit(f"{act['slug']}: skipped_numbers {skipped!r}: not a number the act skips")
        checked.insert(before[0] + 1, {"article": skipped, "paragraphs": ["(skipped)"]})
        notes.append(f"Kept as published: no {skipped} ({why}).")
    problems = check_sequence(checked)
    if problems:
        raise SystemExit(f"{act['slug']}: irregular article sequence: {problems}")
    if act.get("first_part"):   # a division title split_articles takes for the act's own title (MH-401)
        title = act["first_part"]
        if lines.count(title) != 1:
            raise SystemExit(f"{act['slug']}: first_part {title!r} is not one line of the act")
        first = [i for i, a in enumerate(articles) if a["article"].startswith("čl. ")]
        if articles[first[0]].get("part"):
            raise SystemExit(f"{act['slug']}: first_part {title!r}, but {articles[first[0]]['article']} has a part")
        for i in first:
            if articles[i].get("part"):
                break
            articles[i] = {"article": articles[i]["article"], "part": title,
                           **{k: v for k, v in articles[i].items() if k != "article"}}
        notes.append(f"The division title '{title}' printed between the act's title and its first article is set as "
                     f"the part of the articles up to the next division title (split_articles cannot tell it from "
                     f"the act's title in capitals).")
    if act.get("amendments"):
        log = apply_amendments(act, articles, offline, act.get("amendment_reader"))   # e.g. YU font (MH-1890)
        notes.append(f"Amendments applied by scripts/corpus/labour_bylaws.py (amend.py, edits in scripts/corpus/"
                     f"amendments/{act['jurisdiction']}-{act['slug']}.json; every inserted text was found in the "
                     f"amending act): " + "; ".join(log) + ".")
    meta = {
        "title": act["title"],
        "jurisdiction": act["jurisdiction"],
        "rank": "bylaw",
        "gazette": act["gazette"],
        **({"published": act["published"]} if act.get("published") else {}),   # the first issue (MH-400)
        "source_urls": [act["url"]] + [a["url"] for a in act.get("amendments", [])],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": act.get("consolidated", False),
        "articles": count_articles(articles),
        "notes": notes,
        **({"validity": act["validity"]} if act.get("validity") else {}),   # a repealed act's dates (MH-447)
    }
    base = folder(act)
    with (base / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (base / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{base.relative_to(ROOT)}: {meta['articles']} articles")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="split the originals in raw/ instead of downloading")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="ingest one act")
    parser.add_argument("--list", action="store_true", help="print the cut-out lines of each act and stop")
    args = parser.parse_args()
    for act in ACTS:
        if args.only and act["slug"] != args.only:
            continue
        if args.list:
            print("\n".join(cut(act, text_lines(act, source(act, args.offline)))))
            continue
        build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
