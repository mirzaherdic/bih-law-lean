#!/usr/bin/env python3
"""Ingests the RS Zakon o premjeru i katastru Republike Srpske (roadmap phase 4, inheritance and property sweep, stage 1;
MH-391, the RS cadastre law left over from MH-135).

  python3 scripts/corpus/rs_cadastre.py [--offline] [--compare]

No official consolidated text exists (90/23 čl. 47 charged the Assembly's Legislative Committee with one; the act lists
of Službeni glasnik Republike Srpske show none, and the gazette's e-RP database is paid), so the act is built as the
other RS laws are, by rs_education.build: the National Assembly's adopted Latin text (narodnaskupstinars.net, a legacy
.doc in a ZIP) is split, compared word by word with the gazette page of the original act, then with case and
punctuation too ("strict", MH-362), and corrected to its wording, and the amending laws are applied by amend.py from
scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-republike-srpske.json, every inserted text looked up in the
amending law's adopted text and gazette page.

The gazette pages are one PDF that the Republic Administration for Geodetic and Property Affairs of RS (Republička
uprava za geodetske i imovinsko-pravne poslove, rgurs.org, 'Propisi → Zakoni') posts as the law 'sa izmjenama i
dopunama': the pages of 6/12, 110/16, 62/18 and 90/23 that hold the law and the three amending laws, with their ukazi.

  zakon-o-premjeru-i-katastru-republike-srpske   Zakon o premjeru i katastru Republike Srpske 6/12, 110/16, 62/18, 90/23.
  zakon-o-premjeru-i-katastru-nepokretnosti      Zakon o premjeru i katastru nepokretnosti 34/06, 110/08, 15/10 (MH-403),
                                                 the older law that 6/12 čl. 189 and 198 keep for the cadastre of real
                                                 property it established, built the same way: the Assembly's adopted text of
                                                 34/06 (.doc) and its pages for 110/08 and 15/10 (HTML), checked against the
                                                 gazette pages rgurs.org posts in one PDF, set in old YU Cyrillic fonts
                                                 (Cyrillic on ASCII code points, read by yu_font.cyrillic_paragraphs; gazette
                                                 page option "decode": "yu_cyrillic"), and recorded in Cyrillic as the gazette
                                                 prints it (option "cyrillic", MH-413; its edit list is Cyrillic).

--offline uses the originals already in the act's raw/ folder. --compare prints every word difference between the
Assembly's text and the gazette page, including the extraction artefacts the check ignores. --only SLUG builds one act.
"""
import argparse
import ssl
import sys
import urllib.request
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402
from fetch_act import USER_AGENT  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni"
RUGIPP = "https://www.rgurs.org/uploads/laws/"
# "48_1. Закон о премјеру и катастру Републике Српске са измјенама и допунама.pdf"
GAZETTE_URL = (RUGIPP + "48_1.%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D0%BF%D1%80%D0%B5%D0%BC%D1%98%D0%B5%D1%80%D1%83"
               "%20%D0%B8%20%D0%BA%D0%B0%D1%82%D0%B0%D1%81%D1%82%D1%80%D1%83%20%D0%A0%D0%B5%D0%BF%D1%83%D0%B1%D0%BB%D0%B8"
               "%D0%BA%D0%B5%20%D0%A1%D1%80%D0%BF%D1%81%D0%BA%D0%B5%20%D1%81%D0%B0%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0%BD"
               "%D0%B0%D0%BC%D0%B0%20%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0.pdf")
GAZETTE_FILE = "RUGIPP_Zakon_o_premjeru_i_katastru_RS_sa_izmjenama.pdf"

# www.rgurs.org sends its server certificate without the intermediate (DigiCert Global G2 TLS RSA SHA256 2020 CA1), so a
# strict client cannot verify it. The intermediate is fetched from the URL the certificate itself names (Authority
# Information Access) and added to the system's roots: verification stays on (as banking_bylaws.py does for fba.ba).
RUGIPP_INTERMEDIATE = "http://cacerts.digicert.com/DigiCertGlobalG2TLSRSASHA2562020CA1-1.crt"
_fetch = rs_education.fetch


def fetch(act: dict, source: dict, offline: bool) -> bytes:
    if offline or not source["url"].startswith("https://www.rgurs.org/"):
        return _fetch(act, source, offline)
    context = ssl.create_default_context()
    with urllib.request.urlopen(RUGIPP_INTERMEDIATE, timeout=60) as response:
        context.load_verify_locations(cadata=ssl.DER_cert_to_PEM_cert(response.read()))
    request = urllib.request.Request(source["url"], headers={"User-Agent": USER_AGENT})
    with urllib.request.urlopen(request, timeout=180, context=context) as response:
        raw = response.read()
    path = rs_education.folder(act) / "raw" / source["file"]
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_bytes(raw)
    return raw


rs_education.fetch = fetch


def page(start: str, end: str, **more) -> dict:
    return dict({"url": GAZETTE_URL, "file": GAZETTE_FILE, "start": start, "end": end}, **more)


# (article, adopted text, gazette text): the Assembly's adopted text of 6/12 differs from the gazette page in these words
# (applied to the lines before they are split, rs_education "text_fixes"; a title printed after an article's text is
# fixed under that article); the text follows the gazette.
RS_GAZETTE_6_12 = [
    ("čl. 2", "(poljoprivredno, gradjevinsko,", "(poljoprivredno, građevinsko,"),
    ("čl. 8", "2. Republička uprava za geodetske", "1. Republička uprava za geodetske"),   # section title over čl. 9
    ("čl. 11", "3. Geodetska organizacija", "2. Geodetska organizacija"),              # section title over čl. 12
    ("čl. 18", "u geodetskoj oranizaciji", "u geodetskoj organizaciji"),
    ("čl. 24", "kojim se određuje lokacija", "kojim se određuju lokacija"),
    ("čl. 25", "Glavni projekat se izrađuje za", "Glavni projekat izrađuje se za"),
    ("čl. 41", "pomjerati ili izmiještati", "pomjerati ili izmještati"),
    ("čl. 46", "zemišna knjiga", "zemljišna knjiga"),
    ("čl. 50", "model i izrađuje osnovna karta", "model i izrađuju osnovna karta"),
    ("čl. 52", "jedinstvene tehničko-tehnološke osnove za", "jedinstvenog tehničko-tehnološkog osnova za"),
    ("čl. 56", "Smatra se da su podaci", "(1) Smatra se da su podaci"),
    ("čl. 56", "Sticalac koji je u dobroj vjeri", "(2) Sticalac koji je u dobroj vjeri"),
    ("čl. 71", "(u daljem tesktu: knjiga", "(u daljem tekstu: knjiga"),
    ("čl. 71", "ovog člana provodi komisija", "ovog člana sprovodi komisija"),
    ("čl. 74", "neće se provoditi promjene", "neće se sprovoditi promjene"),
    ("čl. 77", "nisu ranije provedene", "nisu ranije sprovedene"),
    ("čl. 77", "g) neprovedene odluke", "g) nesprovedene odluke"),
    ("čl. 79", "fizičkom licu, za koja su", "fizičkom licu, za koje su"),
    ("čl. 80", "boravište neopznato", "boravište nepoznato"),
    ("čl. 81", "katastarsko-knjižne cjeline", "a) katastarsko-knjižne cjeline"),
    ("čl. 82", "U postupku izlaganja podataka sastavlja", "(1) U postupku izlaganja podataka sastavlja"),
    ("čl. 82", "Zapisnik potpisuju stranke", "(2) Zapisnik potpisuju stranke"),
    ("čl. 83", "da su osnovani", "da su osnovane"),
    ("čl. 84", "drugih provedenih dokaza", "drugih sprovedenih dokaza"),
    ("čl. 85", "pravom upučuje", "pravom upućuje"),
    ("čl. 87", "dužna je donijeti rješenje", "dužna je da donese rješenje"),
    ("čl. 91", "nije izdato odobrenje", "nisu izdati odobrenje"),
    ("čl. 106", "čiji posebni dijelovi su upisani", "čiji su posebni dijelovi upisani"),
    ("čl. 108", "neprovedene komasacije", "nesprovedene komasacije"),
    ("čl. 114", "i objaviti javnim oglasom", "i objaviti u javnom oglasu"),
    ("čl. 118", "samouprave su dužne staviti", "samouprave dužne su staviti"),
    ("čl. 120", "utvrđivanje i provođenje nastalih", "utvrđivanje i sprovođenje nastalih"),
    ("čl. 124", "Imalac prava na nepokretnosti dužan je da u roku", "(1) Imalac prava na nepokretnosti dužan je da u roku"),
    ("čl. 124", "zahtjev za provođenje promjene", "zahtjev za sprovođenje promjene"),
    ("čl. 124", "utvrđivanja i provođenja promjena", "utvrđivanja i sprovođenja promjena"),
    ("čl. 125", "rješenjem odbija provođenje", "rješenjem odbija sprovođenje"),
    ("čl. 149", "vodova je provođenje promjena", "vodova je sprovođenje promjena"),
    ("čl. 149", "kao i provođenje promjena", "kao i sprovođenje promjena"),
    ("čl. 149", "U postupku provođenja promjena", "U postupku sprovođenja promjena"),
    ("čl. 150", "investitor dužani su", "investitor dužni su"),
    ("čl. 150", "zahtjev za provođenje promjene", "zahtjev za sprovođenje promjene"),
    ("čl. 151", "rješenjem odbija provođenje", "rješenjem odbija sprovođenje"),
    ("čl. 153", "kao osnovu za planiranje", "kao osnov za planiranje"),
    ("čl. 156", "na zajedničkim osnovama", "na zajedničkim osnovima"),
    ("čl. 156", "GIS Uprave se sastoji od", "GIS Uprave sastoji se od"),
    ("čl. 165", "d) ministrastva", "d) ministarstva"),
    ("čl. 174", "korist provodi promjena", "korist sprovodi promjena"),
    ("čl. 181", "svaku drugu promenu", "svaku drugu promjenu"),
    ("čl. 185", "i neprovedene komasacije", "i nesprovedene komasacije"),
    ("čl. 192", "i ugovorei na osnovu", "i ugovori na osnovu"),
]

