"""Tables and formulas of the RS Одлука о израчунавању капитала банака (Službeni glasnik Republike Srpske 6/24; MH-323).

The Agency's PDF (95 pages) sets 22 tables, several with merged cells, and its formulas partly in a math font (𝐻, 𝑎𝑖, 𝐶𝑉𝐴𝑀,
∑, √) whose glyphs the text layer scatters over several lines, partly in the text font with sub- and superscripts the text
layer flattens ("CVA", "Hfx", "GA"). Each table and formula was read on a pdf.js rendering of its page (pages 29, 31, 35,
37, 38, 40, 41, 44, 45, 49, 59–61, 63–66, 68, 69, 77, 79–81, 86) and is written here as banking_bylaws.py's
"replace_lines" puts it into the text, with the conventions of scripts/corpus/fbih_capital.py (MH-322):

- a table row per line, its cells joined by " | ", the header row(s) first; a cell merged over several columns or rows is
  repeated in each column or row it spans; an empty cell is left empty; the lines of one cell (Табела 17, Табела 18)
  joined by a space;
- a formula on one line: a subscript after "_" and a superscript after "^", in braces ("C_{VA}", "H_{fx}", "t^{∗}",
  "∑_{t=1}^{M}"); a fraction as "(numerator) / (denominator)"; a root as "√(…)"; the math font's letters as plain Latin
  ones;
- a formula's "гдје је:" list an entry per line, as printed (the text layer runs the entries into one line).

Every word, number and symbol is as printed; only the layout changed (and the math font's letters). A replacement names
the text layer's lines it replaces (first line, or the line right after an anchor, and the number of lines), so a
different PDF stops the build.
"""


def row(*cells: str) -> str:
    return " | ".join(cells)


_GRADES = ["1", "2", "3", "4", "5", "6"]
_S = "Степен кредитног квалитета"
_SG = "Степен кредитног квалитета додијељен централној влади"
_P = ["период реализације 20 дана (%)", "период реализације 10 дана (%)", "период реализације 5 дана (%)"]
_S10 = "Степен кредитног квалитета придружен кредитној процјени дужничке хартије од вриједности"
_S11 = "Степен кредитног квалитета придружен кредитној процјени краткорочне дужничке хартије од вриједности"
_B = "Корективни фактори за дужничке хартије од вриједности субјеката наведених у члану 81. став 1. тачка 2. ове одлуке"
_CD = "Корективни фактори за дужничке хартије од вриједности субјеката наведених у члану 81. став 1. т. 3. и 4. ове одлуке"
_K = " са краткорочном кредитном процјеном"
_DUZ = ("Дужничке хартије од вриједности којима би у складу са стандардизованим приступом за кредитни ризик био додијељен "
        "пондер ризика ")
_RETAIL = ("(послови са физичким лицима и малим и средњим предузећима која задовољавају критеријуме из члана 63. ове одлуке "
           "за категорију изложености према становништву)")
MERGED = "a header cell merged over several columns is repeated in each column it spans"


def _grade(n: int, header: list[str], weights: list[str], where: str, page: int) -> dict:
    """Табела 1–9: the caption, then the header row and the risk weights; the text layer gives a row per line, the
    header cell of Табела 2 and 5 (two lines in its cell) on a line of its own."""
    count = 4 if header[0] == _SG else 3
    return {"first": f"Табела {n}", "exact": True, "last": "Пондер ризика", "count": count,
            "lines": [f"Табела {n}", row(*header), row("Пондер ризика", *weights)],
            "why": f"{where}, Табела {n} (page {page}): the text layer gives each row on one line, the cells joined by "
                   "spaces; written with the cells joined by ' | '."}


