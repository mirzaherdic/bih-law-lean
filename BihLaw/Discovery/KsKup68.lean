import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsKup68

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-kup-68.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS collective agreement for the police čl. 68 st. 2 tač. c–d: monthly hours a union representative is released from work, by the size of the union organisation.

* act: Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo, Službene novine Kantona Sarajevo 13/26; jurisdiction `canton-sarajevo`, rank `bylaw`;
  version: 13/26 as published.
* situation: One union representative (sindikalni povjerenik, čl. 68 st. 1 tač. g) of the police union of Kanton Sarajevo whose release from work is asked for, by the number of members of his union organisation.
* measures: broj članova sindikalne organizacije (član; čl. 68 st. 2 tač. c: "do 30 radnih sati tokom jednog mjeseca - sindikalnog povjerenika u sindikalnoj organizaciji koja broji preko 100 članova").
* gap domain: every union representative: čl. 68 st. 1 tač. g names them, st. 2 tač. c and d divide them by the size of the organisation (čl. 68 st. 1 tač. g: "sindikalni povjerenici").
* reading: 'preko 100' is above 100 (gt), 'do 100' at most 100 (le): an organisation of exactly 100 members falls under tač. d.
* reading: The outcomes are the two ceilings of the hours as printed; they are compared as different values, although a release of 20 hours or fewer keeps both.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsKup68

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo (Službene novine Kantona Sarajevo 13/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw, act := "Kolektivni ugovor između Vlade Kantona Sarajevo i Sindikata policije Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 13/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the ceiling of the monthly release from work. -/
inductive Outcome where
  /-- do 30 radnih sati -/
  | h30
  /-- do 20 radnih sati -/
  | h20
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj članova sindikalne organizacije", unit := "član" }]

/-- čl. 68 st. 2 tač. c, its own conditions: "do 30 radnih sati tokom jednog mjeseca - sindikalnog povjerenika u sindikalnoj organizaciji koja broji preko 100 članova" -/
def c68_2_c : FRule Features Outcome :=
  ⟨"čl. 68 st. 2 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 100 "član"))⟩], Outcome.h30⟩
def g68_2_c : FRule Features Outcome := c68_2_c
/-- čl. 68 st. 2 tač. d, its own conditions: "do 20 radnih sati tokom jednog mjeseca - sindikalnog povjerenika u sindikalnoj organizaciji koja broji do 100 članova" -/
def c68_2_d : FRule Features Outcome :=
  ⟨"čl. 68 st. 2 tač. d", [⟨fun _ => true, (.atom (.cmp 0 .le 100 "član"))⟩], Outcome.h20⟩
def g68_2_d : FRule Features Outcome := c68_2_d

def rules : List (FRule Features Outcome) :=
  [g68_2_c, g68_2_d]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every union representative: čl. 68 st. 1 tač. g names them, st. 2 tač. c and d divide them by the size of the organisation. -/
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

theorem text_reach_c68_2_c : Text.g68_2_c.Holds a0 (Logic.vecFun [101]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g68_2_c.cond a0) = .found [[101]] by decide)
    (List.Mem.head _)

theorem text_reach_c68_2_d : Text.g68_2_d.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g68_2_d.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsKup68
