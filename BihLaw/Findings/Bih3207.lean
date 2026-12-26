import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3207 (rejected): unpaid fine for an indirect tax misdemeanour collectable up to ten years (state Zakon o postupku indirektnog oporezivanja čl. 38, 39, 114 st. 2) vs deleted from the register after five (state Zakon o prekršajima čl. 40 st. 2)

Decided in MH-2200: no genuine conflict. The one law deals with collecting the debt, the other with the entry in a register.

**The procedure law** ("ZPIO"), Službeni glasnik BiH 89/05, 100/13: a sanction is part of the tax debt (čl. 9 tač. c, 29 st. 2 tač. d) and is collected like it
(čl. 114 st. 2). The right to demand payment ends after five years (čl. 36 tač. b); an act of the Authority interrupts the period, which starts anew (čl. 38);
'Apsolutna zastarjelost nastupa u svakom slučaju po isteku deset godina' (čl. 39).

**The misdemeanour law** ("ZP"), Službeni glasnik BiH 41/07 to 65/20, čl. 40 st. 2: 'Novčana kazna i troškovi postupka će u svakom slučaju biti brisani iz
Registra novčanih kazni nakon proteka pet godina od dana kada su prekršajni nalog ili rješenje o prekršaju postali konačni i izvršni.'

**Why deletion is not the end of the debt.**
* The ZP says both where it means both: čl. 43 st. 6 'novčana kazna brisat će se iz Registra novčanih kazni i neće biti naplaćena'. Čl. 40 st. 2 has the first half only.
* It sets limitation periods under that name: prosecution (čl. 22), protective measures (čl. 23). For the execution of a fine it has none.
* Čl. 42 st. 4 lets the entity tax administrations collect 'bilo koji iznos evidentiran u Registru novčanih kazni'. For indirect tax misdemeanours the special st. 6
  names no register: the Authority collects 'po Zakonu o postupku prinudne naplate indirektnih poreza', and čl. 22 st. 1 of that law sends to the ZPIO.
* What hangs on the entry is in čl. 41 (vehicle registration, driving licence, tenders).
* The RS Zakon o prekršajima, built the same way, has a deletion after five years (čl. 229 st. 3) beside a limitation of execution (čl. 100): two things.
If the deletion did end the debt, the two would collide (`conflict_if_debt_ends`).
-/

namespace BihLaw.Findings.Bih3207

open BihLaw

/-- An unpaid fine for a misdemeanour of a law of BiH. Times in full months. -/
structure Case where
  indirectTax : Bool
  /-- Since the decision became final and enforceable, when the period for payment is taken to begin. -/
  sinceFinal : Nat
  /-- Since the last act that interrupted the period (ZPIO čl. 38), or since it began. -/
  running : Nat
  deriving Repr

/-- What the authorities may do about the fine. -/
inductive Act where
  /-- Keep it entered in the Registar novčanih kazni. -/
  | keepEntry
  /-- Collect it by force. -/
  | collect
  deriving Repr, DecidableEq

/-- ZPIO čl. 114 st. 2 with čl. 9 tač. c, 36, 38 and 39. Condition: an indirect tax misdemeanour. -/
def collection : Norm Case Act :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o postupku indirektnog oporezivanja",
                gazette := "Službeni glasnik BiH 89/05, 100/13", article := "čl. 114 st. 2, čl. 38, čl. 39" }
    enacted := 20051231
    scope := fun c => c.indirectTax = true
    deontic := .permission fun c a => a = .collect ∧ c.running < 60 ∧ c.sinceFinal < 120 }

/-- ZP čl. 40 st. 2 (quoted above): no entry in the register after five years. -/
def deletion : Norm Case Act :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o prekršajima",
                gazette := "Službeni glasnik BiH 41/07, 18/12, 36/14, 81/15, 65/20", article := "čl. 40 st. 2" }
    enacted := 20070612
    scope := fun _ => True
    deontic := .duty fun c a => a = .keepEntry → c.sinceFinal < 60 }

/-- Collecting never breaks the order to delete the entry. -/
theorem not_genuine : ¬ GenuineConflict collection deletion := by
  intro ⟨_, ⟨_, _, a, ha, hn⟩, _⟩
  exact hn fun hk => Act.noConfusion (ha.1.symm.trans hk)

/-- The reading not taken: the deletion ends the debt too. -/
def deletionEndsDebt : Norm Case Act := { deletion with deontic := .duty fun c _ => c.sinceFinal < 60 }

/-- Final seven years ago; an order for enforced collection interrupted the period in the third year. -/
def witness : Case := { indirectTax := true, sinceFinal := 84, running := 50 }

theorem conflict_if_debt_ends : GenuineConflict collection deletionEndsDebt :=
  have h := unsettled_specialis_posterior (a := collection) (b := deletionEndsDebt)
    ⟨rfl, rfl, fun _ _ => trivial, { witness with indirectTax := false }, trivial, fun h => Bool.noConfusion h⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial, .collect,
    ⟨rfl, by decide, by decide⟩, fun hc : (84 : Nat) < 60 => absurd hc (by decide)⟩, h.1, h.2⟩

end BihLaw.Findings.Bih3207
