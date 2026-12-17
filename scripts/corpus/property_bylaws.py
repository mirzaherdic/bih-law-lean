#!/usr/bin/env python3
"""Ingests implementing bylaws of the property and inheritance laws (roadmap phase 4, inheritance and property sweep,
stage 1b; MH-136).

  python3 scripts/corpus/property_bylaws.py [--offline] [--only SLUG] [--list]

Scope: the main bylaws of the laws on real rights, inheritance and the cadastre in corpus/ (MH-135, MH-389–MH-392)
that are freely available from an official source. The survey of the four legal orders, with what could not be read
and why, is in corpus/SOURCES.md ("Property and inheritance bylaws (MH-136)").

Sources:
  - RS: the gazette pages of Službeni glasnik Republike Srpske that the Republic Administration for Geodetic and
    Property Affairs (Republička uprava za geodetske i imovinsko-pravne poslove, RUGIPP) posts under 'Propisi →
    Pravilnici' (https://www.rgurs.org/sr-lat/zakon/2/pravilnici). Each PDF holds the rulebook and, where the name
    says 'са измјенама и допунама', the amending rulebooks after it, as gazette pages with a text layer (Cyrillic,
    extracted by pdf_text.py). Each act is cut from its enacting sentence ('На основу члана …', the entry
    "preambula") to its signature line ('Број: …'); amending rulebooks are applied by amend.py (edits in
    scripts/corpus/amendments/rs-<slug>.json), every inserted text checked against the amending act's page
    (labour_bylaws.apply_amendments). The server omits its intermediate certificate, which fetch() takes from the
    address the certificate names (as rs_cadastre.py does). The 2012 pages of Službeni glasnik RS space words into
    syllables in their text layer ('Ре пу блич ка'); pdf_text.py's syllable_spaces drops those spaces (act
    "syllable_spaces").
  - Brčko District: the Judicial Commission of Brčko District (Pravosudna komisija Brčko distrikta BiH) posts its
    rulebooks under the Inheritance Act as PDFs with a text layer, the signed texts as adopted (not gazette pages),
    in Latin and Cyrillic, on the judicial portal (portalfo1.pravosudje.ba, downloads named below). The Latin texts
    are taken; the Uputstvo is divided into points '1.' … '55.', stored as čl. 1 … čl. 55 (points_as_articles).

  - FBiH (MH-419): the gazette pages of Službene novine Federacije BiH that the Cantonal Court in Livno posts on the
    judicial portal (portalfo2.pravosudje.ba downloads, LIVNO_PAGE): the land register procedure rulebook and its four
    amending acts, set in a Latin YU font up to 2022 and read with yu_latin_lines (act "yu_latin").
  MH-419 adds the RS land register procedure rulebook (YU Cyrillic font, act "yu_cyrillic"), the rulebook on the
  cadastre of utility lines and the one on cadastral classification (subscripts, act "subscripts"), and the act options
  "splits" (a title run into the text) and "layout" (split_articles options such as title_below).
  MH-430 adds three RS acts printed partly or wholly as scans (act "read": read_scanned): the text layer of the PDF pages
  act["text_pages"], then the hand transcription act["transcription"] in scripts/corpus/transcribed/ (format of MH-416).
  MH-434 adds the Minister of Justice's rulebook on the register of wills (6/26), the rulebook the Notary Chamber's fee
  decision 35/26 is made under, wholly scanned (read_scanned with no text_pages).

Forms and annexes printed after an act's signature (obrasci, prilozi) are not ingested; each act's notes say so.
--offline re-splits the originals already downloaded to corpus/<jurisdiction>/<slug>/raw/.
"""
import argparse
import contextlib
import io
import re
import ssl
import sys
import urllib.parse
import urllib.request
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
import labour_bylaws as lb  # noqa: E402  (source, cut, joins, corrections, amendments and the build are shared)
import pdf_text  # noqa: E402
from fetch_act import USER_AGENT  # noqa: E402

RUGIPP = "https://www.rgurs.org/uploads/laws/"
RUGIPP_LIST = "https://www.rgurs.org/sr-lat/zakon/2/pravilnici"
# www.rgurs.org sends its certificate without the intermediate; it is fetched from the address the certificate names
# (Authority Information Access) and added to the system's roots, so verification stays on (rs_cadastre.py).
RUGIPP_INTERMEDIATE = "http://cacerts.digicert.com/DigiCertGlobalG2TLSRSASHA2562020CA1-1.crt"
PORTAL = "https://portalfo1.pravosudje.ba/vstvfo-api/vijest/download/"
PKBD_LIST = "https://pkbd.pravosudje.ba/vstvfo/B/683/kategorije-vijesti/117642/117827/117828"

RS_SOURCE = ("Text: the gazette pages of Službeni glasnik Republike Srpske as posted by the Republic Administration for "
             "Geodetic and Property Affairs of RS (RUGIPP) under 'Propisi → Pravilnici' (" + RUGIPP_LIST + ", read "
             "2026-12-16; file named in source_urls). The PDF has a text layer (Cyrillic, extracted by pdf_text.py); "
             "the gazette number and date are those of the pages' running header.")
RS_TOC = ("Amendments: the act lists of Službeni glasnik Republike Srpske 2011–2026 (gazette_toc.py --gazette rs, read "
          "2026-12-16, MH-136; 1 925 issues, of which 14 list no act and their PDFs were not conclusive: 2012/050, 080, 108; "
          "2014/039, 105; 2016/075, 099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104) list {}.")
RS_TOC_2002 = ("Amendments: the act lists of Službeni glasnik Republike Srpske 2002–2026 (gazette_toc.py --gazette rs --match "
               "ZEMLJISNO --match \"ULOZENIH UGOVORA\" --match KLASIRANJ --match BONITIRANJ --match \"KATASTRA VODOVA\" "
               "--match TESTAMENAT, read 2026-12-16, MH-419; 2 988 issues, of which 2002/001, 021, 029; 2003/004, 025, 046, "
               "072; 2004/079; 2006/048, 055, 080, 089, 096, 114; 2007/021, 025, 033; 2008/050, 058, 082, 109, 119; "
               "2010/045, 048, 051, 130 and the 2011–2026 issues named in MH-136's notes list no act and their PDFs were not "
               "conclusive) list {}.")
RS_TOC_1996 = ("Amendments: the act lists of Službeni glasnik Republike Srpske 1996–2002 (gazette_toc.py --gazette rs --from 1996 "
               "--to 2002 --match \"ULOZENIH UGOVORA\" --match \"UPISNIKA TESTAMENATA\", read 2026-12-16, MH-430; 349 issues, of "
               "which 100 list no act and their PDFs were not conclusive, among them 2001/046, 049–053, 057–060, 065–067, 069, "
               "070 after this rulebook's issue) and MH-419's scan of 2002–2026 (" + "--match \"ULOZENIH UGOVORA\"" + ") list {}.")
BD_SOURCE = ("Text: the Judicial Commission of Brčko District's PDF as posted on the judicial portal ({}, download "
             "named in source_urls, read 2026-12-16; the Commission's list of bylaws is " + PKBD_LIST + "): the text as "
             "adopted and signed, with the Commission's letterhead, not a gazette page. The Commission posts a Latin "
             "and a Cyrillic version; the Latin one is taken (the Inheritance Act it implements is in corpus/ in Latin).")
BD_LAW = "Zakon o nasljeđivanju Brčko distrikta Bosne i Hercegovine (corpus/brcko/zakon-o-nasljedjivanju-brcko-distrikta-bosne-i-hercegovine)"
ZPK = "Zakon o premjeru i katastru Republike Srpske (corpus/rs/zakon-o-premjeru-i-katastru-republike-srpske)"
SPLIT = "a word the text layer splits with a space"
HEADER = "the gazette's running header, which the text layer puts inside the paragraph"
COMPOUND = ("a compound hyphenated at a line end, which the text layer joins without its hyphen; the act writes it "
            "with the hyphen elsewhere")


def rugipp(name: str) -> str:
    return RUGIPP + urllib.parse.quote(name)


def fetch(url: str) -> bytes:
    """labour_bylaws.fetch, with RUGIPP's missing intermediate certificate added for www.rgurs.org."""
    context = None
    if url.startswith("https://www.rgurs.org/"):
        context = ssl.create_default_context()
        with urllib.request.urlopen(RUGIPP_INTERMEDIATE, timeout=60) as response:
            context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180, context=context) as response:
        return response.read()


_text_lines = lb.text_lines


YU_LATIN_SPACE_GAP = 0.1


def yu_latin_lines(raw: bytes, font: str) -> list[str]:
    """pdf_text.pdf_lines for old Službene novine FBiH pages set in a Latin YU font ('CC-TimesRoman': 'Slu`bene',
    '~lanak'): the glyphs drawn in a font whose name contains `font` are decoded by yu_font.decode before the lines are
    built, so that article headings are recognised; text in other fonts (a later issue's Times New Roman, the Serbian
    version's YU Cyrillic font) is kept as drawn (MH-419). These pages set justified lines with word spaces down to
    0.15 em and no space glyphs, while the glyphs of a word touch (gap 0): a gap over YU_LATIN_SPACE_GAP em is a space."""
    import yu_font  # noqa: PLC0415
    with contextlib.redirect_stderr(io.StringIO()):
        reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
        interpreter = pdf_text.PageReader(reader)
        pages = []
        for page in reader.pages:
            pieces = interpreter.page(page)
            for piece in pieces:
                if font in piece.font:
                    piece.text = yu_font.decode(piece.text)
            box = page.mediabox
            pages.append((float(box.bottom), float(box.top), pdf_text.to_lines(pieces, YU_LATIN_SPACE_GAP)))
        lines = pdf_text.paragraphs(pdf_text.drop_footnotes(pdf_text.drop_running(pages, lb.PROTECT)), lb.PROTECT)
    return [" ".join(line.split()) for line in lines if line.strip()]


