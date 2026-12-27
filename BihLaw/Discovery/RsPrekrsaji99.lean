import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsPrekrsaji99

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-prekrsaji-99.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o prekršajima čl. 99 st. 1: limitation period for starting and conducting misdemeanour proceedings, by the fine or the prison term prescribed.

* act: Zakon o prekršajima Republike Srpske, Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23; jurisdiction `rs`, rank `law`;
  version: 63/14; čl. 99 st. 1 never amended (110/16 replaced only st. 2); not an official consolidated text.
* situation: A misdemeanour, by the fine and the prison term prescribed for it; both may be prescribed (čl. 39 st. 1).
* measures: propisana novčana kazna (KM; čl. 99 st. 1 tač. 1: "novčana kazna do 3.000 KM"); propisana kazna zatvora (dan; čl. 99 st. 1 tač. 1: "kazna zatvora u trajanju do 15 dana").
* feature `hasFine` (yes/no): propisana je novčana kazna (čl. 39 st. 1: "Za prekršaj se može propisati kazna zatvora ili novčana kazna").
* feature `hasPrison` (yes/no): propisana je kazna zatvora (čl. 39 st. 1: "Za prekršaj se može propisati kazna zatvora ili novčana kazna").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every misdemeanour, whatever is prescribed for it (čl. 99 st. 1: "Prekršajni postupak ne može se pokrenuti ni voditi:").
* reading: Amounts in whole KM and days; 'do' inclusive, 'veća od' and 'dužem od' strict.
* reading: For a penalty prescribed as a range the measure is read as its upper end.
* reading: A case with neither fine nor prison has no penalty to measure; čl. 38 and 39 leave no such misdemeanour, so a gap reported there is not one.
* reading: The longer periods another law may set (st. 2) are not modelled.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsPrekrsaji99

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima Republike Srpske (Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o prekršajima Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- propisana je novčana kazna (čl. 39 st. 1: "Za prekršaj se može propisati kazna zatvora ili novčana kazna") -/
  hasFine : Bool
  /-- propisana je kazna zatvora (čl. 39 st. 1: "Za prekršaj se može propisati kazna zatvora ili novčana kazna") -/
  hasPrison : Bool
  deriving DecidableEq, Repr

/-- hasFine = false, hasPrison = false -/
def a0 : Features := ⟨false, false⟩
/-- hasFine = false, hasPrison = true -/
def a1 : Features := ⟨false, true⟩
/-- hasFine = true, hasPrison = false -/
def a2 : Features := ⟨true, false⟩
/-- hasFine = true, hasPrison = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the time after which proceedings can no longer be started or conducted. -/
inductive Outcome where
  /-- godinu dana -/
  | jedna
  /-- dvije godine -/
  | dvije
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "propisana novčana kazna", unit := "KM" }, { name := "propisana kazna zatvora", unit := "dan" }]

/-- čl. 99 st. 1 tač. 1, its own conditions: "za prekršaje za koje je propisana novčana kazna do 3.000 KM ili kazna zatvora u trajanju do 15 dana, kada protekne godinu dana od dana kada je prekršaj izvršen" | "za prekršaje za koje je propisana novčana kazna do 3.000 KM ili kazna zatvora u trajanju do 15 dana, kada protekne godinu dana od dana kada je prekršaj izvršen" -/
def c99_1_1 : FRule Features Outcome :=
  ⟨"čl. 99 st. 1 tač. 1", [⟨fun f => decide (f.hasFine = true), (.atom (.cmp 0 .le 3000 "KM"))⟩, ⟨fun f => decide (f.hasPrison = true), (.atom (.cmp 1 .le 15 "dan"))⟩], Outcome.jedna⟩
def g99_1_1 : FRule Features Outcome := c99_1_1
/-- čl. 99 st. 1 tač. 2, its own conditions: "za prekršaje za koje je propisana novčana kazna veća od 3.000 KM ili kazna zatvora u trajanju dužem od 15 dana, kada proteknu dvije godine od dana kada je prekršaj izvršen" | "za prekršaje za koje je propisana novčana kazna veća od 3.000 KM ili kazna zatvora u trajanju dužem od 15 dana, kada proteknu dvije godine od dana kada je prekršaj izvršen" -/
def c99_1_2 : FRule Features Outcome :=
  ⟨"čl. 99 st. 1 tač. 2", [⟨fun f => decide (f.hasFine = true), (.atom (.cmp 0 .gt 3000 "KM"))⟩, ⟨fun f => decide (f.hasPrison = true), (.atom (.cmp 1 .gt 15 "dan"))⟩], Outcome.dvije⟩
def g99_1_2 : FRule Features Outcome := c99_1_2

def rules : List (FRule Features Outcome) :=
  [g99_1_1, g99_1_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every misdemeanour, whatever is prescribed for it. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0, 16], "čl. 99 st. 1 tač. 1", "čl. 99 st. 1 tač. 2"),
      ([0, 16], "čl. 99 st. 1 tač. 2", "čl. 99 st. 1 tač. 1"),
      ([3001, 0], "čl. 99 st. 1 tač. 1", "čl. 99 st. 1 tač. 2"),
      ([3001, 0], "čl. 99 st. 1 tač. 2", "čl. 99 st. 1 tač. 1")] := by decide

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[0, 0]] := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

theorem text_reach_c99_1_1 : Text.g99_1_1.Holds a1 (Logic.vecFun [0, 0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g99_1_1.cond a1) = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c99_1_2 : Text.g99_1_2.Holds a1 (Logic.vecFun [0, 16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g99_1_2.cond a1) = .found [[0, 16]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A misdemeanour, by the fine and the prison term prescribed for it; both may be prescribed (čl. 39 st. 1). -/
structure Misdemeanour where
  /-- propisana je novčana kazna -/
  hasFine : Bool
  /-- propisana je kazna zatvora -/
  hasPrison : Bool
  /-- propisana novčana kazna, in KM -/
  fine : Nat
  /-- propisana kazna zatvora, in dan -/
  prison : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Misdemeanour`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Misdemeanour where
  measures := Text.measures
  read s i := if i = 0 then s.fine else s.prison
  build x := ⟨false, false, x 0, x 1⟩
  read_build x i hi := by
    have : i = 0 ∨ i = 1 := by simp [Text.measures] at hi; omega
    rcases this with rfl | rfl <;> rfl

/-- The features of a `Misdemeanour`. -/
def feat (s : Misdemeanour) : Features := ⟨s.hasFine, s.hasPrison⟩

/-- čl. 99 st. 1 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c99_1_1 : Norm Misdemeanour Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 99 st. 1 tač. 1") Text.c99_1_1 []

/-- čl. 99 st. 1 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c99_1_2 : Norm Misdemeanour Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 99 st. 1 tač. 2") Text.c99_1_2 []

theorem collide_c99_1_1_c99_1_2 : Collide n_c99_1_1 n_c99_1_2 ⟨true, true, 0, 16⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 99 st. 1 tač. 1 only, one under čl. 99 st. 1 tač. 2 only): no
priority rule settles the collision. -/
theorem genuine_c99_1_1_c99_1_2 : GenuineConflictAt n_c99_1_1 n_c99_1_2 ⟨true, true, 0, 16⟩ :=
  ⟨collide_c99_1_1_c99_1_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, 0, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0, 16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsPrekrsaji99