TABLES_1_9 = [
    _grade(1, [_S] + _GRADES, ["0%", "20%", "50%", "100%", "100%", "150%"], "čl. 54 st. 2", 37),
    _grade(2, [_SG] + _GRADES, ["20%", "50%", "100%", "100%", "100%", "150%"], "čl. 56 st. 1", 38),
    _grade(3, [_S] + _GRADES, ["20%", "50%", "50%", "100%", "100%", "150%"], "čl. 60 st. 1", 40),
    _grade(4, [_S] + _GRADES, ["20%", "20%", "20%", "50%", "50%", "150%"], "čl. 60 st. 2", 40),
    _grade(5, [_SG] + _GRADES, ["20%", "50%", "100%", "100%", "100%", "150%"], "čl. 61 st. 1", 40),
    _grade(6, [_S] + _GRADES, ["20%", "50%", "100%", "100%", "150%", "150%"], "čl. 62 st. 1", 41),
    _grade(7, [_S] + _GRADES, ["10%", "20%", "20%", "50%", "50%", "100%"], "čl. 67 st. 3", 44),
    _grade(8, [_S] + _GRADES, ["20%", "50%", "100%", "150%", "150%", "150%"], "čl. 68", 45),
    _grade(9, ["МПОИП", "0", "1", "2", "3", "4", "5", "6", "7"],
           ["0%", "0%", "20%", "50%", "100%", "100%", "100%", "150%"], "čl. 74 st. 2", 49),
]

T10_ROWS = [
    ["1", "≤ 1 године", "0,707", "0,5", "0,354", "1,414", "1", "0,707"],
    ["1", "> 1 ≤ 5 година", "2,828", "2", "1,414", "5,657", "4", "2,828"],
    ["1", "> 5 година", "5,657", "4", "2,828", "11,314", "8", "5,657"],
    ["2-3", "≤ 1 године", "1,414", "1", "0,707", "2,828", "2", "1,414"],
    ["2-3", "> 1 ≤ 5 година", "4,243", "3", "2,121", "8,485", "6", "4,243"],
    ["2-3", "> 5 година", "8,485", "6", "4,243", "16,971", "12", "8,485"],
    ["4", "≤ 1 године", "21,213", "15", "10,607", "N/A", "N/A", "N/A"],
    ["4", "> 1 ≤ 5 година", "21,213", "15", "10,607", "N/A", "N/A", "N/A"],
    ["4", "> 5 година", "21,213", "15", "10,607", "N/A", "N/A", "N/A"],
]

T17_ROWS = [
    ["Корпоративно финансирање",
     "Услуге покровитељства емисије (енгл. underwriting). Услуге повезане са пружањем услуга покровитељства емисије. "
     "Инвестиционо савјетовање. Послови савјетовања друштава у вези са структуром капитала, пословном стратегијом и "
     "сличним питањима, те давање савјета и пружање услуга које се односе на спајање и куповину привредних друштава. "
     "Послови инвестиционог истраживања и финансијске анализе, као и остали облици општих препорука које се односе на "
     "трансакције са финансијским инструментима.", "18%"],
    ["Трговање и продаја",
     "Трговање за свој рачун. Послови посредовања при склапању послова на новчаном тржишту. Запримање и пренос налога у "
     "вези са једним или више финансијских инструмената. Извршавање налога за рачун клијената. Услуге покровитељства "
     "емисије без обавезе откупа. Управљање мултилатералном трговинском платформом.", "18%"],
    ["Брокерски послови са становништвом " + _RETAIL,
     "Запримање и пренос налога у вези са једним или више финансијских инструмената. Извршавање налога за рачун "
     "клијента. Услуге покровитељства емисије без обавезе откупа.", "12%"],
    ["Пословно банкарство",
     "Примање депозита или других повратних средстава. Кредитирање. Финансијски лизинг. Гаранције и преузете обaвезе.",
     "15 %"],
    ["Пословање са становништвом " + _RETAIL,
     "Примање депозита или других повратних средстава. Кредитирање. Финансијски лизинг. Гаранције и преузете обaвезе.",
     "12%"],
    ["Плаћања и поравнања", "Услуге платног промета. Издавање инструмената плаћања и управљање њима.", "18%"],
    ["Агентске услуге",
     "Депоновање и администрирање финансијских инструмената за рачун клијената, укључујући и агентске послове и с тим "
     "повезане услуге, као што су управљање новчаним средствима, односно колатералом.", "15%"],
    ["Управљање имовином", "Управљање портфолиом. Управљање инвестиционим фондом. Остали облици управљања имовином.",
     "12%"],
]

