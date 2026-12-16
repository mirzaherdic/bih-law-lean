# Coverage remediation 4 (MH-375)

Follow-up of MH-367 (`mh-367-remediation-3.md`). Numbers from `python3 scripts/corpus/coverage.py --json` on
2026-12-16, over the 105 acts without `norms_partial` (re-run the script for current numbers).

| | Before (MH-367) | After (MH-375) |
|---|---|---|
| Paragraphs `unread` | 0 | 0 |
| Paragraphs `ambiguous` | 0 | 0 |
| Items `ambiguous` | 353 (33 acts) | 0 |
| Items `reviewed` | 2,321 | 2,654 |
| Items `linked` | 9,855 | 9,875 |
| Norms (all acts) | 30,265 | 30,283 |
| Review records | 516 | 576 |

What was done: every ambiguous list of all 33 acts in the MH-367 ranking was read item by item against the norms of
its paragraph (the acts were read in parallel, one act's files per reader). Where the paragraph norm carries every item,
the list has a `covered` record whose note says where each item sits; where the paragraph norm dropped an item or a
substantive qualifier, item norms or a further paragraph norm were added, and the paragraph got a `covered` record
naming both. 60 records, 18 norms. No existing norm was changed (the diff only adds lines). No act of the 105 now has an
`ambiguous` or `unread` paragraph or list item.

| Act | Ambiguous items before | Records | Norms added |
|---|---|---|---|
| state/pravilnik-o-akciznim-markicama-za-duhanske-preradjevine-alkoholna-pica-vocnu-prirodnu-rakiju-kahvu-i-vino | 28 | 6 | 1 (`cl-9-2.2`: "sa ili bez kofeina" of the coffee letters A and B) |
| state/zakon-o-koncesijama-bosne-i-hercegovine | 25 | 2 | 0 |
| rs/pravilnik-o-sistemu-poreskog-knjigovodstva-u-republici-srpskoj | 24 | 2 | 1 (`cl-13-4.2`: which of the 19 report items are per reporting period and per type of revenue, which split short- and long-term claims; items 3 and 4 kept apart) |
| rs/pravilnik-o-transfernim-cijenama-i-metodama-za-njihovo-utvrdjivanje | 21 | 4 | 2 (`cl-8-2.2`: "nature of the controlled transaction", "and/or other methods"; `cl-12-2.2`: the details of the documentation items 1, 2, 5, 6, 8) |
| fbih/odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-banke | 20 | 1 | 1 (`cl-8-1.2`: statute items b, c, e, t qualifiers) |
| fbih/odluka-o-uslovima-i-postupku-za-izdavanje-i-odbijanje-izdavanja-saglasnosti-za-izbor-odnosno-imenovanje-clanova-nadzornog-odbora-i-uprave-banke-i-ukidanje-izdatih-saglasnosti | 18 | 3 | 2 (`cl-6-6.2`, `cl-7-9.2`: the reference fields with item d)'s bracketed risk-management list and the shortened c, e, f) |
| fbih/pravilnik-o-poreznoj-rezidentnosti | 17 | 4 | 0 |
| state/pravilnik-o-pracenju-postupaka-javnih-nabavki | 13 | 2 | 4 (`cl-14-2-ta` … `-td`: the sources of monitoring, one norm each; the paragraph norm dropped "najčešća pitanja i zapažanja" and who fills in the forms and reports) |
| rs/pravilnik-o-sadrzaju-pismenog-obracuna-plate | 12 | 2 | 1 (`cl-3.2`: the sub-items of tač. 1, 3 and 5) |
| rs/pravilnik-o-vodjenju-evidencija-o-prisustvu-radnika-na-radu | 12 | 2 | 2 (`cl-3-1.2`, `cl-7.2`: qualifiers of tač. 6 podtač. 2, 3, 7, 8) |
| state/pravilnik-o-postupku-dodjele-ugovora-o-uslugama-iz-aneksa-ii-zakona-o-javnim-nabavkama | 12 | 1 | 0 |
| state/pravilnik-o-registru-ugovora-o-koncesijama | 12 | 2 | 0 |
| state/pravilnik-o-obuci-sluzbenika-za-javne-nabavke | 11 | 1 | 1 (`cl-5-2.2`: training subjects a, c, g, h in full; the list is illustrative, "kao što su") |
| state/pravilnik-o-provodjenju-zajednicke-nabavke-centralizovane-nabavke-i-uspostavljanju-centralnog-nabavnog-organa | 11 | 2 | 0 |
| state/pravilnik-o-uslovima-i-nacinu-koristenja-e-aukcije | 11 | 2 | 1 (`cl-6-6.2`: the lot number only for lots, the formula only for the most economically advantageous tender) |
| fbih/zakon-o-koncesijama | 10 | 1 | 0 |
| fbih/uredba-o-postupku-prijema-u-radni-odnos-u-javnom-sektoru-u-federaciji-bosne-i-hercegovine | 9 | 1 | 0 |
| rs/pravilnik-o-nacinu-utvrdjivanja-trzisne-vrijednosti-transakcija-izmedju-povezanih-lica | 9 | 2 | 1 (`cl-8-1.3`: "nature of the controlled transaction" in criterion 2) |
| rs/zakon-o-koncesijama | 9 | 2 | 0 |
| rs/pravilnik-o-sadrzaju-i-nacinu-vodjenja-knjiga-i-evidencija-i-pravila-za-uskladjivanje-prihoda-i-rashoda-od-samostalne-djelatnosti | 8 | 2 | 0 |
| rs/pravilnik-o-registraciji-kolektivnih-ugovora | 7 | 1 | 0 |
| state/uputstvo-o-uslovima-i-nacinu-na-koji-sektorski-ugovorni-organ-dodjeljuje-ugovore-povezanom-preduzecu | 7 | 2 | 0 |
| fbih/odluka-o-izracunavanju-kapitala-banke | 6 | 2 | 1 (`cl-46-8.2`: sub-item d) 4)'s qualifier, as MH-367 did in the RS decision) |
| rs/odluka-o-poslovanju-banaka-sa-licima-u-posebnom-odnosu-sa-bankom | 6 | 1 | 0 |
| rs/odluka-o-upravljanju-kreditnim-rizikom-i-utvrdjivanju-ocekivanih-kreditnih-gubitaka | 6 | 1 | 0 |
| rs/pravilnik-o-registraciji-ugovora-o-radu-van-prostorija-poslodavca-i-ugovora-o-radu-kucnog-pomocnog-osoblja | 6 | 1 | 0 |
| rs/pravilnik-o-uslovima-nacinu-i-postupku-ostvarivanja-prava-na-oporezivanje-dohotka-iz-stranih-izvora | 6 | 2 | 0 |
| fbih/pravilnik-o-izdavanju-uvjerenja-o-cinjenicama-iz-sluzbenih-evidencija-porezne-uprave-federacije-bosne-i-hercegovine | 5 | 1 | 0 |
| rs/pravilnik-o-uslovima-i-nacinu-oporezivanja-porezom-po-odbitku | 4 | 1 | 0 |
| state/odluka-o-koristenju-jedinstvenog-rjecnika-javnih-nabavki | 4 | 1 | 0 |
| fbih/pravilnik-o-poreznim-prijavama | 2 | 1 | 0 |
| fbih/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti | 1 | 1 | 0 |
| rs/odluka-o-upravljanju-rizikom-od-pranja-novca-i-finansiranja-teroristickih-aktivnosti | 1 | 1 | 0 |

