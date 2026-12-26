import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.RsZjo30

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/rs-zjo-30.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

RS Zakon o javnom okupljanju čl. 9 st. 1 and čl. 30 st. 1, 2: whether an organised gathering is reported.

* act: Zakon o javnom okupljanju, Službeni glasnik Republike Srpske 118/08; jurisdiction `rs`, rank `law`;
  version: 118/08 (corpus/).
* situation: An organised gathering outside čl. 11 (not a meeting of an organisation in a closed room) and not held for income: by whether it expresses convictions or interests in public, whether its purpose is a state, religious, humanitarian, cultural, sports or other interest, and whether it calls for extraordinary security measures.
* measures: .
* feature `expresses` (yes/no): the gathering is held for the public expression of convictions and interests (mirno okupljanje) (čl. 8 st. 1: "koje se održava radi javnog izražavanja političkih, socijalnih i drugih uvjerenja i interesa").
* feature `interests` (yes/no): the purpose is to pursue state, religious, humanitarian, cultural, sports or other interests without income (drugi javni skup) (čl. 30 st. 1: "okupljanja građana čija je svrha ostvarivanje državnih, vjerskih, humanitarnih, kulturno-umjetničkih, sportskih i drugih interesa, koja nemaju za cilj ostvarivanje prihoda").
* feature `security` (yes/no): its character or expected number of participants calls for extraordinary security measures (čl. 30 st. 2: "ako karakter ili očekivani broj učesnika javnog skupa nalaže preduzimanje vanrednih mjera obezbjeđenja").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: a gathering of neither kind is none that these articles speak of; events for income have their own chapter (čl. 23 to 29).
* exception read: čl. 30 st. 1 does not apply where security = true (čl. 30 st. 2: "Izuzetno od stava 1. ovog člana"): St. 2 names st. 1 as the rule it is an exception to.
* reading: A gathering can be both kinds: čl. 8 looks at what the participants do (express convictions in public), čl. 30 at the purpose. Neither excludes the other.
* reading: 'Kada je to ovim zakonom određeno' in čl. 9 st. 1 is read as pointing to the exceptions of the act (čl. 11), which names čl. 9 as the rule it departs from.
* reading: Gatherings of čl. 11 (closed rooms) and events for income (čl. 23) are left out of the situation type for every rule alike.
* not modelled (unsupported): čl. 9 st. 2, "podnosi se najkasnije pet dana prije početka održavanja mirnog okupljanja": the time limit is a value of the duty to report, not a condition; read by hand.
* not modelled (unsupported): čl. 25 st. 2, "Javna priredba prijavljuje se najkasnije sedam dana prije početka održavanja.": the time limit is a value of the duty to report, not a condition; read by hand.
* not modelled (unsupported): čl. 30 st. 3, "podnosi se najkasnije pet dana prije početka održavanja javnog skupa": the time limit is a value of the duty to report, not a condition; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.RsZjo30

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom okupljanju (Službeni glasnik Republike Srpske 118/08). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službeni glasnik Republike Srpske 118/08", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the gathering is held for the public expression of convictions and interests (mirno okupljanje) (čl. 8 st. 1: "koje se održava radi javnog izražavanja političkih, socijalnih i drugih uvjerenja i interesa") -/
  expresses : Bool
  /-- the purpose is to pursue state, religious, humanitarian, cultural, sports or other interests without income (drugi javni skup) (čl. 30 st. 1: "okupljanja građana čija je svrha ostvarivanje državnih, vjerskih, humanitarnih, kulturno-umjetničkih, sportskih i drugih interesa, koja nemaju za cilj ostvarivanje prihoda") -/
  interests : Bool
  /-- its character or expected number of participants calls for extraordinary security measures (čl. 30 st. 2: "ako karakter ili očekivani broj učesnika javnog skupa nalaže preduzimanje vanrednih mjera obezbjeđenja") -/
  security : Bool
  deriving DecidableEq, Repr

