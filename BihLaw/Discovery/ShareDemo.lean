import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ShareDemo

MH-387: the fictional control for bounds that are a **share of a measure** in the discovery adapter. A **DEMO**
law (no real act) limits the deposit a buyer may ask of bidders, in fening, by the value of the purchase:

* čl. 1 (permission): the buyer **may** ask a deposit of up to 5 % of the value of the purchase;
* čl. 2 (duty): for purchases below 50.000 KM the deposit **may not exceed** 1.000 KM;
* čl. 3 (duty): from 10.000 KM a deposit of **at least** 300 KM is required;
* čl. 4 (duty): the deposit **may not exceed** 2 % of the value.

What the control shows:

* čl. 1 against čl. 2 is a **share bound against a constant bound**. 5 % of the value passes 1.000 KM only from
  20.000,20 KM on, inside the band of čl. 2 (below 50.000 KM). That point is no threshold of either article, so a
  grid of the written thresholds alone (0 and 50.000 KM) sees no clash (`naive_grid_misses`). The probe's
  condition has the **derived threshold** 2.000.020 fening (`clashSC`, `share_lt_iff`), and the search finds the
  clash there (`broken_found`, real by `sclash_of_found`); on the BiH norms it is a `Collide`
  (`broken_norms_collide`).
* The repaired law raises the ceiling of čl. 2 to 2.500 KM (5 % of 50.000 KM). The share then stays under it in
  the whole band, and the search verifies that for every value (`repaired_consistent`, `repaired_apart`).
* čl. 3 against čl. 4 is a **duty against a duty**: 2 % of the value is below the floor of 300 KM until 15.000 KM,
  so from 10.000 KM to 15.000 KM no deposit honours both (`floor_found`, at 10.000 KM).
* čl. 1 against čl. 4 compares **two shares of one measure** (5 % allowed, 2 % required). MH-394 decides that
  comparison by a finite case split (`Lim.lt2`, `shareLtShare`): from `⌈q·q'/(p'q − pq')⌉` = 34 fening on the
  larger share is always above the smaller, and below it the values where it is are listed. The clash starts at
  20 fening, where 5 % is 1 fening and 2 % is 0 (`two_shares_found`, real by `two_shares_real`).
* čl. 5 (a permission of 3 %) against čl. 4 shows why this is **not one threshold**: 3 % is above 2 % at 34 fening,
  not at 50 fening (both 1 fening), and again from 67 fening on (`not_one_threshold`). The split decides it
  exactly (`three_two_found`).
* čl. 1 against čl. 6 (a duty of at most 10 %) is clean for every value: 5 % never passes 10 % of the same value
  (`within_consistent`).
