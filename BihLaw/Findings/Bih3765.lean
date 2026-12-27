import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3765 (rejected): early election of the National Assembly of Republika Srpska: within 90 days (Izborni zakon BiH čl. 14.3 st. 2) vs within 60 days (Ustav Republike Srpske čl. 72 st. 5)

Formalized in MH-2480.

* Izborni zakon čl. 14.3 st. 2: 'Prijevremeni izbori bit će održani u roku od 90 dana od dana raspuštanja izabranog organa, odnosno prestanka mandata u skladu s ustavom i
  zakonom.' St. 3: 'Od dana raspisivanja prijevremenih izbora do dana održavanja izbora ne može proći manje od 30 ni više od 90 dana.' St. 1: the Commission calls them
  'ako je neki izabrani organ raspušten, odnosno ako mu prestane mandat'.
* Ustav RS čl. 72 st. 5: 'izbori za novu Narodnu skupštinu moraju se održati u roku od 60 dana od dana donošenja odluke o skraćivanju mandata.'

**Why it is no defect.** Both texts order that the election be held by a last day. An election called in the first 30 days and held between the 30th and the 60th day keeps both
(`no_collision`). 'Bit će održani u roku od 90 dana' is a period for performing a duty and no permission to use all of it against a shorter one (as BIH-1700; for this same paragraph BIH-2295). An inference: the law has no
sentence that the Commission may take the 90 days whatever another rule says. St. 1 and 6 let the Commission fix the day and the periods; they do not say that a shorter last day does not bind it.

**The day the term ends.** The Constitution counts from the decision, the state law from the end of the term. The candidate's case is a term that ends with the decision, and the Constitution ties the
consequences to the shortening itself (čl. 72 st. 6, 9: 'Skraćivanjem mandata … prestaje i mandat Vlade', 'i mandat Vijeća naroda'). If the Assembly could decide today that its term ends more than 30 days from now, and if the
Commission could call the election only once the term has ended, no day would meet both (`conflict_if_end_deferred`). Both premises are readings the texts do not state.
-/

namespace BihLaw.Findings.Bih3765

/-- A provision of the Constitution of Republika Srpska. -/
def constitution (article : String) : Source :=
  { jurisdiction := .rs, rank := .constitution, act := "Ustav Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 21/92 – prečišćeni tekst, 28/94, 8/96, 13/96, 15/96, 16/96, 21/96, 21/02, 26/02, 30/02, 31/02, 69/02, 31/03, 98/03, 115/05, 117/05",
    article }

/-- A provision of the state election law. -/
def election (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article }

/-- The Assembly shortens its term. Days are counted from the decision. -/
structure Shortening where
  /-- the day on which the term ends -/
  termEnds : Nat
  deriving Repr, DecidableEq

/-- The day the election is called and the day it is held. -/
structure Election where
  called : Nat
  held : Nat
  deriving Repr, DecidableEq

/-- What čl. 14.3 st. 1 to 3 ask: called once the term has ended, held 30 to 90 days after the call and at most 90 days after the end. -/
def stateTimes (s : Shortening) (c : Election) : Prop :=
  s.termEnds ≤ c.called ∧ c.called + 30 ≤ c.held ∧ c.held ≤ c.called + 90 ∧ c.held ≤ s.termEnds + 90

/-- Izborni zakon čl. 14.3 st. 2 with st. 1 and 3 (quoted above). Condition: the term ends with the decision, the candidate's case. -/
def ninetyDays : Norm Shortening Election :=
  { source := election "čl. 14.3 st. 2, 3"
    scope := fun s => s.termEnds = 0
    deontic := .duty stateTimes }

/-- Ustav RS čl. 72 st. 5 (quoted above). Condition: the Assembly has shortened its term, which the situation type holds. -/
def sixtyDays : Norm Shortening Election :=
  { source := constitution "čl. 72 st. 5"
    scope := fun _ => True
    deontic := .duty fun _ c => c.held ≤ 60 }

/-- Called at once and held on the 45th day, the election keeps both. -/
theorem no_collision (s : Shortening) : ¬ Collide ninetyDays sixtyDays s := by
  intro ⟨h1, _, h⟩
  have h0 : s.termEnds = 0 := h1.1
  refine h ⟨0, 45⟩ ⟨?_, (by decide : (45 : Nat) ≤ 60)⟩
  show s.termEnds ≤ 0 ∧ 0 + 30 ≤ 45 ∧ 45 ≤ 0 + 90 ∧ 45 ≤ s.termEnds + 90
  omega

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict ninetyDays sixtyDays :=
  fun ⟨s, h⟩ => no_collision s h.1

/-- The state rule on the reading **not** taken: the Commission is free to choose any day up to the 90th. -/
def ninetyDaysAsPermission : Norm Shortening Election :=
  { ninetyDays with deontic := .permission stateTimes }

/-- Control: then an election on the 80th day is allowed by the one and late under the other. -/
theorem conflict_if_permission : GenuineConflict ninetyDaysAsPermission sixtyDays :=
  ⟨⟨0⟩, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
      ⟨20, 80⟩, by show 0 ≤ 20 ∧ 20 + 30 ≤ 80 ∧ 80 ≤ 20 + 90 ∧ 80 ≤ 0 + 90; decide, by show ¬ 80 ≤ 60; decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The state rule for a term that may end on any later day. -/
def ninetyDaysAnyEnd : Norm Shortening Election :=
  { ninetyDays with scope := fun _ => True }

/-- Control: a term that ends 40 days after the decision, with an election called only then, leaves no day by the 60th. -/
theorem conflict_if_end_deferred : GenuineConflict ninetyDaysAnyEnd sixtyDays := by
  refine ⟨⟨40⟩, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl trivial, ?_⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1 : 40 ≤ c.called ∧ c.called + 30 ≤ c.held ∧ c.held ≤ c.called + 90 ∧ c.held ≤ 40 + 90 := h1
  have h2 : c.held ≤ 60 := h2
  omega

end BihLaw.Findings.Bih3765
