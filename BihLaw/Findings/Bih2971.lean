import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2971: a parent who urges their 15-year-old to fight in public: at most 400 KM (Kanton 10 Zakon o javnom redu i miru čl. 5 st. 1) vs 400–800 KM (čl. 31 st. 3)

Formalized in MH-2851 together with BIH-2901 (a parent who makes a minor beg, ŽZH).

**The law**: Zakon o javnom redu i miru, Narodne novine Hercegbosanske županije 6/23 with the correction 7/23.
* čl. 5 st. 1: 'Tko na javnom mjestu govorom ili na drugi način potiče na tučnjavu ili vršenje nasilja, kaznit će se novčanom kaznom u iznosu od 200,00 KM do 400,00 KM.'
* čl. 5 st. 2: 'Tko na javnom mjestu drugog udari ili vrši nasilje nad drugim ili sudjeluje u tučnjavi, kaznit će se …'. So fighting in public is an offence of this law.
* čl. 5 st. 3: 'Tko prekršaj iz stavka (1) ovog članka počini u sastavu grupe ili se … maskirao …, ili ga počini zbog teže tjelesne ili duševne smetnje, invaliditeta, spola ili spolnog opredjeljenja
  oštećenog ili ga počini prema djetetu, trudnici …, starijoj ili nemoćnoj osobi, kaznit će se novčanom kaznom u iznosu od 400,00 do 800,00 KM.' An exception of st. 1 (`graver`).
* čl. 31 st. 3: 'Roditelj, usvojitelj ili staratelj koji potiče maloljetnika ili štićenika na vršenje prekršaja propisanog ovim Zakonom, kaznit će se novčanom kaznom u iznosu od 400,00 KM do 800,00 KM.'

**The son as 'dijete'.** Čl. 5 st. 3 is read as protecting the person attacked ('oštećeni'), so urging one's son to hit a man of 19 is not an offence 'prema djetetu'. The law does not define 'dijete'
and writes 'maloljetnik' in čl. 16 and 31. If the urged son counted, st. 3 would apply, its range is that of čl. 31 st. 3, and nothing would collide for him (`no_conflict_if_urged_child_counts`). A guardian who urges an
adult ward is outside that question (`conflict_ward`).

**Neither provision is narrower.** Čl. 5 st. 1 covers everyone who urges anyone; čl. 31 st. 3 covers every offence of the law, and urging at home. So the conditions cross even if only urging to fight is compared
(`conflict_fighting_alone`). Only if čl. 31 st. 3 were kept to urging to fight done in public would it be the special rule, and the higher range prevail (`settled_if_public_fighting_alone`).

**One misdemeanour or two** (FBiH Zakon o prekršajima, 63/14, 19/25, čl. 24 st. 1). Read as one: the same person, the same urging ('potiče' in both), the same fight, in one law. An inference: `no_collision_if_two`.

**What collides.** The ranges meet at 400 KM (`shared_fine`), so one is written as the power it gives and the other as a limit: 700 KM is allowed by čl. 31 st. 3 and above the ceiling of čl. 5 st. 1.
Mitigation (čl. 19) lifts no ceiling and is left out.
-/

namespace BihLaw.Findings.Bih2971

inductive Urger where
  /-- Parent or adopter. -/
  | parent
  | guardian
  | stranger
  deriving Repr, DecidableEq

inductive Urged where
  | minor
  /-- An adult under guardianship. -/
  | adultWard
  | otherAdult
  deriving Repr, DecidableEq

structure Act where
  urger : Urger
  urged : Urged
  /-- The urging is done in a public place (čl. 2 st. 1 tač. b). -/
  inPublic : Bool
  /-- To a fight or violence in public, the offence of čl. 5 st. 2. -/
  toFight : Bool
  /-- To another offence of this law. -/
  toOtherOffence : Bool
  /-- In a group, masked, for the victim's disability, sex or the like, or against a child, a pregnant, old or helpless person attacked (čl. 5 st. 3). -/
  graver : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

/-- Čl. 5 st. 1 (quoted above), as a limit: 200 to 400 KM. Exception: st. 3. -/
def urgingToFight : Norm Act FineKM :=
  { source := src "čl. 5 st. 1"
    scope := fun s => s.inPublic = true ∧ s.toFight = true
    exceptions := [{ source := src "čl. 5 st. 3", holds := fun s => s.graver = true }]
    deontic := .duty fun _ c => 200 ≤ c ∧ c ≤ 400 }

/-- A parent, adopter or guardian, and a minor or ward. -/
def InCare (s : Act) : Prop := s.urger ≠ .stranger ∧ s.urged ≠ .otherAdult

/-- Čl. 31 st. 3 (quoted above), as the power it gives: any fine of 400 to 800 KM. -/
def parentAllowed : Norm Act FineKM :=
  { source := src "čl. 31 st. 3"
    scope := fun s => InCare s ∧ (s.toFight = true ∨ s.toOtherOffence = true)
    deontic := .permission fun _ c => 400 ≤ c ∧ c ≤ 800 }

/-- The same paragraph as a limit. -/
def parentLimit : Norm Act FineKM := { parentAllowed with deontic := .duty fun _ c => 400 ≤ c ∧ c ≤ 800 }

