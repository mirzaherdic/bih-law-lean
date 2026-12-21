import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.K10Zg41

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/k10-zg-41.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Kanton 10 Zakon o građenju čl. 41 st. 1 tač. k with st. 2, čl. 52 st. 1 and čl. 40 st. 1: whether a montage object or kiosk may be set up on a location permit or location information without a building permit or only on a building permit for temporary buildings, by whether it is up to 20 m2 and whether it is a temporary object of čl. 2 tač. 5.

* act: Zakon o građenju, Narodne novine Hercegbosanske županije 3/16; jurisdiction `canton-10`, rank `law`;
  version: the corpus text of 3/16 as published (no amending act found).
* situation: A montage object (montažni objekt; a kiosk of finished construction among them) to be set up on a parcel, by whether it is a montage object or kiosk of finished construction of up to 20 m2 (čl. 41 st. 1 tač. k) and whether it is a temporary object of čl. 2 tač. 5 (a montage object set up for the needs of a construction site, fairs, public events and the like: kiosks, telephone booths, summer terraces, advertising panels).
* measures: .
* feature `do20` (yes/no): montažni objekt ili kiosk gotove konstrukcije do 20 m² (čl. 41 st. 1 tač. k: "montažne objekte do 20 m i kioske gotove konstrukcije do 20 m").
* feature `privremeni` (yes/no): privremeni objekt iz članka 2. točka 5. (čl. 52 st. 1: "Za postavljanje privremenih objekata iz članka 2. točka 5. ovoga Zakona").
* the search runs once per feature assignment (4, `assignments`), each a threshold grid.
* no gap search: the general rule for building is čl. 40 st. 1 (outside); neither čl. 41 nor čl. 52 names a domain of montage objects it undertakes to decide in full, so a gap search here would only list the objects čl. 40 st. 1 governs.
* exception read: čl. 52 st. 1 does not apply where do20 = true (čl. 40 st. 1: "osim u slučajevima iz članka 41.ovog Zakona"): the building permit for temporary buildings is a building permit ('građevinska dozvola za privremene građevine'); čl. 40 st. 1 lets building and other interventions begin 'samo na temelju pravomoćne građevinske dozvole, osim u slučajevima iz članka 41.', so the cases of čl. 41 st. 1 (tač. k among them) are excepted from every building permit, the temporary one included. čl. 52 st. 1 has no duty of its own ('izdaje se', not 'samo na temelju' as in the ŽZH, TK, BPK and Posavski twins): it says which permit is issued for temporary objects that need one, and neither the offences (čl. 87 st. 1 tač. 8, čl. 92 st. 1 tač. 9, against čl. 40) nor the inspection measures (čl. 81, 82 st. 1 tač. a) reach a čl. 41 object set up on its location permit
* reading: Every situation is a montage object (the subject both rules share: 'montažne objekte … i kioske gotove konstrukcije' in čl. 41 st. 1 tač. k, the montage object set up for fairs, public events and the like, with kiosks named among them, in čl. 2 tač. 5, to which čl. 52 st. 1 refers), so that is the situation type, not a feature.
* reading: The area is a yes/no feature, not a measure: m2 is not a unit the grid takes, and of these rules only čl. 41 st. 1 tač. k names an area ('do 20 m', the text layer printing no '²'; read as m2, corpus/notes/canton-10.md). Temporariness is a yes/no feature with the words of čl. 52 st. 1 ('privremenih objekata iz članka 2. točka 5.'). The list of čl. 41 st. 1 prints its item l) as '1)', so norms.jsonl cites the paragraph; the item is read here as the line 'k)'.
* reading: čl. 41 st. 1 says the building permit is not needed ('Građevinska dozvola nije potrebna:') for the objects of item k), and st. 2 says how they are built: 'Izvođenju radova iz stavka 1. ovoga članka može se pristupiti na temelju pravomoćne lokacijske dozvole ili lokacijske informacije.'
* reading: The outcomes exclude each other for one object (Outcomes.exact): set up on the location permit or information without a building permit, or only on a building permit for temporary buildings. The exception of čl. 52 st. 1 for the cases of čl. 41 is the reading stated in its unless; the noexc variant drops it.
* not modelled (unsupported): čl. 40 st. 1, "može se pristupiti samo na temelju pravomoćne građevinske dozvole": the general duty to have a building permit, with čl. 41 as its express exception; its outcome is a building permit, not the permit for temporary buildings, so it is not a value of this schedule (used as the source of the exception of čl. 52 st. 1).
* not modelled (unsupported): čl. 51 st. 2, "građevinska dozvola potrebna je za privremene građevine i pripremne radove koji mogu biti opasni": temporary buildings for the needs of a construction site are another subject (the site of a building with its own permit); read by hand in the MH-236 leads file.
* not modelled (unsupported): čl. 41 st. 1, "za reklamni pano, oglasne površine do 12 m2": advertising panels are another subject than montage objects (not in the situation type); printed '1)', read by hand with the same result (leads file).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.K10Zg41

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o građenju (Narodne novine Hercegbosanske županije 3/16). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o građenju",
    gazette := "Narodne novine Hercegbosanske županije 3/16", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- montažni objekt ili kiosk gotove konstrukcije do 20 m² (čl. 41 st. 1 tač. k: "montažne objekte do 20 m i kioske gotove konstrukcije do 20 m") -/
  do20 : Bool
  /-- privremeni objekt iz članka 2. točka 5. (čl. 52 st. 1: "Za postavljanje privremenih objekata iz članka 2. točka 5. ovoga Zakona") -/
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

