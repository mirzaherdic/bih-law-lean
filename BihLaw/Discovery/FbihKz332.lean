import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz332

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-332.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 332 and 333: a drunk driver who endangers road traffic, by the damage.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: One intentional endangering of road traffic, by the damage to another and whether the driver is plainly unfit because of alcohol or drugs.
* measures: imovinska šteta kod drugoga (KM; čl. 332 st. 1: "imovinska šteta preko 5.000 KM").
* feature `breach` (yes/no): kršenje prometnih propisa kojim se ugrozi promet (čl. 332 st. 1: "ne pridržava prometnih propisa").
* feature `drunk` (yes/no): očita nesposobnost za vožnju zbog alkohola ili omamljujućih sredstava (čl. 333 st. 1: "zbog toga očito nesposoban za sigurnu vožnju").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: The schedule compares two offences; the act lays down no outcome for every endangering of traffic..
* reading: The outcome is the penalty band as printed. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: Life or property of larger extent is endangered in every situation, as both paragraphs ask.
* not modelled (unsupported): čl. 332 st. 3, "Ko krivično djelo iz st. 1. i 2. ovog člana učini iz nehata, kaznit će se kaznom zatvora do tri godine.": the negligent form names the amount only by reference to st. 1; read by hand with čl. 333 st. 2.
* not modelled (unsupported): čl. 333 st. 2, "Ko krivično djelo iz stava 1. ovog člana učini iz nehata, kaznit će se novčanom kaznom ili kaznom zatvora do jedne godine.": the negligent form, read by hand with čl. 332 st. 3.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz332

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kršenje prometnih propisa kojim se ugrozi promet (čl. 332 st. 1: "ne pridržava prometnih propisa") -/
  breach : Bool
  /-- očita nesposobnost za vožnju zbog alkohola ili omamljujućih sredstava (čl. 333 st. 1: "zbog toga očito nesposoban za sigurnu vožnju") -/
  drunk : Bool
  deriving DecidableEq, Repr

/-- breach = false, drunk = false -/
def a0 : Features := ⟨false, false⟩
/-- breach = false, drunk = true -/
def a1 : Features := ⟨false, true⟩
/-- breach = true, drunk = false -/
def a2 : Features := ⟨true, false⟩
/-- breach = true, drunk = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora do pet godina -/
  | y0to5
  /-- kaznom zatvora do tri godine -/
  | y0to3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "imovinska šteta kod drugoga", unit := "KM" }]

/-- čl. 332 st. 1, its own conditions: "Učesnik u prometu na putevima koji se ne pridržava prometnih propisa i time tako ugrozi javni promet da dovede u opasnost život ljudi ili imovinu većih razmjera, pa zbog toga kod drugoga nastupi imovinska šteta preko 5.000 KM, kaznit će se kaznom zatvora do pet godina." -/
def c332_1 : FRule Features Outcome :=
  ⟨"čl. 332 st. 1", [⟨fun f => decide (f.breach = true), (.atom (.cmp 0 .gt 5000 "KM"))⟩], Outcome.y0to5⟩
def g332_1 : FRule Features Outcome := c332_1
/-- čl. 333 st. 1, its own conditions: "Ko pod uticajem alkohola ili drugih omamljujućih sredstava upravlja prijevoznim sredstvom, iako je zbog toga očito nesposoban za sigurnu vožnju i time tako ugrozi javni promet na putevima da dovede u opasnost život ili tijelo ljudi ili imovinu većeg opsega, kaznit će se kaznom zatvora do tri godine." -/
def c333_1 : FRule Features Outcome :=
  ⟨"čl. 333 st. 1", [⟨fun f => decide (f.drunk = true), .always⟩], Outcome.y0to3⟩
def g333_1 : FRule Features Outcome := c333_1

def rules : List (FRule Features Outcome) :=
  [g332_1, g333_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([5001], "čl. 332 st. 1", "čl. 333 st. 1"),
      ([5001], "čl. 333 st. 1", "čl. 332 st. 1")] := by decide

theorem text_reach_c332_1 : Text.g332_1.Holds a2 (Logic.vecFun [5001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g332_1.cond a2) = .found [[5001]] by decide)
    (List.Mem.head _)

theorem text_reach_c333_1 : Text.g333_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g333_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One intentional endangering of road traffic, by the damage to another and whether the driver is plainly unfit because of alcohol or drugs. -/
structure Endangering where
  /-- kršenje prometnih propisa kojim se ugrozi promet -/
  breach : Bool
  /-- očita nesposobnost za vožnju zbog alkohola ili omamljujućih sredstava -/
  drunk : Bool
  /-- imovinska šteta kod drugoga, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Endangering`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Endangering where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Endangering`. -/
def feat (s : Endangering) : Features := ⟨s.breach, s.drunk⟩

/-- čl. 332 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c332_1 : Norm Endangering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 332 st. 1") Text.c332_1 []

/-- čl. 333 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c333_1 : Norm Endangering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 333 st. 1") Text.c333_1 []

theorem collide_c332_1_c333_1 : Collide n_c332_1 n_c333_1 ⟨true, true, 5001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 332 st. 1 only, one under čl. 333 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c332_1_c333_1 : GenuineConflictAt n_c332_1 n_c333_1 ⟨true, true, 5001⟩ :=
  ⟨collide_c332_1_c333_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 5001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihKz332
