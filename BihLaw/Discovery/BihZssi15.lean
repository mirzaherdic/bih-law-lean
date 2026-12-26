import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZssi15

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zssi-15.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State law on conflict of interest čl. 15 st. 2 and 4: what a public office-holder may do with a gift, by its value.

* act: Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine, Službeni glasnik BiH 18/24; jurisdiction `state`, rank `law`;
  version: 18/24 as published (no amending act found, MH-1779).
* situation: A gift, other than money, a cheque or a security, that a public office-holder receives in connection with the office, by its market value in KM; several gifts of one giver in a year count as one (čl. 15 st. 3).
* measures: tržišna vrijednost poklona (KM; čl. 15 st. 2: "Poklon u vrijednosti do 300 KM").
* gap domain: every gift other than money or securities, whatever its value (čl. 15 st. 1: "vrijednost poklona predstavlja njegovu tržišnu vrijednost").
* reading: 'do 300 KM' includes 300 KM: st. 4 begins 'iznad 300 KM'.
* reading: Gifts of money are left out of the situation: čl. 15 st. 6 bans them in any amount.
* not modelled (unsupported): čl. 14 tač. a, "primiti ili zahtijevati poklon ili drugu korist": a ban by the purpose of the gift ('radi obavljanja javne funkcije'), an open term; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZssi15

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine (Službeni glasnik BiH 18/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o sprečavanju sukoba interesa u institucijama na nivou Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 18/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- whether the gift may be kept. -/
inductive Outcome where
  /-- može zadržati -/
  | keep
  /-- ne može zadržati -/
  | handOver
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "tržišna vrijednost poklona", unit := "KM" }]

/-- čl. 15 st. 2, its own conditions: "Poklon u vrijednosti do 300 KM nosilac javne funkcije može zadržati i ne treba ga prijaviti." -/
def c15_2 : FRule Features Outcome :=
  ⟨"čl. 15 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 300 "KM"))⟩], Outcome.keep⟩
def g15_2 : FRule Features Outcome := c15_2
/-- čl. 15 st. 4, its own conditions: "Poklon vrijednosti iznad 300 KM nosilac javne funkcije ne može zadržati" -/
def c15_4 : FRule Features Outcome :=
  ⟨"čl. 15 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 300 "KM"))⟩], Outcome.handOver⟩
def g15_4 : FRule Features Outcome := c15_4

def rules : List (FRule Features Outcome) :=
  [g15_2, g15_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every gift other than money or securities, whatever its value. -/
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

theorem text_reach_c15_2 : Text.g15_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c15_4 : Text.g15_4.Holds a0 (Logic.vecFun [301]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g15_4.cond a0) = .found [[301]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihZssi15
