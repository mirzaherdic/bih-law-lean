#!/usr/bin/env python3
"""Ingests the RS banking laws (roadmap phase 4, banking and AML sweep, stage 1; MH-318, the RS part left over from MH-117).

  python3 scripts/corpus/rs_banking.py [--offline] [--only SLUG] [--compare]

No official consolidated text of these laws exists on an official site (the gazette's e-RP database is paid), so each act
is built as the RS tax laws are (rs_tax.py), by rs_education.build: the National Assembly's adopted text
(narodnaskupstinars.net, .doc or DOCX in a ZIP) is split, compared word by word with the gazette page of the original act,
then with case and punctuation too ("strict", MH-362), and corrected to its wording, and the amending laws are applied by amend.py from scripts/corpus/amendments/rs-<slug>.json,
every inserted text looked up in the amending law's adopted text and gazette page.

The gazette pages are the PDFs the Ministry of Finance of RS posted (vladars.net and vladars.rs, folders mf/Documents and
mf/PAO/PublishingImages/Pages/default), read from the Wayback Machine (vladars.net and vladars.rs do not answer the runner).

  zakon-o-bankama-republike-srpske                  Zakon o bankama Republike Srpske 4/17, ispravka 19/18, 54/19, 63/24,
                                                    45/25.
  zakon-o-agenciji-za-bankarstvo-republike-srpske   Zakon o Agenciji za bankarstvo Republike Srpske 59/13, 4/17.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores.
"""
import argparse
import sys
import urllib.parse
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni"
MF_NET = "http://www.vladars.net/sr-SP-Cyrl/Vlada/Ministarstva/mf/"
MF_RS = "https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mf/"
# The issue's masthead, printed inside the law's text on its first page: from its first line to the end of the line
# listing the issue's bank accounts.
MASTHEAD = ("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Жиро рачуни:")


def wayback(timestamp: str, base: str, path: str) -> str:
    return f"https://web.archive.org/web/{timestamp}id_/" + base + urllib.parse.quote(path, safe="/,")


GAZETTE_4_17 = {"url": wayback("20170305060425", MF_NET, "Documents/Закон о банкама Републике Српске СГ РС 4-17.pdf"),
                "file": "SG_4-17_Zakon_o_bankama_Republike_Srpske.pdf"}

# (article, adopted text, gazette text[, count]): the Assembly's adopted text of 4/17 differs from the gazette page in
# these words; the text follows the gazette.
RS_GAZETTE_4_17 = [
    ("čl. 2", "4. pravno lica u kojem", "4. pravno lice u kojem"),
    ("čl. 3", "samostalno obalјaju", "samostalno obavlјaju"),
    ("čl. 37", "poluge se izračunava", "poluge izračunava se"),
    ("čl. 40", "finansijske instrumenate", "finansijske instrumente"),
    ("čl. 61", "(1) Člana nadzornog", "(1) Član nadzornog"),
    ("čl. 61", "banka najkanije tri", "banka najkasnije tri"),
    ("čl. 74", "članom 73. ovim zakonom", "članom 73. ovog zakona"),
    ("čl. 120", "ugovorena prodajna cijena i", "ugovorena prodajna cijena"),
    ("čl. 123", "(5) Opšti uslova poslovanja", "(5) Opšti uslovi poslovanja"),
    ("čl. 143", "prijedlogom izmijena i dopuna", "prijedlogom izmjena i dopuna"),
    ("čl. 184", "učestalost neposredog nadzora", "učestalost neposrednog nadzora"),
    ("čl. 190", "vršenje naposrednog nadzora", "vršenje neposrednog nadzora"),
    ("čl. 195", "člana 181. stava 2.", "člana 181. stav 2."),
    ("čl. 227", "kritičnih fukcija banke", "kritičnih funkcija banke"),
    ("čl. 230", "konverzija intrumenata kapitala", "konverzija instrumenata kapitala"),
    ("čl. 236", "ovog člana člana ne utiču", "ovog člana ne utiču"),
    ("čl. 249", "počev od 1. januara", "počevši od 1. januara", 5),
    ("čl. 252", "iz stava 1. tačke 2) ovog", "iz stava 1. tačka 2) ovog"),
    ("čl. 252", "članom 230. stavom 1.", "članom 230. stav 1."),
    ("čl. 253", "banke, Agenija u skladu", "banke, Agencija u skladu"),
    ("čl. 257", "člana 232. stava 3.", "člana 232. stav 3."),
    ("čl. 258", "Izuzetno od st. 1. do", "Izuzetno od st. od 1. do"),
    ("čl. 258", "primjenjuju st. 1. do", "primjenjuju st. od 1. do"),
    ("čl. 259", "počev od 1. januara", "počevši od 1. januara", 5),
    ("čl. 285", "pojedinačnoj, potkonsolidovanoj ili", "pojedinačnoj, potkonsolidovanom ili"),
    ("čl. 291", "iz čl. 221. do 259.", "iz čl. od 221. do 259."),
]

