import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskImov4

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-imov-4.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Una-Sana law on declaring officials' property čl. 4 tač. o, p: delay or failure to declare, by the months after the time limit.

* act: Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu, Službeni glasnik Unsko-sanskog kantona 17/22 – prečišćeni tekst, 10/23, 20/24; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: the corpus text of 17/22 with 10/23 and 20/24 applied.
* situation: A declaration of property that reached the Office after the time limit of čl. 9, 10, 11 or 11a, by the months since that limit ended.
* measures: vrijeme od isteka roka (mjeseci) (mjesec; čl. 4 tač. o: "u periodu do tri mjeseca od isteka roka").
* gap domain: every declaration delivered after the time limit: tač. o and p sort them by the time since it ended (čl. 4 tač. p: "u slučaju da je dostavljena Uredu u periodu dužem od tri mjeseca od isteka roka iz člana 9., 10., 11. i 11a. ovog Zakona").
* reading: Months since the time limit ended. 'do tri mjeseca' is up to and including three (le), 'dužem od tri mjeseca' above three (gt); three months and some days is above three, and the two endpoints meet at three.
* reading: A declaration delivered in time is outside the situation.
* not modelled (unsupported): čl. 22a st. 1, "novčanom kaznom od 500 do 1.000 KM za neopravdano kašnjenje": a range left to whoever fines, not one outcome; the ranges of the items were compared by reading.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskImov4

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu (Službeni glasnik Unsko-sanskog kantona 17/22 – prečišćeni tekst, 10/23, 20/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 17/22 – prečišćeni tekst, 10/23, 20/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what the late declaration counts as. -/
inductive Outcome where
  /-- kašnjenje u prijavljivanju imovine -/
  | kasnjenje
  /-- neprijavljivanje -/
  | neprijavljivanje
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijeme od isteka roka (mjeseci)", unit := "mjesec" }]

/-- čl. 4 tač. o, its own conditions: "„kašnjenje u prijavljivanju imovine“ postoji u slučaju da je prijava imovine dostavljena Uredu u periodu do tri mjeseca od isteka roka" -/
def c4_o : FRule Features Outcome :=
  ⟨"čl. 4 tač. o", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "mjesec"))⟩], Outcome.kasnjenje⟩
def g4_o : FRule Features Outcome := c4_o
/-- čl. 4 tač. p, its own conditions: "„neprijavljivanje“ postoji u slučaju da prijava imovine nije uopće dostavljena Uredu ili u slučaju da je dostavljena Uredu u periodu dužem od tri mjeseca od isteka roka" -/
def c4_p : FRule Features Outcome :=
  ⟨"čl. 4 tač. p", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "mjesec"))⟩], Outcome.neprijavljivanje⟩
def g4_p : FRule Features Outcome := c4_p

def rules : List (FRule Features Outcome) :=
  [g4_o, g4_p]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every declaration delivered after the time limit: tač. o and p sort them by the time since it ended. -/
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

theorem text_reach_c4_o : Text.g4_o.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_o.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c4_p : Text.g4_p.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_p.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskImov4
