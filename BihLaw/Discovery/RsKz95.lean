import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsKz95

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-kz-95.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Krivični zakonik čl. 95: limitation of criminal prosecution, by the imprisonment that can be imposed.

* act: Krivični zakonik Republike Srpske, Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23; jurisdiction `rs`, rank `law`;
  version: 64/17 with every amending act to 78/26 and the court decisions applied here (no official consolidated text).
* situation: every offence with imprisonment prescribed, by the heaviest prescribed length in whole years
* measures: najteža propisana kazna zatvora (godina; čl. 95 st. 1: "preko dvadeset godina").
* gap domain: every offence with imprisonment prescribed, by the heaviest prescribed length in whole years (čl. 95 st. 1: "Krivično gonjenje se ne može preduzeti kad protekne:").
* reading: The items say 'preko …' and name no upper end; read as printed each higher item lies inside the lower ones. That each length has the period of the highest item it passes is the evident reading (nested steps of one list): a raw collision of two steps is not a lead.
* reading: Long-term or life imprisonment and a fine are not lengths of this grid: they have items of their own or are named beside the lowest step.
* reading: With several penalties the heaviest counts (st. 2).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsKz95

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakonik Republike Srpske (Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the years after which prosecution may not be taken up. -/
inductive Outcome where
  /-- četrdeset godina -/
  | y40
  /-- trideset godina -/
  | y30
  /-- dvadeset pet godina -/
  | y25
  /-- dvadeset godina -/
  | y20
  /-- petnaest godina -/
  | y15
  /-- deset godina -/
  | y10
  /-- pet godina -/
  | y5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "najteža propisana kazna zatvora", unit := "godina" }]

/-- čl. 95 st. 1 tač. 1, its own conditions: "četrdeset godina od izvršenja krivičnog djela za koje se po zakonu može izreći kazna preko dvadeset godina" -/
def c95_1_1 : FRule Features Outcome :=
  ⟨"čl. 95 st. 1 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .gt 20 "godina"))⟩], Outcome.y40⟩
def g95_1_1 : FRule Features Outcome := c95_1_1
/-- čl. 95 st. 1 tač. 2, its own conditions: "trideset godina od izvršenja krivičnog djela za koje se po zakonu može izreći kazna zatvora preko petnaest godina" -/
def c95_1_2 : FRule Features Outcome :=
  ⟨"čl. 95 st. 1 tač. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 15 "godina"))⟩], Outcome.y30⟩
def g95_1_2 : FRule Features Outcome := c95_1_2
/-- čl. 95 st. 1 tač. 3, its own conditions: "dvadeset pet godina od izvršenja krivičnog djela za koje se po zakonu može izreći kazna zatvora preko deset godina" -/
def c95_1_3 : FRule Features Outcome :=
  ⟨"čl. 95 st. 1 tač. 3", [⟨fun _ => true, (.atom (.cmp 0 .gt 10 "godina"))⟩], Outcome.y25⟩
def g95_1_3 : FRule Features Outcome := c95_1_3
/-- čl. 95 st. 1 tač. 4, its own conditions: "dvadeset godina od izvršenja krivičnog djela za koje se po zakonu može izreći kazna zatvora preko pet godina" -/
def c95_1_4 : FRule Features Outcome :=
  ⟨"čl. 95 st. 1 tač. 4", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.y20⟩
def g95_1_4 : FRule Features Outcome := c95_1_4
/-- čl. 95 st. 1 tač. 5, its own conditions: "petnaest godina od izvršenja krivičnog djela za koje se po zakonu može izreći kazna zatvora preko tri godine" -/
def c95_1_5 : FRule Features Outcome :=
  ⟨"čl. 95 st. 1 tač. 5", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "godina"))⟩], Outcome.y15⟩
def g95_1_5 : FRule Features Outcome := c95_1_5
/-- čl. 95 st. 1 tač. 6, its own conditions: "deset godina od izvršenja krivičnog djela za koje se po zakonu može izreći kazna zatvora preko jedne godine" -/
def c95_1_6 : FRule Features Outcome :=
  ⟨"čl. 95 st. 1 tač. 6", [⟨fun _ => true, (.atom (.cmp 0 .gt 1 "godina"))⟩], Outcome.y10⟩
