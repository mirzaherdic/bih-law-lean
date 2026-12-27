import BihLaw.Patterns.Numeric

/-!
# BIH-3868, cross-check (MH-2598)

Second formalization, written without reading `BihLaw.Findings.Bih3868` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim and `corpus/rs/zakon-o-prekrsajima-republike-srpske/`.

* čl. 60 st. 4: "Ovlašćeni organ može prekršajnim nalogom izreći samo jednu zaštitnu mjeru u najkraćem predviđenom trajanju, kao i
  zaštitnu mjeru oduzimanja predmeta."
* čl. 148 st. 5 (the sports ban inserted by 90/23 čl. 3): "Prekršajnim nalogom uz kaznu se mogu izreći samo zaštitne mjere zabrane
  upravljanja motornim vozilom u najkraćem propisanom trajanju, zabrane prisustvovanja određenim sportskim priredbama u najkraćem
  propisanom trajanju i zaštitna mjera oduzimanja predmeta, kao i kazneni bodovi."
* čl. 148 st. 6 (the sports ban inserted by the same article): for several misdemeanours "u sticaju", the body "može izreći zaštitnu
  mjeru – oduzimanje predmeta, odnosno zabranu upravljanja … i zabranu prisustvovanja …".

**Situation.** An order that imposes a fine (every order does: čl. 148 st. 2 to 4; so "uz kaznu" sets no order apart). Which
measures the law lays down for the misdemeanours of the order limits what may be imposed (čl. 60 st. 1), under both paragraphs.

**Readings.** The conflict needs čl. 148 st. 5 as a permission of each measure it lists. Read only as a list of the kinds an order may
contain, it leaves the number to čl. 60 st. 4 and nothing collides (`no_conflict_if_only_kinds`). Where several misdemeanours are
joined, st. 6 is the narrower rule and prevails (`concurrence_settled`); so the witness is one misdemeanour with both measures.
-/

namespace BihLaw.Findings.Bih3868CrossCheck

open BihLaw

/-- A misdemeanour order with a fine. -/
structure Order where
  /-- the number of misdemeanours it covers -/
  misdemeanours : Nat
  /-- the conditions of a driving ban are met for one of them (čl. 60 st. 1, 63) -/
  drivingAvailable : Bool
  /-- the conditions of a ban on attending sports events are met for one of them (čl. 60 st. 1, 66) -/
  sportsAvailable : Bool
  /-- the conditions of seizure are met (čl. 61) -/
  seizureAvailable : Bool

/-- The protective measures imposed, those for a time by their length in days (`none`: not imposed). -/
structure Measures where
  driving : Option Nat
  sports : Option Nat
  seizure : Bool
  /-- the number of measures of another kind -/
  others : Nat

/-- čl. 63 st. 1: at least 30 days; čl. 66 st. 2: at least a year. The lengths an order may use. -/
def Shortest (m : Measures) : Prop :=
  (m.driving = none ∨ m.driving = some 30) ∧ (m.sports = none ∨ m.sports = some 365)

/-- Only measures whose conditions are met (čl. 60 st. 1). -/
def Available (o : Order) (m : Measures) : Prop :=
  (m.driving.isSome = true → o.drivingAvailable = true) ∧ (m.sports.isSome = true → o.sportsAvailable = true) ∧
    (m.seizure = true → o.seizureAvailable = true)

/-- Measures other than seizure. -/
def besidesSeizure (m : Measures) : Nat :=
  (if m.driving.isSome then 1 else 0) + (if m.sports.isSome then 1 else 0) + m.others

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- čl. 60 st. 4: "samo jednu zaštitnu mjeru u najkraćem predviđenom trajanju, kao i zaštitnu mjeru oduzimanja predmeta". -/
def onlyOne : Norm Order Measures :=
  { source := law "čl. 60 st. 4", enacted := 20140726,
    scope := fun o => 0 < o.misdemeanours,
    deontic := .duty fun _ m => besidesSeizure m ≤ 1 ∧ Shortest m }

/-- čl. 148 st. 5: the three listed measures may be imposed beside the fine, those for a time at their shortest. -/
def listed : Norm Order Measures :=
  { source := law "čl. 148 st. 5", enacted := 20140726,
    scope := fun o => 0 < o.misdemeanours,
    deontic := .permission fun o m => m.others = 0 ∧ Shortest m ∧ Available o m }

/-- One misdemeanour for which a law lays down both bans. -/
def witness : Order := ⟨1, true, true, false⟩

def bothBans : Measures := ⟨some 30, some 365, false, 0⟩

theorem collide : Collide listed onlyOne witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl Nat.one_pos, Norm.applies_of_no_exceptions rfl Nat.one_pos, bothBans, ?_, ?_⟩
  · exact ⟨rfl, ⟨Or.inr rfl, Or.inr rfl⟩, fun _ => rfl, fun _ => rfl, fun h => by cases h⟩
  · intro h
    have h1 : besidesSeizure bothBans ≤ 1 := h.1
    exact absurd h1 (by decide)

/-- An order for one misdemeanour, for which a law lays down both a driving ban and a ban on attending sports events. Čl. 148 st. 5
lets the order contain both, each at its shortest; čl. 60 st. 4 allows one of them only. One act and the same conditions: no rule of
priority decides. -/
theorem conflict : GenuineConflict listed onlyOne :=
  Patterns.genuine_of_one_act_same_scope collide rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h)
    (fun _ h => h)

/-! ## Controls -/

/-- čl. 148 st. 5 read only as the list of the kinds an order may contain. -/
def onlyKinds : Norm Order Measures :=
  { listed with deontic := .duty fun _ m => m.others = 0 ∧ Shortest m }

/-- On that reading an order with one listed measure honours both. -/
theorem no_conflict_if_only_kinds : ¬ GenuineConflict onlyKinds onlyOne :=
  Patterns.not_genuine_of_no_clash fun _ h =>
    h ⟨none, none, false, 0⟩ ⟨⟨rfl, Or.inl rfl, Or.inl rfl⟩, by decide, Or.inl rfl, Or.inl rfl⟩

/-- čl. 148 st. 6: the same measures where several misdemeanours are joined. -/
def joined : Norm Order Measures :=
  { listed with source := law "čl. 148 st. 6", scope := fun o => 1 < o.misdemeanours }

/-- For joined misdemeanours čl. 148 st. 6 is narrower than čl. 60 st. 4 and prevails. -/
theorem concurrence_settled : Settled joined onlyOne :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Nat.lt_of_succ_lt h, witness, Nat.one_pos, Nat.lt_irrefl 1⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Before 90/23 čl. 148 st. 5 named the driving ban and seizure only, and nothing collided. -/
def before2023 : Norm Order Measures :=
  { listed with deontic := .permission fun o m => m.others = 0 ∧ Shortest m ∧ Available o m ∧ m.sports = none }

theorem no_conflict_before_2023 : ¬ GenuineConflict before2023 onlyOne := by
  apply Patterns.not_genuine_of_no_clash
  intro o ⟨m, ⟨ho, hs, _, hn⟩, hbad⟩
  apply hbad
  refine ⟨?_, hs⟩
  unfold besidesSeizure
  rw [ho, hn]
  cases m.driving
  · decide
  · exact Nat.le_refl 1

end BihLaw.Findings.Bih3868CrossCheck
