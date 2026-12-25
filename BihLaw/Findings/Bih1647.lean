import BihLaw.Findings.Bih1646

/-!
# BIH-1647: the clear width of an outdoor ramp in Kanton 10: at least 120 cm (K10 Uredba 2/17 čl. 10 st. 2 tač. 2) and exactly 90 cm (FBiH Uredba 48/09 čl. 10 st. 2 tač. 2)

Formalized in MH-1217. Acts, buildings and departures: `Bih1645`; ramps: `Bih1646`.

* K10 čl. 10 st. 2 tač. 2: 'svijetlu širinu od najmanje 120 cm u vanjskom prostoru, odnosno najmanje 90 cm u unutarnjem prostoru'
* FBiH čl. 10 st. 2 tač. 2: 'svijetlu širinu od tačno 90 cm'; st. 1: 'u unutarnjem ili vanjskom prostoru'.
* FBiH čl. 1 st. 2: 'Odredbe ove Uredbe ne mogu predstavljati ograničenje za primjenu uvjeta većeg stepena pristupačnosti kod planiranja i
  projektovanja građevina …'

**The open term.** If a width of at least 120 cm is a condition 'većeg stepena pristupačnosti', the federal measure gives way by its own decree and
nothing collides (`no_collision_if_greater`). The decree does not say.
* For it: the other widths of the decree are minimums (stairs, doors, pedestrian areas), so more room is usually taken as better, and čl. 4
  tač. 7 defines accessibility by unhindered movement.
* Against it: this one width is 'tačno', where the neighbouring items say 'max.' and 'najmanje'. If every wider ramp were more accessible
  in the sense of čl. 1 st. 2, 'tačno' would mean 'najmanje' and lose its effect. A fixed width lets a user reach both handrails, which tač. 7 and
  8 require.
So it is an `OpenTerm`, written as an exception of the federal norm, and the theorem takes as its hypothesis that the body has not
determined the wider ramp to be one.

**K10 čl. 67** is weighed in BIH-1645; were it effective, nothing would collide (`no_collision_if_ended`). Indoors both are met at 90 cm
(`both_met_indoors`).
-/

namespace BihLaw.Findings.Bih1647

open BihLaw Bih1645 Bih1646

/-- Clear width in cm. -/
abbrev Width := Nat

/-- FBiH čl. 1 st. 2: whether the width the cantonal decree asks for at this ramp is a condition of a greater degree of accessibility. -/
def greaterDegree : OpenTerm Ramp :=
  { term := "uvjeta većeg stepena pristupačnosti"
    source := federalSrc "čl. 1 st. 2"
    decidedBy := "the body that issues the building permit and the reviewer of the design, under court review"
    why := "the decree gives no measure of the degree; a wider ramp gives more room, a ramp of the exact width keeps both handrails within reach" }

/-- K10 čl. 10 st. 2 tač. 2 (quoted above), the outdoor half. Conditions encoded: a building of the cantonal decree; an outdoor ramp, over at
most 120 cm (čl. 10 st. 1) or over more where the conditions for it exist (st. 5; the height was added in MH-1497).
Exceptions: čl. 49 st. 4, 52, 53. Compliant: at least 120 cm. -/
def atLeast120 : Norm Ramp Width :=
  { source := cantonSrc "čl. 10 st. 2 tač. 2"
    enacted := 20170308
    scope := fun r => r.building.covered ∧ r.building.cantonalPermit = true ∧ r.outdoor = true ∧
      (r.riseCm ≤ 120 ∨ r.highRampPossible = true)
    exceptions := departures cantonSrc Ramp.building
    overrides := fun src => src.act = (federalSrc "").act
    deontic := .duty fun _ w => 120 ≤ w }

/-- FBiH čl. 1 st. 2 as an exception of the federal width. -/
def greaterException : Exception Ramp :=
  { source := federalSrc "čl. 1 st. 2", holds := greaterDegree.Holds }

/-- FBiH čl. 10 st. 2 tač. 2 (quoted above). Conditions encoded: a building of čl. 5; a ramp, indoors or outdoors. Exceptions: čl. 1 st. 2
(open term), 49 st. 4, 52, 53. Compliant: exactly 90 cm. -/
def exactly90 : Norm Ramp Width :=
  { source := federalSrc "čl. 10 st. 2 tač. 2"
    enacted := 20090804
    scope := fun r => r.building.covered
    exceptions := greaterException :: departures federalSrc Ramp.building
    deontic := .duty fun _ w => w = 90 }

theorem collide (h : ¬ greaterDegree.Holds witness) : Collide atLeast120 exactly90 witness := by
  refine ⟨⟨⟨Or.inl rfl, rfl, rfl, Or.inl (by decide)⟩, no_departure rfl rfl rfl⟩, ⟨Or.inl rfl, ?_⟩, ?_⟩
  · intro e he
    cases he with
    | head => exact h
    | tail _ he => exact no_departure (src := federalSrc) (b := Ramp.building) (s := witness) rfl rfl rfl e he
  · intro w hw
    have h₁ : 120 ≤ w := hw.1
    rw [show w = 90 from hw.2] at h₁
    exact absurd h₁ (by decide)

/-- Witness: the outdoor ramp of a school in Livno with a municipal permit. The cantonal decree asks for a clear width of at least 120 cm,
the federal one for exactly 90 cm, and the wider ramp has not been determined to be a condition of a greater degree of accessibility. No width
meets both. Two legal orders, and no clause that orders them. -/
theorem conflict (h : ¬ greaterDegree.Holds witness) : GenuineConflict atLeast120 exactly90 :=
  ⟨witness, collide h, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Determined the other way, the federal width gives way. -/
theorem no_collision_if_greater (r : Ramp) (h : greaterDegree.Holds r) : ¬ Collide atLeast120 exactly90 r :=
  fun hc => hc.2.1.2 _ (List.Mem.head _) h

/-- If the canton can end the application of the federal decree (BIH-1645), nothing collides. -/
theorem no_collision_if_ended (r : Ramp) : ¬ Collide atLeast120 (ifEnded Ramp.building exactly90) r :=
  no_collision_of_ended (a := atLeast120) (n := exactly90) (fun _ h => h.2.1) r

/-- Indoors the cantonal minimum is 90 cm: that width meets both. -/
theorem both_met_indoors : ∃ w : Width, 90 ≤ w ∧ w = 90 := ⟨90, by decide, rfl⟩

end BihLaw.Findings.Bih1647
