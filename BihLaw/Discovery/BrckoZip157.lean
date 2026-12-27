import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZip157

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zip-157.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine čl. 157 st. 1 to 3: the largest share of a monthly salary that enforcement may take for an ordinary claim.

* act: Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 29/26; jurisdiction `brcko`, rank `law`;
  version: official consolidated text, Službeni glasnik Brčko distrikta BiH 29/26.
* situation: A part of a debtor's monthly salary, up to 1.000 KM or above it, from which a claim on another ground than maintenance or the damage of st. 1 is enforced.
* measures: .
* feature `above` (yes/no): dio plate preko 1.000 KM mjesečno (čl. 157 st. 2: "Ako su potraživanja veća od 1.000,00 KM mjesečno, ograničenje se primjenjuje do iznosa potraživanja od 1.000,00 KM mjesečno, a na preostalom dijelu potraživanja može se provesti izvršenje bez ograničenja.").
* feature `guaranteed` (yes/no): zagarantovana plata (čl. 157 st. 3: "Ako izvršenik prima zagarantovanu platu u skladu s kolektivnim ugovorom ili zakonom").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the paragraphs cover every salary by their own words; the search is for collisions, no article names a further domain to test for a gap.
* exception read: čl. 157 st. 1 does not apply where above = true (čl. 157 st. 2: "na preostalom dijelu potraživanja može se provesti izvršenje bez ograničenja"): st. 2 lifts the limit of st. 1 for the part of the income above 1.000 KM
* exception read: čl. 157 st. 1 does not apply where guaranteed = true (čl. 157 st. 3: "Ako izvršenik prima zagarantovanu platu u skladu s kolektivnim ugovorom ili zakonom"): st. 3 sets lower shares for a guaranteed salary, so it takes that salary out of st. 1
* reading: Only claims 'po drugom osnovu' are entered (one third, one quarter); for maintenance and the damage of st. 1 the shares are one half and one third and the pattern is the same.
* reading: The share is read for each part of the salary, because st. 2 treats the first 1.000 KM and the rest differently.
* reading: Pensions, compensations and the incomes of the later paragraphs are left out.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZip157

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 29/26). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 29/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- dio plate preko 1.000 KM mjesečno (čl. 157 st. 2: "Ako su potraživanja veća od 1.000,00 KM mjesečno, ograničenje se primjenjuje do iznosa potraživanja od 1.000,00 KM mjesečno, a na preostalom dijelu potraživanja može se provesti izvršenje bez ograničenja.") -/
  above : Bool
  /-- zagarantovana plata (čl. 157 st. 3: "Ako izvršenik prima zagarantovanu platu u skladu s kolektivnim ugovorom ili zakonom") -/
  guaranteed : Bool
  deriving DecidableEq, Repr

/-- above = false, guaranteed = false -/
def a0 : Features := ⟨false, false⟩
/-- above = false, guaranteed = true -/
def a1 : Features := ⟨false, true⟩
/-- above = true, guaranteed = false -/
def a2 : Features := ⟨true, false⟩
/-- above = true, guaranteed = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the largest share enforcement may take of that part. -/
inductive Outcome where
  /-- jedne trećine -/
  | third
  /-- jedne četvrtine -/
  | quarter
  /-- bez ograničenja -/
  | free
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 157 st. 1, its own conditions: "Izvršenje na plati, nadoknadi umjesto plate, nadoknadi za skraćeno radno vrijeme i nadoknadi zbog umanjenja plate i penzije, radi naplate potraživanja po osnovi zakonskog izdržavanja, nadoknade štete nastale zbog narušenja zdravlja ili smanjenja odnosno gubitka radne sposobnosti i nadoknade štete za izgubljeno izdržavanje zbog smrti davaoca izdržavanja može se provesti do iznosa od jedne polovine, a radi naplate potraživanja po drugoj osnovi do iznosa od jedne trećine plate, nadoknade umjesto plate ili penzije" -/
def c157_1 : FRule Features Outcome :=
  ⟨"čl. 157 st. 1", [⟨fun _ => true, .always⟩], Outcome.third⟩
/-- čl. 157 st. 1 as the grid takes it, minus its exceptions (čl. 157 st. 2: "na preostalom dijelu potraživanja može se provesti izvršenje bez ograničenja"; čl. 157 st. 3: "Ako izvršenik prima zagarantovanu platu u skladu s kolektivnim ugovorom ili zakonom"). -/
def g157_1 : FRule Features Outcome := c157_1.minus [(fun f => decide (f.above = true)), (fun f => decide (f.guaranteed = true))]
/-- čl. 157 st. 2, its own conditions: "Ako su potraživanja veća od 1.000,00 KM mjesečno, ograničenje se primjenjuje do iznosa potraživanja od 1.000,00 KM mjesečno, a na preostalom dijelu potraživanja može se provesti izvršenje bez ograničenja." -/
def c157_2 : FRule Features Outcome :=
  ⟨"čl. 157 st. 2", [⟨fun f => decide (f.above = true), .always⟩], Outcome.free⟩
def g157_2 : FRule Features Outcome := c157_2
/-- čl. 157 st. 3, its own conditions: "Ako izvršenik prima zagarantovanu platu u skladu s kolektivnim ugovorom ili zakonom, izvršenje radi naplate potraživanja iz stava 1 ovog člana može se provesti do iznosa od jedne trećine odnosno do iznosa jedne četvrtine takve plate." -/
def c157_3 : FRule Features Outcome :=
  ⟨"čl. 157 st. 3", [⟨fun f => decide (f.guaranteed = true), .always⟩], Outcome.quarter⟩
