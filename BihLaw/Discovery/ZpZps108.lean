import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZpZps108

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zp-zps-108.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Županija Posavska Zakon o policijskim službenicima (17/25) čl. 108 st. 2 tač. a–f: the increase of a police officer's annual leave by years of insurance service of effective duration.

* act: Zakon o policijskim službenicima Županije Posavske, Narodne novine Županije Posavske 17/25; jurisdiction `canton-posavski`, rank `law`;
  version: the corpus text of the original 17/25 (no amending act to 15/26).
* situation: A police officer's annual leave for a year (čl. 108 st. 1), by the officer's insurance service of effective duration (staž osiguranja sa efektivnim trajanjem) in completed years, for the increase for service of st. 2 tač. a–f.
* measures: staž osiguranja sa efektivnim trajanjem (godina) (godina; čl. 108 st. 2: "uvećava se ovisno o dužini staža osiguranja sa efektivnim trajanjem").
* gap domain: every officer with at least three years of insurance service of effective duration: st. 2 increases the leave 'ovisno o dužini staža osiguranja', and its bands begin at 3 years (tač. a); below 3 years st. 2 gives no increase for service, which is an outcome (the base of st. 1), not a gap (čl. 108 st. 2: "Polazni temelj godišnjeg odmora policijskog službenika iz stavka (1) ovog članka, uvećava se ovisno o dužini staža osiguranja sa efektivnim trajanjem i ostalim uvjetima na slijedeći način:").
* reading: Insurance service of effective duration in completed years. 'od 3 do 5 godina' is read as the method reads 'od' (from, ge) and 'do' (up to, le): both ends inclusive. On that reading each band shares its upper end with the next band's lower end (5, 10, 15, 20 years). The other reading, 'do' exclusive where the next band begins with the same number, removes every collision; the text does not say which it means.
* reading: tač. f 'više od 25 godina' is above 25 (gt); tač. e ends at 25 inclusive, so 25 years falls in tač. e only.
* reading: The outcome is the increase in working days; two different increases for one officer and year clash (Outcomes.exact): the bands are alternatives (an officer is in one band of service), not increases that add up, and each says how much 'uvećava se'.
* not modelled (unsupported): čl. 108 st. 2 tač. g, "3 radna dana za ratne vojne invalide, invalide rada i sudionike domovinskog rata": an increase for a status (war invalid, labour invalid, participant in the Homeland War), not for service; it adds to the band of tač. a–f, so it cannot clash with one; whether the sum stays within st. 1 is a computed value.
* not modelled (unsupported): čl. 108 st. 2 tač. h, "3 radna dana za loše zdravstveno stanje i fizičku iscrpljenost": an increase for health, not for service, adding to the band; a computed sum against st. 1.
* not modelled (unsupported): čl. 108 st. 2 tač. i, "3 radna dana za roditelje djece do sedam godina starosti": an increase for parents of a child up to seven, measured by another measure (the child's age), adding to the band.
* not modelled (unsupported): čl. 108 st. 1, "Policijski službenici imaju pravo na korištenje najmanje 20, a najviše 36 dana plaćenog godišnjeg odmora": a floor and a ceiling on the total leave, which is a computed sum (base plus the increases of tač. a–i); the grid does not take a computed value. Read: 20 + 10 + 3 + 3 + 3 = 39 exceeds 36 for an officer with more than 25 years who is in all three groups of tač. g–i; the ceiling is the more general rule, the increases the narrower ones, as in BIH-0065 (settled by lex specialis), so the pair is not recorded.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZpZps108

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o policijskim službenicima Županije Posavske (Narodne novine Županije Posavske 17/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o policijskim službenicima Županije Posavske",
    gazette := "Narodne novine Županije Posavske 17/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days by which st. 2 tač. a–f increase the base annual leave for service. -/
inductive Outcome where
  /-- 2 radna dana -/
  | d2
  /-- 4 radna dana -/
  | d4
  /-- 5 radnih dana -/
  | d5
  /-- 6 radnih dana -/
  | d6
  /-- 8 radnih dana -/
  | d8
  /-- 10 radnih dana -/
  | d10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "staž osiguranja sa efektivnim trajanjem (godina)", unit := "godina" }]

