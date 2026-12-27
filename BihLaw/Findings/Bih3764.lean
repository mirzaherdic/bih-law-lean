import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3764: President of Republika Srpska finally sentenced to six months or more in prison: the mandate ends that day (Izborni zakon BiH čl. 1.10 st. 1 tač. 4, st. 2) vs ends early only by resignation or recall (Ustav Republike Srpske čl. 87 st. 1, 83 st. 2)

Formalized in MH-2480.

* Izborni zakon čl. 1.10 st. 1: 'Izabranom članu organa vlasti na svim nivoima prestaje mandat prije isteka vremena na koje je izabran: … 4. danom pravosnažnosti sudske presude
  kojom je osuđen na kaznu zatvora u trajanju od šest mjeseci ili duže'. St. 2: 'Izabranom članu organa vlasti na bilo kom nivou prestaje mandat danom nastupanja nekog od razloga
  …'; the Central Election Commission then decides within 15 days that it has ended.
* Ustav RS čl. 83 st. 2: the President and Vice-Presidents are elected 'na vrijeme od četiri godine'. Čl. 87 st. 1: 'Predsjedniku Republike prestaje mandat prije isteka vremena
  na koje je biran u slučaju ostavke ili opoziva.' St. 2: the same for a Vice-President.

**The President is an 'izabrani član organa vlasti'.** The law uses these words for everyone elected: čl. 1.3 speaks of 'izbor članova svih organa vlasti', čl. 1.1a tač. 2 names the
President among the holders of an executive function, and chapter 12 governs the election.

**The list of čl. 87 is closed.** An inference: it does not say 'samo'. It names the cases in which the four years of čl. 83 st. 2 are cut short, and the same Constitution names a
conviction where it wants one to count (čl. 118 st. 2, judges of the Constitutional Court, who are dismissed for it, 'kao i iz drugih razloga utvrđenih Ustavom i zakonom'); čl. 87 has neither
the conviction nor such a reference to the law. Čl. 89 st. 1 leaves to the law only the procedure of nomination, election and recall. That death is not listed shows nothing: a dead person holds no office, whatever a
rule says. The reading not taken: `apart_if_list_open`.

**Priority.** Two legal orders; neither text gives way to the other (`unsettled_of_order_ne`). The Constitution of BiH, čl. III st. 3 tač. b, has the
entities comply with it 'kao i odluka institucija Bosne i Hercegovine'. If a state law is such a decision, that names the norm to apply; it does not remove
the collision.
-/

namespace BihLaw.Findings.Bih3764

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

/-- A living person elected President or Vice-President of the Republic, on a given day. -/
structure Holder where
  /-- whole months of the term that have run -/
  months : Nat
  resigned : Bool
  /-- recalled by the citizens (Ustav RS čl. 88) -/
  recalled : Bool
  /-- a court judgment on the person has become final -/
  finalJudgment : Bool
  /-- months of prison it imposes (0: none) -/
  prisonMonths : Nat
  deriving Repr, DecidableEq

/-- Izborni zakon čl. 1.10 st. 1 tač. 4 with st. 2 (quoted above). Conditions: a final judgment; a prison sentence of six months or more. Conduct: the person is held to be in office
(`true`). Compliant: not. -/
def mandateEnds : Norm Holder Bool :=
  { source := election "čl. 1.10 st. 1 tač. 4, st. 2"
    scope := fun h => h.finalJudgment = true ∧ 6 ≤ h.prisonMonths
    deontic := .duty fun _ c => c = false }

def resignation : Exception Holder := { source := constitution "čl. 87 st. 1", holds := fun h => h.resigned = true }

def recall : Exception Holder := { source := constitution "čl. 87 st. 1", holds := fun h => h.recalled = true }

/-- Ustav RS čl. 83 st. 2 with čl. 87 st. 1 (quoted above). Condition: the four years still run. Exceptions: the two of čl. 87. Compliant: the person is held to be in office. The
extension of čl. 85 plays no part within the four years. -/
def fourYears : Norm Holder Bool :=
  { source := constitution "čl. 83 st. 2, čl. 87 st. 1"
    scope := fun h => h.months < 48
    exceptions := [resignation, recall]
    deontic := .duty fun _ c => c = true }

/-- In the second year a judgment to a year in prison becomes final; no resignation, no recall. -/
def sentenced : Holder := { months := 14, resigned := false, recalled := false, finalJudgment := true, prisonMonths := 12 }

theorem fourYears_applies : fourYears.applies sentenced := by
  refine ⟨by show 14 < 48; decide, ?_⟩
  intro e he h
  simp only [fourYears, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion h

/-- Witness: `sentenced`. The state law ends the mandate that day; under the Constitution nothing has happened that ends it before the four years are over. -/
theorem conflict : GenuineConflict mandateEnds fourYears :=
  ⟨sentenced, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by show 6 ≤ 12; decide⟩, fourYears_applies,
      fun c ⟨h1, h2⟩ => Bool.noConfusion ((show c = false from h1).symm.trans (show c = true from h2))⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: once the President has resigned or been recalled, nothing collides. -/
theorem apart_once_resigned_or_recalled (h : Holder) (hr : h.resigned = true ∨ h.recalled = true) : ¬ Collide mandateEnds fourYears h := by
  intro hc
  rcases hr with hr | hr
  · exact hc.2.1.2 resignation (List.mem_cons_self _ _) hr
  · exact hc.2.1.2 recall (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) hr

/-- The reading not taken: čl. 87 names two cases and leaves further grounds to the law. -/
def fourYearsOpenList : Norm Holder Bool :=
  { fourYears with exceptions := [resignation, recall, ⟨election "čl. 1.10 st. 1 tač. 4", mandateEnds.scope⟩] }

/-- Control: on that reading nothing collides. -/
theorem apart_if_list_open (h : Holder) : ¬ Collide mandateEnds fourYearsOpenList h :=
  fun hc => hc.2.1.2 _ (List.mem_cons_of_mem _ (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl))) hc.1.1

end BihLaw.Findings.Bih3764
