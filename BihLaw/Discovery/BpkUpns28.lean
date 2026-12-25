import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkUpns28

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-upns-28.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Uredba o plaćama, naknadama i platnoj listi policijskih službenika čl. 28 st. 2: severance of a police officer declared surplus, by years of service.

* act: Uredba o plaćama, naknadama i platnoj listi policijskih službenika, Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23; jurisdiction `canton-bosansko-podrinjski`, rank `bylaw`;
  version: 6/22 with 16/23 applied; no official consolidation.
* situation: The severance of one BPK police officer whose employment ended because of surplus (čl. 28 st. 2), by completed years of service.
* measures: radni staž (godina; čl. 28 st. 2: "Policijski službenik koji ima do 15 godina radnog staža ima pravo na otpremninu koja odgovara iznosu šest – mjesečnih neto plaća policijskog službenika u vrijeme kada je proglašen prekobrojnim").
* gap domain: every police officer whose employment ends because of surplus: st. 1 gives each a severance (čl. 28 st. 1: "Policijski službenik kojem prestane radni odnos zbog prekobrojnosti ima pravo na otpremninu").
* reading: 'do 15 godina' is at most 15 (le), as in every schedule of this project; '15 i više' is at least 15 (ge): at exactly 15 years both apply.
* reading: St. 1 ('najmanje šest') is a minimum that both amounts of st. 2 meet; it is not a rule of the grid.
* reading: The canton's police officials law čl. 104 st. 2 gives 12 salaries 'najmanje 15 godina': another act of higher rank, told in the finding.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkUpns28

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Uredba o plaćama, naknadama i platnoj listi policijskih službenika (Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw, act := "Uredba o plaćama, naknadama i platnoj listi policijskih službenika",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/22, 16/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of monthly net salaries of severance čl. 28 st. 2 gives. -/
inductive Outcome where
  /-- šest -/
  | m6
  /-- 12 -/
  | m12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radni staž", unit := "godina" }]

/-- čl. 28 st. 2, its own conditions: "Policijski službenik koji ima do 15 godina radnog staža ima pravo na otpremninu koja odgovara iznosu šest – mjesečnih neto plaća policijskog službenika u vrijeme kada je proglašen prekobrojnim" -/
def c28_2 : FRule Features Outcome :=
  ⟨"čl. 28 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 15 "godina"))⟩], Outcome.m6⟩
def g28_2 : FRule Features Outcome := c28_2
/-- čl. 28 st. 2 clause 2, its own conditions: "policijski službenik koji ima 15 i više godina radnog staža ima pravo na otpremninu koja odgovara iznosu od 12 njegovih plaća u vrijeme kada je proglašen prekobrojnim" -/
def c28_2_k2 : FRule Features Outcome :=
  ⟨"čl. 28 st. 2 clause 2", [⟨fun _ => true, (.atom (.cmp 0 .ge 15 "godina"))⟩], Outcome.m12⟩
def g28_2_k2 : FRule Features Outcome := c28_2_k2

def rules : List (FRule Features Outcome) :=
  [g28_2, g28_2_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer whose employment ends because of surplus: st. 1 gives each a severance. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([15], "čl. 28 st. 2", "čl. 28 st. 2 clause 2"),
      ([15], "čl. 28 st. 2 clause 2", "čl. 28 st. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c28_2 : Text.g28_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c28_2_k2 : Text.g28_2_k2.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_2_k2.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The severance of one BPK police officer whose employment ended because of surplus (čl. 28 st. 2), by completed years of service. -/
structure BpkSurplusSeverance where
  /-- radni staž, in godina -/
  service : Nat
  deriving DecidableEq, Repr

/-- The measures of a `BpkSurplusSeverance`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading BpkSurplusSeverance where
  measures := Text.measures
  read s _ := s.service
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `BpkSurplusSeverance`. -/
def feat (s : BpkSurplusSeverance) : Features := ⟨⟩

/-- čl. 28 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c28_2 : Norm BpkSurplusSeverance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 28 st. 2") Text.c28_2 []

/-- čl. 28 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c28_2_k2 : Norm BpkSurplusSeverance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 28 st. 2 clause 2") Text.c28_2_k2 []

theorem collide_c28_2_c28_2_k2 : Collide n_c28_2 n_c28_2_k2 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 28 st. 2 only, one under čl. 28 st. 2 clause 2 only): no
priority rule settles the collision. -/
theorem genuine_c28_2_c28_2_k2 : GenuineConflictAt n_c28_2 n_c28_2_k2 ⟨15⟩ :=
  ⟨collide_c28_2_c28_2_k2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BpkUpns28
