import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2283: who lets a municipality's real property to another authority in Zapadnohercegovački kanton, the mayor (ZOTU čl. 103 st. 2) or the council (FBiH 49/06 čl. 35 st. 3)

Formalized in MH-1704, after BIH-2282, the same pair within federal law.

Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj (Narodne novine Županije Zapadnohercegovačke 9/06, 6/20; "ZOTU"):
* čl. 103 st. 2 (wording of 6/20, in force 19. 3. 2020): 'Vlada Županije, a u gradu, odnosno općini gradonačelnik, odnosno općinski
  načelnik, odlučuju o davanju ili uzimanju nepokretnih stvari u zakup ili na poslugu tijelima uprave, upravnim organizacijama i drugim
  tijelima vlasti uz naknadu ili bez naknade, o čemu se donosi posebna odluka, a prava i dužnosti se utvrđuju ugovorom.'

Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine (Službene novine Federacije BiH 49/06, 51/09; "49/06"):
* čl. 35 st. 3: 'Vijeće odlučuje o pribavljanju, korištenju, upravljanju i raspolaganju imovinom jedinice lokalne samouprave.'
* čl. 13 st. 2 alineja 5: the council 'donosi odluke o upravljanju i raspolaganju imovinom jedinice lokalne samouprave'.
* čl. 58 st. 4: contrary provisions of cantonal laws on local self-government ended when it entered into force (7. 9. 2006). It does not
  reach a paragraph written in 2020 in a law on the administration, so it is no clause that settles this pair.

**Priority.** A cantonal and a federal act: neither the later nor the special rule orders them, and neither yields.

**What it depends on.** FBiH 35/05 čl. 115 st. 2 has nearly the cantonal rule (`agrees_with_35_05`). BIH-2282 proves that within federal law
nothing settles it against 49/06 čl. 35 st. 3. If the special 35/05 were held to survive, it would take these lettings out of čl. 35 st. 3 and
nothing would be left here (`no_conflict_if_35_05_survives`).
-/

namespace BihLaw.Findings.Bih2283

open BihLaw

/-- What is done with the thing. -/
inductive Act where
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

/-- One dealing with a thing of a municipality or city in the canton. -/
structure Dealing where
  /-- 'imovina jedinice lokalne samouprave' -/
  ownedByUnit : Bool
  /-- 'nepokretne stvari' (ZOTU čl. 103) -/
  realProperty : Bool
  /-- it serves the work of the unit's administration (35/05 čl. 115 st. 1; ZOTU čl. 103 st. 1) -/
  administrationPremises : Bool
  /-- the receiver is one of the 'druga tijela vlasti' -/
  toOtherAuthority : Bool
  act : Act
  deriving Repr

/-- ZOTU čl. 103 st. 2 (quoted above). Conditions: real property for the work of the administration (the matter of the article and of
chapter XI, 'sredstva za rad'), given to another authority on lease or loan. The limbs on the unit's own bodies and on taking are left out. -/
def mayorDecides : Norm Dealing Organ :=
  { source := { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
                act := "Zakon o organizaciji tijela uprave u Županiji Zapadnohercegovačkoj",
                gazette := "Narodne novine Županije Zapadnohercegovačke 9/06, 6/20", article := "čl. 103 st. 2" }
    enacted := 20200319
    scope := fun d => d.ownedByUnit = true ∧ d.realProperty = true ∧ d.administrationPremises = true ∧ d.toOtherAuthority = true ∧
      (d.act = .lease ∨ d.act = .loan)
    deontic := .duty fun _ o => o = .mayor }

/-- 49/06 čl. 35 st. 3, with čl. 13 st. 2 alineja 5 (quoted above). Condition: property of the unit. -/
def councilDecides : Norm Dealing Organ :=
  { source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o principima lokalne samouprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 49/06, 51/09", article := "čl. 35 st. 3" }
    enacted := 20060907
    scope := fun d => d.ownedByUnit = true
    deontic := .duty fun _ o => o = .council }

/-- The witness: two rooms of the municipality's office building are let to a cantonal ministry. -/
def rooms : Dealing :=
  { ownedByUnit := true, realProperty := true, administrationPremises := true, toOtherAuthority := true, act := .lease }

/-- One decision is to be taken on the letting: the cantonal law has the mayor take it, the federal law the council. -/
theorem conflict : GenuineConflict mayorDecides councilDecides := by
  refine ⟨rooms, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩
  intro o ⟨h₁, h₂⟩
  have a : o = .mayor := h₁
  have b : o = .council := h₂
  rw [a] at b
  cases b

/-- FBiH 35/05 čl. 115 st. 2: '… općinski načelnik, odnosno gradonačelnik odlučuju o … davanju tih stvari na privremeno korištenje, u
zakup, ili na poslugu drugim organima vlasti'; here for lease and loan, the cases of the cantonal paragraph. -/
def federalMayor : Norm Dealing Organ :=
  { mayorDecides with
    source := { jurisdiction := .fbih, rank := .law,
                act := "Zakon o organizaciji organa uprave u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 35/05", article := "čl. 115 st. 2" }
    enacted := 20050628 }

theorem agrees_with_35_05 (d : Dealing) : ¬ Collide mayorDecides federalMayor d :=
  fun h => h.2.2 .mayor ⟨rfl, rfl⟩

/-- The reading not taken: the special 35/05 čl. 115 st. 2 survives the later 49/06 and takes its cases out of čl. 35 st. 3. -/
def councilUnless35_05 : Norm Dealing Organ :=
  { councilDecides with exceptions := [{ source := federalMayor.source, holds := federalMayor.scope }] }

theorem no_conflict_if_35_05_survives : ¬ GenuineConflict mayorDecides councilUnless35_05 := by
  intro ⟨_, hg⟩
  exact not_genuine_of_defeated (Or.inr ⟨_, List.mem_singleton.2 rfl, hg.1.1.1⟩) hg

end BihLaw.Findings.Bih2283
