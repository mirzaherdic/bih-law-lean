import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Ss83

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-ss-83.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 Zakon o srednjem školstvu čl. 83 st. 1 and 4: make-up exam or no enrolment in the higher grade, by the number of subjects graded 'nedovoljan' at the end of the teaching year.

* act: Zakon o srednjem školstvu, Narodne novine Hercegbosanske županije 12/04, 12/08; jurisdiction `canton-10`, rank `law`;
  version: the corpus text of 12/04 with the Zakon o izmjenama i dopunama 12/08 applied (čl. 83 st. 5 is 12/08 text; st. 1 and 4 are 12/04 text, cited in the renumbering of 12/08).
* situation: A regular secondary-school pupil at the end of the teaching year, by the number of subjects in which the pupil is graded 'nedovoljan'.
* measures: broj predmeta ocijenjenih ocjenom nedovoljan na kraju nastavne godine (predmet; čl. 83 st. 1: "ocijenjen iz najviše dva predmeta ocjenom nedovoljan").
* no gap search: čl. 83 names no domain of pupils it undertakes to decide in full; a pupil graded positively in every subject enrols in the next grade under čl. 84 st. 1, which counts nothing, so a gap search over the count would only find that pupil.
* reading: Measure: the number of subjects in which the pupil is graded 'nedovoljan' (st. 1) or 'negativnom ocjenom' (st. 4; the negative grade of čl. 85 is 'nedovoljan (1)'), a whole count. 'iz najviše dva predmeta' is at most two (le 2), 'iz tri ili više predmeta' at least three (ge 3).
* reading: 'na kraju nastave' (st. 1) and 'na kraju nastavne godine' (st. 4) are read as one moment, the end of the teaching year at which the final grades are given.
* reading: St. 1 'ocijenjen iz najviše dva predmeta ocjenom nedovoljan' presupposes at least one failing grade; the grid takes its words as at most two, so at the point 0 it gives the make-up exam, which is read as the pupil with no failing grade who enrols under čl. 84 st. 1 (no collision with st. 4 there either).
* reading: The outcome is what the year's end leads to: the make-up exam (st. 1) or no right to a class exam this year and no enrolment in the higher grade next year (st. 4); the two clash for one pupil (Outcomes.exact).
* not modelled (unsupported): čl. 83 st. 4, "kao i učenik koji je na popravnom ispitu ocijenjen negativnom ocjenom": the second limb: the result of the make-up exam is not a count; it follows st. 1.
* not modelled (unsupported): čl. 83 st. 5, "Učenik koji izgubi status redovitog učenika ne može ponovo steći status redovitog učenika.": the loss of regular status is not a count of failing grades; read in the record (secondary leads file, section 4).
* not modelled (unsupported): čl. 84 st. 2, "može tijekom savladavanja programa dva puta ponavljati razred": how many times a pupil has repeated, another measure (a limit on repeating), read in the record.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Ss83

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o srednjem školstvu (Narodne novine Hercegbosanske županije 12/04, 12/08). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o srednjem školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- what the end of the teaching year leads to for a pupil with failing grades. -/
inductive Outcome where
  /-- polaže popravni ispit -/
  | popravni
  /-- niti se u narednoj godini može upisati u viši razred -/
  | neupisuje
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj predmeta ocijenjenih ocjenom nedovoljan na kraju nastavne godine", unit := "predmet" }]

/-- čl. 83 st. 1, its own conditions: "Redoviti učenik koji je na kraju nastave ocijenjen iz najviše dva predmeta ocjenom nedovoljan polaže popravni ispit." -/
def c83_1 : FRule Features Outcome :=
  ⟨"čl. 83 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 2 "predmet"))⟩], Outcome.popravni⟩
def g83_1 : FRule Features Outcome := c83_1
/-- čl. 83 st. 4, its own conditions: "Učenik koji je na kraju nastavne godine ocijenjen negativnom ocjenom iz tri ili više predmeta, kao i učenik koji je na popravnom ispitu ocijenjen negativnom ocjenom nema pravo polagati razredni ispit u tekućoj školskoj godini u matičnoj kao ni u drugim školama, niti se u narednoj godini može upisati u viši razred." -/
def c83_4 : FRule Features Outcome :=
  ⟨"čl. 83 st. 4", [⟨fun _ => true, (.atom (.cmp 0 .ge 3 "predmet"))⟩], Outcome.neupisuje⟩
def g83_4 : FRule Features Outcome := c83_4

def rules : List (FRule Features Outcome) :=
  [g83_1, g83_4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c83_1 : Text.g83_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g83_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c83_4 : Text.g83_4.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g83_4.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.K10Ss83
