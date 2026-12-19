import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0593 (rejected): the annual contribution data by the end of January (Zakon o doprinosima čl. 11 st. 3) and the GIP-1022 to the employee by the end of February (Pravilnik o primjeni Zakona o porezu na dohodak čl. 33 st. 2)

Zakon o doprinosima (Službene novine Federacije BiH 35/98 … 33/25; the unofficial consolidation in `corpus/`, corrected
to the official texts in MH-665), čl. 11 st. 3: "Isplatilac, odnosno obveznik plaćanja doprinosa dužan je podatke o
uplaćenim doprinosima, uplaćenom porezu na dohodak i isplaćenoj plaći, odnosno primanju za svakog obveznika dostaviti
obvezniku doprinosa i nadležnoj jedinici Porezne uprave do kraja januara tekuće godine za proteklu godinu."
Pravilnik o primjeni Zakona o porezu na dohodak (Službene novine Federacije BiH 48/21 … 62/26), čl. 33 st. 1: the
employer delivers the GIP-1022 to the employee and the Tax Administration after the tax period; st. 2: "Zaposleniku
se uručuje Obrazac GIP-1022 najkasnije do kraja februara tekuće godine, za prethodnu godinu."; st. 5 tač. c: the form
holds the income paid, the contributions from the salary and the tax, month by month and for the year.

