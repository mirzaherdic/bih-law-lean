import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateKz147

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-kz-147.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Krivični zakon čl. 147: imprisonment for unlawful deprivation of liberty, by length and outcome.

* act: Krivični zakon Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23; jurisdiction `state`, rank `law`;
  version: 37/03 with every amending act to 47/23 applied here (no official consolidated text).
* situation: An unlawful deprivation of liberty by an official or responsible person of a state institution, by its length in days and whether the victim died of it.
* measures: trajanje lišenja slobode (dan; čl. 147 st. 2: "trajalo duže od trideset dana").
* feature `death` (yes/no): smrt osobe (čl. 147 st. 3: "izgubila život").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every unlawful deprivation of liberty by such a person (čl. 147 st. 1: "drugog protupravno zatvori, drži zatvorenog ili mu na drugi način oduzme slobodu kretanja").
* reading: The outcome is the penalty band as printed, without a fine beside it. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: St. 2 and st. 3 are the aggravated forms of st. 1; the graver result (st. 3) takes the case from st. 2.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateKz147

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- smrt osobe (čl. 147 st. 3: "izgubila život") -/
  death : Bool
  deriving DecidableEq, Repr

/-- death = false -/
def a0 : Features := ⟨false⟩
/-- death = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the range of imprisonment laid down. -/
inductive Outcome where
  /-- kaznom zatvora do tri godine -/
  | upto3
  /-- kaznom zatvora od dvije do osam godina -/
  | y2to8
  /-- kaznom zatvora najmanje pet godina -/
  | min5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje lišenja slobode", unit := "dan" }]

/-- čl. 147 st. 1, its own conditions: "Službena ili odgovorna osoba u institucijama Bosne i Hercegovine koja drugog protupravno zatvori, drži zatvorenog ili mu na drugi način oduzme slobodu kretanja, kaznit će se novčanom kaznom ili kaznom zatvora do tri godine." -/
def c147_1 : FRule Features Outcome :=
  ⟨"čl. 147 st. 1", [⟨fun _ => true, .always⟩], Outcome.upto3⟩
def g147_1 : FRule Features Outcome := c147_1
/-- čl. 147 st. 2, its own conditions: "Ako je protupravno lišenje slobode trajalo duže od trideset dana ili je učinjeno na svirep način ili je osobi koja je protupravno lišena slobode usljed toga teško narušeno zdravlje ili su nastupile druge teške posljedice, učinilac će se kazniti kaznom zatvora od dvije do osam godina." -/
def c147_2 : FRule Features Outcome :=
  ⟨"čl. 147 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 30 "dan"))⟩], Outcome.y2to8⟩
def g147_2 : FRule Features Outcome := c147_2
/-- čl. 147 st. 3, its own conditions: "Ako je osoba koja je protupravno lišena slobode usljed toga izgubila život, učinilac će se kazniti kaznom zatvora najmanje pet godina." -/
def c147_3 : FRule Features Outcome :=
  ⟨"čl. 147 st. 3", [⟨fun f => decide (f.death = true), .always⟩], Outcome.min5⟩
def g147_3 : FRule Features Outcome := c147_3

def rules : List (FRule Features Outcome) :=
  [g147_1, g147_2, g147_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every unlawful deprivation of liberty by such a person. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([31], "čl. 147 st. 1", "čl. 147 st. 2"),
      ([31], "čl. 147 st. 2", "čl. 147 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 147 st. 1", "čl. 147 st. 3"),
      ([0], "čl. 147 st. 3", "čl. 147 st. 1"),
      ([31], "čl. 147 st. 1", "čl. 147 st. 2"),
      ([31], "čl. 147 st. 1", "čl. 147 st. 3"),
      ([31], "čl. 147 st. 2", "čl. 147 st. 1"),
      ([31], "čl. 147 st. 2", "čl. 147 st. 3"),
      ([31], "čl. 147 st. 3", "čl. 147 st. 1"),
      ([31], "čl. 147 st. 3", "čl. 147 st. 2")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c147_1 : Text.g147_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g147_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c147_2 : Text.g147_2.Holds a0 (Logic.vecFun [31]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g147_2.cond a0) = .found [[31]] by decide)
    (List.Mem.head _)

theorem text_reach_c147_3 : Text.g147_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g147_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An unlawful deprivation of liberty by an official or responsible person of a state institution, by its length in days and whether the victim died of it. -/
structure Deprivation where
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
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Deprivation`. -/
def feat (s : Deprivation) : Features := ⟨s.death⟩

/-- čl. 147 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c147_1 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 147 st. 1") Text.c147_1 []

/-- čl. 147 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c147_2 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 147 st. 2") Text.c147_2 []

/-- čl. 147 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c147_3 : Norm Deprivation Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 147 st. 3") Text.c147_3 []

theorem collide_c147_1_c147_2 : Collide n_c147_1 n_c147_2 ⟨false, 31⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 147 st. 2 is strictly narrower than čl. 147 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c147_1_c147_2 : Settled n_c147_2 n_c147_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c147_1_c147_2 : ¬ GenuineConflict n_c147_1 n_c147_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c147_1_c147_2)

theorem collide_c147_1_c147_3 : Collide n_c147_1 n_c147_3 ⟨true, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 147 st. 3 is strictly narrower than čl. 147 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c147_1_c147_3 : Settled n_c147_3 n_c147_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c147_1_c147_3 : ¬ GenuineConflict n_c147_1 n_c147_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c147_1_c147_3)

theorem collide_c147_2_c147_3 : Collide n_c147_2 n_c147_3 ⟨true, 31⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 147 st. 2 only, one under čl. 147 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c147_2_c147_3 : GenuineConflictAt n_c147_2 n_c147_3 ⟨true, 31⟩ :=
  ⟨collide_c147_2_c147_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 31⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.StateKz147
