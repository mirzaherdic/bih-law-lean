import BihLaw.Defeasible

/-!
# BIH-4451: a civilian with 30 % damage from the war, West Herzegovina Canton

FZ: FBiH, Zakon o zaštiti civilnih žrtava rata u Federaciji Bosne i Hercegovine (60/23; in force 17. 8. 2023, applied from 1. 1. 2024, čl. 58).
KZ: Županija Zapadnohercegovačka, Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti obitelji sa djecom (16/01 to 8/26), chapter III.

* FZ čl. 10 st. 1: 'Status civilne žrtve rata priznaje se: a) osobi kod koje je nastupilo oštećenje organizma …, od minimalno 20% tjelesnog oštećenja usljed ratnih događaja (bombardovanje, …) …, pod
  uslovom da je u momentu stradanja bila civil'. Čl. 11 st. 1: 'Civilne žrtve rata ostvaruju sljedeća prava: … j) prioritetno zapošljavanje'. Čl. 11 st. 3: 'Prava iz stava (1) tačke f) do m) ovog člana
  regulišu se propisima kantona i finansiraju iz kantonalnih budžeta.' Čl. 20: a request for the status by 17. 2. 2024, except for leftover war material.
* KZ čl. 128 st. 1: 'Civilna žrtva rata glede ovog zakona, je osoba kod koje je nastupilo tjelesno oštećenje od najmanje 40% zbog ratne povrede i ozljede …'; st. 2 has the same 40 % for illness.
  Čl. 147: 'Pravo na prioritetno zapošljavanje osvaruju civilne žrtve rata pod uvjetima i na način utvrđen Zakonom o zapošljavanju Županije.'

**Further readings taken.**

* FZ čl. 11 st. 3 leaves to the canton how the right is carried out, not who has it. Čl. 10 and 11 st. 1 say that. The cash allowances begin at 60 % (čl. 18), so for a person with 20 to 59 % the
  status carries only the rights of f) to m), and a canton that could begin at 40 % would empty it below. If st. 3 did leave the circle of persons to the canton, nothing would collide
  (`no_collision_if_canton_sets_the_circle`).
* 'Najmanje' in KZ čl. 128 is a limit: below 40 % a person is no civilian victim for KZ, so čl. 147 refuses them. Unlike the list in BIH-4334, KZ has no article that applies the federal law beside it (čl. 7 st. 3 does so
  for foreigners only). If
  the definition only said whom KZ serves and refused nothing, nothing would collide (`no_collision_if_definition_refuses_nothing`).

The cantonal Zakon o zapošljavanju is not in the corpus. It can lay down conditions and manner; it speaks of 'civilne žrtve rata', whom KZ defines.

**The reading** (the same in BIH-4451 to 4454 and 4464; grounds for and against in `BihLaw/Findings/Bih4452.lean`): the rights of KZ chapter III are the rights of FZ as the canton
regulates them, not separate rights of the canton beside them. Otherwise nothing collides (`no_collision_if_separate_right`). No clause decides.

**Priority.** Two legal orders, and neither law gives way to the other. FZ čl. 56 told the cantons to align their rules by 17. 2. 2024: that names the norm to apply, and does not settle the pair.
-/

namespace BihLaw.Findings.Bih4451

open BihLaw

/-- A person who asks for priority in employment in the canton. -/
structure Person where
  /-- citizen of BiH with residence in the canton for at least six months (FZ čl. 12 st. 1, 2; KZ čl. 132 st. 1) -/
  residentCitizen : Bool
  /-- a civilian when hurt, by an event of FZ čl. 10 st. 1 a) that is also one of KZ čl. 128 st. 1 -/
  civilianHurtByWarEvent : Bool
  /-- established damage of the body, percent -/
  damage : Nat
  /-- day of the request for the status, `YYYYMMDD` -/
  statusRequested : Nat
  /-- hurt by leftover war material after the war (FZ čl. 20 st. 2) -/
  leftoverMaterial : Bool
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

