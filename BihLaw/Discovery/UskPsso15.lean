import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskPsso15

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-psso-15.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Pedagoški standardi i normativi za srednje obrazovanje čl. 15 st. 7: the pedagogue and psychologist posts recognised to a secondary school, by the number of pupils.

* act: Pedagoški standardi i normativi za srednje obrazovanje, Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24; jurisdiction `canton-unsko-sanski`, rank `bylaw`;
  version: 2/23 with 23/23 and 28/24 applied.
* situation: A secondary school, by its number of pupils.
* measures: broj učenika (učenik; čl. 15 st. 7 sentence 2: "školi koja ima manje od 150 učenika").
* gap domain: every secondary school: st. 7 sorts schools 'ovisno o broju učenika' from 'manje od 150' to 'preko 300' (čl. 15 st. 7 sentence 1: "Ovisno o veličini škole, odnosno ovisno o broju učenika").
* reading: Measure: the school's number of pupils. 'manje od 150' is below 150, 'od 150 do 300' inclusive at both ends, 'preko 300' above 300 (MH-3020).
* reading: The outcome is what the paragraph recognises to the school (one pedagogue; with one pedagogue, half or one psychologist), as in usk-pson-11.
* not modelled (unsupported): čl. 15 st. 7, "Direktor ustanove je dužan blagovremeno i adekvatno planirati sredstva u budžetu ustanove": the director's budgeting duty: no count.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskPsso15

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pedagoški standardi i normativi za srednje obrazovanje (Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za srednje obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 2/23, 23/23, 28/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the posts of the pedagogical-psychological service the paragraph recognises to the school. -/
inductive Outcome where
  /-- priznaje se 1 izvršilac, pedagog ili pedagog-psiholog ili ekvivalent -/
  | ped1
  /-- priznaje se 0,5 izvršioca psihologa ili ekvivalent -/
  | psi05
  /-- priznaje se 1 izvršioc psiholog ili ekvivalent -/
  | psi1
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj učenika", unit := "učenik" }]

/-- čl. 15 st. 7 sentence 2, its own conditions: "školi koja ima manje od 150 učenika, priznaje se 1 izvršilac, pedagog ili pedagog-psiholog ili ekvivalent" -/
def c15_7_s2 : FRule Features Outcome :=
  ⟨"čl. 15 st. 7 sentence 2", [⟨fun _ => true, (.atom (.cmp 0 .lt 150 "učenik"))⟩], Outcome.ped1⟩
def g15_7_s2 : FRule Features Outcome := c15_7_s2
/-- čl. 15 st. 7 sentence 3, its own conditions: "Školi koja ima od 150 do 300 učenika, uz 1 izvršioca pedagoga, priznaje se 0,5 izvršioca psihologa ili ekvivalent" -/
def c15_7_s3 : FRule Features Outcome :=
  ⟨"čl. 15 st. 7 sentence 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 150 "učenik")) (.atom (.cmp 0 .le 300 "učenik")))⟩], Outcome.psi05⟩
def g15_7_s3 : FRule Features Outcome := c15_7_s3
/-- čl. 15 st. 7 sentence 4, its own conditions: "Školi koja ima preko 300 učenika, uz 1 izvršioca pedagoga, priznaje se 1 izvršioc psiholog ili ekvivalent" -/
def c15_7_s4 : FRule Features Outcome :=
  ⟨"čl. 15 st. 7 sentence 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 300 "učenik"))⟩], Outcome.psi1⟩
def g15_7_s4 : FRule Features Outcome := c15_7_s4

def rules : List (FRule Features Outcome) :=
  [g15_7_s2, g15_7_s3, g15_7_s4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every secondary school: st. 7 sorts schools 'ovisno o broju učenika' from 'manje od 150' to 'preko 300'. -/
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

theorem text_reach_c15_7_s2 : Text.g15_7_s2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_7_s2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c15_7_s3 : Text.g15_7_s3.Holds a0 (Logic.vecFun [150]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_7_s3.cond a0) = .found [[150]] by decide)
    (List.Mem.head _)

theorem text_reach_c15_7_s4 : Text.g15_7_s4.Holds a0 (Logic.vecFun [301]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_7_s4.cond a0) = .found [[301]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskPsso15
