#!/usr/bin/env python3
"""Text checks of the mechanical-error linter (MH-259), run by run.py in the same pass as the reference checks.

- impossible_date: a date that does not exist ("30. februara", "31. aprila", "31. априла", "31.04.2019."), in the
  forms the corpus uses: digits (with a year, or followed by "tekuće/naredne/… godine"), and month names in Bosnian,
  Croatian and Serbian, Latin or Cyrillic (Cyrillic is transliterated first, letter by letter, so offsets stay).
- expired_at_publication: a fixed calendar deadline ("najkasnije do 31. decembra 2019. godine") already past on the
  day the act was first published. Only strong deadline words count (najkasnije, najdalje, najduže, zaključno sa,
  u roku do); "do <date>" alone is as often a cut-off ("diplome izdate do 6. aprila 1992") and is left out. The
  publication date is that of the act's first issue: meta.json "published" ({"issue", "date"}), else a date printed
  right after the first issue in "gazette" ("31/23 (28. 4. 2023)") unless that issue is a consolidated text. A
  provision added later was published later still, so a deadline past at the first issue was past then too.
  "do juna 2004" and "do kraja 2019. godine" are read as the last day of that month or year (the latest reading).
  Dates listed in PERIOD_ENDS end a period the provision counts ("računa se … najdalje do 19. juna 1996") and are left out.
- repeated_word: the same word twice in a row on one line ("u u", "je je", "dana dana"), separated by one space.
  Left out: roman numerals ("I I"), point labels, "da da" (often "da da" = "that (he) gives") and anything across a
  line break, the table cells listed in TABLE_CELLS (two columns that print the same word) and the pairs of
  different words spelled alike listed in TWO_WORDS ("prijavi prijavi": a noun and a verb). `probable` unless
  the gazette page was checked (GAZETTE_CHECKED).
- future_break: provisions the text says stop applying on a stated date, and other articles of the act that cite
  them. Listed for review only (`run.py --show future`); nothing is recorded, since whether a citing provision
  still relies on them after that date is a reading, not a mechanical fact.
"""
from __future__ import annotations

import re
from dataclasses import dataclass
from datetime import date

from refs import latin

L = r"a-zčćžšđ"  # letters after transliteration (lower case)

MONTH_FORMS = {
    1: r"januar(?:a|u|om)?|siječ(?:anj|nja|njem)",
    2: r"februar(?:a|u|om)?|veljač(?:a|e|om)",
    3: r"mart(?:a|u|om)?|ožuj(?:ak|ka|kom)",
    4: r"april(?:a|u|om)?|trav(?:anj|nja|njem)",
    5: r"maj(?:a|u|em|om)?|svib(?:anj|nja|njem)",
    6: r"jun(?:i|a|u|om)?|lip(?:anj|nja|njem)",
    7: r"jul(?:i|a|u|om)?|srp(?:anj|nja|njem)",
    8: r"august(?:a|u|om)?|avgust(?:a|u|om)?|kolovoz(?:a|om)?",
    9: r"septemb(?:ar|ra|ru|rom)|ruj(?:an|na|nom)",
    10: r"oktob(?:ar|ra|ru|rom)|listopad(?:a|om)?",
    11: r"novemb(?:ar|ra|ru|rom)|studen(?:i|oga|og|im)",
    12: r"decemb(?:ar|ra|ru|rom)|prosin(?:ac|ca|cem)",
}
MONTH_RE = "|".join(f"(?P<m{n}>{f})" for n, f in MONTH_FORMS.items())
MONTH_ONLY = re.compile(f"(?:{MONTH_RE})(?![{L}])")
YEAR = r"(?:1[89]|20)\d\d"
NAMED = re.compile(rf"(?<![\d,/])(?P<d>\d{{1,2}})\.?\s*(?:{MONTH_RE})(?![{L}])(?:\s*(?P<y>{YEAR})(?!\d))?")
DIGITS = re.compile(rf"(?<![\d.,/])(?P<d>\d{{1,2}})\.\s?(?P<m>\d{{1,2}})\.\s?(?:(?P<y>{YEAR})(?!\d)|"
                    rf"(?=\s*(?:tekuće|naredne|iduće|sljedeće|slijedeće|prethodne|svake|te)\s+godine))")
