import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZos73

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zos-73.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko school law čl. 73 st. 1, 3: the make-up exam or repeating the grade, by the number of failing final grades.

* act: Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka); jurisdiction `brcko`, rank `law`;
  version: 21/24 consolidated with 27/26 and 35/26 applied (čl. 73 unchanged by them).
* situation: A pupil at the end of the second term, by the number of final grades 'nedovoljan (1)'.
* measures: broj zaključnih ocjena nedovoljan (1) na kraju drugog polugodišta (nedovoljna ocjena; čl. 73 st. 1: "ima tri ili više zaključnih ocjena nedovoljan (1)").
* outcomes (MH-383): sets of what the end of the second term leads to for a pupil with a failing grade, lawful by membership (`PermOutcomes.oneOf`); each rule is a duty or a permission, and the clash is by stance (two duties: no common member; a permission and a duty: a member the duty does not list; two permissions: never). The values: the two ways čl. 73 gives for a pupil with failing grades at the end of the second term: the make-up exam (st. 3) or repeating the grade (st. 1); st. 5 sends a pupil who fails the make-up exam to repeat, at a later time
* no gap search: čl. 73 names no domain of pupils it undertakes to decide in full; read by hand: st. 3 takes one or two failing grades and st. 1 three or more, so no count from one up is left out.
* reading: Measure: the number of final grades 'nedovoljan (1)', a whole count. 'jednu ili dvije' is one to two (ge 1, le 2); 'tri ili više' at least three (ge 3).
* reading: 'na kraju drugog polugodišta, odnosno obrazovanja' (st. 3) and 'na kraju drugog polugodišta' (st. 1) are read as one moment; for a pupil of the final grade it is the end of schooling.
* not modelled (unsupported): čl. 73 st. 2, "može samo jednom ponoviti razred": the number of repeated grades, another measure. Read: a secondary pupil who would have to repeat a second time loses regular education; čl. 73 st. 1 sends to repeat 'u toku redovnog obrazovanja' only once.
* not modelled (unsupported): čl. 73 st. 4, "ne može se zaključiti ocjena nedovoljan (1)": whether the grade may be given at all, not what follows from it.
* not modelled (unsupported): čl. 73 st. 5, "Učenik koji ne položi popravni ispit upućuje se da ponovi razred.": the result of the make-up exam is not a count; it follows st. 3.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZos73

open BihLaw.Threshold BihLaw.Discovery
open BihLaw.Search (Stance)

/-- The source of a provision of the Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o obrazovanju u osnovnim i srednjim školama Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 21/24 (prečišćeni tekst), 27/26, 35/26 (ispravka)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what the end of the second term leads to for a pupil with a failing grade. -/
inductive Outcome where
  /-- upućuje se na popravni ispit (čl. 73 st. 3: "upućuje se na popravni ispit") -/
  | popravni
  /-- upućuje se da ponovi razred (čl. 73 st. 1: "upućuje se da ponovi razred") -/
  | ponavlja
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj zaključnih ocjena nedovoljan (1) na kraju drugog polugodišta", unit := "nedovoljna ocjena" }]

/-- čl. 73 st. 1, its own conditions: "Učenik koji na kraju drugog polugodišta ima tri ili više zaključnih ocjena nedovoljan (1), upućuje se da ponovi razred." A duty ("upućuje se"). -/
def c73_1 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 73 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .ge 3 "nedovoljna ocjena"))⟩], (.duty, [Outcome.ponavlja])⟩
def g73_1 : FRule Features (Stance × List Outcome) := c73_1
/-- čl. 73 st. 3, its own conditions: "Učenik koji na kraju drugog polugodišta, odnosno obrazovanja, ima jednu ili dvije zaključne ocjene nedovoljan (1), upućuje se na popravni ispit u augustovskom popravnom roku." A duty ("upućuje se"). -/
def c73_3 : FRule Features (Stance × List Outcome) :=
  ⟨"čl. 73 st. 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 1 "nedovoljna ocjena")) (.atom (.cmp 0 .le 2 "nedovoljna ocjena")))⟩], (.duty, [Outcome.popravni])⟩
def g73_3 : FRule Features (Stance × List Outcome) := c73_3

def rules : List (FRule Features (Stance × List Outcome)) :=
  [g73_1, g73_3]

def schedule : FSchedule Features (Stance × List Outcome) :=
  { measures := measures, rules := rules, clash := (PermOutcomes.oneOf Outcome).clashS }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c73_1 : Text.g73_1.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g73_1.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c73_3 : Text.g73_3.Holds a0 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g73_3.cond a0) = .found [[1]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BrckoZos73
