import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihPvstv54dC

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-pvstv-54d-c.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Rules of procedure of the High Judicial and Prosecutorial Council čl. 54d st. 3 tač. c: points for length of experience, posts that require at least 8 years.

* act: Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine, Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26; jurisdiction `state`, rank `bylaw`;
  version: the corpus text (MH-1794, MH-1804): 55/13 with the amending acts up to 66/26 applied.
* situation: A candidate interviewed for a post as judge or prosecutor that requires at least 8 years of experience (tač. c), by the years since the bar exam.
* measures: radno iskustvo nakon položenog pravosudnog ispita (godina) (godina; čl. 54d st. 3 tač. c 1: "radno iskustvo do 13 godina – 1 bod").
* gap domain: every candidate for a post that requires at least 8 years of experience (čl. 54d st. 3 tač. c: "za kandidate koji su se prijavili na pozicije za koje je potrebno najmanje 8 godina radnog iskustva:").
* reading: 'od' is read as from (ge) and 'do' as up to (le), both inclusive, so the first two bands share 13 years. The other reading ('do' ends before the number where the next band opens with it) removes the collision; the text does not say which it means.
* reading: 'preko' is above, so 18 years fall in the middle band only.
* reading: The three lettered items sort the posts by the years they require, so each is its own schedule. Experience in completed years; below 8 years there is no candidate (čl. 36 st. 2).
* not modelled (unsupported): čl. 54d st. 2, "Preostalih 8 bodova dodjeljuju se za radno iskustvo kandidata u odnosu na poziciju na koju se prijavio": the points of čl. 54e by the candidate's present post: lists of posts for eight kinds of vacancy, read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihPvstv54dC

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

/-- the points for length of experience (at most three, čl. 54d st. 1). -/
inductive Outcome where
  /-- 1 bod -/
  | p1
  /-- 2 boda -/
  | p2
  /-- 3 boda -/
  | p3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radno iskustvo nakon položenog pravosudnog ispita (godina)", unit := "godina" }]

/-- čl. 54d st. 3 tač. c 1, its own conditions: "radno iskustvo do 13 godina – 1 bod" -/
def c54d_3_c1 : FRule Features Outcome :=
  ⟨"čl. 54d st. 3 tač. c 1", [⟨fun _ => true, (.atom (.cmp 0 .le 13 "godina"))⟩], Outcome.p1⟩
def g54d_3_c1 : FRule Features Outcome := c54d_3_c1
/-- čl. 54d st. 3 tač. c 2, its own conditions: "radno iskustvo od 13 do 18 godina – 2 boda" -/
def c54d_3_c2 : FRule Features Outcome :=
  ⟨"čl. 54d st. 3 tač. c 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 13 "godina")) (.atom (.cmp 0 .le 18 "godina")))⟩], Outcome.p2⟩
def g54d_3_c2 : FRule Features Outcome := c54d_3_c2
/-- čl. 54d st. 3 tač. c 3, its own conditions: "radno iskustvo preko 18 godina – 3 boda" -/
def c54d_3_c3 : FRule Features Outcome :=
  ⟨"čl. 54d st. 3 tač. c 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 18 "godina"))⟩], Outcome.p3⟩
def g54d_3_c3 : FRule Features Outcome := c54d_3_c3

def rules : List (FRule Features Outcome) :=
  [g54d_3_c1, g54d_3_c2, g54d_3_c3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every candidate for a post that requires at least 8 years of experience. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([13], "čl. 54d st. 3 tač. c 1", "čl. 54d st. 3 tač. c 2"),
      ([13], "čl. 54d st. 3 tač. c 2", "čl. 54d st. 3 tač. c 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c54d_3_c1 : Text.g54d_3_c1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g54d_3_c1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c54d_3_c2 : Text.g54d_3_c2.Holds a0 (Logic.vecFun [13]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g54d_3_c2.cond a0) = .found [[13]] by decide)
    (List.Mem.head _)

theorem text_reach_c54d_3_c3 : Text.g54d_3_c3.Holds a0 (Logic.vecFun [19]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g54d_3_c3.cond a0) = .found [[19]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A candidate interviewed for a post as judge or prosecutor that requires at least 8 years of experience (tač. c), by the years since the bar exam. -/
structure Candidate where
  /-- radno iskustvo nakon položenog pravosudnog ispita (godina), in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Candidate`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Candidate where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Candidate`. -/
def feat (s : Candidate) : Features := ⟨⟩

/-- čl. 54d st. 3 tač. c 1, a duty with no exception written elsewhere. -/
abbrev n_c54d_3_c1 : Norm Candidate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 54d st. 3 tač. c 1") Text.c54d_3_c1 []

/-- čl. 54d st. 3 tač. c 2, a duty with no exception written elsewhere. -/
abbrev n_c54d_3_c2 : Norm Candidate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 54d st. 3 tač. c 2") Text.c54d_3_c2 []

theorem collide_c54d_3_c1_c54d_3_c2 : Collide n_c54d_3_c1 n_c54d_3_c2 ⟨13⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 54d st. 3 tač. c 1 only, one under čl. 54d st. 3 tač. c 2 only): no
priority rule settles the collision. -/
theorem genuine_c54d_3_c1_c54d_3_c2 : GenuineConflictAt n_c54d_3_c1 n_c54d_3_c2 ⟨13⟩ :=
  ⟨collide_c54d_3_c1_c54d_3_c2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨14⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BihPvstv54dC
