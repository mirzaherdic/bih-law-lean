import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkLs18

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-ls-18.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZDK law on local self-government čl. 18: the majority a decision of the municipal council needs.

* act: Zakon o lokalnoj samoupravi, Službene novine Zeničko-dobojskog kantona 13/98, 8/00, 2/05; jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: 13/98 with 8/00 and 2/05 applied in corpus/ (no official consolidated text).
* situation: One decision of a municipal council in Zeničko-dobojski kanton, by its subject.
* measures: .
* feature `decision` (`statute` (Statut), `other` (odluke)): the subject of the decision (čl. 18 st. 2: "Statut općine donosi se dvotrećinskom većinom glasova izabranih općinskih vijećnika.").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every decision of the municipal council: čl. 18 st. 1 gives the rule for its decisions (čl. 18 st. 1: "Općinsko vijeće donosi odluke većinom glasova općinskih vijećnika.").
* reading: čl. 18 st. 1 is written without a condition, so it collides with čl. 18 st. 2; st. 2 is narrower and lex specialis decides.
* reading: The two majorities are read as the least majority the decision needs, of which there is one. Whether the majority of st. 1 is counted from all elected councillors or from those present is left open by the text and does not matter here.
* reading: The text is read as printed. If st. 1 meant only those present, čl. 18 st. 1 of the FBiH law 49/06 (a majority of all councillors for the budget) ended it for the budget on 7. 9. 2006 (49/06 čl. 58 st. 4).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkLs18

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o lokalnoj samoupravi (Službene novine Zeničko-dobojskog kantona 13/98, 8/00, 2/05). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o lokalnoj samoupravi",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/98, 8/00, 2/05", article }

/-- the subject of the decision (čl. 18 st. 2: "Statut općine donosi se dvotrećinskom većinom glasova izabranih općinskih vijećnika."). -/
inductive DecisionKind where
  /-- Statut (čl. 18 st. 2) -/
  | statute
  /-- odluke (čl. 18 st. 1) -/
  | other
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the subject of the decision (čl. 18 st. 2: "Statut općine donosi se dvotrećinskom većinom glasova izabranih općinskih vijećnika.") -/
  decision : DecisionKind
  deriving DecidableEq, Repr

/-- decision = statute -/
def a0 : Features := ⟨.statute⟩
/-- decision = other -/
def a1 : Features := ⟨.other⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the majority of the councillors. -/
inductive Outcome where
  /-- većinom glasova općinskih vijećnika -/
  | simple
  /-- dvotrećinsk -/
  | twoThirds
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 18 st. 1, its own conditions: "Općinsko vijeće donosi odluke većinom glasova općinskih vijećnika." -/
def c18_1 : FRule Features Outcome :=
  ⟨"čl. 18 st. 1", [⟨fun _ => true, .always⟩], Outcome.simple⟩
def g18_1 : FRule Features Outcome := c18_1
/-- čl. 18 st. 2, its own conditions: "Statut općine donosi se dvotrećinskom većinom glasova izabranih općinskih vijećnika." -/
def c18_2 : FRule Features Outcome :=
  ⟨"čl. 18 st. 2", [⟨fun f => decide (f.decision = .statute), .always⟩], Outcome.twoThirds⟩
def g18_2 : FRule Features Outcome := c18_2

def rules : List (FRule Features Outcome) :=
  [g18_1, g18_2]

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

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c18_1 : Text.g18_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c18_2 : Text.g18_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g18_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One decision of a municipal council in Zeničko-dobojski kanton, by its subject. -/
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

theorem collide_c18_1_c18_2 : Collide n_c18_1 n_c18_2 ⟨.statute⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 18 st. 2 is strictly narrower than čl. 18 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c18_1_c18_2 : Settled n_c18_2 n_c18_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.other⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c18_1_c18_2 : ¬ GenuineConflict n_c18_1 n_c18_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c18_1_c18_2)

end BihLaw.Discovery.ZdkLs18
