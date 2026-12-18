import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0505, cross-check (MH-566)

Second formalization, written without reading `BihLaw.Findings.Bih0505` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-566 and the texts in
`corpus/state/zakon-o-akcizama-u-bosni-i-hercegovini/` (the Parliamentary Assembly's unofficial consolidation,
August 2022: 49/09, 49/14, 60/14, 91/17, 50/22) and `corpus/state/pravilnik-o-primjeni-zakona-o-akcizama-u-bosni-i-hercegovini/`
(50/09 with the eight amending rulebooks applied by the project).

**The texts.**

* Zakon o akcizama u BiH čl. 32: st. 1 the taxpayers must colour heating oil red with a marker before putting it on
  the market or importing it; st. 2 "Na lož-ulje koje je prometovano a nije obojeno crvenom bojom u skladu sa
  stavom (1) ovog člana bit će naplaćena akciza u iznosu od 0,45 KM po litru i za njega se ne može ostvariti
  povrat."; st. 4 where heating oil is found used as motor fuel "akciza će biti obračunata i naplaćena od vlasnika
  predmetnog sredstva u iznosu od 0,45 KM po litru, na količinu koja odgovara zapremini rezervoara uvećanoj za deset
  puta."
* čl. 37: st. 1 "Ako se pri kontroli prometa utvrdi da se promet lož-ulja vrši suprotno odredbama čl. 32. i 33. ovog
  zakona, obračunat će se putarina iz člana 35. stav (2) ovog zakona."; st. 2 the same putarina for heating oil used
  as motor fuel, from the owner, on the tank volume times ten. čl. 35 st. 2: "a) 0,15 KM po litru proizvoda … za
  puteve i b) 0,25 KM po litru proizvoda … za izgradnju autoputeva i za izgradnju i rekonstrukciju drugih puteva".
* čl. 5 tač. d: heating oil is "lož-ulje ekstra lako i lako specijalno (EL i LS)", the Pravilnik's "ulje za
  loženje" (its čl. 53 cites čl. 32 st. 1 of the law for the colouring). čl. 43: the Governing Board adopts the
  Pravilnik "o primjeni ovog zakona"; no article of the law lets the Pravilnik set other amounts.
* Pravilnik o primjeni Zakona o akcizama čl. 54: st. 1 heating oil put on the market not coloured under its čl. 53:
  "naplatit će se od poreznog obveznika akciza u iznosu od 0,30 KM po litru i putarina u iznosu od 0,15 KM po litru za
  puteve i 0,10 KM za izgradnju autoputeva"; st. 2 heating oil used as motor fuel: "akcize u iznosu od 0,30 KM po
  litru, na količinu koja se dobije kada se utvrđena zapremina rezervoara uveća za deset puta, … Pored akcize … i
  putarina u iznosu od 0,15 KM po litru za puteve i 0,10 KM za izgradnju autoputeva."

**Reading.** Each text fixes, for the two cases, what the UIO charges per litre (excise, putarina for roads, the
second putarina) and on which quantity. The two agree on the cases and the quantity and differ on the excise
(0,45 against 0,30 KM) and on the second putarina (0,25 against 0,10 KM). Each difference alone is a clash; the
norms below fix all four values together, as each article states them.

**The witness.** 1.000 litres of heating oil traded without the red colour: the law charges excise 450 KM and
putarina 150 + 250 KM; the Pravilnik excise 300 KM and putarina 150 + 100 KM. The motor-fuel case collides the
same way (`conflict_motorFuel`).
-/

namespace BihLaw.Findings.Bih0505CrossCheck

open BihLaw

/-- The two cases both texts regulate. -/
inductive Case where
  /-- heating oil put on the market without the red colour (law čl. 32 st. 2, čl. 37 st. 1; Pravilnik čl. 54 st. 1) -/
  | tradedUncoloured
  /-- heating oil found used as motor fuel (law čl. 32 st. 4, čl. 37 st. 2; Pravilnik čl. 54 st. 2) -/
  | motorFuel
  /-- anything else -/
  | other
  deriving DecidableEq