def text_lines(act: dict, raw: bytes) -> list[str]:
    """labour_bylaws.text_lines; with act["syllable_spaces"], the 2012 gazette's syllable spaces are dropped; with
    act["yu_cyrillic"], gazette pages set in the YU Cyrillic font ('CirTimes', 2002–2007) are read in Cyrillic by
    yu_font.cyrillic_paragraphs, which joins lines into paragraphs by their indent (MH-419)."""
    if raw[:4] == b"%PDF" and act.get("yu_latin"):
        return yu_latin_lines(raw, act["yu_latin"])
    if raw[:4] == b"%PDF" and act.get("yu_cyrillic"):
        import yu_font  # noqa: PLC0415
        with contextlib.redirect_stderr(io.StringIO()):
            pairs = yu_font.cyrillic_paragraphs(raw)
        # the signature block ('Број: …') is set flush left after the last paragraph and joined to it: split it off
        lines = [" ".join(text.split()) for text, _ in pairs if text.strip()]
        return [part for line in lines for part in re.split(r" (?=Број: \d)", line)]
    if raw[:4] == b"%PDF" and act.get("syllable_spaces"):
        with contextlib.redirect_stderr(io.StringIO()):
            lines = pdf_text.pdf_lines(raw, lb.PROTECT, syllable_spaces=True)
        return [" ".join(line.split()) for line in lines if line.strip()]
    return _text_lines(act, raw)


_join_continuations = lb.join_continuations
KEEP: list = [None]   # the act being built's "keep" pattern: lines never joined to the line above (a table's rows)


def join_continuations(lines: list[str], keep=None):
    return _join_continuations(lines, keep or KEEP[0])


lb.fetch = fetch
lb.text_lines = text_lines
lb.join_continuations = join_continuations

_split_articles = lb.split_articles
LAYOUT: list = [{}]   # the act being built's extra split_articles options ("title_below"; MH-419)


def split_articles(lines: list[str], **kwargs):
    """labour_bylaws' split_articles, with the act's "layout" options added (title_below: each article's title stands
    on the line under its heading, as in the land register rulebooks)."""
    return _split_articles(lines, **{**kwargs, **LAYOUT[0]})


lb.split_articles = split_articles

_cut = lb.cut
SUBSCRIPT = str.maketrans("0123456789", "₀₁₂₃₄₅₆₇₈₉")


def cut(act: dict, lines: list[str]) -> list[str]:
    """labour_bylaws.cut; act["splits"] (first, at): the line starting with `first` is split before `at`; with
    act["subscripts"], a digit the page sets as a subscript, which the text layer puts on a
    line of its own with the punctuation after it on the next ('… поткласа 1' / '1' / ','), is written after the
    digit before it as a Unicode subscript ('… поткласа 1₁,'; MH-419)."""
    lines = _cut(act, lines)
    for first, at in act.get("splits", []):   # an article's heading the text layer runs into its first sentence
        hits = [i for i, line in enumerate(lines) if line.startswith(first) and at in line]
        if len(hits) != 1:
            raise SystemExit(f"{act['slug']}: split {first!r} matches {len(hits)} lines")
        line = lines[hits[0]]
        k = line.index(at)
        lines[hits[0]:hits[0] + 1] = [line[:k].rstrip(), line[k:]]
    if not act.get("subscripts"):
        return lines
    out: list[str] = []
    i = 0
    while i < len(lines):
        if (out and re.fullmatch(r"\d", lines[i]) and out[-1][-1:].isdigit() and i + 1 < len(lines)
                and re.fullmatch(r"[,.;]", lines[i + 1])):
            out[-1] += lines[i].translate(SUBSCRIPT) + lines[i + 1]
            i += 2
            continue
        out.append(lines[i])
        i += 1
    return out


lb.cut = cut


def transcribed_lines(name: str) -> list[str]:
    """The lines of a hand transcription in scripts/corpus/transcribed/ (format in the file's header, as for MH-416):
    comment and page lines left out, '+CONT+ ' lines appended to the line above. A file with an uncertain reading
    ([[x]]) is refused: none of this recipe's scans needed one, and a note would have to name it (MH-430)."""
    lines: list[str] = []
    for line in (HERE / "transcribed" / name).read_text(encoding="utf8").split("\n"):
        if not line.strip() or line.startswith("#") or line.startswith("=== str. "):
            continue
        if "[[" in line:
            raise SystemExit(f"{name}: uncertain reading in {line[:60]!r}; name it in the act's notes first")
        if line.startswith("+CONT+ "):
            lines[-1] += " " + line[len("+CONT+ "):]
        else:
            lines.append(line)
    return lines


def pages_pdf(raw: bytes, pages: list[int]) -> bytes:
    """A PDF of the given pages (1-based) of `raw`, so that only the pages with a text layer are read."""
    with contextlib.redirect_stderr(io.StringIO()):
        reader = pdf_text.pypdf.PdfReader(io.BytesIO(raw))
        writer = pdf_text.pypdf.PdfWriter()
        for n in pages:
            writer.add_page(reader.pages[n - 1])
        out = io.BytesIO()
        writer.write(out)
    return out.getvalue()


def read_scanned(act: dict, offline: bool) -> list[str]:
    """act["read"] for an act printed partly or wholly as a scan (MH-430): the text layer of the PDF pages
    act["text_pages"] (none: the whole act is scanned), read as text_lines reads them, then the hand transcription
    act["transcription"] of the scanned pages that follow."""
    raw = source(act, offline)
    lines = text_lines(act, pages_pdf(raw, act["text_pages"])) if act.get("text_pages") else []
    return lines + transcribed_lines(act["transcription"])


# The Cantonal Court in Livno posts the gazette pages of the FBiH land register rulebook and its amendments (MH-419)
LIVNO2 = "https://portalfo2.pravosudje.ba/vstvfo-api/vijest/download/"
LIVNO_PAGE = "https://ksud-livno.pravosudje.ba/vstvfo/B/10/article/156349"
POSLOVNE = ("147_1. Правилник о успостављању и вођењу књиге уложених уговора о продаји пословних зграда са "
            "измјенама.pdf")
STAMBENE = ("146_1. Правилник о вођењу књиге уложених уговора о откупу стамбених зграда и станова са измјенама и "
            "допунама.pdf")
# The Notary Chamber of RS's WordPress uploads; the server answers only a browser User-Agent (fetch_act.USER_AGENT)
NOTARRS = "https://notarrs.com/wp-content/uploads/"
TESTAMENTI = "pravilnik-o-vodjenju-upisnika-o-sacinjenim-pohranjenim-opozvanim-i-proglasenim-testamentima"
VODOVI = "139_1. Правилник о начину оснивања и одржавања катастра водова са измјенама и допунама.pdf"

