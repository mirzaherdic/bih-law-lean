import BihLaw.Findings.Bih4500

/-!
# BIH-4502: insulin pump and ketone strips in type 1 diabetes, only up to 26 (Kanton Sarajevo, Uredba 22/20 čl. 58 st. 1, čl. 55) vs no different treatment by age in health care (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-3810 with the frame of BIH-4500 (`Bih4500.byDecree`): why the decree orders a refusal, čl. 7, the funds of čl. 2 st. 2 and the priority rules are explained there. The result rests on the two open terms of čl. 5 of the state law.

**The pump.** Čl. 58 st. 1: 'Osiguranom licu do navršenih 26 godina života oboljelom od šećerne bolesti na terapiji insulinom (Diabetes Mellitus tip 1) …'; the List (E 5, row 9 and its notes) repeats the limit ('od 15 do 26 godina'). St. 2 speaks of
persons 'preko 18 godina' only to say which doctors propose; it does not lift the limit of st. 1. St. 8 lets a person who had the pump before 26 keep the supplies: outside the situation, as is pregnancy (BIH-4503).
St. 9: the institute provides only what the federal solidarity fund does not (`fundProvides`).

**The ketone meter and strips.** Čl. 55: 'Osiguranom licu do 26 godina na intenziviranoj inzulinskoj terapiji'; the List (E 5, rows 5 and 6) the same, for type 1 (E10).

**Age** in completed years, so 'do 26' and 'do navršenih 26' both mean under 26. Another reading moves only the edge; the witnesses are 25 and 27.

**ZZD čl. 5** tač. a names 'djeca, omladina' among the groups for temporary special measures; the decree calls the limit neither temporary nor such a measure. `proportionate` supposes that it can be one.
-/

namespace BihLaw.Findings.Bih4502

open BihLaw BihLaw.Findings.Bih3398 BihLaw.Findings.Bih4500

/-- Two insured persons alike but for their age; both claim the pump and the ketone set. -/
structure TwoPatients where
  /-- completed years of the younger claimant (`favoured`) -/
  youngerAge : Nat
  /-- completed years of the older claimant (`other`) -/
  olderAge : Nat
  /-- type 1 diabetes on intensified insulin therapy -/
  intensified : Bool
  /-- One of the findings of čl. 58 st. 1 for an adult ('nezadovoljavajuća glikoregulacija ili ponavljane hipoglikemije …') at the values of the List (three HbA1C of 8,5% or more in 12 months), with the proposal of the doctors of st. 2. -/
  poorControl : Bool
  /-- čl. 6, as in BIH-4500 -/
  insured : Bool
  /-- The federal solidarity fund or another source provides the pump (čl. 58 st. 9). -/
  fundProvides : Bool
  /-- čl. 7, as in BIH-4500 -/
  byException : Bool
  /-- čl. 2 st. 2 -/
  fundsSpent : Bool
  deriving Repr

/-- Čl. 58 st. 1 with the List, for a claimant of 15 or more. -/
def pumpFor (age : Nat) (s : TwoPatients) : Prop :=
  (15 ≤ age ∧ age < 26) ∧ s.intensified = true ∧ s.poorControl = true ∧ s.insured = true ∧ s.fundProvides = false

/-- Čl. 55 with the List. -/
def ketonesFor (age : Nat) (s : TwoPatients) : Prop := age < 26 ∧ s.intensified = true ∧ s.insured = true

/-- Čl. 58 st. 1: 'odobrava se trajno spoljna portabilna insulinska pumpa', to those who meet the conditions. In force 19 June 2020; 39/26 changed st. 4 to 10 only. -/
def pump : Norm TwoPatients Pair :=
  byDecree "čl. 58 st. 1" 20200619 (fun s => pumpFor s.youngerAge s) (fun s => pumpFor s.olderAge s) (fun s => s.byException = true) (fun s => s.fundsSpent = true)

