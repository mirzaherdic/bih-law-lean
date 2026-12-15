"""Tables and formulas of the FBiH Odluka o izračunavanju kapitala banke (Službene novine FBiH 98/23; MH-322).

The Agency's PDF (99 pages) sets 22 tables, several with merged cells, and its formulas in a symbol font whose glyphs the
text layer scatters over many lines, one letter or operator each (or drops: the formulas of čl. 41 st. 11 and čl. 132
st. 3 are pictures). Each table and formula was read on a pdf.js rendering of its page (pages 30, 32, 36, 38–42, 46, 47,
50, 61–63, 66–72, 80–86, 90) and is written here as banking_bylaws.py's "replace_lines" puts it into the text:

- a table row per line, its cells joined by " | ", the header row(s) first; a cell merged over several columns or rows is
  repeated in each column or row it spans; the lines of one cell (Tabela 17, Tabela 18) joined by a space;
- a formula on one line: a subscript after "_" and a superscript after "^", in braces ("C_{VA}", "E_{i}^{*}",
  "∑_{t=1}^{M}"); a fraction as "(numerator) / (denominator)"; a root as "√(…)";
- the symbols a formula's "gdje je:" list explains written the same way ("H_{C} = …"). In running sentences the text
  layer's flattened symbols are kept ("(CVA)", "(E*)", ",,Hfx“"), as printed but for the sub- and superscript.

Every word, number and symbol of a table or formula is as printed; only its layout changed. A replacement names the text
layer's lines it replaces (first line, or the line right after an anchor, and the number of lines), so a different PDF
stops the build.
"""

# The repeated header cells of Tabela 10 and 11.
_B = "Korektivni faktori za dužničke vrijednosne papire subjekata navedenih u članu 81. stavu (1) tački b) ove odluke"
_CD = "Korektivni faktori za dužničke vrijednosne papire subjekata navedenih u članu 81. stavu (1) tač. c) i d) ove odluke"
_P = ["period realizacije 20 dana (%)", "period realizacije 10 dana (%)", "period realizacije 5 dana (%)"]
_S10 = "Stepen kreditne kvalitete pridružen kreditnoj procjeni dužničkoga vrijednosnog papira"
_S11 = "Stepen kreditne kvalitete pridružen kreditnoj procjeni kratkoročnog dužničkog vrijednosnog papira"
_K = " s kratkoročnom kreditnom procjenom"
_RETAIL = ("(poslovi sa fizičkim licima i malim i srednjim preduzećima koji zadovoljavaju kriterije iz člana 63. ove odluke "
           "za kategoriju izloženosti prema stanovništvu)")
_DUZ = "Dužnički vrijednosni papiri kojima bi u skladu sa standardizovanim pristupom za kreditni rizik bio dodijeljen ponder rizika "


def row(*cells: str) -> str:
    return " | ".join(cells)


def _grade(caption: str, last: str, count: int, header: list[str], rows: list[list[str]], where: str) -> dict:
    return {"first": caption, "last": last, "count": count, "lines": [caption, row(*header)] + [row(*r) for r in rows],
            "why": f"{where}: the text layer gives the table's cells on {count - 1} lines; written a row per line, the "
                   "cells joined by ' | '."}


_GRADES = ["1", "2", "3", "4", "5", "6"]


def _weights(*w: str) -> list[str]:
    return [f"{x} %" for x in w]


