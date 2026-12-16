import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zjn93

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zjn-93.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

ZJN čl. 93 st. 7–8: which part of the URŽ decides an appeal, by the value of the procurement and the category of the contracting authority.

* act: Zakon o javnim nabavkama, Službeni glasnik BiH 39/14, 59/22, 50/24; jurisdiction `state`, rank `law`;
  version: the corpus rebuild of 39/14 with 59/22 and 50/24 applied (not an official consolidated text; 50/24 rewrote čl. 108 st. 1).
* situation: An appeal to the URŽ in a public procurement procedure, by the value of the procurement and by whether the contracting authority is an institution of BiH or of Brčko District, or another contracting authority of BiH or of Brčko District (st. 7).
* measures: vrijednost nabavke (KM; čl. 93 st. 7: "za vrijednosti nabavke u iznosu većem od 800.000,00 KM").
* feature `stateOrBrcko` (yes/no): ugovorni organ je institucija Bosne i Hercegovine ili Brčko Distrikta BiH, ili drugi ugovorni organ Bosne i Hercegovine ili Brčko Distrikta BiH (čl. 93 st. 7: "institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH").
* the search runs once per feature assignment (2, `assignments`), each a threshold grid.
* gap domain: every appeal in a public procurement procedure (st. 9) (čl. 93 st. 9: "URŽ rješava po žalbama u postupcima javne nabavke.").
* exception read: čl. 93 st. 8 does not apply where stateOrBrcko = true (čl. 93 st. 7: "kao i za sve nabavke institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH"): the second clause of st. 7 is read as an exception to st. 8: it gives the URŽ in Sarajevo 'sve nabavke' (all procurements, whatever their value) of these authorities, so the value split of st. 8 is read for the other contracting authorities only; st. 8 sentence 2 ('prema entitetskom sjedištu ugovornog organa') points the same way. Read the other way (st. 8 for every value up to 800.000,00 KM), the two paragraphs name two bodies for one appeal: the noexc variant shows that collision.
* reading: Measure in whole KM, as written; 'do 800.000,00 KM' inclusive, 'u iznosu većem od 800.000,00 KM' strict.
* reading: The outcome is the body competent to decide; two different bodies for one appeal is a clash (Outcomes.exact). A finding of this shape would be kind competence (candidate only).
* reading: The feature 'stateOrBrcko' is one yes/no flag for the whole list of st. 7 ('institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH'): every item has the same outcome. Which authorities are 'drugi ugovorni organi Bosne i Hercegovine' (čl. 4) is not decided here.
* not modelled (unsupported): čl. 93 st. 8, "Nadležnost filijale određuje se prema entitetskom sjedištu ugovornog organa.": chooses between the two branches by the authority's entity seat, a category the schedule could take, but the act does not say which seat goes to which branch, so the schedule treats the branches as one outcome.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zjn93

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  /-- ugovorni organ je institucija Bosne i Hercegovine ili Brčko Distrikta BiH, ili drugi ugovorni organ Bosne i Hercegovine ili Brčko Distrikta BiH (čl. 93 st. 7: "institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH") -/
  stateOrBrcko : Bool
  deriving DecidableEq, Repr

/-- stateOrBrcko = false -/
def a0 : Features := ⟨false⟩
/-- stateOrBrcko = true -/
def a1 : Features := ⟨true⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0, a1], fun f => by cases f with | mk x0 => cases x0 <;> decide⟩

/-- the part of the URŽ competent to decide the appeal. -/
inductive Outcome where
  /-- URŽ sa sjedištem u Sarajevu -/
  | sarajevo
  /-- Filijale URŽ-a u Banjoj Luci i Mostaru -/
  | filijala
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijednost nabavke", unit := "KM" }]

