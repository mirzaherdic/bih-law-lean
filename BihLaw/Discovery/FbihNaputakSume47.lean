import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihNaputakSume47

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-naputak-sume-47.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Naputak 44/10 points 42 and 47: the payment period of the charge for the generally beneficial functions of forests, by whether the payer is a resident natural person carrying on an independent activity as main occupation.

* act: Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma, Službene novine Federacije BiH 44/10; jurisdiction `fbih`, rank `bylaw`;
  version: 44/10 as published (the Ministry's retyped copy; no amendments).
* situation: A payer of the charge for the generally beneficial functions of forests (chapter III, section H; point 40), by one yes/no fact: whether it is a natural person resident in the Federation who carries on an independent economic, professional or other activity as main occupation (point 47).
* measures: .
* feature `fizickaOsnovno` (yes/no): the payer is a natural person resident in the Federation carrying on an independent activity as main occupation (point 47) (čl. 47: "Fizička osoba - rezident Federacije koja samostalno obavlja gospodarsku, profesionalnu ili drugu djelatnost kao osnovno zanimanje").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: point 42 gives every payer of section H a payment period, so every assignment has an outcome and a gap search would find none.
* reading: One payment has one period: a quarterly and a monthly period for the same payer clash (Outcomes.exact); paying monthly is not read as also paying quarterly, since each point sets the deadline of the payment for its period.
* reading: Point 42 (section H) speaks of every payer of the charge; point 47 (chapter IV) names the natural persons of point 40's second sentence that carry on the activity as main occupation, and is read as the special rule for them (it adds a condition to point 42's case and states another period).
* reading: The annual settlement of point 42 ('po završnom godišnjem računovodstvenom izvješću') is left out of the outcome: point 47 does not speak of it.
* not modelled (unsupported): čl. 40, "Ovu naknadu plaćaju i sve osobe koje obavljaju samostalnu gospodarsku, profesionalnu i drugu djelatnost.": who pays the charge at all, not its period; compared with the Uredba's čl. 48 st. 1 by reading (another act: a schedule is one act).

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihNaputakSume47

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma (Službene novine Federacije BiH 44/10). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Naputak o načinu obračunavanja, rokovima i postupku plaćanja naknada za zaštitu i unaprjeđenje šuma",
    gazette := "Službene novine Federacije BiH 44/10", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- the payer is a natural person resident in the Federation carrying on an independent activity as main occupation (point 47) (čl. 47: "Fizička osoba - rezident Federacije koja samostalno obavlja gospodarsku, profesionalnu ili drugu djelatnost kao osnovno zanimanje") -/
  fizickaOsnovno : Bool
  deriving DecidableEq, Repr

/-- fizickaOsnovno = false -/
def a0 : Features := ⟨false⟩
/-- fizickaOsnovno = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the period for which the charge is paid during the year (the annual settlement aside). -/
inductive Outcome where
  /-- tromjesečno -/
  | tromjesecno
  /-- za protekli mjesec -/
  | mjesecno
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := []

/-- čl. 42, its own conditions: "Rok za plaćanje naknade je tromjesečno odnosno u roku od 30 dana za proteklo tromjesečje (kvartal)" -/
def c42 : FRule Features Outcome :=
  ⟨"čl. 42", [⟨fun _ => true, .always⟩], Outcome.tromjesecno⟩
def g42 : FRule Features Outcome := c42
/-- čl. 47, its own conditions: "Fizička osoba - rezident Federacije koja samostalno obavlja gospodarsku, profesionalnu ili drugu djelatnost kao osnovno zanimanje obračunava i uplaćuje naknadu iz poglavlja III., odjeljak H, najkasnije do desetog u mjesecu za protekli mjesec." -/
def c47 : FRule Features Outcome :=
  ⟨"čl. 47", [⟨fun f => decide (f.fizickaOsnovno = true), .always⟩], Outcome.mjesecno⟩
def g47 : FRule Features Outcome := c47

def rules : List (FRule Features Outcome) :=
  [g42, g47]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([], "čl. 42", "čl. 47"),
      ([], "čl. 47", "čl. 42")] := by decide

theorem text_reach_c42 : Text.g42.Holds a0 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g42.cond a0) = .found [[]] by decide)
    (List.Mem.head _)

theorem text_reach_c47 : Text.g47.Holds a1 (Logic.vecFun []) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g47.cond a1) = .found [[]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- A payer of the charge for the generally beneficial functions of forests (chapter III, section H; point 40), by one yes/no fact: whether it is a natural person resident in the Federation who carries on an independent economic, professional or other activity as main occupation (point 47). -/
structure Payer where
  /-- the payer is a natural person resident in the Federation carrying on an independent activity as main occupation (point 47) -/
  fizickaOsnovno : Bool
  deriving DecidableEq, Repr

/-- The measures of a `Payer`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Payer where
  measures := Text.measures
  read s _ := 0
  build x := ⟨false⟩
  read_build x i hi := by
    simp [Text.measures] at hi

/-- The features of a `Payer`. -/
def feat (s : Payer) : Features := ⟨s.fizickaOsnovno⟩

/-- čl. 42, a duty with no exception written elsewhere. -/
abbrev n_c42 : Norm Payer Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 42") Text.c42 []

/-- čl. 47, a duty with no exception written elsewhere. -/
abbrev n_c47 : Norm Payer Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 47") Text.c47 []

theorem collide_c42_c47 : Collide n_c42 n_c47 ⟨true⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 47 is strictly narrower than čl. 42 for every feature assignment (one act and rank):
settled by *lex specialis*. -/
theorem settled_c42_c47 : Settled n_c47 n_c42 :=
  settled_specialis_within_act rfl rfl rfl
    (fmoreSpecific (implies_of_none' (ms := Text.measures) (limit := defaultLimit) assignments (by decide))
      ⟨false⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c42_c47 : ¬ GenuineConflict n_c42 n_c47 :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c42_c47)

end BihLaw.Discovery.FbihNaputakSume47
