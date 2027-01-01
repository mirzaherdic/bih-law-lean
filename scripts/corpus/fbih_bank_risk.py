"""Eight decisions of the Agencija za bankarstvo FBiH on banks' risks, capital assessment, supervision and groups (MH-3128).

The recipes banking_bylaws.py adds to its ACTS (banking_bylaws.py --only KEY):

  fbih-liquidity          Odluka o upravljanju rizikom likvidnosti banke (Službene novine FBiH 39/21); Prilog 1 and 2.
  fbih-interest-risk      Odluka o upravljanju kamatnim rizikom u bankarskoj knjizi (98/23), with 48/25 and 41/26.
  fbih-currency-risk      Odluka o upravljanju deviznim rizikom banke (81/17), with 37/20.
  fbih-icaap              Odluka o internom procesu procjene adekvatnosti kapitala i … likvidnosti u banci (16/19), with 30/20, 92/25.
  fbih-srep               Odluka o postupku supervizorskog pregleda i procjene banke (94/21), with 101/24 and 98/25.
  fbih-systemic-buffers   Odluka o utvrđivanju dodatnih kapitalnih zahtjeva i mjera za ograničavanje sistemskih rizika
                          (98/23), with 100/25; Prilog 1.
  fbih-systemic-banks     Odluka o načinu utvrđivanja sistemski značajne banke i zaštitnog sloja kapitala … (96/24); Prilog 1.
  fbih-banking-groups     Odluka o zahtjevima za konsolidovanu bankarsku grupu (81/17), with 43/22 and 55/24.

Tables and formulas are written as in fbih_capital.py: a table row per line, its cells joined by " | ", a merged cell repeated in
each row it spans; a formula on one line, a subscript after "_" and a superscript after "^" in braces, a fraction as
"(numerator) / (denominator)". Each was read on a pdf.js rendering of its page. The rating tables of the SREP decision
(rating_tables) keep a list in their third cell: a row's first line is "ocjena | mišljenje | Nivo rizika", and the criteria follow it,
a line each.
"""
TOC = ("act list of Službene novine FBiH on sluzbenilist.ba (gazette_toc.py, MH-3128)")
AMENDMENTS = ("Amendments: the act lists of Službene novine FBiH 2017–2026 (gazette_toc.py --gazette fbih, title searches for liquidity, "
              "interest and currency risk, SREP, capital buffers, systemic risk, systemically important banks, consolidation and capital "
              "adequacy, read 2027-01-01, MH-3128; issues 2018/090, 2019/059, 2019/061, 2022/004 and 2022/005 list no act and were not "
              "conclusive) list {}; the Agency's page of bylaws for banks lists the same.")
LAYOUT = {"preamble_start": "Na osnovu", "title_below": True}


def row(*cells: str) -> str:
    return " | ".join(cells)


def table(rows: list[tuple]) -> list[str]:
    return [row(*r) for r in rows]


def mend(act: dict, lines: list[str]) -> tuple[list[str], list[str]]:
    """Called by banking_bylaws.agency_read after "replace_lines": puts back the hyphens the text layer drops at the end of a
    line ("mend": [(as read, as printed, times)]) and writes the rating tables ("rating_tables": True)."""
    notes = []
    for old, new, count in act.get("mend", []):
        found = sum(line.count(old) for line in lines)
        if found != count:
            raise SystemExit(f"{act['slug']}: mend {old!r} found {found} times, not {count}")
        lines = [line.replace(old, new) for line in lines]
    if act.get("mend"):
        notes.append("A hyphen inside a word that stands at the end of a printed line, which the text layer drops, is put back: "
                     + ", ".join(f"'{new}' ({count}×)" for _, new, count in act["mend"]) + ".")
    if act.get("rating_tables"):
        lines, more = rating_tables(lines)
        notes += more
    return lines, notes


def rating_tables(lines: list[str]) -> tuple[list[str], list[str]]:
    """The tables 'Ocjena | Mišljenje | Kriteriji' of the SREP decisions (base act and 98/25 čl. 10): the line of a rating
    ("1 Poslovni model … banke.", or the number and the opinion on two lines) and the first line of its criteria joined as
    one row; the following criteria stay a line each."""
    out, i, count = [], 0, 0
    while i < len(lines):
        if lines[i] != "Ocjena Mišljenje Kriteriji":
            out.append(lines[i])
            i += 1
            continue
        out.append(row("Ocjena", "Mišljenje", "Kriteriji"))
        i += 1
        for rating in "1234":
            opinion = lines[i].removeprefix(rating).strip()
            if not lines[i].startswith(rating):
                raise SystemExit(f"rating table {count + 1}: row {rating} starts {lines[i][:60]!r}")
            i += 1
            if not opinion:
                opinion, i = lines[i], i + 1
            opinion = opinion.replace("predstavljaj u ", "predstavljaju ")   # broken over two lines of a narrow cell
            if not opinion.endswith("banke."):
                raise SystemExit(f"rating table {count + 1}: row {rating}: unreadable opinion {opinion!r}")
            out.append(row(rating, opinion, lines[i]))
            i += 1
            while i < len(lines) and (lines[i].startswith("- ") or lines[i] == "Kontrola rizika" or (
                    lines[i][0].isupper() and not lines[i].startswith("Član "))):
                line = lines[i]
                if line.startswith("- ") or line == "Kontrola rizika":
                    out.append(line)
                else:   # a sentence of the criterion above, which the layout step put on a line of its own
                    out[-1] += " " + line
                i += 1
        count += 1
    if not count:
        raise SystemExit("no rating table found")
    return out, [f"The rating tables ('Ocjena | Mišljenje | Kriteriji', {count} in the decision as adopted): each rating is one row, its cells joined "
                 "by ' | '; the third cell is a list, whose further lines ('- …', and the sub-headings 'Nivo rizika' and "
                 "'Kontrola rizika', underlined in the PDF) follow the row's first line, a line each, up to the next rating."]


# --- formulas and tables -------------------------------------------------------------------------------------------------

BUFFER_SYMBOLS = ["B_{SR} = zaštitni sloj za strukturni sistemski rizik;",
                  "r_{T} = stopa zaštitnog sloja primijenjena na ukupan iznos izloženosti riziku banke;"]
