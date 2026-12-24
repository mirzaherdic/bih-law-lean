import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZmk27

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zmk-27.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o matičnim knjigama čl. 27 st. 2–5: the register of deaths in which a death is entered.

* act: Zakon o matičnim knjigama, Službene novine Federacije BiH 37/12, 80/14, 40/19 (presuda Ustavnog suda FBiH U-27/18); jurisdiction `fbih`, rank `law`;
  version: 37/12 with 80/14 applied here (no official consolidated text).
* situation: A death on the territory of the Federation of a person whose last registered residence was in the Federation, by whether the place of death is unknown, whether it happened in a means of transport or because of a traffic accident, and whether the burial is outside the Federation.
* measures: .
* feature `unknownPlace` (yes/no): ne zna se gdje je smrt nastupila (čl. 27 st. 3: "Ako se ne zna gdje je smrt nastupila").
* feature `traffic` (yes/no): smrt u saobraćajnom sredstvu ili zbog saobraćajne nezgode (čl. 27 st. 4: "Činjenica smrti koja je nastupila u saobraćajnom sredstvu u toku prijevoza kao i smrt koja je nastupila zbog saobraćajne nezgode").
* feature `buriedOutside` (yes/no): sahrana u inozemstvu, drugom entitetu ili Brčko Distriktu (čl. 27 st. 5: "Ako se lice koje je umrlo na teritoriji Federacije sahranjuje u inozemstvu ili u drugom entitetu ili Brčko Distriku").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: st. 2 is the general rule for every death, so each situation has a register; a gap search over the three features would list nothing.
* reading: Every situation is the death of a person whose last registered residence was in the Federation, so only the first alternative of st. 2 is used; the restriction applies to every rule alike.
* reading: st. 3, 4 and 5 each name a special case of the deaths of st. 2, so their collisions with st. 2 are settled by lex specialis; the FBiH instruction on keeping the registers (čl. 113a) sorts the cases the same way.
* reading: st. 3, 4 and 5 cross each other: a person may die in a traffic accident in the Federation and be buried in Republika Srpska (st. 4, 5), or be found dead after a journey with the place of death unknown (st. 3, 4). No paragraph refers to another.
* reading: st. 3 with st. 5: the register of the place of death cannot be named when that place is unknown, so st. 5 is read as presupposing a known place; the raw collision of the two is not a finding.
* reading: A death is entered in one register of deaths, so two different places exclude each other (Outcomes.exact).
* not modelled (unsupported): čl. 27 st. 1, "najkasnije u roku od 24 sata od momenta smrti zdravstvenoj ustanovi": a time limit for another report, to the health institution.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZmk27

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o matičnim knjigama (Službene novine Federacije BiH 37/12, 80/14, 40/19 (presuda Ustavnog suda FBiH U-27/18)). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o matičnim knjigama",
    gazette := "Službene novine Federacije BiH 37/12, 80/14, 40/19 (presuda Ustavnog suda FBiH U-27/18)", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ne zna se gdje je smrt nastupila (čl. 27 st. 3: "Ako se ne zna gdje je smrt nastupila") -/
  unknownPlace : Bool
  /-- smrt u saobraćajnom sredstvu ili zbog saobraćajne nezgode (čl. 27 st. 4: "Činjenica smrti koja je nastupila u saobraćajnom sredstvu u toku prijevoza kao i smrt koja je nastupila zbog saobraćajne nezgode") -/
  traffic : Bool
  /-- sahrana u inozemstvu, drugom entitetu ili Brčko Distriktu (čl. 27 st. 5: "Ako se lice koje je umrlo na teritoriji Federacije sahranjuje u inozemstvu ili u drugom entitetu ili Brčko Distriku") -/
  buriedOutside : Bool
  deriving DecidableEq, Repr

