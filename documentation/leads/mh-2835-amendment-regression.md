# MH-2835: what the amendments broke in four FBiH criminal laws

Acts: the Krivični zakon (36/03 to 58/25, "KZ"), the Zakon o krivičnom postupku (35/03 to 74/20, "ZKP"), the law on children and juveniles in criminal proceedings (7/14, 74/20, "7/14") and the
Zakon o izvršenju krivičnih sankcija (44/98 to 39/24, "ZIKS"). Record: `documentation/screening/mh-2835.json`. **No candidate**: everything new is a wrong number, which is no finding
(`docs/method/mechanical-errors.md`), or settled.

## How the lint was run

`amendment.py <act>` stops on all four: some edits do not record the text they replaced. `scripts/lint/constitution_base.py fbih-kz|fbih-zkp|fbih-zdm|fbih-ziks OUT` takes the first text from the ingest
recipe; the edits applied to it give `corpus/` word for word. Each act was then linted forward as a whole and once per amending act, since a shifted paragraph is followed word for word and a later
rewording hides it. FBiH acts with none of the words kriv-, kazn-, izvršenj- were left out as citing acts (108 of 374).

| Act | Edits | Amending acts | Defects before / after | New | Resolved |
|---|---|---|---|---|---|
| KZ | 335 | 10 | 0 / 0 | 3 `shifted_ref`, all by 42/10 | 0 |
| ZKP | 323 | 12 | 4 / 1 | 1 `broken_internal_ref` (LINT-00187) and 2 `shifted_ref`, all by 9/09 | 4 (čl. 203, 379) |
| 7/14 | 1 | 1 | 0 / 0 | 0 | 0 |
| ZIKS | 62 | 4 | 0 / 0 | 0 | 0 |

One more shift showed only in the step 9/09 (ZKP čl. 149 → čl. 240 st. 3); a later edit put it right.

## New defects, read

| Place | What happened | Judgement |
|---|---|---|
| KZ čl. 54 st. 3, 4, 5 → st. 2 | 42/10 čl. 25 put in a point c); the old c), d) became d), e). St. 3 still says 'b) do d)', st. 4 (fines) 'd)', st. 5 (prison and juvenile prison) 'b) i c)' | wrong letters. The points' own conditions give the outcome: e) for fines, b) and d) for prison. No two norms collide. The caps of st. 2 are BIH-2166, BIH-2167 |
| ZKP čl. 389 st. 2 → čl. 298 tač. d) do f) | 9/09 čl. 108 deleted point b) | in the lint store (LINT-00187); judged in MH-1301 |

## Wrong numbers the tool does not see

Read by hand: 52 references of the KZ that print a heading beside the number, 163 references of the ZKP and all of ZIKS into amended articles, and the unresolved chains. All are mechanical.

| Place | Cites | Means |
|---|---|---|
| KZ čl. 44 st. 6 | čl. 47 (Zamjena novčane kazne) | čl. 48 |
| KZ čl. 56 st. 1, 2 | čl. 53 (Stjecaj krivičnih djela) | čl. 54 |
| KZ čl. 75 st. 5 | čl. 65 (Opoziv uvjetne osude …) | čl. 66 |
| KZ čl. 77 st. 4 | čl. 66 st. 5 | čl. 66 has no st. 5 |
| KZ čl. 170 | 'stav (1) ovog zakona' | of this article |
| KZ čl. 382b st. 10 | čl. 113, 114 | čl. 117, 118 (consequences of a conviction) |
| 7/14 čl. 51 st. 3 | KZ čl. 49 st. 1, 2 | 58/25 put in a new st. 2; the rule is now st. 3. The tool does not resolve 'Krivični zakon' here |
| ZIKS čl. 172 st. 3 | KZ čl. 64 | a number of the 1998 code |
| ZIKS čl. 229 | čl. 114 | čl. 116 since 42/11 (MH-1317) |
| ZKP čl. 391 st. 1 | čl. 283 st. 2 (ruling that ends the procedure) | wrong since 35/03 |

## Deleted offences and rules still named

- ZKP čl. 98 and 131 list offences 58/25 deleted or moved: dropped in MH-1298 (acts committed earlier are still tried).
- ZKP čl. 361 st. 2, 374, 375 cite the KZ's deleted juvenile chapter: a stale chapter, MH-1301.
- KZ čl. 60, 61 st. 4 and the heading of čl. 127 keep 'krivična odgovornost': an old word, no second rule.
- No reference of the KZ with a heading names a repealed article.

## Pairs judged

| Pair | Reason dropped |
|---|---|
| KZ čl. 382b st. 10 / čl. 117 st. 2 (31/23 against the general rule on consequences) | the conditions cross and čl. 382b is later: settled |
| KZ čl. 382b st. 7 (the ban must be imposed) / čl. 76 ('može') | special rule |
| KZ čl. 74 after 42/10 deleted the rule on refusing treatment beside community work, kept in čl. 75 st. 3, 76 st. 3, 77 st. 4 | no provision takes up that case for čl. 74, so no `gap`; community work not done falls under čl. 44 st. 5 |
| ZKP čl. 450 st. 3 (one judge) / čl. 346 st. 1 (panel of three since 9/09) | special rule for courts short of judges (MH-1298) |
| ZIKS against KZ čl. 43c, 45, 110, 112, 113 as amended in 2010–2025 | judged in MH-1317 on the same text |

## Definitions of the KZ

`definitions.py` on the present text: 13 definitions, no term defined twice, four circles (pravna osoba, izbjeglica, krivično djelo, iskorištavanje), each a term used beside other words of its own definition.
Read as well: all 43 paragraphs of čl. 2, with those 58/25 added (dijete, žrtva, članovi porodice, bliske osobe, životni partner, nasilje, rodno zasnovano nasilje, ženska osoba), čl. 7, 21, 42, 72, 201 st. 4,
203 st. 7, 203a, 210a, 210h, 210i, 210j. No defect.