# (article, adopted text, gazette text): the strict comparison with the gazette page of 6/12 (case and the marks
# . , ; : ( ) /, rs_education.strict_words; MH-362) found these differences, which the word comparison let through;
# the text follows the gazette.
RS_STRICT_6_12 = [
    ("čl. 2", "„nepokretnosti“, upotreba", "„nepokretnosti“ - upotreba"),
    ("čl. 2", "(Izuzetno izjava može", "(Izuzetno, izjava može"),
    ("čl. 11", "kao i njihovog održavanja, rješava:", "kao i njihovog održavanja rješava:"),
    ("čl. 13", "teritoriji Republike Srpske, ako", "teritoriji Republike Srpske ako"),
    ("čl. 16", "u geodetskoj organizaciji, Uprava", "u geodetskoj organizaciji Uprava"),
    ("čl. 17", "izvođenjem geodetskih radova, za", "izvođenjem geodetskih radova za"),
    ("čl. 17", "oblasti urbanističkog planiranja, geodetska", "oblasti urbanističkog planiranja geodetska"),
    ("čl. 17", "predviđena izrada glavnog projekta, geodetska", "predviđena izrada glavnog projekta geodetska"),
    ("čl. 17", "ne izrađuje glavni projekat, geodetska", "ne izrađuje glavni projekat geodetska"),
    ("čl. 17", "komasacione procjene zemljišta, geodetska", "komasacione procjene zemljišta geodetska"),
    ("čl. 17", "premjera Republike Srpske, geodetska", "premjera Republike Srpske geodetska"),
    ("čl. 18", "geodetske organizacije i Upravi kada", "geodetske organizacije i Upravi, kada"),
    ("čl. 18", "g) o svom trošku, ponovo", "g) o svom trošku ponovo"),
    ("čl. 20", "licencu geodetskoj organizaciji, ako", "licencu geodetskoj organizaciji ako"),
    ("čl. 20", "poslije zabrane izvođenja radova, nastavi", "poslije zabrane izvođenja radova nastavi"),
    ("čl. 22", "licencama Uprava vodi registar koji", "licencama Uprava vodi registar, koji"),
    ("čl. 27", "kontroli revizione komisije koju", "kontroli revizione komisije, koju"),
    ("čl. 40", "opštini ili njenom dijelu, i", "opštini ili njenom dijelu i"),
    ("čl. 51", "katastra nepokretnosti i vodova, obavezno", "katastra nepokretnosti i vodova obavezno"),
    ("čl. 52", "unifikaciju geodetskih radova, koriste", "unifikaciju geodetskih radova koriste"),
    ("čl. 68", "BPKN kao dijela GIS Uprave, propisuje", "BPKN kao dijela GIS Uprave propisuje"),
    ("čl. 70", "izdaje se list nepokretnosti u", "izdaje se list nepokretnosti, u"),
    ("čl. 75", "posjednicima nepokretnosti, izlažu", "posjednicima nepokretnosti izlažu"),
    ("čl. 77", "(1) Prije izlaganja podataka, komisija", "(1) Prije izlaganja podataka komisija"),
    ("čl. 77", "odluke sudova i organa uprave, kojima", "odluke sudova i organa uprave kojima"),
    ("čl. 79", "pravnom ili fizičkom licu, za", "pravnom ili fizičkom licu za"),
    ("čl. 80", "boravište nepoznato, komisija", "boravište nepoznato komisija"),
    ("čl. 80", "postupku izlaganja podataka ali", "postupku izlaganja podataka, ali"),
    ("čl. 82", "podataka sastavlja se zapisnik u", "podataka sastavlja se zapisnik, u"),
    ("čl. 85", "30 dana od dana izlaganja, kod", "30 dana od dana izlaganja kod"),
    ("čl. 85", "nadležnog suda pokrene spor, i", "nadležnog suda pokrene spor i"),
    ("čl. 86", "komisija donosi rješenje koje", "komisija donosi rješenje, koje"),
    ("čl. 89", "povrijeđena njihova prava, mogu", "povrijeđena njihova prava mogu"),
    ("čl. 98", "protivni svrsi upisane zabilježbe, uslovni", "protivni svrsi upisane zabilježbe uslovni"),
    ("čl. 104", "mora biti notarski obrađena", "mora biti notarski obrađena."),
    ("čl. 113", "odredbe ovog Zakona kojima", "odredbe ovog zakona, kojima"),
    ("čl. 141", "osnivanja katastra vodova republički", "osnivanja katastra vodova, republički"),
    ("čl. 153", "topografsko-kartografske baze podataka Uprava", "topografsko-kartografske baze podataka, Uprava"),
    ("čl. 169", "inžinjersko-tehničkim oblastima koriste", "inžinjersko-tehničkim oblastima, koriste"),
    ("čl. 199", "broj 60/11), ostaju", "broj 60/11) ostaju"),
]