/-- čl. 93 st. 7, its own conditions: "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM" | "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM, kao i za sve nabavke institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH." -/
def c93_7 : FRule Features Outcome :=
  ⟨"čl. 93 st. 7", [⟨fun _ => true, (.atom (.cmp 0 .gt 800000 "KM"))⟩, ⟨fun f => decide (f.stateOrBrcko = true), .always⟩], Outcome.sarajevo⟩
def g93_7 : FRule Features Outcome := c93_7
/-- čl. 93 st. 8, its own conditions: "Filijale URŽ-a u Banjoj Luci i Mostaru nadležne su za donošenje odluka po žalbama za vrijednosti nabavke do 800.000,00 KM." -/
def c93_8 : FRule Features Outcome :=
  ⟨"čl. 93 st. 8", [⟨fun _ => true, (.atom (.cmp 0 .le 800000 "KM"))⟩], Outcome.filijala⟩
/-- čl. 93 st. 8 as the grid takes it, minus its exceptions (čl. 93 st. 7: "kao i za sve nabavke institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH"). -/
def g93_8 : FRule Features Outcome := c93_8.minus [(fun f => decide (f.stateOrBrcko = true))]

def rules : List (FRule Features Outcome) :=
  [g93_7, g93_8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal in a public procurement procedure (st. 9). -/
def domain : Condition := .always

end Text

namespace Fening

/-! Reading: the same rules with the value counted in fening. -/

def measures : List Measure := [{ name := "vrijednost nabavke", unit := "fening" }]

/-- čl. 93 st. 7, its own conditions: "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM" | "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM, kao i za sve nabavke institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH." -/
def c93_7 : FRule Features Outcome :=
  ⟨"čl. 93 st. 7", [⟨fun _ => true, (.atom (.cmp 0 .gt 80000000 "fening"))⟩, ⟨fun f => decide (f.stateOrBrcko = true), .always⟩], Outcome.sarajevo⟩
def g93_7 : FRule Features Outcome := c93_7
/-- čl. 93 st. 8, its own conditions: "Filijale URŽ-a u Banjoj Luci i Mostaru nadležne su za donošenje odluka po žalbama za vrijednosti nabavke do 800.000,00 KM." -/
def c93_8 : FRule Features Outcome :=
  ⟨"čl. 93 st. 8", [⟨fun _ => true, (.atom (.cmp 0 .le 80000000 "fening"))⟩], Outcome.filijala⟩
/-- čl. 93 st. 8 as the grid takes it, minus its exceptions (čl. 93 st. 7: "kao i za sve nabavke institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH"). -/
def g93_8 : FRule Features Outcome := c93_8.minus [(fun f => decide (f.stateOrBrcko = true))]

def rules : List (FRule Features Outcome) :=
  [g93_7, g93_8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal in a public procurement procedure (st. 9). -/
def domain : Condition := .always

end Fening

namespace Broken

/-! Control: defective control: st. 8 read 'manje od 800.000,00 KM'; must leave exactly 800.000 KM with no competent body. -/

def measures : List Measure := [{ name := "vrijednost nabavke", unit := "KM" }]

/-- čl. 93 st. 7, its own conditions: "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM" | "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM, kao i za sve nabavke institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH." -/
def c93_7 : FRule Features Outcome :=
  ⟨"čl. 93 st. 7", [⟨fun _ => true, (.atom (.cmp 0 .gt 800000 "KM"))⟩, ⟨fun f => decide (f.stateOrBrcko = true), .always⟩], Outcome.sarajevo⟩
def g93_7 : FRule Features Outcome := c93_7
/-- čl. 93 st. 8 (control: 'do' replaced by 'manje od'), its own conditions: "Filijale URŽ-a u Banjoj Luci i Mostaru nadležne su za donošenje odluka po žalbama za vrijednosti nabavke do 800.000,00 KM." -/
def c93_8 : FRule Features Outcome :=
  ⟨"čl. 93 st. 8", [⟨fun _ => true, (.atom (.cmp 0 .lt 800000 "KM"))⟩], Outcome.filijala⟩
/-- čl. 93 st. 8 as the grid takes it, minus its exceptions (čl. 93 st. 7: "kao i za sve nabavke institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH"). -/
def g93_8 : FRule Features Outcome := c93_8.minus [(fun f => decide (f.stateOrBrcko = true))]

def rules : List (FRule Features Outcome) :=
  [g93_7, g93_8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal in a public procurement procedure (st. 9). -/
def domain : Condition := .always

end Broken

namespace Noexc

/-! Reading: the provisions as written without the exceptions read from other provisions (`unless`): what each exception reading removes. -/

def measures : List Measure := [{ name := "vrijednost nabavke", unit := "KM" }]

/-- čl. 93 st. 7, its own conditions: "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM" | "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM, kao i za sve nabavke institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH." -/
def c93_7 : FRule Features Outcome :=
  ⟨"čl. 93 st. 7", [⟨fun _ => true, (.atom (.cmp 0 .gt 800000 "KM"))⟩, ⟨fun f => decide (f.stateOrBrcko = true), .always⟩], Outcome.sarajevo⟩
def g93_7 : FRule Features Outcome := c93_7
/-- čl. 93 st. 8, its own conditions: "Filijale URŽ-a u Banjoj Luci i Mostaru nadležne su za donošenje odluka po žalbama za vrijednosti nabavke do 800.000,00 KM." -/
def c93_8 : FRule Features Outcome :=
  ⟨"čl. 93 st. 8", [⟨fun _ => true, (.atom (.cmp 0 .le 800000 "KM"))⟩], Outcome.filijala⟩
def g93_8 : FRule Features Outcome := c93_8

def rules : List (FRule Features Outcome) :=
  [g93_7, g93_8]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every appeal in a public procurement procedure (st. 9). -/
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

theorem text_reach_c93_7 : Text.g93_7.Holds a0 (Logic.vecFun [800001]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g93_7.cond a0) = .found [[800001]] by decide)
    (List.Mem.head _)

theorem text_reach_c93_8 : Text.g93_8.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g93_8.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Fening, a0: no two rules give different outcomes for any value. -/
theorem fening_overlaps_0 : checkOverlaps (Fening.schedule.at a0) = .none := by decide

/-- Fening, a1: no two rules give different outcomes for any value. -/
theorem fening_overlaps_1 : checkOverlaps (Fening.schedule.at a1) = .none := by decide

/-- Fening: no overlap for any feature assignment and any value. -/
theorem fening_consistent : Fening.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Fening, a0: every value of the domain has an outcome. -/
theorem fening_gaps_0 : checkGaps (Fening.schedule.at a0) Fening.domain = .none := by decide

/-- Fening, a1: every value of the domain has an outcome. -/
theorem fening_gaps_1 : checkGaps (Fening.schedule.at a1) Fening.domain = .none := by decide

/-- Fening: no gap on the domain for any feature assignment. -/
theorem fening_complete : Fening.schedule.Complete Fening.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem fening_reach_c93_7 : Fening.g93_7.Holds a0 (Logic.vecFun [80000001]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g93_7.cond a0) = .found [[80000001]] by decide)
    (List.Mem.head _)

theorem fening_reach_c93_8 : Fening.g93_8.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Fening.measures []) (Fening.g93_8.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Broken, a0: no two rules give different outcomes for any value. -/
theorem broken_overlaps_0 : checkOverlaps (Broken.schedule.at a0) = .none := by decide

/-- Broken, a1: no two rules give different outcomes for any value. -/
theorem broken_overlaps_1 : checkOverlaps (Broken.schedule.at a1) = .none := by decide

/-- Broken: no overlap for any feature assignment and any value. -/
theorem broken_consistent : Broken.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Broken, a0: values of the domain with no outcome. -/
theorem broken_gaps_0 : checkGaps (Broken.schedule.at a0) Broken.domain = .found [[800000]] := by decide

/-- Broken, a1: every value of the domain has an outcome. -/
theorem broken_gaps_1 : checkGaps (Broken.schedule.at a1) Broken.domain = .none := by decide

theorem broken_reach_c93_7 : Broken.g93_7.Holds a0 (Logic.vecFun [800001]) :=
  reachable_of_found' (show checkGaps (probe Broken.measures []) (Broken.g93_7.cond a0) = .found [[800001]] by decide)
    (List.Mem.head _)

theorem broken_reach_c93_8 : Broken.g93_8.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Broken.measures []) (Broken.g93_8.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-- Noexc, a0: no two rules give different outcomes for any value. -/
theorem noexc_overlaps_0 : checkOverlaps (Noexc.schedule.at a0) = .none := by decide

/-- Noexc, a1: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem noexc_overlaps_1 : checkOverlaps (Noexc.schedule.at a1) =
    .found [([0], "čl. 93 st. 7", "čl. 93 st. 8"),
      ([0], "čl. 93 st. 8", "čl. 93 st. 7")] := by decide

/-- Noexc, a0: every value of the domain has an outcome. -/
theorem noexc_gaps_0 : checkGaps (Noexc.schedule.at a0) Noexc.domain = .none := by decide

/-- Noexc, a1: every value of the domain has an outcome. -/
theorem noexc_gaps_1 : checkGaps (Noexc.schedule.at a1) Noexc.domain = .none := by decide

/-- Noexc: no gap on the domain for any feature assignment. -/
theorem noexc_complete : Noexc.schedule.Complete Noexc.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem noexc_reach_c93_7 : Noexc.g93_7.Holds a0 (Logic.vecFun [800001]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g93_7.cond a0) = .found [[800001]] by decide)
    (List.Mem.head _)