/-- expresses = false, interests = false, security = false -/
def a0 : Features := ⟨false, false, false⟩
/-- expresses = false, interests = false, security = true -/
def a1 : Features := ⟨false, false, true⟩
/-- expresses = false, interests = true, security = false -/
def a2 : Features := ⟨false, true, false⟩
/-- expresses = false, interests = true, security = true -/
def a3 : Features := ⟨false, true, true⟩
/-- expresses = true, interests = false, security = false -/
def a4 : Features := ⟨true, false, false⟩
/-- expresses = true, interests = false, security = true -/
def a5 : Features := ⟨true, false, true⟩
/-- expresses = true, interests = true, security = false -/
def a6 : Features := ⟨true, true, false⟩
/-- expresses = true, interests = true, security = true -/
def a7 : Features := ⟨true, true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3, a4, a5, a6, a7], fun f => by cases f with | mk x0 x1 x2 => cases x0 <;> cases x1 <;> cases x2 <;> decide⟩

/-- whether the gathering is reported to the police. -/
inductive Outcome where
  /-- je dužan da prijavi -/
  | reported
  /-- ne prijavljuju se -/
  | notReported
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 9 st. 1, its own conditions: "Organizator, odnosno njegov zastupnik, dužan je da podnese prijavu za održavanje mirnog okupljanja kada je to ovim zakonom određeno." -/
def c9_1 : FRule Features Outcome :=
  ⟨"čl. 9 st. 1", [⟨fun f => decide (f.expresses = true), .always⟩], Outcome.reported⟩
def g9_1 : FRule Features Outcome := c9_1
/-- čl. 30 st. 1, its own conditions: "Drugi javni skupovi su okupljanja građana čija je svrha ostvarivanje državnih, vjerskih, humanitarnih, kulturno-umjetničkih, sportskih i drugih interesa, koja nemaju za cilj ostvarivanje prihoda i ne prijavljuju se." -/
def c30_1 : FRule Features Outcome :=
  ⟨"čl. 30 st. 1", [⟨fun f => decide (f.interests = true), .always⟩], Outcome.notReported⟩
/-- čl. 30 st. 1 as the grid takes it, minus its exceptions (čl. 30 st. 2: "Izuzetno od stava 1. ovog člana"). -/
def g30_1 : FRule Features Outcome := c30_1.minus [(fun f => decide (f.security = true))]
/-- čl. 30 st. 2, its own conditions: "organizator je dužan da prijavi i druge javne skupove ako karakter ili očekivani broj učesnika javnog skupa nalaže preduzimanje vanrednih mjera obezbjeđenja van redovnog vršenja policijskih poslova." -/
def c30_2 : FRule Features Outcome :=
  ⟨"čl. 30 st. 2", [⟨fun f => decide (f.interests = true) && decide (f.security = true), .always⟩], Outcome.reported⟩
def g30_2 : FRule Features Outcome := c30_2