**The question the candidate left open**: are these two duties, the data in any document by the end of January and
the form by the end of February, or is the form the way the čl. 11 st. 3 data reach the employee, its deadline a
permission to deliver them until the end of February (as BIH-0571 read a profit tax rulebook's '31. marta')?

**Two duties (`Reading.separate`), the reading this module takes:**
* The rulebook sets out what it regulates (čl. 1 st. 1: "Ovim pravilnikom detaljnije se propisuje primjena odredaba
  Zakona o porezu na dohodak …, oblik i način popunjavanja poreznih prijava i drugih evidencija …"): the income tax
  law, not the Zakon o doprinosima. Where it carries out a provision of the Zakon o doprinosima it says so (čl. 29
  st. 4: the payslips "koje je poslodavac odnosno isplatilac plaća i drugih primanja dužan da dostavi zaposleniku,
  shodno članu 11. stav (2) Zakona o doprinosima"); čl. 33 cites no provision of that law.
* The form's date is the income tax law's: Zakon o porezu na dohodak čl. 28 st. 3, "Poslodavac je dužan do kraja
  februara tekuće godine svom zaposleniku izdati potvrdu o ukupno isplaćenim plaćama i drugim ličnim primanjima, kao i
  podacima o izvršenim poreznim odbicima u prethodnoj kalendarskoj godini." The GIP-1022 is that certificate ("Godišnji
  izvještaj o ukupno isplaćenim plaćama i drugim ličnim primanjima"), with contribution data added to it.
* The form does not carry all the data čl. 11 st. 3 asks for. The law makes the employer calculate and pay
  contributions on a salary due and not paid (čl. 11 st. 5 and 6), and čl. 11 st. 3 asks for the data "o uplaćenim
  doprinosima"; the rulebook keeps exactly those out of the form (čl. 33 st. 6: "U ovaj obrazac se ne unose podaci o
  plaćenim doprinosima koji su obračunati na plaću koja nije isplaćena."). A form that by its own rules leaves out
  part of the data cannot be the way the law's duty is met, so its date cannot be the date of that duty.
* So čl. 33 st. 2 permits handing over the form until the end of February and lifts nothing of čl. 11 st. 3: the
  employer that delivers the data by the end of January (in the form itself, handed over in January, or in another
  statement) honours both, as in BIH-0088 (two dates, the earlier honours both). `not_genuine`.

**The form as the vehicle (`Reading.formIsVehicle`)**: the data reach the employee only in the form, and its deadline
is a permission. Then the rulebook allows the form, and with it the data, on 20 February, which the law forbids:
`conflict_formIsVehicle` (a bylaw against its law, neither yields). The finding is rejected because the text does not
support this reading (above), not because the collision would be settled.

Modelling choices: days counted from 1 January of the 'tekuća godina' (1 January is day 1; 31 January day 31; the last
day of February day 59, or 60 in a leap year). Conduct: the day the GIP-1022 is handed to the employee, and the first
day the employee holds the čl. 11 st. 3 data in any document; the form carries the data it holds, so in a real
conduct the second is no later than the first where the form holds them all. The Tax Administration's copies are left
out: čl. 33 gives the Tax Administration's copy of the form no date (st. 3 and 4 only say how it is sent).
-/

namespace BihLaw.Findings.Bih0593

open BihLaw

/-- An employer and one employee after the end of a calendar year. -/
structure Year where
  /-- the employer pays salaries in the Federation and pays the contributions on them ("Isplatilac, odnosno obveznik
  plaćanja doprinosa", čl. 11 st. 1 and 3; "poslodavac", rulebook čl. 33 st. 1) -/
  employer : Bool
  /-- the employee was paid a salary in the past year and is a payer of contributions from it (čl. 4 st. 2 tač. 1,
  čl. 5 st. 1 al. 1: "za svakog obveznika"; the rulebook's "zaposlenik", "Po isteku poreznog perioda") -/
  employeePaid : Bool
  /-- February of the current year has 29 days -/
  leap : Bool
  deriving Repr

/-- What the employer does: the day (from 1 January) it hands over the GIP-1022, and the first day the employee holds
the čl. 11 st. 3 data for the past year in any document (the form among them). -/
structure Delivery where
  formDay : Nat
  dataDay : Nat
  deriving Repr

/-- The day number of the last day of February. -/
def lastFeb (s : Year) : Nat := 59 + (if s.leap then 1 else 0)

theorem le_lastFeb (s : Year) : 59 ≤ lastFeb s := Nat.le_add_right _ _

/-- The two readings of how the rulebook's form relates to the law's data. -/
inductive Reading where
  /-- two duties: the data in any document by the end of January, the form by the end of February -/
  | separate
  /-- the data reach the employee only in the form, whose deadline is a permission -/
  | formIsVehicle
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o doprinosima",
    gazette := "Službene novine Federacije BiH 35/98, 54/00, 16/01, 37/01, 1/02, 17/06, 14/08, 91/15, 104/16, 34/18, 99/19, 4/21, 6/23, 33/25",
    article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o primjeni Zakona o porezu na dohodak",
    gazette := "Službene novine Federacije BiH 48/21, 77/21, 20/22, 57/22, 5/23, 85/23, 97/23, 36/24, 57/24, 101/24, 11/25, 22/25, 33/25, 43/25, 60/25, 9/26, 12/26, 62/26",
    article }

/-- Both norms govern an employer and an employee paid in the past year. -/
def governs (s : Year) : Prop := s.employer = true ∧ s.employeePaid = true

/-- When the employee holds the law's data: on the separate reading, the first day they hold them in any document; on
the other reading, the day the form is handed over (the only way they arrive). -/
def dataArrive : Reading → Delivery → Nat
  | .separate, c => c.dataDay
  | .formIsVehicle, c => c.formDay

/-- Zakon o doprinosima čl. 11 st. 3 (quoted above), as owed to the employee.

Conditions encoded: the addressee pays salaries and the contributions on them; the employee is a payer of
contributions paid a salary in the past year. Compliant: the employee holds the data by 31 January (day 31). -/
def lawAt (r : Reading) : Norm Year Delivery :=
  { source := lawSrc "čl. 11 st. 3"
    scope := governs
    deontic := .duty fun _ c => dataArrive r c ≤ 31 }

/-- Rulebook čl. 33 st. 1 and 2 on the separate reading, as the duty st. 2 states ("najkasnije do kraja februara"):
the form handed to the employee by the last day of February. The permission its ceiling implies (handing over the
form on any day up to then) is about the form; on this reading it allows nothing about the law's data. -/
def rulebookSeparate : Norm Year Delivery :=
  { source := rulebookSrc "čl. 33 st. 2"
    scope := governs
    deontic := .duty fun s c => c.formDay ≤ lastFeb s }

/-- Rulebook čl. 33 st. 2 on the other reading: a permission to hand over the form, and with it the data, on any day
up to the last day of February. -/
def rulebookVehicle : Norm Year Delivery :=
  { source := rulebookSrc "čl. 33 st. 2"
    scope := governs
    deontic := .permission fun s c => c.formDay ≤ lastFeb s }

/-- On the separate reading the two duties never collide: in every situation, handing over the form with all the data
on 20 January meets both. -/
theorem no_collision (s : Year) : ¬ Collide rulebookSeparate (lawAt .separate) s := by
  rintro ⟨_, _, h⟩
  exact h ⟨20, 20⟩ ⟨Nat.le_trans (by decide) (le_lastFeb s), show 20 ≤ 31 by decide⟩

/-- The theorem the rejection names: on the separate reading there is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict rulebookSeparate (lawAt .separate) :=
  fun ⟨s, hc, _⟩ => no_collision s hc

/-- A situation both govern: an employer and an employee paid a salary in 2026; 2027 is not a leap year. -/
def witness : Year := { employer := true, employeePaid := true, leap := false }

/-- On the other reading, the form handed over on 20 February 2027 (day 51) is allowed by the rulebook and late under
the law, a bylaw against its law with neither yielding. Shown so that the reader sees what the rejection rests on. -/
theorem conflict_formIsVehicle : GenuineConflict rulebookVehicle (lawAt .formIsVehicle) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨⟨51, 51⟩, by decide, by decide⟩⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0593
