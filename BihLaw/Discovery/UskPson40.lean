import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskPson40

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-pson-40.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Pedagoški standardi i normativi za osnovno obrazovanje čl. 40 st. 5: the primary school director's pay supplement by the number of pupils.

* act: Pedagoški standardi i normativi za osnovno obrazovanje, Službeni glasnik Unsko-sanskog kantona 20/24; jurisdiction `canton-unsko-sanski`, rank `bylaw`;
  version: 20/24 as published (no amending act found, BIH-0270).
* situation: A primary school whose director is recognised a pay supplement (čl. 40 st. 5), by its number of pupils.
* measures: broj učenika škole (učenik; čl. 40 st. 5 tač. a: "škola koja ima do 400 učenika").
* gap domain: every primary school: st. 5 gives every director a supplement ('Direktoru se priznaje dodatak na platu kako slijedi') (čl. 40 st. 5: "Direktoru se priznaje dodatak na platu kako slijedi:").
* reading: Measure: the school's number of pupils, a whole count. 'do 400 učenika' and 'od 400 do 600 učenika' are read inclusively ('do', 'od'), 'preko 600 učenika' strictly (MH-508); the same bylaw writes 'manje od 250' where it means below (čl. 11 st. 5), so 'do' is not read as 'manje od' here.
* reading: The outcome is the supplement recognised; two different supplements for one director's pay clash (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskPson40

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pedagoški standardi i normativi za osnovno obrazovanje (Službeni glasnik Unsko-sanskog kantona 20/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .bylaw, act := "Pedagoški standardi i normativi za osnovno obrazovanje",
    gazette := "Službeni glasnik Unsko-sanskog kantona 20/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the director's pay supplement. -/
inductive Outcome where
  /-- od 10% -/
  | d10
  /-- od 15% -/
  | d15
  /-- od 20% -/
  | d20
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj učenika škole", unit := "učenik" }]

/-- čl. 40 st. 5 tač. a, its own conditions: "škola koja ima do 400 učenika, priznaje se dodatak na platu direktoru škole od 10%" -/
def c40_5_a : FRule Features Outcome :=
  ⟨"čl. 40 st. 5 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 400 "učenik"))⟩], Outcome.d10⟩
def g40_5_a : FRule Features Outcome := c40_5_a
/-- čl. 40 st. 5 tač. b, its own conditions: "škola koja ima od 400 do 600 učenika, priznaje se dodatak na platu direktoru škole od 15%" -/
def c40_5_b : FRule Features Outcome :=
  ⟨"čl. 40 st. 5 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 400 "učenik")) (.atom (.cmp 0 .le 600 "učenik")))⟩], Outcome.d15⟩
def g40_5_b : FRule Features Outcome := c40_5_b
/-- čl. 40 st. 5 tač. c, its own conditions: "škola koja ima preko 600 učenika, priznaje se dodatak na platu direktoru škole od 20%" -/
def c40_5_c : FRule Features Outcome :=
  ⟨"čl. 40 st. 5 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 600 "učenik"))⟩], Outcome.d20⟩
def g40_5_c : FRule Features Outcome := c40_5_c

def rules : List (FRule Features Outcome) :=
  [g40_5_a, g40_5_b, g40_5_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every primary school: st. 5 gives every director a supplement ('Direktoru se priznaje dodatak na platu kako slijedi'). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([400], "čl. 40 st. 5 tač. a", "čl. 40 st. 5 tač. b"),
      ([400], "čl. 40 st. 5 tač. b", "čl. 40 st. 5 tač. a")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c40_5_a : Text.g40_5_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g40_5_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c40_5_b : Text.g40_5_b.Holds a0 (Logic.vecFun [400]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g40_5_b.cond a0) = .found [[400]] by decide)
    (List.Mem.head _)

theorem text_reach_c40_5_c : Text.g40_5_c.Holds a0 (Logic.vecFun [601]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g40_5_c.cond a0) = .found [[601]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A primary school whose director is recognised a pay supplement (čl. 40 st. 5), by its number of pupils. -/
structure School where
  /-- broj učenika škole, in učenik -/
  pupils : Nat
  deriving DecidableEq, Repr

/-- The measures of a `School`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading School where
  measures := Text.measures
  read s _ := s.pupils
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `School`. -/
def feat (s : School) : Features := ⟨⟩

/-- čl. 40 st. 5 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c40_5_a : Norm School Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 40 st. 5 tač. a") Text.c40_5_a []

/-- čl. 40 st. 5 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c40_5_b : Norm School Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 40 st. 5 tač. b") Text.c40_5_b []

theorem collide_c40_5_a_c40_5_b : Collide n_c40_5_a n_c40_5_b ⟨400⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 40 st. 5 tač. a only, one under čl. 40 st. 5 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c40_5_a_c40_5_b : GenuineConflictAt n_c40_5_a n_c40_5_b ⟨400⟩ :=
  ⟨collide_c40_5_a_c40_5_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨401⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.UskPson40
