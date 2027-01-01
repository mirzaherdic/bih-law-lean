import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZkp226

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zkp-226.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS ZKP čl. 226 st. 1 and 3: when the official tells the prosecutor of an offence, by the prescribed prison sentence.

* act: Закон о кривичном поступку Републике Српске, Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21; jurisdiction `rs`, rank `law`;
  version: 53/12 with the amendments to 15/21 applied (not an official consolidated text).
* situation: An offence punishable by imprisonment of which an authorised official has learned, by the longest prescribed prison sentence in years.
* measures: prescribed prison sentence, upper end (godina; čl. 226 st. 3: "Ако постоје основи сумње да је извршено кривично дјело за које је законом прописана казна затвора до пет година, овлашћено службено лице дужно је да обавијести тужиоца о свим расположивим информацијама и истражним радњама које је предузело најкасније седам дана").
* gap domain: every offence punishable by imprisonment (čl. 226 st. 3: "Ако постоје основи сумње да је извршено кривично дјело за које је законом прописана казна затвора до пет година, овлашћено службено лице дужно је да обавијести тужиоца о свим расположивим информацијама и истражним радњама које је предузело најкасније седам дана").
* reading: The prescribed sentence is measured by its upper end, as in the schedules on the longest detention.
* reading: An offence punishable only by a fine is outside the domain: neither paragraph names it, and the general duty of officials to report stands in another article.
* reading: Sentences are counted in whole years; a limit of some years and months behaves like the next whole year above the threshold.
* not modelled (unsupported): čl. 226 st. 2, "Ако постоје основи сумње да је извршено кривично дјело из става 1. овог члана, овлашћено": danger in delay is an open term, and the paragraph adds a duty to act to that of st. 1; it sets no other time.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZkp226

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о кривичном поступку Републике Српске (Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the time the official has to inform the prosecutor. -/
inductive Outcome where
  /-- одмах обавијести -/
  | atOnce
  /-- најкасније седам дана -/
  | sevenDays
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "prescribed prison sentence, upper end", unit := "godina" }]

/-- čl. 226 st. 1, its own conditions: "Ако постоје основи сумње да је извршено кривично дјело за које је законом прописана казна затвора већа од пет година, овлашћено службено лице дужно је да одмах обавијести тужиоца" -/
def c226_1 : FRule Features Outcome :=
  ⟨"čl. 226 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.atOnce⟩
def g226_1 : FRule Features Outcome := c226_1
/-- čl. 226 st. 3, its own conditions: "Ако постоје основи сумње да је извршено кривично дјело за које је законом прописана казна затвора до пет година, овлашћено службено лице дужно је да обавијести тужиоца о свим расположивим информацијама и истражним радњама које је предузело најкасније седам дана" -/
def c226_3 : FRule Features Outcome :=
  ⟨"čl. 226 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .le 5 "godina"))⟩], Outcome.sevenDays⟩
def g226_3 : FRule Features Outcome := c226_3

def rules : List (FRule Features Outcome) :=
  [g226_1, g226_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every offence punishable by imprisonment. -/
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

theorem text_reach_c226_1 : Text.g226_1.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g226_1.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c226_3 : Text.g226_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g226_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsZkp226
