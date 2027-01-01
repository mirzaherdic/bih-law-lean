import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskImov13

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-imov-13.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Una-Sana law on declaring officials' property čl. 13 st. 2, 4: keeping a gift, by its value.

* act: Zakon o prijavljivanju i postupku provjere podataka o imovini nosioca javnih funkcija u Unsko-sanskom kantonu, Službeni glasnik Unsko-sanskog kantona 17/22 – prečišćeni tekst, 10/23, 20/24; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: the corpus text of 17/22 with 10/23 and 20/24 applied.
* situation: A gift, other than money or a security, received in connection with public office, by its market value in KM.
* measures: vrijednost poklona (KM; čl. 13 st. 7: "Vrijednost poklona je njegova tržišna vrijednost.").
* gap domain: every gift: čl. 13 st. 2 and 4 divide them by value (čl. 13 st. 4: "Poklone iznad vrijednosti iz stava (2) ovog člana").
* reading: 'do 200,00 KM' includes 200 (le), as čl. 4 tač. k says 'ne prelazi 200,00 KM'; 'iznad' is above (gt). 'Mogu zadržati' and 'ne smiju zadržati' are taken as the two outcomes of one question.
* not modelled (unsupported): čl. 13 st. 5, "ne smije primiti novac, ček ili drugi vrijednosni papir bez obzira na iznos": another act (receiving) and no threshold; read by hand: for money the special rule with 'bez obzira na iznos' prevails over st. 2.
* not modelled (unsupported): čl. 4 tač. k, "pokloni čija vrijednost ne prelazi 200,00 KM nisu obuhvaćeni ovim Zakonom": scope, not an outcome; the same limit as st. 2.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskImov13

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

/-- whether the gift may be kept. -/
inductive Outcome where
  /-- mogu zadržati -/
  | zadrzati
  /-- ne smiju zadržati -/
  | predati
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijednost poklona", unit := "KM" }]

/-- čl. 13 st. 2, its own conditions: "Poklon u vrijednosti do 200,00 KM nosioci javne funkcije, odnosno rukovodeći državni službenik mogu zadržati i ne trebaju ga prijaviti." -/
def c13_2 : FRule Features Outcome :=
  ⟨"čl. 13 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .le 200 "KM"))⟩], Outcome.zadrzati⟩
def g13_2 : FRule Features Outcome := c13_2
/-- čl. 13 st. 4, its own conditions: "Poklone iznad vrijednosti iz stava (2) ovog člana nosioci javne funkcije i rukovodeći državni službenik ne smiju zadržati, već su ih obavezni prijaviti i predati organu vlasti" -/
def c13_4 : FRule Features Outcome :=
  ⟨"čl. 13 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 200 "KM"))⟩], Outcome.predati⟩
def g13_4 : FRule Features Outcome := c13_4

def rules : List (FRule Features Outcome) :=
  [g13_2, g13_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every gift: čl. 13 st. 2 and 4 divide them by value. -/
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

theorem text_reach_c13_2 : Text.g13_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c13_4 : Text.g13_4.Holds a0 (Logic.vecFun [201]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g13_4.cond a0) = .found [[201]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.UskImov13