/-- unknownPlace = false, traffic = false, buriedOutside = false -/
def a0 : Features := ⟨false, false, false⟩
/-- unknownPlace = false, traffic = false, buriedOutside = true -/
def a1 : Features := ⟨false, false, true⟩
/-- unknownPlace = false, traffic = true, buriedOutside = false -/
def a2 : Features := ⟨false, true, false⟩
/-- unknownPlace = false, traffic = true, buriedOutside = true -/
def a3 : Features := ⟨false, true, true⟩
/-- unknownPlace = true, traffic = false, buriedOutside = false -/
def a4 : Features := ⟨true, false, false⟩
/-- unknownPlace = true, traffic = false, buriedOutside = true -/
def a5 : Features := ⟨true, false, true⟩
/-- unknownPlace = true, traffic = true, buriedOutside = false -/
def a6 : Features := ⟨true, true, false⟩
/-- unknownPlace = true, traffic = true, buriedOutside = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- the place whose register of deaths takes the entry. -/
inductive Outcome where
  /-- posljednje prijavljeno prebivalište -/
  | residence
  /-- mjesto gdje je nađeno tijelo umrlog lica -/
  | found
  /-- mjesto gdje se umrli sahranjuje -/
  | burial
  /-- matičnog područja u kojem je smrt nastupila -/
  | death
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 27 st. 2, its own conditions: "Činjenica smrti prijavljuje se pisano na propisanom obrascu radi upisa u matičnu knjigu umrlih matičaru matičnog područja u kojem je bilo posljednje prijavljeno prebivalište, a ako nema prijavljeno prebivalište, onda posljednje poznato boravište umrlog lica, a ako nema prijavljeno ni prebivalište niti se zna boravište, u tom slučaju upis smrti lica obavlja se u matičnu knjigu umrlih u mjestu sahrane tog lica u Federaciji u roku od 30 dana od dana kad je smrt nastupila, odnosno od dana nalaska tijela umrlog lica." -/
def c27_2 : FRule Features Outcome :=
  ⟨"čl. 27 st. 2", [⟨fun _ => true, .always⟩], Outcome.residence⟩
def g27_2 : FRule Features Outcome := c27_2
/-- čl. 27 st. 3, its own conditions: "Ako se ne zna gdje je smrt nastupila činjenica smrti upisat će se u matičnu knjigu umrlih koja se vodi za mjesto gdje je nađeno tijelo umrlog lica." -/
def c27_3 : FRule Features Outcome :=
  ⟨"čl. 27 st. 3", [⟨fun f => decide (f.unknownPlace = true), .always⟩], Outcome.found⟩
def g27_3 : FRule Features Outcome := c27_3
/-- čl. 27 st. 4, its own conditions: "Činjenica smrti koja je nastupila u saobraćajnom sredstvu u toku prijevoza kao i smrt koja je nastupila zbog saobraćajne nezgode, upisuje se u matičnu knjigu umrlih koja se vodi za mjesto gdje se umrli sahranjuje." -/
def c27_4 : FRule Features Outcome :=
  ⟨"čl. 27 st. 4", [⟨fun f => decide (f.traffic = true), .always⟩], Outcome.burial⟩
def g27_4 : FRule Features Outcome := c27_4
/-- čl. 27 st. 5, its own conditions: "Ako se lice koje je umrlo na teritoriji Federacije sahranjuje u inozemstvu ili u drugom entitetu ili Brčko Distriku činjenica smrti prijavljuje se matičaru matičnog područja u kojem je smrt nastupila i upisuje se u matičnu knjigu umrlih koja se vodi za to mjesto." -/
def c27_5 : FRule Features Outcome :=
  ⟨"čl. 27 st. 5", [⟨fun f => decide (f.buriedOutside = true), .always⟩], Outcome.death⟩
def g27_5 : FRule Features Outcome := c27_5

def rules : List (FRule Features Outcome) :=
  [g27_2, g27_3, g27_4, g27_5]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 27 st. 2", "čl. 27 st. 5"),
      ([], "čl. 27 st. 5", "čl. 27 st. 2")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 27 st. 2", "čl. 27 st. 4"),
      ([], "čl. 27 st. 4", "čl. 27 st. 2")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 27 st. 2", "čl. 27 st. 4"),
      ([], "čl. 27 st. 2", "čl. 27 st. 5"),
      ([], "čl. 27 st. 4", "čl. 27 st. 2"),
      ([], "čl. 27 st. 4", "čl. 27 st. 5"),
      ([], "čl. 27 st. 5", "čl. 27 st. 2"),
      ([], "čl. 27 st. 5", "čl. 27 st. 4")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 27 st. 2", "čl. 27 st. 3"),
      ([], "čl. 27 st. 3", "čl. 27 st. 2")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 27 st. 2", "čl. 27 st. 3"),
      ([], "čl. 27 st. 2", "čl. 27 st. 5"),
      ([], "čl. 27 st. 3", "čl. 27 st. 2"),
      ([], "čl. 27 st. 3", "čl. 27 st. 5"),
      ([], "čl. 27 st. 5", "čl. 27 st. 2"),
      ([], "čl. 27 st. 5", "čl. 27 st. 3")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 27 st. 2", "čl. 27 st. 3"),
      ([], "čl. 27 st. 2", "čl. 27 st. 4"),
      ([], "čl. 27 st. 3", "čl. 27 st. 2"),
      ([], "čl. 27 st. 3", "čl. 27 st. 4"),
      ([], "čl. 27 st. 4", "čl. 27 st. 2"),
      ([], "čl. 27 st. 4", "čl. 27 st. 3")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 27 st. 2", "čl. 27 st. 3"),
      ([], "čl. 27 st. 2", "čl. 27 st. 4"),
      ([], "čl. 27 st. 2", "čl. 27 st. 5"),
      ([], "čl. 27 st. 3", "čl. 27 st. 2"),
      ([], "čl. 27 st. 3", "čl. 27 st. 4"),
      ([], "čl. 27 st. 3", "čl. 27 st. 5"),
      ([], "čl. 27 st. 4", "čl. 27 st. 2"),
      ([], "čl. 27 st. 4", "čl. 27 st. 3"),
      ([], "čl. 27 st. 4", "čl. 27 st. 5"),
      ([], "čl. 27 st. 5", "čl. 27 st. 2"),
      ([], "čl. 27 st. 5", "čl. 27 st. 3"),
      ([], "čl. 27 st. 5", "čl. 27 st. 4")] := by decide

