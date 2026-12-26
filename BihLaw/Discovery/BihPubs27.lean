import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BihPubs27

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/bih-pubs-27.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

State Pravilnik o ulasku i boravku stranaca čl. 27 st. 1 tač. i, 11, 12: whether the certificate of the state of origin that the applicant has no criminal record is filed, by age and kind of application.

* act: Pravilnik o ulasku i boravku stranaca, Službeni glasnik BiH 25/16, 83/22, 57/24; jurisdiction `state`, rank `bylaw`;
  version: 25/16 as amended by 83/22 and 57/24 (corpus text).
* situation: An application for temporary residence: the applicant's age, whether it asks for an extension at a unit of the Service in BiH, and whether the Service finds the certificate needed.
* measures: godine života stranca (godina; čl. 27 st. 11: "za maloljetnike do 14 godina života").
* feature `extension` (yes/no): extension asked at a unit of the Service in BiH (čl. 27 st. 12: "stranac podnosi zahtjev za produženje privremenog boravka u BiH kod nadležne organizacione jedinice Službe").
* feature `needed` (yes/no): the Service finds the evidence needed (čl. 27 st. 12: "kada Služba procijeni da su navedeni dokazi potrebni").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* gap domain: every application for approval or extension of temporary residence (čl. 27 st. 1: "Uz zahtjev za odobrenje i zahtjev za produženje privremenog boravka stranac je dužan priložiti").
* reading: St. 1 tač. i is the general rule; its duty stands in the lead-in of the list.
* reading: 'do 14 godina života' is read as up to and including 14 (le); read as below 14 the only change is the single year 14, and no rule turns on it.
* reading: St. 12 exempts from the duty 'osim u slučaju kada Služba procijeni da su navedeni dokazi potrebni': its own exception, a condition of the rule.
* not modelled (unsupported): čl. 27 st. 10, "potvrdu da se protiv njega ne vodi krivični postupak i da nije kažnjavan za krivično djelo izdatu od nadležnog organa u BiH": another certificate (of the BiH authority), which st. 11 lifts for the same children and st. 12 does not touch; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BihPubs27

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Pravilnik o ulasku i boravku stranaca (Službeni glasnik BiH 25/16, 83/22, 57/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- extension asked at a unit of the Service in BiH (čl. 27 st. 12: "stranac podnosi zahtjev za produženje privremenog boravka u BiH kod nadležne organizacione jedinice Službe") -/
  extension : Bool
  /-- the Service finds the evidence needed (čl. 27 st. 12: "kada Služba procijeni da su navedeni dokazi potrebni") -/
  needed : Bool
  deriving DecidableEq, Repr

/-- extension = false, needed = false -/
def a0 : Features := ⟨false, false⟩
/-- extension = false, needed = true -/
def a1 : Features := ⟨false, true⟩
/-- extension = true, needed = false -/
def a2 : Features := ⟨true, false⟩
/-- extension = true, needed = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the certificate is filed. -/
inductive Outcome where
  /-- dužan priložiti -/
  | required
  /-- ne dostavljaju se -/
  | notRequired
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "godine života stranca", unit := "godina" }]

/-- čl. 27 st. 1 tač. i, its own conditions: "potvrdu koju je izdao nadležni organ države porijekla da se protiv njega ne vodi krivični postupak i da nije kažnjavan za krivično djelo" -/
def c27_1_i : FRule Features Outcome :=
  ⟨"čl. 27 st. 1 tač. i", [⟨fun _ => true, .always⟩], Outcome.required⟩
def g27_1_i : FRule Features Outcome := c27_1_i
/-- čl. 27 st. 11, its own conditions: "Dokazi iz stava (1) tačke i) i stava (10) ovog člana ne dostavljaju se za maloljetnike do 14 godina života." -/
def c27_11 : FRule Features Outcome :=
  ⟨"čl. 27 st. 11", [⟨fun _ => true, (.atom (.cmp 0 .le 14 "godina"))⟩], Outcome.notRequired⟩
