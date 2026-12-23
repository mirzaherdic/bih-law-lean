#!/usr/bin/env python3
"""Ingests the accessibility decrees of Kanton 10 (2/17), Kanton Sarajevo (5/00) (MH-1211) and BPK Goražde (14/01) (MH-1216).

  python3 scripts/corpus/accessibility_cantons.py [--offline] [--compare] [canton-10 | canton-sarajevo | canton-bosansko-podrinjski]

Kanton 10: Uredba o osiguranju uvjeta i načina nesmetanog pristupa … te uvjetima i načinu jednostavne prilagodbe građevina,
Narodne novine Hercegbosanske županije 2/17 (item 49). Text: the PDF the cantonal Ministry of Construction links (a file made
from the Government's text, 51 pages), whose text layer is clean; the gazette issue's own text layer is OCR-like and is
used to check it: --compare prints the differences word by word.

Kanton Sarajevo: Uredba o urbanističko-tehničkim uvjetima … za otklanjanje i sprječavanje stvaranja arhitektonsko-urbanističkih
barijera …, Službene novine Kantona Sarajevo 5/00. The cantonal inspection's and Ministry's file is a scan without a text layer;
the text is transcribed by hand (transcribed/canton-sarajevo-uredba-barijere-5-00.txt). --compare prints the differences from
the Goražde decree of 2001, which repeats it almost word for word and has a text layer.

Bosansko-podrinjski kanton Goražde: the decree of 1. 8. 2001, Službene novine BPK Goražde 14/01. Text: the Ministry's Word-made PDF
(a text layer, the drawings as images); the gazette archive has only the first and the contents page of 14/01. --compare prints
the differences from the Kanton Sarajevo decree.

--offline reads the files in raw/. Python 3 standard library only (and pypdf, vendored).
"""
import argparse
import datetime as dt
import difflib
import hashlib
import io
import json
import re
import sys
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import pdf_text  # noqa: E402
from fetch_act import ROOT, USER_AGENT, check_sequence, count_articles  # noqa: E402

HBZ = "https://www.vladahbz.com/sadrzaj/dokumenti/"
HBZ_MINISTRY = HBZ + "ministarstvo-graditeljstva-obnove-prostornog-uredenja-i-zastite-okolisa/"
BPK_DECREE = "https://mu.bpkg.gov.ba/media/uploads_mu/2012/01/UREDBA-O-URB-TEHN-USLOVIMA-INVALIDITET.pdf"
KS_TEXT = "canton-sarajevo-uredba-barijere-5-00.txt"

# The Ministry's text where the gazette prints otherwise: (Ministry, gazette).
HBZ_GAZETTE = [("održanoj dana 26. prosinca 2016.", "održanoj dana 23. prosinca 2016.")]
# The first paragraph of čl. 10 is printed "(2)", like the second, in both copies.
HBZ_LABEL = ("(2) Rampa se koristi kao element", "(1) Rampa se koristi kao element")
PART = re.compile(r"[IVX]+\. [A-ZČĆŠŽĐ]{3}")
SECTION = re.compile(r"[ABC]\. [A-ZČĆŠŽĐ]{3}")
PARAGRAPH = re.compile(r"\(\d+\)|Građevine stambene i stambeno-poslovne namjene jesu:|Uz građevinu, odnosno u građevini")
ITEM = re.compile(r"\d+\) |[a-c]\) |\d+\. (?!st|Priloga|ovog|i |do )|Referentne grupe osoba")
HBZ_HEADED = {8, *range(10, 15), *range(16, 36), *range(37, 44), 51, 52, 55, 56, 57}