TABLES_1_9 = [
    _grade("Tabela 1.", "Ponder rizika 0 %", 3, ["Stepen kreditne kvalitete"] + _GRADES,
           [["Ponder rizika"] + _weights("0", "20", "50", "100", "100", "150")], "čl. 54 st. 2, Tabela 1"),
    _grade("Tabela 2.", "Ponder rizika 20 %", 4, ["Stepen kreditne kvalitete dodijeljen centralnoj vladi"] + _GRADES,
           [["Ponder rizika"] + _weights("20", "50", "100", "100", "100", "150")], "čl. 56 st. 1, Tabela 2"),
    _grade("Tabela 3.", "Ponder rizika 20 %", 3, ["Stepen kreditne kvalitete"] + _GRADES,
           [["Ponder rizika"] + _weights("20", "50", "50", "100", "100", "150")], "čl. 60 st. 1, Tabela 3"),
    _grade("Tabela 4.", "Ponder rizika 20 %", 3, ["Stepen kreditne kvalitete"] + _GRADES,
           [["Ponder rizika"] + _weights("20", "20", "20", "50", "50", "150")], "čl. 60 st. 2, Tabela 4"),
    _grade("Tabela 5.", "Ponder rizika izloženosti", 4, ["Stepen kreditne kvalitete dodijeljen centralnoj vladi"] + _GRADES,
           [["Ponder rizika izloženosti"] + _weights("20", "50", "100", "100", "100", "150")], "čl. 61 st. 1, Tabela 5"),
    _grade("Tabela 6.", "Ponder rizika 20 %", 3, ["Stepen kreditne kvalitete"] + _GRADES,
           [["Ponder rizika"] + _weights("20", "50", "100", "100", "150", "150")], "čl. 62 st. 1, Tabela 6"),
    _grade("Tabela 7.", "Ponder rizika 10 %", 3, ["Stepen kreditne kvalitete"] + _GRADES,
           [["Ponder rizika"] + _weights("10", "20", "20", "50", "50", "100")], "čl. 67 st. 3, Tabela 7"),
    _grade("Tabela 8.", "Ponder rizika 20 %", 3, ["Stepen kreditne kvalitete"] + _GRADES,
           [["Ponder rizika"] + _weights("20", "50", "100", "150", "150", "150")], "čl. 68, Tabela 8"),
    _grade("Tabela 9.", "Ponder rizika 0 %", 3, ["MPOIP", "0", "1", "2", "3", "4", "5", "6", "7"],
           [["Ponder rizika"] + _weights("0", "0", "20", "50", "100", "100", "100", "150")], "čl. 74 st. 2, Tabela 9"),
]

T10_ROWS = [
    ["1", "≤ 1 godina", "0,707", "0,5", "0,354", "1,414", "1", "0,707"],
    ["1", "> 1 ≤ 5 godina", "2,828", "2", "1,414", "5,657", "4", "2,828"],
    ["1", "> 5 godina", "5,657", "4", "2,828", "11,314", "8", "5,657"],
    ["2-3", "≤ 1 godina", "1,414", "1", "0,707", "2,828", "2", "1,414"],
    ["2-3", "> 1 ≤ 5 godina", "4,243", "3", "2,121", "8,485", "6", "4,243"],
    ["2-3", "> 5 godina", "8,485", "6", "4,243", "16,971", "12", "8,485"],
    ["4", "≤ 1 godina", "21,213", "15", "10,607", "N/A", "N/A", "N/A"],
    ["4", "> 1 ≤ 5 godina", "21,213", "15", "10,607", "N/A", "N/A", "N/A"],
    ["4", "> 5 godina", "21,213", "15", "10,607", "N/A", "N/A", "N/A"],
]

