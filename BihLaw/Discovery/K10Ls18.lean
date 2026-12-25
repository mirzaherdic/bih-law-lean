import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Ls18

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-ls-18.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 law on local self-government čl. 16, 18, 21: the majority of the elected councillors a decision of the municipal council needs.

* act: Zakon o lokalnoj samoupravi, Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05; jurisdiction `canton-10`, rank `law`;
  version: 4/98 with 13/00 and 10/05 applied in corpus/ (no official consolidated text).
* situation: One decision of a municipal council in Kanton 10, by its subject.
* measures: .
* feature `decision` (`statute` (Statut), `budget` (proračun), `closingAccount` (završni račun), `rules` (Poslovnik), `electMayor` (Općinskog načelnika bira općinsko vijeće), `other` (odluke)): the subject of the decision (čl. 18 st. 2: "Statut, proračun i završni račun donose se dvotrećinskom većinom glasova izabranih općinskih vijećnika.").
* the search runs once per feature assignment (6, `assignments`), each a threshold grid.
* gap domain: every decision of the municipal council: čl. 18 st. 1 gives the rule for its decisions (čl. 18 st. 1: "Općinsko vijeće donosi odluke većinom glasova izabranih općinskih vijećnika.").
* reading: čl. 18 st. 1 is written without a condition, so it collides with the two-thirds rules; čl. 18 st. 2 and čl. 21 st. 2 are narrower and lex specialis decides.
* reading: A decision adopted by two thirds also has a simple majority; the two majorities are read as the least majority the decision needs, of which there is one.
* reading: The text is read as printed. Čl. 58 st. 4 of the FBiH law 49/06 ended čl. 18 st. 2 for the budget on 7. 9. 2006 (49/06 čl. 18 st. 1: a majority of all councillors). Čl. 21 st. 2 against the Constitution of the Federation is a finding of its own (MH-1690).
* not modelled (unsupported): čl. 18 st. 3, "Poslovnikom se mogu odrediti i druga pitanja o kojima se odlučuje dvotrećinskom većinom glasova izabranih općinskih vijećnika.": leaves the majority for other matters to the council's rules of procedure.
* not modelled (unsupported): čl. 21 st. 5, "Općinski načeinik bit će smjenjen sa dužnosti ako se za njegovu smjenu izjasni dvije trećine općinskih vijećnika.": the dismissal of the mayor needs two thirds of the councillors, not said to be the elected ones; read by hand, special to čl. 18 st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Ls18

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o lokalnoj samoupravi (Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o lokalnoj samoupravi",
    gazette := "Narodne novine Hercegbosanske županije 4/98, 13/00, 10/05", article }

/-- the subject of the decision (čl. 18 st. 2: "Statut, proračun i završni račun donose se dvotrećinskom većinom glasova izabranih općinskih vijećnika."). -/
inductive DecisionKind where
  /-- Statut (čl. 18 st. 2) -/
  | statute
  /-- proračun (čl. 18 st. 2) -/
  | budget
  /-- završni račun (čl. 18 st. 2) -/
  | closingAccount
  /-- Poslovnik (čl. 16 st. 2) -/
  | rules
  /-- Općinskog načelnika bira općinsko vijeće (čl. 21 st. 2) -/
  | electMayor
  /-- odluke (čl. 18 st. 1) -/
  | other
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the subject of the decision (čl. 18 st. 2: "Statut, proračun i završni račun donose se dvotrećinskom većinom glasova izabranih općinskih vijećnika.") -/
  decision : DecisionKind
  deriving DecidableEq, Repr

/-- decision = statute -/
def a0 : Features := ⟨.statute⟩
/-- decision = budget -/
def a1 : Features := ⟨.budget⟩
/-- decision = closingAccount -/
def a2 : Features := ⟨.closingAccount⟩
/-- decision = rules -/
def a3 : Features := ⟨.rules⟩
/-- decision = electMayor -/
def a4 : Features := ⟨.electMayor⟩
/-- decision = other -/
def a5 : Features := ⟨.other⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the majority of the elected councillors. -/
inductive Outcome where
  /-- većinom glasova izabranih općinskih vijećnika -/
  | simple
  /-- dvotrećinsk -/
  | twoThirds
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 18 st. 1, its own conditions: "Općinsko vijeće donosi odluke većinom glasova izabranih općinskih vijećnika." -/
def c18_1 : FRule Features Outcome :=
  ⟨"čl. 18 st. 1", [⟨fun _ => true, .always⟩], Outcome.simple⟩
