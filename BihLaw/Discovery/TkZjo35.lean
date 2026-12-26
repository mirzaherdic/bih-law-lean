import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZjo35

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zjo-35.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o javnom okupljanju čl. 10 st. 1, čl. 35 st. 2 and čl. 36 st. 1: whether an organised gathering is reported to the police.

* act: Zakon o javnom okupljanju, Službene novine Tuzlanskog kantona 1/12, 11/15; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 1/12 with 11/15 applied (corpus/; no official consolidated text).
* situation: An organised gathering outside čl. 12 (not a closed meeting, a party's rally in an election or one person's protest) that is not held for income: by whether it expresses convictions or interests in public, whether it serves economic, religious, cultural or similar interests, and whether it calls for additional security measures.
* measures: .
* feature `expresses` (yes/no): the gathering is held for the public, non-violent expression of convictions and interests (mirno okupljanje) (čl. 8 st. 1: "koje se održava radi javnog nenasilnog izražavanja političkih, socijalnih i drugih uvjerenja i interesa").
* feature `interests` (yes/no): the purpose of the gathering is to pursue economic, religious, cultural, humanitarian, sports, entertainment or other interests without income (drugi oblik okupljanja) (čl. 35 st. 1: "okupljanja kojima je svrha ostvarivanje privrednih, vjerskih, kulturnih, humanitarnih, športskih, zabavnih i drugih interesa, koji nemaju za cilj ostvarivanje prihoda").
* feature `security` (yes/no): its character or expected number of participants calls for additional security measures (čl. 36 st. 1: "ako karakter ili očekivani broj učesnika drugog oblika okupljanja nalaže poduzimanje dodatnih mjera osiguranja").
* the search runs once per feature assignment (8, `assignments`), each a threshold grid.
* no gap search: a gathering of neither kind is none that these articles speak of; events for income have their own chapter (čl. 29 to 34).
* exception read: čl. 35 st. 2 does not apply where security = true (čl. 36 st. 1: "Izuzetno od odredbi članka 35. stavak (2) ovog zakona"): Čl. 36 st. 1 names čl. 35 st. 2 as the rule it is an exception to.
* reading: A gathering can be both: the first kind is defined by what the participants do (express convictions or interests in public), the second by its purpose (pursuing religious, economic or other interests). Neither definition excludes the other, and the act has no clause like čl. 1 st. 2 of the Unsko-sanski law on public events.
* reading: The cases of čl. 12 (closed meetings, election rallies, protests of individuals) and spontaneous gatherings (čl. 8 st. 2, 3) are left out of the situation type for every rule alike; gatherings for income (čl. 29) too.
* not modelled (unsupported): čl. 10 st. 4, "podnosi se najkasnije sedam dana prije početka održavanja mirnog okupljanja": the time limit is a value of the duty to report, not a condition; read by hand.
* not modelled (unsupported): čl. 36 st. 2, "podnosi se najkasnije pet dana prije početka njegovog održavanja": the time limit is a value of the duty to report, not a condition; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZjo35

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnom okupljanju (Službene novine Tuzlanskog kantona 1/12, 11/15). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the gathering is held for the public, non-violent expression of convictions and interests (mirno okupljanje) (čl. 8 st. 1: "koje se održava radi javnog nenasilnog izražavanja političkih, socijalnih i drugih uvjerenja i interesa") -/
  expresses : Bool
  /-- the purpose of the gathering is to pursue economic, religious, cultural, humanitarian, sports, entertainment or other interests without income (drugi oblik okupljanja) (čl. 35 st. 1: "okupljanja kojima je svrha ostvarivanje privrednih, vjerskih, kulturnih, humanitarnih, športskih, zabavnih i drugih interesa, koji nemaju za cilj ostvarivanje prihoda") -/
  interests : Bool
  /-- its character or expected number of participants calls for additional security measures (čl. 36 st. 1: "ako karakter ili očekivani broj učesnika drugog oblika okupljanja nalaže poduzimanje dodatnih mjera osiguranja") -/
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
  /-- dužan je prijaviti -/
  | reported
  /-- ne prijavljuju se -/
  | notReported
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 10 st. 1, its own conditions: "Organizator ili njegov zastupnik dužan je prijaviti održavanje mirnog okupljanja, sukladno ovom zakonu." -/
def c10_1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1", [⟨fun f => decide (f.expresses = true), .always⟩], Outcome.reported⟩
def g10_1 : FRule Features Outcome := c10_1
/-- čl. 35 st. 2, its own conditions: "Drugi oblici okupljanja iz stavka (1) ovog članka ne prijavljuju se." -/
def c35_2 : FRule Features Outcome :=
  ⟨"čl. 35 st. 2", [⟨fun f => decide (f.interests = true), .always⟩], Outcome.notReported⟩
/-- čl. 35 st. 2 as the grid takes it, minus its exceptions (čl. 36 st. 1: "Izuzetno od odredbi članka 35. stavak (2) ovog zakona"). -/
def g35_2 : FRule Features Outcome := c35_2.minus [(fun f => decide (f.security = true))]
/-- čl. 36 st. 1, its own conditions: "organizator je dužan da prijavi i druge oblike okupljanja, ako karakter ili očekivani broj učesnika drugog oblika okupljanja nalaže poduzimanje dodatnih mjera osiguranja" -/
def c36_1 : FRule Features Outcome :=
  ⟨"čl. 36 st. 1", [⟨fun f => decide (f.interests = true) && decide (f.security = true), .always⟩], Outcome.reported⟩