* čl. 1 against čl. 7, a duty of at most 2 % of **another measure** (the buyer's budget), is still refused as
  `unsupported` (`two_measures_unsupported`): the grid does not compare two measures.
-/

namespace BihLaw.Discovery.ShareDemo

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- No features: one assignment. -/
def assignments : BihLaw.Search.Enumeration Unit := ⟨[()], fun f => by cases f; decide⟩

def measures : List Measure := [{ name := "value of the purchase", unit := "fening" }]

def lawArt (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "DEMO Law on Deposits", gazette := "DEMO 3/26", article }

/-- čl. 1: a deposit of up to 5 % of the value (permission), whatever the value. -/
def c1 : FRule Unit (Stance × SBound) :=
  ⟨"čl. 1", [⟨fun _ => true, .always⟩], (.permission, { hi := some (.share 0 5 100) })⟩
/-- čl. 2: below 50.000 KM, a deposit of at most 1.000 KM (duty). -/
def c2 : FRule Unit (Stance × SBound) :=
  ⟨"čl. 2", [⟨fun _ => true, .atom (.cmp 0 .lt 5000000 "fening")⟩], (.duty, { hi := some (.const 100000) })⟩
/-- čl. 3: from 10.000 KM, a deposit of at least 300 KM (duty). -/
def c3 : FRule Unit (Stance × SBound) :=
  ⟨"čl. 3", [⟨fun _ => true, .atom (.cmp 0 .ge 1000000 "fening")⟩], (.duty, { lo := 30000 })⟩
/-- čl. 4: a deposit of at most 2 % of the value (duty). -/
def c4 : FRule Unit (Stance × SBound) :=
  ⟨"čl. 4", [⟨fun _ => true, .always⟩], (.duty, { hi := some (.share 0 2 100) })⟩
/-- čl. 2 as repaired: below 50.000 KM, at most 2.500 KM. -/
def c2r : FRule Unit (Stance × SBound) :=
  ⟨"čl. 2", [⟨fun _ => true, .atom (.cmp 0 .lt 5000000 "fening")⟩], (.duty, { hi := some (.const 250000) })⟩

/-! ## A share permission against a constant ceiling: found at the derived threshold -/

/-- The clash of čl. 1 and čl. 2 is the threshold condition "value ≥ 2.000.020 fening": 5 % of 2.000.019 fening
is 100.000 fening when rounded down, of 2.000.020 fening 100.001. -/
theorem derived_threshold :
    clashSC measures c1.out c2.out = .and (.not (.atom (.cmp 0 .lt 0 "fening")))
      (.or (.not .always) (.not (.atom (.cmp 0 .lt 2000020 "fening")))) := by rfl

/-- A grid of the written thresholds alone (0 and 50.000 KM) sees no clash of čl. 1 and čl. 2. -/
theorem naive_grid_misses :
    ¬ (pairCond measures c1 c2 ()).Holds (Logic.vecFun [0]) ∧
      ¬ (pairCond measures c1 c2 ()).Holds (Logic.vecFun [5000000]) := by decide

/-- The search, whose grid has the derived threshold, finds it. -/
theorem broken_found : checkGaps (probe measures []) (pairCond measures c1 c2 ()) = .found [[2000020]] := by
  decide

/-- The found point is a real clash: both apply, and čl. 1 allows a deposit čl. 2 forbids. -/
theorem broken_real : c1.Holds () (Logic.vecFun [2000020]) ∧ c2.Holds () (Logic.vecFun [2000020]) ∧
    PermOutcomes.bounds.clashS (c1.out.1, c1.out.2.at (Logic.vecFun [2000020]))
      (c2.out.1, c2.out.2.at (Logic.vecFun [2000020])) = true :=
  sclash_of_found broken_found (List.Mem.head _)

theorem broken_not_consistent : ¬ SConsistent [c1, c2] := fun h => by
  have := h () _ c1 c2 (List.Mem.head _) (List.Mem.tail _ (List.Mem.head _)) broken_real.1 broken_real.2.1
  rw [broken_real.2.2] at this
  cases this

/-! ### On BiH norms -/

/-- A purchase, by its value in fening. -/
structure Purchase where
  value : Nat
  deriving DecidableEq, Repr

def reading : Reading Purchase where
  measures := measures
  read s _ := s.value
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [measures] at hi; omega
    subst this; rfl

def feat (_ : Purchase) : Unit := ()

abbrev n1 : Norm Purchase Nat := fsnorm reading feat (lawArt "čl. 1") c1 []
abbrev n2 : Norm Purchase Nat := fsnorm reading feat (lawArt "čl. 2") c2 []
abbrev n2r : Norm Purchase Nat := fsnorm reading feat (lawArt "čl. 2") c2r []

/-- A purchase of 20.000,20 KM: čl. 1 allows a deposit of 1.000,01 KM, čl. 2 forbids more than 1.000 KM. -/
theorem broken_norms_collide : Collide n1 n2 ⟨2000020⟩ :=
  (fscollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-! ## The repair: verified clean for every value -/

theorem repaired_consistent : SConsistent [c1, c2r] :=
  sconsistent_of_none (ms := measures) (limit := defaultLimit) assignments (by decide)

theorem repaired_apart : ∀ s, ¬ Collide n1 n2r s :=
  fsapart_of_none (limit := defaultLimit) assignments (by decide)

/-! ## Two duties: a share ceiling below a constant floor -/

/-- From 10.000 KM to below 15.000 KM, 2 % of the value is below 300 KM: no deposit honours čl. 3 and čl. 4. -/
theorem floor_found :
    checkGaps (probe measures []) (pairCond measures c3 c4 ()) = .found [[1000000]] := by decide

/-! ## Two shares of one measure: decided (MH-394) -/

/-- čl. 5: a deposit of up to 3 % of the value (permission). -/
def c5 : FRule Unit (Stance × SBound) :=
  ⟨"čl. 5", [⟨fun _ => true, .always⟩], (.permission, { hi := some (.share 0 3 100) })⟩
/-- čl. 6: a deposit of at most 10 % of the value (duty). -/
def c6 : FRule Unit (Stance × SBound) :=
  ⟨"čl. 6", [⟨fun _ => true, .always⟩], (.duty, { hi := some (.share 0 10 100) })⟩

/-- 2 % below 5 % of one value: from 34 fening on always, and below it at 20–33 fening. -/
theorem two_shares_split :
    Lim.lt2 measures (.share 0 2 100) (.share 0 5 100) =
      .or (.atom (.cmp 0 .ge 34 "fening")) (eqAny 0 "fening" (List.range' 20 14)) := by rfl

/-- A permission of 5 % against a duty of 2 % of the same value: the clash starts at 20 fening. -/
theorem two_shares_found :
    checkGaps (probe measures []) (pairCond measures c1 c4 ()) =
      .found ((List.range' 20 15).map fun k => [k]) := by decide

/-- At 20 fening čl. 1 allows a deposit of 1 fening and čl. 4 allows none. -/
theorem two_shares_real : c1.Holds () (Logic.vecFun [20]) ∧ c4.Holds () (Logic.vecFun [20]) ∧
    PermOutcomes.bounds.clashS (c1.out.1, c1.out.2.at (Logic.vecFun [20]))
      (c4.out.1, c4.out.2.at (Logic.vecFun [20])) = true :=
  sclash_of_found two_shares_found (List.Mem.head _)

/-- 3 % against 2 % of one value is no single threshold: a clash at 34 fening, none at 50, again at 67. -/
theorem not_one_threshold :
    (pairCond measures c5 c4 ()).Holds (Logic.vecFun [34]) ∧
      ¬ (pairCond measures c5 c4 ()).Holds (Logic.vecFun [50]) ∧
      (pairCond measures c5 c4 ()).Holds (Logic.vecFun [67]) := by decide

set_option maxRecDepth 8000 in
/-- The case split finds the clashes of 3 % against 2 % at 34–49 fening and from 67 fening on (the grid's points
up to `⌈q·q'/(p'q − pq')⌉` = 100 fening), and none from 50 to 66 fening. -/
theorem three_two_found :
    checkGaps (probe measures []) (pairCond measures c5 c4 ()) =
      .found ((List.range' 34 16 ++ List.range' 67 34).map fun k => [k]) := by decide

/-- 5 % allowed never passes 10 % required, for every value. -/
theorem within_consistent : SConsistent [c1, c6] :=
  sconsistent_of_none (ms := measures) (limit := defaultLimit) assignments (by decide)

/-! ## Shares of two measures: still refused -/

/-- The value of the purchase and the buyer's budget. -/
def measures2 : List Measure := measures ++ [{ name := "budget of the buyer", unit := "fening" }]

/-- čl. 7: a deposit of at most 2 % of the buyer's budget (duty). -/
def c7 : FRule Unit (Stance × SBound) :=
  ⟨"čl. 7", [⟨fun _ => true, .always⟩], (.duty, { hi := some (.share 1 2 100) })⟩

/-- 5 % of the value against 2 % of the budget compares two measures; the adapter answers `unsupported`. -/
theorem two_measures_unsupported :
    checkGaps (probe measures2 []) (pairCond measures2 c1 c7 ()) =
      .unsupported [.computed "shares of two measures compared"] := by decide

end BihLaw.Discovery.ShareDemo
