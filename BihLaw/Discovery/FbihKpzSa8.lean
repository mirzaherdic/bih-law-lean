import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKpzSa8

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kpz-sa-8.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

House rules of the prison in Sarajevo čl. 8 st. 1: longest stay in the reception department, by the length of the sentence.

* act: Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo, not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024; jurisdiction `fbih`, rank `bylaw`;
  version: the text of 4. 10. 2024.
* situation: A person received into the prison, by the length of the sentence in years.
* measures: trajanje kazne zatvora (godina; čl. 8 st. 1: "Osuđene osobe, čija je kazna zatvora do jedne godine, zadržaće se u prijemnom odjeljenju do 15 dana").
* gap domain: every prison sentence (čl. 4 st. 1: "Prijem osuđenih osoba se vrši na osnovu uputnog akta suda.").
* reading: Lengths are counted in whole years; a sentence of a year and some months behaves like the next whole year above the threshold.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKpzSa8

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo (not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kućnom redu Kazneno popravnog zavoda poluotvorenog tipa Sarajevo",
    gazette := "not in the gazette: website of the prison in Sarajevo, broj 01-02-275-3/24 of 4. 10. 2024", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- longest stay in the reception department. -/
inductive Outcome where
  /-- do 15 dana -/
  | d15
  /-- najduže 30 dana -/
  | d30
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora", unit := "godina" }]

/-- čl. 8 st. 1 clause 1, its own conditions: "Osuđene osobe, čija je kazna zatvora do jedne godine, zadržaće se u prijemnom odjeljenju do 15 dana" -/
def c8_1_k1 : FRule Features Outcome :=
  ⟨"čl. 8 st. 1 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "godina"))⟩], Outcome.d15⟩
def g8_1_k1 : FRule Features Outcome := c8_1_k1
/-- čl. 8 st. 1 clause 2, its own conditions: "osuđene osobe čija je kazna zatvora duža od jedne godine zadržaće se u prijemnom odjeljenju najduže 30 dana" -/
def c8_1_k2 : FRule Features Outcome :=
  ⟨"čl. 8 st. 1 clause 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 1 "godina"))⟩], Outcome.d30⟩
def g8_1_k2 : FRule Features Outcome := c8_1_k2

def rules : List (FRule Features Outcome) :=
  [g8_1_k1, g8_1_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every prison sentence. -/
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

theorem text_reach_c8_1_k1 : Text.g8_1_k1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_1_k1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_1_k2 : Text.g8_1_k2.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_1_k2.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihKpzSa8
