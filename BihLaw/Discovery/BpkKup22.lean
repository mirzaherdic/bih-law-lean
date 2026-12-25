import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkKup22

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-kup-22.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK police collective agreement 2/26 čl. 22 st. 1 tač. e–l: the increase of a police officer's annual leave by years of service.

* act: Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 2/26; jurisdiction `canton-bosansko-podrinjski`, rank `bylaw`;
  version: 2/26, not amended to 15/26; transcribed from page images.
* situation: A police officer's annual leave for a year (čl. 22), by the officer's service (radni staž) in completed years, for the increase for service of st. 1 tač. e–l.
* measures: radni staž (godina) (godina; čl. 22 st. 1 tač. e: "radni staž od 3 do 5 godina").
* gap domain: every officer with at least three years of service: the bands for service begin at 3 years (tač. e); below that there is no increase for service, which is an outcome (čl. 22 st. 1: "uvećava se prema sljedećim osnovama i mjerilima:").
* reading: 'od N do M' takes in both ends ('od' at least, 'do' at most), as in bpk-zps-112, whose table the agreement repeats; 'preko' is above.
* reading: St. 2 adds up the days of all items; the bands of service are read as steps of one ground, so an officer has one of them.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkKup22

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 2/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .bylaw, act := "Kolektivni ugovor za uposlenike u Ministarstvu za unutrašnje poslove Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 2/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days by which st. 1 tač. e–l raise the starting number of days (čl. 16) for service. -/
inductive Outcome where
  /-- dva radna dana -/
  | d2
  /-- četiri radna dana -/
  | d4
  /-- pet radnih dana -/
  | d5
  /-- šest radnih dana -/
  | d6
  /-- sedam radnih dana -/
  | d7
  /-- devet radnih dana -/
  | d9
  /-- jedanaest radnih dana -/
  | d11
  /-- dvanaest radnih dana -/
  | d12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radni staž (godina)", unit := "godina" }]

/-- čl. 22 st. 1 tač. e, its own conditions: "radni staž od 3 do 5 godina - dva radna dana" -/
def c22_1_e : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d2⟩
def g22_1_e : FRule Features Outcome := c22_1_e
/-- čl. 22 st. 1 tač. f, its own conditions: "radni staž od 5 do 7 godina - četiri radna dana" -/
def c22_1_f : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 7 "godina")))⟩], Outcome.d4⟩
def g22_1_f : FRule Features Outcome := c22_1_f
/-- čl. 22 st. 1 tač. g, its own conditions: "radni staž od 7 do 10 godina - pet radnih dana" -/
def c22_1_g : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. g", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 7 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d5⟩
def g22_1_g : FRule Features Outcome := c22_1_g
/-- čl. 22 st. 1 tač. h, its own conditions: "radni staž od 10 do 12 godina - šest radnih dana" -/
def c22_1_h : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. h", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 12 "godina")))⟩], Outcome.d6⟩
def g22_1_h : FRule Features Outcome := c22_1_h
/-- čl. 22 st. 1 tač. i, its own conditions: "radni staž od 12 do 15 godina - sedam radnih dana" -/
def c22_1_i : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. i", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d7⟩
def g22_1_i : FRule Features Outcome := c22_1_i
/-- čl. 22 st. 1 tač. j, its own conditions: "radni staž od 15 do 20 godina - devet radnih dana" -/
def c22_1_j : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. j", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d9⟩
def g22_1_j : FRule Features Outcome := c22_1_j
/-- čl. 22 st. 1 tač. k, its own conditions: "radni staž od 20 do 25 godina - jedanaest radnih dana" -/
def c22_1_k : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. k", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d11⟩
def g22_1_k : FRule Features Outcome := c22_1_k
/-- čl. 22 st. 1 tač. l, its own conditions: "radni staž preko 25 godina - dvanaest radnih dana" -/
def c22_1_l : FRule Features Outcome :=
  ⟨"čl. 22 st. 1 tač. l", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d12⟩
def g22_1_l : FRule Features Outcome := c22_1_l

def rules : List (FRule Features Outcome) :=
  [g22_1_e, g22_1_f, g22_1_g, g22_1_h, g22_1_i, g22_1_j, g22_1_k, g22_1_l]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least three years of service: the bands for service begin at 3 years (tač. e); below that there is no increase for service, which is an outcome. -/
