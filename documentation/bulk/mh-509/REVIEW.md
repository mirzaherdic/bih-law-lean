# MH-509 retrospective sweep: review of the leads

Hand-written, unlike the generated files beside it. The batch `mh-509` covers every act of the snapshot that has
`norms.jsonl` (229 of 259 acts at 2946c12; `retro/snapshot.json`). Each lead of `candidates.json` was reread against
the articles in `corpus/` before deciding. **Two leads became candidates**, BIH-0419 and BIH-0420 (definition
defects, certify batch MH-534); no other finding was added or changed.

## Discovery (13 schedules)

The scope's thirteen schedules have the same input keys as at their last fresh search
(`scripts/discovery/answer-inputs.json`), so `run.py --resume` did not search them again and their answers stand. Nine
are MH-508's (ZJN čl. 14, 61, 87, 93, 108; ZoB FBiH čl. 90, 94; Pravilnik o kontroli i ograničenoj provjeri
indirektnih poreza čl. 18 st. 2, st. 3; six raw collisions: duplicates of BIH-0075 and BIH-0084, four settled;
`documentation/bulk/mh-508/REVIEW.md`). Four are MH-525's counted-unit schedules (FBiH Zakon o radu čl. 38, RS Zakon o
radu čl. 61, RS Zakon o PIO čl. 85, USK Pedagoški standardi za osnovno obrazovanje čl. 40; two raw collisions,
duplicates of BIH-0055 and BIH-0270; `documentation/screening/mh-525.json`). No schedule was written in this session.
Since MH-525, `run.py` takes counted units, so all 210 eligible groups without a schedule (KM, percentages, days,
months, years, persons, ages, dates) can be written as schedules; they go to MH-531.

## Definitions (`definitions.py` over 229 acts: 1725 definitions, 59 questions)

Ten questions are in the eleven MH-508 acts. Their text and the tool's output are unchanged (same fingerprints, same
questions), so the MH-508 decisions carry over (`documentation/bulk/mh-508/REVIEW.md`): none a defect. The 49 others
were read here. Many are the tool's known over-matches: an article heading read as a definition ('X heading: …'), an
"X obuhvata …" sentence that lists content after a definition, a sentence "X su i …" that extends a definition, or a
glossary item whose parsed body ran on into the next items (`čl. 2 1)` swallowing items 2) to 40)).

