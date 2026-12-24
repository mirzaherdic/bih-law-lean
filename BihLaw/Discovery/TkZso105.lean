import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZso105

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zso-105.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o srednjem obrazovanju i odgoju čl. 105 st. 2–3: a school employee finally sentenced to serve a prison term, by the length of the term and the kind of offence.

* act: Закон о средњем образовању и одгоју, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 10/20 (consolidated text) with the amendments to 18/25 applied (not an official consolidated text as a whole).
* situation: A school employee finally sentenced to serve a prison term, by its length in whole months and by whether the offence is one of those st. 1 lists.
* measures: trajanje kazne zatvora na čije je izdržavanje zaposlenik pravomoćno osuđen (mjesec; čl. 105 st. 2: "осуђено на издржавање казне затвора у трајању дужем од три мјесеца").
* feature `listed` (yes/no): the conviction is for an offence st. 1 lists (and the person is not rehabilitated) (čl. 105 st. 1: "правоснажном пресудом осуђен на казну затвора за кривично дјело против уставног поретка").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every school employee finally sentenced to serve a prison term: st. 3 names them all, and st. 2–3 sort them by the length of the term (čl. 105 st. 3: "запосленик школе правоснажном пресудом осуђен на издржавање казне затвора").
* reading: One measure, the length of the term in whole months; 'дужем од три мјесеца' is more than three, 'краћем од три мјесеца' fewer than three. A term in months and days (three months and ten days) is above three.
* reading: St. 2 speaks of 'лицу из става (1) овог члана', an employee convicted of a listed offence and not rehabilitated; st. 3 of any employee of the school. The preschool law's čl. 57a st. 2 (tk-pou-57a) has no such limit, so this schedule has a feature that one does not need.
* reading: Dismissal and suspension for the time served answer the same question for one employee, so two of them would clash (Outcomes.exact).
* not modelled (unsupported): čl. 105 st. 1, "неподобан је": a status (unfit for work with children) that orders nothing by itself; st. 4 (concealed conviction) and st. 5 (the director) build on it.
* not modelled (unsupported): čl. 105 st. 3, "у року од 15 дана од дана издржане казне јавити се на посао": a time limit counted from the end of the term: another measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZso105

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о средњем образовању и одгоју (Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the conviction is for an offence st. 1 lists (and the person is not rehabilitated) (čl. 105 st. 1: "правоснажном пресудом осуђен на казну затвора за кривично дјело против уставног поретка") -/
  listed : Bool
  deriving DecidableEq, Repr

/-- listed = false -/
def a0 : Features := ⟨false⟩
/-- listed = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- what the paragraph orders for the sentenced employee. -/
inductive Outcome where
  /-- отказаће се уговор о раду -/
  | otkaz
  /-- донијеће одлуку о суспензији -/
  | suspenzija
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora na čije je izdržavanje zaposlenik pravomoćno osuđen", unit := "mjesec" }]

/-- čl. 105 st. 2, its own conditions: "Лицу из става (1) овог члана које је правоснажном пресудом осуђено на издржавање казне затвора у трајању дужем од три мјесеца а запосленик је школе даном правоснажности пресуде отказаће се уговор о раду" -/
def c105_2 : FRule Features Outcome :=
  ⟨"čl. 105 st. 2", [⟨fun f => decide (f.listed = true), (.atom (.cmp 0 .gt 3 "mjesec"))⟩], Outcome.otkaz⟩
def g105_2 : FRule Features Outcome := c105_2
/-- čl. 105 st. 3, its own conditions: "Ако је запосленик школе правоснажном пресудом осуђен на издржавање казне затвора у трајању краћем од три мјесеца, у том случају, за период издржавања казне затвора и период од најдуже 15 дана након издржане казне затвора, директор школе, у складу са чланом 106. овог закона, донијеће одлуку о суспензији запосленика" -/
def c105_3 : FRule Features Outcome :=
  ⟨"čl. 105 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .lt 3 "mjesec"))⟩], Outcome.suspenzija⟩
def g105_3 : FRule Features Outcome := c105_3

def rules : List (FRule Features Outcome) :=
  [g105_2, g105_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every school employee finally sentenced to serve a prison term: st. 3 names them all, and st. 2–3 sort them by the length of the term. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[3]] := by decide

/-- Text, a1: values of the domain with no outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .found [[3]] := by decide

theorem text_reach_c105_2 : Text.g105_2.Holds a1 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g105_2.cond a1) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c105_3 : Text.g105_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g105_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.TkZso105