# (article, adopted text, gazette text): the strict comparison with the gazette page of 4/17 (case and the marks
# . , ; : ( ) /, rs_education.strict_words; MH-362) found these differences, which the word comparison let through;
# the text follows the gazette.
RS_STRICT_4_17 = [
    ('čl. 2', 'zakonom,\n2', 'zakonom;\n2'),
    ('čl. 2', 'države,\n3', 'države;\n3'),
    ('čl. 2', 'ovim zakonom,\n4)', 'ovim zakonom;\n4)'),
    ('čl. 2', 'osnovala,\n5', 'osnovala;\n5'),
    ('čl. 2', 'unije,\n6', 'unije;\n6'),
    ('čl. 2', 'rad,\n7', 'rad;\n7'),
    ('čl. 2', 'djelatnošću,\n8', 'djelatnošću;\n8'),
    ('čl. 2', 'licu,\n9', 'licu;\n9'),
    ('čl. 2', 'bankom,\n10', 'bankom;\n10'),
    ('čl. 2', 'lica,\n11', 'lica;\n11'),
    ('čl. 2', 'lica,\n12', 'lica;\n12'),
    ('čl. 2', 'društva,\n13', 'društva;\n13'),
    ('čl. 2', 'učešće,\n14', 'učešće;\n14'),
    ('čl. 2', 'učešće,\n15', 'učešće;\n15'),
    ('čl. 2', 'učešće,\n16', 'učešće;\n16'),
    ('čl. 2', 'lica,\n17', 'lica;\n17'),
    ('čl. 2', 'lica,\n18', 'lica;\n18'),
    ('čl. 2', 'učešće,\n19', 'učešće;\n19'),
    ('čl. 2', 'društva,\n20', 'društva;\n20'),
    ('čl. 2', 'grupe,\n21', 'grupe;\n21'),
    ('čl. 2', 'banku,\n22', 'banku;\n22'),
    ('čl. 2', 'državi,\n23', 'državi;\n23'),
    ('čl. 2', 'društva,\n24', 'društva;\n24'),
    ('čl. 2', 'duga,\n25', 'duga;\n25'),
    ('čl. 2', 'bankom, predstavlјa', 'bankom predstavlјa'),
    ('čl. 2', 'glasa,\n26', 'glasa;\n26'),
    ('čl. 2', 'lica,\n27', 'lica;\n27'),
    ('čl. 2', 'identifikovala,\n28', 'identifikovala;\n28'),
    ('čl. 2', 'zakona,\n29', 'zakona;\n29'),
    ('čl. 2', 'odnosi,\n30', 'odnosi;\n30'),
    ('čl. 2', 'upravi,\n31', 'upravi;\n31'),
    ('čl. 2', 'cjelini,\n32', 'cjelini;\n32'),
    ('čl. 2', 'sektora,\n33', 'sektora;\n33'),
    ('čl. 2', 'društva,\n34', 'društva;\n34'),
    ('čl. 2', 'poslova,\n35', 'poslova;\n35'),
    ('čl. 2', 'pripada,\n36', 'pripada;\n36'),
    ('čl. 2', 'unije,\n37', 'unije;\n37'),
    ('čl. 2', 'trgovanja,\n38', 'trgovanja;\n38'),
    ('čl. 2', 'trgovanja,\n39', 'trgovanja;\n39'),
    ('čl. 2', 'društva,\n40', 'društva;\n40'),
    ('čl. 2', 'zakonom,\n41', 'zakonom;\n41'),
    ('čl. 2', 'javne registre i', 'javne registre, i'),
    ('čl. 2', 'zajednički djeluju, ima direktno ili indirektno, 50%', 'zajednički djeluju ima, direktno ili indirektno, 50%'),
    ('čl. 4', 'Srpske, ako', 'Srpske ako'),
    ('čl. 5', 'usluga, bez', 'usluga bez'),
    ('čl. 5', 'sporazumom, ili', 'sporazumom ili'),
    ('čl. 9', 'banke, ne', 'banke ne'),
    ('čl. 18', 'banke, ako', 'banke ako'),
    ('čl. 23', 'zakona, ako', 'zakona ako'),
    ('čl. 30', 'slučajevima, ako', 'slučajevima ako'),
    ('čl. 33', 'banke, ako', 'banke ako'),
    ('čl. 36', 'kapitala, nakon', 'kapitala nakon'),
    ('čl. 42', 'istim licem i', 'istim licem, i'),
    ('čl. 43', 'pravnom licu to', 'pravnom licu, to'),
    ('čl. 44', 'učešća, ako', 'učešća ako'),
    ('čl. 50', 'učešća, ako', 'učešća ako'),
    ('čl. 62', 'odbora, ako', 'odbora ako'),
    ('čl. 67', 'kontroli,\n2', 'kontroli;\n2'),
    ('čl. 67', 'rizicima,\n3', 'rizicima;\n3'),
    ('čl. 67', 'izvještajima,\n4', 'izvještajima;\n4'),
    ('čl. 71', 'upravlјanja,\n2', 'upravlјanja;\n2'),
    ('čl. 71', 'Agencije,\n3', 'Agencije;\n3'),
    ('čl. 71', 'kapitalom,\n4', 'kapitalom;\n4'),
    ('čl. 71', 'izmjene,\n5', 'izmjene;\n5'),
    ('čl. 71', 'revizija,\n6', 'revizija;\n6'),
    ('čl. 71', 'banke,\n7', 'banke;\n7'),
    ('čl. 71', 'banke,\n8', 'banke;\n8'),
    ('čl. 71', 'interesa,\n9', 'interesa;\n9'),
    ('čl. 71', 'banke,\n10', 'banke;\n10'),
    ('čl. 71', 'banke,\n11', 'banke;\n11'),
    ('čl. 71', 'banke,\n12', 'banke;\n12'),
    ('čl. 71', 'rad,\n13', 'rad;\n13'),
    ('čl. 71', 'banke,\n14', 'banke;\n14'),
    ('čl. 71', 'odnose,\n15', 'odnose;\n15'),
    ('čl. 71', 'poslovanja,\n16', 'poslovanja;\n16'),
    ('čl. 71', 'banke,\n17', 'banke;\n17'),
    ('čl. 73', 'dužan je da bez odgađanja, u pisanoj formi, obavijesti nadzorni odbor banke o', 'dužan je da bez odgađanja u pisanoj formi obavijesti nadzorni odbor banke o'),
    ('čl. 73', 'nadzornog odbora i', 'nadzornog odbora, i'),
    ('čl. 74', 'saglasnost za obavlјanje funkcije člana uprave, ako:\n1) je saglasnost', 'saglasnost za obavlјanje funkcije člana uprave ako:\n1) je saglasnost'),
    ('čl. 74', 'upravnika, ili', 'upravnika ili'),
    ('čl. 74', 'saglasnost za obavlјanje funkcije člana uprave, ako:\n1) je član', 'saglasnost za obavlјanje funkcije člana uprave ako:\n1) je član'),
    ('čl. 74', 'važi, ako', 'važi ako'),
    ('čl. 77', 'naknade, koji', 'naknade koji'),
    ('čl. 87', 'upravlјanja, koji', 'upravlјanja koji'),
    ('čl. 87', 'rizicima, koji', 'rizicima koji'),
    ('čl. 87', 'kontrola, koji', 'kontrola koji'),
    ('čl. 89', 'rizicima,\n2', 'rizicima;\n2'),
    ('čl. 89', 'rizicima,\n3', 'rizicima;\n3'),
    ('čl. 89', 'interesa,\n4', 'interesa;\n4'),
    ('čl. 89', 'izložena,\n5', 'izložena;\n5'),
    ('čl. 92', 'tehničku podršku i', 'tehničku podršku, i'),
    ('čl. 94', ', mjerenje odnosno', ', mjerenje, odnosno'),
    ('čl. 95', 'tih područja i', 'tih područja, i'),
    ('čl. 111', 'banka, direktno ili indirektno, bez', 'banka direktno ili indirektno bez'),
    ('čl. 111', 'sektora, direktno ili indirektno, može', 'sektora direktno ili indirektno može'),
    ('čl. 120', 'prodajna cijena\n3', 'prodajna cijena,\n3'),
    ('čl. 128', 'predviđenim sporazumom o saradnji zaklјučenim između banaka', 'predviđenim sporazumom o saradnji, zaklјučenim između banaka'),
    ('čl. 134', 'korisnika, u smislu ovog zakona, su', 'korisnika u smislu ovog zakona su'),
    ('čl. 143', 'korisnika, u', 'korisnika u'),
    ('čl. 143', 'ugovorom, obavijesti', 'ugovorom obavijesti'),
    ('čl. 149', 'zakona, koji', 'zakona koji'),
    ('čl. 158', 'kredita, u određenom periodu, može', 'kredita u određenom periodu može'),
    ('čl. 163', 'uređena zakonom o', 'uređena Zakonom o'),
    ('čl. 165', 'društvom, podnosi', 'društvom podnosi'),
    ('čl. 166', 'izvještaje, ako', 'izvještaje ako'),
    ('čl. 170', 'i nepristrasnost i', 'i nepristrasnost, i'),
    ('čl. 177', 'banke, dužne', 'banke dužne'),
    ('čl. 184', 'poslovanja banke uklјučujući', 'poslovanja banke, uklјučujući'),
    ('čl. 184', 'i rizike i', 'i rizike, i'),
    ('čl. 184', 'nadzora banke uzimajući', 'nadzora banke, uzimajući'),
    ('čl. 186', 'nadzora banaka koji', 'nadzora banaka, koji'),
    ('čl. 190', 'nadzora neophodno mogu', 'nadzora neophodno, mogu'),
    ('čl. 193', 'ovog člana Agencija', 'ovog člana, Agencija'),
    ('čl. 197', 'banci, Agencija', 'banci Agencija'),
    ('čl. 200', 'više mjera i', 'više mjera, i'),
    ('čl. 200', 'izložena,\n2', 'izložena;\n2'),
    ('čl. 200', 'Agencije,\n3', 'Agencije;\n3'),
    ('čl. 200', 'naknada,\n4', 'naknada;\n4'),
    ('čl. 200', 'primjenu,\n5', 'primjenu;\n5'),
    ('čl. 200', 'rezervisanja,\n6', 'rezervisanja;\n6'),
    ('čl. 200', 'stavki,\n7', 'stavki;\n7'),
    ('čl. 200', 'poslovanja,\n8', 'poslovanja;\n8'),
    ('čl. 200', 'poslova,\n9', 'poslova;\n9'),
    ('čl. 200', 'proizvoda,\n10', 'proizvoda;\n10'),
    ('čl. 200', 'banke,\n11', 'banke;\n11'),
    ('čl. 200', 'banke,\n12', 'banke;\n12'),
    ('čl. 200', 'zaposlenima,\n13', 'zaposlenima;\n13'),
    ('čl. 200', 'banke,\n14', 'banke;\n14'),
    ('čl. 200', 'dobiti,\n15', 'dobiti;\n15'),
    ('čl. 200', 'banke,\n16', 'banke;\n16'),
    ('čl. 200', 'poslovanja,\n17', 'poslovanja;\n17'),
    ('čl. 200', 'obaveza,\n18', 'obaveza;\n18'),
    ('čl. 204', 'ona odredi i', 'ona odredi, i'),
    ('čl. 205', 'člana, ako', 'člana ako'),
    ('čl. 210', 'upravlјanja, kada', 'upravlјanja kada'),
    ('čl. 210', 'člana, ako', 'člana ako'),
    ('čl. 215', 'društva na konsolidovanom osnovu', 'društva na konsolidovanom osnovu.'),
    ('čl. 215', 'u cjelini i', 'u cjelini, i'),
    ('čl. 219', 'rizicima, koje', 'rizicima koje'),
    ('čl. 222', 'imovine banke osim', 'imovine banke, osim'),
    ('čl. 223', 'poslovanjem, odgovaraju', 'poslovanjem odgovaraju'),
    ('čl. 229', 'banke, ako', 'banke ako'),
    ('čl. 229', 'pojedinačnog slučaja i', 'pojedinačnog slučaja, i'),
    ('čl. 230', 'je manje i', 'je manje, i'),
    ('čl. 230', 'elemenata kapitala prestaju', 'elemenata kapitala, prestaju'),
    ('čl. 231', 'zakona, ako', 'zakona ako'),
    ('čl. 231', 'nastati,\n2', 'nastati;\n2'),
    ('čl. 231', 'obaveza,\n3', 'obaveza;\n3'),
    ('čl. 231', 'podrška,\n4', 'podrška;\n4'),
    ('čl. 231', 'utvrđuje Agencija i', 'utvrđuje Agencija, i'),
    ('čl. 236', 'mjera restrukturiranja Agencija', 'mjera restrukturiranja, Agencija'),
    ('čl. 236', 'ugovorne strane uklјučujući', 'ugovorne strane, uklјučujući'),
    ('čl. 240', 'banaka, imaju', 'banaka imaju'),
    ('čl. 240', 'dijela, sa', 'dijela sa'),
    ('čl. 241', 'restrukturiranju, ili', 'restrukturiranju ili'),
    ('čl. 241', 'obavezama, i', 'obavezama i'),
    ('čl. 245', 'restrukturiranju, ili', 'restrukturiranju ili'),
    ('čl. 249', '. godine\nukupnih', '. godine,\nukupnih'),
    ('čl. 252', 'banke, u', 'banke u'),
    ('čl. 255', 'restrukturiranju, akcionarima', 'restrukturiranju akcionarima'),
    ('čl. 257', 'člana, Agencija', 'člana Agencija'),
    ('čl. 258', 'banka, utvrđeno', 'banka utvrđeno'),
    ('čl. 259', '. godine\nukupnih', '. godine,\nukupnih'),
    ('čl. 269', ', takođe nemaju', ', takođe, nemaju'),
    ('čl. 274', 'banke,\n2', 'banke;\n2'),
    ('čl. 285', 'banka, ako', 'banka ako'),
    ('čl. 287', 'ovog zakona\n11', 'ovog zakona,\n11'),
    ('čl. 292', '3.,', '3,'),
    ('čl. 292', '), dužna', ') dužna'),
    ('čl. 294', 'saglasnosti Agencije koji', 'saglasnosti Agencije, koji'),
]
# (article, adopted text, gazette text): the same, corrected before the paragraph and item numbers are taken from the
# gazette page, where the slip keeps the line from being matched with its numbered gazette line.
RS_TEXT_FIXES_4_17 = [
    ("čl. 14", "nadzor na konsolidovanoj osnovi tog osnivača", "nadzor na konsolidovanom osnovu tog osnivača"),
    ("čl. 197", "nepravilnosti i nezakonistosti,", "nepravilnosti i nezakonitosti,"),
    ("čl. 200", "kapitala od zahtjevanog, odnosno veći kapital od zahtjevanog",
     "kapitala od zahtijevanog, odnosno veći kapital od zahtijevanog"),
    ("čl. 249", "po osnovu prodaje roba ili", "po osnovu prodaje robe ili"),
    ("čl. 285", "strukturu i sisitem upravlјanja", "strukturu i sistem upravlјanja"),
    ("čl. 285", "uslovlјavanjem i ugovaravanjem svoje", "uslovlјavanjem i ugovaranjem svoje"),
]

