import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihPrekrsaji50

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-prekrsaji-50.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o prekršajima čl. 50: limitation period for starting and conducting misdemeanour proceedings.

* act: Zakon o prekršajima, Službene novine Federacije BiH 63/14, 19/25; jurisdiction `fbih`, rank `law`;
  version: 63/14 with 19/25 applied (not an official consolidated text; 19/25 left this article as it was).
* situation: A misdemeanour, by the fine prescribed for it and whether it is in one of the fields of tač. 3.
* measures: propisana novčana kazna (KM; čl. 50 tač. 1: "prekršaje za koje je propisana novčana kazna u iznosu do 3.000,00 KM").
* feature `special` (yes/no): prekršaj u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija (čl. 50 tač. 3: "prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every misdemeanour, whatever the fine prescribed for it (čl. 50: "Prekršajni postupak ne može se pokrenuti ni voditi za:").
* exception read: čl. 50 tač. 1 does not apply where special = true (čl. 50 tač. 3: "prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija kada prođe pet godina od dana kada je prekršaj izvršen"): tač. 3 is read as an exception to tač. 1 and 2: it names the fields, whatever the fine, and tač. 1 and 2 yield where 'ovim zakonom nije drugačije propisano'. Read without the exception, tač. 3 and tač. 1 or 2 give two periods for one misdemeanour.
* exception read: čl. 50 tač. 2 does not apply where special = true (čl. 50 tač. 3: "prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija kada prođe pet godina od dana kada je prekršaj izvršen"): tač. 3 is read as an exception to tač. 1 and 2: it names the fields, whatever the fine, and tač. 1 and 2 yield where 'ovim zakonom nije drugačije propisano'. Read without the exception, tač. 3 and tač. 1 or 2 give two periods for one misdemeanour.
* reading: Amounts in whole KM; 'do 3.000,00 KM' inclusive, 'većem od 3.000,00 KM' strict.
* reading: For a fine prescribed as a range the measure is read as its upper end; the article does not say which end counts. Every amount has a period either way.
* reading: The time runs from the day of the misdemeanour in all three points; interruption and the double period (čl. 52) are not modelled.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihPrekrsaji50

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima",
    gazette := "Službene novine Federacije BiH 63/14, 19/25", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- prekršaj u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija (čl. 50 tač. 3: "prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija") -/
  special : Bool
  deriving DecidableEq, Repr

/-- special = false -/
def a0 : Features := ⟨false⟩
/-- special = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the time after which proceedings can no longer be started or conducted. -/
inductive Outcome where
  /-- dvije godine -/
  | dvije
  /-- tri godine -/
  | tri
  /-- pet godina -/
  | pet
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "propisana novčana kazna", unit := "KM" }]

/-- čl. 50 tač. 1, its own conditions: "prekršaje za koje je propisana novčana kazna u iznosu do 3.000,00 KM kad prođu dvije godine od dana kada je prekršaj izvršen" -/
def c50_1 : FRule Features Outcome :=
  ⟨"čl. 50 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 3000 "KM"))⟩], Outcome.dvije⟩
/-- čl. 50 tač. 1 as the grid takes it, minus its exceptions (čl. 50 tač. 3: "prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija kada prođe pet godina od dana kada je prekršaj izvršen"). -/
def g50_1 : FRule Features Outcome := c50_1.minus [(fun f => decide (f.special = true))]
/-- čl. 50 tač. 2, its own conditions: "prekršaje za koje je propisana novčana kazna u iznosu većem od 3.000,00 KM kad prođu tri godine od dana kada je prekršaj izvršen" -/
def c50_2 : FRule Features Outcome :=
  ⟨"čl. 50 tač. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000 "KM"))⟩], Outcome.tri⟩
/-- čl. 50 tač. 2 as the grid takes it, minus its exceptions (čl. 50 tač. 3: "prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija kada prođe pet godina od dana kada je prekršaj izvršen"). -/
def g50_2 : FRule Features Outcome := c50_2.minus [(fun f => decide (f.special = true))]
/-- čl. 50 tač. 3, its own conditions: "prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija kada prođe pet godina od dana kada je prekršaj izvršen" -/
def c50_3 : FRule Features Outcome :=
  ⟨"čl. 50 tač. 3", [⟨fun f => decide (f.special = true), .always⟩], Outcome.pet⟩
def g50_3 : FRule Features Outcome := c50_3

