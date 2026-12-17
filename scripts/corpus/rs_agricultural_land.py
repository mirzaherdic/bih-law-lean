#!/usr/bin/env python3
"""Ingests the RS Zakon o poljoprivrednom zemljištu (MH-471, a gap found by MH-466: the candidate BIH-0229 needs the law's
notion of agricultural land).

  python3 scripts/corpus/rs_agricultural_land.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the other RS laws are,
by rs_education.build: the National Assembly's adopted Latin text of 93/06 (narodnaskupstinars.net, a legacy .doc in a
ZIP) is split, compared word by word and again with case and punctuation (strict) with the gazette page of 93/06 and put
in the gazette's wording (GAZETTE_93_06, GAZETTE_93_06_STRICT, the penal articles taken whole from the page), written in
Cyrillic (option "cyrillic", MH-413) and compared with the page read in Cyrillic, and the six amending laws and the
decision U-8/19 of the Constitutional Court of BiH are applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-poljoprivrednom-zemljistu.json (Cyrillic; every text it puts in is found letter for
letter on the Cyrillic gazette page of its law, and in the law's adopted text where there is one).

Gazette pages: the Republička uprava za geodetske i imovinsko-pravne poslove posted the gazette pages of 93/06, 86/07,
14/10, 5/12, 58/19, 119/21 and 106/22 as one PDF (RGURS), read from the Wayback Machine (rgurs.org does not answer; the
same agency's PDF of the Zakon o stvarnim pravima, MH-404). 93/06, 86/07 and 14/10 are set in the Cyrillic YU font
('CirTimes New Roman'), read as Cyrillic by yu_font.cyrillic_paragraphs ("decode": "yu_cyrillic"); 5/12 marks every
hyphenation point with a space ("syllable_spaces"); 58/19, 119/21 and 106/22 have a plain Unicode text layer.

  zakon-o-poljoprivrednom-zemljistu   Zakon o poljoprivrednom zemljištu 93/06, 86/07, 14/10, 5/12, 58/19,
                                      U-8/19 (Ustavni sud BiH, čl. 53), 119/21, 106/22.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's Latin text and the gazette page of 93/06.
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


NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o poljoprivrednom zemljištu adopted by the National Assembly of Republika Srpska on 31 August 2006 (Broj: "
    "01-1142/06) and published in Službeni glasnik Republike Srpske 93/06 (26 September 2006), in force on the eighth day "
    "after publication (čl. 83); on its entry into force the earlier Zakon o poljoprivrednom zemljištu (14/04, 22/04 i "
    "49/04) ceased to be valid (čl. 82). It is put in the gazette's wording (below) and has the amending laws and the "
    "decision of the Constitutional Court of BiH listed below applied by hand (MH-471), edit by edit as recorded in "
    "scripts/corpus/amendments/rs-zakon-o-poljoprivrednom-zemljistu.json and rebuilt by "
    "scripts/corpus/rs_agricultural_land.py.",
    "Sources. The words of 93/06 are the National Assembly's adopted Latin text (narodnaskupstinars.net, law page 'Zakon o "
    "poljoprivrednom zemljištu', gazette 93/06, dated 31.08.2006; a legacy .doc in 'Zakon_o_poljoprivrednom_zemljistu_2.zip'; "
    "the paragraph numbers '(1)' and item letters 'a)' are typed in the text), checked word by word against the gazette "
    "page and corrected to it. The gazette pages are one PDF of 35 pages ('Закон о пољопривредном земљишту са измјенама и "
    "допунама', text layer) posted by the Republička uprava za geodetske i imovinsko-pravne poslove of RS (rgurs.org, "
    "'uploads/laws/81_1. …'; read from the Wayback Machine, capture of 14 March 2023, as rgurs.org does not answer): "
    "Službeni glasnik Republike Srpske 93/06 pp. 9–21, 86/07 pp. 10–11, 14/10 pp. 20–23, 5/12 pp. 8–10, 58/19 pp. 15–21, "
    "119/21 p. 21 and 106/22 p. 2, all in the gazette's Cyrillic edition. The pages of 93/06, 86/07 and 14/10 are set in "
    "the Cyrillic YU font 'CirTimes New Roman', read as the Cyrillic they show (yu_font.cyrillic_paragraphs); the Roman "
    "numerals are set in a Latin font. The Ministry of Agriculture, Forestry and Water Management of RS posted the "
    "Assembly's Cyrillic adopted texts of 93/06, 86/07 and 14/10 (vladars.net, mps/Documents/, Wayback Machine), the same "
    "texts as the Assembly's; they were not needed once the gazette pages were found.",
    "Checked against the gazette page of 93/06, word by word and again keeping case and the marks . , ; : ( ) / "
    "(rs_education 'strict'; quotation marks, hyphens and dashes are not compared by it). The adopted text differs in 78 "
    "places, each corrected to the gazette's wording (GAZETTE_93_06 and GAZETTE_93_06_STRICT in rs_agricultural_land.py): "
    "verb agreement ('uređuju se' for 'uređuje se' in čl. 1, 7, 8; 'mogu da izrađuju' in čl. 31 and 40), the gazette's "
    "'hranljivim', 'korijenov', 'st.' and 'čl.' for 'stava' and 'člana' before two numbers, 'četiri' and 'osam' for '4' and "
    "'8', 'ništavnim', 'završeni' and 'završiće' for 'okončani' and 'okončaće' (čl. 79, 80), 'Sadržaj ugovora' for 'Sadržina "
    "ugovora' (title of čl. 61), typos of the adopted text ('pričivanja', 'katastarku', 'konsecijom', 'programa' for "
    "'programu'), 53 commas and semicolons, 'odluku' (čl. 71) and the citation 'Službeni glasnik SRBiH”, broj 24/85' (čl. "
    "79). The penal provisions čl. 74–76 are taken whole from the page (the note below). Both copies head čl. 22 'Člana 22.', "
    "read as 'Član 22.'. 'python3 scripts/corpus/rs_agricultural_land.py --compare' prints every word difference.",
    "Amendments and decisions, in the order applied (dates of publication from the act lists of Službeni glasnik Republike "
    "Srpske on online.slglasnik.org): Zakon o dopunama Zakona o poljoprivrednom zemljištu 86/07 (1 October 2007; adopted 11 "
    "September 2007, Broj: 01-1449/07; text printed on the Assembly's page, which links no file); Zakon o izmjenama i "
    "dopunama Zakona o poljoprivrednom zemljištu 14/10 (24 February 2010; adopted 26 January 2010, Broj: 01-111/10; .doc); "
    "Zakon o izmjenama i dopunama Zakona o poljoprivrednom zemljištu 5/12 (23 January 2012; adopted 15 December 2011, Broj: "
    "01-2019/11); Zakon o izmjenama i dopunama Zakona o poljoprivrednom zemljištu 58/19 (9 July 2019; adopted 27 June 2019, "
    "Broj: 02/1-021-649/19; the Assembly's Cyrillic .doc, its Latin ZIP holding an empty file); decision U-8/19 of the "
    "Constitutional Court of BiH (6 February 2020); Zakon o izmjeni Zakona o poljoprivrednom zemljištu 119/21 (29 December "
    "2021; adopted 15 December 2021, Broj: 02/1-021-1091/21; DOCX); Zakon o izmjenama i dopuni Zakona o poljoprivrednom "
    "zemljištu 106/22 (27 October 2022; adopted 14 September 2022, Broj: 02/1-021-977/22; DOCX). Each amending law is in "
    "force on the eighth day after publication (its last article); each cites the act with all the earlier laws ('93/06, "
    "86/07, 14/10, 5/12, 58/19 i 119/21' in 106/22).",
    "5/12 has no adopted text on the Assembly's site: its law page (gazette 5/12, dated 15.12.2011) attaches the 2006 law, in "
    "the Latin and the Cyrillic version alike. It is applied from its gazette page alone ('gazette_only'). The adopted texts "
    "of 86/07, 14/10, 58/19, 119/21 and 106/22 were compared word by word with their gazette pages, and 86/07, 119/21 and "
    "106/22 also keeping case and punctuation; where the page words them otherwise the edits follow the page: 86/07 "
    "'broj 93/06', 'tačka z), koja glasi', and the new čl. 36 st. 4 ending with a full stop; 14/10 'nove t. i) i j)', 'da li "
    "su' (čl. 73a t. đ), 'list ’B’' and eight commas in the new čl. 29 st. 3, čl. 73a, 73b and 81 st. 2; 58/19 'dodaju se' "
    "(twice), 'propisuje' (the adopted text 'propisue'), 'm²' (the adopted text 'm2', three times) and the full stop ending "
    "the new čl. 27 st. 3 t. b). 14/10 and 58/19 differ from their pages in about 30 and 40 further commas and full stops "
    "in the amending sentences and around the quoted texts (the gazette's house style), so they are not compared strictly; "
    "every text an edit puts in was found, punctuation included, on the Cyrillic gazette page of its law.",
    "How 86/07 and 14/10 were read. 86/07 čl. 2 adds čl. 36 st. 1 t. z) after t. ž), which keeps its full stop, and a new "
    "st. 4 printed '4) Pod novim proizvodnim objektima …' (not '(4)'), kept as printed (58/19 later replaced the article). "
    "14/10 čl. 6 replaces '(korisnik, odnosno investitor)' 'u članu 32. u stavu 1. i daljem tekstu Zakona': the words occur "
    "only in čl. 32 st. 1 (čl. 76 t. g and d read '(korisnika, odnosno investitora)', another case, not changed). 14/10 čl. "
    "7 deletes the comma after 'lista' in čl. 34 st. 4 t. b) and adds words, and deletes the full stop ending čl. 34 st. 6 "
    "and adds words: applied as written (no comma or full stop put back). 14/10 čl. 9 inserts the condition into čl. 36 st. "
    "1 after 'zemljišta' (its first occurrence, in the lead-in) and deletes the full stop ending st. 2 (applied as written). "
    "14/10 čl. 11 adds a numbered st. 2 to čl. 62, whose first paragraph has no number. 14/10 čl. 14 adds words to čl. 75 "
    "t. đ) and deletes 'stav 1.' in its brackets, '(član 27.)'. 14/10 čl. 16 replaces 'investitori' in čl. 81, which opens "
    "the article ('Investitori koji …'): 'Vlasnici, odnosno korisnici koji …'.",
    "How 5/12 was read. čl. 2–5 replace čl. 27, 28, 30 and 31 whole (čl. 31 now has two paragraphs). čl. 6 deletes čl. 32 "
    "st. 4 and renumbers st. 5 as 4; čl. 7 deletes the number '(1)' of čl. 33 st. 1 and its st. 2, leaving one unnumbered "
    "paragraph (58/19 čl. 16 numbers it again). čl. 10 deletes the condition 14/10 had put in čl. 36 st. 1 and replaces t. "
    "a), z) and i) (t. i) now ends 'i', t. j) of 14/10 follows). čl. 16 changes čl. 73a t. d) and đ), and čl. 18–20 the "
    "items of čl. 74–76 named in them, each change applied where the amending article says. čl. 17 replaces čl. 73b t. g), "
    "whose words 'nadležne organe' the page types with a Latin 'e' in each, written in Cyrillic. čl. 21 replaces 'Ministarstvo' by "
    "'Ministar' in čl. 78, replaces the 'i' ending t. d) by a comma and adds 'i' after t. đ), whose full stop it drops, and "
    "a t. e). čl. 22 inserts čl. 80a, with no title.",
    "How 58/19 was read. čl. 1 replaces the eighth alinea of čl. 2 (the definition of 'plodnost zemljišta'), inserts a ninth "
    "('degradacija'; the page types its 'je' in Latin letters, written in Cyrillic, so the lookup reads the words after it) "
    "and adds to the definition of 'opasne i štetne materije u zemljištu' (now the eleventh) after 'zemljište' a comma and "
    "'vodu, zdravlje biljaka, životinja i ljudi'. **čl. 2 deletes the words 'ribnjaci, trstici i močvare' from čl. 3 st. 1**; "
    "the comma before them goes with them, so the list reads 'livade, pašnjaci, kao i drugo zemljište …'. čl. 4, 5, 7, 9, "
    "11, 12, 15, 17, 19, 21 and 24–28 replace čl. 10, 11, 16, 18, 27, 29, 32, 34, 36, 54, 73a, 73b, 74, 75 and 76 whole; "
    "čl. 8 inserts čl. 16a with its title (in chapter II, after čl. 16). čl. 10 deletes čl. 20 st. 2 and renumbers st. "
    "3–6 as 2–5; st. 5 still cites 'stava 3.' (now st. 2), kept as published. čl. 20 renames chapter VI 'VI - RASPOLAGANJE "
    "POLJOPRIVREDNIM ZEMLJIŠTEM' (the words 'U SVOJINI REPUBLIKE' removed from the title of all 20 articles of the "
    "chapter) and replaces čl. 53. čl. 29 deletes čl. 78 t. a) and reletters b)–e) as a)–đ); čl. 30 inserts čl. 78a, with "
    "no title. The new čl. 36 st. 1 t. a) and i) write 'm²' with a Latin 'm', as the page prints it.",
    "Constitutional Court of BiH, decision U-8/19 of 6 February 2020 (read on ustavnisud.ba, "
    "uploads/odluke/_bs/U-8-19-1212620.pdf), on a request of seven delegates of the Council of Peoples of RS: čl. 53 (in "
    "the wording of 58/19 čl. 20: agricultural land recorded as state, social or general-people's property 'po sili zakona, "
    "postaje svojina i posjed Republike') 'nije u saglasnosti sa članom I/1, članom III/3.b) i članom IV/4.e) Ustava Bosne i "
    "Hercegovine', and is annulled; it ceases to be valid on the day after the decision's publication in Službeni glasnik "
    "BiH. The issue of Službeni glasnik BiH was not identified (the free act lists of 2020, read with gazette_toc.py, name "
    "no decision of the Constitutional Court; the decision PDF does not cite it), and the decision does not appear in the "
    "act lists of Službeni glasnik Republike Srpske of 2020. čl. 53 is kept with its title and no paragraphs, and meta.json "
    "'repealed' records the decision's operative sentences. 119/21 and 106/22, adopted after the decision, cite the act as "
    "'93/06, 86/07, 14/10, 5/12 i 58/19' without it and do not touch čl. 53.",
    "How 119/21 and 106/22 were read. 119/21 replaces čl. 36 st. 1 t. b), deletes st. 5 t. b) and reletters t. v) and g) as "
    "b) and v). 106/22 čl. 1 replaces in čl. 29 st. 3 the words '1980. godine' by 'nakon roka do kojeg se objekti smatraju "
    "legalno izgrađenim …'; st. 3 read '… poljoprivrednog zemljišta nakon 1980. godine.', so the paragraph now reads "
    "'… zemljišta nakon nakon roka do kojeg …', the word 'nakon' twice, kept as the amendment writes it. 106/22 čl. 2 "
    "replaces čl. 36 st. 1 t. k), printed with no full stop at the end of the list, and changes st. 5 t. v) (t. g) before "
    "119/21). 106/22 čl. 3 inserts čl. 70 st. 2 (printed with no full stop), renumbers st. 2–5 as 3–6 and deletes 'iz stava "
    "2. ovog člana' in the new st. 4; 106/22 čl. 4 sets the concession period of čl. 71 st. 1 to 50 years.",
    "No other amendment: the act lists of Službeni glasnik Republike Srpske 2006–2026 (gazette_toc.py --gazette rs --from "
    "2006 --to 2026 --match 'POLJOPRIVREDNOM ZEMLJI' --match 'POLJOPRIVREDNO ZEMLJI', read 2026-12-17, MH-471) list the law "
    "(93/06) and the six amending laws above and no other act amending it (the other hits are Government decisions on "
    "concessions and transfers, two rulebooks of the Ministry and the Assembly's conclusion of 12/19 on the draft of 58/19). "
    "Issues whose page lists no act and whose PDF was not conclusive are not covered: 2006/048, 055, 080, 089, 096, 114; "
    "2007/021, 025, 033; 2008/050, 058, 082, 109, 119; 2010/045, 048, 051, 130; 2012/050, 080, 108; 2014/039, 105; 2016/075, "
    "099; 2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104. The National Assembly's list (combine 'poljoprivrednom "
    "zemlji') shows the same laws and the Zakon o izmjenama i dopunama (49/04) of the earlier law 14/04. Decisions of the "
    "Constitutional Court of RS are listed by number only, so this search does not find them; none was found in the "
    "citations of the amending laws. U-8/19 was found by a web search.",
    "Kept as published: language ijekavian, with text inserted by the amending laws in their wording; 'Oslobađanje od "
    "plaćanje naknade …' (title of čl. 36); 'opšteg intresa' was in the 2006 čl. 27 st. 2, which 5/12 replaced. Article "
    "titles printed above 'Član N.' are 'heading'; the numbered titles of chapter VI ('1. Zakup …', '2. Promet …', '3. "
    "Koncesija …') are 'section'. Articles with no title: čl. 75, 76, 78a, 80, 80a, 81.",
    "Script: the act is recorded in Cyrillic, the script of all its gazette pages, with rs_education's option 'cyrillic' "
    "(MH-413): the Latin text, put in the gazette's wording, is written in Cyrillic (nj, lj, dž as њ, љ, џ; the Roman "
    "numerals of the cadastral classes, set in a Latin font, stay Latin: option 'latin_words'), must give the Latin text "
    "back letter for letter, and must be the gazette page of 93/06 read in Cyrillic word for word, untransliterated, "
    "keeping case, the marks . , ; : ( ) / and the quotation marks; every division, section and article title is printed "
    "on the page as recorded. The edit list is Cyrillic and is applied in Latin letters to the Latin text too; the two "
    "results agree letter for letter.",
]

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
        "notes": NOTES,
        "published": {"issue": "93/06", "date": "2006-09-26",
                      "source": "act list of Službeni glasnik Republike Srpske 93/2006 on online.slglasnik.org (gazette_toc.py, "
                                "MH-471); the page's running header 'Уторак, 26. септембар 2006.'"},
        "recipe": "rs_agricultural_land.py",
        "other_urls": [LIST + "zakon-o-poljoprivrednom-zemljistu",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-poljoprivrednom-zemljistu-0",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-poljoprivrednom-zemljistu-1",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-poljoprivrednom-zemljistu-2",
                       LIST + "zakon-o-izmjeni-zakona-o-poljoprivrednom-zemljistu",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-poljoprivrednom-zemljistu-3",
                       "https://www.ustavnisud.ba/uploads/odluke/_bs/U-8-19-1212620.pdf"],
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
