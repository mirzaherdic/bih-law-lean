# Coverage remediation 2 (MH-359)

Follow-up of MH-356 (`mh-356-remediation-1.md`). Numbers from `python3 scripts/corpus/coverage.py --json` on
2026-12-16, over the 105 acts without `norms_partial` (re-run the script for current numbers).

| | Before (MH-356) | After (MH-359) |
|---|---|---|
| Paragraphs `unread` | 0 | 0 |
| Paragraphs `ambiguous` | 0 | 0 |
| Items `ambiguous` | 1,897 | 876 |
| Items `reviewed` | 1,011 | 1,902 |
| Norms (all acts) | 29,983 | 30,088 |
| Review records | 234 | 431 |

What was done: every ambiguous list of the eight acts the issue names, and of the next three in the ranking, was read
item by item against the norms of its paragraph. Each list has a `covered` record (197 in all); where the paragraph
norm left an item out, merged it away or dropped a substantive qualifier, item norms or a further paragraph norm were
added (105 in all). These eleven acts now have no `ambiguous` item.

| Act | Ambiguous items before | Lists (records) | Norms added |
|---|---|---|---|
| rs/odluka-o-sistemu-upravljanja-u-banci | 180 | 36 | 0 |
| fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit | 119 | 36 | 21 (`cl-7-2-ta`; form fields of the PB forms in čl. 94, 103–106, 108, 111–115, 117 as `.2` norms; `cl-118-2-ta` … `-tg`; `cl-122-1.3`) |
| rs/zakon-o-bankama-republike-srpske | 115 | 22 | 1 (`cl-138-1-t8`, the exception for an account only offered as an option) |
| fbih/pravilnik-o-procedurama-prinudne-naplate-poreznih-obaveza | 90 | 19 | 5 (`cl-28-1-t1`, `cl-29-1-t5`, `cl-48-4-tb`, `cl-53a-2-t2`, `cl-64-6-t9`) |
| fbih/pravilnik-o-dodjeljivanju-identifikacionih-brojeva-… | 83 | 19 | 13 (the form a document must be filed in, "ovjerena kopija ili original", "na uvid", dropped by paragraph norms of čl. 13b, 14, 15a, 16, 18, 25a) |
| state/uputstvo-za-pripremu-modela-tenderske-dokumentacije-i-ponuda | 80 | 7 | 8 (`cl-5-2-te`, `-tg`; `cl-9-4-tb`, `-td`; `cl-20-1-tg`, `-th`, `-tn`, `-tu`) |
| fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dohodak | 78 | 15 | 2 (`cl-48-3-tp`, `cl-75-4-tc`) |
| state/pravilnik-o-kontroli-i-ogranicenoj-provjeri-indirektnih-poreza | 77 | 12 | 2 (`cl-35-2.2`, `cl-50-2.2`) |
| fbih/zakon-o-bankama | 70 | 13 | 3 (`cl-70-1-tb`, `cl-184-3-tg`, `cl-205-2-tc`) |
| state/pravilnik-o-primjeni-zakona-o-akcizama-u-bosni-i-hercegovini | 67 | 14 | 2 (`cl-30-1-tf`, `cl-49-2-ta`) |
| rs/zakon-o-radu | 62 | 7 | 48 (penal provisions: `cl-264-1-t1` … `-t32`, `cl-265-1-t1` … `-t10`, `cl-266-1-t1` … `-t6`, one prohibition per offence with the employer's fine range) |

Readings and text problems noticed (nothing in the corpus text changed, no finding changed):

- State excise Pravilnik čl. 30 st. 1 tač. f lists "skladišni i transportni kalo, rastur, kvar i lom kod proizvođača veći
  od normativa utvrđenog u članu 24." among the non-taxable quantities ("neoporezive količine"), while čl. 24 st. 1 tač.
  b makes excise due on write-offs ("kala, rastura, kvara i loma") above that norm: a possible intra-act candidate for
  the next find-candidates pass in indirect taxes (not recorded here; the issue makes no finding change).
- RS Zakon o radu čl. 265 st. 1 t. 1 cites "člana 175. tačka b)" (a list numbered 1) to 8); already LINT-00012); the
  item norm carries the condition "reference as printed". Čl. 264 st. 1 t. 3 penalises not adopting and publishing a
  work rulebook "u smislu člana 3. stav 4", a paragraph that imposes no such duty (kept as printed).
- FBiH Pravilnik o porezu na dobit čl. 118 st. 2 says "sedam dijelova" and lists eight (a) to h)).
- Uputstvo (tender documents) čl. 20 st. 1 prints items aa) to hh) on the line of z); the report reads them as part of
  tač. z, and the paragraph record covers them (a report quirk MH-360 did not address; harmless here).
- Misprints kept as printed: RS Odluka o sistemu upravljanja čl. 9 st. 3 "интерих", čl. 78 st. 3 "отпужбе", čl. 83 st. 2
  "баке"; state control Pravilnik čl. 35 st. 2 "pravog lica"; FBiH identification Pravilnik "pravno lili fizičko" (čl. 13
  st. 3, čl. 18 st. 3), "orginal" (čl. 15a st. 3); RS Zakon o radu "Novačnom kaznom" (čl. 264, 265).
- Existing norms read as too narrow got an item norm beside them and were not rewritten (ids kept): e.g. prinudna
  naplata `cl-29-1` (item 5 read as only sources the chief considers suitable). Prinudna naplata `cl-65-2-t2` records
  "third degree of kinship" as `count_max: 3` (a degree, not a count); left as is.

