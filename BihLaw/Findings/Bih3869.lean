import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3869 (rejected): juvenile who took part in a misdemeanour with adults: proceedings separated (RS čl. 82 st. 1) vs may be joint (st. 2)

Formalized in MH-103. Act: Zakon o prekršajima Republike Srpske (Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23; the corpus's
consolidation, not an official one).

* Čl. 82 st. 1: 'Kada je maloljetnik učestvovao u izvršenju prekršaja zajedno sa punoljetnim licima, postupak prema njemu će se razdvojiti i sprovesti
  po odredbama čl. 73. do 98. ovog zakona.'
* St. 2: 'Postupak prema maloljetniku može se voditi zajedno sa postupkom protiv punoljetnih lica i sprovodi se po odredbama poglavlja o
  maloljetnicima iz ovog zakona.'
* St. 3: 'Rješenje o spajanju, odnosno razdvajanju postupka donosi sudija kojem je dodijeljen predmet.'

**Reading taken.** St. 1 is the rule and st. 2 with st. 3 its exception: the judge of the case rules on joinder 'or' separation. If separation were
due in every case of st. 1 and st. 2 were about the same cases, st. 2 would never apply and st. 3 would leave nothing to rule on joinder. An inference
from the article as a whole: st. 2 has no word such as 'izuzetno'. If st. 2 is read as wider than st. 1 (also an adult tried for another, connected
misdemeanour), st. 1 is the narrower rule and prevails (`settled_if_wider`). Either way the article decides. Only st. 1 and 2 set side by side for the
same cases, without st. 3, collide (`conflict_if_side_by_side`).
-/

namespace BihLaw.Findings.Bih3869

open BihLaw

/-- Proceedings against a juvenile while proceedings against adults are pending too. -/
structure Case where
  /-- The juvenile took part in the misdemeanour together with these adults. -/
  together : Bool
  /-- The judge of the case has ruled that the proceedings are joined (st. 3). -/
  joinderRuled : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | separate
  | joint
  deriving DecidableEq, Repr

def zp (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- Čl. 82 st. 1 alone. Conditions encoded: the juvenile took part together with adults. Compliant: separate proceedings. -/
def separationAlone : Norm Case Conduct :=
  { source := zp "čl. 82 st. 1", scope := fun c => c.together = true, deontic := .duty fun _ d => d = .separate }

/-- Čl. 82 st. 2 and 3 as the exception of st. 1. -/
def joined : Exception Case := { source := zp "čl. 82 st. 2, 3", holds := fun c => c.joinderRuled = true }

/-- Čl. 82 st. 1 with st. 2 and 3. -/
def separation : Norm Case Conduct := { separationAlone with exceptions := [joined] }

/-- Čl. 82 st. 2 with st. 3. Conditions encoded: the judge has ruled on joinder. Allowed: joint proceedings. -/
def jointAllowed : Norm Case Conduct :=
  { source := zp "čl. 82 st. 2", scope := fun c => c.joinderRuled = true, deontic := .permission fun _ d => d = .joint }

/-- Where st. 2 is used, st. 1 is out; where it is not, st. 1 holds. -/
theorem not_genuine : ¬ GenuineConflict jointAllowed separation := by
  rintro ⟨c, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨joined, List.Mem.head _, hg.1.1.1⟩) hg

/-- St. 1 keeps its use: a juvenile tried with adults, no ruling on joinder. -/
theorem separation_kept : separation.applies ⟨true, false⟩ := by
  refine ⟨rfl, ?_⟩
  simp [separation, joined]

/-- St. 2 for every juvenile and every adult, whatever connects the cases. -/
def jointAllowedAnyone : Norm Case Conduct := { jointAllowed with scope := fun _ => True }

/-- Reading not taken: st. 2 is wider than st. 1. Then st. 1 prevails for those who acted together. -/
theorem settled_if_wider : Settled separationAlone jointAllowedAnyone :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, ⟨false, false⟩, trivial, fun e => Bool.noConfusion e⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- St. 2 for exactly the cases of st. 1, without st. 3. -/
def jointAllowedSameCases : Norm Case Conduct := { jointAllowed with scope := fun c => c.together = true }

/-- Control: the literal collision. -/
theorem conflict_if_side_by_side : GenuineConflict jointAllowedSameCases separationAlone :=
  ⟨⟨true, false⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, .joint, rfl, fun e => Conduct.noConfusion e⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih3869
