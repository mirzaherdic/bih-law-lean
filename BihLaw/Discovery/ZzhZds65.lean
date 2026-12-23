import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhZds65

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-zds-65.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH Zakon o državnim službenicima čl. 65 st. 3 a) and 65a st. 3: pay of a suspended civil servant, by the ground of the suspension.

* act: Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: the corpus text of 16/08 with 7/09, 8/12 and 8/13 applied (not an official consolidated text).
* situation: The pay of a civil servant for a month of preventive suspension, by whether the servant is suspended because of criminal proceedings (čl. 65) and whether the servant is suspended because of disciplinary proceedings that have not ended (čl. 65a).
* measures: .
* feature `kazneni` (yes/no): preventivna suspenzija zbog kaznenog postupka (čl. 65) (čl. 65 st. 3 tač. a: "državni službenik koji je suspendiran ili koji se nalazi u pritvoru").
* feature `stegovni` (yes/no): suspenzija na temelju stegovnog postupka (čl. 65a) (čl. 65a st. 3: "Suspenzija traje do okončanja stegovnog postupka").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: a servant who is not suspended has the ordinary pay, so a gap search over the two features would list only the case neither article speaks of.
* reading: Čl. 65 st. 3 opens with 'U slučaju preventivne suspenzije' and stands in the article on the suspension because of criminal proceedings; it is read as governing that suspension only, although čl. 65a also bears the heading 'Preventivna suspenzija'. The wider reading would make the clash larger, not smaller.
* reading: The two features can hold together: čl. 65 st. 1 and 2 speak of criminal proceedings 'sukladno članku 64', that is on the same facts as the disciplinary proceedings, and čl. 64 st. 1 and 65 st. 3 b) only stay those proceedings, so the suspension of čl. 65a, which 'traje do okončanja stegovnog postupka', has not ended.
* reading: The outcomes exclude each other for one month: the body pays 70% or the full amount (the difference is due only on acquittal, čl. 65 st. 3 a)).
* not modelled (unsupported): čl. 65 st. 3 tač. a, "ako bude oslobođen odgovornosti ima pravo na razliku do pune plaće za period u kojem je bio suspendiran": a later payment that depends on the end of the criminal proceedings; it does not change what is paid during the suspension.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhZds65

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o državnim službenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/08, 7/09, 8/12, 8/13", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- preventivna suspenzija zbog kaznenog postupka (čl. 65) (čl. 65 st. 3 tač. a: "državni službenik koji je suspendiran ili koji se nalazi u pritvoru") -/
  kazneni : Bool
  /-- suspenzija na temelju stegovnog postupka (čl. 65a) (čl. 65a st. 3: "Suspenzija traje do okončanja stegovnog postupka") -/
  stegovni : Bool
  deriving DecidableEq, Repr

/-- kazneni = false, stegovni = false -/
def a0 : Features := ⟨false, false⟩
/-- kazneni = false, stegovni = true -/
def a1 : Features := ⟨false, true⟩
/-- kazneni = true, stegovni = false -/
def a2 : Features := ⟨true, false⟩
/-- kazneni = true, stegovni = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- the part of the salary paid during the suspension. -/
inductive Outcome where
  /-- 70% plaće -/
  | sedamdeset
  /-- puni iznos plaće -/
  | puna
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 65 st. 3 tač. a, its own conditions: "državni službenik koji je suspendiran ili koji se nalazi u pritvoru ima pravo na 70% plaće" -/
def c65_3_a : FRule Features Outcome :=
  ⟨"čl. 65 st. 3 tač. a", [⟨fun f => decide (f.kazneni = true), .always⟩], Outcome.sedamdeset⟩
def g65_3_a : FRule Features Outcome := c65_3_a
/-- čl. 65a st. 3, its own conditions: "Suspenzija traje do okončanja stegovnog postupka za koje vrijeme državni službenik prima puni iznos plaće." -/
def c65a_3 : FRule Features Outcome :=
  ⟨"čl. 65a st. 3", [⟨fun f => decide (f.stegovni = true), .always⟩], Outcome.puna⟩
def g65a_3 : FRule Features Outcome := c65a_3

def rules : List (FRule Features Outcome) :=
  [g65_3_a, g65a_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text, a2: no two rules give different outcomes for any value. -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) = .none := by decide

/-- Text, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_3 : checkOverlaps (Text.schedule.at a3) =
    .found [([], "čl. 65 st. 3 tač. a", "čl. 65a st. 3"),
      ([], "čl. 65a st. 3", "čl. 65 st. 3 tač. a")] := by decide

theorem text_reach_c65_3_a : Text.g65_3_a.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g65_3_a.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c65a_3 : Text.g65a_3.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g65a_3.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The pay of a civil servant for a month of preventive suspension, by whether the servant is suspended because of criminal proceedings (čl. 65) and whether the servant is suspended because of disciplinary proceedings that have not ended (čl. 65a). -/
structure SuspendedPay where
  /-- preventivna suspenzija zbog kaznenog postupka (čl. 65) -/
  kazneni : Bool
  /-- suspenzija na temelju stegovnog postupka (čl. 65a) -/
  stegovni : Bool
  deriving DecidableEq, Repr

/-- The measures of a `SuspendedPay`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading SuspendedPay where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `SuspendedPay`. -/
def feat (s : SuspendedPay) : Features := ⟨s.kazneni, s.stegovni⟩

/-- čl. 65 st. 3 tač. a, a duty with no exception written elsewhere. -/
abbrev n_c65_3_a : Norm SuspendedPay Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 65 st. 3 tač. a") Text.c65_3_a []

/-- čl. 65a st. 3, a duty with no exception written elsewhere. -/
abbrev n_c65a_3 : Norm SuspendedPay Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 65a st. 3") Text.c65a_3 []

theorem collide_c65_3_a_c65a_3 : Collide n_c65_3_a n_c65a_3 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 65 st. 3 tač. a only, one under čl. 65a st. 3 only): no
priority rule settles the collision. -/
theorem genuine_c65_3_a_c65a_3 : GenuineConflictAt n_c65_3_a n_c65a_3 ⟨true, true⟩ :=
  ⟨collide_c65_3_a_c65a_3, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZzhZds65
