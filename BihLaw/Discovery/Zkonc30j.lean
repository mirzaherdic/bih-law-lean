import BihLaw.Discovery.Core

/-!
# BihLaw.Discovery.Zkonc30j

**Generated** by `scripts/discovery/run.py` from `scripts/discovery/schedules/zkonc-rs-30j.json` (MH-355,
MH-374); do not edit by hand: change the schedule and regenerate. Every answer below is a theorem proved
by `decide`, so `lake build` fails if the stored answer is wrong.

Zakon o koncesijama RS čl. 30j st. 1–2: the correction coefficient of the hunting concession fee for the right granted, by the value of the planned investment.

* act: Zakon o koncesijama, Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21; jurisdiction `rs`, rank `law`;
  version: the corpus text of 59/13 with 16/18, 70/20 and 111/21 applied (not an official consolidated text).
* situation: A concession in hunting (oblast lovstva), by the value of the planned investment in the feasibility study (vrijednost planirane investicije iz studije opravdanosti).
* measures: vrijednost planirane investicije (KM; čl. 30j st. 1: "prema vrijednosti planirane investicije iz studije opravdanosti, a koja je minimalno 200.000 KM").
* gap domain: every hunting concession, whose planned investment st. 1 requires to be at least 200.000 KM ('a koja je minimalno 200.000 KM'); the fee for the right granted is set by the coefficient for each of them (čl. 30j st. 1: "Koncesiona naknada za ustupljeno pravo u oblasti lovstva utvrđuje se na osnovu koeficijenta korekcije prema vrijednosti planirane investicije iz studije opravdanosti, a koja je minimalno 200.000 KM.").
* reading: Measure in whole KM, as st. 2 writes its bands (499.999 KM, then 500.000 KM): counted in whole KM the two bands meet. Counted in fening the values strictly between 499.999 KM and 500.000 KM fall in neither band; like the fening holes of ZJN čl. 108 st. 1 (MH-355) that is an artefact of bands written in whole KM, not a reading the text fixes, so no fening variant is searched.
* reading: 'od X' inclusive (≥ X), 'do X' inclusive (≤ X), 'od X i više' ≥ X, as the words say.
* reading: The domain is st. 1's own floor ('minimalno 200.000 KM'): a planned investment below it is not one st. 2 has to place; the search does not decide whether such a concession may be granted.
* not modelled (unsupported): čl. 30j st. 1, "Koncesiona naknada za ustupljeno pravo u oblasti lovstva utvrđuje se na osnovu koeficijenta korekcije prema vrijednosti planirane investicije iz studije opravdanosti": the fee itself is computed from the coefficient and the investment (a product), a computed outcome; only the coefficient each band fixes is searched.
* not modelled (unsupported): čl. 30j st. 4, "Godišnja koncesiona naknada iz stava 3. ovog člana iznosi 15% od ukupne vrijednosti divljači planirane za odstrel": the fee for use is a share of another amount (the value of the game planned for culling) with no threshold condition: a computed outcome, and another fee than the one st. 2 sorts.

A grid entry is a raw collision, a `Candidate` only; it says nothing about whether the encoding
says what the articles say, and certification still needs the independent cross-check.
-/

namespace BihLaw.Discovery.Zkonc30j

open BihLaw.Threshold BihLaw.Discovery

/-- The source of a provision of the Zakon o koncesijama (Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21). -/
def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o koncesijama",
    gazette := "Službeni glasnik Republike Srpske 59/13, 16/18, 70/20, 111/21", article }

/-- The finite features the rules test (never measures). -/
structure Features where
  deriving DecidableEq, Repr

/-- no features -/
def a0 : Features := ⟨⟩

/-- Every feature assignment, with the proof that the list holds them all. -/
def assignments : BihLaw.Search.Enumeration Features :=
  ⟨[a0], fun f => by cases f; decide⟩

/-- the correction coefficient st. 2 fixes for the fee for the right granted (st. 1). -/
inductive Outcome where
  /-- 0,05 -/
  | k005
  /-- 0,02 -/
  | k002
  deriving DecidableEq, Repr

namespace Text

/-! The provisions as written. -/

def measures : List Measure := [{ name := "vrijednost planirane investicije", unit := "KM" }]

/-- čl. 30j st. 2 tač. a, its own conditions: "0,05 za vrijednost planirane investicije od 200.000 KM do 499.999 KM" -/
def c30j_2_a : FRule Features Outcome :=
  ⟨"čl. 30j st. 2 tač. a", [⟨fun _ => true, (.and (.atom (.cmp 0 .ge 200000 "KM")) (.atom (.cmp 0 .le 499999 "KM")))⟩], Outcome.k005⟩
def g30j_2_a : FRule Features Outcome := c30j_2_a
/-- čl. 30j st. 2 tač. b, its own conditions: "0,02 za vrijednosti planirane investicije od 500.000 KM i više" -/
def c30j_2_b : FRule Features Outcome :=
  ⟨"čl. 30j st. 2 tač. b", [⟨fun _ => true, (.atom (.cmp 0 .ge 500000 "KM"))⟩], Outcome.k002⟩
def g30j_2_b : FRule Features Outcome := c30j_2_b

def rules : List (FRule Features Outcome) :=
  [g30j_2_a, g30j_2_b]

def schedule : FSchedule Features Outcome :=
  { measures := measures, rules := rules, clash := (Outcomes.exact Outcome).clash }

/-- The domain a gap is searched in, for every feature assignment: every hunting concession, whose planned investment st. 1 requires to be at least 200.000 KM ('a koja je minimalno 200.000 KM'); the fee for the right granted is set by the coefficient for each of them. -/
def domain : Condition := (.atom (.cmp 0 .ge 200000 "KM"))

end Text

/-! ## Answers -/

/-- Text, a0: no two rules give different outcomes for any value. -/
theorem text_overlaps_0 : checkOverlaps (Text.schedule.at a0) = .none := by decide

/-- Text: no overlap for any feature assignment and any value. -/
theorem text_consistent : Text.schedule.Consistent :=
  FSchedule.consistent_of_none (limit := defaultLimit) assignments (by decide)

/-- Text, a0: every value of the domain has an outcome. -/
theorem text_gaps_0 : checkGaps (Text.schedule.at a0) Text.domain = .none := by decide

/-- Text: no gap on the domain for any feature assignment. -/
theorem text_complete : Text.schedule.Complete Text.domain :=
  FSchedule.complete_of_none (limit := defaultLimit) assignments (by decide)

theorem text_reach_c30j_2_a : Text.g30j_2_a.Holds a0 (Logic.vecFun [200000]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g30j_2_a.cond a0) = .found [[200000]] by decide)
    (List.Mem.head _)

theorem text_reach_c30j_2_b : Text.g30j_2_b.Holds a0 (Logic.vecFun [500000]) :=
  reachable_of_found' (show checkGaps (probe Text.measures []) (Text.g30j_2_b.cond a0) = .found [[500000]] by decide)
    (List.Mem.head _)

end BihLaw.Discovery.Zkonc30j
