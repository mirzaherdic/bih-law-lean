import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPz320

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pz-320.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Porodični zakon čl. 320 and 337 st. 1: time limit for an appeal in non-contentious proceedings.

* act: Porodični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH); jurisdiction `fbih`, rank `law`;
  version: 35/05 with 31/14 and the judgment U-22/16 (32/19) applied here; the correction 41/05 was not read.
* situation: A first-instance ruling in non-contentious proceedings under the Family Law, by whether it removes or restores legal capacity.
* measures: .
* feature `capacity` (yes/no): the ruling removes or restores legal capacity (čl. 337 st. 1: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every first-instance ruling in non-contentious proceedings (čl. 320: "Protiv rješenja donesenog u prvom stepenu može se izjaviti žalba u roku od osam dana od dana dostavljanja rješenja.").
* reading: čl. 337 is not written as an exception to čl. 320; the collision is left in and its order is lex specialis.
* not modelled (unsupported): čl. 354, "shodno se primjenjuju odredbe ovog Zakona o oduzimanju i vraćanju poslovne sposobnosti": a reference 'shodno': whether it carries the three days over to rulings on parental care is a question of interpretation.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPz320

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Porodični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Porodični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/05, 41/05 (ispravka), 31/14, 32/19 (presuda Ustavnog suda FBiH)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the ruling removes or restores legal capacity (čl. 337 st. 1: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti") -/
  capacity : Bool
  deriving DecidableEq, Repr

/-- capacity = false -/
def a0 : Features := ⟨false⟩
/-- capacity = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the time limit for the appeal. -/
inductive Outcome where
  /-- osam dana -/
  | d8
  /-- tri dana -/
  | d3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 320, its own conditions: "Protiv rješenja donesenog u prvom stepenu može se izjaviti žalba u roku od osam dana od dana dostavljanja rješenja." -/
def c320 : FRule Features Outcome :=
  ⟨"čl. 320", [⟨fun _ => true, .always⟩], Outcome.d8⟩
def g320 : FRule Features Outcome := c320
/-- čl. 337 st. 1, its own conditions: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti žalbu mogu izjaviti osobe koje su učestvovale u postupku u roku od tri dana od dana prijema rješenja." -/
def c337_1 : FRule Features Outcome :=
  ⟨"čl. 337 st. 1", [⟨fun f => decide (f.capacity = true), .always⟩], Outcome.d3⟩
def g337_1 : FRule Features Outcome := c337_1

def rules : List (FRule Features Outcome) :=
  [g320, g337_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every first-instance ruling in non-contentious proceedings. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 320", "čl. 337 st. 1"),
      ([], "čl. 337 st. 1", "čl. 320")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c320 : Text.g320.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g320.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c337_1 : Text.g337_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g337_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A first-instance ruling in non-contentious proceedings under the Family Law, by whether it removes or restores legal capacity. -/
structure Appeal320 where
  /-- the ruling removes or restores legal capacity -/
  capacity : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Appeal320`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Appeal320 where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Appeal320`. -/
def feat (s : Appeal320) : Features := ⟨s.capacity⟩

/-- čl. 320, a duty with no exception written elsewhere. -/
abbrev n_c320 : Norm Appeal320 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 320") Text.c320 []

/-- čl. 337 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c337_1 : Norm Appeal320 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 337 st. 1") Text.c337_1 []

theorem collide_c320_c337_1 : Collide n_c320 n_c337_1 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 337 st. 1 is strictly narrower than čl. 320 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c320_c337_1 : Settled n_c337_1 n_c320 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c320_c337_1 : ¬ GenuineConflict n_c320 n_c337_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c320_c337_1)

end BihLaw.Discovery.FbihPz320