MARKER = re.compile(rf"(?<![{L}])(?:najkasnije|najdalje|najduže|zaključno\s+sa?|u\s+roku)\s+(?:do\s+)?(?:dana\s+)?$")
END_OF = re.compile(rf"(?:kraja\s+)?(?:{MONTH_RE})(?![{L}])\s*(?P<y>{YEAR})(?!\d)|kraja\s+(?P<yy>{YEAR})\.?\s*godine")
SUNSET = re.compile(rf"presta\w*\s+(?:da\s+)?(?:se\s+)?(?:važ|primjenj|primenj)\w*\s+(?:sa\s+|s\s+|danom\s+|dana\s+)?")
ROMAN = re.compile(r"[IVXLCDM\uA7FE]+")   # U+A7FE "ꟾ": the mark a level table draws its numeral I with (MH-3003)
# characters that may stand next to a repeated word; the same list as `isBreak` in BihLaw/Lint/Text.lean
BREAKS = set(" \n,.;:()!?\"„“”-–")
# repetitions read on the gazette page itself (act, article, quote) -> where
GAZETTE_CHECKED = {
    ("canton-zenicko-dobojski/odluka-o-utvrdjivanju-kriterija-za-upucivanje-na-banjsko-klimatsko-lijecenje", "čl. XI", "liječenje liječenje"):
        "the gazette page of Službene novine Zeničko-dobojskog kantona 1/26 prints 'na banjsko-klimatsko liječenje liječenje su:' (text layer "
        "of the issue on zdk.ba, read in MH-3398)",
    ("canton-tuzlanski/pedagoski-standardi-i-opsti-normativi-za-osnovni-odgoj-i-obrazovanje", "čl. 19", "заједницом заједницом"):
        "the gazette page of Službene novine Tuzlanskog kantona 12/22 (p. 1413) prints 'локалном заједницом заједницом,' on one line (text "
        "layer of the issue on skupstinatk.gov.ba, read in MH-3201)",
    ("canton-tuzlanski/pedagoski-standardi-i-opsti-normativi-za-osnovni-odgoj-i-obrazovanje", "čl. 23", "школе школе"):
        "the gazette page of Službene novine Tuzlanskog kantona 12/22 (p. 1414) prints 'редовне основне и средње школе школе,' on one line "
        "(text layer of the issue on skupstinatk.gov.ba, read in MH-3201)",
    ("canton-tuzlanski/pedagoski-standardi-i-opsti-normativi-za-osnovni-odgoj-i-obrazovanje", "čl. 40a", "стручне стручне"):
        "the gazette page of Službene novine Tuzlanskog kantona 11/24 (p. 1542) prints 'Профил и ниво стручне стручне спреме' on one line "
        "(text layer of the issue on skupstinatk.gov.ba, read in MH-3201)",
    ("canton-sarajevo/odluka-o-pedagoskim-standardima-i-normativima-za-predskolski-odgoj-i-obrazovanje", "čl. 16", "studija studija"):
        "the gazette page of Službene novine Kantona Sarajevo 46/16 (p. 6) prints 'odgovarajućeg ekonomskog studija studija' in items 3 and 4 of "
        "st. 7 d) (rendering of the Ministry's file, read in MH-3180)",
    ("rs/zakon-o-mjenici", "čl. 57", "ако ако"):
        "the gazette page of Službeni glasnik Republike Srpske 32/01 prints 'ако ако' (scan posted by the Ministry of Finance, Wayback Machine "
        "snapshot of 20 January 2022, read in MH-3155)",
    ("state/odluka-o-konacnosti-poravnanja-u-platnim-sistemima", "čl. 2", "imaju imaju"):
        "the pages of Službeni glasnik BiH 39/25 print 'Izrazi koji se koriste u ovoj odluci, a imaju imaju rodno značenje' (text layer of the "
        "free PDF of the issue on sluzbenilist.ba, read in MH-3134)",
    ("state/odluka-o-konacnosti-poravnanja-u-platnim-sistemima", "čl. 6", "rada rada"):
        "the pages of Službeni glasnik BiH 39/25 print 'u skladu s pravilima rada rada platnog sistema' (text layer of the free PDF of the "
        "issue on sluzbenilist.ba, read in MH-3134)",
    ("state/pravilnik-o-pravilima-vodjenja-koristenja-i-pristupa-podacima-o-putnicima-te-"
     "mehanizmima-zastite-i-tehnicke-obrade-podataka-koji-se-obradjuju-i-rokovima-cuvanja-podataka", "čl. 6", "i i"):
        "the pages of Službeni glasnik BiH 6/26 print 'Vrsta (tip i i troslovna oznaka zemlje' in the Bosnian, the Croatian and the Serbian text "
        "(text layer of the free PDF of the issue on sluzbenilist.ba, read in MH-2854)",
    ("fbih/opsti-uslovi-za-isporuku-i-snabdijevanje-elektricnom-energijom", "čl. 46", "i i"):
        "the gazette pages of Službene novine FBiH 59/24 print 'snosi troškove redovnog i i investicionog održavanja vlastitog "
        "priključka' (text layer of the copy on ferk.ba, read in MH-1456)",
    ("fbih/pravilnik-o-specijalizacijama-i-subspecijalizacijama-zdravstvenih-radnika-i-zdravstvenih-saradnika", "čl. 3", "godine godine"):
        "the gazette pages of Službene novine FBiH 75/20 print 'sa tri godine godine subspecijalističkog staža' in the Bosnian and the "
        "Croatian text (text layer of the copy on fmoh.gov.ba, read in MH-1159)",
    ("state/zakon-o-strancima", "čl. 119", "o o"):
        "the act page of Službeni glasnik BiH 88/15 on sluzbenilist.ba prints 'i rješenje o o izuzetnom produženju nadzora' (MH-878)",
    ("rs/zakon-o-osnovnom-vaspitanju-i-obrazovanju", "čl. 202", "dana dana"):
        "the gazette page of Službeni glasnik Republike Srpske 81/22 prints 'у року од годину дана дана ступања' "
        "(Cyrillic edition posted by JU OŠ 'Branko Radičević' Banja Luka, Wayback Machine snapshot of 7 October 2025, "
        "read in MH-259)",
    ("rs/zakon-o-zdravstvenoj-zastiti", "čl. 203", "donosi donosi"):
        "the gazette page of Službeni glasnik Republike Srpske 57/22 prints 'уз сагласност министра, доноси доноси Правилник "
        "о поступку акредитације' (Health Insurance Fund of RS, '2022-057_Zakon-o-ZdrZastiti.pdf', read in MH-342)",
    ("canton-unsko-sanski/pedagoski-standardi-i-normativi-za-osnovno-obrazovanje", "čl. 30", "kabineta kabineta"):
        "the gazette page of Službeni glasnik Unsko-sanskog kantona 20/24 (page 33, left column) prints 'plana rada "
        "Senzornog kabineta kabineta' on one line (the issue from www.sluzbeniglasnikusk.com, read in MH-444)",
    ("canton-zapadnohercegovacki/zakon-o-unutarnjim-poslovima", "čl. 23", "na na"):
        "the gazette page of Narodne novine Županije Zapadnohercegovačke 12/03 (page 256, left column, old čl. 26 item "
        "5) prints 'razrješava službenike Uprave policije / na na i sa odgovarajućih radna radnih mjesta' (the Ministry "
        "of Internal Affairs' scan, mupzzh.gov.ba, rendered with g4.py --place; read in MH-215)",
    ("canton-hercegovacko-neretvanski/zakon-o-prostornom-uredjenju", "čl. 39", "prostornog prostornog"):
        "the gazette page of Narodne novine Hercegovačko-neretvanske županije 4/04 (page 28, left column) prints 'kretanja u "
        "području prostornog prostornog / uređenja' (the Ministry of Construction and Spatial Planning's scan, "
        "mgpu-hnk.gov.ba, read in MH-786)",
    ("canton-sarajevo/zakon-o-udzbenicima-u-kantonu-sarajevo", "čl. 12", "od od"):
        "the gazette page of Službene novine Kantona Sarajevo 31/19 prints 'ne može biti kraće od od šest mjeseci' (the "
        "pages posted by the Ministry for Upbringing and Education, mo.ks.gov.ba, whose glyphs type3_text.py reads one by "
        "one; MH-874)",
    ("rs/zakon-o-lovstvu", "čl. 23", "са са"):
        "the gazette page of Službeni glasnik Republike Srpske 63/24 prints 'у складу са са прописима' (text layer of the "
        "copy on lovcirs.com; the FAOLEX copy, bih234729, has the same; MH-2834)",
    ("canton-zapadnohercegovacki/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-obitelji-sa-djecom", "čl. 96", "u u"):
        "the issue 16/01 of Narodne novine ŽZH (text layer) prints 'organiziranja slobodnih aktivnosti u u cilju uspješnog'",
    ("canton-bosansko-podrinjski/zakon-o-socijalnoj-zastiti-zastiti-civilnih-zrtava-rata-i-zastiti-porodica-sa-djecom", "čl. 53", "овог овог"):
        "the gazette page of Službene novine Bosansko-podrinjskog kantona Goražde 8/22 (page 1944) prints 'тења права из члана 51. овог "
        "овог / Закона' (text layer of the issue on bpkg.gov.ba, read in MH-3049)",
}

