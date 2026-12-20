import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkZps101

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-zps-101.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

SBK Zakon o policijskim službenicima čl. 101 st. 2 tač. b: the increase of a police officer's annual leave by years of service (radni staž).

* act: Zakon o policijskim službenicima Kantona Središnja Bosna, Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24; jurisdiction `canton-srednjobosanski`, rank `law`;
  version: the corpus text (the Ministry's text of 12/06 with 1/08 and 12/09, the amending laws 9/18 and 7/24 applied); čl. 101 as replaced by 7/24 čl. 28 (in force 15. 6. 2024).
* situation: A police officer's annual leave for a year (čl. 101 st. 1), by the officer's service (ostvareni radni staž) in completed years, for the increase for service of st. 2 tač. b.
* measures: ostvareni radni staž (godina) (godina; čl. 101 st. 2 tač. b 1: "za ostvareni radni staž od 3 do 5 godina").
* gap domain: every officer with at least three years of service: st. 2 increases the base 'prema sljedećim osnovama i kriterijima', and its bands for service begin at 3 years (tač. b podtač. 1); below 3 years st. 2 gives no increase for service, which is an outcome (the base), not a gap (čl. 101 st. 2: "uvećava se prema sljedećim osnovama i kriterijima:").
* reading: Service (radni staž) in completed years. 'od 3 do 5 godina' is read as the method reads 'od' (from, ge) and 'do' (up to, le): both ends inclusive. On that reading each band shares its upper end with the next band's lower end (5, 7, 10, 12, 15 and 20 years). The other reading, 'do' exclusive where the next band begins with the same number, removes every collision; the text does not say which it means (the BPK 13/19, ZDK 16/25, Posavski 17/25 and Tuzlanski 10/26 laws write the bands so, BIH-0742, BIH-0710, BIH-0601, BIH-0685).
* reading: podtač. 8 'preko 25 godina' is above 25 (gt, MH-508); podtač. 7 ends at 25 inclusive, so 25 years falls in podtač. 7 only.
* reading: The outcome is the increase for service in working days; two different increases for one officer and year clash (Outcomes.exact): the bands for service are alternatives (an officer is in one band), not increases that add up, and each says by how much the base 'uvećava se'.
* not modelled (unsupported): čl. 101 st. 2 tač. a, "policijskom službeniku na radnom mjestu s predviđenom SSS – 3 radna dana": increases for the education the post requires (tač. a: VSS/VŠS or a first cycle of 180 or 240 ECTS, 4 days; SSS, 3 days), a category, not service; they add to the band for service, so they cannot clash with one; the sum against st. 1 is a computed value. Read: every police post requires at least the IV degree (SSS, čl. 42 st. 1, 46 tač. c), so the two items cover every post.
* not modelled (unsupported): čl. 101 st. 2 tač. c, "zaposlenom invalidu (invalidu rada ili ratnom vojnom invalidu) – 3 radna dana": increases for health and social circumstances (tač. c: a day per child up to seven, a disabled child, a single parent, an invalid), yes/no features and a count of children that add to the band.
* not modelled (unsupported): čl. 101 st. 1, "Policijski službenici imaju pravo na najmanje 18, a najviše 30 radnih dana plaćenoga godišnjeg odmora.": a floor and a ceiling on the total leave, a computed sum (base plus the increases of st. 2); the grid does not take a computed value. Read: 18 + 4 + 12 + 2 + 2 + 3 (and a day per child) exceeds 30; the ceiling is the more general rule, the increases the narrower ones, as in BIH-0065 (settled by lex specialis), zdk-zps-101 and bpk-zps-112, so the pair is not recorded.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkZps101

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o policijskim službenicima Kantona Središnja Bosna (Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o policijskim službenicima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 12/06, 1/08, 12/09, 9/18, 7/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days by which st. 2 tač. b increases the base (the minimum of 18 working days of st. 1) for service. -/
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

/-- čl. 101 st. 2 tač. b 1, its own conditions: "za ostvareni radni staž od 3 do 5 godina – 2 radna dana" -/
def c101_2_b1 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. b 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d2⟩
def g101_2_b1 : FRule Features Outcome := c101_2_b1
/-- čl. 101 st. 2 tač. b 2, its own conditions: "za ostvareni radni staž od 5 do 7 godina – 4 radna dana" -/
def c101_2_b2 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. b 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 7 "godina")))⟩], Outcome.d4⟩
def g101_2_b2 : FRule Features Outcome := c101_2_b2
/-- čl. 101 st. 2 tač. b 3, its own conditions: "za ostvareni radni staž od 7 do 10 godina – 5 radnih dana" -/
def c101_2_b3 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. b 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 7 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d5⟩
def g101_2_b3 : FRule Features Outcome := c101_2_b3
/-- čl. 101 st. 2 tač. b 4, its own conditions: "za ostvareni radni staž od 10 do 12 godina – 6 radnih dana" -/
def c101_2_b4 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. b 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 12 "godina")))⟩], Outcome.d6⟩
def g101_2_b4 : FRule Features Outcome := c101_2_b4
/-- čl. 101 st. 2 tač. b 5, its own conditions: "za ostvareni radni staž od 12 do 15 godina – 7 radnih dana" -/
def c101_2_b5 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. b 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d7⟩
def g101_2_b5 : FRule Features Outcome := c101_2_b5
/-- čl. 101 st. 2 tač. b 6, its own conditions: "za ostvareni radni staž od 15 do 20 godina – 9 radnih dana" -/
def c101_2_b6 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. b 6", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d9⟩
def g101_2_b6 : FRule Features Outcome := c101_2_b6
/-- čl. 101 st. 2 tač. b 7, its own conditions: "za ostvareni radni staž od 20 do 25 godina – 11 radnih dana" -/
def c101_2_b7 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. b 7", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d11⟩
def g101_2_b7 : FRule Features Outcome := c101_2_b7
/-- čl. 101 st. 2 tač. b 8, its own conditions: "za ostvareni radni staž preko 25 godina – 12 radnih dana" -/
def c101_2_b8 : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. b 8", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d12⟩
def g101_2_b8 : FRule Features Outcome := c101_2_b8

