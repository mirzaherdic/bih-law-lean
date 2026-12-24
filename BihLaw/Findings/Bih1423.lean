import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1423 (rejected): careless work as a light breach of duty (USK Zakon o državnoj službi čl. 56 st. 2 tač. h) and as a severe one (čl. 56 st. 3 tač. d)

Zakon o državnoj službi u Unsko-sanskom kantonu (Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25). Formalized in MH-1029.

* Čl. 55 st. 1: a civil servant answers for breaches 'nastalih kao rezultat njegove krivice'.
* Čl. 56 st. 1: 'Povrede službenih dužnosti mogu biti lake i teške.'
* Čl. 56 st. 2 (light): 'g) neizvršenje službenog zadatka bez opravdanog razloga, h) nesavjesno ili nemarno izvršenje službenog zadatka ili
  izvršenje službenog zadatka suprotno pravilima struke.'
* Čl. 56 st. 3 (severe): 'd) neizvršavanje ili nesavjesno i nemarno vršenje povjerenih poslova i zadataka; … l) tri puta izrečena kazna za
  lakše povrede službene dužnosti počinjene u periodu od jedne godine, …'

**Careless work.** Tač. h asks for one of the two faults ('nesavjesno *ili* nemarno'), or work against the rules of the profession; tač. d asks
for both ('nesavjesno *i* nemarno'). So whatever tač. d covers among work done, tač. h covers too, and not the other way round: tač. d is
the special rule and the breach is severe (`settled`). That holds whether or not tač. d also needs lasting neglect: the measure of
duration the text does not state is not needed to order the two.

**Work not done.** Here the two points have no 'i' against 'ili'. What tells them apart is the wording: tač. g speaks of one task and one
failure ('neizvršenje službenog zadatka'), tač. d of the entrusted work and tasks and of a continued failure ('neizvršavanje … povjerenih
poslova i zadataka'). So read, tač. d is again the special rule (`settled_notDone`). If the wording is held to make no difference, the two
points would cover the same cases and collide (`flat_reading_collides`); but then tač. g would class nothing that tač. d does not class as
severe, so it would have no case left. That reading is not taken.
-/

namespace BihLaw.Findings.Bih1423

open BihLaw

/-- A civil servant's culpable failure (čl. 55 st. 1) in the work entrusted to them. -/
structure Failure where
  /-- the work was done, though badly -/
  done : Bool
  /-- 'nesavjesno' -/
  unconscientious : Bool
  /-- 'nemarno' -/
  negligent : Bool
  /-- 'suprotno pravilima struke' -/
  againstRules : Bool
  /-- the work was not done, and without a justified reason -/
  noReason : Bool
  /-- continued, over the entrusted work and tasks, not one task only -/
  lasting : Bool

/-- The class of the breach, from which the deciding body (čl. 57 st. 2, 4) and the sanctions (čl. 59 st. 1) follow. -/
inductive Class where
  | light | severe
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

/-- Čl. 56 st. 2 tač. h (quoted above): work done unconscientiously or negligently or against the rules of the profession is light. -/
def lightCareless : Norm Failure Class :=
  { source := src "čl. 56 st. 2 tač. h"
    scope := fun f => f.done = true ∧ (f.unconscientious = true ∨ f.negligent = true ∨ f.againstRules = true)
    deontic := .duty fun _ c => c = .light }

/-- Čl. 56 st. 3 tač. d, second alternative (quoted above): work done unconscientiously and negligently is severe. `needsLasting`: whether
'vršenje povjerenih poslova i zadataka' means continued neglect. -/
def severeCareless (needsLasting : Bool) : Norm Failure Class :=
  { source := src "čl. 56 st. 3 tač. d"
    scope := fun f => f.done = true ∧ f.unconscientious = true ∧ f.negligent = true ∧ (needsLasting = true → f.lasting = true)
    deontic := .duty fun _ c => c = .severe }

/-- The two points class the same careless work differently. -/
theorem collide (b : Bool) : Collide (severeCareless b) lightCareless ⟨true, true, true, false, false, true⟩ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun _ => rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl⟩,
    fun _ h => Class.noConfusion (Eq.trans (Eq.symm h.1) h.2)⟩

/-- Tač. d is strictly narrower, on either reading: work done negligently only is a case of tač. h alone. -/
theorem narrower (b : Bool) : MoreSpecific (severeCareless b) lightCareless :=
  ⟨fun _ h => ⟨h.1, Or.inl h.2.1⟩, ⟨true, false, true, false, false, true⟩, ⟨rfl, Or.inr (Or.inl rfl)⟩,
    fun h => Bool.noConfusion h.2.1⟩

/-- *Lex specialis*: work done both unconscientiously and negligently is a severe breach. -/
theorem settled (b : Bool) : Settled (severeCareless b) lightCareless :=
  settled_specialis_within_act rfl rfl rfl (narrower b) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine (b : Bool) : ¬ GenuineConflict (severeCareless b) lightCareless :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl (settled b)) h

/-- Čl. 56 st. 2 tač. g (quoted above). -/
def lightNotDone : Norm Failure Class :=
  { source := src "čl. 56 st. 2 tač. g"
    scope := fun f => f.done = false ∧ f.noReason = true
    deontic := .duty fun _ c => c = .light }

/-- Čl. 56 st. 3 tač. d, first alternative (quoted above). A justified reason excludes the fault čl. 55 st. 1 asks for, so its absence is a
condition here too. -/
def severeNotDone (needsLasting : Bool) : Norm Failure Class :=
  { source := src "čl. 56 st. 3 tač. d"
    scope := fun f => f.done = false ∧ f.noReason = true ∧ (needsLasting = true → f.lasting = true)
    deontic := .duty fun _ c => c = .severe }

/-- Read as worded (one task against continued failure), tač. d is the special rule here as well. -/
theorem settled_notDone : Settled (severeNotDone true) lightNotDone :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1, h.2.1⟩, ⟨false, false, false, false, true, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion (h.2.2 rfl)⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The reading not taken: with no difference in the wording the two points have the same cases and nothing orders them. -/
theorem flat_reading_collides : GenuineConflict (severeNotDone false) lightNotDone :=
  ⟨⟨false, false, false, false, true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, fun h => Bool.noConfusion h⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      fun _ h => Class.noConfusion (Eq.trans (Eq.symm h.1) h.2)⟩,
    unsettled_within_act rfl rfl (fun _ => ⟨fun h => ⟨h.1, h.2.1⟩, fun h => ⟨h.1, h.2, fun h => Bool.noConfusion h⟩⟩)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- On that reading tač. g has no case of its own: everything it calls light, tač. d calls severe. -/
theorem flat_reading_empties_g (f : Failure) (h : lightNotDone.scope f) : (severeNotDone false).scope f :=
  ⟨h.1, h.2, fun h => Bool.noConfusion h⟩

end BihLaw.Findings.Bih1423