# Repetitions that are two cells of one table row, read on the act's own table (act, article, the repeated words):
# not a typo, left out of repeated_word.
TABLE_CELLS = {
    ("fbih/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti", "čl. 8", "TETANUS TETANUS"):
        "the list of diseases prints the Bosnian name and the Latin name in two columns ('66. A 35 TETANUS TETANUS'; MH-283)",
    ("fbih/zakon-o-zastiti-stanovnistva-od-zaraznih-bolesti", "čl. 8", "MENINGITIS MENINGITIS"):
        "the Bosnian name 'VIRUSNI MENINGITIS' ends and the Latin name 'MENINGITIS VIROSA' begins with the same word "
        "('73. A 87 VIRUSNI MENINGITIS MENINGITIS VIROSA'; MH-283)",
    ("canton-unsko-sanski/pedagoski-standardi-i-normativi-za-osnovno-obrazovanje", "čl. 34", "Vozilo Vozilo"):
        "the mobile team's equipment table prints the item's name and its description in two columns on one baseline "
        "('9. Vozilo Vozilo niže srednje klase / 1', Službeni glasnik USK 20/24, page 64; MH-444)",
    ("fbih/pravilnik-o-nacinu-uplate-pripadnosti-i-raspodjele-javnih-prihoda-u-federaciji-bosne-i-hercegovine", "čl. 12.1",
     "NAZIV NAZIV"):
        "the header row of each account table prints the columns 'NAZIV' (the holder) and 'NAZIV BANKE' ('NAZIV NAZIV "
        "BANKE BROJ RAČUNA', tač. 12.1.4 to 12.1.11; MH-688)",
    # one cell that lists several items, and beside it their units one under the other (Službene novine KS 3/25); MH-3179
    **{("canton-sarajevo/odluka-o-pedagoskim-standardima-i-normativima-za-odgoj-i-obrazovanje-u-osnovnoj-i-srednjoj-skoli", chapter, words):
       "the units of the items of one table row, one under the other in the column 'Jedinica mjere'; MH-3179"
       for chapter, words in [("Prilog I.2", "zbirka zbirka"), ("Prilog I.2", "komplet komplet"), ("Prilog II.2", "zbirka zbirka"),
                              ("Prilog II.2", "komplet komplet"), ("Prilog II.2", "kom kom")]},
}


