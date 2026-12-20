import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPripadnostNaknade

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pripadnost-naknade.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o pripadnosti javnih prihoda čl. 4 tač. c, čl. 10 tač. c, čl. 13 st. 1 tač. b and c: which level charges and fees belong to.

* act: Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22; jurisdiction `fbih`, rank `law`;
  version: 22/06 with 22/09, 35/14, 94/15 and 17/22 applied (corpus/; 43/08 not applied, meta.json notes).
* situation: One charge or fee ('naknade i takse') established in the Federation, with the level of government whose regulation establishes it and whether it is a charge for the use and development of land.
* measures: .
* feature `nivo` (`fed` (Federacije), `kant` (kantona), `jls` (jedinica lokalne samouprave)): level of government whose regulation establishes the revenue, or who owns the resource or property (čl. 3 st. 1: "raspodjeljuju se između Federacije, kantona i jedinica lokalne samouprave").
* feature `zemljiste` (yes/no): a charge for the use and development of land (čl. 13 st. 1 tač. b: "naknada po osnovu korištenja i uređenja zemljišta").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: every revenue of these kinds established in the Federation (čl. 1), with one of the three levels among which čl. 3 st. 1 distributes public revenues (čl. 1: "Ovim Zakonom uređuje se pripadnost javnih prihoda koji su ustanovljeni zakonima na teritoriji Federacije Bosne i Hercegovine").
* reading: The situation type holds only charges and fees: the four rules are those of čl. 4, 10 and 13 on 'naknade i takse' and on the land charges, which čl. 13 st. 1 tač. b names as 'naknada'; each rule's words for that are in its quote.
* reading: The level is the one whose regulation the item names ('u skladu sa federalnim/kantonalnim propisima/propisima jedinica lokalne samouprave'); čl. 13 st. 1 tač. b names none.
* reading: Revenues established by regulations of Bosnia and Herzegovina (čl. 2 st. 1) are left out of the situation type: čl. 3 st. 1 distributes public revenues among the Federation, the cantons and the local units only, and the state-level share comes through the single account (čl. 4 tač. a, čl. 6), outside this schedule.
* not modelled (unsupported): čl. 13 st. 4, "Općinska vijeća donose propise kojima se utvrđuje visina naknada po osnovu korištenja i uređenja zemljišta": a competence to set the amount of the land charges, not a level a revenue belongs to; it is read with every raw collision of čl. 13 st. 1 tač. b.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPripadnostNaknade

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o pripadnosti javnih prihoda u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 22/06, 43/08, 22/09, 35/14, 94/15, 17/22", article }

/-- level of government whose regulation establishes the revenue, or who owns the resource or property (čl. 3 st. 1: "raspodjeljuju se između Federacije, kantona i jedinica lokalne samouprave"). -/
inductive Level where
  /-- Federacije (čl. 3 st. 1) -/
  | fed
  /-- kantona (čl. 3 st. 1) -/
  | kant
  /-- jedinica lokalne samouprave (čl. 3 st. 1) -/
  | jls
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- level of government whose regulation establishes the revenue, or who owns the resource or property (čl. 3 st. 1: "raspodjeljuju se između Federacije, kantona i jedinica lokalne samouprave") -/
  nivo : Level
  /-- a charge for the use and development of land (čl. 13 st. 1 tač. b: "naknada po osnovu korištenja i uređenja zemljišta") -/
  zemljiste : Bool
  deriving DecidableEq, Repr

