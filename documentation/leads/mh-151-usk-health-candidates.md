# MH-151: Unsko-sanski kanton, health care candidates

MH-151 read in full the two cantonal health care acts in `corpus/canton-unsko-sanski/`: the Zakon o uvjetima za rad
Kantonalne bolnice (12/17, 10 articles) and the Pravilnik o uvjetima za rad Kantonalne bolnice (21/17 with 24/20, 96
articles). It compared them within each act, the law with the rulebook, and both with the FBiH law that binds the
canton: the Zakon o zdravstvenoj zaštiti (`corpus/fbih/zakon-o-zdravstvenoj-zastiti`, 46/10, 75/13: čl. 51–63, 95–109),
the appeal articles of the FBiH Zakon o upravnom postupku (čl. 1–2, 221–227) and the Naredba o standardima i normativima
(`corpus/fbih/naredba-…`, its points I.–XVII.; its Prilog 1 with the numbers is not in `corpus/`).

## Recorded (4 candidates, BIH-0386 to BIH-0389)

| Id | Pair | Scope |
|---|---|---|
| BIH-0386 | Pravilnik čl. 20 st. 4 ('može imati i … prostor za posjet pacijenta') vs st. 6 ('mora imati i dodatno: prostor za posjet pacijenta') | intra_act |
| BIH-0387 | Pravilnik čl. 13 (information system 'u skladu sa finansijskim mogućnostima') vs čl. 66 (must have one) | intra_act |
| BIH-0388 | Pravilnik čl. 75: computerised perimeter, fundus camera, ultrasound, operating microscope required, and again 'po mogućnosti' | intra_act |
| BIH-0389 | FBiH Zakon o zdravstvenoj zaštiti čl. 55–58 (an opinion on whether founding is justified; the decision tied to the law's conditions) vs Pravilnik čl. 91 st. 2 tač. f, g, čl. 92–93 (positive opinions required with the request) | law_vs_bylaw |

BIH-0386 to BIH-0388 turn on whether 'može', 'u skladu sa finansijskim mogućnostima' and 'po mogućnosti' grant a
permission to go without (the facultative reading) or only a weak permission to have; each finding says so.

## Read and not recorded

- **Equipment 'utvrđen u članu' 38, 40, 42, 45** (Pravilnik čl. 72, 74, 76, 79). The cited articles set the space of
  another department (urology, eye, operating rooms, infectious diseases), not equipment; each is one more than the
  space article of the department itself (37, 39, 41, 44), so the numbers seem shifted. The targets exist, so the
  linter does not report them, and the method has no defect kind for a reference to the wrong content (a duty to have
  'the equipment of čl. 40' where čl. 40 names none is empty, not impossible). Not recorded.
- **čl. 93 st. 1** cites 'postupku utvrđenom članom 94.' (the procedure is in čl. 92); **čl. 36** excludes the rooms
  'iz tačke c) i d) člana 22', whose list is bulleted, not lettered; **čl. 21 st. 3** speaks of the 'Operativni blok iz
  stava 1.' (the block is in st. 2). Wrong references to existing provisions; not linted, not recorded. čl. 91 st. 3
  ('stava 1. tačka d)') is LINT-00077.
- **čl. 43 st. 1** (the anaesthesia department 'može imati' a central and polyvalent intensive care unit) against **čl. 43
  st. 2** (the hospital must have six intensive care beds) and **čl. 3 st. 5** (the department 'organiziran je' in a
  section for resuscitation and intensive care). The six beds bind the hospital, not the department, and may lie in
  another unit; 'može imati središnju i polivalentnu' can be read as naming the kinds of unit the department may run.
  Too doubtful to record.
- **čl. 54 st. 3** (the mortuary 'nalazi se' within the pathology service) against **čl. 20 st. 7** (the mortuary in the
  hospital's own building or by contract). St. 7 reads as the way to meet čl. 20 st. 6; čl. 54 st. 3 describes the
  service. Not recorded.
- **Own departments vs contracting out.** Pravilnik čl. 3 st. 3 requires the hospital's own physical medicine service,
  laboratories and pathology service (items 18–20, 22); FBiH ZZZ čl. 102 st. 3 lets a hospital without its own services
  contract them. ZZZ čl. 100 st. 1 makes the cantonal hospital meet 'pored uslova predviđenih za opštu i specijalnu
  bolnicu' the conditions of cantonal law, so the federal permission is a floor a cantonal rule may raise; the law 12/17
  čl. 5 st. 1 tač. c delegates the internal organisation to the rulebook. Read as reconciled, not recorded.
- **Appeal to the Federal Ministry** (Pravilnik čl. 93 st. 2) matches ZUP čl. 224 st. 4 (appeals against cantonal bodies'
  decisions under federal laws go to the federal body); the decision is taken under ZZZ čl. 57. No conflict.
- **Abolition of the activity** (Pravilnik čl. 94 st. 2) against ZZZ čl. 60 (an institution that does not meet 'zakonom
  propisane uslove' stops working, by the minister's decision, with an administrative dispute). The rulebook's conditions
  are those the law 12/17 čl. 5 and ZZZ čl. 100 st. 1 call for; no conflict found.
- **Safety standards** (Pravilnik čl. 91 st. 3: the proof is asked only after AKAZ sets the system) against ZZZ čl. 55
  st. 1 tač. 5 and st. 3. The rulebook defers a proof that cannot exist before AKAZ acts; it permits no work without the
  system. Not recorded.
- **Beds and staff 'za ukupan broj stanovnika'** (Pravilnik čl. 24, 60) under the Naredba 82/14, 107/14, whose standards
  count insured persons (Naredba čl. 3a, 8, 11) and are a minimum a cantonal programme may raise (čl. 2a). The numbers
  are in Prilog 1, not in `corpus/`, and the Naredba fixes no bed count for a hospital. The static citation of 82/14 and
  107/14 also leaves out the amendments 58/18 and 1/26. Not recorded.
- **Law čl. 9** (the rulebook within 60 days of 6. 7. 2017) and the rulebook's signature (9. 11. 2017): a late
  implementing act, not a defect of the text. **Pravilnik čl. 95** (24 months to align) sets a transition for the
  rulebook's own conditions; no federal provision read forbids it.
- **Pravilnik čl. 61 st. 2** (equipment bought before the medicines and medical devices regulations need not be
  registered) against čl. 16 st. 3 and čl. 61 st. 1 ('u pravilu'): an exception within the act (specialis). The state
  Zakon o lijekovima i medicinskim sredstvima (58/08) that the registration rests on is not in `corpus/`; the state
  question was not examined.

## Not covered (texts not in `corpus/`)

- The FBiH **Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u
  zdravstvenim ustanovama** (26/12 …), which the law 12/17 čl. 6 and 7 apply to the hospital and whose matters the
  cantonal rulebook's general conditions (čl. 4–33) and procedure (čl. 91–94) also govern (not read): filed as **MH-495** (ingest) and **MH-496**
  (find candidates, blocked by MH-495).
- The FBiH Pravilnik on tertiary care (93/13; law čl. 7, Pravilnik čl. 59), the dialysis rulebook (89/11; Pravilnik
  čl. 56), the Zakon o krvi i krvnim sastojcima (9/10; čl. 57), the Zakon o apotekarskoj djelatnosti and its rulebook
  (40/10, 44/12; čl. 58), and the state Zakon o lijekovima i medicinskim sredstvima (58/08) and Zakon o radijacijskoj i
  nuklearnoj sigurnosti (88/07). The rulebook only refers to them; none was filed, as no lead points to a collision.