# Repetitions that are two different words spelled alike, read in their sentence (act, article, the repeated words):
# not a typo, left out of repeated_word (MH-288).
TWO_WORDS = {
    ("fbih/zakon-o-poreznoj-upravi-federacije-bosne-i-hercegovine", "čl. 85", "prijavi prijavi"):
        "'Lice koje u svojoj poreznoj prijavi prijavi poreznu obavezu …': the noun 'prijava' (locative, 'in its tax "
        "return') followed by the verb 'prijaviti' ('reports'); MH-288",
    ("canton-10/zakon-o-policijskim-sluzbenicima-kantona-10", "čl. 133", "i i"):
        "'… sukladno međunarodnim obvezama Bosne i i lercegovinc, nijedna osoba …': the conjunction 'i' followed by the "
        "page's slip 'i lercegovinc' for 'Hercegovine' (the act prints 'H' as 'I I' or 'i l' elsewhere: 'I Icrcegovini', "
        "'I lercegovinc'); not a word repeated. Glyph ids read in the issue's PDF (11/23); MH-233",
    # "Ако је друштво са ограниченом одговорношћу друштво стицалац, а акционарско друштво друштво које престаје …": the
    # subject 'акционарско друштво' followed by its predicate 'друштво које престаје' / 'друштво стицалац'; MH-303
    ("rs/zakon-o-privrednim-drustvima", "čl. 397", "друштво друштво"): "subject and predicate noun ('друштво које престаје')",
    ("rs/zakon-o-privrednim-drustvima", "čl. 398", "друштво друштво"): "subject and predicate noun ('друштво стицалац')",
    ("rs/zakon-o-privrednim-drustvima", "čl. 416", "друштво друштво"): "subject and predicate noun ('друштво стицалац')",
    ("rs/pravilnik-o-nacinu-obavljanja-poslova-upravljanja-oduzetom-imovinom", "čl. 34", "продаје продаје"):
        "'Имовина која је предмет продаје продаје се по истој или вишој цијени …': the noun 'продаја' (genitive, 'the subject "
        "of the sale') followed by the verb 'продавати се' ('is sold'); MH-2893",
    ("state/protokol-o-uklanjanju-nezakonite-trgovine-duhanskim-proizvodima", "čl. 31", "osoba osoba"):
        "'… ili, ako je ta osoba osoba bez državljanstva, države na čijoj teritoriji …': the subject 'ta osoba' followed by its "
        "predicate 'osoba bez državljanstva' ('a stateless person'); MH-3088",
    ("fbih/instrukcija-o-strukturi-i-upotrebi-medjunarodnog-broja-bankovnog-racuna-iban", "čl. 4", "xxxx xxxx"):
        "'(xxxx xxxx xxxx xxxx xxxx)': a pattern of five groups of four characters, showing how the IBAN is printed on paper, "
        "not words; MH-3146",
}


