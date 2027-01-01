import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZkp153

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zkp-153.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH ZKP čl. 153 st. 1 and 2: the longest time before the police bring an arrested person to the prosecutor, by the kind of offence.

* act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine, Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20; jurisdiction `fbih`, rank `law`;
  version: 35/03 with the amendments to 74/20 applied (not an official consolidated text).
* situation: A person deprived of liberty by the police, by the kind of offence of which the person is suspected.
* measures: .
* feature `terror` (yes/no): an offence of terrorism (čl. 153 st. 2: "krivičnim djelima terorizma").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every person deprived of liberty by the police (čl. 153 st. 1: "policijski organ dužan takvu osobu bez odlaganja, a najkasnije u roku od 24 sata").
* exception read: čl. 153 st. 1 does not apply where terror = true (čl. 153 st. 2: "Izuzetno od stava (1) ovog člana"): st. 2 names itself the exception to st. 1 for offences of terrorism
* reading: Each limit is a latest time ('najkasnije'), so different limits can be met together by keeping the shorter one. A raw collision is therefore reread against that reading before it is called a conflict.
* not modelled (unsupported): čl. 153 st. 5, "u roku od 24 sata": the prosecutor's own time limit after the person is brought in, a later step for another addressee.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZkp153

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o krivičnom postupku Federacije Bosne i Hercegovine (Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- an offence of terrorism (čl. 153 st. 2: "krivičnim djelima terorizma") -/
  terror : Bool
  deriving DecidableEq, Repr

/-- terror = false -/
def a0 : Features := ⟨false⟩
/-- terror = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the latest time for bringing the person to the prosecutor. -/
inductive Outcome where
  /-- u roku od 24 sata -/
  | h24
  /-- u roku od 72 sata -/
  | h72
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 153 st. 1, its own conditions: "policijski organ dužan takvu osobu bez odlaganja, a najkasnije u roku od 24 sata" -/
def c153_1 : FRule Features Outcome :=
  ⟨"čl. 153 st. 1", [⟨fun _ => true, .always⟩], Outcome.h24⟩
/-- čl. 153 st. 1 as the grid takes it, minus its exceptions (čl. 153 st. 2: "Izuzetno od stava (1) ovog člana"). -/
def g153_1 : FRule Features Outcome := c153_1.minus [(fun f => decide (f.terror = true))]
/-- čl. 153 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, kada se radi o krivičnim djelima terorizma osoba se mora sprovesti tužitelju najkasnije u roku od 72 sata." -/
def c153_2 : FRule Features Outcome :=
  ⟨"čl. 153 st. 2", [⟨fun f => decide (f.terror = true), .always⟩], Outcome.h72⟩
def g153_2 : FRule Features Outcome := c153_2

def rules : List (FRule Features Outcome) :=
  [g153_1, g153_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every person deprived of liberty by the police. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 153 st. 1, its own conditions: "policijski organ dužan takvu osobu bez odlaganja, a najkasnije u roku od 24 sata" -/
def c153_1 : FRule Features Outcome :=
  ⟨"čl. 153 st. 1", [⟨fun _ => true, .always⟩], Outcome.h24⟩
def g153_1 : FRule Features Outcome := c153_1
/-- čl. 153 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, kada se radi o krivičnim djelima terorizma osoba se mora sprovesti tužitelju najkasnije u roku od 72 sata." -/
def c153_2 : FRule Features Outcome :=
  ⟨"čl. 153 st. 2", [⟨fun f => decide (f.terror = true), .always⟩], Outcome.h72⟩
def g153_2 : FRule Features Outcome := c153_2

def rules : List (FRule Features Outcome) :=
  [g153_1, g153_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every person deprived of liberty by the police. -/
def domain : Condition := .always

end Noexc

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

theorem text_reach_c153_1 : Text.g153_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g153_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c153_2 : Text.g153_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g153_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 153 st. 1", "čl. 153 st. 2"),
      ([], "čl. 153 st. 2", "čl. 153 st. 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c153_1 : Noexc.g153_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g153_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c153_2 : Noexc.g153_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g153_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person deprived of liberty by the police, by the kind of offence of which the person is suspected. -/
structure Arrest153 where
  /-- an offence of terrorism -/
  terror : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Arrest153`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Arrest153 where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Arrest153`. -/
def feat (s : Arrest153) : Features := ⟨s.terror⟩

/-- čl. 153 st. 1, a duty with its exceptions čl. 153 st. 2. -/
abbrev n_c153_1 : Norm Arrest153 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 153 st. 1") Text.c153_1 [(src "čl. 153 st. 2", fun f => decide (f.terror = true))]

/-- čl. 153 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c153_2 : Norm Arrest153 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 153 st. 2") Text.c153_2 []

/-- Without the exceptions čl. 153 st. 1 and čl. 153 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c153_1_c153_2 : ∀ s, ¬ Collide n_c153_1 n_c153_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihZkp153
