import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2971, cross-check (MH-3689)

Second formalization, written without reading `BihLaw.Findings.Bih2971` or the finding's explanation
(`docs/method/cross-check.md`), from the claim and the text in `corpus/canton-10/zakon-o-javnom-redu-i-miru/`. The general
rules of `docs/method/conflicts--two-fine-ranges.md`, read before this module as the method asks, name this finding
and which readings to prove; the first module itself was not opened.

**The texts** (Zakon o javnom redu i miru, Narodne novine Hercegbosanske županije 6/23, 7/23).

* čl. 5 st. 1: "Tko na javnom mjestu govorom ili na drugi način potiče na tučnjavu ili vršenje nasilja, kaznit će se novčanom kaznom u
  iznosu od 200,00 KM do 400,00 KM."
* čl. 31 st. 3 (as 7/23 prints it): "Roditelj, usvojitelj ili staratelj koji potiče maloljetnika ili štićenika na vršenje prekršaja
  propisanog ovim Zakonom, kaznit će se novčanom kaznom u iznosu od 400,00 KM do 800,00 KM."
* čl. 5 st. 2: whoever hits another, does violence or takes part in a fight in a public place commits an offence of this law.
* čl. 5 st. 3: the offence of st. 1 'u sastavu grupe', masked, for the listed motives, or when the offender 'ga počini prema djetetu,
  trudnici …, starijoj ili nemoćnoj osobi': 400 to 800 KM. Written as an exception of st. 1.

**'Dijete' in čl. 5 st. 3.** The law does not define it, and uses 'maloljetnik' beside it (čl. 16, 31). When the law was passed (2023),
Krivični zakon FBiH čl. 2 had 'Dijete je … osoba koja nije navršila četrnaest godina života' (36/03, st. 9) beside 'Maloljetnik … osamnaest'
(st. 10); only 58/25 made a child everyone under 18. So 15 is read as no longer 'dijete'. The urged child is also hardly the one 'prema'
whom urging to a fight is committed; the witness grants that it is. Only if both answers were the other way would st. 3 take
the case, with the same range as čl. 31 (`no_collision_if_child_to_18`).

**Reading.** One urging of one child is one misdemeanour, described twice. The ranges meet at 400 KM, so they are no duties that
exclude each other (`ranges_meet`): čl. 31 lets the court go up to 800 KM, čl. 5 stops it at 400 KM. No fight follows, so no question of
instigating the offence of st. 2 arises (FBiH Zakon o prekršajima čl. 18, Krivični zakon čl. 32). Conduct that is a crime (Krivični zakon čl. 219 st. 2,
harmful conduct 'iz koristoljublja') is an exception of both (Zakon o prekršajima čl. 2 st. 1); the witness has no gain.

**Priority.** One act, no *posterior*, no clause. The conditions cross: a stranger who urges to a fight, and a parent who urges a
child to beg, or to fight while they are at home. So they cross even when čl. 31 is cut down to fights
(`conflict_fights_alone`); only when the public place is taken apart too does čl. 31 prevail (`settled_if_place_divided_too`).
-/

namespace BihLaw.Findings.Bih2971CrossCheck

open BihLaw

/-- One person's influence on another, judged in one misdemeanour procedure. -/
structure Situation where
  /-- the offender is a parent, adopter or guardian of the other -/
  parentOrGuardian : Bool
  /-- the other's age in completed years -/
  age : Nat
  /-- the other is the offender's ward ('štićenik') -/
  ward : Bool
  /-- the offence is committed in a public place (čl. 2 st. 1 tač. b) -/
  publicPlace : Bool
  /-- urges to a fight or to violence, in a public place (an offence, čl. 5 st. 2) -/
  urgesToFight : Bool
  /-- urges to some other offence of this law -/
  urgesToOther : Bool
  /-- the person urged counts as the one 'prema' whom the offence is committed -/
  urgedIsTarget : Bool
  /-- a group, a mask, a motive of čl. 5 st. 3, or a pregnant, old or helpless person as the target -/
  otherAggravation : Bool
  /-- the act is a crime -/
  crime : Bool
  /-- the conditions of FBiH Zakon o prekršajima čl. 19 for a milder fine are met -/
  mitigated : Bool
  deriving Repr, DecidableEq

