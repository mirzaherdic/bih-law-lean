import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BpkZps112

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bpk-zps-112.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

BPK Zakon o policijskim službenicima čl. 112 st. 2 tač. e–l: the increase of a police officer's annual leave by years of service (radni staž).

* act: Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21; jurisdiction `canton-bosansko-podrinjski`, rank `law`;
  version: the corpus text of 13/19 with the correction 7/20 and the amending law 11/21 applied (čl. 112 st. 2 unchanged since 13/19).
* situation: A police officer's annual leave for a year (čl. 112 st. 1), by the officer's service (ostvareni radni staž) in completed years, for the increase for service of st. 2 tač. e–l.
* measures: ostvareni radni staž (godina) (godina; čl. 112 st. 2 tač. e: "za ostvareni radni staž od 3 do 5 godina").
* gap domain: every officer with at least three years of service: st. 2 increases the base 'prema sljedećim osovama i mjerilima', and its bands for service begin at 3 years (tač. e); below 3 years st. 2 gives no increase for service, which is an outcome (the base), not a gap (čl. 112 st. 2: "uvećava prema sljedećim osovama i mjerilima:").
* reading: Service (radni staž) in completed years. 'od 3 do 5 godina' is read as the method reads 'od' (from, ge) and 'do' (up to, le): both ends inclusive. On that reading each band shares its upper end with the next band's lower end (5, 7, 10, 12, 15 and 20 years). The other reading, 'do' exclusive where the next band begins with the same number, removes every collision; the text does not say which it means (the ZDK 16/25, Posavski 17/25 and Tuzlanski 10/26 laws write the bands so, BIH-0710, BIH-0601, BIH-0685).
* reading: tač. l 'preko 25 godina' is above 25 (gt, MH-508); tač. k ends at 25 inclusive, so 25 years falls in tač. k only.
* reading: The outcome is the increase for service in working days; two different increases for one officer and year clash (Outcomes.exact): the bands for service are alternatives (an officer is in one band), not increases that add up, and each says by how much the base 'uvećava'.
* not modelled (unsupported): čl. 112 st. 2 tač. a, "za zaposlene za VSS 4 radna dana": increases for education (tač. a–d), a category, not service; they add to the band for service, so they cannot clash with one; the sum against st. 1 is a computed value. Read: tač. a–d sort VSS, VŠS and VKV, SSS and KV, and 'ostale spreme' (the rest), one increase each.
* not modelled (unsupported): čl. 112 st. 2 tač. m, "za RVI i invalide rada 3 radna dana": increases for war and labour invalids, the highest war decorations and mothers of a child up to seven (tač. m–o), yes/no features that add to the band.
* not modelled (unsupported): čl. 112 st. 1, "Policijski službenik ima pravo na najmanje 20, a najviše 36 radnih dana plaćenog godišnjeg odmora.": a floor and a ceiling on the total leave, a computed sum (base plus the increases of st. 2); the grid does not take a computed value. Read: 20 + 4 + 12 + 3 + 3 + 3 = 45 exceeds 36; the ceiling is the more general rule, the increases the narrower ones, as in BIH-0065 (settled by lex specialis) and zdk-zps-101, so the pair is not recorded.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BpkZps112

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o policijskim službenicima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 13/19, 7/20 – ispravka, 2/21 – ispravka, 11/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days by which st. 2 tač. e–l increase the base (the minimum of 20 working days of st. 1) for service. -/
inductive Outcome where
  /-- 2 radna dana -/
  | d2
  /-- 4 radna dana -/
  | d4
  /-- 5 radnih dana -/
  | d5
  /-- 6 radnih dana -/
  | d6
  /-- 7 radnih dana -/
  | d7
  /-- 9 radnih dana -/
  | d9
  /-- 11 radnih dana -/
  | d11
  /-- 12 radnih dana -/
  | d12
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "ostvareni radni staž (godina)", unit := "godina" }]

/-- čl. 112 st. 2 tač. e, its own conditions: "za ostvareni radni staž od 3 do 5 godina 2 radna dana" -/
def c112_2_e : FRule Features Outcome :=
  ⟨"čl. 112 st. 2 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d2⟩