| # | Act, provisions | Class | Decision |
|---|---|---|---|
| 1 | Brčko Zakon o koncesijama čl. 2 tač. a / čl. 4 (davalac koncesije) | same_scope | čl. 4 ('Davalac koncesije je Vlada') says the same as tač. a; one meaning |
| 2 | Brčko Zakon o obrazovanju odraslih čl. 2 tač. o / čl. 32 | same_scope | čl. 32 lists the programmes adult education covers ('obuhvata'); content, not a second definition |
| 3 | Brčko ZUP čl. 17 st. 2 / čl. 156 st. 4 (službena evidencija) | same_scope | st. 4 drops čl. 17's "kojom se organizovano registruju podaci ili činjenice za određene namjene": every evidence a law or regulation establishes registers data for a purpose, so the extensions coincide; not a defect |
| 4 | Brčko Zakon o vlasništvu čl. 6 st. 1 / st. 2 (stvari) | same_scope | st. 2 ('Stvari su i prava …') extends st. 1; one meaning, their union |
| 5 | Brčko Zakon o zdravstvenoj zaštiti čl. 2 tač. k / čl. 132 (akreditacija) | same_scope | čl. 132 says accreditation is voluntary; a property, not a definition |
| 6 | the same, čl. 49 / čl. 49 st. 2 (javno zdravstvo) | same_scope | st. 2 lists what public health covers; content |
| 7 | KS Zakon o prostornom uređenju čl. 85 st. 3 (Sigurnost) | multiple_meanings? | the self-use is the compound 'sigurnost u slučaju požara', one of the listed properties; harmless |
| 8 | USK Zakon o obrazovanju odraslih čl. 2 tač. q / čl. 36 | same_scope | as #2 |
| 9 | USK Zakon o prostornom uređenju i građenju čl. 4 tač. qq / čl. 91 (investitor) | same_scope | **candidate BIH-0419**: 'u čije ime se gradi' against 'u čije ime i za čiji račun se gradi', and čl. 91 st. 2 names the developer who builds in its own name for an unknown buyer an investitor; on the literal reading no meaning satisfies both |
| 10 | the same, čl. 4 tač. tt / čl. 95 (nadzorni organ) | same_scope | Same shape as #9, weaker: čl. 95 st. 1 adds 'u ime investitora'. The other uses of the term are all the investor's supervisor (čl. 90 tač. e, a participant in construction; čl. 121, the investor's notice of the start of works; čl. 124 tač. d, the decision appointing it), so no provision turns on the difference. Not added; MH-534 weighs it with BIH-0419 |
| 11 | the same, čl. 55 / st. 2 (uređenje građevinskog zemljišta) | same_scope | st. 2 names its two phases; content |
| 12 | USK Zakon o srednjem obrazovanju čl. 2 st. 1 tač. a (DKU) | multiple_meanings? | the body repeats the term with its abbreviation ('Društveno korisno učenje (DKU) je …'); no circle |
| 13 | USK Zakon o visokom obrazovanju čl. 2 tač. dd / čl. 51 st. 10 (nastava na daljinu) | same_scope | st. 10 lists the tools distance teaching covers; content |
| 14 | FBiH Odluka o izračunavanju kapitala banke čl. 2 tač. dd (finansijska institucija) | same_scope | one item parsed as two: the 'obuhvata investicijsko društvo … a ne obuhvata holding za osiguranje' sentence is the item's own inclusion and exclusion (the CRR's 'including … but excluding'); one meaning |
| 15 | the same, čl. 2 tač. x (Centralna banka) | multiple_meanings? | the body names central banks by their proper names; no circle |
| 16 | the same, čl. 2 tač. yy / zz (finansijski instrument, derivati) | multiple_meanings? | a mutual reference grounded in Annex II and in 'ili drugi ugovor': the least meaning is one meaning; not a defect |
| 17 | FBiH Odluka o sistemu internog upravljanja čl. 2 st. 1 tač. r (naknade) | same_scope | the second sentence ('obuhvataju i nefinansijska plaćanja … drugo pravno lice') extends the first; one meaning |
| 18 | the same, čl. 50 st. 9 (finansijski instrumenti) | multiple_meanings? | the list's item b) is a compound ('finansijski instrumenti povezani sa običnim dionicama'); harmless |
| 19 | FBiH Zakon o PIO čl. 10 (osiguranik u obaveznom osiguranju) | multiple_meanings? | the self-uses are the category names of the points ('u daljnjem tekstu: osiguranik zaposlenik'); harmless. The batch matched BIH-0194 as related only by title (the RS law has the same title); BIH-0194 is the RS law's finding and its FBiH twin was dropped in MH-133 |
| 20 | FBiH Zakon o PIO čl. 23 (staž osiguranja) | multiple_meanings? | the genus defined by its two kinds, as the RS twin in MH-508; harmless |
| 21 | FBiH Zakon o stvarnim pravima čl. 5 st. 1 / st. 2 (stvari) | same_scope | as #4 |
| 22 | FBiH Zakon o unutrašnjim poslovima čl. 4 st. 2 (organizirani kriminal) | multiple_meanings? | a reference to the Krivični zakon BiH's definition; no circle |
| 23 | RS Odluka o izračunavanju kapitala banaka čl. 114 st. 1 / st. 2 (knjiga trgovanja) | same_scope | st. 2 adds the fair-value items and the Agency's power to include or exclude an instrument; extension |
| 24 | the same, čl. 16 (stavke dodatnog osnovnog kapitala) | multiple_meanings? | the self-use is 'instrumenti dodatnog osnovnog kapitala' of st. 2, a different term; harmless |
| 25 | the same, čl. 2 tač. 28 (finansijska institucija) | same_scope | as #14 |
| 26 | the same, čl. 2 tač. 1 / 9 (akumulirani ostali rezultat, ostale rezerve) | no_meaning? | a parsing run-on: tač. 1 is defined by MRS 1 ('ima isto značenje kao i u Međunarodnom računovodstvenom standardu 1'), not by 'ostale rezerve'; tač. 9 excludes amounts already in it. No circle |
| 27 | the same, čl. 2 tač. 22 (Centralna banka) | multiple_meanings? | as #15 |
| 28 | the same, čl. 2 (skup za netiranje) | no_meaning? | 'svaka transakcija koja nije predmet … sporazuma … tretira se kao zaseban skup za netiranje': a second case of the term, not its negation; one meaning |
| 29 | the same, čl. 6 (stavke redovnog osnovnog kapitala) | multiple_meanings? | the list names 'akumulirani ostali ukupni rezultat', 'ostale rezerve', terms of čl. 2; harmless |
| 30 | RS Odluka o sistemu upravljanja u banci čl. 2 st. 1 (sklonost ka preuzimanju rizika) | same_scope | 'obuhvata i toleranciju prema rizicima' extends the definition; one meaning |
| 31 | RS Odluka o upravljanju kreditnim rizikom čl. 2 / čl. 12 st. 8 (mjere restrukturiranja) | same_scope | čl. 12 st. 8 lists situations that are at least restructuring measures, each with the debtor's difficulties of čl. 2; sufficient cases inside the definition; not a defect |
| 32 | RS Odluka o upravljanju rizikom od pranja novca čl. 2 st. 2 (elektronski novac) | no_meaning? | the negated use excludes another object (a digital record of a currency no central bank issues); no circle |
| 33 | RS Pravilnik o registru cijena nepokretnosti čl. 2 tač. 16 / 17 (poslovni prostor) | same_scope | two different terms, 'poslovni prostor – lokal' and '– kancelarija'; the tool cut the term at the dash |
| 34 | the same, tač. 31 / 32 (ostalo poljoprivredno zemljište) | same_scope | as #33 ('– ribnjak', '– trstik i močvara') |
| 35 | the same, čl. 3 st. 4 (prikupljanje podataka) | multiple_meanings? | the ordinary words in the body; harmless |
| 36 | RS Uredba o medicinskom vještačenju čl. 30 st. 1 (medicinska dokumentacija) | multiple_meanings? | as #35 |
| 37 | RS Zakon o bankama čl. 2 (eleven terms) | no_meaning? | a parsing run-on: the body of tač. 1 ('banka') swallowed the next items, so every term seemed to depend on every other. Read item by item, 'mješoviti holding' negates 'finansijski holding ili banka', neither of which depends on it; no circle |
| 38 | RS Zakon o poljoprivrednom zemljištu čl. 3 st. 1 / st. 2 | same_scope | st. 2 ('smatraju se i zemljišta …') extends st. 1 |
| 39 | the same, čl. 30 st. 1 / st. 2 (promjena namjene) | same_scope | st. 2 ('smatra se i eksploatacija …') extends st. 1 |
| 40 | the same, čl. 4 st. 1 / st. 2 (obradivo zemljište) | same_scope | st. 2 extends st. 1 |
| 41 | RS Zakon o premjeru i katastru čl. 2 tač. s / čl. 158 st. 1 (IGPRS) | same_scope | čl. 158 says which data the infrastructure applies to ('odnosi se na'); scope, not a definition |
| 42 | the same, čl. 2 tač. f / čl. 23 (tehnička dokumentacija) | same_scope | čl. 23 names the two designs it consists of; content |
| 43 | RS Zakon o sportu čl. 21 (24 terms), čl. 118, 144 | multiple_meanings? | positive cross-references (sportista – sportska aktivnost – sportska organizacija), each grounded in a disjunction ('samostalno ili u sportskoj i drugoj organizaciji'); the least meaning is one meaning. The separate question on 'sportista' is #46 |
| 44 | the same, čl. 21 tač. 20 / čl. 144 st. 1 (školski sport) | same_scope | čl. 144 lists what school sport covers; content |
| 45 | the same, čl. 21 tač. 21 / čl. 144 st. 2 (univerzitetski sport) | same_scope | as #44 |
| 46 | the same, čl. 21 tač. 5 / čl. 24 (sportista) | same_scope | **candidate BIH-0420**: anyone who engages in sports activities, recreation included, against only one who prepares for and takes part in competitions; čl. 21 tač. 8 ('sportista takmičar je sportista koji učestvuje …') presupposes the first |
| 47 | RS Zakon o stvarnim pravima čl. 5 st. 1 / st. 2 (stvari) | same_scope | as #4 |
| 48 | RS Zakon o zdravstvenoj zaštiti čl. 2 / st. 2 (zdravstvena zaštita) | same_scope | st. 2 lists what health care covers; content |
| 49 | Zakon o azilu čl. 2 tač. t (vanbračna zajednica) | no_meaning? | Read below; not added |

