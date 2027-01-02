import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz17

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-17.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 17: limitation of the execution of a penalty, by the imprisonment imposed.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: every sentence of imprisonment imposed, by its length in whole years
* measures: izrečena kazna zatvora (godina; čl. 17: "preko deset godina").
* gap domain: every sentence of imprisonment imposed, by its length in whole years (čl. 17: "Ako u ovom zakonu nije drukčije propisano, izrečena se kazna neće izvršiti kad od dana pravosnažnosti presude kojom je kazna izrečena protekne:").
* reading: The items say 'preko …' and name no upper end; read as printed each higher item lies inside the lower ones. That each length has the period of the highest item it passes is the evident reading (nested steps of one list): a raw collision of two steps is not a lead.
* reading: Long-term or life imprisonment and a fine are not lengths of this grid: they have items of their own or are named beside the lowest step.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz17

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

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
  /-- dvadeset godina -/
  | y20
  /-- petnaest godina -/
  | y15
  /-- deset godina -/
  | y10
  /-- pet godina -/
  | y5
  /-- tri godine -/
  | y3
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "izrečena kazna zatvora", unit := "godina" }]

/-- čl. 17 tač. b, its own conditions: "dvadeset godina ako je izrečena kazna zatvora preko deset godina" -/
def c17_b : FRule Features Outcome :=
  ⟨"čl. 17 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .gt 10 "godina"))⟩], Outcome.y20⟩
def g17_b : FRule Features Outcome := c17_b
/-- čl. 17 tač. c, its own conditions: "petnaest godina ako je izrečena kazna zatvora preko pet godina" -/
def c17_c : FRule Features Outcome :=
  ⟨"čl. 17 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.y15⟩
def g17_c : FRule Features Outcome := c17_c
/-- čl. 17 tač. d, its own conditions: "deset godina ako je izrečena kazna zatvora preko tri godine" -/
def c17_d : FRule Features Outcome :=
  ⟨"čl. 17 tač. d", [⟨fun _ => true, (.atom (.cmp 0 .gt 3 "godina"))⟩], Outcome.y10⟩
def g17_d : FRule Features Outcome := c17_d
/-- čl. 17 tač. e, its own conditions: "pet godina ako je izrečena kazna zatvora preko jedne godine" -/
def c17_e : FRule Features Outcome :=
  ⟨"čl. 17 tač. e", [⟨fun _ => true, (.atom (.cmp 0 .gt 1 "godina"))⟩], Outcome.y5⟩
def g17_e : FRule Features Outcome := c17_e
/-- čl. 17 tač. f, its own conditions: "tri godine ako je izrečena kazna zatvora do jedne godine ili novčana kazna." -/
def c17_f : FRule Features Outcome :=
  ⟨"čl. 17 tač. f", [⟨fun _ => true, (.atom (.cmp 0 .le 1 "godina"))⟩], Outcome.y3⟩
def g17_f : FRule Features Outcome := c17_f