TOC = "the act list of the issue (online.slglasnik.org, gazette_toc.py, read 2026-12-15, MH-318)"

NOTES_BANKE = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o bankama Republike Srpske as published in Službeni glasnik Republike Srpske 4/17 (17 January 2017; adopted "
    "by the National Assembly at its 21st special session on 28 December 2016, Vijeće naroda 5 January 2017, ukaz "
    "01-020-57/17; in force on the eighth day after publication, čl. 296; it repealed the earlier law 44/03, 74/04, "
    "116/11, 5/12 and 59/13, čl. 295), with the Ispravka Zakona o bankama (19/18, 6 March 2018, by the Assembly's secretary "
    "general, 02/4.01-4-011-376-1/18; the act list names its issuer as 'Синдикат управе Републике Српске', a slip), the "
    "Zakon o izmjeni Zakona o bankama Republike Srpske (54/19, 27 June 2019), the Zakon o dopuni Zakona o bankama Republike "
    "Srpske (63/24, 16 July 2024) and the Zakon o izmjenama i dopunama Zakona o bankama Republike Srpske (45/25, 30 May "
    "2025) applied by hand (MH-318), as recorded edit by edit in "
    "scripts/corpus/amendments/rs-zakon-o-bankama-republike-srpske.json and rebuilt by scripts/corpus/rs_banking.py. Each "
    "amending law is in force on the eighth day after publication; 45/25 čl. 12 to 14 (čl. 106, 107 and 109: 'priznatog' "
    "becomes 'osnovnog' kapitala) six months after it (its čl. 46), so since about December 2025; all are applied.",
    "Gazette numbers: the National Assembly's page of the law gives 'Službeni glasnik: 3/17'; the gazette page, the act "
    "list of 4/17 and every later amending law cite 4/17. Decisions of the Banking Agency of RS of late 2025 cite the law as "
    "'4/17, 19/18, 54/19, 65/24 i 45/25'; the 2024 act is 63/24 (its gazette page, the act list and 45/25 itself).",
    "Sources. The words are the National Assembly's adopted Latin text of each law (narodnaskupstinars.net, list of adopted "
    "laws, 'combine=bankama'; the law as a legacy .doc in a ZIP, the amending laws as DOCX). The adopted text of 45/25 "
    "leaves a space in its number ('02/1-021- 650/25'); the gazette prints 02/1-021-650/25.",
    "Checked against the gazette pages that the Ministry of Finance of RS posted, read from the Wayback Machine (vladars.net "
    "and vladars.rs do not answer the runner): 4/17 (mf/Documents, 'Закон о банкама Републике Српске СГ РС 4-17.pdf', "
    "snapshot of 5 March 2017, text layer), 19/18 ('…_исправка СГ РС 19_18.pdf', 15 October 2019; a scan with an OCR text "
    "layer), 54/19 (mf/PAO/PublishingImages/Pages/default, 'Закон о измјени и допуни Закона о банкама СГ 54_19.pdf', 13 "
    "October 2019), 63/24 (vladars.rs, '… СГ РС 63-24.pdf', 7 November 2025) and 45/25 (vladars.rs, '… СЛГЛ 4525.pdf', 23 "
    "November 2025). After transliteration, ignoring whitespace, hyphens, case and punctuation, the adopted text of 4/17 "
    "differs from the gazette page in 35 places, each corrected to the gazette's wording (rs_banking.py RS_GAZETTE_4_17, "
    "RS_TEXT_FIXES_4_17 and the replacement over the whole text): 'konsolidovanoj osnovi' for the gazette's "
    "'konsolidovanom osnovu' in 23 places (the gazette itself prints 'консолидованој основи' in čl. 14 st. 2, čl. 105 and "
    "čl. 117, kept so, and 'консолидиваном основу' in čl. 250, kept), typing slips ('obalјaju', 'instrumenate', "
    "'najkanije', 'neposredog', 'naposrednog', 'nezakonistosti', 'zahtjevanog' twice, 'fukcija', 'intrumenata', 'Agenija', "
    "'sisitem', 'ugovaravanjem', 'potkonsolidovanoj', 'Hecegovine' in the title of čl. 286), 'počev' for 'počevši' (five "
    "times each in čl. 249 and čl. 259), case slips ('pravno lica' čl. 2, 'Člana nadzornog odbora' čl. 61, 'Opšti uslova' "
    "čl. 123, 'stava' for 'stav' čl. 195 and 257, 'tačke' and 'stavom' čl. 252, 'izmijena' čl. 143), 'ovim zakonom' for "
    "'ovog zakona' in čl. 74, 'se izračunava' for 'izračunava se' in čl. 37, a doubled 'člana' in čl. 236, a stray 'i' "
    "closing čl. 120 st. 2 t. 2), 'roba' for 'robe' in čl. 249, and 'st. 1. do' for 'st. od 1. do' in čl. 258 (twice) and "
    "čl. 291. After them the texts are the same word for word, every paragraph and item number, title and division title "
    "included. Then compared again keeping case and the marks . , ; : ( ) / (rs_education option 'strict', MH-362): 170 "
    "more differences, each corrected to the gazette's wording (rs_banking.py RS_STRICT_4_17): 84 list items the gazette "
    "closes with ';' where the adopted text has ',' (čl. 2, 67, 71, 89, 200, 231, 274), commas the gazette adds or leaves "
    "out (e.g. čl. 111 'da banka direktno ili indirektno bez prethodne saglasnosti'), the full stop that closes čl. 215 "
    "st. 1 ('na konsolidovanom osnovu.'), the comma of čl. 2 t. 12 podt. 1 ('zajednički djeluju ima, direktno ili "
    "indirektno,', where the adopted text has 'djeluju, ima direktno ili indirektno,') and 'Zakonom o lizingu' (čl. 163 "
    "st. 2). After them the texts are the same token for token; the 'old' text of eight edits of 45/25 (čl. 2 t. 7, 21, "
    "22, 23, 25, 39 and 41, čl. 230) was rewritten with that punctuation, and 106 quotes of norms.jsonl and the quotes of "
    "BIH-0111 and BIH-0112 that cite the changed sentences were brought in line. The "
    "adopted texts of 54/19 and 45/25 differ from their gazette pages in one word each, both slips of the adopted text "
    "('Službeni glasnika' in 54/19 čl. 1; 'dugih mjera' in 45/25 čl. 32, new čl. 200a t. 7, written 'drugih' as the "
    "gazette prints it); the adopted text of 63/24 and its gazette page are the same word for word. Compared again keeping "
    "case and the marks . , ; : ( ) / (rs_education option 'strict' for amending laws, MH-372): 54/19 and 63/24 are the "
    "same token for token; 45/25 differs in two places of its own wording, a colon ('ispred riječi: „Banka“', čl. 2) "
    "and a full stop after a closing quotation mark (čl. 42), written as the gazette prints them (gazette_wording). "
    "Every text the three laws insert was found in their gazette pages with its case too; no text of the act changed. "
    "'python3 "
    "scripts/corpus/rs_banking.py --compare' prints every word difference of the base text, including extraction "
    "artefacts.",
    "The adopted .doc of 4/17 keeps paragraph and item numbers and indent dashes as Word list numbering, outside its text; "
    "they were taken from the gazette page (restore_labels with skip_titles, dashes and loose matching, MH-318). The "
    "adopted text types 'lj' and 'nj' with the Cyrillic 'ј' in many words ('upravlјanje', 'OSNIVANјE'), as published by "
    "the Assembly; kept, so an amended article can mix them with the Latin 'j' of the amending laws. The gazette numbers "
    "the second section of chapter VIII '1. Предузимање мјера надзора' (after '1. Надзорна функција Агенције'); kept.",
    "19/18 (Ispravka) has no adopted text: its one edit (čl. 96 st. 5: 'ovlašćenog i internog revizora' becomes "
    "'ovlašćenog internog revizora') is transcribed from the gazette page, whose OCR text layer misreads letters "
    "('члаиу', 'овлашћеиог').",
    "How 45/25 was read: čl. 1 replaces points 7), 21), 22), 23), 25) and 39) of čl. 2 whole (23) now defines 'povezanost, "
    "tj. uska povezanost', no longer 'povezana lica'; references to 'povezana lica' elsewhere are kept as printed); in point "
    "41) 'zapeta i riječ „i“ brišu se, a dodaje se tačka sa zapetom', but the text prints no comma before 'i': ' i' is "
    "replaced by ';'; point 42) gets ';' and points 43) to 45) follow, the list's closing period moved after 45). čl. 2 puts "
    "'(1)' before čl. 3's only paragraph, inserts point 17), relabels 17) and 18) as 18) and 19) and adds st. 2. čl. 35: "
    "'U stavu 1. poslije riječi „kapitala“' is read as the opening sentence of čl. 230 st. 1 ('instrumenata kapitala "
    "banke'), as the heading's change shows; 'u tački 2) poslije riječi „manje,“ riječ „i“ briše se' where the text "
    "prints 'manje i' without the comma: ' i' replaced by ','; 'U stavu 5. broj „3“ zamjenjuje se brojem „5“' changes "
    "'člana 229. stav 3. tačka 2)' to 'stav 5.', the new čl. 229 (45/25 čl. 34). čl. 36: in čl. 231 st. 3 t. 1) the only "
    "'kapitala' is 'značajnog iznosa kapitala'. Points replaced whole ('mijenja se i glasi') take the amending law's "
    "closing punctuation, so a list's 'i' before its last point goes with them (čl. 190 st. 6 t. 3), čl. 284 t. 37), "
    "čl. 285 t. 34) and 44)); points added at a list's end take the list's closing period (čl. 2 t. 45), čl. 138 t. 20), "
    "čl. 219 t. 9), čl. 230 st. 1 t. 4), čl. 249 st. 1 t. 10)). The title of the new čl. 237a, wrapped over two lines in "
    "the DOCX, is joined. 45/25 čl. 46 (entry into force) is a provision of the amending law and not in the text; its čl. "
    "44 and 45 are inserted as čl. 291a and 292a, as they say.",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2017–2026 (gazette_toc.py --match 'O BANKAMA', read "
    "2026-12-15, MH-318) list exactly these acts for this law (and a Zaključak u vezi sa Zakonom o bankama in 4/17, not an "
    "amendment); unchecked issues (no act listed, PDF not conclusive): 2018/055, 110; 2020/113; 2021/003; 2022/116; "
    "2024/074, 104. The Assembly's list of adopted laws ('combine=bankama', 2026-12-15) shows the same four laws (and the "
    "2013 amendment of the earlier law). The Ministry of Finance's draft and proposal of 45/25 (vladars.rs, 'Нацрт' and "
    "'Приједлог Закона о измјенама и допунама Закона о банкама Републике Српске') were not used.",
]

# (article, adopted text, gazette text[, count]): the Assembly's adopted text of the Zakon o Agenciji za bankarstvo 59/13
# differs from the gazette page in these words; the text follows the gazette.
RS_GAZETTE_59_13 = [
    ("čl. 1", "Ovim zakonom uređuje se status", "Ovim zakonom uređuju se status"),
    ("čl. 5", "kojima se uređuje opšti upravni", "kojima se uređuju opšti upravni"),
    ("čl. 29", "Agencije smatra se podatak", "Agencije smatraju se podatak"),
    ("čl. 30", "na pojedinačnoj ili konsolidovanoj osnovi", "na pojedinačnom ili konsolidovanom osnovu"),
    ("čl. 31", "drugim tijelima koje imaju", "drugim tijelima koji imaju"),
    ("čl. 36", "Statutom Agencije uređuje se:", "Statutom Agencije uređuju se:"),
    ("čl. 41", "Republike Srpske'', broj 10/98", "Republike Srpske'', br. 10/98"),
]

# (article, adopted text, gazette text): the strict comparison with the gazette page of 59/13 (case and the marks
# . , ; : ( ) /, rs_education.strict_words; MH-362) found these differences, which the word comparison let through;
# the text follows the gazette.
RS_STRICT_59_13 = [
    ('čl. 2', 'o Makroprudencijalnoj kontroli', 'o makroprudencijalnoj kontroli'),
    ('čl. 4', 'sistema, i', 'sistema i'),
    ('čl. 17', 'Ombudsmana, koja', 'Ombudsmana koja'),
    ('čl. 17', 'zakonom, primjenjuju', 'zakonom primjenjuju'),
    ('čl. 22', 'i obaveza vrši', 'i obaveza, vrši'),
    ('čl. 27', 'članu upravnog odbora', 'članu Upravnog odbora'),
    ('čl. 27', 'člana upravnog odbora', 'člana Upravnog odbora'),
    ('čl. 30', 'odobrenja, koje', 'odobrenja koje'),
    ('čl. 34', 'rad, ako', 'rad ako'),
    ('čl. 41', 'direktora Agencije koji', 'direktora Agencije, koji'),
    ('čl. 42', 'člana, primjenjuju', 'člana primjenjuju'),
]

NOTES_AGENCIJA = [
    "Not an official consolidated text: none exists on an official site. The text is the Zakon o Agenciji za bankarstvo "
    "Republike Srpske as published in Službeni glasnik Republike Srpske 59/13 (15 July 2013, " + TOC + "; adopted by the "
    "National Assembly at its 28th session on 27 June 2013, Vijeće naroda 8 July 2013, ukaz 01-020-2188/13; in force on "
    "the eighth day after publication, čl. 44; it repealed the earlier law 10/98 … 40/11, čl. 43), with the Zakon o "
    "izmjenama i dopunama Zakona o Agenciji za bankarstvo Republike Srpske (4/17, 17 January 2017; adopted 28 December "
    "2016, ukaz 01-020-58/17; in force on the eighth day after publication, its čl. 13) applied by hand (MH-318), as "
    "recorded in scripts/corpus/amendments/rs-zakon-o-agenciji-za-bankarstvo-republike-srpske.json and rebuilt by "
    "scripts/corpus/rs_banking.py. The Assembly's page of the amending law gives 'Službeni glasnik: 3/17'; the gazette page "
    "and the act list show 4/17. 4/17 čl. 12 (the Agency aligns its Statute within three months) is a provision of the "
    "amending law and not in the text.",
    "Sources. The words are the National Assembly's adopted Latin text of each law (narodnaskupstinars.net, legacy .doc "
    "files in ZIPs). The adopted .doc of 4/17 holds the law twice, typed first with the Cyrillic 'ј' for 'j' in some words "
    "and then with the Latin 'j'; the edits copy the second, and their texts are looked up in the first.",
    "Checked against the gazette page of 59/13 that the Ministry of Finance of RS posted (vladars.net, mf/Documents, "
    "'Закон о Агенцији за банкарство Републике Српске СГ РС 59_13.pdf', Wayback snapshot of 17 October 2019; its font maps "
    "Cyrillic letters to shifted code points, decoded by shifted_cyrillic.py, whose table this page extended by Љ and Ђ). "
    "After transliteration, ignoring whitespace, hyphens, case and punctuation, the adopted text differs from it in 7 "
    "places, each corrected to the gazette's wording (rs_banking.py RS_GAZETTE_59_13): 'uređuje se' for 'uređuju se' (čl. "
    "1, čl. 5 st. 3, čl. 36 st. 2), 'smatra se' for 'smatraju se' (čl. 29), 'na pojedinačnoj ili konsolidovanoj osnovi' "
    "for 'na pojedinačnom ili konsolidovanom osnovu' (čl. 30), 'tijelima koje' for 'tijelima koji' (čl. 31) and 'broj' "
    "for 'br.' (čl. 41). After them the texts are the same word for word. Then compared again keeping case and the marks "
    ". , ; : ( ) / (rs_education option 'strict', MH-362): 11 more differences, each corrected to the gazette's wording "
    "(rs_banking.py RS_STRICT_59_13): 8 commas (čl. 4, 17, 22, 30, 34, 41, 42) and 3 in case: 'Odluka … o "
    "makroprudencijalnoj kontroli' (čl. 2 t. e)) and 'Upravnog odbora' twice in čl. 27. After them the texts are the same "
    "token for token, and 8 quotes of norms.jsonl that cite the changed sentences were brought in line. The adopted text prints the chapter titles 'I "
    "OSNOVNE ODREDBE', the gazette 'I - ОСНОВНЕ ОДРЕДБЕ'; kept. The paragraph numbers of čl. 19, 24 and 27, which the .doc "
    "lacks, were taken from the gazette page.",
    "4/17 was checked against its gazette page only in part: the Ministry of Finance's PDF of the bank law 4/17 continues "
    "into this amending law and stops in its čl. 1, at point d) of the new čl. 5 st. 1; those 178 words are the same as the "
    "adopted text, also keeping case and the marks . , ; : ( ) / (206 tokens; rs_education 'strict' with 'strict_page' "
    "and 'strict_through', MH-372), and the inserted text in that part has the gazette's case. The rest of 4/17 (from "
    "čl. 1 point d) to čl. 13) was not compared with a gazette page; the adopted "
    "text's 'Odbora za restrukturirinje' (new čl. 22b st. 2) is kept as printed there.",
    "How 4/17 was read: čl. 1 replaces čl. 5 whole (its three paragraphs become two); čl. 2, 4, 6 and 9 insert čl. 6a, 18a, "
    "20a, 22a and 22b, which have no titles (the law has none); čl. 8 replaces čl. 22 st. 1 t. a), adds 'Statutom i' after "
    "'u skladu sa' in st. 2 and replaces 'sa pravima i dužnostima koja odredi direktor Agencije' with 'sa istim pravima i "
    "dužnostima'; čl. 10 inserts its words after 'mjera' in čl. 30 t. b).",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2013–2026 (gazette_toc.py, read 2026-12-15, MH-318) list "
    "no other act amending this law; unchecked issues (no act listed, PDF not conclusive): 2014/039, 105; 2016/075, 099; "
    "2018/055, 110; 2020/113; 2021/003; 2022/116; 2024/074, 104. The Assembly's list ('Agenciji za bankarstvo', 2026-12-15) "
    "shows the same two laws. The Banking Agency of RS posts 'Zakon_o_ABRS.pdf' (abrs.ba): the Assembly's adopted text of "
    "59/13 followed by the 4/17 amending law, not a consolidation; its words are those of the adopted text of 59/13.",
]

ACTS = [
    {
        "slug": "zakon-o-bankama-republike-srpske",
        "strict": True,   # compared with case and punctuation too (MH-362)
        "title": "Zakon o bankama Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 4/17, 19/18, 54/19, 63/24, 45/25",
        "published": {"issue": "4/17", "date": "2017-01-17",
                      "source": "the masthead of Službeni glasnik Republike Srpske 4/17 on its gazette page ('Уторак, "
                                "17. јануар 2017. године')"},
        "base": {"act": "4/17", "url": ASSEMBLY + "Zakon%20o%20bankama%20Republike%20Srpske_la.zip",
                 "file": "Zakon_o_bankama_Republike_Srpske_la.zip"},
        "title_above": True,
        "labels_from_gazette": True,
        "label_skip_titles": True,
        "label_dashes": True,
        "label_loose": True,
        "text_fixes": RS_TEXT_FIXES_4_17,
        "text_fixes_all": [("konsolidovanoj osnovi", "konsolidovanom osnovu", 22, ["čl. 14", "čl. 105", "čl. 117"]),
                           ("konsolidivanoj osnovi", "konsolidivanom osnovu", 1)],
        "gazette_pages": {
            "4/17": dict(GAZETTE_4_17, start="ЗАКОН\nО БАНКАМА РЕПУБЛИКЕ СРПСКЕ", end="Број: 02/1-021-1571/16",
                         drop=[MASTHEAD]),
            "54/19": {"url": wayback("20191013232950", MF_NET, "PAO/PublishingImages/Pages/default/Закон о измјени и допуни "
                                                               "Закона о банкама СГ 54_19.pdf"),
                      "file": "SG_54-19_Zakon_o_izmjeni_Zakona_o_bankama.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНИ ЗАКОНА О БАНКАМА", "end": "Број: 02/1-021-584/19"},
            "63/24": {"url": wayback("20251107115437", MF_RS, "PAO/PublishingImages/Pages/default/Закон о допуни Закона о "
                                                              "банкама Републике Српске, СГ РС 63-24.pdf"),
                      "file": "SG_63-24_Zakon_o_dopuni_Zakona_o_bankama.pdf",
                      "start": "ЗАКОН\nО ДОПУНИ ЗАКОНА О БАНКАМА", "end": "Број: 02/1-021-772/24"},
            "45/25": {"url": wayback("20251123182016", MF_RS, "PAO/PublishingImages/Pages/default/Закон о измјенама и допунама "
                                                              "Закона о банкама Републике Српске СЛГЛ 4525.pdf"),
                      "file": "SG_45-25_Zakon_o_izmjenama_i_dopunama_Zakona_o_bankama.pdf",
                      "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О БАНКАМА", "end": "Број: 02/1-021-650/25"},
        },
        "amendments": [
            # The correction (Ispravka) of the Assembly's secretary general has no adopted text: its one edit is
            # transcribed from the gazette page (a scan with an OCR text layer, which misreads letters: "члаиу").
            {"act": "19/18", "transcribed": True, "file": "SG_19-18_Ispravka_Zakona_o_bankama.pdf",
             "url": wayback("20191015210843", MF_NET, "Documents/Закон о банкама Републике Српске_исправка СГ РС 19_18.pdf")},
            {"act": "54/19", "url": ASSEMBLY + "Zak%20o%20izm%20zak%20bankama_la.zip", "file": "Zak_o_izm_zak_bankama_la.zip",
             "end": "Broj:02/1-021-584/19", "compare": True, "strict": True,
             "gazette_wording": [("(„Službeni glasnika Republike", "(„Službeni glasnik Republike")]},
            {"act": "63/24", "url": ASSEMBLY + "lat_zakon_o_dop_zakona_o_bankama_rs_la.zip",
             "file": "lat_zakon_o_dop_zakona_o_bankama_rs_la.zip", "end": "Broj: 02/1-021-772/24", "compare": True, "strict": True},
            {"act": "45/25", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zakona_o_bankama_rs_2_la.zip",
             "file": "lat_zakon_o_izmj_i_dop_zakona_o_bankama_rs_2_la.zip", "end": "Broj: 02/1-021- 650/25", "compare": True, "strict": True,
             # the last two: the strict comparison (case and punctuation, MH-372)
             "gazette_wording": [("samo primjenom dugih mjera", "samo primjenom drugih mjera"),
                                 ("ispred riječi „Banka“", "ispred riječi: „Banka“"),
                                 ("„4, 5. i 9.“\nTačka 37)", "„4, 5. i 9.“.\nTačka 37)")]},
        ],
        "corrections": [{"op": "replace", "article": c[0], "old": c[1], "new": c[2], "count": (c[3:] or (1,))[0]}
                        for c in RS_GAZETTE_4_17 + RS_STRICT_4_17]
                       + [{"op": "replace", "article": "čl. 286", "field": "heading", "old": "Bosne i Hecegovine i",
                           "new": "Bosne i Hercegovine i"}],
        "notes": NOTES_BANKE,
        "recipe": "rs_banking.py",
        "other_urls": [LIST + "?combine=bankama", LIST + "/zakon-o-bankama-republike-srpske",
                       LIST + "/zakon-o-izmjeni-zakona-o-bankama-republike-srpske",
                       LIST + "/zako-o-dopuni-zakona-o-bankama-republike-srpske",
                       LIST + "/zakon-o-izmjenama-i-dopunama-zakona-o-bankama-republike-srpske-0"],
    },
    {
        "slug": "zakon-o-agenciji-za-bankarstvo-republike-srpske",
        "strict": True,   # compared with case and punctuation too (MH-362)
        "title": "Zakon o Agenciji za bankarstvo Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 59/13, 4/17",
        "published": {"issue": "59/13", "date": "2013-07-15", "source": TOC},
        "base": {"act": "59/13", "url": ASSEMBLY + "Zakon_o_agenciji_za_bankarstvo_la.zip",
                 "file": "Zakon_o_agenciji_za_bankarstvo_la.zip"},
        "labels_from_gazette": True,
        "label_loose": True,
        "gazette_pages": {
            "59/13": {"url": wayback("20191017055305", MF_NET, "Documents/Закон о Агенцији за банкарство Републике Српске СГ "
                                                               "РС 59_13.pdf"),
                      "file": "SG_59-13_Zakon_o_Agenciji_za_bankarstvo_Republike_Srpske.pdf", "decode": "shifted_cyrillic",
                      "start": "ЗАКОН\nО АГЕНЦИЈИ ЗА БАНКАРСТВО РЕПУБЛИКЕ СРПСКЕ", "end": "Број: 01-1517/13"},
            # the end of the bank law's PDF of 4/17: this amending law from its title to čl. 1, new čl. 5 st. 1 t. d)
            # '… posredni i neposredni nadzor', where the copy stops (the strict check of 4/17, MH-372)
            "4/17 (part)": dict(GAZETTE_4_17, start="ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О АГЕНЦИЈИ ЗА", end=None),
        },
        # The gazette page of 4/17 (the Ministry of Finance's PDF of the bank law, which goes on into the agency law's
        # amendment and stops in its čl. 1, point d) is not used for the lookups; the words it prints of this law are
        # compared with the adopted text keeping case and punctuation ("strict_page", "strict_through", MH-372).
        "amendments": [
            {"act": "4/17", "url": ASSEMBLY + "Zakon%20o%20izmj%20i%20dop%20Zakona%20o%20%20Agenciji%20za%20bankarstvo_la.zip",
             "file": "Zakon_o_izmj_i_dop_Zakona_o__Agenciji_za_bankarstvo_la.zip", "end": "Broj: 02/1-021-1573/16",
             "strict": True, "strict_page": "4/17 (part)",
             "strict_through": "d) izdavanje i oduzimanje štedno-kreditnim organizacijama dozvole za rad i drugih "
                               "odgovarajućih akata u skladu sa svojim ovlašćenjima, posredni i neposredni nadzor"},
        ],
        "corrections": [{"op": "replace", "article": c[0], "old": c[1], "new": c[2], "count": (c[3:] or (1,))[0]}
                        for c in RS_GAZETTE_59_13 + RS_STRICT_59_13],
        "notes": NOTES_AGENCIJA,
        "recipe": "rs_banking.py",
        "other_urls": [LIST + "?combine=Agenciji%20za%20bankarstvo", LIST + "/zakon-o-agenciji-za-bankarstvo-republike-srpske",
                       LIST + "/zakon-o-izmjenama-i-dopunama-o-agenciji-za-bankarstvo-republike-srpske",
                       "https://abrs.ba/wp-content/uploads/2023/10/Zakon_o_ABRS.pdf"],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--only", choices=[a["slug"] for a in ACTS], help="build one act")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    for act in ACTS:
        if not args.only or act["slug"] == args.only:
            rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