def g112_2_e : FRule Features Outcome := c112_2_e
/-- čl. 112 st. 2 tač. f, its own conditions: "za ostvareni radni staž od 5 do 7 godina 4 radna dana" -/
def c112_2_f : FRule Features Outcome :=
  ⟨"čl. 112 st. 2 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 7 "godina")))⟩], Outcome.d4⟩
def g112_2_f : FRule Features Outcome := c112_2_f
/-- čl. 112 st. 2 tač. g, its own conditions: "za ostvareni radni staž od 7 do 10 godina 5 radnih dana" -/
def c112_2_g : FRule Features Outcome :=
  ⟨"čl. 112 st. 2 tač. g", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 7 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d5⟩
def g112_2_g : FRule Features Outcome := c112_2_g
/-- čl. 112 st. 2 tač. h, its own conditions: "za ostvareni radni staž od 10 do 12 godina 6 radnih dana" -/
def c112_2_h : FRule Features Outcome :=
  ⟨"čl. 112 st. 2 tač. h", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 12 "godina")))⟩], Outcome.d6⟩
def g112_2_h : FRule Features Outcome := c112_2_h
/-- čl. 112 st. 2 tač. i, its own conditions: "za ostvareni radni staž od 12 do 15 godina 7 radnih dana" -/
def c112_2_i : FRule Features Outcome :=
  ⟨"čl. 112 st. 2 tač. i", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d7⟩
def g112_2_i : FRule Features Outcome := c112_2_i
/-- čl. 112 st. 2 tač. j, its own conditions: "za ostvareni radni staž od 15 do 20 godina 9 radnih dana" -/
def c112_2_j : FRule Features Outcome :=
  ⟨"čl. 112 st. 2 tač. j", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d9⟩
def g112_2_j : FRule Features Outcome := c112_2_j
/-- čl. 112 st. 2 tač. k, its own conditions: "za ostvareni radni staž od 20 do 25 godina 11 radnih dana" -/
def c112_2_k : FRule Features Outcome :=
  ⟨"čl. 112 st. 2 tač. k", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d11⟩
def g112_2_k : FRule Features Outcome := c112_2_k
/-- čl. 112 st. 2 tač. l, its own conditions: "za ostvareni radni staž preko 25 godina 12 radnih dana" -/
def c112_2_l : FRule Features Outcome :=
  ⟨"čl. 112 st. 2 tač. l", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d12⟩
def g112_2_l : FRule Features Outcome := c112_2_l

def rules : List (FRule Features Outcome) :=
  [g112_2_e, g112_2_f, g112_2_g, g112_2_h, g112_2_i, g112_2_j, g112_2_k, g112_2_l]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least three years of service: st. 2 increases the base 'prema sljedećim osovama i mjerilima', and its bands for service begin at 3 years (tač. e); below 3 years st. 2 gives no increase for service, which is an outcome (the base), not a gap. -/
