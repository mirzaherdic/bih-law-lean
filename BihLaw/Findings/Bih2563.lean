import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2563: deregistration after a pension or a social benefit has ended: seven days from the dispatch, issue or finality of the decision (FBiH rulebook on applications for entry in the unified system of contributions čl. 22 st. 3, 24) vs seven days from the day the change arose (FBiH law on the unified system čl. 14 st. 2)

Formalized in MH-1898. Rulebook ("R"): Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa
(73/09 to 86/26). Law ("L"): Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa (42/09, 109/12, 86/15, 30/16, 96/21).

* R čl. 22 st. 3: 'Odjava osiguranja dostavlja se u roku sedam dana od dana otpreme rješenja o prestanku prava na mirovinu, odnosno prestanku prava na isplatu penzije.'
* R čl. 24 st. 1 and 2 (benefit recipients; pupils and students): 'u roku od sedam dana od dana donošenja rješenja'.
* R čl. 24 st. 3 (parent-carers): 'u roku od sedam dana od dana pravosnažnosti rješenja o prestanku prava na naknadu i uplatu pripadajućih doprinosa'.
* L čl. 14 st. 2: 'Obveznik uplate doprinosa Poreznoj upravi podnosi prijavu iz čl. 12. i 13. ovog zakona, osim prijava za upis iz stava 1. ovog člana u roku sedam
  dana od dana nastanka promjene.' Čl. 12 tač. 3: 'odjava osiguranja'.
* Zakon o penzijskom i invalidskom osiguranju (13/18 to 6/26) čl. 119 st. 2: the rights 'prestaju od dana prestanka postojanja uslova za ostvarivanje prava'.

**Two readings of 'nastanak promjene'** (`Reading`). `event`: the day the right ends. It is the ordinary meaning; L tells a change from its being established (čl. 21 tač. 1 'ako … nadležni organ
utvrdi promjenu podataka'), and a pension ends by law on the day its conditions cease. `decision`: the day the decision establishing the end is made, for which speaks that the payer may learn
of the end only then. A decision is dispatched, and becomes final, on a later day than it is made or on the same one; whenever later, the rulebook's last day is after the law's **on both readings**
(`conflict`, `conflict_parent_carer`). For čl. 24 st. 1 and 2 the two agree on the second reading (`conflict_benefit`, `no_collision_benefit_on_decision`).

**A later last day in the bylaw.** The rulebook tells the payer until when a deregistration is in time, so it allows filing on its last day, when the law has it late (as in BIH-0571; `mayUpTo`).
This is not two limits of which the stricter meets both, as where the bylaw's limit is the shorter one (BIH-2557): there the law is kept by whoever follows the bylaw, here it is broken.
L čl. 16 leaves the Minister the procedure and the 'rokove dostavljanja ličnih podataka', not another limit for the applications of čl. 14, and no clause of L yields.

The payer is the federal pension institute for pensioners (Zakon o zdravstvenom osiguranju čl. 86 st. 1 tač. 2) and the body of the canton or the social work centre for the others (tač. 7a, 8, 13).
-/

namespace BihLaw.Findings.Bih2563

open BihLaw BihLaw.Patterns

/-- Whose insurance ended. -/
inductive Person where
  /-- R čl. 22: a pensioner -/
  | pensioner
  /-- R čl. 24 st. 1 and 2: a benefit recipient, pupil or student -/
  | benefit
  /-- R čl. 24 st. 3: a parent-carer -/
  | parentCarer
  deriving Repr, DecidableEq

/-- A right that ended and the decision on its end. All days are counted from one calendar day (day 0). -/
structure Ending where
  person : Person
  /-- the day the right ended -/
  ended : Nat
  /-- the day the decision was made -/
  decided : Nat
  /-- the day the decision was dispatched -/
  dispatched : Nat
  /-- the day the decision became 'pravosnažno' -/
  final : Nat
  deriving Repr

/-- What starts the law's seven days. -/
inductive Reading where
  /-- 'nastanak promjene' is the end of the right -/
  | event
  /-- 'nastanak promjene' is the decision that establishes it -/
  | decision
  deriving Repr, DecidableEq

def changeDay : Reading → Ending → Nat
  | .event, s => s.ended
  | .decision, s => s.decided

def rulebookSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o podnošenju prijava za upis i promjene upisa u Jedinstveni sistem registracije, kontrole i naplate doprinosa",
    gazette := "Službene novine Federacije BiH 73/09, 38/10, 77/10, 9/11, 1/13, 83/14, 1/15, 48/16, 25/17, 53/19, 93/19, 105/21, 20/22, 77/23, 86/26",
    article }