ACTS = {
    "canton-10": {
        "slug": "uredba-o-osiguranju-uvjeta-i-nacina-nesmetanog-pristupa-kretanja-boravka-i-rada-osoba-smanjenih-tjelesnih-mogucnosti",
        "title": "Uredba o osiguranju uvjeta i načina nesmetanog pristupa, kretanja, boravka i rada osoba smanjenih tjelesnih "
                 "mogućnosti i osobama smanjene pokretljivosti te uvjetima i načinu jednostavne prilagodbe građevina",
        "gazette": "Narodne novine Hercegbosanske županije 2/17",
        "published": {"issue": "2/17", "date": "2017-02-28",
                      "source": "the running header of the gazette issue ('28. veljače 2017.') and the last line of the Ministry's copy"},
        "files": {"uredba-1.pdf": HBZ_MINISTRY + "uredba-1.pdf",
                  "narodne-novine-2-17.pdf": HBZ + "narodne-novine/2017/narodne%20novine%202.pdf"},
        "sha256": {"uredba-1.pdf": "65f2f00549afc38192ee29a16c240a042015c91ab67a0c171e71ce923ddbf2d6"},
        "pages": ["https://www.vladahbz.com/ministarstvo-graditeljstva-obnove-prostornog-uredenja-i-zastite-okolisa/propisi-ministarstva/"],
        "evidence": "published in 2/17 of 28. 2. 2017 as item 49",
        "articles": 68,
        "notes": [
            "Decree of the Government of Hercegbosanska županija (Vlada), Broj 01-02-406-1/16, Livno, 23. 12. 2016, published in 2/17 "
            "of 28. 2. 2017 as item 49 (from p. 63), made under čl. 10 st. 6 and čl. 97 of the Zakon o građenju 3/16; in force on the eighth "
            "day after publication (čl. 68), 8. 3. 2017. It follows the FBiH decree 48/09 article by article, with other measures in places, "
            "and čl. 67 ends the application of that decree to the buildings of čl. 1 st. (2).",
            "As published in 2/17 of 28. 2. 2017 as item 49. Source: the PDF the cantonal Ministry of Construction links under 'Propisi ministarstva' (uredba-1.pdf, "
            "51 pages, SHA-256 65f2f00549af…; text layer), compared word by word with the text layer of the gazette issue (accessibility_cantons.py --compare). "
            "The differences are misreadings in the issue's OCR-like layer except the date of the Government's session: the Ministry's "
            "copy has '26. prosinca', the gazette '23. prosinca', which is also the date of the signature; the gazette's is taken. A stretch of "
            "čl. 44 st. (1) (item 6 of group 5 to item 4 of group 8) is missing in the gazette's text layer as read and rests on the Ministry's copy alone.",
            "The first two paragraphs of čl. 10 are both printed '(2)'; the first is numbered (1) here, as st. (5) of the article cites it "
            "('Iznimno od stavka 1.').",
            "Kept as printed: the paragraph 'Građevine stambene i stambeno-poslovne namjene jesu:' of čl. 5 has no number (between (2) and "
            "(3); its list is run on in the line) and the two paragraphs of čl. 50 none; 'i sl.;m2' (čl. 5 st. (2) item 8); '33., 4. i 35.' "
            "for 34 (čl. 44); 'slabovidnirn' (čl. 4 item 16); 'određenje' for 'određene' (čl. 59); 'prestaje primjena Uredba' (čl. 67).",
            "References that do not resolve as printed: čl. 22 st. (6) 'iz članka 5. stavka 3.' (residential buildings are listed in the "
            "unnumbered paragraph before st. (3)); čl. 26 st. (5) 'iz članaka 1. i 3.' for paragraphs; čl. 58 st. (1) 'projekata iz "
            "članaka 55. do 58.' in čl. 58 itself. Čl. 55 asks for one adaptable flat on every twenty in the preliminary design, čl. 56 "
            "st. (10) for one on every ten in the main design; čl. 22 st. (6) sets one per twenty.",
            "Annex: the entry 'Prilog' holds the annex's text and the captions of Slika 1 to 41; the drawings and the dimensions in them are not in the text.",
            "Amendments: the text layers of the later free issues in the Government's archive, 3/17 to 10/25 (123 files with the advertisement "
            "parts), were searched on 2026-12-23 (MH-1211): no act amending, correcting or repealing the decree. The issues of 2026 need a "
            "subscription and were not read. The Ministry posts the decree without any amendment.",
        ],
    },
    "canton-sarajevo": {
        "slug": "uredba-o-urbanisticko-tehnickim-uvjetima-za-otklanjanje-arhitektonsko-urbanistickih-barijera-za-kretanje-invalidnih-lica",
        "title": "Uredba o urbanističko-tehničkim uvjetima, prostornim standardima i normativima za otklanjanje i sprječavanje "
                 "stvaranja arhitektonsko-urbanističkih barijera za kretanje invalidnih lica koja koriste tehnička i ortopedska pomagala",
        "gazette": "Službene novine Kantona Sarajevo 5/00",
        "published": {"issue": "5/00", "date": "2000-04-11",
                      "source": "the head of the issue on the scan ('Broj 5, Utorak, 11. aprila 2000. godine')"},
        "files": {"5-00.pdf": "https://mkipgo.ks.gov.ba/sites/mkipgo.ks.gov.ba/files/2022-05/uredba_o_urbanis_teh_uvjetima_05-00.pdf"},
        "witness": {"bpk-2001.pdf": BPK_DECREE},
        "sha256": {"5-00.pdf": "5808585853ae2b54d7f374450ad4afe9091fa31a5cee7dd982d0e449b0447ea3"},
        "pages": ["https://kuip.ks.gov.ba/sites/kuip.ks.gov.ba/files/2024-06/uredba_o_urbanis_teh_uvjetima_05-00.pdf"],
        "evidence": "published in 5/00 of 11. 4. 2000, pp. 217-233",
        "articles": 3,
        "notes": [
            "Decree of the Government of Kanton Sarajevo (Vlada), Broj 02-05-284/2000 of 6. 4. 2000, published in 5/00 of 11. 4. 2000, pp. "
            "217-233, made under čl. 92 st. 2 of the Zakon o prostornom uređenju 13/99, 19/99 (repealed since); in force on the day of publication (čl. 3). The Zakon o "
            "prostornom uređenju Kantona Sarajevo 24/17 keeps it in application (čl. 67 st. (2), čl. 180).",
            "As published in 5/00 of 11. 4. 2000, pp. 217-233. Source: a scan of the gazette pages posted by the cantonal inspection authority (kuip.ks.gov.ba) and the "
            "cantonal Ministry (mkipgo.ks.gov.ba), the same file (17 pages, SHA-256 5808585853ae…), without a text layer: transcribed by hand from the "
            f"page images (scripts/corpus/transcribed/{KS_TEXT}, MH-1211) and compared word by word with the decree of Bosansko-podrinjski "
            "kanton Goražde of 1. 8. 2001 (Broj 03-23-1638/2001), which repeats its text (accessibility_cantons.py --compare); each difference was looked up on the scan.",
            "The rules stand in the annex (čl. 2: 'sadržani su u posebnom prilogu i čine sastavni dio ove uredbe'): the entry 'Prilog', one paragraph per numbered "
            "point, cited as 'Prilog tač. 1.3.1'. The drawings (Slika br. 1 to 14, pp. 221-233) are named by their captions only; dimensions "
            "written in them are not in the text. Seen on the drawings and not in the points: a landing of at least 190 cm before the ramp and "
            "rails at 100 and 75 cm (br. 3; point 1.5 sets 90 cm), lift car at least 110 x 140 cm with 150 cm before it (br. 6), "
            "parking place 360 cm wide (br. 12), dropped kerb at most 6 % and 2 cm (br. 13).",
            "Kept as printed: 'najmanje širina' (1.4.2), 'iznosi (85 x 85 x 170 cm)' with one bracket too many (1.2), 'parakiralištima', 'zgrade koji' "
            "(2.4.2), 'međusobo' (3.1.2), 'jedna invalidska kolica' (5.4), 'ukoliko postoje prostorne mogućnosti' for the exception to a "
            "narrower platform (2.1). The sentence on doormats is printed without a number after point 4.2.2 and is kept in it.",
            "Amendments: the act lists of Službene novine Kantona Sarajevo 1999-2026 (gazette_toc.py --match BARIJER --match PREPREK --match "
            "'URBANISTI.KO-TEHNI', read 2026-12-23, MH-1211) show no act amending or repealing the decree. Some issues list no acts and were not "
            "checked: 6/00, 25/01, 9 and 21/03, 12/05, 15/06, 9/07, 18/08, 14, 15 and 17/09, 31/10, 14/13, 26 to 53/14, 5, 27, 36 to 43, 45, 46 and 49/15, "
            "28 and 29/16, 20, 28 and 40/17, 28 and 43/18, 8/19, 3/21, so the lists are not proof that nothing is missing. The inspection authority and the Ministry post the decree as in force.",
        ],
    },
    "canton-bosansko-podrinjski": {
        "slug": "uredba-o-urbanisticko-tehnickim-uslovima-za-otklanjanje-arhitektonsko-urbanistickih-barijera-za-kretanje-invalidnih-lica",
        "title": "Uredba o urbanističko-tehničkim uslovima, prostornim standardima i normativima za otklanjanje i sprečavanje "
                 "stvaranja arhitektonsko-urbanističkih barijera za kretanje invalidnih lica koja koriste tehnička i ortopedska pomagala",
        "gazette": "Službene novine Bosansko-podrinjskog kantona Goražde 14/01",
        "published": {"issue": "14/01", "date": "2001-09-01",
                      "source": "the head of the issue and its contents page, items 142 and 143 (sl-nov-bpk-2001.pdf, pp. 27-28)"},
        "files": {"bpk-2001.pdf": BPK_DECREE},
        "sha256": {"bpk-2001.pdf": "5a978a9f86e0da5052e105fb00919098317b3f74e67cb95113c11904eda98f2c"},
        "pages": ["https://mu.bpkg.gov.ba/preuzmanja/71/zakoni-i-propisi",
                  "https://www.bpkg.gov.ba/ocms/../media/images/2011/07/sl-nov-bpk-2001.pdf"],
        "evidence": "published in 14/01 of 1. 9. 2001, items 142 and 143",
        "articles": 3,
        "notes": [
            "NOT TREATED AS IN APPLICATION (MH-1216): file no finding on this decree without new evidence. It was made under čl. 86 st. 2 of the Zakon o prostornom uređenju "
            "17/00, which is no longer in force: the laws 8/04 followed it and were themselves repealed by the Zakon o prostornom uređenju i građenju 15/09 (čl. 193). "
            "That law (in corpus/ as 7/13 with its amendments) says in čl. 86 st. (2) that the conditions for access are those of the FEDERAL decree 10/04, "
            "and in čl. 192 st. (2) that a federal bylaw taken over so applies as a cantonal one also when replaced: today 48/09, 99/14. The Government's "
            "programmes of work (2/16, 5/17) and a planning decision (4/22) name the federal decree, never this one. No act that expressly repeals the "
            "decree was found, and the Ministry still lists it among its regulations, so its end is an inference from the law and has no date here. "
            "The transitional articles of the laws 8/04 could not be read.",
            "Decree of the Government of Bosansko-podrinjski kanton Goražde (Vlada), Broj 03-23-1638/2001 of 1. 8. 2001, published in 14/01 of 1. 9. 2001, items 142 and 143, "
            "from p. 150; in force on the day of publication (čl. 3).",
            "As published in 14/01 of 1. 9. 2001, items 142 and 143. Source: a PDF the cantonal Ministry of Urbanism posts under 'Zakoni i propisi' (21 pages, made from Word in "
            "2025, SHA-256 5a978a9f86e0…; text layer), NOT the gazette pages: the free archive has only the first and the contents page of 14/01, so a "
            "difference from the Kanton Sarajevo decree 5/00, whose text it repeats, can be the decree's or the copyist's. Compared with it word by word "
            "(accessibility_cantons.py --compare canton-bosansko-podrinjski).",
            "Differences in substance from the Kanton Sarajevo text: point 4.2.2 has openings of '15 cm' (there 15 mm; probably a slip); 4.1.3 'na najnižem dijelu' (there "
            "'najužem'); 1.3.1 'Na drugim rampama' (there 'dugim'); 2.8.1 lacks the width of the opening (there 100 cm); 2.1 names only the bus; 2.4.2, 5.2 and 5.4 "
            "leave out health resorts and homes for the elderly, airports, and concert halls. Kept as printed, with 'površinskom ogradom' (3.1.1), 'kovnika' (3.3.4), "
            "'pješačim' (3.3.2), 'mjsto' (2.3.1), 'povšine' (5.3.1), 'atobuske' (5.5.1), 'konozolni' (6.5).",
            "Annex: the entry 'Prilog', one paragraph per numbered point, cited as 'Prilog tač. 1.3.1'. The drawings (pp. 9-21) are images without captions in the text and "
            "were not read. In 6.4.2 the degree sign, a raised 0 in the source ('900', '1800' in the text layer), is written '90°' and '180°'.",
            "Amendments: the front and contents pages of the issues of 2001 to 2004 and the text layers of the issues of 2005 to 2026 in the Government's archive "
            "were searched for 'barijer' on 2026-12-23 (MH-1216): no act amending or repealing the decree. Not covered: the files of 2001 to 2004 are scans with "
            "poor OCR that hold only some pages, and the text layer of 2, 3, 5, 6, 7 and 13/05 and 10/06 is unreadable.",
        ],
    },
}