BUFFER_LINES = [
    {"first": "𝐵𝑆𝑅 = 𝑟𝑇 ∗ 𝐸𝑇 + ", "last": "Ei = iznos", "count": 10,
     "lines": ["B_{SR} = r_{T} ∗ E_{T} + ∑_{i} r_{i} ∗ E_{i}", "gdje je:", *BUFFER_SYMBOLS,
               "E_{T} = ukupan iznos izloženosti riziku banke;",
               "i = indeks kojim se označava podskup izloženosti iz stava (3) ovog člana;",
               "r_{i} = stopa zaštitnog sloja primjenjiva na iznos izloženosti riziku podskupa izloženosti;",
               "E_{i} = iznos izloženosti riziku banke za podskup izloženosti i."],
     "why": "čl. 6 st. 5: the text layer scatters the formula over three lines; written on one line, a subscript after '_' in braces, "
            "and the symbols of its list the same way (read on a pdf.js rendering of pages 3 and 4)."},
    {"first": "PRILOG 1", "last": "Stopa SyRB za banke u FBiH", "count": 2, "exact": True,
     "lines": ["PRILOG 1 - Stopa SyRB za banke u FBiH"],
     "why": "Prilog 1: 'PRILOG 1' and its title are printed on two lines; the title is kept as 'heading'."},
    {"first": "Prosječna stopa NPL-a", "last": "<5% >65%", "count": 5, "exact": True,
     "lines": table([("Prosječna stopa NPL-a", "Prosječna stopa ECL-a za NPL", "Stopa SyRB (%)"), ("<5%", ">65%", "0%"),
                     ("<5%", "<65%", "1,0%"), (">5%", ">65%", "1,0%"), (">5%", "<65%", "2,0%")]),
     "why": "Prilog 1 tač. 1.1, table: the text layer gives the header on four lines and all rows on one; written a row per line, the "
            "cells joined by ' | ' (read on a pdf.js rendering of page 5)."},
    {"first": "𝐵𝑆𝑅 = 𝑟𝑇 ∗ 𝐸𝑇 gdje je:", "last": "ET = ukupan", "count": 4,
     "lines": ["B_{SR} = r_{T} ∗ E_{T}", "gdje je:", *BUFFER_SYMBOLS, "E_{T} = ukupan iznos izloženosti riziku banke."],
     "why": "Prilog 1 tač. 2: the formula and its symbols written as in čl. 6 st. 5 (rendering of page 5)."},
]


def _share(symbol: str, top: str = "ij") -> str:
    return f"({symbol}_{{{top}}}) / (∑_{{i=1}}^{{n}} {symbol}_{{ij}})"


KSZB = ("KSZB = (0,25x " + _share("UI") + ")x10000 + [0,0833x(" + " + ".join(map(_share, ("DBNBI", "KBNBI", "ND")))
        + ")]x10000 + [0,0833x(" + " + ".join([_share("VMBPT"), _share("DPS"), _share("KPS", "IJ")])
        + ")]x10000 + [0,0833x(" + " + ".join(map(_share, ("DVP", "ONR", "PNR"))) + ")]x10000")
