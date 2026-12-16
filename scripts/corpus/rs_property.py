#!/usr/bin/env python3
"""Ingests the RS Zakon o stvarnim pravima (roadmap phase 4, inheritance and property sweep, stage 1; MH-389, the RS law
left over from MH-135).

  python3 scripts/corpus/rs_property.py [--offline] [--compare]

No official consolidated text exists (the gazette's e-RP database is paid), so the act is built as the other RS laws are,
by rs_education.build: the National Assembly's adopted Latin text of 124/08 (narodnaskupstinars.net, a legacy .doc in a
ZIP) is split, compared word by word with the gazette page of 124/08 and put in the gazette's wording (GAZETTE_124_08),
and the amending laws and the decisions of the Constitutional Court of RS are applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-stvarnim-pravima.json.

Gazette pages (MH-404): the Republička uprava za geodetske i imovinsko-pravne poslove posted the gazette pages of 124/08,
the Ispravka 3/09, 58/09, 95/11, 60/15 and 107/19 as one PDF (RGURS), read from the Wayback Machine. 124/08 is checked
word by word, with case and punctuation (strict), and put in the gazette's wording; its page gives back the paragraph
numbers ('(2)') the .doc keeps as Word list numbering (rs_education.restore_labels). The Ispravka is applied from its page;
the adopted texts of the amending laws are compared with their pages. MH-389 had compared the .doc only with the Ministry
of Justice of RS's Cyrillic PDF of the adopted law, which has the adopted wording, not the gazette's.

Script (MH-412): the gazette prints the act in Cyrillic, so the finished Latin text is written in Cyrillic (to_cyrillic.py)
and checked against the same gazette pages read in Cyrillic (cyrillic(): the base letter for letter against 124/08 read with
yu_font.cyrillic_paragraphs, the inserted texts against the amendments' Cyrillic pages, 21/26 against the Assembly's
Cyrillic adopted text). articles.jsonl is Cyrillic; the edit list and the corrections stay Latin.

  zakon-o-stvarnim-pravima   Zakon o stvarnim pravima 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15,
                             18/16 (U-27/14), 107/19, 1/21 (U-5/20), 119/21 (U-105/20), 21/26.

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's Latin text and the gazette page of 124/08.
"""
import argparse
import difflib
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
# Gazette pages of 124/08, the Ispravka 3/09, 58/09, 95/11, 60/15 and 107/19, as one PDF of 48 pages ('Закон о стварним
# правима са измјенама и допунама') posted by the Republička uprava za geodetske i imovinsko-pravne poslove (rgurs.org,
# 'Zakonska regulativa' > 'Zakoni'), read from the Wayback Machine (rgurs.org does not answer; MH-404). 124/08, 3/09 and
# 58/09 are set in the Cyrillic YU font 'CirTimes New Roman', whose text layer reads as YU-coded Latin ('Slu`beni', '^lan');
# yu_font.decode reads it as its Latin transliteration (for the comparison with the Latin adopted text) and
# yu_font.cyrillic_paragraphs as the Cyrillic it shows (CYRILLIC_PAGES). All pages are the Cyrillic edition (MH-407).
RGURS = ("https://web.archive.org/web/20230314105546id_/https://www.rgurs.org/uploads/laws/60_1.%20%D0%97%D0%B0%D0%BA%D0%BE"
         "%D0%BD%20%D0%BE%20%D1%81%D1%82%D0%B2%D0%B0%D1%80%D0%BD%D0%B8%D0%BC%20%D0%BF%D1%80%D0%B0%D0%B2%D0%B8%D0%BC%D0%B0%20"
         "%D1%81%D0%B0%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD%D0%B0%D0%BC%D0%B0%20%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0"
         "%B0%D0%BC%D0%B0.pdf")
RGURS_FILE = "RGURS_zakon_o_stvarnim_pravima_sa_izmjenama.pdf"
COURT = "https://www.ustavnisud.org/database/pdf/"

GREEK_IOTA = "Ι"   # U+0399, typed for the Roman numeral I in three chapter titles of the .doc


