import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZupSzz16Dijete

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zup-szz-16-dijete.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Posavina law on social protection čl. 16 st. 2: the share of the base for a child in a family, by age.

* act: Zakon o socijalnoj zaštiti, Narodne novine Županije Posavske 5/04, 7/09, 13/19, 18/25; jurisdiction `canton-posavski`, rank `law`;
  version: the text in force after 18/25, as read in corpus/.
* situation: A child under 18 in a family that claims maintenance help, by age in years.
* measures: age in years (godina; čl. 16 st. 2: "dijete od 7 do 15 godina 90 % osnovice").
* gap domain: every child up to 18 in a family (čl. 16 st. 2: "- dijete od 15 do 18 godina").
* reading: The bands are read with both ends in, as their words 'do' and 'od' say; the grid point 7 (or 15) is the child of exactly that age.
* reading: The share for an adult (row 1) is not an age band and is left out.
* not modelled (unsupported): čl. 16 st. 2, "odnosno do navršenih 27 godina ako se redovito školuje": an extension of the last band for pupils and students; it gives the same share as the band and meets no other child's band.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZupSzz16Dijete

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o socijalnoj zaštiti (Narodne novine Županije Posavske 5/04, 7/09, 13/19, 18/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o socijalnoj zaštiti",
    gazette := "Narodne novine Županije Posavske 5/04, 7/09, 13/19, 18/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the share of the base. -/
inductive Outcome where
  /-- 80 % osnovice -/
  | p80
  /-- 90 % osnovice -/
  | p90
  /-- 100 % osnovice -/
  | p100
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "age in years", unit := "godina" }]

/-- čl. 16 st. 2 row 2, its own conditions: "- dijete do 7 godine 80 % osnovice" -/
def c16_2_r2 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 2", [⟨fun _ => true, (.atom (.cmp 0 .le 7 "godina"))⟩], Outcome.p80⟩
def g16_2_r2 : FRule Features Outcome := c16_2_r2
/-- čl. 16 st. 2 row 3, its own conditions: "- dijete od 7 do 15 godina 90 % osnovice" -/
def c16_2_r3 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 7 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.p90⟩
def g16_2_r3 : FRule Features Outcome := c16_2_r3
/-- čl. 16 st. 2 row 4, its own conditions: "- dijete od 15 do 18 godina, odnosno do navršenih 27 godina ako se redovito školuje, 100 % osnovice" -/
def c16_2_r4 : FRule Features Outcome :=
  ⟨"čl. 16 st. 2 row 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 18 "godina")))⟩], Outcome.p100⟩
def g16_2_r4 : FRule Features Outcome := c16_2_r4

def rules : List (FRule Features Outcome) :=
  [g16_2_r2, g16_2_r3, g16_2_r4]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every child up to 18 in a family. -/
def domain : Condition := (.atom (.cmp 0 .le 18 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([7], "čl. 16 st. 2 row 2", "čl. 16 st. 2 row 3"),
      ([7], "čl. 16 st. 2 row 3", "čl. 16 st. 2 row 2"),
      ([15], "čl. 16 st. 2 row 3", "čl. 16 st. 2 row 4"),
      ([15], "čl. 16 st. 2 row 4", "čl. 16 st. 2 row 3")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c16_2_r2 : Text.g16_2_r2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r3 : Text.g16_2_r3.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r3.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

theorem text_reach_c16_2_r4 : Text.g16_2_r4.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16_2_r4.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A child under 18 in a family that claims maintenance help, by age in years. -/
structure ChildAge where
  /-- age in years, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `ChildAge`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ChildAge where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `ChildAge`. -/
def feat (s : ChildAge) : Features := ⟨⟩

/-- čl. 16 st. 2 row 2, a duty with no exception written elsewhere. -/
abbrev n_c16_2_r2 : Norm ChildAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 2 row 2") Text.c16_2_r2 []

/-- čl. 16 st. 2 row 3, a duty with no exception written elsewhere. -/
abbrev n_c16_2_r3 : Norm ChildAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 2 row 3") Text.c16_2_r3 []

/-- čl. 16 st. 2 row 4, a duty with no exception written elsewhere. -/
abbrev n_c16_2_r4 : Norm ChildAge Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16 st. 2 row 4") Text.c16_2_r4 []

theorem collide_c16_2_r2_c16_2_r3 : Collide n_c16_2_r2 n_c16_2_r3 ⟨7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 16 st. 2 row 2 only, one under čl. 16 st. 2 row 3 only): no
priority rule settles the collision. -/
theorem genuine_c16_2_r2_c16_2_r3 : GenuineConflictAt n_c16_2_r2 n_c16_2_r3 ⟨7⟩ :=
  ⟨collide_c16_2_r2_c16_2_r3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c16_2_r3_c16_2_r4 : Collide n_c16_2_r3 n_c16_2_r4 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 16 st. 2 row 3 only, one under čl. 16 st. 2 row 4 only): no
priority rule settles the collision. -/
theorem genuine_c16_2_r3_c16_2_r4 : GenuineConflictAt n_c16_2_r3 n_c16_2_r4 ⟨15⟩ :=
  ⟨collide_c16_2_r3_c16_2_r4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZupSzz16Dijete
