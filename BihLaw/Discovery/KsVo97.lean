import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsVo97

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-vo-97.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS Zakon o visokom obrazovanju čl. 97 st. 8: the period for publishing the results of a final written exam, by the number of students who sit it.

* act: Zakon o visokom obrazovanju, Službene novine Kantona Sarajevo 36/22, 28/25; jurisdiction `canton-sarajevo`, rank `law`;
  version: 36/22 with 28/25 applied (corpus meta.json); čl. 97 not changed by 28/25.
* situation: A final written exam at a member unit of a higher education institution in Kanton Sarajevo, by the number of students who sit it.
* measures: broj studenata koji izlaze na ispit (student; čl. 97 st. 8 clause 2: "u roku od 8 radnih dana za preko 100 studenata, koji izlaze na ispit").
* gap domain: every final written exam that at least one student sits; st. 8 names no band between 50 and 100, and the outer limit 'najkasnije do 4 dana prije novog termina' governs every exam (read in the record) (čl. 97 st. 8: "Rezultati završnih pisanih ispita moraju biti objavljeni").
* reading: Measure: the number of students who sit the final written exam, a whole count. 'do 50 studenta' is at most 50 (le 50), 'za preko 100 studenata' more than 100 (gt 100).
* reading: The outcome is the band's period for publication (5 or 8 working days); the two clash for one exam (Outcomes.exact). The sentence's last clause (clause 3, after ', a '), 'najkasnije do 4 dana prije novog termina za polaganje ispita', is a second limit for every exam, counted back from the next exam date (a computed date), outside the grid.
* not modelled (unsupported): čl. 97 st. 8 clause 3, "najkasnije do 4 dana prije novog termina za polaganje ispita": a date counted back from the next exam date (a computed value), not a threshold on the number of students.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsVo97

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o visokom obrazovanju (Službene novine Kantona Sarajevo 36/22, 28/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the period, in working days, within which the results must be published. -/
inductive Outcome where
  /-- u roku 5 radnih dana -/
  | fiveDays
  /-- u roku od 8 radnih dana -/
  | eightDays
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj studenata koji izlaze na ispit", unit := "student" }]

/-- čl. 97 st. 8 clause 1, its own conditions: "u roku 5 radnih dana do 50 studenta, koji izlaze na ispit" -/
def c97_8_k1 : FRule Features Outcome :=
  ⟨"čl. 97 st. 8 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .le 50 "student"))⟩], Outcome.fiveDays⟩
def g97_8_k1 : FRule Features Outcome := c97_8_k1
/-- čl. 97 st. 8 clause 2, its own conditions: "u roku od 8 radnih dana za preko 100 studenata, koji izlaze na ispit" -/
def c97_8_k2 : FRule Features Outcome :=
  ⟨"čl. 97 st. 8 clause 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 100 "student"))⟩], Outcome.eightDays⟩
def g97_8_k2 : FRule Features Outcome := c97_8_k2

def rules : List (FRule Features Outcome) :=
  [g97_8_k1, g97_8_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every final written exam that at least one student sits; st. 8 names no band between 50 and 100, and the outer limit 'najkasnije do 4 dana prije novog termina' governs every exam (read in the record). -/
def domain : Condition := (.atom (.cmp 0 .ge 1 "student"))

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[51]] := by decide

theorem text_reach_c97_8_k1 : Text.g97_8_k1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_8_k1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c97_8_k2 : Text.g97_8_k2.Holds a0 (Logic.vecFun [101]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_8_k2.cond a0) = .found [[101]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsVo97
