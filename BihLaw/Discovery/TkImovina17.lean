import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkImovina17

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-imovina-17.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK law on officials' property čl. 17: what an official does with a gift, by its value.

* act: Zakon o prijavljivanju, porijeklu i kontroli imovine izabranih dužnosnika, nosilaca izvršnih funkcija i savjetnika u Tuzlanskom kantonu, Službene novine Tuzlanskog kantona 22/21; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 22/21 (corpus/, MH-2923).
* situation: One gift an official received, other than money, a cheque or a security (čl. 17 st. 6) and other than a protocol gift (čl. 18), by its market value (čl. 17 st. 8); gifts of one giver within a year count as one (st. 4).
* measures: vrijednost poklona (KM; čl. 17 st. 3: "Poklon u vrijednosti do 200 KM nosioci javne funkcije mogu zadržati i ne trebaju ga prijaviti.").
* gap domain: every gift the official received that čl. 17 st. 3 and 5 sort by value (čl. 17 st. 3: "Poklon u vrijednosti do 200 KM nosioci javne funkcije mogu zadržati i ne trebaju ga prijaviti.").
* reading: 'do 200 KM' is at most 200 KM (le), as čl. 4 tač. h ('ne prelazi 200 KM') says for the same gifts; 'iznad vrijednosti iz stava (3)' is above 200 KM (gt), as čl. 10 st. 1 tač. i ('iznad 200 KM').
* reading: Money, cheques and securities are left out of the situation: čl. 17 st. 6 forbids them 'bez obzira na iznos' and so prevails over st. 3 by its own words.
* reading: Which benefits are gifts at all (čl. 4 tač. h and čl. 17 st. 2 differ) is not a question of value; it is a separate candidate.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkImovina17

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prijavljivanju, porijeklu i kontroli imovine izabranih dužnosnika, nosilaca izvršnih funkcija i savjetnika u Tuzlanskom kantonu (Službene novine Tuzlanskog kantona 22/21). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o prijavljivanju, porijeklu i kontroli imovine izabranih dužnosnika, nosilaca izvršnih funkcija i savjetnika u Tuzlanskom kantonu",
    gazette := "Službene novine Tuzlanskog kantona 22/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what čl. 17 lets or makes the official do with the gift. -/
inductive Outcome where
  /-- mogu zadržati -/
  | keep
  /-- ne smiju zadržati -/
  | handOver
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijednost poklona", unit := "KM" }]

/-- čl. 17 st. 3, its own conditions: "Poklon u vrijednosti do 200 KM nosioci javne funkcije mogu zadržati i ne trebaju ga prijaviti." -/
def c17_3 : FRule Features Outcome :=
  ⟨"čl. 17 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .le 200 "KM"))⟩], Outcome.keep⟩
def g17_3 : FRule Features Outcome := c17_3
/-- čl. 17 st. 5, its own conditions: "Poklone iznad vrijednosti iz stava (3) ovog člana nosioci javne funkcije ne smiju zadržati, već su ih obavezni prijaviti i predati organu vlasti u čije ime vrše povjerenu javnu dužnost." -/
def c17_5 : FRule Features Outcome :=
  ⟨"čl. 17 st. 5", [⟨fun _ => true, (.atom (.cmp 0 .gt 200 "KM"))⟩], Outcome.handOver⟩
def g17_5 : FRule Features Outcome := c17_5

def rules : List (FRule Features Outcome) :=
  [g17_3, g17_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every gift the official received that čl. 17 st. 3 and 5 sort by value. -/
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

theorem text_reach_c17_3 : Text.g17_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_5 : Text.g17_5.Holds a0 (Logic.vecFun [201]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_5.cond a0) = .found [[201]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.TkImovina17
