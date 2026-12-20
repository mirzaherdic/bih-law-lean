import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZdkZps101

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zdk-zps-101.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZDK Zakon o policijskim službenicima čl. 101 st. 2 tač. a–h (16/25): the increase of a police officer's annual leave by years of service (radni staž).

* act: Zakon o policijskim službenicima Zeničko-dobojskog kantona, Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25; jurisdiction `canton-zenicko-dobojski`, rank `law`;
  version: the corpus text of the consolidated 4/14 with 2/18, 1/25 and 16/25 applied (čl. 101 st. 2 as replaced by 16/25 čl. 1 st. 2).
* situation: A police officer's annual leave for a year (čl. 101 st. 1), by the officer's service (ostvareni radni staž) in completed years, for the increase for service of st. 2 tač. a–h.
* measures: ostvareni radni staž (godina) (godina; čl. 101 st. 2 tač. a: "za ostvareni radni staž od 3 do 5 godina").
* gap domain: every officer with at least three years of service: st. 2 increases the base 'prema sljedećim kriterijima', and its bands for service begin at 3 years (tač. a); below 3 years st. 2 gives no increase for service, which is an outcome (the base of 20 days), not a gap (čl. 101 st. 2: "Polazni osnov za korištenje godišnjeg odmora od 20 radnih dana uvećava se prema sljedećim kriterijima:").
* reading: Service (radni staž) in completed years. 'od 3 do 5 godina' is read as the method reads 'od' (from, ge) and 'do' (up to, le): both ends inclusive. On that reading each band shares its upper end with the next band's lower end (5, 7, 10, 12, 15 and 20 years). The other reading, 'do' exclusive where the next band begins with the same number, removes every collision; the text does not say which it means (16/25 wrote the bands so, as the Posavski 17/25 and Tuzlanski 10/26 laws, BIH-0601, BIH-0685).
* reading: tač. h 'preko 25 godina' is above 25 (gt, MH-508); tač. g ends at 25 inclusive, so 25 years falls in tač. g only.
* reading: The outcome is the increase for service in working days; two different increases for one officer and year clash (Outcomes.exact): the bands for service are alternatives (an officer is in one band), not increases that add up, and each says by how much the base 'uvećava se'.
* not modelled (unsupported): čl. 101 st. 2 tač. i, "za zaposlene sa VSS - 4 radna dana": increases for education (tač. i–k), a category, not service; they add to the band for service, so they cannot clash with one; the sum against st. 1 is a computed value.
* not modelled (unsupported): čl. 101 st. 2 tač. m, "učešće u odbrambeno-oslobodilačkom ratu 12-18 mjeseci - 1 radni dan": increases for months of participation in the war (tač. m–o), another measure, written as ranges '12-18', '18-30' and 'više od 30' with no endpoint words run.py reads for the first two; read: '12-18' and '18-30' share 18 months on an inclusive reading (1 or 2 days), the same question as the bands for service, recorded in the same finding's explanation, not apart.
* not modelled (unsupported): čl. 101 st. 2 tač. p, "za majke djece do 7 godina starosti - 3 radna dana": an increase for mothers of a child up to seven, measured by the child's age, adding to the band.
* not modelled (unsupported): čl. 101 st. 1, "Policijski službenici imaju pravo na najmanje 20, a najviše 36 radnih dana plaćenog godišnjeg odmora": a floor and a ceiling on the total leave, a computed sum (base plus the increases of st. 2); the grid does not take a computed value. Read: 20 + 12 + 4 + 3 + 3 = 42 exceeds 36 for a mother with VSS, more than 25 years of service and more than 30 months in the war; the ceiling is the more general rule, the increases the narrower ones, as in BIH-0065 (settled by lex specialis) and the Posavski zp-zps-108, so the pair is not recorded.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZdkZps101

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o policijskim službenicima Zeničko-dobojskog kantona (Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o policijskim službenicima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days by which st. 2 tač. a–h increase the base of 20 working days for service. -/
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

/-- čl. 101 st. 2 tač. a, its own conditions: "za ostvareni radni staž od 3 do 5 godina - 2 radna dana" -/
def c101_2_a : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d2⟩
def g101_2_a : FRule Features Outcome := c101_2_a
/-- čl. 101 st. 2 tač. b, its own conditions: "za ostvareni radni staž od 5 do 7 godina - 4 radna dana" -/
def c101_2_b : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 7 "godina")))⟩], Outcome.d4⟩
def g101_2_b : FRule Features Outcome := c101_2_b
/-- čl. 101 st. 2 tač. c, its own conditions: "za ostvareni radni staž od 7 do 10 godina - 5 radnih dana" -/
def c101_2_c : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. c", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 7 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d5⟩
def g101_2_c : FRule Features Outcome := c101_2_c
/-- čl. 101 st. 2 tač. d, its own conditions: "za ostvareni radni staž od 10 do 12 godina - 6 radnih dana" -/
def c101_2_d : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. d", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 12 "godina")))⟩], Outcome.d6⟩
def g101_2_d : FRule Features Outcome := c101_2_d
/-- čl. 101 st. 2 tač. e, its own conditions: "za ostvareni radni staž od 12 do 15 godina - 7 radnih dana" -/
def c101_2_e : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. e", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d7⟩
def g101_2_e : FRule Features Outcome := c101_2_e
/-- čl. 101 st. 2 tač. f, its own conditions: "za ostvareni radni staž od 15 do 20 godina - 9 radnih dana" -/
def c101_2_f : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. f", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d9⟩
def g101_2_f : FRule Features Outcome := c101_2_f
/-- čl. 101 st. 2 tač. g, its own conditions: "za ostvareni radni staž od 20 do 25 godina - 11 radnih dana" -/
def c101_2_g : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. g", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d11⟩
def g101_2_g : FRule Features Outcome := c101_2_g
/-- čl. 101 st. 2 tač. h, its own conditions: "za ostvareni radni staž preko 25 godina - 12 radnih dana" -/
def c101_2_h : FRule Features Outcome :=
  ⟨"čl. 101 st. 2 tač. h", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d12⟩
