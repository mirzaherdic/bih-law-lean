import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskZbpp16

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-zbpp-16.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Zakon o pružanju besplatne pravne pomoći čl. 13, 14, 16: free legal aid granted or refused, by status and by means.

* act: Zakon o pružanju besplatne pravne pomoći, Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: 22/12 with 3/16 and 7/24 applied here (no official consolidated text).
* situation: An applicant for free legal aid, by whether the criteria of čl. 13 are met and whether the applicant is of poor means (čl. 14).
* measures: .
* feature `status` (yes/no): meets the criteria of čl. 13 (čl. 13 st. 1: "(1) Pravo na besplatnu pravnu pomoć na osnovu statusa ostvaruje:").
* feature `poor` (yes/no): of poor means, as the Institute has established (čl. 14 st. 1: "ostvaruje lice lošeg imovinskog stanja kada to utvrdi nadležni organ").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: whoever has neither status nor poor means is refused (čl. 16 st. 1 a); every combination has an outcome.
* reading: 'Kriteriji iz člana 13.' are the statuses of čl. 13, as printed; the text names čl. 13 only and not čl. 14.
* not modelled (unsupported): čl. 16 st. 1 tač. b, "ako se radi o neopravdanom vođenju postupka": an open term; an express limit on both grounds of čl. 13 and 14, read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskZbpp16

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pružanju besplatne pravne pomoći (Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći",
    gazette := "Službeni glasnik Unsko-sanskog kantona 22/12, 3/16, 7/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- meets the criteria of čl. 13 (čl. 13 st. 1: "(1) Pravo na besplatnu pravnu pomoć na osnovu statusa ostvaruje:") -/
  status : Bool
  /-- of poor means, as the Institute has established (čl. 14 st. 1: "ostvaruje lice lošeg imovinskog stanja kada to utvrdi nadležni organ") -/
  poor : Bool
  deriving DecidableEq, Repr

/-- status = false, poor = false -/
def a0 : Features := ⟨false, false⟩
/-- status = false, poor = true -/
def a1 : Features := ⟨false, true⟩
/-- status = true, poor = false -/
def a2 : Features := ⟨true, false⟩
/-- status = true, poor = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether free legal aid is given. -/
inductive Outcome where
  /-- Pravo na besplatnu pravnu pomoć -/
  | granted
  /-- neće se pružiti -/
  | refused
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 13 st. 1, its own conditions: "(1) Pravo na besplatnu pravnu pomoć na osnovu statusa ostvaruje:" -/
def c13_1 : FRule Features Outcome :=
  ⟨"čl. 13 st. 1", [⟨fun f => decide (f.status = true), .always⟩], Outcome.granted⟩
def g13_1 : FRule Features Outcome := c13_1
/-- čl. 14 st. 1, its own conditions: "(1) Pravo na besplatnu pravnu pomoć ostvaruje lice lošeg imovinskog stanja kada to utvrdi nadležni organ." -/
def c14_1 : FRule Features Outcome :=
  ⟨"čl. 14 st. 1", [⟨fun f => decide (f.poor = true), .always⟩], Outcome.granted⟩
def g14_1 : FRule Features Outcome := c14_1
/-- čl. 16 st. 1 tač. a, its own conditions: "a) ako nisu ispunjeni kriteriji iz člana 13. ovog zakona" -/
def c16_1_a : FRule Features Outcome :=
  ⟨"čl. 16 st. 1 tač. a", [⟨fun f => decide (f.status = false), .always⟩], Outcome.refused⟩
def g16_1_a : FRule Features Outcome := c16_1_a

def rules : List (FRule Features Outcome) :=
  [g13_1, g14_1, g16_1_a]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 14 st. 1", "čl. 16 st. 1 tač. a"),
      ([], "čl. 16 st. 1 tač. a", "čl. 14 st. 1")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

theorem text_reach_c13_1 : Text.g13_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_1 : Text.g14_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_1_a : Text.g16_1_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_1_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An applicant for free legal aid, by whether the criteria of čl. 13 are met and whether the applicant is of poor means (čl. 14). -/
structure Applicant16 where
  /-- meets the criteria of čl. 13 -/
  status : Bool
  /-- of poor means, as the Institute has established -/
  poor : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Applicant16`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Applicant16 where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Applicant16`. -/
def feat (s : Applicant16) : Features := ⟨s.status, s.poor⟩

/-- čl. 14 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c14_1 : Norm Applicant16 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 14 st. 1") Text.c14_1 []

/-- čl. 16 st. 1 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c16_1_a : Norm Applicant16 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 1 tač. a") Text.c16_1_a []

theorem collide_c14_1_c16_1_a : Collide n_c14_1 n_c16_1_a ⟨false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 14 st. 1 only, one under čl. 16 st. 1 tač. a only): no
priority rule settles the collision. -/
theorem genuine_c14_1_c16_1_a : GenuineConflictAt n_c14_1 n_c16_1_a ⟨false, true⟩ :=
  ⟨collide_c14_1_c16_1_a, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.UskZbpp16
