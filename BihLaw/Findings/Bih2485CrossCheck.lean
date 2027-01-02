import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-2485, cross-check (MH-2290)

Second formalization, written without reading `BihLaw.Findings.Bih2485` or the finding's explanation
(docs/method/cross-check.md). Written from the claim in MH-2290 and the text in
`corpus/state/zakon-o-drzavnoj-sluzbi-u-institucijama-bosne-i-hercegovine/` (unofficial consolidation to
93/17, with 18/24 applied by the project).

**The texts:**
* čl. 29 st. 5: "Ukoliko je državni službenik razriješen dužnosti u skladu sa stavom 3. b) ovog člana ili iz
  bilo kog drugog zakonskog razloga, slijedeći uspješni kandidat sa rezervne liste iz člana 28. stav 3. ovog
  zakona postavlja se na upražnjeno radno mjesto državnog službenika." (st. 3 is now st. 5: `meta.json`.)
* čl. 28 st. 5: "Rezervna lista uspješnih kandidata čuva se do isteka probnog rada postavljenog državnog
  službenika."
* čl. 29 st. 1: the probation "ukupno traje dvanaest mjeseci"; st. 2: the grade is given "na kraju probnog
  perioda"; st. 3 b): if it is unsatisfactory the institution dismisses the servant. St. 4: the head may
  extend the probation by six months at the servant's request (`probationEnd` is then the later day).

**Two questions the words leave open**, and the result turns on each:
1. Is "čuva se do isteka" the last day the list may be used (`limit`), or the time for which it must at
   least be kept (`minimum`)? The sentence orders keeping; it does not say that the list ceases to be valid, is
   destroyed, or may not be used afterwards.
2. Is the appointment owed in every case of a dismissal, or only where there is still a list to take the
   candidate from ("sa rezervne liste iz člana 28.")?
The claim takes `limit` and the first answer. `defect` is proved on that reading; the other two are controls.
-/

namespace BihLaw.Findings.Bih2485CrossCheck

open BihLaw

/-- What "čuva se do isteka probnog rada" says of the time after the probation. -/
inductive Retention where
  /-- there is no reserve list any more -/
  | limit
  /-- keeping it until then is the least; it may be kept and used longer -/
  | minimum

/-- Why the servant was dismissed. -/
inductive Ground where
  /-- čl. 29 st. 3 tač. b -/
  | unsatisfactoryProbation
  /-- "ili iz bilo kog drugog zakonskog razloga" -/
  | otherLegalGround

/-- A servant who held the post. -/
structure Situation where
  dismissed : Option Ground
  /-- the last day of the probation (čl. 29 st. 1, 4) -/
  probationEnd : Date
  dismissalDay : Date
  /-- a further successful candidate was on the list made in the competition -/
  nextCandidate : Bool

/-- Filling the post. -/
structure Conduct where
  appointDay : Date
  /-- the person appointed is the next successful candidate of the reserve list -/
  nextFromList : Bool

def zds (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24",
    article }

/-- čl. 28 st. 5: the list can be used on day `d`. -/
def ListAvailable : Retention → Situation → Date → Prop
  | .limit, s, d => d ≤ s.probationEnd
  | .minimum, _, _ => True

/-- Complying with čl. 29 st. 5: the next candidate of the list is appointed to the post, vacant only from
the dismissal, on a day on which there is a list. -/
def Compliant (r : Retention) (s : Situation) (c : Conduct) : Prop :=
  c.nextFromList = true ∧ s.dismissalDay ≤ c.appointDay ∧ ListAvailable r s c.appointDay

/-- čl. 29 st. 5: a dismissal on any legal ground. That the list named a further candidate is put in the
conditions, so that an empty list is not what makes the duty impossible. -/
def appointNext (r : Retention) : Norm Situation Conduct :=
  { source := zds "čl. 29 st. 5"
    scope := fun s => s.dismissed.isSome = true ∧ s.nextCandidate = true
    deontic := .duty (Compliant r) }

/-- Probation ended on 28 February 2026, unsatisfactory grade, dismissal on 10 March 2026. -/
def witness : Situation := ⟨some .unsatisfactoryProbation, ⟨2026, 2, 28⟩, ⟨2026, 3, 10⟩, true⟩

/-- On `limit`, every dismissal after the last day of the probation is a case. -/
theorem impossibleAt_of_later_dismissal (s : Situation) (hd : s.dismissed.isSome = true)
    (hn : s.nextCandidate = true) (h : s.probationEnd < s.dismissalDay) :
    ImpossibleDutyAt (appointNext .limit) s := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨hd, hn⟩, ?_⟩
  intro c ⟨_, h1, h2⟩
  have h2' : c.appointDay ≤ s.probationEnd := h2
  rw [Date.le_def] at h1 h2'
  rw [Date.lt_def] at h
  omega

/-- On the claim's reading čl. 29 st. 5 is an impossible duty: after 28 February 2026 there is no list. -/
theorem defect : ImpossibleDuty (appointNext .limit) :=
  ⟨witness, impossibleAt_of_later_dismissal witness rfl rfl (by decide)⟩

/-- Also for a dismissal years later on another ground. -/
theorem defect_other_ground : ImpossibleDutyAt (appointNext .limit)
    ⟨some .otherLegalGround, ⟨2026, 2, 28⟩, ⟨2029, 6, 1⟩, true⟩ :=
  impossibleAt_of_later_dismissal _ rfl rfl (by decide)

/-- Control: if čl. 28 st. 5 only says how long the list must at least be kept, the duty can always be met. -/
theorem not_impossible_if_minimum : ¬ ImpossibleDuty (appointNext .minimum) :=
  not_impossibleDuty_of_meetable (compliant := Compliant .minimum) rfl
    fun s _ => ⟨⟨s.dismissalDay, true⟩, rfl, Nat.le_refl _, trivial⟩

/-- Control: if the appointment is owed only where there still is a list on the day of the dismissal, the duty
can always be met, also on `limit`. It keeps cases: a dismissal during the probation, or on its last day. -/
theorem not_impossible_if_list_presupposed :
    ¬ ImpossibleDuty { appointNext .limit with
      exceptions := [⟨zds "čl. 28 st. 5", fun s => s.probationEnd < s.dismissalDay⟩] } :=
  not_impossibleDuty_of_meetable (compliant := Compliant .limit) rfl fun s ha =>
    ⟨⟨s.dismissalDay, true⟩, rfl, Nat.le_refl _,
      Nat.le_of_not_lt (ha.2 _ (List.mem_cons_self ..))⟩

end BihLaw.Findings.Bih2485CrossCheck
