import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2557 (rejected): change of the data of an insured person who is not an employee: application on the day of the change (FBiH rulebook on applications for entry in the unified system of contributions čl. 17 st. 2) and within seven days of it (FBiH law on the unified system čl. 14 st. 2)

Formalized in MH-1898. Rulebook ("R"): Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa
(73/09 to 86/26). Law ("L"): Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (42/09, 109/12, 86/15, 30/16, 96/21).

* R čl. 17 st. 2: 'Promjena podataka u Jedinstvenom sistemu vrši se na osnovu prijave za promjenu podataka (JS3100) koja se podnosi nadležnoj ispostavi Porezne
  uprave sa danom nastanka promjene'.
* L čl. 14 st. 2: 'Obveznik uplate doprinosa Poreznoj upravi podnosi prijavu iz čl. 12. i 13. ovog zakona, osim prijava za upis iz stava 1. ovog člana u roku sedam
  dana od dana nastanka promjene.' St. 1 has the same day as R for employees.
* L čl. 16: 'Postupak podnošenja prijave za upis i promjene upisa u Jedinstveni sistem, način i rokove dostavljanja ličnih podataka … uredit će se posebnim propisom
  koji donosi Ministar.'

**Two last days for one duty.** Both articles oblige the payer to file. An application on the day of the change meets both (`no_collision`). A period for performing a duty is
no leave to use all of it against a shorter one (BIH-0133, BIH-0845, BIH-1700); L does not say that the payer may wait, and its čl. 16 leaves the Minister 'rokove
dostavljanja ličnih podataka', which are among the data of R čl. 17 st. 1.

**The reading not taken** (`conflict_if_permission`): were the seven days a time the law grants, the rulebook would cut it short.
-/

namespace BihLaw.Findings.Bih2557

open BihLaw BihLaw.Patterns

/-- A change in the data of an insured person entered in the unified system. The conduct is the day of the application, counted from the day of the change (day 0). -/
structure Change where
  /-- The insured person is an employee (L čl. 14 st. 1 then has its own rule). -/
  employee : Bool
  deriving Repr

/-- R čl. 17 st. 2 (quoted above). Condition: a change in the reported data of an insured person (every situation here). -/
def sameDay : Norm Change (Qty .calendarDay) :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
        article := "čl. 17 st. 2" }
    scope := fun _ => True
    deontic := atMost fun _ => days 0 }

/-- L čl. 14 st. 2 with čl. 12 tač. 4 (quoted above). Condition: not a change in the insurance of an employee, which st. 1 regulates. -/
def withinSevenDays : Norm Change (Qty .calendarDay) :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 14 st. 2" }
    scope := fun s => s.employee = false
    deontic := atMost fun _ => days 7 }

/-- An application on the day of the change is in time under both. -/
theorem no_collision (s : Change) : ¬ Collide withinSevenDays sameDay s :=
  fun h => h.2.2 (days 0) ⟨Nat.zero_le 7, Nat.le_refl 0⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict withinSevenDays sameDay :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- L čl. 14 st. 2 under the reading **not** taken: leave to file up to the seventh day. -/
def maySevenDays : Norm Change (Qty .calendarDay) :=
  { withinSevenDays with deontic := mayUpTo fun _ => days 7 }

/-- Under that reading a pension institute that reports a pensioner's new surname on the third day is in time by the law and late by the rulebook. -/
theorem conflict_if_permission : GenuineConflict maySevenDays sameDay :=
  ⟨⟨false⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, clash_mayUpTo_atMost (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2557