/-- At a playground a parent shouts at a son of 15 to hit a man of 19. -/
def playground : Act :=
  { urger := .parent, urged := .minor, inPublic := true, toFight := true, toOtherOffence := false, graver := false }

/-- A stranger urges an adult: čl. 5 st. 1 only. -/
def byStranger : Act := { playground with urger := .stranger, urged := .otherAdult }

/-- The parent tells the son at home to hit the man in the street: čl. 31 st. 3 only. -/
def atHome : Act := { playground with inPublic := false }

theorem unsettled : ¬ Settled parentAllowed urgingToFight ∧ ¬ Settled urgingToFight parentAllowed :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := atHome) (by simp [parentAllowed, InCare, atHome, playground]) (by simp [urgingToFight, atHome, playground]))
    (not_moreSpecific_of (t := byStranger) (by simp [urgingToFight, byStranger, playground]) (by simp [parentAllowed, InCare, byStranger, playground]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness in words: at a playground a parent shouts at a son of 15 to hit a man of 19 and is fined 700 KM. Fighting in public is an offence of this law, so čl. 31 st. 3 allows that; for whoever urges to
a fight in public čl. 5 st. 1 stops at 400 KM. -/
theorem conflict : GenuineConflict parentAllowed urgingToFight :=
  ⟨playground,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [parentAllowed, InCare, playground]),
      ⟨by simp [urgingToFight, playground], by simp [urgingToFight, playground]⟩,
      700, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-- The same for a guardian who urges an adult ward, where no reading of 'dijete' matters. -/
theorem conflict_ward : GenuineConflict parentAllowed urgingToFight :=
  ⟨{ playground with urger := .guardian, urged := .adultWard },
    ⟨Norm.applies_of_no_exceptions rfl (by simp [parentAllowed, InCare, playground]),
      ⟨by simp [urgingToFight, playground], by simp [urgingToFight, playground]⟩,
      700, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-! ## Controls -/

/-- Two duties to stay within the ranges never collide: 400 KM honours both. -/
theorem shared_fine (s : Act) : ¬ Collide parentLimit urgingToFight s :=
  fun ⟨_, _, h⟩ => h 400 ⟨⟨by decide, by decide⟩, by decide, by decide⟩

/-- Čl. 31 st. 3 for urging to fight alone. -/
def parentOnFighting : Norm Act FineKM := { parentAllowed with scope := fun s => InCare s ∧ s.toFight = true }

theorem conflict_fighting_alone : GenuineConflict parentOnFighting urgingToFight :=
  ⟨playground,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [parentOnFighting, InCare, playground]),
      ⟨by simp [urgingToFight, playground], by simp [urgingToFight, playground]⟩,
      700, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := atHome) (by simp [parentOnFighting, InCare, atHome, playground]) (by simp [urgingToFight, atHome, playground]))
      (not_moreSpecific_of (t := byStranger) (by simp [urgingToFight, byStranger, playground])
        (by simp [parentOnFighting, InCare, byStranger, playground]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Čl. 31 st. 3 kept to urging to fight done in public. -/
def parentOnPublicFighting : Norm Act FineKM :=
  { parentAllowed with scope := fun s => InCare s ∧ s.toFight = true ∧ s.inPublic = true }

theorem settled_if_public_fighting_alone : Settled parentOnPublicFighting urgingToFight :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ⟨_, h2, h3⟩ => ⟨h3, h2⟩, byStranger, by simp [urgingToFight, byStranger, playground],
      by simp [parentOnPublicFighting, InCare, byStranger, playground]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 5 st. 1 if a minor who is urged also brings the act under st. 3. -/
def urgingIfChildCounts : Norm Act FineKM :=
  { urgingToFight with exceptions := [{ source := src "čl. 5 st. 3", holds := fun s => s.graver = true ∨ s.urged = .minor }] }

/-- Then st. 1 meets no urging of a minor, so nothing collides with čl. 31 st. 3 there. -/
theorem no_conflict_if_urged_child_counts {s : Act} (h : s.urged = .minor) : ¬ Collide parentAllowed urgingIfChildCounts s :=
  fun ⟨_, hb, _⟩ => hb.2 _ (List.mem_singleton.mpr rfl) (Or.inr h)

/-- The fines fixed for each of two misdemeanours (čl. 24 st. 1). -/
structure Fixings where
  forUrging : FineKM
  forParent : FineKM
  deriving Repr, DecidableEq

def urgingIfTwo : Norm Act Fixings :=
  { source := urgingToFight.source, scope := urgingToFight.scope, exceptions := urgingToFight.exceptions
    deontic := .duty fun _ f => 200 ≤ f.forUrging ∧ f.forUrging ≤ 400 }

def parentIfTwo : Norm Act Fixings :=
  { source := parentAllowed.source, scope := parentAllowed.scope,
    deontic := .permission fun _ f => (400 ≤ f.forParent ∧ f.forParent ≤ 800) ∧ 200 ≤ f.forUrging ∧ f.forUrging ≤ 400 }

/-- As two misdemeanours each range bounds its own fine. -/
theorem no_collision_if_two (s : Act) : ¬ Collide parentIfTwo urgingIfTwo s :=
  fun ⟨_, _, _, hp, hd⟩ => hd hp.2

end BihLaw.Findings.Bih2971
