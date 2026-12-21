import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.KsZps97

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/ks-zps-97.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton Sarajevo Zakon o policijskim službenicima čl. 97 st. 2 tač. b–i: a police officer's paid annual leave by length of service (radni staž).

* act: Zakon o policijskim službenicima Kantona Sarajevo, Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26; jurisdiction `canton-sarajevo`, rank `law`;
  version: the corpus text of 38/18 with the amending laws 26/19, 39/20 and 18/26 applied (čl. 97 unchanged since 38/18).
* situation: A police officer's paid annual leave for a year (čl. 97 st. 1), by the officer's service (radni staž) in completed years, for the rows of st. 2 tač. b–i.
* measures: radni staž (godina) (godina; čl. 97 st. 2 tač. b: "za radni staž od tri do pet godina").
* gap domain: every officer with at least three years of service: st. 2 fixes the length of the leave 'kako slijedi', and its rows in whole years begin at three years (tač. b); tač. a ('od šest mjeseci do tri godine') counts months and years and is outside (read by hand) (čl. 97 st. 2: "Dužina trajanja godišnjeg odmora iz stava (1) ovog člana, utvrđuje se kako slijedi:").
* reading: Service (radni staž) in completed years. 'od tri do pet godina' is read as the method reads 'od' (from, ge) and 'do' (up to, le): both ends inclusive. On that reading each row shares its upper end with the next row's lower end (5, 7, 10, 12, 15 and 20 years). The other reading, 'do' exclusive where the next row begins with the same number, removes every collision; the text does not say which it means.
* reading: tač. i 'preko 25 godina' is above 25 (gt, MH-508); tač. h ends at 25 inclusive, so 25 years falls in tač. h only.
* reading: The outcome is the length of the leave in working days; two different lengths for one officer and year clash (Outcomes.exact): the rows are alternatives (an officer is in one band), each fixing the whole length ('utvrđuje se kako slijedi').
* not modelled (unsupported): čl. 97 st. 2 tač. a, "za radni staž od šest mjeseci do tri godine - 20 radnih dana": the band counts months and years ('od šest mjeseci do tri godine'); the grid does not convert units. Read by hand: it shares three years with tač. b (20 and 21 days), named in the finding.
* not modelled (unsupported): čl. 97 st. 1, "Policijski službenici imaju pravo na najmanje 20, a najviše 30 radnih dana plaćenog godišnjeg odmora, zavisno od dužine radnog staža.": a floor and a ceiling on the whole leave, outcomes rather than conditions on service. Read: every row of st. 2 lies between 20 and 30 days.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.KsZps97

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o policijskim službenicima Kantona Sarajevo (Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the length of the paid annual leave in working days that st. 2 fixes for each band of service. -/
inductive Outcome where
  /-- 21 radni dan -/
  | d21
  /-- 22 radna dana -/
  | d22
  /-- 23 radna dana -/
  | d23
  /-- 24 radna dana -/
  | d24
  /-- 25 radnih dana -/
  | d25
  /-- 27 radnih dana -/
  | d27
  /-- 29 radnih dana -/
  | d29
  /-- 30 radnih dana -/
  | d30
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "radni staž (godina)", unit := "godina" }]

/-- čl. 97 st. 2 tač. b, its own conditions: "za radni staž od tri do pet godina - 21 radni dan" -/
def c97_2_b : FRule Features Outcome :=
  ⟨"čl. 97 st. 2 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d21⟩
def g97_2_b : FRule Features Outcome := c97_2_b
/-- čl. 97 st. 2 tač. c, its own conditions: "za radni staž od pet do sedam godina - 22 radna dana" -/
def c97_2_c : FRule Features Outcome :=
  ⟨"čl. 97 st. 2 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 7 "godina")))⟩], Outcome.d22⟩
