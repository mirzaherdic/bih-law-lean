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


def text_lines(act: dict, raw: bytes) -> list[str]:
    """labour_bylaws.text_lines; with act["syllable_spaces"], the 2012 gazette's syllable spaces are dropped."""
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
        lb.build(act, args.offline)
    return 0


if __name__ == "__main__":
    sys.exit(main())