ACTS = [
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-postupku-javnog-konkursa-za-raspolaganje-nepokretnostima-u-svojini-republike-srpske-i-"
                "jedinica-lokalne-samouprave",
        "title": "Правилник о поступку јавног конкурса за располагање непокретностима у својини Републике Српске и "
                 "јединица локалне самоуправе",
        "gazette": "Službeni glasnik Republike Srpske 20/12",
        "url": rugipp("138_1. Правилник о поступку јавног конкурса.pdf"),
        "start": "На основу члана 348. Закона о стварним правима",
        "end": "Број: 21-01/052-729/11",
        "syllable_spaces": True,
        "drop": [("26 SLU@BENI GLASNIK REPUBLIKE SRPSKE - Broj 20", "Члан 2.")],
        "notes": [
            "Bylaw of the director of the Republic Administration for Geodetic and Property Affairs of RS under the "
            "Zakon o stvarnim pravima (RS; corpus/rs/zakon-o-stvarnim-pravima) čl. 348 (st. 2: 'Pravilnik o postupku javnog "
            "konkursa iz stava 1. ovog člana donijeće direktor Republičke uprave za geodetske i imovinsko-pravne poslove'), "
            "and the Zakon o republičkoj upravi čl. 86 st. 2–3. Službeni glasnik Republike Srpske 20/12 (6. 3. 2012), pp. "
            "25–26; in force on the eighth day after publication (čl. 27).",
            RS_SOURCE,
            "The 2012 pages space words into syllables in their text layer ('Ре пу блич ка упра ва'): each syllable break is "
            "a space glyph the next glyph draws over, which pdf_text.py's syllable_spaces drops (MH-405); the words that "
            "result were checked against the vocabulary of the RS acts in corpus/ (none left split). The running header of "
            "p. 26, set in the gazette's old Latin font ('26 SLU@BENI GLASNIK REPUBLIKE SRPSKE - Broj 20 6.03.2012.'), "
            "which the text layer puts inside čl. 1, is dropped.",
            RS_TOC.format("this rulebook (20/12) and no act amending it"),
            "Kept as published: čl. 20 tač. a names 'чланом 6, односно чланом 7.' and tač. b 'члану 9.' (the decision on "
            "the conditions is čl. 5–6, the conditions čl. 7–8, the notice čl. 10); čl. 21 st. 2 says 'става 1. овог "
            "правилника'.",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-nacinu-osnivanja-i-odrzavanja-katastra-nepokretnosti-republike-srpske",
        "title": "Правилник о начину оснивања и одржавања катастра непокретности Републике Српске",
        "gazette": "Službeni glasnik Republike Srpske 11/14, 25/14, 31/15",
        "url": rugipp("136_1. Правилник о начину оснивања и одржавања катастра непокретности Републике Српске са "
                      "измјенама и допунама.pdf"),
        "start": "На основу члана 179. тачка ж) Закона о премjеру",   # the page writes 'премjеру' with a Latin 'j'
        "end": "Број: 21.01/052-645/13",
        "corrections": [("уоквири љубича- стим", "уоквири љубичастим"), ("на катастар- ском плану", "на катастарском плану")],
        "amendments": [
            {"act": "25/14", "file": "source.pdf", "url": rugipp("136_1. Правилник о начину оснивања и одржавања катастра "
                                                                 "непокретности Републике Српске са измјенама и допунама.pdf"),
             "start": "На основу члана 179. тачка ж) Закона о премјеру и катастру Републике Српске (“Службени гласник "
                      "Републике Српске”, број 6/12) и члана 89. став 2. Закона о републичкој управи (“Службени гласник "
                      "Републике Српске”, бр. 118/08, 11/09, 74/10, 86/10, 24/12 и 121/12), в.д. директора",
             "end": "Број: 21.01/052-645/13"},
            {"act": "31/15", "file": "source.pdf", "url": rugipp("136_1. Правилник о начину оснивања и одржавања катастра "
                                                                 "непокретности Републике Српске са измјенама и допунама.pdf"),
             "start": "На основу члана 179. тачка ж) Закона о премјеру и катастру Републике Српске (“Службени гласник "
                      "Републике Српске”, број 6/12) и члана 89. став 2. Закона о републичкој управи (“Службени гласник "
                      "Републике Српске”, бр. 118/08, 11/09, 74/10, 86/10, 24/12 и 121/12), директор",
             "end": "Број: 21.01/052-171/15"},
        ],
        "notes": [
            "Bylaw of the acting director of the Republic Administration for Geodetic and Property Affairs of RS, with the "
            "consent of the Government, under " + ZPK + " čl. 179 tač. ž (6/12), and the Zakon o republičkoj upravi čl. 89 "
            "st. 2. Službeni glasnik Republike Srpske 11/14 (21. 2. 2014); in force on the eighth day after publication "
            "(čl. 89). Its čl. 88 repealed the rulebook of the same title, 62/12.",
            RS_SOURCE + " The PDF holds the rulebook (11/14, with its forms) and the two amending rulebooks after "
            "it (25/14, 31/15).",
            "Amended by the Правилник о измјенама и допунама Правилника о начину оснивања и одржавања катастра "
            "непокретности Републике Српске, Službeni glasnik Republike Srpske 25/14 (3. 4. 2014; čl. 2 st. 3, čl. 49, 51 "
            "and čl. 50 st. 4 replaced, 'основног' deleted in čl. 50 st. 3, čl. 59 st. 5, the reference in čl. 86 st. 1 "
            "changed from čl. 83 to čl. 85, čl. 87a inserted) and by the Правилник о измјенама и допунама … 31/15 (24. 4. "
            "2015; čl. 11 st. 1 tač. a podtač. 3, čl. 12 and 14 tač. g and d, čl. 48a inserted), both applied here. The "
            "amending rulebooks print their articles 'Члан 87а.' and 'Члан 48а.' (Cyrillic letters); the ids are čl. 87a "
            "and čl. 48a. 25/14 shares its document number with 11/14 (21.01/052-645/13), as printed.",
            "Forms and code lists printed after the signature are not ingested: Прилог 1 (the temporary property sheet, "
            "named in čl. 3 st. 4), Прилог 2 (the code list of land use, čl. 11 tač. d) and the model records, decisions "
            "and notices that follow (обрасци).",
            "Kept as published: čl. 11 prints its first paragraph without '(1)' and the next two as '(2)' and '(3)' (so "
            "čl. 11 st. 1 is the unnumbered first paragraph); the examples in čl. 42 st. 5 and 6 are fractions printed as "
            "numerator over denominator on two lines ('Сл - 3, СП - 10' over 'БЛ - 12, ФС - 7'; 'СДП - 11.' over 'Сл - 3'), "
            "kept on two lines; čl. 48a st. 1 (31/15) writes 'Комисијa' with a Latin 'a'; the base text writes "
            "'премjеру' with a Latin 'j' in the enacting sentence. čl. 59 st. 5 of 11/14 ('покре- нутом') is replaced by "
            "25/14, so its hyphenation was not corrected. The clause text of čl. 62 st. 2 stays on its own line within "
            "the paragraph.",
            RS_TOC.format("the rulebook (11/14, after the Government's consent, 2/14), the amending rulebooks 25/14 (consent "
                          "23/14) and 31/15 (consent 32/15, published after the rulebook) and no other amending act; it "
                          "repealed the rulebook of the same title 62/12"),
            "Reading for later stages: čl. 2 st. 3 and čl. 87a (25/14) let the cadastre be established for part of a "
            "cadastral municipality, at least one parcel, 'у складу са чланом 71. став 3. Закона'; " + ZPK.split(" (")[0] +
            " čl. 71 st. 2 as it stands in corpus/ (after 110/16, 62/18, 90/23) says 'Katastar nepokretnosti osniva se za "
            "cijelu katastarsku opštinu' and its st. 3 now lists the data the cadastre is established from. Not compared "
            "further here (stage 3).",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-finansiranju-komisija-za-izlaganje-na-javni-uvid-podataka-o-nepokretnostima-i-"
                "utvrdjivanje-prava-na-nepokretnostima",
        "title": "Правилник о финансирању комисија за излагање на јавни увид података о непокретностима и утврђивање "
                 "права на непокретностима",
        "gazette": "Službeni glasnik Republike Srpske 25/14",
        "url": rugipp("135_1. Правилник о финансирању комисија за излагање на јавни увид података о непокретностима и "
                      "у.pdf"),
        "start": "На основу члана 179. тачка н) Закона о премjеру",
        "end": "Број: 21.01/052-334/13",
        "corrections": [("података о не- покретностима", "података о непокретностима")],
        "notes": [
            "Bylaw of the acting director of the Republic Administration for Geodetic and Property Affairs of RS, with the "
            "consent of the Government, under " + ZPK + " čl. 179 tač. n (6/12) and the Zakon o republičkoj upravi čl. 89 "
            "st. 2. Službeni glasnik Republike Srpske 25/14 (3. 4. 2014), pp. 44–45; in force on the eighth day after "
            "publication (čl. 5).",
            RS_SOURCE,
            RS_TOC.format("this rulebook (25/14; Government consent 12/14) and no act amending it"),
            "Reading for later stages: čl. 4 leaves the amount of the commission's fee to an act of the Government; " +
            ZPK.split(" (")[0] + " čl. 71 st. 7 (as amended) names it the Odluka o visini naknade za rad komisija za "
            "izlaganje (RUGIPP posts the 2026 decision under 'Odluke i uputstva'; not ingested).",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-sadrzaju-i-nacinu-vodjenja-registra-cijena-nepokretnosti",
        "title": "Правилник о садржају и начину вођења Регистра цијена непокретности",
        "gazette": "Službeni glasnik Republike Srpske 2/18",
        "url": rugipp("149_1. Правилник о садржају и начину вођења Регистра цијена непокретности.pdf"),
        "start": "На основу члана 118а. став 7. Закона о премјеру и катастру",
        "end": "Број: 21.01/052-113/17",
        "append_to_previous": ["Закона о премјеру и катастру Републике Српске уноси податке у Регистар."],
        "notes": [
            "Bylaw of the acting director of the Republic Administration for Geodetic and Property Affairs of RS, with the "
            "consent of the Government (20 December 2017), under " + ZPK + " čl. 118a st. 7 (6/12, 110/16) and the Zakon o "
            "republičkoj upravi čl. 89 st. 2. Službeni glasnik Republike Srpske 2/18 (8. 1. 2018); in force on the eighth "
            "day after publication (čl. 30).",
            RS_SOURCE,
            RS_TOC.format("this rulebook (2/18; Government consent 110/17) and no act amending it"),
            "The annexes printed after the signature are not ingested: ПРИЛОГ 1 (Шифре непокретности, the code list of "
            "kinds of real property) and ПРИЛОГ 2 (the instruction for filling in the questionnaire for the Register, with "
            "its forms).",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-nacinu-osnivanja-i-odrzavanja-sistema-masovne-procjene-vrijednosti-nepokretnosti-i-"
                "sadrzaju-i-nacinu-vodjenja-registra-procijenjenih-vrijednosti-nepokretnosti",
        "title": "Правилник о начину оснивања и одржавања система масовне процјене вриједности непокретности и "
                 "садржају и начину вођења Регистра процијењених вриједности непокретности",
        "gazette": "Službeni glasnik Republike Srpske 92/24, 81/26",
        "url": rugipp("208_1. ПРАВИЛНИК О НАЧИНУ ОСНИВАЊА И ОДРЖАВАЊА СИСТЕМА МАС ПРОЦ ВРИЈ СА ИЗМЈЕНАМА И "
                      "ДОПУНАМА.pdf"),
        "start": "На основу члана 118д. Закона о премјеру и катастру Републике Српске (“Службени гласник Републике "
                 "Српске”, бр. 6/12, 110/16, 22/18 - Одлука",
        "end": "Број: 21.01/052-295/24",
        "corrections": [("непокрет- ности и садржај", "непокретности и садржај")],
        "amendments": [
            {"act": "81/26", "file": "source.pdf", "url": rugipp("208_1. ПРАВИЛНИК О НАЧИНУ ОСНИВАЊА И ОДРЖАВАЊА СИСТЕМА МАС "
                                                                 "ПРОЦ ВРИЈ СА ИЗМЈЕНАМА И ДОПУНАМА.pdf"),
             "start": "На основу члана 118д. Закона о премјеру и катастру Републике Српске (“Службени гласник Републике "
                      "Српске”, бр. 6/12, 110/16, 22/18 – Одлука",
             "end": "Број: 21.01/052-295/24"},
        ],
        "notes": [
            "Bylaw of the director of the Republic Administration for Geodetic and Property Affairs of RS, with the consent "
            "of the Government (9 October 2024), under " + ZPK + " čl. 118d and the Zakon o republičkoj upravi čl. 83 st. "
            "2. Službeni glasnik Republike Srpske 92/24 (22. 10. 2024); in force on the eighth day after publication (čl. "
            "22).",
            RS_SOURCE + " The PDF holds the rulebook (92/24) and the amending rulebook after it (81/26, with the "
            "issue's masthead on its second page, which falls inside čl. 10б of the amending act; the check of inserted "
            "text takes the two parts of that paragraph on either side of it).",
            "Amended by the Правилник о допунама Правилника о начину оснивања и одржавања система масовне процјене "
            "вриједности непокретности и садржају и начину вођења Регистра процијењених вриједности непокретности, "
            "Službeni glasnik Republike Srpske 81/26 (31. 8. 2026; čl. 10a–10v, čl. 14 st. 3 and čl. 16a–16v inserted; in "
            "force on the eighth day after publication, its čl. 4), applied here. Its articles are printed 'Члан 10а.', "
            "'10б.', '10в.', '16а.', '16б.', '16в.' (Cyrillic letters); the ids are čl. 10a, 10b, 10v, 16a, 16b, 16v. 81/26 "
            "keeps the document number of 92/24 (21.01/052-295/24), as printed; čl. 16a st. 5 'синхро-' at a line end is "
            "read 'синхронизацију'.",
            RS_TOC.format("the rulebook (92/24; Government consent 87/24), the amending rulebook 81/26 (consent 76/26) and "
                          "no other amending act"),
            "The annexes are not ingested: Прилог 1 and 2 (the data on buildings and on their separate parts that the "
            "Register of Real Property holds, printed after the signature of 92/24 and named in čl. 8 st. 2–3) and Прилог "
            "3–5 (the enumerator's card, the record of cards issued and the notice left at the property, printed after "
            "81/26 and named in its čl. 16a st. 6, 16b st. 1 and 16v st. 1).",
        ],
    },
    {
        "jurisdiction": "brcko",
        "slug": "pravilnik-o-nacinu-vodjenja-registra-testamenata-i-drugih-nasljednopravnih-poslova-u-brcko-distriktu-bih",
        "title": "Pravilnik o načinu vođenja Registra testamenata i drugih nasljednopravnih poslova u Brčko distriktu BiH",
        "gazette": "Službeni glasnik Brčko distrikta BiH 13/18",
        "url": PORTAL + "78974",
        "source_name": "source.pdf",
        "start": "Na osnovu člana 128. stav (2) u vezi sa članom 275. stav (1)",
        "end": "PREDSJEDNIK",
        "append_to_previous": ["Registar), u kojem se evidentiraju", "Zakon o nasljeđivanju), kao i sporazum"],
        "notes": [
            "Bylaw of the Judicial Commission of Brčko District under " + BD_LAW + " čl. 128 st. 2 ('Registar iz stava 1 "
            "ovog člana vodi Pravosudna komisija … po pravilima koja će posebnim pravilnikom propisati') with čl. 275 st. 1, "
            "adopted at its 194th regular session on 26 March 2018 (SuPK-491/18); in force within eight days of publication "
            "(čl. 38). The gazette number, Službeni glasnik Brčko distrikta BiH 13/18, is the one the Uputstvo on its "
            "application cites (its preamble and point 39); the PDF itself names none.",
            BD_SOURCE.format(PORTAL + "78974 'Pravilnik o nacinu vodjenja registra lat.pdf'; Cyrillic: 78980"),
            "Kept as published: čl. 7 st. 2 ends without a full stop; čl. 3 names the instruction 'Uputstvo o načinu "
            "vođenja i korišćenja Registra testamenata i drugih nasljedno pravnih poslova', while the instruction the "
            "President adopted is titled 'Uputstvo o primjeni Pravilnika o načinu vođenja Registra …' (corpus/brcko/"
            "uputstvo-o-primjeni-…); čl. 36 calls it 'Uputstvo o primjeni ovog Pravilnika'.",
            "Amendments: the Commission's list of bylaws (" + PKBD_LIST + ", 30 entries, read 2026-12-16) shows no act "
            "amending this one; Službeni glasnik Brčko distrikta BiH has no free act lists (corpus/SOURCES.md), so a later "
            "amendment cannot be excluded.",
        ],
    },
    {
        "jurisdiction": "brcko",
        "slug": "pravilnik-o-visini-nagrade-i-naknade-troskova-notara-kao-povjerenika-suda-u-ostavinskom-postupku",
        "title": "Pravilnik o visini nagrade i naknade troškova notara kao povjerenika suda u ostavinskom postupku",
        "gazette": "Službeni glasnik Brčko distrikta BiH (issue number not found; adopted 26. 3. 2018)",
        "url": PORTAL + "78975",
        "start": "Na osnovu člana 272. stav (1) Zakona o nasljeđivanju",
        "end": "PREDSJEDNIK",
        "keep": re.compile(r"^(do|preko) \d{2,3}\.000,00 KM"),   # the rows of the table in čl. 7 st. 1
        "notes": [
            "Bylaw of the Judicial Commission of Brčko District under " + BD_LAW + " čl. 272 st. 1 ('Visinu nagrade i "
            "naknade troškova za radnje iz člana 271 ovog zakona propisat će Pravosudna komisija') with čl. 275 st. 2, "
            "adopted at its 194th regular session on 26 March 2018 (SuPK-492/18); in force on the eighth day after "
            "publication in Službeni glasnik Brčko distrikta BiH (čl. 13). The PDF names no gazette number and none was "
            "found on a free official source.",
            BD_SOURCE.format(PORTAL + "78975 'Pravilnik o visini nagrade lat.pdf'; Cyrillic: 78981"),
            "The table of čl. 7 st. 1 (value of the estate, fee) is kept a row per line under the paragraph, as printed: "
            "its header row and four rows ('do 50.000,00 KM 50,00 KM' … 'preko 200.000,00 KM 300,00 KM').",
            "Amendments: the Commission's list of bylaws (" + PKBD_LIST + ", read 2026-12-16) shows no act amending this "
            "one; Službeni glasnik Brčko distrikta BiH has no free act lists, so a later amendment cannot be excluded. The "
            "fees for other notarial acts are in the Privremena tarifa o nagradama i naknadama notara u Brčko distriktu "
            "BiH (Zakon o notarima; on the Commission's list), which čl. 5 st. 1 and čl. 12 refer to; not ingested.",
        ],
    },
    {
        "jurisdiction": "brcko",
        "slug": "uputstvo-o-primjeni-pravilnika-o-nacinu-vodjenja-registra-testamenata-i-drugih-nasljednopravnih-"
                "poslova-u-brcko-distriktu-bosne-i-hercegovine",
        "title": "Uputstvo o primjeni Pravilnika o načinu vođenja Registra testamenata i drugih nasljednopravnih poslova "
                 "u Brčko distriktu Bosne i Hercegovine",
        "gazette": "Službeni glasnik Brčko distrikta BiH (issue number not found; adopted 26. 4. 2018)",
        "url": PORTAL + "78976",
        "start": "Na osnovu odredbe člana 128. Zakona o nasljeđivanju",
        "end": "Predsjednik Broj: SuPK-668/18",
        "append_to_previous": ["13/18), predsjednik Pravosudne komisije", "Registar (Knjiga Registra, upisnici",
                               "Na toj stranici se upisuje kalendarska godina"],
        "corrections": [("R1“ -“Upisnik Ugovora o nasljeđivanju – R2“ -“Upisnik Sporazuma",
                         "R1“\n-“Upisnik Ugovora o nasljeđivanju – R2“\n-“Upisnik Sporazuma",
                         "three lines of a list that pdf_text.py joins into one; kept one item per line as printed"),
                        ("Obrazac R1- JT,", "Obrazac R1-JT,", "a form label broken at a line end after its hyphen; the "
                         "Uputstvo writes 'R1-JT' everywhere else")],
        "points_as_articles": "Član",
        "notes": [
            "Instruction of the President of the Judicial Commission of Brčko District under " + BD_LAW + " čl. 128 and čl. "
            "35 of the Pravilnik o načinu vođenja Registra testamenata … (13/18) (corpus/brcko/pravilnik-o-nacinu-vodjenja-"
            "registra-testamenata-…), 26 April 2018 (SuPK-668/18); in force on the day after publication in Službeni "
            "glasnik Brčko distrikta BiH (point 55). The PDF names no gazette number and none was found on a free official "
            "source.",
            BD_SOURCE.format(PORTAL + "78976 'Uputstvo lat.pdf'; Cyrillic: 78982"),
            "The instruction is divided into points ('1. …' to '55.'), not articles; each point is stored as the entry "
            "'čl. N' (points_as_articles, as for the RS refund instruction, MH-395). Cite them as points: 'čl. 22' here is "
            "point 22. The titles 'I - RUČNO VOĐENJE REGISTRA' … 'VII - ELEKTRONSKO VOĐENJE REGISTRA' are recorded as "
            "'part'; point 1 stands before the first of them.",
            "The forms the instruction names (point 54: the books R1–R3 and the request and extract forms R1-JT, R1-PT, "
            "R2, R3, R1-A, R1-B, R2-A, R3-A, R4–R7, 'sastavni dio ovog Uputstva') are not in the posted PDF and are not "
            "ingested.",
            "Kept as published: the preamble cites čl. 35 of the Pravilnik, whose čl. 36 provides for this instruction; "
            "point 39 writes 'Registra testamenta' and 'članu 16. Pravilnika' for the fee, which the Pravilnik sets in čl. "
            "28; 'upustva' (point 52), 'distrika' (preamble).",
            "Amendments: the Commission's list of bylaws (" + PKBD_LIST + ", read 2026-12-16) shows none; Službeni glasnik "
            "Brčko distrikta BiH has no free act lists, so a later amendment cannot be excluded.",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-katastarskom-klasiranju-i-bonitiranju-zemljista",
        "title": "Правилник о катастарском класирању и бонитирању земљишта",
        "gazette": "Službeni glasnik Republike Srpske 74/14",
        "url": rugipp("142_1. Правилник о катастарском класирању и бонитирању земљишта.pdf"),
        "start": "На основу члана 179. тачка е) Закона о премјеру",
        "end": "Број: 21.01/052-74/14",
        "subscripts": True,
        "corrections": [("на дије- лу катастарске", "на дијелу катастарске")],
        "notes": [
            "Bylaw of the acting director of the Republic Administration for Geodetic and Property Affairs of RS, with the "
            "consent of the Government (1. 7. 2014), under " + ZPK + " čl. 179 tač. e (6/12), and the Zakon o republičkoj "
            "upravi čl. 89 st. 2. Službeni glasnik Republike Srpske 74/14 (22. 8. 2014); in force on the eighth day after "
            "publication (čl. 59). Its čl. 58 repealed the rulebook of the same title, 34/13; čl. 57 keeps classification "
            "procedures begun before it under the rules then in force.",
            RS_SOURCE,
            "čl. 56 st. 1 prints each subclass as the class figure with a subscript ('прва поткласа 1' with a smaller '1' "
            "set below the line); the text layer puts the subscript and the comma after it on lines of their own. They are "
            "written as Unicode subscripts ('1₁,', '2₂,'), as printed: the page gives '1₁' and '2₂' for each of the six "
            "classes, not the class's own figure.",
            RS_TOC_2002.format("this rulebook (74/14; Government consent 67/14) and no act amending it; earlier "
                               "rulebooks of the same title are 28/04, 106/08 and 34/13"),
            "Kept as published: čl. 32 st. 2 lists 'голет' twice (tač. 2 and 6); čl. 35 tač. 10 refers to the barren land "
            "'из члана 34. ст. 2. и 3.' and tač. 11 to land for special purposes 'из члана 35.' (the barren land is čl. 32 "
            "st. 2–3, the land for special purposes čl. 33); and Latin letters inside Cyrillic words, as "
            "the text layer has them: 'основa' with a Latin 'a' (čl. 6, 7, 8, 10, 14 twice, 17), 'неуспjеха' with a Latin "
            "'j' (čl. 26 tač. 3) and 'виноградa' with a Latin 'a' (čl. 26 tač. 4).",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-postupanju-u-zemljisnoknjiznim-stvarima",
        "title": "Правилник о поступању у земљишнокњижним стварима",
        "gazette": "Službeni glasnik Republike Srpske 105/03, 23/07",
        "url": rugipp("150_1. Правилник о поступању у земљишно-књижним стварима са измјенама и допунама.pdf"),
        "yu_cyrillic": True,
        "layout": {"title_below": True, "line_paragraphs": True},
        "start": "На основу члана 27. став 2. и члана 34. Закона о земљишним књигама (",
        "end": "Број: 01/2-023-82/03",
        "amendments": [
            {"act": "23/07", "file": "source.pdf",
             "url": rugipp("150_1. Правилник о поступању у земљишно-књижним стварима са измјенама и допунама.pdf"),
             "start": "На основу члана 27. став 2. и члана 34. Закона о земљишним књигама Републике Српске",
             "end": "Број: 08.01/052-34/07"},
        ],
        "notes": [
            "Bylaw of the Minister of Justice of RS under the Zakon o zemljišnim knjigama čl. 27 st. 2 and čl. 34 (the "
            "enacting sentence cites Službeni glasnik Republike Srpske 74/02; the law in corpus/ is the Zakon o zemljišnim "
            "knjigama Republike Srpske 67/03 with 46/04, 109/05, 119/08, corpus/rs/zakon-o-zemljisnim-knjigama-republike-"
            "srpske, whose čl. 27 st. 2 and čl. 34 make the same delegations: the archive's keeping and conditions, and an "
            "instruction on receiving and registering requests), and the Zakon o ministarstvima čl. 58. Službeni glasnik "
            "Republike Srpske 105/03 (11. 12. 2003), pp. 1–7; signed 11. 9. 2003; in force on the eighth day after "
            "publication (čl. 42).",
            RS_SOURCE + " The PDF holds the rulebook (105/03) and, after it, the amending rulebook (23/07, with the "
            "issue's front page). RUGIPP's file name writes 'земљишно-књижним'; the rulebook's own title prints "
            "'ЗЕМЉИШНОКЊИЖНИМ', the amending rulebook 'ЗЕМЉИШНО-КЊИЖНИМ'.",
            "The pages are set in the YU Cyrillic font ('CirTimes.New.Roman'; scripts/corpus/yu_fonts.py: cyrillic-yu, "
            "glyph widths i 542, l 509), whose text layer reads like Latin ('zemqi{ne kwige'): read in Cyrillic with "
            "yu_font.cyrillic_paragraphs, lines joined into paragraphs by their indent (MH-402, MH-407). The Roman "
            "numeral in čl. 7 ('Уписни II дио'), set in Times New Roman, stays Latin. The signature block, which the "
            "page sets flush left after the last paragraph, is split off at 'Број:'. The rulebook numbers no paragraph; "
            "the articles of 23/07 number theirs '(1)' ….",
            "Amended by the Правилник о допунама Правилника о поступању у земљишно-књижним стварима, Službeni glasnik "
            "Republike Srpske 23/07 (29. 3. 2007; signed 20. 3. 2007, Minister of Justice, under the Zakon o zemljišnim "
            "knjigama Republike Srpske 67/03, 46/04, 109/05, čl. 27 st. 2 and čl. 34), whose čl. 1 inserts čl. 41а "
            "(harmonising the A sheet with a new survey) and čl. 41б (taking over the real property cadastre) after čl. "
            "41, applied here. The amending rulebook prints 'Члан 41а.' and 'Члан 41б.' with Cyrillic letters; the ids "
            "are čl. 41a and čl. 41b. The heading of čl. 41а is printed on two lines, joined here.",
            RS_TOC_2002.format("this rulebook (105/03) and the amending rulebook 23/07 and no other act amending it"),
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-nacinu-osnivanja-i-odrzavanja-katastra-vodova",
        "title": "Правилник о начину оснивања и одржавања катастра водова",
        "gazette": "Službeni glasnik Republike Srpske 11/14, 14/21, 33/26",
        "url": rugipp(VODOVI),
        "start": "На основу члана 179. тачка н) Закона о премјеру и катастру Републике Српске (“Службени гласник "
                 "Републике Српске, број 6/12)",
        "end": "Број: 21.01/052-644/13",
        "joins": ["9) канали са цијевима за гориво од цистерне до топлане"],
        "amendments": [
            {"act": "14/21", "file": "source.pdf", "url": rugipp(VODOVI),
             "start": "На основу члана 179. тачка и) Закона о премјеру и катастру Републике Српске (“Службени гласник "
                      "Републике Српске”, бр. 6/12, 110/16 и 62/18)",
             "end": "Број: 21.01/052-478/20"},
            {"act": "33/26", "file": "source.pdf", "url": rugipp(VODOVI),
             "start": "На основу члана 179. тачка и) Закона о премјеру и катастру Републике Српске (“Службени гласник "
                      "Републике Српске”, бр. 6/12, 110/16, 22/18",
             "end": "Број: 21.01/052-478/20"},
        ],
        "notes": [
            "Bylaw of the acting director of the Republic Administration for Geodetic and Property Affairs of RS, with the "
            "consent of the Government, under " + ZPK + " čl. 179 tač. n (6/12, as the enacting sentence cites it; the "
            "amending rulebooks cite čl. 179 tač. i of the law as amended), and the Zakon o republičkoj upravi čl. 89 st. "
            "2. Službeni glasnik Republike Srpske 11/14 (21. 2. 2014); signed 12. 12. 2013; in force on the eighth day "
            "after publication (čl. 49). Its čl. 48 repealed the rulebook of the same title, 58/12.",
            RS_SOURCE + " The PDF holds the rulebook (11/14, with Прилог 1–8), the amending rulebook 14/21 (with the "
            "annexes it adds) and the amending rulebook 33/26 (with the annexes it replaces): one rulebook and two "
            "amending acts, all in force (MH-136 had read the file as 11/14 and a later rulebook).",
            "Amended by the Правилник о измјенама и допунама Правилника о начину оснивања и одржавања катастра водова, "
            "Službeni glasnik Republike Srpske 14/21 (19. 2. 2021; Government consent of 11. 2. 2021; čl. 3, 9, 15, 17, "
            "31 and 47 replaced, čl. 8 st. 2, čl. 16 st. 4, čl. 26 st. 2, čl. 27 st. 1 and čl. 28 st. 3 replaced, čl. 8 "
            "st. 3 and čl. 26 st. 3–4 inserted, čl. 16 st. 6 and čl. 38 deleted), and by the Правилник о измјенама "
            "Правилника … 33/26 (21. 4. 2026; consent of 8. 4. 2026; čl. 8, 26 and 46 replaced, 'и снимање' deleted in "
            "čl. 9 and 'и базе података катастра непокретности' in čl. 44, Прилог 8 deleted), both applied here, in that "
            "order. The two amending rulebooks print the same document number, 21.01/052-478/20. A deleted article is "
            "kept as '(брисано)' (čl. 38).",
            RS_TOC_2002.format("the rulebook (11/14; Government consent 2/14), the amending rulebooks 14/21 (consent "
                               "8/21) and 33/26 (consent 28/26) and no other amending act; the earlier rulebook of the "
                               "same title is 58/12"),
            "Annexes printed after the signatures are not ingested: Прилог 1 (the code of the lines' basic data, čl. 28 "
            "st. 2) and Прилог 2–8 (forms) of 11/14; the annexes 14/21 prints (Прилог 9, the topographic key, čl. 3 st. 3, "
            "and Прилог 10) and those 33/26 prints (Прилог 6, 7, 10 and 11).",
            "Text of the amending rulebooks: 14/21 čl. 5 hyphenates 'Ре- публике' at a column end; the inserted čl. 16 "
            "st. 4 reads 'Републике' (the edit checks the text as printed). In 14/21 čl. 4 (čl. 15 st. 1 tač. д item 20 "
            "and st. 2 tač. д) the text layer runs the next list item 'ђ)' into the line above; it is set on its own "
            "line, as the other items.",
            "Kept as published: Latin letters inside Cyrillic words, as the text layer has them: 'хидроелектранa' and "
            "'термоелектранa' with a Latin 'a' (čl. 15 st. 1 tač. в, 14/21), 'GМL' with a Cyrillic 'М' in čl. 26 st. 1 "
            "tač. г (33/26), 'oвог' with a Latin 'o' in čl. 8 st. 5 (33/26). čl. 26 st. 3 (33/26) refers to 'става 2.' "
            "for the description of GML, as printed.",
        ],
    },
    {
        "jurisdiction": "fbih",
        "slug": "pravilnik-o-postupanju-u-zemljisnoknjiznim-stvarima",
        "title": "Pravilnik o postupanju u zemljišnoknjižnim stvarima",
        "gazette": "Službene novine Federacije BiH 5/03, 10/07, 80/11, 6/22, 101/23",
        "url": LIVNO2 + "153995",
        "yu_latin": "CC-TimesRoman",
        "layout": {"title_below": True},
        "start": "Na temelju članka 27. stavak 2. i članka 34. Zakona o zemljišnim knjigama Federacije Bosne i "
                 "Hercegovine",
        "end": "Broj 01-40/02",
        "splits": [("Rukovanje zemljišnom knjigom Zemljišnom knjigom", "Zemljišnom knjigom može")],
        "amendments": [
            {"act": "10/07", "file": "10-07.pdf", "url": LIVNO2 + "153994",
             "start": "Na temelju članka 27. stavak 2. i članka 34. Zakona o zemljišnim knjigama Federacije Bosne i "
                      "Hercegovine (\"Službene novine Federacije BiH\", broj 58/02, 19/03 i 54/04)",
             "end": "Broj 01-40/02 siječanj 2007."},
            {"act": "80/11", "file": "80-11.pdf", "url": LIVNO2 + "153993",
             "start": "Na osnovu člana 27. stav 2. i člana 34. Zakona o zemljišnim knjigama",
             "end": "Stupanje na snagu Ovaj pravilnik"},
            {"act": "6/22", "file": "6-22.pdf", "url": LIVNO2 + "153992",
             "start": "Na temelju članka 27. stavak (2) i članka 34. Zakona o zemljišnim knjigama",
             "end": "Broj 01-02-2-990/21"},
            {"act": "101/23", "file": "101-23.pdf", "url": LIVNO2 + "154000",
             "start": "Temeljem članka 27. stavak (2) i članka 34. Zakona o zemljišnim knjigama",
             "end": "Broj 01-02-2-990/21"},
        ],
        "notes": [
            "Bylaw of the Federal Minister of Justice under the Zakon o zemljišnim knjigama Federacije Bosne i Hercegovine "
            "(58/02; corpus/fbih/zakon-o-zemljisnim-knjigama-federacije-bosne-i-hercegovine, 19/03, 54/04, 61/22) čl. 27 "
            "st. 2 (the archive's keeping and conditions) and čl. 34 (an instruction on receiving and registering "
            "requests). Službene novine Federacije BiH 5/03 (10. 2. 2003); signed 27. 12. 2002 (Broj 01-40/02); in force "
            "on the eighth day after publication (čl. 42).",
            "Text: the gazette pages of Službene novine Federacije BiH as posted by the Cantonal Court in Livno "
            "(Kantonalni sud u Livnu) under 'Dokumenti → Zakonska regulativa → Ostali propisi' (" + LIVNO_PAGE + ", item "
            "of 29. 12. 2023, read 2026-12-16; the files are downloads of the judicial portal, named in source_urls; the "
            "same five files are posted twice, 153991–153995 and 153996–154000, with equal contents). The Federal Ministry "
            "of Justice posts no text of the rulebook (MH-136). The court's file of 5/03 holds the rulebook's Croatian "
            "version only (pp. 219–221 and on); the Bosnian and Serbian versions are not in it. The Croatian version is "
            "taken, and the amending acts in their Croatian version where the court's file holds it (10/07, 6/22, 101/23); "
            "80/11 is printed in its file in the Bosnian version only (p. 118), and its text is taken so. The judicial "
            "portal also holds a typed copy of the Bosnian version of 5/03 (portalfo1.pravosudje.ba download 1990, made "
            "in 2006, not a gazette page); not used.",
            "The pages of 5/03, 10/07, 80/11 and 6/22 are set in a Latin YU font ('CC-TimesRoman'; scripts/corpus/"
            "yu_fonts.py: latin-yu), whose text layer reads 'Slu`bene', '~lanak', 'zemlji{nim': the glyphs in that font are "
            "decoded by yu_font.decode before the lines are built (property_bylaws.yu_latin_lines); the Croatian text "
            "writes 'lj' and 'nj' as two letters, and the pages print none of the YU font's code points for brackets or "
            "w, q, x of their own (checked). The Serbian versions of 10/07 and 6/22 are set in a YU Cyrillic font "
            "('Times-C') and are not read. The justified lines of 5/03 set word spaces as narrow as 0.15 em with no space "
            "glyph; a gap over 0.1 em is read as a space (a narrower one never occurs between words). 101/23 is set in "
            "Times New Roman with Unicode letters.",
            "Amended by: the Pravilnik o dopunama Pravilnika o postupanju u zemljišnoknjižnim stvarima, Službene novine "
            "Federacije BiH 10/07 (14. 2. 2007; signed in January 2007, the day not printed; čl. 41a and 41b inserted "
            "after čl. 41); the Pravilnik o izmjenama i dopunama … 80/11 (30. 11. 2011; signed 17. 11. 2011; čl. 21 st. 1 "
            "replaced); the Pravilnik o izmjenama i dopunama … 6/22 (28. 1. 2022; signed 6. 12. 2021; čl. 13 st. 1 and "
            "čl. 25 replaced, čl. 16 deleted, čl. 40a inserted after čl. 40); the Pravilnik o dopunama … 101/23 (29. 12. "
            "2023; signed 30. 11. 2023; čl. 21 st. 3 inserted, čl. 41c and 41d inserted after čl. 41b); all applied here. "
            "The act lists of Službene novine FBiH 2002–2026 (gazette_toc.py --gazette fbih, MH-136, read 2026-12-16; "
            "2 365 issues, of which 2012/072, 2018/090, 2019/059, 061, 2022/004 and 005 list no act and their PDFs were "
            "not conclusive) list the rulebook and these four amending acts under its title and no other. 6/22 and 101/23 "
            "print the same document number, 01-02-2-990/21.",
            "How the amendments are printed and kept: 6/22 replaces čl. 25 without its title, which is kept; 6/22 prints "
            "čl. 40a as '40a.' without 'Članak' and its title in brackets, '(Provođenje upisa kod elektronski vođene "
            "zemljišne knjige)', and 101/23 prints the titles of čl. 41c and 41d in brackets too: kept with the brackets. "
            "The unnumbered paragraph printed after čl. 40a st. 2 and after čl. 41c st. 8 is kept in that paragraph, on a "
            "line of its own. A deleted article is kept as '(brisano)' (čl. 16). 101/23 čl. 41c st. 5 is broken by the "
            "page's running header ('Petak, 29. 12. 2023. SLUŽBENE NOVINE FEDERACIJE BiH Broj 101 - Strana 141'), "
            "which is left out (the edit checks both parts of the paragraph against the page).",
            "Kept as published: the amending acts' wording (80/11 in Bosnian: 'nosioca prava', 'stav'; the Croatian base "
            "writes 'nositelja', 'stavak'); 6/22 čl. 13 st. 1 '(1)Ukoliko' and 'uslijediti će'; 101/23 čl. 41c st. 2 "
            "'putem.Zemljišnoknjižni' without a space; čl. 41 of 5/03 'katastarskom¸ uredu' with a stray cedilla; "
            "10/07 writes 'relevatnim' in čl. 41a st. 4. The division titles 'Prvi dio: Opće odredbe' … are the parts.",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-uspostavljanju-i-vodjenju-knjige-ulozenih-ugovora-o-prodaji-poslovnih-zgrada-poslovnih-"
                "prostorija-i-garaza",
        "title": "Правилник о успостављању и вођењу књиге уложених уговора о продаји пословних зграда, пословних "
                 "просторија и гаража",
        "gazette": "Službeni glasnik Republike Srpske 60/05, 29/18",
        "url": rugipp(POSLOVNE),
        "read": read_scanned,
        "yu_cyrillic": True,
        "text_pages": [1],
        "layout": {"line_paragraphs": True},
        "corrections": [(" Четвртак, 23. јун 2005. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Број 60 - Страна 17", "",
                         "the running header of gazette p. 17, which the text layer puts after the last line of čl. 7")],
        "transcription": "rs-pravilnik-o-uspostavljanju-i-vodjenju-knjige-ulozenih-ugovora-60-05-str-18.txt",
        "start": "На основу члана 112. Закона о административној служби у управи Републике Српске",
        "end": "Број: 01-052-110/05",
        "amendments": [
            {"act": "29/18", "file": "source.pdf", "url": rugipp(POSLOVNE),
             "start": "На основу члана 18. став 2. Закона о приватизацији пословних зграда, пословних просторија и гаража "
                      "(“Службени гласник Републике Српске”, бр. 98/04, 71/10",
             "end": "Број: 21.01/052-230/18"},
        ],
        "notes": [
            "Bylaw of the director of the Republic Administration for Geodetic and Property Affairs of RS under the Zakon o "
            "administrativnoj službi u upravi Republike Srpske čl. 112 (16/02, 62/02, 38/03) and the Zakon o privatizaciji "
            "poslovnih zgrada, poslovnih prostorija i garaža čl. 18 st. 2 (98/04; neither law is in corpus/). Službeni "
            "glasnik Republike Srpske 60/05 (23. 6. 2005), pp. 17–18; signed 26. 5. 2005 (acting director); in force on "
            "the eighth day after publication (čl. 13).",
            RS_SOURCE.replace("The PDF has a text layer", "PDF p. 1 (gazette p. 17) has a text layer") + " The PDF holds "
            "p. 17 (čl. 1–7, text layer in the YU Cyrillic font 'CirTimes', read with yu_font.cyrillic_paragraphs as for "
            "the land register rulebook, MH-419), p. 18 (čl. 8–13, the signature and Прилог 1–2) as a JPEG scan with no "
            "text layer, the forms Прилог 2–5 as scans (pp. 3–5) and the amending rulebook 29/18 with a text layer (p. 6). "
            "Only PDF p. 1 is read from the text layer (read_scanned, act \"text_pages\"); p. 18 was transcribed by hand from "
            "pdf.js renderings of the scan, each column zoomed, and proofread a second time against them "
            "(scripts/corpus/transcribed/" + "rs-pravilnik-o-uspostavljanju-i-vodjenju-knjige-ulozenih-ugovora-60-05-str-18.txt"
            ", one line per paragraph or title; MH-430). The transcribed part is not machine-checked: the scan has no text.",
            "Amended by the Правилник о измјени и допуни Правилника о успостављању и вођењу Књиге уложених уговора о "
            "продаји пословних зграда, пословних просторија и гаража, Službeni glasnik Republike Srpske 29/18 (4. 4. 2018, "
            "p. 19; signed 26. 3. 2018 with the consent of the Government; under the same law's čl. 18 st. 2 as amended "
            "(98/04, 71/10, 30/12, 67/13) and the Zakon o republičkoj upravi čl. 89 st. 2; in force on the eighth day "
            "after publication, its čl. 3): čl. 1 inserts čl. 1a (a garage includes a clearly bounded parking place in a "
            "building), čl. 2 replaces čl. 4 st. 2 tač. 4 and st. 3 and 4; applied here. 29/18 prints the new article "
            "'Члан 1а.' with a Cyrillic letter; the id is čl. 1a. The new tač. 4 is quoted without a closing full stop "
            "('… премјер и катастар непокретности Републике Српске”.'), kept so.",
            RS_TOC_2002.format("the rulebook (60/05), the amending rulebook 29/18 (Government consent 26/18) and no other "
                               "act under this title"),
            "Forms not ingested: Прилог број 1 (the book's cover) and 2 (the sheet of a deposited contract), printed under "
            "the signature on p. 18, and Прилог број 3–5 (the floor plan, the alphabetical list of buyers and the extract "
            "from the book; čl. 4 st. 3, čl. 5, čl. 10), PDF pp. 3–5.",
            "Kept as published: 'Књига уложених уговора' is written with a capital К in čl. 1–3, 9, 10 and 11 and with a "
            "small one in čl. 4 st. 1 and čl. 5 ('књигу уложених уговора', 'књига уложених уговора'); čl. 4 st. 3 and 4 "
            "(as replaced by 29/18) speak of 'подручна јединица' with a small letter, as defined in čl. 2 st. 2.",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "pravilnik-o-vodjenju-knjige-ulozenih-ugovora-o-otkupu-stambenih-zgrada-i-stanova",
        "title": "Правилник о вођењу књиге уложених уговора о откупу стамбених зграда и станова",
        "gazette": "Službeni glasnik Republike Srpske 45/01, 6/02",
        "url": rugipp(STAMBENE),
        "read": read_scanned,
        "yu_cyrillic": True,
        "layout": {"line_paragraphs": True},
        "transcription": "rs-pravilnik-o-vodjenju-knjige-ulozenih-ugovora-o-otkupu-stambenih-zgrada-i-stanova-45-01.txt",
        "start": "На основу члана 67. Закона о приватизацији државних станова („Службени",
        "end": "Број: 03-952-113/01",
        "amendments": [
            {"act": "6/02", "file": "source.pdf", "url": rugipp(STAMBENE),
             "start": "На основу члана 67. Закона о приватизацији државних станова (“Службени",
             "end": "Број: 01-952-3/02"},
        ],
        "notes": [
            "Bylaw of the director of the Republic Administration for Geodetic and Property Affairs of RS under the Zakon o "
            "privatizaciji državnih stanova čl. 67 (11/00, 18/01, 35/01; not in corpus/). Službeni glasnik Republike Srpske "
            "45/01 (18. 9. 2001), p. 942 (the forms on pp. 943–944); signed 7. 9. 2001; in force on the day of "
            "publication (čl. 11). The gazette number and date are those of the scan's running header ('Страна 942 - Број "
            "45 … Уторак, 18. септембар 2001.') and agree with the act list of issue 45/2001.",
            "Text: RUGIPP's PDF '" + STAMBENE + "' (" + RUGIPP_LIST + ", read 2026-12-16). PDF pp. 1–3 are the gazette "
            "pages 942–944 of 45/01 as a 300 dpi bilevel scan (35 image strips a page, no text layer); p. 4 is the "
            "amending rulebook 6/02 (gazette p. 5 of issue 6/02) with a text layer in the YU Cyrillic font 'CirTimes', read "
            "with yu_font.cyrillic_paragraphs; p. 5 is blank. The rulebook (the lower half of the left column of p. 942 "
            "and its right column) was transcribed by hand from pdf.js renderings, each column zoomed four times, and "
            "proofread a second time against them (scripts/corpus/transcribed/rs-pravilnik-o-vodjenju-knjige-ulozenih-"
            "ugovora-o-otkupu-stambenih-zgrada-i-stanova-45-01.txt, one line per paragraph, list item or title; MH-430); it "
            "is not machine-checked, the scan has no text. The upper part of the left column of p. 942 is the end of "
            "another act (the form of an inspector's identity card), not read.",
            "Amended by the Правилник о изменама и допунама Правилника о вођењу Књиге уложених уговора о откупу стамбених "
            "зграда и станова, Službeni glasnik Republike Srpske 6/02 (11. 2. 2002, p. 5; signed 6. 2. 2002; in force on the "
            "day of publication, its čl. 3): čl. 1 deletes čl. 4 st. 2 tač. 2 (proof that the building or flat is not "
            "entered in the land register), čl. 2 inserts čl. 10a (other owners may enter their buildings and flats, with "
            "that proof) and čl. 10b (the book may be kept by computer); applied here. The deleted point is removed and "
            "tač. 3 keeps its number, as 6/02 renumbers nothing; čl. 4 st. 5 still names 'ст. 1, 2. и 3.' (the "
            "paragraphs). 6/02 prints 'Члан 10а.' and 'Члан 10б.' with Cyrillic letters; the ids are čl. 10a and 10b.",
            RS_TOC_1996.format("the rulebook (45/01), the amending rulebook 6/02 and no other act under this title; 29/97 "
                               "lists an Упутство о вођењу књиге уложених уговора о откупу стамбених зграда и станова of the "
                               "same Administration, which this rulebook does not name or repeal (not read)"),
            "Forms not ingested: прилог бр. 1–5 (the book's cover, the sheet of a deposited contract, the floor plan, the "
            "alphabetical list of buyers and the extract; čl. 2 st. 3, čl. 3, čl. 4 st. 3, čl. 5, čl. 10), PDF pp. 2–3.",
            "Kept as published: the ekavian forms of 2001–2002 ('захтев', 'оверен', 'следећи', 'промена'); 'књига уложених "
            "уговора' with a small к in the base text and a capital К in čl. 10 and in 6/02; čl. 4 st. 4 refers to "
            "'претходног става' (st. 3, the floor plan); čl. 9 lets the book 'престаје важити' once the real property "
            "cadastre is established.",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": "odluka-o-visini-naknade-za-vodjenje-upisnika-testamenata",
        "title": "Одлука о висини накнаде за вођење Уписника тестамената",
        "gazette": "Službeni glasnik Republike Srpske 35/26",
        "url": NOTARRS + "2026/05/ODLUKA-UT-2026-22052026125730.pdf",
        "read": read_scanned,
        "layout": {"line_paragraphs": True},
        "transcription": "rs-odluka-o-visini-naknade-za-vodjenje-upisnika-testamenata-35-26.txt",
        "start": "На основу члана 23. став 1. тачка 12. и члана 50. став 1. тачка 26. Статута Нотарске коморе",
        "end": "Број: 1036/2026",
        "notes": [
            "Decision of the Managing Board (Управни одбор) of the Notary Chamber of RS under the Statute of the Notary "
            "Chamber (Službeni glasnik Republike Srpske 83/23) čl. 23 st. 1 tač. 12 and čl. 50 st. 1 tač. 26 and the "
            "Правилник о вођењу уписника о сачињеним, похрањеним, опозваним и проглашеним тестаментима (6/26) čl. 15 st. 2 "
            "('Накнаду, као и обвезнике плаћања накнаде из става 1. овог члана, утврђује се одлуком Коморе'), adopted at "
            "its session of 20. 4. 2026, signed 21. 4. 2026 (Број: 1036/2026). Službeni glasnik Republike Srpske 35/26 (27. "
            "4. 2026), p. 23; in force on the eighth day after publication (čl. 6). Its čl. 5 repeals the decision of the "
            "same title of 19. 7. 2023 (broj 1805/2023; 68/23 by the act lists).",
            "Why it is here: the Pravilnik 6/26 it implements is the Minister of Justice's, made under the Zakon o "
            "vanparničnom postupku (RS) čl. 207 st. 3 (36/09, 91/16, 16/23, 27/24) and the Zakon o republičkoj upravi čl. "
            "76 st. 2 (read on the gazette scan of 6/26 the Notary Chamber posts, notarrs.com 'PRAVILNIK-TESTAMENTI-"
            "29012026092928.pdf'), not under the notaries law as MH-419 had noted: the register of wills serves the "
            "inheritance procedure (čl. 1 tač. 3, čl. 3: a request 'у једном оставинском поступку'). It is taken as an "
            "inheritance bylaw. The Pravilnik 6/26 is in corpus/ (rs/" + TESTAMENTI + ", MH-434), and so is the Zakon o "
            "vanparničnom postupku (rs/zakon-o-vanparnicnom-postupku, MH-440).",
            "Text: the Notary Chamber's PDF (notarrs.com, WordPress uploads; the server answers only a browser "
            "User-Agent; read 2026-12-16): a one-page scan of gazette p. 23 of 35/26 (a CCITT fax image, no text layer). "
            "The decision fills the right column; the left column and the foot of the page hold other acts. It was "
            "transcribed by hand from pdf.js renderings, zoomed four times (the account number six times), and proofread a "
            "second time against them (scripts/corpus/transcribed/rs-odluka-o-visini-naknade-za-vodjenje-upisnika-"
            "testamenata-35-26.txt; MH-430); it is not machine-checked, the scan has no text.",
            "Amendments: the act lists of Službeni glasnik Republike Srpske 2002–2026 (MH-419's scan, --match TESTAMENAT, "
            "read 2026-12-16) list decisions of this title in 11/17, 68/23 and 35/26 and no act amending 35/26.",
            "Kept as published: čl. 1 lists five services and čl. 2 prices four of them (20,00 KM), čl. 3 the fifth, the "
            "answer to a request in a probate procedure (10,00 KM); čl. 2 names 'враћања једног тестамента' where čl. 1 "
            "tač. 2 says 'упис враћања'. 'Брчко Дистрикту БиХ' (čl. 4) with a capital Д.",
        ],
    },
    {
        "jurisdiction": "rs",
        "slug": TESTAMENTI,
        "title": "Правилник о вођењу Уписника о сачињеним, похрањеним, опозваним и проглашеним тестаментима",
        "gazette": "Službeni glasnik Republike Srpske 6/26",
        "url": NOTARRS + "2026/01/PRAVILNIK-TESTAMENTI-29012026092928.pdf",
        "read": read_scanned,
        "layout": {"line_paragraphs": True},
        "transcription": "rs-pravilnik-o-vodjenju-upisnika-testamenata-6-26.txt",
        "start": "На основу члана 207. став 3. Закона о ванпарничном поступку",
        "end": "Број: 08.040/020-2140/24",
        "notes": [
            "Bylaw of the Minister of Justice of RS under the Zakon o vanparničnom postupku (RS) čl. 207 st. 3 (36/09, "
            "91/16, 16/23, 27/24) and the Zakon o republičkoj upravi čl. 76 st. 2 (115/18, 111/21, 15/22, 56/22, 132/22, "
            "90/23; the Zakon o vanparničnom postupku is in corpus/, rs/zakon-o-vanparnicnom-postupku, MH-440; the Zakon o "
            "republičkoj upravi is not). Službeni glasnik Republike Srpske 6/26 (27. 1. 2026), pp. 6–7 (act no. "
            "106 of the issue); signed 5. 1. 2026 (Број: 08.040/020-2140/24, Minister Goran Selak); in force on the "
            "eighth day after publication (čl. 17). Its čl. 16 repeals the Правилник о вођењу Уписника о сачињеним, "
            "похрањеним и проглашеним нотарским тестаментима (61/15; not in corpus/). Its čl. 15 st. 2 leaves the fees "
            "and who pays them to a decision of the Notary Chamber: the Одлука о висини накнаде за вођење Уписника "
            "тестамената (35/26, rs/odluka-o-visini-naknade-za-vodjenje-upisnika-testamenata, MH-430).",
            "Text: the Notary Chamber of RS's PDF (notarrs.com, WordPress uploads; the server answers only a browser "
            "User-Agent; read 2026-12-17): a two-page scan of gazette pp. 6–7 of 6/26 with no text layer. The rulebook "
            "starts in the lower half of the left column of p. 6, after two decisions of the Government (the dismissal "
            "and the appointment of an acting director of the JZU Zavod za medicinu rada i sporta), not read, and ends "
            "with the signature in the right column of p. 7. It was transcribed by hand from pdf.js renderings, each "
            "column zoomed four times, and proofread a second time against them (scripts/corpus/transcribed/"
            "rs-pravilnik-o-vodjenju-upisnika-testamenata-6-26.txt, one line per paragraph, list item or title; MH-434); "
            "it is not machine-checked, the scan has no text. The gazette's own issue PDFs need a login "
            "(corpus/SOURCES.md, Službeni glasnik Republike Srpske); the Ministry of Justice's site was not searched "
            "for another copy.",
            "Amendments: the act lists of Službeni glasnik Republike Srpske 2026 (gazette_toc.py --gazette rs --from "
            "2026 --to 2026 --match TESTAMEN, read 2026-12-17, MH-434; issues 1–120, the last of 16. 12. 2026, every "
            "one listing acts) list this rulebook (6/26), the Notary Chamber's fee decision (35/26) and no act amending "
            "the rulebook.",
            "The title is printed in capitals; it is written here as čl. 1 and the act list of 6/26 write it, with "
            "'Уписника' capitalised (the fee decision 35/26 cites it with a small у). Kept as published: čl. 16 names "
            "the repealed rulebook 'Правилник о вођењу Уписника о сачињеним, похрањеним и проглашеним нотарским "
            "тестаментима' (without 'опозваним'); čl. 6 st. 1 tač. 3 and st. 3 tač. 2 write a hyphen between spaces "
            "('јединствени матични број - ЈМБ', 'похрањивање - чување тестамента').",
        ],
    },
]


def source(act: dict, offline: bool) -> bytes:
    """labour_bylaws.source; the portal's download URLs carry no file extension, so the file is always source.pdf."""
    path = lb.folder(act) / "raw" / "source.pdf"
    if offline:
        return path.read_bytes()
    raw = fetch(act["url"])
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


lb.source = source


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
            print("\n".join(lb.source_lines(act, args.offline)))
            continue
        KEEP[0] = act.get("keep")
        LAYOUT[0] = act.get("layout", {})
        lb.build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
