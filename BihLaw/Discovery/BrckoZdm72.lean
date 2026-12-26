import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.BrckoZdm72

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/brcko-zdm-72.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Brčko law on children in criminal proceedings čl. 72 st. 2 and čl. 79 st. 6: whether the protective provisions (čl. 76, 82, 94, 111, 112) apply, by age and joinder.

* act: Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 44/11; jurisdiction `brcko`, rank `law`;
  version: 44/11 as published.
* situation: Proceedings against a person who committed the offence as a juvenile, by the age when they start or at the trial and by joinder with proceedings against an adult.
* measures: navršene godine života u vrijeme pokretanja postupka, odnosno suđenja (godina; čl. 72 st. 2: "Odredbe članova 76, 81 stava 3, 82, 94, 111 i 112 ovog zakona ne primjenjuju se u postupku prema učiniocu koji je u vrijeme pokretanja postupka, odnosno suđenja napunio 21 godinu života.").
* feature `joined` (yes/no): jedinstven postupak za maloljetnika i punoljetne učinitelje (čl. 79 st. 6: "Kada se provodi jedinstven postupak za maloljetnika i punoljetne učinioce").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* no gap search: for separate proceedings against a person under 21 the provisions apply by their own words; the two paragraphs state only an exception and a rule for joined proceedings, so an uncovered case is no gap.
* reading: 'Maloljetnik' in čl. 79 st. 6 is the person who was a juvenile at the time of the offence (čl. 2 st. 3), whatever the age at the trial, as in čl. 72 st. 1.
* reading: The outcome concerns the provisions named in both paragraphs: čl. 76, 82, 94, 111 and 112, and čl. 81 st. 3.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.BrckoZdm72

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 44/11). -/
def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zaštiti i postupanju sa djecom i maloljetnicima u krivičnom postupku Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 44/11", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- jedinstven postupak za maloljetnika i punoljetne učinitelje (čl. 79 st. 6: "Kada se provodi jedinstven postupak za maloljetnika i punoljetne učinioce") -/
  joined : Bool
  deriving DecidableEq, Repr

/-- joined = false -/
def a0 : Features := ⟨false⟩
/-- joined = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- whether the provisions named in both paragraphs (čl. 76, 82, 94, 111, 112) are applied to the person. -/
inductive Outcome where
  /-- ne primjenjuju se -/
  | notApplied
  /-- uvijek se primjenjuju -/
  | applied
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "navršene godine života u vrijeme pokretanja postupka, odnosno suđenja", unit := "godina" }]

/-- čl. 72 st. 2, its own conditions: "Odredbe članova 76, 81 stava 3, 82, 94, 111 i 112 ovog zakona ne primjenjuju se u postupku prema učiniocu koji je u vrijeme pokretanja postupka, odnosno suđenja napunio 21 godinu života." -/
def c72_2 : FRule Features Outcome :=
  ⟨"čl. 72 st. 2", [⟨fun _ => true, (.atom (.cmp 0 .ge 21 "godina"))⟩], Outcome.notApplied⟩
def g72_2 : FRule Features Outcome := c72_2
/-- čl. 79 st. 6, its own conditions: "(6) Kada se provodi jedinstven postupak za maloljetnika i punoljetne učinioce, u pogledu maloljetnika uvijek se primjenjuju odredbe članova od 76 do 78, od 81 do 86, 89, 90, 92, od 94 do 103, 110 stav 3, 111, 112, 115 i 119 ovog zakona, a ostale odredbe" -/
def c79_6 : FRule Features Outcome :=
  ⟨"čl. 79 st. 6", [⟨fun f => decide (f.joined = true), .always⟩], Outcome.applied⟩
def g79_6 : FRule Features Outcome := c79_6

def rules : List (FRule Features Outcome) :=
  [g72_2, g79_6]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps_1 : checkOverlaps (Text.schedule.at a1) =
    .found [([21], "čl. 72 st. 2", "čl. 79 st. 6"),
      ([21], "čl. 79 st. 6", "čl. 72 st. 2")] := by decide

theorem text_reach_c72_2 : Text.g72_2.Holds a0 (Logic.vecFun [21]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g72_2.cond a0) = .found [[21]] by decide)
    (List.Mem.head _)

theorem text_reach_c79_6 : Text.g79_6.Holds a1 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g79_6.cond a1) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- Proceedings against a person who committed the offence as a juvenile, by the age when they start or at the trial and by joinder with proceedings against an adult. -/
structure JuvenileProceedings where
  /-- jedinstven postupak za maloljetnika i punoljetne učinitelje -/
  joined : Bool
  /-- navršene godine života u vrijeme pokretanja postupka, odnosno suđenja, in godina -/
  age : Nat
  deriving DecidableEq, Repr

/-- The measures of a `JuvenileProceedings`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading JuvenileProceedings where
  measures := Text.measures
  read s _ := s.age
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `JuvenileProceedings`. -/
def feat (s : JuvenileProceedings) : Features := ⟨s.joined⟩

/-- čl. 72 st. 2, a duty with no exception written elsewhere. -/
abbrev n_c72_2 : Norm JuvenileProceedings Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 72 st. 2") Text.c72_2 []

/-- čl. 79 st. 6, a duty with no exception written elsewhere. -/
abbrev n_c79_6 : Norm JuvenileProceedings Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 79 st. 6") Text.c79_6 []

theorem collide_c72_2_c79_6 : Collide n_c72_2 n_c79_6 ⟨true, 21⟩ :=
  (fcollide_iff _ _ _ _ _ _ _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 72 st. 2 only, one under čl. 79 st. 6 only): no
priority rule settles the collision. -/
theorem genuine_c72_2_c79_6 : GenuineConflictAt n_c72_2 n_c79_6 ⟨true, 21⟩ :=
  ⟨collide_c72_2_c79_6, unsettled_within_act_of_incomparable rfl
    (not_fmoreSpecific ⟨false, 21⟩ (by decide) (by decide))
    (not_fmoreSpecific ⟨true, 0⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.BrckoZdm72
