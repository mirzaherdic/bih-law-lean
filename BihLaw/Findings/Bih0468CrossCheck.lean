import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0468, cross-check (MH-596)

Second formalization, written without reading `BihLaw.Findings.Bih0468` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-596 and the texts in
`corpus/fbih/zakon-o-porezu-na-dobit/` (15/16, 15/20) and
`corpus/fbih/pravilnik-o-primjeni-zakona-o-porezu-na-dobit/` (the Tax Administration's consolidation to 39/26).

**The texts.**

* Zakon o porezu na dobit čl. 49 st. 1: the taxpayer files the tax return "u roku 30 dana po isteku roka
  propisanog za podnošenje godišnjih finansijskih izvještaja".
* čl. 50 st. 1: "Porezni obveznik može sam podnijeti izmijenjenu poreznu prijavu iz člana 49. ovog zakona u roku
  180 dana od dana podnošenja prve porezne prijave u slučaju ispravljanja greške ili dopune podataka na prijavi
  koja je prethodno podnesena."
* čl. 50 st. 2: "Ako je porezni obveznik nakon isteka roka iz stava (1) ovog člana uočio potrebu izmjene porezne
  prijave, o tome obavještava nadležnu organizacionu jedinicu Porezne uprave."
* Pravilnik čl. 101 st. 1: a taxpayer whose tax period is the calendar year files the return "do 31. marta".
  st. 3: "Izmijenjenu prijavu poreza na dobit porezni obveznik dostavlja u bilo kojem razdoblju do 30. rujna
  odnosno 180 dana od dana upisa odnosno prestanka poslovanja ili statusne promjene …, na način propisan članom
  50. Zakona." The first branch ("do 30. rujna") is the calendar-year taxpayer's (st. 1); the second, with 180
  days, the taxpayer with a changed period (st. 2).
* The Pravilnik is the Federal Minister's bylaw under the law's čl. 60 st. 1 ("procedure utvrđivanja i naplate
  poreza, … oblik, sadržaj, načine i rokove dostavljanja obrazaca poreznih prijava"); nothing in čl. 50 lets a
  bylaw move its 180 days, and nothing in čl. 101 says it applies "bez obzira na" the law.

**Readings.**

* čl. 50 st. 1 and 2 read together: within 180 days of the first return the taxpayer may file the amended return
  itself; after them the law gives it only a notice to the Tax Administration. So a self-filed amended return after
  the 180 days is not lawful conduct under čl. 50 (a duty: self-file only within the 180 days). This a contrario
  reading of st. 1 rests on st. 2, which gives the case after the deadline its own, different, procedure.
* "na način propisan članom 50. Zakona" in čl. 101 st. 3 is read as the manner of filing (čl. 50 st. 3 and 4: the
  same forms, marked as amended, with the reasons), not as the law's time limit: the Pravilnik sets its own time
  ("u bilo kojem razdoblju do 30. rujna") in the same sentence. Read the other way (the 30 September cap on top of
  the law's 180 days), there would be no conflict; that is the doubt of this finding. The clause is not a
  'yields' clause ("ako zakonom nije drugačije određeno"), so `yields` stays unset.

**Days.** A day is the day of the year of the filings (1 January = 1), in the year after the tax year, both
filings in that year (a restriction of the situation type, for both norms). "u roku 180 dana od dana podnošenja"
is read with the day of the first return not counted: the last day is the first day + 180. 30 September is day
273, or 274 in a leap year.

**The witness.** A company whose tax period is the calendar year files its 2024 return on 31 March 2025 (day 90)
and finds an error; on 29 September 2025 (day 272, 182 days later) it files an amended return itself. The
Pravilnik allows that (before 30 September), the law's 180 days ended on 27 September (day 270), after which it may
only notify the Tax Administration.
-/

namespace BihLaw.Findings.Bih0468CrossCheck

open BihLaw

/-- An amended profit tax return. -/
structure Situation where
  /-- an obveznik poreza na dobit of the Federation (čl. 3) -/
  taxpayer : Bool
  /-- its tax period is the calendar year (Pravilnik čl. 101 st. 1) -/
  calendarYearPeriod : Bool
  /-- it filed its first tax return under čl. 49 -/
  firstReturnFiled : Bool
  /-- the amendment corrects an error or supplements data of that return (čl. 50 st. 1) -/
  correctionOrSupplement : Bool
  /-- day of the year the first return was filed -/
  firstDay : Nat
  /-- day of the year the amended return is filed -/
  amendDay : Nat
  /-- the year of the filings is a leap year -/
  leapYear : Bool

/-- What the taxpayer does. -/
structure Conduct where
  /-- it files the amended return itself (rather than only notifying the Tax Administration) -/
  selfFiles : Bool

/-- 30 September as a day of the year. -/
def sep30 (s : Situation) : Nat := if s.leapYear then 274 else 273

def zpd (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- Zakon o porezu na dobit čl. 50 st. 1 and 2: "Porezni obveznik može sam podnijeti izmijenjenu poreznu prijavu
iz člana 49. ovog zakona u roku 180 dana od dana podnošenja prve porezne prijave u slučaju ispravljanja greške ili
dopune podataka …" / "Ako je porezni obveznik nakon isteka roka iz stava (1) ovog člana uočio potrebu izmjene
porezne prijave, o tome obavještava nadležnu organizacionu jedinicu Porezne uprave." Conditions: a taxpayer that
filed its first return and amends it to correct an error or supplement data. Lawful: self-filing only within 180
days of the first return. -/
def lawAmendment : Duty Situation Conduct :=
  { source := zpd "čl. 50 st. 1; čl. 50 st. 2"
    applies := fun s => s.taxpayer = true ∧ s.firstReturnFiled = true ∧ s.correctionOrSupplement = true ∧
      s.firstDay ≤ s.amendDay
    compliant := fun s c => c.selfFiles = true → s.amendDay ≤ s.firstDay + 180 }

/-- Pravilnik čl. 101 st. 3 (first branch, with st. 1): "Izmijenjenu prijavu poreza na dobit porezni obveznik
dostavlja u bilo kojem razdoblju do 30. rujna … na način propisan članom 50. Zakona." Conditions: a taxpayer whose
tax period is the calendar year, that filed its return, filing the amended return by 30 September. -/
def bylawAmendment : Permission Situation Conduct :=
  { source := pravilnik "čl. 101 st. 3"
    applies := fun s => s.taxpayer = true ∧ s.calendarYearPeriod = true ∧ s.firstReturnFiled = true ∧
      s.amendDay ≤ sep30 s
    allows := fun _ c => c.selfFiles = true }

def a : Norm Situation Conduct := bylawAmendment.toNorm
def b : Norm Situation Conduct := lawAmendment.toNorm

/-- First return on 31 March 2025 (day 90), amended return filed by the company itself on 29 September 2025
(day 272), to correct an error. -/
def witness : Situation :=
  { taxpayer := true, calendarYearPeriod := true, firstReturnFiled := true, correctionOrSupplement := true,
    firstDay := 90, amendDay := 272, leapYear := false }

theorem collision : PermissionConflict bylawAmendment lawAmendment :=
  ⟨witness, ⟨true⟩, by simp [bylawAmendment, witness, sep30], by simp [lawAmendment, witness], rfl,
    by simp [lawAmendment, witness]⟩

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- In the witness the Pravilnik allows the company to file the amended return itself and the law, its 180 days
over, does not; a bylaw against its law, neither yielding: no reconciling rule decides it. -/
theorem conflict : GenuineConflict a b := by
  obtain ⟨s, hc⟩ := (permissionConflict_iff _ _).mp collision
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0468CrossCheck
