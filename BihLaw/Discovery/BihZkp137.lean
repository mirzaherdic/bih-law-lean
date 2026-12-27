import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihZkp137

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-zkp-137.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Zakon o krivičnom postupku čl. 137 st. 2: longest detention between the confirmed indictment and the first-instance judgment, by the prescribed sentence.

* act: Zakon o krivičnom postupku Bosne i Hercegovine, Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18; jurisdiction `state`, rank `law`;
  version: 3/03 with the amendments to 65/18 (unofficial consolidated text).
* situation: The detention of one accused after the indictment is confirmed and before the first-instance judgment, by the longest imprisonment prescribed for the offence; offences punishable by long-term imprisonment are left out (tač. d).
* measures: propisana kazna zatvora (godina; čl. 137 st. 2 tač. a: "jednu godinu u slučaju krivičnog djela za koje je propisana kazna zatvora do pet godina").
* gap domain: every detention after the confirmation of the indictment and before the first-instance judgment for an offence punishable by imprisonment, long-term imprisonment left out (čl. 137 st. 2: "Nakon potvrđivanja optužnice i prije izricanja prvostepene presude, pritvor može trajati najduže:").
* reading: 'do pet godina' and 'do deset godina' are read as printed, at most 5 and at most 10, with no lower limit for tač. b: an offence punishable by up to five years meets both, and tač. a is the narrower rule.
* reading: 'preko deset godina' is above 10.
* not modelled (unsupported): čl. 137 st. 2 tač. d, "tri godine u slučaju krivičnog djela za koje je propisana kazna dugotrajnog zatvora": long-term imprisonment is another kind of sentence, not a number of years on this measure; read by hand: the item before it excludes it in words, so the two do not meet.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihZkp137

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o krivičnom postupku Bosne i Hercegovine (Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o krivičnom postupku Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- how long the detention may last at the longest. -/
inductive Outcome where
  /-- jednu godinu -/
  | y1
  /-- jednu godinu i šest mjeseci -/
  | y1m6
  /-- dvije godine -/
  | y2
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "propisana kazna zatvora", unit := "godina" }]

/-- čl. 137 st. 2 tač. a, its own conditions: "jednu godinu u slučaju krivičnog djela za koje je propisana kazna zatvora do pet godina" -/
def c137_2_a : FRule Features Outcome :=
  ⟨"čl. 137 st. 2 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 5 "godina"))⟩], Outcome.y1⟩
def g137_2_a : FRule Features Outcome := c137_2_a
/-- čl. 137 st. 2 tač. b, its own conditions: "jednu godinu i šest mjeseci u slučaju krivičnog djela za koje je propisana kazna zatvora do deset godina" -/
def c137_2_b : FRule Features Outcome :=
  ⟨"čl. 137 st. 2 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .le 10 "godina"))⟩], Outcome.y1m6⟩
def g137_2_b : FRule Features Outcome := c137_2_b
/-- čl. 137 st. 2 tač. c, its own conditions: "dvije godine u slučaju krivičnog djela za koje je propisana kazna zatvora preko deset godina, ali ne i kazna dugotrajnog zatvora" -/
def c137_2_c : FRule Features Outcome :=
  ⟨"čl. 137 st. 2 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 10 "godina"))⟩], Outcome.y2⟩
def g137_2_c : FRule Features Outcome := c137_2_c

def rules : List (FRule Features Outcome) :=
  [g137_2_a, g137_2_b, g137_2_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every detention after the confirmation of the indictment and before the first-instance judgment for an offence punishable by imprisonment, long-term imprisonment left out. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 137 st. 2 tač. a", "čl. 137 st. 2 tač. b"),
      ([0], "čl. 137 st. 2 tač. b", "čl. 137 st. 2 tač. a")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c137_2_a : Text.g137_2_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g137_2_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c137_2_b : Text.g137_2_b.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g137_2_b.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c137_2_c : Text.g137_2_c.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g137_2_c.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The detention of one accused after the indictment is confirmed and before the first-instance judgment, by the longest imprisonment prescribed for the offence; offences punishable by long-term imprisonment are left out (tač. d). -/
structure DetentionAfterIndictment where
  /-- propisana kazna zatvora, in godina -/
  sentence : Nat
  deriving DecidableEq, Repr

/-- The measures of a `DetentionAfterIndictment`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading DetentionAfterIndictment where
  measures := Text.measures
  read s _ := s.sentence
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `DetentionAfterIndictment`. -/
def feat (s : DetentionAfterIndictment) : Features := ⟨⟩

/-- čl. 137 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c137_2_a : Norm DetentionAfterIndictment Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 137 st. 2 tač. a") Text.c137_2_a []

/-- čl. 137 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c137_2_b : Norm DetentionAfterIndictment Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 137 st. 2 tač. b") Text.c137_2_b []

theorem collide_c137_2_a_c137_2_b : Collide n_c137_2_a n_c137_2_b ⟨0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 137 st. 2 tač. a is strictly narrower than čl. 137 st. 2 tač. b for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c137_2_a_c137_2_b : Settled n_c137_2_a n_c137_2_b :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c137_2_a_c137_2_b : ¬ GenuineConflict n_c137_2_a n_c137_2_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c137_2_a_c137_2_b)

end BihLaw.Discovery.BihZkp137
