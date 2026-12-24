import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZmrrs8

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zmrrs-8.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o mirnom rješavanju radnih sporova čl. 8 st. 2 and 3: which conciliation council is competent for a labour dispute.

* act: Zakon o mirnom rješavanju radnih sporova, Službene novine Federacije BiH 49/21; jurisdiction `fbih`, rank `law`;
  version: the corpus text of 49/21 (no amending act found).
* situation: A labour dispute, by the collective agreement it arises from, whether a party is a body or legal person of the Federation, and whether a party is an employer seated in the canton in question.
* measures: .
* feature `ugovor` (`federacija` (zaključenih za teritoriju Federacije ili područje dvaju ili više kantona), `kanton` (zaključenih za područje jednog kantona), `bez` (individualni radni spor)): kolektivni ugovor iz kojeg spor proizlazi (čl. 8 st. 2: "kolektivne radne sporove koji proizlaze iz kolektivnih ugovora").
* feature `osnivac` (yes/no): jedna od strana je organ ili pravno lice Federacije (čl. 8 st. 2: "federalni organ uprave, federalna upravna organizacija, javna ustanova, javno preduzeće, privredno društvo i drugo pravno lice čiji je osnivač Federacija").
* feature `sjediste` (yes/no): jedna od strana je poslodavac sa sjedištem na području kantona (čl. 8 st. 3: "poslodavac čije je sjedište na području tog kantona").
* the search runs once per feature assignment (12, `assignments`), each a threshold grid.
* no gap search: the act does not say that čl. 8 distributes every dispute; the case with no limb met (an employer of no canton) is not one the act names.
* reading: Each paragraph names two groups of disputes joined by 'te za': two alternatives, each enough.
* reading: 'Nadležno je' gives the dispute to the council named; one conciliation is conducted by one council (čl. 6 st. 3, 7 st. 3), so two councils for one dispute clash (Outcomes.exact). Whether both may be competent and the parties choose is a reading the text does not state; it is left to the finding.
* reading: 'Sjediste' is a seat in the canton in question; an employer founded by the Federation also has a seat in some canton, and a party to a dispute from an agreement for the Federation may be a single employer (čl. 2 tač. b, f).
* reading: The third value of the first feature stands for every dispute that does not arise from an agreement of the first two kinds; an individual dispute is the act's plainest case.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZmrrs8

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o mirnom rješavanju radnih sporova (Službene novine Federacije BiH 49/21). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o mirnom rješavanju radnih sporova",
    gazette := "Službene novine Federacije BiH 49/21", article }

/-- kolektivni ugovor iz kojeg spor proizlazi (čl. 8 st. 2: "kolektivne radne sporove koji proizlaze iz kolektivnih ugovora"). -/
inductive Agreement where
  /-- zaključenih za teritoriju Federacije ili područje dvaju ili više kantona (čl. 8 st. 2) -/
  | federacija
  /-- zaključenih za područje jednog kantona (čl. 8 st. 3) -/
  | kanton
  /-- individualni radni spor (čl. 2 st. 1 tač. e) -/
  | bez
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- kolektivni ugovor iz kojeg spor proizlazi (čl. 8 st. 2: "kolektivne radne sporove koji proizlaze iz kolektivnih ugovora") -/
  ugovor : Agreement
  /-- jedna od strana je organ ili pravno lice Federacije (čl. 8 st. 2: "federalni organ uprave, federalna upravna organizacija, javna ustanova, javno preduzeće, privredno društvo i drugo pravno lice čiji je osnivač Federacija") -/
  osnivac : Bool
  /-- jedna od strana je poslodavac sa sjedištem na području kantona (čl. 8 st. 3: "poslodavac čije je sjedište na području tog kantona") -/
  sjediste : Bool
  deriving DecidableEq, Repr

/-- ugovor = federacija, osnivac = false, sjediste = false -/
def a0 : Features := ⟨.federacija, false, false⟩
/-- ugovor = federacija, osnivac = false, sjediste = true -/
def a1 : Features := ⟨.federacija, false, true⟩
/-- ugovor = federacija, osnivac = true, sjediste = false -/
def a2 : Features := ⟨.federacija, true, false⟩
/-- ugovor = federacija, osnivac = true, sjediste = true -/
def a3 : Features := ⟨.federacija, true, true⟩
/-- ugovor = kanton, osnivac = false, sjediste = false -/
def a4 : Features := ⟨.kanton, false, false⟩
/-- ugovor = kanton, osnivac = false, sjediste = true -/
def a5 : Features := ⟨.kanton, false, true⟩
/-- ugovor = kanton, osnivac = true, sjediste = false -/
def a6 : Features := ⟨.kanton, true, false⟩
/-- ugovor = kanton, osnivac = true, sjediste = true -/
def a7 : Features := ⟨.kanton, true, true⟩
/-- ugovor = bez, osnivac = false, sjediste = false -/
def a8 : Features := ⟨.bez, false, false⟩
/-- ugovor = bez, osnivac = false, sjediste = true -/
def a9 : Features := ⟨.bez, false, true⟩
/-- ugovor = bez, osnivac = true, sjediste = false -/
def a10 : Features := ⟨.bez, true, false⟩
/-- ugovor = bez, osnivac = true, sjediste = true -/
def a11 : Features := ⟨.bez, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- the conciliation council competent for the dispute. -/
inductive Outcome where
  /-- Mirovno vijeće formirano za teritoriju Federacije -/
  | federalno
  /-- Mirovno vijeće formirano za područje kantona -/
  | kantonalno
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 8 st. 2, its own conditions: "Mirovno vijeće formirano za teritoriju Federacije nadležno je za: kolektivne radne sporove koji proizlaze iz kolektivnih ugovora zaključenih za teritoriju Federacije ili područje dvaju ili više kantona, te za individualne i kolektivne radne sporove u kojima je jedna od strana federalni organ uprave, federalna upravna organizacija, javna ustanova, javno preduzeće, privredno društvo i drugo pravno lice čiji je osnivač Federacija." | "Mirovno vijeće formirano za teritoriju Federacije nadležno je za: kolektivne radne sporove koji proizlaze iz kolektivnih ugovora zaključenih za teritoriju Federacije ili područje dvaju ili više kantona, te za individualne i kolektivne radne sporove u kojima je jedna od strana federalni organ uprave, federalna upravna organizacija, javna ustanova, javno preduzeće, privredno društvo i drugo pravno lice čiji je osnivač Federacija." -/
def c8_2 : FRule Features Outcome :=
  ⟨"čl. 8 st. 2", [⟨fun f => decide (f.ugovor = .federacija), .always⟩, ⟨fun f => decide (f.osnivac = true), .always⟩], Outcome.federalno⟩