def g36_1 : FRule Features Outcome := c36_1

def rules : List (FRule Features Outcome) :=
  [g10_1, g35_2, g36_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 10 st. 1, its own conditions: "Organizator ili njegov zastupnik dužan je prijaviti održavanje mirnog okupljanja, sukladno ovom zakonu." -/
def c10_1 : FRule Features Outcome :=
  ⟨"čl. 10 st. 1", [⟨fun f => decide (f.expresses = true), .always⟩], Outcome.reported⟩
def g10_1 : FRule Features Outcome := c10_1
/-- čl. 35 st. 2, its own conditions: "Drugi oblici okupljanja iz stavka (1) ovog članka ne prijavljuju se." -/
def c35_2 : FRule Features Outcome :=
  ⟨"čl. 35 st. 2", [⟨fun f => decide (f.interests = true), .always⟩], Outcome.notReported⟩
def g35_2 : FRule Features Outcome := c35_2
/-- čl. 36 st. 1, its own conditions: "organizator je dužan da prijavi i druge oblike okupljanja, ako karakter ili očekivani broj učesnika drugog oblika okupljanja nalaže poduzimanje dodatnih mjera osiguranja" -/
def c36_1 : FRule Features Outcome :=
  ⟨"čl. 36 st. 1", [⟨fun f => decide (f.interests = true) && decide (f.security = true), .always⟩], Outcome.reported⟩
def g36_1 : FRule Features Outcome := c36_1

def rules : List (FRule Features Outcome) :=
  [g10_1, g35_2, g36_1]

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
    .found [([], "čl. 10 st. 1", "čl. 35 st. 2"),
      ([], "čl. 35 st. 2", "čl. 10 st. 1")] := by decide

/-- Text, a7: no two rules give different outcomes for any value. -/
theorem text_overlaps_7 : checkOverlaps (Text.schedule.at a7) = .none := by decide

theorem text_reach_c10_1 : Text.g10_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g10_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c35_2 : Text.g35_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g35_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c36_1 : Text.g36_1.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g36_1.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 35 st. 2", "čl. 36 st. 1"),
      ([], "čl. 36 st. 1", "čl. 35 st. 2")] := by decide

/-- Noexc, a4: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_4 : checkOverlaps (Noexc.schedule.at a4) = .none := by decide

/-- Noexc, a5: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_5 : checkOverlaps (Noexc.schedule.at a5) = .none := by decide

/-- Noexc, a6: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_6 : checkOverlaps (Noexc.schedule.at a6) =
    .found [([], "čl. 10 st. 1", "čl. 35 st. 2"),
      ([], "čl. 35 st. 2", "čl. 10 st. 1")] := by decide

/-- Noexc, a7: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_7 : checkOverlaps (Noexc.schedule.at a7) =
    .found [([], "čl. 10 st. 1", "čl. 35 st. 2"),
      ([], "čl. 35 st. 2", "čl. 10 st. 1"),
      ([], "čl. 35 st. 2", "čl. 36 st. 1"),
      ([], "čl. 36 st. 1", "čl. 35 st. 2")] := by decide

theorem noexc_reach_c10_1 : Noexc.g10_1.Holds a4 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g10_1.cond a4) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c35_2 : Noexc.g35_2.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g35_2.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c36_1 : Noexc.g36_1.Holds a3 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g36_1.cond a3) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An organised gathering outside čl. 12 (not a closed meeting, a party's rally in an election or one person's protest) that is not held for income: by whether it expresses convictions or interests in public, whether it serves economic, religious, cultural or similar interests, and whether it calls for additional security measures. -/
structure Gathering where
  /-- the gathering is held for the public, non-violent expression of convictions and interests (mirno okupljanje) -/
  expresses : Bool
  /-- the purpose of the gathering is to pursue economic, religious, cultural, humanitarian, sports, entertainment or other interests without income (drugi oblik okupljanja) -/
  interests : Bool
  /-- its character or expected number of participants calls for additional security measures -/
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

/-- čl. 10 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c10_1 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 10 st. 1") Text.c10_1 []

/-- čl. 35 st. 2, a duty with its exceptions čl. 36 st. 1. -/
abbrev n_c35_2 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 35 st. 2") Text.c35_2 [(src "čl. 36 st. 1", fun f => decide (f.security = true))]

/-- čl. 36 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c36_1 : Norm Gathering Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 36 st. 1") Text.c36_1 []

theorem collide_c10_1_c35_2 : Collide n_c10_1 n_c35_2 ⟨true, true, false⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 10 st. 1 only, one under čl. 35 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c10_1_c35_2 : GenuineConflictAt n_c10_1 n_c35_2 ⟨true, true, false⟩ :=
  ⟨collide_c10_1_c35_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true, false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Without the exceptions čl. 35 st. 2 and čl. 36 st. 1 collide (noexc, settled); with them they
never do, for any feature assignment and value. -/
theorem apart_c35_2_c36_1 : ∀ s, ¬ Collide n_c35_2 n_c36_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.TkZjo35
