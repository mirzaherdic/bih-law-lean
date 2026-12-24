import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsLs25

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-ls-25.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

KS law on local self-government čl. 23, 25, 28: the majority of the elected councillors a decision of the municipal council needs.

* act: Zakon o lokalnoj samoupravi, Službene novine Kantona Sarajevo 22/00 – prečišćeni tekst (19/97, 14/00); jurisdiction `canton-sarajevo`, rank `law`;
  version: official consolidated text 22/00 (19/97, 14/00).
* situation: One decision of a municipal council in Kanton Sarajevo, by its subject.
* measures: .
* feature `decision` (`statute` (Statut), `budget` (budžet), `closingAccount` (završni račun budžeta), `rules` (Poslovnik), `electMayor` (Općinskog načelnika bira Općinsko vijeće), `dismissMayor` (biće smijenjen), `other` (odluke)): the subject of the decision (čl. 25 st. 2: "Statut, budžet i završni račun budžeta se donose dvotrećinskom većinom glasova izabranih općinskih vijećnika.").
* the search runs once per feature assignment (7, `assignments`), each a threshold grid.
* gap domain: every decision of the municipal council: čl. 25 st. 1 gives the rule for its decisions (čl. 25 st. 1: "Općinsko vijeće donosi odluke većinom glasova izabranih općinskih vijećnika.").
* reading: čl. 25 st. 1 is written without a condition, so it collides with every two-thirds rule; čl. 25 st. 2 and čl. 28 st. 2 are narrower and lex specialis decides.
* reading: A decision adopted by two thirds also has a simple majority; the two majorities are read as the least majority the decision needs, of which there is one.
* reading: The text is read as printed. Čl. 58 st. 4 of the FBiH law 49/06 ended čl. 25 st. 2 for the budget on 7. 9. 2006 (49/06 čl. 18 st. 1: a majority of all councillors).
* not modelled (unsupported): čl. 25 st. 3, "Statutom općine odredit će se način odlučivanja Općinskog vijeća o drugim pitanjima, ukoliko to ovim zakonom nije određeno.": leaves the majority for other matters to the municipal statute.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsLs25

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o lokalnoj samoupravi (Službene novine Kantona Sarajevo 22/00 – prečišćeni tekst (19/97, 14/00)). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o lokalnoj samoupravi",
    gazette := "Službene novine Kantona Sarajevo 22/00 – prečišćeni tekst (19/97, 14/00)", article }

/-- the subject of the decision (čl. 25 st. 2: "Statut, budžet i završni račun budžeta se donose dvotrećinskom većinom glasova izabranih općinskih vijećnika."). -/
inductive DecisionKind where
  /-- Statut (čl. 25 st. 2) -/
  | statute
  /-- budžet (čl. 25 st. 2) -/
  | budget
  /-- završni račun budžeta (čl. 25 st. 2) -/
  | closingAccount
  /-- Poslovnik (čl. 23 st. 2) -/
  | rules
  /-- Općinskog načelnika bira Općinsko vijeće (čl. 28 st. 1) -/
  | electMayor
  /-- biće smijenjen (čl. 28 st. 2) -/
  | dismissMayor
  /-- odluke (čl. 25 st. 1) -/
  | other
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the subject of the decision (čl. 25 st. 2: "Statut, budžet i završni račun budžeta se donose dvotrećinskom većinom glasova izabranih općinskih vijećnika.") -/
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
/-- decision = dismissMayor -/
def a5 : Features := ⟨.dismissMayor⟩
/-- decision = other -/
def a6 : Features := ⟨.other⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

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

/-- čl. 25 st. 1, its own conditions: "Općinsko vijeće donosi odluke većinom glasova izabranih općinskih vijećnika." -/
def c25_1 : FRule Features Outcome :=
  ⟨"čl. 25 st. 1", [⟨fun _ => true, .always⟩], Outcome.simple⟩
