import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsOzoi19

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-ozoi-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS law on the confiscation of property derived from crime čl. 19, 24, 34, 46 and 77: time for an appeal, by the ruling appealed against.

* act: Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela, Službeni glasnik Republike Srpske 65/18; jurisdiction `rs`, rank `law`;
  version: 65/18 as published; no amendment found.
* situation: A court's ruling under the law, by the provision it is made under.
* measures: .
* feature `ruling` (`temp` (рјешења из члана 18. став 1. овог закона), `measure` (рјешења из члана 23. став 1. овог закона), `act` (рјешења из члана 33. став 1. овог закона), `permanent` (рјешења из члана 43. овог закона), `foreign` (рјешења из члана 76. став 1. овог закона), `refusal` (рјешењем ће одбити захтјев из члана 31. став 1. овог закона)): the ruling appealed against (čl. 19 st. 1: "Против рјешења из члана 18. став 1. овог закона, може се изјавити жалба у року од осам дана од дана достављања рјешења").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* no gap search: the law does not say that it gives an appeal period for every ruling; where it gives none, čl. 3 st. 4 applies the criminal procedure law, whose čl. 334 and 335 give an appeal within three days, so a gap search over this act alone would report covered cases.
* reading: Each appeal provision names the ruling it concerns by its article. A ruling on a foreign request is made under čl. 76 st. 1, also where it orders a security measure, so čl. 24 (rulings under čl. 23 st. 1) does not reach it.
* reading: Čl. 35 extends čl. 30 to 34 to the unavailable and the dead; the appeal period of čl. 34 st. 2 is the same for them.
* not modelled (not a case): čl. 20 st. 6, "Жалба против рјешења из става 3. овог члана не одгађа извршење рјешења": names an appeal and its effect but no period; čl. 3 st. 4 leads to the criminal procedure law.
* not modelled (not a case): čl. 21 st. 5, "жалба није дозвољена": excludes the appeal.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsOzoi19

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela (Službeni glasnik Republike Srpske 65/18). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o oduzimanju imovine koja je proistekla izvršenjem krivičnog djela",
    gazette := "Službeni glasnik Republike Srpske 65/18", article }

/-- the ruling appealed against (čl. 19 st. 1: "Против рјешења из члана 18. став 1. овог закона, може се изјавити жалба у року од осам дана од дана достављања рјешења"). -/
inductive RulingKind where
  /-- рјешења из члана 18. став 1. овог закона (čl. 19 st. 1) -/
  | temp
  /-- рјешења из члана 23. став 1. овог закона (čl. 24 st. 1) -/
  | measure
  /-- рјешења из члана 33. став 1. овог закона (čl. 34 st. 2) -/
  | act
  /-- рјешења из члана 43. овог закона (čl. 46 st. 1) -/
  | permanent
  /-- рјешења из члана 76. став 1. овог закона (čl. 77 st. 1) -/
  | foreign
  /-- рјешењем ће одбити захтјев из члана 31. став 1. овог закона (čl. 33 st. 3) -/
  | refusal
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the ruling appealed against (čl. 19 st. 1: "Против рјешења из члана 18. став 1. овог закона, може се изјавити жалба у року од осам дана од дана достављања рјешења") -/
  ruling : RulingKind
  deriving DecidableEq, Repr

/-- ruling = temp -/
def a0 : Features := ⟨.temp⟩
/-- ruling = measure -/
def a1 : Features := ⟨.measure⟩
/-- ruling = act -/
def a2 : Features := ⟨.act⟩
/-- ruling = permanent -/
def a3 : Features := ⟨.permanent⟩
/-- ruling = foreign -/
def a4 : Features := ⟨.foreign⟩
/-- ruling = refusal -/
def a5 : Features := ⟨.refusal⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- time for the appeal. -/
inductive Outcome where
  /-- у року од три дана -/
  | d3
  /-- у року од осам дана -/
  | d8
  /-- у року од 15 дана -/
  | d15
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 19 st. 1, its own conditions: "Против рјешења из члана 18. став 1. овог закона, може се изјавити жалба у року од осам дана од дана достављања рјешења" -/
def c19_1 : FRule Features Outcome :=
  ⟨"čl. 19 st. 1", [⟨fun f => decide (f.ruling = .temp), .always⟩], Outcome.d8⟩
def g19_1 : FRule Features Outcome := c19_1
/-- čl. 24 st. 1, its own conditions: "Против рјешења из члана 23. став 1. овог закона може се изјавити жалба ванпретресном вијећу у року од три дана од дана пријема" -/
def c24_1 : FRule Features Outcome :=
  ⟨"čl. 24 st. 1", [⟨fun f => decide (f.ruling = .measure), .always⟩], Outcome.d3⟩
def g24_1 : FRule Features Outcome := c24_1
/-- čl. 34 st. 2, its own conditions: "Против рјешења из члана 33. став 1. овог закона жалбу могу изјавити сва лица која имају право на изјављивање жалбе против пресуде, у року од 15 дана од дана пријема рјешења" -/
def c34_2 : FRule Features Outcome :=
  ⟨"čl. 34 st. 2", [⟨fun f => decide (f.ruling = .act), .always⟩], Outcome.d15⟩
def g34_2 : FRule Features Outcome := c34_2
/-- čl. 46 st. 1, its own conditions: "Против рјешења из члана 43. овог закона, овлаштена лица могу изјавити жалбу у року од осам дана од дана достављања рјешења" -/
def c46_1 : FRule Features Outcome :=
  ⟨"čl. 46 st. 1", [⟨fun f => decide (f.ruling = .permanent), .always⟩], Outcome.d8⟩
def g46_1 : FRule Features Outcome := c46_1
/-- čl. 77 st. 1, its own conditions: "Против рјешења из члана 76. став 1. овог закона може се изјавити жалба у року од осам дана од дана достављања рјешења" -/
def c77_1 : FRule Features Outcome :=
  ⟨"čl. 77 st. 1", [⟨fun f => decide (f.ruling = .foreign), .always⟩], Outcome.d8⟩
def g77_1 : FRule Features Outcome := c77_1

def rules : List (FRule Features Outcome) :=
  [g19_1, g24_1, g34_2, g46_1, g77_1]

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

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c19_1 : Text.g19_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c24_1 : Text.g24_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g24_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c34_2 : Text.g34_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g34_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c46_1 : Text.g46_1.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g46_1.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c77_1 : Text.g77_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g77_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.RsOzoi19