def g8_2 : FRule Features Outcome := c8_2
/-- čl. 8 st. 3, its own conditions: "Mirovno vijeće formirano za područje kantona nadležno je za: kolektivne radne sporove koji proizlaze iz kolektivnih ugovora zaključenih za područje jednog kantona, te za individualne i kolektivne radne sporove u kojima je jedna od strana poslodavac čije je sjedište na području tog kantona." | "Mirovno vijeće formirano za područje kantona nadležno je za: kolektivne radne sporove koji proizlaze iz kolektivnih ugovora zaključenih za područje jednog kantona, te za individualne i kolektivne radne sporove u kojima je jedna od strana poslodavac čije je sjedište na području tog kantona." -/
def c8_3 : FRule Features Outcome :=
  ⟨"čl. 8 st. 3", [⟨fun f => decide (f.ugovor = .kanton), .always⟩, ⟨fun f => decide (f.sjediste = true), .always⟩], Outcome.kantonalno⟩
def g8_3 : FRule Features Outcome := c8_3

def rules : List (FRule Features Outcome) :=
  [g8_2, g8_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 8 st. 2", "čl. 8 st. 3"),
      ([], "čl. 8 st. 3", "čl. 8 st. 2")] := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 8 st. 2", "čl. 8 st. 3"),
      ([], "čl. 8 st. 3", "čl. 8 st. 2")] := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 8 st. 2", "čl. 8 st. 3"),
      ([], "čl. 8 st. 3", "čl. 8 st. 2")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 8 st. 2", "čl. 8 st. 3"),
      ([], "čl. 8 st. 3", "čl. 8 st. 2")] := by decide

/-- Text, a8: no two rules give different outcomes for any value. -/
theorem text_overlaps_8 : checkOverlaps (Text.schedule.at a8) = .none := by decide

/-- Text, a9: no two rules give different outcomes for any value. -/
theorem text_overlaps_9 : checkOverlaps (Text.schedule.at a9) = .none := by decide

/-- Text, a10: no two rules give different outcomes for any value. -/
theorem text_overlaps_10 : checkOverlaps (Text.schedule.at a10) = .none := by decide

/-- Text, a11: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_11 : checkOverlaps (Text.schedule.at a11) =
    .found [([], "čl. 8 st. 2", "čl. 8 st. 3"),
      ([], "čl. 8 st. 3", "čl. 8 st. 2")] := by decide

theorem text_reach_c8_2 : Text.g8_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_3 : Text.g8_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A labour dispute, by the collective agreement it arises from, whether a party is a body or legal person of the Federation, and whether a party is an employer seated in the canton in question. -/
structure LabourDispute where
  /-- kolektivni ugovor iz kojeg spor proizlazi -/
  ugovor : Agreement
  /-- jedna od strana je organ ili pravno lice Federacije -/
  osnivac : Bool
  /-- jedna od strana je poslodavac sa sjedištem na području kantona -/
  sjediste : Bool
  deriving DecidableEq, Repr

/-- The measures of a `LabourDispute`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading LabourDispute where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.federacija, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `LabourDispute`. -/
def feat (s : LabourDispute) : Features := ⟨s.ugovor, s.osnivac, s.sjediste⟩

/-- čl. 8 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c8_2 : Norm LabourDispute Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 2") Text.c8_2 []

/-- čl. 8 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c8_3 : Norm LabourDispute Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 3") Text.c8_3 []

theorem collide_c8_2_c8_3 : Collide n_c8_2 n_c8_3 ⟨.federacija, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 8 st. 2 only, one under čl. 8 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c8_2_c8_3 : GenuineConflictAt n_c8_2 n_c8_3 ⟨.federacija, false, true⟩ :=
  ⟨collide_c8_2_c8_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨.federacija, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨.kanton, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZmrrs8