def g97_2_c : FRule Features Outcome := c97_2_c
/-- čl. 97 st. 2 tač. d, its own conditions: "za radni staž od sedam do 10 godina - 23 radna dana" -/
def c97_2_d : FRule Features Outcome :=
  ⟨"čl. 97 st. 2 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 7 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d23⟩
def g97_2_d : FRule Features Outcome := c97_2_d
/-- čl. 97 st. 2 tač. e, its own conditions: "za radni staž od 10 do 12 godina - 24 radna dana" -/
def c97_2_e : FRule Features Outcome :=
  ⟨"čl. 97 st. 2 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 12 "godina")))⟩], Outcome.d24⟩
def g97_2_e : FRule Features Outcome := c97_2_e
/-- čl. 97 st. 2 tač. f, its own conditions: "za radni staž od 12 do 15 godina - 25 radnih dana" -/
def c97_2_f : FRule Features Outcome :=
  ⟨"čl. 97 st. 2 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d25⟩
def g97_2_f : FRule Features Outcome := c97_2_f
/-- čl. 97 st. 2 tač. g, its own conditions: "za radni staž od 15 do 20 godina - 27 radnih dana" -/
def c97_2_g : FRule Features Outcome :=
  ⟨"čl. 97 st. 2 tač. g", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d27⟩
def g97_2_g : FRule Features Outcome := c97_2_g
/-- čl. 97 st. 2 tač. h, its own conditions: "za radni staž od 20 do 25 godina - 29 radnih dana" -/
def c97_2_h : FRule Features Outcome :=
  ⟨"čl. 97 st. 2 tač. h", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d29⟩
def g97_2_h : FRule Features Outcome := c97_2_h
/-- čl. 97 st. 2 tač. i, its own conditions: "za radni staž preko 25 godina - 30 radnih dana" -/
def c97_2_i : FRule Features Outcome :=
  ⟨"čl. 97 st. 2 tač. i", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d30⟩
def g97_2_i : FRule Features Outcome := c97_2_i

def rules : List (FRule Features Outcome) :=
  [g97_2_b, g97_2_c, g97_2_d, g97_2_e, g97_2_f, g97_2_g, g97_2_h, g97_2_i]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least three years of service: st. 2 fixes the length of the leave 'kako slijedi', and its rows in whole years begin at three years (tač. b); tač. a ('od šest mjeseci do tri godine') counts months and years and is outside (read by hand). -/
