# MH-178: Zeničko-dobojski kanton, health care: leads read

Acts searched (every entry read in full, MH-178):

- ZDK Zakon o uvjetima koje treba ispunjavati kantonalna bolnica, Službene novine ZDK 7/20 (54 articles; in force
  21. 4. 2020; `corpus/canton-zenicko-dobojski/zakon-o-uvjetima-koje-treba-ispunjavati-kantonalna-bolnica`).
- ZDK Zakon o osnivanju javne ustanove Institut za zdravlje i sigurnost hrane Zenica, 5/15 with 10/18 applied (46
  articles; `corpus/canton-zenicko-dobojski/zakon-o-osnivanju-javne-ustanove-institut-za-zdravlje-i-sigurnost-hrane-zenica`).

Counterparts read where the acts meet them (all in `corpus/`): FBiH Zakon o zdravstvenoj zaštiti 46/10, 75/13
(čl. 41–42, 53–70, 98–100, 108, 134–136, 192–194, 225–226, 232; the framework law the canton's acts implement: the
hospital law cites its čl. 100 as its basis, the Institute law its public-health tasks), FBiH Pravilnik o bližim
uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama 5/20,
1/26 (čl. 136–152, 215–219, the articles the hospital law incorporates), state Zakon o lijekovima i medicinskim
sredstvima 58/08 (čl. 2, 8, 108, 111, 112, for the hospital law's čl. 20). Not in corpus and so not compared: the
federal Pravilnik 85/12 (university hospital), 93/13 (tertiary level), 89/11 (dialysis), 3/20 (assisted
reproduction), the FBiH Zakon o prekršajima, the Zakon o ustanovama (Službeni list RBiH 6/92), the FBiH Zakon o
veterinarstvu 46/00, the state laws on veterinary matters, plant health and plant protection products cited in the
Institute law's čl. 2, the evidence and archives laws behind čl. 36–38 of the Institute law.

Tools run: `python3 scripts/bulk/triage.py` (hospital: 0 groups, finite lead čl. 45 st. 2; Institute: one
eligible group čl. 33/period, joint lead čl. 18 st. 2), `python3 scripts/bulk/reading_leads.py --text` (domain čl. 1
of the hospital law; temporal čl. 52–54 and čl. 25, 39–46), `python3 scripts/corpus/definitions.py` (2 definitions,
4 aliases, no circle, no same-scope pair).

## Kept

1. **Fine for a cantonal hospital that does not carry out internal supervision** (BIH-0709, `duty_conflict`,
   `cross_jurisdiction`). ZDK hospital law čl. 51 st. 1 punishes the cantonal hospital that 'obavlja djelatnost, a ne
   ispunjava uvjete propisane … članom 49.' with 1.000,00 to 3.000,00 KM; čl. 49 is the duty to carry out internal
   supervision under čl. 192 and 193 of the FBiH law. The FBiH law čl. 225 st. 1 tač. 25 punishes the health
   institution that 'ne vrši unutrašnji nadzor … (čl. 192. i 193. ovog zakona)' with 10.000,00 to 15.000,00 KM. A
   cantonal hospital is a health institution the canton founds (FBiH čl. 53 st. 4, 100), operating while not
   supervising: both apply, and no fine lies in both ranges. The responsible person's ranges overlap at 500 KM (ZDK
   čl. 51 st. 2: 200–500; FBiH čl. 225 st. 2: 500–3.000), so for him there is no conflict. The canton's law is later
   (2020) and more special (one institution), but it belongs to another legal order bound by the federal framework
   law; lex superior names the norm to apply without settling. The FBiH Zakon o prekršajima, which may hold a rule
   on concurrent offences across orders, is not in corpus: stated as a doubt.
   A wider overlap on the same pair of penal provisions (ZDK čl. 51 st. 1 with the equipment and premises of čl. 7–9,
   20 st. 1, taken from the Pravilnik, against FBiH čl. 225 st. 1 tač. 5 with čl. 55 st. 1 tač. 2–3 and st. 4) rests
   on reading the federal 'uslove propisane ovim zakonom' as the Pravilnik's; left in the explanation, not added
   separately.

## Dropped after rereading

Hospital law (7/20):

