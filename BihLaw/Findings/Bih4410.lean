import BihLaw.Patterns.Numeric

/-!
# BIH-4410: the raised child allowance in Kanton Sarajevo: 92.40 KM (instruction on amounts) vs 89.60 KM (law)

Formalized in MH-3756.

Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KSS; 38/14 to 13/25) čl. 136:
* st. 1: the allowance whatever the income for a child without a parent and a family with a listed ground (disability of at least 90 %, …); st. 2: for a family
  with three or more children;
* st. 3: 'Iznos dodatka na djecu, za djecu, odnosno porodicu utvrđuje Kantonalno ministarstvo i ne može biti manji od 7 % prosječne plaće.'
* st. 4: 'Iznos dodatka na djecu, za djecu, odnosno porodicu iz stava 1. ovog člana se uvećava za 50% iznosa dodatka na djecu za svako dijete.'
* st. 5: 'Iznos dodatka na djecu, za djecu, odnosno porodicu iz stava 2. ovog člana se uvećava za 10% iznosa dodatka na djecu za svako dijete'

Instrukcija o iznosima novčanih davanja (20/26) čl. 4 st. 1: a) 56,00 KM (st. 3), b) 84,00 KM (st. 4), c) 61,60 KM (st. 5),
d) 'Iznos uvećanog dodatka na djecu (član 136. st. (4) i (5) Zakona) 92,40 KM'.

**What the 10 % is taken of.** Taken: of the 'iznos dodatka na djecu' of st. 3, for both raises (`Base.basic`): st. 4 and 5 use the same words as st. 3, and neither
refers to the other; 56 + 28 + 5.60 = 89.60. The instruction takes it of the amount already raised, 56 × 1.5 × 1.1 = 92.40; on that reading of st. 5
(`Base.raised`) nothing collides (`no_collision_if_compounded`). For it: 'iznos dodatka … za porodicu iz stava 2' may be what that family already has.
The text has no word that excludes it, so this is a reading.

**May the Ministry give more?** St. 3 lets it set the basic amount and gives only a minimum. It set 56 KM (item a) and cites st. 4 and 5 for item d, whose shares are
fixed; read as leaving the raised amount open upwards, the law would be met (`no_collision_if_minimum`).

**Priority.** The law stands over the instruction: `unsettled_of_rank_ne`.
-/

namespace BihLaw.Findings.Bih4410

open BihLaw BihLaw.Patterns

/-- A child of a family that has the allowance under KSS čl. 132 and 136, in 2026. -/
structure Case where
  /-- a ground of čl. 136 st. 1 -/
  listedGround : Bool
  /-- children in the family -/
  children : Nat
  deriving Repr

inductive Base where
  | basic
  | raised
  deriving DecidableEq, Repr

def lawSrc : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := "čl. 136 st. 4, 5" }

def instructionSrc : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Instrukcija o iznosima novčanih davanja po Zakonu o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 20/26", article := "čl. 4 st. 1 tač. d" }

/-- The basic amount the Ministry set for 2026, 7 % of 800 KM, in fening. -/
def basic : Nat := 80000 * 7 / 100

/-- The amount after st. 4, where a ground of st. 1 is met. -/
def afterSt4 (s : Case) : Nat := basic + (if s.listedGround then basic * 50 / 100 else 0)

/-- The amount after st. 4 and 5, by what the 10 % is taken of. -/
def lawful (b : Base) (s : Case) : Nat :=
  afterSt4 s + (if 3 ≤ s.children then (match b with | .basic => basic | .raised => afterSt4 s) * 10 / 100 else 0)

/-- KSS čl. 136 st. 4 and 5 (quoted above) for a child whose family meets st. 1 or 2. Compliant: the basic amount with each raise whose condition is met. -/
def raises (b : Base) : Norm Case (Qty .fening) :=
  { source := lawSrc
    scope := fun s => s.listedGround = true ∨ 3 ≤ s.children
    deontic := exactly fun s => ⟨lawful b s⟩ }

/-- Instruction čl. 4 st. 1 item d (quoted above). Conditions encoded: st. 4 and st. 5 both met. -/
def fixedAmount : Norm Case (Qty .fening) :=
  { source := instructionSrc
    scope := fun s => s.listedGround = true ∧ 3 ≤ s.children
    deontic := exactly fun _ => km 92 40 }

/-- Three children, one with a disability of 90 %. -/
def witness : Case := { listedGround := true, children := 3 }

/-- The witness in words: a family with three children, one of them with an established disability of 90 %. By the law each child has 56 + 28 + 5.60 =
89.60 KM; the instruction gives 92.40 KM. -/
theorem conflict : GenuineConflict fixedAmount (raises .basic) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Nat.le_refl 3⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl),
      clash_exactly (Qty.ne_of_val_ne (by decide))⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

theorem lawful_both (b : Base) (s : Case) (h₁ : s.listedGround = true) (h₂ : 3 ≤ s.children) :
    lawful b s = match b with | .basic => 8960 | .raised => 9240 := by
  unfold lawful afterSt4
  rw [if_pos h₁, if_pos h₂]
  cases b <;> decide

/-- Control, the reading not taken: with the 10 % taken of the amount already raised, the law gives 92.40 KM too. -/
theorem no_collision_if_compounded (s : Case) : ¬ Collide fixedAmount (raises .raised) s := by
  intro ⟨⟨⟨h₁, h₂⟩, _⟩, _, h⟩
  refine h (km 92 40) ⟨rfl, ?_⟩
  exact Qty.ext_iff'.2 (lawful_both .raised s h₁ h₂).symm

/-- Control, the reading not taken: if the law's raised amount were only a minimum, the instruction's would honour it. -/
theorem no_collision_if_minimum (s : Case) :
    ¬ Collide fixedAmount { raises .basic with deontic := atLeast fun s => ⟨lawful .basic s⟩ } s := by
  intro ⟨⟨⟨h₁, h₂⟩, _⟩, _, h⟩
  refine h (km 92 40) ⟨rfl, ?_⟩
  exact Nat.le_trans (Nat.le_of_eq (lawful_both .basic s h₁ h₂)) (by decide)

end BihLaw.Findings.Bih4410
