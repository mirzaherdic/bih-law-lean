import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkSs97

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-ss-97.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZDK Zakon o srednjoj školi čl. 97 st. 1 and 3: make-up exam or repeating the grade, by the number of failing grades at the end of the second half-year.

* act: Zakon o srednjoj školi, Službene novine Zeničko-dobojskog kantona 9/17; jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: 9/17 as published (never amended, meta.json).
* situation: A secondary-school pupil at the end of the second half-year (or of the education), by the number of failing grades.
* measures: broj nedovoljnih ocjena na kraju drugog polugodišta (nedovoljna ocjena; čl. 97 st. 3: "Učenik koji na kraju drugog polugodišta ima tri i više nedovoljnih ocjena").
* gap domain: every pupil at the end of the second half-year; a pupil with no failing grade has finished the grade (čl. 96 st. 4), so a gap at 0 is read, not a defect (čl. 97 st. 1: "Učenik koji na kraju drugog polugodišta, odnosno obrazovanja ima").
* reading: Measure: the number of failing grades at the end of the second half-year, a whole count. 'jednu ili dvije' is one to two (ge 1, le 2: a whole count that is one or two), 'tri i više' at least three (ge 3).
* reading: The outcome is what the year's end leads to: the make-up exam in August (st. 1) or repeating the grade (st. 3); the two clash for one pupil (Outcomes.exact). A pupil with no failing grade has finished the grade (čl. 96 st. 4), so the gap search's point 0 is that case, not a defect.
* not modelled (unsupported): čl. 97 st. 2, "Učenik koji ne položi popravni ispit upućuje se da ponovi razred.": the result of the make-up exam is not a count; it follows st. 1.
* not modelled (unsupported): čl. 97 st. 4, "Učenik srednje škole može u toku obrazovanja ponoviti samo jedan razred.": how many grades a pupil has repeated, another measure (an ordinal limit on repeating), read in the record.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkSs97

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o srednjoj školi (Službene novine Zeničko-dobojskog kantona 9/17). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Zeničko-dobojskog kantona 9/17", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what the end of the second half-year leads to for a pupil with failing grades. -/
inductive Outcome where
  /-- upućuje se na popravni ispit -/
  | popravni
  /-- upućuje se da ponovi razred -/
  | ponavlja
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj nedovoljnih ocjena na kraju drugog polugodišta", unit := "nedovoljna ocjena" }]

/-- čl. 97 st. 1, its own conditions: "Učenik koji na kraju drugog polugodišta, odnosno obrazovanja ima jednu ili dvije nedovoljne ocjene upućuje se na popravni ispit u avgustovskom ispitnom roku." -/
def c97_1 : FRule Features Outcome :=
  ⟨"čl. 97 st. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 1 "nedovoljna ocjena")) (.atom (.cmp 0 .le 2 "nedovoljna ocjena")))⟩], Outcome.popravni⟩
def g97_1 : FRule Features Outcome := c97_1
/-- čl. 97 st. 3, its own conditions: "Učenik koji na kraju drugog polugodišta ima tri i više nedovoljnih ocjena upućuje se da ponovi razred." -/
def c97_3 : FRule Features Outcome :=
  ⟨"čl. 97 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .ge 3 "nedovoljna ocjena"))⟩], Outcome.ponavlja⟩
def g97_3 : FRule Features Outcome := c97_3

def rules : List (FRule Features Outcome) :=
  [g97_1, g97_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every pupil at the end of the second half-year; a pupil with no failing grade has finished the grade (čl. 96 st. 4), so a gap at 0 is read, not a defect. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[0]] := by decide

theorem text_reach_c97_1 : Text.g97_1.Holds a0 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_1.cond a0) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c97_3 : Text.g97_3.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_3.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.ZdkSs97
