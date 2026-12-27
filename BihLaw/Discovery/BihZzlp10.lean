import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZzlp10

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zzlp-10.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State data protection law čl. 10 st. 1: whose consent makes the processing of a child's data by an online service lawful, by age.

* act: Zakon o zaštiti ličnih podataka, Službeni glasnik BiH 12/25; jurisdiction `state`, rank `law`;
  version: 12/25.
* situation: A child to whom an information society service is offered directly, by age in completed years.
* measures: godine života djeteta (godina; čl. 10 st. 1: "obrada ličnog podatka djeteta zakonita je ako dijete ima najmanje 16 godina").
* gap domain: every child offered an information society service directly, where consent is the basis (čl. 10 st. 1: "u vezi s neposrednim nuđenjem usluge informacionog društva djetetu").
* reading: Age in completed years: 'najmanje 16' includes 16, 'mlađe od 16' is strict, one threshold.
* reading: Lawful from 16 on the child's own consent (čl. 8 st. 1 tač. a, to which the sentence refers).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZzlp10

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zaštiti ličnih podataka (Službeni glasnik BiH 12/25). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti ličnih podataka",
    gazette := "Službeni glasnik BiH 12/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- whose consent the processing needs. -/
inductive Outcome where
  /-- zakonita je ako dijete -/
  | child
  /-- zakonita samo ako i u mjeri u kojoj je saglasnost dao ili odobrio roditelj -/
  | parent
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "godine života djeteta", unit := "godina" }]

/-- čl. 10 st. 1 sentence 1, its own conditions: "obrada ličnog podatka djeteta zakonita je ako dijete ima najmanje 16 godina" -/
def c10_1_s1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1 sentence 1", [⟨fun _ => true, (.atom (.cmp 0 .ge 16 "godina"))⟩], Outcome.child⟩
def g10_1_s1 : FRule Features Outcome := c10_1_s1
/-- čl. 10 st. 1 sentence 2, its own conditions: "Ako je dijete mlađe od 16 godina, takva obrada je zakonita samo ako i u mjeri u kojoj je saglasnost dao ili odobrio roditelj, usvojilac, staratelj djeteta ili drugi zastupnik djeteta." -/
def c10_1_s2 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1 sentence 2", [⟨fun _ => true, (.atom (.cmp 0 .lt 16 "godina"))⟩], Outcome.parent⟩
def g10_1_s2 : FRule Features Outcome := c10_1_s2

def rules : List (FRule Features Outcome) :=
  [g10_1_s1, g10_1_s2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every child offered an information society service directly, where consent is the basis. -/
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

theorem text_reach_c10_1_s1 : Text.g10_1_s1.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1_s1.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c10_1_s2 : Text.g10_1_s2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1_s2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihZzlp10
