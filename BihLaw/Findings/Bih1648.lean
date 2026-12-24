import BihLaw.Findings.Bih1645

/-!
# BIH-1648 (rejected): the accessible parking place in Kanton 10: 370 × 500 cm, for two cars 590 × 500 cm with 150 cm between (K10 Uredba 2/17 čl. 38 st. 1 tač. 1, 2) and 375 × 500 cm, 625 × 500 cm with 125 cm between (FBiH Uredba 48/09 čl. 38 st. 1 tač. 1, 2)

Examined in MH-1217. Acts, buildings and departures: `Bih1645`.

* K10 čl. 38 st. 1: 'Parkirališno mjesto … mora omogućavati ispunjavanje sljedećih uvjeta, odnosno imati: 1) parkirališno mjesto za jedan
  automobil … veličine 370 × 500 cm …, 2) parkirališno mjesto za dva automobila … veličine 590 × 500 cm s međuprostorom širine 150 cm'
* FBiH čl. 38 st. 1: '1) parking mjesto za parkiranje jednog putničkog vozila … veličine 375 x 500 cm …, 2) parking mjesto za parkiranje dva
  vozila … veličine 625 x 500 cm s međuprostorom širine 125 cm'

**Why rejected: the sizes are the room that must be there, not a room that may not be larger.**
* The place 'mora omogućavati ispunjavanje' the conditions: a place of 375 cm holds one of 370 cm. The room is there so that a wheelchair user can
  get out beside the car (čl. 6 st. 1 of each decree); five centimetres more take nothing from them.
* Where the federal decree fixes a measure that may not be exceeded either way it says 'tačno' (čl. 10 st. 2 tač. 2). These items do not.
* The federal decree says itself that it does not limit conditions of a greater degree of accessibility (čl. 1 st. 2).
So a single place of 375 × 500 cm, and a double one of 625 × 500 cm with 150 cm between, meet both decrees (`both_met`).

`conflict_if_exact` records the reading not taken: were both sizes exact, the pair would be a genuine conflict and the finding should be reopened.
That other items of čl. 38 say 'najmanje' and 'najviše' and these do not is what speaks for it.
-/

namespace BihLaw.Findings.Bih1648

open BihLaw Bih1645

/-- The parking places laid out for the building, in cm: a single one, and a double one with the strip between the cars. All are 500 cm
long in both decrees, or longer. -/
structure Layout where
  single : Nat
  double : Nat
  strip : Nat
  length : Nat
  deriving DecidableEq, Repr

/-- K10 čl. 38 st. 1 tač. 1 and 2 (quoted above). Conditions encoded: a building of the cantonal decree, with accessible places. Exceptions:
čl. 49 st. 4, 52, 53. Compliant: at least these sizes. -/
def cantonal : Norm Building Layout :=
  { source := cantonSrc "čl. 38 st. 1 tač. 1, 2"
    enacted := 20170308
    scope := fun b => b.covered ∧ b.cantonalPermit = true
    exceptions := departures cantonSrc id
    deontic := .duty fun _ l => 370 ≤ l.single ∧ 590 ≤ l.double ∧ 150 ≤ l.strip ∧ 500 ≤ l.length }

/-- FBiH čl. 38 st. 1 tač. 1 and 2 (quoted above). Conditions encoded: a building of čl. 5, with accessible places. Exceptions: čl. 49 st. 4,
52, 53. Compliant: at least these sizes. -/
def federal : Norm Building Layout :=
  { source := federalSrc "čl. 38 st. 1 tač. 1, 2"
    enacted := 20090804
    scope := Building.covered
    exceptions := departures federalSrc id
    deontic := .duty fun _ l => 375 ≤ l.single ∧ 625 ≤ l.double ∧ 125 ≤ l.strip ∧ 500 ≤ l.length }

/-- 375 cm, and 625 cm with 150 cm between. -/
def layout : Layout := { single := 375, double := 625, strip := 150, length := 500 }

theorem both_met : (370 ≤ layout.single ∧ 590 ≤ layout.double ∧ 150 ≤ layout.strip ∧ 500 ≤ layout.length) ∧
    (375 ≤ layout.single ∧ 625 ≤ layout.double ∧ 125 ≤ layout.strip ∧ 500 ≤ layout.length) := by decide

/-- The rejection. -/
theorem not_genuine : ¬ GenuineConflict cantonal federal :=
  Patterns.not_genuine_of_no_clash fun _ h => h layout both_met

/-- Both govern the school: the theorem is not vacuous. -/
theorem both_govern : cantonal.applies school ∧ federal.applies school :=
  ⟨⟨⟨Or.inl rfl, rfl⟩, no_departure rfl rfl rfl⟩, ⟨Or.inl rfl, no_departure rfl rfl rfl⟩⟩

/-! ## The reading not taken -/

def cantonalExact : Norm Building Layout :=
  { cantonal with deontic := .duty fun _ l => l.single = 370 ∧ l.double = 590 ∧ l.strip = 150 ∧ l.length = 500 }

def federalExact : Norm Building Layout :=
  { federal with deontic := .duty fun _ l => l.single = 375 ∧ l.double = 625 ∧ l.strip = 125 ∧ l.length = 500 }

/-- Were the sizes exact, no layout would meet both. -/
theorem conflict_if_exact : GenuineConflict cantonalExact federalExact := by
  refine ⟨school, ⟨both_govern.1, both_govern.2, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro l hl
  have h₁ : l.single = 370 := hl.1.1
  have h₂ : l.single = 375 := hl.2.1
  omega

end BihLaw.Findings.Bih1648
