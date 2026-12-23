import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZvo108

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zvo-108.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o visokom obrazovanju čl. 108 st. 2: the grade a student gets, by points.

* act: Закон о високом образовању, Službene novine Bosansko-podrinjskog kantona Goražde 3/26; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 3/26 as published (Serbian edition, Cyrillic).
* situation: A student's final result in a subject, in whole points from 0 to 100.
* measures: bodovi (bod; čl. 108 st. 2 tač. a: "носи 95-100 бодова").
* gap domain: every result up to the highest number of points of the scale (čl. 108 st. 1: "изражава се у бодовима").
* reading: Whole points: every band ends one point below the next, which leaves nothing between them only if points are whole. The act does not say whether half points may be given; with them 64,5 would fall between two bands, and that is a matter of the scale the institution uses, not searched.
* reading: A band printed 'носи 85-94 бодова' includes both numbers.
* not modelled (unsupported): čl. 108 st. 4, "Оцјена из става (1) тачка е) је најнижа пролазна оцјена.": which grade passes; it means st. 2 (a wrong cross-reference, no measure).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZvo108

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о високом образовању (Službene novine Bosansko-podrinjskog kantona Goražde 3/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о високом образовању",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 3/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the grade. -/
inductive Outcome where
  /-- 10 (А) -/
  | g10
  /-- 9 (Б) -/
  | g9
  /-- 8 (Ц) -/
  | g8
  /-- 7 (Д) -/
  | g7
  /-- 6 (Е) -/
  | g6
  /-- 5 (Ф, ФХ) -/
  | g5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "bodovi", unit := "bod" }]

/-- čl. 108 st. 2 tač. a, its own conditions: "а) 10 (А) - изузетан успјех без грешака или са незнатним грешкама, носи 95-100 бодова;" -/
def c108_2_a : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 95 "bod")) (.atom (.cmp 0 .le 100 "bod")))⟩], Outcome.g10⟩
def g108_2_a : FRule Features Outcome := c108_2_a
/-- čl. 108 st. 2 tač. b, its own conditions: "б) 9 (Б) - изнад просјека, са понеком грешком, носи 85-94 бодова;" -/
def c108_2_b : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 85 "bod")) (.atom (.cmp 0 .le 94 "bod")))⟩], Outcome.g9⟩
def g108_2_b : FRule Features Outcome := c108_2_b
/-- čl. 108 st. 2 tač. c, its own conditions: "ц) 8 (Ц) - просјечан, са примјетним грешкама, носи 75-84 бодова;" -/
def c108_2_c : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 75 "bod")) (.atom (.cmp 0 .le 84 "bod")))⟩], Outcome.g8⟩
def g108_2_c : FRule Features Outcome := c108_2_c
/-- čl. 108 st. 2 tač. d, its own conditions: "д) 7 (Д) - општенито добар, али са значајнијим недостацима, носи 65-74 бодова;" -/
def c108_2_d : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 65 "bod")) (.atom (.cmp 0 .le 74 "bod")))⟩], Outcome.g7⟩
def g108_2_d : FRule Features Outcome := c108_2_d
/-- čl. 108 st. 2 tač. e, its own conditions: "е) 6 (Е) - задовољава минималне критерије, носи 54-64 бодова;" -/
def c108_2_e : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 54 "bod")) (.atom (.cmp 0 .le 64 "bod")))⟩], Outcome.g6⟩
def g108_2_e : FRule Features Outcome := c108_2_e
/-- čl. 108 st. 2 tač. f, its own conditions: "ф) 5 (Ф, ФХ) - не задовољава минималне критерије, мање од 54 бодова." -/
def c108_2_f : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. f", [⟨fun _ => true, (.atom (.cmp 0 .lt 54 "bod"))⟩], Outcome.g5⟩
def g108_2_f : FRule Features Outcome := c108_2_f

def rules : List (FRule Features Outcome) :=
  [g108_2_a, g108_2_b, g108_2_c, g108_2_d, g108_2_e, g108_2_f]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every result up to the highest number of points of the scale. -/
def domain : Condition := (.atom (.cmp 0 .le 100 "bod"))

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

theorem text_reach_c108_2_a : Text.g108_2_a.Holds a0 (Logic.vecFun [95]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_a.cond a0) = .found [[95]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_b : Text.g108_2_b.Holds a0 (Logic.vecFun [85]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_b.cond a0) = .found [[85]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_c : Text.g108_2_c.Holds a0 (Logic.vecFun [75]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_c.cond a0) = .found [[75]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_d : Text.g108_2_d.Holds a0 (Logic.vecFun [65]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_d.cond a0) = .found [[65]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_e : Text.g108_2_e.Holds a0 (Logic.vecFun [54]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_e.cond a0) = .found [[54]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_f : Text.g108_2_f.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_f.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BpkZvo108
