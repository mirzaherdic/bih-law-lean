import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2282: who lets a municipality's office premises to another authority, the mayor (FBiH 35/05 čl. 115 st. 2) or the council (49/06 čl. 35 st. 3)

Formalized in MH-1704.

Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 35/05; "35/05", in force 28. 6. 2005):
* čl. 115 st. 1: 'O nabavci nepokretnih stvari potrebnih za rad organa uprave i upravnih organizacija, koje se odnose na građevinsko i drugo
  zemljište, službene zgrade i prostorije i druge nepokretne stvari za rad i smještaj tih organa i organizacija, odlučuju …'
* čl. 115 st. 2: '… općinski načelnik, odnosno gradonačelnik odlučuju o raspodjeli (davanju) nepokretnih stvari na korištenje organima
  uprave i upravnim organizacijama, o davanju tih stvari na privremeno korištenje, u zakup, ili na poslugu drugim organima vlasti, uz
  naknadu, ili bez naknade, … o čemu se donosi posebna odluka, a prava i dužnosti utvrđuju se ugovorom.'

Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 49/06, 51/09; "49/06", in force
7. 9. 2006):
* čl. 35 st. 3: 'Vijeće odlučuje o pribavljanju, korištenju, upravljanju i raspolaganju imovinom jedinice lokalne samouprave.'
* čl. 13 st. 2 alineja 5: the council 'donosi odluke o upravljanju i raspolaganju imovinom jedinice lokalne samouprave'.

**Priority.** One legal order and rank. 35/05 is narrower (real property for the work of the administration, given to other authorities),
49/06 is later (all property of the unit). *Lex prior specialis* against *lex posterior generalis*: nothing settles the pair. Neither act
has a clause on the other: čl. 58 st. 1 and 4 of 49/06 end only the law 6/95 and cantonal and municipal provisions, and st. 2 only orders
the Federation to align its laws, which was not done for 35/05. The words 'u skladu sa zakonom i drugim propisima' stand in čl. 35 st. 1,
on how property is managed, not in st. 3 on who decides, so no `yields` is set.

**The other reading.** If čl. 35 st. 3 leaves the council only the general rules on its property, the council's rules and the mayor's
single decision stand together (`no_collision_if_rules_only`). Čl. 35 st. 3 does not say so: it speaks of deciding on use and management.
-/

namespace BihLaw.Findings.Bih2282

open BihLaw

/-- What is done with the thing. -/
inductive Act where
  /-- 'privremeno korištenje' -/
  | temporaryUse
  /-- 'zakup' -/
  | lease
  /-- 'posluga' -/
  | loan
  | sale
  deriving Repr, DecidableEq

inductive Organ where
  | council
  | mayor
  deriving Repr, DecidableEq

/-- One dealing with a thing of a municipality or city. -/
structure Dealing where
  /-- 'imovina jedinice lokalne samouprave' -/
  ownedByUnit : Bool
  /-- 'nepokretne stvari za rad i smještaj' of the bodies of the administration (35/05 čl. 115 st. 1) -/
  administrationPremises : Bool
  /-- the receiver is one of the 'drugi organi vlasti' -/
  toOtherAuthority : Bool
  act : Act
  deriving Repr

/-- Who decides: on the single dealing, and on general rules for such dealings. -/
structure Decision where
  single : Organ
  rules : Organ

/-- 35/05 čl. 115 st. 2 (quoted above). Conditions: real property of the unit for the work of its administration, given to another
authority for temporary use, on lease or on loan. The limb on the unit's own bodies and the one on taking things from others are left out. -/
def mayorDecides : Norm Dealing Decision :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 35/05", article := "čl. 115 st. 2" }
    enacted := 20050628
    scope := fun d => d.ownedByUnit = true ∧ d.administrationPremises = true ∧ d.toOtherAuthority = true ∧
      (d.act = .temporaryUse ∨ d.act = .lease ∨ d.act = .loan)
    deontic := .duty fun _ c => c.single = .mayor }

/-- 49/06 čl. 35 st. 3, with čl. 13 st. 2 alineja 5 (quoted above). Condition: property of the unit; every use, management and disposal. -/
def councilDecides : Norm Dealing Decision :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 49/06, 51/09", article := "čl. 35 st. 3" }
    enacted := 20060907
    scope := fun d => d.ownedByUnit = true
    deontic := .duty fun _ c => c.single = .council }

/-- The witness: two rooms of the municipality's office building are let to a cantonal ministry. -/
def rooms : Dealing :=
  { ownedByUnit := true, administrationPremises := true, toOtherAuthority := true, act := .lease }

theorem collide : Collide mayorDecides councilDecides rooms := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, Or.inr (Or.inl rfl)⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  intro c ⟨h₁, h₂⟩
  have a : c.single = .mayor := h₁
  have b : c.single = .council := h₂
  rw [a] at b
  cases b

/-- 35/05 is the special law: a sale of the same rooms falls under 49/06 only. -/
theorem mayor_special : PrevailsBy .specialis mayorDecides councilDecides := by
  refine ⟨rfl, rfl, fun _ h => h.1, { rooms with act := .sale }, rfl, ?_⟩
  intro h
  rcases h.2.2.2 with h | h | h <;> cases h

/-- 49/06 is the later law. -/
theorem council_later : PrevailsBy .posterior councilDecides mayorDecides :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- One decision is to be taken on the letting of the two rooms: 35/05 has the mayor take it, 49/06 the council. The earlier special law
and the later general one point opposite ways. -/
theorem conflict : GenuineConflict mayorDecides councilDecides :=
  ⟨rooms, collide, unsettled_specialis_posterior mayor_special council_later⟩

/-- The reading not taken: the council only lays down the general rules on the unit's property. -/
def councilSetsRules : Norm Dealing Decision :=
  { councilDecides with deontic := .duty fun _ c => c.rules = .council }

theorem no_collision_if_rules_only (d : Dealing) : ¬ Collide mayorDecides councilSetsRules d :=
  fun h => h.2.2 ⟨.mayor, .council⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih2282
