import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZvp16

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zvp-16.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko Zakon o vanparničnom postupku čl. 16, čl. 39 st. 1: time limit for an appeal.

* act: Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 5/01, 36/17; jurisdiction `brcko`, rank `law`;
  version: 5/01 with 36/17 applied (not an official consolidation).
* situation: A first-instance ruling in non-contentious proceedings, by the kinds that have their own time limit.
* measures: .
* feature `capacity` (yes/no): the ruling removes or restores legal capacity (čl. 39 st. 1: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: čl. 16 gives every first-instance ruling a time limit unless another is set, so none can be without one; read by hand.
* reading: čl. 16 is not written as giving way to čl. 39 st. 1; the collision is left in and its order is lex specialis.
* reading: čl. 55 st. 1 (detention, osam dana) has the same limit as čl. 16 and is left out.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZvp16

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 5/01, 36/17). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o vanparničnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/01, 36/17", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the ruling removes or restores legal capacity (čl. 39 st. 1: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti") -/
  capacity : Bool
  deriving DecidableEq, Repr

/-- capacity = false -/
def a0 : Features := ⟨false⟩
/-- capacity = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the time limit for the appeal. -/
inductive Outcome where
  /-- 8 dana -/
  | d8
  /-- tri dana -/
  | d3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 16, its own conditions: "Protiv rješenja Osnovnog suda može se izjaviti žalba Apelacionom sudu u roku od 8 dana od dana dostavljanja rješenja." -/
def c16 : FRule Features Outcome :=
  ⟨"čl. 16", [⟨fun _ => true, .always⟩], Outcome.d8⟩
def g16 : FRule Features Outcome := c16
/-- čl. 39 st. 1, its own conditions: "Protiv rješenja o oduzimanju ili vraćanju poslovne sposobnosti žalbu mogu izjaviti osobe koje su učestvovale u postupku u roku od tri dana od dana prijema rješenja." -/
def c39_1 : FRule Features Outcome :=
  ⟨"čl. 39 st. 1", [⟨fun f => decide (f.capacity = true), .always⟩], Outcome.d3⟩
def g39_1 : FRule Features Outcome := c39_1

def rules : List (FRule Features Outcome) :=
  [g16, g39_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 16", "čl. 39 st. 1"),
      ([], "čl. 39 st. 1", "čl. 16")] := by decide

theorem text_reach_c16 : Text.g16.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g16.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c39_1 : Text.g39_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g39_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A first-instance ruling in non-contentious proceedings, by the kinds that have their own time limit. -/
structure Appeal where
  /-- the ruling removes or restores legal capacity -/
  capacity : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Appeal`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Appeal where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Appeal`. -/
def feat (s : Appeal) : Features := ⟨s.capacity⟩

/-- čl. 16, a duty with no exception written elsewhere. -/
abbrev n_c16 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 16") Text.c16 []

/-- čl. 39 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c39_1 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 39 st. 1") Text.c39_1 []

theorem collide_c16_c39_1 : Collide n_c16 n_c39_1 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 39 st. 1 is strictly narrower than čl. 16 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c16_c39_1 : Settled n_c39_1 n_c16 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c16_c39_1 : ¬ GenuineConflict n_c16 n_c39_1 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c16_c39_1)

end BihLaw.Discovery.BrckoZvp16
