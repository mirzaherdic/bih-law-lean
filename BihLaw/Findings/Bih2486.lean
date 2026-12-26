import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2486 (rejected): disciplinary procedure against a civil servant suspended because of that procedure alone: stayed until a final court judgment (state Zakon o državnoj službi čl. 58 st. 5 tač. b) vs carried out and ended with a measure (čl. 55 st. 3 tač. b)

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02, 19/02 to 18/24; an unofficial consolidation with 18/24
applied by the project). Formalized in MH-1857.

* Čl. 55 st. 3 tač. b: the institution, on a request for disciplinary proceedings, 'nakon provedenog postupka, izriče disciplinske mjere … a u slučaju da
  smatra da povreda dužnosti … zaslužuje strožiju mjeru, predmet će proslijediti Agenciji'.
* Čl. 57 st. 1: where a criminal procedure is opened on the same facts, the disciplinary procedures are stayed until the final judgment.
* Čl. 58 st. 1 and 2: suspension because of a criminal matter. St. 3 (43/09): 'Kada se pokrene postupak u skladu s članom 55. ovog zakona, institucija …
  suspendirat će ga u slučajevima ako: …'.
* Čl. 58 st. 5: 'U slučaju preventivne suspenzije: a) državni službenik koji je suspendiran prima puni iznos plaće do okončanja krivičnog, odnosno
  disciplinskog postupka; b) disciplinski postupak suspendira se do donošenja pravosnažne presude nadležnog suda.'

**Why there is no genuine conflict.** Tač. b) can be read in two ways, and neither leaves one.
1. *By its words*, for every preventive suspension. Then it governs only disciplinary procedures against a suspended servant, and čl. 55 st. 3 b)
   governs every disciplinary procedure. Tač. b) is strictly narrower and stands in the same act: the special rule (`settled`).
2. *Only for a suspension because of a criminal matter* (st. 1 and 2), since no court judges a purely disciplinary case. St. 3 a) ('za vrijeme trajanja
   disciplinskog postupka') and st. 5 a) ('do okončanja … disciplinskog postupka') speak for it: they count on the procedure running and ending during
   the suspension. Then b) says nothing about the servant suspended under st. 3 (`no_collision_if_criminal_only`).

St. 5 a) adds no duty to end the procedure. It says how long the pay runs, and a stay and full pay can both be kept (`pay_compatible`).

What remains is poor drafting: 43/09 added the disciplinary suspension and did not adjust b). By its words b) stays such a procedure without an end.
That speaks for the second reading; it is no collision of two rules that nothing orders.

Modelling choices.
* Situation: a disciplinary procedure opened on a request under čl. 55. Tač. b) has nothing to stay without one, so this is in the situation type.
* Čl. 57 st. 1 is an exception of čl. 55 st. 3 b).
-/

namespace BihLaw.Findings.Bih2486

open BihLaw

/-- Why the servant is suspended. -/
inductive Suspension where
  | none
  /-- a criminal matter (čl. 58 st. 1, 2) -/
  | criminal
  /-- the disciplinary procedure (čl. 58 st. 3) -/
  | disciplinary
  deriving Repr, DecidableEq

/-- A disciplinary procedure opened on a request under čl. 55. -/
structure Procedure where
  suspension : Suspension
  /-- a criminal procedure on the same facts was opened -/
  criminalCase : Bool
  /-- the competent court's final judgment was given -/
  finalJudgment : Bool
  deriving Repr

/-- What the institution does. -/
structure Conduct where
  /-- the disciplinary procedure is stayed; otherwise it is carried out and ended -/
  stayed : Bool
  fullPay : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article }

/-- Čl. 55 st. 3 tač. b (quoted above). Conditions encoded: a procedure on a request (the situation type). Exception: čl. 57 st. 1. Compliant: the
procedure is carried out. -/
def carryOut : Norm Procedure Conduct :=
  { source := src "čl. 55 st. 3 tač. b"
    scope := fun _ => True
    exceptions := [{ source := src "čl. 57 st. 1", holds := fun p => p.criminalCase = true ∧ p.finalJudgment = false }]
    deontic := .duty fun _ c => c.stayed = false }

/-- Čl. 58 st. 5 tač. b (quoted above), by its words. Conditions encoded: the servant is preventively suspended; no final judgment yet. Compliant: the
procedure is stayed. -/
def stay : Norm Procedure Conduct :=
  { source := src "čl. 58 st. 5 tač. b"
    scope := fun p => p.suspension ≠ .none ∧ p.finalJudgment = false
    deontic := .duty fun _ c => c.stayed = true }

/-- Čl. 58 st. 5 tač. a (quoted above). Conditions encoded: the servant is suspended. Compliant: full pay. -/
def pay : Norm Procedure Conduct :=
  { source := src "čl. 58 st. 5 tač. a"
    scope := fun p => p.suspension ≠ .none
    deontic := .duty fun _ c => c.fullPay = true }

/-- Proceedings for unjustified absences, no crime in question; the servant is suspended because witnesses may be influenced (st. 3 b). -/
def witness : Procedure := { suspension := .disciplinary, criminalCase := false, finalJudgment := false }

/-- By their words the two provisions do collide in the candidate's case: what follows is about which one applies. -/
theorem collide : Collide carryOut stay witness := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨Suspension.noConfusion, rfl⟩, fun _ ⟨h1, h2⟩ => Bool.noConfusion (h1.symm.trans h2)⟩
  intro e he h
  simp only [carryOut, List.mem_singleton] at he
  subst he
  exact Bool.noConfusion h.1

/-- First reading: the stay is the special rule. -/
theorem settled : Settled stay carryOut :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { witness with suspension := .none }, trivial, fun h => h.1 rfl⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- So the collision is not genuine. -/
theorem not_genuine : ¬ GenuineConflict carryOut stay :=
  fun ⟨_, h⟩ => not_genuine_of_settled (.inr settled) h

/-- Second reading: čl. 58 st. 5 tač. b only for a suspension because of a criminal matter. -/
def stayCriminalOnly : Norm Procedure Conduct :=
  { stay with scope := fun p => p.suspension = .criminal ∧ p.finalJudgment = false }

/-- Then a servant suspended because of the disciplinary procedure alone falls under čl. 55 st. 3 b) only. -/
theorem no_collision_if_criminal_only (p : Procedure) (h : p.suspension = .disciplinary) : ¬ Collide carryOut stayCriminalOnly p :=
  fun ⟨_, ⟨⟨h', _⟩, _⟩, _⟩ => Suspension.noConfusion (h.symm.trans h')

/-- The stay and the pay under st. 5 can both be kept. -/
theorem pay_compatible (p : Procedure) : ¬ Collide stay pay p :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2486
