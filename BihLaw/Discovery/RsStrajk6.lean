import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsStrajk6

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-strajk-6.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o štrajku čl. 6 st. 1 and čl. 13: how long before its start a strike is announced to the employer.

* act: Zakon o štrajku, Službeni glasnik Republike Srpske 111/08, 23/20; jurisdiction `rs`, rank `law`;
  version: 111/08 with 23/20 applied.
* situation: One strike at an employer that is about to be announced, by whether it is a warning strike and whether the activity is one of čl. 11.
* measures: .
* feature `warning` (yes/no): štrajk upozorenja (čl. 1 st. 4: "Štrajk se može organizovati i kao štrajk upozorenja, koji može trajati najduže jedan sat.").
* feature `general` (yes/no): djelatnost iz člana 11. (čl. 13: "U djelatnostima iz člana 11. ovog zakona štrajk se najavljuje poslodavcu najkasnije deset dana prije početka štrajka, dostavljanjem pisane odluke o stupanju u štrajk.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every strike: čl. 6 st. 1 obliges the strike committee to announce it (čl. 6 st. 1: "Štrajkački odbor dužan je da štrajk najavi poslodavcu").
* exception read: čl. 6 st. 1 clause 1 does not apply where general = true (čl. 13: "U djelatnostima iz člana 11. ovog zakona štrajk se najavljuje poslodavcu najkasnije deset dana prije početka štrajka"): čl. 6 st. 1 yields where the law sets another time limit ('ako ovim zakonom nije utvrđen drugi rok'); čl. 13 sets one for the activities of čl. 11
* exception read: čl. 6 st. 1 clause 2 does not apply where general = true (čl. 13: "U djelatnostima iz člana 11. ovog zakona štrajk se najavljuje poslodavcu najkasnije deset dana prije početka štrajka"): čl. 6 st. 1 yields where the law sets another time limit ('ako ovim zakonom nije utvrđen drugi rok'); čl. 13 sets one for the activities of čl. 11
* reading: Čl. 6 st. 1 has two time limits: seven days for a strike in general and 24 hours for a warning strike ('odnosno').
* reading: Čl. 13 names every strike in the activities of čl. 11, so a warning strike there is announced ten days ahead as well.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsStrajk6

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o štrajku (Službeni glasnik Republike Srpske 111/08, 23/20). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o štrajku",
    gazette := "Službeni glasnik Republike Srpske 111/08, 23/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- štrajk upozorenja (čl. 1 st. 4: "Štrajk se može organizovati i kao štrajk upozorenja, koji može trajati najduže jedan sat.") -/
  warning : Bool
  /-- djelatnost iz člana 11. (čl. 13: "U djelatnostima iz člana 11. ovog zakona štrajk se najavljuje poslodavcu najkasnije deset dana prije početka štrajka, dostavljanjem pisane odluke o stupanju u štrajk.") -/
  general : Bool
  deriving DecidableEq, Repr

/-- warning = false, general = false -/
def a0 : Features := ⟨false, false⟩
/-- warning = false, general = true -/
def a1 : Features := ⟨false, true⟩
/-- warning = true, general = false -/
def a2 : Features := ⟨true, false⟩
/-- warning = true, general = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the time limit for the announcement. -/
inductive Outcome where
  /-- najkasnije sedam dana -/
  | days7
  /-- 24 časa -/
  | hours24
  /-- najkasnije deset dana -/
  | days10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 6 st. 1 clause 1, its own conditions: "najkasnije sedam dana prije dana određenog za početak štrajka" -/
def c6_1_k1 : FRule Features Outcome :=
  ⟨"čl. 6 st. 1 clause 1", [⟨fun f => decide (f.warning = false), .always⟩], Outcome.days7⟩
/-- čl. 6 st. 1 clause 1 as the grid takes it, minus its exceptions (čl. 13: "U djelatnostima iz člana 11. ovog zakona štrajk se najavljuje poslodavcu najkasnije deset dana prije početka štrajka"). -/
def g6_1_k1 : FRule Features Outcome := c6_1_k1.minus [(fun f => decide (f.general = true))]
/-- čl. 6 st. 1 clause 2, its own conditions: "24 časa prije početka štrajka upozorenja" -/
def c6_1_k2 : FRule Features Outcome :=
  ⟨"čl. 6 st. 1 clause 2", [⟨fun f => decide (f.warning = true), .always⟩], Outcome.hours24⟩
/-- čl. 6 st. 1 clause 2 as the grid takes it, minus its exceptions (čl. 13: "U djelatnostima iz člana 11. ovog zakona štrajk se najavljuje poslodavcu najkasnije deset dana prije početka štrajka"). -/
def g6_1_k2 : FRule Features Outcome := c6_1_k2.minus [(fun f => decide (f.general = true))]
/-- čl. 13, its own conditions: "U djelatnostima iz člana 11. ovog zakona štrajk se najavljuje poslodavcu najkasnije deset dana prije početka štrajka, dostavljanjem pisane odluke o stupanju u štrajk." -/
def c13 : FRule Features Outcome :=
  ⟨"čl. 13", [⟨fun f => decide (f.general = true), .always⟩], Outcome.days10⟩
def g13 : FRule Features Outcome := c13

def rules : List (FRule Features Outcome) :=
  [g6_1_k1, g6_1_k2, g13]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every strike: čl. 6 st. 1 obliges the strike committee to announce it. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 6 st. 1 clause 1, its own conditions: "najkasnije sedam dana prije dana određenog za početak štrajka" -/
def c6_1_k1 : FRule Features Outcome :=
  ⟨"čl. 6 st. 1 clause 1", [⟨fun f => decide (f.warning = false), .always⟩], Outcome.days7⟩
def g6_1_k1 : FRule Features Outcome := c6_1_k1
/-- čl. 6 st. 1 clause 2, its own conditions: "24 časa prije početka štrajka upozorenja" -/
def c6_1_k2 : FRule Features Outcome :=
  ⟨"čl. 6 st. 1 clause 2", [⟨fun f => decide (f.warning = true), .always⟩], Outcome.hours24⟩
def g6_1_k2 : FRule Features Outcome := c6_1_k2
/-- čl. 13, its own conditions: "U djelatnostima iz člana 11. ovog zakona štrajk se najavljuje poslodavcu najkasnije deset dana prije početka štrajka, dostavljanjem pisane odluke o stupanju u štrajk." -/
def c13 : FRule Features Outcome :=
  ⟨"čl. 13", [⟨fun f => decide (f.general = true), .always⟩], Outcome.days10⟩
def g13 : FRule Features Outcome := c13

def rules : List (FRule Features Outcome) :=
  [g6_1_k1, g6_1_k2, g13]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every strike: čl. 6 st. 1 obliges the strike committee to announce it. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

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

theorem text_reach_c6_1_k1 : Text.g6_1_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_1_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c6_1_k2 : Text.g6_1_k2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g6_1_k2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c13 : Text.g13.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 6 st. 1 clause 1", "čl. 13"),
      ([], "čl. 13", "čl. 6 st. 1 clause 1")] := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 6 st. 1 clause 2", "čl. 13"),
      ([], "čl. 13", "čl. 6 st. 1 clause 2")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc, a2: every value of the domain has an outcome. -/
