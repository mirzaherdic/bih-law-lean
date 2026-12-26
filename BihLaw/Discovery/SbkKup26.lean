import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.SbkKup26

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/sbk-kup-26.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Srednjobosanski kanton collective agreement for police officers (7/25) čl. 26 st. 1 b): the increase of annual leave by years of work service.

* act: Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona, Službene novine Srednjobosanskog kantona 7/25; jurisdiction `canton-srednjobosanski`, rank `bylaw`;
  version: the corpus text of 7/25 as published (8/26 only prolongs it).
* situation: A police officer's annual leave for a year (čl. 19), by the officer's work service (radni staž) in completed years, for the increase of čl. 26 st. 1 b).
* measures: radni staž (godina) (godina; čl. 26 st. 1: "po osnovu radnog staža:").
* gap domain: at least three years of work service, where the bands begin (čl. 26 st. 1: "Polazna osnova godišnjeg odmora (najmanji broj radnih dana) iz člana 19. ovog Ugovora za policijske službenike uvećava se prema sljedećim osnovama i mjerilima:").
* reading: Work service in completed years. 'od 3 do 5 godina' is read as the method reads 'od' (ge) and 'do' (le): both ends inclusive, so each band shares its upper end with the next (5, 7, 10, 12, 15, 20 years). The other reading, 'do' exclusive where the next band begins with the same number, removes every collision; the text does not say which it means.
* reading: 'preko 25 godina' is above 25 (gt); the band before ends at 25 inclusive, so 25 years falls there only.
* reading: Two different increases for one officer and year clash (Outcomes.exact): the bands are steps of one ground, not increases that add up; st. 2 adds the days of the different grounds.
* not modelled (unsupported): čl. 26 st. 1, "po osnovu stručne spreme:": an increase by another ground, which adds to the band.
* not modelled (unsupported): čl. 26 st. 1, "po osnovu zdravstvenog i socijalnog stanja i drugih uslova u kojima zaposlenik živi i radi:": increases by another ground, which add to the band.
* not modelled (unsupported): čl. 26 st. 2, "ukupno trajanje godišnjeg odmora ne može biti duže od 30 radnih dana u jednoj godini.": a ceiling on the total leave, a computed sum; it cuts the sum and collides with no band.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.SbkKup26

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona (Službene novine Srednjobosanskog kantona 7/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .bylaw, act := "Kolektivni ugovor za policijske službenike u Ministarstvu unutrašnjih poslova Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 7/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of working days by which čl. 26 st. 1 b) increases the starting annual leave for work service. -/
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

def measures : List Measure := [{ name := "radni staž (godina)", unit := "godina" }]

/-- čl. 26 st. 1 tač. b row 1, its own conditions: "za ostvareni radni staž od 3 do 5 godina, 2 radna dana" -/
def c26_1_b_r1 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. b row 1", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 3 "godina")) (.atom (.cmp 0 .le 5 "godina")))⟩], Outcome.d2⟩
def g26_1_b_r1 : FRule Features Outcome := c26_1_b_r1
/-- čl. 26 st. 1 tač. b row 2, its own conditions: "za ostvareni radni staž od 5 do 7 godina, 4 radna dana" -/
def c26_1_b_r2 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. b row 2", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 5 "godina")) (.atom (.cmp 0 .le 7 "godina")))⟩], Outcome.d4⟩
def g26_1_b_r2 : FRule Features Outcome := c26_1_b_r2
/-- čl. 26 st. 1 tač. b row 3, its own conditions: "za ostvareni radni staž od 7 do 10 godina, 5 radnih dana" -/
def c26_1_b_r3 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. b row 3", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 7 "godina")) (.atom (.cmp 0 .le 10 "godina")))⟩], Outcome.d5⟩
def g26_1_b_r3 : FRule Features Outcome := c26_1_b_r3
/-- čl. 26 st. 1 tač. b row 4, its own conditions: "za ostvareni radni staž od 10 do 12 godina, 6 radnih dana" -/
def c26_1_b_r4 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. b row 4", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 10 "godina")) (.atom (.cmp 0 .le 12 "godina")))⟩], Outcome.d6⟩
def g26_1_b_r4 : FRule Features Outcome := c26_1_b_r4
/-- čl. 26 st. 1 tač. b row 5, its own conditions: "za ostvareni radni staž od 12 do 15 godina, 7 radnih dana" -/
def c26_1_b_r5 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. b row 5", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 12 "godina")) (.atom (.cmp 0 .le 15 "godina")))⟩], Outcome.d7⟩
def g26_1_b_r5 : FRule Features Outcome := c26_1_b_r5
/-- čl. 26 st. 1 tač. b row 6, its own conditions: "za ostvareni radni staž od 15 do 20 godina, 9 radnih dana" -/
def c26_1_b_r6 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. b row 6", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 15 "godina")) (.atom (.cmp 0 .le 20 "godina")))⟩], Outcome.d9⟩
def g26_1_b_r6 : FRule Features Outcome := c26_1_b_r6
/-- čl. 26 st. 1 tač. b row 7, its own conditions: "za ostvareni radni staž od 20 do 25 godina, 11 radnih dana" -/
def c26_1_b_r7 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. b row 7", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 20 "godina")) (.atom (.cmp 0 .le 25 "godina")))⟩], Outcome.d11⟩
def g26_1_b_r7 : FRule Features Outcome := c26_1_b_r7
/-- čl. 26 st. 1 tač. b row 8, its own conditions: "za ostvareni radni staž preko 25 godina, 12 radnih dana" -/
def c26_1_b_r8 : FRule Features Outcome :=
  ⟨"čl. 26 st. 1 tač. b row 8", [⟨fun _ => true, (.atom (.cmp 0 .gt 25 "godina"))⟩], Outcome.d12⟩
def g26_1_b_r8 : FRule Features Outcome := c26_1_b_r8

def rules : List (FRule Features Outcome) :=
  [g26_1_b_r1, g26_1_b_r2, g26_1_b_r3, g26_1_b_r4, g26_1_b_r5, g26_1_b_r6, g26_1_b_r7, g26_1_b_r8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: at least three years of work service, where the bands begin. -/
def domain : Condition := (.atom (.cmp 0 .ge 3 "godina"))

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([5], "čl. 26 st. 1 tač. b row 1", "čl. 26 st. 1 tač. b row 2"),
      ([5], "čl. 26 st. 1 tač. b row 2", "čl. 26 st. 1 tač. b row 1"),
      ([7], "čl. 26 st. 1 tač. b row 2", "čl. 26 st. 1 tač. b row 3"),
      ([7], "čl. 26 st. 1 tač. b row 3", "čl. 26 st. 1 tač. b row 2"),
      ([10], "čl. 26 st. 1 tač. b row 3", "čl. 26 st. 1 tač. b row 4"),
      ([10], "čl. 26 st. 1 tač. b row 4", "čl. 26 st. 1 tač. b row 3"),
      ([12], "čl. 26 st. 1 tač. b row 4", "čl. 26 st. 1 tač. b row 5"),
      ([12], "čl. 26 st. 1 tač. b row 5", "čl. 26 st. 1 tač. b row 4"),
      ([15], "čl. 26 st. 1 tač. b row 5", "čl. 26 st. 1 tač. b row 6"),
      ([15], "čl. 26 st. 1 tač. b row 6", "čl. 26 st. 1 tač. b row 5"),
      ([20], "čl. 26 st. 1 tač. b row 6", "čl. 26 st. 1 tač. b row 7"),
      ([20], "čl. 26 st. 1 tač. b row 7", "čl. 26 st. 1 tač. b row 6")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c26_1_b_r1 : Text.g26_1_b_r1.Holds a0 (Logic.vecFun [3]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_b_r1.cond a0) = .found [[3]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_b_r2 : Text.g26_1_b_r2.Holds a0 (Logic.vecFun [5]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_b_r2.cond a0) = .found [[5]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_b_r3 : Text.g26_1_b_r3.Holds a0 (Logic.vecFun [7]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_b_r3.cond a0) = .found [[7]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_b_r4 : Text.g26_1_b_r4.Holds a0 (Logic.vecFun [10]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_b_r4.cond a0) = .found [[10]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_b_r5 : Text.g26_1_b_r5.Holds a0 (Logic.vecFun [12]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_b_r5.cond a0) = .found [[12]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_b_r6 : Text.g26_1_b_r6.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_b_r6.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_b_r7 : Text.g26_1_b_r7.Holds a0 (Logic.vecFun [20]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_b_r7.cond a0) = .found [[20]] by decide)
    (List.Mem.head _)

theorem text_reach_c26_1_b_r8 : Text.g26_1_b_r8.Holds a0 (Logic.vecFun [26]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g26_1_b_r8.cond a0) = .found [[26]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A police officer's annual leave for a year (čl. 19), by the officer's work service (radni staž) in completed years, for the increase of čl. 26 st. 1 b). -/
structure LeaveIncreaseSbkKup where
  /-- radni staž (godina), in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `LeaveIncreaseSbkKup`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading LeaveIncreaseSbkKup where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `LeaveIncreaseSbkKup`. -/
def feat (s : LeaveIncreaseSbkKup) : Features := ⟨⟩

/-- čl. 26 st. 1 tač. b row 1, a duty with no exception written elsewhere. -/
abbrev n_c26_1_b_r1 : Norm LeaveIncreaseSbkKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1 tač. b row 1") Text.c26_1_b_r1 []

/-- čl. 26 st. 1 tač. b row 2, a duty with no exception written elsewhere. -/
abbrev n_c26_1_b_r2 : Norm LeaveIncreaseSbkKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1 tač. b row 2") Text.c26_1_b_r2 []

/-- čl. 26 st. 1 tač. b row 3, a duty with no exception written elsewhere. -/
abbrev n_c26_1_b_r3 : Norm LeaveIncreaseSbkKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1 tač. b row 3") Text.c26_1_b_r3 []

/-- čl. 26 st. 1 tač. b row 4, a duty with no exception written elsewhere. -/
abbrev n_c26_1_b_r4 : Norm LeaveIncreaseSbkKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1 tač. b row 4") Text.c26_1_b_r4 []

/-- čl. 26 st. 1 tač. b row 5, a duty with no exception written elsewhere. -/
abbrev n_c26_1_b_r5 : Norm LeaveIncreaseSbkKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1 tač. b row 5") Text.c26_1_b_r5 []

/-- čl. 26 st. 1 tač. b row 6, a duty with no exception written elsewhere. -/
abbrev n_c26_1_b_r6 : Norm LeaveIncreaseSbkKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1 tač. b row 6") Text.c26_1_b_r6 []

/-- čl. 26 st. 1 tač. b row 7, a duty with no exception written elsewhere. -/
abbrev n_c26_1_b_r7 : Norm LeaveIncreaseSbkKup Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 26 st. 1 tač. b row 7") Text.c26_1_b_r7 []

theorem collide_c26_1_b_r1_c26_1_b_r2 : Collide n_c26_1_b_r1 n_c26_1_b_r2 ⟨5⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 1 tač. b row 1 only, one under čl. 26 st. 1 tač. b row 2 only): no
priority rule settles the collision. -/
theorem genuine_c26_1_b_r1_c26_1_b_r2 : GenuineConflictAt n_c26_1_b_r1 n_c26_1_b_r2 ⟨5⟩ :=
  ⟨collide_c26_1_b_r1_c26_1_b_r2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨6⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_1_b_r2_c26_1_b_r3 : Collide n_c26_1_b_r2 n_c26_1_b_r3 ⟨7⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 1 tač. b row 2 only, one under čl. 26 st. 1 tač. b row 3 only): no
priority rule settles the collision. -/
theorem genuine_c26_1_b_r2_c26_1_b_r3 : GenuineConflictAt n_c26_1_b_r2 n_c26_1_b_r3 ⟨7⟩ :=
  ⟨collide_c26_1_b_r2_c26_1_b_r3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨5⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨8⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_1_b_r3_c26_1_b_r4 : Collide n_c26_1_b_r3 n_c26_1_b_r4 ⟨10⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 1 tač. b row 3 only, one under čl. 26 st. 1 tač. b row 4 only): no
priority rule settles the collision. -/
theorem genuine_c26_1_b_r3_c26_1_b_r4 : GenuineConflictAt n_c26_1_b_r3 n_c26_1_b_r4 ⟨10⟩ :=
  ⟨collide_c26_1_b_r3_c26_1_b_r4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨7⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨11⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_1_b_r4_c26_1_b_r5 : Collide n_c26_1_b_r4 n_c26_1_b_r5 ⟨12⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 1 tač. b row 4 only, one under čl. 26 st. 1 tač. b row 5 only): no
priority rule settles the collision. -/
theorem genuine_c26_1_b_r4_c26_1_b_r5 : GenuineConflictAt n_c26_1_b_r4 n_c26_1_b_r5 ⟨12⟩ :=
  ⟨collide_c26_1_b_r4_c26_1_b_r5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨10⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨13⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_1_b_r5_c26_1_b_r6 : Collide n_c26_1_b_r5 n_c26_1_b_r6 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 1 tač. b row 5 only, one under čl. 26 st. 1 tač. b row 6 only): no
priority rule settles the collision. -/
theorem genuine_c26_1_b_r5_c26_1_b_r6 : GenuineConflictAt n_c26_1_b_r5 n_c26_1_b_r6 ⟨15⟩ :=
  ⟨collide_c26_1_b_r5_c26_1_b_r6, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨12⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c26_1_b_r6_c26_1_b_r7 : Collide n_c26_1_b_r6 n_c26_1_b_r7 ⟨20⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 26 st. 1 tač. b row 6 only, one under čl. 26 st. 1 tač. b row 7 only): no
priority rule settles the collision. -/
theorem genuine_c26_1_b_r6_c26_1_b_r7 : GenuineConflictAt n_c26_1_b_r6 n_c26_1_b_r7 ⟨20⟩ :=
  ⟨collide_c26_1_b_r6_c26_1_b_r7, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨15⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨21⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.SbkKup26