NOTES = [
    "Not an official consolidated text: none exists on an official site (90/23 čl. 47 charged the Legislative Committee of "
    "the National Assembly with establishing one within 90 days; the act lists of Službeni glasnik Republike Srpske show "
    "none, see below; the gazette's e-RP database is paid). The text is the Zakon o premjeru i katastru Republike Srpske as "
    "published in Službeni glasnik Republike Srpske 6/12 (26 January 2012; adopted by the National Assembly on 13 October "
    "2011, Broj: 01-1537/11; the Council for the Protection of Vital Interest of the Constitutional Court found no breach of "
    "a vital national interest, UV-11/11 of 4 January 2012, published in 2/12; ukaz 01-020-178/12 of 20 January 2012; in "
    "force on the eighth day after publication, čl. 201), with three amending laws applied by hand (MH-391), as recorded edit "
    "by edit in scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-republike-srpske.json and rebuilt by "
    "scripts/corpus/rs_cadastre.py: the Zakon o izmjenama i dopunama Zakona o premjeru i katastru Republike Srpske 110/16 (22 "
    "December 2016; adopted 13 October 2016, Broj: 02/1-021-1174/16; UV-13/16 of 6 December 2016, published in 107/16; 24 "
    "articles; in force on the eighth day after publication, its čl. 24), 62/18 (10 July 2018; adopted 21 June 2018, Broj: "
    "02/1-021-672/18; 22 articles; in force on the eighth day, its čl. 22) and 90/23 (9 October 2023; adopted 28 September "
    "2023, Vijeće naroda 6 October 2023, Broj: 02/1-021-1052/23; 48 articles; in force on the eighth day, its čl. 48).",
    "Constitutional Court of Republika Srpska (decisions read as PDFs on ustavnisud.org, /database/pdf/U-6_17.pdf and "
    "U-74_18.pdf; the act lists of 22/18 and 95/19 list them, and 90/23 čl. 1 cites the law as '6/12, 110/16, 22/18 – Odluka "
    "Ustavnog suda Republike Srpske, 62/18 i 95/19 – Odluka Ustavnog suda Republike Srpske'). U-6/17 of 28 February 2018 "
    "(22/18): 'Utvrđuje se da član 85b stav 1. tačka v) i stav 3. Zakona o premjeru i katastru Republike Srpske (… br. 6/12 i "
    "110/16) nisu u saglasnosti sa Ustavom Republike Srpske.' 62/18 čl. 13 then deleted the same item and paragraph (and the "
    "'i' closing t. b), and changed 'st. 1. i 3.' in the former st. 4 to 'stava 1.'); the edits are named after 62/18, which "
    "gives the same text the decision left. U-74/18 of 30 October 2019 (95/19, 13 November 2019): 'Utvrđuje se da član 21. "
    "Zakona o izmjenama i dopunama Zakona o premjeru i katastru Republike Srpske (… broj 62/18) nije u saglasnosti sa Ustavom "
    "Republike Srpske' (the initiative against its čl. 12 was not accepted). That article inserted čl. 185a (a procedure of "
    "establishing the cadastre of real property begun before 62/18 entered into force to be completed under this law). Under "
    "čl. 120 of the Constitution of Republika Srpska such a provision 'prestaje da važi danom objavljivanja odluke Ustavnog "
    "suda'; čl. 185a is inserted by the edit named after 62/18 čl. 21 and then recorded as '(brisano)' by the edit named "
    "'95/19 (Ustavni sud RS U-74/18)', so scripts/lint reads it as no longer in force. No other decision on this law was "
    "found (see the act lists below).",
    "Amendments: the act lists of Službeni glasnik Republike Srpske 2011–2026 (gazette_toc.py --match 'PREMJERU I KATASTRU' "
    "--match KATASTR --match 'ZEMLJISNIM KNJIGAMA' --match 'ZEMLJISNE KNJIGE', read 2026-12-16, MH-391; 1,925 issues) list "
    "the Zakon o katastru Republike Srpske (60/11, repealed by čl. 200), this law (6/12), 110/16, 62/18, a Zaključak of the "
    "National Assembly on the draft amending law (13/23) and 90/23, and no other act amending this law, no consolidated "
    "text and no act on land registers (the other hits are bylaws and decisions establishing the cadastre of real property "
    "in cadastral municipalities). Issues whose page lists no act were not checked: 2012/050, 080, 108, 2014/039, 105, "
    "2016/075, 099, 2018/055, 110, 2020/113, 2021/003, 2022/116, 2024/074, 104. The lists name decisions of the "
    "Constitutional Court by number only ('Odluka broj: U-…'), so the two above were found through 90/23 čl. 1; a decision "
    "published after 90/23 would not be found this way. The National Assembly's list of adopted laws ('premjeru i "
    "katastru') shows 6/12, 110/16, 62/18 and 90/23.",
    "Sources. The words are the National Assembly's adopted Latin text of each law (narodnaskupstinars.net: 6/12 as a "
    "legacy .doc, 110/16 and 90/23 as DOCX, 62/18 as a legacy .doc, each in a ZIP), checked against the gazette pages that "
    "the Republic Administration for Geodetic and Property Affairs of RS posts as one PDF under 'Propisi → Zakoni' "
    "(rgurs.org, '48_1. Закон о премјеру и катастру Републике Српске са измјенама и допунама.pdf': the pages of 6/12, 110/16, "
    "62/18 and 90/23 that hold the law and the three amending laws with their ukazi; rgurs.org sends its certificate without "
    "the intermediate, which rs_cadastre.py fetches from the address the certificate names). The text layer of the 6/12 pages "
    "spaces words into syllables ('за ко ном') and prints the running headers of the odd pages in an old YU font; the "
    "comparison of 6/12 is therefore made article by article, letter by letter, whitespace ignored (rs_education option "
    "'spaced', MH-391), and the masthead of the issue's first page (inside čl. 2) and the running headers are removed "
    "first. After transliteration, ignoring whitespace, hyphens, case and punctuation, the adopted text of 6/12 differs from "
    "its gazette page in the places corrected to the gazette's wording in rs_cadastre.py (RS_GAZETTE_6_12): the gazette "
    "writes 'sprovoditi', 'sprovođenje', 'sprovedene', 'nesprovedene' where the adopted text has 'provoditi', 'provođenje', "
    "'provedene', 'neprovedene' (17 places); numbers the paragraphs of čl. 56, 82 and čl. 124 st. 1 and item a) of čl. 81, "
    "which the .doc leaves unnumbered; numbers the section titles of Glava II '1.' and '2.' (the .doc: '2.' and '3.'); and "
    "differs in words (čl. 24 'određuju', 25 'izrađuje se', 50 'izrađuju', 52 'jedinstvenog tehničko-tehnološkog osnova', "
    "79 'za koje su', 83 'osnovane', 87 'da donese', 91 'nisu izdati', 106 'čiji su posebni dijelovi', 114 'u javnom oglasu', "
    "118 'dužne su', 153 'osnov', 156 'osnovima', 'sastoji se') and in slips of the .doc ('gradjevinsko', 'oranizaciji', "
    "'izmiještati', 'zemišna', 'tesktu', 'neopznato', 'upučuje', 'dužani', 'ministrastva', 'promenu', 'ugovorei'). Then "
    "compared again keeping case and the marks . , ; : ( ) / (rs_education option 'strict', MH-362): 40 more differences, "
    "corrected to the gazette's wording (RS_STRICT_6_12; commas, a full stop closing čl. 104, 'ovog zakona' for 'ovog "
    "Zakona' in čl. 113, and 'nepokretnosti“ -' for 'nepokretnosti“,' in čl. 2 t. n)). After them the texts are the same "
    "letter for letter. The adopted texts of the amending laws were compared with their gazette pages word by word (not "
    "keeping case and punctuation) and differ in these places, each written as the gazette prints it: 110/16 'dodaju se "
    "zapeta' (twice), 'akademskim studijima, i to' for 'akademskim studijama i to' (čl. 15 st. 1 and 2), '(“Službeni "
    "glasnik Republike Srpske”' and '(“Službeni list SRBiH”' for the adopted text's 'ʹ' quotes and 'SR BiH' (čl. 89a, "
    "later replaced by 90/23), 'dodaje se novi član 118a', 'tržišta nepokretnosti, pri čemu', 'b) preuzeti', 'g) "
    "prikupljeni' (čl. 118a), 'o čemu vrši zabilježbu, i da' (čl. 85a) and 'Direktor Uprave donijeće u roku od šest mjeseci "
    "od dana stupanja na snagu ovog zakona:' (čl. 179a); 62/18 the paragraph numbers (3) and (4) of čl. 29b and (1) and (2) "
    "of čl. 179b, which the .doc leaves unnumbered, 'obezbjeđuju se' (čl. 118b st. 9) and 'Poslije' for 'Posle'; 90/23 "
    "'dodaju se zapeta' (9 places) and 'dodaju se riječi', '‘masovna procjena vrijednosti nepokretnostiʼ' (čl. 2 t. dž)), "
    "'ovog člana' for 'ovoga člana' and 'iz stava 2. ovog člana, utvrđuju' (čl. 83 st. 3, čl. 17 st. 3), 'boravište "
    "nepoznato komisija' (čl. 80), 'sistem (algoritam), (u daljem tekstu' (čl. 118v) and '(‘Službeni …ʼ' quotes in čl. "
    "89a. Every text the amending laws insert was found in both their adopted text and their gazette page.",
    "How 110/16 was read: čl. 2 numbers the paragraph of čl. 10 '(1)', ends t. p) with a comma, inserts t. r) and renames "
    "the former r) s), and adds st. 2; čl. 12 replaces 'popisnog lista' in čl. 75 st. 1 and, 'kao i u cijelom tekstu Zakona u "
    "odgovarajućem padežu', 'popisni list' in čl. 79 st. 2 and 86 st. 2 and in čl. 85 st. 1 and 3 (before čl. 14 replaces "
    "čl. 85 whole) by the forms of 'privremeni list nepokretnosti'; 'popisni katastar' (čl. 40, 71, 187, 189) is another "
    "register and stays; čl. 13 replaces čl. 76 st. 2 and 3 and deletes st. 4; čl. 18 deletes čl. 88 (kept as '(brisano)'). "
    "The new čl. 11 st. 1 t. a) names the 'komisija iz člana 71. stav 6.'; after 62/18 čl. 12 renumbered čl. 71 that "
    "commission is in st. 5 (kept as printed, as are 'stava 5.' and 'stava 4.' in čl. 71 st. 5 and 8, the references of "
    "čl. 191 to 'člana 71. stav 3.' and of čl. 192 to 'člana 76. stav 3.'; the paragraphs they name exist, so scripts/lint, which checks that a cited provision exists, does not report them).",
    "How 62/18 was read: čl. 8 renames Glava III (the 'part' of čl. 23–29 and of the articles inserted into it); čl. 12 "
    "deletes čl. 71 st. 3 as 110/16 čl. 10 had worded it and renumbers st. 4–7 as 3–6; čl. 14 renames section 12 of Glava "
    "VI (over čl. 118–119); čl. 16 also deletes 'arhiva dokumentacije' with the comma before it in čl. 156 st. 3; čl. 18 "
    "replaces čl. 175 whole and čl. 19 deletes čl. 176 and 177 (kept as '(brisano)').",
    "How 90/23 was read: čl. 1 replaces 'inžinjersko-tehničk…' by 'inženjersko-tehničk…' in every case form 'u cijelom "
    "tekstu Zakona', the title of Glava XI and of čl. 167 included (18 places), and čl. 23 'stereografskoj projekciji' by "
    "'poliedarskoj projekciji' in čl. 71, 72, 187 and 189; čl. 5 inserts čl. 10 st. 1 t. i) and renames the former t. i)–s) "
    "j)–t), so the item letters in references elsewhere were not changed by it; where an item is added at the end of a "
    "list 'poslije riječi …' of the last item (čl. 2 t. dž), čl. 10 t. ć), čl. 12 t. g) and d), čl. 25 t. e), čl. 103 st. 2 "
    "t. d)), the full stop that closed the list stays after the new item; čl. 29 t. e) is quoted with its own full stop. čl. "
    "8 adds its words to čl. 14 st. 2 after 'realizacije projekta geodetskog obilježavanja', so the sentence reads "
    "'…obilježavanja u inženjersko-tehničkim oblastima za koje se ne predviđa izrada glavnog projekta u oblasti "
    "urbanističkog planiranja …' (kept as written). čl. 26 adds words 'poslije riječi: „nadležnog suda“ i zapete' in čl. "
    "87 st. 3, where no comma follows 'nadležnog suda' (in 6/12 and as 110/16 left it): added before the closing full stop. "
    "čl. 47 (the Legislative Committee to establish a consolidated text) is not part of the law's text.",
    "Scope and the older registers (MH-391). čl. 1 lists the administrative and professional work the law governs (survey, "
    "the cadastre of real property, the cadastre of utility lines, the address register and, since 110/16, 62/18 and 90/23, "
    "the register of real property prices, the digital archive, the procedure of establishing the cadastre and mass "
    "valuation). The cadastre of real property is the register in which real rights are registered: čl. 90 (kinds of entry: "
    "real property, real rights, certain obligations, predbilježba, zabilježba) and čl. 92 ('Upis stvarnih prava je upis "
    "kojim se stiču, prenose, ograničavaju ili prestaju pravo svojine i druga stvarna prava na nepokretnostima'). Until the "
    "cadastre of real property is established for a cadastral municipality, the older registers are used and maintained "
    "(čl. 189), among them the land register under the Zakon o zemljišnim knjigama Republike Srpske (67/03, 46/04, 109/05 i "
    "119/08, as čl. 189 and 198 cite it), now kept by the Administration's regional units (čl. 190, 191); čl. 198 repeals that "
    "law, the Zakon o održavanju premjera i katastra zemljišta (19/96, 15/10) and the Zakon o premjeru i katastru "
    "nepokretnosti (34/06, 110/08, 15/10) 'osim odredaba tih zakona koje se odnose na korišćenje i održavanje evidencija iz "
    "člana 189. ovog zakona', and čl. 187 ends each older register where the cadastre of real property begins to apply. "
    "Those three laws still apply in part and are not ingested here (corpus/sources/rs.md; filed as MH-402 and MH-403).",
    "Language as published: ijekavian. Part titles are recorded as 'part' ('I OSNOVNE ODREDBE'; the gazette prints 'I - "
    "OSNOVNE ODREDBE'), the numbered section titles of Glava II, V, VI and VII as 'section'; the articles have no titles. "
    "Kept as published: 'obavješatava' (čl. 85b st. 2), 'određuju lokacija' (čl. 24 st. 1), 'nisu izdati odobrenje' (čl. 91 "
    "st. 5), paragraph numbers with no space after them in čl. 79 st. 2 and čl. 84 st. 3 ('(2)Uz', '(3)Ako'), and the "
    "unnumbered paragraph of the articles that number none.",
]

