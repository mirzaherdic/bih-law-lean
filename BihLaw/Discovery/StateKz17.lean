import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateKz17

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-kz-17.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Krivični zakon čl. 17 st. 2 and 3: limitation of the execution of a security measure, by its kind (čl. 69).

* act: Krivični zakon Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23; jurisdiction `state`, rank `law`;
  version: 37/03 with every amending act to 47/23 applied here (no official consolidated text).
* situation: A security measure imposed by a final decision, by its kind in the list of čl. 69.
* measures: .
* feature `measure` (`psychiatric` (obavezno psihijatrijsko liječenje), `addiction` (obavezno liječenje od ovisnosti), `occupation` (zabrana vršenja poziva, djelatnosti ili dužnosti), `objects` (oduzimanje predmeta)): vrsta mjere sigurnosti (čl. 69: "Učinilacima krivičnih djela mogu se izreći ove mjere sigurnosti").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every security measure of čl. 69 (čl. 69: "Učinilacima krivičnih djela mogu se izreći ove mjere sigurnosti").
* reading: Čl. 72 st. 2 imposes the treatment for addiction 'u istom trajanju i na isti način' as the psychiatric one; it is read as a rule on imposing, not on limitation (BIH-3563).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateKz17

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- vrsta mjere sigurnosti (čl. 69: "Učinilacima krivičnih djela mogu se izreći ove mjere sigurnosti"). -/
inductive MeasureKind where
  /-- obavezno psihijatrijsko liječenje (čl. 69) -/
  | psychiatric
  /-- obavezno liječenje od ovisnosti (čl. 69) -/
  | addiction
  /-- zabrana vršenja poziva, djelatnosti ili dužnosti (čl. 69) -/
  | occupation
  /-- oduzimanje predmeta (čl. 69) -/
  | objects
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta mjere sigurnosti (čl. 69: "Učinilacima krivičnih djela mogu se izreći ove mjere sigurnosti") -/
  measure : MeasureKind
  deriving DecidableEq, Repr

/-- measure = psychiatric -/
def a0 : Features := ⟨.psychiatric⟩
/-- measure = addiction -/
def a1 : Features := ⟨.addiction⟩
/-- measure = occupation -/
def a2 : Features := ⟨.occupation⟩
/-- measure = objects -/
def a3 : Features := ⟨.objects⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- when execution is time-barred. -/
inductive Outcome where
  /-- pet godina od dana pravosnažnosti odluke -/
  | fiveYears
  /-- onoliko vremena koliko je sud odredio za trajanje te mjere -/
  | asLong
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 17 st. 2, its own conditions: "Zastarjelost izvršenja mjere sigurnosti obaveznog psihijatrijskog liječenja i mjere sigurnosti oduzimanja predmeta nastupa kad protekne pet godina od dana pravosnažnosti odluke kojom su te mjere izrečene." | "Zastarjelost izvršenja mjere sigurnosti obaveznog psihijatrijskog liječenja i mjere sigurnosti oduzimanja predmeta nastupa kad protekne pet godina od dana pravosnažnosti odluke kojom su te mjere izrečene." -/
def c17_2 : FRule Features Outcome :=
  ⟨"čl. 17 st. 2", [⟨fun f => decide (f.measure = .psychiatric), .always⟩, ⟨fun f => decide (f.measure = .objects), .always⟩], Outcome.fiveYears⟩
def g17_2 : FRule Features Outcome := c17_2
/-- čl. 17 st. 3, its own conditions: "Zastarjelost izvršenja mjere sigurnosti zabrane vršenja poziva, djelatnosti ili dužnosti nastupa kad protekne onoliko vremena koliko je sud odredio za trajanje te mjere." -/
def c17_3 : FRule Features Outcome :=
  ⟨"čl. 17 st. 3", [⟨fun f => decide (f.measure = .occupation), .always⟩], Outcome.asLong⟩
def g17_3 : FRule Features Outcome := c17_3

def rules : List (FRule Features Outcome) :=
  [g17_2, g17_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every security measure of čl. 69. -/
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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: values of the domain with no outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .found [[]] := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

theorem text_reach_c17_2 : Text.g17_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_3 : Text.g17_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.StateKz17
