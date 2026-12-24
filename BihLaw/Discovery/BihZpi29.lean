import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZpi29

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zpi-29.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o putnim ispravama čl. 29 st. 1 and 3: validity of an ordinary passport, by the holder's age and the status of displaced person.

* act: Zakon o putnim ispravama Bosne i Hercegovine, Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13; jurisdiction `state`, rank `law`;
  version: 4/97 with the amendments to 60/13 applied here (no official consolidated text).
* situation: A citizen of BiH to whom an ordinary passport is issued and whose fingerprints can be taken, by completed years of age and by the status of displaced person with a registered temporary residence.
* measures: navršene godine života (godina; čl. 29 st. 1: "Državljaninu koji nije navršio tri godine starosti pasoš se izdaje s rokom važenja od tri godine").
* feature `displaced` (yes/no): status raseljenog lica s prijavljenim boravištem (čl. 29 st. 3: "Državljaninu koji ima status raseljenog lica i ima prijavljeno boravište").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every citizen to whom an ordinary passport is issued (čl. 29 st. 1: "Pasoš za državljane Bosne i Hercegovine izdaje se sa rokom važenja od deset godina.").
* reading: Ages are completed years. 'Do osamnaest godina' is written with the endpoint its words give; whether a person who has just turned eighteen gets five or ten years is a question of that endpoint alone and is not claimed as a defect.
* reading: The first sentence is the general rule for every citizen; the two age groups and st. 3 are each narrower than it, so its collisions with them are settled by lex specialis.
* reading: The age groups of st. 1 and the status of st. 3 cross: a displaced person may be a child or an adult, and a child may be displaced or not. Neither rule refers to the other.
* reading: One passport has one period of validity, so two different periods exclude each other (Outcomes.exact).
* not modelled (unsupported): čl. 29 st. 4, "Državljaninu kojem se privremeno ne mogu uzeti otisci prstiju izdat će se pasoš s kraćim rokom važenja": no period is named ('kraćim'); the Agency's instruction fixes it.
* not modelled (unsupported): čl. 29 st. 2, "Diplomatski i službeni pasoši izdaju se s rokom važenja od pet godina.": other documents; not in the situation type.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZpi29

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o putnim ispravama Bosne i Hercegovine (Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o putnim ispravama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 4/97, 1/99, 9/99, 27/00, 32/00, 19/01, 47/04, 53/07, 15/08, 33/08, 39/08, 60/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- status raseljenog lica s prijavljenim boravištem (čl. 29 st. 3: "Državljaninu koji ima status raseljenog lica i ima prijavljeno boravište") -/
  displaced : Bool
  deriving DecidableEq, Repr

/-- displaced = false -/
def a0 : Features := ⟨false⟩
/-- displaced = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the period of validity with which the passport is issued. -/
inductive Outcome where
  /-- deset godina -/
  | ten
  /-- rokom važenja od tri godine -/
  | three
  /-- pet godina -/
  | five
  /-- dvije godine -/
  | two
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "navršene godine života", unit := "godina" }]

/-- čl. 29 st. 1 sentence 1, its own conditions: "Pasoš za državljane Bosne i Hercegovine izdaje se sa rokom važenja od deset godina." -/
def c29_1_s1 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 sentence 1", [⟨fun _ => true, .always⟩], Outcome.ten⟩
def g29_1_s1 : FRule Features Outcome := c29_1_s1
/-- čl. 29 st. 1 sentence 2 clause 1, its own conditions: "Državljaninu koji nije navršio tri godine starosti pasoš se izdaje s rokom važenja od tri godine" -/
def c29_1_s2_k1 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 sentence 2 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 3 "godina"))⟩], Outcome.three⟩
def g29_1_s2_k1 : FRule Features Outcome := c29_1_s2_k1
/-- čl. 29 st. 1 sentence 2 clause 2, its own conditions: "državljaninu u dobi od tri godine do osamnaest godina starosti s rokom važenja od pet godina." -/
def c29_1_s2_k2 : FRule Features Outcome :=
  ⟨"čl. 29 st. 1 sentence 2 clause 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 18 "godina")))⟩], Outcome.five⟩
def g29_1_s2_k2 : FRule Features Outcome := c29_1_s2_k2
/-- čl. 29 st. 3, its own conditions: "Državljaninu koji ima status raseljenog lica i ima prijavljeno boravište pasoš se izdaje sa rokom važenja od dvije godine." -/
def c29_3 : FRule Features Outcome :=
  ⟨"čl. 29 st. 3", [⟨fun f => decide (f.displaced = true), .always⟩], Outcome.two⟩
def g29_3 : FRule Features Outcome := c29_3

