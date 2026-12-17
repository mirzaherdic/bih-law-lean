#!/usr/bin/env python3
"""Ingests the RS Zakon o poljoprivrednom zemljištu (MH-471, a gap found by MH-466 for the candidate BIH-0229).

  python3 scripts/corpus/rs_agricultural_land.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the other RS laws are,
by rs_education.build: the National Assembly's adopted Latin text of 93/06 (narodnaskupstinars.net, a legacy .doc in a
ZIP) is split, compared word by word with the gazette page of 93/06 and put in the gazette's wording, and the amending
laws and the decision of the Constitutional Court of BiH are applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-poljoprivrednom-zemljistu.json.
"""
import argparse
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402
from rs_zoup import latin  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
RGURS = ("https://web.archive.org/web/20230314105545id_/https://www.rgurs.org/uploads/laws/81_1.%20%D0%97%D0%B0%D0%BA%D0%BE"
         "%D0%BD%20%D0%BE%20%D0%BF%D0%BE%D1%99%D0%BE%D0%BF%D1%80%D0%B8%D0%B2%D1%80%D0%B5%D0%B4%D0%BD%D0%BE%D0%BC%20%D0%B7%D0"
         "%B5%D0%BC%D1%99%D0%B8%D1%88%D1%82%D1%83%20%D1%81%D0%B0%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20"
         "%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0.pdf")
RGURS_FILE = "RGURS_zakon_o_poljoprivrednom_zemljistu_sa_izmjenama.pdf"

# The running headers of the 93/06 pages, which the text layer puts inside paragraphs (removed with the space before them)
HEADERS_93_06 = ([f" Страна {n} - Број 93 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Уторак, 26. септембар 2006." for n in (10, 12, 14, 16, 18, 20)]
                 + [f" Уторак, 26. септембар 2006. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Број 93 - Страна {n}"
                    for n in (11, 13, 15, 17, 19)])