_PER = " i-te banke u j-tom periodu"
SYSTEMIC_LINES = [
    {"first": "Kriteriji Pokazatelji Ponder", "last": "Dužnički vrijednosni papiri (rezidenti) 8,33%", "count": 14,
     "lines": table([("Kriteriji", "Pokazatelji", "Ponder"), ("Veličina", "Ukupna imovina (neto)", "25%")]
                    + [("Povezanost sa ostalim učesnicima u finansijskom sektoru", x, "8,33%") for x in (
                        "Depoziti banaka i nebankarskih finansijskih institucija (rezidenti)",
                        "Krediti bankama i nebankarskim finansijskim institucijama (rezidenti)",
                        "Neosigurani depoziti (izuzev depozita opće države, bankarskih institucija i ostalih finansijskih institucija)")]
                    + [("Zamjenjivost u finansijskom sektoru", x, "8,33%") for x in (
                        "Vrijednost međubankarskih bezgotovinskih platnih transakcija",
                        "Depoziti stanovništva i privatnih preduzeća (rezidenti)",
                        "Krediti stanovništva i privatnih preduzeća (rezidenti)")]
                    + [("Složenost poslovanja", x, "8,33%") for x in (
                        "Dužnički vrijednosni papiri (rezidenti)", "Obaveze prema nerezidentima",
                        "Potraživanja od nerezidenata")]),
     "why": "čl. 3 st. 1, Tabela 1: the text layer runs rows and cells together; written a row per line, the cells joined by ' | ', the "
            "criterion merged over several rows repeated in each (read on pdf.js renderings of pages 1 and 2)."},
    {"first": "𝐾𝑆𝑍𝐵 = (0,25𝑥", "last": ")]x10000", "count": 33, "lines": [KSZB],
     "why": "čl. 3 st. 4: the text layer scatters the formula over 33 lines; written on one line: subscripts after '_', superscripts after "
            "'^', fractions as '(numerator) / (denominator)' (read on a pdf.js rendering of page 2; 'KPS_{IJ}' has capital letters there)."},
    {"first": "UIij Ukupna imovina", "last": "n Broj banaka", "count": 11,
     "lines": table([("UI_{ij}", "Ukupna imovina (neto)" + _PER),
                     ("DBNBI_{ij}", "Depoziti banaka i nebankarskih finansijskih institucija (rezidenti)" + _PER),
                     ("KBNBI_{ij}", "Krediti bankama i nebankarskim finansijskim institucijama (rezidenti)" + _PER),
                     ("ND_{ij}", "Neosigurani depoziti (izuzev depozita opće države, bankarskih institucija i ostalih finansijskih "
                                 "društava)" + _PER),
                     ("VMBPT_{ij}", "Vrijednost međubankarskih bezgotovinskih platnih transakcija" + _PER),
                     ("DPS_{ij}", "Depoziti stanovništva i privatnih preduzeća (rezidenti)" + _PER),
                     ("KPS_{ij}", "Krediti stanovništva i privatnih preduzeća (rezidenti)" + _PER),
                     ("DVP_{ij}", "Dužnički vrijednosni papiri (rezidenti)" + _PER),
                     ("ONR_{ij}", "Obaveze prema nerezidentima" + _PER), ("PNR_{ij}", "Potraživanja od nerezidenata" + _PER),
                     ("n", "Broj banaka u bankarskom sektoru FBiH u periodu j.")]),
     "why": "čl. 3 st. 4: the list of the formula's symbols is a table without rules; written a row per line, symbol and meaning joined by "
            "' | ', the subscripts as in the formula."},
    {"first": "KSZB", "last": "0-499 0,50%", "count": 3, "exact": True,
     "lines": table([("KSZB", "Stopa zaštitnog sloja kapitala za sistemski značajnu banku"), ("0-499", "0,50%"), ("500-799", "1,00%"),
                     ("800-1399", "1,50%"), ("1400-1999", "2,00%"), ("2000-2599", "2,50%"), ("≥2600", "3,00%")]),
     "why": "čl. 5 st. 4, Tabela 2: the text layer gives all rows on one line; written a row per line, the cells joined by ' | ' (read on a "
            "pdf.js rendering of page 4)."},
    {"first": "PRILOG 1", "last": "Pregled pokazatelja", "count": 2, "exact": True,
     "lines": ["PRILOG 1 - Pregled pokazatelja koji se koriste za utvrđivanje sistemski značajne banke u FBiH"],
     "why": "Prilog 1: 'PRILOG 1' and its title are printed on two lines; the title is kept as 'heading'."},
    {"first": "Pokazatelj Definicija", "last": "BA 41.00 red 040", "count": 21,
     "lines": table([("Pokazatelj", "Definicija"),
                     ("Ukupna imovina (neto)", "BA 40.00 Bilans stanja - Izvještaj o finansijskom položaju na kraju perioda – red 310, "
                                               "kolona 010"),
                     ("Depoziti banaka i nebankarskih finansijskih institucija (rezidenti)",
                      "BA 45.00 Struktura depozita – redovi 050, 060, 140, 150, kolona 060"),
                     ("Krediti bankama i nebankarskim finansijskim institucijama (rezidenti)",
                      "BA 42.00.c Potraživanja po kreditima – redovi 050 i 060, kolona 050"),
                     ("Neosigurani depoziti (izuzev depozita opće države, bankarskih institucija i ostalih finansijskih društava)",
                      "ZE 02.00 (r0310, r0320; c0010, c0020, c0030, c0065)"),
                     ("Vrijednost međubankarskih bezgotovinskih platnih transakcija",
                      "UPP-1 Izvještaj o izvršenim platnim transakcijama – redovi 3. i 4., kolona 040"),
                     ("Depoziti stanovništva i privatnih preduzeća (rezidenti)",
                      "BA 45.00 Struktura depozita – redovi 030, 070, 120, 160, kolona 060"),
                     ("Krediti stanovništva i privatnih preduzeća (rezidenti)",
                      "BA 42.00 Potraživanja po kreditima – redovi 030 i 070, kolona 050"),
                     ("Dužnički vrijednosni papiri (rezidenti)", "Obrazac: VP (kolona 16) dužnički VP, rezidenti"),
                     ("Obaveze prema nerezidentima",
                      "BA 45.00 Struktura depozita – redovi 270 i 360, kolona 060; AP-UK Obaveze po uzetim kreditima – kolona 6. "
                      "nerezidenti; SD-HSK Subordinisani dug i hibridne stavke kapitala – kolona 5. subordinisani dug nerezidenti"),
                     ("Potraživanja od nerezidenata",
                      "BA 41.00 red 040, kolona 30; AP-NSD red 3., kolona UKUPNO, nerezidenti; dužnički VP, nerezidenti; BA 42.00.c "
                      "red 090, kolona 50")]),
     "why": "Prilog 1, table: written a row per line, the two cells joined by ' | ' (read on a pdf.js rendering of page 6)."},
]
LIQUIDITY_LINES = [
    {"first": "Zaštitni sloj likvidnosti ≥ 100%", "last": "ukupni 30-dnevni", "count": 2,
     "lines": ["(Zaštitni sloj likvidnosti) / (ukupni 30-dnevni neto likvidnosni odlivi (narednih 30 kalendarskih dana)) ≥ 100%"],
     "why": "čl. 17 st. 3: the formula, a fraction in a frame, written on one line (pdf.js rendering of page 12)."},
    {"first": "ASF", "last": "RSF", "count": 3, "exact": True, "lines": ["(ASF) / (RSF) ≥ 100%"],
     "why": "čl. 33 st. 5: the formula, a fraction in a frame, written on one line (pdf.js rendering of page 24)."},
    {"first": "PRILOG 1.", "last": "Formule za određivanje", "count": 2,
     "lines": ["PRILOG 1 - Formule za određivanje sastava zaštitnog sloja likvidnosti"],
     "why": "Prilog 1 and 2: 'PRILOG 1.' / 'PRILOG 2.' and the title are printed on two lines; the title is kept as 'heading'."},
    {"first": "PRILOG 2.", "last": "Formula za izračun", "count": 2, "lines": ["PRILOG 2 - Formula za izračun neto likvidnosnih odliva"],
     "why": "Prilog 1 tač. 5 and Prilog 2: the formulas are typed on the line in the PDF and kept as typed, 'a70/30' and '15/8 5' "
            "included (pdf.js renderings of pages 35 and 36)."},
]
SREP_LINES = [
    {"first": "Kategorija banke", "last": "Angažman s upravom banke koji se temelji na riziku; angažman s bankom u slučaju značajnih "
                                          "promjena", "count": 12, "at_count": True,
     "lines": table([("Kategorija banke", "Praćenje ključnih indikatora poslovanja", "Procjena svih SREP elemenata (minimalno)",
                      "Nivo supervizorskog angažmana sa bankom"),
                     ("1", "Kvartalno", "Godišnje", "Kontinuirani angažman s upravom banke; angažman s bankom za procjenu svakog "
                                                    "elementa"),
                     ("2", "Kvartalno", "Svake dvije godine, osim u slučaju značajnih promjena",
                      "Angažman s upravom banke koji se temelji na riziku; angažman s bankom u slučaju značajnih promjena"),
                     ("3", "Kvartalno", "Svake tri godine, osim u slučaju značajnih promjena",
                      "Angažman s upravom banke koji se temelji na riziku; angažman s bankom u slučaju značajnih promjena")]),
     "why": "čl. 5 st. 5, table: the text layer gives the cells on separate lines; written a row per line, the cells joined by ' | ' (read "
            "on a pdf.js rendering of page 3)."},
    {"first": "4 Nivo i kontrola tržišnog rizika", "last": "- Nivo koncentracije tržišnog rizika je visok. predstavljaju", "count": 4,
     "lines": ["4 Nivo i kontrola tržišnog rizika predstavljaju visok rizik za održivost banke.", "Nivo rizika",
               "- Vrsta i struktura izloženosti tržišnom riziku ukazuju na visok rizik.", "- Nivo koncentracije tržišnog rizika je visok."],
     "why": "čl. 10, rating 4: the opinion cell breaks over pages 15 and 16 and the text layer puts its second half after a criterion; "
            "put back together (pdf.js renderings)."},
    {"first": "Ocjena Povećanje minimalne stope kapitala", "last": "1 0%-0,5%", "count": 2,
     "lines": table([("Ocjena", "Povećanje minimalne stope kapitala"), ("1", "0%-0,5%"), ("2", "0,5%-1%"), ("3", "1%-2,5%"),
                     ("4", "2,5%-3,5%")]),
     "why": "čl. 16 st. 2, table: the text layer gives all rows on one line; written a row per line, the cells joined by ' | ' (read on a "
            "pdf.js rendering of page 31)."},
]


