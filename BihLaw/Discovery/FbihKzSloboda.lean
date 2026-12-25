import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKzSloboda

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-sloboda.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 179 and 180: imprisonment for unlawful deprivation of liberty, by its length, purpose and outcome.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with the amendments to 58/25 applied here (no official consolidated text).
* situation: An unlawful deprivation of liberty of an adult by one private person, by its length in days, its purpose and whether the victim died of it.
* measures: trajanje lišenja slobode (dan; čl. 179 st. 2: "trajalo duže od trideset dana").
* feature `coerce` (yes/no): cilj prisiljavanja (čl. 180 st. 1: "s ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi").
* feature `death` (yes/no): smrt osobe (čl. 179 st. 3: "izgubila život").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every unlawful deprivation of liberty (čl. 179 st. 1: "Ko drugog protupravno zatvori, drži zatvorena ili ga na drugi način liši slobode kretanja").
* reading: Two different ranges are different outcomes (Outcomes.exact): the grid says only that the ranges differ. Whether a sentence exists that fits both (3–10 years fits 1–10 and 3–12) is read afterwards from the ranges, not searched.
* reading: čl. 180 st. 1 adds the purpose of coercion to the act of čl. 179 st. 1, čl. 179 st. 2 and 3 add length and death: st. 1 of čl. 179 is narrower than none, and the other two cross with čl. 180.
* not modelled (unsupported): čl. 180 st. 2, "Ko krivično djelo iz stava 1. ovog člana učini prema djetetu": a child, a threat to kill the hostage or a group: outside the situation type (one to ten years).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKzSloboda

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- cilj prisiljavanja (čl. 180 st. 1: "s ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi") -/
  coerce : Bool
  /-- smrt osobe (čl. 179 st. 3: "izgubila život") -/
  death : Bool
  deriving DecidableEq, Repr

/-- coerce = false, death = false -/
def a0 : Features := ⟨false, false⟩
/-- coerce = false, death = true -/
def a1 : Features := ⟨false, true⟩
/-- coerce = true, death = false -/
def a2 : Features := ⟨true, false⟩
/-- coerce = true, death = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the range of imprisonment laid down for the act. -/
inductive Outcome where
  /-- novčanom kaznom ili kaznom zatvora do tri godine -/
  | upto3
  /-- od dvije do osam godina -/
  | p2_8
  /-- najmanje pet godina -/
  | p5
  /-- od šest mjeseci do pet godina -/
  | m6_5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje lišenja slobode", unit := "dan" }]

/-- čl. 179 st. 1, its own conditions: "Ko drugog protupravno zatvori, drži zatvorena ili ga na drugi način liši slobode kretanja, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine." -/
def c179_1 : FRule Features Outcome :=
  ⟨"čl. 179 st. 1", [⟨fun _ => true, .always⟩], Outcome.upto3⟩
def g179_1 : FRule Features Outcome := c179_1
/-- čl. 179 st. 2, its own conditions: "Ako je protupravno lišenje slobode trajalo duže od trideset dana ili je učinjeno na okrutan način ili je osobi kojoj je protupravno lišena slobode zbog toga teško narušeno zdravlje ili su nastupile druge teške posljedice, učinitelj će se kazniti kaznom zatvora od dvije do osam godina." -/
def c179_2 : FRule Features Outcome :=
  ⟨"čl. 179 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.p2_8⟩
def g179_2 : FRule Features Outcome := c179_2
/-- čl. 179 st. 3, its own conditions: "Ako je zbog krivičnog djela iz stava 1. ovog člana osoba kojoj je protupravno lišena slobode izgubila život, učinitelj će se kazniti kaznom zatvora najmanje pet godina." -/
def c179_3 : FRule Features Outcome :=
  ⟨"čl. 179 st. 3", [⟨fun f => decide (f.death = true), .always⟩], Outcome.p5⟩
def g179_3 : FRule Features Outcome := c179_3
/-- čl. 180 st. 1, its own conditions: "Ko drugog protupravno zatvori, drži zatvorena ili mu na drugi način oduzme ili ograniči slobodu kretanja s ciljem da njega ili koga drugog prisili da što učini, ne učini ili trpi, kaznit će se kaznom zatvora od šest mjeseci do pet godina" -/
def c180_1 : FRule Features Outcome :=
  ⟨"čl. 180 st. 1", [⟨fun f => decide (f.coerce = true), .always⟩], Outcome.m6_5⟩
def g180_1 : FRule Features Outcome := c180_1

