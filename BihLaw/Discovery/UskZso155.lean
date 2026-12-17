import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.UskZso155

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/usk-zso-155.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

USK Zakon o srednjem obrazovanju čl. 155 st. 1: the share of a full norm at which a public secondary school may have an assistant director, by the number of pupils.

* act: Zakon o srednjem obrazovanju, Službeni glasnik Unsko-sanskog kantona 29/25; jurisdiction `canton-unsko-sanski`, rank `law`;
  version: 29/25 as published (no amending law found).
* situation: A public secondary school (javna ustanova), by its number of pupils.
* measures: broj učenika (učenik; čl. 155 st. 1 tač. b: "škola koja ima od 200 do 300 učenika").
* gap domain: every public secondary school with at least 150 pupils: the three items of st. 1 give a share for 'od 150' pupils upward; below 150 the law gives no assistant director, which is not a gap (čl. 155 st. 1 tač. c: "škola koja ima od 150 do 200 učenika").
* reading: Measure: the school's number of pupils. 'preko 300' is above 300 (MH-508); 'od 200 do 300' and 'od 150 do 200' are inclusive at both ends, as 'od … do' reads elsewhere in the law's ladders, so tač. a and b meet at no value and tač. b and c both take exactly 200 pupils.
* reading: The outcome is the share of a norm at which the school may have an assistant director; the items answer one question for one school. Whether two items that meet at one number of pupils clash is read after the search: both are permissions ('može imati').
* not modelled (unsupported): čl. 155 st. 2, "Pomoćnik direktora ustanove pomaže direktoru u organizovanju odgojno-obrazovnog rada.": the assistant's duties: no count.
* not modelled (unsupported): čl. 155 st. 3, "Poslovi i zadaci pomoćnika direktora bliže se utvrđuju pravilima škole.": a delegation to the school's rules.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.UskZso155

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o srednjem obrazovanju (Službeni glasnik Unsko-sanskog kantona 29/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o srednjem obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 29/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the share of a full norm (norma izvršilaca) at which the school may have an assistant director. -/
inductive Outcome where
  /-- 100% norme izvršilaca -/
  | n100
  /-- 50% norme izvršilaca -/
  | n50
  /-- 20% norme izvršilaca -/
  | n20
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "broj učenika", unit := "učenik" }]

/-- čl. 155 st. 1 tač. a, its own conditions: "a) škola koja ima preko 300 učenika – 100% norme izvršilaca," -/
def c155_1_a : FRule Features Outcome :=
  ⟨"čl. 155 st. 1 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .gt 300 "učenik"))⟩], Outcome.n100⟩
def g155_1_a : FRule Features Outcome := c155_1_a
/-- čl. 155 st. 1 tač. b, its own conditions: "b) škola koja ima od 200 do 300 učenika – 50% norme izvršilaca," -/
def c155_1_b : FRule Features Outcome :=
  ⟨"čl. 155 st. 1 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 200 "učenik")) (.atom (.cmp 0 .le 300 "učenik")))⟩], Outcome.n50⟩
def g155_1_b : FRule Features Outcome := c155_1_b
/-- čl. 155 st. 1 tač. c, its own conditions: "c) škola koja ima od 150 do 200 učenika – 20% norme izvršilaca." -/
def c155_1_c : FRule Features Outcome :=
  ⟨"čl. 155 st. 1 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 150 "učenik")) (.atom (.cmp 0 .le 200 "učenik")))⟩], Outcome.n20⟩
def g155_1_c : FRule Features Outcome := c155_1_c

def rules : List (FRule Features Outcome) :=
  [g155_1_a, g155_1_b, g155_1_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every public secondary school with at least 150 pupils: the three items of st. 1 give a share for 'od 150' pupils upward; below 150 the law gives no assistant director, which is not a gap. -/
def domain : Condition := (.atom (.cmp 0 .ge 150 "učenik"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([200], "čl. 155 st. 1 tač. b", "čl. 155 st. 1 tač. c"),
      ([200], "čl. 155 st. 1 tač. c", "čl. 155 st. 1 tač. b")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c155_1_a : Text.g155_1_a.Holds a0 (Logic.vecFun [301]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g155_1_a.cond a0) = .found [[301]] by decide)
    (List.Mem.head _)

theorem text_reach_c155_1_b : Text.g155_1_b.Holds a0 (Logic.vecFun [200]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g155_1_b.cond a0) = .found [[200]] by decide)
    (List.Mem.head _)

theorem text_reach_c155_1_c : Text.g155_1_c.Holds a0 (Logic.vecFun [150]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g155_1_c.cond a0) = .found [[150]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A public secondary school (javna ustanova), by its number of pupils. -/
structure School where
  /-- broj učenika, in učenik -/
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

/-- čl. 155 st. 1 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c155_1_b : Norm School Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 155 st. 1 tač. b") Text.c155_1_b []

/-- čl. 155 st. 1 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c155_1_c : Norm School Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 155 st. 1 tač. c") Text.c155_1_c []

theorem collide_c155_1_b_c155_1_c : Collide n_c155_1_b n_c155_1_c ⟨200⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 155 st. 1 tač. b only, one under čl. 155 st. 1 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c155_1_b_c155_1_c : GenuineConflictAt n_c155_1_b n_c155_1_c ⟨200⟩ :=
  ⟨collide_c155_1_b_c155_1_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨201⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨150⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.UskZso155
