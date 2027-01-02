import BihLaw.Defects
import BihLaw.Patterns.HouseRules

/-!
# BIH-4249 (rejected): a parcel sent by post without the sender's name and with forbidden objects is returned to the sender (house rules of the prison in Zenica čl. 74 st. 5): no impossible duty

Formalized in MH-3686.

Čl. 74 of the house rules (broj 01-02-5103/17 of 7. 12. 2017):
* st. 1: the guard inspects a parcel 'uz prisustvo osuđenog lica'; st. 2: 'Pakete za osuđene osobe mogu slati samo članovi uže porodice'; st. 3: a parcel from somebody who is not on the 'karton posjeta' is not
  accepted; st. 4: others may send with the director's approval.
* st. 5: 'Ako je paket osuđenoj osobi stigao poštom, a podaci pošiljaoca nisu navedeni i nažnačeni na paket te kada sadrži nedozvoljene predmete, isti se vraća pošiljaocu o trošku osuđene osobe, o čemu se
  osuđenoj osobi se izdaje potvrda o oduzetim stvarima.'

**The reading.** The condition is that the data are not on the parcel, not that nobody knows who sent it. The prisoner is present, and only a small circle may send. Where the sender can be found out, the parcel goes back
to them. Where nobody can say who it is, there is no one to return it to; the article then asks for no return, and its own last words leave the things taken, with a receipt. BIH-2023 and BIH-3958 read a duty towards a
recipient described by a relation in the same way. The duty can then always be met (`not_defect`) and keeps its cases (`keeps_cases`).

**What the rejection rests on.** An inference: st. 5 has no words for the unknown sender. Read as owing the return in every case, and to the sender in person, the duty could not be met (`impossible_if_unconditional`). It could
be met even so if handing the parcel back to the post is the return (`meetable_through_post`); the postal law is not in the corpus, so the rejection does not rest on that.

Whether 'te kada sadrži' adds a condition or opens a second case does not matter: the rejection holds for both (`joined`).
-/

namespace BihLaw.Findings.Bih4249

open BihLaw BihLaw.Patterns.HouseRules

/-- A parcel that arrives at the prison. -/
structure Parcel where
  byPost : Bool
  /-- the sender's data are stated on it -/
  marked : Bool
  forbidden : Bool
  /-- who sent it, where the parcel, the prisoner or the prison's records tell -/
  sender : Option Nat
  deriving DecidableEq, Repr

/-- What the prison does with it. -/
inductive Step where
  /-- not returned: kept, with a receipt for the things taken -/
  | kept
  | sentTo (person : Nat)
  | backToPost
  deriving DecidableEq, Repr

/-- St. 5 (quoted above). `joined`: 'te kada' adds a condition; otherwise it opens a second case. `owed`: the cases in which the return is owed. `post`: handing the parcel back to the post is a return. Compliant: the
parcel is returned where owed, and only to the one known as its sender. -/
def giveBack (joined : Bool) (owed : Parcel → Prop) (post : Prop) : Norm Parcel Step :=
  { source := zenica "čl. 74 st. 5"
    scope := fun p => p.byPost = true ∧
      if joined then p.marked = false ∧ p.forbidden = true else p.marked = false ∨ p.forbidden = true
    deontic := .duty fun p c => (owed p → (∃ k, c = .sentTo k) ∨ (post ∧ c = .backToPost)) ∧ ∀ k, c = .sentTo k → p.sender = some k }

/-- St. 5 as read here: owed where the sender can be found out; the post does not count. -/
def duty (joined : Bool) : Norm Parcel Step := giveBack joined (fun p => p.sender ≠ none) False

/-- **The rejection**: the duty can be met in every case, on both readings of 'te kada'. -/
theorem not_defect (joined : Bool) : ¬ ImpossibleDuty (duty joined) := by
  refine not_impossibleDuty_of_meetable (n := duty joined) rfl fun p _ => ?_
  cases hp : p.sender with
  | none => exact ⟨.kept, fun h => absurd hp h, fun _ h => Step.noConfusion h⟩
  | some k => exact ⟨.sentTo k, fun _ => Or.inl ⟨k, rfl⟩, fun _ h => congrArg some (Step.sentTo.inj h)⟩

/-- An unmarked parcel with a forbidden object, whose sender the prisoner names, must go back to that person. -/
theorem keeps_cases (k : Nat) : (duty true).applies ⟨true, false, true, some k⟩ ∧
    ∀ c : Step, (((some k : Option Nat) ≠ none → (∃ j, c = .sentTo j) ∨ (False ∧ c = .backToPost)) ∧
      ∀ j, c = .sentTo j → (some k : Option Nat) = some j) → c = .sentTo k := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, fun c ⟨h, h'⟩ => ?_⟩
  rcases h (fun e => Option.noConfusion e) with ⟨j, hj⟩ | h
  · rw [hj, Option.some.inj (h' j hj)]
  · exact h.1.elim

/-- The reading **not** taken, that of the candidate: the return is owed in every case and to the sender in person. Then an unmarked parcel whose sender nobody knows leaves no way to comply. -/
theorem impossible_if_unconditional (joined : Bool) : ImpossibleDuty (giveBack joined (fun _ => True) False) := by
  refine (impossibleDuty_iff (n := giveBack joined (fun _ => True) False) rfl).2
    ⟨⟨true, false, true, none⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩, fun c h => ?_⟩
  · cases joined
    · exact Or.inl rfl
    · exact ⟨rfl, rfl⟩
  · rcases h.1 trivial with ⟨k, hk⟩ | hp
    · exact Option.noConfusion (h.2 k hk)
    · exact hp.1

/-- Control: even owed in every case, the duty can be met if handing the parcel back to the post is the return. -/
theorem meetable_through_post (joined : Bool) : ¬ ImpossibleDuty (giveBack joined (fun _ => True) True) :=
  not_impossibleDuty_of_meetable (n := giveBack joined (fun _ => True) True) rfl
    fun _ _ => ⟨.backToPost, fun _ => Or.inr ⟨trivial, rfl⟩, fun _ h => Step.noConfusion h⟩

end BihLaw.Findings.Bih4249