# Where the adopted text of 124/08 is worded otherwise than the gazette page (MH-404): (article, paragraph or title field,
# adopted words, gazette words[, count]), each found in that paragraph or title exactly once (or count times). The gazette's
# words are copied from the page; the differences are the gazette's language editing: 'ovog' for 'ovoga' (text_fixes_all),
# 'tog', 'svog', 'onog' for 'toga', 'svoga', 'onoga', 'njen' for 'njezin', 'sprovesti' for 'provesti', 'slijednik' for
# 'sljednik', 'trpjeti' for 'trpiti', 'iskorišćavanje' for 'iskorištavanje', 'ništavan' for 'ništav', 'st.' / 'čl.' for
# 'stavova' / 'članova', and word order and case endings in a few sentences.
GAZETTE_124_08 = [
    ("čl. 1", 1, "zakonom uređuje se", "zakonom uređuju se"),
    ("čl. 9", "heading", "i njezine pripadnosti", "i njene pripadnosti"),
    ("čl. 33", 1, "ili jamstvom", "ili jemstvom"),
    ("čl. 47", 2, "nije bilo upisana", "nije bila upisana"),
    ("čl. 59", 5, "zahtijeva uspostavu prijašnjeg", "zahtijeva uspostavljanje prijašnjeg"),
    ("čl. 60", "heading", "tuđim materijalo", "tuđim materijalom"),
    ("čl. 65", 1, "na obe obale", "na obje obale"),
    ("čl. 67", 4, "snose njezini suvlasnici", "snose njeni suvlasnici"),
    ("čl. 69", 1, "su sporne, onda", "su sporni, onda"),
    ("čl. 69", 5, "s njim označi", "s tim označi"),
    ("čl. 70", 2, "s obe strane", "s obje strane"),
    ("čl. 70", 3, "Odredbe stavova 1", "Odredbe st. 1"),
    ("čl. 71", 3, "Odredbe stavova 1", "Odredbe st. 1"),
    ("čl. 73", 2, "se nalazila prije", "se nalazilo prije"),
    ("čl. 76", 5, "dužan trpiti, ovlašćen", "dužan trpjeti, ovlašćen"),
    ("čl. 80", 2, "raspolaže s njim", "raspolaže njim"),
    ("čl. 82", 1, "površine toga samostalnog", "površine tog samostalnog"),
    ("čl. 82", 4, "površina toga stana", "površina tog stana"),
    ("čl. 84", 3, "svojine posebnoga dijela", "svojine posebnog dijela"),
    ("čl. 85", 2, "položaj, veličina i", "položaj, veličinu i"),
    ("čl. 85", 2, "i oznaka posebnog", "i oznaku posebnog"),
    ("čl. 90", 5, "proglasi ništavim i", "proglasi ništavnim i"),
    ("čl. 90", 7, "odredbama stavova 1", "odredbama st. 1"),
    ("čl. 92", 2, "člana ništav je", "člana ništavan je"),
    ("čl. 95", 1, "koji provodi promjene", "koji sprovodi promjene"),
    ("čl. 96", 1, "o svome trošku", "o svom trošku"),
    ("čl. 96", 2, "gasa, plinske energije", "gasa, gasne energije"),
    ("čl. 96", 3, "ili iskorištava na", "ili iskorišćava na"),
    ("čl. 101", 3, "određeno stavova 1", "određeno st. 1"),
    ("čl. 101", 4, "nakon sprovedne ocjene", "nakon sprovedene ocjene"),
    ("čl. 107", 1, "svojina onoga posebnoga dijela", "svojina onog posebnog dijela"),
    ("čl. 110", 1, "lica zaključio pravne", "lica zaključilo pravne"),
    ("čl. 111", 4, "stvar njezinom vlasniku", "stvar njenom vlasniku"),
    ("čl. 114", 3, "vlasnik vrjednije stvari", "vlasnik vrednije stvari"),
    ("čl. 117", 1, "njenim pripadkom", "njenim pripatkom"),
    ("čl. 120", 1, "predati onome ko", "predati onom ko"),
    ("čl. 120", 2, "bez odlaganja predati", "bez odgađanja predati"),
    ("čl. 121", 1, "za njezinog vlasnika", "za njenog vlasnika"),
    ("čl. 121", 3, "za njezino čuvanje", "za njeno čuvanje"),
    ("čl. 123", 2, "naknadu na jednake dijelove", "naknadu u jednakim dijelovima"),
    ("čl. 123", 4, "za njezina vlasnika", "za njenog vlasnika"),
    ("čl. 123", 4, "odredi pravični iznos", "odredi pravičan iznos"),
    ("čl. 124", 1, "odbiju primiti stvar", "odbiju da prime stvar"),
    ("čl. 124", 1, "dobijen njezinom prodajom", "dobijen njenom prodajom"),
    ("čl. 124", 2, "ili njezin sopstvenik", "ili njen sopstvenik"),
    ("čl. 126", 2, "2) Pravo na", "2) Prava na"),
    ("čl. 127", 3, "o svome trošku", "o svom trošku"),
    ("čl. 131", 2, "prvom predana", "prvom predata"),
    ("čl. 132", 2, "člana prouzrokavana šteta", "člana prouzrokovana šteta"),
    ("čl. 137", 2, "odricanju datoj u", "odricanju datom u"),
    ("čl. 140", 3, "s jednoga zaloga", "s jednog zaloga"),
    ("čl. 141", 5, "sve njezine pripadnosti", "sve njene pripadnosti"),
    ("čl. 147", 2, "2) Ništave su", "2) Ništavne su"),
    ("čl. 147", 3, "3) Ništave su", "3) Ništavne su"),
    ("čl. 147", 4, "4) Ništave su", "4) Ništavne su"),
    ("čl. 149", 1, "uknjižbom toga prava", "uknjižbom tog prava"),
    ("čl. 153", 2, "lica (nadhipoteka), uz", "lica (nathipoteka), uz"),
    ("čl. 153", 3, "sticaocu nadhipoteke, može", "sticaocu nathipoteke, može"),
    ("čl. 153", 3, "odnosno nadhipoteke, ili", "odnosno nathipoteke, ili"),
    ("čl. 153", 3, "odnosno nadhipotekarnog povjerioca", "odnosno nathipotekarnog povjerioca"),
    ("čl. 153", "heading", "i nadhipoteka", "i nathipoteka"),
    ("čl. 159", 1, "čuva pažnjom", "čuva s pažnjom"),
    ("čl. 160", 1, "zalog pažnjom", "zalog s pažnjom"),
    ("čl. 164", 2, "je ništava", "je ništavna"),
    ("čl. 175", 2, "odrekao svoga založnog", "odrekao svog založnog"),
    ("čl. 177", 1, "brisanjem toga prava", "brisanjem tog prava"),
    ("čl. 178", 1, "pravnog sljednika", "pravnog slijednika"),
    ("čl. 184", 1, "od posljednjega od", "od posljednjeg od"),
    ("čl. 184", 1, "pravne sljednike,\nv", "pravne slijednike,\nv"),
    ("čl. 184", 6, "obavijestiti onoga koji", "obavijestiti onog koji"),
    ("čl. 185", 1, "postupku provedeno namirenje", "postupku sprovedeno namirenje"),
    ("čl. 186", 1, "ovlašćuje svoga nosioca", "ovlašćuje svog nosioca"),
    ("čl. 187", 2, "ovlašćen služiti se poslužnom", "ovlašćen da se služi poslužnom"),
    ("čl. 187", 3, "ovlašćen služiti se poslužnom", "ovlašćen da se služi poslužnom"),
    ("čl. 189", 1, "uknjižbom toga prava", "uknjižbom tog prava"),
    ("čl. 190", 1, "odredbe člana 55", "odredbe čl. 55"),
    ("čl. 191", 2, "prije predana, ako", "prije predata, ako"),
    ("čl. 192", 2, "postupku izvlaštenja, komasacije", "postupku izvlašćenja, komasacije"),
    ("čl. 193", 4, "sprovodi izvlaštenje, te", "sprovodi izvlašćenje, te"),
    ("čl. 193", 4, "drugačije sporazumile", "drugačije sporazumjele"),
    ("čl. 197", 2, "upis stečenoga prava", "upis stečenog prava"),
    ("čl. 198", 1, "izvršavajući njezin sadržaj", "izvršavajući njen sadržaj"),
    ("čl. 198", 3, "izvršio njezin sadržaj", "izvršio njen sadržaj"),
    ("čl. 199", 1, "pravu onoga koji", "pravu onog koji"),
    ("čl. 204", 1, "nije n drugačije", "nije drugačije"),
    ("čl. 209", 1, "isključiti niti ograničiti", "isključiti ni ograničiti"),
    ("čl. 214", 1, "mora trpiti ili", "mora trpjeti ili"),
    ("čl. 214", 3, "red se utvrđuje po", "red utvrđuje se po"),
    ("čl. 215", 2, "je njezin pripadak", "je njen pripadak"),
    ("čl. 215", 4, "mora trpiti da", "mora trpjeti da"),
    ("čl. 215", 4, "ga ovlaštava ta", "ga ovlašćuje ta"),
    ("čl. 215", 5, "prirode toga prava", "prirode tog prava"),
    ("čl. 216", 1, "je drugačije zakonom određeno", "je zakonom drugačije određeno"),
    ("čl. 219", 2, "pravo crpiti vodu", "pravo crpjeti vodu"),
    ("čl. 219", 3, "dužan trpiti, kao", "dužan trpjeti, kao"),
    ("čl. 219", 3, "d) provoditi dim", "d) sprovoditi dim"),
    ("čl. 222", 2, "sa svoga odvraća", "sa svog odvraća"),
    ("čl. 223", 1, "državina toga prava", "državina tog prava"),
    ("čl. 226", 1, "na njezinoj površini", "na njenoj površini"),
    ("čl. 226", 1, "za iskorištavanje njegove", "za iskorišćavanje njegove"),
    ("čl. 226", 2, "na njezinoj površini", "na njenoj površini"),
    ("čl. 227", 1, "za sprovođenje tekućina", "za provođenje tekućina"),
    ("čl. 228", 1, "kišnica otiče na", "kišnica otječe na"),
    ("čl. 229", 1, "mora trpiti", "mora trpjeti"),
    ("čl. 235", 3, "umanjujući njezin sadržaj", "umanjujući njen sadržaj"),
    ("čl. 235", 5, "i iskorištavanja poslužne", "i iskorišćavanja poslužne"),
    ("čl. 235", 6, "upotrebe i iskorištavanja.", "upotrebe i iskorišćavanja."),
    ("čl. 236", 3, "vrijednost onoga što", "vrijednost onog što"),
    ("čl. 236", "heading", "Vanredni popravci", "Vanredne popravke"),
    ("čl. 239", 3, "i iskorištavanje poslužne", "i iskorišćavanje poslužne"),
    ("čl. 247", 1, "koja svoga nosioca", "koja svog nosioca"),
    ("čl. 247", 1, "ili njezinim dijelom", "ili njenim dijelom"),
    ("čl. 248", 1, "propuštati, ovlaštenik ima", "propuštati, ovlašćenik ima"),
    ("čl. 249", 1, "izvršavanja toga prava", "izvršavanja tog prava"),
    ("čl. 251", 1, "ovlašćenik se ima", "ovlašćenik ima"),
    ("čl. 251", 1, "pravo štititi od", "pravo da se štiti od"),
    ("čl. 258", 4, "zahtijeva plodouživatelj koji", "zahtijeva plodouživalac koji"),
    ("čl. 258", 4, "i iskorištavanje poslužne", "i iskorišćavanje poslužne"),
    ("čl. 262", 2, "za korišćenje povlasne", "za korišćenjem povlasne"),
    ("čl. 263", 1, "dijela podjeljene povlasne", "dijela podijeljene povlasne"),
    ("čl. 263", 2, "je podjeljena poslužna", "je podijeljena poslužna"),
    ("čl. 263", "heading", "Podjeljene povlasne", "Podijeljene povlasne"),
    ("čl. 275", 1, "je razdjeljena", "je razdijeljena"),
    ("čl. 280", "heading", "lične prirodi", "lične prirode"),
    ("čl. 286", 3, "je toga prava", "je tog prava"),
    ("čl. 287", 1, "je ništava", "je ništavna"),
    ("čl. 300", 3, "prometu vrjednija s", "prometu vrednija s"),
    ("čl. 303", 5, "samostalni objekt stvarnih", "samostalni objekat stvarnih"),
    ("čl. 303", 6, "državinu toga prava", "državinu tog prava"),
    ("čl. 303", 6, "prava se primjenjuju odredbe", "prava primjenjuju se odredbe"),
    ("čl. 308", 2, "kad on primi", "kad ono primi"),
    ("čl. 308", 2, "lice koja ga", "lice koje ga"),
    ("čl. 310", 4, "u njezinu korist", "u njenu korist"),
    ("čl. 323", 3, "prestane trpiti da", "prestane trpjeti da"),
    ("čl. 324", 1, "Ako posebni zakonom", "Ako posebnim zakonom"),
    ("čl. 324", 1, "pravnog sljednika, ako", "pravnog slijednika, ako"),
    ("čl. 324", 2, "su provedeni u", "su sprovedeni u"),
    ("čl. 324", 3, "pravnog sljednika dotadašnjeg", "pravnog slijednika dotadašnjeg"),
    ("čl. 325", 1, "pravnog sljednika, a", "pravnog slijednika, a"),
    ("čl. 327", 1, "svojini, provešće se", "svojini sprovešće se"),
    ("čl. 328", 1, "svojini provešće se", "svojini sprovešće se"),
    ("čl. 328", 3, "vlasnika, koje u", "vlasnika, koji u"),
    ("čl. 328", 5, "se provesti u", "se sprovesti u"),
    ("čl. 328", 5, "korist zadnjeg nosioca", "korist posljednjeg nosioca"),
    ("čl. 328", 5, "od knjižnoga prednika", "od knjižnog prednika"),
    ("čl. 328", 6, "to dokazauje pred", "to dokazuje pred"),
    ("čl. 334", 3, "već provedeni upisi", "već sprovedeni upisi"),
    ("čl. 334", 4, "knjigu je dužan u", "knjigu dužan je u"),
    ("čl. 335", 1, "trošku provelo prenamjenu", "trošku sprovelo prenamjenu"),
    ("čl. 335", 1, "kao posebnoga dijela", "kao posebnog dijela"),
    ("čl. 335", 2, "o svome trošku", "o svom trošku"),
    ("čl. 335", 3, "zakona provedena prenamjena", "zakona sprovedena prenamjena"),
    ("čl. 336", 1, "trošku provelo u", "trošku sprovelo u"),
    ("čl. 336", 2, "o svome trošku", "o svom trošku"),
    ("čl. 341", 4, "troškove popravka", "troškove popravke"),
    ("čl. 348", 5, "člana ništavi su", "člana ništavni su"),
    ("čl. 349", 2, "u državnom svojini", "u državnoj svojini"),
    ("čl. 349", 3, "Odredbe stavova 1", "Odredbe st. 1"),
    ("čl. 351", 2, "agencija Organizacija Ujedinjenih", "agencija Organizacije Ujedinjenih"),
    ("čl. 352", 1, "iz članova 350", "iz čl. 350"),
    ("čl. 353", 1, "Odredbe članova 350", "Odredbe čl. 350"),
    ("čl. 353", 1, "za povraćaj ili", "za povrat ili"),
    ("čl. 354", 1, "iz članova 350", "iz čl. 350"),
    ("čl. 357", 1, "dana 01.07.2009", "dana 1. jula 2009"),
]

