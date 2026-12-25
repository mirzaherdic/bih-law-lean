import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsOik61

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-oik-61.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Odluka o izračunavanju kapitala banaka čl. 61 st. 2 and 3: the risk weight of an exposure to an unrated institution, by original effective maturity and whether the central government of its state is rated.

* act: Одлука о израчунавању капитала банака, Službeni glasnik Republike Srpske 6/24, 70/26; jurisdiction `rs`, rank `bylaw`;
  version: 6/24 with 70/26 applied in corpus/.
* situation: An exposure to an institution without a credit assessment, by its original effective maturity in months and whether the central government of the institution's state is rated.
* measures: изворни ефективни рок до доспијећа (mjesec; čl. 61 st. 3: "изворни ефективни рок до доспијећа три мјесеца или краћи").
* feature `govRated` (yes/no): централној влади државе сједишта додијељен је рејтинг (čl. 61 st. 2: "у државама чијој централној влади није додијељен рејтинг").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: an exposure of more than three months to a borrower in a state with a rated central government takes its weight from the table left outside, so a gap search over these two rules alone would report cases the article covers.
* reading: The grid compares two conditions, and neither includes the other. The articles settle it: st. 1 (rated government) and st. 2 (unrated government) together divide every exposure of the article, so st. 3 covers nothing that is not also under one of them. Unless st. 3 prevails it never applies; it is the special rule for short terms (MH-1446). A reading, not proved in Lean.
* not modelled (unsupported): čl. 61 st. 1, "у складу са Табелом 5": the weight is read from a table by the credit quality step of the central government; it meets st. 3 as st. 2 does and is settled in the same way.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsOik61

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Одлука о израчунавању капитала банака (Službeni glasnik Republike Srpske 6/24, 70/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw, act := "Одлука о израчунавању капитала банака",
    gazette := "Službeni glasnik Republike Srpske 6/24, 70/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- централној влади државе сједишта додијељен је рејтинг (čl. 61 st. 2: "у државама чијој централној влади није додијељен рејтинг") -/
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

def measures : List Measure := [{ name := "изворни ефективни рок до доспијећа", unit := "mjesec" }]

/-- čl. 61 st. 2, its own conditions: "За изложености према институцијама којима није додијељен рејтинг, а које имају сједиште у државама чијој централној влади није додијељен рејтинг, пондер ризика је 100%." -/
def c61_2 : FRule Features Outcome :=
  ⟨"čl. 61 st. 2", [⟨fun f => decide (f.govRated = false), .always⟩], Outcome.p100⟩
def g61_2 : FRule Features Outcome := c61_2
/-- čl. 61 st. 3, its own conditions: "За изложености према институцијама којима није додијељен рејтинг, а чији је изворни ефективни рок до доспијећа три мјесеца или краћи, пондер ризика је 20%." -/
def c61_3 : FRule Features Outcome :=
  ⟨"čl. 61 st. 3", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "mjesec"))⟩], Outcome.p20⟩
def g61_3 : FRule Features Outcome := c61_3

def rules : List (FRule Features Outcome) :=
  [g61_2, g61_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 61 st. 2", "čl. 61 st. 3"),
      ([0], "čl. 61 st. 3", "čl. 61 st. 2")] := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

theorem text_reach_c61_2 : Text.g61_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c61_3 : Text.g61_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g61_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An exposure to an institution without a credit assessment, by its original effective maturity in months and whether the central government of the institution's state is rated. -/
structure UnratedInstitution where
  /-- централној влади државе сједишта додијељен је рејтинг -/
  govRated : Bool
  /-- изворни ефективни рок до доспијећа, in mjesec -/
  maturity : Nat
  deriving DecidableEq, Repr

/-- The measures of a `UnratedInstitution`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading UnratedInstitution where
  measures := Text.measures
  read s _ := s.maturity
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `UnratedInstitution`. -/
def feat (s : UnratedInstitution) : Features := ⟨s.govRated⟩

/-- čl. 61 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c61_2 : Norm UnratedInstitution Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 61 st. 2") Text.c61_2 []

/-- čl. 61 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c61_3 : Norm UnratedInstitution Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 61 st. 3") Text.c61_3 []

theorem collide_c61_2_c61_3 : Collide n_c61_2 n_c61_3 ⟨false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 61 st. 2 only, one under čl. 61 st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c61_2_c61_3 : GenuineConflictAt n_c61_2 n_c61_3 ⟨false, 0⟩ :=
  ⟨collide_c61_2_c61_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 4⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsOik61
