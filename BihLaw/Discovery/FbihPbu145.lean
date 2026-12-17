import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPbu145

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-pbu-145.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Pravilnik o bližim uvjetima prostora, opreme i kadra … čl. 145 tač. a–c: the floor area per bed in a patient room, by the patient's age.

* act: Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama, Službene novine Federacije BiH 5/20, 1/26; jurisdiction `fbih`, rank `bylaw`;
  version: the corpus text of 5/20 with 1/26 applied (not an official consolidated text; čl. 145 as published in 5/20).
* situation: A bed in a patient room (bolesnička soba), by the age in years of the patient it is for; the beds of tač. d–f (adults with infectious diseases, persons of reduced functional ability, intensive care) are left out of every rule alike.
* measures: uzrast pacijenta (godina; čl. 145: "b) za djecu od 2 do 6 godina - 4,5 m2").
* gap domain: every bed in a patient room: the article requires an area 'za svaku bolesničku postelju' and sorts the beds by the patient's age from newborns ('novorođenčad') to adults ('odrasle'), so each bed of tač. a–c's patients has an area (čl. 145: "U bolesničkim sobama za svaku bolesničku postelju osigurava se površina:").
* reading: Measure: the patient's age in whole years. 'do 2 godine' is at most 2, 'od 2 do 6 godina' 2 to 6 inclusive, 'stariju od 7 godina' above 7 ('stariji od' gt, MH-525; the accusative 'stariju' read like 'stariji', MH-548). Adults are above 7.
* reading: Whatever the unit, tač. b ends at 6 and tač. c begins above 7: counted in completed years the hole is the child of exactly 7 years; read as continuous age, every child older than 6 and not older than 7. Only a reading that takes 'od 2 do 6 godina' in completed years and 'starije od 7 godina' as 'from the seventh birthday' closes it, and the words do not say so.
* reading: The areas are minimum conditions of the rulebook ('bližim uvjetima'): a bed for a child of exactly 2 years meets tač. a and b with 4,5 m2, so their meeting at 2 is no conflict. The gap is the finding the search looks for.
* not modelled (unsupported): čl. 145, "d) za odrasle oboljele od zaraznih bolesti - 6,0 m2": another category of patient (adults with infectious diseases), left out of the situation.
* not modelled (unsupported): čl. 145, "e) za djecu i odrasle smanjenih funkcionalnih sposobnosti - 6,5 m2": another category of patient (reduced functional ability), left out of the situation.
* not modelled (unsupported): čl. 145, "f) u jedinici intenzivnog liječenja - 6,5 m2 po postelji": intensive care beds, left out of the situation; the distances in cm are another measure.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPbu145

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama (Službene novine Federacije BiH 5/20, 1/26). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the floor area the paragraph requires for each bed. -/
inductive Outcome where
  /-- 4,0 m2 -/
  | m40
  /-- 4,5 m2 -/
  | m45
  /-- 5,0 m2 -/
  | m50
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "uzrast pacijenta", unit := "godina" }]

/-- čl. 145 tač. a, its own conditions: "a) za novorođenčad i djecu do 2 godine - 4,0 m2" -/
def c145_a : FRule Features Outcome :=
  ⟨"čl. 145 tač. a", [⟨fun _ => true, (.atom (.cmp 0 .le 2 "godina"))⟩], Outcome.m40⟩
def g145_a : FRule Features Outcome := c145_a
/-- čl. 145 tač. b, its own conditions: "b) za djecu od 2 do 6 godina - 4,5 m2" -/
def c145_b : FRule Features Outcome :=
  ⟨"čl. 145 tač. b", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 2 "godina")) (.atom (.cmp 0 .le 6 "godina")))⟩], Outcome.m45⟩
def g145_b : FRule Features Outcome := c145_b
/-- čl. 145 tač. c, its own conditions: "c) za odrasle i djecu stariju od 7 godina, odvojeno po spolu - 5,0 m2" -/
def c145_c : FRule Features Outcome :=
  ⟨"čl. 145 tač. c", [⟨fun _ => true, (.atom (.cmp 0 .gt 7 "godina"))⟩], Outcome.m50⟩
def g145_c : FRule Features Outcome := c145_c

def rules : List (FRule Features Outcome) :=
  [g145_a, g145_b, g145_c]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every bed in a patient room: the article requires an area 'za svaku bolesničku postelju' and sorts the beds by the patient's age from newborns ('novorođenčad') to adults ('odrasle'), so each bed of tač. a–c's patients has an area. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([2], "čl. 145 tač. a", "čl. 145 tač. b"),
      ([2], "čl. 145 tač. b", "čl. 145 tač. a")] := by decide

/-- Text, a0: values of the domain with no outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .found [[7]] := by decide

theorem text_reach_c145_a : Text.g145_a.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g145_a.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c145_b : Text.g145_b.Holds a0 (Logic.vecFun [2]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g145_b.cond a0) = .found [[2]] by decide)
    (List.Mem.head _)

theorem text_reach_c145_c : Text.g145_c.Holds a0 (Logic.vecFun [8]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g145_c.cond a0) = .found [[8]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A bed in a patient room (bolesnička soba), by the age in years of the patient it is for; the beds of tač. d–f (adults with infectious diseases, persons of reduced functional ability, intensive care) are left out of every rule alike. -/
structure Bed where
  /-- uzrast pacijenta, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Bed`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Bed where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Bed`. -/
def feat (s : Bed) : Features := ⟨⟩

/-- čl. 145 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c145_a : Norm Bed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 145 tač. a") Text.c145_a []

/-- čl. 145 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c145_b : Norm Bed Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 145 tač. b") Text.c145_b []

theorem collide_c145_a_c145_b : Collide n_c145_a n_c145_b ⟨2⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 145 tač. a only, one under čl. 145 tač. b only): no
priority rule settles the collision. -/
theorem genuine_c145_a_c145_b : GenuineConflictAt n_c145_a n_c145_b ⟨2⟩ :=
  ⟨collide_c145_a_c145_b, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨3⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihPbu145
