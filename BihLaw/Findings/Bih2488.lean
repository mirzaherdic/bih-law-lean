import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2488 (rejected): civil servant dismissed because criminal proceedings are pending and then acquitted: returns to the former post (state Zakon o državnoj službi čl. 57 st. 2 tač. a) vs no admission for three years (čl. 50 st. 1 tač. n, st. 2; čl. 22 st. 1 tač. g)

Zakon o državnoj službi u institucijama Bosne i Hercegovine (Službeni glasnik BiH 12/02, 19/02 to 18/24; an unofficial consolidation with 18/24
applied by the project). Formalized in MH-1857.

* Čl. 22 st. 1 tač. g: to be appointed, a person must meet the condition 'da se protiv nje ne vodi krivični postupak'.
* Čl. 50 st. 1 tač. n: the employment ends 'ukoliko se utvrdi da je u međuvremenu prestao da ispunjava uslove propisane ovim zakonom'; tač. k: 'ako je
  osuđen za krivično djelo zbog kojeg se upućuje na izdržavanje kazne zatvora u trajanju dužem od šest mjeseci'. St. 2: whoever was dismissed under h), l),
  m) or n) 'ne može biti primljen u državnu službu tri godine od dana razrješenja'.
* Čl. 57 st. 1: on a criminal procedure on the facts of a disciplinary one, the disciplinary procedures are stayed until the final judgment. St. 2: 'Ukoliko
  se državni službenik koji je okrivljen oslobodi: a) državni službenik vraća se na svoje ranije radno mjesto i njegov lični dosje ne smije sadržavati
  informacije o krivičnom postupku i/ili preventivnoj suspenziji u vezi s tim postupkom'. St. 4: if found guilty, the institution is bound by the facts.
* Čl. 58 st. 1 and 2: suspension because of a criminal matter; st. 5 a): with full pay 'do okončanja krivičnog … postupka'.

**First question: does n) cover čl. 22 st. 1 g)?** Not in the cases of čl. 57 and 58. By its words n) reaches every condition of the law. But for a servant
against whom a criminal procedure runs the law has its own rules: the servant stays in service, suspended with full pay where čl. 58 says so, until
the judgment; an acquittal brings the servant back; a conviction ends the employment only if the prison sentence is over six months (tač. k). If the
opening of the procedure were already a ground of dismissal, these rules would have almost nothing left to govern. They are strictly narrower than n) and
stand in the same act: *lex specialis* (`settled_pending`). That they keep the servant in service is an inference from čl. 50 st. 1 k), 57 st. 2 and 4 and
58 st. 5 a), not a clause.

**Second question: whom does čl. 57 st. 2 a) bring back?** The servant removed from the post by the suspension. The sentence itself names what the
procedure did to the servant, 'preventivnoj suspenziji u vezi s tim postupkom', and orders its traces removed; it does not mention a dismissal. So it
governs servants in service, and čl. 50 st. 2 governs those dismissed: no case falls under both (`not_genuine`).

**The reading not taken.** Čl. 57 st. 2 a) also brings back a dismissed servant, *and* that return is an admission to the civil service ('primljen'). Only
with both do the provisions collide, and nothing would settle them (`conflict_if_return_is_admission`). If the return of a dismissed servant is no new admission
(no competition, no appointment), both can be honoured (`compatible_if_return_is_no_admission`).

The candidate's other possible witness, a servant dismissed by a disciplinary measure (tač. l) on the same facts, does not help: čl. 57 st. 1 stays that
procedure, so the measure cannot be imposed before the acquittal, and st. 2 b) forbids it afterwards. Someone dismissed before the criminal procedure was
opened was no 'državni službenik' then, and čl. 57 st. 1 speaks of one.
-/

namespace BihLaw.Findings.Bih2488

open BihLaw

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o državnoj službi u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 12/02, 19/02, 8/03, 35/03, 4/04, 17/04, 26/04, 37/04, 48/05, 2/06, 32/07, 43/09, 8/10, 40/12, 93/17, 18/24", article }

/-! ## While the criminal procedure runs -/

/-- The general conditions of čl. 22 st. 1. -/
inductive Condition where
  | a | b | c | d | e | f | g | h
  deriving Repr, DecidableEq

/-- A civil servant who no longer meets a condition. -/
structure Servant where
  lost : Condition
  /-- the criminal procedure is one čl. 57 st. 1 or 58 st. 1, 2 provides for -/
  regulated : Bool
  deriving Repr

/-- Čl. 50 st. 1 tač. n, second limb (quoted above). Conditions encoded: a condition of the law is no longer met (the situation type). Compliant: the
employment is ended (`true`). -/
def endForLostCondition : Norm Servant Bool :=
  { source := src "čl. 50 st. 1 tač. n", scope := fun _ => True, deontic := .duty fun _ c => c = true }