Readings (nothing in the corpus text changed, no finding changed):

- Lists read as the content of a document, a set of factors or the elements of one system (one norm on the paragraph,
  a `covered` record), not as separate duties: the excise stamps' data (čl. 3, 6, 9) and security features (čl. 5, 8,
  11 st. 1); RS transfer-pricing comparability factors and method criteria (čl. 5 st. 3, 8 st. 2) and documentation
  (čl. 12 st. 2), likewise the RS market-value Pravilnik čl. 5 st. 2 and 8 st. 1; state concessions tender invitation
  (čl. 22 st. 1) and contract (čl. 26 st. 1); the fields of knowledge and experience factors of the FBiH consent decision
  (čl. 6 st. 6 and 10, čl. 7 st. 9); FBiH residence ties (čl. 24 st. 2 and 5; "i sl." read as marking examples of an open
  list the norm's "may be considered" carries); state monitoring Pravilnik čl. 6 and 8 st. 4; wage calculation and
  attendance records (RS); FBiH branch-office check of obligations (uvjerenja čl. 10 st. 3, read as MH-367 read FBiH
  povrat čl. 10 st. 1); the JRJN code structure (čl. 2 st. 2); both AML decisions čl. 31 st. 2. State monitoring Pravilnik
  čl. 14 st. 2 (sources of monitoring) was read as separate deliverables, one norm per item.
- Lists that are conditions of one norm, each item one entry of `conditions`: RS samostalna djelatnost čl. 4 st. 1 and
  čl. 5 st. 2, RS foreign-income Pravilnik čl. 3, RS transfer-pricing čl. 9 st. 3, FBiH capital decision čl. 140 st. 2.
- Records over a small wording difference, said in the note: state concessions čl. 26 st. 1 tač. c (the norm drops "za
  provođenje aktivnosti u skladu s ugovorom o koncesiji", read as descriptive); RS wage calculation čl. 2 tač. 2 podtač. 4
  ("plata, odnosno naknada plate": the norm's "for the wage", the lead-in covering compensation); FBiH Uredba čl. 6 st. 1
  tač. h ("prijava i dokazi": evidence is submitted with the application under tač. g); state joint procurement čl. 5
  st. 4 tač. a ("listu svih ugovornih organa" read as the authorities the body serves).
- FBiH capital decision čl. 140 st. 2 tač. a names only "eksternog indeksa"; `cl-140-2` also says "or fixed basket", from
  the lead-in; left unchanged and said in the record. FBiH consent decision čl. 7 st. 9 speaks of the candidate "za
  predsjednika uprave banke iz stava (3)" while st. 3 is about management board members in general; `cl-7-9.2` keeps the
  printed wording. RS foreign-income Pravilnik čl. 4 st. 3 tač. 3 lists proof of settled tax among the investor's evidence
  while st. 7 has the Tax Administration obtain it ex officio. State JRJN čl. 2 st. 1 "najviše devet brojeva" against st. 2
  "8 brojeva" is explained by st. 3 (the ninth is a check digit).
- Misprints kept as printed: excise stamps čl. 5, 8, 11 st. 1 tač. b "merilna vlakna"; čl. 6 st. 2 tač. f ends with ",";
  čl. 9 st. 2 tač. d „D with no closing mark and "kave"; RS transfer-pricing čl. 9 st. 3 tač. 1 "једна од метода … који је";
  state concessions čl. 26 st. 1 tač. i ends with "."; FBiH dozvola čl. 8 st. 1 Cyrillic "ј" inside Latin words
  ("slјedeće", "obavlјati"); FBiH consent decision čl. 6 st. 6 tač. f runs the training item on ("obuka propisanim");
  state training Pravilnik čl. 5 st. 2 tač. g ends with ","; RS collective agreements Pravilnik čl. 8 st. 2 tač. 4
  "датуме:"; state monitoring čl. 14 st. 2 tač. d "relevatne"; Aneks II Pravilnik čl. 5 st. 6 tač. d "procjenjenoj";
  concession register Pravilnik čl. 6 (capital "Naziv", "," endings, no ":" in d) and čl. 8 st. 1 (no closing full
  stop); state Uputstvo (povezano preduzeće) čl. 8 st. 1 tač. d names one party of the relationship only; FBiH porezne
  prijave čl. 8 st. 2 tač. b "lica koja je ispunilo".
- No new value keys.

No remediation batch filed: no ambiguous item is left in the acts without `norms_partial`.
