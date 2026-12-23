import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZo35

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zo-35.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obrtu čl. 35 st. 1–3 and čl. 37 tač. g: a temporary suspension by its length and reason.

* act: Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine, Službene novine Federacije BiH 75/21; jurisdiction `fbih`, rank `law`;
  version: 75/21 as published (no amendment).
* situation: A temporary suspension of a craft, by its length and the reason for it.
* measures: trajanje privremene obustave (godina; čl. 35 st. 1: "u trajanju do jedne godine").
* feature `reason` (`other` (Obrtnik može privremeno obustaviti), `illness` (slučaju bolesti ili nastupa više sile), `maternity` (porodiljski dopust)): razlog obustave (čl. 35 st. 1: "Obrtnik može privremeno obustaviti obavljanje obrta").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every temporary suspension, of any length and reason (čl. 35 st. 1: "Obrtnik može privremeno obustaviti obavljanje obrta").
* reading: Durations are whole years. Both thresholds are whole years, so a suspension of a year and a day sorts with two years ('dužem od jedne godine'), and nothing is lost between the grid's values.
* reading: 'Do jedne godine' and 'do tri godine' include the full year, as čl. 37 tač. g ends the craft only beyond it ('dužem od').
* reading: Čl. 37 tač. g is read with the paragraph it cites for each length: over one year where st. 1 is the ground, over three where st. 2 or 3 is.
* not modelled (unsupported): čl. 35 st. 7, "najkasnije u roku od osam dana prije isteka trajanja privremene obustave obrta": a time limit counted back from the end of the suspension (a computed date): read as an impossible duty instead.
* not modelled (unsupported): čl. 35 st. 1, "najkasnije u roku od sedam dana od dana obustave": a time limit counted from the suspension (a computed date).
* not modelled (unsupported): čl. 37 tač. l, "duže od šest mjeseci ne ostvaruje prihod niti rashod od obrta": another measure (months without income), for a craftsman who has not suspended the craft.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZo35

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 75/21). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obrtu i srodnim djelatnostima u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/21", article }

/-- razlog obustave (čl. 35 st. 1: "Obrtnik može privremeno obustaviti obavljanje obrta"). -/
inductive Reason where
  /-- Obrtnik može privremeno obustaviti (čl. 35 st. 1) -/
  | other
  /-- slučaju bolesti ili nastupa više sile (čl. 35 st. 2) -/
  | illness
  /-- porodiljski dopust (čl. 35 st. 3) -/
  | maternity
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- razlog obustave (čl. 35 st. 1: "Obrtnik može privremeno obustaviti obavljanje obrta") -/
  reason : Reason
  deriving DecidableEq, Repr

/-- reason = other -/
def a0 : Features := ⟨.other⟩
/-- reason = illness -/
def a1 : Features := ⟨.illness⟩
/-- reason = maternity -/
def a2 : Features := ⟨.maternity⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what the act attaches to the suspension. -/
inductive Outcome where
  /-- može privremeno obustaviti obavljanje obrta -/
  | allowed
  /-- prestanak obavljanja obrta po sili zakona -/
  | ended
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje privremene obustave", unit := "godina" }]

/-- čl. 35 st. 1, its own conditions: "Obrtnik može privremeno obustaviti obavljanje obrta u trajanju do jedne godine" -/
def c35_1 : FRule Features Outcome :=
  ⟨"čl. 35 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "godina"))⟩], Outcome.allowed⟩
def g35_1 : FRule Features Outcome := c35_1
/-- čl. 35 st. 2, its own conditions: "Izuzetno, obrtnik može privremeno obustaviti obavljanje obrta u trajanju dužem od jedne godine, a najduže do tri godine u slučaju bolesti ili nastupa više sile." -/
def c35_2 : FRule Features Outcome :=
  ⟨"čl. 35 st. 2", [⟨fun f => decide (f.reason = .illness), (.and (.atom (.cmp 0 .gt 1 "godina")) (.atom (.cmp 0 .le 3 "godina")))⟩], Outcome.allowed⟩
def g35_2 : FRule Features Outcome := c35_2
/-- čl. 35 st. 3, its own conditions: "Izuzetno, obrtnik može privremeno obustaviti obavljanje obrta u trajanju do tri godine kada koristi porodiljski dopust do navršene treće godine života djeteta." -/
def c35_3 : FRule Features Outcome :=
  ⟨"čl. 35 st. 3", [⟨fun f => decide (f.reason = .maternity), (.atom (.cmp 0 .le 3 "godina"))⟩], Outcome.allowed⟩
def g35_3 : FRule Features Outcome := c35_3
/-- čl. 37 tač. g, its own conditions: "ako obrtnik suprotno odredbi člana 35. stav (1) ovog zakona obustavi obavljanje obrta u trajanju dužem od jedne godine" | "suprotno odredbama člana 35. stavovi (2) i (3), obustavi obavljanje obrta u trajanju dužem od tri godine" | "suprotno odredbama člana 35. stavovi (2) i (3), obustavi obavljanje obrta u trajanju dužem od tri godine" -/
def c37_g : FRule Features Outcome :=
  ⟨"čl. 37 tač. g", [⟨fun f => decide (f.reason = .other), (.atom (.cmp 0 .gt 1 "godina"))⟩, ⟨fun f => decide (f.reason = .illness), (.atom (.cmp 0 .gt 3 "godina"))⟩, ⟨fun f => decide (f.reason = .maternity), (.atom (.cmp 0 .gt 3 "godina"))⟩], Outcome.ended⟩
def g37_g : FRule Features Outcome := c37_g

def rules : List (FRule Features Outcome) :=
  [g35_1, g35_2, g35_3, g37_g]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every temporary suspension, of any length and reason. -/
def domain : Condition := .always

end Text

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

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c35_1 : Text.g35_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c35_2 : Text.g35_2.Holds a1 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_2.cond a1) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c35_3 : Text.g35_3.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_3.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c37_g : Text.g37_g.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g37_g.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihZo35
