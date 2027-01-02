import BihLaw.Defeasible

/-!
# BIH-4032: cost of free legal aid in Hercegovačko-neretvanski kanton, means improved and the case then lost

Zakon o pružanju besplatne pravne pomoći (Službene novine Hercegovačko-neretvanskog kantona 7/13, 3/26; 3/26 changed neither article):

* Čl. 21 st. 1: 'Kada se u toku postupka donese rješenje o otkazivanju besplatne pravne pomoći zbog zloupotrebe prava na besplatnu pravnu pomoć ili se
  utvrdi da su se finansijske prilike korisnika ili članova njegovog porodičnog domaćinstva bitno izmijenile tako da je isti u mogućnosti potpuno ili
  djelimično vratiti troškove za pruženu pravnu pomoć, korisnik je dužan vratiti u budžet Kantona sredstva utrošena na pružanje pravne pomoći, …'
* Čl. 23: 'Kada korisnik izgubi spor za čije vođenje mu je odobrena besplatna pravna pomoć, nije dužan nadoknaditi troškove pravne pomoći.'

**One expense.** Čl. 21 st. 1 itself calls what is returned 'troškove za pruženu pravnu pomoć', čl. 23 speaks of 'troškove pravne pomoći', and čl. 22 counts the sums of
čl. 20 and 21 by one tariff.

**No clause orders the two.** Čl. 21 st. 1 says nothing of the outcome, čl. 23 nothing of means or abuse. Two readings avoid the collision, with
opposite results for the user, and the words point to neither for certain; both are proved below as controls:

1. Čl. 23 only says that losing gives no duty by itself. For it: it completes the rule on costs awarded to a user who won (čl. 20), its heading is 'Troškovi
   izgubljenog spora', and nothing suggests that a user whose aid was cancelled for abuse should keep the money because the case was lost.
2. Čl. 23 frees the loser from every duty to pay back. For it: 'nije dužan' has no reservation, and čl. 20 does not reach a user who won
   nothing, so čl. 21 st. 1 is the only duty of this chapter it could lift.

**Time.** Čl. 21 st. 1 speaks of what is established 'u toku postupka', čl. 23 of the end. The witness still owes the money when the case is lost.
-/

namespace BihLaw.Findings.Bih4032

open BihLaw

/-- A case for which aid was approved, once it is over. -/
structure Case where
  /-- Free legal aid was approved for it ('korisnik', čl. 3 tač. c). -/
  aidApproved : Bool
  /-- During the proceedings the aid was cancelled for abuse of the right. -/
  cancelledForAbuse : Bool
  /-- During the proceedings it was established that the means of the user or of household members changed substantially. -/
  meansChanged : Bool
  /-- By that change the user can pay back the cost of the aid, in whole or in part. -/
  canPayBack : Bool
  /-- The user lost the case. -/
  lost : Bool
  deriving DecidableEq, Repr

/-- What the user does about the money spent on the aid. -/
inductive Act where
  | paysBack
  | keeps
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći"
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 7/13, 3/26", article := article }

/-- Čl. 21 st. 1 (quoted above): aid was approved and, during the proceedings, either it was cancelled for abuse, or the means changed so that the user can
pay back. -/
def payBack : Norm Case Act :=
  { source := law "čl. 21 st. 1"
    scope := fun s => s.aidApproved = true ∧ (s.cancelledForAbuse = true ∨ (s.meansChanged = true ∧ s.canPayBack = true))
    deontic := .duty fun _ c => c = .paysBack }

/-- Čl. 23 (quoted above): the user lost the case for which aid was approved. 'Nije dužan': the user may keep the money. -/
def noDuty : Norm Case Act :=
  { source := law "čl. 23"
    scope := fun s => s.aidApproved = true ∧ s.lost = true
    deontic := .permission fun _ c => c = .keeps }

/-- Witness: aid was approved for a civil case; while it ran it was established that the user's means had improved so that the user can pay back the
cost; the user has not yet paid and then lost. Nothing was cancelled for abuse. -/
def witness : Case := { aidApproved := true, cancelledForAbuse := false, meansChanged := true, canPayBack := true, lost := true }

/-- The same user wins: čl. 21 st. 1 only. -/
def won : Case := { witness with lost := false }

/-- A user whose means did not change loses: čl. 23 only. -/
def lostPoor : Case := { witness with meansChanged := false, canPayBack := false }

/-- The user has to pay back because the means improved, and does not have to because the case was lost. The conditions cross, both articles are of one
act and neither names the other, so no rule decides. -/
theorem conflict : GenuineConflict noDuty payBack := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr ⟨rfl, rfl⟩⟩, .keeps, rfl, fun h => Act.noConfusion h⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := lostPoor) ⟨rfl, rfl⟩ ?_)
      (not_moreSpecific_of (t := won) ⟨rfl, Or.inr ⟨rfl, rfl⟩⟩ ?_)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [payBack, lostPoor, witness]
  · simp [noDuty, won, witness]

/-- Reading 1: čl. 23 leaves a duty that rests on another ground alone. -/
def noDutyFromLosing : Norm Case Act :=
  { noDuty with exceptions := [ { source := law "čl. 21 st. 1", holds := payBack.scope } ] }

/-- Control: on reading 1 nothing collides; the user of the witness pays back. -/
theorem no_conflict_if_losing_alone : ¬ GenuineConflict noDutyFromLosing payBack :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inl ⟨_, List.mem_singleton.2 rfl, h.1.2.1.1⟩) h

/-- Reading 2: čl. 23 frees whoever lost from the duty of čl. 21 st. 1. -/
def payBackUnlessLost : Norm Case Act :=
  { payBack with exceptions := [ { source := law "čl. 23", holds := noDuty.scope } ] }

/-- Control: on reading 2 nothing collides; the user of the witness keeps the money. -/
theorem no_conflict_if_loser_freed : ¬ GenuineConflict noDuty payBackUnlessLost :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, h.1.1.1⟩) h

end BihLaw.Findings.Bih4032