- čl. 3 st. (1) ('samo djelatnost utvrđenu … rješenjem Ministarstva zdravstva Zeničko-dobojskog kantona') against
  st. (2) (tertiary care 'u skladu sa rješenjem Federalnog ministarstva zdravstva'): FBiH čl. 57 st. 3 gives the
  cantonal minister the rješenje for a hospital the canton founds and čl. 100 st. 2 lets a cantonal hospital do
  tertiary care 'iz djelatnosti za koju je registrovana' once the Federal Ministry verifies it; the tertiary
  activity lies inside the registered activity, so st. (1) and (2) apply together, as the federal law does.
- čl. 46 (verification by 'Ministarstvo zdravstva' under Pravilnik čl. 215–217): the cantonal ministry, as FBiH
  čl. 57 st. 3 and Pravilnik čl. 217 st. 1 ('shodno svojim nadležnostima'); the tertiary verification is čl. 3
  st. (2)'s, lex specialis inside the act, and agrees with FBiH čl. 100 st. 2 and Pravilnik čl. 137 st. 3.
- čl. 47 st. (1) (90 days to report changes): the same 90 days as Pravilnik čl. 218 st. 1.
- čl. 52 (six months to meet the conditions) against Pravilnik čl. 219 (12 months to align, for institutions not
  approved under earlier rules): two deadlines, the shorter meets both; spent (21. 10. 2020).
- čl. 36 st. (2) (orthopaedics need not have the space for measuring and fitting orthopaedic devices, provided under
  physical medicine, čl. 38 st. (1) tač. b) against Pravilnik čl. 151 tač. a) ('Odjel ortopedije treba imati: … prostor
  za uzimanje mjera i probe ortopedske tehnike'): čl. 150–151 are the general hospital's conditions; Pravilnik čl. 137
  st. 2 leaves the conditions of the cantonal hospital to the cantonal regulation 'na osnovu člana 100. Zakona o
  zdravstvenoj zaštiti', and the hospital has the space in any case. FBiH čl. 100 st. 1 ('pored uslova predviđenih za
  opštu i specijalnu bolnicu') could be read to keep the general list, but the bylaw that sets the list defers; no
  collision the text fixes.
- čl. 37 st. (3) (gynaecology: the surgical equipment 'izuzev pokretnog RTG aparata'): the same exception as Pravilnik
  čl. 150 tač. c). St. (1) cites čl. 150 tač. c) for rooms and st. (3) tač. a) for equipment: that is how tač. c)
  itself defines its operating room ('kao za hiruršku salu'), not a slip.
- čl. 10 st. (1) ('može imati najviše osam bolesničkih postelja') against the Pravilnik's palliative rooms of at most
  three (čl. 151 tač. j): two ceilings; 'najviše' sets a maximum, not a permission to fill a room to eight (as MH-538
  reads 'može biti najviše do'); a palliative room of three meets both. St. (2) repeats Pravilnik čl. 147 st. 2.
- čl. 8 st. (1) tač. c) (own mortuary) against Pravilnik čl. 138 st. 5 (own or contracted): the stricter duty meets
  both.