# --- the acts -------------------------------------------------------------------------------------------------------------

LAW = ("Adopted under the Zakon o bankama 27/17 and the Zakon o Agenciji za bankarstvo FBiH 75/17; the Zakon o bankama was amended by "
       "22/25 and 59/26 (corpus/fbih/zakon-o-bankama): read the articles the decision cites there.")
NOT_OFFICIAL = ("Not an official consolidated text: {}, applied by scripts/corpus/banking_bylaws.py (amend.py); every inserted text was "
                "found in the amending decision's PDF.")
IRRBB_TITLE = "IV. STANDARDIZOVANI PRISTUP I SUPERVIZORSKI TEST NETIPIČNIH"


def acts(fba: str, source: str, scope: str) -> dict:
    """The recipes, without the functions banking_bylaws.py adds ("read", "fix"). fba: the Agency's site; source and scope: its
    notes FBA_SOURCE and FBA_SCOPE."""
    docs, old, page = fba + "/upload/docs/", fba + "/images/banke_podzakonski_2/", fba + "/bs/"
    common = {"jurisdiction": "fbih", "rank": "bylaw", "join_lower": True, "join_preamble": True}
    out = {
        "fbih-liquidity": {
            "slug": "odluka-o-upravljanju-rizikom-likvidnosti-banke",
            "title": "Odluka o upravljanju rizikom likvidnosti banke",
            "gazette": "Službene novine Federacije BiH 39/21",
            "published": {"issue": "39/21", "date": "2021-05-19", "source": TOC},
            "url": docs + "1_odluka_o_upravljanju_rizikom_likvidnosti_uo_12_05_21_bos_final_MND.pdf",
            "start": "Na osnovu čl. 80. i 81. Zakona o bankama",
            "end": "Broj: U.O.-60-04/21",
            "drop": [("ODLUKU", "I. OPĆE ODREDBE")],
            "joins_division": ["II. MINIMALNI KVALITATIVNI ZAHTJEVI ZA UPRAVLJANJE RIZIKOM",
                               "III. MINIMALNI KVANTITATIVNI ZAHTJEVI U POGLEDU KOEFICIJENTA",
                               "IV. MINIMALNI KVANTITATIVNI ZAHTJEVI U POGLEDU KOEFICIJENTA NETO",
                               "VII. DODATNI MEHANIZMI ZA STALNO PRAĆENJE IZLOŽENOSTI RIZIKU"],
            "subtitles": ["III.1. ZAŠTITNI SLOJ LIKVIDNOSTI", "III.2. NETO LIKVIDNOSNI ODLIVI", "III.3. SCENARIJI STRESNIH USLOVA",
                          "IV.1. ASF", "IV.2. RSF"],
            "split_titles": ["Operativni zahtjevi", "Stupanje na snagu"],
            "append_lines": ["ASF) predstavlja", "CBBiH i dr.)"],
            "keep_lines": ["umanjen za:", "pri čemu b", "pri čemu c", "pri čemu d", 'a" (', 'b" (', 'c" (', 'd" ('],
            "replace_lines": LIQUIDITY_LINES,
            "annexes": [("Prilog 1", "PRILOG 1 - Formule za određivanje sastava zaštitnog sloja likvidnosti", "PRILOG 2 - "),
                        ("Prilog 2", "PRILOG 2 - Formula za izračun neto likvidnosnih odliva", None)],
            "layout": LAYOUT,
            "amendments": [],
            "also": [page + "odluka-o-upravljanju-rizikom-likvidnosti-banke-sluzbene-novine-federacije-bih-broj-3921"],
            "notes": [
                "Decision of 12 May 2021 (broj U.O.-60-04/21) under Zakon o bankama 27/17 čl. 80 and 81; Službene novine Federacije BiH "
                "39/21 (19. 5. 2021); in force on the eighth day after publication (čl. 49). It replaced the decision of the same title "
                "81/17, 37/20 (čl. 48 st. 1). The requirements on the net stable funding ratio (NSFR) apply from 31. 12. 2022 (čl. 48 "
                "st. 2), and from that day the maturity-matching requirements of čl. 43 st. 8 ceased (čl. 48 st. 3): the paragraph is kept "
                "as published, but no longer binds. " + scope,
                source.format("page of the decision, PDF /upload/docs/1_odluka_o_upravljanju_rizikom_likvidnosti_uo_12_05_21_bos_final_"
                              "MND.pdf"),
                "Not ingested: the Director's two instructions of čl. 47 (how the LCR and the NSFR are calculated and kept: haircuts, "
                "outflow and inflow rates, ASF and RSF factors) and the reporting instruction. They are separate acts of the Director, "
                "named in čl. 33 st. 7 and elsewhere.",
                "Kept as printed: čl. 33 st. 2 cites čl. 2 st. 1 tač. s) for the ASF and t) for the RSF, which are tač. r) and s) there; "
                "'kolaterala' (čl. 2 st. 1 tač. q), 'Liqudity' (čl. 2 st. 1 tač. p); čl. 20 to 22 number sub-items '1)'; Prilog 1 tač. 5 "
                "prints the multiplications without a sign ('a70/30', '(a + b\")40/60') and '15/8 5' with a space (presumably 15/85: 15% and "
                "85% are the shares tač. 4 (h) works with).",
                LAW, AMENDMENTS.format("the decision (39/21) and no act amending or repealing it"),
            ],
        },
        "fbih-interest-risk": {
            "slug": "odluka-o-upravljanju-kamatnim-rizikom-u-bankarskoj-knjizi",
            "title": "Odluka o upravljanju kamatnim rizikom u bankarskoj knjizi",
            "gazette": "Službene novine Federacije BiH 98/23, 48/25, 41/26",
            "published": {"issue": "98/23", "date": "2023-12-20", "source": TOC},
            "url": docs + "pb405_odluka_o_upr_kr_u_bk_15_12_23_za_uo_bos_6wi.pdf",
            "start": "Na osnovu čl. 81. i 130. Zakona o bankama",
            "end": "Broj: U.O.-17-05/23",
            "drop": [("ODLUKU", "I. OPĆE ODREDBE")],
            "joins_division": [IRRBB_TITLE],
            "split_before": ["aa) Paralelni šok rasta"],
            "join_also": ["IRRBB,"],
            "layout": LAYOUT,
            "amendments": [
                {"act": "48/25", "file": "48-25.pdf",
                 "url": docs + "odluka_o_izmj_i_dop_odluke_o_upr_kr_u_bk_17_06_25_final_bos_qdI.pdf"},
                {"act": "41/26", "file": "41-26.pdf",
                 "url": docs + "s_r_odluka_o_izm_i_dop_odluke_o_irrbb_14052026_nomoteh_za_ub_final_s03.pdf"},
            ],
            "also": [page + "odluka-o-upravljanju-kamatnim-rizikom-u-bankarskoj-knjizi-sluzbene-novine-federacije-bih-broj-9823"],
            "notes": [
                "Decision of 15 December 2023 (broj U.O.-17-05/23) under Zakon o bankama 27/17 čl. 81 and 130; Službene novine Federacije "
                "BiH 98/23 (20. 12. 2023); in force on the eighth day after publication, applied from 30. 6. 2025 (čl. 22). It replaced "
                "the decision of the same title 41/20 (čl. 21 st. 1). " + scope,
                source.format("page of the decision, PDFs /upload/docs/pb405_odluka_o_upr_kr_u_bk_15_12_23_za_uo_bos_6wi.pdf, odluka_o_"
                              "izmj_i_dop_odluke_o_upr_kr_u_bk_17_06_25_final_bos_qdI.pdf and s_r_odluka_o_izm_i_dop_odluke_o_irrbb_"
                              "14052026_nomoteh_za_ub_final_s03.pdf"),
                NOT_OFFICIAL.format("the decisions on amendments U.O.-36-02/25 of 17 June 2025 (48/25, 27. 6. 2025; in force on the eighth "
                                    "day after publication) and U.O.-46-03/26 of 28 May 2026 (41/26, 3. 6. 2026; in force on the eighth day after "
                                    "publication, applied from 30. 9. 2026)"),
                "Readings of the amendments: 41/26 replaces čl. 8 and 16 as a whole, so the wording 48/25 gave them applied only until "
                "29. 9. 2026 (it is in the edit list, scripts/corpus/amendments/). 41/26 čl. 5 quotes čl. 14 st. 5 with 'u daljnjem tekstu'; "
                "the decision has 'u daljem tekstu': the words named are replaced, and the full stop inside the quotation is the "
                "sentence's own. 41/26 čl. 6 quotes the title of chapter IV without the full stop after the number; the decision prints it, and "
                "it is kept.",
                "Kept as printed: the new čl. 16 st. 2 and 3 cite 'stava (2) tačka a)' and 'tačka b)' of the article, although the effects they "
                "mean are now in st. 1 tač. a) and b) (they were in st. 2 before 41/26): an unadjusted reference. čl. 22 has no title.",
                "Not ingested: the Director's Uputstvo on the standardised and the simplified standardised approach (čl. 8 st. 10), a separate "
                "act, and the reporting forms of the special decision of čl. 16 st. 10.",
                LAW, AMENDMENTS.format("48/25 and 41/26 as the only acts amending this decision, and none repealing it"),
            ],
        },
        "fbih-currency-risk": {
            "slug": "odluka-o-upravljanju-deviznim-rizikom-banke",
            "title": "Odluka o upravljanju deviznim rizikom banke",
            "gazette": "Službene novine Federacije BiH 81/17, 37/20",
            "published": {"issue": "81/17", "date": "2017-10-20", "source": TOC},
            "url": old + "26_odluka_o_upravljanju_deviznim_rizikom_banke_bos.pdf",
            "start": "Na osnovu člana 5. stav (1) tačka h)",
            "end": "Broj: U.O.-08-27/17",
            "drop": [("ODLUKU", "Član 1.")],
            "join_also": ["48/12)."],
            "layout": {"preamble_start": "Na osnovu"},
            "amendments": [{"act": "37/20", "file": "37-20.pdf", "url": docs + "3_odluka_o_izmj_odluke_o_upr_dr_banke_bos_NUt.pdf"}],
            "also": [page + "odluka-o-upravljanju-deviznim-rizikom-bankebrsluzbene-novine-federacije-bih-br"],
            "notes": [
                "Decision of 13 October 2017 (broj U.O.-08-27/17) under Zakon o bankama 27/17 čl. 81 and 248; Službene novine Federacije BiH "
                "81/17 (20. 10. 2017); in force on the eighth day after publication (čl. 6). It replaced the Odluka o minimalnim standardima "
                "za upravljanje deviznim rizikom banaka – prečišćen tekst 48/12 (čl. 5). " + scope,
                source.format("page of the decision, PDFs /images/banke_podzakonski_2/26_odluka_o_upravljanju_deviznim_rizikom_banke_bos.pdf "
                              "and /upload/docs/3_odluka_o_izmj_odluke_o_upr_dr_banke_bos_NUt.pdf"),
                NOT_OFFICIAL.format("the decision on amendments U.O.-45-04/20 of 28 May 2020 (37/20, 10. 6. 2020), which raised the limits of "
                                    "čl. 3 st. 2 tač. b) and c) from 30% to 40%. It entered into force on the eighth day after publication but "
                                    "applies from 31. 5. 2020, before its publication (its čl. 3 st. 2)"),
                "The articles have no titles. Kept as printed: the quotation marks of čl. 2, opened and closed in different ways; 'preko-noći'.",
                "Not ingested: the Director's Uputstvo of čl. 4 st. 2 (broj 01-4924/17 of 22. 12. 2017) and its reporting forms.",
                "čl. 3 st. 1 takes 'priznati kapital' from Zakon o bankama čl. 2 tač. kk).",
                LAW, AMENDMENTS.format("37/20 as the only act amending this decision, and none repealing it"),
            ],
        },
        "fbih-icaap": {
            "slug": "odluka-o-internom-procesu-procjene-adekvatnosti-kapitala-i-internom-procesu-procjene-adekvatnosti-likvidnosti-u-"
                    "banci",
            "title": "Odluka o internom procesu procjene adekvatnosti kapitala i internom procesu procjene adekvatnosti likvidnosti u banci",
            "gazette": "Službene novine Federacije BiH 16/19, 30/20, 92/25",
            "published": {"issue": "16/19", "date": "2019-03-15", "source": TOC},
            "url": old + "odluka_o_ilaap_i_icaap_nakon_uo_-_27_02_19_bos_-_za_web.pdf",
            "start": "Na osnovu čl. 27. stav (9) tačka d)",
            "end": "Broj: U.O.-31-03/19",
            "drop": [("ODLUKU", "I. OPĆE ODREDBE")],
            "replace_lines": [
                {"first": "(1) Banka će definirati odgovarajuće interne ciljeve", "last": "a. Interni ciljevi", "count": 2,
                 "lines": ["(1) Banka će definirati odgovarajuće interne ciljeve za osiguravanje primjene ICAAP-a i ILAAP-a. Interni ciljevi "
                           "su odgovarajući ako, kao minimum, definiraju pristup za osiguranje potrebnog kapitala i likvidnosti:"],
                 "why": "čl. 10 st. 1: 'ILAAP-a' is broken over two lines in the PDF; joined."}],
            "mend": [("ILAAPa", "ILAAP-a", 2)],
            "append_lines": ["(1), (2) i (3) ovog člana."],
            "split_titles": ["Testiranje otpornosti na stres za potrebe ICAAP-a i ILAAP-a",
                             "Definiranje raspoloživog kapitala za potrebe ICAAP-a", "Uloga kontrolnih funkcija u ICAAP-u i ILAAP-u",
                             "Stupanje na snagu"],
            "layout": LAYOUT,
            "amendments": [
                {"act": "30/20", "file": "30-20.pdf",
                 "url": docs + "20200526021452_odluka_o_izmj_odluke_o_icaap_i_ilaap_usvojena_bos_04_05_20_1_rZk.pdf"},
                {"act": "92/25", "file": "92-25.pdf", "url": docs + "2_izmj_i_dop_odl_icaap_ilaap_26_11_25_bos_9Jc.pdf"},
            ],
            "also": [page + "odluka-o-internom-procesu-procjene-adekvatnosti-kapitala-i-internom-procesu-procjene-adekvatnosti-"
                            "likvidnosti-u-bancibr-sluzbene-novine-federacije-bih-broj"],
            "notes": [
                "Decision of 27 February 2019 (broj U.O.-31-03/19) under Zakon o bankama 27/17 čl. 27 st. 9 tač. d, čl. 79 tač. e and čl. 80 "
                "st. 5; Službene novine Federacije BiH 16/19 (15. 3. 2019); in force on the eighth day after publication, applied from "
                "1. 1. 2020 (čl. 20). It replaced the Odluka o internom procesu procjene adekvatnosti kapitala u banci 81/17 (čl. 19 st. 2). "
                + scope,
                source.format("page of the decision, PDFs /images/banke_podzakonski_2/odluka_o_ilaap_i_icaap_nakon_uo_-_27_02_19_bos_-_za_web."
                              "pdf, /upload/docs/20200526021452_odluka_o_izmj_odluke_o_icaap_i_ilaap_usvojena_bos_04_05_20_1_rZk.pdf and 2_"
                              "izmj_i_dop_odl_icaap_ilaap_26_11_25_bos_9Jc.pdf"),
                NOT_OFFICIAL.format("the decisions on amendments U.O.-44-02/20 of 4 May 2020 (30/20, 15. 5. 2020; applied from 1. 1. 2020, "
                                    "before its publication) and U.O.-40-04/25 of 26 November 2025 (92/25, 3. 12. 2025; in force on the "
                                    "eighth day after publication, applied from 1. 1. 2026)"),
                "Readings of the amendments: 92/25 čl. 2 st. 2 replaces 'profil rizičnosti' by 'rizični profil' in the whole text, in the case "
                "each place needs: čl. 4 st. 1 and 3, čl. 5 st. 2, čl. 6 st. 1, čl. 7 st. 8. 92/25 čl. 5 names st. 1 of čl. 8, which has one "
                "unnumbered paragraph; its words are deleted with the comma after them kept as the sentence's. 92/25 čl. 11 st. 4 names the "
                "old st. 5, now st. 6, and so its reference to the document of st. 4, now st. 5.",
                "Kept as printed: 30/20 čl. 1 closes the new čl. 7 st. 6 without a full stop; 'makoroekonomskog' (čl. 7 st. 11), 'definiranju i "
                "praćenju ostvarenja strategije i politika za upravljanja rizicima' (čl. 14 st. 2); in čl. 17 the new st. 3 leaves the references of "
                "the following paragraphs to st. 1 right, and 92/25 corrects the one in st. 6; the old st. 6 of čl. 17, now st. 7, cites čl. 13 and "
                "22 of the Smjernice of 2019.",
                "Not ingested: the Director's Smjernice za izvještavanje … o primjeni ICAAP-a i ILAAP-a u banci (čl. 19 st. 1), a separate act.",
                LAW, AMENDMENTS.format("30/20 and 92/25 as the only acts amending this decision, and none repealing it"),
            ],
        },
        "fbih-srep": {
            "slug": "odluka-o-postupku-supervizorskog-pregleda-i-procjene-banke",
            "title": "Odluka o postupku supervizorskog pregleda i procjene banke",
            "gazette": "Službene novine Federacije BiH 94/21, 101/24, 98/25",
            "published": {"issue": "94/21", "date": "2021-11-24", "source": TOC},
            "url": docs + "odluka_o_post_superviz_pregleda_i_procjene_banke_srep_bos_19_11_21_usvojeno_naV.pdf",
            "start": "Na osnovu člana 138. stav (3) Zakona o bankama",
            "end": "Broj: U.O.-67-02/21",
            "drop": [("ODLUKU", "Član 1.")],
            "join_also": ["Supervisory review and evaluation process - u daljem", "3) i neadekvatan (ocjena 4)."],
            "replace_lines": SREP_LINES,
            "mend": [("srednjenizak", "srednje-nizak", 2), ("srednjevisok", "srednje-visok", 2), ("ICAAPa", "ICAAP-a", 1)],
            "rating_tables": True,
            "layout": LAYOUT,
            "amendments": [
                {"act": "101/24", "file": "101-24.pdf",
                 "url": docs + "izmj_i_dop_odluke_o_post_superv_pregl_i_proc_bos_17_12_24_2iA.pdf"},
                {"act": "98/25", "file": "98-25.pdf", "url": docs + "2_odl_o_izm_i_dop_srep_16_12_25_za_uo_bos_R4R.pdf"},
            ],
            "also": [page + "odluka-o-postupku-supervizorskog-pregleda-i-procjene-banke-sluzbene-novine-federacije-bih-broj-9421"],
            "notes": [
                "Decision of 19 November 2021 (broj U.O.-67-02/21) under Zakon o bankama 27/17 čl. 138 st. 3; Službene novine Federacije BiH "
                "94/21 (24. 11. 2021); in force on the eighth day after publication (čl. 18). It ended the criteria for the internal ranking "
                "of banks 3/03, 6/03 (čl. 17 st. 1); the NSFR as a basic indicator applies from 31. 12. 2021 (čl. 17 st. 2). " + scope,
                source.format("page of the decision, PDFs /upload/docs/odluka_o_post_superviz_pregleda_i_procjene_banke_srep_bos_19_11_21_"
                              "usvojeno_naV.pdf, izmj_i_dop_odluke_o_post_superv_pregl_i_proc_bos_17_12_24_2iA.pdf and 2_odl_o_izm_i_dop_srep_"
                              "16_12_25_za_uo_bos_R4R.pdf"),
                NOT_OFFICIAL.format("the decisions on amendments U.O.-31-02/24 of 17 December 2024 (101/24, 20. 12. 2024) and U.O.-41-05/25 of 16 "
                                    "December 2025 (98/25, 24. 12. 2025; applied from the reports with the financial date 31. 12. 2025, one day "
                                    "before its entry into force), each in force on the eighth day after publication"),
                "Readings of the amendments: 98/25 čl. 1 st. 2 puts 'daljnjem' for 'daljem' in the whole text. 98/25 čl. 3 st. 2 deletes "
                "'koristeći podatke iz regulatornih izvješaja' (sic); the decision has 'izvještaja', and the comma before the words goes with "
                "them. 98/25 čl. 4 to 12 quote a few criteria with a comma or a full stop that the decision prints otherwise ('Srednje-nizak "
                "nivo prigovora klijenata,' closes with the mark the decision prints): the criterion meant is replaced whole. 98/25 čl. 8 "
                "numbers its paragraphs (1), (2), (4) …; the replaced čl. 10 st. 5 is the old st. 4. 98/25 čl. 12 st. 3 puts 'rizik likvidnosti i "
                "izvora finansiranja' for 'rizik za likvidnost i izvore finansiranja' at both places of čl. 14 st. 6, in the case each needs. "
                "98/25 čl. 12 st. 4 to 7 count the criteria of 'Nivo rizika' only.",
                "Kept as printed: 'kvalitativnih i kvalitativnih obilježja' (čl. 3 st. 1); 'alineja 4)' for the sub-item 4) of čl. 8 st. 1 tač. a; "
                "'srednje nizak' and 'srednje visok' without a hyphen in the tables of čl. 13 and 14; 'imaju srednji utjecaj na rizik likvidnosti su' "
                "(čl. 14); 'jednaka ili manja' (čl. 8 st. 2, 98/25); 'kao rezultate analize scenarija' (čl. 12 st. 3, 98/25); čl. 10 st. 7 'iz st. (1) do "
                "(5)', not adjusted to the new st. 4.",
                "The internal SREP Metodologija (čl. 1 st. 3) is not published and not ingested.",
                LAW, AMENDMENTS.format("101/24 and 98/25 as the only acts amending this decision, and none repealing it"),
            ],
        },
        "fbih-systemic-buffers": {
            "slug": "odluka-o-utvrdjivanju-dodatnih-kapitalnih-zahtjeva-i-mjera-za-ogranicavanje-sistemskih-rizika",
            "title": "Odluka o utvrđivanju dodatnih kapitalnih zahtjeva i mjera za ograničavanje sistemskih rizika",
            "gazette": "Službene novine Federacije BiH 98/23, 100/25",
            "published": {"issue": "98/23", "date": "2023-12-20", "source": TOC},
            "url": docs + "pb203_odluka_o_utvr_dod_kap_zah_15_12_23_za_uo_bos_jOs.pdf",
            "start": "Na osnovu čl. 27., 80. i 81. Zakona o bankama",
            "end": "Broj: U.O.-17-03/23",
            "drop": [("ODLUKU", "Član 1.")],
            "keep_lines": ["gdje je:", "r_{", "i = "],
            "replace_lines": BUFFER_LINES,
            "annexes": [("Prilog 1", "PRILOG 1 - Stopa SyRB za banke u FBiH", None)],
            "layout": LAYOUT,
            "amendments": [{"act": "100/25", "file": "100-25.pdf",
                            "url": docs + "3_izmj_odluke_o_utvr_kz_i_utvr_mjera_sist_zast_23_12_25_za_uo_bos_meT.pdf"}],
            "repealed": {"čl. 3": {"by": "100/25 čl. 1",
                                   "footnote": "U Odluci o utvrđivanju dodatnih kapitalnih zahtjeva i mjera za ograničavanje sistemskih rizika "
                                               "(„Službene novine Federacije BiH“, broj 98/23), član 3. se briše."}},
            "also": [page + "odluka-o-utvrdivanju-dodatnih-kapitalnih-zahtjeva-i-mjera-za-ogranicavanje-sistemskih-rizika-sluzbene-novine-"
                            "federacije-bih-broj-9823"],
            "notes": [
                "Decision of 15 December 2023 (broj U.O.-17-03/23) under Zakon o bankama 27/17 čl. 27, 80 and 81; Službene novine Federacije BiH "
                "98/23 (20. 12. 2023); in force on the eighth day after publication; the SyRB rate and the risk weights of čl. 4 apply from "
                "30. 6. 2024 (čl. 9 st. 1). It replaced the decision on special conditions for long-term non-purpose and replacement loans 81/17 "
                "(čl. 9 st. 2). " + scope,
                source.format("page of the decision, PDFs /upload/docs/pb203_odluka_o_utvr_dod_kap_zah_15_12_23_za_uo_bos_jOs.pdf and 3_izmj_"
                              "odluke_o_utvr_kz_i_utvr_mjera_sist_zast_23_12_25_za_uo_bos_meT.pdf"),
                NOT_OFFICIAL.format("the decision on an amendment U.O.-42-05/25 of 23 December 2025 (100/25, 31. 12. 2025; in force on the eighth "
                                    "day after publication), which deletes čl. 3 (the limits of 10 years and 50.000 KM on non-purpose and "
                                    "replacement loans to natural persons) without renumbering; the article's title is kept"),
                "Prilog 1, which čl. 6 st. 7 makes part of the decision, sets the rate and is an entry of its own. Its table leaves the values 5% "
                "and 65% themselves out ('<5%', '>5%', '<65%', '>65%').",
                "Kept as printed: 'državama člancima Evropske unije' for 'članicama' (čl. 6 st. 3 tač. c); 'zaštitni sloj za sistemski "
                "rizik ne smije se dovesti do nesrazmjernih nepovoljnih utjecaja' (čl. 6 st. 4); 'primijeni' for 'primjeni' (čl. 7).",
                "čl. 2 tač. d) to l) take terms from the Odluka o izračunavanju kapitala banke 98/23 and the Odluka o upravljanju kreditnim rizikom i "
                "utvrđivanju očekivanih kreditnih gubitaka, replaced since by 100/25 (corpus/fbih/).",
                LAW, AMENDMENTS.format("100/25 as the only act amending this decision, and none repealing it"),
            ],
        },
        "fbih-systemic-banks": {
            "slug": "odluka-o-nacinu-utvrdjivanja-sistemski-znacajne-banke-i-zastitnog-sloja-kapitala-za-sistemski-znacajnu-banku",
            "title": "Odluka o načinu utvrđivanja sistemski značajne banke i zaštitnog sloja kapitala za sistemski značajnu banku",
            "gazette": "Službene novine Federacije BiH 96/24",
            "published": {"issue": "96/24", "date": "2024-12-04", "source": TOC},
            "url": docs + "odluka_o_sistemski_znac_banke_26_11_24_bos_WpH.pdf",
            "start": "Na osnovu čl. 27. i 141. Zakona o bankama",
            "end": "Broj: U.O.-30-04/24",
            "drop": [("ODLUKU", "Član 1.")],
            "keep_lines": ["pri čemu je:"],
            "replace_lines": SYSTEMIC_LINES,
            "annexes": [("Prilog 1", "PRILOG 1 - Pregled pokazatelja koji se koriste za utvrđivanje sistemski značajne banke u FBiH", None)],
            "layout": LAYOUT,
            "amendments": [],
            "also": [page + "odluka-o-nacinu-utvrdivanja-sistemski-znacajne-banke-i-zastitnog-sloja-kapitala-za-sistemski-znacajnu-banku-"
                            "sluzbene-novine-federacije-bih-broj"],
            "notes": [
                "Decision of 26 November 2024 (broj U.O.-30-04/24) under Zakon o bankama 27/17 čl. 27 and 141; Službene novine Federacije BiH "
                "96/24 (4. 12. 2024); in force on the eighth day after publication, applied from 30. 6. 2025 (čl. 8). A decision of its own, not "
                "an amendment of the decision on systemic risks 98/23; čl. 5 st. 7 adds the two buffers together. " + scope,
                source.format("page of the decision, PDF /upload/docs/odluka_o_sistemski_znac_banke_26_11_24_bos_WpH.pdf"),
                "Kept as printed: 'kako si se dobili poeni' (čl. 3 st. 3 tač. c); 'definiranih u st. (1) ili (2) ovog člana' (čl. 4 st. 6); "
                "'dodatnih kapitalnih zahtjeva' in the genitive (čl. 7 st. 1 tač. b); the ranges of Tabela 2 up to 799, below the threshold of 800 "
                "points, for the banks named under čl. 4 st. 2 (čl. 5 st. 5).",
                "The list of systemically important banks of čl. 6 is published on the Agency's site once a year and is not part of the decision.",
                LAW, AMENDMENTS.format("the decision (96/24) and no act amending or repealing it"),
            ],
        },
        "fbih-banking-groups": {
            "slug": "odluka-o-zahtjevima-za-konsolidovanu-bankarsku-grupu",
            "title": "Odluka o zahtjevima za konsolidovanu bankarsku grupu",
            "gazette": "Službene novine Federacije BiH 81/17, 43/22, 55/24",
            "published": {"issue": "81/17", "date": "2017-10-20", "source": TOC},
            "url": old + "13_odluka_o_kons_zahtjevima_za_bank_grupu_bos.pdf",
            "start": "Na osnovu člana 5. stav (1) tačka h)",
            "end": "Broj: U.O.-08-14/17",
            "drop": [("ODLUKU", "Član 1.")],
            "join_also": ["89. do 92. Zakona", "Odluke o izračunavanju kapitala banaka, i, ako je primjenljivo"],
            "layout": LAYOUT,
            "amendments": [
                {"act": "43/22", "file": "43-22.pdf",
                 "url": docs + "1_odluka_o_izmj_i_dop_odluke_o_zahtj_za_konsolidovanu_30_05_22_bos_1Il.pdf"},
                {"act": "55/24", "file": "55-24.pdf", "url": docs + "odluka_o_izmj_odluke_o_kons_bank_grupi_10_07_24_final_bos_L8a.pdf"},
            ],
            "also": [page + "odluka-o-zahtjevima-za-konsolidovanu-bankarsku-grupubrsluzbene-novine-federacije-bih-br-8117"],
            "notes": [
                "Decision of 13 October 2017 (broj U.O.-08-14/17) under Zakon o bankama 27/17 čl. 161, 162 and 248; Službene novine Federacije BiH "
                "81/17 (20. 10. 2017); in force on the eighth day after publication (čl. 22). " + scope,
                source.format("page of the decision, PDFs /images/banke_podzakonski_2/13_odluka_o_kons_zahtjevima_za_bank_grupu_bos.pdf, /upload/"
                              "docs/1_odluka_o_izmj_i_dop_odluke_o_zahtj_za_konsolidovanu_30_05_22_bos_1Il.pdf and odluka_o_izmj_odluke_o_kons_"
                              "bank_grupi_10_07_24_final_bos_L8a.pdf"),
                NOT_OFFICIAL.format("the decisions on amendments U.O.-76-04/22 of 30 May 2022 (43/22, 3. 6. 2022) and U.O.-26-02/24 of 10 July 2024 "
                                    "(55/24, 17. 7. 2024), each in force on the eighth day after publication"),
                "Readings of the amendments: 43/22 čl. 1 st. 2 puts 'Zakon o računovodstvu i reviziji u Federaciji Bosne i Hercegovine' in the "
                "nominative after 'odredbe' (čl. 1 st. 3); kept as it stands there, and the comma after the words is the sentence's. 43/22 čl. 3 "
                "st. 2 adds 'bankarske' after the first 'na konsolidovanoj osnovi' of tač. a). 43/22 čl. 12 st. 2 adds its words at the end of "
                "čl. 12 st. 1, before the full stop. 43/22 čl. 16 prints 'koeficijenata pokrića likvidnosti' (sic). 55/24 čl. 1 names st. 1 of čl. 2, "
                "which has one unnumbered paragraph.",
                "Kept as printed: 'licima u posebnom odnosu sa bankom' (čl. 14 st. 2) beside 'u posebnom statusu' (title and st. 3), 'dužno je da … dostavljati' (čl. 6 st. 2), "
                "'likvidonosnim' (čl. 3 st. 3 tač. j); čl. 4 st. 6 'Podaci iz prethodne tačke' for the data of st. 5.",
                "The forms after the signature, which čl. 4 st. 6 makes part of the decision — Obrazac OKS 1 (Izvještaj o sastavu bankarske grupe), OKS 2 "
                "(Izvještaj o sastavu grupe društava) and OKS 3 (Podaci o članu bankarske grupe) — are empty tables to fill in and are not ingested; what "
                "they must contain is in čl. 4 st. 4 and 5. Read them in the Agency's PDF (pages 9 to 12).",
                "čl. 7 st. 9 still cites čl. 14 of the 'Odluke o izračunavanju kapitala banaka', and 55/24 adjusted only the references in čl. 2, 8, 10 and "
                "11 to the decision 98/23 (corpus/fbih/odluka-o-izracunavanju-kapitala-banke): a reference to check before relying on it.",
                LAW, AMENDMENTS.format("43/22 and 55/24 as the only acts amending this decision, and none repealing it"),
            ],
        },
    }
    return {key: {**common, **act} for key, act in out.items()}
