import BihLaw.Findings.Bih3204

/-!
# BIH-3205: 60 days to contest a VAT fine (Zakon o PDV čl. 68 st. 2) vs eight (state Zakon o prekršajima čl. 28 st. 1 tač. l, 31 st. 1): no genuine conflict

Formalized in MH-2202. **Rejected**, for the reason of BIH-3202 and BIH-3204, whose modules hold the acts, the sources and the evidence for ZU čl. 68.

* ZPDV čl. 68 st. 2: 'Zahtjev za reviziju rješenja od strane UIO podnosi se u roku od 60 dana od dana donošenja rješenja …'
* ZP čl. 28 st. 1 tač. l: 'okrivljeni mora zatražiti sudsko odlučivanje o prekršajnom nalogu u roku od osam dana od dana uručenja'; čl. 31 st. 1: otherwise
  'prekršajni nalog postat će konačan i izvršan'.

The 60 days run for a decision by which the Authority imposes a fine in its own procedure. Where the ZP applies, that procedure has ended (ZU čl. 68): the
fine comes by an order, and only the eight days run.

Situation type: a fixed fine served on the day it was issued, so that both periods run from one day.
-/

namespace BihLaw.Findings.Bih3205

open BihLaw BihLaw.Findings.Bih3202 BihLaw.Findings.Bih3204

/-- A fixed misdemeanour fine, issued and served on one day. -/
structure Served where
  vat : Bool
  entityLawsApply : Bool
  deriving Repr

/-- The day, counted from service, on which the fine is contested. -/
abbrev Day := Nat

/-- ZU čl. 68, as in BIH-3202. -/
def procedureEnded : Exception Served := { source := zuSource, holds := fun s => s.entityLawsApply = true }

/-- ZPDV čl. 68 st. 2 with st. 1 tač. 2. Condition: a fine under the VAT law. Allowed: contesting it up to the 60th day. -/
def review : Norm Served Day :=
  { source := zpdvSource "čl. 68 st. 2"
    enacted := 20050101
    scope := fun s => s.vat = true
    exceptions := [procedureEnded]
    deontic := .permission fun _ n => n ≤ 60 }

/-- ZP čl. 28 st. 1 tač. l with čl. 31 st. 1. Condition: the ZP applies (čl. 49). Compliant: contested by the eighth day. -/
def order : Norm Served Day :=
  { source := zpSource "čl. 28 st. 1 tač. l"
    enacted := 20070612
    scope := fun s => s.entityLawsApply = true
    deontic := .duty fun _ n => n ≤ 8 }

theorem not_genuine : ¬ GenuineConflict review order := by
  intro ⟨s, h⟩
  exact not_genuine_of_defeated (Or.inl ⟨procedureEnded, by simp [review], h.1.2.1.1⟩) h

/-! ## Control: the reading not taken -/

/-- Čl. 68 of the law on the Authority ended nothing. -/
def reviewGoesOn : Norm Served Day :=
  { review with scope := fun s => s.vat = true ∧ s.entityLawsApply = true, exceptions := [] }

def witness : Served := ⟨true, true⟩

/-- A fine of 300 KM contested on the thirtieth day. -/
theorem conflict_if_not_ended : GenuineConflict reviewGoesOn order :=
  have h : ¬ Settled reviewGoesOn order ∧ ¬ Settled order reviewGoesOn := unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.2, { witness with vat := false }, rfl, fun h => Bool.noConfusion h.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    30, (by decide : (30 : Nat) ≤ 60), (by decide : ¬ (30 : Nat) ≤ 8)⟩, h.1, h.2⟩

end BihLaw.Findings.Bih3205
