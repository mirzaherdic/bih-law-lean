# Notes on single acts: Federation of BiH: legal profession, civil procedure, notaries

Part of `corpus/notes/fbih.md`. Norm conventions: `corpus/conventions/legal-profession.md`, `corpus/conventions/civil-procedure.md`; sources: `corpus/sources/fbih--environment.md` (MH-1624).

## Zakon o advokaturi Federacije Bosne i Hercegovine (MH-1635)

`corpus/fbih/zakon-o-advokaturi-federacije-bosne-i-hercegovine` (1/25): 582 norms on all 130 articles; every paragraph and list item linked.

- The text is the Parliament's PDF of the law as adopted, not the gazette pages: check a slip of the text (a wrong paragraph number, a missing
  letter) against the gazette before a finding rests on it.
- Čl. 2 st. 1 and čl. 42 st. 1 print item "lj)" on the line of item l), so it has no `tač.` form: it is a further norm on tač. l, with "(tač. lj)" at
  the start of `action`.
- Čl. 47 prints its fourth paragraph as "4)", joined to st. 3 in `articles.jsonl`: norm `#cl-47-3.2`.
- Čl. 94 has no item g). Čl. 9 st. 4 calls the decision on entry the one 'iz stava (1)'; st. 2 is the paragraph that provides for it.
- The law has no misdemeanour provisions. Its fines (čl. 114 st. 5, čl. 119 st. 2) are disciplinary; unauthorised legal aid for reward is an offence
  under the Krivični zakon čl. 377.
- "Konačno" (final in the administrative procedure) and "pravosnažno" (final after the court) are both used, and differently in čl. 42 st. 4, 114
  st. 7, 116 and 118; the norms name the term where a period runs from it.
- The bylaws of čl. 125 and the Statute, Code and Tariff are not in the corpus. The law leaves to them, among others, the minor breaches (čl. 111 st. 4)
  and the period for deciding on an appeal against a temporary ban (čl. 48 st. 2).
- **The earlier law** (25/02, 40/02, 29/03, 18/05, 68/05, 42/11; ended by čl. 129) is not in the corpus. Read in MH-1979 for its disciplinary measures only: the High Representative's translation of 25/02 (ohr.int, legal
  department, 'Attorney's Profession') and copies of the consolidated text (advokomfbih.ba, advokat-prnjavorac.com). Its čl. 59 has no permanent measure. The law before 2002 was not found by web search (the Internet Archive refused
  requests). The new Statute (66/26) and disciplinary rulebook (2026) are on advokat-prnjavorac.com; not ingested.
- **Candidate search done** (MH-1642): BIH-2749 to 2761; dropped pairs in `documentation/leads/mh-1642-legal-profession-search.md`. The laws on civil procedure and
  notaries (below) are still to be compared (MH-1982).

## Zakon o parničnom postupku (MH-1981)

`corpus/fbih/zakon-o-parnicnom-postupku` (53/03, 73/05, 19/06, 98/15): 496 articles; 1591 norms (MH-2019, MH-2021, MH-2022, MH-2023; every paragraph and list item linked); searched in MH-2024 (`documentation/leads/mh-2024-civil-procedure.md`: BIH-3332 to 3334). Conventions: `corpus/conventions/civil-procedure.md`. Sources: `corpus/sources/fbih--environment.md`.

