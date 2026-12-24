import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.FbihZpnov54

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/fbih-zpnov-54.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

FBiH Zakon o plaćama i naknadama u organima vlasti čl. 54: severance of a court police officer or prison guard dismissed as surplus, by years of pensionable service.

* act: Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine, Službene novine Federacije BiH 45/10, 111/12, 20/17; jurisdiction `fbih`, rank `law`;
  version: the corpus text of 45/10 with 111/12 and 20/17 applied (not an official consolidated text).
* situation: The severance of a court police officer or prison guard dismissed as surplus (čl. 54), whose whole pensionable service was served as such, by completed years.
* measures: penzijski staž (godina; čl. 54 st. 1: "koji ima do 15 godina penzijskog staža").
* gap domain: every court police officer or prison guard dismissed as surplus whose pensionable service was all served as such (čl. 54 st. 1: "U slučaju otpusta zbog viška službenika sudske policije i zatvorskih policajaca – stražara u skladu sa zakonom").
* reading: 'do 15 godina' is read as up to and including 15 (le), as the method reads it; 'najmanje 15' is 15 or more (ge). On that reading exactly 15 years falls under both paragraphs. The other reading, 'do' exclusive because st. 2 begins with the same number, removes the collision; the text does not choose.
* reading: St. 1 counts all pensionable service, st. 2 only the service as a court police officer or prison guard. The schedule takes the officers for whom the two are the same number. An officer with more than 15 years in all but fewer than 15 as an officer is in neither paragraph; that case is read by hand (documentation/leads/mh-941-fbih-pay-law.md).
* not modelled (unsupported): čl. 54 st. 2, "penzijskog staža kao službenici sudske policije i zatvorski policajci - stražari": officers with other pensionable service too: a second measure bounded by the first, which the gap search would leave unbounded; read by hand.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.FbihZpnov54

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10, 111/12, 20/17). -/
def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o plaćama i naknadama u organima vlasti Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10, 111/12, 20/17", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the number of months' pay čl. 54 gives. -/
inductive Outcome where
  /-- pet -/
  | m5
  /-- 10 -/
  | m10
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "penzijski staž", unit := "godina" }]

/-- čl. 54 st. 1, its own conditions: "koji ima do 15 godina penzijskog staža ima pravo na otpremninu koja odgovara iznosu plaće koju je primio u vrijeme kad je proglašen viškom, obračunate za period od pet mjeseci" -/
def c54_1 : FRule Features Outcome :=
  ⟨"čl. 54 st. 1", [⟨fun _ => true, (.atom (.cmp 0 .le 15 "godina"))⟩], Outcome.m5⟩
def g54_1 : FRule Features Outcome := c54_1
/-- čl. 54 st. 2, its own conditions: "Otpremnina iz stava 1. ovog člana iznosi 10 mjesečnih plaća za službenike sudske policije i zatvorske policajce - stražare koji imaju najmanje 15 godina penzijskog staža kao službenici sudske policije i zatvorski policajci - stražari" -/
def c54_2 : FRule Features Outcome :=
  ⟨"čl. 54 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .ge 15 "godina"))⟩], Outcome.m10⟩
def g54_2 : FRule Features Outcome := c54_2

def rules : List (FRule Features Outcome) :=
  [g54_1, g54_2]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every court police officer or prison guard dismissed as surplus whose pensionable service was all served as such. -/
def domain : Condition := .always

end Text

/-! ## Answers -/

/-- Text, a0: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) =
    .found [([15], "čl. 54 st. 1", "čl. 54 st. 2"),
      ([15], "čl. 54 st. 2", "čl. 54 st. 1")] := by decide

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c54_1 : Text.g54_1.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g54_1.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c54_2 : Text.g54_2.Holds a0 (Logic.vecFun [15]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g54_2.cond a0) = .found [[15]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- The severance of a court police officer or prison guard dismissed as surplus (čl. 54), whose whole pensionable service was served as such, by completed years. -/
structure GuardSeverance where
  /-- penzijski staž, in godina -/
  years : Nat
  deriving DecidableEq, Repr

/-- The measures of a `GuardSeverance`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading GuardSeverance where
  measures := Text.measures
  read s _ := s.years
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `GuardSeverance`. -/
def feat (s : GuardSeverance) : Features := ⟨⟩

/-- čl. 54 st. 1, a duty with no exception written elsewhere. -/
abbrev n_c54_1 : Norm GuardSeverance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 54 st. 1") Text.c54_1 []

/-- čl. 54 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c54_2 : Norm GuardSeverance Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 54 st. 2") Text.c54_2 []

theorem collide_c54_1_c54_2 : Collide n_c54_1 n_c54_2 ⟨15⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 54 st. 1 only, one under čl. 54 st. 2 only): no
priority rule settles the collision. -/
theorem genuine_c54_1_c54_2 : GenuineConflictAt n_c54_1 n_c54_2 ⟨15⟩ :=
  ⟨collide_c54_1_c54_2, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨0⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨16⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.FbihZpnov54
