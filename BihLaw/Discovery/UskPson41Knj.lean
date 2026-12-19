import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskPson41Knj

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-pson-41-knj.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Pedagoški standardi i normativi za osnovno obrazovanje čl. 41 st. 3: the bookkeeper's share of a post by the number of pupils.

* act: Pedagoški standardi i normativi za osnovno obrazovanje, Službeni glasnik Unsko-sanskog kantona 20/24; jurisdiction `canton-unsko-sanski`, rank `bylaw`;
  version: 20/24 as published (no amending act found, BIH-0270).
* situation: A school whose bookkeeper posts are recognised under čl. 41 st. 3, by its number of pupils.
* measures: broj učenika škole (učenik; čl. 41 st. 3: "Škola koja ima do 300 učenika, priznaje joj se 0,33 izvršioca.").
* gap domain: every school: st. 2 fixes the number of bookkeeper posts of every school by its number of pupils ('Ovisno o veličini škole, odnosno o broju učenika, broj izvršilaca knjigovođa se utvrđuje') (čl. 41 st. 2: "Ovisno o veličini škole, odnosno o broju učenika, broj izvršilaca knjigovođa se utvrđuje u rasponu od 0,33 do 1 izvršioca.").
* reading: Measure: the school's number of pupils, a whole count. 'do 300 učenika' and 'od 300 do 600 učenika' are read inclusively ('do', 'od'), 'više od 600 učenika' strictly; the primary standards write 'manje od 250' where they mean below (čl. 11 st. 5), so 'do' is not read as 'manje od'.
* reading: The outcome is the base share recognised under st. 3; st. 2 says the number is determined by the pupil count, so two different shares for one school clash (Outcomes.exact). The shares čl. 42 st. 2–5 add (classes above the optimum, an inclusion centre, extended stay, adult education) are separate and not on this grid.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskPson41Knj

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

/-- the bookkeeper's share of a post recognised to the school (izvršilaca knjigovođa). -/
inductive Outcome where
  /-- 0,33 izvršioca -/
  | k33
  /-- 0,66 izvršioca -/
  | k66
  /-- 1 izvršilac -/
  | k100
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj učenika škole", unit := "učenik" }]

/-- čl. 41 st. 3 sentence 1, its own conditions: "Škola koja ima do 300 učenika, priznaje joj se 0,33 izvršioca." -/
def c41_3_s1 : FRule Features Outcome :=
  ⟨"čl. 41 st. 3 sentence 1", [⟨fun _ => true, (.atom (.cmp 0 .le 300 "učenik"))⟩], Outcome.k33⟩
def g41_3_s1 : FRule Features Outcome := c41_3_s1
/-- čl. 41 st. 3 sentence 2, its own conditions: "Škola koja ima od 300 do 600 učenika, priznaje joj se 0,66 izvršioca." -/
def c41_3_s2 : FRule Features Outcome :=
  ⟨"čl. 41 st. 3 sentence 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 300 "učenik")) (.atom (.cmp 0 .le 600 "učenik")))⟩], Outcome.k66⟩
def g41_3_s2 : FRule Features Outcome := c41_3_s2
/-- čl. 41 st. 3 sentence 3, its own conditions: "Škola koja ima više od 600 učenika, priznaje joj se 1 izvršilac." -/
def c41_3_s3 : FRule Features Outcome :=
  ⟨"čl. 41 st. 3 sentence 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 600 "učenik"))⟩], Outcome.k100⟩
def g41_3_s3 : FRule Features Outcome := c41_3_s3

def rules : List (FRule Features Outcome) :=
  [g41_3_s1, g41_3_s2, g41_3_s3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every school: st. 2 fixes the number of bookkeeper posts of every school by its number of pupils ('Ovisno o veličini škole, odnosno o broju učenika, broj izvršilaca knjigovođa se utvrđuje'). -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([300], "čl. 41 st. 3 sentence 1", "čl. 41 st. 3 sentence 2"),
      ([300], "čl. 41 st. 3 sentence 2", "čl. 41 st. 3 sentence 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c41_3_s1 : Text.g41_3_s1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_3_s1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_3_s2 : Text.g41_3_s2.Holds a0 (Logic.vecFun [300]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_3_s2.cond a0) = .found [[300]] by decide)
    (List.Mem.head _)

theorem text_reach_c41_3_s3 : Text.g41_3_s3.Holds a0 (Logic.vecFun [601]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_3_s3.cond a0) = .found [[601]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A school whose bookkeeper posts are recognised under čl. 41 st. 3, by its number of pupils. -/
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

/-- čl. 41 st. 3 sentence 1, a duty with no exception written elsewhere. -/
abbrev n_c41_3_s1 : Norm School Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 41 st. 3 sentence 1") Text.c41_3_s1 []

/-- čl. 41 st. 3 sentence 2, a duty with no exception written elsewhere. -/
abbrev n_c41_3_s2 : Norm School Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 41 st. 3 sentence 2") Text.c41_3_s2 []

theorem collide_c41_3_s1_c41_3_s2 : Collide n_c41_3_s1 n_c41_3_s2 ⟨300⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 41 st. 3 sentence 1 only, one under čl. 41 st. 3 sentence 2 only): no
priority rule settles the collision. -/
theorem genuine_c41_3_s1_c41_3_s2 : GenuineConflictAt n_c41_3_s1 n_c41_3_s2 ⟨300⟩ :=
  ⟨collide_c41_3_s1_c41_3_s2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨301⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.UskPson41Knj