def g27_11 : FRule Features Outcome := c27_11
/-- čl. 27 st. 12, its own conditions: "Ukoliko stranac podnosi zahtjev za produženje privremenog boravka u BiH kod nadležne organizacione jedinice Službe, izuzima se od obaveze pribavljanja dokaza iz stava (1) tač. f), h) i i) ovog člana, osim u slučaju kada Služba procijeni da su navedeni dokazi potrebni." -/
def c27_12 : FRule Features Outcome :=
  ⟨"čl. 27 st. 12", [⟨fun f => decide (f.extension = true) && decide (f.needed = false), .always⟩], Outcome.notRequired⟩
def g27_12 : FRule Features Outcome := c27_12

def rules : List (FRule Features Outcome) :=
  [g27_1_i, g27_11, g27_12]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every application for approval or extension of temporary residence. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([0], "čl. 27 st. 1 tač. i", "čl. 27 st. 11"),
      ([0], "čl. 27 st. 11", "čl. 27 st. 1 tač. i")] := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([0], "čl. 27 st. 1 tač. i", "čl. 27 st. 11"),
      ([0], "čl. 27 st. 11", "čl. 27 st. 1 tač. i")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([0], "čl. 27 st. 1 tač. i", "čl. 27 st. 11"),
      ([0], "čl. 27 st. 1 tač. i", "čl. 27 st. 12"),
      ([0], "čl. 27 st. 11", "čl. 27 st. 1 tač. i"),
      ([0], "čl. 27 st. 12", "čl. 27 st. 1 tač. i"),
      ([15], "čl. 27 st. 1 tač. i", "čl. 27 st. 12"),
      ([15], "čl. 27 st. 12", "čl. 27 st. 1 tač. i")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([0], "čl. 27 st. 1 tač. i", "čl. 27 st. 11"),
      ([0], "čl. 27 st. 11", "čl. 27 st. 1 tač. i")] := by decide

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

theorem text_reach_c27_1_i : Text.g27_1_i.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_1_i.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_11 : Text.g27_11.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_11.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_12 : Text.g27_12.Holds a2 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_12.cond a2) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An application for temporary residence: the applicant's age, whether it asks for an extension at a unit of the Service in BiH, and whether the Service finds the certificate needed. -/
structure ResidenceApplication where
  /-- extension asked at a unit of the Service in BiH -/
  extension : Bool
  /-- the Service finds the evidence needed -/
  needed : Bool
  /-- godine života stranca, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `ResidenceApplication`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading ResidenceApplication where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `ResidenceApplication`. -/
def feat (s : ResidenceApplication) : Features := ⟨s.extension, s.needed⟩

/-- čl. 27 st. 1 tač. i, a duty with no exception written elsewhere. -/
abbrev n_c27_1_i : Norm ResidenceApplication Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 1 tač. i") Text.c27_1_i []

/-- čl. 27 st. 11, a duty with no exception written elsewhere. -/
abbrev n_c27_11 : Norm ResidenceApplication Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 11") Text.c27_11 []

/-- čl. 27 st. 12, a duty with no exception written elsewhere. -/
abbrev n_c27_12 : Norm ResidenceApplication Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 12") Text.c27_12 []

theorem collide_c27_1_i_c27_11 : Collide n_c27_1_i n_c27_11 ⟨false, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 27 st. 11 is strictly narrower than čl. 27 st. 1 tač. i for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c27_1_i_c27_11 : Settled n_c27_11 n_c27_1_i :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 15⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c27_1_i_c27_11 : ¬ GenuineConflict n_c27_1_i n_c27_11 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c27_1_i_c27_11)

theorem collide_c27_1_i_c27_12 : Collide n_c27_1_i n_c27_12 ⟨true, false, 0⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 27 st. 12 is strictly narrower than čl. 27 st. 1 tač. i for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c27_1_i_c27_12 : Settled n_c27_12 n_c27_1_i :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c27_1_i_c27_12 : ¬ GenuineConflict n_c27_1_i n_c27_12 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c27_1_i_c27_12)

end BihLaw.Discovery.BihPubs27
