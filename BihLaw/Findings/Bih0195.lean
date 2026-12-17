import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0195: an invalidity pension after an injury at work with under 15 years of staž osiguranja is determined 'za staž osiguranja od 15 godina' (RS ZPIO čl. 62) and 'za staž osiguranja od 40 godina' (čl. 63)

Zakon o penzijskom i invalidskom osiguranju (RS; Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka
Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS);
not an official consolidated text, the corpus's consolidation). Čl. 61, 62 and 63 are the 134/11 text; 103/15 čl. 8
changed only čl. 60 st. 1. Formalized in MH-454.

The norms. 'Invalidska penzija se određuje na isti način kao i starosna penzija' (čl. 61): personal points are the
personal coefficient times penzijski staž (čl. 45 st. 1), at most 40 years (st. 2). 'Osiguraniku koji ima manje od 15
godina staža osiguranja invalidska penzija se određuje za staž osiguranja od 15 godina' (čl. 62). 'Osiguraniku kod koga
je invalidnost prouzrokovana povredom na radu ili profesionalnom bolešću invalidska penzija se određuje za staž
osiguranja od 40 godina' (čl. 63). The right itself after an injury at work needs no staž (čl. 60 st. 3).

Modelling choices.
* Situation: an insured person with a right to an invalidity pension (čl. 60), his staž osiguranja in whole months
  (15 years = 180 months), and whether the invalidity was caused by an injury at work or an occupational disease.
  Invalidity from mixed causes (čl. 65, one pension in parts) is left out of the type, for both norms alike.
* Conduct: the staž osiguranja, in months, for which the Fund determines the pension.
* The reading the finding rests on: 'se određuje za staž osiguranja od 15 godina' fixes the staž of the computation,
  as 'se određuje za staž osiguranja od 40 godina' does; neither says 'najmanje'. Unlike the FBiH twin (FBiH ZPIO
  čl. 61, heading '(Najniži iznos invalidske penzije)', BIH-0187), the RS act has no article headings, so nothing in
  its text marks čl. 62 as a minimum. On the floor reading (at least 15 years) the two never collide:
  `floor_reading_compatible` proves it, so the finding depends on that reading.
* No priority clause: neither article has an 'izuzetno' or 'osim ako'. The conditions cross (a short career with a
  non-work cause falls only under čl. 62, a long career with an injury at work only under čl. 63), so neither is the
  narrower; both are one act, so posterior does not apply.
-/

namespace BihLaw.Findings.Bih0195

/-- An insured person whose invalidity pension the Fund determines. -/
structure Case where
  /-- The person has the right to an invalidity pension (čl. 60). -/
  entitled : Bool
  /-- Staž osiguranja completed, in whole months. -/
  insuranceMonths : Nat
  /-- The invalidity was caused by an injury at work or an occupational disease (čl. 60 st. 3, čl. 63). -/
  workCause : Bool
  deriving Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

/-- čl. 62: "Osiguraniku koji ima manje od 15 godina staža osiguranja invalidska penzija se određuje za staž
osiguranja od 15 godina."

Conditions encoded: a right to an invalidity pension; less than 15 years (180 months) of staž osiguranja. Compliant:
the pension is determined for exactly 15 years (180 months). -/
def fifteenYears : Norm Case Nat :=
  { source := src "čl. 62"
    enacted := 20120101
    scope := fun c => c.entitled = true ∧ c.insuranceMonths < 180
    deontic := .duty fun _ m => m = 180 }

/-- čl. 63: "Osiguraniku kod koga je invalidnost prouzrokovana povredom na radu ili profesionalnom bolešću invalidska
penzija se određuje za staž osiguranja od 40 godina."

Conditions encoded: a right to an invalidity pension; invalidity caused by an injury at work or an occupational
disease. Compliant: the pension is determined for exactly 40 years (480 months). -/
def fortyYears : Norm Case Nat :=
  { source := src "čl. 63"
    enacted := 20120101
    scope := fun c => c.entitled = true ∧ c.workCause = true
    deontic := .duty fun _ m => m = 480 }

/-- Witness: a worker aged 24 with three years (36 months) of staž osiguranja loses his working capacity through an
injury at work. He has the right whatever his staž (čl. 60 st. 3). -/
def witness : Case := { entitled := true, insuranceMonths := 36, workCause := true }

/-- The same short career, invalidity from illness (the right under čl. 60 st. 4, under 35 with two years): only
čl. 62. -/
def shortIllness : Case := { witness with workCause := false }

/-- A career of 25 years and an injury at work: only čl. 63. -/
def longInjury : Case := { witness with insuranceMonths := 300 }

theorem collide : Collide fifteenYears fortyYears witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun m ⟨h₁, h₂⟩ => by rw [h₁] at h₂; exact absurd h₂ (by decide)⟩

/-- The witness in words: the worker falls under čl. 62 (under 15 years of staž osiguranja) and under čl. 63 (injury
at work). The Fund must determine his pension for 15 years under the one and for 40 years under the other; one
decision fixes one figure, so no decision honours both. The articles are of one act with no priority clause, and their
conditions cross (`shortIllness` only under čl. 62, `longInjury` only under čl. 63): no rule settles the collision. -/
theorem conflict : GenuineConflict fifteenYears fortyYears :=
  ⟨witness, collide, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (show fifteenYears.scope shortIllness from ⟨rfl, by decide⟩)
      (fun h => Bool.noConfusion h.2))
    (not_moreSpecific_of (show fortyYears.scope longInjury from ⟨rfl, rfl⟩)
      (fun h => absurd h.2 (by decide)))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 62 read as a minimum ('at least 15 years'), the reading the act's text does not state. -/
def fifteenYearsFloor : Norm Case Nat :=
  { fifteenYears with deontic := .duty fun _ m => 180 ≤ m }

/-- On the floor reading nothing collides: 40 years honours both. -/
theorem floor_reading_compatible (c : Case) : ¬ Collide fifteenYearsFloor fortyYears c :=
  fun ⟨_, _, h⟩ => h 480 ⟨show 180 ≤ 480 by decide, rfl⟩

end BihLaw.Findings.Bih0195
