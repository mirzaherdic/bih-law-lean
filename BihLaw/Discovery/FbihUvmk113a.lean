import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihUvmk113a

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-uvmk-113a.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Uputstvo o načinu vođenja matičnih knjiga tač. 113a st. 2: the registry service that enters a death.

* act: Uputstvo o načinu vođenja matičnih knjiga, Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15; jurisdiction `fbih`, rank `bylaw`;
  version: 51/13 with 55/13, 82/13 and 6/15 applied here (no official consolidated text).
* situation: A death on the territory of the Federation of a person whose last registered residence was in the Federation, by whether the place of death is unknown, whether it happened in a means of transport or because of a traffic accident, and whether the burial is outside the Federation.
* measures: .
* feature `unknownPlace` (yes/no): ne zna se gdje je smrt nastupila (čl. 113a st. 2 tač. b: "a nije poznato gdje je smrt nastupila").
* feature `traffic` (yes/no): smrt u saobraćajnom sredstvu ili zbog saobraćajne nezgode (čl. 113a st. 2 tač. c: "ako je činjenica smrti nastupila u saobraćajnom sredstvu u toku prijevoza ili je smrt nastupila zbog saobraćajne nezgode").
* feature `buriedOutside` (yes/no): sahrana u inozemstvu, drugom entitetu ili Brčko Distriktu (čl. 113a st. 2 tač. d: "ako se lice koje je umrlo u Federaciji sahranjuje u inozemstvu ili u Republici Srpskoj ili u Brčko Distriktu BiH").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: item a) is the general rule for every death, so each situation has a register; a gap search over the three features would list nothing.
* reading: Every situation is the death of a person whose last registered residence was in the Federation, so only the first indent of item a) is used; the restriction applies to every rule alike.
* reading: Items b), c) and d) each name a special case of the deaths of item a), so their collisions with it are settled by lex specialis.
* reading: Items b), c) and d) repeat Zakon o matičnim knjigama čl. 27 st. 3, 4 and 5 and cite them; their collisions are those of the law (BIH-1736, BIH-1737), not new ones.
* reading: Item d) presupposes a known place of death, so the raw collision of b) and d) is not a finding.
* reading: A death is entered in one register of deaths, so two different places exclude each other (Outcomes.exact).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihUvmk113a

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Uputstvo o načinu vođenja matičnih knjiga (Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Uputstvo o načinu vođenja matičnih knjiga",
    gazette := "Službene novine Federacije BiH 51/13, 55/13, 82/13, 6/15", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ne zna se gdje je smrt nastupila (čl. 113a st. 2 tač. b: "a nije poznato gdje je smrt nastupila") -/
  unknownPlace : Bool
  /-- smrt u saobraćajnom sredstvu ili zbog saobraćajne nezgode (čl. 113a st. 2 tač. c: "ako je činjenica smrti nastupila u saobraćajnom sredstvu u toku prijevoza ili je smrt nastupila zbog saobraćajne nezgode") -/
  traffic : Bool
  /-- sahrana u inozemstvu, drugom entitetu ili Brčko Distriktu (čl. 113a st. 2 tač. d: "ako se lice koje je umrlo u Federaciji sahranjuje u inozemstvu ili u Republici Srpskoj ili u Brčko Distriktu BiH") -/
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
  /-- posljednje prebivalište -/
  | residence
  /-- gdje je tijelo umrlog lica nađeno -/
  | found
  /-- mjesto gdje se umrli sahranjuje -/
  | burial
  /-- u kojoj je smrt nastupila -/
  | death
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 113a st. 2 tač. a, its own conditions: "za umrlo lice koje je imalo prijavljeno posljednje prebivalište - upis smrti tog lica u matičnu knjigu umrlih vrši matična služba općine i grada u mjestu u kojem je prijavljeno posljednje prebivalište umrlog lica" -/
def c113a_2_a : FRule Features Outcome :=
  ⟨"čl. 113a st. 2 tač. a", [⟨fun _ => true, .always⟩], Outcome.residence⟩
def g113a_2_a : FRule Features Outcome := c113a_2_a
/-- čl. 113a st. 2 tač. b, its own conditions: "ako se radi o nađenom tijelu umrlog lica, a nije poznato gdje je smrt nastupila - činjenica smrti tog lica upisuje se u matičnu knjigu umrlih općine ili grada gdje je tijelo umrlog lica nađeno" -/
def c113a_2_b : FRule Features Outcome :=
  ⟨"čl. 113a st. 2 tač. b", [⟨fun f => decide (f.unknownPlace = true), .always⟩], Outcome.found⟩
def g113a_2_b : FRule Features Outcome := c113a_2_b
/-- čl. 113a st. 2 tač. c, its own conditions: "ako je činjenica smrti nastupila u saobraćajnom sredstvu u toku prijevoza ili je smrt nastupila zbog saobraćajne nezgode, u tom slučaju smrt tog lica upisuje se u matičnu knjigu umrlih općine ili grada koja se vodi za mjesto gdje se umrli sahranjuje" -/
def c113a_2_c : FRule Features Outcome :=
  ⟨"čl. 113a st. 2 tač. c", [⟨fun f => decide (f.traffic = true), .always⟩], Outcome.burial⟩
def g113a_2_c : FRule Features Outcome := c113a_2_c
/-- čl. 113a st. 2 tač. d, its own conditions: "ako se lice koje je umrlo u Federaciji sahranjuje u inozemstvu ili u Republici Srpskoj ili u Brčko Distriktu BiH - činjenica smrti tog lica upisuje se u matičnu knjigu umrlih općine ili grada u kojoj je smrt nastupila" -/
def c113a_2_d : FRule Features Outcome :=
  ⟨"čl. 113a st. 2 tač. d", [⟨fun f => decide (f.buriedOutside = true), .always⟩], Outcome.death⟩
def g113a_2_d : FRule Features Outcome := c113a_2_d

def rules : List (FRule Features Outcome) :=
  [g113a_2_a, g113a_2_b, g113a_2_c, g113a_2_d]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. d"),
      ([], "čl. 113a st. 2 tač. d", "čl. 113a st. 2 tač. a")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. c"),
      ([], "čl. 113a st. 2 tač. c", "čl. 113a st. 2 tač. a")] := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. c"),
      ([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. d"),
      ([], "čl. 113a st. 2 tač. c", "čl. 113a st. 2 tač. a"),
      ([], "čl. 113a st. 2 tač. c", "čl. 113a st. 2 tač. d"),
      ([], "čl. 113a st. 2 tač. d", "čl. 113a st. 2 tač. a"),
      ([], "čl. 113a st. 2 tač. d", "čl. 113a st. 2 tač. c")] := by decide

/-- Text, a4: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) =
    .found [([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. b"),
      ([], "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. a")] := by decide

/-- Text, a5: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) =
    .found [([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. b"),
      ([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. d"),
      ([], "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. a"),
      ([], "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. d"),
      ([], "čl. 113a st. 2 tač. d", "čl. 113a st. 2 tač. a"),
      ([], "čl. 113a st. 2 tač. d", "čl. 113a st. 2 tač. b")] := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. b"),
      ([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. c"),
      ([], "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. a"),
      ([], "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. c"),
      ([], "čl. 113a st. 2 tač. c", "čl. 113a st. 2 tač. a"),
      ([], "čl. 113a st. 2 tač. c", "čl. 113a st. 2 tač. b")] := by decide

/-- Text, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) =
    .found [([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. b"),
      ([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. c"),
      ([], "čl. 113a st. 2 tač. a", "čl. 113a st. 2 tač. d"),
      ([], "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. a"),
      ([], "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. c"),
      ([], "čl. 113a st. 2 tač. b", "čl. 113a st. 2 tač. d"),
      ([], "čl. 113a st. 2 tač. c", "čl. 113a st. 2 tač. a"),
      ([], "čl. 113a st. 2 tač. c", "čl. 113a st. 2 tač. b"),
      ([], "čl. 113a st. 2 tač. c", "čl. 113a st. 2 tač. d"),
      ([], "čl. 113a st. 2 tač. d", "čl. 113a st. 2 tač. a"),
      ([], "čl. 113a st. 2 tač. d", "čl. 113a st. 2 tač. b"),
      ([], "čl. 113a st. 2 tač. d", "čl. 113a st. 2 tač. c")] := by decide

theorem text_reach_c113a_2_a : Text.g113a_2_a.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g113a_2_a.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c113a_2_b : Text.g113a_2_b.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g113a_2_b.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c113a_2_c : Text.g113a_2_c.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g113a_2_c.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c113a_2_d : Text.g113a_2_d.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g113a_2_d.cond a1) = .found [[]] by decide)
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

/-- čl. 113a st. 2 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c113a_2_a : Norm Death Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 113a st. 2 tač. a") Text.c113a_2_a []

/-- čl. 113a st. 2 tač. d, a duty with no exception written elsewhere. -/
abbrev n_c113a_2_d : Norm Death Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 113a st. 2 tač. d") Text.c113a_2_d []

/-- čl. 113a st. 2 tač. c, a duty with no exception written elsewhere. -/
abbrev n_c113a_2_c : Norm Death Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 113a st. 2 tač. c") Text.c113a_2_c []

/-- čl. 113a st. 2 tač. b, a duty with no exception written elsewhere. -/
abbrev n_c113a_2_b : Norm Death Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 113a st. 2 tač. b") Text.c113a_2_b []

theorem collide_c113a_2_a_c113a_2_d : Collide n_c113a_2_a n_c113a_2_d ⟨false, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 113a st. 2 tač. d is strictly narrower than čl. 113a st. 2 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c113a_2_a_c113a_2_d : Settled n_c113a_2_d n_c113a_2_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c113a_2_a_c113a_2_d : ¬ GenuineConflict n_c113a_2_a n_c113a_2_d :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c113a_2_a_c113a_2_d)

theorem collide_c113a_2_a_c113a_2_c : Collide n_c113a_2_a n_c113a_2_c ⟨false, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 113a st. 2 tač. c is strictly narrower than čl. 113a st. 2 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c113a_2_a_c113a_2_c : Settled n_c113a_2_c n_c113a_2_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c113a_2_a_c113a_2_c : ¬ GenuineConflict n_c113a_2_a n_c113a_2_c :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c113a_2_a_c113a_2_c)

theorem collide_c113a_2_c_c113a_2_d : Collide n_c113a_2_c n_c113a_2_d ⟨false, true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 113a st. 2 tač. c only, one under čl. 113a st. 2 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c113a_2_c_c113a_2_d : GenuineConflictAt n_c113a_2_c n_c113a_2_d ⟨false, true, true⟩ :=
  ⟨collide_c113a_2_c_c113a_2_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c113a_2_a_c113a_2_b : Collide n_c113a_2_a n_c113a_2_b ⟨true, false, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 113a st. 2 tač. b is strictly narrower than čl. 113a st. 2 tač. a for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c113a_2_a_c113a_2_b : Settled n_c113a_2_b n_c113a_2_a :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false, false, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c113a_2_a_c113a_2_b : ¬ GenuineConflict n_c113a_2_a n_c113a_2_b :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c113a_2_a_c113a_2_b)

theorem collide_c113a_2_b_c113a_2_d : Collide n_c113a_2_b n_c113a_2_d ⟨true, false, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 113a st. 2 tač. b only, one under čl. 113a st. 2 tač. d only): no
priority rule settles the collision. -/
theorem genuine_c113a_2_b_c113a_2_d : GenuineConflictAt n_c113a_2_b n_c113a_2_d ⟨true, false, true⟩ :=
  ⟨collide_c113a_2_b_c113a_2_d, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

theorem collide_c113a_2_b_c113a_2_c : Collide n_c113a_2_b n_c113a_2_c ⟨true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 113a st. 2 tač. b only, one under čl. 113a st. 2 tač. c only): no
priority rule settles the collision. -/
theorem genuine_c113a_2_b_c113a_2_c : GenuineConflictAt n_c113a_2_b n_c113a_2_c ⟨true, true, false⟩ :=
  ⟨collide_c113a_2_b_c113a_2_c, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihUvmk113a