T17_ROWS = [
    ["Korporativno finansiranje",
     "Usluge pokroviteljstva emisije (underwriting), odnosno prodaje finansijskih instrumenta uz obavezu otkupa. Usluge "
     "povezane sa pružanjem usluga pokroviteljstva emisije (underwriting), odnosno prodaje dužničkih ili vlasničkih "
     "instrumenata. Investicijsko savjetovanje. Poslovi savjetovanja društava u vezi sa strukturom kapitala, poslovnom "
     "strategijom i sličnim pitanjima, te davanje savjeta i pružanje usluga koje se odnose na spajanja i kupovinu "
     "društava. Poslovi investicijskog istraživanja i finansijske analize, kao i ostali oblici općih preporuka koje se "
     "odnose na transakcije sa finansijskim instrumentima.", "18 %"],
    ["Trgovanje i prodaja",
     "Trgovanje za svoj račun. Poslovi posredovanja pri sklapanju poslova na novčanom tržištu. Zaprimanje i prijenos "
     "naloga u vezi sa jednim ili više finansijskih instrumenata. Izvršavanje naloga za račun klijenata. Usluge "
     "pokroviteljstva emisije (underwriting), odnosno prodaje finansijskih instrumenata bez obaveze otkupa. Upravljanje "
     "multilateralnom trgovinskom platformom.", "18 %"],
    ["Brokerski poslovi sa stanovništvom " + _RETAIL,
     "Zaprimanje i prijenos naloga u vezi sa jednim ili više finansijskih instrumenata. Izvršavanje naloga za račun "
     "klijenta. Usluge pokroviteljstva emisije (underwriting), odnosno prodaje finansijskih instrumenata bez obaveze "
     "otkupa.", "12 %"],
    ["Poslovno bankarstvo",
     "Primanje depozita ili drugih povratnih sredstava. Kreditiranje. Finansijski lizing. Garancije i preuzete obaveze.",
     "15 %"],
    ["Poslovanje sa stanovništvom " + _RETAIL,
     "Primanje depozita ili drugih povratnih sredstava. Kreditiranje. Finansijski lizing. Garancije i preuzete obaveze.",
     "12 %"],
    ["Plaćanja i poravnanja/ namirenja",
     "Usluge platnog prometa. Izdavanje instrumenata plaćanja i upravljanje njima.", "18 %"],
    ["Agencijske usluge",
     "Deponovanje i administriranje finansijskih instrumenata za račun klijenata, uključujući i poslove skrbništva i s tim "
     "povezane usluge, kao što su upravljanje novčanim sredstvima, odnosno kolateralom.", "15 %"],
    ["Upravljanje imovinom",
     "Upravljanje portfolijima. Upravljanje investicijskim fondom Ostali oblici upravljanja imovinom.", "12 %"],
]

T19_ROWS = [
    ["Jedan", "0 ≤ 1 mjesec", "0 ≤ 1 mjesec", "0,00", "—"],
    ["Jedan", "> 1 ≤ 3 mjeseca", "> 1 ≤ 3 mjeseca", "0,20", "1,00"],
    ["Jedan", "> 3 ≤ 6 mjeseci", "> 3 ≤ 6 mjeseci", "0,40", "1,00"],
    ["Jedan", "> 6 ≤ 12 mjeseci", "> 6 ≤ 12 mjeseci", "0,70", "1,00"],
    ["Dva", "> 1 ≤ 2 godine", "> 1,0 ≤ 1,9 godina", "1,25", "0,90"],
    ["Dva", "> 2 ≤ 3 godine", "> 1,9 ≤ 2,8 godina", "1,75", "0,80"],
    ["Dva", "> 3 ≤ 4 godine", "> 2,8 ≤ 3,6 godina", "2,25", "0,75"],
    ["Tri", "> 4 ≤ 5 godina", "> 3,6 ≤ 4,3 godine", "2,75", "0,75"],
    ["Tri", "> 5 ≤ 7 godina", "> 4,3 ≤ 5,7 godina", "3,25", "0,70"],
    ["Tri", "> 7 ≤ 10 godina", "> 5,7 ≤ 7,3 godine", "3,75", "0,65"],
    ["Tri", "> 10 ≤ 15 godina", "> 7,3 ≤ 9,3 godine", "4,50", "0,60"],
    ["Tri", "> 15 ≤ 20 godina", "> 9,3 ≤ 10,6 godina", "5,25", "0,60"],
    ["Tri", "> 20 godina", "> 10,6 ≤ 12,0 godina", "6,00", "0,60"],
    ["Tri", "", "> 12,0 ≤ 20,0 godina", "8,00", "0,60"],
    ["Tri", "", "> 20 godina", "12,50", "0,60"],
]

MERGED = ("a header cell merged over several columns is repeated in each column it spans")

