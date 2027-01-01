import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZzz153

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zzz-153.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o zdravstvenoj zaštiti čl. 153 st. 3: who bears the costs of a mandatory autopsy, by four of the ten cases of st. 2 (c, d, g, i).

* act: Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26; jurisdiction `brcko`, rank `law`;
  version: 5/23 (prečišćeni tekst) with 7/23, 31/24 and 38/26 applied (corpus/).
* situation: A mandatory autopsy in the District that meets one or more of the cases c), d), g) and i) of čl. 153 st. 2 and none of the other six. Autopsies whose costs a special regulation lays down otherwise (the proviso of st. 3) are left out.
* measures: .
* feature `certifier` (yes/no): zahtjev zdravstvenog radnika koji utvrđuje uzrok smrti (čl. 153 st. 2 tač. i: "na zahtjev zdravstvenog radnika koji utvrđuje uzrok smrti").
* feature `unknownCause` (yes/no): smrt u zdravstvenoj ustanovi, uzrok nije utvrđen (čl. 153 st. 2 tač. c: "kada je lice umrlo u zdravstvenoj ustanovi, a nije utvrđen uzrok smrti").
* feature `within24` (yes/no): smrt u roku od 24 sata od prijema (čl. 153 st. 2 tač. d: "ako smrt nastupi u roku od 24 sata od prijema lica u zdravstvenu ustanovu").
* feature `family` (yes/no): zahtjev člana uže porodice (čl. 153 st. 2 tač. g: "na zahtjev člana uže porodice umrlog lica").
* the search runs once per feature assignment (16, `assignments`), each a threshold grid.
* no gap search: st. 3 names all ten cases of st. 2, each once (a to j), so a mandatory autopsy always has at least one payer; read by hand.
* reading: The cases of st. 2 do not exclude each other: a death within 24 hours of admission (d) may also be one where the health worker who establishes the cause asks for the autopsy (i). Nothing in st. 2 or 3 says which case prevails.
* reading: 'Snosi' gives the whole cost to the one named; the article knows no sharing.
* reading: Cases a), b), e), f), h) and j) are left out of every rule alike: with all ten flags the grid has 1,024 assignments and Lean's stack overflows. They repeat the same pattern, two payers for one autopsy, and were read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZzz153

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- zahtjev zdravstvenog radnika koji utvrđuje uzrok smrti (čl. 153 st. 2 tač. i: "na zahtjev zdravstvenog radnika koji utvrđuje uzrok smrti") -/
  certifier : Bool
  /-- smrt u zdravstvenoj ustanovi, uzrok nije utvrđen (čl. 153 st. 2 tač. c: "kada je lice umrlo u zdravstvenoj ustanovi, a nije utvrđen uzrok smrti") -/
  unknownCause : Bool
  /-- smrt u roku od 24 sata od prijema (čl. 153 st. 2 tač. d: "ako smrt nastupi u roku od 24 sata od prijema lica u zdravstvenu ustanovu") -/
  within24 : Bool
  /-- zahtjev člana uže porodice (čl. 153 st. 2 tač. g: "na zahtjev člana uže porodice umrlog lica") -/
  family : Bool
  deriving DecidableEq, Repr

/-- certifier = false, unknownCause = false, within24 = false, family = false -/
def a0 : Features := ⟨false, false, false, false⟩
/-- certifier = false, unknownCause = false, within24 = false, family = true -/
def a1 : Features := ⟨false, false, false, true⟩
/-- certifier = false, unknownCause = false, within24 = true, family = false -/
def a2 : Features := ⟨false, false, true, false⟩
/-- certifier = false, unknownCause = false, within24 = true, family = true -/
def a3 : Features := ⟨false, false, true, true⟩
/-- certifier = false, unknownCause = true, within24 = false, family = false -/
def a4 : Features := ⟨false, true, false, false⟩
/-- certifier = false, unknownCause = true, within24 = false, family = true -/
def a5 : Features := ⟨false, true, false, true⟩
/-- certifier = false, unknownCause = true, within24 = true, family = false -/
def a6 : Features := ⟨false, true, true, false⟩
/-- certifier = false, unknownCause = true, within24 = true, family = true -/
def a7 : Features := ⟨false, true, true, true⟩
/-- certifier = true, unknownCause = false, within24 = false, family = false -/
def a8 : Features := ⟨true, false, false, false⟩
/-- certifier = true, unknownCause = false, within24 = false, family = true -/
def a9 : Features := ⟨true, false, false, true⟩
/-- certifier = true, unknownCause = false, within24 = true, family = false -/
def a10 : Features := ⟨true, false, true, false⟩
/-- certifier = true, unknownCause = false, within24 = true, family = true -/
def a11 : Features := ⟨true, false, true, true⟩
/-- certifier = true, unknownCause = true, within24 = false, family = false -/
def a12 : Features := ⟨true, true, false, false⟩
/-- certifier = true, unknownCause = true, within24 = false, family = true -/
def a13 : Features := ⟨true, true, false, true⟩
/-- certifier = true, unknownCause = true, within24 = true, family = false -/
def a14 : Features := ⟨true, true, true, false⟩
/-- certifier = true, unknownCause = true, within24 = true, family = true -/
def a15 : Features := ⟨true, true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12, a13, a14, a15], fun f => by cases f with | mk x0 x1 x2 x3 => cases x0 <;> cases x1 <;> cases x2 <;> cases x3 <;> decide⟩