theorem noexc_gaps_2 : checkGaps (Noexc.schedule.at a2) Noexc.domain = .none := by decide

/-- Noexc, a3: every value of the domain has an outcome. -/
theorem noexc_gaps_3 : checkGaps (Noexc.schedule.at a3) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c6_1_k1 : Noexc.g6_1_k1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g6_1_k1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c6_1_k2 : Noexc.g6_1_k2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g6_1_k2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c13 : Noexc.g13.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g13.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One strike at an employer that is about to be announced, by whether it is a warning strike and whether the activity is one of čl. 11. -/
structure StrikeNotice where
  /-- štrajk upozorenja -/
  warning : Bool
  /-- djelatnost iz člana 11. -/
  general : Bool
  deriving DecidableEq, Repr

/-- The measures of a `StrikeNotice`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading StrikeNotice where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `StrikeNotice`. -/
def feat (s : StrikeNotice) : Features := ⟨s.warning, s.general⟩

/-- čl. 6 st. 1 clause 1, a duty with its exceptions čl. 13. -/
abbrev n_c6_1_k1 : Norm StrikeNotice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 6 st. 1 clause 1") Text.c6_1_k1 [(src "čl. 13", fun f => decide (f.general = true))]

/-- čl. 13, a duty with no exception written elsewhere. -/
abbrev n_c13 : Norm StrikeNotice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 13") Text.c13 []

/-- čl. 6 st. 1 clause 2, a duty with its exceptions čl. 13. -/
abbrev n_c6_1_k2 : Norm StrikeNotice Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 6 st. 1 clause 2") Text.c6_1_k2 [(src "čl. 13", fun f => decide (f.general = true))]

/-- Without the exceptions čl. 6 st. 1 clause 1 and čl. 13 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_1_k1_c13 : ∀ s, ¬ Collide n_c6_1_k1 n_c13 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 6 st. 1 clause 2 and čl. 13 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c6_1_k2_c13 : ∀ s, ¬ Collide n_c6_1_k2 n_c13 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsStrajk6