Filed MH-367 (the next batch, acts ranked below).

## Remaining ambiguous items by act

| Act | Ambiguous items |
|---|---|
| rs/pravilnik-o-koncesionim-naknadama-i-garancijama-u-oblasti-elektroenergetike-energenata-rudarstva-i-geologije | 61 |
| brcko/zakon-o-koncesijama-u-brcko-distriktu-bosne-i-hercegovine | 58 |
| fbih/pravilnik-o-postupku-povrata-preplacenih-javnih-prihoda-i-obracunu-zatezne-kamate-u-postupcima-povrata | 57 |
| state/pravilnik-o-provodjenju-postupka-prinudne-naplate-indirektnih-poreza | 56 |
| state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti | 54 |
| state/pravilnik-o-registraciji-i-upisu-u-jedinstveni-registar-obveznika-indirektnih-poreza | 50 |
| fbih/odluka-o-sistemu-internog-upravljanja-u-banci | 47 |
| brcko/zakon-o-radu-brcko-distrikta-bosne-i-hercegovine | 37 |
| rs/pravilnik-o-upisu-sindikalnih-organizacija-i-udruzenja-poslodavaca-u-registar | 36 |
| fbih/pravilnik-o-misljenjima-porezne-uprave | 34 |
| rs/odluka-o-izracunavanju-kapitala-banaka | 33 |
| state/pravilnik-o-akciznim-markicama-za-duhanske-preradjevine-alkoholna-pica-vocnu-prirodnu-rakiju-kahvu-i-vino | 28 |
| state/zakon-o-koncesijama-bosne-i-hercegovine | 25 |
| rs/pravilnik-o-sistemu-poreskog-knjigovodstva-u-republici-srpskoj | 24 |
| rs/pravilnik-o-transfernim-cijenama-i-metodama-za-njihovo-utvrdjivanje | 21 |
| fbih/odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-banke | 20 |
| fbih/odluka-o-uslovima-i-postupku-za-izdavanje-i-odbijanje-izdavanja-saglasnosti-za-izbor-odnosno-imenovanje-clanova-nadzornog-odbora-i-uprave-banke-i-ukidanje-izdatih-saglasnosti | 18 |
| fbih/pravilnik-o-poreznoj-rezidentnosti | 17 |
| state/pravilnik-o-pracenju-postupaka-javnih-nabavki | 13 |
| state/pravilnik-o-registru-ugovora-o-koncesijama | 12 |
| state/pravilnik-o-postupku-dodjele-ugovora-o-uslugama-iz-aneksa-ii-zakona-o-javnim-nabavkama | 12 |
| rs/pravilnik-o-vodjenju-evidencija-o-prisustvu-radnika-na-radu | 12 |
| rs/pravilnik-o-sadrzaju-pismenog-obracuna-plate | 12 |
| state/pravilnik-o-uslovima-i-nacinu-koristenja-e-aukcije | 11 |
| state/pravilnik-o-provodjenju-zajednicke-nabavke-centralizovane-nabavke-i-uspostavljanju-centralnog-nabavnog-organa | 11 |
| state/pravilnik-o-obuci-sluzbenika-za-javne-nabavke | 11 |
| fbih/zakon-o-koncesijama | 10 |
| rs/zakon-o-koncesijama | 9 |
| rs/pravilnik-o-nacinu-utvrdjivanja-trzisne-vrijednosti-transakcija-izmedju-povezanih-lica | 9 |
| fbih/uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-federaciji-bosne-i-hercegovine | 9 |
| rs/pravilnik-o-sadrzaju-i-nacinu-vodjenja-knjiga-i-evidencija-i-pravila-za-uskladjivanje-prihoda-i-rashoda-od-samostalne-djelatnosti | 8 |
| state/uputstvo-o-uslovima-i-nacinu-na-koji-sektorski-ugovorni-organ-dodjeljuje-ugovore-povezanom-preduzecu | 7 |
| rs/pravilnik-o-registraciji-kolektivnih-ugovora | 7 |
| rs/pravilnik-o-uslovima-nacinu-i-postupku-ostvarivanja-prava-na-oporezivanje-dohotka-iz-stranih-izvora | 6 |
| rs/pravilnik-o-registraciji-ugovora-o-radu-van-prostorija-poslodavca-i-ugovora-o-radu-kucnog-pomocnog-osoblja | 6 |
| rs/odluka-o-upravljanju-kreditnim-rizikom-i-utvrdjivanju-ocekivanih-kreditnih-gubitaka | 6 |
| rs/odluka-o-poslovanju-banaka-sa-licima-u-posebnom-odnosu-sa-bankom | 6 |
| fbih/odluka-o-izracunavanju-kapitala-banke | 6 |
| fbih/pravilnik-o-izdavanju-uvjerenja-o-cinjenicama-iz-sluzbenih-evidencija-porezne-uprave-federacije-bosne-i-hercegovine | 5 |
| state/odluka-o-koristenju-jedinstvenog-rjecnika-javnih-nabavki | 4 |
| rs/pravilnik-o-uslovima-i-nacinu-oporezivanja-porezom-po-odbitku | 4 |
| fbih/pravilnik-o-poreznim-prijavama | 2 |
| rs/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti | 1 |
| fbih/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti | 1 |
