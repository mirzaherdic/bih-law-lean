import BihLaw.Findings.Bih1646CrossCheck

/-!
# BIH-1647, cross-check (MH-1497)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

The clear width of an outdoor ramp: at least 120 cm in the decree of Kanton 10, 'tačno 90 cm' in the federal one. The
federal decree also says (čl. 1 st. 2) that it does not limit conditions of a greater degree of accessibility. Whether a
wider ramp is such a condition it does not say, and the conflict turns on it.
-/

namespace BihLaw.Findings.Bih1647CrossCheck

open Bih1645CrossCheck

structure Situation where
  building : Building
  /-- a ramp is the accessibility element chosen for the height difference -/
  rampUsed : Bool
  outdoors : Bool
  /-- the height difference, in centimetres -/
  height : Nat
  /-- outdoors, the conditions for a ramp over 120 cm exist ('kada za to postoje uvjeti', K10 čl. 10 st. 5) -/
  highRampPossible : Bool

def lift (e : Exception Building) : Exception Situation where
  source := e.source
  holds s := e.holds s.building

/-- FBiH čl. 1 st. 2: 'Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena
pristupačnosti kod planiranja i projektovanja građevina javne, poslovne, stambene i stambeno-poslovne namjene …'.
Held of a situation: a ramp wider than 90 cm there is a condition of a greater degree of accessibility. -/
def greaterAccessibility : OpenTerm Situation where
  term := "uvjeta većeg stepena pristupačnosti"
  source := fbihSource "čl. 1 st. 2"
  decidedBy := "the body that issues the permit and the reviewer of the design, under inspection and court review"
  why := "the decree gives no measure of the degree of accessibility: more width eases passing and turning, while 'tačno 90 cm' with rails on both sides (čl. 10 st. 2 items 2 and 7) keeps both rails within a wheelchair user's reach"

/-- K10 čl. 10 st. 2 item 2: 'svijetlu širinu od najmanje 120 cm u vanjskom prostoru, odnosno najmanje 90 cm u unutarnjem
prostoru'. St. 1: height differences 'do uključivo 120 cm'; st. 5: outdoors also more, 'uz primjenu uvjeta propisanih u
stavku 2.'. The conduct is the clear width in centimetres. -/
def atLeast120 : Norm Situation Nat where
  source := k10Source "čl. 10 st. 2 tač. 2"
  enacted := k10InForce
  scope s := CantonalCovers s.building ∧ BeingBuilt s.building ∧ s.rampUsed = true ∧ s.outdoors = true ∧
    (s.height ≤ 120 ∨ s.highRampPossible = true)
  exceptions := k10Exceptions.map lift
  overrides := fun src => src.act = fbihAct
  deontic := .duty fun _ w => 120 ≤ w

/-- FBiH čl. 10 st. 2 item 2: 'svijetlu širinu od tačno 90 cm', st. 1: 'u unutarnjem ili vanjskom prostoru'. A wider ramp
complies where čl. 1 st. 2 saves it. -/
def exactly90 : Norm Situation Nat where
  source := fbihSource "čl. 10 st. 2 tač. 2; čl. 1 st. 2"
  enacted := fbihInForce
  scope s := FederalCovers s.building ∧ BeingBuilt s.building ∧ s.rampUsed = true
  exceptions := fbihExceptions.map lift
  deontic := .duty fun s w => w = 90 ∨ (90 < w ∧ greaterAccessibility.Holds s)

/-- An outdoor ramp up 60 cm to the health centre. -/
def outdoorRamp : Situation := ⟨healthCentre, true, true, 60, true⟩

/-- **Witness**: a new health centre with a municipal permit in Kanton 10 and an outdoor ramp for 60 cm. The cantonal
decree asks for at least 120 cm of clear width, the federal for exactly 90 cm. The hypothesis is the open term: the
wider ramp is not held to be a condition of a greater degree of accessibility. -/
theorem conflict (h : ¬ greaterAccessibility.Holds outdoorRamp) : GenuineConflict atLeast120 exactly90 := by
  refine ⟨outdoorRamp, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · exact ⟨⟨trivial, Or.inr rfl⟩, Or.inl rfl, rfl, rfl, Or.inl (by decide)⟩
  · intro e he
    obtain ⟨e', he', rfl⟩ := List.mem_map.1 he
    exact healthCentre_no_k10_exception e' he'
  · exact ⟨trivial, Or.inl rfl, rfl⟩
  · intro e he
    obtain ⟨e', he', rfl⟩ := List.mem_map.1 he
    exact healthCentre_no_fbih_exception e' he'
  · intro w ⟨h1, h2⟩
    have h1 : 120 ≤ w := h1
    rcases h2 with h2 | ⟨_, h2⟩
    · omega
    · exact h h2

/-- Where the wider ramp is held to be more accessible, a width of 120 cm honours both decrees: nothing collides. -/
theorem no_conflict_if_greater (s : Situation) (h : greaterAccessibility.Holds s) :
    ¬ GenuineConflictAt atLeast120 exactly90 s :=
  fun hg => hg.1.2.2 120 ⟨Nat.le_refl 120, Or.inr ⟨by decide, h⟩⟩

end BihLaw.Findings.Bih1647CrossCheck
