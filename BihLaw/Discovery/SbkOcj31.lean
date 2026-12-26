import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkOcj31

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-ocj-31.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi čl. 31: the make-up examination or repeating the grade, by the number of insufficient grades.

* act: Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi, Službene novine Srednjobosanskog kantona 4/13; jurisdiction `canton-srednjobosanski`, rank `bylaw`;
  version: as published in 4/13 (item 145), no amending act found to 15/26.
* situation: A secondary-school pupil at the end of the second half-year, by the number of insufficient final grades.
* measures: broj nedovoljnih ocjena na kraju drugog polugodišta (nedovoljna ocjena; čl. 31 st. 1: "ima jednu ili dvije nedovoljne ocjene").
* gap domain: a pupil with at least one insufficient grade: the title names the make-up examination and repeating; a pupil with none has passed (law čl. 67) (čl. 31 st. 1: "Učenika koji na kraju drugog polugodišta ima jednu ili dvije nedovoljne ocjene, upućuje se na popravni ispit").
* reading: 'jednu ili dvije nedovoljne ocjene' is one to two; 'više od dvije' is three or more. Both count the final grades at the end of the second half-year.
* reading: The second group of st. 2 (the make-up examination failed) is a later moment and leaves the count alone.
* not modelled (unsupported): čl. 30 st. 2, "dovoljnim uspjehom ako je imao sve prolazne ocjene i prosječnu ocjenu od 2,00 do 2,49": an average with two decimals, no whole count. Read by hand against the law čl. 67 st. 2 in the leads file.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkOcj31

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi (Službene novine Srednjobosanskog kantona 4/13). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Pravilnik o vrednovanju i ocjenjivanju učenika u srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 4/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- where the pupil is sent. -/
inductive Outcome where
  /-- upućuje se na popravni ispit -/
  | popravni
  /-- upućuje se na ponavljanje razreda -/
  | ponavlja
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj nedovoljnih ocjena na kraju drugog polugodišta", unit := "nedovoljna ocjena" }]

/-- čl. 31 st. 1, its own conditions: "Učenika koji na kraju drugog polugodišta ima jednu ili dvije nedovoljne ocjene, upućuje se na popravni ispit u augustovskom ispitnom roku." -/
def c31_1 : FRule Features Outcome :=
  ⟨"čl. 31 st. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 1 "nedovoljna ocjena")) (.atom (.cmp 0 .le 2 "nedovoljna ocjena")))⟩], Outcome.popravni⟩
def g31_1 : FRule Features Outcome := c31_1
/-- čl. 31 st. 2, its own conditions: "Učenika koji ima više od dvije nedovoljne zaključne ocjene i učenika koji ne položi popravni ispit upućuje se na ponavljanje razreda." -/
def c31_2 : FRule Features Outcome :=
  ⟨"čl. 31 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 2 "nedovoljna ocjena"))⟩], Outcome.ponavlja⟩
def g31_2 : FRule Features Outcome := c31_2

def rules : List (FRule Features Outcome) :=
  [g31_1, g31_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: a pupil with at least one insufficient grade: the title names the make-up examination and repeating; a pupil with none has passed (law čl. 67). -/
def domain : Condition := (.atom (.cmp 0 .ge 1 "nedovoljna ocjena"))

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

theorem text_reach_c31_1 : Text.g31_1.Holds a0 (Logic.vecFun [1]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g31_1.cond a0) = .found [[1]] by decide)
    (List.Mem.head _)

theorem text_reach_c31_2 : Text.g31_2.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g31_2.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.SbkOcj31