/-- Čl. 57 and 58 with čl. 50 st. 1 tač. k (quoted above). Conditions encoded: the condition lost is g), by a criminal procedure of čl. 57 or 58, not
yet ended. Compliant: the servant stays in service. -/
def keepUntilJudgment : Norm Servant Bool :=
  { source := src "čl. 57 st. 1, 2 i 4, čl. 58 st. 1, 2 i 5", scope := fun s => s.lost = .g ∧ s.regulated = true, deontic := .duty fun _ c => c = false }

/-- The rules on a pending criminal procedure are the special ones. -/
theorem settled_pending : Settled keepUntilJudgment endForLostCondition :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ _ => trivial, { lost := .d, regulated := false }, trivial, fun h => Condition.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## After the acquittal -/

/-- The grounds of čl. 50 st. 1. -/
inductive Ground where
  | a | b | c | d | e | f | g | h | i | j | k | l | m | n
  deriving Repr, DecidableEq

/-- Where the person stands on the day of the judgment. -/
inductive Status where
  | atPost
  | suspended
  /-- dismissed on a ground, with the full years since -/
  | dismissed (ground : Ground) (years : Nat)
  deriving Repr, DecidableEq

/-- A person against whom a criminal procedure on the facts of a disciplinary one was opened while they were a civil servant. -/
structure Accused where
  acquitted : Bool
  status : Status
  deriving Repr

/-- What is done after the judgment. -/
structure Outcome where
  /-- the person is back at the former post -/
  backAtPost : Bool
  /-- the person is admitted to the civil service anew -/
  admitted : Bool
  deriving Repr

/-- The person is in service. -/
def Accused.inService (x : Accused) : Prop := x.status = .atPost ∨ x.status = .suspended

/-- Čl. 57 st. 2 tač. a (quoted above). Conditions encoded: the accused servant is acquitted and is in service. Compliant: back at the former post. -/
def returns : Norm Accused Outcome :=
  { source := src "čl. 57 st. 2 tač. a"
    scope := fun x => x.acquitted = true ∧ x.inService
    deontic := .duty fun _ c => c.backAtPost = true }

/-- Čl. 50 st. 2 (quoted above). Conditions encoded: dismissed under h), l), m) or n) less than three years ago. Compliant: no admission. -/
def barred : Norm Accused Outcome :=
  { source := src "čl. 50 st. 2"
    scope := fun x => ∃ ground y, x.status = .dismissed ground y ∧ ground ∈ [Ground.h, .l, .m, .n] ∧ y < 3
    deontic := .duty fun _ c => c.admitted = false }

/-- No case falls under both. -/
theorem no_collision (x : Accused) : ¬ Collide returns barred x := by
  intro ⟨⟨⟨_, h⟩, _⟩, ⟨⟨_, _, h', _⟩, _⟩, _⟩
  rcases h with h | h <;> exact Status.noConfusion (h.symm.trans h')

/-- So there is no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict returns barred :=
  fun ⟨x, h, _⟩ => no_collision x h

/-! ## The readings not taken -/

/-- Čl. 57 st. 2 a) for every acquitted person, dismissed ones included; their return is an admission. -/
def returnsByAdmission : Norm Accused Outcome :=
  { returns with
    scope := fun x => x.acquitted = true
    deontic := .duty fun x c => c.backAtPost = true ∧ (¬ x.inService → c.admitted = true) }

/-- The candidate's case: dismissed under n) one year ago, now acquitted. -/
def dismissedThenAcquitted : Accused := { acquitted := true, status := .dismissed .n 1 }

theorem conflict_if_return_is_admission : GenuineConflict returnsByAdmission barred :=
  ⟨dismissedThenAcquitted,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨.n, 1, rfl, by decide, by decide⟩,
      fun _ ⟨⟨_, h⟩, h'⟩ =>
        Bool.noConfusion ((h (by simp [Accused.inService, dismissedThenAcquitted])).symm.trans h')⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := { acquitted := true, status := .suspended }) rfl (fun ⟨_, _, h, _⟩ => Status.noConfusion h))
      (not_moreSpecific_of (t := { acquitted := false, status := .dismissed .n 1 }) ⟨.n, 1, rfl, by decide, by decide⟩ Bool.noConfusion)
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 57 st. 2 a) for every acquitted person; the return is no new admission. -/
def returnsAll : Norm Accused Outcome := { returns with scope := fun x => x.acquitted = true }

theorem compatible_if_return_is_no_admission (x : Accused) : ¬ Collide returnsAll barred x :=
  fun ⟨_, _, h⟩ => h ⟨true, false⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2488
