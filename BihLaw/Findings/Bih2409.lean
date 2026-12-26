import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Patterns.Numeric

/-!
# BIH-2409: pay of an USK police officer on a post of the next higher rank (USK čl. 64a st. 1, 3) vs coefficients tied to the rank held (FBiH čl. 31 st. 2): no conflict, the officer's own pay and a difference honour both

Rejected in MH-1819.

Zakon o policijskim službenicima Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst; "USK"):
* čl. 64a st. 1: 'Direktor Uprave policije može … policijskog službenika sa nižim činom rješenjem privremeno rasporediti na upražnjeno
  mjesto neposredno višeg čina, …, najduže šest mjeseci u toku godine dana. Policijskom službeniku za obavljanje navedenih poslova pripada
  plaća radnog mjesta neposredno višeg čina.' St. 2: only when no officer of the needed rank is there.
* čl. 64a st. 3: an officer authorised to do, 'pored svojih poslova', also 'poslove radnog mjesta neposredno višeg … čina, najviše do tri
  mjeseca neprekidno u toku godine dana'; the same sentence on pay.
* čl. 84 st. 2: 'Plaća policijskog službenika veže se uz njegov čin.' čl. 85 st. 2: 'svakom činu pripisuje koeficijent'. čl. 86: basic
  salary, base times 'koeficijent čina', and the increase for years of service. čl. 87 and 90: additions counted on the basic salary.

Odluka o utvrđivanju platnih razreda i koeficijenata činova za policijske službenike (Službeni glasnik Unsko-sanskog kantona 13/24),
čl. II: the ten coefficients, 6,95 to 2,70.

Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10; "FBiH"):
* čl. 31 st. 2: 'Koeficijenti i platni razredi iz stava 1. ovog člana vezuju se za čin koji ima policijski službenik.' Read, as in the
  certified BIH-1271 and BIH-1434, as naming the rank whose coefficient the officer gets: the rank held.
* čl. 7 st. 1: 'Plaća policijskog službenika veže se uz njegov čin.'

**Why 'pripada plaća radnog mjesta' is met by the own pay and a difference.**
* The sentence says what the officer gets ('pripada'), an amount. It does not name the basic salary, the base or the coefficient, and
  gives no order how the amount is made up. The laws of the certified twins do: K10 čl. 6 st. 6 orders the base multiplied 'sa
  koeficijentom propisanim za čin i radno mjesto na koje je policijski službenik privremeno raspoređen' (BIH-1434).
* The canton's own law ties pay to the officer's own rank (čl. 84 st. 2), and an officer under čl. 64a keeps the rank held. Paying the own
  salary and the difference keeps čl. 84 st. 2 whole.
* The difference is no 'dodatak' of čl. 87 or 88 that would need its own basis: čl. 64a is the provision that gives it. The federal
  law forbids no such sum: čl. 31 st. 2 is about the coefficient, and the laws that name a 'razlika plaće' (Sarajevo čl. 76 st. 4,
  Bosansko-podrinjski čl. 71 st. 5) were read as compatible with it (MH-983, MH-1485).

Modelling choices.
* Conduct: the rank by whose coefficient the canton calculates the officer's salary, and the difference it pays beside it.
* The cantonal norm asks for the **full** pay of the post: the basic salary with the increase for years of service and every addition
  counted on it. It is not weakened to the basic salary. Amounts are exact, in 1/10.000.000 of a fening: no rounding.
* `collide_if_coefficient_ordered` shows what the rejection rests on: were čl. 64a to order the coefficient of the post, the two would
  collide for every such officer, as in the twins.
-/

namespace BihLaw.Findings.Bih2409

open BihLaw BihLaw.Patterns

/-- The ten ranks of USK čl. 69 st. 3, lowest first. -/
inductive PoliceRank where
  | policajac
  | starijiPolicajac
  | narednik
  | starijiNarednik
  | mladjiInspektor
  | inspektor
  | visiInspektor
  | samostalniInspektor
  | glavniInspektor
  | generalniInspektor
  deriving DecidableEq, Repr

/-- The order of the ranks (USK čl. 69 st. 3). -/
def PoliceRank.level : PoliceRank → Nat
  | .policajac => 1
  | .starijiPolicajac => 2
  | .narednik => 3
  | .starijiNarednik => 4
  | .mladjiInspektor => 5
  | .inspektor => 6
  | .visiInspektor => 7
  | .samostalniInspektor => 8
  | .glavniInspektor => 9
  | .generalniInspektor => 10

/-- The coefficients of the Odluka 13/24 čl. II, in hundredths. -/
def PoliceRank.coefficient : PoliceRank → Nat
  | .policajac => 270
  | .starijiPolicajac => 290
  | .narednik => 310
  | .starijiNarednik => 330
  | .mladjiInspektor => 360
  | .inspektor => 400
  | .visiInspektor => 430
  | .samostalniInspektor => 490
  | .glavniInspektor => 590
  | .generalniInspektor => 695

/-- On what ground the officer does the work of the post. -/
inductive Ground where
  /-- čl. 64a st. 1: 'rješenjem privremeno rasporediti na upražnjeno mjesto' -/
  | assigned
  /-- čl. 64a st. 3: 'rješenjem ovlastiti da pored svojih poslova, obavlja i poslove …' -/
  | authorised
  /-- none of the two: the officer's own post -/
  | ownPost
  deriving DecidableEq, Repr