/-- The fine the court fixes, in whole KM. -/
structure Fine where
  km : Nat
  deriving Repr, DecidableEq

/-- A range `[lo, hi]` with FBiH Zakon o prekršajima (63/14, 19/25) čl. 19: without graver consequences and with mitigating
circumstances the fine may go below `lo`, not below the least statutory fine of a natural person (30 KM, čl. 22 st. 4). -/
def within (lo hi : Nat) (mitigated : Bool) (f : Fine) : Prop :=
  (lo ≤ f.km ∨ (mitigated = true ∧ 30 ≤ f.km)) ∧ f.km ≤ hi

def src (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Hercegbosanske županije 6/23, 7/23", article }

/-- FBiH Zakon o prekršajima čl. 2 st. 1: what the criminal laws protect is no misdemeanour. -/
def crimeException : Exception Situation :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o prekršajima", gazette := "Službene novine Federacije BiH 63/14, 19/25",
                article := "čl. 2 st. 1" }
    holds := fun s => s.crime = true }

/-- čl. 5 st. 3: the graver form, where 'dijete' is a person under `limit`. -/
def graverForm (limit : Nat) : Exception Situation :=
  { source := src "čl. 5 st. 3"
    holds := fun s => s.otherAggravation = true ∨ (s.urgedIsTarget = true ∧ s.age < limit) }

/-- čl. 5 st. 1, with 'dijete' in st. 3 read as under `limit`: public place; urges by speech or otherwise to a fight or
violence. The fine is 200 to 400 KM and no more. -/
def fightItemWith (limit : Nat) : Norm Situation Fine :=
  { source := src "čl. 5 st. 1"
    scope := fun s => s.publicPlace = true ∧ s.urgesToFight = true
    exceptions := [graverForm limit, crimeException]
    deontic := .duty fun s f => within 200 400 s.mitigated f }

/-- čl. 5 st. 1, a child being a person under 14. -/
def fightItem : Norm Situation Fine := fightItemWith 14

def minorOrWard (s : Situation) : Prop := s.age < 18 ∨ s.ward = true

/-- čl. 31 st. 3: parent, adopter or guardian; a minor or ward; encourages them to commit an offence laid down by this law, in
whatever place. The court may fix 400 to 800 KM. -/
def parentItem : Norm Situation Fine :=
  { source := src "čl. 31 st. 3"
    scope := fun s => s.parentOrGuardian = true ∧ minorOrWard s ∧ (s.urgesToFight = true ∨ s.urgesToOther = true)
    exceptions := [crimeException]
    deontic := .permission fun s f => within 400 800 s.mitigated f }

/-- In a schoolyard open to everyone a parent shouts at their 15-year-old to fight another pupil; no fight follows. Nobody is
masked or in a group, no listed motive, no gain; nothing in mitigation. -/
def witness : Situation :=
  { parentOrGuardian := true, age := 15, ward := false, publicPlace := true, urgesToFight := true, urgesToOther := false,
    urgedIsTarget := true, otherAggravation := false, crime := false, mitigated := false }

def stranger : Situation := { witness with parentOrGuardian := false }

/-- At home the parent urges the child to fight in the street. -/
def atHome : Situation := { witness with publicPlace := false }

theorem witness_fight : fightItem.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he hc
  cases he with
  | head =>
    rcases hc with h | ⟨_, h⟩
    · cases h
    · exact absurd h (by decide)
  | tail _ he =>
    cases he with
    | head => cases hc
    | tail _ h => cases h

theorem witness_no_crime : ∀ e ∈ [crimeException], ¬ e.holds witness := by
  intro e he hc
  cases he with
  | head => cases hc
  | tail _ h => cases h