def rules : List (FRule Features Outcome) :=
  [g179_1, g179_2, g179_3, g180_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every unlawful deprivation of liberty. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([31], "čl. 179 st. 1", "čl. 179 st. 2"),
      ([31], "čl. 179 st. 2", "čl. 179 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 179 st. 1", "čl. 179 st. 3"),
      ([0], "čl. 179 st. 3", "čl. 179 st. 1"),
      ([31], "čl. 179 st. 1", "čl. 179 st. 2"),
      ([31], "čl. 179 st. 1", "čl. 179 st. 3"),
      ([31], "čl. 179 st. 2", "čl. 179 st. 1"),
      ([31], "čl. 179 st. 2", "čl. 179 st. 3"),
      ([31], "čl. 179 st. 3", "čl. 179 st. 1"),
      ([31], "čl. 179 st. 3", "čl. 179 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([0], "čl. 179 st. 1", "čl. 180 st. 1"),
      ([0], "čl. 180 st. 1", "čl. 179 st. 1"),
      ([31], "čl. 179 st. 1", "čl. 179 st. 2"),
      ([31], "čl. 179 st. 1", "čl. 180 st. 1"),
      ([31], "čl. 179 st. 2", "čl. 179 st. 1"),
      ([31], "čl. 179 st. 2", "čl. 180 st. 1"),
      ([31], "čl. 180 st. 1", "čl. 179 st. 1"),
      ([31], "čl. 180 st. 1", "čl. 179 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0], "čl. 179 st. 1", "čl. 179 st. 3"),
      ([0], "čl. 179 st. 1", "čl. 180 st. 1"),
      ([0], "čl. 179 st. 3", "čl. 179 st. 1"),
      ([0], "čl. 179 st. 3", "čl. 180 st. 1"),
      ([0], "čl. 180 st. 1", "čl. 179 st. 1"),
      ([0], "čl. 180 st. 1", "čl. 179 st. 3"),
      ([31], "čl. 179 st. 1", "čl. 179 st. 2"),
      ([31], "čl. 179 st. 1", "čl. 179 st. 3"),
      ([31], "čl. 179 st. 1", "čl. 180 st. 1"),
      ([31], "čl. 179 st. 2", "čl. 179 st. 1"),
      ([31], "čl. 179 st. 2", "čl. 179 st. 3"),
      ([31], "čl. 179 st. 2", "čl. 180 st. 1"),
      ([31], "čl. 179 st. 3", "čl. 179 st. 1"),
      ([31], "čl. 179 st. 3", "čl. 179 st. 2"),
      ([31], "čl. 179 st. 3", "čl. 180 st. 1"),
      ([31], "čl. 180 st. 1", "čl. 179 st. 1"),
      ([31], "čl. 180 st. 1", "čl. 179 st. 2"),
      ([31], "čl. 180 st. 1", "čl. 179 st. 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c179_1 : Text.g179_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g179_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c179_2 : Text.g179_2.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g179_2.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

theorem text_reach_c179_3 : Text.g179_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g179_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c180_1 : Text.g180_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g180_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An unlawful deprivation of liberty of an adult by one private person, by its length in days, its purpose and whether the victim died of it. -/
structure Deprivation where
  /-- cilj prisiljavanja -/
  coerce : Bool
  /-- smrt osobe -/
  death : Bool
  /-- trajanje lišenja slobode, in dan -/
  days : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Deprivation`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Deprivation where
  measures := Text.measures
  read s _ := s.days
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Deprivation`. -/
def feat (s : Deprivation) : Features := ⟨s.coerce, s.death⟩

/-- čl. 179 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c179_1 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 179 st. 1") Text.c179_1 []

/-- čl. 179 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c179_2 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 179 st. 2") Text.c179_2 []

/-- čl. 179 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c179_3 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 179 st. 3") Text.c179_3 []

/-- čl. 180 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c180_1 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 180 st. 1") Text.c180_1 []

theorem collide_c179_1_c179_2 : Collide n_c179_1 n_c179_2 ⟨false, false, 31⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 179 st. 2 is strictly narrower than čl. 179 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c179_1_c179_2 : Settled n_c179_2 n_c179_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c179_1_c179_2 : ¬ GenuineConflict n_c179_1 n_c179_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c179_1_c179_2)

theorem collide_c179_1_c179_3 : Collide n_c179_1 n_c179_3 ⟨false, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 179 st. 3 is strictly narrower than čl. 179 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c179_1_c179_3 : Settled n_c179_3 n_c179_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c179_1_c179_3 : ¬ GenuineConflict n_c179_1 n_c179_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c179_1_c179_3)

theorem collide_c179_2_c179_3 : Collide n_c179_2 n_c179_3 ⟨false, true, 31⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 179 st. 2 only, one under čl. 179 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c179_2_c179_3 : GenuineConflictAt n_c179_2 n_c179_3 ⟨false, true, 31⟩ :=
  ⟨collide_c179_2_c179_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, 31⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c179_1_c180_1 : Collide n_c179_1 n_c180_1 ⟨true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 180 st. 1 is strictly narrower than čl. 179 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c179_1_c180_1 : Settled n_c180_1 n_c179_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c179_1_c180_1 : ¬ GenuineConflict n_c179_1 n_c180_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c179_1_c180_1)

theorem collide_c179_2_c180_1 : Collide n_c179_2 n_c180_1 ⟨true, false, 31⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 179 st. 2 only, one under čl. 180 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c179_2_c180_1 : GenuineConflictAt n_c179_2 n_c180_1 ⟨true, false, 31⟩ :=
  ⟨collide_c179_2_c180_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, 31⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c179_3_c180_1 : Collide n_c179_3 n_c180_1 ⟨true, true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 179 st. 3 only, one under čl. 180 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c179_3_c180_1 : GenuineConflictAt n_c179_3 n_c180_1 ⟨true, true, 0⟩ :=
  ⟨collide_c179_3_c180_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihKzSloboda
