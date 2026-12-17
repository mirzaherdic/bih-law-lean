import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0195, cross-check (MH-459)

Second formalization, written without reading `BihLaw.Findings.Bih0195` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the text in
`corpus/rs/zakon-o-penzijskom-i-invalidskom-osiguranju/`.

**The act.** Zakon o penzijskom i invalidskom osiguranju (Službeni glasnik Republike Srpske 134/11,
82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS),
105/24 (odluka Ustavnog suda RS); no official consolidated text, amendments applied by hand in the
corpus). čl. 61–63 are as 134/11 enacted them; čl. 60 st. 1 with 103/15 čl. 8 ("u pogledu godina života").

* čl. 62: "Osiguraniku koji ima manje od 15 godina staža osiguranja invalidska penzija se određuje za
  staž osiguranja od 15 godina."
* čl. 63: "Osiguraniku kod koga je invalidnost prouzrokovana povredom na radu ili profesionalnom
  bolešću invalidska penzija se određuje za staž osiguranja od 40 godina."
* čl. 60 (who has the right to an invalidity pension at all): st. 1 loss of working capacity caused
  "povredom van rada ili bolešću", arisen before the age conditions of čl. 41 (65 years), with "pet
  godina staža osiguranja ili deset godina penzijskog staža"; st. 2 reduced working capacity with a
  right to retraining established "poslije 58. godine života", same service; st. 3 "Osiguranik kod koga
  je gubitak sposobnosti za rad prouzrokovan povredom na radu ili profesionalnom bolešću ima pravo na
  invalidsku penziju bez obzira na dužinu penzijskog staža"; st. 4 an insured of st. 1 up to 35 years
  of age with "dvije godine staža osiguranja".
* čl. 61: "Invalidska penzija se određuje na isti način kao i starosna penzija." — the service the
  pension is determined for is the input of that computation; čl. 62 and čl. 63 each fix it.