def raw_file(folder: Path, name: str, url: str, offline: bool, sha256: str = "") -> bytes:
    path = folder / "raw" / name
    if not offline or not path.exists():
        path.parent.mkdir(parents=True, exist_ok=True)
        request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
        with urllib.request.urlopen(request, timeout=300) as response:
            path.write_bytes(response.read())
    raw = path.read_bytes()
    if sha256 and hashlib.sha256(raw).hexdigest() != sha256:
        raise SystemExit(f"{url}: not the file the text was read from")
    return raw


def replaced(text: str, old: str, new: str) -> str:
    if text.count(old) != 1:
        raise SystemExit(f"expected once in the source: {old!r}")
    return text.replace(old, new)


def pdf_string(raw: bytes) -> str:
    return "\n".join(line.strip() for line in pdf_text.pdf_lines(raw))


def split_hbz(text: str) -> list[dict]:
    """The Kanton 10 decree's entries: paragraphs "(1)" with their lists on lines of their own."""
    for old, new in [*HBZ_GAZETTE, HBZ_LABEL]:
        text = replaced(text, old, new)
    body, annex = text[:text.index("\nBosna i Hercegovina Predsjednik Vlade")], text[text.index("\nPRILOG\n") + 8:]
    opening, rest = body.split("\nUREDBU\n", 1)
    articles = [{"article": "preambula", "paragraphs": [" ".join(opening.split("\n"))]}]
    part = section = ""
    for line in rest[rest.index("I. OPĆE ODREDBE"):].split("\n"):
        if m := re.fullmatch(r"Članak (\d+)\.", line):
            articles.append({"article": f"čl. {m[1]}", "part": part, **({"section": section} if section else {}), "paragraphs": []})
            headed = int(m[1]) in HBZ_HEADED
        elif PART.match(line):
            part, section = line, ""
        elif SECTION.match(line) and line.isupper():
            section = line
        elif headed and "heading" not in articles[-1]:
            entry = articles[-1]
            entry["heading"] = line
            entry["paragraphs"] = entry.pop("paragraphs")
        else:
            paragraphs = articles[-1]["paragraphs"]
            if not paragraphs or PARAGRAPH.match(line):
                paragraphs.append(line)
            elif ITEM.match(line):
                paragraphs[-1] += "\n" + line
            else:
                paragraphs[-1] += " " + line
    lines = annex.replace(" Slika ", "\nSlika ").split("\n")
    start = lines.index("Sve dimenzije na slikama u ovom Prilogu Uredbe izražene su u centimetrima.")
    captions: list[str] = []
    for line in lines[start:]:
        if line.startswith("– ") and captions[-1].startswith("Dimenzije i boja"):
            captions[-1] += "\n" + line
        elif not captions or re.match(r"Slika \d+\.|Dimenzije i boja|Pri smanjenju", line) or captions[-1].endswith("centimetrima."):
            captions.append(line)
        else:
            captions[-1] += " " + line
    figures = [int(m[1]) for c in captions if (m := re.match(r"Slika (\d+)\.", c))]
    if figures != list(range(1, 42)):
        raise SystemExit(f"captions not in sequence: {figures}")
    articles.append({"article": "Prilog", "heading": " ".join(lines[:start]), "paragraphs": captions})
    return articles


