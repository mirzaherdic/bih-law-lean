import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2846 (rejected): who lays down the conditions for transport of animals: the Veterinary Office (čl. 18 st. 5) vs the ministry on its proposal (čl. 40 tač. e)

State Zakon o zaštiti i dobrobiti životinja (Službeni glasnik BiH 25/09, 9/18). Formalized in MH-2011.

* Čl. 18 st. 5: 'Detaljne uslove za utovar, pretovar, istovar i pregled životinja prilikom uvoza, izvoza i unutrašnjeg prometa propisuje Ured.'
* Čl. 40: 'Nadležno ministarstvo, na prijedlog Ureda, donosi sljedeće podzakonske akte: … e) Odluku o načinu transporta životinja'.
* Čl. 18 st. 3: 'Utovar, pretovar, istovar i prijevoz životinja mora se obaviti na način …'; čl. 19 st. 1 tač. a: 'utovar i prijevoz'.

**Why there is no genuine conflict.** Situation: one of the steps of moving an animal is to be regulated. Conduct: who adopts the rule.
* Two subjects (`Reading.carriageOnly`): the law names loading, transfer and unloading beside the carriage (čl. 18 st. 3, čl. 19 st. 1
  tač. a), so the ministry's decision is on the carriage and the Office's rule on the steps around it. No step is under both.
* One subject (`Reading.allSteps`): 'transport' covers every step. Then čl. 18 st. 5 takes some of them and is strictly narrower; within one
  act, without a clause, it prevails (`settled`), and the carriage is left to the ministry.

Both are inferences. Control: were 'transport' to cover loading but not the examination, and čl. 18 st. 5 compared as one whole, the
conditions would cross and the conflict would be genuine (`conflict_if_compared_whole`). Not taken: the steps are different facts, each
of which can be regulated alone, and are compared one by one.
-/

namespace BihLaw.Findings.Bih2846

/-- The step to be regulated. -/
inductive Step where
  | loading
  | transfer
  | unloading
  | examination
  | carriage
  deriving Repr, DecidableEq

inductive Adopter where
  | office
  | ministry
  deriving Repr, DecidableEq

/-- What 'način transporta' (čl. 40 tač. e) covers. -/
inductive Reading where
  | carriageOnly
  | allSteps
  deriving Repr, DecidableEq

def zdz (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti i dobrobiti životinja",
    gazette := "Službeni glasnik BiH 25/09, 9/18", article }

/-- Čl. 18 st. 5 (quoted above). Conditions: loading, transfer, unloading or examination. Compliant: the Office adopts. -/
def officePrescribes : Norm Step Adopter :=
  { source := zdz "čl. 18 st. 5"
    enacted := 20090408
    scope := fun s => s ≠ .carriage
    deontic := .duty fun _ a => a = .office }

/-- Čl. 40 tač. e (quoted above). Condition: a step of the transport, on the reading taken. Compliant: the ministry adopts. -/
def ministryDecides (r : Reading) : Norm Step Adopter :=
  { source := zdz "čl. 40 tač. e"
    enacted := 20090408
    scope := fun s => r = .carriageOnly → s = .carriage
    deontic := .duty fun _ a => a = .ministry }

theorem no_collision_carriage_only (s : Step) : ¬ Collide officePrescribes (ministryDecides .carriageOnly) s :=
  fun ⟨ha, hb, _⟩ => ha.1 (hb.1 rfl)

/-- On the wide reading the rules on loading do collide … -/
theorem collide_all_steps : Collide officePrescribes (ministryDecides .allSteps) .loading := by
  refine ⟨Norm.applies_of_no_exceptions rfl (fun h => Step.noConfusion h),
    Norm.applies_of_no_exceptions rfl (fun h => Reading.noConfusion h), ?_⟩
  intro _ ⟨h1, h2⟩
  exact Adopter.noConfusion (h1.symm.trans h2)

/-- … and čl. 18 st. 5, the narrower rule, prevails. -/
theorem settled : Settled officePrescribes (ministryDecides .allSteps) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ h => Reading.noConfusion h, ⟨.carriage, fun h => Reading.noConfusion h, fun h => h rfl⟩⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- On either reading there is no genuine conflict. -/
theorem not_genuine (r : Reading) : ¬ GenuineConflict officePrescribes (ministryDecides r) := by
  intro ⟨s, h⟩
  cases r with
  | carriageOnly => exact no_collision_carriage_only s h.1
  | allSteps => exact not_genuine_of_settled (Or.inl settled) h

/-! ## Control -/

/-- Čl. 40 tač. e, were the examination no part of the transport. -/
def ministryButExamination : Norm Step Adopter :=
  { ministryDecides .allSteps with scope := fun s => s ≠ .examination }

theorem conflict_if_compared_whole : GenuineConflict officePrescribes ministryButExamination := by
  refine ⟨.loading, ⟨Norm.applies_of_no_exceptions rfl (fun h => Step.noConfusion h),
    Norm.applies_of_no_exceptions rfl (fun h => Step.noConfusion h), ?_⟩, ?_⟩
  · intro _ ⟨h1, h2⟩
    exact Adopter.noConfusion (h1.symm.trans h2)
  · exact unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := .examination) (fun h => Step.noConfusion h) (fun h => h rfl))
      (not_moreSpecific_of (t := .carriage) (fun h => Step.noConfusion h) (fun h => h rfl))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2846
