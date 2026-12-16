import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.PermissionDemo

MH-383: the fictional control for set-valued outcomes and permissions in the discovery adapter. A **DEMO**
law (no real act) sorts purchases by value and urgency:

* čl. 1 (duty): from 100.000 KM the authority must use the open **or** the restricted procedure;
* čl. 2 (duty): from 50.000 KM it must use the open, the restricted **or** the negotiated procedure;
* čl. 3 (permission): in urgent cases it **may** use the negotiated procedure;
* čl. 4 (permission): below 1.000 KM it **may** use the direct agreement.

Outcomes are sets of procedures, lawful by membership (`PermOutcomes.oneOf`). What the control shows:

* čl. 1 and čl. 2 overlap from 100.000 KM, but the open procedure honours both: no collision (with one fixed
  procedure per article, `Outcomes.exact`, it would be one). `setDuties_clean`.
* čl. 3 and čl. 4 are permissions: they never collide (`permissions_apart`).
* čl. 3 against čl. 1 is a **permission against a set-valued duty**: an urgent purchase of 100.000 KM may use the
  negotiated procedure, which čl. 1 does not make lawful. The overlap is feature-only (čl. 3 has no
  threshold); the search over both values of the feature finds it (`broken_found`, real by `collide_of_found'`,
  `broken_not_consistent`), and on the BiH norms it is a `Collide` (`broken_norms_collide`).
* The repaired law limits čl. 3 to purchases below 100.000 KM ('za nabavke manje od 100.000 KM'); it is verified
  clean for both feature values and every value (`repaired_consistent`, `repaired_apart`).
-/

namespace BihLaw.Discovery.PermissionDemo

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

inductive Procedure where
  | otvoreni
  | ograniceni
  | pregovaracki
  | direktni
  deriving DecidableEq, Repr

/-- The features: is the purchase urgent. -/
structure Features where
  hitno : Bool
  deriving DecidableEq, Repr

def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[⟨false⟩, ⟨true⟩], fun f => by cases f with | mk u => cases u <;> decide⟩

def measures : List Measure := [{ name := "value of the purchase", unit := "KM" }]

def O : PermOutcomes (List Procedure) Procedure := PermOutcomes.oneOf Procedure

def lawArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "DEMO Law on Purchases", gazette := "DEMO 2/26", article }

open Procedure in
/-- čl. 1: from 100.000 KM, the open or the restricted procedure (duty). -/
def c1 : FRule Features (Stance × List Procedure) :=
  ⟨"čl. 1", [⟨fun _ => true, .atom (.cmp 0 .ge 100000 "KM")⟩], (.duty, [otvoreni, ograniceni])⟩
open Procedure in
/-- čl. 2: from 50.000 KM, the open, the restricted or the negotiated procedure (duty). -/
def c2 : FRule Features (Stance × List Procedure) :=
  ⟨"čl. 2", [⟨fun _ => true, .atom (.cmp 0 .ge 50000 "KM")⟩], (.duty, [otvoreni, ograniceni, pregovaracki])⟩
/-- čl. 3: in urgent cases the negotiated procedure (permission), whatever the value. -/
def c3 : FRule Features (Stance × List Procedure) :=
  ⟨"čl. 3", [⟨fun f => f.hitno, .always⟩], (.permission, [.pregovaracki])⟩
/-- čl. 4: below 1.000 KM the direct agreement (permission). -/
def c4 : FRule Features (Stance × List Procedure) :=
  ⟨"čl. 4", [⟨fun _ => true, .atom (.cmp 0 .lt 1000 "KM")⟩], (.permission, [.direktni])⟩
/-- čl. 3 as repaired: urgent purchases below 100.000 KM. -/
def c3r : FRule Features (Stance × List Procedure) :=
  ⟨"čl. 3", [⟨fun f => f.hitno, .atom (.cmp 0 .lt 100000 "KM")⟩], (.permission, [.pregovaracki])⟩

/-! ## Two set-valued duties that overlap without clashing, two permissions -/

/-- čl. 1 and čl. 2 overlap from 100.000 KM; the open procedure honours both, so the set-valued search finds
nothing. -/
theorem setDuties_clean :
    (⟨measures, [c1, c2], O.clashS⟩ : FSchedule Features (Stance × List Procedure)).Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- With one fixed procedure per article (the first listed) the same overlap is a collision. -/