def split_ks(text: str) -> list[dict]:
    """The Kanton Sarajevo decree's entries: three articles and the annex, one paragraph per numbered point."""
    lines = [x for x in text.splitlines() if x and not x.startswith(("#", "=== "))]
    articles = [{"article": "preambula", "paragraphs": [lines[0]]}]
    annex = next(i for i, line in enumerate(lines) if line.startswith("1. Elementi za urbanističko i arhitektonsko planiranje"))
    for line in lines[lines.index("Član 1."):annex - 2]:
        if m := re.fullmatch(r"Član (\d+)\.", line):
            articles.append({"article": f"čl. {m[1]}", "paragraphs": []})
        else:
            articles[-1]["paragraphs"].append(line)
    points: list[str] = []
    for line in lines[annex:]:
        if re.match(r"\d+\.|Slika br\.", line):
            points.append(line)
        else:
            points[-1] += "\n" + line
    articles.append({"article": "Prilog", "heading": lines[annex - 1], "paragraphs": points})
    return articles


def bpk_text(raw: bytes) -> str:
    """The Goražde decree's lines in the form split_ks reads: the title over the articles left out, the annex's on one line."""
    lines = pdf_text.pdf_lines(raw)
    lines = [" ".join(line.split()) for line in lines if line.strip()]
    annex = next(i for i, line in enumerate(lines) if line.startswith("1.Elementi"))
    sign = next(i for i, line in enumerate(lines) if line.startswith("Broj: 03-23-1638/2001"))
    title = " ".join(lines[sign + 1:annex])   # lines[sign] is the signature, which split_ks leaves out
    lines = [*lines[:sign + 1], title, lines[annex].replace("1.Elementi", "1. Elementi"), *lines[annex + 1:]]
    text = "\n".join(lines)
    text = replaced(text, "arhitektonskourbanističkih", "arhitektonsko-urbanističkih")   # a compound split at a line end
    return replaced(replaced(text, "za 900 120/120", "za 90° 120/120"), "za 1800 130/130", "za 180° 130/130")


