import BihLaw.Defeasible

/-!
# BIH-4454: the stepfather of a civilian killed in the war after four years in one household, West Herzegovina Canton

FZ: FBiH, Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).
KZ: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26), chapter III.

* FZ čl. 11 st. 2: 'Prava iz stava (1) tačke a) do e) ovog člana ostvaruju se po ovom zakonu'; item e) is the 'porodična invalidnina'. Čl. 31: it belongs to the family of a person killed or missing under
  čl. 10 st. 1 a), a civilian then.
  Čl. 34: 'f) roditelji i usvojioci imaju pravo …; g) očuh i maćeha, koji su sa civilnom žrtvom rata živjeli u zajedničkom domaćinstvu najmanje tri godine prije njene smrti ili nestanka, imaju pravo na
  porodičnu invalidninu, ukoliko nema osoba iz tačke f) ovog člana'.
* KZ čl. 141 st. 2: 'Očuh, maćeha i usvojitelj koji su osobu od koje izvode pravo izdržavali ili ih je ta osoba izdržavala najmanje pet godina prije smrti, imaju pravo na obiteljsku invalidninu i ako su
  članovi uže obitelji ostvarili to pravo.'

**Readings of KZ.** 'Najmanje pet godina' may belong to both ways of maintenance or only to the second ('ili ih je ta osoba izdržavala najmanje pet godina'). The witness was maintained by the victim for
four years and never maintained him, so both readings refuse him (`conflict`, `conflict_if_years_on_second_limb`). A stepfather who maintained the victim for four years is refused only on the first.
The article has no 'samo'; that others have no right is read from the condition itself. KZ čl. 139 st. 1 gives the allowance to the family in general, a stepparent among them (čl. 131 st. 1); if that were
enough, the five years of čl. 141 would have no use. If the article refused nothing, nothing would collide
(`no_collision_if_condition_refuses_nothing`).

**The reading** (the same in BIH-4451 to 4454 and 4464; grounds for and against in `BihLaw/Findings/Bih4452.lean`): the rights of KZ chapter III are the rights of FZ as the canton
regulates them, not separate rights of the canton beside them. Otherwise nothing collides (`no_collision_if_separate_right`). No clause decides.

**Priority.** Two legal orders, and neither law gives way to the other. FZ čl. 56 told the cantons to align their rules by 17. 2. 2024: that names the norm to apply, and does not settle the pair.
-/

namespace BihLaw.Findings.Bih4454

open BihLaw

/-- A stepparent of a civilian victim of war who asks for the family disability allowance. -/
structure Stepparent where
  /-- citizen of BiH with residence in the canton for at least six months (FZ čl. 12 st. 1, 2; KZ čl. 132 st. 1) -/
  residentCitizen : Bool
  /-- a member of the family of a civilian killed by an event of FZ čl. 10 st. 1 a) that is also one of KZ čl. 128 st. 1 (FZ čl. 31; KZ čl. 128 st. 3, 139 st. 1) -/
  victimKilled : Bool
  /-- years in one household with the victim before the death -/
  yearsInHousehold : Nat
  /-- years before the death in which the stepparent maintained the victim -/
  yearsMaintainedVictim : Nat
  /-- years before the death in which the victim maintained the stepparent -/
  yearsMaintainedByVictim : Nat
  /-- there is a parent or adoptive parent (FZ čl. 34 f) -/
  parentOrAdopter : Bool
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

/-- FZ čl. 34 g) with čl. 12 st. 1 and 2 and čl. 31 (quoted above). Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def federalAllowance : Norm Stepparent Decision :=
  { source := federal "čl. 11 st. 2, čl. 34 tač. g"
    enacted := 20230817
    scope := fun s => s.residentCitizen = true ∧ s.victimKilled = true ∧ 3 ≤ s.yearsInHousehold ∧ s.parentOrAdopter = false
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ d => d.federalRight = true }

/-- KZ čl. 141 st. 2 (quoted above), for the right `right` and the maintenance `cond`. -/
def cantonalWith (cond : Stepparent → Prop) (right : Decision → Bool) : Norm Stepparent Decision :=
  { source := cantonal "čl. 141 st. 2"
    enacted := 20020105
    scope := fun s => s.residentCitizen = true ∧ s.victimKilled = true
    deontic := .duty fun s d => right d = true → cond s }

/-- Five years of maintenance, in either direction. -/
def FiveYears (s : Stepparent) : Prop := 5 ≤ s.yearsMaintainedVictim ∨ 5 ≤ s.yearsMaintainedByVictim

/-- Any maintenance of the victim, or five years of maintenance by the victim. -/
def FiveYearsOnSecondLimb (s : Stepparent) : Prop := 0 < s.yearsMaintainedVictim ∨ 5 ≤ s.yearsMaintainedByVictim

/-- The reading taken. -/
def cantonalAllowance : Norm Stepparent Decision := cantonalWith FiveYears Decision.federalRight

/-- A stepfather, resident in Posušje, who lived with his grown stepson for the four years before the stepson, a civilian, was killed in 1993; the stepson maintained him in those years. No
parent or adoptive parent is alive. -/
def witness : Stepparent :=
  { residentCitizen := true, victimKilled := true, yearsInHousehold := 4, yearsMaintainedVictim := 0, yearsMaintainedByVictim := 4,
    parentOrAdopter := false, sameRightElsewhere := false, convictedOfListedCrime := false, servingSentence := false }

theorem federal_applies : federalAllowance.applies witness := by
  refine ⟨by simp [federalAllowance, witness], ?_⟩
  intro e h
  simp only [federalAllowance, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

/-- Four years in one household are enough for the federal law; four years of maintenance are not enough for the cantonal one. -/
theorem conflict : GenuineConflict federalAllowance cantonalAllowance :=
  ⟨witness, ⟨federal_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, false⟩, rfl,
      fun h => absurd (h rfl) (by simp [FiveYears, witness])⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same with the five years only on maintenance by the victim. -/
theorem conflict_if_years_on_second_limb : GenuineConflict federalAllowance (cantonalWith FiveYearsOnSecondLimb Decision.federalRight) :=
  ⟨witness, ⟨federal_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, false⟩, rfl,
      fun h => absurd (h rfl) (by simp [FiveYearsOnSecondLimb, witness])⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- If KZ spoke only of a right of the canton's own, one decision would honour both laws, even if FZ obliged the body to recognise its right. -/
theorem no_collision_if_separate_right (s : Stepparent) :
    ¬ GenuineConflictAt { federalAllowance with deontic := .duty fun _ d => d.federalRight = true } (cantonalWith FiveYears Decision.ownCantonalRight) s :=
  fun h => h.1.2.2 ⟨true, false⟩ ⟨rfl, fun h' => Bool.noConfusion h'⟩

/-- KZ čl. 141 st. 2 read as a grant that refuses nothing to others. -/
def grantOnly : Norm Stepparent Decision := { cantonalAllowance with deontic := .permission fun _ _ => True }

theorem no_collision_if_condition_refuses_nothing : ¬ GenuineConflict federalAllowance grantOnly :=
  fun ⟨_, h⟩ => h.1.2.2

/-- After five years of maintenance nothing collides. -/
theorem no_collision_after_five_years (s : Stepparent) (h : FiveYears s) : ¬ Collide federalAllowance cantonalAllowance s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih4454