/-- Čl. 55: 'ostvaruje pravo na 10 ketonskih trakica godišnje uz kompatibilni aparat'. In force 19 June 2020; 30/21 only took out a paragraph on who proposes. -/
def ketones : Norm TwoPatients Pair :=
  byDecree "čl. 55" 20200619 (fun s => ketonesFor s.youngerAge s) (fun s => ketonesFor s.olderAge s) (fun s => s.byException = true) (fun s => s.fundsSpent = true)

/-- 25 and 27 years old, the same illness, therapy and findings. -/
def witness : TwoPatients :=
  { youngerAge := 25, olderAge := 27, intensified := true, poorControl := true, insured := true, fundProvides := false, byException := false, fundsSpent := false }

/-- The witness in words: two insured persons with type 1 diabetes on intensified therapy, 25 and 27 years old, have the same poor values over the last 12 months; the same doctors propose the pump for both, early in the year. Neither had one before,
neither is pregnant or planning it, and the federal fund pays for neither. Čl. 58 gives the pump to the younger one only. The state law forbids the institute to treat them differently because of age, unless a court finds the difference justified or
proportionate under čl. 5. -/
theorem conflict (h1 : ¬ (justified TwoPatients).Holds witness) (h2 : ¬ (proportionate TwoPatients).Holds witness) :
    GenuineConflict pump (equalTreatment TwoPatients) :=
  genuine witness h1 h2 ⟨⟨by decide, by decide⟩, rfl, rfl, rfl, rfl⟩ (fun h => absurd h.1.2 (by decide)) (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)

/-- The same two persons claim the ketone meter and the strips: čl. 55 gives them to the younger one only. -/
theorem conflict_ketones (h1 : ¬ (justified TwoPatients).Holds witness) (h2 : ¬ (proportionate TwoPatients).Holds witness) :
    GenuineConflict ketones (equalTreatment TwoPatients) :=
  genuine witness h1 h2 ⟨by decide, rfl, rfl⟩ (fun h => absurd h.1 (by decide)) (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)

/-! ## Controls -/

/-- If a court finds that čl. 5 excepts the age limit, nothing collides, for the pump or the strips. -/
theorem no_collision_if_excepted (s : TwoPatients) (h : (justified TwoPatients).Holds s ∨ (proportionate TwoPatients).Holds s) :
    ¬ Collide pump (equalTreatment TwoPatients) s ∧ ¬ Collide ketones (equalTreatment TwoPatients) s :=
  ⟨no_collision_of_excepted _ s h, no_collision_of_excepted _ s h⟩

/-- Where the exception of čl. 7 is open to both, nothing collides. -/
theorem no_collision_if_exception_open (s : TwoPatients) (h : s.byException = true) :
    ¬ Collide pump (equalTreatment TwoPatients) s ∧ ¬ Collide ketones (equalTreatment TwoPatients) s :=
  ⟨no_collision_of_exception s h, no_collision_of_exception s h⟩

/-- The clash comes from the limit of 26 alone: two claimants of 26 or more are treated alike. -/
theorem no_collision_from_26 (s : TwoPatients) (hy : 26 ≤ s.youngerAge) (ho : 26 ≤ s.olderAge) :
    ¬ Collide pump (equalTreatment TwoPatients) s ∧ ¬ Collide ketones (equalTreatment TwoPatients) s :=
  ⟨no_collision_of_iff s ⟨fun h => absurd h.1.2 (Nat.not_lt.2 hy), fun h => absurd h.1.2 (Nat.not_lt.2 ho)⟩,
    no_collision_of_iff s ⟨fun h => absurd h.1 (Nat.not_lt.2 hy), fun h => absurd h.1 (Nat.not_lt.2 ho)⟩⟩

/-- Where the federal fund provides the pump, the institute gives it to neither and nothing collides. -/
theorem no_collision_if_fund_provides (s : TwoPatients) (h : s.fundProvides = true) : ¬ Collide pump (equalTreatment TwoPatients) s :=
  no_collision_of_iff s ⟨fun k => Bool.noConfusion (h.symm.trans k.2.2.2.2), fun k => Bool.noConfusion (h.symm.trans k.2.2.2.2)⟩

end BihLaw.Findings.Bih4502