def g157_3 : FRule Features Outcome := c157_3

def rules : List (FRule Features Outcome) :=
  [g157_1, g157_2, g157_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 157 st. 1, its own conditions: "Izvršenje na plati, nadoknadi umjesto plate, nadoknadi za skraćeno radno vrijeme i nadoknadi zbog umanjenja plate i penzije, radi naplate potraživanja po osnovi zakonskog izdržavanja, nadoknade štete nastale zbog narušenja zdravlja ili smanjenja odnosno gubitka radne sposobnosti i nadoknade štete za izgubljeno izdržavanje zbog smrti davaoca izdržavanja može se provesti do iznosa od jedne polovine, a radi naplate potraživanja po drugoj osnovi do iznosa od jedne trećine plate, nadoknade umjesto plate ili penzije" -/
def c157_1 : FRule Features Outcome :=
  ⟨"čl. 157 st. 1", [⟨fun _ => true, .always⟩], Outcome.third⟩
def g157_1 : FRule Features Outcome := c157_1
/-- čl. 157 st. 2, its own conditions: "Ako su potraživanja veća od 1.000,00 KM mjesečno, ograničenje se primjenjuje do iznosa potraživanja od 1.000,00 KM mjesečno, a na preostalom dijelu potraživanja može se provesti izvršenje bez ograničenja." -/
def c157_2 : FRule Features Outcome :=
  ⟨"čl. 157 st. 2", [⟨fun f => decide (f.above = true), .always⟩], Outcome.free⟩
def g157_2 : FRule Features Outcome := c157_2
/-- čl. 157 st. 3, its own conditions: "Ako izvršenik prima zagarantovanu platu u skladu s kolektivnim ugovorom ili zakonom, izvršenje radi naplate potraživanja iz stava 1 ovog člana može se provesti do iznosa od jedne trećine odnosno do iznosa jedne četvrtine takve plate." -/
def c157_3 : FRule Features Outcome :=
  ⟨"čl. 157 st. 3", [⟨fun f => decide (f.guaranteed = true), .always⟩], Outcome.quarter⟩
def g157_3 : FRule Features Outcome := c157_3

def rules : List (FRule Features Outcome) :=
  [g157_1, g157_2, g157_3]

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
    .found [([], "čl. 157 st. 2", "čl. 157 st. 3"),
      ([], "čl. 157 st. 3", "čl. 157 st. 2")] := by decide

theorem text_reach_c157_1 : Text.g157_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g157_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c157_2 : Text.g157_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g157_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c157_3 : Text.g157_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g157_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 157 st. 1", "čl. 157 st. 3"),
      ([], "čl. 157 st. 3", "čl. 157 st. 1")] := by decide

/-- Noexc, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) =
    .found [([], "čl. 157 st. 1", "čl. 157 st. 2"),
      ([], "čl. 157 st. 2", "čl. 157 st. 1")] := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 157 st. 1", "čl. 157 st. 2"),
      ([], "čl. 157 st. 1", "čl. 157 st. 3"),
      ([], "čl. 157 st. 2", "čl. 157 st. 1"),
      ([], "čl. 157 st. 2", "čl. 157 st. 3"),
      ([], "čl. 157 st. 3", "čl. 157 st. 1"),
      ([], "čl. 157 st. 3", "čl. 157 st. 2")] := by decide

theorem noexc_reach_c157_1 : Noexc.g157_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g157_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c157_2 : Noexc.g157_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g157_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c157_3 : Noexc.g157_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g157_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A part of a debtor's monthly salary, up to 1.000 KM or above it, from which a claim on another ground than maintenance or the damage of st. 1 is enforced. -/
structure SalaryPart where
  /-- dio plate preko 1.000 KM mjesečno -/
  above : Bool
  /-- zagarantovana plata -/
  guaranteed : Bool
  deriving DecidableEq, Repr

/-- The measures of a `SalaryPart`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading SalaryPart where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `SalaryPart`. -/
def feat (s : SalaryPart) : Features := ⟨s.above, s.guaranteed⟩

/-- čl. 157 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c157_2 : Norm SalaryPart Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 157 st. 2") Text.c157_2 []

/-- čl. 157 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c157_3 : Norm SalaryPart Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 157 st. 3") Text.c157_3 []

/-- čl. 157 st. 1, a duty with its exceptions čl. 157 st. 2, čl. 157 st. 3. -/
abbrev n_c157_1 : Norm SalaryPart Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 157 st. 1") Text.c157_1 [(src "čl. 157 st. 2", fun f => decide (f.above = true)), (src "čl. 157 st. 3", fun f => decide (f.guaranteed = true))]

theorem collide_c157_2_c157_3 : Collide n_c157_2 n_c157_3 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 157 st. 2 only, one under čl. 157 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c157_2_c157_3 : GenuineConflictAt n_c157_2 n_c157_3 ⟨true, true⟩ :=
  ⟨collide_c157_2_c157_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 157 st. 1 and čl. 157 st. 3 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c157_1_c157_3 : ∀ s, ¬ Collide n_c157_1 n_c157_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 157 st. 1 and čl. 157 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c157_1_c157_2 : ∀ s, ¬ Collide n_c157_1 n_c157_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BrckoZip157
