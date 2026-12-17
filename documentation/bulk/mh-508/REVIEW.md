# MH-508 batch: review of the leads

Hand-written, unlike the generated files beside it. Each lead of `candidates.json` was reread against the
articles in `corpus/` before deciding. **No lead became a finding**: `findings/findings.json` is unchanged.

## Discovery (fresh Lean search of 9 schedules)

| Lead | Decision |
|---|---|
| ZJN čl. 108 st. 1 tač. f / tač. g | duplicate of BIH-0075 (certified): the genuine collision at 9.000.000,00 KM, found again |
| ZJN čl. 87 st. 2 / st. 3 | duplicate of BIH-0084 (rejected): settled, st. 3 is the narrower case |
| ZJN čl. 14 st. 1 / čl. 87 st. 3 | settled (`Settled`, generated module `Zjn14`); MH-383 reviewed it |
| ZJN čl. 61 st. 2 sentence 1 / sentence 2, sentence 1 / st. 3 sentence 1 | settled (generated module `Zjn61`); MH-387 and MH-394 reviewed them |
| ZoB FBiH čl. 90 st. 1 / st. 3 | settled by specialis (st. 3, the trading-book excess, is the narrower case; `Zbanke90`); MH-394 reviewed it |
| Pravilnik o kontroli i ograničenoj provjeri indirektnih poreza čl. 18 st. 2 and st. 3 (new) | no raw collision, no gap, every band reachable. The bands meet exactly: 'preko X' is above X and the next band's 'do X' includes X. Read as printed: '2.000.000, 00 KM' and '500.000, 00 KM' are 2.000.000,00 KM and 500.000,00 KM |

The fresh answers for the seven earlier schedules are the same as the stored MH-394 answers: no line of
`scripts/discovery/answers.json` changed; the two new schedules only added lines.

## Definitions (`definitions.py` over the 11 acts: 162 definitions, 10 questions)

| Act, provisions | Class | Decision |
|---|---|---|
| ZJN čl. 1 st. 2, čl. 2 st. 1 tač. b, čl. 5 | `no_meaning?` | MH-349's lead C3, read on the same text (`documentation/definitions/mh-349-pilot.md`): needs interpretation, not a defect on the reading the act suggests; unchanged |
| ZJN čl. 2 st. 1 tač. b / čl. 4 st. 1 (ugovorni organ) | `same_scope` | MH-349 (C3): unchanged |
| ZJN čl. 2 st. 1 tač. m / čl. 59 (alternativna ponuda) | `same_scope` | MH-349: compatible (čl. 59 st. 2 presupposes alternative tenders that fail the minimum); not a defect |
| Pravilnik o kontroli čl. 7 st. 1 (Kontrola) | `multiple_meanings?` | MH-370 (C3): the body's "kontrolu" is the ordinary word; harmless |
| Pravilnik o kontroli čl. 3 st. 2 / čl. 43 (kontrolirano lice) | `same_scope` | MH-370: čl. 43 is the provision st. 2 points to ("određeno ovim Pravilnikom"); same meaning |
| RS Zakon o radu čl. 7 st. 3 (pravilnik o radu) | `multiple_meanings?` | MH-370 (C4): the body names the kind of document; harmless |
| ZoB FBiH čl. 2 tač. u (povezana lica) | `same_scope` | One item, two sentences: a general clause ("fizička i pravna lica koja su međusobno povezana vlasništvom … sa 20% ili više … ili na drugi način povezana …") and the cases deemed connected ("Povezanim licima smatraju se: 1) … 2) …"). Read together, the cases add to the clause (case 1, 50 % or more, is in the clause anyway). Case 2 refers back to "lica koja se smatraju povezanim licima u skladu sa ovom tačkom", a chain built step by step; on its least (inductive) meaning it fixes one meaning, as MH-349 found for ZJN čl. 4 st. 1. Not a defect |
| ZoB FBiH čl. 53 st. 2 / čl. 65 st. 13 (ukidanje saglasnosti Agencije) | `same_scope` | Not definitions of one term. Each sentence states the effect of withdrawing a different consent: for a supervisory board member (čl. 53, heading "Ukidanje saglasnosti za obavljanje funkcije člana nadzornog odbora banke") and for the president of the management board (čl. 65). The tool reads "X znači Y" as a definition. Not a defect |
| RS Zakon o PIO čl. 23 (staž osiguranja) | `multiple_meanings?` | "Pod stažom osiguranja podrazumijeva se staž osiguranja sa efektivnim trajanjem i staž osiguranja sa uvećanim trajanjem": a genus defined by its two kinds, each a compound term of its own. The self-use is the genus word, not a circle; harmless |
| RS Zakon o obaveznom zdravstvenom osiguranju čl. 15 (osiguranik) | `no_meaning?` | The negated use is "koje nije osiguranik-poljoprivrednik u skladu sa propisom kojim se uređuje penzijsko i invalidsko osiguranje" (tač. 14). That is a status under the pension law, another act's term, not the term čl. 15 defines. No circle; not a defect |

## Triage leads

The first run's bound-order heuristic gave one dead-rule lead: USK Pedagoški standardi za osnovno obrazovanje
čl. 20 st. 4. It is a ladder of bands ("do 250 učenika … od 251-500 … i … preko 750"), not one condition, so
it is no dead rule. `triage.py` now skips bound pairs separated by a comma, a dash or another number (fixture
test `test_a_ladder_of_bands_is_no_dead_rule_lead`). The generated report has no dead-rule lead left.

Eligible groups without a schedule (60) are leads, not searches: 13 can be written as schedules today (KM amounts
and percentages), deferred to the retrospective sweep MH-509. 47 count days, months, years, ages, persons or dates,
which `run.py` cannot check against the text yet (MH-525). Category and composition leads are deferred to MH-509.
