import BihLaw.Defeasible

/-!
# BIH-4452: the widow of a civilian victim of war aged 52, West Herzegovina Canton

FZ: FBiH, Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).
KZ: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26), chapter III.

* FZ čl. 11 st. 2: 'Prava iz stava (1) tačke a) do e) ovog člana ostvaruju se po ovom zakonu'; item e) is the 'porodična invalidnina'. Čl. 31: it belongs to the family of a person killed or missing under
  čl. 10 st. 1 a), a civilian then.
  Čl. 34: 'Članovi porodice …, pravo na porodičnu invalidninu mogu ostvariti pod sljedećim uslovima: a) udovica - kad navrši 50 godina života ili udovac - kad navrši 60 godina života, a i prije
  navršenih 50 godina, odnosno 60 godina života, ako su nesposobni za privređivanje'.
* KZ čl. 140 st. 1: 'Pravo na obiteljsku invalidninu članovi uže obitelji ostvaruju pod slijedećim uvjetima: 1. udovica – kad navrši 55 godina života ili udovac - kad navrši 65 godina života, ako su
  nesposobni za privređivanje'. Exceptions: st. 2 (a spouse with children entitled to the allowance) and st. 3 (the spouse of an invalid who drew the care allowance until death).

**'Ako su nesposobni za privređivanje'** in KZ is read as it stands, as a second condition beside the age. If an 'ili' was lost there, the widow of 52 who can earn is refused all the same
(`conflict_if_alternative`): the theorem does not depend on it. The joined reading also refuses a widow of 52 who is unfit (`conflict_unfit`).

**The reading** (the same in BIH-4451 to 4454 and 4464): the rights of KZ chapter III are the rights of FZ as the canton regulates them, not separate rights of the canton beside them.

* For it: protection of these persons is one shared competence (FZ čl. 3), in which the cantons 'utvrđuju, osiguravaju i proširuju obim prava utvrđenih ovim zakonom' (FZ čl. 4). KZ čl. 1 regulates
  'prava civilnih žrtava rata i članova njihovih obitelji', not additions to rights found elsewhere; its čl. 135 lists rights of the same names for the same persons and events; its čl. 148 has the
  same body decide as FZ čl. 38. Each law excludes drawing the same right twice (KZ čl. 8 st. 1; FZ čl. 6 st. 1), so a separate cantonal allowance would be open to almost nobody who has the
  federal one. FZ čl. 56 orders the cantons to align their rules 'iz oblasti zašite [printed so] civilnih žrtava rata', which supposes that these rules concern the same rights.
* Against it: KZ čl. 135 gives rights 'po ovom zakonu'; čl. 7 st. 3 names rights 'utvrđena ovim i Federalnim Zakonom' side by side; čl. 136 has a base of its own set by the cantonal Government and
  čl. 193 no federal money, while FZ čl. 11 st. 2 pays 70 % from the federal budget; and a canton may widen the rights (FZ čl. 4).
* No clause decides. On the other reading nothing collides (`no_collision_if_separate_right`).

**Priority.** Two legal orders, and neither law gives way to the other. FZ čl. 56 told the cantons to align their rules by 17. 2. 2024: that names the norm to apply, and does not settle the pair.
-/

namespace BihLaw.Findings.Bih4452

open BihLaw

/-- The surviving spouse of a civilian victim of war who asks for the family disability allowance. -/
structure Spouse where
  /-- citizen of BiH with residence in the canton for at least six months (FZ čl. 12 st. 1, 2; KZ čl. 132 st. 1) -/
  residentCitizen : Bool
  /-- a member of the family of a civilian killed by an event of FZ čl. 10 st. 1 a) that is also one of KZ čl. 128 st. 1 (FZ čl. 31; KZ čl. 128 st. 3, 139 st. 1) -/
  victimKilled : Bool
  /-- a widow (otherwise a widower) -/
  widow : Bool
  /-- completed years of age -/
  age : Nat
  /-- unfit to earn -/
  unfit : Bool
  /-- with one or more children who have a right to the allowance (KZ čl. 140 st. 2) -/
  withEntitledChildren : Bool
  /-- the spouse of an invalid who drew the care allowance until death, with the other conditions of KZ čl. 140 st. 3 -/
  careAllowanceSurvivor : Bool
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

/-- FZ čl. 34 a) with čl. 12 st. 1 and 2 and čl. 31 (quoted above): the age, or unfitness before it. Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def federalAllowance : Norm Spouse Decision :=
  { source := federal "čl. 11 st. 2, čl. 34 tač. a"
    enacted := 20230817
    scope := fun s => s.residentCitizen = true ∧ s.victimKilled = true ∧ ((if s.widow then 50 else 60) ≤ s.age ∨ s.unfit = true)
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ d => d.federalRight = true }