# Where the adopted text of 93/06 is worded otherwise than the gazette page: (article, adopted words, gazette words), each
# found in that article (or in the title named) exactly once. The gazette's words are copied from the page (transliterated).
GAZETTE_93_06 = [
    ("čl. 1", "zakonom uređuje se", "zakonom uređuju se"),
    ("čl. 2", "“melioracije” su", "“melioracija” su"),
    ("čl. 2", "vodom, hranjivim materijama", "vodom, hranljivim materijama"),
    ("čl. 2", "za korjenov sistem", "za korijenov sistem"),
    ("čl. 7", "Republike uređuje se", "Republike uređuju se"),
    ("čl. 8", "opštine uređuje se", "opštine uređuju se"),
    ("čl. 10", "prema programa za", "prema programu za"),
    ("čl. 11", "Izuzetno iz odredbe", "Izuzetno od odredbe"),
    ("čl. 12", "iz stava 3. i 4.", "iz st. 3. i 4."),
    ("čl. 15", "iz stava 1. i 3.", "iz st. 1. i 3."),
    ("čl. 23", "iz člana 21. i 22,", "iz čl. 21. i 22,"),
    ("čl. 23", "najmanje 4 odsto", "najmanje četiri odsto"),
    ("čl. 25", "kojima se pričivanja poljska", "kojima se pričinjava poljska"),
    ("čl. 28", "smislu stava 1. i 2.", "smislu st. 1. i 2."),
    ("čl. 31", "može da izrađuje", "mogu da izrađuju"),
    ("čl. 34", "katastarku kulturu", "katastarsku kulturu"),
    ("čl. 40", "može da izrađuje", "mogu da izrađuju"),
    ("čl. 53", "smatra se ništavim", "smatra se ništavnim"),
    ("čl. 55", "ili konsecijom pravnim", "ili koncesijom pravnim"),
    ("čl. 58", "od 8 do 12", "od osam do 12"),
    ("čl. 61", "Sadržina ugovora", "Sadržaj ugovora", "heading"),
    ("čl. 79", "biće okončani prema", "biće završeni prema"),
    ("čl. 80", "zakona, okončaće se", "zakona, završiće se"),
]
# The same for the strict comparison (case and the marks . , ; : ( ) /): the gazette's commas and semicolons, 'odluku'
# (čl. 71) and the citation of the Službeni glasnik SRBiH in čl. 79 (with its quotation mark, which the Cyrillic check reads)
GAZETTE_93_06_STRICT = [
    ("čl. 1", "svrhe osim", "svrhe, osim"),
    ("čl. 2", "melioracije da", "melioracije, da"),
    ("čl. 3", "Srpske, (", "Srpske ("),
    ("čl. 3", ") opština", "), opština"),
    ("čl. 5", "zemljište, do", "zemljište do"),
    ("čl. 9", "opštine, u", "opštine u"),
    ("čl. 10", "osnove koji", "osnove, koji"),
    ("čl. 11", "struke, i", "struke i"),
    ("čl. 12", "obavlja komisija koju obrazuje", "obavlja komisija, koju obrazuje"),
    ("čl. 12", "vrši komisija koju obrazuje", "vrši komisija, koju obrazuje"),
    ("čl. 14", "opštine uz", "opštine, uz"),
    ("čl. 21", "usjevom;\nb", "usjevom,\nb"),
    ("čl. 21", "parcela\nz", "parcela,\nz"),
    ("čl. 29", "saglasnosti na", "saglasnosti, na"),
    ("čl. 29", "zemljišta, kao", "zemljišta kao"),
    ("čl. 30", "rekultivacije, nakon", "rekultivacije nakon"),
    ("čl. 30", "VII, i", "VII i"),
    ("čl. 31", "saglasnost, organ", "saglasnost organ"),
    ("čl. 31", "zemljišta, utvrđuje", "zemljišta utvrđuje"),
    ("čl. 31", "namjene, korisnik", "namjene korisnik"),
    ("čl. 35", "opštine, na", "opštine na"),
    ("čl. 36", "VIII, i", "VIII i"),
    ("čl. 38", "organizacija, koje", "organizacija koje"),
    ("čl. 38", "oštećenog donosi", "oštećenog, donosi"),
    ("čl. 41", "zemljišta, te", "zemljišta te"),
    ("čl. 43", "parcela osim", "parcela, osim"),
    ("čl. 43", "komasacije, fizička", "komasacije fizička"),
    ("čl. 46", "korišćenje, davanjem", "korišćenje davanjem"),
    ("čl. 47", "može na", "može, na"),
    ("čl. 48", ") koji", "), koji"),
    ("čl. 53", "Republike, obavezno", "Republike obavezno"),
    ("čl. 53", "člana, smatra", "člana smatra"),
    ("čl. 57", "zakupu, nalazili", "zakupu nalazili"),
    ("čl. 58", "zemljišta daje", "zemljišta, daje"),
    ("čl. 58", "korišćenja, od", "korišćenja od"),
    ("čl. 60", "Republike, zakupoprimca", "Republike zakupoprimca"),
    ("čl. 61", "zasada, te", "zasada te"),
    ("čl. 61", "zasada,\nđ", "zasada;\nđ"),
    ("čl. 61", "zakupoprimca,\ne", "zakupoprimca;\ne"),
    ("čl. 64", "područja, te", "područja te"),
    ("čl. 66", "zakupodavcem da", "zakupodavcem, da"),
    ("čl. 67", "zakona, primjenjuju", "zakona primjenjuju"),
    ("čl. 68", "Republiku i", "Republiku, i"),
    ("čl. 68", "Republike, i", "Republike i"),
    ("čl. 69", "prihoda i", "prihoda, i"),
    ("čl. 70", "člana na", "člana, na"),
    ("čl. 70", "zemljišta zaključuje", "zemljišta, zaključuje"),
    ("čl. 71", "koncesije, vrši", "koncesije vrši"),
    ("čl. 71", "donosi Odluku o", "donosi odluku o"),
    ("čl. 73", "njega, obavlja", "njega obavlja"),
    ("čl. 77", "zakona, Ministarstvo", "zakona Ministarstvo"),
    ("čl. 77", "zakona, Program", "zakona Program"),
    ("čl. 79", "početi a", "početi, a"),
    ("čl. 79", "zakona, biće", "zakona biće"),
    ("čl. 79", "glasnik SR BiH ”, broj: 24/85", "glasnik SRBiH”, broj 24/85"),
]