def g18_1 : FRule Features Outcome := c18_1
/-- čl. 18 st. 2, its own conditions: "Statut, proračun i završni račun donose se dvotrećinskom većinom glasova izabranih općinskih vijećnika." | "Statut, proračun i završni račun donose se dvotrećinskom većinom glasova izabranih općinskih vijećnika." | "Statut, proračun i završni račun donose se dvotrećinskom većinom glasova izabranih općinskih vijećnika." -/
def c18_2 : FRule Features Outcome :=
  ⟨"čl. 18 st. 2", [⟨fun f => decide (f.decision = .statute), .always⟩, ⟨fun f => decide (f.decision = .budget), .always⟩, ⟨fun f => decide (f.decision = .closingAccount), .always⟩], Outcome.twoThirds⟩
def g18_2 : FRule Features Outcome := c18_2
/-- čl. 16 st. 2, its own conditions: "Poslovnik se donosi većinom glasova izabranih općinskih vijećnika." -/
def c16_2 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2", [⟨fun f => decide (f.decision = .rules), .always⟩], Outcome.simple⟩
def g16_2 : FRule Features Outcome := c16_2
/-- čl. 21 st. 2, its own conditions: "Općinskog načelnika bira općinsko vijeće dvotrećinskom većinom glasova izabranih općinskih vijećnika, na način i po postupku utvrđenom poslovnikom vijeća u skladu sa statutom općine." -/
def c21_2 : FRule Features Outcome :=
  ⟨"čl. 21 st. 2", [⟨fun f => decide (f.decision = .electMayor), .always⟩], Outcome.twoThirds⟩
def g21_2 : FRule Features Outcome := c21_2

def rules : List (FRule Features Outcome) :=
  [g18_1, g18_2, g16_2, g21_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every decision of the municipal council: čl. 18 st. 1 gives the rule for its decisions. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 18 st. 1", "čl. 18 st. 2"),
      ([], "čl. 18 st. 2", "čl. 18 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 18 st. 1", "čl. 18 st. 2"),
      ([], "čl. 18 st. 2", "čl. 18 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 18 st. 1", "čl. 18 st. 2"),
      ([], "čl. 18 st. 2", "čl. 18 st. 1")] := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 18 st. 1", "čl. 21 st. 2"),
      ([], "čl. 21 st. 2", "čl. 18 st. 1")] := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c18_1 : Text.g18_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2 : Text.g18_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2 : Text.g16_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c21_2 : Text.g21_2.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g21_2.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One decision of a municipal council in Kanton 10, by its subject. -/
structure CouncilDecision where
  /-- the subject of the decision -/
  decision : DecisionKind
  deriving DecidableEq, Repr

/-- The measures of a `CouncilDecision`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading CouncilDecision where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.statute⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `CouncilDecision`. -/
def feat (s : CouncilDecision) : Features := ⟨s.decision⟩

/-- čl. 18 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c18_1 : Norm CouncilDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18 st. 1") Text.c18_1 []

/-- čl. 18 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c18_2 : Norm CouncilDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 18 st. 2") Text.c18_2 []

/-- čl. 21 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c21_2 : Norm CouncilDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 21 st. 2") Text.c21_2 []

theorem collide_c18_1_c18_2 : Collide n_c18_1 n_c18_2 ⟨.statute⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 18 st. 2 is strictly narrower than čl. 18 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c18_1_c18_2 : Settled n_c18_2 n_c18_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.rules⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c18_1_c18_2 : ¬ GenuineConflict n_c18_1 n_c18_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c18_1_c18_2)

theorem collide_c18_1_c21_2 : Collide n_c18_1 n_c21_2 ⟨.electMayor⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 21 st. 2 is strictly narrower than čl. 18 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c18_1_c21_2 : Settled n_c21_2 n_c18_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.statute⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c18_1_c21_2 : ¬ GenuineConflict n_c18_1 n_c21_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c18_1_c21_2)

end BihLaw.Discovery.K10Ls18
