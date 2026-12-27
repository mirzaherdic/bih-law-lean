import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZip138

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zip-138.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o izvršnom postupku čl. 138 st. 1, 2: the largest share of a monthly income that enforcement may take.

* act: Закон о извршном поступку, Službeni glasnik Republike Srpske 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 5/17 (odluka Ustavnog suda), 66/18, 119/26; jurisdiction `rs`, rank `law`;
  version: 59/03 with nine amending laws to 119/26 applied by script (not an official consolidation).
* situation: A part of a debtor's monthly income of the kinds čl. 138 st. 1 lists, up to 1.000 KM or above it.
* measures: .
* feature `above` (yes/no): dio primanja preko 1.000 KM mjesečno (čl. 138 st. 2: "На дијелу потраживања који прелази 1.000 КМ мјесечно, извршење се може спровести до износа од двије трећине потраживања.").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: the two paragraphs cover every income of st. 1 by their own words; the search is for collisions.
* exception read: čl. 138 st. 1 does not apply where above = true (čl. 138 st. 2: "извршење се може спровести до износа од двије трећине потраживања"): st. 2 keeps the limit of st. 1 to incomes up to 1.000 KM and sets its own share for the part above
* reading: The share is read for each part of the income, because st. 2 treats the first 1.000 KM and the rest differently.
* reading: The RS article has no paragraph on a guaranteed salary or a minimum pension, so the collisions of the state, Brčko and FBiH laws (BIH-3888, 3889, 3894) have no counterpart here.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZip138

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Закон о извршном поступку (Službeni glasnik Republike Srpske 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 5/17 (odluka Ustavnog suda), 66/18, 119/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о извршном поступку",
    gazette := "Službeni glasnik Republike Srpske 59/03, 85/03, 64/05, 118/07, 29/10, 57/12, 67/13, 98/14, 5/17 (odluka Ustavnog suda), 66/18, 119/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- dio primanja preko 1.000 KM mjesečno (čl. 138 st. 2: "На дијелу потраживања који прелази 1.000 КМ мјесечно, извршење се може спровести до износа од двије трећине потраживања.") -/
  above : Bool
  deriving DecidableEq, Repr

/-- above = false -/
def a0 : Features := ⟨false⟩
/-- above = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the largest share enforcement may take of that part. -/
inductive Outcome where
  /-- једне половине -/
  | half
  /-- двије трећине -/
  | twoThirds
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 138 st. 1, its own conditions: "Извршење на плати, накнади умјесто плате, накнади за скраћено радно вријеме и накнади због умањења плате и пензије, примања по основу накнаде због тјелесног оштећења према прописима о инвалидском осигурању, примања по основу социјалне помоћи, примања по основу привремене незапослености, примања по основу додатка на дјецу, примања по основу стипендије и помоћи ученицима и студентима и надокнада за рад осуђеника може се спровести до износа од једне половине." -/
def c138_1 : FRule Features Outcome :=
  ⟨"čl. 138 st. 1", [⟨fun _ => true, .always⟩], Outcome.half⟩
/-- čl. 138 st. 1 as the grid takes it, minus its exceptions (čl. 138 st. 2: "извршење се може спровести до износа од двије трећине потраживања"). -/
def g138_1 : FRule Features Outcome := c138_1.minus [(fun f => decide (f.above = true))]
/-- čl. 138 st. 2, its own conditions: "На дијелу потраживања који прелази 1.000 КМ мјесечно, извршење се може спровести до износа од двије трећине потраживања." -/
def c138_2 : FRule Features Outcome :=
  ⟨"čl. 138 st. 2", [⟨fun f => decide (f.above = true), .always⟩], Outcome.twoThirds⟩
def g138_2 : FRule Features Outcome := c138_2

def rules : List (FRule Features Outcome) :=
  [g138_1, g138_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 138 st. 1, its own conditions: "Извршење на плати, накнади умјесто плате, накнади за скраћено радно вријеме и накнади због умањења плате и пензије, примања по основу накнаде због тјелесног оштећења према прописима о инвалидском осигурању, примања по основу социјалне помоћи, примања по основу привремене незапослености, примања по основу додатка на дјецу, примања по основу стипендије и помоћи ученицима и студентима и надокнада за рад осуђеника може се спровести до износа од једне половине." -/
def c138_1 : FRule Features Outcome :=
  ⟨"čl. 138 st. 1", [⟨fun _ => true, .always⟩], Outcome.half⟩
def g138_1 : FRule Features Outcome := c138_1
/-- čl. 138 st. 2, its own conditions: "На дијелу потраживања који прелази 1.000 КМ мјесечно, извршење се може спровести до износа од двије трећине потраживања." -/
def c138_2 : FRule Features Outcome :=
  ⟨"čl. 138 st. 2", [⟨fun f => decide (f.above = true), .always⟩], Outcome.twoThirds⟩
def g138_2 : FRule Features Outcome := c138_2

def rules : List (FRule Features Outcome) :=
  [g138_1, g138_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c138_1 : Text.g138_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g138_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c138_2 : Text.g138_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g138_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([], "čl. 138 st. 1", "čl. 138 st. 2"),
      ([], "čl. 138 st. 2", "čl. 138 st. 1")] := by decide

theorem noexc_reach_c138_1 : Noexc.g138_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g138_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c138_2 : Noexc.g138_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g138_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A part of a debtor's monthly income of the kinds čl. 138 st. 1 lists, up to 1.000 KM or above it. -/
structure IncomePart where
  /-- dio primanja preko 1.000 KM mjesečno -/
  above : Bool
  deriving DecidableEq, Repr

/-- The measures of a `IncomePart`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading IncomePart where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `IncomePart`. -/
def feat (s : IncomePart) : Features := ⟨s.above⟩

/-- čl. 138 st. 1, a duty with its exceptions čl. 138 st. 2. -/
abbrev n_c138_1 : Norm IncomePart Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 138 st. 1") Text.c138_1 [(src "čl. 138 st. 2", fun f => decide (f.above = true))]

/-- čl. 138 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c138_2 : Norm IncomePart Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 138 st. 2") Text.c138_2 []

/-- Without the exceptions čl. 138 st. 1 and čl. 138 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c138_1_c138_2 : ∀ s, ¬ Collide n_c138_1 n_c138_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsZip138