/-- nivo = fed, zemljiste = false -/
def a0 : Features := ⟨.fed, false⟩
/-- nivo = fed, zemljiste = true -/
def a1 : Features := ⟨.fed, true⟩
/-- nivo = kant, zemljiste = false -/
def a2 : Features := ⟨.kant, false⟩
/-- nivo = kant, zemljiste = true -/
def a3 : Features := ⟨.kant, true⟩
/-- nivo = jls, zemljiste = false -/
def a4 : Features := ⟨.jls, false⟩
/-- nivo = jls, zemljiste = true -/
def a5 : Features := ⟨.jls, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the level the revenue belongs to (the list's lead-in). -/
inductive Outcome where
  /-- Federaciji -/
  | fed
  /-- Kantonima -/
  | kant
  /-- jedinicama lokalne samouprave -/
  | jls
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4 tač. c, its own conditions: "c) naknade i takse u skladu sa federalnim propisima;" -/
def c4_c : FRule Features Outcome :=
  ⟨"čl. 4 tač. c", [⟨fun f => decide (f.nivo = .fed), .always⟩], Outcome.fed⟩
def g4_c : FRule Features Outcome := c4_c
/-- čl. 10 tač. c, its own conditions: "c) naknade i takse u skladu sa kantonalnim propisima;" -/
def c10_c : FRule Features Outcome :=
  ⟨"čl. 10 tač. c", [⟨fun f => decide (f.nivo = .kant), .always⟩], Outcome.kant⟩
def g10_c : FRule Features Outcome := c10_c
/-- čl. 13 st. 1 tač. b, its own conditions: "b) 100% od naknada po osnovu korištenja i uređenja zemljišta;" -/
def c13_1_b : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. b", [⟨fun f => decide (f.zemljiste = true), .always⟩], Outcome.jls⟩
def g13_1_b : FRule Features Outcome := c13_1_b
/-- čl. 13 st. 1 tač. c, its own conditions: "c) naknade i takse u skladu sa propisima jedinica lokalne samouprave;" -/
def c13_1_c : FRule Features Outcome :=
  ⟨"čl. 13 st. 1 tač. c", [⟨fun f => decide (f.nivo = .jls), .always⟩], Outcome.jls⟩
def g13_1_c : FRule Features Outcome := c13_1_c

def rules : List (FRule Features Outcome) :=
  [g4_c, g10_c, g13_1_b, g13_1_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every revenue of these kinds established in the Federation (čl. 1), with one of the three levels among which čl. 3 st. 1 distributes public revenues. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 4 tač. c", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 1 tač. b", "čl. 4 tač. c")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 10 tač. c", "čl. 13 st. 1 tač. b"),
      ([], "čl. 13 st. 1 tač. b", "čl. 10 tač. c")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c4_c : Text.g4_c.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_c.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_c : Text.g10_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_b : Text.g13_1_b.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_b.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_1_c : Text.g13_1_c.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_1_c.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One charge or fee ('naknade i takse') established in the Federation, with the level of government whose regulation establishes it and whether it is a charge for the use and development of land. -/
structure Charge where
  /-- level of government whose regulation establishes the revenue, or who owns the resource or property -/
  nivo : Level
  /-- a charge for the use and development of land -/
  zemljiste : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Charge`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Charge where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.fed, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Charge`. -/
def feat (s : Charge) : Features := ⟨s.nivo, s.zemljiste⟩

/-- čl. 4 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c4_c : Norm Charge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 4 tač. c") Text.c4_c []

/-- čl. 13 st. 1 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c13_1_b : Norm Charge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13 st. 1 tač. b") Text.c13_1_b []

/-- čl. 10 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c10_c : Norm Charge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 tač. c") Text.c10_c []

theorem collide_c4_c_c13_1_b : Collide n_c4_c n_c13_1_b ⟨.fed, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 4 tač. c only, one under čl. 13 st. 1 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c4_c_c13_1_b : GenuineConflictAt n_c4_c n_c13_1_b ⟨.fed, true⟩ :=
  ⟨collide_c4_c_c13_1_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.fed, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.kant, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c10_c_c13_1_b : Collide n_c10_c n_c13_1_b ⟨.kant, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 10 tač. c only, one under čl. 13 st. 1 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c10_c_c13_1_b : GenuineConflictAt n_c10_c n_c13_1_b ⟨.kant, true⟩ :=
  ⟨collide_c10_c_c13_1_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.kant, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.fed, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihPripadnostNaknade
