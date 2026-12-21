import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.ZzhZg44

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zzh-zg-44.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ŽZH Zakon o građenju čl. 44 st. 1 tač. i with st. 2 and čl. 55 st. 1–2: whether a montage object may be built on a final location permit without a building permit or only on a building permit for temporary buildings, by whether it is up to 20 m2 and whether it is a temporary montage object.

* act: Zakon o građenju, Narodne novine Županije Zapadnohercegovačke 7/24, 23/25; jurisdiction `canton-zapadnohercegovacki`, rank `law`;
  version: the corpus text of 7/24 with the Zakon o izmjenama i dopunama 23/25 applied (not an official consolidated text; čl. 44 st. 1 tač. i and st. 2 and čl. 55 are 7/24 text, 23/25 only added item s) and st. (9) to (11) to čl. 44).
* situation: A montage object (montažni objekt; a kiosk of finished construction among them) to be placed on a parcel, by whether it is a montage object or kiosk of finished construction of up to 20 m2 (čl. 44 st. 1 tač. i) and whether it is a temporary montage object (privremeni montažni objekt, čl. 55 st. 1).
* measures: .
* feature `do20` (yes/no): montažni objekt ili kiosk gotove konstrukcije do 20 m² (čl. 44 st. 1 tač. i: "za montažne objekte do 20 m² i kioske gotove konstrukcije do 20 m²").
* feature `privremeni` (yes/no): privremeni montažni objekt (čl. 55 st. 1: "privremeni montažni objekti").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the general rule for building is čl. 43 st. 1 (outside); neither čl. 44 nor čl. 55 names a domain of montage objects it undertakes to decide in full, so a gap search here would only list the objects čl. 43 st. 1 governs.
* reading: Every situation is a montage object (the subject both rules share: 'montažne objekte … i kioske gotove konstrukcije' in čl. 44 st. 1 tač. i, 'privremeni montažni objekti' in čl. 55 st. 1), so that is the situation type, not a feature; a kiosk of finished construction is taken with the montage objects, as čl. 44 st. 1 tač. i names them together.
* reading: The area is a yes/no feature, not a measure: m2 is not a unit the grid takes, and of these rules only čl. 44 st. 1 tač. i names an area ('do 20 m²', for both montage objects and kiosks). No unit is converted. Temporariness is a yes/no feature with the words of čl. 55 st. 1 ('privremeni montažni objekti'); čl. 44 st. 1 tač. i names no duration, and čl. 44 st. 4 ('Za građevine i zahvate iz stavka (1) ovog članka koje su privremenog karaktera kao dokaz da investitor ima pravo graditi smatra se i ugovor o zakupu') shows that the works of st. 1 include works of a temporary character.
* reading: čl. 44 st. 1 says the building permit is not needed ('Građevna dozvola nije potrebna:') for the montage objects and kiosks of item i), and st. 2 says how they are built: 'Za građevine i zahvate iz stavka (1) ovog članka investitor može pristupiti građenju na temelju pravomoćne lokacijske dozvole.' The rule of item i) is cited on the item, its outcome read with st. 2 (a permission to build on the location permit alone).
* reading: čl. 55 st. 2 says the objects of st. 1 (buildings for fairs and public events and temporary montage objects) 'mogu se postavljati samo na temelju građevne dozvole za privremene građevine' ('samo': a prohibition of setting them up without that permit), which čl. 47 st. 2 gives to the Ministry ('kao i za privremene građevine iz članka 55. ovog Zakona').
* reading: The outcomes exclude each other for one object (Outcomes.exact): built on the location permit without a building permit, or set up only on a building permit for temporary buildings. Neither rule names the other as its exception: čl. 43 st. 1 excepts the cases of čl. 44 from the duty to have a building permit for 'Građenju nove građevine, rekonstrukciji, dogradnji, nadogradnji i sanaciji postojeće građevine', but čl. 55 st. 2 names no exception, and čl. 44 st. 1 tač. i names no exception for temporary objects.
* not modelled (unsupported): čl. 55 st. 1, "građevine za potrebe sajmova i javnih manifestacija": buildings for fairs and public events are another subject than montage objects (not in the situation type); no item of čl. 44 st. 1 names them.
* not modelled (unsupported): čl. 43 st. 1, "može se pristupiti samo na temelju pravomoćne građevne dozvole": the general duty to have a building permit, with čl. 44 as its express exception ('i slučajevima iz članka 44. ovog Zakona'); its outcome is a building permit, not the permit for temporary buildings of čl. 55, so it is not a value of this schedule.
* not modelled (unsupported): čl. 54 st. 1, "Privremene građevine i pripremni radovi za potrebe gradilišta": temporary buildings for the needs of a construction site are another subject (the site of a building with its own permit); read by hand in the MH-218 leads file.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.ZzhZg44

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o građenju (Narodne novine Županije Zapadnohercegovačke 7/24, 23/25). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/24, 23/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- montažni objekt ili kiosk gotove konstrukcije do 20 m² (čl. 44 st. 1 tač. i: "za montažne objekte do 20 m² i kioske gotove konstrukcije do 20 m²") -/
  do20 : Bool
  /-- privremeni montažni objekt (čl. 55 st. 1: "privremeni montažni objekti") -/
  privremeni : Bool
  deriving DecidableEq, Repr

