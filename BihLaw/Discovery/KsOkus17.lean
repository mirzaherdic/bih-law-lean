import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsOkus17

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-okus-17.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS Odluka o kriterijima za upis u srednje škole čl. 17 st. 4 to 11: the least number of points, by school.

* act: Odluka o kriterijima za upis učenika u prvi razred srednjih škola Kantona Sarajevo, Službene novine Kantona Sarajevo 11/25, 37/25; jurisdiction `canton-sarajevo`, rank `bylaw`;
  version: 11/25 with 37/25 applied.
* situation: An application to the first grade of a secondary school, by the kind of school čl. 17 names.
* measures: .
* feature `school` (`publicGym` (gimnaziju), `sportsGym` (gimnaziju - sportsko izborno područje), `health` (škole zdravstvene struke), `electrical` (Srednja elektrotehnička škola), `economics` (Srednja ekonomska škola), `economicTechnician` (zanimanje ekonomski tehničar u srednjoškolskim centrima), `privateGym` (privatne srednje škole - gimnazije), `catholicGym` (Katolički školski centar - Opća-realna gimnazija), `catholicMedical` (Katolički školski centar - Srednja medicinska škola), `emc` (Srednjoškolski medicinski centar "European Medical College"), `mehmedHandzic` (Školski centar "Mehmed Handžić"), `otherFourYear` (ostale škole za zanimanja u četverogodišnjem trajanju), `threeYear` (trogodišnju školu)): škola (čl. 17 st. 4: "Za upis u gimnaziju").
* the search runs once per feature assignment (13, `assignments`), each a threshold grid.
* gap domain: every kind of school čl. 17 st. 4 to 11 names; "ostale škole" (st. 10) takes the other four-year schools, st. 11 the three-year ones (čl. 17 st. 10: "Za upis u ostale škole za zanimanja u četverogodišnjem trajanju obrazovanja").
* reading: Schools that two paragraphs can take are entered under both: every gymnasium under st. 4, the two medical schools of st. 8 also as "škole zdravstvene struke" (st. 6). The paragraphs then agree on the total.
* reading: "Ostale škole" (st. 10) is read as four-year schools for occupations not named in st. 5 to 9. The programmes of Školski centar "Mehmed Handžić" are not stated in the act; st. 9 names the school and is taken as the rule for all of them.
* not modelled (unsupported): čl. 17 st. 7 tač. a, "ostvari minimalno 71 bod": the parts of the total (st. 5, 7, 8, 9 tač. a and b) are sums over čl. 12 to 15 and an examination, computed values; read by hand, each pair adds up to its total.
* not modelled (unsupported): čl. 17 st. 2, "primaju se svi kandidati, do popunjavanja maksimalnog broja učenika po odjeljenju": compares the number of candidates with the free places, a measure against a measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsOkus17

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Odluka o kriterijima za upis učenika u prvi razred srednjih škola Kantona Sarajevo (Službene novine Kantona Sarajevo 11/25, 37/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw, act := "Odluka o kriterijima za upis učenika u prvi razred srednjih škola Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 11/25, 37/25", article }

/-- škola (čl. 17 st. 4: "Za upis u gimnaziju"). -/
inductive School where
  /-- gimnaziju (čl. 17 st. 4) -/
  | publicGym
  /-- gimnaziju - sportsko izborno područje (čl. 17 st. 5) -/
  | sportsGym
  /-- škole zdravstvene struke (čl. 17 st. 6) -/
  | health
  /-- Srednja elektrotehnička škola (čl. 17 st. 6) -/
  | electrical
  /-- Srednja ekonomska škola (čl. 17 st. 6) -/
  | economics
  /-- zanimanje ekonomski tehničar u srednjoškolskim centrima (čl. 17 st. 6) -/
  | economicTechnician
  /-- privatne srednje škole - gimnazije (čl. 17 st. 7) -/
  | privateGym
  /-- Katolički školski centar - Opća-realna gimnazija (čl. 17 st. 7) -/
  | catholicGym
  /-- Katolički školski centar - Srednja medicinska škola (čl. 17 st. 8) -/
  | catholicMedical
  /-- Srednjoškolski medicinski centar "European Medical College" (čl. 17 st. 8) -/
  | emc
  /-- Školski centar "Mehmed Handžić" (čl. 17 st. 9) -/
  | mehmedHandzic
  /-- ostale škole za zanimanja u četverogodišnjem trajanju (čl. 17 st. 10) -/
  | otherFourYear
  /-- trogodišnju školu (čl. 17 st. 11) -/
  | threeYear
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- škola (čl. 17 st. 4: "Za upis u gimnaziju") -/
  school : School
  deriving DecidableEq, Repr