* Definitions: čl. 22 (penzijski staž = staž osiguranja and poseban staž), čl. 23, čl. 49 st. 3
  (gubitak radne sposobnosti), st. 4 (invalidity may be caused by "povreda na radu, profesionalna
  bolest, povreda van rada i bolest"), čl. 50–53 (povreda na radu, profesionalna bolest).

**The collision.** An insured worker loses his working capacity through an injury at work after ten
years of insurance service. He has the right to an invalidity pension under čl. 60 st. 3. čl. 62
(less than 15 years of insurance service) has his pension determined for 15 years of service; čl. 63
(invalidity caused by an injury at work) for 40. The service the pension is determined for is one
number: no determination honours both.

**Readings.**

* Both articles say "se određuje za staž osiguranja od …": a fixed figure, not a floor ("najmanje",
  "ne može biti manji", the words čl. 64 and čl. 68 use for floors). Read as a floor, čl. 62 would yield
  to the higher figure of čl. 63 and there would be no conflict; the text does not say so.
* Neither article refers to the other or carves the other's cases out, and neither has a clause on
  priority (no `yields`/`overrides`). Their conditions cross: a work injury after 20 years falls only
  under čl. 63, an illness after ten years only under čl. 62. So *lex specialis* does not order them
  (`unsettled_within_act_of_incomparable`). That the legislator plainly meant the more favourable
  čl. 63 to govern work injuries is a purposive reading, not a priority rule of the text.
* Both articles determine an invalidity pension, so both are read with the right to one (čl. 60) as a
  condition (`entitled`), encoded alike in both norms. Partly work-related invalidity (čl. 65) is left
  out of the situation type (it applies to both norms alike); so are farmers (čl. 49 st. 5: their
  invalidity is only from injury outside work or illness) and voluntary insurance.
* "poslije 58. godine života" (čl. 60 st. 2) is read as from 58 years completed; it does not touch the
  witness. Service is counted in whole months (čl. 29: at most 12 months of effective service per year).
-/

namespace BihLaw.Findings.Bih0195CrossCheck

open BihLaw

/-- What caused the invalidity (čl. 49 st. 4). -/
inductive Cause where
  | workInjury
  | occupationalDisease
  | injuryOutsideWork
  | illness
  deriving Repr, DecidableEq

/-- An insured person in compulsory insurance whose invalidity pension is determined. -/
structure Situation where
  /-- invalidity established (čl. 49 st. 1) -/
  invalidity : Bool
  /-- loss of working capacity, "gubitak radne sposobnosti" (čl. 49 st. 3) -/
  lossOfCapacity : Bool
  /-- reduced working capacity with a right to retraining (čl. 49 st. 2, čl. 60 st. 2) -/
  reducedWithRetraining : Bool
  cause : Cause
  /-- age in completed years when the invalidity arose -/
  age : Nat
  /-- staž osiguranja until the invalidity arose, in months -/
  insuranceMonths : Nat
  /-- penzijski staž until the invalidity arose, in months (staž osiguranja and poseban staž, čl. 22) -/
  pensionMonths : Nat
  deriving Repr, DecidableEq

/-- The years of insurance service the invalidity pension is determined for (čl. 61, 62, 63). -/
structure Conduct where
  creditedYears : Nat
  deriving Repr, DecidableEq

def zpioSrc (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o penzijskom i invalidskom osiguranju",
    gazette := "Službeni glasnik Republike Srpske 134/11, 82/13, 96/13 (odluka Ustavnog suda RS), 103/15, 111/21, 15/22, 132/22, 43/23 (odluka Ustavnog suda RS), 105/24 (odluka Ustavnog suda RS)",
    article }

def workRelated (c : Cause) : Prop := c = .workInjury ∨ c = .occupationalDisease

/-- čl. 60: the right to an invalidity pension (st. 1, 2, 3, 4). -/
def entitled (s : Situation) : Prop :=
  s.invalidity = true ∧
  ( -- st. 1: loss of capacity from injury outside work or illness, before 65, 5 y insurance or 10 y pension service
    (s.lossOfCapacity = true ∧ ¬ workRelated s.cause ∧ s.age < 65 ∧
      (60 ≤ s.insuranceMonths ∨ 120 ≤ s.pensionMonths)) ∨
    -- st. 2: reduced capacity with retraining after 58, 5 y insurance or 10 y pension service
    (s.reducedWithRetraining = true ∧ 58 ≤ s.age ∧
      (60 ≤ s.insuranceMonths ∨ 120 ≤ s.pensionMonths)) ∨
    -- st. 3: loss of capacity from injury at work or occupational disease, whatever the service
    (s.lossOfCapacity = true ∧ workRelated s.cause) ∨
    -- st. 4: an insured of st. 1 up to 35, two years of insurance service
    (s.lossOfCapacity = true ∧ ¬ workRelated s.cause ∧ s.age < 35 ∧ 24 ≤ s.insuranceMonths))

/-- čl. 62: "Osiguraniku koji ima manje od 15 godina staža osiguranja invalidska penzija se određuje
za staž osiguranja od 15 godina." Conditions: an insured entitled to an invalidity pension (čl. 60)
with less than 15 years (180 months) of staž osiguranja. Duty: determine it for 15 years. -/
def art62 : Norm Situation Conduct :=
  { source := zpioSrc "čl. 62",
    enacted := 20120101,
    scope := fun s => entitled s ∧ s.insuranceMonths < 180,
    deontic := .duty fun _ c => c.creditedYears = 15 }

/-- čl. 63: "Osiguraniku kod koga je invalidnost prouzrokovana povredom na radu ili profesionalnom
bolešću invalidska penzija se određuje za staž osiguranja od 40 godina." Conditions: an insured
entitled to an invalidity pension (čl. 60) whose invalidity was caused by an injury at work or an
occupational disease. Duty: determine it for 40 years. -/
def art63 : Norm Situation Conduct :=
  { source := zpioSrc "čl. 63",
    enacted := 20120101,
    scope := fun s => entitled s ∧ workRelated s.cause,
    deontic := .duty fun _ c => c.creditedYears = 40 }

/-- The witness: a worker, 40 years old, loses his working capacity through an injury at work after
ten years (120 months) of insurance service. -/
def witness : Situation :=
  { invalidity := true, lossOfCapacity := true, reducedWithRetraining := false,
    cause := .workInjury, age := 40, insuranceMonths := 120, pensionMonths := 120 }

/-- An illness after ten years: only čl. 62. -/
def illnessTenYears : Situation :=
  { witness with cause := .illness }

/-- A work injury after 20 years: only čl. 63. -/
def injuryTwentyYears : Situation :=
  { witness with insuranceMonths := 240, pensionMonths := 240 }

theorem witness_entitled : entitled witness :=
  ⟨rfl, Or.inr (Or.inr (Or.inl ⟨rfl, Or.inl rfl⟩))⟩

theorem art62_applies : art62.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨witness_entitled, by decide⟩

theorem art63_applies : art63.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨witness_entitled, Or.inl rfl⟩

theorem collide : Collide art62 art63 witness :=
  ⟨art62_applies, art63_applies, fun c ⟨h1, h2⟩ => by
    simp only at h1 h2; rw [h1] at h2; cases h2⟩

/-- The conditions cross, so neither article is the more special one. -/
theorem not_specific_62_63 : ¬ MoreSpecific art62 art63 :=
  not_moreSpecific_of (t := illnessTenYears)
    ⟨⟨rfl, Or.inl ⟨rfl, by simp [workRelated, illnessTenYears, witness], by decide, Or.inl (by decide)⟩⟩,
      by decide⟩
    (fun ⟨_, h⟩ => by simp [workRelated, illnessTenYears, witness] at h)

theorem not_specific_63_62 : ¬ MoreSpecific art63 art62 :=
  not_moreSpecific_of (t := injuryTwentyYears)
    ⟨⟨rfl, Or.inr (Or.inr (Or.inl ⟨rfl, Or.inl rfl⟩))⟩, Or.inl rfl⟩
    (fun ⟨_, h⟩ => by simp [injuryTwentyYears, witness] at h)

theorem unsettled : ¬ Settled art62 art63 ∧ ¬ Settled art63 art62 :=
  unsettled_within_act_of_incomparable rfl not_specific_62_63 not_specific_63_62
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- A worker loses his working capacity through an injury at work after ten years of insurance
service; he is entitled under čl. 60 st. 3. čl. 62 (less than 15 years) has his invalidity pension
determined for 15 years of service, čl. 63 (injury at work) for 40; one figure cannot be both, and
no priority rule of the act orders the two articles. -/
theorem conflict : GenuineConflict art62 art63 :=
  ⟨witness, collide, unsettled⟩

/-- Control: with 15 years of insurance service or more, čl. 62 does not govern, so there is no
collision. -/
theorem no_collision_from_15_years (s : Situation) (h : 180 ≤ s.insuranceMonths) :
    ¬ Collide art62 art63 s := fun hc => by
  have := hc.1.1.2
  omega

end BihLaw.Findings.Bih0195CrossCheck