T19_ROWS = [
    ["Један", "0 ≤ 1 мјесец", "0 ≤ 1 мјесец", "0,00", "-"],
    ["Један", "> 1 ≤ 3 мјесецa", "> 1 ≤ 3 мјесецa", "0,20", "1,00"],
    ["Један", "> 3 ≤ 6 мјесеци", "> 3 ≤ 6 мјесеци", "0,40", "1,00"],
    ["Један", "> 6 ≤ 12 мјесеци", "> 6 ≤ 12 мјесеци", "0,70", "1,00"],
    ["Два", "> 1 ≤ 2 године", "> 1,0 ≤ 1,9 година", "1,25", "0,90"],
    ["Два", "> 2 ≤ 3 године", "> 1,9 ≤ 2,8 година", "1,75", "0,80"],
    ["Два", "> 3 ≤ 4 године", "> 2,8 ≤ 3,6 година", "2,25", "0,75"],
    ["Три", "> 4 ≤ 5 година", "> 3,6 ≤ 4,3 године", "2,75", "0,75"],
    ["Три", "> 5 ≤ 7 година", "> 4,3 ≤ 5,7 година", "3,25", "0,70"],
    ["Три", "> 7 ≤ 10 година", "> 5,7 ≤ 7,3 године", "3,75", "0,65"],
    ["Три", "> 10 ≤ 15 година", "> 7,3 ≤ 9,3 године", "4,50", "0,60"],
    ["Три", "> 15 ≤ 20 година", "> 9,3 ≤ 10,6 година", "5,25", "0,60"],
    ["Три", "> 20 година", "> 10,6 ≤ 12,0 година", "6,00", "0,60"],
    ["Три", "", "> 12,0 ≤ 20,0 година", "8,00", "0,60"],
    ["Три", "", "> 20 година", "12,50", "0,60"],
]

_T_LIST = ("t = преостали број година до датума доспијећа кредитне заштите израчунат у складу са чланом 101. ове одлуке "
           "или вриједност Т, зависно од тога шта је ниже,")

