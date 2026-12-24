import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZdm56

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zdm-56.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH law on children in criminal proceedings čl. 56: limitation period for carrying out juvenile imprisonment, by its length.

* act: Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku, Službene novine Federacije BiH 7/14, 74/20; jurisdiction `fbih`, rank `law`;
  version: 7/14 with 74/20 applied here (no official consolidated text).
* situation: A final sentence of juvenile imprisonment, by its length in whole years.
* measures: trajanje kazne maloljetničkog zatvora (godina; čl. 56 tač. 1: "pet godina ako je izrečena kazna maloljetničkog zatvora u trajanju dužem od pet godina").
* gap domain: every sentence of juvenile imprisonment (čl. 56: "Kazna maloljetničkog zatvora neće se izvršiti kad od dana pravomoćnosti presude kojom je kazna izrečena istekne:").
* reading: Tač. 2 says 'dužem od tri godine' and names no upper end; read as written it covers a sentence of more than five years too, which tač. 1 covers by itself.
* reading: Lengths are counted in whole years; čl. 51 st. 1 also allows months. The thresholds are whole years, so a length with months behaves like the next whole year above the threshold.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZdm56

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku (Službene novine Federacije BiH 7/14, 74/20). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku",
    gazette := "Službene novine Federacije BiH 7/14, 74/20", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the years from finality after which the penalty is no longer carried out. -/
inductive Outcome where
  /-- pet godina -/
  | y5
  /-- tri godine -/
  | y3
  /-- dvije godine -/
  | y2
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne maloljetničkog zatvora", unit := "godina" }]

/-- čl. 56 tač. 1, its own conditions: "pet godina ako je izrečena kazna maloljetničkog zatvora u trajanju dužem od pet godina" -/
def c56_1 : FRule Features Outcome :=
  ⟨"čl. 56 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.y5⟩
def g56_1 : FRule Features Outcome := c56_1
/-- čl. 56 tač. 2, its own conditions: "tri godine ako je izrečena kazna maloljetničkog zatvora u trajanju dužem od tri godine" -/
def c56_2 : FRule Features Outcome :=
  ⟨"čl. 56 tač. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "godina"))⟩], Outcome.y3⟩
def g56_2 : FRule Features Outcome := c56_2
/-- čl. 56 tač. 3, its own conditions: "dvije godine ako je izrečena kazna maloljetničkog zatvora u trajanju do tri godine" -/
def c56_3 : FRule Features Outcome :=
  ⟨"čl. 56 tač. 3", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "godina"))⟩], Outcome.y2⟩
def g56_3 : FRule Features Outcome := c56_3

def rules : List (FRule Features Outcome) :=
  [g56_1, g56_2, g56_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sentence of juvenile imprisonment. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([6], "čl. 56 tač. 1", "čl. 56 tač. 2"),
      ([6], "čl. 56 tač. 2", "čl. 56 tač. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c56_1 : Text.g56_1.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g56_1.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c56_2 : Text.g56_2.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g56_2.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c56_3 : Text.g56_3.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g56_3.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A final sentence of juvenile imprisonment, by its length in whole years. -/
structure JuvenileSentence where
  /-- trajanje kazne maloljetničkog zatvora, in godina -/
  length : Nat
  deriving DecidableEq, Repr

/-- The measures of a `JuvenileSentence`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading JuvenileSentence where
  measures := Text.measures
  read s _ := s.length
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `JuvenileSentence`. -/
def feat (s : JuvenileSentence) : Features := ⟨⟩

/-- čl. 56 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c56_1 : Norm JuvenileSentence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 56 tač. 1") Text.c56_1 []

/-- čl. 56 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c56_2 : Norm JuvenileSentence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 56 tač. 2") Text.c56_2 []

theorem collide_c56_1_c56_2 : Collide n_c56_1 n_c56_2 ⟨6⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 56 tač. 1 is strictly narrower than čl. 56 tač. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c56_1_c56_2 : Settled n_c56_1 n_c56_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c56_1_c56_2 : ¬ GenuineConflict n_c56_1 n_c56_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c56_1_c56_2)

end BihLaw.Discovery.FbihZdm56
