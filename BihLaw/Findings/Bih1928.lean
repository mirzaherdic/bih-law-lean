import BihLaw.Defeasible

/-!
# BIH-1928 (rejected): numbers of organisational units in Zapadnohercegovački kanton: 02 is the deputy head (FBiH Pravilnik o kancelarijskom poslovanju čl. 27 st. 5) vs units follow the head's 01 (ŽZH Pravilnik o uredskom poslovanju čl. 46 st. 7)

Formalized in MH-1399. Federal rulebook: Službene novine Federacije BiH 96/19, 91/23, applied from 1. 1. 2020. Cantonal rulebook: Narodne novine Županije
Zapadnohercegovačke 1/21, in force on 14. 2. 2021. Both name the administrative bodies of the canton, its cities and municipalities (čl. 1 of each).

* Federal čl. 27 st. 5: the head is 01, 'nakon toga upisuje se radno mjesto zamjenika rukovodioca (ako isto postoji) i označava se brojem 02, a nakon toga slijede
  brojčane oznake za organizacione jedinice redoslijedom utvrđenim odredbama pravilnika o unutrašnjoj organizaciji'.
* Cantonal čl. 46 st. 7: the head is 01, 'a nakon toga slijede brojčane oznake za ustrojbene jedinice redoslijedom kojim su utvrđene pravilnikom o unutarnjem ustroju'.

**Why it is rejected: both can be followed.** The cantonal text gives one number, 01. For the units it fixes that their numbers come after it and in which order; it
does not say that the first unit is 02, and it does not mention a deputy head. Head 01, deputy 02, units from 03 in the order of the internal rulebook
meets every word of both provisions (`both_honoured`). The cantonal decision also lists posts beside units (st. 6 'nazive ustrojbenih jedinica i radnih mjesta i
njihove brojeve'), so a number for the deputy's post is not foreign to it.

**The reading not taken.** If 'nakon toga slijede' meant that the first unit is the very next number, the rules would collide in a body with a deputy head and at
least one unit (`conflict_if_units_start_at_02`), and only there (`no_collision_without_deputy`). The cantonal text does not name that number, and its silence on the
deputy is not a prohibition.

Bodies without organisational units (posts are numbered instead) and commissions are left out of the model.
-/

namespace BihLaw.Findings.Bih1928

open BihLaw

/-- A body in the canton that has organisational units. -/
structure Body where
  /-- it has the post of a deputy head ('ako isto postoji') -/
  deputy : Bool
  /-- the number of its units, in the order of the rulebook on internal organisation -/
  units : Nat
  deriving Repr

structure Numbering where
  head : Nat
  /-- the deputy head's number, where one is given -/
  deputy : Option Nat
  /-- the number of the unit at each place of the order, from 0 -/
  unit : Nat → Nat

def fbih (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw, act := "Pravilnik o kancelarijskom poslovanju u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 96/19, 91/23", article }

def canton (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .bylaw,
    act := "Pravilnik o sadržaju i načinu obavljanja uredskog poslovanja u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 1/21", article }

/-- Federal čl. 27 st. 5 (quoted above). -/
def fbihNumbers : Norm Body Numbering :=
  { source := fbih "čl. 27 st. 5"
    enacted := 20191228
    scope := fun b => 0 < b.units
    deontic := .duty fun b n =>
      n.head = 1 ∧ (b.deputy = true → n.deputy = some 2 ∧ ∀ i, i < b.units → n.unit i = 3 + i) ∧
        (b.deputy = false → ∀ i, i < b.units → n.unit i = 2 + i) }

/-- Cantonal čl. 46 st. 7 (quoted above): the head is 01, the units' numbers come after it in the order of the internal rulebook. -/
def cantonNumbers : Norm Body Numbering :=
  { source := canton "čl. 46 st. 7"
    enacted := 20210214
    scope := fun b => 0 < b.units
    deontic := .duty fun b n =>
      n.head = 1 ∧ (∀ i, i < b.units → n.head < n.unit i) ∧ ∀ i j, i < j → j < b.units → n.unit i < n.unit j }

/-- The numbering the federal rule prescribes. -/
def federalNumbering (b : Body) : Numbering :=
  if b.deputy then ⟨1, some 2, fun i => 3 + i⟩ else ⟨1, none, fun i => 2 + i⟩

/-- The federal numbering meets both provisions in every body. -/
theorem both_honoured (b : Body) : ¬ Collide fbihNumbers cantonNumbers b := by
  intro hc
  apply hc.2.2 (federalNumbering b)
  cases hd : b.deputy
  · simp only [federalNumbering, hd]
    exact ⟨⟨rfl, fun h => absurd h Bool.false_ne_true, fun _ _ _ => rfl⟩, rfl,
      fun i _ => show 1 < 2 + i by omega, fun i j hij _ => show 2 + i < 2 + j by omega⟩
  · simp only [federalNumbering, hd]
    exact ⟨⟨rfl, fun _ => ⟨rfl, fun _ _ => rfl⟩, fun h => absurd h.symm Bool.false_ne_true⟩, rfl,
      fun i _ => show 1 < 3 + i by omega, fun i j hij _ => show 3 + i < 3 + j by omega⟩

/-- **The rejection.** -/
theorem not_genuine : ¬ GenuineConflict fbihNumbers cantonNumbers :=
  fun ⟨b, hc, _⟩ => both_honoured b hc

/-! ## The reading not taken -/

/-- The first unit is 02, the next 03, and so on. -/
def cantonStartsAt02 : Norm Body Numbering :=
  { cantonNumbers with deontic := .duty fun b n => n.head = 1 ∧ ∀ i, i < b.units → n.unit i = 2 + i }

theorem conflict_if_units_start_at_02 : GenuineConflict fbihNumbers cantonStartsAt02 := by
  refine ⟨⟨true, 1⟩, ⟨Norm.applies_of_no_exceptions rfl (show 0 < 1 by decide), Norm.applies_of_no_exceptions rfl (show 0 < 1 by decide), ?_⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro n ⟨h1, h2⟩
  have a := (h1.2.1 rfl).2 0 (by decide)
  have b := h2.2 0 (by decide)
  omega

theorem no_collision_without_deputy {b : Body} (h : b.deputy = false) : ¬ Collide fbihNumbers cantonStartsAt02 b := by
  intro hc
  apply hc.2.2 (federalNumbering b)
  simp [fbihNumbers, cantonStartsAt02, federalNumbering, h]

end BihLaw.Findings.Bih1928