FORMULAS = [
    {"first": "Е𝑖∗ = max", "last": "𝐶𝑖 – фер вриједност", "count": 4, "lines": [
        "Е_{i}^{*} = max {0, E_{i} − C_{i})}",
        "гдје је:",
        "E_{i} – фер вриједност хартије од вриједности или новца позајмљеног другој уговорној страни по трансакцији i,",
        "C_{i} – фер вриједност примљеног новца или хартије од вриједности од друге уговорне стране по трансакцији i."],
     "why": "čl. 41 st. 11: the formula 'Е_{i}^{*} = max {0, E_{i} − C_{i})}' and the symbols of its list are set in a "
            "math font (page 29); written with '_' and '^'. As printed: the formula's first letter is a Cyrillic 'Е' in "
            "the text layer (an upright E on the page, kept), and a ')' stands before the closing '}'."},
    {"first": "Захтјев за комбиновани заштитни слој Доња граница", "last": "Захтјев за комбиновани заштитни слој Горња",
     "count": 2, "lines": [
         "Доња граница квартила дистрибуције = (Захтјев за комбиновани заштитни слој) / 4 x (Qn-1)",
         "Горња граница квартила дистрибуције = (Захтјев за комбиновани заштитни слој) / 4 x (Qn)",
         "гдје \"Qn\" означава редни број односног квартила дистрибуције."],
     "why": "čl. 46 st. 6 tač. 5: the two formulas are fractions over 4, multiplied by '(Qn-1)' and '(Qn)', which the "
            "text layer flattens, the numerator first (page 31); written one per line, the numerator in parentheses, "
            "and the closing 'гдје \"Qn\" …', printed on its own line, split off."},
    {"first": "Вриједност изложености = 1,4 ", "last": "RC = трошак замјене израчунат", "count": 2,
     "lines": [
         "Вриједност изложености = 1,4 · (RC + PFE)",
         "гдје је:",
         "RC = трошак замјене израчунат у складу са ставом 3. овог члана,",
         "PFE = потенцијална будућа изложеност израчуната у складу са ставом 4. овог члана."],
     "why": "čl. 51 st. 2: the formula, 'гдје је:' and the two entries of its list, printed a line each (page 35), are "
            "run together by the text layer; split as printed. The text layer's dot after '1,4' is U+0387, canonically "
            "the middle dot U+00B7 written here."},
    {"first": "RC = max {CMV, 0} гдје је:", "last": "RC = трошак замјене, CMV", "count": 2, "lines": [
        "RC = max {CMV, 0}",
        "гдје је:",
        "RC = трошак замјене,",
        "CMV = садашња тржишна вриједност."],
     "why": "čl. 51 st. 3: formula and list run together by the text layer; split as printed (page 35)."},
    {"first": "CVA = C · (1 – HC – Hfx) гдје је:", "last": "C = вриједност колатерала, HC", "count": 2, "lines": [
        "C_{VA} = C · (1 – H_{C} – H_{fx})",
        "гдје је:",
        "C = вриједност колатерала,",
        "H_{C} = корективни фактор за колатерал, израчунат у складу са чл. 93. и 95. ове одлуке,",
        "H_{fx} = корективни фактор за девизну неусклађеност, израчунат у складу са чл. 93. и 95. ове одлуке."],
     "why": "čl. 92 st. 2: formula 'C_{VA} = C · (1 – H_{C} – H_{fx})' (page 59), its subscripts flattened and its list "
            "run together by the text layer; written with '_' and split as printed."},
    {"first": "EVA = E · (1 + HE),", "last": "E = вриједност изложености која би била", "count": 3, "lines": [
        "E_{VA} = E · (1 + H_{E}),",
        "гдје је:",
        "E = вриједност изложености која би била утврђена према дијелу ове одлуке који се односи на израчунавање "
        "капиталних захтјева за кредитни ризик, да изложеност није обезбијеђена колатералом,",
        "H_{E} = корективни фактор за изложености израчунат у складу са чл. 93. и 95. ове одлуке."],
     "why": "čl. 92 st. 3: formula 'E_{VA} = E · (1 + H_{E})' (page 59); subscripts written with '_', the list split as "
            "printed."},
    {"first": "E* = max {0, EVA - CVAM}, гдје је:", "last": "100-102. ове одлуке.", "count": 3, "lines": [
        "E* = max {0, E_{VA} - C_{VAM}},",
        "гдје је:",
        "E_{VA} = вриједност изложености коригована корективним фактором, израчуната у складу са ставом 3. овог члана,",
        "C_{VAM} = C_{VA} која је додатно прилагођена за било коју рочну неусклађеност у складу са чл. 100-102. ове "
        "одлуке."],
     "why": "čl. 92 st. 5: formula 'E* = max {0, E_{VA} - C_{VAM}}' (pages 59–60); subscripts written with '_', the list "
            "split as printed and its second entry, broken at the page end, joined."},
    {"first": "𝐻 = ∑𝑎𝑖", "last": "𝐻𝑖 = корективни фактор", "count": 6, "lines": [
        "H = ∑_{i} a_{i} H_{i}",
        "гдје је:",
        "a_{i} = удио вриједности поједине признате ставке i у укупној вриједности колатерала,",
        "H_{i} = корективни фактор примјењив на признату ставку i."],
     "why": "čl. 92 st. 6: formula 'H = ∑_{i} a_{i} H_{i}' in a math font (page 60), scattered over three lines."},
    {"first": "𝐻 =⁡𝐻𝑀 ∗ √", "last": "𝑇𝑀 = период реализације", "count": 8, "lines": [
        "H = H_{M} ∗ √((N_{R} + (T_{M} − 1)) / T_{M})",
        "гдје је:",
        "H = корективни фактор који ће се примијенити,",
        "H_{M} = корективни фактор у случају дневне ревалоризације,",
        "N_{R}= стварни број радних дана између ревалоризација,",
        "T_{M} = период реализације за ту врсту трансакције."],
     "why": "čl. 94: formula 'H = H_{M} ∗ √((N_{R} + (T_{M} − 1)) / T_{M})' (the root over the fraction) in a math font "
            "(page 61), scattered over three lines."},
    {"first": "G* = G · (1-Hfx) гдје је:", "last": "G* = износ кредитне заштите", "count": 2, "lines": [
        "G* = G · (1-H_{fx})",
        "гдје је:",
        "G* = износ кредитне заштите прилагођен за девизни ризик,",
        "G = номинални износ кредитне заштите,",
        "H_{fx} = корективни фактор за било коју девизну неусклађеност између кредитне заштите и односне обавезе "
        "утврђен у складу са ставом 3. овог члана."],
     "why": "čl. 98 st. 2: formula 'G* = G · (1-H_{fx})' (page 63); subscript written with '_', the list split as "
            "printed."},
    {"first": "max{0, E - GA} · r + GA ·g гдје је:", "last": "E = вриједност изложености у складу са чланом 49.",
     "count": 2, "lines": [
         "max{0, E - G_{A}} · r + G_{A} ·g",
         "гдје је:",
         "E = вриједност изложености у складу са чланом 49. ове одлуке. У ту сврху вриједност изложености ванбилансне "
         "ставке наведене у Прилогу 1. ове одлуке једнака је 100% вриједности ставке, а не вриједности изложености из "
         "члана 49. став 1. ове одлуке,",
         "G_{A} = износ заштите од кредитног ризика обрачунат на основу члана 98. став 2. ове одлуке (G*), додатно "
         "прилагођен за било коју рочну неусклађеност на начин прописан у дијелу ове одлуке који се односи на рочне "
         "неусклађености,",
         "r = пондер ризика за изложености према дужнику у складу са главом IV ове одлуке, која се односи на "
         "израчунавање капиталних захтјева за кредитни ризик,",
         "g = пондер ризика за изложености према пружаоцу заштите у складу са главом IV ове одлуке, која се односи на "
         "израчунавање капиталних захтјева за кредитни ризик."],
     "why": "čl. 99 st. 1: formula 'max{0, E - G_{A}} · r + G_{A} ·g' (page 64); subscripts written with '_', the list "
            "split as printed."},
    {"first": "𝐶𝑉𝐴𝑀 = 𝐶𝑉𝐴 ∗", "last": "Банка је дужна примијенити 𝐶𝑉𝐴𝑀", "count": 5, "lines": [
        "C_{VAM} = C_{VA} ∗ (t − t^{∗}) / (T − t^{∗})",
        "гдје је:",
        "C_{VA} = вриједност колатерала коригована корективним фактором из члана 92. став 2. ове одлуке или износ "
        "изложености, зависно од тога шта је ниже,",
        _T_LIST,
        "T = преостали број година до датума доспијећа изложености израчунат у складу са чланом 101. ове oдлуке или пет "
        "година, зависно од тога шта је ниже,",
        "t* = 0,25.",
        "Банка је дужна примијенити C_{VAM} као C_{VA} додатно усклађен за рочну неусклађеност која ће бити укључена у "
        "формулу за израчунавање потпуно прилагођене вриједности изложености (E*) из члана 92. став 5. ове одлуке."],
     "why": "čl. 102 st. 2: formula 'C_{VAM} = C_{VA} ∗ (t − t^{∗}) / (T − t^{∗})' in a math font (page 65), scattered "
            "over two lines; the list split as printed; 'C_{VAM}' and 'C_{VA}' in the sentence after it written the same "
            "way."},
    {"first": "𝐺𝐴 = 𝐺∗ ∗", "last": "𝐺𝐴 = G* прилагођен", "count": 4, "lines": [
        "G_{A} = G^{∗} ∗ (t − t^{∗}) / (T − t^{∗})",
        "гдје је:",
        "G_{A} = G* прилагођен за било коју рочну неусклађеност,",
        "G* = износ заштите прилагођене за било коју девизну неусклађеност,",
        _T_LIST,
        "T = преостали број година до датума доспијећа изложености израчунат у складу са чланом 101. ове одлуке или пет "
        "година, зависно од тога шта је ниже,",
        "t* = 0,25."],
     "why": "čl. 102 st. 3: formula 'G_{A} = G^{∗} ∗ (t − t^{∗}) / (T − t^{∗})' in a math font (page 65), scattered over "
            "two lines; the list split as printed."},
    {"first": "модификовано⁡трајање =", "last": "R = принос до доспијећа, Ct", "count": 13, "lines": [
        "модификовано трајање = D / (1 + R)",
        "гдје је:",
        "D = трајање израчунато у складу са сљедећом формулом:",
        "D = (∑_{t=1}^{M} (t ∗ C_{t}) / (1 + R)^{t}) / (∑_{t=1}^{M} C_{t} / (1 + R)^{t})",
        "гдје је:",
        "R = принос до доспијећа,",
        "C_{t} = готовинско плаћање у времену t,",
        "M = укупно доспијеће."],
     "why": "čl. 132 st. 3: the formula 'модификовано трајање = D / (1 + R)' and the formula for D, a fraction of two "
            "sums, in a math font (page 80), scattered over eleven lines; written on one line each, the list split as "
            "printed. The text layer's invisible function-application sign (U+2061) between 'модификовано' and "
            "'трајање' is a space."},
]

