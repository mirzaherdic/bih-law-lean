# Notes on single acts: Bosnia and Herzegovina (state): banking

Part of `corpus/notes/state.md`: the state acts on banks, deposits and payment systems. The general rules are in `corpus/README.md`; the
norm conventions for this kind of act in `corpus/conventions/banking.md`.

## Deposit insurance law, statute and decisions (MH-3453)

Acts: `state/zakon-o-osiguranju-depozita-u-bankama-bosne-i-hercegovine`, `state/statut-agencije-za-osiguranje-depozita-bosne-i-hercegovine`, `state/odluka-o-iznosu-pokrica-osiguranih-prikladnih-depozita`, `state/odluka-o-iznosu-pokrica-osiguranih-prikladnih-depozita-70-22`, `state/odluka-o-visini-stope-premije-za-2027-godinu`, `state/odluka-o-visini-clanarine-za-2027-godinu`

The law names no amount of coverage (čl. 5 st. 1 leaves it to the management board), so the amount is in `values` of the decisions' čl. 1. The law's fines (čl. 37) are on the eight items of st. 1 for the bank, and on st. 2 and 3 for a member of its management and of its supervisory board.

Places to compare, seen while reading and not searched (for the candidate search, MH-3454):

- law čl. 26 st. 8, a term that 'se može obnoviti najviše dva puta uzastopno', and st. 10, appointment 'samo na dva uzastopna mandata';
- law čl. 18 st. 2, existing deposits insured for three months or until maturity after a suspension, and čl. 19 st. 2, 90 days or maturity, whichever is longer, for natural persons only;
- law čl. 19 st. 1 (one unpaid quarter: suspension) and čl. 20 st. 1 (more than one: termination);
- law čl. 30 st. 2, the yearly report and the financial plan 'za narednu godinu' within three months after the end of the previous calendar year, and statute čl. 9 st. 2, the plan for the next year by 31 December;
- law čl. 32 st. 3 and 4, the director's powers pass only to a branch director and by the director's transfer, and statute čl. 17 st. 3, the board names a person when the director is prevented for more than 90 days;
- law čl. 22 st. 2, branches in Sarajevo and Banja Luka, and statute čl. 16 st. 4, all work but the analysis of banks at the seat;
- law čl. 10, the 'ugovor o članstvu', which čl. 5 st. 3, 9 st. 3, 12 st. 8 and 37 st. 1 tač. f call 'ugovor o osiguranju depozita';
- law čl. 12 st. 2, the premium paid 'do prvog dana' of the quarter, and the membership fee decision čl. 2, paid 'od prvog dana' of it.

Printed so: law čl. 26 st. 4 'Upravni odbor Centralne banke'; statute čl. 26 cites the first statute as 20/02 (`corpus/sources/state--banking.md`).

## The Central Bank's decisions on payment systems, settlement finality, instant payments and cash (MH-3412)

Acts, under `state/`: `odluka-o-nadgledanju-funkcionisanja-platnih-sistema` (oversight, 76/22), `odluka-o-konacnosti-poravnanja-u-platnim-sistemima` (finality, 39/25), `odluka-o-uspostavljanju-instant-platnog-sistema-bosne-i-hercegovine` and `odluka-o-pravilima-rada-sistema-instant-placanja-centralne-banke-bosne-i-hercegovine` (IPS, 50/26),
`odluka-o-utvrdjivanju-operativnih-pravila-za-bruto-poravnanje-u-realnom-vremenu` (BPRV), `odluka-o-operativnim-pravilima-za-zirokliring-sistem` (giro clearing), `odluka-o-kupovini-i-prodaji-efektivnog-stranog-novca-za-devizna-sredstva-komercijalnim-bankama` (foreign cash), `odluka-o-kupovini-i-prodaji-konvertibilnih-maraka-komercijalnim-bankama` (KM)

- **Norms** (68, 253, 6, 175, 99, 93, 31 and 41, in that order): every paragraph and list item. Written by hand in `scripts/corpus/state_payment_systems_norms.txt`; change them there and run the `.py` of the same name. Conventions: `corpus/conventions/banking.md`, same issue. Sources: `corpus/sources/state--banking.md`.
- **Annexes.** Prilog 3 of the IPS rules has a norm for each of its ten time limits. The forms have a norm for what the participant declares or marks and for where the form is sent; the blanks have none. Obrazac 4 of giro clearing (authorised email addresses) has no norm of its own: its numbered blanks would each need one
  (`check_norms.py` reads them as table rows). Čl. 17 st. 3 names it.
- **Three systems, three participants.** The same word 'učesnik' means a participant of IPS, of BPRV or of giro clearing: compare their norms only where a bank is in both systems. The duty to join IPS (IPS čl. 7) counts transactions in BPRV and giro clearing together.
- **SWIFT format** (BPRV čl. 12 st. 3 and 4): MT messages until the day the Governor sets, MX from then on. A notice of the Bank names 2. 11. 2026 (`meta.json` notes); it is not in the gazette.
- **Words that point to the wrong place**, recorded as conditions: finality čl. 9 st. 1 tač. g ('uslove iz člana 17. stav 1.', a list of enclosures), čl. 10 st. 1 ('institucija za platni promet' where the licence is the operator's), čl. 13 st. 4 ('stava (2) tačke b)' where the governance systems are in st. 1 tač. b), čl. 49 st. 1 ('početka primjene', a day čl. 50 does not name).

Leads for the candidate search (MH-3413), seen while reading and not examined:

- **Notice of an inspection**: 20 working days before a direct inspection in the oversight decision (čl. 13 st. 1, none in the case of st. 2), at least eight days in the finality decision (čl. 40 st. 1, the eve in the case of st. 2). Both bind the Central Bank. Whether 'neposredan uvid' (oversight) and 'neposredan nadzor' (supervision) can be the same inspection of its own systems is open; finality čl. 49 st. 2 gives the later decision priority over contrary rules.
- **Telling clients of an unplanned unavailability**: IPS čl. 33 st. 6 wants it in advance ('unaprijed … o svakoj planiranoj i neplaniranoj'), st. 4 immediately.
- **Time of an instant payment**: 10 seconds in IPS čl. 12, 5 seconds as the maximum execution time in Prilog 3.
- **Taking money out of an IPS account**: by the participant itself (čl. 6 st. 4), or by a request during the hours of BPRV (st. 5).
- **Moment of finality of clearing**: when the net creditor's account is credited (BPRV čl. 17 st. 5), when the positions of all participants are executed (giro clearing čl. 15 st. 2).
- **A branch of a foreign legal person** may be an operator (finality čl. 4 st. 2 tač. f), while only a 'pravno lice sa sjedištem u Bosni i Hercegovini' can meet the conditions and apply (čl. 9 st. 1, čl. 16).
- **Exclusion from IPS**: optional for a breach (čl. 34 st. 1), mandatory for continuous non-compliance (čl. 36 st. 1).
