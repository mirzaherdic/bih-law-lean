import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0571, cross-check (MH-623)

Second formalization, written without reading `BihLaw.Findings.Bih0571` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-623 and the texts in `corpus/fbih/`.

**The texts.**

* Zakon o porezu na dobit (Službene novine Federacije BiH 15/16, 15/20), čl. 49 st. 1: "Porezni obveznici dužni su
  pravilno i tačno popunjenu poreznu prijavu podnijeti nadležnoj organizacionoj jedinici Porezne uprave u roku 30 dana
  po isteku roka propisanog za podnošenje godišnjih finansijskih izvještaja." Addressees: every taxpayer of čl. 3.
  čl. 47 st. 1: the tax period "je jednak kalendarskoj godini"; st. 2 lists the exceptions (start or end of business in
  the year, status change, a period set by the Minister's decision) and st. 3 gives the decision case its own 30 days.
* Zakon o računovodstvu i reviziji u FBiH (Službene novine Federacije BiH 15/21), čl. 44 st. 1: the financial
  statements of čl. 37 "predaju se FIA-i, najkasnije do posljednjeg dana februara tekuće godine za prethodnu godinu".
  čl. 36 st. 1: they are made for the business year "od 1. januara do 31. decembra". So for a legal person under this
  law with a calendar business year, the period for the annual statements ends with the last day of February.
* Zakon o upravnom postupku (Službene novine Federacije BiH 2/98, 48/99, 61/22), čl. 98 st. 2: "Kad je rok određen po
  danima, dan u koji … pada događaj od koga treba računati trajanje roka, ne uračunava se u rok, već se za početak roka
  uzima prvi naredni dan." The 30 days run from the day after the last day of February: 1 March is day 1, 30 March is
  day 30 (in a leap year too: 29 February is then the last day).
* Zakon o poreznoj upravi FBiH (Službene novine Federacije BiH 33/02, …, 44/22), čl. 3 tač. 11: "Kada posljednji dan
  koji je poreznim zakonima propisan za izvršenje neke radnje pada na dan koji nije radni, tada će se ta radnja
  smatrati izvršenom na vrijeme ako je izvršena prvog sljedećeg radnog dana"; tač. 5: "Radni dan - svaki dan osim
  subote, nedjelje i javno objavljenih praznika." So in a year in which 30 March is not a working day, the law's
  deadline moves to the next working day, which may be 31 March: the collision needs 30 March to be a working day.
  This module also moves the end of the February period to the next working day when the last day of February is
  not one (ZUP čl. 99 st. 2 might be read so for the FIA deadline); that reading only makes the law's deadline later,
  so it can only remove collisions, and in the witness year the last day of February is a working day anyway.
* Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16, … 39/26), čl. 101 st. 1:
  "Porezni obveznik čije je porezno razdoblje kalendarska godina, prijavu poreza na dobit … podnosi Poreznoj upravi do
  31. marta odnosno do zadnjeg radnog dana u ožujku tekuće za prethodnu godinu." A deadline set by the rulebook makes
  filing on any day up to it timely: read as a permission to file up to that day. 'odnosno do zadnjeg radnog dana u
  ožujku' is read narrowly: when 31 March is not a working day, only up to the last working day of March. On either
  reading, when 31 March is a working day the rulebook allows filing on 31 March.

**Priority.** A bylaw against its law: specialis and posterior do not reach across ranks (`unsettled_of_rank_ne`).
Neither text yields: čl. 49 st. 1 has no 'ako … nije drugačije propisano'; čl. 49 st. 4 and čl. 60 st. 1 authorise the
Minister to prescribe the form and content of the return and "rokove dostavljanja obrazaca poreznih prijava", but that
authorisation is to implement the law and does not let the rulebook move the deadline čl. 49 st. 1 itself fixes.

**Days** are counted as days of the filing year, 1 January = day 1 (the last day of February is day 59, or 60 in a
leap year).
-/

namespace BihLaw.Findings.Bih0571CrossCheck

open BihLaw

/-- A taxpayer and the year in which it files the return for the previous year. -/
structure Situation where
  /-- "obveznik poreza na dobit" (Zakon o porezu na dobit čl. 3) -/
  taxpayer : Bool
  /-- its tax period is the calendar year (čl. 47 st. 1, none of the cases of st. 2): the rulebook's "porezno razdoblje
  kalendarska godina" -/
  calendarPeriod : Bool
  /-- its annual financial statements are due under ZRR čl. 44 st. 1: a legal person under that law (čl. 3) with the
  calendar business year of čl. 36 st. 1, not exempted by čl. 44 st. 8 -/
  statementsArt44 : Bool
  /-- the filing year is a leap year -/
  leap : Bool
  /-- whether a day of the filing year is a "radni dan" (Zakon o poreznoj upravi čl. 3 tač. 5) -/
  working : Nat → Bool

/-- The day the return reaches the Tax Administration. -/
structure Conduct where
  filedOn : Nat

/-- The last day of February. -/
def lastFeb (s : Situation) : Nat := if s.leap then 60 else 59

/-- 31 March. -/
def mar31 (s : Situation) : Nat := lastFeb s + 31

/-- The first working day from `d` on, looking at most `fuel` days ahead (no run of non-working days is that long). -/
def nextWorkingAux (w : Nat → Bool) : Nat → Nat → Nat
  | 0, d => d
  | k + 1, d => if w d then d else nextWorkingAux w k (d + 1)

def nextWorking (w : Nat → Bool) (d : Nat) : Nat := nextWorkingAux w 10 d

/-- The last working day up to `d`, looking at most `fuel` days back. -/
def prevWorkingAux (w : Nat → Bool) : Nat → Nat → Nat
  | 0, d => d
  | k + 1, d => if w d then d else prevWorkingAux w k (d - 1)

