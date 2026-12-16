import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zjn108

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zjn-108.json` (MH-355); do
not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved by
`decide`, so `lake build` fails if the stored answer is wrong.

ZJN čl. 108 st. 1: appeal fee by the estimated value of the procurement.

* act: Zakon o javnim nabavkama, Službeni glasnik BiH 39/14, 59/22, 50/24; jurisdiction `state`, rank `law`;
  version: the corpus rebuild of 39/14 with 59/22 and 50/24 applied (not an official consolidated text; 50/24 rewrote čl. 108 st. 1).
* situation: An appeal (žalba) to the URŽ whose estimated procurement value is known and published, by that value (st. 2: from the tender documents; st. 3: of the lots appealed).
* measures: procijenjena vrijednost nabavke (KM; čl. 108 st. 2: "na osnovu podataka o procijenjenoj vrijednosti nabavke iz tenderske dokumentacije").
* gap domain: every appeal whose estimated value is known and published: st. 1 obliges every appellant to pay a fee (čl. 108 st. 1: "Žalilac je obavezan platiti naknadu za pokretanje žalbenog postupka u iznosu od").
* reading: Measure in whole KM: every band of st. 1 is written in whole KM (50.000,00 / 50.001,00), so the primary reading counts the value in whole KM. The fening reading is run as a variant.
* reading: 'do X' is read inclusive (≤ X), 'od X' inclusive (≥ X), 'jednaka ili veća od X' as ≥ X, as the words say.
* reading: St. 3 only says which value is read (the lots appealed); it adds no condition.
* not modelled (unsupported): čl. 108 st. 5, "Ako procijenjena vrijednost nabavke nije poznata u trenutku izjavljivanja žalbe URŽ-u ili nije objavljena, naknada za pokretanje žalbenog postupka plaća se u iznosu od 2.000,00 KM.": a yes/no feature (value unknown or not published), not a measure compared with a constant; the situation type is restricted to known, published values in every rule alike.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zjn108

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "KM" }]

/-- čl. 108 st. 1 tač. a: "750,00 KM za procijenjenu vrijednost nabavke do 50.000,00 KM" -/
def c108_1_a : Condition := (.atom (.cmp 0 .le 50000 "KM"))
/-- čl. 108 st. 1 tač. b: "1.200,00 KM za procijenjenu vrijednost nabavke od 50.001,00 KM do 80.000,00 KM" -/
def c108_1_b : Condition := (.and (.atom (.cmp 0 .ge 50001 "KM")) (.atom (.cmp 0 .le 80000 "KM")))
/-- čl. 108 st. 1 tač. c: "3.000,00 KM za procijenjenu vrijednost nabavke od 80.001,00 KM do 250.000,00 KM" -/
def c108_1_c : Condition := (.and (.atom (.cmp 0 .ge 80001 "KM")) (.atom (.cmp 0 .le 250000 "KM")))
/-- čl. 108 st. 1 tač. d: "5.250,00 KM za procijenjenu vrijednost nabavke od 250.001,00 KM do 400.000,00 KM" -/
def c108_1_d : Condition := (.and (.atom (.cmp 0 .ge 250001 "KM")) (.atom (.cmp 0 .le 400000 "KM")))
/-- čl. 108 st. 1 tač. e: "7.500,00 KM za procijenjenu vrijednost nabavke od 400.001,00 KM do 800.000,00 KM" -/
def c108_1_e : Condition := (.and (.atom (.cmp 0 .ge 400001 "KM")) (.atom (.cmp 0 .le 800000 "KM")))
/-- čl. 108 st. 1 tač. f: "11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM" -/
def c108_1_f : Condition := (.and (.atom (.cmp 0 .ge 800001 "KM")) (.atom (.cmp 0 .le 9000000 "KM")))
/-- čl. 108 st. 1 tač. g: "15.000,00 KM kada je vrijednost nabavke jednaka ili veća od 9.000.000,00 KM" -/
def c108_1_g : Condition := (.atom (.cmp 0 .ge 9000000 "KM"))

def rules : List (Rule Nat) :=
  [⟨"čl. 108 st. 1 tač. a", c108_1_a, .fixed 75000⟩,
   ⟨"čl. 108 st. 1 tač. b", c108_1_b, .fixed 120000⟩,
   ⟨"čl. 108 st. 1 tač. c", c108_1_c, .fixed 300000⟩,
   ⟨"čl. 108 st. 1 tač. d", c108_1_d, .fixed 525000⟩,
   ⟨"čl. 108 st. 1 tač. e", c108_1_e, .fixed 750000⟩,
   ⟨"čl. 108 st. 1 tač. f", c108_1_f, .fixed 1125000⟩,
   ⟨"čl. 108 st. 1 tač. g", c108_1_g, .fixed 1500000⟩]

def schedule : Schedule Nat :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Nat).clash }

/-- The domain a gap is searched in: every appeal whose estimated value is known and published: st. 1 obliges every appellant to pay a fee. -/
def domain : Condition := .always

end Text

namespace Fening

/-! Reading: the same bands with the value counted in fening (the value as a sum of money). -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "fening" }]

/-- čl. 108 st. 1 tač. a: "750,00 KM za procijenjenu vrijednost nabavke do 50.000,00 KM" -/
def c108_1_a : Condition := (.atom (.cmp 0 .le 5000000 "fening"))
/-- čl. 108 st. 1 tač. b: "1.200,00 KM za procijenjenu vrijednost nabavke od 50.001,00 KM do 80.000,00 KM" -/
def c108_1_b : Condition := (.and (.atom (.cmp 0 .ge 5000100 "fening")) (.atom (.cmp 0 .le 8000000 "fening")))
/-- čl. 108 st. 1 tač. c: "3.000,00 KM za procijenjenu vrijednost nabavke od 80.001,00 KM do 250.000,00 KM" -/
def c108_1_c : Condition := (.and (.atom (.cmp 0 .ge 8000100 "fening")) (.atom (.cmp 0 .le 25000000 "fening")))
/-- čl. 108 st. 1 tač. d: "5.250,00 KM za procijenjenu vrijednost nabavke od 250.001,00 KM do 400.000,00 KM" -/
def c108_1_d : Condition := (.and (.atom (.cmp 0 .ge 25000100 "fening")) (.atom (.cmp 0 .le 40000000 "fening")))
/-- čl. 108 st. 1 tač. e: "7.500,00 KM za procijenjenu vrijednost nabavke od 400.001,00 KM do 800.000,00 KM" -/
def c108_1_e : Condition := (.and (.atom (.cmp 0 .ge 40000100 "fening")) (.atom (.cmp 0 .le 80000000 "fening")))
/-- čl. 108 st. 1 tač. f: "11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM" -/
def c108_1_f : Condition := (.and (.atom (.cmp 0 .ge 80000100 "fening")) (.atom (.cmp 0 .le 900000000 "fening")))
/-- čl. 108 st. 1 tač. g: "15.000,00 KM kada je vrijednost nabavke jednaka ili veća od 9.000.000,00 KM" -/
def c108_1_g : Condition := (.atom (.cmp 0 .ge 900000000 "fening"))

def rules : List (Rule Nat) :=
  [⟨"čl. 108 st. 1 tač. a", c108_1_a, .fixed 75000⟩,
   ⟨"čl. 108 st. 1 tač. b", c108_1_b, .fixed 120000⟩,
   ⟨"čl. 108 st. 1 tač. c", c108_1_c, .fixed 300000⟩,
   ⟨"čl. 108 st. 1 tač. d", c108_1_d, .fixed 525000⟩,
   ⟨"čl. 108 st. 1 tač. e", c108_1_e, .fixed 750000⟩,
   ⟨"čl. 108 st. 1 tač. f", c108_1_f, .fixed 1125000⟩,
   ⟨"čl. 108 st. 1 tač. g", c108_1_g, .fixed 1500000⟩]

def schedule : Schedule Nat :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Nat).clash }

/-- The domain a gap is searched in: every appeal whose estimated value is known and published: st. 1 obliges every appellant to pay a fee. -/
def domain : Condition := .always

end Fening

namespace Repaired

/-! Control: repaired control: tač. g 'veća od 9.000.000,00 KM'; must come out with no overlap and no gap. -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "KM" }]

/-- čl. 108 st. 1 tač. a: "750,00 KM za procijenjenu vrijednost nabavke do 50.000,00 KM" -/
def c108_1_a : Condition := (.atom (.cmp 0 .le 50000 "KM"))
/-- čl. 108 st. 1 tač. b: "1.200,00 KM za procijenjenu vrijednost nabavke od 50.001,00 KM do 80.000,00 KM" -/
def c108_1_b : Condition := (.and (.atom (.cmp 0 .ge 50001 "KM")) (.atom (.cmp 0 .le 80000 "KM")))
/-- čl. 108 st. 1 tač. c: "3.000,00 KM za procijenjenu vrijednost nabavke od 80.001,00 KM do 250.000,00 KM" -/
def c108_1_c : Condition := (.and (.atom (.cmp 0 .ge 80001 "KM")) (.atom (.cmp 0 .le 250000 "KM")))
/-- čl. 108 st. 1 tač. d: "5.250,00 KM za procijenjenu vrijednost nabavke od 250.001,00 KM do 400.000,00 KM" -/
def c108_1_d : Condition := (.and (.atom (.cmp 0 .ge 250001 "KM")) (.atom (.cmp 0 .le 400000 "KM")))
/-- čl. 108 st. 1 tač. e: "7.500,00 KM za procijenjenu vrijednost nabavke od 400.001,00 KM do 800.000,00 KM" -/
def c108_1_e : Condition := (.and (.atom (.cmp 0 .ge 400001 "KM")) (.atom (.cmp 0 .le 800000 "KM")))
/-- čl. 108 st. 1 tač. f: "11.250,00 KM za procijenjenu vrijednost nabavke od 800.001,00 KM do 9.000.000,00 KM" -/
def c108_1_f : Condition := (.and (.atom (.cmp 0 .ge 800001 "KM")) (.atom (.cmp 0 .le 9000000 "KM")))
/-- čl. 108 st. 1 tač. g (control: tač. g read 'veća od 9.000.000,00 KM' instead of 'jednaka ili veća od'): "15.000,00 KM kada je vrijednost nabavke jednaka ili veća od 9.000.000,00 KM" -/
def c108_1_g : Condition := (.atom (.cmp 0 .gt 9000000 "KM"))

def rules : List (Rule Nat) :=
  [⟨"čl. 108 st. 1 tač. a", c108_1_a, .fixed 75000⟩,
   ⟨"čl. 108 st. 1 tač. b", c108_1_b, .fixed 120000⟩,
   ⟨"čl. 108 st. 1 tač. c", c108_1_c, .fixed 300000⟩,
   ⟨"čl. 108 st. 1 tač. d", c108_1_d, .fixed 525000⟩,
   ⟨"čl. 108 st. 1 tač. e", c108_1_e, .fixed 750000⟩,
   ⟨"čl. 108 st. 1 tač. f", c108_1_f, .fixed 1125000⟩,
   ⟨"čl. 108 st. 1 tač. g", c108_1_g, .fixed 1500000⟩]

def schedule : Schedule Nat :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Nat).clash }

/-- The domain a gap is searched in: every appeal whose estimated value is known and published: st. 1 obliges every appellant to pay a fee. -/
def domain : Condition := .always

end Repaired

/-! ## Answers -/

/-- Text: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps : checkOverlaps Text.schedule =
    .found [([9000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"),
      ([9000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 1 tač. f")] := by decide

/-- Text: every value of the domain has an outcome. -/
theorem text_gaps : checkGaps Text.schedule Text.domain = .none := by decide

theorem text_complete : Text.schedule.Complete Text.domain := Schedule.checkGaps_none text_gaps

theorem text_reach_c108_1_a : Text.c108_1_a.Holds (Logic.vecFun [0]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c108_1_a = .found [[0]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_b : Text.c108_1_b.Holds (Logic.vecFun [50001]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c108_1_b = .found [[50001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_c : Text.c108_1_c.Holds (Logic.vecFun [80001]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c108_1_c = .found [[80001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_d : Text.c108_1_d.Holds (Logic.vecFun [250001]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c108_1_d = .found [[250001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_e : Text.c108_1_e.Holds (Logic.vecFun [400001]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c108_1_e = .found [[400001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_f : Text.c108_1_f.Holds (Logic.vecFun [800001]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c108_1_f = .found [[800001]] by decide)
    (List.Mem.head _)

theorem text_reach_c108_1_g : Text.c108_1_g.Holds (Logic.vecFun [9000000]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c108_1_g = .found [[9000000]] by decide)
    (List.Mem.head _)

/-- Fening: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem fening_overlaps : checkOverlaps Fening.schedule =
    .found [([900000000], "čl. 108 st. 1 tač. f", "čl. 108 st. 1 tač. g"),
      ([900000000], "čl. 108 st. 1 tač. g", "čl. 108 st. 1 tač. f")] := by decide

/-- Fening: values of the domain with no outcome. -/
theorem fening_gaps : checkGaps Fening.schedule Fening.domain = .found [[5000001], [8000001], [25000001], [40000001], [80000001]] := by decide

theorem fening_reach_c108_1_a : Fening.c108_1_a.Holds (Logic.vecFun [0]) :=
  reachable_of_found (show checkGaps (probe Fening.measures []) Fening.c108_1_a = .found [[0]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_b : Fening.c108_1_b.Holds (Logic.vecFun [5000100]) :=
  reachable_of_found (show checkGaps (probe Fening.measures []) Fening.c108_1_b = .found [[5000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_c : Fening.c108_1_c.Holds (Logic.vecFun [8000100]) :=
  reachable_of_found (show checkGaps (probe Fening.measures []) Fening.c108_1_c = .found [[8000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_d : Fening.c108_1_d.Holds (Logic.vecFun [25000100]) :=
  reachable_of_found (show checkGaps (probe Fening.measures []) Fening.c108_1_d = .found [[25000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_e : Fening.c108_1_e.Holds (Logic.vecFun [40000100]) :=
  reachable_of_found (show checkGaps (probe Fening.measures []) Fening.c108_1_e = .found [[40000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_f : Fening.c108_1_f.Holds (Logic.vecFun [80000100]) :=
  reachable_of_found (show checkGaps (probe Fening.measures []) Fening.c108_1_f = .found [[80000100]] by decide)
    (List.Mem.head _)

theorem fening_reach_c108_1_g : Fening.c108_1_g.Holds (Logic.vecFun [900000000]) :=
  reachable_of_found (show checkGaps (probe Fening.measures []) Fening.c108_1_g = .found [[900000000]] by decide)
    (List.Mem.head _)

/-- Repaired: no two rules give different outcomes for any value. -/
theorem repaired_overlaps : checkOverlaps Repaired.schedule = .none := by decide

theorem repaired_consistent : Repaired.schedule.Consistent := Schedule.checkOverlaps_none repaired_overlaps

/-- Repaired: every value of the domain has an outcome. -/
theorem repaired_gaps : checkGaps Repaired.schedule Repaired.domain = .none := by decide

theorem repaired_complete : Repaired.schedule.Complete Repaired.domain := Schedule.checkGaps_none repaired_gaps

theorem repaired_reach_c108_1_a : Repaired.c108_1_a.Holds (Logic.vecFun [0]) :=
  reachable_of_found (show checkGaps (probe Repaired.measures []) Repaired.c108_1_a = .found [[0]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_b : Repaired.c108_1_b.Holds (Logic.vecFun [50001]) :=
  reachable_of_found (show checkGaps (probe Repaired.measures []) Repaired.c108_1_b = .found [[50001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_c : Repaired.c108_1_c.Holds (Logic.vecFun [80001]) :=
  reachable_of_found (show checkGaps (probe Repaired.measures []) Repaired.c108_1_c = .found [[80001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_d : Repaired.c108_1_d.Holds (Logic.vecFun [250001]) :=
  reachable_of_found (show checkGaps (probe Repaired.measures []) Repaired.c108_1_d = .found [[250001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_e : Repaired.c108_1_e.Holds (Logic.vecFun [400001]) :=
  reachable_of_found (show checkGaps (probe Repaired.measures []) Repaired.c108_1_e = .found [[400001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_f : Repaired.c108_1_f.Holds (Logic.vecFun [800001]) :=
  reachable_of_found (show checkGaps (probe Repaired.measures []) Repaired.c108_1_f = .found [[800001]] by decide)
    (List.Mem.head _)

theorem repaired_reach_c108_1_g : Repaired.c108_1_g.Holds (Logic.vecFun [9000001]) :=
  reachable_of_found (show checkGaps (probe Repaired.measures []) Repaired.c108_1_g = .found [[9000001]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written) -/

/-- An appeal (žalba) to the URŽ whose estimated procurement value is known and published, by that value (st. 2: from the tender documents; st. 3: of the lots appealed). -/
structure Appeal where
  /-- procijenjena vrijednost nabavke, in KM -/
  value : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Appeal`, as the grid reads them (the measures of `Text`). -/