def domain : Condition := (.atom (.cmp 0 .ge 3 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 112 st. 2 tač. e", "čl. 112 st. 2 tač. f"),
      ([5], "čl. 112 st. 2 tač. f", "čl. 112 st. 2 tač. e"),
      ([7], "čl. 112 st. 2 tač. f", "čl. 112 st. 2 tač. g"),
      ([7], "čl. 112 st. 2 tač. g", "čl. 112 st. 2 tač. f"),
      ([10], "čl. 112 st. 2 tač. g", "čl. 112 st. 2 tač. h"),
      ([10], "čl. 112 st. 2 tač. h", "čl. 112 st. 2 tač. g"),
      ([12], "čl. 112 st. 2 tač. h", "čl. 112 st. 2 tač. i"),
      ([12], "čl. 112 st. 2 tač. i", "čl. 112 st. 2 tač. h"),
      ([15], "čl. 112 st. 2 tač. i", "čl. 112 st. 2 tač. j"),
      ([15], "čl. 112 st. 2 tač. j", "čl. 112 st. 2 tač. i"),
      ([20], "čl. 112 st. 2 tač. j", "čl. 112 st. 2 tač. k"),
      ([20], "čl. 112 st. 2 tač. k", "čl. 112 st. 2 tač. j")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c112_2_e : Text.g112_2_e.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g112_2_e.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c112_2_f : Text.g112_2_f.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g112_2_f.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c112_2_g : Text.g112_2_g.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g112_2_g.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

theorem text_reach_c112_2_h : Text.g112_2_h.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g112_2_h.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c112_2_i : Text.g112_2_i.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g112_2_i.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c112_2_j : Text.g112_2_j.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g112_2_j.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c112_2_k : Text.g112_2_k.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g112_2_k.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c112_2_l : Text.g112_2_l.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g112_2_l.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's annual leave for a year (čl. 112 st. 1), by the officer's service (ostvareni radni staž) in completed years, for the increase for service of st. 2 tač. e–l. -/
structure LeaveIncrease where
  /-- ostvareni radni staž (godina), in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `LeaveIncrease`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading LeaveIncrease where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `LeaveIncrease`. -/
def feat (s : LeaveIncrease) : Features := ⟨⟩

/-- čl. 112 st. 2 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c112_2_e : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 112 st. 2 tač. e") Text.c112_2_e []

/-- čl. 112 st. 2 tač. f, a duty with no exception written elsewhere. -/
abbrev n_c112_2_f : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 112 st. 2 tač. f") Text.c112_2_f []

/-- čl. 112 st. 2 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c112_2_g : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 112 st. 2 tač. g") Text.c112_2_g []

/-- čl. 112 st. 2 tač. h, a duty with no exception written elsewhere. -/
abbrev n_c112_2_h : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 112 st. 2 tač. h") Text.c112_2_h []

/-- čl. 112 st. 2 tač. i, a duty with no exception written elsewhere. -/
abbrev n_c112_2_i : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 112 st. 2 tač. i") Text.c112_2_i []

/-- čl. 112 st. 2 tač. j, a duty with no exception written elsewhere. -/
abbrev n_c112_2_j : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 112 st. 2 tač. j") Text.c112_2_j []

/-- čl. 112 st. 2 tač. k, a duty with no exception written elsewhere. -/
abbrev n_c112_2_k : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 112 st. 2 tač. k") Text.c112_2_k []

theorem collide_c112_2_e_c112_2_f : Collide n_c112_2_e n_c112_2_f ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 112 st. 2 tač. e only, one under čl. 112 st. 2 tač. f only): no
priority rule settles the collision. -/
theorem genuine_c112_2_e_c112_2_f : GenuineConflictAt n_c112_2_e n_c112_2_f ⟨5⟩ :=
  ⟨collide_c112_2_e_c112_2_f, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c112_2_f_c112_2_g : Collide n_c112_2_f n_c112_2_g ⟨7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 112 st. 2 tač. f only, one under čl. 112 st. 2 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c112_2_f_c112_2_g : GenuineConflictAt n_c112_2_f n_c112_2_g ⟨7⟩ :=
  ⟨collide_c112_2_f_c112_2_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c112_2_g_c112_2_h : Collide n_c112_2_g n_c112_2_h ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 112 st. 2 tač. g only, one under čl. 112 st. 2 tač. h only): no
priority rule settles the collision. -/
theorem genuine_c112_2_g_c112_2_h : GenuineConflictAt n_c112_2_g n_c112_2_h ⟨10⟩ :=
  ⟨collide_c112_2_g_c112_2_h, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c112_2_h_c112_2_i : Collide n_c112_2_h n_c112_2_i ⟨12⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 112 st. 2 tač. h only, one under čl. 112 st. 2 tač. i only): no
priority rule settles the collision. -/
theorem genuine_c112_2_h_c112_2_i : GenuineConflictAt n_c112_2_h n_c112_2_i ⟨12⟩ :=
  ⟨collide_c112_2_h_c112_2_i, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨13⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c112_2_i_c112_2_j : Collide n_c112_2_i n_c112_2_j ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 112 st. 2 tač. i only, one under čl. 112 st. 2 tač. j only): no
priority rule settles the collision. -/
theorem genuine_c112_2_i_c112_2_j : GenuineConflictAt n_c112_2_i n_c112_2_j ⟨15⟩ :=
  ⟨collide_c112_2_i_c112_2_j, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c112_2_j_c112_2_k : Collide n_c112_2_j n_c112_2_k ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 112 st. 2 tač. j only, one under čl. 112 st. 2 tač. k only): no
priority rule settles the collision. -/
theorem genuine_c112_2_j_c112_2_k : GenuineConflictAt n_c112_2_j n_c112_2_k ⟨20⟩ :=
  ⟨collide_c112_2_j_c112_2_k, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BpkZps112
