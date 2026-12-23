import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZso132

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zso-132.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Goražde Zakon o srednjem obrazovanju i odgoju čl. 132 st. 1–3: how many of the five school board members are staff, by kind of school.

* act: Закон о средњем образовању и одгоју, Službene novine Bosansko-podrinjskog kantona Goražde 10/11, 5/16, 9/20, 4/24, 6/25; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: 10/11 (Serbian edition, Cyrillic) with 5/16, 9/20, 4/24 and 6/25 applied.
* situation: The board of a secondary school, by the kind of school.
* measures: .
* feature `school` (`gim` (гимназија), `teh` (средња техничка школа), `vje` (средња вјерска школа), `umj` (средња умјетничка школа), `str` (средња стручна школа), `mix` (мјешовита средња школа), `cen` (Средњошколски центар)): vrsta srednje škole (čl. 57 st. 1: "На подручју Кантона могу се основати сљедеће школе").
* the search runs once per feature assignment (7, `assignments`), each a threshold grid.
* gap domain: every secondary school: st. 1 gives each a board of five (čl. 132 st. 1: "Средњом школом управља школски одбор, који има пет чланова.").
* reading: The kinds are those of čl. 57 st. 1; a mixed school and a centre are kinds of their own there, so neither st. 2 nor st. 3 names them.
* not modelled (unsupported): čl. 132 st. 4, "у највећој могућој мјери, одражава националну структуру": a soft duty on the composition as a whole.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZso132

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
  /-- средња вјерска школа (čl. 57 st. 1 tač. e) -/
  | vje
  /-- средња умјетничка школа (čl. 57 st. 1 tač. b) -/
  | umj
  /-- средња стручна школа (čl. 57 st. 1 tač. g) -/
  | str
  /-- мјешовита средња школа (čl. 57 st. 1 tač. ž) -/
  | mix
  /-- Средњошколски центар (čl. 57 st. 1 tač. k) -/
  | cen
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
/-- school = vje -/
def a2 : Features := ⟨.vje⟩
/-- school = umj -/
def a3 : Features := ⟨.umj⟩
/-- school = str -/
def a4 : Features := ⟨.str⟩
/-- school = mix -/
def a5 : Features := ⟨.mix⟩
/-- school = cen -/
def a6 : Features := ⟨.cen⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the staff members of the board. -/
inductive Outcome where
  /-- два члана школског одбора -/
  | two
  /-- један члан школског одбора -/
  | one
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 132 st. 2, its own conditions: "У гимназији, техничкој, вјерској и умјетничкој школи два члана школског одбора именују се из реда запосленика школе" | "У гимназији, техничкој, вјерској и умјетничкој школи два члана школског одбора именују се из реда запосленика школе" | "У гимназији, техничкој, вјерској и умјетничкој школи два члана школског одбора именују се из реда запосленика школе" | "У гимназији, техничкој, вјерској и умјетничкој школи два члана школског одбора именују се из реда запосленика школе" -/
def c132_2 : FRule Features Outcome :=
  ⟨"čl. 132 st. 2", [⟨fun f => decide (f.school = .gim), .always⟩, ⟨fun f => decide (f.school = .teh), .always⟩, ⟨fun f => decide (f.school = .vje), .always⟩, ⟨fun f => decide (f.school = .umj), .always⟩], Outcome.two⟩
def g132_2 : FRule Features Outcome := c132_2
/-- čl. 132 st. 3, its own conditions: "У средњој стручној школи, један члан школског одбора именује се из реда запосленика школе, један члан из реда родитеља – старатеља ученика, један члан је представник оснивача, један члан представник локалне заједнице и један члан представник тржишта рада." -/
def c132_3 : FRule Features Outcome :=
  ⟨"čl. 132 st. 3", [⟨fun f => decide (f.school = .str), .always⟩], Outcome.one⟩
def g132_3 : FRule Features Outcome := c132_3

def rules : List (FRule Features Outcome) :=
  [g132_2, g132_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every secondary school: st. 1 gives each a board of five. -/
def domain : Condition := .always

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

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text, a4: every value of the domain has an outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .none := by decide

/-- Text, a5: values of the domain with no outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .found [[]] := by decide

/-- Text, a6: values of the domain with no outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .found [[]] := by decide

theorem text_reach_c132_2 : Text.g132_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g132_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c132_3 : Text.g132_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g132_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BpkZso132
