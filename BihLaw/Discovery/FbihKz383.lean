import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihKz383

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-kz-383.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Krivični zakon čl. 247 and 383: abuse of powers by a responsible person for the company's gain, by the gain.

* act: Krivični zakon Federacije Bosne i Hercegovine, Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25; jurisdiction `fbih`, rank `law`;
  version: 36/03 with every amending act to 58/25 applied here (no official consolidated text).
* situation: One abuse of powers by a responsible person, by the gain obtained and whether it meets čl. 383 st. 1 and čl. 247 st. 1.
* measures: pribavljena imovinska korist (KM; čl. 383 st. 2: "pribavljena imovinska korist koja prelazi 10.000 KM").
* feature `abuse` (yes/no): iskorištavanje položaja ili ovlašćenja uz pribavljenu korist (čl. 383 st. 1) (čl. 383 st. 1: "iskorišćavanjem svog službenog položaja ili ovlašćenja").
* feature `company` (yes/no): povreda ovlasti s ciljem koristi za pravnu osobu (čl. 247 st. 1) (čl. 247 st. 1: "s ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: The schedule compares two offences; the act lays down no outcome for every abuse..
* reading: The outcome is the penalty band as printed. Two different bands may overlap: a raw collision means that some sentence is allowed by one and forbidden by the other, not that no sentence meets both.
* reading: A paragraph for a higher amount ('koja prelazi 50.000 KM') is strictly narrower than the one for a lower amount or none of the same article: lex specialis, not a lead.
* reading: 'Krivičnim djelom iz stava 1. ovog člana' carries the features of st. 1.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihKz383

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- iskorištavanje položaja ili ovlašćenja uz pribavljenu korist (čl. 383 st. 1) (čl. 383 st. 1: "iskorišćavanjem svog službenog položaja ili ovlašćenja") -/
  abuse : Bool
  /-- povreda ovlasti s ciljem koristi za pravnu osobu (čl. 247 st. 1) (čl. 247 st. 1: "s ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu") -/
  company : Bool
  deriving DecidableEq, Repr

/-- abuse = false, company = false -/
def a0 : Features := ⟨false, false⟩
/-- abuse = false, company = true -/
def a1 : Features := ⟨false, true⟩
/-- abuse = true, company = false -/
def a2 : Features := ⟨true, false⟩
/-- abuse = true, company = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the penalty band. -/
inductive Outcome where
  /-- kaznom zatvora od šest mjeseci do pet godina -/
  | m6to5
  /-- kaznom zatvora od jedne do deset godina -/
  | y1to10
  /-- kaznom zatvora najmanje tri godine -/
  | y3
  /-- kaznom zatvora od jedne do osam godina -/
  | y1to8
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "pribavljena imovinska korist", unit := "KM" }]

/-- čl. 383 st. 1, its own conditions: "Službena ili odgovorna osoba u Federaciji koja iskorišćavanjem svog službenog položaja ili ovlašćenja, prekoračivši granice svoje službene ovlasti ili ne obavivši svoje službene dužnosti, pribavi sebi ili drugom kakvu korist, drugome nanese kakvu štetu ili teže povrijedi prava drugog, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c383_1 : FRule Features Outcome :=
  ⟨"čl. 383 st. 1", [⟨fun f => decide (f.abuse = true), .always⟩], Outcome.m6to5⟩
def g383_1 : FRule Features Outcome := c383_1
/-- čl. 383 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 10.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do deset godina." -/
def c383_2 : FRule Features Outcome :=
  ⟨"čl. 383 st. 2", [⟨fun f => decide (f.abuse = true), (.atom (.cmp 0 .gt 10000 "KM"))⟩], Outcome.y1to10⟩
def g383_2 : FRule Features Outcome := c383_2
/-- čl. 383 st. 3, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 50.000 KM, učinitelj će se kazniti kaznom zatvora najmanje tri godine." -/
def c383_3 : FRule Features Outcome :=
  ⟨"čl. 383 st. 3", [⟨fun f => decide (f.abuse = true), (.atom (.cmp 0 .gt 50000 "KM"))⟩], Outcome.y3⟩
def g383_3 : FRule Features Outcome := c383_3
/-- čl. 247 st. 1, its own conditions: "Odgovorna osoba u pravnoj osobi koja s ciljem pribavljanja protupravne imovinske koristi za tu pravnu osobu:
a) stvara ili drži nedozvoljene fondove u zemlji ili izvan nje;
b) sastavljanjem isprava neistinitog sadržaja, lažnim bilansama, procjenama ili inventurom ili drugim lažnim prikazivanjem ili prikrivanjem činjenica, neistinito prikazuje stanje i kretanje sredstava i ishoda poslovanja, pa time dovede u zabludu upravu pravne osobe pri donošenju odluka o poslovima upravljanja;
c) uskrati plaćanje poreznih i drugih fiskalnih obaveza utvrđenih zakonom;
d) sredstva kojima raspolaže koristi protivno njihovoj namjeni;
e) na drugi način grubo povrijedi ovlasti raspolaganja, korištenja ili upravljanja imovinom pravne osobe, kaznit će se kaznom zatvora od šest mjeseci do pet godina." -/
def c247_1 : FRule Features Outcome :=
  ⟨"čl. 247 st. 1", [⟨fun f => decide (f.company = true), .always⟩], Outcome.m6to5⟩
