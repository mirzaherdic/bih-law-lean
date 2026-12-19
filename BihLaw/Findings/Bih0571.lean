import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-0571: profit tax return of a calendar-year taxpayer: 'u roku 30 dana po isteku roka propisanog za podnošenje godišnjih finansijskih izvještaja' (FBiH Zakon o porezu na dobit čl. 49 st. 1, with Zakon o računovodstvu i reviziji u FBiH čl. 44 st. 1: the last day of February) vs 'do 31. marta' (Pravilnik o primjeni Zakona o porezu na dobit čl. 101 st. 1)

Zakon o porezu na dobit (Službene novine Federacije BiH 15/16, 15/20; the consolidated text in `corpus/`), Zakon o
računovodstvu i reviziji u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 15/21, no amendments) and
the Federal Minister of Finance's Pravilnik o primjeni Zakona o porezu na dobit (Službene novine Federacije BiH 88/16,
11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26; the Tax Administration's unofficial
consolidation dated 3 June 2026), made under law čl. 60 st. 1 ('oblik, sadržaj, načine i rokove dostavljanja obrazaca
poreznih prijava'). Formalized in MH-620.

Law čl. 49 st. 1: 'Porezni obveznici dužni su pravilno i tačno popunjenu poreznu prijavu podnijeti nadležnoj
organizacionoj jedinici Porezne uprave u roku 30 dana po isteku roka propisanog za podnošenje godišnjih finansijskih
izvještaja.' Accounting law čl. 44 st. 1: 'Finansijski izvještaji iz člana 37. ovog zakona … predaju se FIA-i,
najkasnije do posljednjeg dana februara tekuće godine za prethodnu godinu.' Rulebook čl. 101 st. 1: 'Porezni obveznik
čije je porezno razdoblje kalendarska godina, prijavu poreza na dobit iz čl. 102., 103., 104., 105. i 106. ovog
Pravilnika podnosi Poreznoj upravi do 31. marta odnosno do zadnjeg radnog dana u ožujku tekuće za prethodnu godinu.'

Modelling choices.
* Situation: a profit taxpayer that is a legal person keeping its books under the accounting law, whose tax period is
  the calendar year (law čl. 47 st. 1; none of the cases of st. 2) and whose business year is the calendar year
  (accounting law čl. 36 st. 1), with no status change, liquidation or bankruptcy in the year (čl. 36 st. 3–6) and not
  exempt from filing statements (čl. 44 st. 8), filing its return for the previous year. Its annual statements are due
  under čl. 44 st. 1. Conduct: the day it files, counted in calendar days from 1 January of the filing year
  (1 January is day 1).
* 'rok propisan za podnošenje godišnjih finansijskih izvještaja' is read as the period of accounting law čl. 44 st. 1.
  Čl. 44 st. 7 ('Pravno lice koje sastavlja finansijske izvještaje, u skladu sa članom 36. ovog zakona dužno je … u roku
  60 dana od dana nastanka statusne promjene, pokretanja postupka likvidacije ili otvaranja stečaja, a za ostale
  poslovne godine u roku od 120 dana od dana isteka poslovne godine') is read as the rule for the legal persons of
  čl. 36 st. 3–6. The other reading (every legal person, 120 days) moves the law's limit to the end of May and the
  collision turns the other way: `collides_on_120_day_reading`.
* The 30 days run from the day after the period ends: the last day of February is the day of the event, not counted
  (Zakon o upravnom postupku čl. 98 st. 2, and the ordinary meaning of 'po isteku'), so day 1 is 1 March and day 30 is
  30 March, in a leap year and in another year alike. Counting the last day of February as day 1 ends the period on
  29 March and widens the collision.
* Moving the end of a period that falls on a non-working day (ZUP čl. 99 st. 2), if it reaches these periods, is not
  modelled: both norms are restricted alike to years in which the last day of February and 30 March are working days.
* Rulebook: 'do 31. marta odnosno do zadnjeg radnog dana u ožujku' is read as 31 March, or the last working day of
  March where 31 March is not one. It is a duty with a ceiling, and so allows filing on its last day: modelled as the
  permission `mayUpTo`.
* Bylaw against its law, neither yields (no 'ako zakonom nije drugačije određeno'): `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih0571

open BihLaw BihLaw.Patterns

/-- A profit tax return for the previous year, filed in the 'tekuća godina'. -/
structure Filing where
  /-- A profit taxpayer whose tax period is the calendar year (law čl. 47 st. 1; rulebook čl. 101 st. 1
  'čije je porezno razdoblje kalendarska godina'). -/
  calendarTaxPeriod : Bool
  /-- A legal person whose annual financial statements are due under accounting law čl. 44 st. 1: calendar business
  year (čl. 36 st. 1), no status change, liquidation or bankruptcy (čl. 36 st. 3–6, čl. 44 st. 7), not exempt (čl. 44
  st. 8). -/
  statementsUnder44 : Bool
  /-- February of the filing year has 29 days. -/
  leap : Bool
  /-- The last day of February is a working day (model restriction, both norms). -/
  lastFebWorking : Bool
  /-- 30 March is a working day (model restriction, both norms). -/
  march30Working : Bool
  /-- 31 March is a working day. -/
  march31Working : Bool
  /-- Day of the month of the last working day of March (31 when 31 March is a working day). -/
  lastWorkingMarch : Nat
  deriving Repr

/-- Day number (from 1 January) of the last day of February: the end of the period of accounting law čl. 44 st. 1. -/
def lastFeb (s : Filing) : Nat := 31 + 28 + (if s.leap then 1 else 0)

/-- The law's limit: the 30th day after the last day of February. -/
def lawLimit (s : Filing) : Qty .calendarDay := ⟨lastFeb s + 30⟩

/-- The rulebook's limit: 31 March, or the last working day of March. -/
def rulebookLimit (s : Filing) : Qty .calendarDay :=
  ⟨lastFeb s + (if s.march31Working then 31 else s.lastWorkingMarch)⟩

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o porezu na dobit",
    gazette := "Službene novine Federacije BiH 15/16, 15/20", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dobit",
    gazette := "Službene novine Federacije BiH 88/16, 11/17, 96/17, 94/19, 87/20, 33/22, 36/24, 84/24, 101/24, 43/25, 75/25, 39/26",
    article }

/-- The model restriction both norms share: a calendar-year taxpayer whose statements are due under čl. 44 st. 1, in a
year in which the last day of February and 30 March are working days. -/
def modelled (s : Filing) : Prop :=
  s.calendarTaxPeriod = true ∧ s.statementsUnder44 = true ∧ s.lastFebWorking = true ∧ s.march30Working = true

/-- Law čl. 49 st. 1: "Porezni obveznici dužni su pravilno i tačno popunjenu poreznu prijavu podnijeti nadležnoj
organizacionoj jedinici Porezne uprave u roku 30 dana po isteku roka propisanog za podnošenje godišnjih finansijskih
izvještaja." With accounting law čl. 44 st. 1: "… predaju se FIA-i, najkasnije do posljednjeg dana februara tekuće
godine za prethodnu godinu."

Conditions encoded: a taxpayer (every taxpayer, 'Porezni obveznici'), within the modelled restriction. Compliant:
filing on or before the 30th day after the last day of February. -/
def lawDeadline : Norm Filing (Qty .calendarDay) :=
  { source := lawSrc "čl. 49 st. 1"
    scope := modelled
    deontic := atMost lawLimit }

/-- Rulebook čl. 101 st. 1: "Porezni obveznik čije je porezno razdoblje kalendarska godina, prijavu poreza na dobit
iz čl. 102., 103., 104., 105. i 106. ovog Pravilnika podnosi Poreznoj upravi do 31. marta odnosno do zadnjeg radnog
dana u ožujku tekuće za prethodnu godinu."

Conditions encoded: a taxpayer whose tax period is the calendar year, within the modelled restriction. Allowed: filing
on or before 31 March (or the last working day of March). -/
def rulebookDeadline : Norm Filing (Qty .calendarDay) :=
  { source := rulebookSrc "čl. 101 st. 1"
    scope := modelled
    deontic := mayUpTo rulebookLimit }

/-- Witness: the return for 2027, filed in 2028. 29 February 2028 is a Tuesday, 30 March 2028 a Thursday and
31 March 2028 a Friday, all working days. -/
def witness : Filing :=
  { calendarTaxPeriod := true, statementsUnder44 := true, leap := true, lastFebWorking := true,
    march30Working := true, march31Working := true, lastWorkingMarch := 31 }

example : lawLimit witness = ⟨90⟩ := rfl        -- 30 March 2028
example : rulebookLimit witness = ⟨91⟩ := rfl   -- 31 March 2028

theorem collide : Collide rulebookDeadline lawDeadline witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    clash_mayUpTo_atMost (by decide)⟩

/-- The witness in words: a limited liability company in Sarajevo, tax period and business year the calendar year, no
status change, files its 2027 profit tax return. Its annual statements are due at FIA by Tuesday 29 February 2028
(accounting law čl. 44 st. 1). The law's 30 days run from 1 to 30 March 2028 (a Thursday); the rulebook lets it file
until Friday 31 March 2028. A return filed on 31 March is in time under the rulebook and late under the law. A bylaw
against its law, and neither yields: no reconciling rule decides (*lex superior* names the law). -/
theorem conflict : GenuineConflict rulebookDeadline lawDeadline :=
  ⟨witness, collide, unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Not only 2028: in every modelled year in which 31 March is a working day, leap or not, the law ends on 30 March
and the rulebook on 31 March. -/
theorem collide_every_such_year (s : Filing) (hm : modelled s) (h31 : s.march31Working = true) :
    Collide rulebookDeadline lawDeadline s :=
  ⟨Norm.applies_of_no_exceptions rfl hm, Norm.applies_of_no_exceptions rfl hm,
    clash_mayUpTo_atMost (by simp [lawLimit, rulebookLimit, h31, Qty.lt_def])⟩

/-- Where 31 March is not a working day, the rulebook's limit is the last working day of March, at most 30 March: then
it allows nothing the law forbids. -/
theorem no_collision_if_march31_not_working (s : Filing) (h31 : s.march31Working = false)
    (hlast : s.lastWorkingMarch ≤ 30) : ¬ Collide rulebookDeadline lawDeadline s := by
  rintro ⟨_, _, c, hc, hn⟩
  apply hn
  have : c.val ≤ lastFeb s + s.lastWorkingMarch := by
    have := hc; simp [rulebookLimit, h31] at this; exact this
  show c.val ≤ lastFeb s + 30
  omega

/-! ## The other reading of the accounting law's period (čl. 44 st. 7, 120 days) -/

/-- The law's limit on the reading that every legal person submits its statements 'u roku od 120 dana od dana isteka
poslovne godine' (accounting law čl. 44 st. 7): 120 days from 31 December, then 30 more. -/
def lawLimit120 (_ : Filing) : Qty .calendarDay := ⟨120 + 30⟩

/-- Law čl. 49 st. 1 on that reading, as what it allows: filing up to its last day is lawful. -/
def lawPermission120 : Norm Filing (Qty .calendarDay) :=
  { source := lawSrc "čl. 49 st. 1"
    scope := modelled
    deontic := mayUpTo lawLimit120 }

/-- Rulebook čl. 101 st. 1 as the duty it states: file by 31 March (or the last working day of March). -/
def rulebookDuty : Norm Filing (Qty .calendarDay) :=
  { source := rulebookSrc "čl. 101 st. 1"
    scope := modelled
    deontic := atMost rulebookLimit }

/-- On the 120-day reading the law allows filing until 29 May 2028 (day 150) and the rulebook requires it by 31 March:
a return filed in April is in time under the law and late under the rulebook. The pair still collides, the other way
round, so the finding does not rest on choosing between čl. 44 st. 1 and st. 7, only its direction does. -/
theorem collides_on_120_day_reading : GenuineConflict lawPermission120 rulebookDuty :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, clash_mayUpTo_atMost (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0571
