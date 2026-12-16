# Coverage remediation 1 (MH-356)

Follow-up of the MH-345 pilot (`mh-345-pilot.md`). Numbers from `python3 scripts/corpus/coverage.py --json` on
2026-12-16, over the 105 acts without `norms_partial` (re-run the script for current numbers).

| | Before (MH-345) | After (MH-356) |
|---|---|---|
| Paragraphs `unread` | 2 | 0 |
| Paragraphs `ambiguous` | 71 | 0 |
| Items `ambiguous` | 2,839 | 1,897 |
| Items `reviewed` | 92 | 1,011 |
| Norms (all acts) | 29,867 | 29,983 |
| Review records | 18 | 234 |

What was done:

1. BiH Zakon o radu u institucijama BiH čl. 102 st. 1: 21 item norms `#cl-102-1-ta` … `-tv` and `#cl-102-1.2` for
   item "š)" printed inside item s); each a `prohibition` with the fine 800–3.000 KM; `cl-102-1` kept.
2. The two `unread` lead-ins: FBiH Zakon o koncesijama čl. 4 st. 1 (`no_norm`: it only introduces the definitions);
   FBiH Odluka o … dozvole za rad banke čl. 6 st. 1 defines "osnivači" (the applicants), so it got a definition norm
   `#cl-6-1`.
3. The 71 `ambiguous` paragraphs: each read. FBiH Zakon o radu čl. 171 st. 1 (penal provisions) got 73 item norms
   (`#cl-171-1.3` … `.75`, the items printed "1." to "73."); FBiH Pravilnik o primjeni Zakona o porezu na dobit
   čl. 107 st. 3 (PB-800 instructions) got 18 item norms where the summary left content out; all others are carried by
   their norms and have `covered` records.
4. Lists of the acts ranked highest: every ambiguous item of canton-sarajevo/zakon-o-prostornom-uredjenju-kantona-sarajevo
   (333, 46 lists), fbih/pravilnik-o-transfernim-cijenama (222, 51 lists; 2 item norms added), the state procurement
   Uputstvo on the Portal (186, 23 lists) and state/pravilnik-o-primjeni-zakona-o-porezu-na-dodatu-vrijednost (180, 35
   lists) is now `covered` or linked.

Report quirks found (filed as MH-360; the next remediation batch is MH-359):

- A line break the source puts before a bracketed number ("trideset\n(30) dana") is read as a list of two items with
  no `tač.` form: Brčko Zakon o radu čl. 151 st. 3, Brčko ZUP čl. 203 st. 2 and čl. 228 st. 1, FBiH Zakon o Agenciji
  za bankarstvo čl. 26 st. 1 (recorded `covered`).
- Items printed with no space after the number ("18.trudnici") are not counted: FBiH Zakon o radu čl. 171 st. 1 has
  73 items, the report counts 62.
- A paragraph that has a norm and a review record counts as `linked`, so paragraph-level records do not show in the
  `reviewed` column.

## Remaining ambiguous items by act

| Act | Ambiguous items |
|---|---|
| rs/odluka-o-sistemu-upravljanja-u-banci | 180 |
| fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit | 119 |
| rs/zakon-o-bankama-republike-srpske | 115 |
| fbih/pravilnik-o-procedurama-prinudne-naplate-poreznih-obaveza | 90 |
| fbih/pravilnik-o-dodjeljivanju-identifikacionih-brojeva-registraciji-i-identifikaciji-i-evidencijama-poreznih-obveznika-na-teritoriji-federacije-bosne-i-hercegovine | 83 |
| state/uputstvo-za-pripremu-modela-tenderske-dokumentacije-i-ponuda | 80 |
| fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dohodak | 78 |
| state/pravilnik-o-kontroli-i-ogranicenoj-provjeri-indirektnih-poreza | 77 |
| fbih/zakon-o-bankama | 70 |
| state/pravilnik-o-primjeni-zakona-o-akcizama-u-bosni-i-hercegovini | 67 |
| rs/zakon-o-radu | 62 |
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
