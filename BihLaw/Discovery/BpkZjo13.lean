import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZjo13

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zjo-13.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Bosansko-podrinjski law on gatherings čl. 12 st. 1 and 13: whether a peaceful assembly is reported.

* act: Закон о јавном окупљању, Službene novine Bosansko-podrinjskog kantona Goražde 11/15; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: Službene novine Bosansko-podrinjskog kantona Goražde 11/15, as read in corpus/.
* situation: A peaceful assembly outside elections, by the kinds freed from the report.
* measures: .
* feature `org` (yes/no): sastanak ili okupljanje organizacije u zatvorenoj prostoriji (čl. 13 st. 1: "који се одржавају у затвореним просторијама").
* feature `sam` (yes/no): protest pojedinca (čl. 13 st. 3: "протести појединаца").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every peaceful assembly outside elections (čl. 12 st. 1: "је дужан поднијети пријаву").
* reading: The general duty is the rule of every assembly; each freed kind is a narrower case.
* reading: Assemblies in elections (st. 2) follow the Izborni zakon BiH, another act. St. 4 orders the organiser to tell the police when special security measures are needed: another duty, with its own fine, not the report of this schedule.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZjo13

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о јавном окупљању (Službene novine Bosansko-podrinjskog kantona Goražde 11/15). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о јавном окупљању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 11/15", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- sastanak ili okupljanje organizacije u zatvorenoj prostoriji (čl. 13 st. 1: "који се одржавају у затвореним просторијама") -/
  org : Bool
  /-- protest pojedinca (čl. 13 st. 3: "протести појединаца") -/
  sam : Bool
  deriving DecidableEq, Repr

/-- org = false, sam = false -/
def a0 : Features := ⟨false, false⟩
/-- org = false, sam = true -/
def a1 : Features := ⟨false, true⟩
/-- org = true, sam = false -/
def a2 : Features := ⟨true, false⟩
/-- org = true, sam = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether it is reported. -/
inductive Outcome where
  /-- је дужан поднијети пријаву -/
  | da
  /-- не пријављују се -/
  | ne
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 12 st. 1, its own conditions: "(1) Организатор је дужан поднијети пријаву за одржавање мирног окупљања или на то обавезати представника, како је то овим Законом одређено." -/
def c12_1 : FRule Features Outcome :=
  ⟨"čl. 12 st. 1", [⟨fun _ => true, .always⟩], Outcome.da⟩
def g12_1 : FRule Features Outcome := c12_1
/-- čl. 13 st. 1, its own conditions: "(1) Изузетно од одредби члана 12. став (1) овог Закона, не пријављују се: састанци, трибине, округли столови или окупљања политичких странака, синдикалних и других организација или удружења који се одржавају у затвореним просторијама прикладним за те сврхе, осим у случајевима када организатор сматра то за потребним." -/
def c13_1 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1", [⟨fun f => decide (f.org = true), .always⟩], Outcome.ne⟩
def g13_1 : FRule Features Outcome := c13_1
/-- čl. 13 st. 3, its own conditions: "(3) Не пријављују се протести појединаца." -/
def c13_3 : FRule Features Outcome :=
  ⟨"čl. 13 st. 3", [⟨fun f => decide (f.sam = true), .always⟩], Outcome.ne⟩
def g13_3 : FRule Features Outcome := c13_3

def rules : List (FRule Features Outcome) :=
  [g12_1, g13_1, g13_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every peaceful assembly outside elections. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 3"),
      ([], "čl. 13 st. 3", "čl. 12 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1"),
      ([], "čl. 13 st. 1", "čl. 12 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 12 st. 1", "čl. 13 st. 1"),
      ([], "čl. 12 st. 1", "čl. 13 st. 3"),
      ([], "čl. 13 st. 1", "čl. 12 st. 1"),
      ([], "čl. 13 st. 3", "čl. 12 st. 1")] := by decide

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

theorem text_reach_c12_1 : Text.g12_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g12_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1 : Text.g13_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_3 : Text.g13_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A peaceful assembly outside elections, by the kinds freed from the report. -/
structure Assembly where
  /-- sastanak ili okupljanje organizacije u zatvorenoj prostoriji -/
  org : Bool
  /-- protest pojedinca -/
  sam : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Assembly`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Assembly where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Assembly`. -/
def feat (s : Assembly) : Features := ⟨s.org, s.sam⟩

/-- čl. 12 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c12_1 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 12 st. 1") Text.c12_1 []

/-- čl. 13 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c13_3 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 3") Text.c13_3 []

/-- čl. 13 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c13_1 : Norm Assembly Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1") Text.c13_1 []

theorem collide_c12_1_c13_3 : Collide n_c12_1 n_c13_3 ⟨false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 13 st. 3 is strictly narrower than čl. 12 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c12_1_c13_3 : Settled n_c13_3 n_c12_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c12_1_c13_3 : ¬ GenuineConflict n_c12_1 n_c13_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c12_1_c13_3)

theorem collide_c12_1_c13_1 : Collide n_c12_1 n_c13_1 ⟨true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 13 st. 1 is strictly narrower than čl. 12 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c12_1_c13_1 : Settled n_c13_1 n_c12_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c12_1_c13_1 : ¬ GenuineConflict n_c12_1 n_c13_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c12_1_c13_1)

end BihLaw.Discovery.BpkZjo13
