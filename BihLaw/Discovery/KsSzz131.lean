import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsSzz131

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-szz-131.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo Zakon o socijalnoj zaštiti čl. 4 st. 1, 120, 131: which body decides in the first instance, by area.

* act: Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom, Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25; jurisdiction `canton-sarajevo`, rank `law`;
  version: the corpus text of 38/14 with the amendments to 13/25 applied.
* situation: A first-instance case on a right of the Law, by the area the right belongs to.
* measures: .
* feature `area` (`social` (socijalne zaštite), `civilVictims` (zaštite civilnih žrtava rata), `family` (zaštite porodice sa djecom)): the area the right belongs to (čl. 1: "djelatnost socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every case in one of the three areas of čl. 1 (čl. 1: "djelatnost socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom").
* reading: Čl. 4 st. 1 speaks of 'poslove' in the first instance; deciding on rights of social protection is read as one of them.
* reading: Čl. 4 st. 2 (the mayor organises the municipal service for the other two areas) states the same division and is not a separate rule here.
* reading: 'Socijalna zaštita' is read as the first of the three areas of čl. 1, not as the name of all three.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsSzz131

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom",
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article }

/-- the area the right belongs to (čl. 1: "djelatnost socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom"). -/
inductive LawArea where
  /-- socijalne zaštite (čl. 1) -/
  | social
  /-- zaštite civilnih žrtava rata (čl. 1) -/
  | civilVictims
  /-- zaštite porodice sa djecom (čl. 1) -/
  | family
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the area the right belongs to (čl. 1: "djelatnost socijalne zaštite, zaštite civilnih žrtava rata i zaštite porodice sa djecom") -/
  area : LawArea
  deriving DecidableEq, Repr

/-- area = social -/
def a0 : Features := ⟨.social⟩
/-- area = civilVictims -/
def a1 : Features := ⟨.civilVictims⟩
/-- area = family -/
def a2 : Features := ⟨.family⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the body that acts in the first instance. -/
inductive Outcome where
  /-- Kantonalni centar za socijalni rad -/
  | centre
  /-- općinski načelnik -/
  | mayor
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 4 st. 1, its own conditions: "Poslove iz oblasti socijalne zaštite u prvom stepenu obavlja Javna ustanova "Kantonalni centar za socijalni rad"" -/
def c4_1 : FRule Features Outcome :=
  ⟨"čl. 4 st. 1", [⟨fun f => decide (f.area = .social), .always⟩], Outcome.centre⟩
def g4_1 : FRule Features Outcome := c4_1
/-- čl. 120, its own conditions: "O pravima civilnih žrtava rata u prvom stepenu rješava općinski načelnik." -/
def c120 : FRule Features Outcome :=
  ⟨"čl. 120", [⟨fun f => decide (f.area = .civilVictims), .always⟩], Outcome.mayor⟩
def g120 : FRule Features Outcome := c120
/-- čl. 131, its own conditions: "O pravima u oblasti zaštite porodice sa djecom u prvom stepenu rješava općinski načelnik." -/
def c131 : FRule Features Outcome :=
  ⟨"čl. 131", [⟨fun f => decide (f.area = .family), .always⟩], Outcome.mayor⟩
def g131 : FRule Features Outcome := c131

def rules : List (FRule Features Outcome) :=
  [g4_1, g120, g131]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every case in one of the three areas of čl. 1. -/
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

theorem text_reach_c4_1 : Text.g4_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g4_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c120 : Text.g120.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g120.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c131 : Text.g131.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g131.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsSzz131
