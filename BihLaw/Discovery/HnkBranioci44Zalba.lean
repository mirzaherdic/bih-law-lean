import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.HnkBranioci44Zalba

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/hnk-branioci-44-zalba.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

HNK veterans law čl. 44 st. 3, 39b st. 3: the period for the appeal, by the right decided on.

* act: Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu, Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23; jurisdiction `canton-hercegovacko-neretvanski`, rank `law`;
  version: Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23, as read in corpus/.
* situation: A first-instance decision on a right under the law, by whether it is the subsistence allowance.
* measures: .
* feature `egzist` (yes/no): rješenje o novčanoj egzistencijalnoj naknadi (čl. 39b st. 3: "Protiv prvostepenog rješenja o pravu na novčanu egzistencijalnu naknadu").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every first-instance decision (čl. 44 st. 3: "na prvostepena rješenja").
* reading: The number is the outcome, not a threshold. Čl. 39b is the narrower case, so the pair is settled by specialis.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.HnkBranioci44Zalba

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu (Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o dopunskim pravima branilaca i članova njihovih porodica u Hercegovačko-neretvanskom kantonu",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 6/18, 4/21, 7/22, 11/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- rješenje o novčanoj egzistencijalnoj naknadi (čl. 39b st. 3: "Protiv prvostepenog rješenja o pravu na novčanu egzistencijalnu naknadu") -/
  egzist : Bool
  deriving DecidableEq, Repr

/-- egzist = false -/
def a0 : Features := ⟨false⟩
/-- egzist = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the period for the appeal. -/
inductive Outcome where
  /-- osam dana -/
  | osam
  /-- 15 dana -/
  | petnaest
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 44 st. 3, its own conditions: "Zaštita prava po osnovi ovog Zakona osigurava se podnošenjem žalbe koja se može izjaviti u roku osam dana na prvostepena rješenja" -/
def c44_3 : FRule Features Outcome :=
  ⟨"čl. 44 st. 3", [⟨fun _ => true, .always⟩], Outcome.osam⟩
def g44_3 : FRule Features Outcome := c44_3
/-- čl. 39b st. 3, its own conditions: "Protiv prvostepenog rješenja o pravu na novčanu egzistencijalnu naknadu dopuštena je žalba, koja se izjavljuje Ministarstvu u roku od 15 dana od dana dostave rješenja." -/
def c39b_3 : FRule Features Outcome :=
  ⟨"čl. 39b st. 3", [⟨fun f => decide (f.egzist = true), .always⟩], Outcome.petnaest⟩
def g39b_3 : FRule Features Outcome := c39b_3

def rules : List (FRule Features Outcome) :=
  [g44_3, g39b_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every first-instance decision. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 44 st. 3", "čl. 39b st. 3"),
      ([], "čl. 39b st. 3", "čl. 44 st. 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c44_3 : Text.g44_3.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g44_3.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c39b_3 : Text.g39b_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g39b_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A first-instance decision on a right under the law, by whether it is the subsistence allowance. -/
structure Case where
  /-- rješenje o novčanoj egzistencijalnoj naknadi -/
  egzist : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Case`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Case where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Case`. -/
def feat (s : Case) : Features := ⟨s.egzist⟩

/-- čl. 44 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c44_3 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 44 st. 3") Text.c44_3 []

/-- čl. 39b st. 3, a duty with no exception written elsewhere. -/
abbrev n_c39b_3 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 39b st. 3") Text.c39b_3 []

theorem collide_c44_3_c39b_3 : Collide n_c44_3 n_c39b_3 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 39b st. 3 is strictly narrower than čl. 44 st. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c44_3_c39b_3 : Settled n_c39b_3 n_c44_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c44_3_c39b_3 : ¬ GenuineConflict n_c44_3 n_c39b_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c44_3_c39b_3)

end BihLaw.Discovery.HnkBranioci44Zalba