def g247_1 : FRule Features Outcome := c247_1
/-- čl. 247 st. 2, its own conditions: "Ako je krivičnim djelom iz stava 1. ovog člana pribavljena imovinska korist koja prelazi 200.000 KM, učinitelj će se kazniti kaznom zatvora od jedne do osam godina." -/
def c247_2 : FRule Features Outcome :=
  ⟨"čl. 247 st. 2", [⟨fun f => decide (f.company = true), (.atom (.cmp 0 .gt 200000 "KM"))⟩], Outcome.y1to8⟩
def g247_2 : FRule Features Outcome := c247_2

def rules : List (FRule Features Outcome) :=
  [g383_1, g383_2, g383_3, g247_1, g247_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([200001], "čl. 247 st. 1", "čl. 247 st. 2"),
      ([200001], "čl. 247 st. 2", "čl. 247 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([10001], "čl. 383 st. 1", "čl. 383 st. 2"),
      ([10001], "čl. 383 st. 2", "čl. 383 st. 1"),
      ([50001], "čl. 383 st. 1", "čl. 383 st. 2"),
      ([50001], "čl. 383 st. 1", "čl. 383 st. 3"),
      ([50001], "čl. 383 st. 2", "čl. 383 st. 1"),
      ([50001], "čl. 383 st. 2", "čl. 383 st. 3"),
      ([50001], "čl. 383 st. 3", "čl. 383 st. 1"),
      ([50001], "čl. 383 st. 3", "čl. 383 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([10001], "čl. 383 st. 1", "čl. 383 st. 2"),
      ([10001], "čl. 383 st. 2", "čl. 383 st. 1"),
      ([10001], "čl. 383 st. 2", "čl. 247 st. 1"),
      ([10001], "čl. 247 st. 1", "čl. 383 st. 2"),
      ([50001], "čl. 383 st. 1", "čl. 383 st. 2"),
      ([50001], "čl. 383 st. 1", "čl. 383 st. 3"),
      ([50001], "čl. 383 st. 2", "čl. 383 st. 1"),
      ([50001], "čl. 383 st. 2", "čl. 383 st. 3"),
      ([50001], "čl. 383 st. 2", "čl. 247 st. 1"),
      ([50001], "čl. 383 st. 3", "čl. 383 st. 1"),
      ([50001], "čl. 383 st. 3", "čl. 383 st. 2"),
      ([50001], "čl. 383 st. 3", "čl. 247 st. 1"),
      ([50001], "čl. 247 st. 1", "čl. 383 st. 2"),
      ([50001], "čl. 247 st. 1", "čl. 383 st. 3"),
      ([200001], "čl. 383 st. 1", "čl. 383 st. 2"),
      ([200001], "čl. 383 st. 1", "čl. 383 st. 3"),
      ([200001], "čl. 383 st. 1", "čl. 247 st. 2"),
      ([200001], "čl. 383 st. 2", "čl. 383 st. 1"),
      ([200001], "čl. 383 st. 2", "čl. 383 st. 3"),
      ([200001], "čl. 383 st. 2", "čl. 247 st. 1"),
      ([200001], "čl. 383 st. 2", "čl. 247 st. 2"),
      ([200001], "čl. 383 st. 3", "čl. 383 st. 1"),
      ([200001], "čl. 383 st. 3", "čl. 383 st. 2"),
      ([200001], "čl. 383 st. 3", "čl. 247 st. 1"),
      ([200001], "čl. 383 st. 3", "čl. 247 st. 2"),
      ([200001], "čl. 247 st. 1", "čl. 383 st. 2"),
      ([200001], "čl. 247 st. 1", "čl. 383 st. 3"),
      ([200001], "čl. 247 st. 1", "čl. 247 st. 2"),
      ([200001], "čl. 247 st. 2", "čl. 383 st. 1"),
      ([200001], "čl. 247 st. 2", "čl. 383 st. 2"),
      ([200001], "čl. 247 st. 2", "čl. 383 st. 3"),
      ([200001], "čl. 247 st. 2", "čl. 247 st. 1")] := by decide

theorem text_reach_c383_1 : Text.g383_1.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g383_1.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c383_2 : Text.g383_2.Holds a2 (Logic.vecFun [10001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g383_2.cond a2) = .found [[10001]] by decide)
    (List.Mem.head _)

theorem text_reach_c383_3 : Text.g383_3.Holds a2 (Logic.vecFun [50001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g383_3.cond a2) = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c247_1 : Text.g247_1.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g247_1.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c247_2 : Text.g247_2.Holds a1 (Logic.vecFun [200001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g247_2.cond a1) = .found [[200001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- One abuse of powers by a responsible person, by the gain obtained and whether it meets čl. 383 st. 1 and čl. 247 st. 1. -/
structure Abuse where
  /-- iskorištavanje položaja ili ovlašćenja uz pribavljenu korist (čl. 383 st. 1) -/
  abuse : Bool
  /-- povreda ovlasti s ciljem koristi za pravnu osobu (čl. 247 st. 1) -/
  company : Bool
  /-- pribavljena imovinska korist, in KM -/
  amount : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Abuse`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Abuse where
  measures := Text.measures
  read s _ := s.amount
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Abuse`. -/
def feat (s : Abuse) : Features := ⟨s.abuse, s.company⟩

/-- čl. 247 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c247_1 : Norm Abuse Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 247 st. 1") Text.c247_1 []

/-- čl. 247 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c247_2 : Norm Abuse Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 247 st. 2") Text.c247_2 []

/-- čl. 383 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c383_1 : Norm Abuse Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 383 st. 1") Text.c383_1 []

/-- čl. 383 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c383_2 : Norm Abuse Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 383 st. 2") Text.c383_2 []

/-- čl. 383 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c383_3 : Norm Abuse Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 383 st. 3") Text.c383_3 []

theorem collide_c247_1_c247_2 : Collide n_c247_1 n_c247_2 ⟨false, true, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 247 st. 2 is strictly narrower than čl. 247 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c247_1_c247_2 : Settled n_c247_2 n_c247_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c247_1_c247_2 : ¬ GenuineConflict n_c247_1 n_c247_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c247_1_c247_2)

theorem collide_c383_1_c383_2 : Collide n_c383_1 n_c383_2 ⟨true, false, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 383 st. 2 is strictly narrower than čl. 383 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c383_1_c383_2 : Settled n_c383_2 n_c383_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c383_1_c383_2 : ¬ GenuineConflict n_c383_1 n_c383_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c383_1_c383_2)

theorem collide_c383_1_c383_3 : Collide n_c383_1 n_c383_3 ⟨true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 383 st. 3 is strictly narrower than čl. 383 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c383_1_c383_3 : Settled n_c383_3 n_c383_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c383_1_c383_3 : ¬ GenuineConflict n_c383_1 n_c383_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c383_1_c383_3)

theorem collide_c383_2_c383_3 : Collide n_c383_2 n_c383_3 ⟨true, false, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 383 st. 3 is strictly narrower than čl. 383 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c383_2_c383_3 : Settled n_c383_3 n_c383_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨true, false, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c383_2_c383_3 : ¬ GenuineConflict n_c383_2 n_c383_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c383_2_c383_3)

theorem collide_c383_2_c247_1 : Collide n_c383_2 n_c247_1 ⟨true, true, 10001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 383 st. 2 only, one under čl. 247 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c383_2_c247_1 : GenuineConflictAt n_c383_2 n_c247_1 ⟨true, true, 10001⟩ :=
  ⟨collide_c383_2_c247_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c383_3_c247_1 : Collide n_c383_3 n_c247_1 ⟨true, true, 50001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 383 st. 3 only, one under čl. 247 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c383_3_c247_1 : GenuineConflictAt n_c383_3 n_c247_1 ⟨true, true, 50001⟩ :=
  ⟨collide_c383_3_c247_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c383_1_c247_2 : Collide n_c383_1 n_c247_2 ⟨true, true, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 383 st. 1 only, one under čl. 247 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c383_1_c247_2 : GenuineConflictAt n_c383_1 n_c247_2 ⟨true, true, 200001⟩ :=
  ⟨collide_c383_1_c247_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 200001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c383_2_c247_2 : Collide n_c383_2 n_c247_2 ⟨true, true, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 383 st. 2 only, one under čl. 247 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c383_2_c247_2 : GenuineConflictAt n_c383_2 n_c247_2 ⟨true, true, 200001⟩ :=
  ⟨collide_c383_2_c247_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 10001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 200001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c383_3_c247_2 : Collide n_c383_3 n_c247_2 ⟨true, true, 200001⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 383 st. 3 only, one under čl. 247 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c383_3_c247_2 : GenuineConflictAt n_c383_3 n_c247_2 ⟨true, true, 200001⟩ :=
  ⟨collide_c383_3_c247_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, 50001⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, 200001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihKz383
