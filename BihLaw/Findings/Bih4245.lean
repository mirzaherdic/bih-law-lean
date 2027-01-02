import BihLaw.Patterns.HouseRules

/-!
# BIH-4245: appeal of a prisoner against isolation: to the Federal Ministry of Justice (house rules of the prison in Zenica čl. 133 st. 1) vs to the federal minister (FBiH law on the execution of sanctions čl. 99 st. 7)

Rejected in MH-3685: the Minister's ruling honours both (`not_genuine`).

**The law**, čl. 99 st. 7: 'Protiv rješenja iz stava 1. ovoga člana osuđena osoba ima pravo žalbe federalnom ministru, u roku od 15 dana od dana prijema rješenja.'

**The house rules**, čl. 133 st. 1: 'Osuđena osoba ima pravo u roku od 15 dana od dana prijema rješenja izjaviti žalbu Federalnom ministarstvu pravde.'

**Who rules for the Ministry.** FBiH Zakon o organizaciji organa uprave (35/05) čl. 56 st. 1: 'Federalnim, odnosno kantonalnim ministarstvom rukovodi ministar.' Čl. 70 st. 2: 'Pojedinačne
akte iz stava 1. ovog člana donosi rukovodilac organa uprave', st. 1 naming the rulings bodies of administration make in administrative and other individual matters. St. 3 lets the head
authorise an official in writing. So an appeal to the Ministry is decided by the Minister unless the Minister has authorised another. The house rules do not ask for another.

**The reading not taken.** The law on execution keeps the two apart in čl. 61 st. 2 and 3 (the Ministry rules on a transfer, the appeal goes to the Minister) and in čl. 77 st. 2. That shows that
the words are chosen, not that the Ministry rules without its Minister. If čl. 133 meant an official and not the Minister, the two would collide (`conflict_if_apart`). An official the Minister
authorised could rule under the house rules and not under the words of the law: that is one way to apply čl. 133, which nothing forces.
-/

namespace BihLaw.Findings.Bih4245

open BihLaw BihLaw.Patterns.HouseRules

/-- An appeal against a ruling on isolation. -/
structure Appeal where
  /-- days since the prisoner received the ruling -/
  days : Nat
  deriving Repr

/-- Who decides it. -/
inductive Decider where
  | minister
  /-- an official of the Ministry with the Minister's written authority -/
  | official
  /-- the prison or any other body -/
  | other
  deriving DecidableEq, Repr

/-- Whose ruling is a ruling of the Ministry (law on administration čl. 56, 70). -/
def OfMinistry (d : Decider) : Prop := d = .minister ∨ d = .official

/-- Čl. 99 st. 7 (quoted above). Condition: within 15 days. Compliant: the Minister decides. -/
def toMinister : Norm Appeal Decider :=
  { source := executionLaw "čl. 99 st. 7"
    scope := fun s => s.days ≤ 15
    deontic := .duty fun _ c => c = .minister }

/-- Čl. 133 st. 1 (quoted above), for a reading of who rules for the Ministry. Condition: within 15 days. -/
def toMinistry (rules : Decider → Prop) : Norm Appeal Decider :=
  { source := zenica "čl. 133 st. 1"
    scope := fun s => s.days ≤ 15
    deontic := .duty fun _ c => rules c }

/-- The Minister rules on the appeal: a ruling of the Minister and of the Ministry. Nothing collides. -/
theorem not_genuine : ¬ GenuineConflict toMinister (toMinistry OfMinistry) :=
  fun ⟨_, h⟩ => h.1.2.2 .minister ⟨rfl, Or.inl rfl⟩

/-- Control, the reading not taken: 'the Ministry' is an official and not the Minister. -/
theorem conflict_if_apart : GenuineConflict toMinister (toMinistry fun c => c = .official) :=
  genuine (s := ⟨1⟩)
    ⟨Norm.applies_of_no_exceptions rfl (show 1 ≤ 15 by decide), Norm.applies_of_no_exceptions rfl (show 1 ≤ 15 by decide),
      fun _ h => Decider.noConfusion (h.1.symm.trans h.2)⟩
    rfl rfl (fun h => h) (fun h => h)

end BihLaw.Findings.Bih4245