# Dates after a strong deadline word that end a period the provision counts, read in their sentence (act, article, the
# quote): not a deadline to act, left out of expired_at_publication (MH-393).
PERIOD_ENDS = {
    ("state/odluka-o-pravilima-rada-sistema-instant-placanja-centralne-banke-bosne-i-hercegovine", "čl. 7", "zaključno sa 30.6.2026"):
        "'Svaka banka koja u periodu od 1.1.2026. godine zaključno sa 30.6.2026. godine, izvrši minimalno jedan milion transakcija …, obavezna "
        "je da bude učesnik IPS BiH od 1.1.2027. godine': the last day of the period in which transactions are counted, not a deadline; "
        "MH-3134",
    ("rs/zakon-o-penzijskom-i-invalidskom-osiguranju", "čl. 37", "najdalje do 19. juna 1996"):
        "'Poseban staž … računa se zaključno sa danom demobilizacije, odnosno sa danom oslobađanja iz zarobljeništva ili "
        "završetka liječenja i medicinske rehabilitacije, a najdalje do 19. juna 1996. godine': the last day of war service "
        "counted in double, a period that lies in the past by design, not a deadline; MH-393",
    ("fbih/odluka-o-utvrdjivanju-osnovnog-paketa-zdravstvenih-prava", "čl. XVII", "zaključno sa 31.12.2008"):
        "'… u roku od 120 dana od dana stupanja na snagu ove odluke, a naročito: … osiguraju da doprinos za zdravstveno "
        "osiguranje bude uredno plaćen od svih pravnih subjekata s područja kantona, zaključno sa 31.12.2008. godine': the "
        "last day of the contribution periods to be paid up, within a deadline of 120 days from entry into force; a period "
        "that ends before the decision by design, not a deadline (the Bosnian version reads the same). Read as a deadline it "
        "would contradict the 120 days that govern the whole list; the Zastupnički dom adopted the text on 18 November "
        "2008, before that date, so a slip cannot be excluded, but the text does not read so; MH-400",
    ("fbih/pravilnik-o-podnosenju-prijava-za-upis-i-promjene-upisa-u-jedinstveni-sistem-registracije-kontrole-i-naplate-doprinosa", "čl. 35",
     "zaključno sa 31. oktobrom 2009"):
        "'Podaci sadržani u prijavama zaključno sa 31. oktobrom 2009. godine se moraju prenijeti …, najkasnije do 30. novembra "
        "2009. godine': the last day of the applications whose data are to be transferred; the deadline is 30 November 2009, a "
        "week after publication (23 November 2009); MH-1554",
    ("rs/zakon-o-pravima-boraca-vojnih-invalida-i-porodica-poginulih-boraca-odbrambeno-otadzbinskog-rata-republike-srpske", "čl. 17", "најкасније до 19. јуна 1996"):
        "'… ангажовања у периоду од 17. августа 1990. године до демобилизације, а најкасније до 19. јуна 1996. године': the end of the "
        "war service counted, past by design; MH-3040",
    ("rs/zakon-o-pravima-boraca-vojnih-invalida-i-porodica-poginulih-boraca-odbrambeno-otadzbinskog-rata-republike-srpske", "čl. 25", "најкасније до 21. новембра 1995"):
        "'Вријеме ангажовања у зони борбених дејстава може се признати најкасније до 21. новембра 1995. године': the last day of service "
        "that counts as combat-zone service, past by design; MH-3040",
    ("rs/zakon-o-pravima-boraca-vojnih-invalida-i-porodica-poginulih-boraca-odbrambeno-otadzbinskog-rata-republike-srpske", "čl. 26", "најкасније до 21. новембра 1995"):
        "'то вријеме сматра се ангажовањем у зони борбених дејстава најкасније до 21. новембра 1995. године, а након тога датума …': the "
        "same end of the combat-zone period; MH-3040",
    ("rs/zakon-o-pravima-boraca-vojnih-invalida-i-porodica-poginulih-boraca-odbrambeno-otadzbinskog-rata-republike-srpske", "čl. 31b", "најкасније до 19. јуна 1996"):
        "'за вријеме проведено у заробљеништву, које се може рачунати најкасније до 19. јуна 1996. године': the end of the captivity "
        "counted, past by design; MH-3040",
    ("canton-sarajevo/pravilnik-za-dodjelu-stana-u-vlasnistvo", "čl. 9", "najkasnije do 06.02.1999"):
        "'da imaju prijavljeno prebivalište, odnosno boravište na području Kantona, a najkasnije do 06.02.1999. godine i dalje "
        "neprekidno': the day by which the residence must have begun, as in čl. 40 of the law it carries out; past by design; MH-3297",
    ("canton-sarajevo/zakon-o-dopunskim-pravima-boraca-branitelja-bosne-i-hercegovine", "čl. 40", "najkasnije do 06.02.1999"):
        "'… da imaju prijavljeno prebivalište, odnosno boravište na području Kantona, a najkasnije do 06.02.1999. godine i dalje "
        "neprekidno': the latest day from which a claimant must have been registered in the canton, a condition past by design "
        "(čl. 67 asks for residence on the same day); MH-3054",
    ("fbih/zakon-o-finansijskoj-konsolidaciji-i-restrukturiranju-javnih-zdravstvenih-ustanova", "čl. 2", "zaključno s 31.12.2021"):
        "'\"porezni dug\" uključuje iznose duga … koji je dužnik obračunao …, a nije platio zaključno s 31.12.2021. godine': the day up to which "
        "unpaid tax debt counts, past by design (čl. 10 st. 1 and čl. 12 st. 1 take the debt on the same day); MH-3093",
}