def prevWorking (w : Nat → Bool) (d : Nat) : Nat := prevWorkingAux w 10 d

/-- End of the period for the annual financial statements (ZRR čl. 44 st. 1), moved to the next working day if the
last day of February is not one (a reading that only delays the law's deadline). -/
def statementsEnd (s : Situation) : Nat := nextWorking s.working (lastFeb s)

/-- The law's last day: the 30th day after the statements' period ends (ZUP čl. 98 st. 2: the day of the event is not
counted), moved to the next working day (Zakon o poreznoj upravi čl. 3 tač. 11). -/
def lawLastDay (s : Situation) : Nat := nextWorking s.working (statementsEnd s + 30)

/-- The rulebook's last day: 31 March, or the last working day of March. -/
def rulebookLastDay (s : Situation) : Nat := prevWorking s.working (mar31 s)

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Zakon o porezu na dobit čl. 49 st. 1 (with čl. 47 st. 1, ZRR čl. 36 st. 1 and 44 st. 1, ZUP čl. 98 st. 2 and Zakon
o poreznoj upravi čl. 3 tač. 11). Conditions: "Porezni obveznici"; the return for a calendar-year period (the model
covers only this case: for the periods of čl. 47 st. 2 the statements' period and deadline differ, ZRR čl. 36 st. 3,
44 st. 3); its statements due under ZRR čl. 44 st. 1. Duty: file "u roku 30 dana po isteku roka propisanog za
podnošenje godišnjih finansijskih izvještaja". Only the last day is modelled (filing earlier is treated as lawful). -/
def lawDeadline : Norm Situation Conduct :=
  { source := zpd "čl. 49 st. 1"
    scope := fun s => s.taxpayer = true ∧ s.calendarPeriod = true ∧ s.statementsArt44 = true
    deontic := .duty fun s c => c.filedOn ≤ lawLastDay s }

/-- Pravilnik čl. 101 st. 1. Conditions: "Porezni obveznik čije je porezno razdoblje kalendarska godina". Permission:
file "do 31. marta odnosno do zadnjeg radnog dana u ožujku tekuće za prethodnu godinu". -/
def rulebookDeadline : Norm Situation Conduct :=
  { source := pravilnik "čl. 101 st. 1"
    scope := fun s => s.taxpayer = true ∧ s.calendarPeriod = true
    deontic := .permission fun s c => c.filedOn ≤ rulebookLastDay s }

/-- In every year in which the last day of February and 30 March are working days, the law's last day is 30 March
(day `lastFeb s + 30`). -/
theorem lawLastDay_eq (s : Situation) (hf : s.working (lastFeb s) = true)
    (hm : s.working (lastFeb s + 30) = true) : lawLastDay s = lastFeb s + 30 := by
  have h1 : statementsEnd s = lastFeb s := by
    simp [statementsEnd, nextWorking, nextWorkingAux, hf]
  simp [lawLastDay, h1, nextWorking, nextWorkingAux, hm]

/-- In every year in which 31 March is a working day, the rulebook allows filing up to 31 March. -/
theorem rulebookLastDay_eq (s : Situation) (h : s.working (mar31 s) = true) :
    rulebookLastDay s = mar31 s := by
  simp [rulebookLastDay, prevWorking, prevWorkingAux, h]

/-- The days of 2028 that are Saturdays or Sundays (1 January 2028 is a Saturday). Only 29 February (day 60),
30 March (day 90) and 31 March (day 91) matter to the proof, a Tuesday, a Thursday and a Friday; no holiday falls on
them (Easter 2028 is 16 April in both calendars). -/
def working2028 (d : Nat) : Bool := (d + 4) % 7 < 5

/-- The witness: a company resident in the Federation, a taxpayer with a calendar-year tax period and business year,
filing its 2027 return in 2028. -/
def witness : Situation :=
  { taxpayer := true, calendarPeriod := true, statementsArt44 := true, leap := true, working := working2028 }

theorem witness_lawLastDay : lawLastDay witness = 90 := by decide

theorem witness_rulebookLastDay : rulebookLastDay witness = 91 := by decide

theorem collide : Collide rulebookDeadline lawDeadline witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, ⟨91⟩, ?_, ?_⟩
  · show 91 ≤ rulebookLastDay witness
    rw [witness_rulebookLastDay]; decide
  · show ¬ 91 ≤ lawLastDay witness
    rw [witness_lawLastDay]; decide

theorem unsettled : ¬ Settled rulebookDeadline lawDeadline ∧ ¬ Settled lawDeadline rulebookDeadline :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A company with a calendar-year tax period files its 2027 return on Friday 31 March 2028. The rulebook (čl. 101 st. 1)
allows filing until 31 March, a working day. The law (čl. 49 st. 1) gives 30 days after the period for the annual
financial statements, which ends on Tuesday 29 February 2028 (ZRR čl. 44 st. 1): the 30th day is Thursday 30 March, a
working day, so no extension applies and filing on 31 March is late. A bylaw against its law, neither yielding. -/
theorem conflict : GenuineConflict rulebookDeadline lawDeadline :=
  ⟨witness, collide, unsettled⟩

/-- In a year in which 30 March is not a working day the law's deadline moves on, and there is no collision on
31 March: in 2025 (30 March a Sunday, 31 March a Monday; 1 January 2025 a Wednesday) the law's last day is 31 March. -/
def working2025 (d : Nat) : Bool := (d + 1) % 7 < 5

theorem no_collision_2025 :
    lawLastDay { witness with leap := false, working := working2025 } = 90 ∧
    rulebookLastDay { witness with leap := false, working := working2025 } = 90 := by decide

end BihLaw.Findings.Bih0571CrossCheck