REPLACE = TABLES_1_9 + [
    {"after": "(11) Pored izračunavanja vrijednosti izloženosti za transakcije finansiranja", "last": "fer vrijednost "
     "vrijednosnih papira ili gotovine primljenih", "count": 6, "lines": [
         "E_{i}^{*} = max{0, E_{i} − C_{i}}",
         "pri čemu je:",
         "E_{i}^{*} = uvećanje;",
         "i = indeks koji označava transakciju;",
         "Ei = fer vrijednost vrijednosnih papira ili gotovine pozajmljenih drugoj ugovornoj strani u okviru transakcije "
         "„i“; i",
         "Ci = fer vrijednost vrijednosnih papira ili gotovine primljenih od druge ugovorne strane u okviru transakcije "
         "„i“."],
     "why": "čl. 41 st. 11: the formula 'E_{i}^{*} = max{0, E_{i} − C_{i}}' and the symbol 'E_{i}^{*}' of its list are "
            "pictures the text layer leaves out (read on page 30), and the list is broken over lines ('= uvećanje; i = "
            "indeks …', 'Ei =' apart from its text); written one entry per line. 'Ei' and 'Ci' in the list are printed "
            "so ('E' and an italic 'i' on the line)."},
    {"first": "Donja granica kvartila distribucije = ", "last": "gdje „Qn” označava", "count": 2, "lines": [
        "Donja granica kvartila distribucije = (Zahtjev za kombinovani zaštitni sloj x (Q_{n} -1)) / 4",
        "Gornja granica kvartila distribucije = (Zahtjev za kombinovani zaštitni slojx Q_{n}) / 4",
        "gdje „Q_{n}” označava redni broj odnosnog kvartila distribucije."],
     "why": "čl. 46 st. 6 tač. e: the two formulas are printed as fractions over 4 (the line above the 4 an underline of "
            "the numerator's first words), which the text layer puts on one line; written one per line, the numerator "
            "in parentheses; 'slojx' (no space before the 'x') as printed (page 32)."},
    {"first": "Vrijednost izloženosti = α ", "last": "RC – trošak zamjene", "count": 2, "lines": [
        "Vrijednost izloženosti = α · (RC + PFE)",
        "gdje je:",
        "RC – trošak zamjene izračunat u skladu sa stavom (3) ovog člana",
        "PFE – potencijalna buduća izloženost izračunato u skladu sa stavom (4) ovog člana",
        "α – 1,4"],
     "why": "čl. 51 st. 2: the formula and its list, printed a line each, are joined by the text layer; split as "
            "printed (page 36). The text layer's dot after 'α' is U+0387, canonically the middle dot U+00B7 written "
            "here."},
    {"first": "RC = max{CMV,0} pri čemu je:", "last": "RC = max{CMV,0}", "count": 1, "lines": [
        "RC = max{CMV,0}", "pri čemu je:"],
     "why": "čl. 51 st. 3: the formula and 'pri čemu je:', printed on two lines, joined by the text layer; split."},
    {"after": "(2) Prilikom izračunavanja vrijednosti kolaterala korigovane korektivnim faktorom", "last": "Hfx = "
     "korektivni faktor za valutnu", "count": 13, "lines": [
         "C_{VA} = C · (1 − H_{C} − H_{fx})",
         "gdje je:",
         "C = vrijednost kolaterala;",
         "H_{C} = korektivni faktor za kolateral, izračunat u skladu s čl. 93. i 95. ove odluke;",
         "H_{fx} = korektivni faktor za valutnu neusklađenost, izračunat u skladu s čl. 93. i 95. ove odluke."],
     "why": "čl. 92 st. 2: formula 'C_{VA} = C · (1 − H_{C} − H_{fx})' (page 61), scattered by the text layer over ten "
            "lines."},
    {"after": "(3) Prilikom izračunavanja vrijednosti izloženosti korigovane korektivnim faktorom", "last": "HE = "
     "korektivni faktor za izloženosti", "count": 9, "lines": [
         "E_{VA} = E · (1 + H_{E})",
         "gdje je:",
         "E = vrijednost izloženosti koja bi bila utvrđena prema dijelu odluke koji se odnosi na izračunavanje kapitalnih "
         "zahtjeva za kreditni rizik prema standardizovanom pristupu, da izloženost nije osigurana kolateralom;",
         "H_{E} = korektivni faktor za izloženosti, izračunat u skladu s čl. 93. i 95. ove odluke."],
     "why": "čl. 92 st. 3: formula 'E_{VA} = E · (1 + H_{E})' (page 61), scattered over seven lines."},
    {"after": "(5) Banka je dužna izračunavati potpuno prilagođenu vrijednost izloženosti (E*)", "last": "100. do 102. "
     "ove odluke.", "count": 11, "lines": [
         "E^{*} = max{0, E_{VA} − C_{VAM}}",
         "gdje je:",
         "E_{VA} = vrijednost izloženosti korigovana korektivnim faktorom, izračunata u skladu sa stavom (3) ovog člana;",
         "C_{VAM} = C_{VA} koja je dodatno prilagođena za bilo koju ročnu neusklađenost u skladu s čl. 100. do 102. ove "
         "odluke."],
     "why": "čl. 92 st. 5: formula 'E^{*} = max{0, E_{VA} − C_{VAM}}' (page 61), scattered over seven lines; the list's "
            "second entry, broken at 'čl.', joined."},
    {"after": "(6) Ako se kolateral sastoji od većeg broja priznatih stavki", "last": "Hi = korektivni faktor", "count": 10,
     "lines": [
         "H = ∑_{i} a_{i}H_{i}",
         "gdje je:",
         "a_{i} = udio vrijednosti pojedine priznate stavke „i“ u ukupnoj vrijednosti kolaterala;",
         "H_{i} = korektivni faktor primjenjiv na priznatu stavku „i“."],
     "why": "čl. 92 st. 6: formula 'H = ∑_{i} a_{i}H_{i}' (page 61), scattered over eight lines."},
    {"first": "Tabela 10.", "last": "> 5 godina 21,213", "count": 23, "lines": [
        "Tabela 10.",
        row(_S10, "Preostali rok do dospijeća", _B, _B, _B, _CD, _CD, _CD),
        row(_S10, "Preostali rok do dospijeća", *_P, *_P)] + [row(*r) for r in T10_ROWS],
     "why": "čl. 93 st. 1, Tabela 10 (pages 61–62): the text layer gives the header cells line by line and breaks rows; "
            "written a row per line, the cells joined by ' | '. The header has two rows: " + MERGED + "; the cells "
            "under 'Stepen kreditne kvalitete …' and 'Preostali rok do dospijeća', empty in the second header row, "
            "repeat those titles; the credit quality step, printed only on the first row of its three, is repeated on "
            "each."},
    {"first": "Tabela 11.", "last": "2-3 1,414 1 0,707", "count": 12, "lines": [
        "Tabela 11.",
        row(_S11, _B + "," + _K, _B + "," + _K, _B + "," + _K, _CD + "," + _K, _CD + "," + _K, _CD + "," + _K),
        row(_S11, *_P, *_P),
        row("1", "0,707", "0,5", "0,354", "1,414", "1", "0,707"),
        row("2-3", "1,414", "1", "0,707", "2,828", "2", "1,414")],
     "why": "čl. 93 st. 1, Tabela 11 (page 62): two header rows, " + MERGED + "; the cell under 'Stepen kreditne "
            "kvalitete …', empty in the second header row, repeats it."},
    {"first": "Tabela 12.", "last": "Zlato 21,213", "count": 11, "lines": [
        "Tabela 12.",
        row("Ostali kolaterali ili vrste izloženosti", *_P),
        row("Dionice uključene u glavni berzanski indeks i konvertibilne obveznice uključene u glavni berzanski indeks",
            "21,213", "15", "10,607"),
        row("Ostale dionice ili konvertibilne obveznice kojima se trguje na priznatoj berzi", "35,355", "25", "17,678"),
        row("Gotovina", "0", "0", "0"),
        row("Zlato", "21,213", "15", "10,607")],
     "why": "čl. 93 st. 1, Tabela 12 (page 62): the title row 'Ostali kolaterali ili vrste izloženosti', printed across "
            "the table above an empty first header cell, is written as the first column's header."},
    {"first": "Tabela 13.", "last": "11,314 8 5,657", "count": 4, "lines": [
        "Tabela 13.", "Korektivni faktori za valutnu neusklađenost", row(*_P), row("11,314", "8", "5,657")],
     "why": "čl. 93 st. 1, Tabela 13 (pages 62–63): its title row kept on its own line, header and values a row each."},
    {"after": "Korektivni faktori navedeni u članu 93. ove odluke su korektivni faktori", "last": "TM = period "
     "realizacije", "count": 17, "lines": [
         "H = H_{M} · √((N_{R} + (T_{M} − 1)) / T_{M})",
         "gdje je:",
         "H = korektivni faktor koji će se primijeniti;",
         "H_{M} = korektivni faktor u slučaju dnevne revalorizacije;",
         "N_{R} = stvarni broj radnih dana između revalorizacija;",
         "T_{M} = period realizacije za tu vrstu transakcije."],
     "why": "čl. 94: formula 'H = H_{M} · √((N_{R} + (T_{M} − 1)) / T_{M})' (the root over the fraction; page 63), "
            "scattered over twelve lines."},
    {"after": "(2) Kada je nematerijalna kreditna zaštita nominovana u valuti različitoj", "last": "Hfx= korektivni",
     "count": 11, "lines": [
         "G^{*} = G · (1 − H_{fx})",
         "gdje je:",
         "G^{*} = iznos kreditne zaštite prilagođen za valutni rizik,",
         "G = nominalni iznos kreditne zaštite;",
         "H_{fx}= korektivni faktor za bilo koju valutnu neusklađenost između kreditne zaštite i odnosne obaveze određen "
         "u skladu sa stavom (3) ovog člana."],
     "why": "čl. 98 st. 2: formula 'G^{*} = G · (1 − H_{fx})' (page 66), scattered over eight lines; the list split a "
            "line per entry as printed."},
    {"after": "(1) Za potrebe člana 53. stava (3) ove odluke banka je dužna izračunavati iznose", "last": "GA = iznos "
     "zaštite", "count": 16, "lines": [
         "max{0, E − G_{A}} · r + G_{A} · g",
         "gdje je:",
         "E = vrijednost izloženosti u skladu sa članom 49. ove odluke. U tu svrhu vrijednost izloženosti vanbilansne "
         "stavke navedene u Prilogu I odluke jednaka je 100% vrijednosti stavke, a ne vrijednosti izloženosti iz člana "
         "49. stava (1) ove odluke;",
         "G_{A} = iznos zaštite od kreditnog rizika izračunat na osnovu člana 98. stava (2) ove odluke (G^{*}), dodatno "
         "prilagođen za bilo koju ročnu neusklađenost na način propisan u dijelu odluke koji se odnosi na ročne "
         "neusklađenosti;",
         "r = ponder rizika za izloženosti prema dužniku u skladu sa dijelom odluke koji se odnosi na izračunavanje "
         "kapitalnih zahtjeva za kreditni rizik prema standardizovanom pristupu;",
         "g = ponder rizika za izloženosti prema pružaocu zaštite u skladu sa dijelom odluke koji se odnosi na "
         "izračunavanje kapitalnih zahtjeva za kreditni rizik prema standardizovanom pristupu."],
     "why": "čl. 99 st. 1: formula 'max{0, E − G_{A}} · r + G_{A} · g' (page 66), scattered over fourteen lines; the "
            "list split a line per entry as printed."},
    {"after": "(2) Za transakcije na koje se primjenjuje materijalna kreditna zaštita u skladu sa složenom", "last":
     "T = preostali broj godina", "count": 14, "lines": [
         "C_{VAM} = C_{VA} · (t − t^{*}) / (T − t^{*})",
         "gdje je:",
         "C_{VA} = vrijednost kolaterala korigovana korektivnim faktorom iz člana 92. stava (2) ove odluke ili iznos "
         "izloženosti, zavisno od toga šta je niže;",
         "t = preostali broj godina do datuma dospijeća kreditne zaštite izračunat u skladu sa članom 101. ove odluke "
         "ili vrijednost T, zavisno od toga šta je niže;",
         "T = preostali broj godina do datuma dospijeća izloženosti izračunat u skladu sa članom 101. ove odluke ili pet "
         "godina, zavisno od toga što je niže;",
         "t^{*} = 0,25."],
     "why": "čl. 102 st. 2: formula 'C_{VAM} = C_{VA} · (t − t^{*}) / (T − t^{*})' (page 67), scattered over eleven "
            "lines; the list split a line per entry as printed."},
    {"after": "(3) Za transakcije na koje se primjenjuje nematerijalna kreditna zaštita banka je dužna", "last":
     "T = preostali broj godina", "count": 14, "lines": [
         "G_{A} = G^{*} · (t − t^{*}) / (T − t^{*})",
         "gdje je:",
         "G_{A}= G^{*} prilagođen za bilo koju ročnu neusklađenost;",
         "G^{*} = iznos zaštite prilagođene za bilo koju valutnu neusklađenost;",
         "t = preostali broj godina do datuma dospijeća kreditne zaštite izračunat u skladu sa članom 101. ove odluke "
         "ili vrijednost T, zavisno od toga šta je niže;",
         "T = preostali broj godina do datuma dospijeća izloženosti izračunat u skladu sa članom 101. ove odluke ili pet "
         "godina, zavisno od toga šta je niže;",
         "t^{*} = 0,25."],
     "why": "čl. 102 st. 3: formula 'G_{A} = G^{*} · (t − t^{*}) / (T − t^{*})' (page 68), scattered over ten lines; the "
            "list split a line per entry as printed."},
    {"first": "Tabela 14.", "last": "Broj radnih dana nakon datuma namirenja", "count": 2, "lines": [
        "Tabela 14.", row("Broj radnih dana nakon datuma namirenja", "(%)"), row("5 – 15", "12"), row("16 – 30", "50"),
        row("31 – 45", "75"), row("46 ili više", "100")],
     "why": "čl. 103 st. 3, Tabela 14 (page 68): the text layer puts the whole table on one line."},
    {"first": "Tabela 15.", "last": "Tretirati kao izloženost ponderisanu", "count": 10, "lines": [
        "Tabela 15.",
        row("Kolona 1", "Kolona 2", "Kolona 3", "Kolona 4"),
        row("Tip transakcije", "Do prvog ugovorenog plaćanja ili isporuke",
            "Od prvog ugovorenog plaćanja ili isporuke do četiri dana nakon ugovorenog plaćanja ili isporuke",
            "Od 5 radnih dana od drugog ugovorenog plaćanja ili isporuke do zaključenja transakcije"),
        row("Slobodna isporuka", "Nema kapitalnog zahtjeva", "Tretirati kao izloženost",
            "Tretirati kao izloženost ponderisanu ponderom 1250%")],
     "why": "čl. 104 st. 1, Tabela 15 (pages 68–69): the text layer gives the cells line by line and puts the last word "
            "of column 3's header, 'isporuke' (printed on page 69), at the end of column 4's; written a row per line "
            "with that word in its cell."},
    {"first": "Tabela 17.", "last": "12 %", "at_count": True, "count": 47, "lines": [
        "Tabela 17.", row("Poslovne linije", "Popis aktivnosti", "Postotak (beta faktor)")]
     + [row(*r) for r in T17_ROWS],
     "why": "čl. 110 st. 4, Tabela 17 (pages 71–72): the text layer gives each activity of a cell on its own line and "
            "the percentage apart; written a business line per line, the cell's activities (each printed on its own "
            "line in the cell) joined by a space."},
    {"first": "Tabela 18.", "last": "12,00%", "count": 9, "lines": [
        "Tabela 18.", row("Kategorije", "Kapitalni zahtjev za specifični rizik"),
        row(_DUZ + "0%", "0%"),
        row(_DUZ + "20% ili 50% i druge kvalificirane stavke iz stava (4) ovog člana",
            "0,25% (preostali rok do konačnog dospijeća najviše 6 mjeseci) 1,00% (preostali rok do konačnog dospijeća od "
            "6 do 24 mjeseca) 1,60% (preostali rok do konačnog dospijeća više od 24 mjeseca)"),
        row(_DUZ + "100%", "8,00%"),
        row(_DUZ + "150 %", "12,00%")],
     "why": "čl. 129 st. 1, Tabela 18 (pages 80–81): the text layer shifts the first value ('0%') to the start of the "
            "next row; written a row per line, the three rates of the second row (printed on lines of one cell) "
            "joined by a space."},
    {"first": "Tabela 19.", "last": "Jedan 0 ≤ 1 mjesec", "count": 4, "lines": [
        "Tabela 19.",
        row("Zona", "Razred dospijeća", "Razred dospijeća", "Ponder (u %)", "Pretpostavljena promjena kamatne stope (u %)"),
        row("Zona", "Kupon od 3% ili više", "Kupon manji od 3%", "Ponder (u %)",
            "Pretpostavljena promjena kamatne stope (u %)")] + [row(*r) for r in T19_ROWS],
     "why": "čl. 131 st. 4, Tabela 19 (page 82): the text layer puts all 15 rows on one line; written a row per line. "
            "Two header rows ('Razred dospijeća' over the two coupon columns), merged cells repeated in each row or "
            "column they span; the zone ('Jedan', 'Dva', 'Tri'), printed once per zone, repeated on each row; the "
            "two last rows have no entry in the first coupon column (empty cell)."},
    {"after": "(3) Banka zatim izračunava modifikovano trajanje svakoga dužničkog instrumenta", "last": "M = ukupno "
     "dospijeće.", "count": 34, "lines": [
         "modifikovano trajanje = D / (1 + R)",
         "gdje je:",
         "D =trajanje izračunato u skladu sa sljedećom formulom:",
         "D = (∑_{t=1}^{M} t · C_{t} / (1 + R)^{t}) / (∑_{t=1}^{M} C_{t} / (1 + R)^{t})",
         "gdje je:",
         "R = prinos do dospijeća;",
         "C_{t} = gotovinsko plaćanje u vremenu t;",
         "M = ukupno dospijeće."],
     "why": "čl. 132 st. 3: the formula 'modifikovano trajanje = D / (1 + R)' is a picture the text layer leaves out, "
            "and the formula for D, a fraction of two sums, is scattered over 28 lines (page 83); both written on one "
            "line each."},
    {"first": "Tabela 20.", "last": "Jedan > 0 ≤ 1,0", "count": 5, "lines": [
        "Tabela 20.", row("Zona", "Modifikovano trajanje (u godinama)", "Pretpostavljena promjena kamatne stope u %"),
        row("Jedan", "> 0 ≤ 1,0", "1,0"), row("Dva", "> 1,0 ≤ 3,6", "0,85"), row("Tri", "> 3,6", "0,7")],
     "why": "čl. 132 st. 4, Tabela 20 (page 84): the text layer gives the header line by line and the rows on one line."},
    {"first": "Tabela 21.", "last": "nakon radnog dana 5", "count": 4, "lines": [
        "Tabela 21.", row("radni dan 0", "100%"), row("radni dan 1", "90%"), row("radni dani 2 do 3", "75%"),
        row("radni dan 4", "50%"), row("radni dan 5", "25%"), row("nakon radnog dana 5", "0%")],
     "why": "čl. 137 st. 1, Tabela 21 (pages 85–86): the text layer puts several rows on a line."},
    {"first": "Tabela 22.", "last": "> 3 godine 1,50", "count": 9, "lines": [
        "Tabela 22.", row("Razred dospijeća", "Stopa razlike (%)"), row("0 ≤ 1 mjesec", "1,50"),
        row("> 1 mjesec ≤ 3 mjeseca", "1,50"), row("> 3 mjeseca ≤ 6 mjeseci", "1,50"),
        row("> 6 mjeseci ≤ 12 mjeseci", "1,50"), row("> 1 godina ≤ 2 godine", "1,50"),
        row("> 2 godine ≤ 3 godine", "1,50"), row("> 3 godine", "1,50")],
     "why": "čl. 148 st. 1, Tabela 22 (page 90): cells joined by ' | '."},
]

# Lines starting with a lower-case letter that are their own line in the PDF (a formula's "gdje je:", an entry of its
# list), not the end of the line above.
KEEP_LINES = ["gdje je:", "pri čemu je:", "i = indeks", "α – 1,4", "gdje „Q_{n}”", "a_{i} = udio", "r = ponder",
              "g = ponder", "t = preostali", "t^{*} = 0,25.", "modifikovano trajanje = ", "max{0, E − G_{A}}"]