/-- A finding of the control. Quantities in litres. -/
structure Situation where
  /-- the product is heating oil EL or LS (law čl. 5 tač. d) -/
  heatingOil : Bool
  case : Case
  /-- the quantity traded (first case) -/
  quantityTraded : Nat
  /-- the tank's volume (second case) -/
  tankVolume : Nat

/-- What the UIO charges: amounts per litre in fening, and the quantity charged on. -/
structure Conduct where
  excise : Nat
  tollRoads : Nat
  tollSecond : Nat
  quantity : Nat

/-- The quantity both texts name: the quantity traded, or ten times the tank's volume. -/
def base (s : Situation) : Nat :=
  match s.case with
  | .motorFuel => 10 * s.tankVolume
  | _ => s.quantityTraded

def Covered (s : Situation) : Prop :=
  s.heatingOil = true ∧ (s.case = .tradedUncoloured ∨ s.case = .motorFuel)

def zakon (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 49/09, 49/14, 60/14, 91/17, 50/22", article }

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o primjeni Zakona o akcizama u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 50/09, 80/11, 48/12, 74/14, 85/17, 4/18, 3/21, 62/21, 85/22", article }

/-- Charging `e`, `r`, `t` fening per litre on the quantity of the case. -/
def Charges (e r t : Nat) (s : Situation) (c : Conduct) : Prop :=
  c.excise = e ∧ c.tollRoads = r ∧ c.tollSecond = t ∧ c.quantity = base s

/-- Law čl. 32 st. 2 and 4 (excise "u iznosu od 0,45 KM po litru"), čl. 37 st. 1 and 2 with čl. 35 st. 2 (putarina
0,15 KM "za puteve" and 0,25 KM "za izgradnju autoputeva i za izgradnju i rekonstrukciju drugih puteva").
Conditions: heating oil; traded uncoloured or used as motor fuel. -/
def lawCharge : Duty Situation Conduct :=
  { source := zakon "čl. 32 st. 2"
    applies := Covered
    compliant := Charges 45 15 25 }

/-- Pravilnik čl. 54 st. 1 and 2: excise "u iznosu od 0,30 KM po litru", putarina "0,15 KM po litru za puteve i
0,10 KM za izgradnju autoputeva". Same conditions. -/
def bylawCharge : Duty Situation Conduct :=
  { source := pravilnik "čl. 54 st. 1"
    applies := Covered
    compliant := Charges 30 15 10 }

def a : Norm Situation Conduct := lawCharge.toNorm
def b : Norm Situation Conduct := bylawCharge.toNorm

/-- No conduct meets both, in any situation: the excise differs. -/
theorem clash (s : Situation) : ∀ c, ¬ (Charges 45 15 25 s c ∧ Charges 30 15 10 s c) := by
  intro c ⟨⟨h1, _⟩, ⟨h2, _⟩⟩
  rw [h1] at h2
  exact absurd h2 (by decide)

/-- The putarina alone clashes too: 0,25 against 0,10 KM. -/
theorem clash_toll (s : Situation) : ∀ c, ¬ (Charges 45 15 25 s c ∧ Charges 45 15 10 s c) := by
  intro c ⟨⟨_, _, h1, _⟩, ⟨_, _, h2, _⟩⟩
  rw [h1] at h2
  exact absurd h2 (by decide)

/-- 1.000 litres traded uncoloured. -/
def witness : Situation :=
  { heatingOil := true, case := .tradedUncoloured, quantityTraded := 1000, tankVolume := 0 }

/-- A vehicle with a 60-litre tank found running on heating oil. -/
def witnessFuel : Situation :=
  { heatingOil := true, case := .motorFuel, quantityTraded := 0, tankVolume := 60 }

theorem rank_ne : a.source.rank ≠ b.source.rank := by decide

/-- A law against its bylaw, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict a b := by
  have hd : DutyConflict lawCharge bylawCharge :=
    ⟨witness, ⟨rfl, Or.inl rfl⟩, ⟨rfl, Or.inl rfl⟩, clash witness⟩
  obtain ⟨s, hc⟩ := (dutyConflict_iff _ _).mp hd
  exact ⟨s, hc, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

theorem conflict_motorFuel : GenuineConflictAt a b witnessFuel :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr rfl⟩,
    clash witnessFuel⟩, unsettled_of_rank_ne rank_ne (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0505CrossCheck