def rules : List (FRule Features Outcome) :=
  [g9_1, g30_1, g30_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 9 st. 1, its own conditions: "Organizator, odnosno njegov zastupnik, dužan je da podnese prijavu za održavanje mirnog okupljanja kada je to ovim zakonom određeno." -/
def c9_1 : FRule Features Outcome :=
  ⟨"čl. 9 st. 1", [⟨fun f => decide (f.expresses = true), .always⟩], Outcome.reported⟩
def g9_1 : FRule Features Outcome := c9_1
/-- čl. 30 st. 1, its own conditions: "Drugi javni skupovi su okupljanja građana čija je svrha ostvarivanje državnih, vjerskih, humanitarnih, kulturno-umjetničkih, sportskih i drugih interesa, koja nemaju za cilj ostvarivanje prihoda i ne prijavljuju se." -/
def c30_1 : FRule Features Outcome :=
  ⟨"čl. 30 st. 1", [⟨fun f => decide (f.interests = true), .always⟩], Outcome.notReported⟩
def g30_1 : FRule Features Outcome := c30_1
/-- čl. 30 st. 2, its own conditions: "organizator je dužan da prijavi i druge javne skupove ako karakter ili očekivani broj učesnika javnog skupa nalaže preduzimanje vanrednih mjera obezbjeđenja van redovnog vršenja policijskih poslova." -/
def c30_2 : FRule Features Outcome :=
  ⟨"čl. 30 st. 2", [⟨fun f => decide (f.interests = true) && decide (f.security = true), .always⟩], Outcome.reported⟩
def g30_2 : FRule Features Outcome := c30_2

def rules : List (FRule Features Outcome) :=
  [g9_1, g30_1, g30_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: no two rules give different outcomes for any value. -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) = .none := by decide

/-- Text, a4: no two rules give different outcomes for any value. -/
theorem text_overlaps_4 : checkOverlaps (Text.schedule.at a4) = .none := by decide

/-- Text, a5: no two rules give different outcomes for any value. -/
theorem text_overlaps_5 : checkOverlaps (Text.schedule.at a5) = .none := by decide

/-- Text, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_6 : checkOverlaps (Text.schedule.at a6) =
    .found [([], "čl. 9 st. 1", "čl. 30 st. 1"),
      ([], "čl. 30 st. 1", "čl. 9 st. 1")] := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

theorem text_reach_c9_1 : Text.g9_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g9_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c30_1 : Text.g30_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g30_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c30_2 : Text.g30_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g30_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 30 st. 1", "čl. 30 st. 2"),
      ([], "čl. 30 st. 2", "čl. 30 st. 1")] := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) = .none := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 9 st. 1", "čl. 30 st. 1"),
      ([], "čl. 30 st. 1", "čl. 9 st. 1")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 9 st. 1", "čl. 30 st. 1"),
      ([], "čl. 30 st. 1", "čl. 9 st. 1"),
      ([], "čl. 30 st. 1", "čl. 30 st. 2"),
      ([], "čl. 30 st. 2", "čl. 30 st. 1")] := by decide

theorem noexc_reach_c9_1 : Noexc.g9_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g9_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c30_1 : Noexc.g30_1.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g30_1.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c30_2 : Noexc.g30_2.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g30_2.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An organised gathering outside čl. 11 (not a meeting of an organisation in a closed room) and not held for income: by whether it expresses convictions or interests in public, whether its purpose is a state, religious, humanitarian, cultural, sports or other interest, and whether it calls for extraordinary security measures. -/
structure Gathering where
  /-- the gathering is held for the public expression of convictions and interests (mirno okupljanje) -/
  expresses : Bool
  /-- the purpose is to pursue state, religious, humanitarian, cultural, sports or other interests without income (drugi javni skup) -/
  interests : Bool
  /-- its character or expected number of participants calls for extraordinary security measures -/
  security : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Gathering`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Gathering where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Gathering`. -/
def feat (s : Gathering) : Features := ⟨s.expresses, s.interests, s.security⟩

/-- čl. 9 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c9_1 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 9 st. 1") Text.c9_1 []

/-- čl. 30 st. 1, a duty with its exceptions čl. 30 st. 2. -/
abbrev n_c30_1 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 30 st. 1") Text.c30_1 [(src "čl. 30 st. 2", fun f => decide (f.security = true))]

/-- čl. 30 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c30_2 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 30 st. 2") Text.c30_2 []

theorem collide_c9_1_c30_1 : Collide n_c9_1 n_c30_1 ⟨true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 9 st. 1 only, one under čl. 30 st. 1 only): no
priority rule settles the collision. -/
theorem genuine_c9_1_c30_1 : GenuineConflictAt n_c9_1 n_c30_1 ⟨true, true, false⟩ :=
  ⟨collide_c9_1_c30_1, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 30 st. 1 and čl. 30 st. 2 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c30_1_c30_2 : ∀ s, ¬ Collide n_c30_1 n_c30_2 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.RsZjo30