/-- who bears the costs of the autopsy. -/
inductive Outcome where
  /-- Odjeljenje -/
  | department
  /-- zdravstvena ustanova -/
  | institution
  /-- podnosilac zahtjeva -/
  | applicant
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 153 st. 3 tač. a, its own conditions: "pod tačkama b) i i) Odjeljenje" -/
def c153_3_a : FRule Features Outcome :=
  ⟨"čl. 153 st. 3 tač. a", [⟨fun f => decide (f.certifier = true), .always⟩], Outcome.department⟩
def g153_3_a : FRule Features Outcome := c153_3_a
/-- čl. 153 st. 3 tač. b, its own conditions: "pod tačkom c), d), e) i f) zdravstvena ustanova" | "pod tačkom c), d), e) i f) zdravstvena ustanova" -/
def c153_3_b : FRule Features Outcome :=
  ⟨"čl. 153 st. 3 tač. b", [⟨fun f => decide (f.unknownCause = true), .always⟩, ⟨fun f => decide (f.within24 = true), .always⟩], Outcome.institution⟩
def g153_3_b : FRule Features Outcome := c153_3_b
/-- čl. 153 st. 3 tač. c, its own conditions: "pod tačkom a), h), g) i j) podnosilac zahtjeva za obdukciju" -/
def c153_3_c : FRule Features Outcome :=
  ⟨"čl. 153 st. 3 tač. c", [⟨fun f => decide (f.family = true), .always⟩], Outcome.applicant⟩
def g153_3_c : FRule Features Outcome := c153_3_c

def rules : List (FRule Features Outcome) :=
  [g153_3_a, g153_3_b, g153_3_c]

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
    .found [([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. b")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. b")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. b")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) =
    .found [([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. a")] := by decide

/-- Text, a10: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) =
    .found [([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. b"),
      ([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. a")] := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. b"),
      ([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. a"),
      ([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. a"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. b")] := by decide

/-- Text, a12: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) =
    .found [([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. b"),
      ([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. a")] := by decide

/-- Text, a13: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_13 : checkOverlaps (Text.schedule.at a13) =
    .found [([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. b"),
      ([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. a"),
      ([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. a"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. b")] := by decide

/-- Text, a14: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_14 : checkOverlaps (Text.schedule.at a14) =
    .found [([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. b"),
      ([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. a")] := by decide

/-- Text, a15: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_15 : checkOverlaps (Text.schedule.at a15) =
    .found [([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. b"),
      ([], "čl. 153 st. 3 tač. a", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. a"),
      ([], "čl. 153 st. 3 tač. b", "čl. 153 st. 3 tač. c"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. a"),
      ([], "čl. 153 st. 3 tač. c", "čl. 153 st. 3 tač. b")] := by decide

theorem text_reach_c153_3_a : Text.g153_3_a.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g153_3_a.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c153_3_b : Text.g153_3_b.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g153_3_b.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c153_3_c : Text.g153_3_c.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g153_3_c.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A mandatory autopsy in the District that meets one or more of the cases c), d), g) and i) of čl. 153 st. 2 and none of the other six. Autopsies whose costs a special regulation lays down otherwise (the proviso of st. 3) are left out. -/
structure Autopsy where
  /-- zahtjev zdravstvenog radnika koji utvrđuje uzrok smrti -/
  certifier : Bool
  /-- smrt u zdravstvenoj ustanovi, uzrok nije utvrđen -/
  unknownCause : Bool
  /-- smrt u roku od 24 sata od prijema -/
  within24 : Bool
  /-- zahtjev člana uže porodice -/
  family : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Autopsy`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Autopsy where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Autopsy`. -/
def feat (s : Autopsy) : Features := ⟨s.certifier, s.unknownCause, s.within24, s.family⟩

/-- čl. 153 st. 3 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c153_3_b : Norm Autopsy Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 153 st. 3 tač. b") Text.c153_3_b []

/-- čl. 153 st. 3 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c153_3_c : Norm Autopsy Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 153 st. 3 tač. c") Text.c153_3_c []

/-- čl. 153 st. 3 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c153_3_a : Norm Autopsy Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 153 st. 3 tač. a") Text.c153_3_a []

theorem collide_c153_3_b_c153_3_c : Collide n_c153_3_b n_c153_3_c ⟨false, false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 153 st. 3 tač. b only, one under čl. 153 st. 3 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c153_3_b_c153_3_c : GenuineConflictAt n_c153_3_b n_c153_3_c ⟨false, false, true, true⟩ :=
  ⟨collide_c153_3_b_c153_3_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c153_3_a_c153_3_c : Collide n_c153_3_a n_c153_3_c ⟨true, false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 153 st. 3 tač. a only, one under čl. 153 st. 3 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c153_3_a_c153_3_c : GenuineConflictAt n_c153_3_a n_c153_3_c ⟨true, false, false, true⟩ :=
  ⟨collide_c153_3_a_c153_3_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c153_3_a_c153_3_b : Collide n_c153_3_a n_c153_3_b ⟨true, false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 153 st. 3 tač. a only, one under čl. 153 st. 3 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c153_3_a_c153_3_b : GenuineConflictAt n_c153_3_a n_c153_3_b ⟨true, false, true, false⟩ :=
  ⟨collide_c153_3_a_c153_3_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BrckoZzz153