theorem high_fine_clash : ∃ f : Fine, within 400 800 false f ∧ ¬ within 200 400 false f :=
  ⟨⟨800⟩, ⟨Or.inl (by decide), by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem collide : Collide fightItem parentItem witness :=
  ⟨witness_fight, ⟨⟨rfl, Or.inl (by decide), Or.inl rfl⟩, witness_no_crime⟩, high_fine_clash⟩

/-- A parent who urges their 15-year-old in public to fight urges to a fight (čl. 5 st. 1: at most 400 KM) and encourages a minor
to an offence of this law (čl. 31 st. 3: up to 800 KM). Neither is narrower (`stranger`, `atHome`); no clause orders them. -/
theorem conflict : GenuineConflict fightItem parentItem := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := stranger) ⟨rfl, rfl⟩ ?_
    intro h
    cases h.1
  · refine not_moreSpecific_of (t := atHome) ⟨rfl, Or.inl (by decide), Or.inl rfl⟩ ?_
    intro h
    cases h.1

/-- The parents' item for fights alone. -/
def parentFight : Norm Situation Fine :=
  { parentItem with scope := fun s => s.parentOrGuardian = true ∧ minorOrWard s ∧ s.urgesToFight = true }

/-- Offence by offence the conditions still cross: čl. 31 does not ask for a public place. -/
theorem conflict_fights_alone : GenuineConflict fightItem parentFight := by
  refine ⟨witness, ⟨witness_fight, ⟨⟨rfl, Or.inl (by decide), rfl⟩, witness_no_crime⟩, high_fine_clash⟩,
    unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · refine not_moreSpecific_of (t := stranger) ⟨rfl, rfl⟩ ?_
    intro h
    cases h.1
  · refine not_moreSpecific_of (t := atHome) ⟨rfl, Or.inl (by decide), rfl⟩ ?_
    intro h
    cases h.1

/-! ## Controls: the other readings -/

/-- The parents' item for fights, and for urging in a public place alone. -/
def parentFightInPublic : Norm Situation Fine :=
  { parentItem with scope := fun s => s.parentOrGuardian = true ∧ minorOrWard s ∧ s.urgesToFight = true ∧ s.publicPlace = true }

/-- With both taken apart the parents' item is the narrower one and prevails. -/
theorem settled_if_place_divided_too : Settled parentFightInPublic fightItem :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.2.2.2, h.2.2.1⟩, stranger, ⟨rfl, rfl⟩, fun h => by cases h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- If a child were everyone under 18 and the one urged the target, čl. 5 st. 3 would take the case out of st. 1. -/
theorem no_collision_if_child_to_18 : ¬ Collide (fightItemWith 18) parentItem witness :=
  not_collide_of_defeated_left ⟨graverForm 18, List.Mem.head _, Or.inr ⟨rfl, by decide⟩⟩

/-- If the one urged is not the target, the collision stands even with a child to 18. -/
theorem collision_if_not_target : Collide (fightItemWith 18) parentItem { witness with urgedIsTarget := false } := by
  refine ⟨⟨⟨rfl, rfl⟩, ?_⟩, ⟨⟨rfl, Or.inl (by decide), Or.inl rfl⟩, ?_⟩, high_fine_clash⟩
  · intro e he hc
    cases he with
    | head =>
      rcases hc with h | ⟨h, _⟩ <;> cases h
    | tail _ he =>
      cases he with
      | head => cases hc
      | tail _ h => cases h
  · intro e he hc
    cases he with
    | head => cases hc
    | tail _ h => cases h

/-- 400 KM keeps both ranges: no conflict of two duties is claimed. -/
theorem ranges_meet : within 200 400 false ⟨400⟩ ∧ within 400 800 false ⟨400⟩ :=
  ⟨⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

/-- If the one urging were two misdemeanours, each would have a fine of its own. -/
theorem no_collision_if_two : ∃ f g : Fine, within 200 400 false f ∧ within 400 800 false g :=
  ⟨⟨400⟩, ⟨800⟩, ⟨Or.inl (by decide), by decide⟩, ⟨Or.inl (by decide), by decide⟩⟩

end BihLaw.Findings.Bih2971CrossCheck
