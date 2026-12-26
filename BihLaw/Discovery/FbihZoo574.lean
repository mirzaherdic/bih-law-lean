import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZoo574

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zoo-574.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o obligacionim odnosima čl. 574 st. 1 and 575: is the lessor liable for a defect of the leased thing.

* act: Zakon o obligacionim odnosima, Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11; jurisdiction `fbih`, rank `law`;
  version: SFRJ text to 57/89 (ekavian edition of a Serbian Government body) with FBiH 29/03 and 42/11; the articles RBiH 2/92 and 13/93 or SRJ 31/93 reworded are left out of the corpus.
* situation: A material defect of a leased thing, by whether the lessee knew of it at the conclusion of the contract and whether the lessor claimed that the thing has no defects.
* measures: .
* feature `known` (yes/no): the defect was known to the lessee at the conclusion of the contract, or could not have remained unknown (čl. 574 st. 1: "Zakupodavac ne odgovara za nedostatke zakupljene stvari koji su u času zaključenja ugovora bili poznati zakupcu ili nisu mogli ostati nepoznati.").
* feature `claimed` (yes/no): the lessor claimed that the thing has no defects (čl. 575: "Zakupodavac odgovara za sve nedostatke zakupljene stvari, ako je tvrdio da ona nema nikakvih nedostataka.").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the general liability of čl. 573 covers every other defect, minor ones left out (st. 2, an open term); read by hand.
* reading: Čl. 575 does not name čl. 574 and is not written as an exception to it; its heading ('Proširenje odgovornosti') may make it one. The collision is left in.
* not modelled (unsupported): čl. 574 st. 2, "zakupodavac odgovara za nedostatak zakupljene stvari koji je zakupcu usled krajnje nepažnje ostao nepoznat": rests on gross negligence and intent, open terms; an express exception ('Ali') to st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZoo574

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o obligacionim odnosima (Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o obligacionim odnosima",
    gazette := "Službeni list SFRJ 29/78, 39/85, 45/89, 57/89; Službeni list RBiH 2/92, 13/93, 13/94; Službene novine Federacije BiH 29/03, 42/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the defect was known to the lessee at the conclusion of the contract, or could not have remained unknown (čl. 574 st. 1: "Zakupodavac ne odgovara za nedostatke zakupljene stvari koji su u času zaključenja ugovora bili poznati zakupcu ili nisu mogli ostati nepoznati.") -/
  known : Bool
  /-- the lessor claimed that the thing has no defects (čl. 575: "Zakupodavac odgovara za sve nedostatke zakupljene stvari, ako je tvrdio da ona nema nikakvih nedostataka.") -/
  claimed : Bool
  deriving DecidableEq, Repr

/-- known = false, claimed = false -/
def a0 : Features := ⟨false, false⟩
/-- known = false, claimed = true -/
def a1 : Features := ⟨false, true⟩
/-- known = true, claimed = false -/
def a2 : Features := ⟨true, false⟩
/-- known = true, claimed = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the lessor's liability for the defect. -/
inductive Outcome where
  /-- ne odgovara -/
  | free
  /-- odgovara za sve nedostatke -/
  | liable
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 574 st. 1, its own conditions: "Zakupodavac ne odgovara za nedostatke zakupljene stvari koji su u času zaključenja ugovora bili poznati zakupcu ili nisu mogli ostati nepoznati." -/
def c574_1 : FRule Features Outcome :=
  ⟨"čl. 574 st. 1", [⟨fun f => decide (f.known = true), .always⟩], Outcome.free⟩
def g574_1 : FRule Features Outcome := c574_1
/-- čl. 575, its own conditions: "Zakupodavac odgovara za sve nedostatke zakupljene stvari, ako je tvrdio da ona nema nikakvih nedostataka." -/
def c575 : FRule Features Outcome :=
  ⟨"čl. 575", [⟨fun f => decide (f.claimed = true), .always⟩], Outcome.liable⟩
def g575 : FRule Features Outcome := c575

def rules : List (FRule Features Outcome) :=
  [g574_1, g575]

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
    .found [([], "čl. 574 st. 1", "čl. 575"),
      ([], "čl. 575", "čl. 574 st. 1")] := by decide

theorem text_reach_c574_1 : Text.g574_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g574_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c575 : Text.g575.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g575.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A material defect of a leased thing, by whether the lessee knew of it at the conclusion of the contract and whether the lessor claimed that the thing has no defects. -/
structure LeaseDefect where
  /-- the defect was known to the lessee at the conclusion of the contract, or could not have remained unknown -/
  known : Bool
  /-- the lessor claimed that the thing has no defects -/
  claimed : Bool
  deriving DecidableEq, Repr

/-- The measures of a `LeaseDefect`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading LeaseDefect where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `LeaseDefect`. -/
def feat (s : LeaseDefect) : Features := ⟨s.known, s.claimed⟩

/-- čl. 574 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c574_1 : Norm LeaseDefect Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 574 st. 1") Text.c574_1 []

/-- čl. 575, a duty with no exception written elsewhere. -/
abbrev n_c575 : Norm LeaseDefect Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 575") Text.c575 []

theorem collide_c574_1_c575 : Collide n_c574_1 n_c575 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 574 st. 1 only, one under čl. 575 only): no
priority rule settles the collision. -/
theorem genuine_c574_1_c575 : GenuineConflictAt n_c574_1 n_c575 ⟨true, true⟩ :=
  ⟨collide_c574_1_c575, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZoo574
