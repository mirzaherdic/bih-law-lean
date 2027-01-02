import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkPspo12

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-pspo-12.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Pedagoški standardi i normativi za predškolski odgoj i obrazovanje, part 'Odgajatelji' (čl. XII) st. 42: the number of cooks by the number of children.

* act: Pedagoški standardi i normativi za predškolski odgoj i obrazovanje Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 9/10, 12/14, 4/18, 1/22; jurisdiction `canton-bosansko-podrinjski`, rank `bylaw`;
  version: 9/10 with 12/14, 4/18 and 1/22 applied (the kitchen posts as replaced by 12/14 t. 8); not an official consolidated text.
* situation: A preschool institution that prepares and serves food, by its number of children.
* measures: broj djece (dijete; čl. XII st. 42: "- Od 25 do 75 djece ---------- 1 kuharica").
* gap domain: institutions of 25 to 150 children, the range the two lines themselves cover; the act says nothing of smaller or larger ones (čl. XII st. 42: "- Od 25 do 75 djece ---------- 1 kuharica
- Od 75 do 150 djece------- - 2 kuharice").
* reading: Measure: the number of children, a whole count. 'Od 25 do 75' and 'Od 75 do 150' are read with both ends included; nothing in the act says otherwise.
* reading: The outcome is the number of cooks the standards give, so one and two cooks for one institution clash.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkPspo12

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pedagoški standardi i normativi za predškolski odgoj i obrazovanje Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 9/10, 12/14, 4/18, 1/22). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw, act := "Pedagoški standardi i normativi za predškolski odgoj i obrazovanje Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 9/10, 12/14, 4/18, 1/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of cooks (kuharica) the standards give. -/
inductive Outcome where
  /-- 1 kuharica -/
  | jedna
  /-- 2 kuharice -/
  | dvije
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj djece", unit := "dijete" }]

/-- čl. XII st. 42 row 1, its own conditions: "- Od 25 do 75 djece ---------- 1 kuharica" -/
def cXII_42_r1 : FRule Features Outcome :=
  ⟨"čl. XII st. 42 row 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 25 "dijete")) (.atom (.cmp 0 .le 75 "dijete")))⟩], Outcome.jedna⟩
def gXII_42_r1 : FRule Features Outcome := cXII_42_r1
/-- čl. XII st. 42 row 2, its own conditions: "- Od 75 do 150 djece------- - 2 kuharice" -/
def cXII_42_r2 : FRule Features Outcome :=
  ⟨"čl. XII st. 42 row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 75 "dijete")) (.atom (.cmp 0 .le 150 "dijete")))⟩], Outcome.dvije⟩
def gXII_42_r2 : FRule Features Outcome := cXII_42_r2

def rules : List (FRule Features Outcome) :=
  [gXII_42_r1, gXII_42_r2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: institutions of 25 to 150 children, the range the two lines themselves cover; the act says nothing of smaller or larger ones. -/
def domain : Condition := (.and (.atom (.cmp 0 .ge 25 "dijete")) (.atom (.cmp 0 .le 150 "dijete")))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([75], "čl. XII st. 42 row 1", "čl. XII st. 42 row 2"),
      ([75], "čl. XII st. 42 row 2", "čl. XII st. 42 row 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_cXII_42_r1 : Text.gXII_42_r1.Holds a0 (Logic.vecFun [25]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.gXII_42_r1.cond a0) = .found [[25]] by decide)
    (List.Mem.head _)

theorem text_reach_cXII_42_r2 : Text.gXII_42_r2.Holds a0 (Logic.vecFun [75]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.gXII_42_r2.cond a0) = .found [[75]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A preschool institution that prepares and serves food, by its number of children. -/
structure Kitchen where
  /-- broj djece, in dijete -/
  children : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Kitchen`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Kitchen where
  measures := Text.measures
  read s _ := s.children
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Kitchen`. -/
def feat (s : Kitchen) : Features := ⟨⟩

/-- čl. XII st. 42 row 1, a duty with no exception written elsewhere. -/
abbrev n_cXII_42_r1 : Norm Kitchen Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. XII st. 42 row 1") Text.cXII_42_r1 []

/-- čl. XII st. 42 row 2, a duty with no exception written elsewhere. -/
abbrev n_cXII_42_r2 : Norm Kitchen Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. XII st. 42 row 2") Text.cXII_42_r2 []

theorem collide_cXII_42_r1_cXII_42_r2 : Collide n_cXII_42_r1 n_cXII_42_r2 ⟨75⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. XII st. 42 row 1 only, one under čl. XII st. 42 row 2 only): no
priority rule settles the collision. -/
theorem genuine_cXII_42_r1_cXII_42_r2 : GenuineConflictAt n_cXII_42_r1 n_cXII_42_r2 ⟨75⟩ :=
  ⟨collide_cXII_42_r1_cXII_42_r2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨25⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨76⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BpkPspo12