/-- FZ čl. 11 st. 1 j) with čl. 10 st. 1 a), 12 st. 1 and 2, 20 (quoted above). Exceptions: čl. 6 st. 1, 13 st. 1, 14 st. 1. -/
def federalPriority : Norm Person Decision :=
  { source := federal "čl. 10 st. 1 tač. a, čl. 11 st. 1 tač. j"
    enacted := 20230817
    scope := fun s => s.residentCitizen = true ∧ s.civilianHurtByWarEvent = true ∧ 20 ≤ s.damage ∧
      (s.statusRequested ≤ 20240217 ∨ s.leftoverMaterial = true)
    exceptions :=
      [ { source := federal "čl. 6 st. 1", holds := fun s => s.sameRightElsewhere = true },
        { source := federal "čl. 13 st. 1", holds := fun s => s.convictedOfListedCrime = true },
        { source := federal "čl. 14 st. 1", holds := fun s => s.servingSentence = true } ]
    deontic := .permission fun _ d => d.federalRight = true }

/-- KZ čl. 147 with čl. 128 st. 1 and 2 and čl. 132 st. 1: the right `right` only from 40 %. -/
def fromFortyPercent (right : Decision → Bool) : Norm Person Decision :=
  { source := cantonal "čl. 128 st. 1, čl. 147"
    enacted := 20020105
    scope := fun s => s.residentCitizen = true ∧ s.civilianHurtByWarEvent = true
    deontic := .duty fun s d => right d = true → 40 ≤ s.damage }

/-- The reading taken: the priority of KZ is the one of FZ. -/
def cantonalPriority : Norm Person Decision := fromFortyPercent Decision.federalRight

/-- Hurt by a shell in 1993, 30 % damage, resident in Široki Brijeg; asked for the status in January 2024 and now asks for priority in employment. -/
def witness : Person :=
  { residentCitizen := true, civilianHurtByWarEvent := true, damage := 30, statusRequested := 20240122, leftoverMaterial := false,
    sameRightElsewhere := false, convictedOfListedCrime := false, servingSentence := false }

theorem federal_applies : federalPriority.applies witness := by
  refine ⟨by simp [federalPriority, witness], ?_⟩
  intro e h
  simp only [federalPriority, List.mem_cons, List.not_mem_nil, or_false] at h
  rcases h with h | h | h <;> subst h <;> simp [witness]

/-- The federal law makes the witness a civilian victim of war with priority in employment; the cantonal law gives it to no one below 40 %. -/
theorem conflict : GenuineConflict federalPriority cantonalPriority :=
  ⟨witness, ⟨federal_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ⟨true, false⟩, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Other readings and controls -/

/-- If KZ spoke only of a right of the canton's own, one decision would honour both laws, even if FZ obliged the body to recognise its right. -/
theorem no_collision_if_separate_right (s : Person) :
    ¬ GenuineConflictAt { federalPriority with deontic := .duty fun _ d => d.federalRight = true } (fromFortyPercent Decision.ownCantonalRight) s :=
  fun h => h.1.2.2 ⟨true, false⟩ ⟨rfl, fun h' => Bool.noConfusion h'⟩

/-- If FZ čl. 11 st. 3 let the canton say who has the right, whoever is below the canton's 40 % would be outside the federal one. -/
theorem no_collision_if_canton_sets_the_circle (s : Person) :
    ¬ Collide { federalPriority with exceptions := [{ source := federal "čl. 11 st. 3", holds := fun s => s.damage < 40 }] } cantonalPriority s :=
  fun ⟨ha, _, _, _, hn⟩ => hn fun _ => Nat.le_of_not_lt (ha.2 _ (List.mem_singleton.2 rfl))

/-- KZ read as a grant to those from 40 % that refuses nothing to others. -/
def grantOnly : Norm Person Decision := { cantonalPriority with deontic := .permission fun _ _ => True }

theorem no_collision_if_definition_refuses_nothing : ¬ GenuineConflict federalPriority grantOnly :=
  fun ⟨_, h⟩ => h.1.2.2

/-- From 40 % on nothing collides. -/
theorem no_collision_from_forty (s : Person) (h : 40 ≤ s.damage) : ¬ Collide federalPriority cantonalPriority s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

end BihLaw.Findings.Bih4451
