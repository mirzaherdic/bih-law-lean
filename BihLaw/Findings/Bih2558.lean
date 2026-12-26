import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2558 (rejected): monthly report of contributions paid: on the day of payment or the next (FBiH rulebook on applications for entry in the unified system of contributions čl. 26 st. 2 to 4) and within seven days (FBiH law on the unified system čl. 14 st. 2)

Formalized in MH-1898. Rulebook ("R"): Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa
(73/09 to 86/26). Law ("L"): Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (42/09, 109/12, 86/15, 30/16, 96/21).

* R čl. 26 st. 2 (the pension and employment institutes, JS3300), st. 3 (voluntary insured persons, JS3310), st. 4 (payers for persons insured on other grounds, JS3320):
  'istog, a najkasnije narednog dana od dana uplate doprinosa'.
* L čl. 14 st. 2: 'Obveznik uplate doprinosa Poreznoj upravi podnosi prijavu iz čl. 12. i 13. ovog zakona, osim prijava za upis iz stava 1. ovog člana u roku sedam
  dana od dana nastanka promjene.' Čl. 12 tač. 5: 'mjesečna prijava podataka o doprinosima'; čl. 3 tač. 15 names the three forms.

**Two last days for one duty.** The payment is taken as the 'promjena' that starts the law's seven days, the reading best for the candidate. Both articles then oblige the
payer to report, and a report on the day of payment or the next meets both (`no_collision`). A period for performing a duty is no leave to use all of it against a shorter
one (BIH-0133, BIH-0845, BIH-1700), and nothing in L says the payer may wait. If a payment is no 'promjena', L čl. 14 st. 2 sets no time for the report and there is nothing to compare.

**The reading not taken** (`conflict_if_permission`): the seven days as a time the law grants.
-/

namespace BihLaw.Findings.Bih2558

open BihLaw BihLaw.Patterns

/-- Who reports, and on which form. -/
inductive Payer where
  /-- R čl. 26 st. 2: the federal pension institute or the federal employment institute, JS3300 -/
  | institute
  /-- R čl. 26 st. 3: a voluntary insured person, JS3310 -/
  | voluntary
  /-- R čl. 26 st. 4: a payer for persons insured on other grounds, JS3320 -/
  | otherGrounds
  /-- R čl. 26 st. 1: a payer that reports on wages or as an entrepreneur; the time is left to the income tax and contribution rules -/
  | wages
  deriving Repr, DecidableEq

/-- R čl. 26 st. 2 to 4 (quoted above). Condition: a payer of st. 2 to 4 has paid contributions. The conduct is the day of the report, counted from the payment (day 0). -/
def nextDay : Norm Payer (Qty .calendarDay) :=
  { source :=
      { jurisdiction := .fbih, rank := .bylaw,
        act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
        article := "čl. 26 st. 2 do 4" }
    scope := fun p => p ≠ .wages
    deontic := atMost fun _ => days 1 }

/-- L čl. 14 st. 2 with čl. 12 tač. 5 and čl. 3 tač. 15 (quoted above), the payment taken as the change. -/
def withinSevenDays : Norm Payer (Qty .calendarDay) :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 14 st. 2" }
    scope := fun _ => True
    deontic := atMost fun _ => days 7 }

/-- A report on the day after the payment is in time under both. -/
theorem no_collision (p : Payer) : ¬ Collide withinSevenDays nextDay p :=
  fun h => h.2.2 (days 1) ⟨(by decide : 1 ≤ 7), Nat.le_refl 1⟩

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict withinSevenDays nextDay :=
  fun ⟨p, h⟩ => no_collision p h.1

/-- L čl. 14 st. 2 under the reading **not** taken: leave to report up to the seventh day. -/
def maySevenDays : Norm Payer (Qty .calendarDay) :=
  { withinSevenDays with deontic := mayUpTo fun _ => days 7 }

/-- Under that reading the pension institute that reports on the third day after the payment is in time by the law and late by the rulebook. -/
theorem conflict_if_permission : GenuineConflict maySevenDays nextDay :=
  ⟨.institute,
    ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl (fun h => Payer.noConfusion h),
      clash_mayUpTo_atMost (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2558