# Paragraphs the gazette words so differently (citations of gazettes, list punctuation) that they are taken whole from the
# page; its quotation marks “…” are written „…“ as in the rest of the text.
GAZETTE_124_08_WHOLE = [
    ("čl. 349", 1,
     "(1) Na promet i raspolaganje nepokretnostima u svojini Republike do donošenja posebnih propisa, primjenjivaće se odredbe ovog zakona, Zakona o privremenoj zabrani raspolaganja državnom imovinom Republike Srpske („Službeni glasnik Republike Srpske“, br. 32/05, 32/06, 100/06, 44/07, 86/07), Zakona o zemljišnim knjigama Republike Srpske („Službeni glasnik Republike Srpske“, broj 74/02), Sporazuma o pitanjima sukcesije („Službeni glasnik BiH“ /dodatak - Međunarodni ugovori/ br. 10/01 i 41/01), Odluke o sprovođenju Aneksa „G“ Sporazuma o pitanjima sukcesije na teritoriji BiH („Službeni glasnik BiH“, broj 2/04), Odluke o obavezi zaštite državne imovine, finansijskih potraživanja i dugovanja pravnih lica iz BiH u drugim državama bivše SFRJ („Službeni glasnik BiH“, broj 2/04), međudržavnih ugovora o rješavanju imovinsko-pravnih odnosa između država nastalih raspadom bivše SFRJ, te drugih propisa."),
    ("čl. 350", 1,
     "Poljoprivredna i druga zemljišta, zgrade, stanovi i poslovne prostorije kao posebni dijelovi zgrada u društvenoj, odnosno državnoj svojini ne mogu biti predmet prenosa, otuđivanja, zamjenjivanja i drugog oblika raspolaganja ako su pribavljeni u društvenu svojinu na osnovu:\na) Zakona o agrarnoj reformi i kolonizaciji („Službeni list DFJ“, broj 64/45, „Službeni list FNRJ“, br. 16/46, 24/46, 99/46, 101/47, 105/48, 4/51 i 19/51 i „Službeni list SRBiH“, broj 41/67),\nb) Zakona o agrarnoj reformi i kolonizaciji u NR BiH („Službeni list NRBiH“, br. 2/46, 18/46, 20/47, 29/47 i 14/51 i „Službeni list SRBiH“, broj 41/67),\nv) Zakona o poljoprivrednom zemljišnom fondu društvene svojine i dodjeljivanju zemlje poljoprivrednim organizacijama („Službeni list FNRJ“, broj 23/53 i „Službeni list SFRJ“, broj 10/65),\ng) Zakona o postupanju sa imovinom koju su sopstvenici morali napustiti u toku okupacije i imovinom koja im je oduzeta od strane okupatora i njegovih pomagača („Službeni list DFJ“, br. 36/45 i 52/45 i „Službeni list FNRJ“, br. 64/46, 104/46, 88/47, 99/48 i 77/49),\nd) Zakona o nacionalizaciji privatnih privrednih preduzeća („Službeni list FNRJ“, br. 98/46, 99/46, 35/48, 68/48 i 27/53),\nđ) Zakona o nacionalizaciji najamnih zgrada i građevinskog zemljišta („Službeni list FNRJ“, br. 52/58, 3/59, 24/61 i 1/63),\ne) Osnovnog zakona o eksproprijaciji („Službeni list FNRJ“, broj 28/47), ako raniji sopstvenici nisu na ime naknade dobili druge nepokretnosti,\nž) Osnovnog zakona o postupanju sa eksproprisanim i konfiskovanim šumskim posjedima („Službeni list FNRJ“, br. 61/46, 88/47, 106/49 i 4/51),\nz) Zakona o prelazu u državnu svojinu neprijateljske imovine i sekvestraciji nad imovinom odsutnih lica („Službeni list FNRJ“, br. 63/46 i 105/46),\ni) Zakona o prometu zemljišta i zgrada („Službeni list SFRJ“, br. 43/65, 67/65 i 17/69),\nj) Zakona o pravu svojine na poslovnim zgradama i poslovnim prostorijama („Službeni list SFRJ“, br. 23/79 i 26/86),\nk) Zakona o konfiskaciji imovine i o izvršenju konfiskacije („Službeni list FNRJ“, broj 40/45),\nl) Zakona o potvrdi i izmjenama i dopunama Zakona o konfiskaciji imovine i o izvršenju konfiskacije („Službeni list FNRJ“, broj 61/46) i\nlj) Zakona o iskorišćavanju poljoprivrednog zemljišta („Službeni list FNRJ“, broj 43/59)."),
    ("čl. 355", 1,
     "(1) Početkom primjene ovog zakona prestaje primjena sljedećih zakona u Republici Srpskoj:\na) Zakon o osnovnim svojinsko-pravnim odnosima („Službeni list SFRJ“, br. 6/80 i 36/90 i „Službeni glasnik Republike Srpske“, broj 38/03),\nb) Zakon o svojini na dijelovima zgrada („Službeni list SRBiH“, br. 35/77, 38/78 i 22/84),\nv) Zakon o nadziđivanju zgrada i pretvaranju zajedničkih prostorija u stanove u zgradama u društvenoj svojini („Službeni list SRBiH“, broj 32/87),\ng) Zakon o prometu nepokretnosti, („Službeni list SRBiH“, br. 38/78, 29/80, 4/89, 22/91, 21/92, 13/94),\nd) Zakon o pravu svojine na poslovnim zgradama i poslovnim prostorijama („Službeni list SRBiH“, br. 23/79 i 26/86),\nđ) Zakon o uknjiženju nepokretnosti u društvenoj svojini („Službeni list SR BiH“, broj 28/77),\ne) Zakon o agrarnoj reformi i kolonizaciji („Službeni list NRBiH“, br. 2/46, 18/46, 20/47, 37/49, 14/51 i 41/67),\nž) Zakon o postupku ukidanja zajedničkog prava svojine na bivšim kmetskim selištima („Službeni list SR BiH“, broj 22/73),\nz) Zakon o pravima i dužnostima republičkih organa u korišćenju sredstava u društvenoj svojini („Službeni list SRBiH“, br. 33/81 i 29/90),\ni) Zakon o komasaciji („Službeni list SRBiH“, broj 24/85),\nj) Zakon o arondaciji („Službeni list SRBiH“, broj 6/78),\nk) čl. 172. i 173. Zakona o vanparničnom postupku („Službeni glasnik SRBiH“, broj 10/89 i „Službeni glasnik Republike Srpske“, broj 74/05)."),
    ("čl. 355", 2,
     "(2) Stupanjem na snagu ovog zakona prestaje da važi Zakon o uzurpaciji („Službeni glasnik Republike Srpske“, broj 70/06)."),
]


