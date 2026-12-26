import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihPvstv48

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-pvstv-48.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Rules of procedure of the High Judicial and Prosecutorial Council čl. 48 st. 1 tač. b and c: years a candidate is unsuitable after a pay cut, by the months of the cut.

* act: Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine, Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26; jurisdiction `state`, rank `bylaw`;
  version: the corpus text (MH-1794, MH-1804): 55/13 with the amending acts up to 66/26 applied.
* situation: A judge or prosecutor on whom the measure of a pay cut was imposed by a final decision, by the months of the cut.
* measures: trajanje smanjenja plate (mjesec) (mjesec; čl. 48 st. 1 tač. b: "disciplinska mjera smanjenja plate na period do šest mjeseci").
* gap domain: every pay cut imposed as a disciplinary measure (čl. 48 st. 1: "Smatra se da kandidat koji je sudija ili tužilac nije podoban da bude predložen za imenovanje na upražnjenu poziciju u pravosuđu:").
* reading: The cut is counted in whole months; the law on the Council allows at most one year (čl. 58 st. 1 tač. c).
* not modelled (unsupported): čl. 48 st. 1 tač. a, "u periodu od godinu dana od pravosnažnosti odluke kojom mu je izrečena disciplinska mjera pismene opomene koja se javno ne objavljuje ili javne opomene": tač. a, d and e sort other measures by kind, each named once; read by hand. Several measures in one decision run side by side, the longest bar decides.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihPvstv48

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine (Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the years from the final decision in which the candidate is unsuitable. -/
inductive Outcome where
  /-- 2 godine -/
  | y2
  /-- 3 godine -/
  | y3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje smanjenja plate (mjesec)", unit := "mjesec" }]

/-- čl. 48 st. 1 tač. b, its own conditions: "u periodu od 2 godine od pravosnažnosti odluke kojom mu je izrečena disciplinska mjera smanjenja plate na period do šest mjeseci" -/
def c48_1_b : FRule Features Outcome :=
  ⟨"čl. 48 st. 1 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .le 6 "mjesec"))⟩], Outcome.y2⟩
def g48_1_b : FRule Features Outcome := c48_1_b
/-- čl. 48 st. 1 tač. c, its own conditions: "u periodu od 3 godine od pravosnažnosti odluke kojom mu je izrečena disciplinska mjera smanjenja plate na period duži od šest mjeseci" -/
def c48_1_c : FRule Features Outcome :=
  ⟨"čl. 48 st. 1 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 6 "mjesec"))⟩], Outcome.y3⟩
def g48_1_c : FRule Features Outcome := c48_1_c

def rules : List (FRule Features Outcome) :=
  [g48_1_b, g48_1_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every pay cut imposed as a disciplinary measure. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c48_1_b : Text.g48_1_b.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_1_b.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c48_1_c : Text.g48_1_c.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g48_1_c.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.BihPvstv48
