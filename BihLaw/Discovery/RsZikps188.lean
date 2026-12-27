import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZikps188

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zikps-188.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS law on the execution of sanctions čl. 188 st. 2: waiting time before a new request for conditional release, by the length of the sentence.

* act: Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske, Službeni glasnik Republike Srpske 63/18, 55/23, 29/26; jurisdiction `rs`, rank `law`;
  version: 63/18 with 55/23 and 29/26 applied in this project (no official consolidated text).
* situation: A prisoner whose conditional release was refused, by the length of the sentence in years.
* measures: trajanje kazne zatvora (godina; čl. 188 st. 2: "U slučaju odbijanja prijedloga ili molbe za uslovni otpust, novi prijedlog ili molba ne može se podnijeti prije isteka četiri mjeseca, ako je riječ o kazni zatvora do dvije godine").
* gap domain: every prison sentence (čl. 188 st. 2: "U slučaju odbijanja prijedloga ili molbe za uslovni otpust").
* reading: Lengths are counted in whole years; a sentence of some years and months behaves like the next whole year above the threshold.
* reading: 'do dvije godine' includes two years, as in the certified findings on 'do'; 'od dvije godine i više' includes them in terms.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZikps188

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske (Službeni glasnik Republike Srpske 63/18, 55/23, 29/26). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o izvršenju krivičnih i prekršajnih sankcija Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 63/18, 55/23, 29/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- time before which no new request or proposal may be filed. -/
inductive Outcome where
  /-- četiri mjeseca -/
  | m4
  /-- šest mjeseci -/
  | m6
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "trajanje kazne zatvora", unit := "godina" }]

/-- čl. 188 st. 2 clause 1, its own conditions: "U slučaju odbijanja prijedloga ili molbe za uslovni otpust, novi prijedlog ili molba ne može se podnijeti prije isteka četiri mjeseca, ako je riječ o kazni zatvora do dvije godine" -/
def c188_2_k1 : FRule Features Outcome :=
  ⟨"čl. 188 st. 2 clause 1", [⟨fun _ => true, (.atom (.cmp 0 .le 2 "godina"))⟩], Outcome.m4⟩
def g188_2_k1 : FRule Features Outcome := c188_2_k1
/-- čl. 188 st. 2 clause 2, its own conditions: "šest mjeseci, ako je riječ o kazni zatvora od dvije godine i više, računajući od dana konačnosti rješenja." -/
def c188_2_k2 : FRule Features Outcome :=
  ⟨"čl. 188 st. 2 clause 2", [⟨fun _ => true, (.atom (.cmp 0 .ge 2 "godina"))⟩], Outcome.m6⟩
def g188_2_k2 : FRule Features Outcome := c188_2_k2

def rules : List (FRule Features Outcome) :=
  [g188_2_k1, g188_2_k2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every prison sentence. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([2], "čl. 188 st. 2 clause 1", "čl. 188 st. 2 clause 2"),
      ([2], "čl. 188 st. 2 clause 2", "čl. 188 st. 2 clause 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c188_2_k1 : Text.g188_2_k1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g188_2_k1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c188_2_k2 : Text.g188_2_k2.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g188_2_k2.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A prisoner whose conditional release was refused, by the length of the sentence in years. -/
structure NewRequest where
  /-- trajanje kazne zatvora, in godina -/
  length : Nat
  deriving DecidableEq, Repr

/-- The measures of a `NewRequest`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading NewRequest where
  measures := Text.measures
  read s _ := s.length
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `NewRequest`. -/
def feat (s : NewRequest) : Features := ⟨⟩

/-- čl. 188 st. 2 clause 1, a duty with no exception written elsewhere. -/
abbrev n_c188_2_k1 : Norm NewRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 188 st. 2 clause 1") Text.c188_2_k1 []

/-- čl. 188 st. 2 clause 2, a duty with no exception written elsewhere. -/
abbrev n_c188_2_k2 : Norm NewRequest Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 188 st. 2 clause 2") Text.c188_2_k2 []

theorem collide_c188_2_k1_c188_2_k2 : Collide n_c188_2_k1 n_c188_2_k2 ⟨2⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 188 st. 2 clause 1 only, one under čl. 188 st. 2 clause 2 only): no
priority rule settles the collision. -/
theorem genuine_c188_2_k1_c188_2_k2 : GenuineConflictAt n_c188_2_k1 n_c188_2_k2 ⟨2⟩ :=
  ⟨collide_c188_2_k1_c188_2_k2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.RsZikps188