# Where the strict comparison (case and the marks . , ; : ( ) /, rs_education 'strict') still finds the text worded otherwise
# than the gazette page after the corrections above (MH-404): mostly commas the gazette leaves out or adds, four full stops
# ending paragraphs (čl. 7 st. 5, čl. 8 st. 3, čl. 233 st. 1, čl. 250 st. 2) and čl. 218 st. 4 'stavom (3) ovog člana'.
GAZETTE_124_08_STRICT = [
    ("čl. 1", 3, "svojine, shodno", "svojine shodno"),
    ("čl. 2", 1, "ograničiti, samo", "ograničiti samo"),
    ("čl. 7", 5, "javnim dobrima", "javnim dobrima."),
    ("čl. 8", 3, "posebnu zaštitu", "posebnu zaštitu."),
    ("čl. 9", 1, "stvari, na", "stvari na"),
    ("čl. 21", 1, "zabranjena, svoje", "zabranjena svoje"),
    ("čl. 21", 3, "potraživanja, djelovaće", "potraživanja djelovaće"),
    ("čl. 32", 3, "suvlasnik, ima", "suvlasnik ima"),
    ("čl. 38", 1, "suvlasništva o", "suvlasništva, o"),
    ("čl. 39", 1, "suvlasništva, sud", "suvlasništva sud"),
    ("čl. 47", 1, "ovlašćenja, koje", "ovlašćenja koje"),
    ("čl. 55", 2, "vjeri, ako", "vjeri ako"),
    ("čl. 56", 3, "obaviješten, može", "obaviješten može"),
    ("čl. 56", 3, "žalbu, podnio", "žalbu podnio"),
    ("čl. 57", 1, "lice, koje", "lice koje"),
    ("čl. 66", 5, "vlasnike, na", "vlasnike na"),
    ("čl. 68", 1, "vlasnika, njegova", "vlasnika njegova"),
    ("čl. 70", 3, "stablo, primjenjuju", "stablo primjenjuju"),
    ("čl. 71", 1, "stabla, koji", "stabla koji"),
    ("čl. 73", 1, "nepokretnosti, na", "nepokretnosti na"),
    ("čl. 73", 1, "korišćenje, može", "korišćenje može"),
    ("čl. 73", 1, "radova, (", "radova ("),
    ("čl. 73", 2, "člana, dužno", "člana dužno"),
    ("čl. 73", 2, "upotrebom dovede", "upotrebom, dovede"),
    ("čl. 73", 2, "upotrebe, i", "upotrebe i"),
    ("čl. 74", 1, "vlasnika, moguće", "vlasnika moguće"),
    ("čl. 75", 2, "opasnosti, može", "opasnosti može"),
    ("čl. 75", 2, "člana, ako", "člana ako"),
    ("čl. 76", 2, "potiču, zahtijevaju", "potiču zahtijevaju"),
    ("čl. 80", 2, "vlasnika, da", "vlasnika da"),
    ("čl. 81", 5, "zajednički, ili", "zajednički ili"),
    ("čl. 81", 6, "zakona zajednički", "zakona, zajednički"),
    ("čl. 88", 3, "površinu, ujedno", "površinu ujedno"),
    ("čl. 89", 1, "dijelova, koji", "dijelova koji"),
    ("čl. 89", 2, "člana utvrdiće", "člana, utvrdiće"),
    ("čl. 90", 2, "dijelove, drugim", "dijelove drugim"),
    ("čl. 91", 3, "odnosima sud", "odnosima, sud"),
    ("čl. 94", 1, "svojina, dužan", "svojina dužan"),
    ("čl. 94", 2, "štetu, koju", "štetu koju"),
    ("čl. 94", 3, "Suvlasnik, na", "Suvlasnik na"),
    ("čl. 94", 3, "svojina, dužan", "svojina dužan"),
    ("čl. 96", 2, "dijela, duguje", "dijela duguje"),
    ("čl. 97", 1, "svojina, upravljaju", "svojina upravljaju"),
    ("čl. 99", 2, "poboljšanje, i", "poboljšanje i"),
    ("čl. 100", 1, "suvlasniku, koji", "suvlasniku koji"),
    ("čl. 101", 4, "nepokretnosti, koji", "nepokretnosti koji"),
    ("čl. 104", 5, "Suvlasnici, u", "Suvlasnici u"),
    ("čl. 104", 5, "nepokretnošću, dužni", "nepokretnošću dužni"),
    ("čl. 106", 2, "odricanja, potreban", "odricanja potreban"),
    ("čl. 112", 2, "odvajanjem ono", "odvajanjem, ono"),
    ("čl. 118", 1, "svojini, steći", "svojini steći"),
    ("čl. 119", 1, "stvar, stiče", "stvar stiče"),
    ("čl. 123", 4, "vlasnika odnosno", "vlasnika, odnosno"),
    ("čl. 127", 1, "stvari vlasnik", "stvari, vlasnik"),
    ("čl. 127", 3, "tužba, o", "tužba o"),
    ("čl. 129", 6, "stvari, odbiće", "stvari odbiće"),
    ("čl. 130", 6, "stvari osim", "stvari, osim"),
    ("čl. 132", 1, "vlasnik odnosno", "vlasnik, odnosno"),
    ("čl. 132", 3, "vlasnik činjenice", "vlasnik, činjenice"),
    ("čl. 132", 3, "svojina kao", "svojina, kao"),
    ("čl. 141", 2, "visina, ili", "visina ili"),
    ("čl. 146", 1, "posla, kome", "posla kome"),
    ("čl. 147", 1, "će radi", "će, radi"),
    ("čl. 150", 1, "donosioca, povjerilac", "donosioca povjerilac"),
    ("čl. 153", 3, "protivnom zalog", "protivnom, zalog"),
    ("čl. 153", 4, "protivljenja založnog", "protivljenja, založnog"),
    ("čl. 153", 4, "propast, i", "propast i"),
    ("čl. 159", 2, "dužnik, ili", "dužnik ili"),
    ("čl. 159", 4, "potraživanje, zahtijevati", "potraživanje zahtijevati"),
    ("čl. 164", 3, "nepokretnosti, na", "nepokretnosti na"),
    ("čl. 179", 2, "licu prestaje", "licu, prestaje"),
    ("čl. 182", 1, "nepokretnosti to", "nepokretnosti, to"),
    ("čl. 184", 1, "suvlasnik, mogu", "suvlasnik mogu"),
    ("čl. 184", 6, "amortizaciju, i", "amortizaciju i"),
    ("čl. 187", 2, "stvari, određuje", "stvari određuje"),
    ("čl. 187", 3, "stvari, određuje", "stvari određuje"),
    ("čl. 190", 1, "službenosti, primjenjuju", "službenosti primjenjuju"),
    ("čl. 194", 2, "člana, primjenjuju", "člana primjenjuju"),
    ("čl. 195", 3, "zakona, osniva", "zakona osniva"),
    ("čl. 198", 3, "održajem, mora", "održajem mora"),
    ("čl. 199", 1, "je postupajući", "je, postupajući"),
    ("čl. 199", 1, "knjige u", "knjige, u"),
    ("čl. 210", 2, "tereti, koji", "tereti koji"),
    ("čl. 214", 3, "službenosti njihov", "službenosti, njihov"),
    ("čl. 215", 5, "nepokretnosti, primjenjuju", "nepokretnosti primjenjuju"),
    ("čl. 218", 4, "stavom 3.ovog", "stavom (3) ovog"),
    ("čl. 219", 2, "zemljištu, mogu", "zemljištu mogu"),
    ("čl. 219", 2, "žir; ili", "žir ili"),
    ("čl. 219", 3, "zgradom, mogu", "zgradom mogu"),
    ("čl. 225", 3, "prozora, dužno", "prozora dužno"),
    ("čl. 233", 1, "njen sadržaj", "njen sadržaj."),
    ("čl. 239", 3, "plodouživanje nego", "plodouživanje, nego"),
    ("čl. 246", 1, "stvari, i", "stvari i"),
    ("čl. 250", 2, "zaštitu, na", "zaštitu na"),
    ("čl. 250", 2, "pretpostavljenog vlasnika", "pretpostavljenog vlasnika."),
    ("čl. 253", 2, "stvari, odnose", "stvari odnose"),
    ("čl. 253", 3, "plodouživanja nego", "plodouživanja, nego"),
    ("čl. 256", 3, "knjizi, prestaće", "knjizi prestaće"),
    ("čl. 257", 5, "knjizi, prestaće", "knjizi prestaće"),
    ("čl. 258", 5, "knjizi, prestaje", "knjizi prestaje"),
    ("čl. 260", 3, "sumnje smatra", "sumnje, smatra"),
    ("čl. 261", 1, "pretpostavki, koje", "pretpostavki koje"),
    ("čl. 261", 4, "knjizi, prestaće", "knjizi prestaće"),
    ("čl. 278", 1, "djeljivi shodno", "djeljivi, shodno"),
    ("čl. 283", 2, "tereta on", "tereta, on"),
    ("čl. 297", 1, "pogledu odgovarajućom", "pogledu, odgovarajućom"),
    ("čl. 300", 2, "građenja, primjenjuju", "građenja primjenjuju"),
    ("čl. 301", 3, "zgradom, ostaju", "zgradom ostaju"),
    ("čl. 306", 1, "lica, nije", "lica nije"),
    ("čl. 311", 2, "stvari odnosno", "stvari, odnosno", 2),
    ("čl. 322", 4, "oduzeta a", "oduzeta, a"),
    ("čl. 324", 2, "društvenoj odnosno", "društvenoj, odnosno"),
    ("čl. 325", 1, "zakona pretvara", "zakona, pretvara"),
    ("čl. 330", 2, "društvenoj odnosno", "društvenoj, odnosno"),
    ("čl. 331", 1, "površinu, koja", "površinu koja"),
    ("čl. 331", 2, "zemljišta, koje", "zemljišta koje"),
    ("čl. 332", 4, "zemljište, na", "zemljište na"),
    ("čl. 334", 1, "društvenoj odnosno", "društvenoj, odnosno"),
    ("čl. 335", 1, "organa, o", "organa o"),
    ("čl. 339", 1, "uređaji, koji", "uređaji koji"),
    ("čl. 342", 1, "lice, koje", "lice koje"),
    ("čl. 348", 1, "samouprave kao", "samouprave, kao"),
    ("čl. 351", 2, "Organizacije Ujedinjenih nacija", "Organizacije ujedinjenih nacija"),
]

