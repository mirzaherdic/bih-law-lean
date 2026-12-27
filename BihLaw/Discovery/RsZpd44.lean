import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZpd44

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zpd-44.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o porezu na dohodak čl. 44: the yearly tax on income from foreign sources, by the declared yearly income.

* act: Zakon o porezu na dohodak, Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25; jurisdiction `rs`, rank `law`;
  version: the corpus text (60/15 with its correction and nine amending laws applied, MH-292; no official consolidated text).
* situation: A qualified investor (čl. 42, 43) who declares income from foreign sources for a year, by the declared yearly income in KM.
* measures: prijavljeni godišnji dohodak (KM; čl. 44 tač. 2: "preko 2.000.000 KM do 10.000.000 KM godišnji porez iznosi 250.000 KM").
* gap domain: every declared yearly income from foreign sources: the tax is paid yearly in an absolute amount (čl. 44: "Porez na dohodak iz stranih izvora plaća se godišnje u apsolutnom iznosu, i to za prijavljeni godišnji dohodak u iznosu:").
* reading: Measure: the declared yearly income in whole KM; an income with fening lies between two whole amounts and falls in the band or the hole around it.
* reading: 'do X' and 'preko X do Y' include the upper end, 'preko X' is strictly above X, so neighbouring bands do not overlap.
* reading: The article gives no rule for an amount outside its bands; that the first band has no lower end is read from 'do 2.000.000 KM'.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZpd44

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o porezu na dohodak (Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o porezu na dohodak",
    gazette := "Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the yearly tax the point fixes. -/
inductive Outcome where
  /-- 150.000 KM -/
  | k150_000
  /-- 250.000 KM -/
  | k250_000
  /-- 500.000 KM -/
  | k500_000
  /-- 600.000 KM -/
  | k600_000
  /-- 700.000 KM -/
  | k700_000
  /-- 800.000 KM -/
  | k800_000
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "prijavljeni godišnji dohodak", unit := "KM" }]

/-- čl. 44 tač. 1, its own conditions: "do 2.000.000 KM godišnji porez iznosi 150.000 KM" -/
def c44_1 : FRule Features Outcome :=
  ⟨"čl. 44 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 2000000 "KM"))⟩], Outcome.k150_000⟩
def g44_1 : FRule Features Outcome := c44_1
/-- čl. 44 tač. 2, its own conditions: "preko 2.000.000 KM do 10.000.000 KM godišnji porez iznosi 250.000 KM" -/
def c44_2 : FRule Features Outcome :=
  ⟨"čl. 44 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 2000000 "KM")) (.atom (.cmp 0 .le 10000000 "KM")))⟩], Outcome.k250_000⟩
def g44_2 : FRule Features Outcome := c44_2
/-- čl. 44 tač. 3, its own conditions: "preko 10.000.000 KM do 20.000.000 KM godišnji porez iznosi 500.000 KM" -/
def c44_3 : FRule Features Outcome :=
  ⟨"čl. 44 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 10000000 "KM")) (.atom (.cmp 0 .le 20000000 "KM")))⟩], Outcome.k500_000⟩
def g44_3 : FRule Features Outcome := c44_3
/-- čl. 44 tač. 4, its own conditions: "preko 20.000.000 KM do 30.000.000 KM godišnji porez iznosi 600.000 KM" -/
def c44_4 : FRule Features Outcome :=
  ⟨"čl. 44 tač. 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 20000000 "KM")) (.atom (.cmp 0 .le 30000000 "KM")))⟩], Outcome.k600_000⟩
def g44_4 : FRule Features Outcome := c44_4
/-- čl. 44 tač. 5, its own conditions: "preko 40.000.000 KM do 50.000.000 KM godišnji porez iznosi 700.000 KM" -/
def c44_5 : FRule Features Outcome :=
  ⟨"čl. 44 tač. 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 40000000 "KM")) (.atom (.cmp 0 .le 50000000 "KM")))⟩], Outcome.k700_000⟩
def g44_5 : FRule Features Outcome := c44_5
/-- čl. 44 tač. 6, its own conditions: "preko 50.000.000 KM godišnji porez iznosi 800.000 KM" -/
def c44_6 : FRule Features Outcome :=
  ⟨"čl. 44 tač. 6", [⟨fun _ => true, (.atom (.cmp 0 .gt 50000000 "KM"))⟩], Outcome.k800_000⟩
def g44_6 : FRule Features Outcome := c44_6

def rules : List (FRule Features Outcome) :=
  [g44_1, g44_2, g44_3, g44_4, g44_5, g44_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every declared yearly income from foreign sources: the tax is paid yearly in an absolute amount. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[30000001]] := by decide

theorem text_reach_c44_1 : Text.g44_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g44_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c44_2 : Text.g44_2.Holds a0 (Logic.vecFun [2000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g44_2.cond a0) = .found [[2000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c44_3 : Text.g44_3.Holds a0 (Logic.vecFun [10000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g44_3.cond a0) = .found [[10000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c44_4 : Text.g44_4.Holds a0 (Logic.vecFun [20000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g44_4.cond a0) = .found [[20000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c44_5 : Text.g44_5.Holds a0 (Logic.vecFun [40000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g44_5.cond a0) = .found [[40000001]] by decide)
    (List.Mem.head _)

theorem text_reach_c44_6 : Text.g44_6.Holds a0 (Logic.vecFun [50000001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g44_6.cond a0) = .found [[50000001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsZpd44