/-- school = publicGym -/
def a0 : Features := ⟨.publicGym⟩
/-- school = sportsGym -/
def a1 : Features := ⟨.sportsGym⟩
/-- school = health -/
def a2 : Features := ⟨.health⟩
/-- school = electrical -/
def a3 : Features := ⟨.electrical⟩
/-- school = economics -/
def a4 : Features := ⟨.economics⟩
/-- school = economicTechnician -/
def a5 : Features := ⟨.economicTechnician⟩
/-- school = privateGym -/
def a6 : Features := ⟨.privateGym⟩
/-- school = catholicGym -/
def a7 : Features := ⟨.catholicGym⟩
/-- school = catholicMedical -/
def a8 : Features := ⟨.catholicMedical⟩
/-- school = emc -/
def a9 : Features := ⟨.emc⟩
/-- school = mehmedHandzic -/
def a10 : Features := ⟨.mehmedHandzic⟩
/-- school = otherFourYear -/
def a11 : Features := ⟨.otherFourYear⟩
/-- school = threeYear -/
def a12 : Features := ⟨.threeYear⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the least number of points on all grounds. -/
inductive Outcome where
  /-- minimalno 78 bodova -/
  | m78
  /-- minimalno 71 bod -/
  | m71
  /-- minimalno 63 boda -/
  | m63
  /-- ne utvrđuje potreban minimalan broj bodova -/
  | none_
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 17 st. 4, its own conditions: "Za upis u gimnaziju kandidat po svim osnovama mora imati minimalno 78 bodova." | "Za upis u gimnaziju kandidat po svim osnovama mora imati minimalno 78 bodova." | "Za upis u gimnaziju kandidat po svim osnovama mora imati minimalno 78 bodova." | "Za upis u gimnaziju kandidat po svim osnovama mora imati minimalno 78 bodova." -/
def c17_4 : FRule Features Outcome :=
  ⟨"čl. 17 st. 4", [⟨fun f => decide (f.school = .publicGym), .always⟩, ⟨fun f => decide (f.school = .sportsGym), .always⟩, ⟨fun f => decide (f.school = .privateGym), .always⟩, ⟨fun f => decide (f.school = .catholicGym), .always⟩], Outcome.m78⟩
def g17_4 : FRule Features Outcome := c17_4
/-- čl. 17 st. 5, its own conditions: "Za upis u gimnaziju - sportsko izborno područje, kandidat po svim osnovama mora imati minimalno 78 bodova" -/
def c17_5 : FRule Features Outcome :=
  ⟨"čl. 17 st. 5", [⟨fun f => decide (f.school = .sportsGym), .always⟩], Outcome.m78⟩
def g17_5 : FRule Features Outcome := c17_5
/-- čl. 17 st. 6, its own conditions: "Za upis u škole zdravstvene struke, Javnu ustanovu Srednja elektrotehnička škola, Javnu ustanovu Srednja ekonomska škola i zanimanje ekonomski tehničar u srednjoškolskim centrima, kandidat mora imati minimalno 71 bod." | "Za upis u škole zdravstvene struke, Javnu ustanovu Srednja elektrotehnička škola, Javnu ustanovu Srednja ekonomska škola i zanimanje ekonomski tehničar u srednjoškolskim centrima, kandidat mora imati minimalno 71 bod." | "Za upis u škole zdravstvene struke, Javnu ustanovu Srednja elektrotehnička škola, Javnu ustanovu Srednja ekonomska škola i zanimanje ekonomski tehničar u srednjoškolskim centrima, kandidat mora imati minimalno 71 bod." | "Za upis u škole zdravstvene struke, Javnu ustanovu Srednja elektrotehnička škola, Javnu ustanovu Srednja ekonomska škola i zanimanje ekonomski tehničar u srednjoškolskim centrima, kandidat mora imati minimalno 71 bod." | "Za upis u škole zdravstvene struke, Javnu ustanovu Srednja elektrotehnička škola, Javnu ustanovu Srednja ekonomska škola i zanimanje ekonomski tehničar u srednjoškolskim centrima, kandidat mora imati minimalno 71 bod." | "Za upis u škole zdravstvene struke, Javnu ustanovu Srednja elektrotehnička škola, Javnu ustanovu Srednja ekonomska škola i zanimanje ekonomski tehničar u srednjoškolskim centrima, kandidat mora imati minimalno 71 bod." -/
def c17_6 : FRule Features Outcome :=
  ⟨"čl. 17 st. 6", [⟨fun f => decide (f.school = .health), .always⟩, ⟨fun f => decide (f.school = .electrical), .always⟩, ⟨fun f => decide (f.school = .economics), .always⟩, ⟨fun f => decide (f.school = .economicTechnician), .always⟩, ⟨fun f => decide (f.school = .catholicMedical), .always⟩, ⟨fun f => decide (f.school = .emc), .always⟩], Outcome.m71⟩
