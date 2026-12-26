#!/usr/bin/env python3
"""Ingests the RS insolvency laws (MH-2322): Zakon o stečaju 16/16, Zakon o likvidacionom postupku 82/19.

The text is the National Assembly's adopted Latin text (.doc in a ZIP), compared word by word, then with case and punctuation,
with the gazette page and corrected to it (`rs_education.build`). The .doc of 16/16 loses its Word list numbers: they are taken from
the gazette page. Neither law has been amended (act lists 2016 to 2026). Sources: `corpus/sources/rs--insolvency.md`.
--offline reads the originals already in `raw/`. The norms are built by `rs_insolvency_norms.py`: run it after a rebuild.

  python3 scripts/corpus/rs_insolvency.py [--offline] [--compare] [--only SLUG]
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

ASSEMBLY = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/usvojeni_zakoni/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
NOTES_STECAJ = [
    "In force since the eighth day after publication on 2 March 2016 (čl. 296). It replaced the Zakon o stečajnom postupku (67/02 to 26/10; čl. 295), "
    "which still governs the procedures started under it (čl. 293 st. 1).",
    "No amending law: the act lists of Službeni glasnik RS 2016 to 2026 (issue 124, read on 2026-12-26) name none. Inconclusive "
    "lists: 75, 99 (2016), 55, 110 (2018), 113 (2020), 3 (2021), 116 (2022), 74, 104 (2024). "
    "Decisions of the Constitutional Court on this law were not searched.",
    "Slips of the gazette kept as published: čl. 45 st. 8 'ispunjenje', čl. 57 st. 8 and čl. 58 st. 8 'ovog zakona' for a paragraph of the same article, "
    "čl. 67 st. 8 'upravi spor', čl. 99 st. 2 tač. 4 (30 days, and the end of another sentence: 'kazniće se novčanom kaznom za prekršaj').",
    "References that do not fit, kept as published: listed in corpus/notes/rs.md (MH-2322).",
]
NOTES_LIKVIDACIJA = [
    "In force since the eighth day after publication on 4 October 2019 (čl. 62). It replaced the Zakon o likvidacionom postupku 64/02 (čl. 61).",
    "No amending law: the act lists of Službeni glasnik RS 2019 to 2026 (issue 124, read on 2026-12-26) name none; inconclusive: 113 (2020), 3 (2021), "
    "116 (2022), 74, 104 (2024). The Constitutional Court of RS did not accept an initiative against čl. 11 and 12 (decision of 31 March 2021, "
    "ustavnisud.org, id 4003); other decisions were not searched.",
    "Slips of the gazette kept as published: čl. 8 st. 4 'obavljanje djelatnosti', heading of čl. 12 'prekulzivnosti', čl. 42 'zakasnjelog', čl. 59 'šest mjeseca'.",
]

# (article, the adopted text's words, the gazette's words): the gazette page is the published text. Every pair was read (MH-2322)
GAZETTE_16_16 = [
    ("čl. 3", "stečajnim dužnikom, u", "stečajnim dužnikom u"), ("čl. 3", "lokalne samouprave, za", "lokalne samouprave za"),
    ("čl. 3", "od ovlaštenog prodavca", "od ovlašćenog prodavca"),
    ("čl. 5", "platežno nesposoban, ako:", "platežno nesposoban ako:"), ("čl. 5", "ili nezakonit", "ili na nezakonit"),
    ("čl. 6", "prijedlogom ovlaštenog subjekta", "prijedlogom ovlašćenog subjekta"),
    ("čl. 14", "tražiti vra’awe u", "tražiti vraćanje u"), ("čl. 15", "je operatini organ", "je operativni organ"),
    ("čl. 15", "postupka koji, pod", "postupka koji pod"), ("čl. 15", "su navedena prijavljena", "su navedeni prijavljena"),
    ("čl. 15", "stečajni dužnik o", "stečajni dužnik, o"), ("čl. 16", "postupku je stvarno", "postupku stvarno"),
    ("čl. 16", "nadležan okružni", "nadležan je okružni"),
    ("čl. 19", "stečajnim postupkom, hitne", "stečajnim postupkom hitne"), ("čl. 21", "se time, zbog", "se time zbog"),
    ("čl. 22", "obavezno na davanje", "obavezno za davanje"), ("čl. 23", "žalba osnovana i", "žalba osnovana, i"),
    ("čl. 23", "izvršenje rješenja, ako", "izvršenje rješenja ako"),
    ("čl. 24", "se preispituje odluka", "se preispituju odluka"),
    ("čl. 29", "prijedlog povjerioca, ako", "prijedlog povjerioca ako"),
    ("čl. 30", "restrukturiranja, neiskorištena sredstva", "restrukturiranja, neiskorišćena sredstva"),
    ("čl. 32", "finansijskom izvještaju,", "finansijskom izvještaju;"),
    ("čl. 32", "postupka restrukturiranja,", "postupka restrukturiranja:"), ("čl. 32", "izlučno pravo,", "izlučno pravo;"),
    ("čl. 32", "iznos obaveza,", "iznos obaveza;"), ("čl. 33", "ponuda dužnika", "ponudu dužnika"),
    ("čl. 34", "od ovlaštenog predlagača,", "od ovlašćenog predlagača,"),
    ("čl. 35", "pravima, pravnoj osnovi izlučnog", "pravima, pravnom osnovu izlučnog"),
    ("čl. 39", "i prilozima, dostavi", "i prilozima dostavi"), ("čl. 40", "ovog člana, Sud", "ovog člana Sud"),
    ("čl. 40", "donosi obavještenje koje", "donosi obavještenje, koje"),
    ("čl. 41", "za svaku pojedino", "za svako pojedino"), ("čl. 42", "i internet", "i na internet"),
    ("čl. 43", "o smanjanju potraživanja.", "o smanjenju potraživanja."),
    ("čl. 44", "glasniku Republlike Srpske“", "glasniku Republike Srpske“"),
    ("čl. 44", "obrazlaže ovlašteni predstavnik", "obrazlaže ovlašćeni predstavnik"),
    ("čl. 44", "od ovlaštenog lica.", "od ovlašćenog lica."),
    ("čl. 44", "potpisalo ovlašteno lice", "potpisalo ovlašćeno lice"),
    ("čl. 47", "člana su ništavni.", "člana ništavni su."), ("čl. 47", "podnošenje mjenica na", "podnošenje mjenice na"),
    ("čl. 49", "restrukturiranja poslovnoj banci kod", "restrukturiranja poslovna banka kod"),
    ("čl. 49", "kod kojih dužnik ima otvoren glavni", "kod koje dužnik ima otvoren glavni"),
    ("čl. 51", "izvršnoj ispravi pod", "izvršnoj ispravi, pod"),
    ("čl. 51", "njegovog okončanja, kamate", "njegovog okončanja kamate"), ("čl. 51", "3. ovog ovog", "3. ovog"),
    ("čl. 51", "iznosu zaključenog", "iznosu poravnanja zaključenog"),
    ("čl. 51", "zaključenog poravnanja u", "zaključenog u"), ("čl. 52", "za glasanje, kreditna", "za glasanje kreditna"),
    ("čl. 52", "ovog člana, Agencije", "ovog člana Agencije"), ("čl. 53", "postupak se", "postupak pokreće se"),
    ("čl. 53", "se pokreće pismenim", "se pismenim"), ("čl. 53", "postupka ovlašteni su", "postupka ovlašćeni su"),
    ("čl. 53", "lice, organ ovlašten za zastupanje", "lice, organ ovlašćen za zastupanje"),
    ("čl. 53", "Organ ovlašten za", "Organ ovlašćen za"),
    ("čl. 53", "odnosno organ ovlašten za zastupanje", "odnosno organ ovlašćen za zastupanje"),
    ("čl. 53", "platežne nesposobnosti, kazniće", "platežne nesposobnosti kazniće"),
    ("čl. 53", "Ovlašteni organ", "Ovlašćeni organ"), ("čl. 54", "može povoći do", "može povući do"),
    ("čl. 56", "je stečajni dužnik, odnosno organ ovlašten za zastupanje stečajnog dužnika podnio", "je stečajni dužnik, odnosno organ ovlašćen za zastupanje stečajnog dužnika podnio"),
    ("čl. 56", "stečajni dužnik, odnosno organ ovlašten za zastupanje stečajnog dužnika.", "stečajni dužnik, odnosno organ ovlašćen za zastupanje stečajnog dužnika."),
    ("čl. 57", "zakona, ovlaštenje upravljanja", "zakona, ovlašćenje upravljanja"),
    ("čl. 58", "je stečajni dužnik, odnosno organ ovlašten za zastupanje stečajnog dužnika podnio", "je stečajni dužnik, odnosno organ ovlašćen za zastupanje stečajnog dužnika podnio"),
    ("čl. 58", "stečajni dužnik, odnosno organ ovlašten za zastupanje stečajnog dužnika.", "stečajni dužnik, odnosno organ ovlašćen za zastupanje stečajnog dužnika."),
    ("čl. 58", "ima ovlaštenje da", "ima ovlašćenje da"), ("čl. 63", "čl. 58 i", "čl. 58. i"),
    ("čl. 67", "svakog Suda utvrđuje", "svakog suda utvrđuje"), ("čl. 67", "koja se se", "koja se"),
    ("čl. 67", "stečajnih upravnika, ako", "stečajnih upravnika ako"),
    ("čl. 70", "se propisuje program", "se propisuju program"), ("čl. 71", "od od 100.000", "od 100.000"),
    ("čl. 72", "je ovlašten i", "je ovlašćen i"), ("čl. 72", "upravnik ovlašten je", "upravnik ovlašćen je"),
    ("čl. 72", "organa povjerilaca, u", "organa povjerilaca u"), ("čl. 74", "stečajni upravniik.", "stečajni upravnik."),
    ("čl. 76", "razlučnih povjerilaca je, u", "razlučnih povjerilaca, u"), ("čl. 76", "ograničeno na", "ograničeno je na"),
    ("čl. 76", "je ovlašten da", "je ovlašćen da"), ("čl. 77", "nisu povjerioci, ako", "nisu povjerioci ako"),
    ("čl. 77", "povjerilaca se", "povjerilaca sastoji se"), ("čl. 77", "se sastoji od", "se od"),
    ("čl. 78", "Odbor povjerilaca je ovlašten da", "Odbor povjerilaca ovlašćen je da"),
    ("čl. 78", "iz svoga djelokruga", "iz svog djelokruga"),
    ("čl. 78", "svojih ovlaštenja odbor", "svojih ovlašćenja odbor"),
    ("čl. 79", "prijedlog stečajog upravnika,", "prijedlog stečajnog upravnika,"),
    ("čl. 79", "člana, uzimanjući u", "člana, uzimajući u"),
    ("čl. 80", "proizvode značaje posljedice,", "proizvode značajne posljedice,"),
    ("čl. 83", "Definicja stečajne", "Definicija stečajne"),
    ("čl. 85", "srazmjerno velični svojih", "srazmjerno veličini svojih"),
    ("čl. 88", "stečajnih povjerilaca, namiruju", "stečajnih povjerilaca namiruju"),
    ("čl. 91", "dana počev od", "dana počevši od"), ("čl. 91", "zbog korištenja stvari", "zbog korišćenja stvari"),
    ("čl. 91", "postupka neovlašteno prodata", "postupka neovlašćeno prodata"),
    ("čl. 91", "iz stečajne mase, ako ona", "iz stečajne mase ako ona"),
    ("čl. 92", "mase ovlašteni su", "mase ovlašćeni su"), ("čl. 92", "čl. 186.", "čl. od 186."),
    ("čl. 97", "se poziva predlagač,", "se pozivaju predlagač,"),
    ("čl. 98", "stečajnog postupka, ako", "stečajnog postupka ako"),
    ("čl. 98", "otvoriti direktno, ako", "otvoriti direktno ako"), ("čl. 99", "organ ovlašten za", "organ ovlašćen za"),
    ("čl. 100", "stečajnom dužniku, da", "stečajnom dužniku da"),
    ("čl. 102", "za indiretno oporezivanje", "za indirektno oporezivanje"),
    ("čl. 102", "obavještenje koje", "obavještenje, koje"), ("čl. 102", "postupka – stečajni", "postupka - stečajni"),
    ("čl. 102", "je stečajni dužnik, odnosno organ ovlašten za zastupanje stečajnog dužnika podnio", "je stečajni dužnik, odnosno organ ovlašćen za zastupanje stečajnog dužnika podnio"),
    ("čl. 102", "postupka – povjerilac,", "postupka - povjerilac,"),
    ("čl. 102", "stečajni dužnik, odnosno organ ovlašten za zastupanje stečajnog dužnika.", "stečajni dužnik, odnosno organ ovlašćen za zastupanje stečajnog dužnika."),
    ("čl. 103", "„lica ovlaštena za", "„lica ovlašćena za"), ("čl. 104", "postupka se", "postupka javno se"),
    ("čl. 104", "se javno objavljuje.", "se objavljuje."),
    ("čl. 104", "stečajnog postupka, shodno", "stečajnog postupka shodno"),
    ("čl. 106", "postupka je bez", "postupka su bez"), ("čl. 109", "tuženi, može preuzeti", "tuženi, mogu preuzeti"),
    ("čl. 109", "ispitnog ročita na", "ispitnog ročišta na"), ("čl. 109", "podnijeti prijelog za", "podnijeti prijedlog za"),
    ("čl. 112", "funkcionalnu cijelinu.", "funkcionalnu cjelinu."),
    ("čl. 112", "stečajni upravnik, o", "stečajni upravnik o"), ("čl. 112", "ovog člana, odluči", "ovog člana odluči"),
    ("čl. 112", "postupak se obustavlja.", "postupak obustavlja se."),
    ("čl. 113", "stečajnog postupka, nije", "stečajnog postupka nije"), ("čl. 115", "je ovlašten da", "je ovlašćen da"),
    ("čl. 115", "stečajnu masu, moraju", "stečajnu masu moraju"),
    ("čl. 116", "stečajnog sudije, skupštini", "stečajnog sudije skupštini"),
    ("čl. 117", "su ovlašteni za", "su ovlašćeni za"), ("čl. 125", "kalendarski mjesec, koji", "kalendarski mjesec koji"),
    ("čl. 125", "prebiti sa potraživanjem", "prebiti potraživanjem"), ("čl. 125", "t. 2)", "t. od 2)"),
    ("čl. 126", "kao zakupoprimac, stečajni", "kao zakupoprimac stečajni"),
    ("čl. 128", "Za obaljanje stručnih", "Za obavljanje stručnih"),
    ("čl. 128", "stečajnog postupka, ostvaruju", "stečajnog postupka ostvaruju"),
    ("čl. 129", "stečajnog postupka, sve", "stečajnog postupka sve"),
    ("čl. 129", "Ako nalogoprimac, koji", "Ako nalogoprimac koji"),
    ("čl. 129", "stečajnog postupka, nastavi", "stečajnog postupka nastavi"),
    ("čl. 130", "otvaranje postupka, ne", "otvaranje postupka ne"),
    ("čl. 132", "stečajnog postupka, novčano", "stečajnog postupka novčano"),
    ("čl. 133", "ako povjerilac, čije", "ako povjerilac čije"), ("čl. 133", "stečajnu masu, duguje", "stečajnu masu duguje"),
    ("čl. 133", "povezano lice, u", "povezano lice u"), ("čl. 134", "ili uslovom, ne", "ili uslovom ne"),
    ("čl. 134", "sa ovlaštenjem suda", "sa ovlašćenjem suda"), ("čl. 138", "odobri zajam, umjesto", "odobri zajam umjesto"),
    ("čl. 138", "se pobijati, ako", "se pobijati ako"), ("čl. 139", "dužnika ovlašten na", "dužnika ovlašćen na"),
    ("čl. 141", "odgovara celokupnom svojom", "odgovara cjelokupnom svojom"),
    ("čl. 142", "protiv zastupnika, koji", "protiv zastupnika koji"), ("čl. 142", "dužnika – pravno", "dužnika - pravno"),
    ("čl. 142", "dužnika – pojedinca", "dužnika - pojedinca"), ("čl. 143", "bila ovlaštena da", "bila ovlašćena da"),
    ("čl. 143", "biti ovlaštena da", "biti ovlašćena da"), ("čl. 144", "„Lica ovlaštena za", "„Lica ovlašćena za"),
    ("čl. 145", "stečajni sudija, ako", "stečajni sudija ako"),
    ("čl. 149", "dana imenovanja, stečajni", "dana imenovanja stečajni"),
    ("čl. 151", "male vrijedosti,", "male vrijednosti,"),
    ("čl. 151", "otvaranja stečajnog postupka, stečajni sudija", "otvaranja stečajnog postupka stečajni sudija"),
    ("čl. 154", "obustavu poslovanja, ako", "obustavu poslovanja ako"), ("čl. 155", "ovog člana, radi", "ovog člana radi"),
    ("čl. 156", "nije osnovan, određuje", "nije osnovan određuje"), ("čl. 156", "najniže cijene, ako", "najniže cijene ako"),
    ("čl. 156", "nije osnovan, za", "nije osnovan za"), ("čl. 157", "procijenjene vijednosti.", "procijenjene vrijednosti."),
    ("čl. 157", "smanjuje se se", "smanjuje se"), ("čl. 158", "pravnog lica Sud", "pravnog lica, Sud"),
    ("čl. 160", "Obezbjeđnje (depozit)", "Obezbjeđenje (depozit)"),
    ("čl. 161", "upravnik ovlašten za", "upravnik ovlašćen za"), ("čl. 162", "je ovlašten, u", "je ovlašćen, u"),
    ("čl. 162", "na kojim postoji", "na kojima postoji"), ("čl. 164", "upravnik ovlašten za", "upravnik ovlašćen za"),
    ("čl. 164", "na kome postoji", "na kojima postoji"),
    ("čl. 164", "skupština povjerilaca ako", "skupština povjerilaca, ako"), ("čl. 165", "je ovlašten za", "je ovlašćen za"),
    ("čl. 165", "odrediti rok, unutar", "odrediti rok unutar"), ("čl. 165", "proteka roka, pravo", "proteka roka pravo"),
    ("čl. 167", "tim društvom, ili", "tim društvom ili"), ("čl. 169", "stranoj valuti, dužni", "stranoj valuti dužni"),
    ("čl. 169", "povjerilaca se", "povjerilaca prijavljuju se"), ("čl. 169", "se prijavljuju samo", "se samo"),
    ("čl. 170", "potraživanja se", "potraživanja zajedno se"), ("čl. 170", "se zajedno sa", "se sa"),
    ("čl. 172", "sudija rješenjem uz", "sudija rješenjem, uz"),
    ("čl. 172", "potraživanja blagovremena, dopušteno", "potraživanja blagovremena dopušteno"),
    ("čl. 173", "povjerilac dokaže, u", "povjerilac dokaže u"), ("čl. 176", "zakona se ne", "zakona ne"),
    ("čl. 176", "uzimaju u", "uzimaju se u"), ("čl. 176", "takav osnovan ili", "takav osnovan, ili"),
    ("čl. 178", "pravosnažna presuda, dužan", "pravosnažna presuda dužan"),
    ("čl. 179", "stečajnom upravniku, da", "stečajnom upravniku da"),
    ("čl. 179", "podnese blagovemeno, njegovo", "podnese blagovremeno, njegovo"),
    ("čl. 179", "upravnik ovlašten za", "upravnik ovlašćen za"),
    ("čl. 183", "završnu diobu, prijedlog", "završnu diobu prijedlog"),
    ("čl. 183", "davanje saglasnoti na", "davanje saglasnosti na"), ("čl. 183", "može unovčiti, može", "može unovčiti može"),
    ("čl. 183", "procijenjenoj vrijednosti uz", "procijenjenoj vrijednosti, uz"),
    ("čl. 185", "stečajnom postupku ako", "stečajnom postupku, ako"),
    ("čl. 185", "nakon toga, odlučuje", "nakon toga odlučuje"), ("čl. 185", "stečajnog dužnika a", "stečajnog dužnika, a"),
    ("čl. 185", "ovog člana stečajni", "ovog člana, stečajni"), ("čl. 185", "sa Zakonom kojim", "sa zakonom kojim"),
    ("čl. 185", "postupka se", "postupka objavljuju se"), ("čl. 185", "se objavljuju na", "se na"),
    ("čl. 185", "člana se", "člana dostavlja se"), ("čl. 185", "se dostavlja berzi", "se berzi"),
    ("čl. 187", "naknadnu diobu, ako", "naknadnu diobu ako"),
    ("čl. 187", "upravnih postupka koji", "upravnih postupaka koji"),
    ("čl. 193", "zahtijevao protučinidbu za", "zahtijevao protivčinidbu za"),
    ("čl. 195", "način se", "način primjenjuju se"), ("čl. 195", "se primjenjuju odredbe", "se odredbe"),
    ("čl. 198", "svim učesnima stečajnog", "svim učesnicima stečajnog"),
    ("čl. 198", "slučaju prigovora i", "slučaju prigovora, i"), ("čl. 199", "čl. 196 i", "čl. 196. i"),
    ("čl. 199", "obustavom stečajnog postupka, stečajni dužnik", "obustavom stečajnog postupka stečajni dužnik"),
    ("čl. 200", "dostavljanja rješenja, ako", "dostavljanja rješenja ako"),
    ("čl. 203", "stečajnog postupka, ako", "stečajnog postupka ako"),
    ("čl. 203", "saglasnost skuptine povjerilaca.", "saglasnost skupštine povjerilaca."),
    ("čl. 203", "se podnose sudu", "se podnese sudu"), ("čl. 204", "od pripremne osnove i", "od pripremnog osnova i"),
    ("čl. 204", "i osnove za", "i osnova za"), ("čl. 204", "Pripremna osnova stečajnog", "Pripremni osnov stečajnog"),
    ("čl. 205", "U pripremnoj osnovi stečajnog", "U pripremnom osnovu stečajnog"),
    ("čl. 205", "da preduzmu, da", "da preduzmu da"), ("čl. 205", "Pripremna osnova mora", "Pripremni osnov mora"),
    ("čl. 205", "o osnovama i", "o osnovima i"), ("čl. 205", "Osnova za", "Osnov za"), ("čl. 206", "Osnova za", "Osnov za"),
    ("čl. 206", "načina kompenzacije,", "način kompenzacije,"), ("čl. 208", "u osnovi za", "u osnovu za"),
    ("čl. 209", "u osnovi za", "u osnovu za"), ("čl. 210", "u osnovi za", "u osnovu za"),
    ("čl. 210", "može isključiti, niti", "može isključiti niti"), ("čl. 213", "u osnovu za", "u osnov za"),
    ("čl. 213", "javne evidencije, daju", "javne evidencije daju"), ("čl. 215", "dužniku – pravnom", "dužniku - pravnom"),
    ("čl. 215", "dužnika – pojedinaca,", "dužnika - pojedinaca,"), ("čl. 216", "prema osnovi za", "prema osnovu za"),
    ("čl. 216", "dužnik podnio, očigledno", "dužnik podnio očigledno"),
    ("čl. 216", "stečajnog dužnika, ako", "stečajnog dužnika ako"),
    ("čl. 223", "(2) Razlučni povjerioci na čiji", "(4) Razlučni povjerioci na čiji"),
    ("čl. 230", "imovinsku korist, koja", "imovinsku korist koja"),
    ("čl. 231", "stečajnom postupku, smatra", "stečajnom postupku smatra"),
    ("čl. 233", "stečajnog plana, nakon", "stečajnog plana nakon"), ("čl. 233", "sadrži osnovu za", "sadrži osnov za"),
    ("čl. 233", "plana koju su", "plana koji su"), ("čl. 239", "na osnovu predbilježbe,", "na osnov predbilježbe,"),
    ("čl. 240", "onog povjerioca, prema", "onog povjerioca prema"), ("čl. 242", "stav. 2 ovog", "stav. 2. ovog"),
    ("čl. 244", "stečajnog postupka, stečajni", "stečajnog postupka stečajni"),
    ("čl. 244", "ovog zakona može", "ovog zakona, može"), ("čl. 245", "u osnovi za", "u osnovu za"),
    ("čl. 245", "člana se", "člana sprovodi se"), ("čl. 245", "se sprovodi i", "se i"),
    ("čl. 245", "i ovlaštenja stečajnog", "i ovlašćenja stečajnog"),
    ("čl. 247", "stečajnog plana, imaju", "stečajnog plana imaju"), ("čl. 248", "U osnovi za", "U osnovu za"),
    ("čl. 249", "U osnovi za", "U osnovu za"), ("čl. 255", "dužnika čiji je", "dužnika čije je"),
    ("čl. 256", "stečajnog dužnika, koja", "stečajnog dužnika koja"), ("čl. 257", "i njegovi pravno", "i njegovo pravno"),
    ("čl. 258", "na predmetima, koji", "na predmetima koji"),
    ("čl. 261", "stečajnom postupku, ako", "stečajnom postupku ako"), ("čl. 265", "u postupku, utvrdi", "u postupku utvrdi"),
    ("čl. 266", "ovog člana izlučni", "ovog člana, izlučni"),
    ("čl. 271", "prethodnog pitanju, ali", "prethodnog pitanja, ali"), ("čl. 274", "Namirenja, koja", "Namirenja koja"),
    ("čl. 274", "razlučna prava, koja", "razlučna prava koja"),
    ("čl. 274", "postupku osiguranja, predati", "postupku osiguranja predati"),
    ("čl. 275", "na protučinidbu iz", "na protivčinidbu iz"), ("čl. 276", "je ovlašteno direktno", "je ovlašćeno direktno"),
    ("čl. 276", "stečajnom dužniku, ako", "stečajnom dužniku ako"), ("čl. 276", "266. stavom 1.", "266. stav 1."),
    ("čl. 276", "svoje obaveze, ako", "svoje obaveze ako"), ("čl. 277", "ovog zakona, i", "ovog zakona i"),
    ("čl. 278", "člana ovlašteni su", "člana ovlašćeni su"), ("čl. 278", "zakona ovlašteni su", "zakona ovlašćeni su"),
    ("čl. 278", "opozvati odgađanje, ako", "opozvati odgađanje ako"), ("čl. 279", "267. stava 2.", "267. stav 2."),
    ("čl. 280", "dužnika as redovnim", "dužnika sa redovnim"),
    ("čl. 280", "1. ovog člana Sud otvora", "1. ovog člana, Sud otvora"),
    ("čl. 280", "Ovlaštenja stranog", "Ovlašćenja stranog"), ("čl. 281", "njemu učestvuju, i", "njemu učestvuju i"),
    ("čl. 281", "vršenjem ovlaštenja iz", "vršenjem ovlašćenja iz"),
    ("čl. 282", "odgovarajuće diobne osnove donesene", "odgovarajuće diobnog osnova donesene"),
    ("čl. 282", "ili diobne osnove nisu", "ili diobnog osnova nisu"), ("čl. 282", "o diobi, ako", "o diobi ako"),
    ("čl. 283", "stečajnu kvotu, koja", "stečajnu kvotu koja"), ("čl. 284", "upravnik ovlašten je", "upravnik ovlašćen je"),
    ("čl. 284", "Republici Srpskoj, ako", "Republici Srpskoj ako"), ("čl. 287", "stava 1 ovog", "stava 1. ovog"),
    ("čl. 288", "dužnik ovlašteni su", "dužnik ovlašćeni su"),
    ("čl. 288", "Republici Srpskoj, nezavisno", "Republici Srpskoj nezavisno"), ("čl. 288", "od tog što", "od toga što"),
    ("čl. 288", "drugoj državi, ako", "drugoj državi ako"),
    ("čl. 289", "sličnom postupku primijenjuju se", "sličnom postupku, primjenjuju se"),
    ("čl. 290", "organ ovlašten za", "organ ovlašćen za"),
    ("čl. 293", "vrijeme njihova pokretanja.", "vrijeme njihovih pokretanja."),
    ("čl. 294", "donosi pozakonske akte:", "donosi podzakonske akte:"), ("čl. 294", "važenja zakona", "važenja Zakona"),
]
GAZETTE_82_19 = [
    ("čl. 13", "ovlašteno", "ovlašćeno"),
    ("čl. 42", "zakašnjelog", "zakasnjelog"),
    ("čl. 45", "sticanja", "sticanje"),
    ("čl. 51", "banka", "banke"),
    ("čl. 52", "vrži", "vrši"),
    ("čl. 52", "čiji ", "čijim "),
]

# numbers of the gazette page that restore_labels does not reach (repeated openings, short items)
GAZETTE_16_16 += [
    ("čl. 264", "Prijedlog za priznanje odluke stranog", "(1) Prijedlog za priznanje odluke stranog"),
    ("čl. 264", "Uz prijedlog za priznanje", "(2) Uz prijedlog za priznanje"),
    ("čl. 290", "Novčanom kaznom od 1.000 KM", "(2) Novčanom kaznom od 1.000 KM"),
    ("čl. 291", "ne zaključi osiguranje od", "3) ne zaključi osiguranje od"),
]

ACTS = [
    {
        "slug": "zakon-o-stecaju", "strict": True,
        "title": "Zakon o stečaju",
        "gazette": "Službeni glasnik Republike Srpske 16/16",
        "published": {"issue": "16/16", "date": "2016-03-02",
                      "source": "act list of Službeni glasnik Republike Srpske 16/2016 on online.slglasnik.org (gazette_toc.py, MH-2322)"},
        "base": {"act": "16/16", "url": ASSEMBLY + "Zakon_o_stecaju_la.zip", "file": "Zakon_o_stecaju_la.zip"},
        "title_above": True, "labels_from_gazette": True, "label_skip_titles": True, "label_loose": True,
        "numbered_subtitles": True,
        "line_fixes": [("član 144.", "Član 144."), ("POSTUPAK RESTRUKTURIRANjA", "POSTUPAK RESTRUKTURIRANJA"),
                       # section titles as the gazette numbers them
                       ("4. Nepriznavanje strane odluke o otvaranju stečajnog postupka", "5. Nepriznavanje strane odluke o otvaranju stečajnog postupka"),
                       ("5. Strana prinudna poravnanja i drugi stečajni postupci", "6. Strana prinudna poravnanja i drugi stečajni postupci")],
        # titles and one sentence (čl. 58 st. 7) the .doc breaks over two lines
        "join_lines": ["3. Dejstva potvrđenog stečajnog plana i nadzor nad", "3.1. Priznanje strane odluke nakon otvaranja stečajnog postupka",
                       "3.2. Priznanje strane odluke bez posljedice otvaranja stečajnog", "3.3. Priznanje strane odluke sa posljedicom otvaranja",
                       "4. Otvaranje posebnog stečajnog postupka u Republici Srpskoj kao posljedica",
                       "Prijedlog za priznanje strane odluke", "Trajni obligacioni odnosi za vrijeme prethodnog postupka,",
                       "dužan je da dostavi izvještaj stečajnom",
                       "Sud obavezno dostavlja APIF-u, osim rješenja iz stava 1. ovog člana, i",
                       "Međunarodna nadležnost prema poslovnoj jedinici,"], "text_fixes": GAZETTE_16_16,
        "gazette_pages": {
            "16/16": {"url": "https://web.archive.org/web/20250620071446id_/https://www.rgurs.org/uploads/laws/66_1.%20%D0%97%D0%B0%D0%BA%D0%BE%D0%BD%20%D0%BE%20%D1%81%D1%82%D0%B5%D1%87%D0%B0%D1%98%D1%83.pdf",
                      "file": "16-16.pdf",
                      "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "552-030-00026976-18")], "start": "ЗАКОН\nО СТЕЧАЈУ", "end": "Број: 02/1-021-127/16"},
        },
        "amendments": [], "corrections": [], "notes": NOTES_STECAJ, "recipe": "rs_insolvency.py",
        "other_urls": [LIST + "zakon-o-stecaju"],
    },
    {
        "slug": "zakon-o-likvidacionom-postupku", "strict": True,
        "title": "Zakon o likvidacionom postupku",
        "gazette": "Službeni glasnik Republike Srpske 82/19",
        "published": {"issue": "82/19", "date": "2019-10-04",
                      "source": "act list of Službeni glasnik Republike Srpske 82/2019 on online.slglasnik.org (gazette_toc.py, MH-2322)"},
        "base": {"act": "82/19", "url": ASSEMBLY + "Zak%20o%20likvidacionom%20postupku_la.zip", "file": "Zak_o_likvidacionom_postupku_la.zip"},
        "title_above": True, "text_fixes": GAZETTE_82_19,
        "gazette_pages": {
            "82/19": {"url": "https://web.archive.org/web/20260107011106id_/https://vladars.rs/sr-SP-Cyrl/Vlada/Ministarstva/mper/PAO/Documents/Zakon%20o%20likvidacionom%20postupku%20broj%20082%2019.pdf",
                      "file": "82-19.pdf", "start": "ЗАКОН\nО ЛИКВИДАЦИОНОМ ПОСТУПКУ", "end": "Број: 02/1-021-894/19"},
        },
        "amendments": [], "corrections": [], "notes": NOTES_LIKVIDACIJA, "recipe": "rs_insolvency.py",
        "other_urls": [LIST + "zakon-o-likvidacionom-postupku"],
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the acts' raw/ folders")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    parser.add_argument("--only", help="one act's folder name")
    args = parser.parse_args()
    for act in ACTS:
        if args.only in (None, act["slug"]):
            rs_education.build(act, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