def rules : List (FRule Features Outcome) :=
  [g29_1_s1, g29_1_s2_k1, g29_1_s2_k2, g29_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every citizen to whom an ordinary passport is issued. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 29 st. 1 sentence 1", "čl. 29 st. 1 sentence 2 clause 1"),
      ([0], "čl. 29 st. 1 sentence 2 clause 1", "čl. 29 st. 1 sentence 1"),
      ([3], "čl. 29 st. 1 sentence 1", "čl. 29 st. 1 sentence 2 clause 2"),
      ([3], "čl. 29 st. 1 sentence 2 clause 2", "čl. 29 st. 1 sentence 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 29 st. 1 sentence 1", "čl. 29 st. 1 sentence 2 clause 1"),
      ([0], "čl. 29 st. 1 sentence 1", "čl. 29 st. 3"),
      ([0], "čl. 29 st. 1 sentence 2 clause 1", "čl. 29 st. 1 sentence 1"),
      ([0], "čl. 29 st. 1 sentence 2 clause 1", "čl. 29 st. 3"),
      ([0], "čl. 29 st. 3", "čl. 29 st. 1 sentence 1"),
      ([0], "čl. 29 st. 3", "čl. 29 st. 1 sentence 2 clause 1"),
      ([3], "čl. 29 st. 1 sentence 1", "čl. 29 st. 1 sentence 2 clause 2"),
      ([3], "čl. 29 st. 1 sentence 1", "čl. 29 st. 3"),
      ([3], "čl. 29 st. 1 sentence 2 clause 2", "čl. 29 st. 1 sentence 1"),
      ([3], "čl. 29 st. 1 sentence 2 clause 2", "čl. 29 st. 3"),
      ([3], "čl. 29 st. 3", "čl. 29 st. 1 sentence 1"),
      ([3], "čl. 29 st. 3", "čl. 29 st. 1 sentence 2 clause 2"),
      ([19], "čl. 29 st. 1 sentence 1", "čl. 29 st. 3"),
      ([19], "čl. 29 st. 3", "čl. 29 st. 1 sentence 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c29_1_s1 : Text.g29_1_s1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_s1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_s2_k1 : Text.g29_1_s2_k1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_s2_k1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_1_s2_k2 : Text.g29_1_s2_k2.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_1_s2_k2.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c29_3 : Text.g29_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g29_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A citizen of BiH to whom an ordinary passport is issued and whose fingerprints can be taken, by completed years of age and by the status of displaced person with a registered temporary residence. -/
structure PassportHolder where
  /-- status raseljenog lica s prijavljenim boravištem -/
  displaced : Bool
  /-- navršene godine života, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `PassportHolder`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading PassportHolder where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `PassportHolder`. -/
def feat (s : PassportHolder) : Features := ⟨s.displaced⟩

/-- čl. 29 st. 1 sentence 1, a duty with no exception written elsewhere. -/
abbrev n_c29_1_s1 : Norm PassportHolder Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1 sentence 1") Text.c29_1_s1 []

/-- čl. 29 st. 1 sentence 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c29_1_s2_k1 : Norm PassportHolder Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1 sentence 2 clause 1") Text.c29_1_s2_k1 []

/-- čl. 29 st. 1 sentence 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c29_1_s2_k2 : Norm PassportHolder Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 1 sentence 2 clause 2") Text.c29_1_s2_k2 []

/-- čl. 29 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c29_3 : Norm PassportHolder Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 29 st. 3") Text.c29_3 []

theorem collide_c29_1_s1_c29_1_s2_k1 : Collide n_c29_1_s1 n_c29_1_s2_k1 ⟨false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 29 st. 1 sentence 2 clause 1 is strictly narrower than čl. 29 st. 1 sentence 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c29_1_s1_c29_1_s2_k1 : Settled n_c29_1_s2_k1 n_c29_1_s1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c29_1_s1_c29_1_s2_k1 : ¬ GenuineConflict n_c29_1_s1 n_c29_1_s2_k1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c29_1_s1_c29_1_s2_k1)

theorem collide_c29_1_s1_c29_1_s2_k2 : Collide n_c29_1_s1 n_c29_1_s2_k2 ⟨false, 3⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 29 st. 1 sentence 2 clause 2 is strictly narrower than čl. 29 st. 1 sentence 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c29_1_s1_c29_1_s2_k2 : Settled n_c29_1_s2_k2 n_c29_1_s1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c29_1_s1_c29_1_s2_k2 : ¬ GenuineConflict n_c29_1_s1 n_c29_1_s2_k2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c29_1_s1_c29_1_s2_k2)

theorem collide_c29_1_s1_c29_3 : Collide n_c29_1_s1 n_c29_3 ⟨true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 29 st. 3 is strictly narrower than čl. 29 st. 1 sentence 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c29_1_s1_c29_3 : Settled n_c29_3 n_c29_1_s1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c29_1_s1_c29_3 : ¬ GenuineConflict n_c29_1_s1 n_c29_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c29_1_s1_c29_3)

theorem collide_c29_1_s2_k1_c29_3 : Collide n_c29_1_s2_k1 n_c29_3 ⟨true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 29 st. 1 sentence 2 clause 1 only, one under čl. 29 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c29_1_s2_k1_c29_3 : GenuineConflictAt n_c29_1_s2_k1 n_c29_3 ⟨true, 0⟩ :=
  ⟨collide_c29_1_s2_k1_c29_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c29_1_s2_k2_c29_3 : Collide n_c29_1_s2_k2 n_c29_3 ⟨true, 3⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 29 st. 1 sentence 2 clause 2 only, one under čl. 29 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c29_1_s2_k2_c29_3 : GenuineConflictAt n_c29_1_s2_k2 n_c29_3 ⟨true, 3⟩ :=
  ⟨collide_c29_1_s2_k2_c29_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BihZpi29
