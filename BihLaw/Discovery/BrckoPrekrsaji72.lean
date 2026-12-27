import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoPrekrsaji72

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-prekrsaji-72.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o prekršajima čl. 72 st. 2 and 3: single judge or panel on appeal, by the fine imposed.

* act: Zakon o prekršajima Brčko distrikta BiH, Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22; jurisdiction `brcko`, rank `law`;
  version: 24/07; čl. 72 never amended; not an official consolidated text.
* situation: An appeal against a decision that imposed a fine, by its amount.
* measures: izrečena novčana kazna (KM; čl. 72 st. 2: "izrečena novčana kazna do tri hiljade konvertibilnih maraka (3.000,00 KM)").
* gap domain: every appeal against a decision that imposed a fine (čl. 72 st. 2: "Po žalbi na rješenje prvostepenog suda kojim je izrečena novčana kazna").
* reading: Amounts in whole KM; 'do' inclusive, 'veća od' strict.
* reading: The paragraphs speak only of decisions that imposed a fine; appeals against other decisions are outside the domain.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoPrekrsaji72

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima Brčko distrikta BiH (Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o prekršajima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 24/07, 6/12, 11/12, 29/16, 6/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- who decides the appeal in the second-instance court. -/
inductive Outcome where
  /-- sudija pojedinac -/
  | sudija
  /-- vijeću -/
  | vijece
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "izrečena novčana kazna", unit := "KM" }]

/-- čl. 72 st. 2, its own conditions: "Po žalbi na rješenje prvostepenog suda kojim je izrečena novčana kazna do tri hiljade konvertibilnih maraka (3.000,00 KM) odlučuje sudija pojedinac drugostepenog suda" -/
def c72_2 : FRule Features Outcome :=
  ⟨"čl. 72 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 3000 "KM"))⟩], Outcome.sudija⟩
def g72_2 : FRule Features Outcome := c72_2
/-- čl. 72 st. 3, its own conditions: "kojim je izrečena novčana kazna veća od tri hiljade konvertibilnih maraka (3.000,00 KM), drugostepeni sud odlučuje u vijeću sastavljenom od trojice sudija" -/
def c72_3 : FRule Features Outcome :=
  ⟨"čl. 72 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000 "KM"))⟩], Outcome.vijece⟩
def g72_3 : FRule Features Outcome := c72_3

def rules : List (FRule Features Outcome) :=
  [g72_2, g72_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal against a decision that imposed a fine. -/
def domain : Condition := .always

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

theorem text_reach_c72_2 : Text.g72_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g72_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c72_3 : Text.g72_3.Holds a0 (Logic.vecFun [3001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g72_3.cond a0) = .found [[3001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BrckoPrekrsaji72
