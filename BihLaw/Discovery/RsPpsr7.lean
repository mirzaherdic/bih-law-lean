import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPpsr7

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-ppsr-7.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Pravilnik o postupku utvrđivanja privremene spriječenosti za rad čl. 7 st. 1 tač. 1–2: the longest leave to nurse a sick child, by the child's age.

* act: Правилник о поступку утврђивања привремене спријечености за рад, Službeni glasnik Republike Srpske 82/26; jurisdiction `rs`, rank `bylaw`;
  version: 82/26 as published (no amendment in the corpus).
* situation: A sick child of an insured person whose need of nursing is established, by age in years; the children of tač. 3 are left out of every rule alike.
* measures: узраст дјетета (godina; čl. 7 st. 1 tač. 1: "за свако дијете млађе од 15 година").
* gap domain: every child whose need of nursing is established: st. 1 allows the leave only in the prescribed duration, by the child's age (čl. 7 st. 1: "У случају утврђене потребе његе обољелог члана уже породице одсуство са рада се осигуранику може одобрити у прописаном трајању у току једне календарске године").
* reading: The rulebook repeats Zakon o obaveznom zdravstvenom osiguranju čl. 73 st. 1 tač. 1–2 word for word; the readings of rs-zozo-73 apply: 'млађе од' is below 15, 'старије од' above 15.
* not modelled (unsupported): čl. 7 st. 1 tač. 3, "за свако дијете до навршених 18 година код којег је здравствена установа терцијарног нивоа здравствене заштите у Републици утврдила потребу његе": another category of child (a severe condition established by a tertiary institution), left out of the situation.
* not modelled (not a case): čl. 7 st. 1 tač. 4, "за брачног или ванбрачног супружника или родитеља": another person nursed.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPpsr7

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Правилник о поступку утврђивања привремене спријечености за рад (Službeni glasnik Republike Srpske 82/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Правилник о поступку утврђивања привремене спријечености за рад",
    gazette := "Službeni glasnik Republike Srpske 82/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the longest leave in a calendar year. -/
inductive Outcome where
  /-- најдуже до 30 дана -/
  | d30
  /-- најдуже до 14 дана -/
  | d14
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "узраст дјетета", unit := "godina" }]

/-- čl. 7 st. 1 tač. 1, its own conditions: "за свако дијете млађе од 15 година – најдуже до 30 дана" -/
def c7_1_1 : FRule Features Outcome :=
  ⟨"čl. 7 st. 1 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .lt 15 "godina"))⟩], Outcome.d30⟩
def g7_1_1 : FRule Features Outcome := c7_1_1
/-- čl. 7 st. 1 tač. 2, its own conditions: "за свако дијете старије од 15 година – најдуже до 14 дана" -/
def c7_1_2 : FRule Features Outcome :=
  ⟨"čl. 7 st. 1 tač. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.d14⟩
def g7_1_2 : FRule Features Outcome := c7_1_2

def rules : List (FRule Features Outcome) :=
  [g7_1_1, g7_1_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every child whose need of nursing is established: st. 1 allows the leave only in the prescribed duration, by the child's age. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[15]] := by decide

theorem text_reach_c7_1_1 : Text.g7_1_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7_1_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c7_1_2 : Text.g7_1_2.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g7_1_2.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsPpsr7
