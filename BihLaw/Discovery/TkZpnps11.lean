import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZpnps11

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zpnps-11.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o plaćama i naknadama policijskih službenika čl. 11 st. 1–3: the special supplement by unit.

* act: Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona, Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 16/22 with 8/26 applied (corpus/, MH-737).
* situation: The special supplement (čl. 11) of one police officer, by the unit the officer belongs to; the criminal police (st. 4, Cyrillic) is outside.
* measures: .
* feature `unit` (`other` (Policijski službenik), `special` (Jedinici policije za specijalnu podršku), `order` (Jedinice policije za sprječavanje narušavanja javnog reda i mira u većem obimu)): the unit the officer belongs to (čl. 11 st. 2: "Policijski službenik raspoređen na poslove i zadatke u Jedinici policije za specijalnu podršku ima pravo na poseban dodatak na plaću u iznosu od 40% od osnovne plaće policijskog službenika.").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every police officer: st. 1 gives the supplement to each (čl. 11 st. 1: "Policijski službenik ima pravo na poseban dodatak na plaću u iznosu od 30% od osnovne plaće policijskog službenika.").
* reading: One officer has one special supplement, so two different percentages clash.
* reading: An officer belongs to one of the units: the feature has one value per officer. The text does not say what an officer in two named units would get.
* reading: st. 1 names every police officer and no exception, so it is written with no condition; st. 2 and 3 are narrower, and their collisions with st. 1 are decided by lex specialis within one article.
* not modelled (unsupported): čl. 11 st. 5, "Taj dodatak iznosi 10% od osnovne plaće policijskog službenika.": a further supplement 'uz dodatak iz stava (1)' for posts the director or the minister names; it is added to st. 1, not set against it.
* not modelled (unsupported): čl. 11 st. 4, "35% од основне плате": printed in Cyrillic, which run.py does not read (MH-732); read by hand: 35% for the criminal police, narrower than st. 1 and the same percentage as st. 3.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZpnps11

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona (Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26", article }

/-- the unit the officer belongs to (čl. 11 st. 2: "Policijski službenik raspoređen na poslove i zadatke u Jedinici policije za specijalnu podršku ima pravo na poseban dodatak na plaću u iznosu od 40% od osnovne plaće policijskog službenika."). -/
inductive PoliceUnit where
  /-- Policijski službenik (čl. 11 st. 1) -/
  | other
  /-- Jedinici policije za specijalnu podršku (čl. 11 st. 2) -/
  | special
  /-- Jedinice policije za sprječavanje narušavanja javnog reda i mira u većem obimu (čl. 11 st. 3) -/
  | order
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the unit the officer belongs to (čl. 11 st. 2: "Policijski službenik raspoređen na poslove i zadatke u Jedinici policije za specijalnu podršku ima pravo na poseban dodatak na plaću u iznosu od 40% od osnovne plaće policijskog službenika.") -/
  unit : PoliceUnit
  deriving DecidableEq, Repr

/-- unit = other -/
def a0 : Features := ⟨.other⟩
/-- unit = special -/
def a1 : Features := ⟨.special⟩
/-- unit = order -/
def a2 : Features := ⟨.order⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the special supplement as a share of the officer's basic salary. -/
inductive Outcome where
  /-- 30% -/
  | p30
  /-- 35% -/
  | p35
  /-- 40% -/
  | p40
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 11 st. 1, its own conditions: "Policijski službenik ima pravo na poseban dodatak na plaću u iznosu od 30% od osnovne plaće policijskog službenika." -/
def c11_1 : FRule Features Outcome :=
  ⟨"čl. 11 st. 1", [⟨fun _ => true, .always⟩], Outcome.p30⟩
def g11_1 : FRule Features Outcome := c11_1
/-- čl. 11 st. 2, its own conditions: "Policijski službenik raspoređen na poslove i zadatke u Jedinici policije za specijalnu podršku ima pravo na poseban dodatak na plaću u iznosu od 40% od osnovne plaće policijskog službenika." -/
def c11_2 : FRule Features Outcome :=
  ⟨"čl. 11 st. 2", [⟨fun f => decide (f.unit = .special), .always⟩], Outcome.p40⟩
def g11_2 : FRule Features Outcome := c11_2
/-- čl. 11 st. 3, its own conditions: "Policijski službenik, pripadnik Jedinice policije za sprječavanje narušavanja javnog reda i mira u većem obimu, ima pravo na poseban dodatak na plaću u iznosi od 35% od osnovne plaće policijskog službenika." -/
def c11_3 : FRule Features Outcome :=
  ⟨"čl. 11 st. 3", [⟨fun f => decide (f.unit = .order), .always⟩], Outcome.p35⟩
def g11_3 : FRule Features Outcome := c11_3

def rules : List (FRule Features Outcome) :=
  [g11_1, g11_2, g11_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer: st. 1 gives the supplement to each. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 11 st. 1", "čl. 11 st. 2"),
      ([], "čl. 11 st. 2", "čl. 11 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 11 st. 1", "čl. 11 st. 3"),
      ([], "čl. 11 st. 3", "čl. 11 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c11_1 : Text.g11_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_2 : Text.g11_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_3 : Text.g11_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The special supplement (čl. 11) of one police officer, by the unit the officer belongs to; the criminal police (st. 4, Cyrillic) is outside. -/
structure SpecialSupplement where
  /-- the unit the officer belongs to -/
  unit : PoliceUnit
  deriving DecidableEq, Repr

/-- The measures of a `SpecialSupplement`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading SpecialSupplement where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.other⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `SpecialSupplement`. -/
def feat (s : SpecialSupplement) : Features := ⟨s.unit⟩

/-- čl. 11 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c11_1 : Norm SpecialSupplement Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 1") Text.c11_1 []

/-- čl. 11 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c11_2 : Norm SpecialSupplement Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 2") Text.c11_2 []

/-- čl. 11 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c11_3 : Norm SpecialSupplement Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 11 st. 3") Text.c11_3 []

theorem collide_c11_1_c11_2 : Collide n_c11_1 n_c11_2 ⟨.special⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 11 st. 2 is strictly narrower than čl. 11 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c11_1_c11_2 : Settled n_c11_2 n_c11_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.other⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c11_1_c11_2 : ¬ GenuineConflict n_c11_1 n_c11_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c11_1_c11_2)

theorem collide_c11_1_c11_3 : Collide n_c11_1 n_c11_3 ⟨.order⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 11 st. 3 is strictly narrower than čl. 11 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c11_1_c11_3 : Settled n_c11_3 n_c11_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.other⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c11_1_c11_3 : ¬ GenuineConflict n_c11_1 n_c11_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c11_1_c11_3)

end BihLaw.Discovery.TkZpnps11
