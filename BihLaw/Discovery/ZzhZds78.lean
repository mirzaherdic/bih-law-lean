import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhZds78

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-zds-78.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH Zakon o državnim službenicima čl. 78 st. 2: coefficient of the severance pay in the revision, by years of insurance service.

* act: Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: the corpus text of 16/08 with 7/09, 8/12 and 8/13 applied (not an official consolidated text).
* situation: The severance pay of a civil servant whose employment ends in the revision of čl. 75, by total insurance service in completed years (čl. 78 st. 2).
* measures: radni staž osiguranja (godina; čl. 78 st. 2 tač. a: "do 5 godina 1,33").
* gap domain: every civil servant with a right to the severance pay of st. 1: st. 2 pays it for the total insurance service, whatever its length (čl. 78 st. 2: "isplaćuje se državnom službeniku za ukupan radni staž osiguranja").
* reading: Insurance service in completed years. 'od' is read as from (ge) and 'do' as up to (le), both ends inclusive, as the method reads them; on that reading exactly 5 and exactly 10 years fall in two rows. The other reading, 'do' exclusive where the next row begins with the same number, removes both collisions; the text does not choose. 'preko 20' is above 20, so 20 years falls in one row only.
* reading: The outcome is the one coefficient the salary is multiplied by; two different coefficients for one person clash (Outcomes.exact).
* not modelled (unsupported): čl. 52 st. 2, "jedan dodatni mjesec otpremnine za svaku dodatnu godinu radnog staža": a computed amount (one more month for each further year); read by hand: six salaries up to six years, twelve at twelve years and above, no clash and no hole.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhZds78

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the coefficient by which the salary of st. 1 is multiplied. -/
inductive Outcome where
  /-- 1,33 -/
  | k133
  /-- 2,00 -/
  | k200
  /-- 2,66 -/
  | k266
  /-- 3,00 -/
  | k300
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radni staž osiguranja", unit := "godina" }]

/-- čl. 78 st. 2 tač. a, its own conditions: "do 5 godina 1,33" -/
def c78_2_a : FRule Features Outcome :=
  ⟨"čl. 78 st. 2 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 5 "godina"))⟩], Outcome.k133⟩
def g78_2_a : FRule Features Outcome := c78_2_a
/-- čl. 78 st. 2 tač. b, its own conditions: "od 5 do 10 godina 2,00" -/
def c78_2_b : FRule Features Outcome :=
  ⟨"čl. 78 st. 2 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.k200⟩
def g78_2_b : FRule Features Outcome := c78_2_b
/-- čl. 78 st. 2 tač. c, its own conditions: "od 10 do 20 godina 2,66" -/
def c78_2_c : FRule Features Outcome :=
  ⟨"čl. 78 st. 2 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.k266⟩
def g78_2_c : FRule Features Outcome := c78_2_c
/-- čl. 78 st. 2 tač. d, its own conditions: "preko 20 godina 3,00" -/
def c78_2_d : FRule Features Outcome :=
  ⟨"čl. 78 st. 2 tač. d", [⟨fun _ => true, (.atom (.cmp 0 .gt 20 "godina"))⟩], Outcome.k300⟩
def g78_2_d : FRule Features Outcome := c78_2_d

def rules : List (FRule Features Outcome) :=
  [g78_2_a, g78_2_b, g78_2_c, g78_2_d]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every civil servant with a right to the severance pay of st. 1: st. 2 pays it for the total insurance service, whatever its length. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 78 st. 2 tač. a", "čl. 78 st. 2 tač. b"),
      ([5], "čl. 78 st. 2 tač. b", "čl. 78 st. 2 tač. a"),
      ([10], "čl. 78 st. 2 tač. b", "čl. 78 st. 2 tač. c"),
      ([10], "čl. 78 st. 2 tač. c", "čl. 78 st. 2 tač. b")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c78_2_a : Text.g78_2_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g78_2_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c78_2_b : Text.g78_2_b.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g78_2_b.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c78_2_c : Text.g78_2_c.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g78_2_c.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c78_2_d : Text.g78_2_d.Holds a0 (Logic.vecFun [21]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g78_2_d.cond a0) = .found [[21]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The severance pay of a civil servant whose employment ends in the revision of čl. 75, by total insurance service in completed years (čl. 78 st. 2). -/
structure RevisionSeverance where
  /-- radni staž osiguranja, in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `RevisionSeverance`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading RevisionSeverance where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `RevisionSeverance`. -/
def feat (s : RevisionSeverance) : Features := ⟨⟩

/-- čl. 78 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c78_2_a : Norm RevisionSeverance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 78 st. 2 tač. a") Text.c78_2_a []

/-- čl. 78 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c78_2_b : Norm RevisionSeverance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 78 st. 2 tač. b") Text.c78_2_b []

/-- čl. 78 st. 2 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c78_2_c : Norm RevisionSeverance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 78 st. 2 tač. c") Text.c78_2_c []

theorem collide_c78_2_a_c78_2_b : Collide n_c78_2_a n_c78_2_b ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 78 st. 2 tač. a only, one under čl. 78 st. 2 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c78_2_a_c78_2_b : GenuineConflictAt n_c78_2_a n_c78_2_b ⟨5⟩ :=
  ⟨collide_c78_2_a_c78_2_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c78_2_b_c78_2_c : Collide n_c78_2_b n_c78_2_c ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 78 st. 2 tač. b only, one under čl. 78 st. 2 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c78_2_b_c78_2_c : GenuineConflictAt n_c78_2_b n_c78_2_c ⟨10⟩ :=
  ⟨collide_c78_2_b_c78_2_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZzhZds78