theorem noexc_reach_c93_8 : Noexc.g93_8.Holds a0 (Logic.vecFun [0]) :=
  reachable_of_found' (show checkGaps (probe Noexc.measures []) (Noexc.g93_8.cond a0) = .found [[0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written, exceptions as `Exception`s) -/

/-- An appeal to the URŽ in a public procurement procedure, by the value of the procurement and by whether the contracting authority is an institution of BiH or of Brčko District, or another contracting authority of BiH or of Brčko District (st. 7). -/
structure Appeal where
  /-- ugovorni organ je institucija Bosne i Hercegovine ili Brčko Distrikta BiH, ili drugi ugovorni organ Bosne i Hercegovine ili Brčko Distrikta BiH -/
  stateOrBrcko : Bool
  /-- vrijednost nabavke, in KM -/
  value : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Appeal`, as the grid reads them (the measures of `Text`; `build` gives the
features their first value). -/
def reading : Reading Appeal where
  measures := Text.measures
  read s _ := s.value
  build x := ⟨false, x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

/-- The features of a `Appeal`. -/
def feat (s : Appeal) : Features := ⟨s.stateOrBrcko⟩

/-- čl. 93 st. 7, a duty with no exception written elsewhere. -/
abbrev n_c93_7 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 93 st. 7") Text.c93_7 []

/-- čl. 93 st. 8, a duty with its exceptions čl. 93 st. 7. -/
abbrev n_c93_8 : Norm Appeal Outcome :=
  fnorm (Outcomes.exact Outcome) reading feat (src "čl. 93 st. 8") Text.c93_8 [(src "čl. 93 st. 7", fun f => decide (f.stateOrBrcko = true))]

/-- Without the exceptions čl. 93 st. 7 and čl. 93 st. 8 collide (noexc, genuine); with them they
never do, for any feature assignment and value. -/
theorem apart_c93_7_c93_8 : ∀ s, ¬ Collide n_c93_7 n_c93_8 s :=
  apart_of_none (limit := defaultLimit) assignments (by decide)

end BihLaw.Discovery.Zjn93