def month_of(m: re.Match) -> int:
    return next(n for n in MONTH_FORMS if m.group(f"m{n}"))


def leap(y: int) -> bool:
    return y % 4 == 0 and (y % 100 != 0 or y % 400 == 0)


def days_in(year: int | None, month: int) -> int:
    """Days in a month; February of an unknown year has 29. As `daysInMonth` in BihLaw/Lint/Text.lean."""
    if month in (1, 3, 5, 7, 8, 10, 12):
        return 31
    if month in (4, 6, 9, 11):
        return 30
    if month == 2:
        return 29 if year is None or leap(year) else 28
    return 0


def exists(d: int, m: int, y: int | None) -> bool:
    return 1 <= d <= days_in(y, m)


@dataclass
class PrintedDate:
    start: int
    end: int
    day: int
    month: int
    year: int | None
    form: str  # "named" or "digits"


def dates(text: str) -> list[PrintedDate]:
    """Every date printed in `text` (offsets into `text`)."""
    lat = latin(text).lower()
    out = [PrintedDate(m.start(), m.end(), int(m.group("d")), month_of(m), int(m.group("y")) if m.group("y") else None,
                       "named") for m in NAMED.finditer(lat)]
    for m in DIGITS.finditer(lat):
        if not any(p.start <= m.start() < p.end for p in out):
            out.append(PrintedDate(m.start(), m.end(), int(m.group("d")), int(m.group("m")),
                                   int(m.group("y")) if m.group("y") else None, "digits"))
    return sorted(out, key=lambda p: p.start)


