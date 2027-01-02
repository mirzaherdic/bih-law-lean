import BihLaw.Defeasible

/-!
# BIH-2754: deletion of a lawyer within 15 days of the ground (FBiH Zakon o advokaturi čl. 42 st. 3) vs the delaying effect of the appeal (čl. 120 st. 3)

Formalized in MH-1979 from the Parliament's text of the law as adopted (1/25; the gazette page was not read).

**The text.**
* Čl. 42 st. 3: 'Nadležna regionalna komora je dužna da u roku od 15 dana od dana nastupanja nekog od razloga za prestanak prava na obavljanje advokature iz stava (1) ovog člana provede brisanje iz Imenika
  advokata i imenuje likvidatora predmeta advokatske kancelarije.'
* Čl. 43 st. 1: 'O prestanku prava na obavljanje advokatske djelatnosti odluku donosi nadležni organ regionalne komore …'. So a deletion carries out a decision. St. 3: appeal within 15 days.
* Čl. 120 st. 2: an appeal is allowed 'Protiv svih prvostepenih rješenja organa regionalnih komora'. St. 3: 'Izjavljena žalba odgađa izvršenje prvostepenog rješenja, osim ako ovim zakonom nije drugačije propisano.'
* Čl. 42 st. 4: outside tač. c), g), h) the right ends 'danom kada je odluka postala konačna, odnosno s danom koji je u njoj naznačen'.

**Modelling choices.**
* Conduct: the day of the deletion, counted from the day the ground arose (day 0).
* The witness appeals on the day of service, so no day is left between service and appeal on which čl. 120 st. 3 alone would allow the deletion. (Zakon o upravnom postupku čl. 228 st. 1, applied by čl. 120
  st. 1, also forbids enforcement while the period for the appeal runs; the proof does not need it.)
* **The proviso** of čl. 120 st. 3 is an exception that depends on a reading (`Proviso`). Taken here: čl. 42 st. 3 is no provision 'drugačije', since it does not speak of the appeal; where the act takes the delaying
  effect away it says so (čl. 48 st. 1: 'Žalba protiv rješenja o privremenoj zabrani obavljanja advokature ne zadržava njegovo izvršenje'), and čl. 42 st. 4 ties the end of the right to the final decision. An inference.
* **What the 15 days limit** (`Period`). Taken here: the deletion itself ('provede brisanje'). The other reading, that only the decision of first instance is due in 15 days, has some support in čl. 47 st. 2 tač. c,
  which has the lawyer banned while the procedure for deletion runs.
-/

namespace BihLaw.Findings.Bih2754

open BihLaw

/-- Čl. 42 st. 1. -/
inductive Ground where
  | citizenship | ownRequest | death | legalCapacity | health | disciplinaryDeletion | unworthiness | securityMeasure
  | prison | inactivity | incompatibleActivity | noInsurance | unpaidDues | employmentOutside
  deriving DecidableEq, Repr

/-- A decision of first instance of a body of a regional association. Days count from day 0, on which the ground arose. -/
structure Case where
  /-- The ground of čl. 42 st. 1 the decision rests on; `none`: a decision on something else. -/
  ground : Option Ground
  /-- Day of service of the decision. -/
  served : Nat
  /-- Day of the appeal, if one was made in time. -/
  appeal : Option Nat
  /-- Day on which the decision on the appeal is served. -/
  appealDecided : Nat
  deriving DecidableEq, Repr

inductive Proviso where
  /-- Čl. 42 st. 3 does not take away the delaying effect. -/
  | silentOnAppeal
  /-- Čl. 42 st. 3 is a provision 'drugačije' in the sense of čl. 120 st. 3. -/
  | provisionOtherwise
  deriving DecidableEq, Repr

