import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsImovina14V2019

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-imovina-14-18-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS law on officials' property čl. 14: what an official does with a gift, by its value (wording of 18/19).

* act: Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo (18/19), Službene novine Kantona Sarajevo 18/19; jurisdiction `canton-sarajevo`, rank `law`;
  version: 18/19, before 12/22 (corpus/, MH-2921).
* situation: One gift an official received, other than money, a cheque or a security (čl. 14 st. 6) and other than a protocol gift (čl. 15), by its market value (čl. 14 st. 8); gifts of one giver within a year count as one (st. 4).
* measures: vrijednost poklona (KM; čl. 14 st. 3: "Poklon u vrijednosti do 200,00 KM nosioci javne funkcije mogu zadržati i ne trebaju ga prijaviti.").
* gap domain: every gift the official received that čl. 14 st. 3 and 5 sort by value (čl. 14 st. 3: "Poklon u vrijednosti do 200,00 KM nosioci javne funkcije mogu zadržati i ne trebaju ga prijaviti.").
* reading: 'do 200,00 KM' is at most 200 KM (le), as čl. 4 tač. i ('ne prelazi 200,00 KM') says for the same gifts; 'iznad vrijednosti iz stava (3)' is above 200 KM (gt).
* reading: Money, cheques and securities are left out of the situation: čl. 14 st. 6 forbids them 'bez obzira na iznos' and so prevails over st. 3 by its own words.
* reading: Which benefits are gifts at all (čl. 4 tač. i and čl. 14 st. 2 differ) is not a question of value; it is a separate candidate.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsImovina14V2019

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo (18/19) (Službene novine Kantona Sarajevo 18/19). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Kantonu Sarajevo (18/19)",
    gazette := "Službene novine Kantona Sarajevo 18/19", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what čl. 14 lets or makes the official do with the gift. -/
inductive Outcome where
  /-- mogu zadržati -/
  | keep
  /-- ne smiju zadržati -/
  | handOver
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijednost poklona", unit := "KM" }]

/-- čl. 14 st. 3, its own conditions: "Poklon u vrijednosti do 200,00 KM nosioci javne funkcije mogu zadržati i ne trebaju ga prijaviti." -/
def c14_3 : FRule Features Outcome :=
  ⟨"čl. 14 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .le 200 "KM"))⟩], Outcome.keep⟩
def g14_3 : FRule Features Outcome := c14_3
/-- čl. 14 st. 5, its own conditions: "Poklone iznad vrijednosti iz stava (3) ovog člana nosioci javne funkcije ne smiju zadržati, već su ih obavezni prijaviti i predati organu vlasti u čije ime vrše povjerenu javnu dužnost." -/
def c14_5 : FRule Features Outcome :=
  ⟨"čl. 14 st. 5", [⟨fun _ => true, (.atom (.cmp 0 .gt 200 "KM"))⟩], Outcome.handOver⟩
def g14_5 : FRule Features Outcome := c14_5

def rules : List (FRule Features Outcome) :=
  [g14_3, g14_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every gift the official received that čl. 14 st. 3 and 5 sort by value. -/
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

theorem text_reach_c14_3 : Text.g14_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c14_5 : Text.g14_5.Holds a0 (Logic.vecFun [201]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g14_5.cond a0) = .found [[201]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsImovina14V2019
