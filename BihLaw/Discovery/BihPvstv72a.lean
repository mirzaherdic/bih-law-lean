import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihPvstv72a

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-pvstv-72a.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Rules of procedure of the High Judicial and Prosecutorial Council čl. 72a st. 3: points of a candidate for legal associate, by years of experience.

* act: Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine, Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26; jurisdiction `state`, rank `bylaw`;
  version: the corpus text (MH-1794, MH-1804): 55/13 with the amending acts up to 66/26 applied.
* situation: A candidate for legal associate, by the years of experience in legal work after graduation.
* measures: radno iskustvo na pravnim poslovima nakon diplomiranja (godina) (godina; čl. 72a st. 3 tač. a: "radno iskustvo u trajanju do 2 godine").
* gap domain: every candidate for legal associate (čl. 72a st. 3: "ocjena se dodjeljuje za radno iskustvo na pravnim poslovima stečeno nakon diplomiranja, i to na sljedeći način:").
* reading: The items are encoded as written, 'do' as up to with no lower end, so tač. a to d are nested and collide below their upper ends. Read as a ladder (each step begins above the one before) nothing collides: on the literal reading tač. b, c and d would each give a second, higher number of points to a candidate with one year, which no scale of 1 to 5 points can mean. The raw collisions are therefore dropped in the reread (documentation/leads/mh-1805-judicial-council-rules-of-procedure.md).
* not modelled (unsupported): čl. 72a st. 1 tač. b, "2 boda za prosjek ocjena od 6,5 do 7,5, odnosno prosjek ocjena od 2,5 do 3": averages with decimals: not a whole measure; read by hand, neighbouring bands share their ends.
* not modelled (unsupported): čl. 72a st. 2 tač. c, "3 boda za objavljeni stručni rad": activities that can stand side by side, without a rule for several; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihPvstv72a

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine (Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Poslovnik Visokog sudskog i tužilačkog vijeća Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 55/13, 96/13, 46/14, 61/14, 78/14, 27/15, 46/15, 93/16, 48/17, 88/17, 41/18, 64/18, 12/21, 26/21, 35/21, 68/21, 1/22, 26/23, 83/23, 9/24, 27/24, 72/24, 79/25, 27/26, 63/26, 66/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the points for previous experience. -/
inductive Outcome where
  /-- 1 bod -/
  | p1
  /-- 2 boda -/
  | p2
  /-- 3 boda -/
  | p3
  /-- 4 boda -/
  | p4
  /-- 5 bodova -/
  | p5
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radno iskustvo na pravnim poslovima nakon diplomiranja (godina)", unit := "godina" }]

/-- čl. 72a st. 3 tač. a, its own conditions: "1 bod za radno iskustvo u trajanju do 2 godine" -/
def c72a_3_a : FRule Features Outcome :=
  ⟨"čl. 72a st. 3 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 2 "godina"))⟩], Outcome.p1⟩
def g72a_3_a : FRule Features Outcome := c72a_3_a
/-- čl. 72a st. 3 tač. b, its own conditions: "2 boda za radno iskustvo u trajanju do 3 godine" -/
def c72a_3_b : FRule Features Outcome :=
  ⟨"čl. 72a st. 3 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .le 3 "godina"))⟩], Outcome.p2⟩
def g72a_3_b : FRule Features Outcome := c72a_3_b
/-- čl. 72a st. 3 tač. c, its own conditions: "3 boda za radno iskustvo u trajanju do 4 godine" -/
def c72a_3_c : FRule Features Outcome :=
  ⟨"čl. 72a st. 3 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .le 4 "godina"))⟩], Outcome.p3⟩
def g72a_3_c : FRule Features Outcome := c72a_3_c
/-- čl. 72a st. 3 tač. d, its own conditions: "4 boda za radno iskustvo u trajanju do 5 godina" -/
def c72a_3_d : FRule Features Outcome :=
  ⟨"čl. 72a st. 3 tač. d", [⟨fun _ => true, (.atom (.cmp 0 .le 5 "godina"))⟩], Outcome.p4⟩
def g72a_3_d : FRule Features Outcome := c72a_3_d
/-- čl. 72a st. 3 tač. e, its own conditions: "5 bodova za radno iskustvo u trajanju preko 5 godina" -/
def c72a_3_e : FRule Features Outcome :=
  ⟨"čl. 72a st. 3 tač. e", [⟨fun _ => true, (.atom (.cmp 0 .gt 5 "godina"))⟩], Outcome.p5⟩
def g72a_3_e : FRule Features Outcome := c72a_3_e

def rules : List (FRule Features Outcome) :=
  [g72a_3_a, g72a_3_b, g72a_3_c, g72a_3_d, g72a_3_e]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every candidate for legal associate. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 72a st. 3 tač. a", "čl. 72a st. 3 tač. b"),
      ([0], "čl. 72a st. 3 tač. a", "čl. 72a st. 3 tač. c"),
      ([0], "čl. 72a st. 3 tač. a", "čl. 72a st. 3 tač. d"),
      ([0], "čl. 72a st. 3 tač. b", "čl. 72a st. 3 tač. a"),
      ([0], "čl. 72a st. 3 tač. b", "čl. 72a st. 3 tač. c"),
      ([0], "čl. 72a st. 3 tač. b", "čl. 72a st. 3 tač. d"),
      ([0], "čl. 72a st. 3 tač. c", "čl. 72a st. 3 tač. a"),
      ([0], "čl. 72a st. 3 tač. c", "čl. 72a st. 3 tač. b"),
      ([0], "čl. 72a st. 3 tač. c", "čl. 72a st. 3 tač. d"),
      ([0], "čl. 72a st. 3 tač. d", "čl. 72a st. 3 tač. a"),
      ([0], "čl. 72a st. 3 tač. d", "čl. 72a st. 3 tač. b"),
      ([0], "čl. 72a st. 3 tač. d", "čl. 72a st. 3 tač. c"),
      ([3], "čl. 72a st. 3 tač. b", "čl. 72a st. 3 tač. c"),
      ([3], "čl. 72a st. 3 tač. b", "čl. 72a st. 3 tač. d"),
      ([3], "čl. 72a st. 3 tač. c", "čl. 72a st. 3 tač. b"),
      ([3], "čl. 72a st. 3 tač. c", "čl. 72a st. 3 tač. d"),
      ([3], "čl. 72a st. 3 tač. d", "čl. 72a st. 3 tač. b"),
      ([3], "čl. 72a st. 3 tač. d", "čl. 72a st. 3 tač. c"),
      ([4], "čl. 72a st. 3 tač. c", "čl. 72a st. 3 tač. d"),
      ([4], "čl. 72a st. 3 tač. d", "čl. 72a st. 3 tač. c")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c72a_3_a : Text.g72a_3_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g72a_3_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c72a_3_b : Text.g72a_3_b.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g72a_3_b.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c72a_3_c : Text.g72a_3_c.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g72a_3_c.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c72a_3_d : Text.g72a_3_d.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g72a_3_d.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c72a_3_e : Text.g72a_3_e.Holds a0 (Logic.vecFun [6]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g72a_3_e.cond a0) = .found [[6]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A candidate for legal associate, by the years of experience in legal work after graduation. -/
structure Associate where
  /-- radno iskustvo na pravnim poslovima nakon diplomiranja (godina), in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Associate`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Associate where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Associate`. -/
def feat (s : Associate) : Features := ⟨⟩

/-- čl. 72a st. 3 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c72a_3_a : Norm Associate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 72a st. 3 tač. a") Text.c72a_3_a []

/-- čl. 72a st. 3 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c72a_3_b : Norm Associate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 72a st. 3 tač. b") Text.c72a_3_b []

/-- čl. 72a st. 3 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c72a_3_c : Norm Associate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 72a st. 3 tač. c") Text.c72a_3_c []

/-- čl. 72a st. 3 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c72a_3_d : Norm Associate Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 72a st. 3 tač. d") Text.c72a_3_d []

theorem collide_c72a_3_a_c72a_3_b : Collide n_c72a_3_a n_c72a_3_b ⟨0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 72a st. 3 tač. a is strictly narrower than čl. 72a st. 3 tač. b for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c72a_3_a_c72a_3_b : Settled n_c72a_3_a n_c72a_3_b :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c72a_3_a_c72a_3_b : ¬ GenuineConflict n_c72a_3_a n_c72a_3_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c72a_3_a_c72a_3_b)

theorem collide_c72a_3_a_c72a_3_c : Collide n_c72a_3_a n_c72a_3_c ⟨0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 72a st. 3 tač. a is strictly narrower than čl. 72a st. 3 tač. c for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c72a_3_a_c72a_3_c : Settled n_c72a_3_a n_c72a_3_c :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c72a_3_a_c72a_3_c : ¬ GenuineConflict n_c72a_3_a n_c72a_3_c :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c72a_3_a_c72a_3_c)