def rules : List (FRule Features Outcome) :=
  [g17_b, g17_c, g17_d, g17_e, g17_f]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every sentence of imprisonment imposed, by its length in whole years. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([11], "čl. 17 tač. b", "čl. 17 tač. c"),
      ([11], "čl. 17 tač. b", "čl. 17 tač. d"),
      ([11], "čl. 17 tač. b", "čl. 17 tač. e"),
      ([11], "čl. 17 tač. c", "čl. 17 tač. b"),
      ([11], "čl. 17 tač. c", "čl. 17 tač. d"),
      ([11], "čl. 17 tač. c", "čl. 17 tač. e"),
      ([11], "čl. 17 tač. d", "čl. 17 tač. b"),
      ([11], "čl. 17 tač. d", "čl. 17 tač. c"),
      ([11], "čl. 17 tač. d", "čl. 17 tač. e"),
      ([11], "čl. 17 tač. e", "čl. 17 tač. b"),
      ([11], "čl. 17 tač. e", "čl. 17 tač. c"),
      ([11], "čl. 17 tač. e", "čl. 17 tač. d"),
      ([6], "čl. 17 tač. c", "čl. 17 tač. d"),
      ([6], "čl. 17 tač. c", "čl. 17 tač. e"),
      ([6], "čl. 17 tač. d", "čl. 17 tač. c"),
      ([6], "čl. 17 tač. d", "čl. 17 tač. e"),
      ([6], "čl. 17 tač. e", "čl. 17 tač. c"),
      ([6], "čl. 17 tač. e", "čl. 17 tač. d"),
      ([4], "čl. 17 tač. d", "čl. 17 tač. e"),
      ([4], "čl. 17 tač. e", "čl. 17 tač. d")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c17_b : Text.g17_b.Holds a0 (Logic.vecFun [11]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_b.cond a0) = .found [[11]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_c : Text.g17_c.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_c.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_d : Text.g17_d.Holds a0 (Logic.vecFun [4]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_d.cond a0) = .found [[4]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_e : Text.g17_e.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_e.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c17_f : Text.g17_f.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g17_f.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- every sentence of imprisonment imposed, by its length in whole years -/
structure Imposed where
  /-- izrečena kazna zatvora, in godina -/
  length : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Imposed`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Imposed where
  measures := Text.measures
  read s _ := s.length
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Imposed`. -/
def feat (s : Imposed) : Features := ⟨⟩

/-- čl. 17 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c17_b : Norm Imposed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 17 tač. b") Text.c17_b []

/-- čl. 17 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c17_c : Norm Imposed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 17 tač. c") Text.c17_c []

/-- čl. 17 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c17_d : Norm Imposed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 17 tač. d") Text.c17_d []

/-- čl. 17 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c17_e : Norm Imposed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 17 tač. e") Text.c17_e []

theorem collide_c17_b_c17_c : Collide n_c17_b n_c17_c ⟨11⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 17 tač. b is strictly narrower than čl. 17 tač. c for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c17_b_c17_c : Settled n_c17_b n_c17_c :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c17_b_c17_c : ¬ GenuineConflict n_c17_b n_c17_c :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c17_b_c17_c)

theorem collide_c17_b_c17_d : Collide n_c17_b n_c17_d ⟨11⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 17 tač. b is strictly narrower than čl. 17 tač. d for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c17_b_c17_d : Settled n_c17_b n_c17_d :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c17_b_c17_d : ¬ GenuineConflict n_c17_b n_c17_d :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c17_b_c17_d)

theorem collide_c17_b_c17_e : Collide n_c17_b n_c17_e ⟨11⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 17 tač. b is strictly narrower than čl. 17 tač. e for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c17_b_c17_e : Settled n_c17_b n_c17_e :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c17_b_c17_e : ¬ GenuineConflict n_c17_b n_c17_e :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c17_b_c17_e)

theorem collide_c17_c_c17_d : Collide n_c17_c n_c17_d ⟨11⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 17 tač. c is strictly narrower than čl. 17 tač. d for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c17_c_c17_d : Settled n_c17_c n_c17_d :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c17_c_c17_d : ¬ GenuineConflict n_c17_c n_c17_d :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c17_c_c17_d)

theorem collide_c17_c_c17_e : Collide n_c17_c n_c17_e ⟨11⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 17 tač. c is strictly narrower than čl. 17 tač. e for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c17_c_c17_e : Settled n_c17_c n_c17_e :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c17_c_c17_e : ¬ GenuineConflict n_c17_c n_c17_e :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c17_c_c17_e)

theorem collide_c17_d_c17_e : Collide n_c17_d n_c17_e ⟨11⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 17 tač. d is strictly narrower than čl. 17 tač. e for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c17_d_c17_e : Settled n_c17_d n_c17_e :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨2⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c17_d_c17_e : ¬ GenuineConflict n_c17_d n_c17_e :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c17_d_c17_e)

end BihLaw.Discovery.FbihKz17
