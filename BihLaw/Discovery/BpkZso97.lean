import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZso97

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zso-97.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o srednjem obrazovanju i odgoju čl. 97–99: the exam at the end of schooling, by kind of school.

* act: Закон о средњем образовању и одгоју, Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 10/11 (Serbian edition, Cyrillic) with 5/16, 9/20, 4/24 and 6/25 applied.
* situation: A pupil who completes a secondary school, by the kind of school.
* measures: .
* feature `school` (`gim` (гимназија), `teh` (средња техничка школа), `umj` (средња умјетничка школа), `vje` (средња вјерска школа), `str3` (стручној школи за стицање III степена)): vrsta srednje škole (čl. 57 st. 1: "На подручју Кантона могу се основати сљедеће школе").
* the search runs once per feature assignment (5, `assignments`), each a threshold grid.
* no gap search: čl. 97–99 state no common domain; the one programme they leave out, the IV degree of a vocational school, is recorded in `outside`.
* reading: Each kind of school is one value; a general gymnasium is read with the gymnasium, as čl. 97 st. 1 names both.
* not modelled (unsupported): čl. 57 st. 1 tač. g, "стручни програм III и IV степена стручне спреме": the IV-degree programme of a vocational school: čl. 97–99 name no exam for it; left to the curriculum (MH-185 leads, section 4).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZso97

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о средњем образовању и одгоју (Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25", article }

/-- vrsta srednje škole (čl. 57 st. 1: "На подручју Кантона могу се основати сљедеће школе"). -/
inductive School where
  /-- гимназија (čl. 57 st. 1 tač. a) -/
  | gim
  /-- средња техничка школа (čl. 57 st. 1 tač. v) -/
  | teh
  /-- средња умјетничка школа (čl. 57 st. 1 tač. b) -/
  | umj
  /-- средња вјерска школа (čl. 57 st. 1 tač. e) -/
  | vje
  /-- стручној школи за стицање III степена (čl. 99 st. 1) -/
  | str3
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta srednje škole (čl. 57 st. 1: "На подручју Кантона могу се основати сљедеће школе") -/
  school : School
  deriving DecidableEq, Repr

/-- school = gim -/
def a0 : Features := ⟨.gim⟩
/-- school = teh -/
def a1 : Features := ⟨.teh⟩
/-- school = umj -/
def a2 : Features := ⟨.umj⟩
/-- school = vje -/
def a3 : Features := ⟨.vje⟩
/-- school = str3 -/
def a4 : Features := ⟨.str3⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the exam at the end of schooling. -/
inductive Outcome where
  /-- матура -/
  | matura
  /-- завршни испит са практичним радом -/
  | zavrsni
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 97 st. 1, its own conditions: "На завршетку образовања у гимназији и општој гимназији се полаже матура." -/
def c97_1 : FRule Features Outcome :=
  ⟨"čl. 97 st. 1", [⟨fun f => decide (f.school = .gim), .always⟩], Outcome.matura⟩
def g97_1 : FRule Features Outcome := c97_1
/-- čl. 98 st. 1, its own conditions: "На завршетку образовања у техничкој, умјетничкој и вјерској школи полаже се матура." | "На завршетку образовања у техничкој, умјетничкој и вјерској школи полаже се матура." | "На завршетку образовања у техничкој, умјетничкој и вјерској школи полаже се матура." -/
def c98_1 : FRule Features Outcome :=
  ⟨"čl. 98 st. 1", [⟨fun f => decide (f.school = .teh), .always⟩, ⟨fun f => decide (f.school = .umj), .always⟩, ⟨fun f => decide (f.school = .vje), .always⟩], Outcome.matura⟩
def g98_1 : FRule Features Outcome := c98_1
/-- čl. 99 st. 1, its own conditions: "На завршетку образовања у стручној школи за стицање III степена стручне спреме полаже се завршни испит са практичним радом." -/
def c99_1 : FRule Features Outcome :=
  ⟨"čl. 99 st. 1", [⟨fun f => decide (f.school = .str3), .always⟩], Outcome.zavrsni⟩
def g99_1 : FRule Features Outcome := c99_1

def rules : List (FRule Features Outcome) :=
  [g97_1, g98_1, g99_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c97_1 : Text.g97_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c98_1 : Text.g98_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g98_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c99_1 : Text.g99_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g99_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BpkZso97