def build(canton: str, offline: bool) -> None:
    act = ACTS[canton]
    folder = ROOT / "corpus" / canton / act["slug"]
    raw = {name: raw_file(folder, name, url, offline, act["sha256"].get(name, "")) for name, url in act["files"].items()}
    articles = (split_hbz(pdf_string(raw["uredba-1.pdf"])) if canton == "canton-10"
                else split_ks(bpk_text(raw["bpk-2001.pdf"])) if canton == "canton-bosansko-podrinjski"
                else split_ks((HERE / "transcribed" / KS_TEXT).read_text(encoding="utf8")))
    problems = check_sequence(articles)
    if problems or count_articles(articles) != act["articles"]:
        raise SystemExit(f"irregular article sequence: {problems}")
    meta = {
        "title": act["title"], "jurisdiction": canton, "rank": "bylaw", "gazette": act["gazette"], "published": act["published"],
        "source_urls": [*act["files"].values(), *act["pages"]],
        "fetched_at": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "consolidated": True,
        "consolidation": {"status": "as_published", "by": act["gazette"], "by_bs": act["gazette"], "evidence": act["evidence"]},
        "articles": count_articles(articles), "notes": act["notes"],
    }
    with (folder / "articles.jsonl").open("w", encoding="utf8") as f:
        for a in articles:
            f.write(json.dumps(a, ensure_ascii=False) + "\n")
    (folder / "meta.json").write_text(json.dumps(meta, ensure_ascii=False, indent=2) + "\n", encoding="utf8")
    print(f"{canton}/{act['slug']}: {meta['articles']} articles")


