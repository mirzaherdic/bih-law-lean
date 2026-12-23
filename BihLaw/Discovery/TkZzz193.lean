import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZzz193

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zzz-193.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Tuzlanski kanton Zakon o zdravstvenoj zaštiti čl. 193: when a deceased person is buried, by the hours since death and the sanitary inspector's special approval.

* act: Закон о здравственој заштити Тузланског кантона, Službene novine Tuzlanskog kantona 12/25, 2/26; jurisdiction `canton-tuzlanski`, rank `law`;
  version: the corpus text of 12/25 (Serbian edition, Cyrillic) with 2/26 applied; 2/26 did not change these articles.
* situation: One burial in Tuzlanski kanton, with the whole hours since death and whether the sanitary inspector gave a special approval.
* measures: vrijeme od nastupa smrti (sat; čl. 193 st. 1: "од 24 до 48 сати од наступа смрти").
* feature `approval` (yes/no): the sanitary inspector's special approval (čl. 193 st. 2) (čl. 193 st. 2: "на основу посебног одобрења санитарног инспектора").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: outside 24 to 48 hours without an approval burial is simply not allowed, which is the meaning of st. 1, not a gap.
* reading: 'Од 24 до 48 сати' includes both ends; 'прије истека рока од 24 сата' is fewer than 24 hours, 'послије истека рока од 48 сати' more than 48, in whole hours. The search asks whether the exception reaches into the ordinary time.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZzz193

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о здравственој заштити Тузланског кантона (Službene novine Tuzlanskog kantona 12/25, 2/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о здравственој заштити Тузланског кантона",
    gazette := "Službene novine Tuzlanskog kantona 12/25, 2/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the sanitary inspector's special approval (čl. 193 st. 2) (čl. 193 st. 2: "на основу посебног одобрења санитарног инспектора") -/
  approval : Bool
  deriving DecidableEq, Repr

/-- approval = false -/
def a0 : Features := ⟨false⟩
/-- approval = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the rule the burial falls under. -/
inductive Outcome where
  /-- обавља се -/
  | ordinary
  /-- се може обавити -/
  | exceptional
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijeme od nastupa smrti", unit := "sat" }]

/-- čl. 193 st. 1, its own conditions: "Покоп умрлог лица обавља се након што је смрт утврђена у времену од 24 до 48 сати од наступа смрти." -/
def c193_1 : FRule Features Outcome :=
  ⟨"čl. 193 st. 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 24 "sat")) (.atom (.cmp 0 .le 48 "sat")))⟩], Outcome.ordinary⟩
def g193_1 : FRule Features Outcome := c193_1
/-- čl. 193 st. 2, its own conditions: "Изузетно од одредбе става (1) овог члана, на основу посебног одобрења санитарног инспектора, покоп се може обавити и прије истека рока од 24 сата, односно послије истека рока од 48 сати од наступа смрти." | "Изузетно од одредбе става (1) овог члана, на основу посебног одобрења санитарног инспектора, покоп се може обавити и прије истека рока од 24 сата, односно послије истека рока од 48 сати од наступа смрти." -/
def c193_2 : FRule Features Outcome :=
  ⟨"čl. 193 st. 2", [⟨fun f => decide (f.approval = true), (.atom (.cmp 0 .lt 24 "sat"))⟩, ⟨fun f => decide (f.approval = true), (.atom (.cmp 0 .gt 48 "sat"))⟩], Outcome.exceptional⟩
def g193_2 : FRule Features Outcome := c193_2

def rules : List (FRule Features Outcome) :=
  [g193_1, g193_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c193_1 : Text.g193_1.Holds a0 (Logic.vecFun [24]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g193_1.cond a0) = .found [[24]] by decide)
    (List.Mem.head _)

theorem text_reach_c193_2 : Text.g193_2.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g193_2.cond a1) = .found [[0], [49]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.TkZzz193
