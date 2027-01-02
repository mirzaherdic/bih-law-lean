import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsJrm8Nadzor

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-jrm-8-nadzor.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS public order law čl. 8 st. 2 tač. f and st. 3 tač. l: the fine of a parent whose child is found outside at night, by the age of the child.

* act: Zakon o prekršajima protiv javnog reda i mira, Službene novine Kantona Sarajevo 18/07, 7/08, 34/20; jurisdiction `canton-sarajevo`, rank `law`;
  version: Službene novine Kantona Sarajevo 18/07, 7/08, 34/20, as read in corpus/.
* situation: A minor found by the police in a public place between 23.00 and 05.00 without a parent, by age in completed years.
* measures: dob maloljetnika (navršene godine života) (godina; čl. 8 st. 3 tač. l: "maloljetnika mlađeg od 16 godina starosti").
* gap domain: every minor found outside at night without a parent (čl. 8 st. 2 tač. f: "starijeg maloljetnika (od 16 do 18 godina starosti)").
* reading: The outcome is the fine range as printed. Two different ranges may overlap: a raw collision means that some fine is allowed by one and forbidden by the other, not that no fine meets both.
* reading: 'Od 16 do 18 godina' is taken inclusively as printed; whoever is 18 is no minor, so the upper end reaches nobody else.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsJrm8Nadzor

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima protiv javnog reda i mira (Službene novine Kantona Sarajevo 18/07, 7/08, 34/20). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira",
    gazette := "Službene novine Kantona Sarajevo 18/07, 7/08, 34/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the fine range. -/
inductive Outcome where
  /-- od 200,00 do 600,00 KM -/
  | f200
  /-- od 300,00 do 900,00 KM -/
  | f300
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "dob maloljetnika (navršene godine života)", unit := "godina" }]

/-- čl. 8 st. 2 tač. f, its own conditions: "roditelj, usvojilac, odnosno staralac starijeg maloljetnika (od 16 do 18 godina starosti) koji je od strane policijskog službenika zatečen na javnom mjestu u periodu od 23,00 do 05,00 sati bez nadzora roditelja" -/
def c8_2_f : FRule Features Outcome :=
  ⟨"čl. 8 st. 2 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 16 "godina")) (.atom (.cmp 0 .le 18 "godina")))⟩], Outcome.f200⟩
def g8_2_f : FRule Features Outcome := c8_2_f
/-- čl. 8 st. 3 tač. l, its own conditions: "roditelj, usvojilac, odnosno staralac maloljetnika mlađeg od 16 godina starosti koji je od strane policijskog službenika zatečen na javnom mjestu u periodu od 23,00 do 05,00 sati bez nadzora roditelja" -/
def c8_3_l : FRule Features Outcome :=
  ⟨"čl. 8 st. 3 tač. l", [⟨fun _ => true, (.atom (.cmp 0 .lt 16 "godina"))⟩], Outcome.f300⟩
def g8_3_l : FRule Features Outcome := c8_3_l

def rules : List (FRule Features Outcome) :=
  [g8_2_f, g8_3_l]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every minor found outside at night without a parent. -/
def domain : Condition := (.atom (.cmp 0 .le 18 "godina"))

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

theorem text_reach_c8_2_f : Text.g8_2_f.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2_f.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_3_l : Text.g8_3_l.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_3_l.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsJrm8Nadzor