theorem collide_c72a_3_a_c72a_3_d : Collide n_c72a_3_a n_c72a_3_d ⟨0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 72a st. 3 tač. a is strictly narrower than čl. 72a st. 3 tač. d for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c72a_3_a_c72a_3_d : Settled n_c72a_3_a n_c72a_3_d :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c72a_3_a_c72a_3_d : ¬ GenuineConflict n_c72a_3_a n_c72a_3_d :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c72a_3_a_c72a_3_d)

theorem collide_c72a_3_b_c72a_3_c : Collide n_c72a_3_b n_c72a_3_c ⟨0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 72a st. 3 tač. b is strictly narrower than čl. 72a st. 3 tač. c for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c72a_3_b_c72a_3_c : Settled n_c72a_3_b n_c72a_3_c :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c72a_3_b_c72a_3_c : ¬ GenuineConflict n_c72a_3_b n_c72a_3_c :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c72a_3_b_c72a_3_c)

theorem collide_c72a_3_b_c72a_3_d : Collide n_c72a_3_b n_c72a_3_d ⟨0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 72a st. 3 tač. b is strictly narrower than čl. 72a st. 3 tač. d for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c72a_3_b_c72a_3_d : Settled n_c72a_3_b n_c72a_3_d :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨4⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c72a_3_b_c72a_3_d : ¬ GenuineConflict n_c72a_3_b n_c72a_3_d :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c72a_3_b_c72a_3_d)

theorem collide_c72a_3_c_c72a_3_d : Collide n_c72a_3_c n_c72a_3_d ⟨0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 72a st. 3 tač. c is strictly narrower than čl. 72a st. 3 tač. d for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c72a_3_c_c72a_3_d : Settled n_c72a_3_c n_c72a_3_d :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨5⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c72a_3_c_c72a_3_d : ¬ GenuineConflict n_c72a_3_c n_c72a_3_d :=
  BihLaw.Search.not_genuineConflict_of_settled (.inl settled_c72a_3_c_c72a_3_d)

end BihLaw.Discovery.BihPvstv72a