def g17_6 : FRule Features Outcome := c17_6
/-- čl. 17 st. 7, its own conditions: "Za upis u privatne srednje škole - gimnazije i Katolički školski centar - Opća-realna gimnazija, kandidat po svim osnovama mora imati minimalno 78 bodova" | "Za upis u privatne srednje škole - gimnazije i Katolički školski centar - Opća-realna gimnazija, kandidat po svim osnovama mora imati minimalno 78 bodova" -/
def c17_7 : FRule Features Outcome :=
  ⟨"čl. 17 st. 7", [⟨fun f => decide (f.school = .privateGym), .always⟩, ⟨fun f => decide (f.school = .catholicGym), .always⟩], Outcome.m78⟩
def g17_7 : FRule Features Outcome := c17_7
/-- čl. 17 st. 8, its own conditions: "Za upis u Katolički školski centar - Srednja medicinska škola i Srednjoškolski medicinski centar "European Medical College" ("Evropski medicinski koledž") učenik po svim osnovama mora imati minimalno 71 bod" | "Za upis u Katolički školski centar - Srednja medicinska škola i Srednjoškolski medicinski centar "European Medical College" ("Evropski medicinski koledž") učenik po svim osnovama mora imati minimalno 71 bod" -/
def c17_8 : FRule Features Outcome :=
  ⟨"čl. 17 st. 8", [⟨fun f => decide (f.school = .catholicMedical), .always⟩, ⟨fun f => decide (f.school = .emc), .always⟩], Outcome.m71⟩
def g17_8 : FRule Features Outcome := c17_8
/-- čl. 17 st. 9, its own conditions: "Za upis u Školski centar "Mehmed Handžić", učenik po svim osnovama mora imati minimalno 71 bod" -/
def c17_9 : FRule Features Outcome :=
  ⟨"čl. 17 st. 9", [⟨fun f => decide (f.school = .mehmedHandzic), .always⟩], Outcome.m71⟩
def g17_9 : FRule Features Outcome := c17_9
/-- čl. 17 st. 10, its own conditions: "Za upis u ostale škole za zanimanja u četverogodišnjem trajanju obrazovanja kandidat po svim osnovama mora ostvariti minimalno 63 boda." -/
def c17_10 : FRule Features Outcome :=
  ⟨"čl. 17 st. 10", [⟨fun f => decide (f.school = .otherFourYear), .always⟩], Outcome.m63⟩
def g17_10 : FRule Features Outcome := c17_10
/-- čl. 17 st. 11, its own conditions: "Za upis u trogodišnju školu se ne utvrđuje potreban minimalan broj bodova." -/
def c17_11 : FRule Features Outcome :=
  ⟨"čl. 17 st. 11", [⟨fun f => decide (f.school = .threeYear), .always⟩], Outcome.none_⟩
def g17_11 : FRule Features Outcome := c17_11

def rules : List (FRule Features Outcome) :=
  [g17_4, g17_5, g17_6, g17_7, g17_8, g17_9, g17_10, g17_11]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every kind of school čl. 17 st. 4 to 11 names; "ostale škole" (st. 10) takes the other four-year schools, st. 11 the three-year ones. -/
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

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: no two rules give different outcomes for any value. -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) = .none := by decide

/-- Text, a12: no two rules give different outcomes for any value. -/
theorem text_overlaps_12 : checkOverlaps (Text.schedule.at a12) = .none := by decide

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

/-- Text, a5: every value of the domain has an outcome. -/
theorem text_gaps_5 : checkGaps (Text.schedule.at a5) Text.domain = .none := by decide

/-- Text, a6: every value of the domain has an outcome. -/
theorem text_gaps_6 : checkGaps (Text.schedule.at a6) Text.domain = .none := by decide

/-- Text, a7: every value of the domain has an outcome. -/
theorem text_gaps_7 : checkGaps (Text.schedule.at a7) Text.domain = .none := by decide

/-- Text, a8: every value of the domain has an outcome. -/
theorem text_gaps_8 : checkGaps (Text.schedule.at a8) Text.domain = .none := by decide

/-- Text, a9: every value of the domain has an outcome. -/
theorem text_gaps_9 : checkGaps (Text.schedule.at a9) Text.domain = .none := by decide

/-- Text, a10: every value of the domain has an outcome. -/
theorem text_gaps_10 : checkGaps (Text.schedule.at a10) Text.domain = .none := by decide

/-- Text, a11: every value of the domain has an outcome. -/
theorem text_gaps_11 : checkGaps (Text.schedule.at a11) Text.domain = .none := by decide

/-- Text, a12: every value of the domain has an outcome. -/
theorem text_gaps_12 : checkGaps (Text.schedule.at a12) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c17_4 : Text.g17_4.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_4.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_5 : Text.g17_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_6 : Text.g17_6.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_6.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_7 : Text.g17_7.Holds a6 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_7.cond a6) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_8 : Text.g17_8.Holds a8 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_8.cond a8) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_9 : Text.g17_9.Holds a10 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_9.cond a10) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_10 : Text.g17_10.Holds a11 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_10.cond a11) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_11 : Text.g17_11.Holds a12 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_11.cond a12) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.KsOkus17
