import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpZpbpp20

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-zpbpp-20.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Županija Posavska law on free legal aid čl. 20 st. 1, čl. 22: whether the user repays the cost of the aid.

* act: Zakon o pružanju besplatne pravne pomoći, Narodne novine Županije Posavske 6/20; jurisdiction `canton-posavski`, rank `law`;
  version: as published in 6/20; no amending act found.
* situation: A user of approved free legal aid, by whether the user's means have improved enough to repay and whether the user lost the case.
* measures: .
* feature `meansImproved` (yes/no): bitno izmijenjene financijske prilike (čl. 20 st. 1: "utvrdi da su se financijske prilike korisnika ili članova njegovog obiteljskog kućanstva bitno izmijenile tako da je isti u mogućnosti potpuno ili djelomično vratiti troškove za pruženu pravnu pomoć, korisnik je dužan vratiti u proračun Županije sredstva utrošena na pružanje pravne pomoći").
* feature `lostCase` (yes/no): izgubljen spor (čl. 22: "Kada korisnik izgubi spor za čije vođenje mu je odobrena besplatna pravna pomoć, nije dužan nadoknaditi troškove pravne pomoći").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: A user who neither lost nor came into means falls under other articles (costs awarded on success, or no repayment at all); the two articles claim no common domain..
* reading: The first ground of the duty to repay, cancellation for abuse, has the same outcome and is left out of the grid: the same collision arises when the user then loses the case.
* reading: 'Nije dužan' frees from the duty; entered as the outcome opposed to 'dužan vratiti'. 'Troškove pravne pomoći' and 'sredstva utrošena na pružanje pravne pomoći' are read as the same expense: the next-door article counts both by the lawyers' tariff.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpZpbpp20

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o pružanju besplatne pravne pomoći (Narodne novine Županije Posavske 6/20). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o pružanju besplatne pravne pomoći",
    gazette := "Narodne novine Županije Posavske 6/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- bitno izmijenjene financijske prilike (čl. 20 st. 1: "utvrdi da su se financijske prilike korisnika ili članova njegovog obiteljskog kućanstva bitno izmijenile tako da je isti u mogućnosti potpuno ili djelomično vratiti troškove za pruženu pravnu pomoć, korisnik je dužan vratiti u proračun Županije sredstva utrošena na pružanje pravne pomoći") -/
  meansImproved : Bool
  /-- izgubljen spor (čl. 22: "Kada korisnik izgubi spor za čije vođenje mu je odobrena besplatna pravna pomoć, nije dužan nadoknaditi troškove pravne pomoći") -/
  lostCase : Bool
  deriving DecidableEq, Repr

/-- meansImproved = false, lostCase = false -/
def a0 : Features := ⟨false, false⟩
/-- meansImproved = false, lostCase = true -/
def a1 : Features := ⟨false, true⟩
/-- meansImproved = true, lostCase = false -/
def a2 : Features := ⟨true, false⟩
/-- meansImproved = true, lostCase = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the cost of the legal aid is repaid. -/
inductive Outcome where
  /-- korisnik je dužan vratiti -/
  | repays
  /-- nije dužan nadoknaditi -/
  | free
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 20 st. 1, its own conditions: "utvrdi da su se financijske prilike korisnika ili članova njegovog obiteljskog kućanstva bitno izmijenile tako da je isti u mogućnosti potpuno ili djelomično vratiti troškove za pruženu pravnu pomoć, korisnik je dužan vratiti u proračun Županije sredstva utrošena na pružanje pravne pomoći" -/
def c20_1 : FRule Features Outcome :=
  ⟨"čl. 20 st. 1", [⟨fun f => decide (f.meansImproved = true), .always⟩], Outcome.repays⟩
def g20_1 : FRule Features Outcome := c20_1
/-- čl. 22, its own conditions: "Kada korisnik izgubi spor za čije vođenje mu je odobrena besplatna pravna pomoć, nije dužan nadoknaditi troškove pravne pomoći" -/
def c22 : FRule Features Outcome :=
  ⟨"čl. 22", [⟨fun f => decide (f.lostCase = true), .always⟩], Outcome.free⟩
def g22 : FRule Features Outcome := c22

def rules : List (FRule Features Outcome) :=
  [g20_1, g22]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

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
    .found [([], "čl. 20 st. 1", "čl. 22"),
      ([], "čl. 22", "čl. 20 st. 1")] := by decide

theorem text_reach_c20_1 : Text.g20_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g20_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c22 : Text.g22.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A user of approved free legal aid, by whether the user's means have improved enough to repay and whether the user lost the case. -/
structure AidedUser where
  /-- bitno izmijenjene financijske prilike -/
  meansImproved : Bool
  /-- izgubljen spor -/
  lostCase : Bool
  deriving DecidableEq, Repr

/-- The measures of a `AidedUser`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading AidedUser where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `AidedUser`. -/
def feat (s : AidedUser) : Features := ⟨s.meansImproved, s.lostCase⟩

/-- čl. 20 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c20_1 : Norm AidedUser Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 20 st. 1") Text.c20_1 []

/-- čl. 22, a duty with no exception written elsewhere. -/
abbrev n_c22 : Norm AidedUser Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22") Text.c22 []

theorem collide_c20_1_c22 : Collide n_c20_1 n_c22 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 20 st. 1 only, one under čl. 22 only): no
priority rule settles the collision. -/
theorem genuine_c20_1_c22 : GenuineConflictAt n_c20_1 n_c22 ⟨true, true⟩ :=
  ⟨collide_c20_1_c22, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZpZpbpp20