def rules : List (FRule Features Outcome) :=
  [g101_2_b1, g101_2_b2, g101_2_b3, g101_2_b4, g101_2_b5, g101_2_b6, g101_2_b7, g101_2_b8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least three years of service: st. 2 increases the base 'prema sljedećim osnovama i kriterijima', and its bands for service begin at 3 years (tač. b podtač. 1); below 3 years st. 2 gives no increase for service, which is an outcome (the base), not a gap. -/
def domain : Condition := (.atom (.cmp 0 .ge 3 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 101 st. 2 tač. b 1", "čl. 101 st. 2 tač. b 2"),
      ([5], "čl. 101 st. 2 tač. b 2", "čl. 101 st. 2 tač. b 1"),
      ([7], "čl. 101 st. 2 tač. b 2", "čl. 101 st. 2 tač. b 3"),
      ([7], "čl. 101 st. 2 tač. b 3", "čl. 101 st. 2 tač. b 2"),
      ([10], "čl. 101 st. 2 tač. b 3", "čl. 101 st. 2 tač. b 4"),
      ([10], "čl. 101 st. 2 tač. b 4", "čl. 101 st. 2 tač. b 3"),
      ([12], "čl. 101 st. 2 tač. b 4", "čl. 101 st. 2 tač. b 5"),
      ([12], "čl. 101 st. 2 tač. b 5", "čl. 101 st. 2 tač. b 4"),
      ([15], "čl. 101 st. 2 tač. b 5", "čl. 101 st. 2 tač. b 6"),
      ([15], "čl. 101 st. 2 tač. b 6", "čl. 101 st. 2 tač. b 5"),
      ([20], "čl. 101 st. 2 tač. b 6", "čl. 101 st. 2 tač. b 7"),
      ([20], "čl. 101 st. 2 tač. b 7", "čl. 101 st. 2 tač. b 6")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c101_2_b1 : Text.g101_2_b1.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_b1.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_b2 : Text.g101_2_b2.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_b2.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_b3 : Text.g101_2_b3.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_b3.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_b4 : Text.g101_2_b4.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_b4.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_b5 : Text.g101_2_b5.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_b5.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_b6 : Text.g101_2_b6.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_b6.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_b7 : Text.g101_2_b7.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_b7.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_b8 : Text.g101_2_b8.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_b8.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's annual leave for a year (čl. 101 st. 1), by the officer's service (ostvareni radni staž) in completed years, for the increase for service of st. 2 tač. b. -/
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

/-- čl. 101 st. 2 tač. b 1, a duty with no exception written elsewhere. -/
abbrev n_c101_2_b1 : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. b 1") Text.c101_2_b1 []

/-- čl. 101 st. 2 tač. b 2, a duty with no exception written elsewhere. -/
abbrev n_c101_2_b2 : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. b 2") Text.c101_2_b2 []

/-- čl. 101 st. 2 tač. b 3, a duty with no exception written elsewhere. -/
abbrev n_c101_2_b3 : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. b 3") Text.c101_2_b3 []

/-- čl. 101 st. 2 tač. b 4, a duty with no exception written elsewhere. -/
abbrev n_c101_2_b4 : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. b 4") Text.c101_2_b4 []

/-- čl. 101 st. 2 tač. b 5, a duty with no exception written elsewhere. -/
abbrev n_c101_2_b5 : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. b 5") Text.c101_2_b5 []

/-- čl. 101 st. 2 tač. b 6, a duty with no exception written elsewhere. -/
abbrev n_c101_2_b6 : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. b 6") Text.c101_2_b6 []

/-- čl. 101 st. 2 tač. b 7, a duty with no exception written elsewhere. -/
abbrev n_c101_2_b7 : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. b 7") Text.c101_2_b7 []

theorem collide_c101_2_b1_c101_2_b2 : Collide n_c101_2_b1 n_c101_2_b2 ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. b 1 only, one under čl. 101 st. 2 tač. b 2 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_b1_c101_2_b2 : GenuineConflictAt n_c101_2_b1 n_c101_2_b2 ⟨5⟩ :=
  ⟨collide_c101_2_b1_c101_2_b2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_b2_c101_2_b3 : Collide n_c101_2_b2 n_c101_2_b3 ⟨7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. b 2 only, one under čl. 101 st. 2 tač. b 3 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_b2_c101_2_b3 : GenuineConflictAt n_c101_2_b2 n_c101_2_b3 ⟨7⟩ :=
  ⟨collide_c101_2_b2_c101_2_b3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_b3_c101_2_b4 : Collide n_c101_2_b3 n_c101_2_b4 ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. b 3 only, one under čl. 101 st. 2 tač. b 4 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_b3_c101_2_b4 : GenuineConflictAt n_c101_2_b3 n_c101_2_b4 ⟨10⟩ :=
  ⟨collide_c101_2_b3_c101_2_b4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_b4_c101_2_b5 : Collide n_c101_2_b4 n_c101_2_b5 ⟨12⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. b 4 only, one under čl. 101 st. 2 tač. b 5 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_b4_c101_2_b5 : GenuineConflictAt n_c101_2_b4 n_c101_2_b5 ⟨12⟩ :=
  ⟨collide_c101_2_b4_c101_2_b5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨13⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_b5_c101_2_b6 : Collide n_c101_2_b5 n_c101_2_b6 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. b 5 only, one under čl. 101 st. 2 tač. b 6 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_b5_c101_2_b6 : GenuineConflictAt n_c101_2_b5 n_c101_2_b6 ⟨15⟩ :=
  ⟨collide_c101_2_b5_c101_2_b6, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_b6_c101_2_b7 : Collide n_c101_2_b6 n_c101_2_b7 ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. b 6 only, one under čl. 101 st. 2 tač. b 7 only): no
priority rule settles the collision. -/
theorem genuine_c101_2_b6_c101_2_b7 : GenuineConflictAt n_c101_2_b6 n_c101_2_b7 ⟨20⟩ :=
  ⟨collide_c101_2_b6_c101_2_b7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.SbkZps101
