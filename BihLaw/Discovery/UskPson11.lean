import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskPson11

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-pson-11.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Pedagoški standardi i normativi za osnovno obrazovanje čl. 11 st. 5: the pedagogue and psychologist posts recognised to a primary school, by the number of pupils.

* act: Pedagoški standardi i normativi za osnovno obrazovanje, Službeni glasnik Unsko-sanskog kantona 20/24; jurisdiction `canton-unsko-sanski`, rank `bylaw`;
  version: 20/24 as published (no amending act found, BIH-0270).
* situation: A primary school, by its number of pupils.
* measures: broj učenika (učenik; čl. 11 st. 5 sentence 3: "Školi koja ima od 250 do 400 učenika").
* gap domain: every primary school: st. 5 sorts schools 'ovisno o broju učenika' from 'manje od 250' to 'preko 400', so each school gets one recognition (čl. 11 st. 5 sentence 1: "Ovisno o veličini škole, odnosno ovisno o broju učenika").
* reading: Measure: the school's number of pupils. 'manje od 250' is below 250, 'od 250 do 400' inclusive at both ends, 'preko 400' above 400 (MH-508).
* reading: The outcome is what the paragraph recognises to the school (one pedagogue or pedagogue-psychologist; with one pedagogue, half or one psychologist): one question for one school.
* not modelled (unsupported): čl. 11 st. 9, "škola koja ima više od 450 učenika škola može angažirati socijalnog radnika": the social worker: another post and another question, a single rule.
* not modelled (unsupported): čl. 11 st. 5, "Direktor ustanove je dužan blagovremeno i adekvatno planirati sredstva u budžetu ustanove": the director's budgeting duty: no count.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskPson11

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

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
  /-- priznaje se 1 izvršioc, pedagog ili pedagog-psiholog -/
  | ped1
  /-- priznaje se 0,5 izvršioca psihologa -/
  | psi05
  /-- priznaje se 1 izvršioc psihologa -/
  | psi1
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj učenika", unit := "učenik" }]

/-- čl. 11 st. 5 sentence 2, its own conditions: "školi koja ima manje od 250 učenika, priznaje se 1 izvršioc, pedagog ili pedagog-psiholog" -/
def c11_5_s2 : FRule Features Outcome :=
  ⟨"čl. 11 st. 5 sentence 2", [⟨fun _ => true, (.atom (.cmp 0 .lt 250 "učenik"))⟩], Outcome.ped1⟩
def g11_5_s2 : FRule Features Outcome := c11_5_s2
/-- čl. 11 st. 5 sentence 3, its own conditions: "Školi koja ima od 250 do 400 učenika, uz 1 izvršioca pedagoga, priznaje se 0,5 izvršioca psihologa" -/
def c11_5_s3 : FRule Features Outcome :=
  ⟨"čl. 11 st. 5 sentence 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 250 "učenik")) (.atom (.cmp 0 .le 400 "učenik")))⟩], Outcome.psi05⟩
def g11_5_s3 : FRule Features Outcome := c11_5_s3
/-- čl. 11 st. 5 sentence 4, its own conditions: "Školi koja ima preko 400 učenika, uz 1 izvršioca pedagoga, priznaje se 1 izvršioc psihologa" -/
def c11_5_s4 : FRule Features Outcome :=
  ⟨"čl. 11 st. 5 sentence 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 400 "učenik"))⟩], Outcome.psi1⟩
def g11_5_s4 : FRule Features Outcome := c11_5_s4

def rules : List (FRule Features Outcome) :=
  [g11_5_s2, g11_5_s3, g11_5_s4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every primary school: st. 5 sorts schools 'ovisno o broju učenika' from 'manje od 250' to 'preko 400', so each school gets one recognition. -/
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

theorem text_reach_c11_5_s2 : Text.g11_5_s2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_5_s2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_5_s3 : Text.g11_5_s3.Holds a0 (Logic.vecFun [250]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_5_s3.cond a0) = .found [[250]] by decide)
    (List.Mem.head _)

theorem text_reach_c11_5_s4 : Text.g11_5_s4.Holds a0 (Logic.vecFun [401]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g11_5_s4.cond a0) = .found [[401]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskPson11