def g25_1 : FRule Features Outcome := c25_1
/-- čl. 25 st. 2, its own conditions: "Statut, budžet i završni račun budžeta se donose dvotrećinskom većinom glasova izabranih općinskih vijećnika." | "Statut, budžet i završni račun budžeta se donose dvotrećinskom većinom glasova izabranih općinskih vijećnika." | "Statut, budžet i završni račun budžeta se donose dvotrećinskom većinom glasova izabranih općinskih vijećnika." -/
def c25_2 : FRule Features Outcome :=
  ⟨"čl. 25 st. 2", [⟨fun f => decide (f.decision = .statute), .always⟩, ⟨fun f => decide (f.decision = .budget), .always⟩, ⟨fun f => decide (f.decision = .closingAccount), .always⟩], Outcome.twoThirds⟩
def g25_2 : FRule Features Outcome := c25_2
/-- čl. 23 st. 2, its own conditions: "Poslovnik se donosi većinom glasova izabranih općinskih vijećnika." -/
def c23_2 : FRule Features Outcome :=
  ⟨"čl. 23 st. 2", [⟨fun f => decide (f.decision = .rules), .always⟩], Outcome.simple⟩
def g23_2 : FRule Features Outcome := c23_2
/-- čl. 28 st. 1, its own conditions: "Općinskog načelnika bira Općinsko vijeće većinom glasova izabranih općinskih vijećnika, na način i po postupku utvrđenom poslovnikom vijeća, u skladu sa statutom općine." -/
def c28_1 : FRule Features Outcome :=
  ⟨"čl. 28 st. 1", [⟨fun f => decide (f.decision = .electMayor), .always⟩], Outcome.simple⟩
def g28_1 : FRule Features Outcome := c28_1
/-- čl. 28 st. 2, its own conditions: "Općinski načelnik biće smijenjen ako se za njegovu smjenu izjasni dvotrećinska većina izabranih općinskih vijećnika." -/
def c28_2 : FRule Features Outcome :=
  ⟨"čl. 28 st. 2", [⟨fun f => decide (f.decision = .dismissMayor), .always⟩], Outcome.twoThirds⟩
def g28_2 : FRule Features Outcome := c28_2

def rules : List (FRule Features Outcome) :=
  [g25_1, g25_2, g23_2, g28_1, g28_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every decision of the municipal council: čl. 25 st. 1 gives the rule for its decisions. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([], "čl. 25 st. 1", "čl. 25 st. 2"),
      ([], "čl. 25 st. 2", "čl. 25 st. 1")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 25 st. 1", "čl. 25 st. 2"),
      ([], "čl. 25 st. 2", "čl. 25 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 25 st. 1", "čl. 25 st. 2"),
      ([], "čl. 25 st. 2", "čl. 25 st. 1")] := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 25 st. 1", "čl. 28 st. 2"),
      ([], "čl. 28 st. 2", "čl. 25 st. 1")] := by decide

/-- Text, a6: no two rules give different outcomes for any value. -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) = .none := by decide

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

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c25_1 : Text.g25_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c25_2 : Text.g25_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c23_2 : Text.g23_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g23_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c28_1 : Text.g28_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c28_2 : Text.g28_2.Holds a5 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g28_2.cond a5) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One decision of a municipal council in Kanton Sarajevo, by its subject. -/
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

/-- čl. 25 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c25_1 : Norm CouncilDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 25 st. 1") Text.c25_1 []

/-- čl. 25 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c25_2 : Norm CouncilDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 25 st. 2") Text.c25_2 []

/-- čl. 28 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c28_2 : Norm CouncilDecision Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 28 st. 2") Text.c28_2 []

theorem collide_c25_1_c25_2 : Collide n_c25_1 n_c25_2 ⟨.statute⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 25 st. 2 is strictly narrower than čl. 25 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c25_1_c25_2 : Settled n_c25_2 n_c25_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.rules⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c25_1_c25_2 : ¬ GenuineConflict n_c25_1 n_c25_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c25_1_c25_2)

theorem collide_c25_1_c28_2 : Collide n_c25_1 n_c28_2 ⟨.dismissMayor⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 28 st. 2 is strictly narrower than čl. 25 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c25_1_c28_2 : Settled n_c28_2 n_c25_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.statute⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c25_1_c28_2 : ¬ GenuineConflict n_c25_1 n_c28_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c25_1_c28_2)

end BihLaw.Discovery.KsLs25
