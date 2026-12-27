import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZip138

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zip-138.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o izvršnom postupku čl. 138 st. 1, 2, 4: the largest share of a monthly income that enforcement may take.

* act: Zakon o izvršnom postupku, Službene novine Federacije BiH 32/03, 33/06, 39/09, 35/12, 46/16, 19/25; jurisdiction `fbih`, rank `law`;
  version: 32/03 with 33/06, 39/09, 35/12, 46/16, 19/25 applied (not an official consolidation).
* situation: A part of a debtor's monthly salary or pension, up to 1.000 KM or above it.
* measures: .
* feature `above` (yes/no): dio primanja preko 1.000 KM mjesečno (čl. 138 st. 4: "Na dijelu potraživanja koji prelazi 1.000,00 KM mjesečno izvršenje se može provesti do iznosa od dvije trećine potraživanja.").
* feature `minimum` (yes/no): minimalna i zagarantirana penzija (čl. 138 st. 2: "minimalnoj i zagarantiranoj penziji").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the paragraphs cover every salary by their own words; the search is for collisions, no article names a further domain to test for a gap.
* exception read: čl. 138 st. 1 does not apply where above = true (čl. 138 st. 4: "izvršenje se može provesti do iznosa od dvije trećine potraživanja"): st. 4 keeps the limit of st. 1 to incomes up to 1.000 KM and sets its own share for the part above
* exception read: čl. 138 st. 1 does not apply where minimum = true (čl. 138 st. 2: "Izuzetno od stava (1) ovog člana"): st. 2 is written as the exception to st. 1
* reading: The share is read for each part of the income, because st. 4 treats the first 1.000 KM and the rest differently.
* reading: St. 2 names an exception to st. 1 only; whether it also stands against st. 4 is the question of the collision found.
* reading: Budget money (st. 5 to 8) is left out.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZip138

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o izvršnom postupku (Službene novine Federacije BiH 32/03, 33/06, 39/09, 35/12, 46/16, 19/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o izvršnom postupku",
    gazette := "Službene novine Federacije BiH 32/03, 33/06, 39/09, 35/12, 46/16, 19/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- dio primanja preko 1.000 KM mjesečno (čl. 138 st. 4: "Na dijelu potraživanja koji prelazi 1.000,00 KM mjesečno izvršenje se može provesti do iznosa od dvije trećine potraživanja.") -/
  above : Bool
  /-- minimalna i zagarantirana penzija (čl. 138 st. 2: "minimalnoj i zagarantiranoj penziji") -/
  minimum : Bool
  deriving DecidableEq, Repr

/-- above = false, minimum = false -/
def a0 : Features := ⟨false, false⟩
/-- above = false, minimum = true -/
def a1 : Features := ⟨false, true⟩
/-- above = true, minimum = false -/
def a2 : Features := ⟨true, false⟩
/-- above = true, minimum = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the largest share enforcement may take of that part. -/
inductive Outcome where
  /-- jedne polovine -/
  | half
  /-- jedne trećine -/
  | third
  /-- dvije trećine -/
  | twoThirds
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 138 st. 1, its own conditions: "Izvršenje na: plaći, nadoknadi umjesto plaće, nadoknadi za skraćeno radno vrijeme i nadoknadi zbog umanjenja plaće i penzije, primanja po osnovu nadoknade zbog tjelesnog oštećenja prema propisima o invalidskom osiguranju i primanja po osnovu privremene nezaposlenosti i nadoknada za rad osuđenika, može se provesti do iznosa od jedne polovine." -/
def c138_1 : FRule Features Outcome :=
  ⟨"čl. 138 st. 1", [⟨fun _ => true, .always⟩], Outcome.half⟩
/-- čl. 138 st. 1 as the grid takes it, minus its exceptions (čl. 138 st. 4: "izvršenje se može provesti do iznosa od dvije trećine potraživanja"; čl. 138 st. 2: "Izuzetno od stava (1) ovog člana"). -/
def g138_1 : FRule Features Outcome := c138_1.minus [(fun f => decide (f.above = true)), (fun f => decide (f.minimum = true))]
/-- čl. 138 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, izvršenje na minimalnoj i zagarantiranoj penziji može se provesti do iznosa od jedne trećine." -/
def c138_2 : FRule Features Outcome :=
  ⟨"čl. 138 st. 2", [⟨fun f => decide (f.minimum = true), .always⟩], Outcome.third⟩
def g138_2 : FRule Features Outcome := c138_2
/-- čl. 138 st. 4, its own conditions: "Na dijelu potraživanja koji prelazi 1.000,00 KM mjesečno izvršenje se može provesti do iznosa od dvije trećine potraživanja." -/
def c138_4 : FRule Features Outcome :=
  ⟨"čl. 138 st. 4", [⟨fun f => decide (f.above = true), .always⟩], Outcome.twoThirds⟩
def g138_4 : FRule Features Outcome := c138_4

def rules : List (FRule Features Outcome) :=
  [g138_1, g138_2, g138_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 138 st. 1, its own conditions: "Izvršenje na: plaći, nadoknadi umjesto plaće, nadoknadi za skraćeno radno vrijeme i nadoknadi zbog umanjenja plaće i penzije, primanja po osnovu nadoknade zbog tjelesnog oštećenja prema propisima o invalidskom osiguranju i primanja po osnovu privremene nezaposlenosti i nadoknada za rad osuđenika, može se provesti do iznosa od jedne polovine." -/
def c138_1 : FRule Features Outcome :=
  ⟨"čl. 138 st. 1", [⟨fun _ => true, .always⟩], Outcome.half⟩
def g138_1 : FRule Features Outcome := c138_1
/-- čl. 138 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, izvršenje na minimalnoj i zagarantiranoj penziji može se provesti do iznosa od jedne trećine." -/
def c138_2 : FRule Features Outcome :=
  ⟨"čl. 138 st. 2", [⟨fun f => decide (f.minimum = true), .always⟩], Outcome.third⟩
def g138_2 : FRule Features Outcome := c138_2
/-- čl. 138 st. 4, its own conditions: "Na dijelu potraživanja koji prelazi 1.000,00 KM mjesečno izvršenje se može provesti do iznosa od dvije trećine potraživanja." -/
def c138_4 : FRule Features Outcome :=
  ⟨"čl. 138 st. 4", [⟨fun f => decide (f.above = true), .always⟩], Outcome.twoThirds⟩
def g138_4 : FRule Features Outcome := c138_4

def rules : List (FRule Features Outcome) :=
  [g138_1, g138_2, g138_4]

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

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 138 st. 2", "čl. 138 st. 4"),
      ([], "čl. 138 st. 4", "čl. 138 st. 2")] := by decide

theorem text_reach_c138_1 : Text.g138_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g138_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c138_2 : Text.g138_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g138_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c138_4 : Text.g138_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g138_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 138 st. 1", "čl. 138 st. 2"),
      ([], "čl. 138 st. 2", "čl. 138 st. 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 138 st. 1", "čl. 138 st. 4"),
      ([], "čl. 138 st. 4", "čl. 138 st. 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 138 st. 1", "čl. 138 st. 2"),
      ([], "čl. 138 st. 1", "čl. 138 st. 4"),
      ([], "čl. 138 st. 2", "čl. 138 st. 1"),
      ([], "čl. 138 st. 2", "čl. 138 st. 4"),
      ([], "čl. 138 st. 4", "čl. 138 st. 1"),
      ([], "čl. 138 st. 4", "čl. 138 st. 2")] := by decide