def gazette_corrections() -> list[dict]:
    """GAZETTE_124_08, the chapter numeral of 'I ZALOŽNO PRAVO', GAZETTE_124_08_WHOLE and GAZETTE_124_08_STRICT as
    amend.py edits, in that order."""
    edits = [dict({"op": "replace", "article": a, ("field" if isinstance(where, str) else "paragraph"): where, "old": old,
                   "new": new}, **({"count": rest[0]} if rest else {})) for a, where, old, new, *rest in GAZETTE_124_08]
    # the adopted text numbers the first chapter of TREĆI DIO 'III ZALOŽNO PRAVO'; the gazette prints 'I - ZALOŽNO PRAVO'
    edits.append({"op": "replace", "article": "*", "field": "part", "old": "TREĆI DIO / III ZALOŽNO PRAVO",
                  "new": "TREĆI DIO / I ZALOŽNO PRAVO", "count": 47})
    for a, n, text in GAZETTE_124_08_WHOLE:
        edits.append({"op": "replace_paragraph", "article": a, "paragraph": n, "expect": text[:12], "text": text})
    return edits + [dict({"op": "replace", "article": a, ("field" if isinstance(where, str) else "paragraph"): where,
                          "old": old, "new": new}, **({"count": rest[0]} if rest else {}))
                    for a, where, old, new, *rest in GAZETTE_124_08_STRICT]


def fix(act: dict, articles: list[dict]) -> list[str]:
    """Division titles. Each part ('PRVI DIO' …) is printed on a line of its own, with no title, above its chapters ('I
    OSNOVNE ODREDBE', 'II PREDMET …'); the splitter joins the part with its first chapter ('PRVI DIO - I OSNOVNE
    ODREDBE') and nests the later chapters under it ('… / II PREDMET …'). Here 'part' is the part and the chapter ('PRVI
    DIO / II PREDMET I SADRŽAJ STVARNIH PRAVA'); ČETVRTI DIO has no chapters and keeps its title ('ČETVRTI DIO -
    DRŽAVINA'). The Greek iota the .doc types in three chapter numerals becomes the Latin I. Run before the comparison
    with the gazette page, so that each title is read once."""
    greek = sorted({a["part"] for a in articles if GREEK_IOTA in a.get("part", "")})
    for a in articles:
        if GREEK_IOTA in a.get("part", ""):
            a["part"] = a["part"].replace(GREEK_IOTA, "I")
    nested = set()
    for a in articles:
        m = re.match(r"^((?:PRVI|DRUGI|TREĆI|PETI) DIO) - ([IVXΙ]+ [^/]+?)(?: / (.+))?$", a.get("part", ""))
        if m:
            a["part"] = f"{m.group(1)} / {m.group(3) or m.group(2)}"
            nested.add(m.group(1))
    if len(nested) != 4:
        raise SystemExit(f"{act['slug']}: division titles not as expected: {sorted(nested)}")
    return ["Division titles: the parts ('PRVI DIO', 'DRUGI DIO', 'TREĆI DIO', 'PETI DIO') are printed with no title of "
            "their own, above chapters numbered I, II, …; 'part' is the part and its chapter ('DRUGI DIO / III PRAVO "
            "SVOJINE NAD NEPOKRETNOSTIMA'), and 'ČETVRTI DIO - DRŽAVINA', which has no chapters, keeps its title "
            "(rs_property.py, fix). TREĆI DIO's chapters are 'I ZALOŽNO PRAVO' (the adopted text: 'III'), 'II "
            "SLUŽBENOSTI', 'III REALNI TERETI', 'IV PRAVO GRAĐENjA'.",
            f"Chapter numerals the .doc types with the Greek capital iota ({len(greek)} division titles: 'Ι OSNOVNE ODREDBE', "
            "'Ι SVOJINA', 'ΙΙΙ PRAVO SVOJINE NAD NEPOKRETNOSTIMA') are written with the Latin I, as the gazette prints "
            "them (rs_property.py, fix)."]


# The act in Cyrillic (MH-412). The gazette prints it in Cyrillic (all its pages are the Cyrillic edition: MH-404,
# MH-407), so the finished Latin text, put word for word in the gazette's wording above, is written in Cyrillic
# (to_cyrillic) and checked: the base, as compared with the gazette page of 124/08, letter for letter against the same
# page read in the script it shows (yu_font.cyrillic_paragraphs: the Cyrillic YU font 'CirTimes New Roman'); every text
# an amendment puts in against that amendment's Cyrillic text; and the Latin transliteration of the result against the
# Latin text.
CYRILLIC_TITLE = "Закон о стварним правима"
# The 124/08, 3/09 and 58/09 pages read in Cyrillic: the same pages as `gazette_pages`, with the markers as they read so.
CYRILLIC_PAGES = {
    "124/08": {"url": RGURS, "file": RGURS_FILE, "decode": "yu_cyrillic", "start": "ЗАКОН\nО СТВАРНИМ ПРАВИМА",
               "end": "Број: 01-1877/08", "drop": [("ЈУ Службени гласник Републике Српске, Бања Лука", "Језик")]},
    "3/09": {"url": RGURS, "file": RGURS_FILE, "decode": "yu_cyrillic", "start": "ИСПРАВКУ\nЗакона о стварним правима",
             "end": "Број: 02-2-05/09"},
    "58/09": {"url": RGURS, "file": RGURS_FILE, "decode": "yu_cyrillic", "start": "Члан 1.\nУ Закону о стварним правима",
              "end": "Број: 01-960/09"},
}
# 21/26: no gazette page was found; the National Assembly's Cyrillic adopted text (its Latin text is the edit's source)
CYRILLIC_21_26 = {"url": ASSEMBLY + "ci/Zakon%20o%20izmj%20Zakona%20o%20stvarnim%20pravima.zip",
                  "file": "Zakon_o_izmj_Zakona_o_stvarnim_pravima_ci.zip", "end": "Број: 02/1-021-1667/25"}
# Latin terms the Cyrillic edition prints in Latin (čl. 53 st. 3, čl. 63 st. 4, …: 'clausula intabulandi')
KEEP_LATIN = frozenset({"clausula", "clausule", "intabulandi"})
# Words whose Latin digraph is two Cyrillic letters (none found in this act; the checks below would show one)
EXCEPTIONS: dict[str, str] = {}
# A chapter numeral at the start of a level of 'part' ('DRUGI DIO / III PRAVO …'): set in a Latin font on the page
ROMAN = re.compile(r"^([IVX]+) ")
# Latin letters typed for their Cyrillic look-alikes inside a Cyrillic word of a source (the 107/19 page 'којe', čl. 4;
# the 21/26 adopted text 'рјешавањa', čl. 1): read as the Cyrillic letters for the lookups (LOOKALIKES finds them)
LOOKALIKE_LETTERS = dict(zip("aeojpcxyAEOJPCXYTMHKB", "аеојрсхуАЕОЈРСХУТМНКВ"))
LOOKALIKE = re.compile(r"\w*[а-яА-Яђјљњћџ]\w*")


def lookalikes(text: str) -> tuple[str, list[str]]:
    """The text with Latin look-alike letters inside Cyrillic words read as Cyrillic, and the words so read."""
    found = []

    def fix(m: re.Match) -> str:
        w = m.group(0)
        if re.search(r"[A-Za-z]", w):
            found.append(w)
            return "".join(LOOKALIKE_LETTERS.get(c, c) for c in w)
        return w
    return LOOKALIKE.sub(fix, text), found


def cyrillic_field(text: str, field: str) -> str:
    from to_cyrillic import to_cyrillic  # noqa: PLC0415
    if field != "part":
        return to_cyrillic(text, EXCEPTIONS, KEEP_LATIN)
    out = []
    for level in text.split(" / "):
        m = ROMAN.match(level)
        out.append((m.group(1) + " " + to_cyrillic(level[m.end():], EXCEPTIONS, KEEP_LATIN)) if m
                   else to_cyrillic(level, EXCEPTIONS, KEEP_LATIN))
    return " / ".join(out)


def cyrillic_articles(articles: list[dict]) -> list[dict]:
    """The articles with every text field in Cyrillic ('article' ids stay Latin: corpus/README.md)."""
    out = []
    for a in articles:
        b = dict(a)
        for field in ("part", "section", "heading"):
            if a.get(field):
                b[field] = cyrillic_field(a[field], field)
        b["paragraphs"] = [cyrillic_field(p, "text") for p in a["paragraphs"]]
        out.append(b)
    return out


def cyrillic_tokens(text: str) -> list[str]:
    """rs_education.strict_words in Cyrillic: words keeping their case (a word in capitals folded) and the marks
    . , ; : ( ) / as tokens. The article headings act_words writes ('Član N.') read 'Члан N.'."""
    text = text.replace("Član ", "Члан ")
    return [t.casefold() if t.isupper() else t for t in re.findall(r"\w+|[.,;:()/]", text)]


def cyrillic_squeeze(text: str) -> str:
    """An inserted text for lookup, letter for letter in Cyrillic and case (a word in capitals folded), without
    whitespace, hyphens, dashes and quotation marks (95/11 spaces words into syllables and hyphenates them)."""
    text = re.sub(r"\w+", lambda m: m.group(0).casefold() if m.group(0).isupper() else m.group(0), text)
    return re.sub(r"[\s\-–—\u00ad„“”\"'‘’]", "", text)