/-- KZ čl. 140 st. 1 item 1 with its exceptions, for the right `right` and the condition `cond`. -/
def cantonalWith (cond : Spouse → Prop) (right : Decision → Bool) : Norm Spouse Decision :=
  { source := cantonal "čl. 140 st. 1 tač. 1"
    enacted := 20020105
    scope := fun s => s.residentCitizen = true ∧ s.victimKilled = true
    exceptions :=
      [ { source := cantonal "čl. 140 st. 2", holds := fun s => s.withEntitledChildren = true },
        { source := cantonal "čl. 140 st. 3", holds := fun s => s.careAllowanceSurvivor = true } ]
    deontic := .duty fun s d => right d = true → cond s }

/-- The canton's age. -/
def AgeMet (s : Spouse) : Prop := (if s.widow then 55 else 65) ≤ s.age

/-- The words as they stand: the age and unfitness. -/
def cantonalAllowance : Norm Spouse Decision := cantonalWith (fun s => AgeMet s ∧ s.unfit = true) Decision.federalRight

/-- A widow of 52, able to earn, resident in Široki Brijeg, without children who have a right to the allowance; her husband, a civilian, was killed by a shell in 1993. -/
def witness : Spouse :=
  { residentCitizen := true, victimKilled := true, widow := true, age := 52, unfit := false, withEntitledChildren := false,
    careAllowanceSurvivor := false, sameRightElsewhere := false, convictedOfListedCrime := false, servingSentence := false }

theorem federal_applies : federalAllowance.applies witness := by
  refine ⟨by simp [federalAllowance, witness], ?_⟩
  intro e h
  simp only [federalAllowance, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

theorem cantonal_applies (cond : Spouse → Prop) : (cantonalWith cond Decision.federalRight).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e h
  simp only [cantonalWith, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h <;> subst h <;> simp [witness]

theorem witness_age : ¬ AgeMet witness := by simp [AgeMet, witness]

/-- At 52 the federal law gives the widow the allowance; the cantonal law gives it from 55, and only if she is unfit to earn. -/
theorem conflict : GenuineConflict federalAllowance cantonalAllowance :=
  ⟨witness, ⟨federal_applies, cantonal_applies _, ⟨true, false⟩, rfl, fun h => witness_age (h rfl).1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same with the two conditions of KZ as alternatives: she is neither 55 nor unfit. -/
theorem conflict_if_alternative :
    GenuineConflict federalAllowance (cantonalWith (fun s => AgeMet s ∨ s.unfit = true) Decision.federalRight) :=
  ⟨witness, ⟨federal_applies, cantonal_applies _, ⟨true, false⟩, rfl, fun h => (h rfl).elim witness_age (fun h => Bool.noConfusion h)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The younger widow of the claim: unfit to earn, so entitled under FZ at any age, and refused by KZ as it stands. -/
theorem conflict_unfit : GenuineConflictAt federalAllowance cantonalAllowance { witness with age := 45, unfit := true } := by
  refine ⟨⟨⟨by simp [federalAllowance, witness], ?_⟩, ⟨⟨rfl, rfl⟩, ?_⟩, ⟨true, false⟩, rfl, fun h => absurd (h rfl).1 (by simp [AgeMet, witness])⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  · intro e h
    simp only [federalAllowance, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h | h <;> subst h <;> simp [witness]
  · intro e h
    simp only [cantonalAllowance, cantonalWith, List.mem_cons, List.not_mem_nil, or_false] at h
    rcases h with h | h <;> subst h <;> simp [witness]

/-! ## Other readings and controls -/

/-- If KZ spoke only of a right of the canton's own, one decision would honour both laws, even if FZ obliged the body to recognise its right. -/
theorem no_collision_if_separate_right (s : Spouse) :
    ¬ GenuineConflictAt { federalAllowance with deontic := .duty fun _ d => d.federalRight = true } (cantonalWith (fun s => AgeMet s ∧ s.unfit = true) Decision.ownCantonalRight) s :=
  fun h => h.1.2.2 ⟨true, false⟩ ⟨rfl, fun h' => Bool.noConfusion h'⟩

/-- A spouse with children who have a right to the allowance is a joint beneficiary under both laws (KZ čl. 140 st. 2; FZ čl. 34 c). -/
theorem no_collision_with_entitled_children (s : Spouse) (h : s.withEntitledChildren = true) : ¬ Collide federalAllowance cantonalAllowance s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- At the canton's age and unfit to earn, nothing collides. -/
theorem no_collision_at_cantonal_age (s : Spouse) (h : AgeMet s) (hu : s.unfit = true) : ¬ Collide federalAllowance cantonalAllowance s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨h, hu⟩

end BihLaw.Findings.Bih4452