inductive Period where
  /-- The deletion is carried out within 15 days. -/
  | deletion
  /-- Only the decision of first instance is due within 15 days. -/
  | firstDecision
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- Čl. 42 st. 3 with čl. 43 st. 1 (quoted above). Condition: a ground of čl. 42 st. 1. Compliant: a deletion that carries out the decision, so not before its service, within 15 days of the ground. -/
def deletion (p : Period) : Norm Case Nat :=
  { source := src "čl. 42 st. 3"
    scope := fun s => s.ground.isSome = true
    deontic := .duty fun s day => s.served ≤ day ∧
      match p with
      | .deletion => day ≤ 15
      | .firstDecision => s.served ≤ 15 }

/-- Čl. 120 st. 3 with st. 2 (quoted above). Condition: an appeal against a decision of first instance. Compliant: no enforcement from the appeal until it is decided. -/
def stay (r : Proviso) : Norm Case Nat :=
  { source := src "čl. 120 st. 3"
    scope := fun s => s.appeal.isSome = true
    exceptions := [{ source := src "čl. 120 st. 3 ('osim ako ovim zakonom nije drugačije propisano'), čl. 42 st. 3"
                     holds := fun s => r = .provisionOtherwise ∧ s.ground.isSome = true }]
    deontic := .duty fun s day => ∀ a, s.appeal = some a → day < a ∨ s.appealDecided ≤ day }

/-- A lawyer takes a job outside the profession (tač. m). The decision is served on day 4, the appeal is made the same day and decided on day 40. -/
def witness : Case := { ground := some .employmentOutside, served := 4, appeal := some 4, appealDecided := 40 }

/-- The same decision without an appeal. -/
def noAppeal : Case := { witness with appeal := none }

/-- An appeal against a decision that refuses entry. -/
def otherDecision : Case := { witness with ground := none }

theorem collide : Collide (deletion .deletion) (stay .silentOnAppeal) witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl rfl, ⟨rfl, ?_⟩, ?_⟩
  · intro e he h
    simp only [stay, List.mem_singleton] at he
    subst he
    exact Proviso.noConfusion h.1
  · intro day ⟨⟨h1, h2⟩, h3⟩
    have h3 := h3 4 rfl
    simp only [witness] at h1 h2 h3
    omega

/-- The witness in words: the association must delete the lawyer by day 15 and may not before day 40. Each rule has other cases (a deletion nobody appeals against; an appeal against another decision), both
stand in one act and, on the reading of the proviso taken, no clause orders them. -/
theorem conflict : GenuineConflict (deletion .deletion) (stay .silentOnAppeal) :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := noAppeal) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := otherDecision) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls and readings not taken -/

/-- If čl. 42 st. 3 is a provision 'drugačije', the appeal delays no deletion and nothing collides. -/
theorem no_conflict_if_provision_otherwise (p : Period) : ¬ GenuineConflict (deletion p) (stay .provisionOtherwise) := by
  intro ⟨s, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, And.intro rfl hg.1.1.1⟩) hg

/-- If only the first decision is due in 15 days, the deletion can wait for the decision on the appeal. -/
theorem no_collision_if_first_decision (r : Proviso) (s : Case) (h : s.served ≤ 15) :
    ¬ Collide (deletion .firstDecision) (stay r) s := by
  intro hc
  exact hc.2.2 (max s.served s.appealDecided) ⟨⟨Nat.le_max_left _ _, h⟩, fun _ _ => Or.inr (Nat.le_max_right _ _)⟩

/-- An appeal decided within the 15 days leaves a day that keeps both rules. -/
theorem no_collision_if_decided_in_time (r : Proviso) (s : Case) (h1 : s.served ≤ 15) (h2 : s.appealDecided ≤ 15) :
    ¬ Collide (deletion .deletion) (stay r) s := by
  intro hc
  exact hc.2.2 (max s.served s.appealDecided)
    ⟨⟨Nat.le_max_left _ _, Nat.max_le.2 ⟨h1, h2⟩⟩, fun _ _ => Or.inr (Nat.le_max_right _ _)⟩

end BihLaw.Findings.Bih2754
