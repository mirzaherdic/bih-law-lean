#!/usr/bin/env python3
"""Ingests the RS Zakon o socijalnoj zaštiti, 37/12 with 90/16, 94/19, 42/20, 36/22 and 59/26 applied (MH-2526).

The National Assembly's adopted texts are compared with the gazette pages the Institute for Social Protection of RS posts
(zszrs.org); the edits are in scripts/corpus/amendments/rs-zakon-o-socijalnoj-zastiti.json. 90/16 (whose adopted text the
Assembly's page no longer links) and the decree with force of law 42/20 are scans, transcribed below from renderings.
--compare prints every word difference from the gazette page.

  python3 scripts/corpus/rs_social_protection.py [--offline] [--compare]
"""
import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import rs_education  # noqa: E402

# The downloads need no contact details in the request.
rs_education.USER_AGENT = "Mozilla/5.0 (X11; Linux x86_64)"

FILES = "https://www.narodnaskupstinars.net/sites/default/files/upload/dokumenti/akti/"
LIST = "https://www.narodnaskupstinars.net/la/akti/usvojeni-zakoni/"
INSTITUTE = "https://zszrs.org/wp-content/uploads/"
LAW = INSTITUTE + "2024/04/{}.-ZAKON-O-SOCIJALNOJ-ZASTITI-REPUBLIKE-SRPSKE-Sluzbeni-glasnik-Republike-Srpske-{}.pdf"
DECREE = (INSTITUTE + "2024/04/4.-UREDBA-SA-ZAKONSKOM-SNAGOM-O-DOPUNAMA-ZAKONA-O-SOCIJALNOJ-ZASTITI-"
          "Sluzbeni-glasnik-Republike-Srpske-42-2020.pdf")
