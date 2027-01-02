import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Jrm8

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-jrm-8.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 public order law čl. 8 st. 1, 4 and 6: the fine for noise in a flat, by the hour and by a group or mask.

* act: Zakon o javnom redu i miru, Narodne novine Hercegbosanske županije 6/23, 7/23; jurisdiction `canton-10`, rank `law`;
  version: Narodne novine Hercegbosanske županije 6/23, 7/23, as read in corpus/.
* situation: Noise in a flat that disturbs the tenants, by whether it falls in the hours of rest (15 to 17, 22 to 06) and whether it is made in a group or masked.
* measures: .
* feature `rest` (yes/no): vrijeme od 15 do 17 i od 22 do 06 sati (čl. 8 st. 4: "u vremenu od 15.00 do 17.00 i od 22.00 do 06.00 sati").
* feature `group` (yes/no): grupa ili maska (čl. 8 st. 6: "u sastavu grupe ili se počinitelj uporabom maske ili drugog predmeta maskirao radi prikrivanja identiteta").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every noise of st. 1 (čl. 8 st. 1: "Tko u stanu ili zajedničkim prostorijama stvara ili izaziva buku").
* reading: The outcome is the fine range as printed. Two different ranges may overlap: a raw collision means that some fine is allowed by one and forbidden by the other, not that no fine meets both.
* reading: The hours are a yes/no feature (inside or outside the printed hours), not a threshold: clock times are no count the grid takes.
* reading: St. 4 and 6 name the offence of the paragraph before as their own condition, so each is its graver and narrower form.
* reading: St. 6 takes over the hours of st. 4 by reference.
* not modelled (unsupported): čl. 8 st. 2, "škripom guma ili bukom vozila ili iz vozila": the meeting with st. 3 and with st. 1 turns on facts and definitions; recorded as BIH-2967, 2968 and 2969.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Jrm8

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom redu i miru (Narodne novine Hercegbosanske županije 6/23, 7/23). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- vrijeme od 15 do 17 i od 22 do 06 sati (čl. 8 st. 4: "u vremenu od 15.00 do 17.00 i od 22.00 do 06.00 sati") -/
  rest : Bool
  /-- grupa ili maska (čl. 8 st. 6: "u sastavu grupe ili se počinitelj uporabom maske ili drugog predmeta maskirao radi prikrivanja identiteta") -/
  group : Bool
  deriving DecidableEq, Repr

/-- rest = false, group = false -/
def a0 : Features := ⟨false, false⟩
/-- rest = false, group = true -/
def a1 : Features := ⟨false, true⟩
/-- rest = true, group = false -/
def a2 : Features := ⟨true, false⟩
/-- rest = true, group = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the fine range. -/
inductive Outcome where
  /-- od 100,00 KM do 300,00 KM -/
  | f100
  /-- od 200,00 KM do 400,00 KM -/
  | f200
  /-- od 400,00 do 800,00 KM -/
  | f400
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 8 st. 1, its own conditions: "(1) Tko u stanu ili zajedničkim prostorijama stvara ili izaziva buku galamom, lupanjem ili puštanjem preglasne glazbe ili na drugi način, uslijed čega dolazi do negodovanja i uznemirenja građana ili stanara u stambenoj zgradi, kaznit će se novčanom kaznom od 100,00 KM do 300,00 KM." -/
def c8_1 : FRule Features Outcome :=
  ⟨"čl. 8 st. 1", [⟨fun _ => true, .always⟩], Outcome.f100⟩
def g8_1 : FRule Features Outcome := c8_1
/-- čl. 8 st. 4, its own conditions: "(4) Tko prekršaj iz stavka (1) ovog članka počini u vremenu od 15.00 do 17.00 i od 22.00 do 06.00 sati, kaznit će se novčanom kaznom od 200,00 KM do 400,00 KM." -/
def c8_4 : FRule Features Outcome :=
  ⟨"čl. 8 st. 4", [⟨fun f => decide (f.rest = true), .always⟩], Outcome.f200⟩
def g8_4 : FRule Features Outcome := c8_4
/-- čl. 8 st. 6, its own conditions: "(6) Tko prekršaj iz stavka (4) ovog članka počini u sastavu grupe ili se počinitelj uporabom maske ili drugog predmeta maskirao radi prikrivanja identiteta, kaznit će se novčanom kaznom u iznosu od 400,00 do 800,00 KM." -/
def c8_6 : FRule Features Outcome :=
  ⟨"čl. 8 st. 6", [⟨fun f => decide (f.rest = true) && decide (f.group = true), .always⟩], Outcome.f400⟩
def g8_6 : FRule Features Outcome := c8_6

def rules : List (FRule Features Outcome) :=
  [g8_1, g8_4, g8_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every noise of st. 1. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 8 st. 1", "čl. 8 st. 4"),
      ([], "čl. 8 st. 4", "čl. 8 st. 1")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 8 st. 1", "čl. 8 st. 4"),
      ([], "čl. 8 st. 1", "čl. 8 st. 6"),
      ([], "čl. 8 st. 4", "čl. 8 st. 1"),
      ([], "čl. 8 st. 4", "čl. 8 st. 6"),
      ([], "čl. 8 st. 6", "čl. 8 st. 1"),
      ([], "čl. 8 st. 6", "čl. 8 st. 4")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text, a3: every value of the domain has an outcome. -/
theorem text_gaps_3 : checkGaps (Text.schedule.at a3) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c8_1 : Text.g8_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_4 : Text.g8_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c8_6 : Text.g8_6.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g8_6.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- Noise in a flat that disturbs the tenants, by whether it falls in the hours of rest (15 to 17, 22 to 06) and whether it is made in a group or masked. -/
structure FlatNoise where
  /-- vrijeme od 15 do 17 i od 22 do 06 sati -/
  rest : Bool
  /-- grupa ili maska -/
  group : Bool
  deriving DecidableEq, Repr

/-- The measures of a `FlatNoise`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading FlatNoise where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `FlatNoise`. -/
def feat (s : FlatNoise) : Features := ⟨s.rest, s.group⟩

/-- čl. 8 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c8_1 : Norm FlatNoise Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 1") Text.c8_1 []

/-- čl. 8 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c8_4 : Norm FlatNoise Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 4") Text.c8_4 []

/-- čl. 8 st. 6, a duty with no exception written elsewhere. -/
abbrev n_c8_6 : Norm FlatNoise Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 8 st. 6") Text.c8_6 []

theorem collide_c8_1_c8_4 : Collide n_c8_1 n_c8_4 ⟨true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 8 st. 4 is strictly narrower than čl. 8 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c8_1_c8_4 : Settled n_c8_4 n_c8_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c8_1_c8_4 : ¬ GenuineConflict n_c8_1 n_c8_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c8_1_c8_4)

theorem collide_c8_1_c8_6 : Collide n_c8_1 n_c8_6 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 8 st. 6 is strictly narrower than čl. 8 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c8_1_c8_6 : Settled n_c8_6 n_c8_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c8_1_c8_6 : ¬ GenuineConflict n_c8_1 n_c8_6 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c8_1_c8_6)

theorem collide_c8_4_c8_6 : Collide n_c8_4 n_c8_6 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 8 st. 6 is strictly narrower than čl. 8 st. 4 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c8_4_c8_6 : Settled n_c8_6 n_c8_4 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c8_4_c8_6 : ¬ GenuineConflict n_c8_4 n_c8_6 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c8_4_c8_6)

end BihLaw.Discovery.K10Jrm8