ACTS = [
    {
        "slug": "zakon-o-premjeru-i-katastru-republike-srpske",
        "strict": True,
        "spaced": True,   # the gazette page spaces words into syllables
        "title": "Zakon o premjeru i katastru Republike Srpske",
        "gazette": "Službeni glasnik Republike Srpske 6/12, 110/16, 22/18 (Odluka Ustavnog suda), 62/18, "
                   "95/19 (Odluka Ustavnog suda), 90/23",
        "published": {"issue": "6/12", "date": "2012-01-26",
                      "source": "the masthead of Službeni glasnik Republike Srpske 6/12 on its gazette page ('Четвртак, "
                                "26. јануар 2012. године')"},
        "base": {"act": "6/12", "url": ASSEMBLY + "zakon_o_katastru_0.zip", "file": "zakon_o_katastru_0.zip"},
        "gazette_pages": {
            # the masthead of the issue's first page, inside čl. 2, and the running headers of its odd pages, which the
            # text layer prints in an old YU font ('SLU@BENI')
            "6/12": page("ЗА КОН\nО ПРЕ МЈЕ РУ И КА ТА СТРУ РЕ ПУ БЛИ КЕ СРП СКЕ", "Број: 01-1537/11",
                         drop=[("ЈУ Службени гласник Републике Српске, Бања Лука", "српског народа")],
                         remove=[f"26.01.2012. SLU@BENI GLASNIK REPUBLIKE SRPSKE - Broj 6 {n}\n" for n in range(3, 22, 2)]),
            "110/16": page("ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ПРЕМЈЕРУ И\nКАТАСТРУ РЕПУБЛИКЕ СРПСКЕ\nЧлан 1.\nУ Закону о премјеру и катастру Републике Српске (“Службени гласник Републике Српске”, број 6/12)",
                           "Број: 02/1-021-1174/16",
                           remove=["22.12.2016. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 110 7\n", " 8 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 110 22.12.2016.", "22.12.2016. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 110 9\n"]),
            "62/18": page("ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ПРЕМЈЕРУ И\nКАТАСТРУ РЕПУБЛИКЕ СРПСКЕ\nЧлан 1.\nУ Закону о премјеру и катастру Републике Српске (“Службени гласник Републике Српске”, бр. 6/12 и 110/16)",
                          "Број: 02/1-021-672/18",
                          remove=[" 10.7.2018. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 62 27", " 28 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 62 10.7.2018."]),
            "90/23": page("ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О ПРЕМЈЕРУ И\nКАТАСТРУ РЕПУБЛИКЕ СРПСКЕ\nЧлан 1.\nУ Закону о премјеру и катастру Републике Српске (“Службени гласник Републике Српске”, бр. 6/12, 110/16, 22/18",
                          "Број: 02/1-021-1052/23",
                          remove=["9.10.2023. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 90 9\n", "10 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 90 9.10.2023.\n", " 9.10.2023. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 90 11", "12 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 90 9.10.2023.\n",
                                  " 9.10.2023. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 90 13", " 14 СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ - Број 90 9.10.2023."]),
        },
        "amendments": [
            {"act": "110/16", "url": ASSEMBLY + "Zakon%20o%20premjeru%20i%20katastru_la.zip", "file": "Zakon_o_premjeru_i_katastru_la.zip",
             "end": "Broj: 02/1-021-1174/16", "compare": True,
             # (adopted text, gazette text): the adopted text differs from the gazette page in these words; inserted text
             # follows the gazette
             "gazette_wording": [("briše se riječ: „i“, dodaje zapeta", "briše se riječ: „i“, dodaju se zapeta"),
                                 ("„organizaciji“ dodaje se zapeta", "„organizaciji“ dodaju se zapeta"),
                                 ("(ʹSlužbeni glasnik Republike Srpskeʹ, br. 19/96 i 15/00)", "(“Službeni glasnik Republike Srpske”, br. 19/96 i 15/00)"),
                                 ("(ʹSlužbeni list SR BiHʹ,", "(“Službeni list SRBiH”,"),
                                 ("Poslije člana 118. dodaje novi član", "Poslije člana 118. dodaje se novi član"),
                                 ("tržišta nepokretnosti pri čemu", "tržišta nepokretnosti, pri čemu"),
                                 ("o čemu vrši zabilježbu i da Komisiji", "o čemu vrši zabilježbu, i da Komisiji"),
                                 ("b) preuzetih iz baze", "b) preuzeti iz baze"), ("g) prikupljenih izlaskom", "g) prikupljeni izlaskom"),
                                 ("(1) Direktor uprave će u roku od šest mjeseci od dana stupanja na snagu ovog zakona donijeti:",
                                  "(1) Direktor Uprave donijeće u roku od šest mjeseci od dana stupanja na snagu ovog zakona:")],
             "gazette_wording_all": [("akademskim studijama i to", "akademskim studijima, i to", 2)]},
            {"act": "62/18", "url": ASSEMBLY + "Zak%20izmj%20dop%20Zak%20premjeru%20katastru%20RS_la.zip",
             "file": "Zak_izmj_dop_Zak_premjeru_katastru_RS_la.zip", "end": "Broj: 02/1-021-672 /18", "compare": True,
             "gazette_wording": [("\nProtiv rješenja Uprave ne može se izjaviti žalba", "\n(3) Protiv rješenja Uprave ne može se izjaviti žalba"),
                                 ("\nPokretanje upravnog spora protiv rješenja Uprave", "\n(4) Pokretanje upravnog spora protiv rješenja Uprave"),
                                 ("digitalnog arhiva obezbjeđuje se", "digitalnog arhiva obezbjeđuju se"),
                                 ("Posle člana 179a.", "Poslije člana 179a."),
                                 ("\nU roku od tri mjeseca od dana stupanja", "\n(1) U roku od tri mjeseca od dana stupanja"),
                                 ("\nU roku od šest mjeseci direktor Uprave", "\n(2) U roku od šest mjeseci direktor Uprave")]},
            {"act": "90/23", "url": ASSEMBLY + "lat_zakon_o_izmj_i_dop_zakona_o_premjeru_i_katastru_rs_la.zip",
             "file": "lat_zakon_o_izmj_i_dop_zakona_o_premjeru_i_katastru_rs_la.zip", "end": "Broj: 02/1-021-1052/23", "compare": True,
             "gazette_wording": [("„dž) ʼmasovna procjena vrijednosti nepokretnostiʼ", "„dž) ‘masovna procjena vrijednosti nepokretnostiʼ"),
                                 ("„zakonom“ dodaje zapeta i riječi", "„zakonom“ dodaju zapeta i riječi"),
                                 ("„kod nadležnog organa“ dodaje se riječi", "„kod nadležnog organa“ dodaju se riječi"),
                                 ("iz stava 2. ovoga člana", "iz stava 2. ovog člana"),
                                 ("iz stava 2. ovog člana utvrđuju se svakim", "iz stava 2. ovog člana, utvrđuju se svakim"),
                                 ("boravište nepoznato, komisija za izlaganje", "boravište nepoznato komisija za izlaganje"),
                                 ("sistem (algoritam) (u daljem tekstu: Kama sistem)", "sistem (algoritam), (u daljem tekstu: Kama sistem)"),
                                 ("(ʼSlužbeni glasnik Republike Srpskeʼ", "(‘Službeni glasnik Republike Srpskeʼ"),
                                 ("(ʼSlužbeni list SR BiHʼ", "(‘Službeni list SR BiHʼ"),
                                 ("U člana 156.", "U članu 156.")],
             "gazette_wording_all": [("dodaje se zapeta", "dodaju se zapeta", 8)]},
        ],
        "text_fixes": RS_GAZETTE_6_12 + RS_STRICT_6_12,
        # line ends after which the .doc breaks a paragraph, an item or a title that the gazette prints in one: p) of čl. 2
        # and its parenthesis, the 'i' closing b) of čl. 12 (a line of its own), and the title of section 5 of Glava VI
        # (over čl. 75), whose second line would otherwise stay in čl. 74
        "join_lines": ["nije uslovljena niti ograničena,", "je predviđena izrada glavnog projekta",
                       "5. Izlaganje na javni uvid podataka o nepokretnostima i"],
        "corrections": [],
        "notes": NOTES,
        "recipe": "rs_cadastre.py",
        "other_urls": [LIST + "?combine=premjeru%20i%20katastru", LIST + "/zakon-o-premjeru-i-katastru-republike-srpske",
                       "https://www.rgurs.org/sr-lat/zakon/1/zakoni",
                       "https://www.ustavnisud.org/database/pdf/U-6_17.pdf", "https://www.ustavnisud.org/database/pdf/U-74_18.pdf"],
    },
]