/-- L čl. 14 st. 2 with čl. 12 tač. 3 (quoted above). Condition: the deregistration of an insured person who is not an employee (every situation here). The conduct is the day it is filed. -/
def sevenDaysFromChange (r : Reading) : Norm Ending (Qty .calendarDay) :=
  { source :=
      { jurisdiction := .fbih, rank := .law, act := "Zakon o Jedinstvenom sistemu registracije, kontrole i naplate doprinosa",
        gazette := "Službene novine Federacije BiH 42/09, 109/12, 86/15, 30/16, 96/21", article := "čl. 14 st. 2" }
    scope := fun _ => True
    deontic := atMost fun s => days (changeDay r s + 7) }

/-- R čl. 22 st. 3 (quoted above). Condition: a pensioner. Allowed: filing up to the seventh day after the dispatch. -/
def sevenDaysFromDispatch : Norm Ending (Qty .calendarDay) :=
  { source := rulebookSource "čl. 22 st. 3"
    scope := fun s => s.person = .pensioner
    deontic := mayUpTo fun s => days (s.dispatched + 7) }

/-- R čl. 24 st. 3 (quoted above). Condition: a parent-carer. Allowed: filing up to the seventh day after finality. -/
def sevenDaysFromFinality : Norm Ending (Qty .calendarDay) :=
  { source := rulebookSource "čl. 24 st. 3"
    scope := fun s => s.person = .parentCarer
    deontic := mayUpTo fun s => days (s.final + 7) }

/-- R čl. 24 st. 1 and 2 (quoted above). Condition: a benefit recipient, pupil or student. Allowed: filing up to the seventh day after the decision is made. -/
def sevenDaysFromDecision : Norm Ending (Qty .calendarDay) :=
  { source := rulebookSource "čl. 24 st. 1 i 2"
    scope := fun s => s.person = .benefit
    deontic := mayUpTo fun s => days (s.decided + 7) }

/-- Every pensioner whose decision was dispatched later than the change arose. -/
theorem collide_of_later (r : Reading) (s : Ending) (hp : s.person = .pensioner) (h : changeDay r s < s.dispatched) :
    Collide sevenDaysFromDispatch (sevenDaysFromChange r) s :=
  ⟨Norm.applies_of_no_exceptions rfl hp, Norm.applies_of_no_exceptions rfl trivial, clash_mayUpTo_atMost (Nat.add_lt_add_right h 7)⟩

/-- A survivor's pension: the conditions cease on 1 June (day 1), the decision is made on 10 June and dispatched on 20 June. -/
def witness : Ending := { person := .pensioner, ended := 1, decided := 10, dispatched := 20, final := 40 }

/-- A survivor's pension ends on 1 June, the decision on it is made on 10 June and dispatched on 20 June. The rulebook lets the pension institute deregister the person until 27 June. The law's
seven days end on 8 June, or on 17 June if the decision is the change. A bylaw against its law, neither yielding: genuine on both readings. -/
theorem conflict (r : Reading) : GenuineConflict sevenDaysFromDispatch (sevenDaysFromChange r) :=
  ⟨witness, collide_of_later r witness rfl (by cases r <;> decide), unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same for a parent-carer, whose decision becomes final after it is made: also genuine on both readings. -/
theorem conflict_parent_carer (r : Reading) : GenuineConflict sevenDaysFromFinality (sevenDaysFromChange r) :=
  ⟨{ witness with person := .parentCarer },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, clash_mayUpTo_atMost (by cases r <;> decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- For benefit recipients, pupils and students: genuine where the change is the end of the right. -/
theorem conflict_benefit : GenuineConflict sevenDaysFromDecision (sevenDaysFromChange .event) :=
  ⟨{ witness with person := .benefit },
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, clash_mayUpTo_atMost (by decide)⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Control: where the change is the decision, čl. 24 st. 1 and 2 have the law's own limit. -/
theorem no_collision_benefit_on_decision (s : Ending) : ¬ Collide sevenDaysFromDecision (sevenDaysFromChange .decision) s :=
  fun h => not_clash_mayUpTo_atMost (Nat.le_refl _) h.2.2

/-- Control: a pensioner's decision dispatched on the day the change arose gives the law's limit. -/
theorem no_collision_same_day (r : Reading) (s : Ending) (h : s.dispatched = changeDay r s) : ¬ Collide sevenDaysFromDispatch (sevenDaysFromChange r) s :=
  by
  intro hc
  have h₇ : s.dispatched + 7 ≤ changeDay r s + 7 := Nat.le_of_eq (by rw [h])
  exact not_clash_mayUpTo_atMost (hp := fun s => days (s.dispatched + 7)) (hd := fun s => days (changeDay r s + 7)) h₇ hc.2.2

end BihLaw.Findings.Bih2563
