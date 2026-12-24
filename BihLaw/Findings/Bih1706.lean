import BihLaw.Defeasible

/-!
# BIH-1706 (rejected): blue card where the passport runs out before the card

State Zakon o strancima (Službeni glasnik BiH 88/15, 34/21, 63/23). Examined in MH-1262.

* čl. 72 st. 3, third sentence: "Ako bi period važenja pasoša nosioca plave karte bio kraći od perioda važenja plave karte, plava karta se izdaje
  najmanje na period važenja pasoša."
* čl. 49 st. 1 tač. b: "pasoš s rokom važenja najmanje tri mjeseca dužim od perioda na koji traži odobrenje privremenog boravka"; čl. 73 st. 1 asks for the
  conditions of čl. 49 for the blue card too; čl. 84 st. 1 tač. a has an application that does not meet them refused.

**Reading.** The law fixes the term of the card (st. 3: 24 months, or the contract and three months), so that term is the period requested. Every
passport shorter than the card then also fails čl. 49 st. 1 tač. b. The third sentence is written for exactly that case and says what follows: the card is
issued. If čl. 49 prevailed, the sentence would never apply. It is the special rule: narrower than the passport condition, which covers every ground
of temporary residence, and also the passport that outlasts the card by less than three months. Čl. 73 st. 1 adds čl. 49 as a whole; it does not
name the passport condition or set čl. 72 st. 3 aside, and čl. 49 stays in force for the blue card in everything else.
-/

namespace BihLaw.Findings.Bih1706

open BihLaw

/-- An application for temporary residence whose other conditions are met. Periods in months. -/
structure Application where
  /-- for the employment of a highly qualified worker (čl. 72, 73) -/
  blueCard : Bool
  /-- the period requested; for the blue card, the term of čl. 72 st. 3 -/
  period : Nat
  passport : Nat
  deriving DecidableEq, Repr

inductive Decision where
  | refuse
  | issue (months : Nat)
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima", gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

/-- Čl. 72 st. 3, third sentence. Conditions: a blue card, a passport valid for less than the card. Compliant: a card for at least the passport's
validity. -/
def cardForPassport : Norm Application Decision :=
  { source := src "čl. 72 st. 3"
    enacted := 20151125
    scope := fun s => s.blueCard = true ∧ s.passport < s.period
    deontic := .duty fun s d => ∃ m, d = .issue m ∧ s.passport ≤ m }

/-- Čl. 49 st. 1 tač. b with čl. 73 st. 1 and čl. 84 st. 1 tač. a. Condition: a passport that does not outlast the period requested by three months, on
any ground of residence. Compliant: refusal. -/
def refuseShortPassport : Norm Application Decision :=
  { source := src "čl. 49 st. 1 tač. b, čl. 73 st. 1, čl. 84 st. 1 tač. a"
    enacted := 20151125
    scope := fun s => s.passport < s.period + 3
    deontic := .duty fun _ d => d = .refuse }

/-- The two do collide: a card of 24 months, a passport valid for 20. -/
theorem collide : Collide cardForPassport refuseShortPassport ⟨true, 24, 20⟩ := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl (by decide : 20 < 24 + 3), ?_⟩
  intro d ⟨⟨m, h, _⟩, h'⟩
  have h'' : d = .refuse := h'
  rw [h] at h''
  exact Decision.noConfusion h''

/-- Čl. 72 st. 3 is strictly narrower: every case of it is a case of the passport condition, but not the family member with the same
passport. -/
theorem more_specific : MoreSpecific cardForPassport refuseShortPassport :=
  ⟨fun _ h => Nat.lt_of_lt_of_le h.2 (Nat.le_add_right _ 3),
    ⟨false, 24, 20⟩, (by decide : 20 < 24 + 3), fun h => Bool.noConfusion h.1⟩

theorem settled : Settled cardForPassport refuseShortPassport :=
  settled_specialis_within_act rfl rfl rfl more_specific (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The rejection: lex specialis decides every collision. -/
theorem not_genuine : ¬ GenuineConflict cardForPassport refuseShortPassport :=
  fun ⟨_, h⟩ => not_genuine_of_settled (Or.inl settled) h

end BihLaw.Findings.Bih1706
