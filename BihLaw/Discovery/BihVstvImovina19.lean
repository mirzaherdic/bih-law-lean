import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihVstvImovina19

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-vstv-imovina-19.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Council rulebook on property and interest reports čl. 19 st. 1, 5, 6: time limit for each kind of report.

* act: Pravilnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine u vezi s izvještavanjem o imovini i interesima, Službeni glasnik BiH 20/24, 57/24, 37/25, 14/26, 20/26, 33/26, 86/26; jurisdiction `state`, rank `bylaw`;
  version: consolidated by the project from the gazette, to 86/26.
* situation: A report on property and interests due from a judge, a prosecutor or a member of the Council, by its kind. Promotions, where the last annual report is used (čl. 19 st. 2), and the transitional first reports (čl. 33 st. 1) are left out.
* measures: .
* feature `kind` (`initial` (početni izvještaj), `annual` (godišnji izvještaj), `afterTerm` (kojem je prestao mandat)): the kind of report (čl. 19 st. 1: "početni izvještaj").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every kind of report the form lists (Prilog: Početni; Godišnji; Nakon prestanka mandata) (čl. 1 st. 1: "postupak dostavljanja obrasca izvještaja o imovini i interesima iz člana 86. Zakona").
* reading: The report for the year in which the term ended is the report after the end of the term (st. 6), not an annual report (st. 5): st. 6 names the person whose term ended.
* not modelled (unsupported): čl. 19 st. 2, "U postupku napredovanja kao početni izvještaj koristit će se posljednji godišnji izvještaj dostavljen za prethodnu kalendarsku godinu.": no filing and no time limit: an earlier report takes the place of the initial one.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihVstvImovina19

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine u vezi s izvještavanjem o imovini i interesima (Službeni glasnik BiH 20/24, 57/24, 37/25, 14/26, 20/26, 33/26, 86/26). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine u vezi s izvještavanjem o imovini i interesima",
    gazette := "Službeni glasnik BiH 20/24, 57/24, 37/25, 14/26, 20/26, 33/26, 86/26", article }

/-- the kind of report (čl. 19 st. 1: "početni izvještaj"). -/
inductive ReportKind where
  /-- početni izvještaj (čl. 19 st. 1) -/
  | initial
  /-- godišnji izvještaj (čl. 19 st. 5) -/
  | annual
  /-- kojem je prestao mandat (čl. 19 st. 6) -/
  | afterTerm
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the kind of report (čl. 19 st. 1: "početni izvještaj") -/
  kind : ReportKind
  deriving DecidableEq, Repr

/-- kind = initial -/
def a0 : Features := ⟨.initial⟩
/-- kind = annual -/
def a1 : Features := ⟨.annual⟩
/-- kind = afterTerm -/
def a2 : Features := ⟨.afterTerm⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the time limit for filing. -/
inductive Outcome where
  /-- 30 dana od dana imenovanja -/
  | days30
  /-- do 30. aprila -/
  | april30
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 19 st. 1, its own conditions: "podnosi početni izvještaj za prethodnu kalendarsku godinu u roku od 30 dana od dana imenovanja na funkciju." -/
def c19_1 : FRule Features Outcome :=
  ⟨"čl. 19 st. 1", [⟨fun f => decide (f.kind = .initial), .always⟩], Outcome.days30⟩
def g19_1 : FRule Features Outcome := c19_1
/-- čl. 19 st. 5, its own conditions: "dostavlja Vijeću godišnji izvještaj do 30. aprila svake sljedeće godine." -/
def c19_5 : FRule Features Outcome :=
  ⟨"čl. 19 st. 5", [⟨fun f => decide (f.kind = .annual), .always⟩], Outcome.april30⟩
def g19_5 : FRule Features Outcome := c19_5
/-- čl. 19 st. 6, its own conditions: "Sudija, tužilac odnosno član Vijeća, kojem je prestao mandat, Vijeću dostavlja izvještaj za godinu u kojoj mu je prestao mandat i za prvu narednu kalendarsku godinu nakon prestanka mandata, do 30. aprila godine koja slijedi kalendarsku godinu za koju se dostavlja izvještaj." -/
def c19_6 : FRule Features Outcome :=
  ⟨"čl. 19 st. 6", [⟨fun f => decide (f.kind = .afterTerm), .always⟩], Outcome.april30⟩
def g19_6 : FRule Features Outcome := c19_6

def rules : List (FRule Features Outcome) :=
  [g19_1, g19_5, g19_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every kind of report the form lists (Prilog: Početni; Godišnji; Nakon prestanka mandata). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c19_1 : Text.g19_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_5 : Text.g19_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c19_6 : Text.g19_6.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g19_6.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihVstvImovina19
