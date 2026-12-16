import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zjn87

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zjn-87.json` (MH-355); do
not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved by
`decide`, so `lake build` fails if the stored answer is wrong.

ZJN čl. 87 st. 2–3: procedure for low-value purchases of goods or services.

* act: Zakon o javnim nabavkama, Službeni glasnik BiH 39/14, 59/22, 50/24; jurisdiction `state`, rank `law`;
  version: the corpus rebuild of 39/14 with 59/22 and 50/24 applied (not an official consolidated text; 50/24 rewrote čl. 108 st. 1).
* situation: A purchase of goods or services (works have the 80.000,00 KM bounds of st. 2 and are left out of the situation type, so out of both rules alike), by its estimated value and the annual estimated value of purchases of the same kind.
* measures: procijenjena vrijednost nabavke (KM; čl. 87 st. 3: "čija je procijenjena vrijednost jednaka ili manja od iznosa od 6.000,00 KM"); ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou (KM; čl. 87 st. 3: "ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije veća od 10.000,00 KM").
* no gap search: čl. 87 names no domain of values it must cover (values from 50.000,00 KM go to čl. 14), so no gap search is run.
* reading: Measures in whole KM, as written; 'manja od' strict, 'jednaka ili manja od' inclusive, 'nije jednaka ili veća od' strict, 'nije veća od' inclusive.
* reading: That the annual value includes the purchase (annual ≥ value) is a constraint between two measures, which the grid does not take: the search ranges over pairs that break it too. Every grid point used as a witness is checked against it by run.py (`constraints`).
* constraint the grid does not take (checked on every witness by `run.py`): annual ge value: the annual estimated value of purchases of the same kind includes the purchase itself (read from 'ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou'); a constraint between two measures, which the grid does not take, so every point the search uses is checked against it here.
* not modelled (unsupported): čl. 87 st. 4, "Ugovorni organ može za vrijednosti nabavke iz st. (2) i (3) ovog člana provesti jedan od postupaka iz čl. 25.-35. ovog zakona.": a permission across both paragraphs (permissions are not in the adapter, MH-369); it does not choose between st. 2 and st. 3.
* not modelled (unsupported): čl. 87 st. 2, "odnosno kada je za nabavku radova procijenjena vrijednost manja od iznosa od 80.000,00 KM": works are a category (goods or services vs works); left out of the situation type, so out of both rules alike.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zjn87

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o javnim nabavkama (Službeni glasnik BiH 39/14, 59/22, 50/24). -/
def src (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o javnim nabavkama",
    gazette := "Službeni glasnik BiH 39/14, 59/22, 50/24", article }

/-- the procedure the paragraph makes the contracting authority use. -/
inductive Outcome where
  /-- konkurentskog zahtjeva za dostavu ponuda -/
  | konkurentskiZahtjev
  /-- direktnog sporazuma -/
  | direktniSporazum
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "procijenjena vrijednost nabavke", unit := "KM" }, { name := "ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou", unit := "KM" }]

/-- čl. 87 st. 2: "Ugovorni organ provodi postupak konkurentskog zahtjeva za dostavu ponuda u slučaju da je procijenjena vrijednost nabavke robe ili usluge manja od iznosa od 50.000,00 KM, odnosno kada je za nabavku radova procijenjena vrijednost manja od iznosa od 80.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije jednaka ili veća od 50.000,00 KM za robu ili usluge" -/
def c87_2 : Condition := (.and (.atom (.cmp 0 .lt 50000 "KM")) (.atom (.cmp 1 .lt 50000 "KM")))
/-- čl. 87 st. 3: "Ugovorni organ provodi postupak direktnog sporazuma za nabavku robe, usluga ili radova čija je procijenjena vrijednost jednaka ili manja od iznosa od 6.000,00 KM, pri čemu ni ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou nije veća od 10.000,00 KM." -/
def c87_3 : Condition := (.and (.atom (.cmp 0 .le 6000 "KM")) (.atom (.cmp 1 .le 10000 "KM")))

def rules : List (Rule Outcome) :=
  [⟨"čl. 87 st. 2", c87_2, .fixed Outcome.konkurentskiZahtjev⟩,
   ⟨"čl. 87 st. 3", c87_3, .fixed Outcome.direktniSporazum⟩]

def schedule : Schedule Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

end Text

/-! ## Answers -/

/-- Text: raw collisions (grid point, the two rules, each pair in both orders). -/
theorem text_overlaps : checkOverlaps Text.schedule =
    .found [([0, 0], "čl. 87 st. 2", "čl. 87 st. 3"),
      ([0, 0], "čl. 87 st. 3", "čl. 87 st. 2")] := by decide

theorem text_reach_c87_2 : Text.c87_2.Holds (Logic.vecFun [0, 0]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c87_2 = .found [[0, 0]] by decide)
    (List.Mem.head _)

theorem text_reach_c87_3 : Text.c87_3.Holds (Logic.vecFun [0, 0]) :=
  reachable_of_found (show checkGaps (probe Text.measures []) Text.c87_3 = .found [[0, 0]] by decide)
    (List.Mem.head _)

/-! ## Priority layer on the BiH norms (the provisions as written) -/

/-- A purchase of goods or services (works have the 80.000,00 KM bounds of st. 2 and are left out of the situation type, so out of both rules alike), by its estimated value and the annual estimated value of purchases of the same kind. -/
structure Purchase where
  /-- procijenjena vrijednost nabavke, in KM -/
  value : Nat
  /-- ukupna procijenjena vrijednost istovrsnih nabavki na godišnjem nivou, in KM -/
  annual : Nat
  deriving DecidableEq, Repr

/-- The measures of a `Purchase`, as the grid reads them (the measures of `Text`). -/
def reading : Reading Purchase where
  measures := Text.measures
  read s i := if i = 0 then s.value else s.annual
  build x := ⟨x 0, x 1⟩
  read_build x i hi := by
    have : i = 0 ∨ i = 1 := by simp [Text.measures] at hi; omega
    rcases this with rfl | rfl <;> rfl

abbrev N := ThresholdNorm Purchase Outcome Outcome (Outcomes.exact Outcome) reading

/-- čl. 87 st. 2, a duty with no exception written elsewhere. -/
def n_c87_2 : N := plain (Outcomes.exact Outcome) reading (src "čl. 87 st. 2") Text.c87_2 Outcome.konkurentskiZahtjev

/-- čl. 87 st. 3, a duty with no exception written elsewhere. -/
def n_c87_3 : N := plain (Outcomes.exact Outcome) reading (src "čl. 87 st. 3") Text.c87_3 Outcome.direktniSporazum

theorem collide_c87_2_c87_3 : Collide n_c87_2.norm n_c87_3.norm ⟨0, 0⟩ :=
  (collide_iff n_c87_2 n_c87_3 _).2 ⟨by decide, by decide, by decide⟩

/-- čl. 87 st. 3 is strictly narrower than čl. 87 st. 2 (one act and rank): settled by *lex specialis*. -/
theorem settled_c87_2_c87_3 : Settled n_c87_3.norm n_c87_2.norm :=
  settled_specialis_within_act rfl rfl rfl
    (moreSpecific_of_grid (implies_of_none (show checkGaps (probe Text.measures [Text.c87_2]) Text.c87_3 = .none by decide))
      ⟨0, 10001⟩ (by decide) (by decide))
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem not_genuine_c87_2_c87_3 : ¬ GenuineConflict n_c87_2.norm n_c87_3.norm :=
  BihLaw.Search.not_genuineConflict_of_settled (.inr settled_c87_2_c87_3)

end BihLaw.Discovery.Zjn87