def words(text: str) -> list[str]:
    text = re.sub(r"(\w)-\s*\n\s*", r"\1", text.replace("•", " ").replace("×", "x"))
    text = re.sub(r"(\d)x(\d)", r"\1 x \2", text)
    return re.findall(r"\d+(?:[.,]\d+)*|[^\W\d]+|%", re.sub(r"(\d)(cm|mm)\b", r"\1 \2", text))


def compare(canton: str, offline: bool) -> None:
    """Prints where the ingested text and its second witness differ, word by word."""
    act = ACTS[canton]
    folder = ROOT / "corpus" / canton / act["slug"]
    ours = "\n".join(p for line in (folder / "articles.jsonl").read_text(encoding="utf8").splitlines()
                     for a in [json.loads(line)] for p in ([a["heading"]] if a.get("heading") else []) + a["paragraphs"])
    if canton == "canton-10":
        name = "narodne-novine-2-17.pdf"
        other = "\n".join(p.extract_text() or "" for p in
                          pdf_text.pypdf.PdfReader(io.BytesIO(raw_file(folder, name, act["files"][name], offline))).pages)
        start = re.search(r"Na\s+temelju\s+članka\s+19", other).start()
        other = other[start:other.index("Bosna i Hercegovina", other.index("Članak 68", start))]
        other = re.sub(r"\n[^\n]*Broj 2\b[^\n]*2017[^\n]*", "", other)
        other = re.sub(r"Članak \d+\.\s*\n|\n[IVX]+\. [A-ZČĆŠŽĐ –-]+(?=\n)", "\n", other)
        ours = ours[:ours.index("SLIKOVNI PRIKAZ OZNAKA")]
    elif canton == "canton-bosansko-podrinjski":
        other = "\n".join(p for a in split_ks((HERE / "transcribed" / KS_TEXT).read_text(encoding="utf8"))
                          for p in ([a["heading"]] if a.get("heading") else []) + a["paragraphs"] if not p.startswith("Slika br."))
    else:
        (name, url), = act["witness"].items()
        other = pdf_string(raw_file(folder, name, url, offline))
    a, b = words(ours), words(other)
    count = 0
    for op, i, j, k, m in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        if op != "equal" and "".join(a[i:j]) != "".join(b[k:m]):
            count += 1
            print(f"{' '.join(a[max(0, i - 4):i])} [{' '.join(a[i:j])} | {' '.join(b[k:m])[:300]}]")
    print(f"{canton}: {len(a)} words, {count} differences")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("canton", nargs="*", help="canton-10, canton-sarajevo, canton-bosansko-podrinjski (default: all)")
    parser.add_argument("--offline", action="store_true", help="read the files in raw/ instead of downloading")
    parser.add_argument("--compare", action="store_true", help="print the differences from the second witness (after a build)")
    args = parser.parse_args()
    if unknown := set(args.canton) - set(ACTS):
        parser.error(f"unknown: {sorted(unknown)}")
    for canton in args.canton or ACTS:
        (compare if args.compare else build)(canton, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