# Articles taken whole from the gazette page: the penal provisions, whose citations the adopted text writes '(čl. 5)',
# '( čl. 25. stav 2)', '(čl.56)' where the gazette prints '(član 5.)', '(član 25. stav 2.)', '(član 56.)' (and two typos,
# 'prjekršaj', 'planiranij'); 14/10 and 58/19 replace them in turn
WHOLE_93_06 = ("čl. 74", "čl. 75", "čl. 76")


# Roman numerals the Cyrillic edition sets in a Latin font (the cadastral classes, 'I, II, III, IV i V katastarske klase')
LATIN_WORDS = ("I", "II", "III", "IV", "V", "VI", "VII", "VIII")


def gazette_articles(text: str) -> dict[str, list[str]]:
    """The gazette page's articles: paragraphs opening '(N)' or standing alone, list items 'а)' joined to the paragraph
    above with a newline (the form of articles.jsonl), in Latin letters."""
    out, current = {}, None
    for line in text.split("\n"):
        m = re.match(r"^Члан (\d+[а-я]?)\.$", line)
        if m:
            current = out.setdefault(f"čl. {m.group(1)}", [])
            continue
        if current is None:
            continue
        if re.match(r"^[а-џ]{1,2}\) ", line) and current:
            current[-1] += "\n" + latin(line)
        else:
            current.append(latin(line))
    return out


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Division titles written 'II PLANIRANjE' (the .doc types 'I - …' and 'II – …'; the gazette prints 'II - ПЛАНИРАЊЕ',
    which the Cyrillic text writes back, rs_education.cyrillic_part); the title of section 3 of chapter VI, which the .doc
    wraps so that the splitter reads its last words as part of čl. 71's title. Then takes the articles of WHOLE_93_06 from the gazette page (read in Latin), keeping their numbers of paragraphs and
    items; run before the comparison with the page."""
    parts = 0
    for a in articles:
        if a.get("part"):
            new = re.sub(r"^([IVX]+) [-–] ", r"\1 ", a["part"])
            parts += new != a["part"]
            a["part"] = new
    if parts != 83:
        raise SystemExit(f"{act['slug']}: {parts} division titles changed, not 83")
    for a in articles:
        if a["article"] in ("čl. 71", "čl. 72"):
            if a.get("section") != "3. Koncesija za korišćenje poljoprivrednog zemljišta":
                raise SystemExit(f"{act['slug']}: {a['article']} section {a.get('section')!r}")
            a["section"] = "3. Koncesija za korišćenje poljoprivrednog zemljišta u svojini Republike"
            if a["article"] == "čl. 71":
                if a.get("heading") != "u svojini Republike Osnovne odredbe":
                    raise SystemExit(f"{act['slug']}: čl. 71 heading {a.get('heading')!r}")
                a["heading"] = "Osnovne odredbe"
    page = gazette_articles(rs_education.gazette_text(act, "93/06", True))
    for ident in WHOLE_93_06:
        a = next(a for a in articles if a["article"] == ident)
        new = page[ident][:len(a["paragraphs"])]   # the division and article titles printed after the last article
        shape = [p.count("\n") for p in a["paragraphs"]]
        if [p.count("\n") for p in new] != shape:
            raise SystemExit(f"{act['slug']}: {ident} on the gazette page has another shape: {new}")
        a["paragraphs"] = new
    return ["Division titles are recorded as the gazette prints them, 'I - OSNOVNE ODREDBE' … 'IX - PRELAZNE I ZAVRŠNE "
            "ODREDBE' (the adopted text types the dash as '-' or '–'). The title of section 3 of chapter VI, '3. Koncesija za "
            "korišćenje poljoprivrednog zemljišta u svojini Republike', which the .doc breaks over two lines, is joined; čl. 71 "
            "keeps its own title 'Osnovne odredbe' (rs_agricultural_land.py, fix).",
            "Articles taken whole from the gazette page of 93/06 (rs_agricultural_land.py, fix): the penal provisions "
            "čl. 74, 75 and 76, whose citations the adopted text writes '(čl. 5)', '( čl. 25. stav 2)', '(čl.56)' where the "
            "gazette prints '(član 5.)', '(član 25. stav 2.)', '(član 56.)', and which have two typos of the adopted text "
            "('prjekršaj', 'planiranij'); same paragraphs and items. 14/10 changes and 58/19 replaces them."]


ACTS = [
    {
        "slug": "zakon-o-poljoprivrednom-zemljistu",
        "title": "Закон о пољопривредном земљишту",
        "strict": True,
        "cyrillic": True,
        "latin_words": LATIN_WORDS,   # the gazette prints it in Cyrillic, the adopted text is Latin (rs_education option, MH-413)
        "gazette": "Službeni glasnik Republike Srpske 93/06, 86/07, 14/10, 5/12, 58/19, Službeni glasnik BiH (U-8/19), "
                   "119/21, 106/22",
        "base": {"act": "93/06", "url": ASSEMBLY + "Zakon_o_poljoprivrednom_zemljistu_2.zip",
                 "file": "Zakon_o_poljoprivrednom_zemljistu_2.zip"},
        "title_above": True,
        # čl. 22 is headed 'Člana 22.' in the adopted text and on the gazette page: read as 'Član 22.'
        "line_fixes": [("Člana 22.", "Član 22.")],
        "gazette_pages": {
            "93/06": {"url": RGURS, "file": RGURS_FILE, "decode": "yu_cyrillic",
                      "start": "ЗАКОН\nО ПОЉОПРИВРЕДНОМ ЗЕМЉИШТУ", "end": "Број: 01-1142/06",
                      "misprints": [("Члана 22.", "Члан 22.")], "remove": HEADERS_93_06},
            "86/07": {"url": RGURS, "file": RGURS_FILE, "decode": "yu_cyrillic",
                      "start": "Члан 1.\nУ Закону о пољопривредном земљишту", "end": "Број: 01-1449/07",
                      "remove": ["Страна 10 - Број 86 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Понедјељак, 1. октобар 2007.\n"]},
            "14/10": {"url": RGURS, "file": RGURS_FILE, "decode": "yu_cyrillic",
                      "start": "Члан 1.\nУ Закону о пољопривредном земљишту (“Службени гласник Републике Српске”, бр. 93/06 и",
                      "end": "Број: 01-111/10", "superscripts": True,
                      "remove": [" 24.02.2010. SLU@BENI GLASNIK REPUBLIKE SRPSKE - Broj 14 21",
                                 " 22 SLU@BENI GLASNIK REPUBLIKE SRPSKE - Broj 14 \ue00024.02.2010.\ue001",
                                 " 24.02.2010. SLU@BENI GLASNIK REPUBLIKE SRPSKE - Broj 14 23"]},
            # the text layer of 5/12 marks every hyphenation point with a space ('За ко на'), dropped (syllable_spaces)
            "5/12": {"url": RGURS, "file": RGURS_FILE, "syllable_spaces": True,
                     "start": "Члан 1.\nУ Закону о пољопривредном земљишту (“Службени гласник Републике Српске”, бр. 93/06, 86/07 и",
                     "end": "Број: 01-2019/11",
                     "remove": ["23.01.2012. SLU@BENI GLASNIK REPUBLIKE SRPSKE - Broj 5 9\n",
                                "10 SLU@BENI GLASNIK REPUBLIKE SRPSKE - Broj 5 23.01.2012.\n"]},
            "58/19": {"url": RGURS, "file": RGURS_FILE,
                      "start": "Члан 1.\nУ Закону о пољопривредном земљишту (“Службени гласник Републике Српске”, бр. 93/06, 86/07, 14/10 и",
                      "end": "Број: 02/1-021-649/19",
                      "remove": [" 16 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 58 9.7.2019.",
                                 " 9.7.2019. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 58 17",
                                 " 18 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 58 9.7.2019.",
                                 "9.7.2019. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 58 19\n",
                                 " 20 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 58 9.7.2019.",
                                 " 9.7.2019. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 58 21"]},
            "119/21": {"url": RGURS, "file": RGURS_FILE,
                       "start": "Члан 1.\nУ Закону о пољопривредном земљишту (“Службени гласник Републике Српске”, бр. 93/06, 86/07, 14/10, 5/12 и 58/19)",
                       "end": "Број: 02/1-021-1091/21"},
            "106/22": {"url": RGURS, "file": RGURS_FILE,
                       "start": "Члан 1.\nУ Закону о пољопривредном земљишту (“Службени гласник Републике Српске”, бр. 93/06, 86/07, 14/10, 5/12, 58/19 и 119/21)",
                       "end": "Број: 02/1-021-977/22"},
        },
        "amendments": [
            # the Assembly's page of 86/07 links no file but prints the law's text on the page
            {"act": "86/07", "url": LIST + "zakon-o-dopunama-zakona-o-poljoprivrednom-zemljistu", "file": "86-07.html",
             "start": "Član 1.\nU Zakonu o poljoprivrednom zemljištu", "end": "Broj: 01-1449/07", "compare": True, "strict": True,
             # where the gazette page words it otherwise: the edits follow the gazette (the new st. 4 of čl. 36 ends with a
             # full stop on the page)
             "gazette_wording": [("broj: 93/06", "broj 93/06"), ("objekata“, dodaju", "objekata“ dodaju"),
                                 ("tačka z) koja glasi", "tačka z), koja glasi"),
                                 ("vlastite proizvodnje“.", "vlastite proizvodnje.“.")]},
            {"act": "14/10", "url": ASSEMBLY + "izmjene_i_dopune_Zakona_o_poljoprivrednom_zemljistu_0.zip",
             "file": "izmjene_i_dopune_Zakona_o_poljoprivrednom_zemljistu_0.zip",
             "start": "Član 1.\nU Zakonu o poljoprivrednom zemljištu", "end": "Broj: 01-111/10", "compare": True,
             # not 'strict': the adopted text differs from the page in about 30 commas and full stops; the edits are taken
             # from the page, and every text they insert is found there letter for letter (the Cyrillic lookup)
             "gazette_wording": [("dodaju se nove tačke i) i j)", "dodaju se nove t. i) i j)"),
                                 ("đ) kontrolu da li je za bilo koji", "đ) kontrolu da li su za bilo koji"),
                                 # commas and a quotation mark in the inserted texts (čl. 3, 12, 16)
                                 ("prijavni list ‘B’", "prijavni list ’B’"),
                                 ("zemljišta koje donose", "zemljišta, koje donose"),
                                 ("pesticida, posjeduje", "pesticida posjeduje"),
                                 ("zakupu odnosno koncesiji, i", "zakupu, odnosno koncesiji i"),
                                 ("zemljišta, na koje se", "zemljišta na koje se"),
                                 ("katastarske odnosno bonitetne", "katastarske, odnosno bonitetne"),
                                 ("zemljištu, bez ovlašćenja", "zemljištu bez ovlašćenja"),
                                 ("postupka, zbog", "postupka zbog"),
                                 ("evidenciji a nije", "evidenciji, a nije")]},
            # no adopted text: the Assembly's page of 5/12 attaches the 2006 law (Latin and Cyrillic pages alike)
            {"act": "5/12", "gazette_only": True},
            # the Latin ZIP of 58/19 holds an empty file: the Cyrillic adopted text
            {"act": "58/19", "url": ASSEMBLY + "Zakona%20izmj%20dop%20Zak%20poljoprivrednom%20zemljistu_ci.zip",
             "file": "Zakona_izmj_dop_Zak_poljoprivrednom_zemljistu_ci.zip",
             "start": "Члан 1.\nУ Закону о пољопривредном земљишту", "end": "Број:02/1-021- /19", "compare": True,
             # not 'strict': the page adds the gazette's house style (a full stop after the quotation mark that closes a
             # quoted text, a comma before 'koji glasi') in about 40 places; the edits are taken from the page
             # where the gazette page words it otherwise: the edits follow the gazette
             "gazette_wording": [("„земљиште“ додаје се запета", "„земљиште“ додају се запета"),
                                 ("додаје се назив члана и нови члан 16а.", "додају се назив члана и нови члан 16а."),
                                 ("којим се прописуе поступак", "којим се прописује поступак"),
                                 # the end of the new čl. 27 st. 3 t. b)
                                 ("увиду, у складу са прописом о уређењу простора и грађењу,",
                                  "увиду, у складу са прописом о уређењу простора и грађењу.")],
             "gazette_wording_all": [("500 m2", "500 m²", 3)]},
            {"act": "119/21", "url": ASSEMBLY + "lat%20Zakon%20o%20izmj%20Zakona%20o%20poljoprivrednom%20zemljistu_la.zip",
             "file": "lat_Zakon_o_izmj_Zakona_o_poljoprivrednom_zemljistu_la.zip",
             "start": "Član 1.\nU Zakonu o poljoprivrednom zemljištu", "end": "Broj: 02/1-021-1091 /21", "compare": True,
             "strict": True},
            {"act": "106/22", "url": ASSEMBLY + "lat%20Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20poljoprivrednom%20zemljistu_la.zip",
             "file": "lat_Zakon_o_izmj_i_dop_Zakona_o_poljoprivrednom_zemljistu_la.zip",
             "start": "Član 1.\nU Zakonu o poljoprivrednom zemljištu", "end": "Broj: 02/1-021-977/22", "compare": True,
             "strict": True},
        ],
        "fix": fix,
        # the article a decision of the Constitutional Court of BiH annulled: its operative sentences, verbatim from the
        # decision on ustavnisud.ba, recorded in meta.json 'repealed'
        "annulled": [
            {"article": "čl. 53", "by": "Službeni glasnik BiH (Ustavni sud BiH U-8/19)",
             "footnote": "U skladu sa članom 61. stav (2) Ustava Bosne i Hercegovine ukida se član 53. Zakona o "
                         "poljoprivrednom zemljištu Republike Srpske („Službeni glasnik Republike Srpske“ br. 93/06, 86/07, "
                         "14/10, 5/12 i 58/19). Ukinuti član 53. Zakona o poljoprivrednom zemljištu Republike Srpske "
                         "(„Službeni glasnik Republike Srpske“ br. 93/06, 86/07, 14/10, 5/12 i 58/19), u skladu sa članom 61. "
                         "stav (3) Pravila Ustavnog suda, prestaje važiti narednog dana od dana objavljivanja odluke Ustavnog "
                         "suda u „Službenom glasniku Bosne i Hercegovine”."},
        ],
        "corrections": [dict({"op": "replace", "article": a, "old": old, "new": new}, **({"field": f[0]} if f else {}))
                        for a, old, new, *f in GAZETTE_93_06 + GAZETTE_93_06_STRICT],
        "notes": [],
        "recipe": "rs_agricultural_land.py",
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page of 93/06")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
