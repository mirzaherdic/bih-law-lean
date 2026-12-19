import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0576 (rejected): the compensatory day for work on the weekly rest day: within a period of at most two weeks (FBiH Zakon o radu čl. 46 st. 1) vs used 'naknadno prema odluci voditelja organizacijske jedinice' (Naputak 11/25 čl. 10 st. 4)

Federacija BiH: Zakon o radu (Službene novine Federacije BiH 26/16, 89/18, 23/20, 44/22, 39/24), čl. 46 st. 1: 'Radnik ima
pravo na sedmični odmor u trajanju od najmanje 24 sata neprekidno, a ako je neophodno da radi na dan svog sedmičnog
odmora, osigurava mu se jedan dan u periodu određenom prema dogovoru poslodavca i radnika koji ne može biti duži od dvije
sedmice.' St. 3: 'Radniku se ne može uskratiti pravo na … sedmični odmor.' čl. 1: the law governs working time and the
other questions of employment 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno'.

Županija Posavska: the minister's Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske (Narodne novine
Županije Posavske 11/25; in force on adoption, 6.8.2025, čl. 17), čl. 10: '(1) Djelatnik ima pravo na tjedni odmor u
trajanju sukladno odredbama važećeg Federalnog Zakona o radu. (2) Dani tjednog odmora, u pravilu, su subota i nedjelja.
(3) Ako je prijeko potrebno da djelatnik radi na dan (dane) tjednog odmora, osigurava mu se korištenje tjednog odmora
tijekom sljedećeg tjedna. (4) Ako djelatnik radi potrebe posla ne može koristiti tjedni odmor na način iz stavka (3)
ovoga članka, može ga koristiti naknadno prema odluci voditelja organizacijske jedinice u kojoj radi. (5) Djelatniku se,
u svakom slučaju, mora osigurati korištenje tjednog odmora nakon 14 dana neprekidnog rada.' čl. 3 st. 3: a different
schedule may be set 'u skladu sa važećim Federalnim Zakonom o radu, ovim Naputkom, …'. Formalized in MH-628.

**Why the finding is rejected.** The candidate read 'naknadno' in st. 4 as not bounded by the two weeks of the Zakon o
radu. The text does not carry that reading:
* 'naknadno' ('later') names no time; st. 4 does not say the day may be used after two weeks, it says nothing on the
  outer limit. A silent bylaw is read within the law above it, and this one says so itself: weekly rest is governed
  'sukladno odredbama važećeg Federalnog Zakona o radu' (čl. 10 st. 1), and schedules are set 'u skladu sa važećim
  Federalnim Zakonom o radu' (čl. 3 st. 3).
* The candidate's argument that st. 5 would be needless if st. 4 were bounded does not hold: st. 5 is stricter than
  the two weeks in its own case. A worker who works 14 days without a break, weekend included, must get rest on day 15
  (st. 5), while the compensatory day for the weekend worked on days 6–7 would be due only by day 20 or 21 under the
  Zakon o radu. Each paragraph keeps a role with st. 4 bounded.
* Read so, st. 4 lets the head of the unit fix, after the following week, a day within the period of čl. 46 st. 1: it
  allows nothing the federal law forbids (`not_genuine`). The head's decision is likewise read as fixing the day within
  that period, which the law leaves to the employer and worker; that is not part of this claim.

The module encodes the reading taken (`laterConforming`) and, to show what the rejection rests on, the candidate's
(`laterUnbounded`), which collides with the federal law (`collide_unbounded`).

Modelling choices.
* Situation: a worker of a health institution of the Županija who had to work on a day of weekly rest (Zakon o radu
  'neophodno'; Naputak 'prijeko potrebno') and, for the needs of the work, cannot use the rest in the following week
  (Naputak st. 4). Conduct: the day the compensatory rest day is used, counted in calendar days from the rest day
  worked (the reading of 'period … koji ne može biti duži od dvije sedmice': at most 14 days).
-/

namespace BihLaw.Findings.Bih0576

/-- A worker who worked on a day of weekly rest. -/
structure Case where
  /-- The worker had to work on a day of weekly rest (Zakon o radu čl. 46 st. 1 'neophodno'; Naputak čl. 10 st. 3
  'prijeko potrebno'), as a worker of a health institution of the Županija. -/
  workedRestDay : Bool
  /-- For the needs of the work the rest cannot be used in the following week (Naputak čl. 10 st. 4). -/
  followingWeekImpossible : Bool
  deriving Repr

/-- When the compensatory rest day is used. -/
structure Conduct where
  /-- Calendar days after the rest day worked. -/
  day : Nat
  deriving DecidableEq, Repr

def zorSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

def naputakSrc (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .bylaw,
    act := "Naputak o radnom vremenu u zdravstvenim ustanovama Županije Posavske",
    gazette := "Narodne novine Županije Posavske 11/25", article }

/-- Zakon o radu čl. 46 st. 1 (quoted above). Conditions encoded: the worker had to work on a day of weekly rest.
Compliant: the compensatory day lies within two weeks of it. -/
def withinTwoWeeks : Norm Case Conduct :=
  { source := zorSrc "čl. 46 st. 1"
    scope := fun s => s.workedRestDay = true
    deontic := .duty fun _ c => 0 < c.day ∧ c.day ≤ 14 }

/-- Naputak čl. 10 st. 4: "Ako djelatnik radi potrebe posla ne može koristiti tjedni odmor na način iz stavka (3)
ovoga članka, može ga koristiti naknadno prema odluci voditelja organizacijske jedinice u kojoj radi.", read with
st. 1 ('sukladno odredbama važećeg Federalnog Zakona o radu'): 'naknadno' within the period of čl. 46 st. 1.

Conditions encoded: the worker worked on a day of weekly rest and cannot use it in the following week. Allowed: a
later day within two weeks. -/
def laterConforming : Norm Case Conduct :=
  { source := naputakSrc "čl. 10 st. 4"
    scope := fun s => s.workedRestDay = true ∧ s.followingWeekImpossible = true
    deontic := .permission fun _ c => 0 < c.day ∧ c.day ≤ 14 }

/-- The candidate's reading of čl. 10 st. 4, not taken: any later day. -/
def laterUnbounded : Norm Case Conduct :=
  { laterConforming with deontic := .permission fun _ c => 0 < c.day }

/-- On the reading taken, the Naputak allows only days the federal law makes lawful: no collision anywhere. -/
theorem no_collision (s : Case) : ¬ Collide laterConforming withinTwoWeeks s :=
  fun ⟨_, _, _, hc, hn⟩ => hn hc

/-- So no situation is a genuine conflict between them: the rejection of BIH-0576, proved on that reading. -/
theorem not_genuine : ∀ s, ¬ GenuineConflictAt laterConforming withinTwoWeeks s :=
  fun s h => no_collision s h.1

/-- Both norms govern one situation (the theorem above is not vacuous): a nurse who worked on Sunday and cannot be
spared in the following week. -/
theorem both_apply :
    laterConforming.applies ⟨true, true⟩ ∧ withinTwoWeeks.applies ⟨true, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl⟩

/-- What the rejection rests on: on the candidate's reading the Naputak would allow the day four weeks later, which the
federal law forbids. -/
theorem collide_unbounded : Collide laterUnbounded withinTwoWeeks ⟨true, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    ⟨⟨28⟩, by decide, by decide⟩⟩

end BihLaw.Findings.Bih0576
