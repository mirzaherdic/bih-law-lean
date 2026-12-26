import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZvp18

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zvp-18.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o vanparničnom postupku čl. 18, čl. 42 st. 1, čl. 58 st. 1: time limit for an appeal.

* act: Zakon o vanparničnom postupku, Službene novine Federacije BiH 2/98, 39/04, 73/05, 11/21; jurisdiction `fbih`, rank `law`;
  version: 2/98 with 39/04, 73/05 and 11/21 applied (not an official consolidation).
* situation: A first-instance ruling in non-contentious proceedings, by the kinds that have their own time limit.
* measures: .
* feature `ruling` (`capacity` (ješenja o oduzimanju ili vraćanju poslovne sposobnosti), `detention` (ješenja o zadržavanju u zdravstvenoj ustanovi i puštanju iz ove ustanove), `other` (ješenja donesenog u prvom stupnju)): the kind of ruling (čl. 18: "Protiv rješenja donesenog u prvom stupnju").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* no gap search: čl. 18 gives every first-instance ruling a time limit unless another is set, so none can be without one; read by hand.
* exception read: čl. 18 does not apply where ruling = capacity (čl. 42 st. 1: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti"): the general limit gives way where the law provides otherwise
* exception read: čl. 18 does not apply where ruling = detention (čl. 58 st. 1: "Protiv rješenja o zadržavanju u zdravstvenoj ustanovi i puštanju iz ove ustanove"): the general limit gives way where the law provides otherwise
* reading: A ruling is of one kind: capacity and detention are decided in separate proceedings (chapters II.1 and II.2).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZvp18

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o vanparničnom postupku (Službene novine Federacije BiH 2/98, 39/04, 73/05, 11/21). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o vanparničnom postupku",
    gazette := "Službene novine Federacije BiH 2/98, 39/04, 73/05, 11/21", article }

/-- the kind of ruling (čl. 18: "Protiv rješenja donesenog u prvom stupnju"). -/
inductive Ruling where
  /-- ješenja o oduzimanju ili vraćanju poslovne sposobnosti (čl. 42 st. 1) -/
  | capacity
  /-- ješenja o zadržavanju u zdravstvenoj ustanovi i puštanju iz ove ustanove (čl. 58 st. 1) -/
  | detention
  /-- ješenja donesenog u prvom stupnju (čl. 18) -/
  | other
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the kind of ruling (čl. 18: "Protiv rješenja donesenog u prvom stupnju") -/
  ruling : Ruling
  deriving DecidableEq, Repr

/-- ruling = capacity -/
def a0 : Features := ⟨.capacity⟩
/-- ruling = detention -/
def a1 : Features := ⟨.detention⟩
/-- ruling = other -/
def a2 : Features := ⟨.other⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the time limit for the appeal. -/
inductive Outcome where
  /-- 15 dana -/
  | d15
  /-- osam dana -/
  | d8
  /-- tri dana -/
  | d3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 18, its own conditions: "Protiv rješenja donesenog u prvom stupnju može se izjaviti žalba u roku od 15 dana od dana dostavljanja rješenja, ako zakonom nije drugačije određeno." -/
def c18 : FRule Features Outcome :=
  ⟨"čl. 18", [⟨fun _ => true, .always⟩], Outcome.d15⟩