def reading : Reading Appeal where
  measures := Text.measures
  read s _ := s.value
  build x := ⟨x 0⟩
  read_build x i hi := by
    have : i = 0 := by simp [Text.measures] at hi; omega
    subst this; rfl

abbrev N := ThresholdNorm Appeal Nat Nat (Outcomes.exact Nat) reading

/-- čl. 108 st. 1 tač. f, a duty with no exception written elsewhere. -/
def n_c108_1_f : N := plain (Outcomes.exact Nat) reading (src "čl. 108 st. 1 tač. f") Text.c108_1_f 1125000

/-- čl. 108 st. 1 tač. g, a duty with no exception written elsewhere. -/
def n_c108_1_g : N := plain (Outcomes.exact Nat) reading (src "čl. 108 st. 1 tač. g") Text.c108_1_g 1500000

theorem collide_c108_1_f_c108_1_g : Collide n_c108_1_f.norm n_c108_1_g.norm ⟨9000000⟩ :=
  (collide_iff n_c108_1_f n_c108_1_g _).2 ⟨by decide, by decide, by decide⟩

/-- Crossing conditions of one act (a situation under čl. 108 st. 1 tač. f only, one under čl. 108 st. 1 tač. g only): no
priority rule settles the collision. -/
theorem genuine_c108_1_f_c108_1_g : GenuineConflictAt n_c108_1_f.norm n_c108_1_g.norm ⟨9000000⟩ :=
  ⟨collide_c108_1_f_c108_1_g, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of_witness ⟨800001⟩ (by decide) (by decide))
    (not_moreSpecific_of_witness ⟨9000001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Discovery.Zjn108
