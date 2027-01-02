# MH-2836: what the amendments broke in seven state, RS and Brčko criminal laws

Acts: the criminal codes of the state (3/03 to 47/23, "state KZ"), the RS (64/17 to 78/26, "RS KZ") and Brčko (19/20 to 14/24, "Brčko KZ"); the criminal procedure laws of the RS (53/12 to 15/21, "RS ZKP")
and Brčko ("Brčko ZKP"); the RS law on children and juveniles in criminal proceedings (13/10, 61/13, 68/20, "RS ZDM"); the RS execution law (63/18, 55/23, 29/26, "RS ZIKS"). Record:
`documentation/screening/mh-2836.json`. **No candidate**: everything new is a wrong number, which is no finding (`docs/method/mechanical-errors.md`), or settled. The state procedure and execution laws
were not part of the issue (`unsupported` in the ledger).

## How the lint was run

`amendment.py <act>` stops on all seven: some edits do not record the text they replaced. `scripts/lint/constitution_base.py <key> OUT` takes the first text from the ingest recipe; the edits applied to it
give `corpus/` word for word. Each act was then linted forward as a whole and once per amending act. One pass over all acts of each legal order found no citing act whose reference to these seven the tool
resolves; for five acts a run with every act of the order gave the same result as the run without the acts that have no word on crime or penalty. That comparison was not made for RS KZ and RS ZIKS.

| Act | Key | Edits | Amending acts | Defects before / after | New |
|---|---|---|---|---|---|
| state KZ | `state-kz` | 382 | 13 | 0 / 0 | 3 `shifted_ref`, 8/10 |
| RS KZ | `rs-kz` | 173 | 12 | 0 / 0 | 3 `shifted_ref`, 15/21 |
| Brčko KZ | `brcko-kz` | 83 | 2 | 0 / 0 | 0 |
| RS ZKP | `rs-zkp` | 135 | 3 | 0 / 0 | 0 |
| Brčko ZKP | `brcko-zkp` | 32 | 3 | 0 / 0 | 1 `shifted_ref`, 3/19 |
| RS ZDM | `rs-zdm` | 144 | 2 | 1 / 1 (LINT-00336, a repeated word, older) | 0 |
| RS ZIKS | `rs-ziks` | 91 | 2 | 0 / 0 | 2 `shifted_ref`, 55/23 |

The steps show three more in the state KZ that a later rewording hides: čl. 193a (55/06) and čl. 1 st. 12 (40/15), still wrong, and čl. 209 (8/10), since put right: its st. 5 now says 'st. (1) do (4)'.

## New defects, read: all wrong numbers

| Place | Cites | Means |
|---|---|---|
| state KZ čl. 53 st. 3, 4, 5 | st. 2 tač. 'b) do d)', 'd)', 'b) i c)' | 8/10 put in a new c): the old c), d) are d), e). The points' own conditions give the outcome, as in FBiH (MH-2835) |
| state KZ čl. 193a st. 6 | st. 2 | st. 4 since 55/06 |
| state KZ čl. 1 st. 12 | 'vojno lice iz stava (9)' | st. 11 since 40/15 (st. 9 is now the lay judge) |
| RS KZ čl. 46 st. 4, 6 | st. 5 | st. 3 since 15/21 |
| RS KZ čl. 414 tač. 1 | čl. 70 st. 7 | čl. 70 st. 8 since 15/21 |
| Brčko ZKP čl. 135 st. 4 | čl. 225 st. 3 | the text is st. 5 since 3/19 |
| RS ZIKS čl. 190 st. 6, 7 and 12 | st. 3; st. 9 | st. 5; st. 11 since 55/23 |

## Wrong numbers the tool does not see

Read by hand: the references that print a heading beside the number (state KZ 119, Brčko KZ 51, RS KZ 4), the offence list of RS ZKP čl. 149 compared with the headings of the RS KZ (all numbers right), the
references of the RS ZDM to the RS KZ, every reference into a paragraph or article an amendment changed, and the unresolved chains.