def domain : Condition := (.atom (.cmp 0 .ge 3 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 97 st. 2 tač. b", "čl. 97 st. 2 tač. c"),
      ([5], "čl. 97 st. 2 tač. c", "čl. 97 st. 2 tač. b"),
      ([7], "čl. 97 st. 2 tač. c", "čl. 97 st. 2 tač. d"),
      ([7], "čl. 97 st. 2 tač. d", "čl. 97 st. 2 tač. c"),
      ([10], "čl. 97 st. 2 tač. d", "čl. 97 st. 2 tač. e"),
      ([10], "čl. 97 st. 2 tač. e", "čl. 97 st. 2 tač. d"),
      ([12], "čl. 97 st. 2 tač. e", "čl. 97 st. 2 tač. f"),
      ([12], "čl. 97 st. 2 tač. f", "čl. 97 st. 2 tač. e"),
      ([15], "čl. 97 st. 2 tač. f", "čl. 97 st. 2 tač. g"),
      ([15], "čl. 97 st. 2 tač. g", "čl. 97 st. 2 tač. f"),
      ([20], "čl. 97 st. 2 tač. g", "čl. 97 st. 2 tač. h"),
      ([20], "čl. 97 st. 2 tač. h", "čl. 97 st. 2 tač. g")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c97_2_b : Text.g97_2_b.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_2_b.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c97_2_c : Text.g97_2_c.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_2_c.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c97_2_d : Text.g97_2_d.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_2_d.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

theorem text_reach_c97_2_e : Text.g97_2_e.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_2_e.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c97_2_f : Text.g97_2_f.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_2_f.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c97_2_g : Text.g97_2_g.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_2_g.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c97_2_h : Text.g97_2_h.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_2_h.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c97_2_i : Text.g97_2_i.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g97_2_i.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's paid annual leave for a year (čl. 97 st. 1), by the officer's service (radni staž) in completed years, for the rows of st. 2 tač. b–i. -/
structure AnnualLeave where
  /-- radni staž (godina), in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `AnnualLeave`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading AnnualLeave where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `AnnualLeave`. -/
def feat (s : AnnualLeave) : Features := ⟨⟩

/-- čl. 97 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c97_2_b : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 97 st. 2 tač. b") Text.c97_2_b []

/-- čl. 97 st. 2 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c97_2_c : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 97 st. 2 tač. c") Text.c97_2_c []

/-- čl. 97 st. 2 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c97_2_d : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 97 st. 2 tač. d") Text.c97_2_d []

/-- čl. 97 st. 2 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c97_2_e : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 97 st. 2 tač. e") Text.c97_2_e []

/-- čl. 97 st. 2 tač. f, a duty with no exception written elsewhere. -/
abbrev n_c97_2_f : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 97 st. 2 tač. f") Text.c97_2_f []

/-- čl. 97 st. 2 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c97_2_g : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 97 st. 2 tač. g") Text.c97_2_g []

/-- čl. 97 st. 2 tač. h, a duty with no exception written elsewhere. -/
abbrev n_c97_2_h : Norm AnnualLeave Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 97 st. 2 tač. h") Text.c97_2_h []

theorem collide_c97_2_b_c97_2_c : Collide n_c97_2_b n_c97_2_c ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 97 st. 2 tač. b only, one under čl. 97 st. 2 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c97_2_b_c97_2_c : GenuineConflictAt n_c97_2_b n_c97_2_c ⟨5⟩ :=
  ⟨collide_c97_2_b_c97_2_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c97_2_c_c97_2_d : Collide n_c97_2_c n_c97_2_d ⟨7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 97 st. 2 tač. c only, one under čl. 97 st. 2 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c97_2_c_c97_2_d : GenuineConflictAt n_c97_2_c n_c97_2_d ⟨7⟩ :=
  ⟨collide_c97_2_c_c97_2_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c97_2_d_c97_2_e : Collide n_c97_2_d n_c97_2_e ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 97 st. 2 tač. d only, one under čl. 97 st. 2 tač. e only): no
priority rule settles the collision. -/
theorem genuine_c97_2_d_c97_2_e : GenuineConflictAt n_c97_2_d n_c97_2_e ⟨10⟩ :=
  ⟨collide_c97_2_d_c97_2_e, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c97_2_e_c97_2_f : Collide n_c97_2_e n_c97_2_f ⟨12⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 97 st. 2 tač. e only, one under čl. 97 st. 2 tač. f only): no
priority rule settles the collision. -/
theorem genuine_c97_2_e_c97_2_f : GenuineConflictAt n_c97_2_e n_c97_2_f ⟨12⟩ :=
  ⟨collide_c97_2_e_c97_2_f, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨13⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c97_2_f_c97_2_g : Collide n_c97_2_f n_c97_2_g ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 97 st. 2 tač. f only, one under čl. 97 st. 2 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c97_2_f_c97_2_g : GenuineConflictAt n_c97_2_f n_c97_2_g ⟨15⟩ :=
  ⟨collide_c97_2_f_c97_2_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c97_2_g_c97_2_h : Collide n_c97_2_g n_c97_2_h ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 97 st. 2 tač. g only, one under čl. 97 st. 2 tač. h only): no
priority rule settles the collision. -/
theorem genuine_c97_2_g_c97_2_h : GenuineConflictAt n_c97_2_g n_c97_2_h ⟨20⟩ :=
  ⟨collide_c97_2_g_c97_2_h, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.KsZps97
