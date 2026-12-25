import BihLaw.Findings.Bih1645CrossCheck

/-!
# BIH-1646, cross-check (MH-1497)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A ramp for a height difference of at most 76 cm: the decree of Kanton 10 lets it be as steep as 1:12, the federal decree
caps every ramp at 6 %. The buildings and the exceptions of the two decrees are those of `Bih1645CrossCheck`.
-/

namespace BihLaw.Findings.Bih1646CrossCheck

open Bih1645CrossCheck

/-- A ramp in a building. 'Rampa' and 'kosina' are one thing: FBiH čl. 9 'rampa (u daljnjem tekstu: kosina)'. -/
structure Situation where
  building : Building
  /-- a ramp is the accessibility element chosen for the height difference (čl. 9 of both: 'mogu se koristiti') -/
  rampUsed : Bool
  /-- the height difference, in centimetres -/
  height : Nat

/-- The slope built: `rise` over a horizontal `run`, in one unit. -/
structure Slope where
  rise : Nat
  run : Nat

/-- An exception of the building, carried to the ramp in it. -/
def lift (e : Exception Building) : Exception Situation where
  source := e.source
  holds s := e.holds s.building

/-- K10 čl. 10 st. 4: 'Iznimno, za visinsku razliku do uključivo 76 cm, dopušteni nagib smije biti do uključivo 1:12
(8,3%).' Both ways the paragraph writes the limit are required, the ratio and the percentage. It departs from st. 2 item
1 ('do uključivo 1:20 (5%)') and holds indoors and outdoors (st. 1: 'u unutarnjem ili vanjskom prostoru'). -/
def steeperRampAllowed : Norm Situation Slope where
  source := k10Source "čl. 10 st. 4"
  enacted := k10InForce
  scope s := CantonalCovers s.building ∧ BeingBuilt s.building ∧ s.rampUsed = true ∧ s.height ≤ 76
  exceptions := k10Exceptions.map lift
  overrides := fun src => src.act = fbihAct
  deontic := .permission fun _ c => 0 < c.run ∧ 12 * c.rise ≤ c.run ∧ 1000 * c.rise ≤ 83 * c.run

/-- FBiH čl. 10 st. 2 item 1: 'Kosina mora omogućavati ispunjavanje sljedećih uvjeta, odnosno imati: 1) dopušteni nagib do
max. 6%'. St. 1 has no limit of height and the article no exception for low ramps. Čl. 1 st. 2 (conditions 'većeg stepena
pristupačnosti' are not limited) saves flatter ramps, which the cap admits anyway, not steeper ones. -/
def slopeCap : Norm Situation Slope where
  source := fbihSource "čl. 10 st. 2 tač. 1"
  enacted := fbihInForce
  scope s := FederalCovers s.building ∧ BeingBuilt s.building ∧ s.rampUsed = true
  exceptions := fbihExceptions.map lift
  deontic := .duty fun _ c => 0 < c.run ∧ 100 * c.rise ≤ 6 * c.run

/-- A ramp up 60 cm at the health centre's entrance. -/
def entranceRamp : Situation := ⟨healthCentre, true, 60⟩

/-- **Witness**: a new health centre with a municipal permit in Kanton 10 and a ramp of 8 % for a height difference of 60
cm. The cantonal decree allows it (under 76 cm, up to 1:12); the federal one allows no ramp steeper than 6 %. -/
theorem conflict : GenuineConflict steeperRampAllowed slopeCap := by
  refine ⟨entranceRamp, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨8, 100⟩, ?_, ?_⟩, unsettled_of_order_ne (by decide) id id⟩
  · exact ⟨⟨trivial, Or.inr rfl⟩, Or.inl rfl, rfl, by decide⟩
  · intro e he
    obtain ⟨e', he', rfl⟩ := List.mem_map.1 he
    exact healthCentre_no_k10_exception e' he'
  · exact ⟨trivial, Or.inl rfl, rfl⟩
  · intro e he
    obtain ⟨e', he', rfl⟩ := List.mem_map.1 he
    exact healthCentre_no_fbih_exception e' he'
  · decide
  · decide

end BihLaw.Findings.Bih1646CrossCheck