| Place | Cites | Means |
|---|---|---|
| state KZ čl. 109 | čl. 45 (Opoziv uvjetne osude) | čl. 45 is on conditional release |
| Brčko KZ čl. 44 | čl. 47 (Zamjena novčane kazne) | another article; older than 19/20 |
| Brčko KZ čl. 368 | čl. 369 (Krivotvorenje isprave) | the same |
| Brčko KZ čl. 394 | čl. 391 (Prestanak važenja bivšeg zakona) | the same |
| Brčko KZ čl. 2 st. 12 | 'vojno lice iz stava 9' | st. 11 |
| RS KZ čl. 321a st. 10 | čl. 113, 114 'ovog zakona' | articles on the consequences of a conviction (text of the High Representative, 12/23); in `corpus/notes/rs--criminal-law.md` |
| RS ZDM čl. 26 st. 3 | 'stava 1. … ovog zakona' | of this article |
| RS ZDM čl. 53 | KZ čl. 48 | čl. 48 of the RS KZ is the revocation of conditional release |
| Brčko ZKP čl. 84 st. 4, čl. 117 | KZ čl. 204, 208 | deleted by 14/24, rewritten as čl. 207d, 207i (see below) |

## Deleted offences and rules still named

- Brčko ZKP čl. 84 and 117 still name offences 14/24 moved. Read by number, special investigative measures would no longer reach child pornography (KZ čl. 207i). `mh-2830` §4 left this here: a list
  that names an offence by an old number is a wrong reference, dropped as in MH-1298; the lists still serve acts committed before.
- RS ZDM čl. 51 st. 1 still says 'kazna dugotrajnog zatvora'; 15/21 čl. 6 replaced that penalty by life imprisonment in the RS KZ only. The ten-year limit for a single offence therefore names a penalty the RS
  KZ no longer has. Its second case (two offences above ten years) is alive, and acts committed before 15/21 and the state KZ, which keeps the penalty, still give the first one cases: no `dead_rule`. No
  provision sets another limit, so no conflict.
- RS ZKP čl. 333 st. 1 tač. a) names both penalties. Headings that keep 'krivična odgovornost' (state KZ čl. 128) or 'Krivični zakon' (RS ZKP) carry no second rule.
- Repealed or deleted and no longer cited: state KZ čl. 188, 225; RS KZ čl. 280a, 278a, 367, the former čl. 46 st. 3, 4; Brčko KZ čl. 160, 204, 206, 208–210; RS ZKP čl. 377–381, 200 st. 4. After the last
  deletion čl. 200 st. 5 and the other articles on detention name the remaining periods rightly.

## Pairs judged

| Pair | Reason dropped |
|---|---|
| RS ZDM čl. 60 (rights limited after the sentence only by measures a) to đ)) / čl. 61 tač. e), ž), 66v, 66g (68/20 added treatment and removal from the home) | čl. 62 st. 4 ends the measures with the sentence unless the law says otherwise, and čl. 66v, 66g are the special rules |
| RS ZDM čl. 62 st. 4 (a measure lasts at most as long as the sentence) / čl. 66g with RS KZ čl. 81 st. 2 (at least six months, prison not counted) | čl. 62 st. 4 yields to another rule of the same law, and čl. 66g is one |
| RS KZ čl. 46b st. 3 / čl. 70 st. 3 (which offences exclude community work) | judged in MH-2341 |
| state KZ čl. 193a st. 2 / st. 4 | BIH-3575, rejected |
| state KZ čl. 209 (40/15 changed st. 2 from value to self-laundering; negligence covers st. 1 and 2) | the value form is its own paragraph; no second penalty for the same act |
| RS ZIKS čl. 142, 190 | BIH-3936, BIH-3937; MH-2623 |
| RS KZ čl. 225 | BIH-3482 |
| RS ZKP čl. 328 / čl. 311 st. 1 tač. đ), e), i), j) | the letters still fit the grounds a court can correct by changing the judgment |
