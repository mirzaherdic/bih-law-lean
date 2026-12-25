import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZzpv151

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zzpv-151.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o zaštiti od požara i vatrogastvu čl. 151 st. 1 tač. 7 and 9, st. 2 tač. 4: which ministry of the interior inspects a store of flammable gas in bottles.

* act: Zakon o zaštiti od požara i vatrogastvu, Službene novine Federacije BiH 64/09, 77/25; jurisdiction `fbih`, rank `law`;
  version: 64/09 with 77/25 applied by this project (čl. 151 is unchanged since 64/09).
* situation: A store of flammable gases in bottles held by a legal person, by its capacity in whole kilograms and by whether the legal person trades in flammable gases.
* measures: kapacitet skladišta zapaljivih gasova u bocama (kg) (kg; čl. 151 st. 1 tač. 7: "skladištima zapaljivih gasova u bocama kapaciteta iznad 5000 kg").
* feature `trades` (yes/no): the legal person that holds the store trades in flammable gases (čl. 151 st. 1 tač. 9: "pravnim licima koja se bave prometom eksplozivnih materija, zapaljivih tečnosti i gasova").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every store of flammable gases in bottles held by a legal person: st. 1 of čl. 150 gives the supervision of the fire protection measures to the federal and the cantonal ministries of the interior (čl. 150 st. 1: "kantonalna ministarstva unutrašnjih poslova vrše poslove inspekcijkog nadzora nad provođenjem mjera zaštite od požara određenih ovim zakonom").
* reading: 'iznad 5000 kg' leaves the end out (gt), 'do 5000 kg' takes it in (le): st. 1 and st. 2 of the article divide the stores at that figure.
* reading: A legal person that trades in flammable gases is inspected as such under st. 1 tač. 9 also in its stores: čl. 2 tač. 29 has 'promet' include 'smještaj … u skladištima, priručnim skladištima i prodavnicama'.
* reading: Each supervision is read as given to one ministry: st. 1 and st. 2 share out the objects, and čl. 151 st. 3 gives the federal cases to federal and the cantonal cases to cantonal inspectors.
* not modelled (unsupported): čl. 151 st. 1 tač. 5, "skladištima zapaljivih tečnosti kapaciteta iznad 1000 m³": cubic metres are no unit of the grid; the same shape as the bottled gas, read by hand with st. 2 tač. 3.
* not modelled (unsupported): čl. 151 st. 1 tač. 6, "skladištima zapaljivih gasova kapaciteta iznad 30 m³": cubic metres; stores up to 30 m³ are not named in st. 2 but fall under its tač. 5 (industrial objects) or tač. 11 (the others), read by hand.
* not modelled (unsupported): čl. 151 st. 2 tač. 2, "nazivne snage do 35 MNJ": megawatts are no unit of the grid; with st. 1 tač. 4 it divides all plants at 35 MW without gap or overlap.
* not modelled (unsupported): čl. 151 st. 2 tač. 11, "koji nisu u kategoriji industrijskih objekata": a residual item; whether it steps back before the special items of st. 1 is a question of reading.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZzpv151

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zaštiti od požara i vatrogastvu (Službene novine Federacije BiH 64/09, 77/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti od požara i vatrogastvu",
    gazette := "Službene novine Federacije BiH 64/09, 77/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the legal person that holds the store trades in flammable gases (čl. 151 st. 1 tač. 9: "pravnim licima koja se bave prometom eksplozivnih materija, zapaljivih tečnosti i gasova") -/
  trades : Bool
  deriving DecidableEq, Repr

/-- trades = false -/
def a0 : Features := ⟨false⟩
/-- trades = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the ministry whose inspectors supervise the fire protection measures. -/
inductive Outcome where
  /-- Federalno ministarstvo unutrašnjih poslova -/
  | federal_
  /-- Kantonalna ministarstva unutrašnjih poslova -/
  | cantonal
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "kapacitet skladišta zapaljivih gasova u bocama (kg)", unit := "kg" }]

/-- čl. 151 st. 1 tač. 7, its own conditions: "skladištima zapaljivih gasova u bocama kapaciteta iznad 5000 kg" -/
def c151_1_7 : FRule Features Outcome :=
  ⟨"čl. 151 st. 1 tač. 7", [⟨fun _ => true, (.atom (.cmp 0 .gt 5000 "kg"))⟩], Outcome.federal_⟩
def g151_1_7 : FRule Features Outcome := c151_1_7
/-- čl. 151 st. 1 tač. 9, its own conditions: "pravnim licima koja se bave prometom eksplozivnih materija, zapaljivih tečnosti i gasova" -/
def c151_1_9 : FRule Features Outcome :=
  ⟨"čl. 151 st. 1 tač. 9", [⟨fun f => decide (f.trades = true), .always⟩], Outcome.federal_⟩
def g151_1_9 : FRule Features Outcome := c151_1_9
/-- čl. 151 st. 2 tač. 4, its own conditions: "u skladištima zapaljivih gasova u bocama kapaciteta do 5000 kg" -/
def c151_2_4 : FRule Features Outcome :=
  ⟨"čl. 151 st. 2 tač. 4", [⟨fun _ => true, (.atom (.cmp 0 .le 5000 "kg"))⟩], Outcome.cantonal⟩
def g151_2_4 : FRule Features Outcome := c151_2_4

def rules : List (FRule Features Outcome) :=
  [g151_1_7, g151_1_9, g151_2_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every store of flammable gases in bottles held by a legal person: st. 1 of čl. 150 gives the supervision of the fire protection measures to the federal and the cantonal ministries of the interior. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 151 st. 1 tač. 9", "čl. 151 st. 2 tač. 4"),
      ([0], "čl. 151 st. 2 tač. 4", "čl. 151 st. 1 tač. 9")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c151_1_7 : Text.g151_1_7.Holds a0 (Logic.vecFun [5001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g151_1_7.cond a0) = .found [[5001]] by decide)
    (List.Mem.head _)

theorem text_reach_c151_1_9 : Text.g151_1_9.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g151_1_9.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c151_2_4 : Text.g151_2_4.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g151_2_4.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A store of flammable gases in bottles held by a legal person, by its capacity in whole kilograms and by whether the legal person trades in flammable gases. -/
structure BottledGasStore where
  /-- the legal person that holds the store trades in flammable gases -/
  trades : Bool
  /-- kapacitet skladišta zapaljivih gasova u bocama (kg), in kg -/
  capacity : Nat
  deriving DecidableEq, Repr

/-- The measures of a `BottledGasStore`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading BottledGasStore where
  measures := Text.measures
  read s _ := s.capacity
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `BottledGasStore`. -/
def feat (s : BottledGasStore) : Features := ⟨s.trades⟩

/-- čl. 151 st. 1 tač. 9, a duty with no exception written elsewhere. -/
abbrev n_c151_1_9 : Norm BottledGasStore Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 151 st. 1 tač. 9") Text.c151_1_9 []

/-- čl. 151 st. 2 tač. 4, a duty with no exception written elsewhere. -/
abbrev n_c151_2_4 : Norm BottledGasStore Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 151 st. 2 tač. 4") Text.c151_2_4 []

theorem collide_c151_1_9_c151_2_4 : Collide n_c151_1_9 n_c151_2_4 ⟨true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 151 st. 1 tač. 9 only, one under čl. 151 st. 2 tač. 4 only): no
priority rule settles the collision. -/
theorem genuine_c151_1_9_c151_2_4 : GenuineConflictAt n_c151_1_9 n_c151_2_4 ⟨true, 0⟩ :=
  ⟨collide_c151_1_9_c151_2_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, 5001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZzpv151
