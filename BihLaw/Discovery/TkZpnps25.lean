import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.TkZpnps25

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/tk-zpnps-25.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

TK Zakon o plaćama i naknadama policijskih službenika čl. 25 st. 1–3: the meal allowance by unit.

* act: Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona, Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26; jurisdiction `canton-tuzlanski`, rank `law`;
  version: 16/22 with 8/26 applied (corpus/, MH-737).
* situation: The meal allowance (čl. 25) of one police officer at work, by the unit the officer is assigned to.
* measures: .
* feature `unit` (`other` (Policijski službenik), `special` (Jedinicu policije za specijalnu podršku), `order` (Jedinicu policije za sprječavanje narušavanja javnog reda i mira u većem obimu)): the unit the officer belongs to (čl. 25 st. 2: "Izuzetno od stava (1), policijski službenik raspoređen u Jedinicu policije za specijalnu podršku ima pravo na naknadu za ishranu (topli obrok) i naknadu za pojačanu ishranu u toku rada u iznosu od 2% prosječne neto plaće u Federaciji prema posljednjem objavljenom statističkom podatku.").
* the search runs once per feature assignment (3, `assignments`), each a threshold grid.
* gap domain: every police officer at work: st. 1 gives the allowance to each (čl. 25 st. 1: "Policijski službenik ima pravo na naknadu za ishranu u toku rada (topli obrok) u iznosu od 1% prosječne neto plaće u Federaciji prema posljednjem objavljenom statističkom podatku.").
* reading: One officer has one meal allowance, so two different percentages clash.
* reading: An officer belongs to one of the units: the feature has one value per officer. The text does not say what an officer in two named units would get.
* reading: st. 2 opens 'Izuzetno od stava (1)'; st. 3 does not, but is as narrow. st. 1 is written with no condition, so both collide with it and lex specialis decides both.
* not modelled (unsupported): čl. 25 st. 4, "ne ostvaruje se u slučaju odsustva sa posla po bilo kojem osnovu": ends every rule of the schedule alike on days of absence; the situation is an officer at work.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.TkZpnps25

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona (Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 16/22, 7/24 – autentično tumačenje, 8/26", article }

/-- the unit the officer belongs to (čl. 25 st. 2: "Izuzetno od stava (1), policijski službenik raspoređen u Jedinicu policije za specijalnu podršku ima pravo na naknadu za ishranu (topli obrok) i naknadu za pojačanu ishranu u toku rada u iznosu od 2% prosječne neto plaće u Federaciji prema posljednjem objavljenom statističkom podatku."). -/
inductive PoliceUnit where
  /-- Policijski službenik (čl. 25 st. 1) -/
  | other
  /-- Jedinicu policije za specijalnu podršku (čl. 25 st. 2) -/
  | special
  /-- Jedinicu policije za sprječavanje narušavanja javnog reda i mira u većem obimu (čl. 25 st. 3) -/
  | order
  deriving DecidableEq, Repr

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the unit the officer belongs to (čl. 25 st. 2: "Izuzetno od stava (1), policijski službenik raspoređen u Jedinicu policije za specijalnu podršku ima pravo na naknadu za ishranu (topli obrok) i naknadu za pojačanu ishranu u toku rada u iznosu od 2% prosječne neto plaće u Federaciji prema posljednjem objavljenom statističkom podatku.") -/
  unit : PoliceUnit
  deriving DecidableEq, Repr

/-- unit = other -/
def a0 : Features := ⟨.other⟩
/-- unit = special -/
def a1 : Features := ⟨.special⟩
/-- unit = order -/
def a2 : Features := ⟨.order⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the meal allowance as a share of the average net salary in the Federation. -/
inductive Outcome where
  /-- od 1% -/
  | p1
  /-- 1,5% -/
  | p15
  /-- od 2% -/
  | p2
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 25 st. 1, its own conditions: "Policijski službenik ima pravo na naknadu za ishranu u toku rada (topli obrok) u iznosu od 1% prosječne neto plaće u Federaciji prema posljednjem objavljenom statističkom podatku." -/
def c25_1 : FRule Features Outcome :=
  ⟨"čl. 25 st. 1", [⟨fun _ => true, .always⟩], Outcome.p1⟩
def g25_1 : FRule Features Outcome := c25_1
/-- čl. 25 st. 2, its own conditions: "Izuzetno od stava (1), policijski službenik raspoređen u Jedinicu policije za specijalnu podršku ima pravo na naknadu za ishranu (topli obrok) i naknadu za pojačanu ishranu u toku rada u iznosu od 2% prosječne neto plaće u Federaciji prema posljednjem objavljenom statističkom podatku." -/
def c25_2 : FRule Features Outcome :=
  ⟨"čl. 25 st. 2", [⟨fun f => decide (f.unit = .special), .always⟩], Outcome.p2⟩
def g25_2 : FRule Features Outcome := c25_2
/-- čl. 25 st. 3, its own conditions: "Policijski službenik raspoređen u Jedinicu policije za sprječavanje narušavanja javnog reda i mira u većem obimu ima pravo na naknadu za ishranu (topli obrok) i naknadu za pojačanu ishranu u toku rada u iznosu od 1,5% prosječne neto plaće u Federaciji prema posljednjem objavljenom statističkom podatku." -/
def c25_3 : FRule Features Outcome :=
  ⟨"čl. 25 st. 3", [⟨fun f => decide (f.unit = .order), .always⟩], Outcome.p15⟩
def g25_3 : FRule Features Outcome := c25_3

def rules : List (FRule Features Outcome) :=
  [g25_1, g25_2, g25_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every police officer at work: st. 1 gives the allowance to each. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 25 st. 1", "čl. 25 st. 2"),
      ([], "čl. 25 st. 2", "čl. 25 st. 1")] := by decide

/-- Text, a2: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_2 : checkOverlaps (Text.schedule.at a2) =
    .found [([], "čl. 25 st. 1", "čl. 25 st. 3"),
      ([], "čl. 25 st. 3", "čl. 25 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text, a2: every value of the domain has an outcome. -/
theorem text_gaps_2 : checkGaps (Text.schedule.at a2) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c25_1 : Text.g25_1.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_1.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c25_2 : Text.g25_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c25_3 : Text.g25_3.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g25_3.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The meal allowance (čl. 25) of one police officer at work, by the unit the officer is assigned to. -/
structure MealAllowance where
  /-- the unit the officer belongs to -/
  unit : PoliceUnit
  deriving DecidableEq, Repr

/-- The measures of a `MealAllowance`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading MealAllowance where
  measures := Text.measures
  read s _ := 0
  build x := ⟨.other⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `MealAllowance`. -/
def feat (s : MealAllowance) : Features := ⟨s.unit⟩

/-- čl. 25 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c25_1 : Norm MealAllowance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 25 st. 1") Text.c25_1 []

/-- čl. 25 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c25_2 : Norm MealAllowance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 25 st. 2") Text.c25_2 []

/-- čl. 25 st. 3, a duty with no exception written elsewhere. -/
abbrev n_c25_3 : Norm MealAllowance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 25 st. 3") Text.c25_3 []

theorem collide_c25_1_c25_2 : Collide n_c25_1 n_c25_2 ⟨.special⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 25 st. 2 is strictly narrower than čl. 25 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c25_1_c25_2 : Settled n_c25_2 n_c25_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.other⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c25_1_c25_2 : ¬ GenuineConflict n_c25_1 n_c25_2 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c25_1_c25_2)

theorem collide_c25_1_c25_3 : Collide n_c25_1 n_c25_3 ⟨.order⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 25 st. 3 is strictly narrower than čl. 25 st. 1 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c25_1_c25_3 : Settled n_c25_3 n_c25_1 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨.other⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c25_1_c25_3 : ¬ GenuineConflict n_c25_1 n_c25_3 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c25_1_c25_3)

end BihLaw.Discovery.TkZpnps25