TABLES_10_22 = [
    {"first": "Табела 10", "exact": True, "last": "> 5 година 21,213", "count": 16, "lines": [
        "Табела 10",
        row(_S10, "Преостали рок до доспијећа", _B, _B, _B, _CD, _CD, _CD),
        row(_S10, "Преостали рок до доспијећа", *_P, *_P)] + [row(*r) for r in T10_ROWS],
     "why": "čl. 93 st. 1, Табела 10 (page 60): the text layer gives the header cells line by line and runs the rows "
            "together; written a row per line. The header has two rows: " + MERGED + "; the cells of the first two "
            "columns, merged over both header rows, repeat their titles; the credit quality step, printed once for its "
            "three rows, is repeated on each."},
    {"first": "Табела 11", "exact": True, "last": "период реализације 5 дана (%) 1 0,707", "count": 9, "lines": [
        "Табела 11",
        row(_S11, _B + _K, _B + _K, _B + _K, _CD + _K, _CD + _K, _CD + _K),
        row(_S11, *_P, *_P),
        row("1", "0,707", "0,5", "0,354", "1,414", "1", "0,707"),
        row("2-3", "1,414", "1", "0,707", "2,828", "2", "1,414")],
     "why": "čl. 93 st. 1, Табела 11 (page 60): two header rows, " + MERGED + "; the first column's cell, merged over "
            "both, repeats its title."},
    {"first": "Табела 12", "exact": True, "last": "Злато 21,213", "count": 9, "lines": [
        "Табела 12",
        row("", *_P),
        row("Акције укључене у главни берзански индекс и конвертибилне обвезнице укључене у главни берзански индекс",
            "21,213", "15", "10,607"),
        row("Остале акције или конвертибилне обвезнице којима се тргује на признатој берзи", "35,355", "25", "17,678"),
        row("Готовина", "0", "0", "0"),
        row("Злато", "21,213", "15", "10,607")],
     "why": "čl. 93 st. 1, Табела 12 (page 60): written a row per line; the header row's first cell is empty. Its title "
            "above the caption ('Остали колатерали или врсте изложеност', as printed) stays on its own line."},
    {"first": "Табела 13", "exact": True, "last": "период реализације 5 дана (%) 11,314", "count": 4, "lines": [
        "Табела 13", row(*_P), row("11,314", "8", "5,657")],
     "why": "čl. 93 st. 1, Табела 13 (page 61): header and values a row each; its title above the caption stays on its "
            "own line."},
    {"first": "Табела 14", "exact": True, "last": "5-15 12 16-30 50", "count": 4, "lines": [
        "Табела 14", row("Број радних дана након датума намирења", "(%)"), row("5-15", "12"), row("16-30", "50"),
        row("31-45", "75"), row("46 или више", "100")],
     "why": "čl. 103 st. 3, Табела 14 (page 66): the text layer gives the header line by line and the rows on one line."},
    {"first": "Табела 15", "exact": True, "last": "Третирати као изложеност пондерисану", "count": 9, "lines": [
        "Табела 15",
        row("Колона 1", "Колона 2", "Колона 3", "Колона 4"),
        row("Тип трансакције", "До првог уговореног плаћања или испоруке",
            "Од првог уговореног плаћања или испоруке до четири дана након уговореног плаћања или испоруке",
            "Од 5 радних дана од уговореног плаћања или испоруке до закључења трансакције"),
        row("Слободна испорука", "Нема капиталног захтјева", "Третирати као изложеност",
            "Третирати као изложеност пондерисану пондером 1.250%")],
     "why": "čl. 104 st. 1, Табела 15 (page 66): the text layer gives the cells line by line; written a row per line."},
    {"first": "Табела 17", "exact": True, "last": "12%", "at_count": True, "count": 46, "lines": [
        "Табела 17", row("Пословне линије", "Попис активности", "Проценат (бета фактор)")]
     + [row(*r) for r in T17_ROWS],
     "why": "čl. 110 st. 4, Табела 17 (page 69): the text layer gives each activity of a cell on its own line and the "
            "percentage apart; written a business line per line, the cell's activities (each printed on its own line "
            "in the cell) joined by a space."},
    {"first": "Табела 18", "exact": True, "last": "12,00%", "count": 9, "lines": [
        "Табела 18", row("Категорије", "Капитални захтјев за специфични ризик"),
        row(_DUZ + "0%", "0%"),
        row(_DUZ + "20% или 50% и друге квалификоване ставке из става 4. овог члана",
            "0,25% (преостали рок до коначног доспијећа највише 6 мјесеци) 1,00% (преостали рок до коначног доспијећа "
            "више од 6 мјесеци до 24 мјесеца) 1,60% (преостали рок до коначног доспијећа више од 24 мјесеца)"),
        row(_DUZ + "100%", "8,00%"),
        row(_DUZ + "150%", "12,00%")],
     "why": "čl. 129 st. 1, Табела 18 (page 77): the text layer gives the cells line by line and runs the second row's "
            "rates into the next category; written a row per line, the three rates of the second row (printed on lines "
            "of one cell) joined by a space."},
    {"first": "Табела 19", "exact": True, "last": "Један 0 ≤ 1 мјесец", "count": 6, "lines": [
        "Табела 19",
        row("Зона", "Разред доспијећа", "Разред доспијећа", "Пондер (%)", "Претпостављена промјена кам. стопе у %"),
        row("Зона", "Купон од 3% или више", "Купон мањи од 3%", "", "")] + [row(*r) for r in T19_ROWS],
     "why": "čl. 131 st. 4, Табела 19 (page 79): the text layer puts all 15 rows on one line; written a row per line. Two "
            "header rows: 'Разред доспијећа' over the two coupon columns, repeated in each; 'Зона', merged over both "
            "rows, repeated; the cells under 'Пондер (%)' and 'Претпостављена промјена …' in the second row are empty. "
            "The zone ('Један', 'Два', 'Три'), printed once per zone, is repeated on each row; the two last rows have "
            "no entry in the first coupon column (empty cell)."},
    {"first": "Табела 20", "exact": True, "last": "Један > 0 ≤ 1,0", "count": 3, "lines": [
        "Табела 20", row("Зона", "Модификовано трајање (у годинама)", "Претпостављена промјена каматне стопе у %"),
        row("Један", "> 0 ≤ 1,0", "1,0"), row("Два", "> 1,0 ≤ 3,6", "0,85"), row("Три", "> 3,6", "0,7")],
     "why": "čl. 132 st. 4, Табела 20 (page 80): the text layer gives the header on one line and the rows on another."},
    {"first": "Табела 21", "exact": True, "last": "радни дан 0 100%", "count": 2, "lines": [
        "Табела 21", row("радни дан 0", "100%"), row("радни дан 1", "90%"), row("радни дани 2 до 3", "75%"),
        row("радни дан 4", "50%"), row("радни дан 5", "25%"), row("након радног дана 5", "0%")],
     "why": "čl. 137 st. 1, Табела 21 (page 81): the text layer puts all rows on one line."},
    {"first": "Табела 22", "exact": True, "last": "0 ≤ 1 мјесец 1,50", "count": 6, "lines": [
        "Табела 22", row("Разред доспијећа (1)", "Стопа разлике (%) (2)"), row("0 ≤ 1 мјесец", "1,50"),
        row("> 1 мјесец ≤ 3 мјесецa", "1,50"), row("> 3 мјесецa ≤ 6 мјесеци", "1,50"),
        row("> 6 мјесецi ≤ 12 мјесеци", "1,50"), row("> 1 година ≤ 2 године", "1,50"),
        row("> 2 године ≤ 3 године", "1,50"), row("> 3 године", "1,50")],
     "why": "čl. 148 st. 1, Табела 22 (page 86): the header cells, each with its column number '(1)', '(2)' on a line "
            "of its own, and the rows on one line; written a row per line, each header cell on one line. 'мјесецa' and "
            "'мјесецi' end in a Latin letter in the text layer, kept."},
]

REPLACE = TABLES_1_9 + FORMULAS + TABLES_10_22

# Lines starting with a lower-case letter that are their own line in the PDF (a formula's "гдје је:", an entry of its
# list), not the end of the line above.
KEEP_LINES = ["гдје је:", "гдје \"Qn\"", "a_{i} = удио", "r = пондер", "g = пондер", "t = преостали", "t* = 0,25.",
              "модификовано трајање = ", "max{0, E - G_{A}}"]