def g101_2_h : FRule Features Outcome := c101_2_h

def rules : List (FRule Features Outcome) :=
  [g101_2_a, g101_2_b, g101_2_c, g101_2_d, g101_2_e, g101_2_f, g101_2_g, g101_2_h]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every officer with at least three years of service: st. 2 increases the base 'prema sljedećim kriterijima', and its bands for service begin at 3 years (tač. a); below 3 years st. 2 gives no increase for service, which is an outcome (the base of 20 days), not a gap. -/
def domain : Condition := (.atom (.cmp 0 .ge 3 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 101 st. 2 tač. a", "čl. 101 st. 2 tač. b"),
      ([5], "čl. 101 st. 2 tač. b", "čl. 101 st. 2 tač. a"),
      ([7], "čl. 101 st. 2 tač. b", "čl. 101 st. 2 tač. c"),
      ([7], "čl. 101 st. 2 tač. c", "čl. 101 st. 2 tač. b"),
      ([10], "čl. 101 st. 2 tač. c", "čl. 101 st. 2 tač. d"),
      ([10], "čl. 101 st. 2 tač. d", "čl. 101 st. 2 tač. c"),
      ([12], "čl. 101 st. 2 tač. d", "čl. 101 st. 2 tač. e"),
      ([12], "čl. 101 st. 2 tač. e", "čl. 101 st. 2 tač. d"),
      ([15], "čl. 101 st. 2 tač. e", "čl. 101 st. 2 tač. f"),
      ([15], "čl. 101 st. 2 tač. f", "čl. 101 st. 2 tač. e"),
      ([20], "čl. 101 st. 2 tač. f", "čl. 101 st. 2 tač. g"),
      ([20], "čl. 101 st. 2 tač. g", "čl. 101 st. 2 tač. f")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c101_2_a : Text.g101_2_a.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_a.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_b : Text.g101_2_b.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_b.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_c : Text.g101_2_c.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_c.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_d : Text.g101_2_d.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_d.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_e : Text.g101_2_e.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_e.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_f : Text.g101_2_f.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_f.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_g : Text.g101_2_g.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_g.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c101_2_h : Text.g101_2_h.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g101_2_h.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's annual leave for a year (čl. 101 st. 1), by the officer's service (ostvareni radni staž) in completed years, for the increase for service of st. 2 tač. a–h. -/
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

/-- čl. 101 st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c101_2_a : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. a") Text.c101_2_a []

/-- čl. 101 st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c101_2_b : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. b") Text.c101_2_b []

/-- čl. 101 st. 2 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c101_2_c : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. c") Text.c101_2_c []

/-- čl. 101 st. 2 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c101_2_d : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. d") Text.c101_2_d []

/-- čl. 101 st. 2 tač. e, a duty with no exception written elsewhere. -/
abbrev n_c101_2_e : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. e") Text.c101_2_e []

/-- čl. 101 st. 2 tač. f, a duty with no exception written elsewhere. -/
abbrev n_c101_2_f : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. f") Text.c101_2_f []

/-- čl. 101 st. 2 tač. g, a duty with no exception written elsewhere. -/
abbrev n_c101_2_g : Norm LeaveIncrease Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 101 st. 2 tač. g") Text.c101_2_g []

theorem collide_c101_2_a_c101_2_b : Collide n_c101_2_a n_c101_2_b ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. a only, one under čl. 101 st. 2 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c101_2_a_c101_2_b : GenuineConflictAt n_c101_2_a n_c101_2_b ⟨5⟩ :=
  ⟨collide_c101_2_a_c101_2_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_b_c101_2_c : Collide n_c101_2_b n_c101_2_c ⟨7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. b only, one under čl. 101 st. 2 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c101_2_b_c101_2_c : GenuineConflictAt n_c101_2_b n_c101_2_c ⟨7⟩ :=
  ⟨collide_c101_2_b_c101_2_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_c_c101_2_d : Collide n_c101_2_c n_c101_2_d ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. c only, one under čl. 101 st. 2 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c101_2_c_c101_2_d : GenuineConflictAt n_c101_2_c n_c101_2_d ⟨10⟩ :=
  ⟨collide_c101_2_c_c101_2_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_d_c101_2_e : Collide n_c101_2_d n_c101_2_e ⟨12⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. d only, one under čl. 101 st. 2 tač. e only): no
priority rule settles the collision. -/
theorem genuine_c101_2_d_c101_2_e : GenuineConflictAt n_c101_2_d n_c101_2_e ⟨12⟩ :=
  ⟨collide_c101_2_d_c101_2_e, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨13⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_e_c101_2_f : Collide n_c101_2_e n_c101_2_f ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. e only, one under čl. 101 st. 2 tač. f only): no
priority rule settles the collision. -/
theorem genuine_c101_2_e_c101_2_f : GenuineConflictAt n_c101_2_e n_c101_2_f ⟨15⟩ :=
  ⟨collide_c101_2_e_c101_2_f, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c101_2_f_c101_2_g : Collide n_c101_2_f n_c101_2_g ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 101 st. 2 tač. f only, one under čl. 101 st. 2 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c101_2_f_c101_2_g : GenuineConflictAt n_c101_2_f n_c101_2_g ⟨20⟩ :=
  ⟨collide_c101_2_f_c101_2_g, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZdkZps101