/-- čl. 108 st. 2 tač. a, its own conditions: "od 3 do 5 godina = 2 radna dana" -/
def c108_2_a : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d2⟩
def g108_2_a : FRule Features Outcome := c108_2_a
/-- čl. 108 st. 2 tač. b, its own conditions: "od 5 do 10 godina = 4 radna dana" -/
def c108_2_b : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d4⟩
def g108_2_b : FRule Features Outcome := c108_2_b
/-- čl. 108 st. 2 tač. c, its own conditions: "od 10 do 15 godina = 5 radnih dana" -/
def c108_2_c : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d5⟩
def g108_2_c : FRule Features Outcome := c108_2_c
/-- čl. 108 st. 2 tač. d, its own conditions: "od 15 do 20 godina = 6 radnih dana" -/
def c108_2_d : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d6⟩
def g108_2_d : FRule Features Outcome := c108_2_d
/-- čl. 108 st. 2 tač. e, its own conditions: "od 20 do 25 godina = 8 radnih dana" -/
def c108_2_e : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d8⟩
def g108_2_e : FRule Features Outcome := c108_2_e
/-- čl. 108 st. 2 tač. f, its own conditions: "više od 25 godina = 10 radnih dana" -/
def c108_2_f : FRule Features Outcome :=
  ⟨"čl. 108 st. 2 tač. f", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d10⟩
def g108_2_f : FRule Features Outcome := c108_2_f

def rules : List (FRule Features Outcome) :=
  [g108_2_a, g108_2_b, g108_2_c, g108_2_d, g108_2_e, g108_2_f]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least three years of insurance service of effective duration: st. 2 increases the leave 'ovisno o dužini staža osiguranja', and its bands begin at 3 years (tač. a); below 3 years st. 2 gives no increase for service, which is an outcome (the base of st. 1), not a gap. -/
def domain : Condition := (.atom (.cmp 0 .ge 3 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 108 st. 2 tač. a", "čl. 108 st. 2 tač. b"),
      ([5], "čl. 108 st. 2 tač. b", "čl. 108 st. 2 tač. a"),
      ([10], "čl. 108 st. 2 tač. b", "čl. 108 st. 2 tač. c"),
      ([10], "čl. 108 st. 2 tač. c", "čl. 108 st. 2 tač. b"),
      ([15], "čl. 108 st. 2 tač. c", "čl. 108 st. 2 tač. d"),
      ([15], "čl. 108 st. 2 tač. d", "čl. 108 st. 2 tač. c"),
      ([20], "čl. 108 st. 2 tač. d", "čl. 108 st. 2 tač. e"),
      ([20], "čl. 108 st. 2 tač. e", "čl. 108 st. 2 tač. d")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c108_2_a : Text.g108_2_a.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_a.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_b : Text.g108_2_b.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_b.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_c : Text.g108_2_c.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_c.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_d : Text.g108_2_d.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_d.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_e : Text.g108_2_e.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_e.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_2_f : Text.g108_2_f.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g108_2_f.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's annual leave for a year (čl. 108 st. 1), by the officer's insurance service of effective duration (staž osiguranja sa efektivnim trajanjem) in completed years, for the increase for service of st. 2 tač. a–f. -/
structure LeaveIncrease where
  /-- staž osiguranja sa efektivnim trajanjem (godina), in godina -/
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

/-- čl. 108 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c108_2_a : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 108 st. 2 tač. a") Text.c108_2_a []

/-- čl. 108 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c108_2_b : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 108 st. 2 tač. b") Text.c108_2_b []

/-- čl. 108 st. 2 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c108_2_c : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 108 st. 2 tač. c") Text.c108_2_c []

/-- čl. 108 st. 2 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c108_2_d : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 108 st. 2 tač. d") Text.c108_2_d []

/-- čl. 108 st. 2 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c108_2_e : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 108 st. 2 tač. e") Text.c108_2_e []

theorem collide_c108_2_a_c108_2_b : Collide n_c108_2_a n_c108_2_b ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 108 st. 2 tač. a only, one under čl. 108 st. 2 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c108_2_a_c108_2_b : GenuineConflictAt n_c108_2_a n_c108_2_b ⟨5⟩ :=
  ⟨collide_c108_2_a_c108_2_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c108_2_b_c108_2_c : Collide n_c108_2_b n_c108_2_c ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 108 st. 2 tač. b only, one under čl. 108 st. 2 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c108_2_b_c108_2_c : GenuineConflictAt n_c108_2_b n_c108_2_c ⟨10⟩ :=
  ⟨collide_c108_2_b_c108_2_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c108_2_c_c108_2_d : Collide n_c108_2_c n_c108_2_d ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 108 st. 2 tač. c only, one under čl. 108 st. 2 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c108_2_c_c108_2_d : GenuineConflictAt n_c108_2_c n_c108_2_d ⟨15⟩ :=
  ⟨collide_c108_2_c_c108_2_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c108_2_d_c108_2_e : Collide n_c108_2_d n_c108_2_e ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 108 st. 2 tač. d only, one under čl. 108 st. 2 tač. e only): no
priority rule settles the collision. -/
theorem genuine_c108_2_d_c108_2_e : GenuineConflictAt n_c108_2_d n_c108_2_e ⟨20⟩ :=
  ⟨collide_c108_2_d_c108_2_e, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZpZps108