def cyrillic(act: dict, compared: list[dict], articles: list[dict], edits: list[dict], offline: bool) -> list[str]:
    """Writes the articles in Cyrillic, in place, after the checks described above CYRILLIC_TITLE; returns notes."""
    from fetch_act import lines_of  # noqa: PLC0415
    from rs_zoup import latin  # noqa: PLC0415
    pages = dict(act, gazette_pages=dict(act["gazette_pages"], **CYRILLIC_PAGES))
    problems = []
    # 1. the base, letter for letter against the 124/08 page in Cyrillic (whitespace-only differences aside, as in the
    # Latin comparison: 'SR BiH' / 'SRBiH')
    base = cyrillic_articles(compared)
    page = rs_education.gazette_text(pages, "124/08", offline)
    ours, where = rs_education.act_words(base, CYRILLIC_TITLE.upper(), cyrillic_tokens)
    theirs = cyrillic_tokens(page)
    base_words = len(ours)
    for op, i1, i2, j1, j2 in difflib.SequenceMatcher(None, ours, theirs, autojunk=False).get_opcodes():
        x, y = " ".join(ours[i1:i2]), " ".join(theirs[j1:j2])
        if op != "equal" and re.sub(r"\s", "", x) != re.sub(r"\s", "", y):
            problems.append(f"124/08 {where[min(i1, len(where) - 1)]}: {x or '∅'} | gazette: {y or '∅'}")
    # 2. every text an amendment puts in, in that amendment's Cyrillic text (not the case forms of 'javna evidencija'
    # 95/11 čl. 1 asks for 'u odgovarajućem padežu' and does not print: 'inflected', as in the Latin lookup)
    texts = {key: rs_education.gazette_text(pages, key, offline) for key in ("3/09", "58/09", "95/11", "60/15", "107/19")}
    adopted = "\n".join(lines_of(rs_education.fetch(act, CYRILLIC_21_26, offline), CYRILLIC_21_26["file"], "",
                                  word_numbering=True))
    texts["21/26"] = adopted[:adopted.index(CYRILLIC_21_26["end"])]
    slips = {}
    for key in texts:
        texts[key], found = lookalikes(texts[key])
        if found:
            slips[key] = found
    sources = {key: cyrillic_squeeze(text) for key, text in texts.items()}
    looked_up = 0
    for edit in edits:
        key = edit["by"].split()[0]
        if edit.get("inflected"):
            continue
        for text in rs_education.added_text(edit):
            bare = re.sub(r"^\(\d+\)\s*", "", text)
            if len(re.sub(r"\W", "", bare)) < 4 or bare == "(brisano)":
                continue
            if key not in sources:
                problems.append(f"{edit['by']}: no Cyrillic text to look up {text[:60]!r} in")
                continue
            if cyrillic_squeeze(cyrillic_field(bare, "text")) not in sources[key]:
                problems.append(f"{edit['by']}: not in its Cyrillic text: {cyrillic_field(bare, 'text')[:70]!r}")
            looked_up += 1
    # 3. the finished text, and its Latin transliteration against the Latin text ('NJ' and 'LJ' in capitals read
    # back 'Nj', 'Lj')
    done = cyrillic_articles(articles)

    def back(text: str) -> str:
        return re.sub(r"(?<=[NL])J|(?<=D)Ž", lambda m: m.group(0).lower(), text)
    for a, b in zip(articles, done):
        for field in ("part", "section", "heading"):
            if a.get(field) and latin(b[field]) != back(a[field]):
                problems.append(f"{a['article']} {field}: {b[field]!r} does not read back as {a[field]!r}")
        for x, y in zip(a["paragraphs"], b["paragraphs"]):
            if latin(y) != back(x):
                problems.append(f"{a['article']}: {y[:60]!r} does not read back as {x[:60]!r}")
    # 4. every word of the finished text with a letter written from a Latin digraph (љ, њ, џ), or with л, н, д before
    # ј, ж (a digraph that might be two letters), is in the Cyrillic sources: a word of the 124/08 page, or letters of an
    # amendment's text (95/11 spaces words into syllables). The other letters map one to one.
    known = set(cyrillic_squeeze(w).casefold() for w in re.findall(r"\w+", page))
    pool = "\n".join(sources.values()).casefold()
    unknown = sorted({w for b in done for t in [b.get("part", ""), b.get("section", ""), b.get("heading", "")] + b["paragraphs"]
                      for w in re.findall(r"\w+", t.casefold())
                      if re.search("[љњџ]|лј|нј|дж", w) and w not in known and w not in pool})
    digraph_words = len({w for b in done for t in [b.get("part", ""), b.get("section", ""), b.get("heading", "")] + b["paragraphs"]
                         for w in re.findall(r"\w+", t.casefold()) if re.search("[љњџ]|лј|нј|дж", w)})
    if unknown:
        problems.append(f"Cyrillic words found in no source: {unknown}")
    if problems:
        raise SystemExit(f"{act['slug']}: the Cyrillic text does not check:\n  " + "\n  ".join(problems))
    articles[:] = done
    said = "; ".join(f"{key}: {', '.join(repr(w) for w in words)}" for key, words in slips.items())
    return [f"Script (MH-412): the act is recorded in Cyrillic, the script of its gazette pages (all of them the Cyrillic "
            f"edition). The text described above was put word for word in the gazette's wording in Latin (the Assembly's "
            f"Latin adopted text and the Latin edits) and is then written in Cyrillic by scripts/corpus/to_cyrillic.py, "
            f"letter for letter (lj, nj, dž as љ, њ, џ; no word was found whose digraph is two letters), except the Roman "
            f"chapter numerals of the division titles and 'clausula intabulandi' (čl. 53, 54), which the Cyrillic edition "
            f"also prints in Latin. Checked on every build (rs_property.cyrillic): the base text ({base_words} words and "
            f"marks . , ; : ( ) /, case kept, words in capitals folded) against the gazette page of 124/08 read in "
            f"Cyrillic (yu_font.cyrillic_paragraphs), letter for letter, with no difference; the {looked_up} texts the "
            f"amendments put in against the Cyrillic gazette pages of 3/09 and 58/09 (the same YU font), 95/11, 60/15 and "
            f"107/19 (Unicode text layer), and, for 21/26, whose gazette page was not found, against the National "
            f"Assembly's Cyrillic adopted text ('ci/Zakon o izmj Zakona o stvarnim pravima.zip'); the {digraph_words} "
            f"distinct words with љ, њ, џ (or л, н, д before ј, ж) against the same sources; and the Latin "
            f"transliteration of the text against the Latin text. Latin look-alike letters inside Cyrillic words of these "
            f"sources are read as the Cyrillic letters ({said}); the text has the Cyrillic letters. Quotation marks „…“ "
            f"and the spacing the comparison does not read ('СР БиХ' / 'СРБиХ') stay as in the Latin text (the Cyrillic "
            f"pages print “…”). Words of the act quoted in the other notes are in Latin, as the Latin text reads."]


NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is "
    "the Zakon o stvarnim pravima adopted by the National Assembly of Republika Srpska on 25 November 2008 (Broj: "
    "01-1877/08) and published in Službeni glasnik Republike Srpske 124/08 (27 December 2008), in force on the eighth day "
    "after publication (čl. 357), put in the gazette's wording (MH-404) and with the Ispravka, the amending laws and the "
    "decisions of the Constitutional Court of RS listed below applied by hand (MH-389, MH-404), edit by edit as recorded in "
    "scripts/corpus/amendments/rs-zakon-o-stvarnim-pravima.json and rebuilt by scripts/corpus/rs_property.py. On the start "
    "of its application the laws listed in čl. 355 st. 1 (among them the Zakon o osnovnim svojinsko-pravnim odnosima, "
    "Službeni list SFRJ 6/80, 36/90) stopped applying in Republika Srpska; on its entry into force the Zakon o uzurpaciji "
    "(70/06) ceased to be valid (čl. 355 st. 2).",
    "Sources. The words of 124/08 are the National Assembly's adopted Latin text (narodnaskupstinars.net, a legacy .doc "
    "in a ZIP), checked word by word against the gazette page and corrected to it. The gazette pages are one PDF of 48 pages "
    "('Закон о стварним правима са измјенама и допунама', text layer) posted by the Republička uprava za geodetske i "
    "imovinsko-pravne poslove of RS (rgurs.org, 'Zakonska regulativa' > 'Zakoni'; read from the Wayback Machine, capture of "
    "14 March 2023, as rgurs.org does not answer): Službeni glasnik Republike Srpske 124/08 pp. 1–40, 3/09 p. 22 (the "
    "Ispravka), 58/09 p. 2, 95/11 pp. 1–2, 60/15 pp. 11–12 and 107/19 pp. 1–2, all in the gazette's Cyrillic edition. "
    "The pages of 124/08, 3/09 and 58/09 are set in the Cyrillic YU font 'CirTimes New Roman' (Cyrillic glyph widths), "
    "whose text layer reads as YU-coded Latin ('Slu`beni', '^lan'); scripts/corpus/yu_font.py decodes it to its Latin "
    "transliteration, which is what was compared, and the gazette's words quoted in these notes are so transliterated. "
    "The act is published in Cyrillic, and since MH-412 it is recorded in Cyrillic: the Latin text so "
    "built is written in Cyrillic and checked against the same pages read in Cyrillic (the note 'Script' below). "
    "The agency's older site "
    "posted 124/08 and 95/11 alone in a RAR ('/dokumenti/zakoni/Zakon o stvarnim pravima.rar'): the same text of 124/08, "
    "token for token. MH-389 had compared the .doc only with the Ministry of Justice of RS's Cyrillic PDF of the adopted "
    "law (vladars.net), which has the adopted wording.",
    "Checked against the gazette page of 124/08, word by word and again keeping case and the marks . , ; : ( ) / "
    "(rs_education 'strict'; quotation marks, hyphens and dashes are not compared). The adopted text differs in about 300 "
    "places, each corrected to the gazette's wording (GAZETTE_124_08, GAZETTE_124_08_STRICT and GAZETTE_124_08_WHOLE in "
    "rs_property.py): the gazette's language editing ('ovog' for 'ovoga' 131 times, 'tog', 'svog', 'onog', 'njen' for "
    "'njezin', 'sprovesti' for 'provesti', 'slijednik' for 'sljednik', 'trpjeti' for 'trpiti', 'iskorišćavanje' for "
    "'iskorištavanje', 'ništavan' for 'ništav', 'nathipoteka' for 'nadhipoteka', 'st.' and 'čl.' for 'stavova' and "
    "'članova', word order in čl. 187, 214, 216, 303, 334), typos of the adopted text ('materijalo', 'prouzrokavana', "
    "'dokazauje', 'nije n drugačije'), about 120 commas, four full stops ending paragraphs, čl. 357 'dana 1. jula 2009. "
    "godine' (the adopted text '01.07.2009.') and the first chapter of TREĆI DIO 'I ZALOŽNO PRAVO' (the adopted text "
    "'III'). Four paragraphs that cite gazettes (čl. 349 st. 1, čl. 350, "
    "čl. 355 st. 1 and 2) are taken whole from the page, with its quotation marks “…” written „…“ as in the rest of the "
    "text; elsewhere the text keeps the adopted text's quotation marks and spacing ('SR BiH' / 'SRBiH'), which the "
    "comparison does not read. 'python3 scripts/corpus/rs_property.py --compare' prints every word difference.",
    "Amendments and decisions, in the order applied (dates of publication from the act lists of Službeni glasnik Republike "
    "Srpske on online.slglasnik.org; 21/26 čl. 1 cites the act as '124/08, 3/09, 58/09, 95/11, 60/15, 18/16 – Odluka "
    "Ustavnog suda Republike Srpske, 107/19, 1/21 – Odluka Ustavnog suda Republike Srpske i 119/21 – Odluka Ustavnog suda "
    "Republike Srpske'): Ispravka Zakona o stvarnim pravima 3/09 (22 January 2009; given by the Secretary General of the "
    "National Assembly on 15 January 2009, Broj: 02-2-05/09, under čl. 190 st. 3 of the Assembly's Rules of Procedure; "
    "the act list files it under the Health Insurance Fund's heading, a slip of the list): 'U Poglavlju IV - PRAVO "
    "GRAĐENJA, ispod naslova treba da stoji podnaslov: „1. Opšte odredbe“', so čl. 286–292, the chapter's articles before "
    "'2. Sticanje prava građenja', carry the section title '1. Opšte odredbe' (read from its gazette page only; it has no "
    "adopted text). Zakon o izmjenama Zakona o stvarnim pravima 58/09 (30 June 2009; adopted 11 June 2009, Broj: "
    "01-960/09; text printed on the Assembly's page of the law, which links no file). Zakon o izmjenama i dopunama Zakona "
    "o stvarnim pravima 95/11 (21 September 2011; .doc in a ZIP). Zakon o izmjenama i dopunama Zakona o stvarnim pravima "
    "60/15 (30 July 2015; adopted 16 July 2015, Broj: 02/1-021-898/15; text on the Assembly's page). Odluka Ustavnog suda "
    "U-27/14 (18/16, 10 March 2016). Zakon o izmjenama i dopunama Zakona o stvarnim pravima 107/19 (19 December 2019; "
    "adopted 6 December 2019, Broj: 02/1-021-1237/19; DOCX). Odluka U-5/20 (1/21, 12 January 2021). Odluka U-105/20 "
    "(119/21, 29 December 2021). Zakon o izmjeni Zakona o stvarnim pravima 21/26 (13 March 2026; adopted 24 December "
    "2025, Broj: 02/1-021-1667/25; .doc). Each amending law is in force on the eighth day after publication (its last "
    "article). The adopted texts of 58/09, 95/11, 60/15 and 107/19 were compared word by word with their gazette pages "
    "(95/11, whose text layer spaces words into syllables, letter by letter; punctuation not compared) and every text "
    "they insert was found in both; where the gazette words them otherwise the edits follow the gazette: 95/11 "
    "'sprovodi' for 'provodi' (čl. 4, 6), 'ovog zakona' for 'ovog Zakona' (čl. 9, the new čl. 346 st. 1–3), 'iz st. 2. i "
    "3.' and five commas fewer (čl. 6, 7); 107/19 'Ako' for 'Ukoliko' (čl. 4, the new čl. 330 st. 3), 'početi' for "
    "'započeti' (čl. 7), three commas fewer and the name of the gazette in čl. 355a between ‘…’ where the DOCX has primes "
    "′…′. No gazette page of 21/26 was found; its inserted text is checked against the adopted text only.",
    "How 95/11 was read. The Assembly's .doc holds two texts of this law: first one dated 13 September 2011 with its "
    "number left blank ('Broj: 01- /11'), then one dated 2 June 2011 (Broj: 01-887/11). The gazette page prints the first "
    "(Broj: 01-1342/11, 13 September 2011; the decree says the joint commission of the Assembly and the Council of "
    "Peoples harmonised amendments to the law on 13 September 2011): the new čl. 346 st. 2 and 3 'pred nadležnim sudom' / "
    "'postupak za upis', and čl. 349a st. 2. čl. 1 replaces 'zemljišnu knjigu' by 'javnu evidenciju' in "
    "čl. 21 st. 2 'kao i u cijelom tekstu Zakona u odgovarajućem padežu': every 'zemljišna knjiga' in any case form, in "
    "the text and the article titles, becomes 'javna evidencija' in the same form (98 places: zemljišnu knjigu 27, "
    "zemljišnoj knjizi 32, zemljišne knjige 27, zemljišnim knjigama 7, zemljišnih knjiga 3, zemljišna knjiga 1), except the "
    "title of the Zakon o zemljišnim knjigama Republike Srpske cited in čl. 349 st. 1; adjectives ('zemljišnoknjižni sud', "
    "'zemljišnoknjižne uloške') and 'vanknjižno' are not changed. čl. 5, 8 and 12 delete the articles and their titles "
    "('Naslovi članova i čl. … brišu se'): čl. 327, 328, 331–333 and 350–354 read '(brisano)' with no title. čl. 10 quotes "
    "the new čl. 348 st. 2 with its full stop after the closing quotation mark ('…ovog zakona“.'); the paragraph ends with it.",
    "How 60/15 was read. čl. 1 replaces in čl. 346 st. 1–3 the words 'u roku od tri godine od dana stupanja na snagu ovog "
    "zakona' (so printed in the gazette page of 95/11). čl. 3 inserts čl. 348a with no title. "
    "čl. 4 adds čl. 356 st. 3 quoted between '' marks (dropped).",
    "Decisions of the Constitutional Court of RS (read on ustavnisud.org, /database/pdf/). Under čl. 120 of the "
    "Constitution of Republika Srpska a provision found not in conformity 'prestaje da važi danom objavljivanja odluke "
    "Ustavnog suda'; none of the three decisions sets another date. U-27/14 of 24 February 2016 (18/16): 95/11 čl. 2 as "
    "far as it concerns the amended čl. 324 st. 2, and čl. 4 as far as it concerns the amended čl. 326 st. 2, are not in "
    "conformity with the Constitution (the initiative was not accepted for the other paragraphs and for čl. 3): the two "
    "paragraphs are removed, and čl. 324 and 326 keep their other paragraphs with their numbers. 107/19 čl. 1 st. 1 ('u "
    "članu 324. stav 2. briše se') and čl. 3 st. 2 ('Stav 2. briše se', čl. 326) then delete paragraphs already gone: no "
    "edit. U-5/20 of 23 December 2020 (1/21): 107/19 čl. 1 st. 1 and 2 and čl. 7 st. 2 are not in conformity: the čl. 324 "
    "st. 3 and čl. 356 st. 3 they inserted are removed. The renumbering in čl. 1 st. 3 and čl. 7 st. 3 ('Dosadašnji stav "
    "3. postaje stav 4.') was not challenged and stands, so čl. 324 reads (1), (4) and čl. 356 an unnumbered paragraph, "
    "(2), (4); čl. 325a and čl. 326 st. 1 (107/19) cite 'člana 324. st. 1. i 4.'. U-105/20 of 22 December 2021 (119/21): "
    "58/09 čl. 1 (the start of application moved to '1. januara 2010. godine') is not in conformity; the initiative on "
    "čl. 357 'u dijelu koji glasi „... a počeće se primjenjivati dana 1. jula 2009. godine“' was not accepted, the Court "
    "finding that this part had ceased to be valid when 58/09 entered into force. Read so, neither date stands, and the "
    "words ', a počeće se primjenjivati dana 1. januara 2010. godine' are removed: čl. 357 now says only when the law "
    "enters into force. That is this ingest's reading of the decision, not words of the Court.",
    "No decision of the Constitutional Court after 21/26, and no amending act after it, was searched for (the act lists "
    "were read only for the issues named here). The Constitutional Court's search page answered 'Održavanje sajta' "
    "(2026-12-16); the decisions were identified from the citation in 21/26 čl. 1 and the act lists of 18/16, 1/21 and 119/21, and read "
    "as PDFs.",
    "Kept as published: language ijekavian; čl. 307 and čl. 343 print no title; čl. 356 st. 3 (60/15, now st. 4) 'do "
    "donošenja posebnog Zakona'. Article titles printed above 'Član N.' are 'heading', numbered titles ('1. Susvojina') "
    "'section'; the titles of čl. 335 and 336, which the .doc breaks after a comma, are joined as the gazette prints them.",
]