def rules : List (FRule Features Outcome) :=
  [g50_1, g50_2, g50_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every misdemeanour, whatever the fine prescribed for it. -/
def domain : Condition := .always

end Text

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "propisana novčana kazna", unit := "KM" }]

/-- čl. 50 tač. 1, its own conditions: "prekršaje za koje je propisana novčana kazna u iznosu do 3.000,00 KM kad prođu dvije godine od dana kada je prekršaj izvršen" -/
def c50_1 : FRule Features Outcome :=
  ⟨"čl. 50 tač. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 3000 "KM"))⟩], Outcome.dvije⟩
def g50_1 : FRule Features Outcome := c50_1
/-- čl. 50 tač. 2, its own conditions: "prekršaje za koje je propisana novčana kazna u iznosu većem od 3.000,00 KM kad prođu tri godine od dana kada je prekršaj izvršen" -/
def c50_2 : FRule Features Outcome :=
  ⟨"čl. 50 tač. 2", [⟨fun _ => true, (.atom (.cmp 0 .gt 3000 "KM"))⟩], Outcome.tri⟩
def g50_2 : FRule Features Outcome := c50_2
/-- čl. 50 tač. 3, its own conditions: "prekršaje u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija kada prođe pet godina od dana kada je prekršaj izvršen" -/
def c50_3 : FRule Features Outcome :=
  ⟨"čl. 50 tač. 3", [⟨fun f => decide (f.special = true), .always⟩], Outcome.pet⟩
def g50_3 : FRule Features Outcome := c50_3

def rules : List (FRule Features Outcome) :=
  [g50_1, g50_2, g50_3]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every misdemeanour, whatever the fine prescribed for it. -/
def domain : Condition := .always

end Noexc

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: no two rules give different outcomes for any value. -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text, a1: every value of the domain has an outcome. -/
theorem text_gaps_1 : checkGaps (Text.schedule.at a1) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c50_1 : Text.g50_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c50_2 : Text.g50_2.Holds a0 (Logic.vecFun [3001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_2.cond a0) = .found [[3001]] by decide)
    (List.Mem.head _)

theorem text_reach_c50_3 : Text.g50_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g50_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([0], "čl. 50 tač. 1", "čl. 50 tač. 3"),
      ([0], "čl. 50 tač. 3", "čl. 50 tač. 1"),
      ([3001], "čl. 50 tač. 2", "čl. 50 tač. 3"),
      ([3001], "čl. 50 tač. 3", "čl. 50 tač. 2")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c50_1 : Noexc.g50_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g50_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c50_2 : Noexc.g50_2.Holds a0 (Logic.vecFun [3001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g50_2.cond a0) = .found [[3001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c50_3 : Noexc.g50_3.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g50_3.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A misdemeanour, by the fine prescribed for it and whether it is in one of the fields of tač. 3. -/
structure Misdemeanour where
  /-- prekršaj u oblasti poreza, carina, finansija, rada, zaštite na radu, zaštite okoliša i koncesija -/
  special : Bool
  /-- propisana novčana kazna, in KM -/
  fine : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Misdemeanour`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Misdemeanour where
  measures := Text.measures
  read s _ := s.fine
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Misdemeanour`. -/
def feat (s : Misdemeanour) : Features := ⟨s.special⟩

/-- čl. 50 tač. 1, a duty with its exceptions čl. 50 tač. 3. -/
abbrev n_c50_1 : Norm Misdemeanour Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 50 tač. 1") Text.c50_1 [(src "čl. 50 tač. 3", fun f => decide (f.special = true))]

/-- čl. 50 tač. 3, a duty with no exception written elsewhere. -/
abbrev n_c50_3 : Norm Misdemeanour Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 50 tač. 3") Text.c50_3 []

/-- čl. 50 tač. 2, a duty with its exceptions čl. 50 tač. 3. -/
abbrev n_c50_2 : Norm Misdemeanour Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 50 tač. 2") Text.c50_2 [(src "čl. 50 tač. 3", fun f => decide (f.special = true))]

/-- Without the exceptions čl. 50 tač. 1 and čl. 50 tač. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c50_1_c50_3 : ∀ s, ¬ Collide n_c50_1 n_c50_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

/-- Without the exceptions čl. 50 tač. 2 and čl. 50 tač. 3 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c50_2_c50_3 : ∀ s, ¬ Collide n_c50_2 n_c50_3 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.FbihPrekrsaji50