- **Old cases**: 98/15 čl. 106 keeps the text before 98/15 for cases with a first-instance decision given before 31. 12. 2015. It is in no article of the corpus.
- **Paragraph 1 without a number**: in čl. 25, 73, 87, 114, 124, 164, 224, 225, 244, 298, 330 and 337 the first paragraph has no "(1)"; it is st. 1, and its norms are cited on the article (`čl. 25`).
- **References 98/15 left wrong** (read while ingesting; the linter does not see them; weighed in MH-2024: wrong references, no findings):
  čl. 209 st. 2 tač. 4 cites 'član 3. stav 3. ZPP', and čl. 3 has two paragraphs; čl. 237 st. 5, 241 st. 2 and 247 st. 4, 5 speak of the revision 'iz stava 3.' of čl. 237
  where the party must name the legal question, which is the revision of st. 4 (st. 3 is the Supreme Court's own leave); čl. 460 (spent) cites čl. 217 st. 3, now st. 4.
- 'Osoba'/'lice', 'dopuštena'/'dozvoljena', 'neblagovremen'/'nepravovremen' name one thing: 98/15 has its own vocabulary.
- **Seen while extracting čl. 1–121** (weighed in MH-2024): čl. 74 st. 2 lets a counterclaim be filed after the preparatory hearing if 'tuženi' consents, though the defendant is the one who files it (the plaintiff seems meant);
  čl. 52 st. 3 asks for a written, signed agreement only for 'sporazum iz stava 2.', not for the agreement of st. 1; čl. 112 st. 4 lets the court postpone ('odgoditi') a hearing of its own motion only in cases this law provides for,
  in the article on adjournment ('odlaganje'), while the postponement is in čl. 111.
- **Seen while extracting čl. 122–235** (weighed in MH-2024): čl. 227 st. 1 and 227a st. 1 order the second-instance court to annul and return the case without a limit, while čl. 224 st. 2 allows that only once and
  čl. 217 st. 3 then orders a trial before the second-instance court (e.g. a judgment given twice without a main trial, čl. 227 st. 1 tač. 3); čl. 221 ends its list of čl. 209 st. 2 tač. 2, 3, 8, 9, 12 and 13 with
  'koje se odnose na stranačku sposobnost i zastupanje', which fits tač. 8 only; čl. 208 st. 3 lets a judgment on admission or waiver be challenged for 'zabluda', st. 4 speaks of 'bitna zabluda'; the time limit for an appeal runs
  'od dana donošenja presude' in čl. 203 st. 1 and from the first day after it in čl. 185 st. 3; čl. 159 excludes any appeal against the decisions on experts of čl. 152, while čl. 153 st. 5 excludes only a separate one against the decision on their exclusion.
- **Seen while extracting čl. 236–356** (weighed in MH-2024):
  - Revision: čl. 240 st. 1 tač. 1 and 3 allow it only for breaches committed before the second-instance court and čl. 241 st. 1 adds only substantive law of the court's own motion, while čl. 249 st. 2, 3 and
    čl. 265 st. 2 also act on breaches in the first-instance proceedings. čl. 254 st. 3 allows it 'uvijek' against a decision rejecting an appeal; čl. 254 st. 2 ties it to the value of čl. 237.
  - Submissions: čl. 334 st. 1 takes one sent by e-mail as signed once it names the sender; st. 4 demands a qualified electronic signature. čl. 325 st. 9 extends st. 1 to 7 to the time limit for a claim and to limitation, not st. 8 (a court without jurisdiction).
  - Delivery: čl. 349 st. 4 forbids repeating 'dostava iz stava 1.', where the repetition at the registered seat is in st. 3. čl. 339 st. 1 and čl. 345 st. 1 both state the rule for natural persons. For a proxy for receiving documents, revocation leads
    to the notice board (čl. 353 st. 3), resignation or a change of address to an appointed representative (čl. 353 st. 4, 352 st. 7).
  - Security: čl. 282 st. 2 delivers the appeal to the 'protivnik osiguranja' also where that person is the appellant. čl. 279 st. 5 speaks of measures of the court's own motion, which čl. 268 to 278 (a proposal) do not provide for.
  - Proxies (for MH-1982): čl. 301 st. 1 is a closed list; čl. 301b and 247 st. 2 make a revision without an advocate, or a person with the judicial examination, inadmissible; čl. 306 lets an associate or trainee replace the advocate only before the first-instance court.
  - Reopening: čl. 263 st. 4 sends the appeal against a refusal to a panel of the same second-instance court; the law names no appeal route for a rejection by the single judge under čl. 261a.
- **Seen while extracting čl. 357–461** (weighed in MH-2024):
  - Exclusion: čl. 357 st. 1 tač. 2 joins 'bračni, odnosno vanbračni supružnik' and 'srodnik po tazbini' without 'ili'. A request submitted in time is measured to the end of the trial (čl. 358 st. 1), while čl. 358 st. 2 lets a remedy or the reply to it name a judge.
    čl. 442 st. 1 speaks of the reasons for 'izuzeće' of čl. 357, which since 98/15 separates exclusion (st. 1) from recusal (st. 2).
  - Audio records: čl. 375c st. 1 orders every recording to be transcribed within eight days, while st. 3 and 4 let the parties ask for a transcript within the same eight days; čl. 375c st. 2 lacks a word before 'mora sadržavati'.
  - Interruption and stay: time limits stop during an interruption (čl. 380 st. 1) but not during a stay (čl. 382a st. 6), although the court may then take only urgent actions (st. 5).
  - Costs (for MH-1982): čl. 383 st. 2 counts the advocate's fee among the costs, čl. 387 st. 2 measures it by the tariff 'ako je propisana', čl. 395 grants a party represented by the attorney general the amount of an advocate's fee, čl. 394 gives the ombudsman none. čl. 407 st. 5 has
    the court inform the bar association of a fine or removal of an advocate or trainee, not of a fine under čl. 406. čl. 382b st. 5 lets each party bear its costs on discontinuance.
  - Contempt: čl. 413 lists the decisions whose appeal does not stay enforcement and leaves out čl. 409 st. 1 (hindering delivery) and čl. 412. čl. 411 st. 5 applies the whole article to interpreters.
  - Small claims: the limit of 5.000 KM is in čl. 429 and 432 (98/15). čl. 430 leaves out labour disputes, whose own limits (15 days, čl. 421, 422) are the same as those of čl. 433.
  - Arbitration: čl. 439 st. 3 cites 'poziv iz stava 2.', where the call is in st. 1. čl. 453 forbids waiving čl. 442 st. 1 and 2, not st. 3.
  - Collective claims: čl. 453f speaks of performances 'naložene tužbom', where the judgment orders them. čl. 453e has a second court beside the general one.
  - Transition: čl. 460 (spent) cites čl. 217 st. 3, since 98/15 st. 4. čl. 459 keeps čl. 404 to 424 of the law of 42/98 in force until a special law; that law is not in the corpus.

## Zakon o notarima (MH-1981)

`corpus/fbih/zakon-o-notarima` (45/02, with U-15/10 of 30/16): 135 articles; 533 norms (MH-2020), every paragraph linked; search: MH-2025.

- **Čl. 27 and 73 have no text and čl. 6 st. 2 reads '(ne primjenjuje se)'**: the Constitutional Court found them unconstitutional. The number and seats of notaries and the
  list of transactions that need a notarial deed therefore have no rule in this law; laws that ask for a deed on their own terms are not touched by it.
- Paragraphs have no numbers (except čl. 48) and are counted by position.
- **Possible wrong reference**: čl. 95 st. 2, čl. 97 st. 1 and čl. 111 st. 5 send the check of identity to čl. 83 (calling witnesses); čl. 82 regulates it. The norms cite čl. 83 as printed
  and carry the doubt in `conditions`.
- **The oath in čl. 30** is an entry of its own (st. 4 by position), but the law does not count it: 'stava 4.' in čl. 30 st. 6 means the proof of the office, seal and insurance (st. 5 by
  position), and 'stavu 5. člana 30.' in čl. 31 st. 1 tač. 5 the time for beginning work (st. 6 by position). The norms use the positions and say so.
- Items printed "1." have no `tač.` form here: each is a further norm on its paragraph, with "(item N)" in `action`.
- čl. 6 st. 1 is a transitional rule for eight years from entry into force (28. 9. 2002); its norm has the period in `values`.
- Leads noticed while reading: `documentation/leads/mh-2020-notaries.md`.
## Zakon o izvršnom postupku (MH-85)

`corpus/fbih/zakon-o-izvrsnom-postupku` (32/03 to 19/25): 238 articles, 950 norms (MH-2577), every paragraph and list item read. Sources: `corpus/sources/fbih--environment.md`.

- **Old cases**: 19/25 čl. 19 keeps the text before 19/25 for cases with a decision allowing enforcement given before 22. 3. 2025. It is in no article of the corpus.
- **Enforcement on budgets**: čl. 138 st. (5) to (8). 33/06 čl. 2, also in no article, lifts the limit of the present st. (5) and (6) for judgments on terrorism, murder and serious bodily injury.
- Čl. 225 numbers its paragraphs (1) and (3). References of čl. 8, 50 and 63 to paragraph numbers were not changed when 19/25 renumbered the paragraphs: check each before citing it as a defect.
- **References that miss** (read in MH-2577; the norms say "as printed" in `conditions`): čl. 50 st. (9) means st. (8); čl. 90 st. (3) cites conditions of čl. 69 st. (4), which has none since 19/25; čl. 197 st. (4) cites glava XVII, its own, where the claims to things are in glava XIII. Čl. 69 st. (10) lets the 'izvršenik' satisfy 'svoje potraživanje' from the usufruct.
- Čl. 69 to 95 mix three layers (32/03, 46/16, 19/25). Take the date of a provision from the list of amendments in `meta.json` before comparing two of them.
- Leads for the candidate search: `documentation/leads/mh-2577-fbih-enforcement.md`.