/-- whether the object may be set up on a final location permit or location information without a building permit, or only on a building permit for temporary buildings. -/
inductive Outcome where
  /-- nije potrebna -/
  | lokacijska
  /-- građevinska dozvola za privremene građevine -/
  | privremena
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 41 st. 1 tač. k, its own conditions: "k) montažne objekte do 20 m i kioske gotove konstrukcije do 20 m" -/
def c41_1_k : FRule Features Outcome :=
  ⟨"čl. 41 st. 1 tač. k", [⟨fun f => decide (f.do20 = true), .always⟩], Outcome.lokacijska⟩
def g41_1_k : FRule Features Outcome := c41_1_k
/-- čl. 52 st. 1, its own conditions: "Za postavljanje privremenih objekata iz članka 2. točka 5. ovoga Zakona, izdaje se građevinska dozvola za privremene građevine." -/
def c52_1 : FRule Features Outcome :=
  ⟨"čl. 52 st. 1", [⟨fun f => decide (f.privremeni = true), .always⟩], Outcome.privremena⟩
/-- čl. 52 st. 1 as the grid takes it, minus its exceptions (čl. 40 st. 1: "osim u slučajevima iz članka 41.ovog Zakona"). -/
def g52_1 : FRule Features Outcome := c52_1.minus [(fun f => decide (f.do20 = true))]

def rules : List (FRule Features Outcome) :=
  [g41_1_k, g52_1]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := []

/-- čl. 41 st. 1 tač. k, its own conditions: "k) montažne objekte do 20 m i kioske gotove konstrukcije do 20 m" -/
def c41_1_k : FRule Features Outcome :=
  ⟨"čl. 41 st. 1 tač. k", [⟨fun f => decide (f.do20 = true), .always⟩], Outcome.lokacijska⟩
def g41_1_k : FRule Features Outcome := c41_1_k
/-- čl. 52 st. 1, its own conditions: "Za postavljanje privremenih objekata iz članka 2. točka 5. ovoga Zakona, izdaje se građevinska dozvola za privremene građevine." -/
def c52_1 : FRule Features Outcome :=
  ⟨"čl. 52 st. 1", [⟨fun f => decide (f.privremeni = true), .always⟩], Outcome.privremena⟩
def g52_1 : FRule Features Outcome := c52_1

def rules : List (FRule Features Outcome) :=
  [g41_1_k, g52_1]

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

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c41_1_k : Text.g41_1_k.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g41_1_k.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c52_1 : Text.g52_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g52_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) = .none := by decide

/-- Noexc, a2: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_2 : checkOverlaps (Noexc.schedule.at a2) = .none := by decide

/-- Noexc, a3: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_3 : checkOverlaps (Noexc.schedule.at a3) =
    .found [([], "čl. 41 st. 1 tač. k", "čl. 52 st. 1"),
      ([], "čl. 52 st. 1", "čl. 41 st. 1 tač. k")] := by decide

theorem noexc_reach_c41_1_k : Noexc.g41_1_k.Holds a2 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g41_1_k.cond a2) = .found [[]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c52_1 : Noexc.g52_1.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g52_1.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A montage object (montažni objekt; a kiosk of finished construction among them) to be set up on a parcel, by whether it is a montage object or kiosk of finished construction of up to 20 m2 (čl. 41 st. 1 tač. k) and whether it is a temporary object of čl. 2 tač. 5 (a montage object set up for the needs of a construction site, fairs, public events and the like: kiosks, telephone booths, summer terraces, advertising panels). -/
structure MontageObject where
  /-- montažni objekt ili kiosk gotove konstrukcije do 20 m² -/
  do20 : Bool
  /-- privremeni objekt iz članka 2. točka 5. -/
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

/-- čl. 41 st. 1 tač. k, a duty with no exception written elsewhere. -/
abbrev n_c41_1_k : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 41 st. 1 tač. k") Text.c41_1_k []

/-- čl. 52 st. 1, a duty with its exceptions čl. 40 st. 1. -/
abbrev n_c52_1 : Norm MontageObject Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 52 st. 1") Text.c52_1 [(src "čl. 40 st. 1", fun f => decide (f.do20 = true))]

/-- Without the exceptions čl. 41 st. 1 tač. k and čl. 52 st. 1 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c41_1_k_c52_1 : ∀ s, ¬ Collide n_c41_1_k n_c52_1 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.K10Zg41