theorem exact_would_collide :
    checkOverlaps (⟨measures, [⟨"čl. 1", .atom (.cmp 0 .ge 100000 "KM"), .fixed Procedure.otvoreni⟩,
      ⟨"čl. 2", .atom (.cmp 0 .ge 50000 "KM"), .fixed Procedure.pregovaracki⟩],
      (Outcomes.exact Procedure).clash⟩ : Schedule Procedure) =
    .found [([100000], "čl. 1", "čl. 2"), ([100000], "čl. 2", "čl. 1")] := by decide

/-! ## Broken: čl. 3 without a bound -/

def broken : FSchedule Features (Stance × List Procedure) := ⟨measures, [c1, c2, c3, c4], O.clashS⟩

/-- Not urgent: no overlap (čl. 4 is a permission and meets no duty below 1.000 KM). -/
theorem broken_none : checkOverlaps (broken.at ⟨false⟩) = .none := by decide

/-- Urgent: the permission of čl. 3 against the set-valued duty of čl. 1, from 100.000 KM. Against čl. 2 there is
none (the negotiated procedure is one of its members), against čl. 4 none (two permissions). -/
theorem broken_found : checkOverlaps (broken.at ⟨true⟩) =
    .found [([100000], "čl. 1", "čl. 3"), ([100000], "čl. 3", "čl. 1")] := by decide

/-- The stored entry is real (`collide_of_found'`). -/
example : ∃ r₁ ∈ broken.rules, ∃ r₂ ∈ broken.rules, r₁.cite = "čl. 1" ∧ r₂.cite = "čl. 3" ∧
    r₁.Holds ⟨true⟩ (Logic.vecFun [100000]) ∧ r₂.Holds ⟨true⟩ (Logic.vecFun [100000]) ∧
      broken.clash r₁.out r₂.out = true :=
  FSchedule.collide_of_found' broken_found (List.Mem.head _)

theorem broken_not_consistent : ¬ broken.Consistent := fun h => by
  have := h ⟨true⟩ (Logic.vecFun [100000]) c1 c3 (by simp [broken]) (by simp [broken]) (by decide) (by decide)
  exact absurd this (by decide)

/-! ## Repaired: čl. 3 below 100.000 KM -/

def repaired : FSchedule Features (Stance × List Procedure) := ⟨measures, [c1, c2, c3r, c4], O.clashS⟩

/-- **Verified clean** for both feature values and every value. -/
theorem repaired_consistent : repaired.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-! The same on BiH-style norms (`fmnorm`: the stance decides duty or permission). -/

structure Purchase where
  hitno : Bool
  value : Nat
  deriving DecidableEq, Repr

def reading : Reading Purchase where
  measures := measures
  read s _ := s.value
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [measures] at hi; omega
    subst this; rfl

def feat (s : Purchase) : Features := ⟨s.hitno⟩

def n1 : Norm Purchase Procedure := fmnorm O reading feat (lawArt "čl. 1") c1 []
def n3 : Norm Purchase Procedure := fmnorm O reading feat (lawArt "čl. 3") c3 []
def n3r : Norm Purchase Procedure := fmnorm O reading feat (lawArt "čl. 3") c3r []
def n4 : Norm Purchase Procedure := fmnorm O reading feat (lawArt "čl. 4") c4 []

/-- čl. 1 is a duty, čl. 3 a permission (the stance is the norm's deontic content). -/
example : ∃ f, n1.deontic = .duty f := ⟨_, rfl⟩
example : ∃ f, n3.deontic = .permission f := ⟨_, rfl⟩

/-- Broken: an urgent purchase of 100.000 KM is under both, and the negotiated procedure čl. 3 allows is not
lawful under čl. 1. -/
theorem broken_norms_collide : Collide n1 n3 ⟨true, 100000⟩ :=
  (fmcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Repaired: čl. 1 and čl. 3 never collide. -/
theorem repaired_apart : ∀ s, ¬ Collide n1 n3r s := fmapart_of_none (limit := defaultLimit) assignments (by decide)

/-- Two permissions never collide. -/
theorem permissions_apart : ∀ s, ¬ Collide n3 n4 s := fm_not_collide_of_permissions rfl rfl

end BihLaw.Discovery.PermissionDemo