/-- One month of an USK police officer's work. -/
structure Officer where
  /-- 'čin koji ima policijski službenik' -/
  holds : PoliceRank
  /-- the rank of the post whose work is done -/
  post : PoliceRank
  ground : Ground
  /-- the post is vacant ('upražnjeno mjesto', st. 1) -/
  vacant : Bool
  /-- no officer of the needed rank is in the unit (st. 2) -/
  noneOfRank : Bool
  /-- how long the assignment or authorisation lasts within the year, in months -/
  months : Nat
  /-- the common base in fening (čl. 85 st. 1) -/
  base : Nat
  /-- the increase for years of service, in thousandths (čl. 86 tač. b) -/
  seniority : Nat
  /-- the additions counted on the basic salary, in hundredths (čl. 87, 90) -/
  additions : Nat
  deriving Repr

/-- The full pay of a rank for this officer's month, in 1/10.000.000 of a fening. -/
def payOf (o : Officer) (r : PoliceRank) : Nat := o.base * r.coefficient * (1000 + o.seniority) * (100 + o.additions)

/-- How the canton pays the officer. -/
structure Payment where
  /-- the rank by whose coefficient the salary is calculated -/
  coefficientOf : PoliceRank
  /-- the sum paid beside the salary for the work of the post ('razlika plaće') -/
  difference : Nat
  deriving Repr

/-- What the officer receives. -/
def Payment.total (o : Officer) (p : Payment) : Nat := payOf o p.coefficientOf + p.difference

/-- USK čl. 64a st. 1 and 3 (quoted above): the officer gets the pay of the post of the next higher rank.

Conditions encoded: the work of a post of the next higher rank, and either a temporary assignment to a vacant post, with no officer of
the rank there, for at most six months in a year (st. 1, 2), or an authorisation for at most three months (st. 3). -/
def cantonal : Norm Officer Payment :=
  { source := { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o policijskim službenicima Unsko-sanskog kantona",
                gazette := "Službeni glasnik Unsko-sanskog kantona 27/24 – prečišćeni tekst", article := "čl. 64a st. 1, 3" }
    enacted := 20240316
    scope := fun o => o.post.level = o.holds.level + 1 ∧
      ((o.ground = .assigned ∧ o.vacant = true ∧ o.noneOfRank = true ∧ o.months ≤ 6) ∨ (o.ground = .authorised ∧ o.months ≤ 3))
    deontic := .duty fun o p => p.total o = payOf o o.post }

/-- FBiH čl. 31 st. 2 (quoted above): the coefficient is that of the rank the officer holds.

Conditions encoded: a police officer of a cantonal ministry (the situation type). -/
def federal : Norm Officer Payment :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 45/10", article := "čl. 31 st. 2" }
    enacted := 20100730
    scope := fun _ => True
    deontic := .duty fun o p => p.coefficientOf = o.holds }

/-- A higher rank has a higher coefficient. -/
theorem coefficient_strict (a b : PoliceRank) (h : a.level < b.level) : a.coefficient < b.coefficient := by
  revert h
  cases a <;> cases b <;> decide

/-- The pay of a higher rank is never lower: there is always a difference to pay, or none is needed. -/
theorem payOf_mono (o : Officer) (a b : PoliceRank) (h : a.level < b.level) : payOf o a ≤ payOf o b :=
  Nat.mul_le_mul_right _ (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left _ (Nat.le_of_lt (coefficient_strict a b h))))

/-- For every officer the canton can honour both: it calculates the salary by the rank held and pays the difference to the pay of the
post. -/
theorem compatible (o : Officer) : ¬ Collide cantonal federal o := by
  intro ⟨⟨⟨hr, _⟩, _⟩, _, h⟩
  have hle : payOf o o.holds ≤ payOf o o.post := payOf_mono o _ _ (by omega)
  exact h ⟨o.holds, payOf o o.post - payOf o o.holds⟩
    ⟨show payOf o o.holds + (payOf o o.post - payOf o o.holds) = payOf o o.post by omega, rfl⟩

/-- So the two norms are in no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict cantonal federal := not_genuine_of_no_collide compatible

/-- The case is real, not empty: an inspektor assigned for three months to a vacant post of a viši inspektor falls under both norms. -/
def example_ : Officer :=
  { holds := .inspektor, post := .visiInspektor, ground := .assigned, vacant := true, noneOfRank := true, months := 3, base := 50000,
    seniority := 50, additions := 35 }

theorem both_apply : cantonal.applies example_ ∧ federal.applies example_ :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨by decide, Or.inl (by decide)⟩, Norm.applies_of_no_exceptions rfl trivial⟩

/-- The reading not taken: čl. 64a as ordering the salary to be calculated with the coefficient of the post's rank. -/
def cantonalByCoefficient : Norm Officer Payment :=
  { cantonal with deontic := .duty fun o p => p.coefficientOf = o.post }

/-- On that reading they would collide for every officer under čl. 64a. The rejection rests on the text not naming the coefficient. -/
theorem collide_if_coefficient_ordered (o : Officer) (h : cantonal.scope o) : Collide cantonalByCoefficient federal o := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro p ⟨h₁, h₂⟩
  have e : o.post = o.holds := Eq.trans (Eq.symm h₁) h₂
  have hr := h.1
  rw [e] at hr
  omega

end BihLaw.Findings.Bih2409
