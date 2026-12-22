import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkOs46

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-os-46.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK Zakon o osnovnoj školi čl. 46 st. 3, 4: the make-up exam or repeating, by the grade band and the number of failing grades at the end of the year.

* act: Zakon o osnovnoj školi, Službene novine Srednjobosanskog kantona 11/01, 17/04; jurisdiction `canton-srednjobosanski`, rank `law`;
  version: the corpus text of 11/01 with 17/04 applied (čl. 6–12 and 92–99 missing from the source; čl. 46 unchanged by 17/04).
* situation: A primary-school pupil at the end of the school year, by the grade band čl. 46 names (I–III, IV–VIII) or grade IX of the nine-year school (čl. 3 st. 3), and the number of failing grades ('nedovoljna ocjena').
* measures: broj nedovoljnih ocjena na kraju godine (nedovoljna ocjena; čl. 46 st. 4: "Učenik koji na kraju drugog polugodišta ima tri i više nedovoljnih ocjena").
* feature `band` (`g13` (I, II, ili III razredu), `g48` (od IV do VIII razreda), `g9` (devetogodišnje)): razred koji učenik pohađa (čl. 46 st. 3: "Učenik od IV do VIII razreda").
* outcomes (MH-383): sets of what the end of the year leads to for a pupil with a failing grade, lawful by membership (`PermOutcomes.oneOf`); each rule is a duty or a permission, and the clash is by stance (two duties: no common member; a permission and a duty: a member the duty does not list; two permissions: never). The values: the ways čl. 46 gives for a pupil with a failing grade at the end of the year: continuing in the next grade (st. 1), the make-up exam (st. 3), repeating the grade (st. 4)
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* no gap search: čl. 46 names no domain of pupils it undertakes to decide in full, and čl. 43 st. 4 leaves the closer rules on progression to a Ministry bylaw that is not in corpus; read by hand: no paragraph names a pupil of grades I–III with exactly two failing grades or of grade IX with one or two.
* reading: Measure: the number of failing grades, a whole count. 'jednu ili dvije nedovoljne ocjene' is one to two (ge 1, le 2); 'tri i više' at least three (ge 3).
* reading: 'Na kraju nastavne godine' (st. 3) and 'na kraju drugog polugodišta' (st. 4) are read as one moment, the closing of the year's grades (čl. 44 st. 1).
* reading: Grade IX is a band of its own: 17/04 introduced the nine-year school (čl. 3 st. 3) and did not adapt čl. 46 st. 3. St. 4 names no grade and reaches all bands.
* reading: St. 3 and 4 are duties ('upućuje se'); two duties clash when no way of ending the year is in both sets.
* not modelled (unsupported): čl. 46 st. 1, "ima jednu nedovoljnu ocjenu, može nastaviti obrazovanje u narednom razredu": a bare count ('jednu nedovoljnu ocjenu', exactly one) with no endpoint word, which the evidence check does not read. Read: grades I–III only, so never the pupil of st. 3 (IV–VIII), and one failing grade, so never the pupil of st. 4 (three or more).
* not modelled (unsupported): čl. 46 st. 2, "u protivnom učenik ponavlja posljednji pohađani razred": the outcome of the following year for the pupil of st. 1, not a count of failing grades. Read: a pupil moved up under st. 1 who does not complete grade II or III has a failing grade again; st. 2 as the special rule sends the pupil to repeat.
* not modelled (unsupported): čl. 46 st. 5, "može zadržati status učenika do navršene 17. godine života": ages of a pupil already sent to repeat, another outcome (the status of pupil).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkOs46

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o osnovnoj školi (Službene novine Srednjobosanskog kantona 11/01, 17/04). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o osnovnoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article }

/-- razred koji učenik pohađa (čl. 46 st. 3: "Učenik od IV do VIII razreda"). -/
inductive Band where
  /-- I, II, ili III razredu (čl. 46 st. 1) -/
  | g13
  /-- od IV do VIII razreda (čl. 46 st. 3) -/
  | g48
  /-- devetogodišnje (čl. 3 st. 3) -/
  | g9
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- razred koji učenik pohađa (čl. 46 st. 3: "Učenik od IV do VIII razreda") -/
  band : Band
  deriving DecidableEq, Repr

/-- band = g13 -/
def a0 : Features := ⟨.g13⟩
/-- band = g48 -/
def a1 : Features := ⟨.g48⟩
/-- band = g9 -/
def a2 : Features := ⟨.g9⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what the end of the year leads to for a pupil with a failing grade. -/
inductive Outcome where
  /-- nastaviti obrazovanje u narednom razredu (čl. 46 st. 1: "može nastaviti obrazovanje u narednom razredu") -/
  | nastavlja
  /-- upućuje se na popravni ispit (čl. 46 st. 3: "upućuje se na popravni ispit") -/
  | popravni
  /-- upućuje se da ponovi razred (čl. 46 st. 4: "upućuje se da ponovi razred") -/
  | ponavlja
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj nedovoljnih ocjena na kraju godine", unit := "nedovoljna ocjena" }]

/-- čl. 46 st. 3, its own conditions: "Učenik od IV do VIII razreda koji na kraju nastavne godine ima jednu ili dvije nedovoljne ocjene, upućuje se na popravni ispit." A duty ("upućuje se"). -/
def c46_3 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 46 st. 3", [⟨fun f => decide (f.band = .g48), (.and (.atom (.cmp 0 .ge 1 "nedovoljna ocjena")) (.atom (.cmp 0 .le 2 "nedovoljna ocjena")))⟩], (.duty, [Outcome.popravni])⟩
def g46_3 : FRule Features (Stance × List Outcome) := c46_3
/-- čl. 46 st. 4, its own conditions: "Učenik koji na kraju drugog polugodišta ima tri i više nedovoljnih ocjena, upućuje se da ponovi razred." A duty ("upućuje se"). -/
def c46_4 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 46 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .ge 3 "nedovoljna ocjena"))⟩], (.duty, [Outcome.ponavlja])⟩
def g46_4 : FRule Features (Stance × List Outcome) := c46_4

def rules : List (FRule Features (Stance × List Outcome)) :=
  [g46_3, g46_4]

def schedule : FSchedule Features (Stance × List Outcome) :=
  { measures := measures, rules := rules, clash := (PermOutcomes.oneOf Outcome).clashS }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c46_3 : Text.g46_3.Holds a1 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g46_3.cond a1) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c46_4 : Text.g46_4.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g46_4.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.SbkOs46