/-- čl. 18 as the grid takes it, minus its exceptions (čl. 42 st. 1: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti"; čl. 58 st. 1: "Protiv rješenja o zadržavanju u zdravstvenoj ustanovi i puštanju iz ove ustanove"). -/
def g18 : FRule Features Outcome := c18.minus [(fun f => decide (f.ruling = .capacity)), (fun f => decide (f.ruling = .detention))]
/-- čl. 42 st. 1, its own conditions: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti žalbu mogu izjaviti osobe koje su učestvovale u postupku u roku od tri dana od dana prijema rješenja." -/
def c42_1 : FRule Features Outcome :=
  ⟨"čl. 42 st. 1", [⟨fun f => decide (f.ruling = .capacity), .always⟩], Outcome.d3⟩
def g42_1 : FRule Features Outcome := c42_1
/-- čl. 58 st. 1, its own conditions: "Protiv rješenja o zadržavanju u zdravstvenoj ustanovi i puštanju iz ove ustanove žalbu mogu izjaviti zdravstvena ustanova koja je zadržala duševno bolesnu osobu, zadržana osoba, njen staratelj, odnosno privremeni zastupnik i organ starateljstva i to u roku od osam dana od dana prijema rješenja." -/
def c58_1 : FRule Features Outcome :=
  ⟨"čl. 58 st. 1", [⟨fun f => decide (f.ruling = .detention), .always⟩], Outcome.d8⟩
def g58_1 : FRule Features Outcome := c58_1

def rules : List (FRule Features Outcome) :=
  [g18, g42_1, g58_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 18, its own conditions: "Protiv rješenja donesenog u prvom stupnju može se izjaviti žalba u roku od 15 dana od dana dostavljanja rješenja, ako zakonom nije drugačije određeno." -/
def c18 : FRule Features Outcome :=
  ⟨"čl. 18", [⟨fun _ => true, .always⟩], Outcome.d15⟩
def g18 : FRule Features Outcome := c18
/-- čl. 42 st. 1, its own conditions: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti žalbu mogu izjaviti osobe koje su učestvovale u postupku u roku od tri dana od dana prijema rješenja." -/
def c42_1 : FRule Features Outcome :=
  ⟨"čl. 42 st. 1", [⟨fun f => decide (f.ruling = .capacity), .always⟩], Outcome.d3⟩
def g42_1 : FRule Features Outcome := c42_1
/-- čl. 58 st. 1, its own conditions: "Protiv rješenja o zadržavanju u zdravstvenoj ustanovi i puštanju iz ove ustanove žalbu mogu izjaviti zdravstvena ustanova koja je zadržala duševno bolesnu osobu, zadržana osoba, njen staratelj, odnosno privremeni zastupnik i organ starateljstva i to u roku od osam dana od dana prijema rješenja." -/
def c58_1 : FRule Features Outcome :=
  ⟨"čl. 58 st. 1", [⟨fun f => decide (f.ruling = .detention), .always⟩], Outcome.d8⟩
def g58_1 : FRule Features Outcome := c58_1

def rules : List (FRule Features Outcome) :=
  [g18, g42_1, g58_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c18 : Text.g18.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c42_1 : Text.g42_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g42_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c58_1 : Text.g58_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g58_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) =
    .found [([], "čl. 18", "čl. 42 st. 1"),
      ([], "čl. 42 st. 1", "čl. 18")] := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 18", "čl. 58 st. 1"),
      ([], "čl. 58 st. 1", "čl. 18")] := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

theorem noexc_reach_c18 : Noexc.g18.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g18.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c42_1 : Noexc.g42_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g42_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c58_1 : Noexc.g58_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g58_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A first-instance ruling in non-contentious proceedings, by the kinds that have their own time limit. -/
structure Appeal where
  /-- the kind of ruling -/
  ruling : Ruling
  deriving DecidableEq, Repr

/-- The measures of a `Appeal`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Appeal where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.capacity⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Appeal`. -/
def feat (s : Appeal) : Features := ⟨s.ruling⟩

/-- čl. 18, a duty with its exceptions čl. 42 st. 1, čl. 58 st. 1. -/
abbrev n_c18 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18") Text.c18 [(src "čl. 42 st. 1", fun f => decide (f.ruling = .capacity)), (src "čl. 58 st. 1", fun f => decide (f.ruling = .detention))]

/-- čl. 42 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c42_1 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 42 st. 1") Text.c42_1 []

/-- čl. 58 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c58_1 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 58 st. 1") Text.c58_1 []

/-- Without the exceptions čl. 18 and čl. 42 st. 1 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c18_c42_1 : ∀ s, ¬ Collide n_c18 n_c42_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 18 and čl. 58 st. 1 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c18_c58_1 : ∀ s, ¬ Collide n_c18 n_c58_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZvp18
