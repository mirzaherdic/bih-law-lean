import BihLaw.Findings.Bih4305

/-!
# BIH-4311 (rejected): five persons in a foster family in Posavina Canton, three children or three adults under the federal law

* Posavina Zakon o socijalnoj zaštiti (PZ) čl. 100 st. 2: 'U jednoj udomiteljskoj obitelji može biti smješteno najviše 5 osoba.'
* PZ čl. 103a (added by 13/19): 'Pravo na udomiteljstvo može ostvariti dijete ili odrasla osoba pod uvjetima i na način utvrđenim Zakonom o udomiteljstvu
  („Službene novine Federacije BiH“, broj: 19/17)'.
* FBiH Zakon o hraniteljstvu (HZ; 19/17) čl. 21 st. 1: 'U hraniteljskoj porodici može biti smješteno najviše troje djece, s tim da ukupan broj djece koja žive
  u hraniteljskoj porodici, računajući i djecu hranitelja, ne može biti veći od petero.' St. 2: 'Izuzetno … može biti smješteno više od troje djece ako se radi o
  braći i sestrama ili o hranjenicima hitnog i povremenog hraniteljstva ili roditelju sa djetetom dobi do godinu dana starosti.'
* HZ čl. 22 st. 1: 'U hraniteljskoj porodici mogu biti smještena najviše tri odrasla hranjenika.' St. 2: more in emergency or occasional foster care.

**Why nothing collides.** Both laws say 'najviše': each sets an upper limit, and a family with three foster children keeps both. PZ čl. 100 st. 2 would be a
permission to place a fourth child only if 'najviše 5' gave a right to fill the five places. Against that:
* the words forbid a sixth person; they do not say that five may be placed whatever other rules require, and st. 1 and 3 of the article already make the
  placement depend on more;
* PZ čl. 103a, later than čl. 100, has the right to foster care exercised 'pod uvjetima i na način' of the federal law itself, whose rules include its numbers;
* the limit of five keeps cases of its own: siblings, emergency and occasional care, for which the federal law gives no number (`five_still_limits`).

This is an inference from the words, no clause says it in so many words. Read as a free permission, without čl. 103a, the cantonal rule would collide
(`conflict_if_free_permission`); with čl. 103a read as a clause that gives way to the federal law, that collision is settled (`settled_by_103a`).
Adults (čl. 22) are the same case: `adults_too`.
-/

namespace BihLaw.Findings.Bih4311

open BihLaw
open BihLaw.Findings.Bih4305 (cantonal)

/-- The federal foster care law. -/
def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 19/17", article := article }

/-- A foster family of a couple or a person with relatives (not a carer living alone, čl. 21 st. 4, 22 st. 3) in Posavina Canton, which fosters either only
children or only adults (HZ čl. 20 st. 1). Conduct: the number of persons placed there. -/
structure Family where
  /-- The persons placed are children; otherwise adults. -/
  children : Bool
  /-- The carer's own children who live in the family. -/
  ownChildren : Nat
  /-- The children placed are brothers and sisters. -/
  siblings : Bool
  /-- Emergency or occasional foster care ('hitno', 'povremeno'). -/
  emergencyOrOccasional : Bool
  /-- A parent with a child of up to one year is placed. -/
  parentWithBaby : Bool

/-- HZ čl. 21 st. 2. -/
def moreChildren : Exception Family :=
  { source := federal "čl. 21 st. 2"
    holds := fun f => f.siblings = true ∨ f.emergencyOrOccasional = true ∨ f.parentWithBaby = true }

/-- HZ čl. 22 st. 2. The further condition of čl. 17 is left out, which only widens the exception. -/
def moreAdults : Exception Family :=
  { source := federal "čl. 22 st. 2", holds := fun f => f.emergencyOrOccasional = true }

/-- PZ čl. 100 st. 2 as it is read here: at most five persons. -/
def atMostFive : Norm Family Nat :=
  { source := cantonal "čl. 100 st. 2", scope := fun _ => True, deontic := .duty fun _ n => n ≤ 5 }

