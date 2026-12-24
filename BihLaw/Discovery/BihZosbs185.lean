import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZosbs185

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zosbs-185.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o osnovama sigurnosti saobraćaja na putevima čl. 185 st. 4, 6, 13: the driving licence category of a goods vehicle by its highest permitted mass.

* act: Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini, Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26; jurisdiction `state`, rank `law`;
  version: the Parliamentary Assembly's unofficial consolidation of July 2026 (corpus text).
* situation: A motor vehicle for the carriage of goods with at most eight passenger seats, by its highest permitted mass in whole kilograms.
* measures: najveća dozvoljena masa (kg) (kg; čl. 185 st. 13: "U potkategoriju C1 ubrajaju se motorna vozila za prijevoz tereta čija je najveća dozvoljena masa veća od 3.500 kg, a manja od 7.500 kg.").
* gap domain: every goods vehicle: st. 1 issues the licence for motor vehicles that are sorted into the listed categories and subcategories (čl. 185 st. 1: "Vozačka dozvola izdaje se za upravljanje motornim i priključnim vozilima koja se razvrstavaju u kategorije").
* reading: The mass in whole kilograms. 'nije veća od 3.500 kg' takes the end in (le); 'veća od' and 'manja od' leave it out (gt, lt).
* reading: St. 4 also needs at most eight passenger seats; the situation is limited to vehicles that meet it. 'motorna vozila' of st. 4 includes goods vehicles.
* reading: The outcomes are the category a vehicle is sorted into, not what a holder may drive (st. 18, 22).
* not modelled (unsupported): čl. 185 st. 5, "ukupna dozvoljena masa vučnog i priključnog vozila nije veća od 3.500 kg": combinations compare two masses with each other (the trailer with the unladen towing vehicle); read by hand, BIH-1693.
* not modelled (unsupported): čl. 185 st. 8, "imaju više od osam sjedišta": vehicles for the carriage of persons are sorted by seats and not by mass; read by hand, BIH-1692.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZosbs185

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini (Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o osnovama sigurnosti saobraćaja na putevima u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 6/06, 75/06, 44/07, 84/09, 48/10, 18/13, 8/17, 89/17, 9/18, 46/23, 46/23, 88/23, 35/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the category or subcategory the vehicle is sorted into. -/
inductive Outcome where
  /-- kategoriju B -/
  | b
  /-- potkategoriju C1 -/
  | c1
  /-- kategoriju C -/
  | c
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "najveća dozvoljena masa (kg)", unit := "kg" }]

/-- čl. 185 st. 4, its own conditions: "U kategoriju B ubrajaju se motorna vozila, osim vozila kategorije A, čija najveća dozvoljena masa nije veća od 3.500 kg" -/
def c185_4 : FRule Features Outcome :=
  ⟨"čl. 185 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .le 3500 "kg"))⟩], Outcome.b⟩
def g185_4 : FRule Features Outcome := c185_4
/-- čl. 185 st. 13, its own conditions: "U potkategoriju C1 ubrajaju se motorna vozila za prijevoz tereta čija je najveća dozvoljena masa veća od 3.500 kg, a manja od 7.500 kg." -/
def c185_13 : FRule Features Outcome :=
  ⟨"čl. 185 st. 13", [⟨fun _ => true, (.and (.atom (.cmp 0 .gt 3500 "kg")) (.atom (.cmp 0 .lt 7500 "kg")))⟩], Outcome.c1⟩
def g185_13 : FRule Features Outcome := c185_13
/-- čl. 185 st. 6, its own conditions: "U kategoriju C ubrajaju se motorna vozila za prijevoz tereta čija je najveća dozvoljena masa veća od 7. 500 kg." -/
def c185_6 : FRule Features Outcome :=
  ⟨"čl. 185 st. 6", [⟨fun _ => true, (.atom (.cmp 0 .gt 7500 "kg"))⟩], Outcome.c⟩
def g185_6 : FRule Features Outcome := c185_6

def rules : List (FRule Features Outcome) :=
  [g185_4, g185_13, g185_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every goods vehicle: st. 1 issues the licence for motor vehicles that are sorted into the listed categories and subcategories. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[7500]] := by decide

theorem text_reach_c185_4 : Text.g185_4.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g185_4.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c185_13 : Text.g185_13.Holds a0 (Logic.vecFun [3501]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g185_13.cond a0) = .found [[3501]] by decide)
    (List.Mem.head _)

theorem text_reach_c185_6 : Text.g185_6.Holds a0 (Logic.vecFun [7501]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g185_6.cond a0) = .found [[7501]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihZosbs185
