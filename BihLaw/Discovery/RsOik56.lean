import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsOik56

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-oik-56.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Odluka o izračunavanju kapitala banaka čl. 56 st. 2 and 5: the risk weight of an exposure to a public-sector entity, by initial maturity and whether the central government of its state is rated.

* act: Одлука о израчунавању капитала банака, Službeni glasnik Republike Srpske 6/24, 70/26; jurisdiction `rs`, rank `bylaw`;
  version: 6/24 with 70/26 applied in corpus/.
* situation: An exposure to an unrated public-sector entity other than the Guarantee Fund of st. 3, by its initial maturity in months and whether the central government of the entity's state is rated.
* measures: иницијални рок доспијећа (mjesec; čl. 56 st. 5: "са иницијалним роком доспијећа од три мјесеца или мање").
* feature `govRated` (yes/no): централној влади државе сједишта додијељен је рејтинг (čl. 56 st. 2: "у државама чијим централним владама није додијељен рејтинг").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: an exposure of more than three months to a borrower in a state with a rated central government takes its weight from the table left outside, so a gap search over these two rules alone would report cases the article covers.
* reading: The grid compares two conditions, and neither includes the other. The articles settle it: st. 1 (unrated entity, rated government), st. 2 (unrated government) and st. 4 (rated entity) together divide every exposure of the article, so st. 5 covers nothing that is not also under one of them. Unless st. 5 prevails it never applies; it is the special rule for short terms (MH-1446). A reading, not proved in Lean.
* not modelled (unsupported): čl. 56 st. 1, "додјељује се у складу са Табелом 2. пондер ризика": the weight is read from a table by the credit quality step of the central government; it meets st. 5 as st. 2 does and is settled in the same way.
* not modelled (not a case): čl. 56 st. 3, "Изузетно од ст. 1. и 2. овог члана": an express exception from st. 1 and 2 for the Guarantee Fund, for initial maturity over three months, which st. 5 does not reach.
* not modelled (unsupported): čl. 56 st. 4, "третирају се у складу са чланом 60. ове одлуке": the weight of a rated entity is given by reference to another article; its second sentence excludes the short-term treatment of čl. 59 and 60, not that of st. 5.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsOik56

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Одлука о израчунавању капитала банака (Službeni glasnik Republike Srpske 6/24, 70/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о израчунавању капитала банака",
    gazette := "Službeni glasnik Republike Srpske 6/24, 70/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- централној влади државе сједишта додијељен је рејтинг (čl. 56 st. 2: "у државама чијим централним владама није додијељен рејтинг") -/
  govRated : Bool
  deriving DecidableEq, Repr

/-- govRated = false -/
def a0 : Features := ⟨false⟩
/-- govRated = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the risk weight of the exposure. -/
inductive Outcome where
  /-- 100% -/
  | p100
  /-- 20% -/
  | p20
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "иницијални рок доспијећа", unit := "mjesec" }]

/-- čl. 56 st. 2, its own conditions: "Пондер ризика за изложености према субјектима јавног сектора који имају сједиште у државама чијим централним владама није додијељен рејтинг износи 100%." -/
def c56_2 : FRule Features Outcome :=
  ⟨"čl. 56 st. 2", [⟨fun f => decide (f.govRated = false), .always⟩], Outcome.p100⟩
def g56_2 : FRule Features Outcome := c56_2
/-- čl. 56 st. 5, its own conditions: "За изложености према субјектима јавног сектора са иницијалним роком доспијећа од три мјесеца или мање пондер ризика је 20%." -/
def c56_5 : FRule Features Outcome :=
  ⟨"čl. 56 st. 5", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "mjesec"))⟩], Outcome.p20⟩
def g56_5 : FRule Features Outcome := c56_5

def rules : List (FRule Features Outcome) :=
  [g56_2, g56_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 56 st. 2", "čl. 56 st. 5"),
      ([0], "čl. 56 st. 5", "čl. 56 st. 2")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

theorem text_reach_c56_2 : Text.g56_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g56_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c56_5 : Text.g56_5.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g56_5.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An exposure to an unrated public-sector entity other than the Guarantee Fund of st. 3, by its initial maturity in months and whether the central government of the entity's state is rated. -/
structure PublicSectorExposure where
  /-- централној влади државе сједишта додијељен је рејтинг -/
  govRated : Bool
  /-- иницијални рок доспијећа, in mjesec -/
  maturity : Nat
  deriving DecidableEq, Repr

/-- The measures of a `PublicSectorExposure`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading PublicSectorExposure where
  measures := Text.measures
  read s _ := s.maturity
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `PublicSectorExposure`. -/
def feat (s : PublicSectorExposure) : Features := ⟨s.govRated⟩

/-- čl. 56 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c56_2 : Norm PublicSectorExposure Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 56 st. 2") Text.c56_2 []

/-- čl. 56 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c56_5 : Norm PublicSectorExposure Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 56 st. 5") Text.c56_5 []

theorem collide_c56_2_c56_5 : Collide n_c56_2 n_c56_5 ⟨false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 56 st. 2 only, one under čl. 56 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c56_2_c56_5 : GenuineConflictAt n_c56_2 n_c56_5 ⟨false, 0⟩ :=
  ⟨collide_c56_2_c56_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 4⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsOik56