def g95_1_6 : FRule Features Outcome := c95_1_6
/-- čl. 95 st. 1 tač. 7, its own conditions: "pet godina od izvršenja krivičnog djela za koje se po zakonu može izreći kazna zatvora do jedne godine ili novčana kazna." -/
def c95_1_7 : FRule Features Outcome :=
  ⟨"čl. 95 st. 1 tač. 7", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "godina"))⟩], Outcome.y5⟩
def g95_1_7 : FRule Features Outcome := c95_1_7

def rules : List (FRule Features Outcome) :=
  [g95_1_1, g95_1_2, g95_1_3, g95_1_4, g95_1_5, g95_1_6, g95_1_7]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every offence with imprisonment prescribed, by the heaviest prescribed length in whole years. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([21], "čl. 95 st. 1 tač. 1", "čl. 95 st. 1 tač. 2"),
      ([21], "čl. 95 st. 1 tač. 1", "čl. 95 st. 1 tač. 3"),
      ([21], "čl. 95 st. 1 tač. 1", "čl. 95 st. 1 tač. 4"),
      ([21], "čl. 95 st. 1 tač. 1", "čl. 95 st. 1 tač. 5"),
      ([21], "čl. 95 st. 1 tač. 1", "čl. 95 st. 1 tač. 6"),
      ([21], "čl. 95 st. 1 tač. 2", "čl. 95 st. 1 tač. 1"),
      ([21], "čl. 95 st. 1 tač. 2", "čl. 95 st. 1 tač. 3"),
      ([21], "čl. 95 st. 1 tač. 2", "čl. 95 st. 1 tač. 4"),
      ([21], "čl. 95 st. 1 tač. 2", "čl. 95 st. 1 tač. 5"),
      ([21], "čl. 95 st. 1 tač. 2", "čl. 95 st. 1 tač. 6"),
      ([21], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 1"),
      ([21], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 2"),
      ([21], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 4"),
      ([21], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 5"),
      ([21], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 6"),
      ([21], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 1"),
      ([21], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 2"),
      ([21], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 3"),
      ([21], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 5"),
      ([21], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 6"),
      ([21], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 1"),
      ([21], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 2"),
      ([21], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 3"),
      ([21], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 4"),
      ([21], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 6"),
      ([21], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 1"),
      ([21], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 2"),
      ([21], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 3"),
      ([21], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 4"),
      ([21], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 5"),
      ([16], "čl. 95 st. 1 tač. 2", "čl. 95 st. 1 tač. 3"),
      ([16], "čl. 95 st. 1 tač. 2", "čl. 95 st. 1 tač. 4"),
      ([16], "čl. 95 st. 1 tač. 2", "čl. 95 st. 1 tač. 5"),
      ([16], "čl. 95 st. 1 tač. 2", "čl. 95 st. 1 tač. 6"),
      ([16], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 2"),
      ([16], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 4"),
      ([16], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 5"),
      ([16], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 6"),
      ([16], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 2"),
      ([16], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 3"),
      ([16], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 5"),
      ([16], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 6"),
      ([16], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 2"),
      ([16], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 3"),
      ([16], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 4"),
      ([16], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 6"),
      ([16], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 2"),
      ([16], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 3"),
      ([16], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 4"),
      ([16], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 5"),
      ([11], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 4"),
      ([11], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 5"),
      ([11], "čl. 95 st. 1 tač. 3", "čl. 95 st. 1 tač. 6"),
      ([11], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 3"),
      ([11], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 5"),
      ([11], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 6"),
      ([11], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 3"),
      ([11], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 4"),
      ([11], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 6"),
      ([11], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 3"),
      ([11], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 4"),
      ([11], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 5"),
      ([6], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 5"),
      ([6], "čl. 95 st. 1 tač. 4", "čl. 95 st. 1 tač. 6"),
      ([6], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 4"),
      ([6], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 6"),
      ([6], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 4"),
      ([6], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 5"),
      ([4], "čl. 95 st. 1 tač. 5", "čl. 95 st. 1 tač. 6"),
      ([4], "čl. 95 st. 1 tač. 6", "čl. 95 st. 1 tač. 5")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c95_1_1 : Text.g95_1_1.Holds a0 (Logic.vecFun [21]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g95_1_1.cond a0) = .found [[21]] by decide)
    (List.Mem.head _)

theorem text_reach_c95_1_2 : Text.g95_1_2.Holds a0 (Logic.vecFun [16]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g95_1_2.cond a0) = .found [[16]] by decide)
    (List.Mem.head _)

theorem text_reach_c95_1_3 : Text.g95_1_3.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g95_1_3.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c95_1_4 : Text.g95_1_4.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g95_1_4.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c95_1_5 : Text.g95_1_5.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g95_1_5.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c95_1_6 : Text.g95_1_6.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g95_1_6.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c95_1_7 : Text.g95_1_7.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g95_1_7.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- every offence with imprisonment prescribed, by the heaviest prescribed length in whole years -/
structure Prescribed where
  /-- najteža propisana kazna zatvora, in godina -/
  length : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Prescribed`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Prescribed where
  measures := Text.measures
  read s _ := s.length
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Prescribed`. -/
def feat (s : Prescribed) : Features := ⟨⟩

/-- čl. 95 st. 1 tač. 1, a duty with no exception written elsewhere. -/
abbrev n_c95_1_1 : Norm Prescribed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 95 st. 1 tač. 1") Text.c95_1_1 []

/-- čl. 95 st. 1 tač. 2, a duty with no exception written elsewhere. -/
abbrev n_c95_1_2 : Norm Prescribed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 95 st. 1 tač. 2") Text.c95_1_2 []

/-- čl. 95 st. 1 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c95_1_3 : Norm Prescribed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 95 st. 1 tač. 3") Text.c95_1_3 []

/-- čl. 95 st. 1 tač. 4, a duty with no exception written elsewhere. -/
abbrev n_c95_1_4 : Norm Prescribed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 95 st. 1 tač. 4") Text.c95_1_4 []

/-- čl. 95 st. 1 tač. 5, a duty with no exception written elsewhere. -/
abbrev n_c95_1_5 : Norm Prescribed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 95 st. 1 tač. 5") Text.c95_1_5 []

/-- čl. 95 st. 1 tač. 6, a duty with no exception written elsewhere. -/
abbrev n_c95_1_6 : Norm Prescribed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 95 st. 1 tač. 6") Text.c95_1_6 []

theorem collide_c95_1_1_c95_1_2 : Collide n_c95_1_1 n_c95_1_2 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 1 is strictly narrower than čl. 95 st. 1 tač. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_1_c95_1_2 : Settled n_c95_1_1 n_c95_1_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_1_c95_1_2 : ¬ GenuineConflict n_c95_1_1 n_c95_1_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_1_c95_1_2)

theorem collide_c95_1_1_c95_1_3 : Collide n_c95_1_1 n_c95_1_3 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 1 is strictly narrower than čl. 95 st. 1 tač. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_1_c95_1_3 : Settled n_c95_1_1 n_c95_1_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_1_c95_1_3 : ¬ GenuineConflict n_c95_1_1 n_c95_1_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_1_c95_1_3)

theorem collide_c95_1_1_c95_1_4 : Collide n_c95_1_1 n_c95_1_4 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 1 is strictly narrower than čl. 95 st. 1 tač. 4 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_1_c95_1_4 : Settled n_c95_1_1 n_c95_1_4 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_1_c95_1_4 : ¬ GenuineConflict n_c95_1_1 n_c95_1_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_1_c95_1_4)

theorem collide_c95_1_1_c95_1_5 : Collide n_c95_1_1 n_c95_1_5 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 1 is strictly narrower than čl. 95 st. 1 tač. 5 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_1_c95_1_5 : Settled n_c95_1_1 n_c95_1_5 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_1_c95_1_5 : ¬ GenuineConflict n_c95_1_1 n_c95_1_5 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_1_c95_1_5)

theorem collide_c95_1_1_c95_1_6 : Collide n_c95_1_1 n_c95_1_6 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 1 is strictly narrower than čl. 95 st. 1 tač. 6 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_1_c95_1_6 : Settled n_c95_1_1 n_c95_1_6 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_1_c95_1_6 : ¬ GenuineConflict n_c95_1_1 n_c95_1_6 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_1_c95_1_6)

theorem collide_c95_1_2_c95_1_3 : Collide n_c95_1_2 n_c95_1_3 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 2 is strictly narrower than čl. 95 st. 1 tač. 3 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_2_c95_1_3 : Settled n_c95_1_2 n_c95_1_3 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_2_c95_1_3 : ¬ GenuineConflict n_c95_1_2 n_c95_1_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_2_c95_1_3)

theorem collide_c95_1_2_c95_1_4 : Collide n_c95_1_2 n_c95_1_4 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 2 is strictly narrower than čl. 95 st. 1 tač. 4 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_2_c95_1_4 : Settled n_c95_1_2 n_c95_1_4 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_2_c95_1_4 : ¬ GenuineConflict n_c95_1_2 n_c95_1_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_2_c95_1_4)

theorem collide_c95_1_2_c95_1_5 : Collide n_c95_1_2 n_c95_1_5 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 2 is strictly narrower than čl. 95 st. 1 tač. 5 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_2_c95_1_5 : Settled n_c95_1_2 n_c95_1_5 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_2_c95_1_5 : ¬ GenuineConflict n_c95_1_2 n_c95_1_5 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_2_c95_1_5)

theorem collide_c95_1_2_c95_1_6 : Collide n_c95_1_2 n_c95_1_6 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 2 is strictly narrower than čl. 95 st. 1 tač. 6 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_2_c95_1_6 : Settled n_c95_1_2 n_c95_1_6 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_2_c95_1_6 : ¬ GenuineConflict n_c95_1_2 n_c95_1_6 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_2_c95_1_6)

theorem collide_c95_1_3_c95_1_4 : Collide n_c95_1_3 n_c95_1_4 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 3 is strictly narrower than čl. 95 st. 1 tač. 4 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_3_c95_1_4 : Settled n_c95_1_3 n_c95_1_4 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_3_c95_1_4 : ¬ GenuineConflict n_c95_1_3 n_c95_1_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_3_c95_1_4)

theorem collide_c95_1_3_c95_1_5 : Collide n_c95_1_3 n_c95_1_5 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 3 is strictly narrower than čl. 95 st. 1 tač. 5 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_3_c95_1_5 : Settled n_c95_1_3 n_c95_1_5 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_3_c95_1_5 : ¬ GenuineConflict n_c95_1_3 n_c95_1_5 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_3_c95_1_5)

theorem collide_c95_1_3_c95_1_6 : Collide n_c95_1_3 n_c95_1_6 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 3 is strictly narrower than čl. 95 st. 1 tač. 6 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_3_c95_1_6 : Settled n_c95_1_3 n_c95_1_6 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_3_c95_1_6 : ¬ GenuineConflict n_c95_1_3 n_c95_1_6 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_3_c95_1_6)

theorem collide_c95_1_4_c95_1_5 : Collide n_c95_1_4 n_c95_1_5 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 4 is strictly narrower than čl. 95 st. 1 tač. 5 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_4_c95_1_5 : Settled n_c95_1_4 n_c95_1_5 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_4_c95_1_5 : ¬ GenuineConflict n_c95_1_4 n_c95_1_5 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_4_c95_1_5)

theorem collide_c95_1_4_c95_1_6 : Collide n_c95_1_4 n_c95_1_6 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 4 is strictly narrower than čl. 95 st. 1 tač. 6 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_4_c95_1_6 : Settled n_c95_1_4 n_c95_1_6 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_4_c95_1_6 : ¬ GenuineConflict n_c95_1_4 n_c95_1_6 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_4_c95_1_6)

theorem collide_c95_1_5_c95_1_6 : Collide n_c95_1_5 n_c95_1_6 ⟨21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 95 st. 1 tač. 5 is strictly narrower than čl. 95 st. 1 tač. 6 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c95_1_5_c95_1_6 : Settled n_c95_1_5 n_c95_1_6 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c95_1_5_c95_1_6 : ¬ GenuineConflict n_c95_1_5 n_c95_1_6 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c95_1_5_c95_1_6)

end BihLaw.Discovery.RsKz95
