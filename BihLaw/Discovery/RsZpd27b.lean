import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZpd27b

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zpd-27b.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o porezu na dohodak čl. 27b st. 2: the yearly income tax of a small farmer, by the income of the previous year.

* act: Zakon o porezu na dohodak, Službeni glasnik Republike Srpske 60/15, 5/16, 66/18, 105/19, 123/20, 49/21, 119/21, 56/22, 112/23, 110/24, 114/25; jurisdiction `rs`, rank `law`;
  version: the corpus text (60/15 with its correction and nine amending laws applied, MH-292; no official consolidated text).
* situation: A small farmer (čl. 27a) taxed as such, by the income of the previous year from farming in KM.
* measures: godišnji prihod (KM; čl. 27b st. 2 tač. 2: "lica koja su ostvarila godišnji prihod preko 12.000 KM, a najviše do 25.000 KM, plaćaju porez na dohodak u godišnjem iznosu od 200 KM").
* gap domain: every yearly income of a small farmer: čl. 27a st. 1 tač. 2 limits it to 50.000 KM (čl. 27a st. 1 tač. 2: "da ukupan godišnji prihod malog poljoprivrednika po osnovu obavljanja te djelatnosti ne prelazi iznos od 50.000 KM").
* reading: Measure: the yearly income in whole KM.
* reading: 'do X' and 'a najviše do X' include X; 'preko X' is strictly above X.
* reading: A farmer above 50.000 KM is no small farmer (čl. 27a st. 1 tač. 2) and is taxed under the general rules, so the domain stops there.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZpd27b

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
  /-- ne plaćaju porez na dohodak -/
  | k0
  /-- 200 KM -/
  | k200
  /-- 400 KM -/
  | k400
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "godišnji prihod", unit := "KM" }]

/-- čl. 27b st. 2 tač. 1, its own conditions: "lica koja su ostvarila godišnji prihod do 12.000 KM ne plaćaju porez na dohodak" -/
def c27b_2_1 : FRule Features Outcome :=
  ⟨"čl. 27b st. 2 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 12000 "KM"))⟩], Outcome.k0⟩
def g27b_2_1 : FRule Features Outcome := c27b_2_1
/-- čl. 27b st. 2 tač. 2, its own conditions: "lica koja su ostvarila godišnji prihod preko 12.000 KM, a najviše do 25.000 KM, plaćaju porez na dohodak u godišnjem iznosu od 200 KM" -/
def c27b_2_2 : FRule Features Outcome :=
  ⟨"čl. 27b st. 2 tač. 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 12000 "KM")) (.atom (.cmp 0 .le 25000 "KM")))⟩], Outcome.k200⟩
def g27b_2_2 : FRule Features Outcome := c27b_2_2
/-- čl. 27b st. 2 tač. 3, its own conditions: "lica koja su ostvarila godišnji prihod preko 25.000 KM, a najviše do 50.000 KM, plaćaju porez na dohodak u godišnjem iznosu od 400 KM" -/
def c27b_2_3 : FRule Features Outcome :=
  ⟨"čl. 27b st. 2 tač. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 25000 "KM")) (.atom (.cmp 0 .le 50000 "KM")))⟩], Outcome.k400⟩
def g27b_2_3 : FRule Features Outcome := c27b_2_3

def rules : List (FRule Features Outcome) :=
  [g27b_2_1, g27b_2_2, g27b_2_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every yearly income of a small farmer: čl. 27a st. 1 tač. 2 limits it to 50.000 KM. -/
def domain : Condition := (.atom (.cmp 0 .le 50000 "KM"))

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c27b_2_1 : Text.g27b_2_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27b_2_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c27b_2_2 : Text.g27b_2_2.Holds a0 (Logic.vecFun [12001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27b_2_2.cond a0) = .found [[12001]] by decide)
    (List.Mem.head _)

theorem text_reach_c27b_2_3 : Text.g27b_2_3.Holds a0 (Logic.vecFun [25001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27b_2_3.cond a0) = .found [[25001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsZpd27b