# "84_1. Закон о премјеру и катастру непокретности са измјенама и допунама.pdf": the gazette pages of 34/06, 110/08 and
# 15/10 (MH-403), set in old YU Cyrillic fonts (Cyrillic letters drawn on ASCII code points), read through
# yu_font.cyrillic_paragraphs (MH-413)
GAZETTE_URL_2006 = (RUGIPP + "84_1.%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D0%BF%D1%80%D0%B5%D0%BC%D1%98%D0%B5%D1%80"
                    "%D1%83%20%D0%B8%20%D0%BA%D0%B0%D1%82%D0%B0%D1%81%D1%82%D1%80%D1%83%20%D0%BD%D0%B5%D0%BF%D0%BE%D0%BA"
                    "%D1%80%D0%B5%D1%82%D0%BD%D0%BE%D1%81%D1%82%D0%B8%20%D1%81%D0%B0%20%D0%B8%D0%B7%D0%BC%D1%98%D0%B5%D0"
                    "%BD%D0%B0%D0%BC%D0%B0%20%D0%B8%20%D0%B4%D0%BE%D0%BF%D1%83%D0%BD%D0%B0%D0%BC%D0%B0.pdf")
GAZETTE_FILE_2006 = "RUGIPP_Zakon_o_premjeru_i_katastru_nepokretnosti_sa_izmjenama.pdf"
ADOPTED = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"


def page_2006(start: str, end: str, **more) -> dict:
    return dict({"url": GAZETTE_URL_2006, "file": GAZETTE_FILE_2006, "start": start, "end": end, "decode": "yu_cyrillic"},
                **more)