theorem text_reach_c27_2 : Text.g27_2.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_2.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_3 : Text.g27_3.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_3.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_4 : Text.g27_4.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_4.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c27_5 : Text.g27_5.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g27_5.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A death on the territory of the Federation of a person whose last registered residence was in the Federation, by whether the place of death is unknown, whether it happened in a means of transport or because of a traffic accident, and whether the burial is outside the Federation. -/
structure Death where
  /-- ne zna se gdje je smrt nastupila -/
  unknownPlace : Bool
  /-- smrt u saobraćajnom sredstvu ili zbog saobraćajne nezgode -/
  traffic : Bool
  /-- sahrana u inozemstvu, drugom entitetu ili Brčko Distriktu -/
  buriedOutside : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Death`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Death where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Death`. -/
def feat (s : Death) : Features := ⟨s.unknownPlace, s.traffic, s.buriedOutside⟩

/-- čl. 27 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c27_2 : Norm Death Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 2") Text.c27_2 []

/-- čl. 27 st. 5, a duty with no exception written elsewhere. -/
abbrev n_c27_5 : Norm Death Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 5") Text.c27_5 []

/-- čl. 27 st. 4, a duty with no exception written elsewhere. -/
abbrev n_c27_4 : Norm Death Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 4") Text.c27_4 []

/-- čl. 27 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c27_3 : Norm Death Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 27 st. 3") Text.c27_3 []

theorem collide_c27_2_c27_5 : Collide n_c27_2 n_c27_5 ⟨false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 27 st. 5 is strictly narrower than čl. 27 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c27_2_c27_5 : Settled n_c27_5 n_c27_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c27_2_c27_5 : ¬ GenuineConflict n_c27_2 n_c27_5 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c27_2_c27_5)

theorem collide_c27_2_c27_4 : Collide n_c27_2 n_c27_4 ⟨false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 27 st. 4 is strictly narrower than čl. 27 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c27_2_c27_4 : Settled n_c27_4 n_c27_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c27_2_c27_4 : ¬ GenuineConflict n_c27_2 n_c27_4 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c27_2_c27_4)

theorem collide_c27_4_c27_5 : Collide n_c27_4 n_c27_5 ⟨false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 27 st. 4 only, one under čl. 27 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c27_4_c27_5 : GenuineConflictAt n_c27_4 n_c27_5 ⟨false, true, true⟩ :=
  ⟨collide_c27_4_c27_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c27_2_c27_3 : Collide n_c27_2 n_c27_3 ⟨true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 27 st. 3 is strictly narrower than čl. 27 st. 2 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c27_2_c27_3 : Settled n_c27_3 n_c27_2 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c27_2_c27_3 : ¬ GenuineConflict n_c27_2 n_c27_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c27_2_c27_3)

theorem collide_c27_3_c27_5 : Collide n_c27_3 n_c27_5 ⟨true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 27 st. 3 only, one under čl. 27 st. 5 only): no
priority rule settles the collision. -/
theorem genuine_c27_3_c27_5 : GenuineConflictAt n_c27_3 n_c27_5 ⟨true, false, true⟩ :=
  ⟨collide_c27_3_c27_5, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c27_3_c27_4 : Collide n_c27_3 n_c27_4 ⟨true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 27 st. 3 only, one under čl. 27 st. 4 only): no
priority rule settles the collision. -/
theorem genuine_c27_3_c27_4 : GenuineConflictAt n_c27_3 n_c27_4 ⟨true, true, false⟩ :=
  ⟨collide_c27_3_c27_4, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZmk27