def domain : Condition := (.atom (.cmp 0 .ge 3 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 22 st. 1 tač. e", "čl. 22 st. 1 tač. f"),
      ([5], "čl. 22 st. 1 tač. f", "čl. 22 st. 1 tač. e"),
      ([7], "čl. 22 st. 1 tač. f", "čl. 22 st. 1 tač. g"),
      ([7], "čl. 22 st. 1 tač. g", "čl. 22 st. 1 tač. f"),
      ([10], "čl. 22 st. 1 tač. g", "čl. 22 st. 1 tač. h"),
      ([10], "čl. 22 st. 1 tač. h", "čl. 22 st. 1 tač. g"),
      ([12], "čl. 22 st. 1 tač. h", "čl. 22 st. 1 tač. i"),
      ([12], "čl. 22 st. 1 tač. i", "čl. 22 st. 1 tač. h"),
      ([15], "čl. 22 st. 1 tač. i", "čl. 22 st. 1 tač. j"),
      ([15], "čl. 22 st. 1 tač. j", "čl. 22 st. 1 tač. i"),
      ([20], "čl. 22 st. 1 tač. j", "čl. 22 st. 1 tač. k"),
      ([20], "čl. 22 st. 1 tač. k", "čl. 22 st. 1 tač. j")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c22_1_e : Text.g22_1_e.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_e.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_1_f : Text.g22_1_f.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_f.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_1_g : Text.g22_1_g.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_g.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_1_h : Text.g22_1_h.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_h.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_1_i : Text.g22_1_i.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_i.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_1_j : Text.g22_1_j.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_j.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_1_k : Text.g22_1_k.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_k.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c22_1_l : Text.g22_1_l.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g22_1_l.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's annual leave for a year (čl. 22), by the officer's service (radni staž) in completed years, for the increase for service of st. 1 tač. e–l. -/
structure KupLeaveIncrease where
  /-- radni staž (godina), in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `KupLeaveIncrease`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading KupLeaveIncrease where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `KupLeaveIncrease`. -/
def feat (s : KupLeaveIncrease) : Features := ⟨⟩

/-- čl. 22 st. 1 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c22_1_e : Norm KupLeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 1 tač. e") Text.c22_1_e []

/-- čl. 22 st. 1 tač. f, a duty with no exception written elsewhere. -/
abbrev n_c22_1_f : Norm KupLeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 1 tač. f") Text.c22_1_f []

/-- čl. 22 st. 1 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c22_1_g : Norm KupLeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 1 tač. g") Text.c22_1_g []

/-- čl. 22 st. 1 tač. h, a duty with no exception written elsewhere. -/
abbrev n_c22_1_h : Norm KupLeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 1 tač. h") Text.c22_1_h []

/-- čl. 22 st. 1 tač. i, a duty with no exception written elsewhere. -/
abbrev n_c22_1_i : Norm KupLeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 1 tač. i") Text.c22_1_i []

/-- čl. 22 st. 1 tač. j, a duty with no exception written elsewhere. -/
abbrev n_c22_1_j : Norm KupLeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 1 tač. j") Text.c22_1_j []

/-- čl. 22 st. 1 tač. k, a duty with no exception written elsewhere. -/
abbrev n_c22_1_k : Norm KupLeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 22 st. 1 tač. k") Text.c22_1_k []

theorem collide_c22_1_e_c22_1_f : Collide n_c22_1_e n_c22_1_f ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 22 st. 1 tač. e only, one under čl. 22 st. 1 tač. f only): no
priority rule settles the collision. -/
theorem genuine_c22_1_e_c22_1_f : GenuineConflictAt n_c22_1_e n_c22_1_f ⟨5⟩ :=
  ⟨collide_c22_1_e_c22_1_f, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c22_1_f_c22_1_g : Collide n_c22_1_f n_c22_1_g ⟨7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 22 st. 1 tač. f only, one under čl. 22 st. 1 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c22_1_f_c22_1_g : GenuineConflictAt n_c22_1_f n_c22_1_g ⟨7⟩ :=
  ⟨collide_c22_1_f_c22_1_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c22_1_g_c22_1_h : Collide n_c22_1_g n_c22_1_h ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 22 st. 1 tač. g only, one under čl. 22 st. 1 tač. h only): no
priority rule settles the collision. -/
theorem genuine_c22_1_g_c22_1_h : GenuineConflictAt n_c22_1_g n_c22_1_h ⟨10⟩ :=
  ⟨collide_c22_1_g_c22_1_h, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c22_1_h_c22_1_i : Collide n_c22_1_h n_c22_1_i ⟨12⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 22 st. 1 tač. h only, one under čl. 22 st. 1 tač. i only): no
priority rule settles the collision. -/
theorem genuine_c22_1_h_c22_1_i : GenuineConflictAt n_c22_1_h n_c22_1_i ⟨12⟩ :=
  ⟨collide_c22_1_h_c22_1_i, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨13⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c22_1_i_c22_1_j : Collide n_c22_1_i n_c22_1_j ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 22 st. 1 tač. i only, one under čl. 22 st. 1 tač. j only): no
priority rule settles the collision. -/
theorem genuine_c22_1_i_c22_1_j : GenuineConflictAt n_c22_1_i n_c22_1_j ⟨15⟩ :=
  ⟨collide_c22_1_i_c22_1_j, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c22_1_j_c22_1_k : Collide n_c22_1_j n_c22_1_k ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 22 st. 1 tač. j only, one under čl. 22 st. 1 tač. k only): no
priority rule settles the collision. -/
theorem genuine_c22_1_j_c22_1_k : GenuineConflictAt n_c22_1_j n_c22_1_k ⟨20⟩ :=
  ⟨collide_c22_1_j_c22_1_k, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BpkKup22