# (article, adopted text, gazette text): the Assembly's adopted text of 34/06 differs from the gazette page in these words
# (applied before the paragraph and item numbers are taken from the gazette; a title printed after an article's text is
# fixed under that article); the text follows the gazette.
RS_GAZETTE_34_06 = [
    ("čl. 3", "radi provođenja promjene", "radi sprovođenja promjene"),
    ("čl. 6", "utvrđivanja i provođenja promjene", "utvrđivanja i sprovođenja promjene"),
    ("čl. 6", "dužnosti provesti u", "dužnosti sprovesti u"),
    ("čl. 8", "provođenje promjena na održavanju", "sprovođenje promjena na održavanju"),
    ("čl. 8", "imenovanja, praćenje rada", "imenovanje, praćenje rada"),
    ("čl. 8", "provođenje upravnog i stručnog", "sprovođenje upravnog i stručnog"),
    ("čl. 8", "stručni nadzor provođenja", "stručni nadzor sprovođenja"),
    ("čl. 9", "druge geodetske radova", "druge geodetske radove"),
    ("čl. 10", "može provesti reviziju", "može sprovesti reviziju"),
    ("čl. 17", "izrada katastarskog operata", "izradu katastarskog operata"),
    ("čl. 19", "listova provodi komisija", "listova sprovodi komisija"),
    ("čl. 22", "predaju na provođenje", "predaju na sprovođenje"),
    ("čl. 23", "izvrši provođenje promjene i donese rješenje o provedenoj", "izvrši sprovođenje promjene i donese rješenje o sprovedenoj"),
    ("čl. 23", "se može provesti naknadno", "se može sprovesti naknadno"),
    ("čl. 25", "nadležnom organu na provođenje", "nadležnom organu na sprovođenje"),
    ("čl. 25", "uređaja provode se po", "uređaja sprovode se po"),
    ("čl. 28", "iz člana 9. stav (2) i (3)", "iz člana 9. st. (2) i (3)"),
    ("čl. 31", "obliku čuva se u posebno obezbjeđenim", "obliku čuvaju se u posebno obezbijeđenim"),
    ("čl. 31", "sistema provode se", "sistema sprovode se"),
    ("čl. 37", "Oblik, veličinu, sadržaj", "Oblik, veličina, sadržaj"),
    ("čl. 42", "izreći mjere i to:", "izreći mjere:"),
    ("čl. 43", "podataka na provođenje", "podataka na sprovođenje"),
    ("čl. 48", "pomjeranju ili izmiještanju", "pomjeranju ili izmještanju"),
    ("čl. 48", "iz stava (1), tačke 1.-8. i tačke 13.", "iz stava (1) t. 1-8. i tačke 13."),
    ("čl. 48", "iz stava (1), tačka 9. i 13.", "iz stava (1) t. 9. i 13."),
    ("čl. 49", "godinu dana donijeti podzakonske akte za provođenje", "godinu dana donijeti podzakonske akte za sprovođenje"),
    ("čl. 49", "60 dana donijeti podzakonske akte za provođenje", "60 dana donijeti podzakonske akte za sprovođenje"),
    ("čl. 49", "koje vodi ovlašćeni geodeta i", "koje vodi ovlašćeni geodeta."),
    ("čl. 50", "prestaju da važe 31.12.2008.godine.", "prestaju da važe 31. decembra 2008. godine."),
    ("čl. 51", "(\"Službeni glasnik Republike Srpske\", broj 55/03, 46/04, 67/05) i odredbe člana 6. i 7.",
     "(“Službeni glasnik Republike Srpske”, br. 55/03, 46/04 i 67/05) i odredbe čl. 6. i 7."),
    ("čl. 51", "zemljišta (\"Službeni glasnik Republike Srpske\", broj 19/96)", "zemljišta (“Službeni glasnik Republike Srpske”, broj 19/96)"),
]
# (article, adopted text, gazette text): the strict comparison with the gazette page of 34/06 (case and the marks
# . , ; : ( ) /, rs_education.strict_words) found these differences, which the word comparison let through; the text
# follows the gazette.
RS_STRICT_34_06 = [
    ("čl. 1", "Osnovni geodetski radovi,", "osnovni geodetski radovi,"),
    ("čl. 1", "Premjer,", "premjer,"),
    ("čl. 1", "Katastarski premjer,", "katastarski premjer,"),
    ("čl. 1", "Uspostava i održavanje katastra nepokretnosti,", "uspostava i održavanje katastra nepokretnosti,"),
    ("čl. 1", "Uspostava i održavanje geodetskog", "uspostava i održavanje geodetskog"),
    ("čl. 1", "Uspostava i održavanje katastra komunalnih", "uspostava i održavanje katastra komunalnih"),
    ("čl. 2", "povezanih katastarskih opština", "povezanih katastarskih opština."),
    ("čl. 13", "Područna jedinica Uprave odnosno", "Područna jedinica Uprave, odnosno"),
    ("čl. 16", "površinama i katastarskim prihodom.", "površinama i katastarskim prihodom,"),
    ("čl. 19", "na javni uvid, korisnik nepokretnosti ne uloži prigovor u", "na javni uvid korisnik nepokretnosti ne uloži prigovor, u"),
    ("čl. 20", "prigovor opravdan izvršiće", "prigovor opravdan, izvršiće"),
    ("čl. 20", "prigovor ne uvaži izdaće", "prigovor ne uvaži, izdaće"),
    ("čl. 22", "u \"Službenom glasniku Republike Srpske\", kojim", "u “Službenom glasniku Republike Srpske”, kojim"),
    ("čl. 22", "dijelovima zgrada i korisniku nepokretnosti,", "dijelovima zgrada i korisniku nepokretnosti."),
    ("čl. 27", "iz člana 26, stav (1)", "iz člana 26. stav (1)"),
    ("čl. 29", "iz člana 26. stav (1), tačka 1.", "iz člana 26. stav (1) tačka 1."),
    ("čl. 38", "prijavu poreskoj upravi", "prijavu Poreskoj upravi"),
    ("čl. 46", "održavanja katastra komunalnih uređaja,", "održavanja katastra komunalnih uređaja."),
    ("čl. 47", "stav (4) ovog zakona. vrši Uprava.", "stav (4) ovog zakona vrši Uprava."),
    ("čl. 48", "(član 24. stav (3),", "(član 24. stav (3)),"),
    ("čl. 48", "za prekršaj iz stava (1) ovog člana,", "za prekršaj iz stava (1) ovog člana."),
    ("čl. 48", "i tačke 13. ovog člana,", "i tačke 13. ovog člana."),
    ("čl. 48", "t. 9. i 13. ovog člana,", "t. 9. i 13. ovog člana."),
    ("čl. 42", "pismena opomena", "pismena opomena,"),
    ("čl. 49", "i kartografsku projekciju,", "i kartografsku projekciju."),
    ("čl. 49", "utvrđivanja odgovornosti ovlašćenog geodete.", "utvrđivanja odgovornosti ovlašćenog geodete,"),
    ("čl. 50", "člana 45. stav (1) ovog zakona,", "člana 45. stav (1) ovog zakona."),
    # marks the comparison does not read, written as the gazette prints them: its quotation marks, and 'NJ' for the
    # .doc's 'Nj' in the title of Glava X (printed after čl. 44)
    ("čl. 35", "oznakom \"OVLAŠĆENI GEODETA\".", "oznakom “OVLAŠĆENI GEODETA”."),
    ("čl. 52", "u \"Službenom glasniku Republike Srpske\".", "u “Službenom glasniku Republike Srpske”."),
    ("čl. 44", "GEODETSKE RADNjE", "GEODETSKE RADNJE"),
]
NOTES_2006 = [
    "Not an official consolidated text: none was found on an official site (the act lists below show none; the gazette's "
    "e-RP database is paid). The text is the Zakon o premjeru i katastru nepokretnosti as published in Službeni glasnik "
    "Republike Srpske 34/06 (19 April 2006, pp. 14–22; adopted by the National Assembly on 30 and 31 March 2006, Broj: "
    "01-337/06; the Council of Peoples confirmed on 12 April 2006 that no vital national interest was threatened; ukaz "
    "01-020-180/06 of 13 April 2006; in force on the eighth day after publication, čl. 52), with two amending laws applied "
    "by hand (MH-403), as recorded edit by edit in scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-nepokretnosti.json "
    "and rebuilt by scripts/corpus/rs_cadastre.py: the Zakon o izmjenama i dopunama Zakona o premjeru i katastru "
    "nepokretnosti 110/08 (26 November 2008, pp. 23–24; adopted 4 November 2008, Broj: 01-1741/08; Council of Peoples 17 "
    "November 2008; ukaz 01-020-1454/08; 11 articles; in force on the eighth day after publication, its čl. 11) and the "
    "Zakon o dopunama Zakona o premjeru i katastru nepokretnosti 15/10 (26 February 2010, pp. 20–21; adopted 23 September "
    "2009, Broj: 01-1352/09; the Council for the Protection of Vital Interest of the Constitutional Court found no breach, "
    "UV-4/09 of 26 January 2010; ukaz 01-020-152/10; 3 articles; in force on the eighth day after publication, its čl. 3). "
    "110/08 čl. 10 (bylaws to be aligned within 60 days) is not part of the law's text.",
    "Which part still applies. The Zakon o premjeru i katastru Republike Srpske (6/12; corpus/rs/zakon-o-premjeru-i-katastru-"
    "republike-srpske) repealed this law on entering into force (the eighth day after 26 January 2012), 'osim odredaba tih "
    "zakona koje se odnose na korišćenje i održavanje evidencija iz člana 189. ovog zakona' (čl. 198). Among those registers "
    "čl. 189 names the 'katastar nepokretnosti sa utvrđenim korisnikom uspostavljeni na osnovu premjera u Gaus-Krigerovoj "
    "projekciji u skladu sa odredbama Zakona o premjeru i katastru nepokretnosti (… br. 34/06, 110/08 i 15/10)', to be used "
    "and maintained until the cadastre of real property is established; in each cadastral municipality (or part) it ceases "
    "on the day the cadastre of real property begins to apply there (čl. 187). So the provisions of this law on the use and "
    "maintenance of the cadastre of real property it established (such as its content, čl. 16, and its "
    "maintenance by cadastral survey, čl. 23; the cadastre of utility installations, čl. 24 and 25, is not among the "
    "registers of čl. 189) still apply in the cadastral municipalities where the new "
    "cadastre is not yet established; which article is such a provision is a matter of reading, not marked here. In "
    "addition, a procedure of establishing the cadastre of real property begun and not finished when 6/12 entered into force "
    "'završiće se prema odredbama Zakona o premjeru i katastru nepokretnosti (… br. 34/06, 110/08 i 15/10)' (6/12 čl. 185 st. "
    "1); 62/18 inserted čl. 185a (such procedures to be finished under the new law), which the Constitutional Court annulled "
    "(U-74/18, 95/19), so čl. 185 st. 1 stands. This law itself repealed the earlier Zakon o premjeru i katastru "
    "nepokretnosti (55/03, 46/04, 67/05) and čl. 6 and 7 of the Zakon o održavanju premjera i katastra zemljišta (19/96) "
    "(čl. 51).",
    "Amendments and decisions: the act lists of Službeni glasnik Republike Srpske 2006–2011 (gazette_toc.py --match "
    "'PREMJERU I KATASTRU' --match 'PREMERU I KATASTRU' --match 'ODRZAVANJU PREMJERA' --match 'ODRZAVANJU PREMERA', read "
    "2026-12-16, MH-403; 743 issues) list this law (34/06, with the National Assembly's Zaključak on its draft), 110/08 and "
    "15/10 (with, in 15/10, the Zakon o izmjenama i dopunama Zakona o održavanju premera i katastra zemljišta), and no other "
    "act amending it and no consolidated text; issues whose page lists no act were not checked: 2006/048, 055, 080, 089, "
    "096, 114, 2007/021, 025, 033, 2008/050, 058, 082, 109, 119, 2010/045, 048, 051, 130. The lists of 2011–2026 (read for "
    "MH-391 with --match 'PREMJERU I KATASTRU') show no act on this law either (6/12 repealed it in part). The National "
    "Assembly's list of adopted laws ('premjeru i katastru') shows 34/06, 110/08 and 15/10, and the earlier law of the same "
    "title (55/03, 46/04, 67/05). The lists name decisions of the Constitutional Court by number only; 15/10 čl. 1 cites the "
    "law as '34/06 i 110/08' and 6/12 čl. 185, 189 and 198 as '34/06, 110/08 i 15/10', naming no decision.",
    "Script. The gazette prints the law in Cyrillic, and it is recorded in Cyrillic (MH-413; MH-403 recorded it in the Latin "
    "letters of the adopted text). The gazette pages are one PDF that the Republic Administration for Geodetic and Property "
    "Affairs of RS posts under 'Propisi → Zakoni' (rgurs.org, '84_1. Закон о премјеру и катастру непокретности са "
    "измјенама и допунама.pdf', 13 pages: 34/06 pp. 14–22, 110/08 pp. 23–24, 15/10 pp. 20–21, with their ukazi). Their text "
    "is set in the old YU Cyrillic fonts 'CirTimes.New.Roman', 'CirTimes.New.Roman,Bold' and 'CirTimes_New_Roman', which "
    "carry the Cyrillic letters on ASCII code points, so that the text layer reads like Latin ('katastru', 'nepokretnosti'); "
    "their glyph widths are those of Cyrillic letters (i 542, l 509, f 640, r 530 per mille in the regular face, against "
    "278, 278, 333, 333 in the 'YUTimesNewRoman' of the same pages); only Roman numerals (the part titles, 'Amandmana XL' "
    "in the ukazi) are set in 'YUTimesNewRoman', and the running header of 15/10 in 'CHelv' (scripts/corpus/yu_fonts.py, "
    "MH-407: the three CirTimes faces 'cyrillic-yu', 'CHelv' 'latin-yu', 'YUTimesNewRoman' 'plain'). "
    "scripts/corpus/yu_font.py cyrillic_paragraphs decodes only the "
    "text drawn in a CirTimes font (in the whole PDF: 'q' љ 169×, 'w' њ 463×, '~' ч 299×, '{' ш 326×, '}' ћ 186×, '|' ђ "
    "175×, '`' ж 239×, '^' Ч 69×, '[' Ш 6×, ']' Ћ 3×, '\\' Ђ 1×, '@' Ж 11×, 'W' Њ 4×; no 'x' or 'Q'), keeps the Roman "
    "numerals in Latin letters, and joins paragraphs by their first-line indent (rs_education gazette page option 'decode': "
    "'yu_cyrillic', MH-413).",
    "Sources. The words are the National Assembly's adopted Latin text: 34/06 as a legacy .doc in a ZIP "
    "(narodnaskupstinars.net, 'Zakon_o_premjeru_i_katastaru_nepokretnosti_0.zip'; no Cyrillic copy was found, the file "
    "names '…_ci.zip', '…_ci_0.zip' and '…_ci.doc' answering 404); 110/08 and 15/10 printed on their pages of the "
    "Assembly's list (HTML, no file). Each was checked against its gazette pages (the note above). The .doc keeps "
    "paragraph and item numbers as Word list numbering, outside its text; they are taken from the gazette page "
    "(rs_education 'labels_from_gazette', the line under 'Члан N.' being the article's title and never numbered, option "
    "'title_below'; the indents of čl. 28 st. 2 too). Transliterated to Latin letters, ignoring whitespace, hyphens, case "
    "and punctuation, the adopted text of 34/06 differs from its gazette page in the places corrected to the gazette's "
    "wording in rs_cadastre.py (RS_GAZETTE_34_06; quoted here in the Latin letters of the comparison): the gazette "
    "writes 'sprovođenje', 'sprovodi', 'sprovode', 'sprovesti', 'sprovedenoj' where the adopted text has 'provođenje', "
    "'provodi', 'provode', 'provesti', 'provedenoj' (18 places), and differs in words (čl. 8 t. 5 'imenovanje', čl. 9 'geodetske radove', čl. 17 "
    "'izradu', čl. 31 'čuvaju se … obezbijeđenim', čl. 37 'veličina', čl. 42 'mjere:' for 'mjere i to:', čl. 48 "
    "'izmještanju', 't. 1-8.' and 't. 9.', čl. 49 st. 3 t. 7 ending the list with a full stop where the adopted text adds "
    "'i', čl. 50 '31. decembra 2008. godine', čl. 51 'br. 55/03, 46/04 i 67/05' and 'čl. 6. i 7.'). Then compared again "
    "keeping case and the marks . , ; : ( ) / (rs_education option 'strict'): 26 more differences, corrected to the "
    "gazette's wording (RS_STRICT_34_06: the items of čl. 1 st. 2 in small letters, commas and full stops, čl. 38 'Poreskoj "
    "upravi'), and the quotation marks of čl. 22, 35, 51 and 52 and 'RADNJE' in the title of Glava X written as the gazette "
    "prints them. After them the texts are the same letter for letter, case and those marks included. The corrected text "
    "is then written in Cyrillic (rs_education option 'cyrillic': nj, lj, dž as њ, љ, џ, the pages printing no нј, лј or "
    "дж), checked to give the Latin text back letter for letter, and compared with the Cyrillic gazette page as it is, "
    "untransliterated, keeping case, the marks . , ; : ( ) / and the quotation marks: no difference; every part and "
    "article title is printed on the page as recorded. Part titles are recorded as the gazette prints them, with ' - ' "
    "after the numeral ('I - ОСНОВНЕ ОДРЕДБЕ'; the adopted text writes 'I OSNOVNE ODREDBE'). The adopted texts of 110/08 "
    "and 15/10 were compared with their gazette pages in the same two ways and differ only in these marks, each inserted "
    "text written as the gazette prints it: 110/08 'broj 34/06) u članu 2.' (the Assembly's page: '“,broj 34/06), u'), the full stops "
    "closing the new čl. 2 st. 9 and čl. 23 st. 2, and the colons after 'riječ' and 'riječi' in čl. 2 and 9; 15/10 the "
    "full stop closing the new čl. 2 st. 9. The edit list (scripts/corpus/amendments/rs-zakon-o-premjeru-i-katastru-"
    "nepokretnosti.json) is in Cyrillic: every text the amending laws insert was found in their adopted text "
    "(transliterated) and, letter for letter in Cyrillic, on their gazette page; applied in Latin letters to the Latin "
    "text, the edits give the recorded text back letter for letter.",
    "How 110/08 was read: čl. 2 adds 'Управа,' 'послије ријечи: “обављају”' in čl. 4 st. 4, where the word occurs twice "
    "(the professional work of st. 4 and the field work of maintaining the cadastre of utility installations); added after "
    "both. Its words 'геодетско-техничке радове у поступку експропријације' are added after 'комасацији' with no comma, as "
    "written ('радове у комасацији геодетско-техничке радове у поступку експропријације, картографске радове'). čl. 3 "
    "deletes 'подручним центрима' in čl. 8 st. 1 ('у сједишту, подручним центрима и подручним јединицама'); the comma "
    "before them is deleted with them. čl. 5 adds 'извршити неопходна снимања или' after 'уређаја' in čl. 25 st. 5, "
    "where a comma follows that word: added after the comma ('на трошак власника комуналног уређаја, извршити неопходна "
    "снимања или ангажовати …'). čl. 1 replaced čl. 2 st. 9, which 15/10 then numbered st. 10.",
    "How 15/10 was read: čl. 1 inserts čl. 2 st. 9 (korisnik, odnosno posjednik nepokretnosti) and renumbers st. 9–14 as "
    "10–15; čl. 2 inserts čl. 16 st. 3 t. 3 '3. Концесији и дугорочном закупу' (capital letter and no closing comma, as "
    "printed) and renumbers t. 3–5 as 4–6. References elsewhere to the renumbered paragraphs and items were not changed by "
    "it and are kept as printed.",
    "Language as published: ijekavian, Cyrillic (the Roman numerals of the part titles in Latin letters, as the gazette "
    "sets them). Every article has a title, recorded as 'heading'. Kept as published: 'катастару непокретности' (čl. 6 "
    "st. 5), 'усклађености пројектне документације' (čl. 10 st. 2), 'некретнини' (čl. 48 st. 1 t. 7), 'успостава, садржај "
    "и одржавање катастра комуналних уређаја' (čl. 49 st. 2 t. 6, in the nominative among accusatives).",
]

