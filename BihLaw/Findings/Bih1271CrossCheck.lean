import BihLaw.Defeasible

/-!
# BIH-1271, cross-check (MH-1272)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts: Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona
(Službene novine Tuzlanskog kantona 16/22, 8/26), čl. 1–14, 19, 30–38; Zakon o plaćama i naknadama policijskih službenika
Federacije Bosne i Hercegovine (Službene novine Federacije BiH 45/10), čl. 1–41; Zakon o policijskim službenicima
Tuzlanskog kantona (Službene novine Tuzlanskog kantona 7/22, 17/23, 10/26), čl. 70–73, 75, 91.

**Claim.** A police officer of Tuzlanski kanton temporarily assigned to a post of a higher rank is paid by the coefficient
of that higher rank; the federal law ties the coefficients of cantonal police officers to the rank the officer holds.

## Readings

* *The officer keeps the lower rank.* The assignment gives no promotion (cantonal Zakon o policijskim službenicima čl. 73
  st. 5: 'задржава свој чин'), so 'čin koji ima policijski službenik' is the lower one throughout the assignment.
* *Federal čl. 31 st. 2* speaks of the 'koeficijenti i platni razredi iz stava 1', those the cantonal rules set for
  officers of the cantonal ministries. It binds what the cantonal law may provide, has no exception for a temporary
  assignment, and matches čl. 7 st. 1 ('veže se uz njegov čin'), with which st. 1 asks the cantonal rules to agree.
* *Other federal rules on a temporary post* do not carve one out: čl. 17 gives a transferred officer the basic salary of
  čl. 6 st. 1 and separate allowances. A canton could pay for the higher post by a supplement; čl. 8 st. 6 changes the
  coefficient instead.
* *'Prema radnom mjestu i odgovarajućem platnom razredu'* (federal čl. 6 st. 2) does not help the higher coefficient: the
  pay grade is tied to the rank (čl. 9), and čl. 31 st. 2 says whose rank, the officer's.
-/

namespace BihLaw.Findings.Bih1271CrossCheck

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 16/22, 8/26", article }

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 45/10", article }

/-- The ranks of cantonal čl. 10. -/
inductive Cin where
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

/-- Coefficients in hundredths, cantonal čl. 10 (the federal čl. 9 has the same figures for these ranks). -/
def Cin.koeficijent : Cin → Nat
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

/-- `c` is a higher rank than `d`; the coefficients follow the order of the ranks. -/
def Cin.Visi (c d : Cin) : Prop := d.koeficijent < c.koeficijent

/-- One police officer in one month of pay. -/
structure Slucaj where
  /-- Police officer of the Uprava policije of the canton's Ministry of Interior (cantonal čl. 1, 2 tač. a; federal
  čl. 31 st. 1). -/
  sluzbenikMUPaTK : Bool
  /-- 'Čin koji ima policijski službenik'. -/
  cin : Cin
  /-- The rank prescribed for the post the officer works on. -/
  cinRadnogMjesta : Cin
  /-- 'Privremeno raspoređen' on that post. -/
  privremenoRasporedjen : Bool

/-- Cantonal čl. 8 st. 6: "Izuzetno, ukoliko je policijski službenik privremeno raspoređen na radno mjesto za koje je propisan
viši čin od onog koji policijski službenik ima, osnovna plaća tog policijskog službenika, za taj period se određuje tako što
se osnovica … pomnoži sa koeficijentom propisanim za čin i radno mjesto na koje je policijski službenik privremeno
raspoređen." The conduct is the coefficient (in hundredths) the basic salary is set with. -/
def koeficijentVisegCina : Norm Slucaj Nat :=
  { source := tk "čl. 8 st. 6", enacted := 20220916,
    scope := fun s => s.sluzbenikMUPaTK = true ∧ s.privremenoRasporedjen = true ∧ s.cinRadnogMjesta.Visi s.cin,
    deontic := .duty fun s k => k = s.cinRadnogMjesta.koeficijent }

/-- Federal čl. 31 st. 2: "Koeficijenti i platni razredi iz stava 1. ovog člana vezuju se za čin koji ima policijski
službenik." St. 1: they are those of "policijskih službenika u kantonalnim ministarstvima unutrašnjih poslova", set by a
cantonal rule in agreement with čl. 7, whose st. 1 says: "Plaća policijskog službenika veže se uz njegov čin." -/
def koeficijentSvogCina : Norm Slucaj Nat :=
  { source := fbih "čl. 31 st. 2", enacted := 20100730,
    scope := fun s => s.sluzbenikMUPaTK = true,
    deontic := .duty fun s k => k = s.cin.koeficijent }

/-- A 'narednik' temporarily assigned to a post for a 'stariji narednik', the next higher rank. -/
def witness : Slucaj :=
  { sluzbenikMUPaTK := true, cin := .narednik, cinRadnogMjesta := .starijiNarednik, privremenoRasporedjen := true }

theorem unsettled : ¬ Settled koeficijentVisegCina koeficijentSvogCina ∧ ¬ Settled koeficijentSvogCina koeficijentVisegCina :=
  unsettled_of_order_ne (by simp [koeficijentVisegCina, koeficijentSvogCina, tk, fbih]) (fun h => h) (fun h => h)

/-- The two rules collide on every officer the cantonal exception reaches. -/
theorem sukob_uvijek (s : Slucaj) (h : koeficijentVisegCina.scope s) :
    GenuineConflictAt koeficijentVisegCina koeficijentSvogCina s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.1, ?_⟩, unsettled⟩
  intro k ⟨h₁, h₂⟩
  have h₁ : k = s.cinRadnogMjesta.koeficijent := h₁
  have h₂ : k = s.cin.koeficijent := h₂
  have h₃ : s.cin.koeficijent < s.cinRadnogMjesta.koeficijent := h.2.2
  omega

/-- In `witness` the cantonal law sets the basic salary with 3.30, the coefficient of the post's rank; the federal law ties
the coefficient to the rank the officer holds, 3.10. -/
theorem conflict : GenuineConflict koeficijentVisegCina koeficijentSvogCina :=
  ⟨witness, sukob_uvijek witness ⟨rfl, rfl, by simp [Cin.Visi, Cin.koeficijent, witness]⟩⟩

/-- Control: without a temporary assignment to a higher post the cantonal exception is silent and nothing collides. -/
theorem bez_rasporeda_bez_sukoba (s : Slucaj) (h : s.privremenoRasporedjen = false) :
    ¬ Collide koeficijentVisegCina koeficijentSvogCina s := by
  intro ⟨⟨⟨_, hp, _⟩, _⟩, _⟩
  rw [h] at hp
  cases hp

end BihLaw.Findings.Bih1271CrossCheck
