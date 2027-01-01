import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZkp139

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zkp-139.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

state ZKP čl. 139 st. 1 and 2: the longest time before the police bring an arrested person to the prosecutor, by the kind of offence.

* act: Zakon o krivičnom postupku Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18; jurisdiction `state`, rank `law`;
  version: 3/03 with the amendments to 65/18 (unofficial consolidated text).
* situation: A person deprived of liberty by the police, by the kind of offence of which the person is suspected.
* measures: .
* feature `terror` (yes/no): an offence of terrorism (čl. 139 st. 2: "krivičnim djelima terorizma").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every person deprived of liberty by the police (čl. 139 st. 1: "policijski organ dužan da takvo lice bez odgađanja, a najkasnije u roku od 24 sata").
* exception read: čl. 139 st. 1 does not apply where terror = true (čl. 139 st. 2: "Izuzetno od stava (1) ovog člana"): st. 2 names itself the exception to st. 1 for offences of terrorism
* reading: Each limit is a latest time ('najkasnije'), so different limits can be met together by keeping the shorter one. A raw collision is therefore reread against that reading before it is called a conflict.
* not modelled (unsupported): čl. 139 st. 5, "u roku od 24 sata": the prosecutor's own time limit after the person is brought in, a later step for another addressee.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZkp139

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o krivičnom postupku Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o krivičnom postupku Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- an offence of terrorism (čl. 139 st. 2: "krivičnim djelima terorizma") -/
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

/-- čl. 139 st. 1, its own conditions: "policijski organ dužan da takvo lice bez odgađanja, a najkasnije u roku od 24 sata" -/
def c139_1 : FRule Features Outcome :=
  ⟨"čl. 139 st. 1", [⟨fun _ => true, .always⟩], Outcome.h24⟩
/-- čl. 139 st. 1 as the grid takes it, minus its exceptions (čl. 139 st. 2: "Izuzetno od stava (1) ovog člana"). -/
def g139_1 : FRule Features Outcome := c139_1.minus [(fun f => decide (f.terror = true))]
/-- čl. 139 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, kada se radi o krivičnim djelima terorizma, lice se mora sprovesti tužiocu najkasnije u roku od 72 sata." -/
def c139_2 : FRule Features Outcome :=
  ⟨"čl. 139 st. 2", [⟨fun f => decide (f.terror = true), .always⟩], Outcome.h72⟩
def g139_2 : FRule Features Outcome := c139_2

def rules : List (FRule Features Outcome) :=
  [g139_1, g139_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every person deprived of liberty by the police. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 139 st. 1, its own conditions: "policijski organ dužan da takvo lice bez odgađanja, a najkasnije u roku od 24 sata" -/
def c139_1 : FRule Features Outcome :=
  ⟨"čl. 139 st. 1", [⟨fun _ => true, .always⟩], Outcome.h24⟩
def g139_1 : FRule Features Outcome := c139_1
/-- čl. 139 st. 2, its own conditions: "Izuzetno od stava (1) ovog člana, kada se radi o krivičnim djelima terorizma, lice se mora sprovesti tužiocu najkasnije u roku od 72 sata." -/
def c139_2 : FRule Features Outcome :=
  ⟨"čl. 139 st. 2", [⟨fun f => decide (f.terror = true), .always⟩], Outcome.h72⟩
def g139_2 : FRule Features Outcome := c139_2

def rules : List (FRule Features Outcome) :=
  [g139_1, g139_2]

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

theorem text_reach_c139_1 : Text.g139_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g139_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c139_2 : Text.g139_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g139_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 139 st. 1", "čl. 139 st. 2"),
      ([], "čl. 139 st. 2", "čl. 139 st. 1")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c139_1 : Noexc.g139_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g139_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c139_2 : Noexc.g139_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g139_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A person deprived of liberty by the police, by the kind of offence of which the person is suspected. -/
structure Arrest139 where
  /-- an offence of terrorism -/
  terror : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Arrest139`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Arrest139 where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Arrest139`. -/
def feat (s : Arrest139) : Features := ⟨s.terror⟩

/-- čl. 139 st. 1, a duty with its exceptions čl. 139 st. 2. -/
abbrev n_c139_1 : Norm Arrest139 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 139 st. 1") Text.c139_1 [(src "čl. 139 st. 2", fun f => decide (f.terror = true))]

/-- čl. 139 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c139_2 : Norm Arrest139 Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 139 st. 2") Text.c139_2 []

/-- Without the exceptions čl. 139 st. 1 and čl. 139 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c139_1_c139_2 : ∀ s, ¬ Collide n_c139_1 n_c139_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.BihZkp139