ACTS = [
    {
        "slug": "zakon-o-stvarnim-pravima",
        "title": CYRILLIC_TITLE,   # compared with the gazette's Latin reading through its transliteration (as_latin)
        "script": cyrillic,         # written in Cyrillic after the Latin checks (MH-412)
        "strict": True,   # compared with the gazette page with case and punctuation too (rs_education.strict_words; MH-404)
        "gazette": "Službeni glasnik Republike Srpske 124/08, 3/09 (Ispravka), 58/09, 95/11, 60/15, 18/16 (Odluka Ustavnog "
                   "suda), 107/19, 1/21 (Odluka Ustavnog suda), 119/21 (Odluka Ustavnog suda), 21/26",
        "published": {"issue": "124/08", "date": "2008-12-27",
                      "source": "act list of Službeni glasnik Republike Srpske 124/2008 on online.slglasnik.org "
                                "(gazette_toc.py, MH-389); U-105/20 also says '124/08 od 27. decembra 2008. godine'"},
        "base": {"act": "124/08", "url": ASSEMBLY + "Zakon_o_stvarnim_pravima_0.zip", "file": "Zakon_o_stvarnim_pravima_0.zip"},
        "title_above": True,
        "labels_from_gazette": True,
        "label_skip_titles": True,   # an article title is never numbered ("Prividne službenosti" over čl. 212 st. 1)
        "label_loose": True,         # lines matched without punctuation (čl. 250 st. 2: 'na zaštitu, na' / 'na zaštitu na')
        # the gazette's 'ovog' for the adopted text's 'ovoga' in all 131 places (and 'novog' for 'novoga', čl. 182), before
        # the paragraph numbers are put back from the gazette page (čl. 170 st. 2 and čl. 269 st. 3 begin '… ovoga …'; MH-404)
        "text_fixes_all": [("ovoga ", "ovog ", 132)],
        # the titles of čl. 335 and čl. 336, which the .doc breaks after a comma; the gazette prints each on one line
        "join_lines": ["Posebni dijelovi nastali prenamjenom,", "Pripaci posebnog dijela nastali prenamjenom,"],
        "gazette_pages": {
            "124/08": {"url": RGURS, "file": RGURS_FILE, "decode": "yu_font",
                       "start": "ZAKON\nO STVARNIM PRAVIMA", "end": "Broj: 01-1877/08",
                       # the issue's masthead, which the page prints inside čl. 6
                       "drop": [("JU Službeni glasnik Republike Srpske, Banja Luka", "Jezik")]},
            "3/09": {"url": RGURS, "file": RGURS_FILE, "decode": "yu_font",
                     "start": "ISPRAVKU\nZakona o stvarnim pravima", "end": "Broj: 02-2-05/09"},
            "58/09": {"url": RGURS, "file": RGURS_FILE, "decode": "yu_font",
                      "start": "Član 1.\nU Zakonu o stvarnim pravima", "end": "Broj: 01-960/09"},
            # the text layer of 95/11 spaces words into syllables ('За ко на'): its inserted texts are looked up without
            # whitespace and the law is compared letter by letter (compare_spaced); `drop` removes the issue's masthead
            "95/11": {"url": RGURS, "file": RGURS_FILE, "start": "Члан 1.\nУ чла ну 21.", "end": "Број: 01-1342/11",
                      "drop": [("ЈУ Службени гласник Републике Српске, Бања Лука", "српског народа")]},
            # `remove`: the page's running header, which the text layer puts inside čl. 2
            "60/15": {"url": RGURS, "file": RGURS_FILE, "start": "Члан 1.\nУ Закону о стварним правима",
                      "end": "Број: 02/1-021-898/15", "remove": ["12 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 60 30.7.2015.\n"]},
            # `drop`: the issue's masthead and the running header of its page 2, between čl. 6 and čl. 7
            "107/19": {"url": RGURS, "file": RGURS_FILE,
                       "start": "Члан 1.\nУ Закону о стварним правима (“Службени гласник Републике Српске”, бр. 124/08, 3/09",
                       "end": "Број: 02/1-021-1237/19",
                       "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ", "Број 107 19.12.2019.")]},
        },
        "fix": fix,
        "amendments": [
            # the Ispravka 3/09 (a correction by the Assembly's Secretary General): no adopted text, its gazette page only
            {"act": "3/09", "gazette_only": True},
            # 58/09 and 60/15: the Assembly's pages link no file but print the law's text on the page
            {"act": "58/09", "url": LIST + "zakon-o-izmjenama-zakona-o-stvarnim-pravima", "file": "58-09.html",
             "start": "Član 1.\nU Zakonu o stvarnim pravima", "end": "Broj: 01-960/09", "compare": True},
            # the .doc holds two texts: the one the Assembly adopted on 13 September 2011 (number left blank), first, and
            # the one of 2 June 2011 (01-887/11); 95/11 is of 21 September 2011, so the first is read (notes)
            {"act": "95/11", "url": ASSEMBLY + "Izmjene_i_dopune_Zakona_o_stvarnim_pravima_0.zip",
             "file": "Izmjene_i_dopune_Zakona_o_stvarnim_pravima_0.zip", "end": "Broj: 01- /11",
             "start": "Član 1.\nU članu 21.", "compare_spaced": True,
             # where the gazette page 95/11 words it otherwise (MH-404): the edits follow the gazette
             "gazette_wording": [("riječi: „zemljišnu knjigu“, zamjenjuju", "riječi: „zemljišnu knjigu“ zamjenjuju"),
                                 ("poslove provodi postupak i donosi", "poslove sprovodi postupak i donosi"),
                                 ("Uknjižba se provodi", "Uknjižba se sprovodi"),
                                 ("zemljišta i zgrade, ako", "zemljišta i zgrade ako"),
                                 ("te zgrade, u skladu", "te zgrade u skladu"),
                                 ("poslove provodi postupak i rješenjem", "poslove sprovodi postupak i rješenjem"),
                                 ("zgrade iz st. 2 i 3.", "zgrade iz st. 2. i 3."),
                                 ("zemljištu, u društvenoj", "zemljištu u društvenoj"),
                                 ("tog objekta, ako", "tog objekta ako"),
                                 ("evidenciju, na", "evidenciju na"),
                                 ("tog objekta, na", "tog objekta na"),
                                 ("Srpskoj“ dodaje se zapeta", "Srpskoj“ dodaju se zapeta")],
             "gazette_wording_all": [("ovog Zakona", "ovog zakona", 3)]},   # čl. 9, the new čl. 346 st. 1–3
            {"act": "60/15", "url": LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-stvarnim-pravima-0", "file": "60-15.html",
             "start": "Član 1.\nU Zakonu o stvarnim pravima", "end": "Broj: 02/1-021-898/15", "compare": True},
            {"act": "107/19", "url": ASSEMBLY + "Zak%20izmj%20dop%20Zak%20o%20stvarnim%20pravima_la.zip",
             "file": "Zak_izmj_dop_Zak_o_stvarnim_pravima_la.zip", "end": "Broj: 02/1-021-1237/19",
             "start": "Član 1.\nU Zakonu o stvarnim pravima", "compare": True,
             # where the gazette page 107/19 words it otherwise (MH-404): the edits follow the gazette
             "gazette_wording": [("upotrebu zgrade, stiče", "upotrebu zgrade stiče"),
                                 ("(3) Ukoliko regulacionim", "(3) Ako regulacionim"),
                                 ("površina zemljišta, koje", "površina zemljišta koje"),
                                 ("(′Službeni glasnik Republike Srpske′, broj 70/06)",
                                  "(‘Službeni glasnik Republike Srpske’, broj 70/06)"),
                                 ("ovog člana, okončaće", "ovog člana okončaće"),
                                 ("326. započeti po ranije važećim odredbama, okončaće",
                                  "326. početi po ranije važećim odredbama okončaće")],
             "gazette_wording_all": [("dodaje se naziv člana i novi član", "dodaju se naziv člana i novi član", 2)]},
            {"act": "21/26", "url": ASSEMBLY + "la/Zakon%20o%20izmj%20Zakona%20o%20stvarnim%20pravima.zip",
             "file": "Zakon_o_izmj_Zakona_o_stvarnim_pravima.zip", "end": "Broj: 02/1-021-1667/25"},
        ],
        "corrections": gazette_corrections(),
        "notes": NOTES,
        "recipe": "rs_property.py",
        "other_urls": [LIST + "zakon-o-stvarnim-pravima", LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-stvarnim-pravima",
                       LIST + "zakon-o-izmjenama-i-dopunama-zakona-o-stvarnim-pravima-1",
                       LIST + "zakon-o-izmjeni-zakona-o-stvarnim-pravima", CYRILLIC_21_26["url"],
                       COURT + "U-27_14.pdf", COURT + "U-5_20.pdf", COURT + "U-105_20.pdf"],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page of 124/08")
    args = parser.parse_args()
    for act in ACTS:
        rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