**#49, Zakon o azilu čl. 2 tač. t.** "vanbračna zajednica je zajednica života jednog muškarca i jedne žene koji nisu u
braku ili vanbračnoj zajednici s trećim licem, a koja traje najmanje tri godine …". If the inner 'vanbračnoj zajednici'
is the defined term, the definition refers to itself under a negation. It never has no meaning: the man-woman pairs
form no odd cycle. But for a man who has lived three years each with two unmarried women it has two (either union is
the vanbračna zajednica and the other is not), so it would be indeterminate. If the inner words are read in their
ordinary sense, as a living union with a third person (the natural reading of a clause that excludes such unions),
the definition fixes one meaning: neither union qualifies. That reading is open and plausible, and the case is
marginal, so this is not recorded as a candidate. A later session that wants it as a `definition_defect`
(`indeterminate`) can take it from here.

## Amendment regression (`amendment.py` over the acts the ledger listed pending)

`steps/amendment.jsonl` (`scripts/bulk/amend_sweep.py`, resumable, the corpus loaded once). Each act consolidated by
`scripts/corpus/amend.py` was linted before and after its recorded edits. Where an edit does not record the text it
replaced (`replace_article`, `insert_article` and others without the old text), the text before cannot be rebuilt.
The act is then `unsupported` for this technique, not "no defect". Defects only after the amendment are mechanical
errors, never findings (`docs/method.md`, "Mechanical errors"). Their counts are in the record and in `retro/RETRO.md`;
any of them that is not yet in `findings/lint.json` is a lint matter for maintenance (MH-238), not for this sweep.

