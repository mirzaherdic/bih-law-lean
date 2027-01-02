import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.StateKz99

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/state-kz-99.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Krivični zakon čl. 99: limitation of the execution of juvenile imprisonment, by its length.

* act: Krivični zakon Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23; jurisdiction `state`, rank `law`;
  version: 37/03 with every amending act to 47/23 applied here (no official consolidated text).
* situation: every sentence of juvenile imprisonment, by its length in whole years
* measures: kazna maloljetničkog zatvora (godina; čl. 99: "preko pet godina").
* gap domain: every sentence of juvenile imprisonment, by its length in whole years (čl. 99: "Kazna maloljetničkog zatvora neće se izvršiti kad od dana pravosnažnosti presude kojom je kazna izrečena protekne:").
* reading: The items say 'preko …' and name no upper end; read as printed each higher item lies inside the lower ones. That each length has the period of the highest item it passes is the evident reading (nested steps of one list): a raw collision of two steps is not a lead.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.StateKz99

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Krivični zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 37/03, 54/04, 61/04, 30/05, 53/06, 55/06, 32/07, 8/10, 47/14, 22/15, 40/15, 35/18, 46/21, 31/23, 47/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the years after which the penalty is no longer carried out. -/
inductive Outcome where
  /-- deset godina -/
  | y10
  /-- pet godina -/
  | y5
  /-- tri godine -/
  | y3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "kazna maloljetničkog zatvora", unit := "godina" }]

/-- čl. 99 tač. a, its own conditions: "deset godina ako je izrečena kazna maloljetničkog zatvora preko pet godina" -/
def c99_a : FRule Features Outcome :=
  ⟨"čl. 99 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.y10⟩
def g99_a : FRule Features Outcome := c99_a
/-- čl. 99 tač. b, its own conditions: "pet godina ako je izrečena kazna maloljetničkog zatvora preko tri godine" -/
def c99_b : FRule Features Outcome :=
  ⟨"čl. 99 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "godina"))⟩], Outcome.y5⟩
def g99_b : FRule Features Outcome := c99_b
/-- čl. 99 tač. c, its own conditions: "tri godine ako je izrečena kazna maloljetničkog zatvora do tri godine." -/
def c99_c : FRule Features Outcome :=
  ⟨"čl. 99 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "godina"))⟩], Outcome.y3⟩
def g99_c : FRule Features Outcome := c99_c

def rules : List (FRule Features Outcome) :=
  [g99_a, g99_b, g99_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sentence of juvenile imprisonment, by its length in whole years. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([6], "čl. 99 tač. a", "čl. 99 tač. b"),
      ([6], "čl. 99 tač. b", "čl. 99 tač. a")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c99_a : Text.g99_a.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g99_a.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c99_b : Text.g99_b.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g99_b.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c99_c : Text.g99_c.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g99_c.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- every sentence of juvenile imprisonment, by its length in whole years -/
structure JuvenileSentence where
  /-- kazna maloljetničkog zatvora, in godina -/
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

/-- čl. 99 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c99_a : Norm JuvenileSentence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 99 tač. a") Text.c99_a []

/-- čl. 99 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c99_b : Norm JuvenileSentence Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 99 tač. b") Text.c99_b []

theorem collide_c99_a_c99_b : Collide n_c99_a n_c99_b ⟨6⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 99 tač. a is strictly narrower than čl. 99 tač. b for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c99_a_c99_b : Settled n_c99_a n_c99_b :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c99_a_c99_b : ¬ GenuineConflict n_c99_a n_c99_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c99_a_c99_b)

end BihLaw.Discovery.StateKz99
