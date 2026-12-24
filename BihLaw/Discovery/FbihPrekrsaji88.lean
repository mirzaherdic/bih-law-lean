import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPrekrsaji88

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-prekrsaji-88.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o prekršajima čl. 88 st. 2: single judge or panel on appeal, by the fine imposed.

* act: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25; jurisdiction `fbih`, rank `law`;
  version: 63/14 with 19/25 applied (not an official consolidated text; 19/25 left this article as it was).
* situation: An appeal against a decision that imposed a fine, by the amount of the fine.
* measures: izrečena novčana kazna (KM; čl. 88 st. 2: "kojim je izrečena novčana kazna u iznosu do 3.000,00 KM").
* gap domain: every appeal against a decision that imposed a fine (čl. 88 st. 2: "Po žalbama na rješenja prvostepenog suda kojim je izrečena novčana kazna").
* reading: Amounts in whole KM; 'do 3.000,00 KM' inclusive, 'većem od 3.000,00 KM' strict.
* reading: The paragraph speaks only of decisions that imposed a fine; appeals against other decisions are outside the domain and noted in the leads file.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPrekrsaji88

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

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

/-- čl. 88 st. 2 sentence 1, its own conditions: "Po žalbama na rješenja prvostepenog suda kojim je izrečena novčana kazna u iznosu do 3.000,00 KM odlučuje sudija pojedinac drugostepenog suda" -/
def c88_2_s1 : FRule Features Outcome :=
  ⟨"čl. 88 st. 2 sentence 1", [⟨fun _ => true, (.atom (.cmp 0 .le 3000 "KM"))⟩], Outcome.sudija⟩
def g88_2_s1 : FRule Features Outcome := c88_2_s1
/-- čl. 88 st. 2 sentence 2, its own conditions: "kojim je izrečena novčana kazna u iznosu većem od 3.000,00 KM drugostepeni sud odlučuje u vijeću sastavljenom od trojice sudija" -/
def c88_2_s2 : FRule Features Outcome :=
  ⟨"čl. 88 st. 2 sentence 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000 "KM"))⟩], Outcome.vijece⟩
def g88_2_s2 : FRule Features Outcome := c88_2_s2

def rules : List (FRule Features Outcome) :=
  [g88_2_s1, g88_2_s2]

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

theorem text_reach_c88_2_s1 : Text.g88_2_s1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g88_2_s1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c88_2_s2 : Text.g88_2_s2.Holds a0 (Logic.vecFun [3001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g88_2_s2.cond a0) = .found [[3001]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihPrekrsaji88
