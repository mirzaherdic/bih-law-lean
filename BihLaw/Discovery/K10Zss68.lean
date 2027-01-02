import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Zss68

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-zss-68.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 social protection law čl. 68 st. 1, 2 and čl. 69 st. 1: the school through which a child is trained for life and work, by age and by finished primary education.

* act: Zakon o socijalnoj skrbi, Narodne novine Hercegbosanske županije 5/98, 6/23; jurisdiction `canton-10`, rank `law`;
  version: Narodne novine Hercegbosanske županije 5/98, 6/23, as read in corpus/.
* situation: A child hindered in development who is to be trained for independent life and work, by completed years of age and by whether primary education is finished.
* measures: navršene godine života (godina; čl. 68 st. 1: "do navršenih 15 godina života").
* feature `finishedPrimary` (yes/no): završeno osnovno obrazovanje (čl. 69 st. 1: "daje dijete završilo osnovno obrazovanje").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: The act does not say that every child has one of the two outcomes..
* reading: 'Do navršenih 15 godina' is taken as at most 15, as the tool reads 'do'; if the limit is the birthday itself the two rules do not meet at 15.
* reading: 'Odnosno 18 godina' in čl. 69 st. 1 is the age of the children of čl. 68 st. 2, who finish primary school later; the lower age, 15, is used.
* reading: 'Daje dijete' is the gazette's slip for 'da je dijete'.
* not modelled (unsupported): čl. 69 st. 1, "da postoji vjerojatnost da se osposobljavanje djeteta može postići u trajanju od četiri godine": The likelihood of training within four years is a forecast by the professional commission, an open term..

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Zss68

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o socijalnoj skrbi (Narodne novine Hercegbosanske županije 5/98, 6/23). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- završeno osnovno obrazovanje (čl. 69 st. 1: "daje dijete završilo osnovno obrazovanje") -/
  finishedPrimary : Bool
  deriving DecidableEq, Repr

/-- finishedPrimary = false -/
def a0 : Features := ⟨false⟩
/-- finishedPrimary = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the school through which the right is exercised. -/
inductive Outcome where
  /-- osnovno školovanje -/
  | primary
  /-- srednje škole -/
  | secondary
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "navršene godine života", unit := "godina" }]

/-- čl. 68 st. 1, its own conditions: "do navršenih 15 godina života kroz osnovno školovanje u redovnim školama" -/
def c68_1 : FRule Features Outcome :=
  ⟨"čl. 68 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 15 "godina"))⟩], Outcome.primary⟩
def g68_1 : FRule Features Outcome := c68_1
/-- čl. 68 st. 2, its own conditions: "do navršenih 18 godina života ukoliko zbog fizičkih ili psihičkih smetnji nisu bila u stanju završiti osnovno školovanje" -/
def c68_2 : FRule Features Outcome :=
  ⟨"čl. 68 st. 2", [⟨fun f => decide (f.finishedPrimary = false), (.atom (.cmp 0 .le 18 "godina"))⟩], Outcome.primary⟩
def g68_2 : FRule Features Outcome := c68_2
/-- čl. 69 st. 1, its own conditions: "sa navršenih 15 godina, odnosno 18 godina života ostvaruju pravo na školovanje i osposobljavanje za samostalni život i rad kroz redovne srednje škole ili srednje škole specijalnog tipa koje mogu imati internatski smještaj, ako su ispunjeni slijedeći uvjeti:
- daje dijete završilo osnovno obrazovanje" -/
def c69_1 : FRule Features Outcome :=
  ⟨"čl. 69 st. 1", [⟨fun f => decide (f.finishedPrimary = true), (.atom (.cmp 0 .ge 15 "godina"))⟩], Outcome.secondary⟩
def g69_1 : FRule Features Outcome := c69_1

def rules : List (FRule Features Outcome) :=
  [g68_1, g68_2, g69_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([15], "čl. 68 st. 1", "čl. 69 st. 1"),
      ([15], "čl. 69 st. 1", "čl. 68 st. 1")] := by decide

theorem text_reach_c68_1 : Text.g68_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g68_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c68_2 : Text.g68_2.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g68_2.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c69_1 : Text.g69_1.Holds a1 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g69_1.cond a1) = .found [[15]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A child hindered in development who is to be trained for independent life and work, by completed years of age and by whether primary education is finished. -/
structure TrainingChild where
  /-- završeno osnovno obrazovanje -/
  finishedPrimary : Bool
  /-- navršene godine života, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `TrainingChild`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading TrainingChild where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `TrainingChild`. -/
def feat (s : TrainingChild) : Features := ⟨s.finishedPrimary⟩

/-- čl. 68 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c68_1 : Norm TrainingChild Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 68 st. 1") Text.c68_1 []

/-- čl. 69 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c69_1 : Norm TrainingChild Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 69 st. 1") Text.c69_1 []

theorem collide_c68_1_c69_1 : Collide n_c68_1 n_c69_1 ⟨true, 15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 68 st. 1 only, one under čl. 69 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c68_1_c69_1 : GenuineConflictAt n_c68_1 n_c69_1 ⟨true, 15⟩ :=
  ⟨collide_c68_1_c69_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.K10Zss68
