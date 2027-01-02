import BihLaw.Defeasible

/-!
# BIH-4453: a full-time student of 21 whose parent was killed by leftover war material, West Herzegovina Canton

FZ: FBiH, Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).
KZ: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26), chapter III.

* FZ čl. 11 st. 2: 'Prava iz stava (1) tačke a) do e) ovog člana ostvaruju se po ovom zakonu'; item e) is the 'porodična invalidnina'. Čl. 31: it belongs to the family of a person killed or missing under
  čl. 10 st. 1 a), a civilian then.
  Čl. 34: 'b) djeca, usvojenici i pastorčad - do navršene 15. godine života, odnosno ako su na školovanju do kraja propisanog trajanja redovnog školovanja, najkasnije do navršene 26. godine života, a ako
  su nesposobna za privređivanje, dok ta nesposobnost traje …'.
* KZ čl. 140 st. 1: '… pod slijedećim uvjetima: … 2. djeca, usvojenici i pastorčad – do navršene 15 godine života, odnosno ako su na redovnom školovanju do kraja propisanog trajanja školovanja, a
  najkasnije do navršene 19. godine života, ako su nesposobna za privređivanje, dok ta nesposobnost traje pod uvjetom da je nesposobnost nastupila prije navršene 15. godine života, odnosno za vrijeme
  redovnog školovanja do navršene 19. godine života.' Čl. 6 gives the same ages for a child.

**The limb on unfitness** is read in KZ as a further case, as FZ words it ('a ako'). The witness can earn, so no reading of it helps. A child of a parent killed in the war itself is at least 29 in 2026; the
parent of the witness was killed later by leftover war material (FZ čl. 8 st. 2, 10 st. 1 a; KZ čl. 128 st. 1 item 3, st. 3).

**The reading** (the same in BIH-4451 to 4454 and 4464; grounds for and against in `BihLaw/Findings/Bih4452.lean`): the rights of KZ chapter III are the rights of FZ as the canton
regulates them, not separate rights of the canton beside them. Otherwise nothing collides (`no_collision_if_separate_right`). No clause decides.

**Priority.** Two legal orders, and neither law gives way to the other. FZ čl. 56 told the cantons to align their rules by 17. 2. 2024: that names the norm to apply, and does not settle the pair.
-/

namespace BihLaw.Findings.Bih4453

open BihLaw

/-- A child, adopted child or stepchild of a civilian victim of war who asks for the family disability allowance. -/
structure Child where
  /-- citizen of BiH with residence in the canton for at least six months (FZ čl. 12 st. 1, 2; KZ čl. 132 st. 1) -/
  residentCitizen : Bool
  /-- a member of the family of a civilian killed by an event of FZ čl. 10 st. 1 a) that is also one of KZ čl. 128 st. 1 (FZ čl. 31; KZ čl. 128 st. 3, 139 st. 1) -/
  victimKilled : Bool
  /-- completed years of age -/
  age : Nat
  /-- in regular schooling, within its prescribed duration -/
  inRegularSchooling : Bool
  /-- unfit to earn since a time both laws accept (before 15, or during regular schooling before 19) -/
  unfitInTime : Bool
  /-- uses or can use the same right under other rules (FZ čl. 6 st. 1) -/
  sameRightElsewhere : Bool
  /-- finally convicted of a crime named in FZ čl. 13 st. 1 or KZ čl. 133 -/
  convictedOfListedCrime : Bool
  /-- serving a prison sentence of six months or more (FZ čl. 14 st. 1) -/
  servingSentence : Bool

/-- What the body of the residence recognises: the right of FZ, and a right of the canton's own if there is one. -/
structure Decision where
  federalRight : Bool
  ownCantonalRight : Bool

def federal (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 60/23", article }

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom"
    gazette := "Narodne novine Županije Zapadnohercegovačke 16/01, 11/02, 4/04, 9/05, 21/12, 13/14, 14/16, 9/22, 22/22, 8/26", article }

/-- FZ čl. 34 b), the limb on schooling, with čl. 12 st. 1 and 2 and čl. 31 (quoted above). Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def federalAllowance : Norm Child Decision :=
  { source := federal "čl. 11 st. 2, čl. 34 tač. b"
    enacted := 20230817
    scope := fun s => s.residentCitizen = true ∧ s.victimKilled = true ∧ s.inRegularSchooling = true ∧ s.age < 26
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ d => d.federalRight = true }

/-- KZ čl. 140 st. 1 item 2 (quoted above), for the right `right`. -/
def untilNineteen (right : Decision → Bool) : Norm Child Decision :=
  { source := cantonal "čl. 140 st. 1 tač. 2"
    enacted := 20020105
    scope := fun s => s.residentCitizen = true ∧ s.victimKilled = true
    deontic := .duty fun s d => right d = true → s.age < 15 ∨ (s.inRegularSchooling = true ∧ s.age < 19) ∨ s.unfitInTime = true }

/-- The reading taken: the allowance of KZ is the one of FZ. -/
def cantonalAllowance : Norm Child Decision := untilNineteen Decision.federalRight

/-- A full-time student of 21, able to earn, resident in Ljubuški; the father, a civilian, was killed by a mine left from the war in 2010. -/
def witness : Child :=
  { residentCitizen := true, victimKilled := true, age := 21, inRegularSchooling := true, unfitInTime := false,
    sameRightElsewhere := false, convictedOfListedCrime := false, servingSentence := false }

theorem federal_applies : federalAllowance.applies witness := by
  refine ⟨by simp [federalAllowance, witness], ?_⟩
  intro e h
  simp only [federalAllowance, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

/-- The federal law gives the student of 21 the allowance, the cantonal law to no student from 19 on. -/
theorem conflict : GenuineConflict federalAllowance cantonalAllowance :=
  ⟨witness, ⟨federal_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, false⟩, rfl,
      fun h => absurd (h rfl) (by simp [witness])⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- If KZ spoke only of a right of the canton's own, one decision would honour both laws, even if FZ obliged the body to recognise its right. -/
theorem no_collision_if_separate_right (s : Child) :
    ¬ GenuineConflictAt { federalAllowance with deontic := .duty fun _ d => d.federalRight = true } (untilNineteen Decision.ownCantonalRight) s :=
  fun h => h.1.2.2 ⟨true, false⟩ ⟨rfl, fun h' => Bool.noConfusion h'⟩

/-- Before 19 nothing collides. -/
theorem no_collision_before_nineteen (s : Child) (h : s.age < 19) : ¬ Collide federalAllowance cantonalAllowance s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Or.inr (Or.inl ⟨ha.1.2.2.1, h⟩)

end BihLaw.Findings.Bih4453