/-- do20 = false, privremeni = false -/
def a0 : Features := ⟨false, false⟩
/-- do20 = false, privremeni = true -/
def a1 : Features := ⟨false, true⟩
/-- do20 = true, privremeni = false -/
def a2 : Features := ⟨true, false⟩
/-- do20 = true, privremeni = true -/
def a3 : Features := ⟨true, true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1, a2, a3], fun f => by cases f with | mk x0 x1 => cases x0 <;> cases x1 <;> decide⟩

/-- whether the object may be built on a final location permit without a building permit, or set up only on the basis of a building permit for temporary buildings. -/
inductive Outcome where
  /-- nije potrebna -/
  | lokacijska
  /-- samo na temelju građevne dozvole za privremene građevine -/
  | privremena
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 44 st. 1 tač. i, its own conditions: "i) za montažne objekte do 20 m² i kioske gotove konstrukcije do 20 m²," -/
def c44_1_i : FRule Features Outcome :=
  ⟨"čl. 44 st. 1 tač. i", [⟨fun f => decide (f.do20 = true), .always⟩], Outcome.lokacijska⟩
def g44_1_i : FRule Features Outcome := c44_1_i
/-- čl. 55 st. 2, its own conditions: "Objekti iz stavka (1) ovog članka mogu se postavljati samo na temelju građevne dozvole za privremene građevine." -/
def c55_2 : FRule Features Outcome :=
  ⟨"čl. 55 st. 2", [⟨fun f => decide (f.privremeni = true), .always⟩], Outcome.privremena⟩
def g55_2 : FRule Features Outcome := c55_2

def rules : List (FRule Features Outcome) :=
  [g44_1_i, g55_2]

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
    .found [([], "čl. 44 st. 1 tač. i", "čl. 55 st. 2"),
      ([], "čl. 55 st. 2", "čl. 44 st. 1 tač. i")] := by decide

theorem text_reach_c44_1_i : Text.g44_1_i.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g44_1_i.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c55_2 : Text.g55_2.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g55_2.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A montage object (montažni objekt; a kiosk of finished construction among them) to be placed on a parcel, by whether it is a montage object or kiosk of finished construction of up to 20 m2 (čl. 44 st. 1 tač. i) and whether it is a temporary montage object (privremeni montažni objekt, čl. 55 st. 1). -/
structure MontageObject where
  /-- montažni objekt ili kiosk gotove konstrukcije do 20 m² -/
  do20 : Bool
  /-- privremeni montažni objekt -/
  privremeni : Bool
  deriving DecidableEq, Repr

/-- The measures of a `MontageObject`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading MontageObject where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false, false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `MontageObject`. -/
def feat (s : MontageObject) : Features := ⟨s.do20, s.privremeni⟩

/-- čl. 44 st. 1 tač. i, a duty with no exception written elsewhere. -/
abbrev n_c44_1_i : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 44 st. 1 tač. i") Text.c44_1_i []

/-- čl. 55 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c55_2 : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 55 st. 2") Text.c55_2 []

theorem collide_c44_1_i_c55_2 : Collide n_c44_1_i n_c55_2 ⟨true, true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 44 st. 1 tač. i only, one under čl. 55 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c44_1_i_c55_2 : GenuineConflictAt n_c44_1_i n_c55_2 ⟨true, true⟩ :=
  ⟨collide_c44_1_i_c55_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨true, false⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨false, true⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.ZzhZg44
