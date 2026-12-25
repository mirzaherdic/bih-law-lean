import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1434, cross-check (MH-1341)

Second formalization, written without reading `BihLaw.Findings.Bih1434` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1341 and the texts in `corpus/`.

**The texts.**

* K10 čl. 6 st. 6 (added by 1/24): "Izuzetno, ukoliko je policijski službenik rješenjem privremeno raspoređen na radno mjesto za koje je
  propisan viši čin od onog koji policijski službenik ima, osnovna plaća tog policijskog službenika, za taj period se određuje tako što se
  osnovica za obračun plaće iz članka 6. ovog zakona pomnoži sa koeficijentom propisanim za čin i radno
  mjesto na koje je policijski službenik privremeno raspoređen". (The base is in fact set in čl. 8.)
* FBiH čl. 31 st. 2: "Koeficijenti i platni razredi iz stava 1. ovog člana vezuju se za čin koji ima policijski službenik." St. 1 names the
  coefficients and pay grades of the officers of the cantonal ministries. Čl. 7 st. 1: "Plaća policijskog službenika veže se uz njegov čin."

**Readings.**

* The conduct is the coefficient the basic salary is computed with, in hundredths. FBiH čl. 2 tač. 5 and K10 čl. 2 tač. e: the coefficient
  serves to fix the basic salary, so tying it to the rank held fixes what the pay is computed with, not only a list.
* The officer keeps the rank held: čl. 6 st. 6 itself opposes it to the post's rank, and K10 Zakon o policijskim službenicima čl. 79 st. 5
  says the officer 'zadržava svoj čin'. That article pays the difference for the higher rank too; it is a cantonal rule and does not
  change what the federal law asks.
* 'Izuzetno' makes st. 6 an exception to K10 čl. 6 st. 1 and čl. 9, not to the federal law, which has no exception for assignments.
-/

namespace BihLaw.Findings.Bih1434CrossCheck

open BihLaw

/-- Zakon o plaćama i naknadama policijskih službenika Kantona 10, the text with 1/24 applied. -/
def k10 (clan : String) : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Kantona 10"
    gazette := "Narodne novine Hercegbosanske županije 8/22, 1/24", article := clan }

/-- Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine. -/
def fbih (clan : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o plaćama i naknadama policijskih službenika Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 45/10", article := clan }

/-- The ranks and pay grades of K10 čl. 9. -/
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
  deriving Repr, DecidableEq

/-- The order of the ranks, lowest first. -/
def Cin.red : Cin → Nat
  | .policajac => 0
  | .starijiPolicajac => 1
  | .narednik => 2
  | .starijiNarednik => 3
  | .mladjiInspektor => 4
  | .inspektor => 5
  | .visiInspektor => 6
  | .samostalniInspektor => 7
  | .glavniInspektor => 8
  | .generalniInspektor => 9

/-- K10 čl. 9, in hundredths. The federal table (čl. 9) has the same figures for these ranks. -/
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

structure Situation where
  /-- employee of the K10 internal affairs bodies with police powers (K10 čl. 2 tač. a; FBiH čl. 31 st. 1) -/
  policijskiSluzbenikK10 : Bool
  /-- assigned to the post temporarily, by a decision ('rješenjem privremeno raspoređen'), in the period paid for -/
  privremenoRasporedjenRjesenjem : Bool
  cinKojiIma : Cin
  cinRadnogMjesta : Cin
  deriving Repr, DecidableEq

/-- K10 čl. 6 st. 6: a K10 police officer, temporarily assigned by a decision, to a post of a higher rank than the one held; the
coefficient of the post's rank. In force since 31. 1. 2024 (1/24). -/
def kanton : Norm Situation Nat where
  source := k10 "čl. 6 st. 6"
  enacted := 20240131
  scope s := s.policijskiSluzbenikK10 = true ∧ s.privremenoRasporedjenRjesenjem = true ∧ s.cinKojiIma.red < s.cinRadnogMjesta.red
  deontic := .duty fun s k => k = s.cinRadnogMjesta.koeficijent

/-- FBiH čl. 31 st. 2 with čl. 7 st. 1: a police officer of a cantonal ministry, here of K10; the coefficient of the rank held. -/
def federacija : Norm Situation Nat where
  source := fbih "čl. 31 st. 2; čl. 7 st. 1"
  enacted := 20100730
  scope s := s.policijskiSluzbenikK10 = true
  deontic := .duty fun s k => k = s.cinKojiIma.koeficijent

/-- A higher rank has another coefficient. -/
theorem koeficijent_ne {a b : Cin} (h : a.red < b.red) : b.koeficijent ≠ a.koeficijent := by
  revert h
  cases a <;> cases b <;> decide

/-- Every case of čl. 6 st. 6 is a collision. -/
theorem collide_of_scope {s : Situation} (h : kanton.scope s) : Collide kanton federacija s :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h.1,
    fun _ hc => koeficijent_ne h.2.2 (hc.1.symm.trans hc.2)⟩

/-- A K10 'policajac' is assigned by a decision, for some months, to a post of 'stariji policajac', the next rank (as K10 Zakon o policijskim
službenicima čl. 79 allows). The canton's law computes the pay with 2,90, the federal law ties the coefficient to the rank held, 2,70.
The laws are of two legal orders, neither yields. -/
theorem conflict : GenuineConflict kanton federacija :=
  ⟨⟨true, true, .policajac, .starijiPolicajac⟩, collide_of_scope ⟨rfl, rfl, by decide⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: for an officer who holds the rank of the post the two coefficients are one. -/
theorem same_if_rank_held (s : Situation) (h : s.cinKojiIma = s.cinRadnogMjesta) :
    s.cinRadnogMjesta.koeficijent = s.cinKojiIma.koeficijent := by rw [h]

end BihLaw.Findings.Bih1434CrossCheck