theorem noexc_reach_c138_1 : Noexc.g138_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g138_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c138_2 : Noexc.g138_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g138_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c138_4 : Noexc.g138_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g138_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A part of a debtor's monthly salary or pension, up to 1.000 KM or above it. -/
structure IncomePart where
  /-- dio primanja preko 1.000 KM mjesečno -/
  above : Bool
  /-- minimalna i zagarantirana penzija -/
  minimum : Bool
  deriving DecidableEq, Repr

/-- The measures of a `IncomePart`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading IncomePart where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `IncomePart`. -/
def feat (s : IncomePart) : Features := ⟨s.above, s.minimum⟩

/-- čl. 138 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c138_2 : Norm IncomePart Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 138 st. 2") Text.c138_2 []

/-- čl. 138 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c138_4 : Norm IncomePart Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 138 st. 4") Text.c138_4 []

/-- čl. 138 st. 1, a duty with its exceptions čl. 138 st. 4, čl. 138 st. 2. -/
abbrev n_c138_1 : Norm IncomePart Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 138 st. 1") Text.c138_1 [(src "čl. 138 st. 4", fun f => decide (f.above = true)), (src "čl. 138 st. 2", fun f => decide (f.minimum = true))]

theorem collide_c138_2_c138_4 : Collide n_c138_2 n_c138_4 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 138 st. 2 only, one under čl. 138 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c138_2_c138_4 : GenuineConflictAt n_c138_2 n_c138_4 ⟨true, true⟩ :=
  ⟨collide_c138_2_c138_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 138 st. 1 and čl. 138 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c138_1_c138_2 : ∀ s, ¬ Collide n_c138_1 n_c138_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 138 st. 1 and čl. 138 st. 4 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c138_1_c138_4 : ∀ s, ¬ Collide n_c138_1 n_c138_4 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZip138
