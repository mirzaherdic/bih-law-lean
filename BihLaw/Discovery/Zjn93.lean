import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zjn93

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zjn-93.json` (MH-355); do
not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved by
`decide`, so `lake build` fails if the stored answer is wrong.

ZJN čl. 93 st. 7–8: which part of the URŽ decides an appeal, by the value of the procurement.

* act: Zakon o javnim nabavkama, Službeni glasnik BiH 39/14, 59/22, 50/24; jurisdiction `state`, rank `law`;
  version: the corpus rebuild of 39/14 with 59/22 and 50/24 applied (not an official consolidated text; 50/24 rewrote čl. 108 st. 1).
* situation: An appeal to the URŽ in a procurement whose contracting authority is not an institution of BiH or Brčko District nor another contracting authority of BiH or Brčko District (see 'outside'), by the value of the procurement.
* measures: vrijednost nabavke (KM; čl. 93 st. 7: "za vrijednosti nabavke u iznosu većem od 800.000,00 KM").
* gap domain: every appeal in a public procurement procedure (st. 9) (čl. 93 st. 9: "URŽ rješava po žalbama u postupcima javne nabavke.").
* reading: Measure in whole KM, as written; 'do 800.000,00 KM' inclusive, 'u iznosu većem od 800.000,00 KM' strict.
* reading: The outcome is the body competent to decide; two different bodies for one appeal is a clash (Outcomes.exact). A finding of this shape would be kind competence (candidate only).
* not modelled (unsupported): čl. 93 st. 7, "kao i za sve nabavke institucija Bosne i Hercegovine i institucija Brčko Distrikta BiH, i drugih ugovornih organa Bosne i Hercegovine i Brčko Distrikta BiH.": a category of contracting authority, not a measure; where it meets st. 8 (such an authority, value up to 800.000,00 KM) the grid cannot look, so that case is not searched and gets no result (it reads as an exception to st. 8, which a hand formalization would have to show).
* not modelled (unsupported): čl. 93 st. 8, "Nadležnost filijale određuje se prema entitetskom sjedištu ugovornog organa.": chooses between the two branches by the authority's entity seat, a category; the schedule treats the branches as one outcome.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zjn93

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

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

/-- čl. 93 st. 7: "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM" -/
def c93_7 : Condition := (.atom (.cmp 0 .gt 800000 "KM"))
/-- čl. 93 st. 8: "Filijale URŽ-a u Banjoj Luci i Mostaru nadležne su za donošenje odluka po žalbama za vrijednosti nabavke do 800.000,00 KM." -/
def c93_8 : Condition := (.atom (.cmp 0 .le 800000 "KM"))

def rules : List (Rule Outcome) :=
  [⟨"čl. 93 st. 7", c93_7, .fixed Outcome.sarajevo⟩,
   ⟨"čl. 93 st. 8", c93_8, .fixed Outcome.filijala⟩]

def schedule : Schedule Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in: every appeal in a public procurement procedure (st. 9). -/
def domain : Condition := .always

end Text

namespace Fening

/-! Reading: the same rules with the value counted in fening. -/

def measures : List Measure := [{ name := "vrijednost nabavke", unit := "fening" }]

/-- čl. 93 st. 7: "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM" -/
def c93_7 : Condition := (.atom (.cmp 0 .gt 80000000 "fening"))
/-- čl. 93 st. 8: "Filijale URŽ-a u Banjoj Luci i Mostaru nadležne su za donošenje odluka po žalbama za vrijednosti nabavke do 800.000,00 KM." -/
def c93_8 : Condition := (.atom (.cmp 0 .le 80000000 "fening"))

def rules : List (Rule Outcome) :=
  [⟨"čl. 93 st. 7", c93_7, .fixed Outcome.sarajevo⟩,
   ⟨"čl. 93 st. 8", c93_8, .fixed Outcome.filijala⟩]

def schedule : Schedule Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in: every appeal in a public procurement procedure (st. 9). -/
def domain : Condition := .always

end Fening

namespace Broken

/-! Control: defective control: st. 8 read 'manje od 800.000,00 KM'; must leave exactly 800.000 KM with no competent body. -/

def measures : List Measure := [{ name := "vrijednost nabavke", unit := "KM" }]

/-- čl. 93 st. 7: "URŽ sa sjedištem u Sarajevu nadležan je za donošenje odluka po žalbama za vrijednosti nabavke u iznosu većem od 800.000,00 KM" -/
def c93_7 : Condition := (.atom (.cmp 0 .gt 800000 "KM"))
/-- čl. 93 st. 8 (control: 'do' replaced by 'manje od'): "Filijale URŽ-a u Banjoj Luci i Mostaru nadležne su za donošenje odluka po žalbama za vrijednosti nabavke do 800.000,00 KM." -/
def c93_8 : Condition := (.atom (.cmp 0 .lt 800000 "KM"))

def rules : List (Rule Outcome) :=
  [⟨"čl. 93 st. 7", c93_7, .fixed Outcome.sarajevo⟩,
   ⟨"čl. 93 st. 8", c93_8, .fixed Outcome.filijala⟩]

def schedule : Schedule Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in: every appeal in a public procurement procedure (st. 9). -/
def domain : Condition := .always

end Broken

/-! ## Answers -/

/-- Text: no two rules give different outcomes for any value. -/
theorem text_overlaps : checkOverlaps Text.schedule = .none := by decide

theorem text_consistent : Text.schedule.Consistent := Schedule.checkOverlaps_none text_overlaps

/-- Text: every value of the domain has an outcome. -/
theorem text_gaps : checkGaps Text.schedule Text.domain = .none := by decide

theorem text_complete : Text.schedule.Complete Text.domain := Schedule.checkGaps_none text_gaps

theorem text_reach_c93_7 : Text.c93_7.Holds (Logic.vecFun [800001]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c93_7 = .found [[800001]] by decide)
    (List.Mem.head _)

theorem text_reach_c93_8 : Text.c93_8.Holds (Logic.vecFun [0]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c93_8 = .found [[0]] by decide)
    (List.Mem.head _)

/-- Fening: no two rules give different outcomes for any value. -/
theorem fening_overlaps : checkOverlaps Fening.schedule = .none := by decide

theorem fening_consistent : Fening.schedule.Consistent := Schedule.checkOverlaps_none fening_overlaps

/-- Fening: every value of the domain has an outcome. -/
theorem fening_gaps : checkGaps Fening.schedule Fening.domain = .none := by decide

theorem fening_complete : Fening.schedule.Complete Fening.domain := Schedule.checkGaps_none fening_gaps

theorem fening_reach_c93_7 : Fening.c93_7.Holds (Logic.vecFun [80000001]) :=
  reachable_of_found (show checkGaps (probe Fening.measures []) Fening.c93_7 = .found [[80000001]] by decide)
    (List.Mem.head _)

theorem fening_reach_c93_8 : Fening.c93_8.Holds (Logic.vecFun [0]) :=
  reachable_of_found (show checkGaps (probe Fening.measures []) Fening.c93_8 = .found [[0]] by decide)
    (List.Mem.head _)

/-- Broken: no two rules give different outcomes for any value. -/
theorem broken_overlaps : checkOverlaps Broken.schedule = .none := by decide

theorem broken_consistent : Broken.schedule.Consistent := Schedule.checkOverlaps_none broken_overlaps

/-- Broken: values of the domain with no outcome. -/
theorem broken_gaps : checkGaps Broken.schedule Broken.domain = .found [[800000]] := by decide

theorem broken_reach_c93_7 : Broken.c93_7.Holds (Logic.vecFun [800001]) :=
  reachable_of_found (show checkGaps (probe Broken.measures []) Broken.c93_7 = .found [[800001]] by decide)
    (List.Mem.head _)

theorem broken_reach_c93_8 : Broken.c93_8.Holds (Logic.vecFun [0]) :=
  reachable_of_found (show checkGaps (probe Broken.measures []) Broken.c93_8 = .found [[0]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.Zjn93
