import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FeatureDemo

MH-374: the fictional control for finite features in the discovery adapter. A **DEMO** law (no real
act) sets a filing fee by the value of the claim, and a lower fee for associations:

* čl. 1 st. 1: 100 KM for a value up to 1.000 KM; čl. 1 st. 2: 300 KM above 1.000 KM;
* čl. 2: an association (udruženje) pays 50 KM.

Whether the filer is an association is a yes/no **feature**, not a measure. On the value alone the two
bands of čl. 1 never meet and čl. 2 has no threshold, so a grid on the measure alone sees no overlap:
the overlap is **feature-only** (an association filing a claim of 0 KM falls under čl. 1 st. 1 and
čl. 2). The search over both feature values finds it (`broken_found`, `broken_collide`); the repaired
law, where čl. 2 is written as an exception to čl. 1 ('osim udruženja'), is verified clean for every
feature value and every value (`repaired_consistent`, `repaired_complete`, `repaired_apart`).
-/

namespace BihLaw.Discovery.FeatureDemo

open BihLaw.Threshold BihLaw.Discovery

/-- The features: is the filer an association. -/
structure Features where
  udruzenje : Bool
  deriving DecidableEq, Repr

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[⟨false⟩, ⟨true⟩], fun f => by cases f with | mk u => cases u <;> decide⟩

def measures : List Measure := [{ name := "value of the claim", unit := "KM" }]

def lawArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "DEMO Law on Filing Fees", gazette := "DEMO 1/26", article }

/-- čl. 1 st. 1: 100 KM up to 1.000 KM (anyone). -/
def c1_1 : FRule Features Nat := ⟨"čl. 1 st. 1", [⟨fun _ => true, .atom (.cmp 0 .le 1000 "KM")⟩], 100⟩
/-- čl. 1 st. 2: 300 KM above 1.000 KM (anyone). -/
def c1_2 : FRule Features Nat := ⟨"čl. 1 st. 2", [⟨fun _ => true, .atom (.cmp 0 .gt 1000 "KM")⟩], 300⟩
/-- čl. 2: 50 KM for an association, whatever the value. -/
def c2 : FRule Features Nat := ⟨"čl. 2", [⟨fun f => f.udruzenje, .always⟩], 50⟩

/-- The exception of the repaired law: čl. 1 'osim udruženja'. -/
def association : Features → Bool := fun f => f.udruzenje

/-! ## Broken: čl. 1 without the exception -/

def broken : FSchedule Features Nat := ⟨measures, [c1_1, c1_2, c2], (Outcomes.exact Nat).clash⟩

/-- The measure alone (features ignored, čl. 2 left out as a grid without the feature would): clean. -/
theorem measureOnly_clean :
    checkOverlaps (⟨measures, [c1_1.at ⟨false⟩, c1_2.at ⟨false⟩], (Outcomes.exact Nat).clash⟩ : Schedule Nat) = .none := by
  decide

/-- Non-associations: no overlap. -/
theorem broken_none : checkOverlaps (broken.at ⟨false⟩) = .none := by decide

/-- Associations: the feature-only overlap (čl. 1 st. 1 / čl. 2 at 0 KM, čl. 1 st. 2 / čl. 2 above). -/
theorem broken_found : checkOverlaps (broken.at ⟨true⟩) =
    .found [([0], "čl. 1 st. 1", "čl. 2"), ([0], "čl. 2", "čl. 1 st. 1"),
            ([1001], "čl. 1 st. 2", "čl. 2"), ([1001], "čl. 2", "čl. 1 st. 2")] := by decide

/-- The entry is real: an association with a 0 KM claim is under both rules, which fix different fees. -/
theorem broken_collide : c1_1.Holds ⟨true⟩ (Logic.vecFun [0]) ∧ c2.Holds ⟨true⟩ (Logic.vecFun [0]) ∧
    (Outcomes.exact Nat).clash c1_1.out c2.out = true :=
  ⟨by decide, by decide, by decide⟩

/-- And the stored entry is such a pair (`collide_of_found'`: every `found` entry is real). -/
example : ∃ r₁ ∈ broken.rules, ∃ r₂ ∈ broken.rules, r₁.cite = "čl. 1 st. 1" ∧ r₂.cite = "čl. 2" ∧
    r₁.Holds ⟨true⟩ (Logic.vecFun [0]) ∧ r₂.Holds ⟨true⟩ (Logic.vecFun [0]) ∧
      broken.clash r₁.out r₂.out = true :=
  FSchedule.collide_of_found' broken_found (List.Mem.head _)

theorem broken_not_consistent : ¬ broken.Consistent := fun h => by
  have := h ⟨true⟩ (Logic.vecFun [0]) c1_1 c2 (by simp [broken]) (by simp [broken])
    broken_collide.1 broken_collide.2.1
  exact absurd this (by decide)

/-! ## Repaired: čl. 2 as an exception to čl. 1 -/

def repaired : FSchedule Features Nat :=
  ⟨measures, [c1_1.minus [association], c1_2.minus [association], c2], (Outcomes.exact Nat).clash⟩

/-- **Verified clean** for both feature values and every value of the claim. -/
theorem repaired_consistent : repaired.Consistent := FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Every filer, whatever the value, owes some fee. -/
theorem repaired_complete : repaired.Complete .always := FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

/-! The same on BiH-style norms, with the exception as an `Exception` of the norm. -/

structure Filing where
  udruzenje : Bool
  value : Nat
  deriving DecidableEq, Repr

def reading : Reading Filing where
  measures := measures
  read s _ := s.value
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [measures] at hi; omega
    subst this; rfl

def feat (s : Filing) : Features := ⟨s.udruzenje⟩

def n1_1 : Norm Filing Nat := fnorm (Outcomes.exact Nat) reading feat (lawArt "čl. 1 st. 1") c1_1 [(lawArt "čl. 2", association)]
def n2 : Norm Filing Nat := fnorm (Outcomes.exact Nat) reading feat (lawArt "čl. 2") c2 []

/-- The repaired čl. 1 st. 1 and čl. 2 never collide. -/
theorem repaired_apart : ∀ s, ¬ Collide n1_1 n2 s := apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exception they collide (an association, 0 KM). -/
theorem broken_norms_collide :
    Collide (fnorm (Outcomes.exact Nat) reading feat (lawArt "čl. 1 st. 1") c1_1 []) n2 ⟨true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

end BihLaw.Discovery.FeatureDemo
