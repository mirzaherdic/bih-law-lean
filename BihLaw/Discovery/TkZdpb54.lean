import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZdpb54

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zdpb-54.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Tuzlanski kanton law on veterans' supplementary rights čl. 54: which body decides the appeal, by the body that decided in the first instance.

* act: Закон о допунским правима бранилаца и чланова њихових породица, Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst; jurisdiction `canton-tuzlanski`, rank `law`;
  version: the third consolidated text 8/26 (Cyrillic edition).
* situation: An appeal against a first-instance decision on a right of the law, by the body that made the decision.
* measures: .
* feature `first` (`service` (надлежне градске односно општинске службе), `ministry` (рјешења Министарства)): the body that decided in the first instance (čl. 53 st. 1: "рјешава у првом степену о правима из овог закона, уколико овим законом или прописом донесеним на основу овог закона није другачије утврђено").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every appeal against a first-instance decision of the municipal service or the Ministry (čl. 54 st. 1: "Жалба на првостепено рјешење може се уложити у року од 15 дана од дана пријема рјешења.").
* reading: The law names two bodies that decide in the first instance: the municipal service (čl. 53 st. 1) and the Ministry (čl. 54 st. 3). Decisions of the Government on single matters (čl. 25 st. 5, allotment of flats) are left out: the law names no appeal against them.
* not modelled (not a case): čl. 25 st. 5, "Појединачни акт о додјели стана у власништво доноси Влада Кантона.": an act of the Government, not a decision of a first-instance body of čl. 54; whether an appeal lies is left to the administrative procedure law.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZdpb54

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о допунским правима бранилаца и чланова њихових породица (Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о допунским правима бранилаца и чланова њихових породица",
    gazette := "Službene novine Tuzlanskog kantona 8/26 – treći prečišćeni tekst", article }

/-- the body that decided in the first instance (čl. 53 st. 1: "рјешава у првом степену о правима из овог закона, уколико овим законом или прописом донесеним на основу овог закона није другачије утврђено"). -/
inductive FirstInstance where
  /-- надлежне градске односно општинске службе (čl. 54 st. 2) -/
  | service
  /-- рјешења Министарства (čl. 54 st. 3) -/
  | ministry
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the body that decided in the first instance (čl. 53 st. 1: "рјешава у првом степену о правима из овог закона, уколико овим законом или прописом донесеним на основу овог закона није другачије утврђено") -/
  first : FirstInstance
  deriving DecidableEq, Repr

/-- first = service -/
def a0 : Features := ⟨.service⟩
/-- first = ministry -/
def a1 : Features := ⟨.ministry⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the body that decides the appeal. -/
inductive Outcome where
  /-- рјешава Министарство -/
  | ministryDecides
  /-- рјешава Комисија за другостепено управно рјешавање Владе Кантона -/
  | commission
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 54 st. 2, its own conditions: "По жалби, изјављеној против рјешења надлежне градске односно општинске службе, донесеног у првом степену, рјешава Министарство." -/
def c54_2 : FRule Features Outcome :=
  ⟨"čl. 54 st. 2", [⟨fun f => decide (f.first = .service), .always⟩], Outcome.ministryDecides⟩
def g54_2 : FRule Features Outcome := c54_2
/-- čl. 54 st. 3, its own conditions: "По жалби изјављеној против рјешења Министарства, донесеног у првом степену, рјешава Комисија за другостепено управно рјешавање Владе Кантона." -/
def c54_3 : FRule Features Outcome :=
  ⟨"čl. 54 st. 3", [⟨fun f => decide (f.first = .ministry), .always⟩], Outcome.commission⟩
def g54_3 : FRule Features Outcome := c54_3

def rules : List (FRule Features Outcome) :=
  [g54_2, g54_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal against a first-instance decision of the municipal service or the Ministry. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c54_2 : Text.g54_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g54_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c54_3 : Text.g54_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g54_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.TkZdpb54