## Existing findings

`retro/findings-screen.jsonl` lists, for each of the 410 findings found before this sweep, the enhanced checks whose
tool or lead touches its provisions. The definition questions touching findings (the ZJN 'ugovorni organ' questions,
'stvari' in the property laws, the RS banking glossary, the RS Zakon o radu 'pravilnik o radu') were all read above
and none is a defect, so the findings they touch keep their reading (confirmations, `retro/RETRO.md`). The threshold
and temporal rechecks were not done here: MH-531 takes the threshold ones, MH-532 and MH-533 the temporal ones, by
domain.

## Certify outcome (MH-534)

Both candidates were formalized (`BihLaw/Findings/Bih0419.lean`, `Bih0420.lean`) and **rejected**: the failure holds
only on the candidate's reading, and the act itself reads the second definition as the ordinary case. For BIH-0419,
čl. 91 st. 2 and čl. 170 st. 1 name the developer who builds for an unknown buyer an investor; for BIH-0420, čl. 21
tač. 8, čl. 25 st. 2 and čl. 130 speak of athletes who do not compete. The twin lead #10 ('Nadzorni organ') was
weighed there and is not a defect: the act's supervision of construction is always done for the investor.

## MH-538: schedules, counted-unit groups that touch findings, category and composition leads

**Raw collisions of the four new schedules.** `pdv-pravilnik-94`, `zbanke-rs-111` and `usk-zoo-167` have none (the
PDV schedule's noexc variant shows the one st. 6's exception removes, an annual request of 100 KM). `rs-zor-192` has
one, a resignation for the employer's breach with 1 to 14 days' notice: čl. 192 st. 2 ('ne može biti kraći od 15
kalendarskih dana') against čl. 178 st. 3 ('može dostaviti najmanje jedan dan'). It is BIH-0061 (rejected, lex
specialis). The grid calls it 'genuine' because the notice, the conduct both rules judge, is part of each rule's
condition, so neither condition contains the other. Read as norms, čl. 178 st. 3 governs a strictly narrower situation
(resignations for the employer's breach) than čl. 192 st. 2 (every resignation) and lowers its floor: the rejection
stands. No new candidate.

**Counted-unit groups that touch findings (31).** Each was read in full; `documentation/screening/mh-538.json`
(`threshold_grid`) records one reason per group, and `retro/dispositions.json` → `findings_reviewed` the reread of each
finding (none changed). The shapes: a single rule; two rules answering different questions; eligibility floors of
different persons, or the same floor stated twice; periods counted from events or dates counted back from the end of
a mandate; computed dates or periods; class-size bounds on a count as the conduct (RS ZOVO čl. 48/99, RS ZSO čl. 55/93,
not supported by `run.py`); law against bylaw (another act). One lead is left to MH-548: the USK Zakon o predškolskom
odgoju čl. 5 st. 5–6 define the full-day programme as 6 to 9 hours and the half-day as 4 to 6 hours, so 6 hours meets
both; the law attaches no rule to either, but the bylaw's staffing table (Pedagoški standardi čl. X) does.

**Category and composition leads (1 217).** `scripts/bulk/category_screen.py` gave each lead a class
(`steps/category-screen.jsonl`): 38 category and 96 composition leads are `pair` (another deontic provision of the
article names the same category value with another modality or count, or fixes another count for the same body) and
were read with their partners. Category pairs: Brčko ZOOSŠ čl. 56 (st. 3 an express exception to st. 2), USK PSiN OO
čl. 9 and čl. 71 (tables of hours and equipment), USK ZSO čl. 78–81 (enrolment ages: the same 18 and 22 years in čl. 79
and čl. 80, two permissions; čl. 79 st. 3 an express exception), FBiH Odluka o izračunavanju kapitala čl. 63 (securities
against financial leases: different items), čl. 129, 131, 148 (calculation procedures), RS ZOVO čl. 29, 35 (conditions
to open and to continue, express exceptions), čl. 48 st. 5–7 (ceilings for different combined classes), ZJN čl. 40
(time limits for different procedures and value classes). Composition pairs: every set of counts is jointly
satisfiable (Brčko Zakon o koncesijama čl. 10: five persons, at most three named by origin; USK ZOO čl. 155: 21 = two
parents from each of nine grades + three teachers; USK ZVO čl. 20: 7 = 4 + 1 + 1 + 1, čl. 77: 7–11 with 9 and 7; USK ZUP
čl. 37: quorum five of seven, decisions by four or five; FBiH ZoB čl. 48 and the Odluke čl. 6, 7, 9: at least five, one
with the language; FBiH ZUP čl. 48: seven, at least two women), or the pair is definitions (RS Zakon o bankama čl. 2
holdings, FBiH residence criteria). No candidate. The other leads are recorded `unsupported` by class (single,
delegated, open, sanction) with the class's reason; the screen over-matches and misses, so a later lead reopens a
provision.
