import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz18

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-18.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 18 st. 2 and 3: limitation of the execution of a security measure, by its kind (čl. 71).

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: A security measure imposed by a final decision, by its kind in the list of čl. 71.
* measures: .
* feature `measure` (`psychiatric` (obavezno psihijatrijsko liječenje), `addiction` (obavezno liječenje od ovisnosti), `occupation` (zabrana vršenja poziva, aktivnosti ili funkcija), `driving` (zabrana upravljanja prijevoznim sredstvom), `objects` (lišenje predmeta), `approach` (zabrana približavanja i komunikacije sa žrtvom), `household` (udaljenje iz domaćinstva)): vrsta sigurnosne mjere (čl. 71: "Učiniteljima krivičnih djela mogu se izreći ove sigurnosne mjere").
* the search runs once per feature assignment (7, `assignments`), each a threshold grid.
* gap domain: every security measure of čl. 71 (čl. 71: "Učiniteljima krivičnih djela mogu se izreći ove sigurnosne mjere").
* reading: 'lišenje predmeta' (čl. 71 tač. e) and 'oduzimanje predmeta' (čl. 18 st. 2, čl. 78) are one measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz18

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- vrsta sigurnosne mjere (čl. 71: "Učiniteljima krivičnih djela mogu se izreći ove sigurnosne mjere"). -/
inductive MeasureKind where
  /-- obavezno psihijatrijsko liječenje (čl. 71) -/
  | psychiatric
  /-- obavezno liječenje od ovisnosti (čl. 71) -/
  | addiction
  /-- zabrana vršenja poziva, aktivnosti ili funkcija (čl. 71) -/
  | occupation
  /-- zabrana upravljanja prijevoznim sredstvom (čl. 71) -/
  | driving
  /-- lišenje predmeta (čl. 71) -/
  | objects
  /-- zabrana približavanja i komunikacije sa žrtvom (čl. 71) -/
  | approach
  /-- udaljenje iz domaćinstva (čl. 71) -/
  | household
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta sigurnosne mjere (čl. 71: "Učiniteljima krivičnih djela mogu se izreći ove sigurnosne mjere") -/
  measure : MeasureKind
  deriving DecidableEq, Repr

/-- measure = psychiatric -/
def a0 : Features := ⟨.psychiatric⟩
/-- measure = addiction -/
def a1 : Features := ⟨.addiction⟩
/-- measure = occupation -/
def a2 : Features := ⟨.occupation⟩
/-- measure = driving -/
def a3 : Features := ⟨.driving⟩
/-- measure = objects -/
def a4 : Features := ⟨.objects⟩
/-- measure = approach -/
def a5 : Features := ⟨.approach⟩
/-- measure = household -/
def a6 : Features := ⟨.household⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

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

/-- čl. 18 st. 2, its own conditions: "Zastarjelost izvršenja sigurnosne mjere obaveznog psihijatrijskog liječenja, sigurnosne mjere obaveznog liječenja od ovisnosti i sigurnosne mjere oduzimanja predmeta nastupa kad protekne pet godina od dana pravosnažnosti odluke kojom su te mjere izrečene." | "Zastarjelost izvršenja sigurnosne mjere obaveznog psihijatrijskog liječenja, sigurnosne mjere obaveznog liječenja od ovisnosti i sigurnosne mjere oduzimanja predmeta nastupa kad protekne pet godina od dana pravosnažnosti odluke kojom su te mjere izrečene." | "Zastarjelost izvršenja sigurnosne mjere obaveznog psihijatrijskog liječenja, sigurnosne mjere obaveznog liječenja od ovisnosti i sigurnosne mjere oduzimanja predmeta nastupa kad protekne pet godina od dana pravosnažnosti odluke kojom su te mjere izrečene." -/
def c18_2 : FRule Features Outcome :=
  ⟨"čl. 18 st. 2", [⟨fun f => decide (f.measure = .psychiatric), .always⟩, ⟨fun f => decide (f.measure = .addiction), .always⟩, ⟨fun f => decide (f.measure = .objects), .always⟩], Outcome.fiveYears⟩
def g18_2 : FRule Features Outcome := c18_2
/-- čl. 18 st. 3, its own conditions: "Zastarjelost izvršenja sigurnosne mjere zabrane vršenja poziva, aktivnosti ili funkcija i sigurnosne mjere zabrane upravljanja prijevoznim sredstvom nastupa kad protekne onoliko vremena koliko je sud odredio za trajanje te mjere." | "Zastarjelost izvršenja sigurnosne mjere zabrane vršenja poziva, aktivnosti ili funkcija i sigurnosne mjere zabrane upravljanja prijevoznim sredstvom nastupa kad protekne onoliko vremena koliko je sud odredio za trajanje te mjere." -/
def c18_3 : FRule Features Outcome :=
  ⟨"čl. 18 st. 3", [⟨fun f => decide (f.measure = .occupation), .always⟩, ⟨fun f => decide (f.measure = .driving), .always⟩], Outcome.asLong⟩
def g18_3 : FRule Features Outcome := c18_3

def rules : List (FRule Features Outcome) :=
  [g18_2, g18_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every security measure of čl. 71. -/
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

theorem text_reach_c18_2 : Text.g18_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_3 : Text.g18_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.FbihKz18
