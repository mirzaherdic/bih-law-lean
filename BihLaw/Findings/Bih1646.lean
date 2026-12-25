import BihLaw.Findings.Bih1645

/-!
# BIH-1646: a ramp over a height difference of at most 76 cm in Kanton 10: a slope up to 1:12 (8,3 %) allowed (K10 Uredba 2/17 čl. 10 st. 4) and at most 6 % (FBiH Uredba 48/09 čl. 10 st. 2 tač. 1)

Formalized in MH-1217. Acts, buildings and departures: `Bih1645`.

* K10 čl. 10 st. 2 tač. 1: 'dopušteni nagib do uključivo 1:20 (5%)'; st. 4: 'Iznimno, za visinsku razliku do uključivo 76 cm, dopušteni nagib
  smije biti do uključivo 1:12 (8,3%).'
* FBiH čl. 10 st. 1: 'Kosina se koristi kao uvjet pristupačnosti za potrebe savladavanja visinske razlike u unutarnjem ili vanjskom
  prostoru.' St. 2: 'Kosina mora omogućavati ispunjavanje sljedećih uvjeta, odnosno imati: 1) dopušteni nagib do max. 6%'. No exception for
  small differences.

**Permission and duty.** St. 4 is worded as leave ('dopušteni nagib smije biti'). An investor who builds at 5 % honours both
(`both_met_at_five`); what clashes is the leave to build steeper and the federal ceiling.

**FBiH čl. 1 st. 2** (the decree does not limit 'uvjeta većeg stepena pristupačnosti') does not reach this pair: a steeper ramp is harder to climb,
so 8,3 % is a condition of a lesser degree.

**The drawings.** The annexes show ramps as examples ('Primjer rampe'); the measure is in the text.

**K10 čl. 67** is weighed in BIH-1645: a clause of the canton's by-law does not settle a pair with a by-law of the Federation. Were it
effective, nothing would collide (`no_collision_if_ended`).
-/

namespace BihLaw.Findings.Bih1646

open BihLaw Patterns Bih1645

/-- An access ramp of a building in Kanton 10. -/
structure Ramp where
  building : Building
  /-- Height difference it covers, in cm. -/
  riseCm : Nat
  outdoor : Bool
  /-- Outdoors, the conditions for a ramp over more than 120 cm exist ('kada za to postoje uvjeti', K10 čl. 10 st. 5; MH-1497). -/
  highRampPossible : Bool
  deriving DecidableEq, Repr

/-- K10 čl. 10 st. 4 (quoted above). Conditions encoded: a building of the cantonal decree (čl. 1 st. 2, čl. 5); a ramp over at most 76 cm.
Exceptions: čl. 49 st. 4, 52, 53 (added in MH-1497). Allowed: a slope up to 8,30 %. -/
def steepAllowed : Norm Ramp (Qty .basisPoint) :=
  { source := cantonSrc "čl. 10 st. 4"
    enacted := 20170308
    scope := fun r => r.building.covered ∧ r.building.cantonalPermit = true ∧ r.riseCm ≤ 76
    exceptions := departures cantonSrc Ramp.building
    overrides := fun src => src.act = (federalSrc "").act
    deontic := Patterns.mayUpTo fun _ => pct 8 30 }

/-- FBiH čl. 10 st. 2 tač. 1 (quoted above). Conditions encoded: a building of čl. 5; a ramp, whatever the height. Exceptions: čl. 49 st. 4,
52, 53. Compliant: a slope of at most 6 %. -/
def slopeCeiling : Norm Ramp (Qty .basisPoint) :=
  { source := federalSrc "čl. 10 st. 2 tač. 1"
    enacted := 20090804
    scope := fun r => r.building.covered
    exceptions := departures federalSrc Ramp.building
    deontic := Patterns.atMost fun _ => pct 6 }

/-- The ramp at the entrance of the school, over 60 cm. -/
def witness : Ramp := { building := school, riseCm := 60, outdoor := true, highRampPossible := true }

theorem collide : Collide steepAllowed slopeCeiling witness :=
  ⟨⟨⟨Or.inl rfl, rfl, by decide⟩, no_departure rfl rfl rfl⟩, ⟨Or.inl rfl, no_departure rfl rfl rfl⟩,
    Patterns.clash_mayUpTo_atMost (by decide)⟩

/-- Witness: a school in Livno with a municipal permit has a ramp of 8 % over 60 cm. The cantonal decree allows it, the federal decree
allows at most 6 %. Two legal orders, and no clause that orders them. -/
theorem conflict : GenuineConflict steepAllowed slopeCeiling :=
  ⟨witness, collide, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A ramp of 5 % is within both measures. -/
theorem both_met_at_five : pct 5 ≤ pct 6 ∧ pct 5 ≤ pct 8 30 := by decide

/-- If the canton can end the application of the federal decree (BIH-1645), nothing collides. -/
theorem no_collision_if_ended (r : Ramp) : ¬ Collide steepAllowed (ifEnded Ramp.building slopeCeiling) r :=
  no_collision_of_ended (a := steepAllowed) (n := slopeCeiling) (fun _ h => h.2.1) r

end BihLaw.Findings.Bih1646
