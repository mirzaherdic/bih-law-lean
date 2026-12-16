# Coverage remediation 3 (MH-367)

Follow-up of MH-359 (`mh-359-remediation-2.md`). Numbers from `python3 scripts/corpus/coverage.py --json` on
2026-12-16, over the 105 acts without `norms_partial` (re-run the script for current numbers).

| | Before (MH-359) | After (MH-367) |
|---|---|---|
| Paragraphs `unread` | 0 | 0 |
| Paragraphs `ambiguous` | 0 | 0 |
| Items `ambiguous` | 876 (44 acts) | 353 (33 acts) |
| Items `reviewed` | 1,902 | 2,321 |
| Items `linked` | 9,751 | 9,855 |
| Norms (all acts) | 30,088 | 30,265 |
| Review records | 431 | 516 |

What was done: every ambiguous list of the eight acts the issue names, and of the three acts of its item 9, was read
item by item against the norms of its paragraph (the acts were read in parallel, one act's files per reader). Where the
paragraph norm carries every item, the list has a `covered` record whose note says where each item sits (85 records);
where the paragraph norm dropped an item or a substantive qualifier, item norms or a further paragraph norm were added
(177 norms). No existing norm was changed (the diff only adds lines). These eleven acts now have no `ambiguous` item.

| Act | Ambiguous items before | Records | Norms added |
|---|---|---|---|
| rs/pravilnik-o-koncesionim-naknadama-i-garancijama-u-oblasti-elektroenergetike-energenata-rudarstva-i-geologije | 61 | 2 | 55 (rate schedules, one norm per rate: `cl-7-2-t1` … `-t6` with `rate_percent`, `cl-7-3-t1` … `-t49` with `amount_km_per_unit` and the unit in `action`; the paragraph norms gave the range only, and `cl-7-3` listed the materials without their prices) |
| brcko/zakon-o-koncesijama-u-brcko-distriktu-bosne-i-hercegovine | 58 | 9 | 4 (`cl-20-2.2`, `cl-26-1.2`, `cl-28-5.2`, `cl-50-3.2`: contents of the notice, decision, request and annual report with the qualifiers the paragraph norms dropped) |
| fbih/pravilnik-o-postupku-povrata-preplacenih-javnih-prihoda-i-obracunu-zatezne-kamate-u-postupcima-povrata | 57 | 9 | 0 |
| state/pravilnik-o-provodjenju-postupka-prinudne-naplate-indirektnih-poreza | 56 | 14 | 3 (`cl-25-4.2`, `cl-62-1.2`, `cl-70-2.2`; `cl-70-2.2` adds the payment deadlines of item h) as `deadline_days` 5 and `deadline_days_immovable` 15) |
| state/zakon-o-sprecavanju-pranja-novca-i-finansiranja-teroristickih-aktivnosti | 54 | 11 | 2 (`cl-61-1.2`, `cl-61-3.2`: the record contents with the data items b), c), h) list) |
| state/pravilnik-o-registraciji-i-upisu-u-jedinstveni-registar-obveznika-indirektnih-poreza | 50 | 8 | 8 (`cl-9-1.2`; `cl-13-ta` … `-tg`, one norm per document as čl. 12 and 15 of the act already have) |
| fbih/odluka-o-sistemu-internog-upravljanja-u-banci | 47 | 9 | 0 |
| brcko/zakon-o-radu-brcko-distrikta-bosne-i-hercegovine | 37 | 4 | 103 (penal provisions: `cl-173-1-ta` … `-tz`; items aa) to zzzz) as `cl-173-1.2` … `.76`, the item named at the start of `action`; `cl-174-ta`, `-tb`) |
| rs/pravilnik-o-upisu-sindikalnih-organizacija-i-udruzenja-poslodavaca-u-registar | 36 | 6 | 1 (`cl-9-1.2`: the register sheet's 17 items with the details `cl-9-1` dropped) |
| fbih/pravilnik-o-misljenjima-porezne-uprave | 34 | 4 | 0 |
| rs/odluka-o-izracunavanju-kapitala-banaka | 33 | 9 | 1 (`cl-46-8.2`: sub-item 4.4's qualifier) |

Readings and text problems noticed (nothing in the corpus text changed, no finding changed):

- Brčko Zakon o radu čl. 173 st. 1 prints items aa) to zzzz) on the line of z), so the report counts them inside tač. z
  (the quirk MH-359 noted for the tender-documents Uputstvo čl. 20). A record or a norm on tač. z would have cleared the
  report while 75 offences rested on the catch-all `cl-173-1`; each got its own norm instead. Two-letter labels have no
  `tač.` form (MH-119 convention), so they are further norms on the paragraph. Text kept as printed: the list jumps from
  vvvv) to zzzz); dd) "četrdeset 40 sati"; oo) repeats part of nn); h) penalises not publishing an "unlawful general act"
  on the notice board, while the cited čl. 18 is about declaring an unlawful general act invalid. Čl. 174 tač. a ("zatečen na radu kod poslodavca koji
  odbije …") is read, as the existing norm reads it, with the worker as the one who refuses.
- Lists read as the content of a document, a set of factors or the elements of a system (one norm on the paragraph, a
  `covered` record), not as lists of separate duties: FBiH povrat čl. 10 st. 1 (what the branch office checks), state
  AML čl. 56 st. 3 (what the policies include), čl. 61 st. 1 and 3, čl. 66 st. 7 and 8, čl. 87 st. 1 and 3; FBiH Odluka o
  sistemu internog upravljanja čl. 47 st. 7 and čl. 50 st. 12; RS Odluka o izračunavanju kapitala čl. 117 st. 2; RS
  Pravilnik o upisu sindikalnih organizacija čl. 7 st. 2 (the kinds of change).
- FBiH Pravilnik o mišljenjima čl. 20 tač. m (the right to ask for a review within 15 working days): `cl-20` names it
  in `action` without `values`; the deadline itself is `cl-22-1` (`deadline_days` 15).
- State AML čl. 61 st. 3 tač. c reads "državljanstvo te ako je predviđeni primalac fizičko lice", where tač. b has
  "broj putne isprave" at that point: words seem missing; kept as printed.
- RS Odluka o izračunavanju kapitala čl. 11 st. 6 tač. 2 says "у складу са тим законом" after naming only "пореским
  прописима"; čl. 57 st. 2 tač. 13 "forImmunisation".
- Misprints kept as printed: Brčko Zakon o koncesijama čl. 50 st. 3 "do 31. marta tekuće" (no "godine"), čl. 26 st. 1
  tač. i and čl. 28 st. 7 tač. a end with ":"; state prinudna naplata čl. 25 st. 2 tač. c "odgođeno plaćanja traži";
  state AML čl. 61 st. 3 tač. k "podake"; state registration Pravilnik čl. 9 st. 4 tač. e "roku važenju", čl. 14 st. 2
  "uvjetaa"; FBiH Pravilnik o mišljenjima čl. 8 tač. d "koje su s dogodile", čl. 20 tač. m "prepispitivanje"; Latin
  letters inside Cyrillic words in the RS concession-fee Pravilnik (čl. 7 st. 3 tač. 1 "oпекарска", "KM"; čl. 10 tač. 2
  "извршењe") and the RS union-register Pravilnik (čl. 7 st. 2 tač. 4 "промјенa", čl. 3 st. 2 "послодавaца").
- New value keys: `amount_km_per_unit` (RS concession fees per tonne or m³) and `deadline_days_immovable` (state
  prinudna naplata čl. 70 st. 2 tač. h, the longer deadline for immovable property).

Filed MH-375 (Coverage remediation 4) with the ranking below.

## Remaining ambiguous items by act

| Act | Ambiguous items |
|---|---|
| state/pravilnik-o-akciznim-markicama-za-duhanske-preradjevine-alkoholna-pica-vocnu-prirodnu-rakiju-kahvu-i-vino | 28 |
| state/zakon-o-koncesijama-bosne-i-hercegovine | 25 |
| rs/pravilnik-o-sistemu-poreskog-knjigovodstva-u-republici-srpskoj | 24 |
| rs/pravilnik-o-transfernim-cijenama-i-metodama-za-njihovo-utvrdjivanje | 21 |
| fbih/odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-banke | 20 |
| fbih/odluka-o-uslovima-i-postupku-za-izdavanje-i-odbijanje-izdavanja-saglasnosti-za-izbor-odnosno-imenovanje-clanova-nadzornog-odbora-i-uprave-banke-i-ukidanje-izdatih-saglasnosti | 18 |
| fbih/pravilnik-o-poreznoj-rezidentnosti | 17 |
| state/pravilnik-o-pracenju-postupaka-javnih-nabavki | 13 |
| rs/pravilnik-o-sadrzaju-pismenog-obracuna-plate | 12 |
| rs/pravilnik-o-vodjenju-evidencija-o-prisustvu-radnika-na-radu | 12 |
| state/pravilnik-o-postupku-dodjele-ugovora-o-uslugama-iz-aneksa-ii-zakona-o-javnim-nabavkama | 12 |
| state/pravilnik-o-registru-ugovora-o-koncesijama | 12 |
| state/pravilnik-o-obuci-sluzbenika-za-javne-nabavke | 11 |
| state/pravilnik-o-provodjenju-zajednicke-nabavke-centralizovane-nabavke-i-uspostavljanju-centralnog-nabavnog-organa | 11 |
| state/pravilnik-o-uslovima-i-nacinu-koristenja-e-aukcije | 11 |
| fbih/zakon-o-koncesijama | 10 |
| fbih/uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-federaciji-bosne-i-hercegovine | 9 |
| rs/pravilnik-o-nacinu-utvrdjivanja-trzisne-vrijednosti-transakcija-izmedju-povezanih-lica | 9 |
| rs/zakon-o-koncesijama | 9 |
| rs/pravilnik-o-sadrzaju-i-nacinu-vodjenja-knjiga-i-evidencija-i-pravila-za-uskladjivanje-prihoda-i-rashoda-od-samostalne-djelatnosti | 8 |
| rs/pravilnik-o-registraciji-kolektivnih-ugovora | 7 |
| state/uputstvo-o-uslovima-i-nacinu-na-koji-sektorski-ugovorni-organ-dodjeljuje-ugovore-povezanom-preduzecu | 7 |
| fbih/odluka-o-izracunavanju-kapitala-banke | 6 |
| rs/odluka-o-poslovanju-banaka-sa-licima-u-posebnom-odnosu-sa-bankom | 6 |
| rs/odluka-o-upravljanju-kreditnim-rizikom-i-utvrdjivanju-ocekivanih-kreditnih-gubitaka | 6 |
| rs/pravilnik-o-registraciji-ugovora-o-radu-van-prostorija-poslodavca-i-ugovora-o-radu-kucnog-pomocnog-osoblja | 6 |
| rs/pravilnik-o-uslovima-nacinu-i-postupku-ostvarivanja-prava-na-oporezivanje-dohotka-iz-stranih-izvora | 6 |
| fbih/pravilnik-o-izdavanju-uvjerenja-o-cinjenicama-iz-sluzbenih-evidencija-porezne-uprave-federacije-bosne-i-hercegovine | 5 |
| rs/pravilnik-o-uslovima-i-nacinu-oporezivanja-porezom-po-odbitku | 4 |
| state/odluka-o-koristenju-jedinstvenog-rjecnika-javnih-nabavki | 4 |
| fbih/pravilnik-o-poreznim-prijavama | 2 |
| fbih/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti | 1 |
| rs/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti | 1 |
