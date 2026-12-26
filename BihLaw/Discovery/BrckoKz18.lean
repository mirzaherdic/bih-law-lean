import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoKz18

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-kz-18.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Krivični zakon čl. 18 st. 2 and 3: limitation of the execution of a security measure, by its kind (čl. 71).

* act: Krivični zakon Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24; jurisdiction `brcko`, rank `law`;
  version: 19/20 (consolidated by the Assembly's Legislative Commission) with 3/24 and 14/24 applied here.
* situation: A security measure imposed by a final decision, by its kind in the list of čl. 71.
* measures: .
* feature `measure` (`psychiatric` (obavezno psihijatrijsko liječenje), `addiction` (obavezno liječenje od ovisnosti), `occupation` (zabrana vršenja poziva, djelatnosti ili dužnosti), `driving` (zabrana upravljanja motornim vozilom), `sport` (zabrana prisustvovanja određenim sportskim priredbama), `approach` (zabrana približavanja i komunikacije s određenim licem), `treatment` (obavezan psihosocijalni tretman), `household` (udaljenje iz zajedničkog domaćinstva), `objects` (oduzimanje predmeta)): vrsta sigurnosne mjere (čl. 71: "Učiniocima krivičnih djela mogu se izreći ove mjere sigurnosti").
* the search runs once per feature assignment (9, `assignments`), each a threshold grid.
* gap domain: every security measure of čl. 71 (čl. 71: "Učiniocima krivičnih djela mogu se izreći ove mjere sigurnosti").
* reading: 'vršenja' (čl. 71 tač. c) and 'obavljanja' (čl. 18 st. 3) name one measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoKz18

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- vrsta sigurnosne mjere (čl. 71: "Učiniocima krivičnih djela mogu se izreći ove mjere sigurnosti"). -/
inductive MeasureKind where
  /-- obavezno psihijatrijsko liječenje (čl. 71) -/
  | psychiatric
  /-- obavezno liječenje od ovisnosti (čl. 71) -/
  | addiction
  /-- zabrana vršenja poziva, djelatnosti ili dužnosti (čl. 71) -/
  | occupation
  /-- zabrana upravljanja motornim vozilom (čl. 71) -/
  | driving
  /-- zabrana prisustvovanja određenim sportskim priredbama (čl. 71) -/
  | sport
  /-- zabrana približavanja i komunikacije s određenim licem (čl. 71) -/
  | approach
  /-- obavezan psihosocijalni tretman (čl. 71) -/
  | treatment
  /-- udaljenje iz zajedničkog domaćinstva (čl. 71) -/
  | household
  /-- oduzimanje predmeta (čl. 71) -/
  | objects
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrsta sigurnosne mjere (čl. 71: "Učiniocima krivičnih djela mogu se izreći ove mjere sigurnosti") -/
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
/-- measure = sport -/
def a4 : Features := ⟨.sport⟩
/-- measure = approach -/
def a5 : Features := ⟨.approach⟩
/-- measure = treatment -/
def a6 : Features := ⟨.treatment⟩
/-- measure = household -/
def a7 : Features := ⟨.household⟩
/-- measure = objects -/
def a8 : Features := ⟨.objects⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- when execution is time-barred. -/
inductive Outcome where
  /-- pet godina od dana pravosnažnosti odluke -/
  | fiveYears
  /-- onoliko vremena koliko je sud odredio za trajanje te mjere. -/
  | asLong
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 18 st. 2, its own conditions: "Zastara izvršenja mjere sigurnosti obaveznog psihijatrijskog liječenja, mjere sigurnosti obaveznog liječenja od ovisnosti i mjere sigurnosti oduzimanja predmeta nastupa kad protekne pet godina od dana pravosnažnosti odluke kojom su te mjere izrečene." | "Zastara izvršenja mjere sigurnosti obaveznog psihijatrijskog liječenja, mjere sigurnosti obaveznog liječenja od ovisnosti i mjere sigurnosti oduzimanja predmeta nastupa kad protekne pet godina od dana pravosnažnosti odluke kojom su te mjere izrečene." | "Zastara izvršenja mjere sigurnosti obaveznog psihijatrijskog liječenja, mjere sigurnosti obaveznog liječenja od ovisnosti i mjere sigurnosti oduzimanja predmeta nastupa kad protekne pet godina od dana pravosnažnosti odluke kojom su te mjere izrečene." -/
def c18_2 : FRule Features Outcome :=
  ⟨"čl. 18 st. 2", [⟨fun f => decide (f.measure = .psychiatric), .always⟩, ⟨fun f => decide (f.measure = .addiction), .always⟩, ⟨fun f => decide (f.measure = .objects), .always⟩], Outcome.fiveYears⟩
def g18_2 : FRule Features Outcome := c18_2
/-- čl. 18 st. 3, its own conditions: "Zastara izvršenja mjere sigurnosti zabrane obavljanja poziva, djelatnosti ili dužnosti i mjere sigurnosti zabrane upravljanja motornim vozilom nastupa kad protekne onoliko vremena koliko je sud odredio za trajanje te mjere." | "Zastara izvršenja mjere sigurnosti zabrane obavljanja poziva, djelatnosti ili dužnosti i mjere sigurnosti zabrane upravljanja motornim vozilom nastupa kad protekne onoliko vremena koliko je sud odredio za trajanje te mjere." -/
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

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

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

/-- Text, a4: values of the domain with no outcome. -/
theorem text_gaps_4 : checkGaps (Text.schedule.at a4) Text.domain = .found [[]] := by decide

/-- Text, a5: values of the domain with no outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .found [[]] := by decide

/-- Text, a6: values of the domain with no outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .found [[]] := by decide

/-- Text, a7: values of the domain with no outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .found [[]] := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

theorem text_reach_c18_2 : Text.g18_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_3 : Text.g18_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BrckoKz18