/-- HZ čl. 21 st. 1: whoever places children places at most three, and at most five children live in the family with the carer's own (so none is placed where
five already live there). The exception of st. 2 is applied to the whole paragraph. -/
def threeChildren : Norm Family Nat :=
  { source := federal "čl. 21 st. 1", scope := fun f => f.children = true, exceptions := [moreChildren]
    deontic := .duty fun f n => n = 0 ∨ n ≤ 3 ∧ n + f.ownChildren ≤ 5 }

/-- HZ čl. 22 st. 1: at most three adults. -/
def threeAdults : Norm Family Nat :=
  { source := federal "čl. 22 st. 1", scope := fun f => f.children = false, exceptions := [moreAdults]
    deontic := .duty fun _ n => n ≤ 3 }

/-- Two upper limits: whoever keeps the federal one for children keeps the cantonal one. -/
theorem federal_limit_keeps_both (f : Family) (n : Nat) (h : n = 0 ∨ n ≤ 3 ∧ n + f.ownChildren ≤ 5) : n ≤ 5 := by
  omega

/-- No family falls under both limits in such a way that they cannot both be kept. -/
theorem no_conflict : ¬ GenuineConflict atMostFive threeChildren :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h 0 ⟨Nat.zero_le _, .inl rfl⟩

/-- The same for adults. -/
theorem adults_too : ¬ GenuineConflict atMostFive threeAdults :=
  fun ⟨_, ⟨_, _, h⟩, _⟩ => h 3 ⟨(by decide : 3 ≤ 5), Nat.le_refl 3⟩

/-- Six brothers and sisters: the federal number does not apply to them, the cantonal one still forbids placing all six in one family. -/
def sixSiblings : Family :=
  { children := true, ownChildren := 0, siblings := true, emergencyOrOccasional := false, parentWithBaby := false }

theorem five_still_limits : ¬ threeChildren.applies sixSiblings ∧ atMostFive.applies sixSiblings ∧ ¬ (6 ≤ 5) :=
  ⟨Norm.not_applies_of_defeated ⟨moreChildren, List.mem_singleton.2 rfl, .inl rfl⟩, Norm.applies_of_no_exceptions rfl trivial, by decide⟩

/-! ## Controls: the reading not taken -/

/-- PZ čl. 100 st. 2 as a free permission to place up to five persons, without čl. 103a. -/
def freeUpToFive : Norm Family Nat :=
  { source := cantonal "čl. 100 st. 2", scope := fun _ => True, deontic := .permission fun _ n => n ≤ 5 }

/-- Three unrelated children are in lasting foster care and a fourth is to be placed; the carer has no children. -/
def witness : Family :=
  { children := true, ownChildren := 0, siblings := false, emergencyOrOccasional := false, parentWithBaby := false }

theorem witness_governed : threeChildren.applies witness := by
  refine ⟨rfl, fun e he h => ?_⟩
  rw [List.mem_singleton.1 he] at h
  rcases h with h | h | h <;> exact Bool.noConfusion h

/-- Read so, the canton would allow the fourth child the federal law forbids. -/
theorem conflict_if_free_permission : GenuineConflict freeUpToFive threeChildren :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, witness_governed, 4, (by decide : 4 ≤ 5), (by decide : ¬ (4 = 0 ∨ 4 ≤ 3 ∧ 4 + 0 ≤ 5))⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same permission with čl. 103a: foster care 'pod uvjetima i na način utvrđenim' by the federal foster care law, to which it so gives way. -/
def permissionWith103a : Norm Family Nat :=
  { freeUpToFive with yields := fun src => src.jurisdiction = .fbih ∧ src.act = "Zakon o hraniteljstvu u Federaciji Bosne i Hercegovine" }

/-- Even as a permission, the cantonal number gives way to the federal one under čl. 103a. -/
theorem settled_by_103a : Settled threeChildren permissionWith103a := by
  refine ⟨⟨.express, rfl, .inl ⟨rfl, rfl⟩⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

end BihLaw.Findings.Bih4311