- čl. 20 st. (4) (equipment bought before the medicines laws need not be in the Agency's register) against the state
  Zakon o lijekovima i medicinskim sredstvima: the state register and its ban are on placing on the market (čl. 108
  st. 2, 111, 112 st. 1, 'koja su u prometu u BiH'), not on use by a hospital; no collision. St. (2) 'u pravilu' is
  an open term, read with st. (4).
- čl. 6 (beds fixed each year by the board): FBiH čl. 100 st. 1 leaves the cantonal hospital's 'posteljne … uslove'
  to the cantonal law.
- čl. 4 st. (5) (internal organisation by the board 'uz saglasnost osnivača') against FBiH čl. 65 (the board adopts
  the acts on internal organisation 'u skladu sa zakonom i statutom'): a consent added; consents add up (BIH-0397).
- čl. 1 st. (2) (only one cantonal hospital) against FBiH čl. 100 st. 1 ('može se organizovati'): compatible.
- čl. 49 (plan delivered to the Ministry, no date) against FBiH čl. 193 st. 3 (by 31 December): the federal date
  meets both. čl. 50 (cantonal inspector) agrees with FBiH čl. 194 st. 3.
- čl. 51 st. (1) cites čl. 4, whose st. (1) and (2) are permissions ('može organizovati'): the offence still has
  cases (st. (3), (4)); mechanical at most, not a finding.
- čl. 51 against čl. 52 during the six months: the transitional term is the special rule for the conditions it
  names; spent.

Institute law (5/15, 10/18):

- čl. 24 st. (2) (Statute 'uz saglasnost Vlade') against FBiH čl. 63 st. 3 ('obaveznoj saglasnosti osnivača', the
  founder being the Assembly, FBiH čl. 54 st. 2 and the law's own čl. 1): obtaining both consents honours both; the
  ZDK article does not say the Government's consent suffices, and a permission to adopt without the founder's could
  be read only a contrario (as BIH-0397, rejected).
- čl. 22 st. (2) (director: prior consent of the cantonal ministers of health and of agriculture) against FBiH čl. 66
  st. 4 (prior consent of the cantonal minister): consents add up. Re-election 'sa mogućnošću reizbora' against čl. 66
  st. 12 (one more mandate): one re-election meets both.
- čl. 18 st. (2)–(5) (board of five: three for the founder, two employees; appointed by the Government on the
  proposal of the ministries) against FBiH čl. 64 st. 4, 7, 10, 16 (three for the founder, one in the name of the
  cantonal ministry; two professional workers, one a health worker; the cantonal government on the minister's
  proposal): a board that meets the federal composition meets the cantonal one; a joint proposal includes the health
  minister's (see joint_compliance).
- čl. 23 st. (2) (five grounds on which the board must dismiss the director) against FBiH čl. 69 st. 2 (eight
  grounds) and st. 3 (the minister if the board does not act within 30 days): the ZDK list omits grounds but forbids
  no dismissal (čl. 23 st. (1) 'može biti razriješen'); the federal grounds and fallback still apply. čl. 23 st. (3)
  (no appeal, administrative dispute) copies FBiH čl. 69 st. 4 for the board's rješenje; no rule of either law
  contradicts it.
- čl. 20 tač. r) (surplus space: prior consent of both ministers) against FBiH čl. 134 st. 3 (prior positive opinion
  of the cantonal minister for cantonal health institutes): adds up.
- čl. 20 tač. i) (the board changes the name and seat with the founder's consent, though čl. 4 and 5 fix them by
  law): a board decision cannot amend the law; no norm of the act is contradicted in a situation, and it is no
  defect kind.
- čl. 39 st. (2) (the Government appoints the acting director) against čl. 20 tač. l) and FBiH čl. 67 (the board,
  for at most six months, when no director is appointed within 60 days of the competition): transitional lex
  specialis for the founding; a different situation; spent.
- čl. 33 (secrets kept at least five years after employment, or after the function, ends): two floors counted from
  two events; for an employee on the board, keeping the secret until the later date meets both.
- čl. 25 st. (1) (general acts in force on the day of adoption) against čl. 24 st. (2): the Statute is adopted with the
  consent; no collision.
- čl. 32 and 34 (business secret, general and 'posebno se smatraju'): read as one meaning, the union; not a
  definition defect.
- čl. 38 (medical records of permanent value, not destroyed without the archive body's approval): the federal records
  rules are not in corpus; not compared.

## Reading techniques (dead rule, impossible duty, gap, temporal)

- Dead rules: every joined condition read (hospital čl. 10 st. (2), 20 st. (3)–(5), 36 st. (1), 47, 51; Institute
  čl. 19 st. (2) tač. g)–h), j), k), 23 st. (2)). None empty: čl. 19 st. (2) tač. g) and h) name a member 'iz reda
  stručnih radnika', and the employees' members of čl. 18 st. (3) tač. b) can be professional workers (the federal law
  requires them to be, čl. 64 st. 4).
- Impossible duties: the deadlines count from entry into force or events and are meetable (hospital čl. 47, 52;
  Institute čl. 39, 40 st. (2), 42); the Institute law's amendment 10/18 adds no deadline.
- Gaps: hospital čl. 1 st. (1) names conditions as its domain; each heading has its rule or the Pravilnik's by
  reference; matters not named (leasing, management) are the FBiH law's. Institute čl. 1 names status, tasks, powers;
  the director's dismissal when the board fails is the federal law's (čl. 69 st. 3), a subsidiary rule, so no gap.
- Temporal: one version each (7/20; 5/15 with 10/18, the 10/18 provisions governing from 14. 7. 2018); the hospital
  law repealed 4/17 (not in corpus); the transitional terms are spent. BIH-0709's norms both govern from 21. 4. 2020.