NOTES = [
    "Not an official consolidated text: none exists on an official site (the gazette's e-RP database is paid). The text is the Zakon o socijalnoj zaštiti as adopted for Službeni glasnik "
    "Republike Srpske 37/12 (27 April 2012, in force on the eighth day, 5 May 2012, čl. 152), with 90/16 (26 October 2016), 94/19 (11 November 2019, in force 1 January 2020), the decree with force of law "
    "42/20 (30 April 2020, in force the next day; confirmed by the Assembly, decision in 53/20), 36/22 (21 April 2022, in force 1 May 2022) and 59/26 (26 June 2026) applied by hand-written edits (MH-2526).",
    "Sources. The words of 37/12, 94/19, 36/22 and 59/26 are the National Assembly's adopted texts, compared with the gazette pages the Institute for Social Protection of RS posts (zszrs.org): 37/12, 36/22 "
    "and 59/26 by script, word by word and then with case and the marks . , ; : ( ) /, and corrected to the gazette's wording. 94/19 is a scan, read by eye: the same words, five small differences "
    "of case and commas taken from the gazette. 90/16 and 42/20 are scans too and were transcribed from them; no adopted text of either was found on the Assembly's site.",
    "How the amendments were read. 90/16 čl. 6 quotes 'srodnike koji imaju obavezu da ih izdržavaju' for čl. 22 st. 2, which printed 'srodnike koji su obavezni da ih izdržavaju', and 90/16 čl. 15 quotes "
    "'nakon obavljanja pripravničkog staža' for čl. 93 st. 1, which printed 'nakon obavljenog pripravničkog staža': the printed words were replaced or deleted. 94/19 čl. 4 deleted čl. 30 without "
    "renumbering. 36/22 put 'neto plata' back in the places it names. The later items of the lists of čl. 20 and 133 st. 1 were relettered by 94/19 and 59/26.",
    "Kept as published: 'ovog zakona' in the transitional articles added by the amending laws (čl. 147a, 148a, 148v, 149a) and in čl. 93 st. 6 and 146 does not say which law it means; čl. 145 still fines breaches of čl. 84 'st. 4. i 5', which 90/16 made st. 3 and 4 (LINT-00353); 'novačnu' (čl. 148 st. 7). The gazette's name inside "
    "a quoted text is written with the act's own marks.",
    "Not in corpus/: the minister's instruction on paying funds to the local self-government units (čl. 135 st. 2; 59/12) and the other bylaws of the law.",
    "Amendment check: the act lists of the gazette 2012 to 2026 (gazette_toc.py, to 26 December 2026) show no other act on this law; the lists of 50, 80, 108/12, 39, 105/14, 75, 99/16, 55, 110/18, 113/20, 3/21, 116/22, 74, 104/24 were not "
    "conclusive. 59/26 čl. 1 itself cites 37/12, 90/16, 94/19, 42/20 and 36/22. Laws of another title that amend this law, and Constitutional Court decisions listed without its name, would not show.",
]
# Службени гласник Републике Српске 90/16, pp. 2-4, and 42/20, p. 2, transcribed from renderings of the scans (MH-2526)
TEXT_90_16 = """ЗАКОН
О ИЗМЈЕНАМА И ДОПУНАМА ЗАКОНА О СОЦИЈАЛНОЈ ЗАШТИТИ
Члан 1.
У Закону о социјалној заштити (“Службени гласник Републике Српске”, број 37/12) у члану 3. у ставу 2. послије ријечи: “Установе” додају се ријечи: “и други пружаоци услуга”.
Члан 2.
У члану 11. у ставу 2. послије ријечи: “члана” додају се ријечи: “могу бити”, а ријеч: “су” брише се.
Члан 3.
У члану 18. у ставу 1. у тачки а) подтачка 2) мијења се и гласи:
“2) са оштећењем вида, слуха, са оштећењем у говорно-гласовној комуникацији, са тјелесним оштећењем и/или хроничним обољењем, са интелектуалним оштећењем, са психичким поремећајем и/или обољењем, вишеструким оштећењима, или са другим оштећењем или обољењем, који доводе до потешкоћа у психомоторном и сензомоторном развоју, а која значајно отежавају функционисање у активностима свакодневног живота,”.
У тачки б) подтачка 2) мијења се и гласи:
“2) лице са инвалидитетом, а то су лица са дугорочним физичким, психичким, интелектуалним или сензорним умањеним способностима, која у интеракцији са различитим баријерама могу ометати њихово пуно и ефективно учествовање у друштву на основу једнакости са другима,”.
Члан 4.
У члану 19. у ставу 4. послије ријечи: “година” запета и ријечи: “осим лица којем је продужено родитељско право” бришу се.
Члан 5.
У члану 21. у ставу 3. послије ријечи: “појединац” запета и ријечи: “чланови породице” бришу се.
Члан 6.
У члану 22. у ставу 1. ријечи: “сроднике који имају обавезу да га издржавају” замјењују се ријечима: “обвезнике издржавања”, а ријеч: “сродници” замјењује се ријечима: “обвезници издржавања”.
У ставу 2. ријечи: “сроднике који имају обавезу да их издржавају” замјењују се ријечима: “обвезнике издржавања”, а ријеч: “сродници” замјењује се ријечима: “обвезници издржавања”.
Члан 7.
У члану 27. у ставу 1. ријеч: “располагања” замјењује се ријечју: “својине”.
Став 5. мијења се и гласи:
“(5) Располагање имовином из става 1. овог члана врши се у складу са одредбама закона којим се регулише располагање стварним правима на непокретностима.”.
Члан 8.
У члану 32. у ставу 1. послије ријечи: “заштите” додају се ријечи: “или су смјештени у другу установу на терет буџетских средстава”.
Члан 9.
У члану 38. у ставу 10. ријеч: “располагања” замјењује се ријечју: “својине”.
Члан 10.
У члану 82. у ст. 1, 3. и 4. послије ријечи: “заштите” додају се ријечи: “и обављање дјелатности из социјалне заштите”.
Члан 11.
У члану 84. став 3. брише се.
Досадашњи ст. 4. и 5. постају ст. 3. и 4.
Члан 12.
У члану 86. став 2. мијења се и гласи:
“(2) Органи управљања у установама социјалне заштите чији је оснивач Влада и јединица локалне самоуправе су директор и управни одбор.”.
Послије става 2. додаје се нови став 3, који гласи:
“(3) Орган управљања у установама социјалне заштите чији је оснивач правно и физичко лице је директор.”.
Досадашњи став 3. постаје став 4.
Члан 13.
У члану 87. у ставу 3. ријечи: “за смјештај корисника” замјењују се ријечима: “социјалне заштите”.
Члан 14.
У члану 91. у ставу 1. послије ријечи: “усмјерења” запета и ријечи: “а који непосредно раде са корисницима на пружању социјалних услуга” бришу се.
У ставу 2. послије ријечи: “социолог” и запете додају се ријечи: “менаџер социјалне политике и социјалне заштите” и запета.
Члан 15.
У члану 93. у ставу 1. послије ријечи: “заштите” ријечи: “након обављања приправничког стажа” бришу се.
Став 6. мијења се и гласи:
“(6) Министар доноси правилник о полагању стручног испита у области социјалне заштите у року од 90 дана од дана ступања на снагу овог закона.”.
У ставу 7. послије ријечи: “стажа” додају се запета и ријеч: “поступак”, а послије ријечи: “испита” додају се ријечи: “за стручне раднике”.
Члан 16.
У члану 97. послије ријечи: “радних односа” додају се запета и ријечи: “закон који регулише обрачун плате и других примања запослених у јавним службама”.
Члан 17.
У члану 146. ст. 1. и 2. мијењају се и гласе:
“(1) Установе социјалне заштите ће ускладити своју организацију и опште акте са одредбама овог закона најкасније до 31. децембра 2016. године.
(2) Јединице локалне самоуправе у којима није основан Центар основаће Центар или одјељење заједничког Центра најкасније до 31. децембра 2017. године.”.
Послије става 2. додаје се нови став 3, који гласи:
“(3) За обављање дјелатности социјалне заштите установе социјалне заштите и друга правна лица која обављају дјелатност социјалне заштите прибавиће рјешење министра из члана 82. став 3. овог закона најкасније до 31. децембра 2016. године.”.
Досадашњи ст. 3, 4. и 5. постају ст. 4, 5. и 6.
Члан 18.
Послије члана 147. додаје се нови члан 147а, који гласи:
“Члан 147а.
(1) Стручни радници који имају до 20 година радног искуства у области социјалне, породичне и дјечје заштите, а нису положили стручни испит до дана ступања на снагу овог закона обавезни су, а у складу са одредбама члана 93. Закона, да полажу стручни испит уз приложену потврду о радном искуству у струци.
(2) Стручни радници из става 1. овог члана дужни су да положе стручни испит у року од шест мјесеци од дана ступања на снагу овог закона.
(3) Стручни испит нису дужни да полажу стручни радници запослени у установама социјалне заштите који имају најмање 20 година радног искуства у струци у области социјалне, породичне и дјечје заштите.
(4) Стручним радницима који су положили стручни испит за рад у органима републичке управе до ступања на снагу овог закона признаје се тај испит као стручни испит у области социјалне заштите.”.
Члан 19.
У члану 149. у ставу 1. у тачки ж) послије ријечи: “заштите” додају се ријечи: “и обављање дјелатности социјалне заштите”.
Члан 20.
Овај закон ступа на снагу осмог дана од дана објављивања у “Службеном гласнику Републике Српске”.
Број: 02/1-021-1177/16"""
TEXT_42_20 = """УРЕДБУ СА ЗАКОНСКОМ СНАГОМ
О ДОПУНАМА ЗАКОНА О СОЦИЈАЛНОЈ ЗАШТИТИ
Члан 1.
У Закону о социјалној заштити (“Службени гласник Републике Српске”, бр. 37/12, 90/16 и 94/19) у члану 35в. послије става 5. додаје се нови став 6, који гласи:
“(6) Изузетно од става 2. овог члана, висина тјелесног оштећења за дјецу до навршених 18 година за вријеме ванредне ситуације или ванредног стања може се утврдити у складу са прописима којима се уређује медицинско вјештачење у пензијском и инвалидском осигурању.”.
Члан 2.
Послије члана 148а. додаје се нови члан 148б, који гласи:
“Члан 148б.
Право на личну инвалиднину које се остварује на основу висине тјелесног оштећења утврђеног у складу са чланом 35в. став 6. овог закона признаје се привременим рјешењем до окончања поступка и утврђивања тјелесног оштећења у складу са чланом 35в. став 2. овог закона.”.
Члан 3.
Ова уредба ступа на снагу наредног дана од дана објављивања у “Службеном гласнику Републике Српске”, а поднијеће се на потврду Народној скупштини Републике Српске чим она буде у могућности да се састане.
Број: 01-020-1331/20"""
# (article, the adopted text's words, the gazette's words)
TEXT_FIXES = [
    ("čl. 1", "zakonom uređuje se sistem", "zakonom uređuju se sistem"),
    ("čl. 14", "obavljanje djelatnosi socijalne", "obavljanje djelatnosti socijalne"),
    ("čl. 21", "primanjima po drugim osnovama.", "primanjima po drugim osnovima."),
    ("čl. 25", "stava 4. ovog člana propisuje se sastav", "stava 4. ovog člana propisuju se sastav"),
    ("čl. 47", "po svim osnovama ne", "po svim osnovima ne"),
    ("čl. 50", "Ministar donosi pravilnik", "(1) Ministar donosi pravilnik"),
    ("čl. 69", "roditelja ili staratelja.", "roditelja ili staraoca."),
    ("čl. 78", "stava 6. ovog člana propisuje se", "stava 6. ovog člana propisuju se"),
    ("čl. 79", "zakonski zaspupnik", "zakonski zastupnik"),
    ("čl. 83", "Na osnovu rješenja", "(1) Na osnovu rješenja"),
    ("čl. 89", "Ustanova socijalne zaštite podnosi", "(1) Ustanova socijalne zaštite podnosi"),
    ("čl. 98", "Zavod za socijalnu zaštitu", "1. Zavod za socijalnu zaštitu"),
    ("čl. 99", "podatake i publikacije", "podatke i publikacije"),
    ("čl. 106", "Ustanove socijalne zaštite za smještaj", "3. Ustanove socijalne zaštite za smještaj"),
    ("čl. 108", "iz stava 1. ovog člana obezbjeđuje se", "iz stava 1. ovog člana obezbjeđuju se"),
    ("čl. 114", "korisnicima se obezbjeđuje:", "korisnicima se obezbjeđuju:"),
    ("čl. 121", "u prihvatitilištu", "u prihvatilištu"),
    ("čl. 133", "U budžetu Republike obezbjeđuju se", "(1) U budžetu Republike obezbjeđuju se"),
    ("čl. 137", "Ministar donosi pravilnik", "(1) Ministar donosi pravilnik"),
    ("čl. 137", "Pravilnikom iz stava 1.", "(2) Pravilnikom iz stava 1."),
    ("čl. 147", "Socijalni radnici, pravnici", "(1) Socijalni radnici, pravnici"),
    ("čl. 147", "Zaposleni iz stava 1.", "(2) Zaposleni iz stava 1."),
    ("čl. 148", "Korisnik kojem je priznato pravo na novčanu", "(1) Korisnik kojem je priznato pravo na novčanu"),
    ("čl. 148", "novčanu pomoć od 01.01.2013. godine", "novčanu pomoć od 1. januara 2013. godine"),
    ("čl. 148", "počev od 01.01.2013. godine", "počev od 1. januara 2013. godine"),
    ("čl. 148", "da provede postupak pre ispitivanja", "da sprovede postupak preispitivanja"),
    # punctuation and case, from the strict comparison
    ("čl. 5", "koja pružaju usluge, pružiće", "koja pružaju usluge pružiće"),
    ("čl. 7", "iz ovog zakona, korisnik", "iz ovog zakona korisnik"),
    ("čl. 14", "d ustanova socijalne zaštite, i", "d ustanova socijalne zaštite i"),
    ("čl. 17", "potrebna socijalna zaštita,", "potrebna socijalna zaštita;"),
    ("čl. 18", "17. ovog zakona su:", "17. ovog zakona, su:"),
    ("čl. 18", "zaostalošću, višestrukim smetnjama, ili", "zaostalošću, višestrukim smetnjama ili"),
    ("čl. 18", "drugih nepredvidivih okolnosti,", "drugih nepredvidivih okolnosti;"),
    ("čl. 19", "uzeta na izdržavanje, i", "uzeta na izdržavanje i"),
    ("čl. 22", "sa Porodičnim zakonom, ili", "sa Porodičnim zakonom ili"),
    ("čl. 22", "obavezu međusobnog izdržavanja, ostvaruje", "obavezu međusobnog izdržavanja ostvaruje"),
    ("čl. 26", "1. ovog zakona, koji", "1. ovog zakona koji"),
    ("čl. 27", "zbog posjedovanja imovine pod", "zbog posjedovanja imovine, pod"),
    ("čl. 28", "stanje socijalne potrebe, nemaju", "stanje socijalne potrebe nemaju"),
    ("čl. 29", "po drugom osnovu, ostvaruje", "po drugom osnovu ostvaruje"),
    ("čl. 32", "u zdravstvenom stanju, neophodna", "u zdravstvenom stanju neophodna"),
    ("čl. 34", "i fizioloških potreba, i", "i fizioloških potreba i"),
    ("čl. 35", "po drugom osnovu, ostvaruje", "po drugom osnovu ostvaruje"),
    ("čl. 38", "stanje socijalne potrebe, nema", "stanje socijalne potrebe nema"),
    ("čl. 38", "koje ima imovinu a", "koje ima imovinu, a"),
    ("čl. 39", "ustanovu za smještaj, prilikom", "ustanovu za smještaj prilikom"),
    ("čl. 39", "u vidu džeparca, licu", "u vidu džeparca licu"),
    ("čl. 40", "i sličnih situacija, potreban", "i sličnih situacija potreban"),
    ("čl. 42", "koji vrši zbrinjavanje, rukovodiće", "koji vrši zbrinjavanje rukovodiće"),
    ("čl. 44", "kojoj se zbrinjava, uređuju", "kojoj se zbrinjava uređuju"),
    ("čl. 44", "u hraniteljsku porodicu, prilikom", "u hraniteljsku porodicu prilikom"),
    ("čl. 47", "iz budžetskih sredstava, ako:", "iz budžetskih sredstava ako:"),
    ("čl. 54", "porodici u cjelini, koji", "porodici u cjelini koji"),
    ("čl. 57", "nesposobno za rad, u", "nesposobno za rad u"),
    ("čl. 61", "prihode plaćaju porezi, i", "prihode plaćaju porezi i"),
    ("čl. 62", "i hraniteljskoj porodici, snosi", "i hraniteljskoj porodici snosi"),
    ("čl. 63", "porodicu punoljetnih lica, dužan", "porodicu punoljetnih lica dužan"),
    ("čl. 67", "postojeće činjenično stanje, potrebno", "postojeće činjenično stanje potrebno"),
    ("čl. 69", "ne žive zajedno, mjesna", "ne žive zajedno mjesna"),
    ("čl. 70", "prije nastupanja promjene, obezbijediće", "prije nastupanja promjene obezbijediće"),
    ("čl. 74", "zastupnik ili staralac, dužan", "zastupnik ili staralac dužan"),
    ("čl. 79", "njegov zakonski zastupnik i", "njegov zakonski zastupnik, i"),
    ("čl. 80", "utvrđenih ovim zakonom, vrše", "utvrđenih ovim zakonom vrše"),
    ("čl. 82", "snosi podnosilac zahtjeva, čine", "snosi podnosilac zahtjeva čine"),
    ("čl. 87", "za smještaj korisnika, za", "za smještaj korisnika za"),
    ("čl. 91", "2. ovog člana su", "2. ovog člana, su"),
    ("čl. 93", "snosi podnosilac zahtjeva, čine", "snosi podnosilac zahtjeva čine"),
    ("čl. 97", "ugovora o radu, i", "ugovora o radu i"),
    ("čl. 97", "osnovu radnog odnosa, primjenjuje", "osnovu radnog odnosa primjenjuje"),
    ("čl. 108", "dana života djeteta, kojima", "dana života djeteta kojima"),
    ("čl. 108", "i drugih okolnosti, potrebno", "i drugih okolnosti potrebno"),
    ("čl. 121", "i sličnih situacija, potrebno", "i sličnih situacija potrebno"),
    ("čl. 124", "smatra stručnim radnikom, ako:", "smatra stručnim radnikom ako:"),
    ("čl. 130", "kao profesionalne djelatnosti, ako", "kao profesionalne djelatnosti ako"),
    ("čl. 137", "na godišnjem nivou, u", "na godišnjem nivou u"),
    ("čl. 139", "po službenoj dužnosti, ili", "po službenoj dužnosti ili"),
    ("čl. 140", "djelatnost socijalne zaštite, obavlja", "djelatnost socijalne zaštite obavlja"),
    ("čl. 141", "u socijalnoj zaštiti, dužan", "u socijalnoj zaštiti dužan"),
    ("čl. 141", "se obavlja djelatnost, u", "se obavlja djelatnost u"),
    ("čl. 141", "odnosno pružanje usluga, suprotno", "odnosno pružanje usluga suprotno"),
    ("čl. 142", "ustanova socijalne zaštite bez", "ustanova socijalne zaštite, bez"),
    ("čl. 142", "(7) Ministar na", "(7) Ministar, na"),
    ("čl. 144", "slučaju smrti korisnika, po", "slučaju smrti korisnika po"),
    ("čl. 145", "ustanova socijalne zaštite, ako:", "ustanova socijalne zaštite ako:"),
    ("čl. 146", "nije osnovan Centar, osnovaće", "nije osnovan Centar osnovaće"),
    ("čl. 147", "stepena stručne spreme, mogu", "stepena stručne spreme mogu"),
    ("čl. 148", "zahtjev nadležnom centru, za", "zahtjev nadležnom centru za"),
    ("čl. 148", "a) ovog zakona, vršiće", "a) ovog zakona vršiće"),
    ("čl. 149", "142. stav 8),", "142. stav 8)."),
    ("čl. 149", "55. stav 4)", "55. stav 4),"),
    ("čl. 101", "zaštite i socijalnog rada, Centar", "zaštite i socijalnog rada Centar"),
    ("čl. 135", "posredstvom Cent", "posredstvom cent"),
]
ACT = {
    "slug": "zakon-o-socijalnoj-zastiti",
    "title": "Zakon o socijalnoj zaštiti",
    "gazette": "Službeni glasnik Republike Srpske 37/12, 90/16, 94/19, 42/20, 36/22, 59/26",
    "published": {"issue": "37/12", "date": "2012-04-27",
                  "source": "act list of Službeni glasnik Republike Srpske 37/2012 on online.slglasnik.org (gazette_toc.py, MH-2526)"},
    "base": {"act": "37/12", "url": FILES + "usvojeni_zakoni/Zakon_o_socijalnoj%20zastiti_0.zip", "file": "37-12.zip"},
    "numbered_subtitles": True,
    "norms_partial": "MH-2526: norms extracted only for the health insurance of beneficiaries (čl. 29, 35, 41, 45) and financing (čl. 132 to 135), read for BIH-3597. The rest of the act is not extracted and was not "
                     "searched for candidates.",
    "spaced": True,
    "strict": True,   # compared with case and punctuation too
    "gazette_pages": {
        "37/12": {"url": LAW.format(1, "37-2012"), "file": "SG_37-12.pdf",
                  "start": "ЗА КОН\nО СО ЦИ ЈАЛ НОЈ ЗА ШТИ ТИ", "end": "Број: 01-504/12"},
        "90/16": {"url": LAW.format(2, "90-2016"), "file": "SG_90-16.pdf", "transcription": TEXT_90_16,
                  "start": "ЗАКОН\n", "end": "Број: 02/1-021-1177/16"},
        "42/20": {"url": DECREE, "file": "SG_42-20.pdf", "transcription": TEXT_42_20,
                  "start": "УРЕДБУ", "end": "Број: 01-020-1331/20"},
        "36/22": {"url": LAW.format(5, "36-2022"), "file": "SG_36-22.pdf",
                  "start": "ЗАКОН\nО ИЗМЈЕНАМА И ДОПУНИ ЗАКОНА О СОЦИЈАЛНОЈ", "end": "Број: 02/1-021-393/22",
                  "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Језик", "Број 36 21.4.2022.")]},
        "59/26": {"url": INSTITUTE + "2026/07/Zakon-o-dopunama-Zakona-o-socijalnoj-zastiti-Sluzbeni-glasnik-Republike-Srpske-broj-5926.pdf",
                  "file": "SG_59-26.pdf", "start": "ЗАКОН\nО ДОПУНАМА ЗАКОНА О СОЦИЈАЛНОЈ", "end": "Број: 02/1-021-803/26",
                  "drop": [("СЛУЖБЕНИ ГЛАСНИК\nРЕПУБЛИКЕ СРПСКЕ Српски", "Број 59 26.6.2026."),
                           ("26.6.2026. СЛУЖБЕНИ ГЛАСНИК", "Број 59 3")]},
    },
    "amendments": [
        {"act": "90/16", "gazette_only": True},
        # the gazette page is a scan (CCITT) read by eye against the adopted text: house style apart, these differ
        {"act": "94/19", "url": FILES + "usvojeni_zakoni/Zak%20izm%20dop%20Zak%20soc%20zastiti_la.zip", "file": "94-19.zip",
         "end": "Broj: 02/1-021-1052/19", "outline_copy": {"url": LAW.format(3, "94-2019"), "file": "SG_94-19.pdf"},
         "gazette_wording": [("donosi Pravilnik o", "donosi pravilnik o"), ("donijeti Pravilnik", "donijeti pravilnik"),
                             ("sa nadležnim Centrom pruža", "sa nadležnim centrom pruža"),
                             ("propisane ovim zakonom, Centar", "propisane ovim zakonom Centar"),
                             # the act's own marks for a name quoted inside the quoted text
                             ("‘Službeni glasnik Republike Srpske’, br. 6/19", "„Službeni glasnik Republike Srpske“, br. 6/19")],
         "gazette_wording_all": [("novorođenčeta, ne", "novorođenčeta ne", 2)]},
        {"act": "42/20", "gazette_only": True},
        {"act": "36/22", "url": FILES + "usvojeni_zakoni/Zakon.%20o%20izmjenama%20i%20dopuni%20Zakon%20o%20socijalnoj%20zastiti_la.zip",
         "file": "36-22.zip", "end": "Broj: 02/1-021-393/22", "compare": True, "strict": True,
         "gazette_wording": [("novi član 148v. koji", "novi član 148v, koji"),
                             ("94/19 i 42/20), u članu", "94/19 i 42/20) u članu"),
                             ("sa odredbama ovog zakona, u roku", "sa odredbama ovog zakona u roku")]},
        {"act": "59/26", "url": FILES + "javna_rasprava/Zak%20o%20dop%20Zak%20o%20soc%20zastiti.zip", "file": "59-26.zip",
         "end": "Broj: 02/1-021-803/26", "compare": True, "strict": True,
         "gazette_wording": [("Korisnici prava na ličnu", "(1) Korisnici prava na ličnu"),
                             ("njegu drugog lica“ dodaje se zapeta i riječi", "njegu drugog lica“ dodaju se zapeta i riječi"),
                             # the gazette's house style in the instructions
                             ("42/20 i 36/22), u članu", "42/20 i 36/22) u članu"), ("član 35g. koji", "član 35g, koji"),
                             ("37b. i 37v. koji", "37b. i 37v, koji"),
                             ("U dosadašnjoj tački e) koja postaje tačka z) ", "U dosadašnjoj tački e), koja postaje tačka z), ")],
         "gazette_wording_all": [("nova tačka g) koja", "nova tačka g), koja", 2), ("nova tačka đ) koja", "nova tačka đ), koja", 2),
                                 ("tačke g) koja postaje tačka d) dodaje", "tačke g), koja postaje tačka d), dodaje", 2)]},
    ],
    "join_lines": ["pomoć i njegu u", "o svom radu osnivaču i", "pomoć ostvariće ovo pravo"],
    "text_fixes": TEXT_FIXES,
    "text_fixes_all": [("korišt", "korišć", 13), ("ovlašt", "ovlašć", 3)],
    "corrections": [],
    "notes": NOTES,
    "recipe": "rs_social_protection.py",
    "other_urls": [LIST + "zakon-o-socijalnoj-zastiti"],
}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--offline", action="store_true", help="use the originals in the act's raw/ folder")
    parser.add_argument("--compare", action="store_true", help="print every word difference from the gazette page")
    args = parser.parse_args()
    rs_education.build(ACT, args.offline, args.compare)
    return 0


if __name__ == "__main__":
    sys.exit(main())