ACTS.append({
    "slug": "zakon-o-premjeru-i-katastru-nepokretnosti",
    "strict": True,
    "labels_from_gazette": True,
    "label_loose": True,
    "title_below": True,   # each article's title is the line under "Član N."
    "label_dashes": True,  # the indents of čl. 28 st. 2, which the .doc keeps as list bullets
    "cyrillic": True,      # the gazette prints it in Cyrillic, the adopted text is Latin (MH-413)
    "title": "Закон о премјеру и катастру непокретности",
    "gazette": "Službeni glasnik Republike Srpske 34/06, 110/08, 15/10",
    "published": {"issue": "34/06", "date": "2006-04-19",
                  "source": "the running header of Službeni glasnik Republike Srpske 34/06 on its gazette page ('Strana "
                            "14 - Broj 34 SLUŽBENI GLASNIK REPUBLIKE SRPSKE Srijeda, 19. april 2006.')"},
    "base": {"act": "34/06", "url": ASSEMBLY + "Zakon_o_premjeru_i_katastaru_nepokretnosti_0.zip",
             "file": "Zakon_o_premjeru_i_katastaru_nepokretnosti_0.zip"},
    "gazette_pages": {
        "34/06": page_2006("ЗАКОН\nО ПРЕМЈЕРУ И КАТАСТРУ НЕПОКРЕТНОСТИ\n", "Број: 01-337/06"),
        # the amending laws from their first article, as the National Assembly's pages print them
        "110/08": page_2006("Члан 1.\nУ Закону о премјеру и катастру непокретности (“Службени гласник Републике Српске”, број 34/06)",
                            "Број: 01-1741/08",
                            remove=["Сриједа, 26. новембар 2008. СЛУЖБЕНИ ГЛАСНИК РЕПУБЛИКЕ СРПСКЕ Број 110 - Страна 23\n"]),
        # the running header of 15/10 is set in 'CHelv', a Latin YU font, left undecoded ('SLU@BENI' is 'SLUŽBENI')
        "15/10": page_2006("Члан 1.\nУ Закону о премјеру и катастру непокретности (“Службени гласник Републике Српске”, бр. 34/06 и "
                           "110/08)", "Број: 01-1352/09",
                           remove=["20 SLU@BENI GLASNIK REPUBLIKE SRPSKE - Broj 15 \ue00026.02.2010.\ue001\n"]),
    },
    "amendments": [
        {"act": "110/08", "url": ADOPTED + "zakon-o-izmjenama-i-dopunama-zakona-o-premjeru-i-katastru-nepokretnosti-1",
         "file": "NSRS_110-08.html", "start": "Član 1.\nU Zakonu o premjeru", "end": "Broj: 01-1741/08", "compare": True, "strict": True,
         # (adopted text, gazette text): the Assembly's page differs from the gazette page in these marks; the gazette's
         # wording is taken (quotation marks as the page has them)
         "gazette_wording": [("Srpske“,broj 34/06), u članu 2.", "Srpske“, broj 34/06) u članu 2."),
                             ("katastarskog premjera“.", "katastarskog premjera.“."),
                             ("dodaje se riječ „Uprava,“.\nU stavu 4.", "dodaje se riječ: „Uprava,“.\nU stavu 4."),
                             ("obavlja Uprava“.", "obavlja Uprava.“."),
                             ("dodaju se riječi „izvođenje", "dodaju se riječi: „izvođenje")]},
        {"act": "15/10", "url": ADOPTED + "zakon-o-dopunama-zakona-o-premjeru-i-katastru-nepokretnosti",
         "file": "NSRS_15-10.html", "start": "Član 1.\nU Zakonu o premjeru", "end": "Broj: 01-1352/09", "compare": True, "strict": True,
         "gazette_wording": [("„ (9) Korisnik", "„(9) Korisnik"), ("(posredni posjednik)“.", "(posredni posjednik).“.")]},
    ],
    "line_fixes": [(".", None)],   # a line holding only a full stop under the title of čl. 48
    "join_lines": ["obavlja u sjedištu, područnim centrima i"],
    "text_fixes": RS_GAZETTE_34_06 + RS_STRICT_34_06,
    "corrections": [],
    "notes": NOTES_2006,
    "recipe": "rs_cadastre.py",
    "other_urls": [LIST + "?combine=premjeru%20i%20katastru", ADOPTED + "zakon-o-premjeru-i-katastru-nepokretnosti",
                   "https://www.rgurs.org/sr-lat/zakon/1/zakoni"],
})


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    parser.add_argument("--only", help="build only the act with this slug")
    args = parser.parse_args()
    for act in ACTS:
        if not args.only or act["slug"] == args.only:
            rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