@dataclass
class Deadline:
    start: int  # of the deadline words ("najkasnije do …")
    end: int
    due: date
    reading: str  # "the day printed", "the last day of the month", "the last day of the year"


def deadlines(text: str) -> list[Deadline]:
    """Fixed calendar deadlines with a year, introduced by a strong deadline word."""
    lat = latin(text).lower()
    out = []
    for p in dates(text):
        mk = MARKER.search(lat[:p.start])
        if mk and p.year is not None and exists(p.day, p.month, p.year):
            out.append(Deadline(mk.start(), p.end, date(p.year, p.month, p.day), "the day printed"))
    for m in END_OF.finditer(lat):
        mk = MARKER.search(lat[:m.start()])
        if not mk or any(d.start <= m.start() < d.end for d in out):
            continue
        if m.group("yy"):
            out.append(Deadline(mk.start(), m.end(), date(int(m.group("yy")), 12, 31), "the last day of the year"))
        else:
            y, mo = int(m.group("y")), month_of(m)
            out.append(Deadline(mk.start(), m.end(), date(y, mo, days_in(y, mo)), "the last day of the month"))
    return sorted(out, key=lambda d: d.start)


def strip_end(text: str, start: int, end: int) -> str:
    """The quote text[start:end] without a trailing space or full stop (kept verbatim otherwise)."""
    return text[start:end].rstrip(" .")


def publication(meta: dict) -> tuple[str, date, str] | None:
    """(issue, date, where read) of the act's first publication, or None when meta.json does not give it."""
    pub = meta.get("published")
    if pub:
        return pub["issue"], date.fromisoformat(pub["date"]), "meta.json published"
    first = meta.get("gazette", "").split(",")[0]
    m = re.search(r"(\d+/\d\d)\s*\((\d{1,2})\.\s*(\d{1,2})\.\s*(\d{4})\.?\)", first)
    if m and not re.search(r"prečišć|пречишћ|consolidated", first, re.I):
        return m.group(1), date(int(m.group(4)), int(m.group(3)), int(m.group(2))), "meta.json gazette"
    return None


@dataclass
class Repeat:
    start: int
    word: str


REPEAT = re.compile(r"(?<!\w)([^\W\d_]+) \1(?!\w)")


def repeats(text: str) -> tuple[list[Repeat], list[str]]:
    """Words printed twice in a row, and the reasons for each repetition left out."""
    out, skipped = [], []
    for m in REPEAT.finditer(text):
        w = m.group(1)
        before = text[m.start() - 1] if m.start() else ""
        after = text[m.end()] if m.end() < len(text) else ""
        if ROMAN.fullmatch(w):
            skipped.append(f"roman numeral {m.group(0)!r}")
        elif w.lower() in ("da", "да"):
            skipped.append(f"'da da' {m.group(0)!r}")
        elif len(w) == 1 and after in (")", "."):
            skipped.append(f"point label {m.group(0)!r}")
        elif before in "-–" and before or after in "-–" and after:   # "PDV-u u roku": the end of a hyphenated word (MH-73)
            skipped.append(f"hyphenated word {text[max(0, m.start() - 4):m.end() + 1]!r}")
        elif (before and before not in BREAKS) or (after and after not in BREAKS):
            skipped.append(f"unusual neighbour {text[max(0, m.start() - 1):m.end() + 1]!r}")
        else:
            out.append(Repeat(m.start(), w))
    return out, skipped


def sunsets(text: str) -> list[tuple[int, date]]:
    """(offset of the sunset words, date) for "prestaju da važe 30.06.2016. godine" and similar."""
    lat = latin(text).lower()
    out = []
    for p in dates(text):
        if p.year is None or not exists(p.day, p.month, p.year):
            continue
        before = lat[max(0, p.start - 60):p.start]
        m = None
        for m in SUNSET.finditer(before):
            pass
        if m and m.end() == len(before):
            out.append((max(0, p.start - 60) + m.start(), date(p.year, p.month, p.day)))
    return out
