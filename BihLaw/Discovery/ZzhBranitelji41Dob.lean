import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhBranitelji41Dob

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-branitelji-41-dob.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH veterans law čl. 36 st. 1, 41 st. 1 g): the subsistence allowance by the age of the demobilised defender.

* act: Zakon o dopunskim pravima branitelja i članova njihovih obitelji, Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22, as read in corpus/.
* situation: A demobilised defender who meets every condition of čl. 36 st. 1 other than age, by age.
* measures: godine života (godina; čl. 36 st. 1: "sa navršenih 53 godina života").
* no gap search: the law states no domain of ages; under 53 the law plainly gives nothing.
* reading: Čl. 36 st. 1 speaks of entry and names no upper age; čl. 41 st. 1 g) speaks of the end. Read together the allowance runs from 53 to 57. An overlap from 57 on is expected and has to be reread.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhBranitelji41Dob

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o dopunskim pravima branitelja i članova njihovih obitelji (Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o dopunskim pravima branitelja i članova njihovih obitelji",
    gazette := "Narodne novine Županije Zapadnohercegovačke 3/20, 17/20, 9/22, 22/22", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- whether the allowance can be had or ends. -/
inductive Outcome where
  /-- može ostvariti -/
  | ostvaruje
  /-- prestaje -/
  | prestaje
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "godine života", unit := "godina" }]

/-- čl. 36 st. 1, its own conditions: "Pravo na novčanu egzistencijalnu naknadu može ostvariti razvojačeni branitelj sa navršenih 53 godina života" -/
def c36_1 : FRule Features Outcome :=
  ⟨"čl. 36 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .ge 53 "godina"))⟩], Outcome.ostvaruje⟩
def g36_1 : FRule Features Outcome := c36_1
/-- čl. 41 st. 1 tač. g, its own conditions: "sa navršenih 57 godina života," -/
def c41_1_g : FRule Features Outcome :=
  ⟨"čl. 41 st. 1 tač. g", [⟨fun _ => true, (.atom (.cmp 0 .ge 57 "godina"))⟩], Outcome.prestaje⟩
def g41_1_g : FRule Features Outcome := c41_1_g

def rules : List (FRule Features Outcome) :=
  [g36_1, g41_1_g]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([57], "čl. 36 st. 1", "čl. 41 st. 1 tač. g"),
      ([57], "čl. 41 st. 1 tač. g", "čl. 36 st. 1")] := by decide

theorem text_reach_c36_1 : Text.g36_1.Holds a0 (Logic.vecFun [53]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_1.cond a0) = .found [[53]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_1_g : Text.g41_1_g.Holds a0 (Logic.vecFun [57]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_1_g.cond a0) = .found [[57]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A demobilised defender who meets every condition of čl. 36 st. 1 other than age, by age. -/
structure Case where
  /-- godine života, in godina -/
  godine : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Case`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Case where
  measures := Text.measures
  read s _ := s.godine
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Case`. -/
def feat (s : Case) : Features := ⟨⟩

/-- čl. 36 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c36_1 : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 36 st. 1") Text.c36_1 []

/-- čl. 41 st. 1 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c41_1_g : Norm Case Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 41 st. 1 tač. g") Text.c41_1_g []

theorem collide_c36_1_c41_1_g : Collide n_c36_1 n_c41_1_g ⟨57⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 41 st. 1 tač. g is strictly narrower than čl. 36 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c36_1_c41_1_g : Settled n_c41_1_g n_c36_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨53⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c36_1_c41_1_g : ¬ GenuineConflict n_c36_1 n_c41_1_g :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c36_1_c41_1_g)

end BihLaw.Discovery.ZzhBranitelji41Dob
