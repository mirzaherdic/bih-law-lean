import BihLaw.Defeasible

/-!
# BIH-2919 (rejected): a long repeating hunting rifle is a prohibited weapon in Kanton Sarajevo (weapons law čl. 6 st. 1 tač. a item 11, čl. 7 st. 1) vs game may be shot only with a rifle with a rifled barrel or a shotgun (FBiH Zakon o lovstvu čl. 54)

Decided in MH-2044. **The cantonal law** (Službene novine Kantona Sarajevo 18/26):
* čl. 6 st. 1 tač. a item 11, category A: 'ostalo vatreno oružje koje nije obuhvaćeno kategorijama A1, B, C ili D';
* čl. 6 st. 1 tač. c, category B, item 8: 'repetirajuće i poluautomatsko dugocijevno vatreno oružje sa glatkom ili užljebljenom cijevi ukupne dužine do 60 cm'; item 11: 'dugo vatreno oružje sa jednostrukim okidanjem i glatkim cijevima stavljeno na tržište 14. septembra 2018. godine ili nakon tog datuma';
* čl. 7 st. 1: 'Zabranjeno je nabavljanje, posjedovanje, držanje ili nošenje … kategorije A, osim ako ovim zakonom nije drugačije propisano.';
* čl. 83 st. 1: 'Isprave o oružju izdate u skladu sa odredbama propisa koji se stavlja van snage ovim zakonom ostaju važeći …'; čl. 2 st. 3: who lives outside the canton 'ima pravo nošenja oružja i municije na području Kantona Sarajevo uz odgovarajuću važeću ispravu za nošenje izdatu od nadležnog organa'.

**The federal hunting law** (4/06, 8/10, 81/14):
* čl. 54 st. 1: 'Odstrjel divljači dozvoljen je samo lovačkom puškom kuglaricom sa izolučenom cijevi i puškom sačmaricom.' St. 2: bear, ibex, mouflon, roe deer and chamois 'samo lovačkom puškom kuglaricom sa izolučenom cijevi'.

**The category.** The literal reading of the candidate holds: a repeating rifle with a barrel of 65 cm is in no permitted category, whether 'do 60 cm' measures the barrel or the weapon (`witness_prohibited`). The barrel is the better reading: a long weapon is by čl. 5 st. 1 tač. a
items 5 and 6 one longer than 60 cm in all, so on the other reading item 8 would describe no weapon (`whole_weapon_reading_empty`).

**Why nothing collides.** Čl. 54 st. 1 and 2 say with what game may be shot ('samo'); they do not say who may hold which weapon.
* What the law punishes under st. 1 is shooting game 'nelovačkim oružjem' (čl. 84 st. 1 tač. 4), so st. 1 works as a ban on other means. The law's subject (čl. 1) does not include acquiring, holding or carrying weapons.
* It takes the permit to hold and carry from elsewhere: čl. 86 st. 3 'oduzimanje dozvole za držanje i nošenje oružja', čl. 75 st. 4 'koje ispunjava uslove za nošenje oružja'.
So čl. 54 and the weapons law limit the hunter side by side. Whoever shoots roe deer with a rifle of category B keeps both (`roe_deer_hunt_keeps_both`).

**Read as a permission**, čl. 54 still reaches only a weapon held under a valid document, and where there is one the cantonal law does not prohibit the weapon (čl. 7 st. 1, 'osim ako …', with čl. 83 st. 1 and čl. 2 st. 3). So that reading gives no collision either (`no_collision_if_document_presupposed`).

**This is an inference**: čl. 54 has no words 'ako je oružje nabavljeno u skladu sa zakonom'. The reading not taken, a permission to shoot with such a rifle whatever the weapons law says, is kept as a control (`conflict_if_free_permission`): it would also set aside every permit for a hunting rifle.

The model covers long repeating and single-shot weapons only: semi-automatic ones are banned for hunting (čl. 54 st. 3), and so are smooth-bore ones for more than two rounds, which the situation leaves out. Combined weapons (category B item 7) are left out too.
-/

namespace BihLaw.Findings.Bih2919

open BihLaw

inductive Action where
  | repeating
  | singleShot
  deriving DecidableEq, Repr

structure Weapon where
  action : Action
  /-- 'užljebljena', 'izolučena cijev' -/
  rifled : Bool
  barrelCm : Nat
  totalCm : Nat
  /-- put on the market on or after 14 September 2018 (category B item 11) -/
  marketedSince2018 : Bool
  deriving DecidableEq, Repr

/-- Čl. 5 st. 1 tač. a items 5, 6: short is 'čija cijev nije duža od 30 cm ili čija ukupna dužina oružja ne prelazi 60 cm'; long is every other. -/
def Weapon.Long (w : Weapon) : Prop := ¬ (w.barrelCm ≤ 30 ∨ w.totalCm ≤ 60)

/-- What 'ukupne dužine do 60 cm' (category B item 8) measures. -/
inductive LengthOf where
  | barrel
  | wholeWeapon
  deriving DecidableEq, Repr

def LengthOf.cm : LengthOf → Weapon → Nat
  | .barrel, w => w.barrelCm
  | .wholeWeapon, w => w.totalCm

/-- Category B for a long weapon of this model: item 8 or item 11. A1 and the other items of B, C and D name none of them. -/
def CategoryB (r : LengthOf) (w : Weapon) : Prop :=
  (w.action = .repeating ∧ r.cm w ≤ 60) ∨ (w.action = .singleShot ∧ w.rifled = false ∧ w.marketedSince2018 = true)

/-- A hunter with a weapon in a hunting ground in the canton, entitled to hunt (čl. 55, 56 of the hunting law). -/
structure Case where
  weapon : Weapon
  /-- bear, ibex, mouflon, roe deer or chamois (čl. 54 st. 2) -/
  rifleOnlyGame : Bool
  /-- a valid document for this weapon: issued before the new law (čl. 83 st. 1), or by the authority of the hunter's home outside the canton (čl. 2 st. 3) -/
  validDocument : Bool
  deriving DecidableEq, Repr

/-- What the hunter does. -/
structure Conduct where
  /-- holds or carries the weapon of the case -/
  carries : Bool
  /-- shoots game with it -/
  shootsWithIt : Bool
  /-- shoots game with another weapon, if any -/
  shootsWithOther : Option Weapon
  deriving DecidableEq, Repr

/-- Čl. 54 st. 1 and 2: a rifled barrel for every game; a shotgun only outside st. 2. -/
def MeansAllowed (s : Case) (w : Weapon) : Prop := w.rifled = true ∨ s.rifleOnlyGame = false

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 6 st. 1 tač. a, čl. 7 st. 1" }

def huntingSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o lovstvu", gazette := "Službene novine Federacije BiH 4/06, 8/10, 81/14", article := "čl. 54 st. 1, 2" }

/-- 'Osim ako ovim zakonom nije drugačije propisano' (čl. 7 st. 1): čl. 83 st. 1 and čl. 2 st. 3, quoted above. -/
def documented : Exception Case := { source := { ksSource with article := "čl. 83 st. 1, čl. 2 st. 3" }, holds := fun s => s.validDocument = true }

/-- Čl. 7 st. 1 with čl. 6 st. 1 tač. a item 11. Condition: a long weapon in no permitted category. Forbidden: holding, carrying and so shooting with it; a second weapon of that kind is forbidden alike. -/
def ban (r : LengthOf) : Norm Case Conduct :=
  { source := ksSource
    scope := fun s => s.weapon.Long ∧ ¬ CategoryB r s.weapon
    exceptions := [documented]
    deontic := .duty fun _ c => c.carries = false ∧ c.shootsWithIt = false ∧ ∀ w, c.shootsWithOther = some w → ¬ (w.Long ∧ ¬ CategoryB r w) }

/-- Čl. 54 st. 1 and 2 as a limit on the means: whatever game is shot with is a weapon they name. -/
def hunting : Norm Case Conduct :=
  { source := huntingSource
    scope := fun _ => True
    deontic := .duty fun s c => (c.shootsWithIt = true → MeansAllowed s s.weapon) ∧ ∀ w, c.shootsWithOther = some w → MeansAllowed s w }

/-- A repeating rifle with a barrel of 56 cm, 107 cm in all: category B item 8, by the barrel. -/
def categoryBRifle : Weapon := ⟨.repeating, true, 56, 107, true⟩

/-- The hunter leaves the prohibited rifle and shoots the game, roe deer too, with a rifle of category B: both laws are kept. -/
theorem roe_deer_hunt_keeps_both (s : Case) :
    (categoryBRifle.Long ∧ CategoryB .barrel categoryBRifle) ∧
      (∀ f g, (ban .barrel).deontic = .duty f → hunting.deontic = .duty g →
        f s ⟨false, false, some categoryBRifle⟩ ∧ g s ⟨false, false, some categoryBRifle⟩) := by
  have hb : CategoryB .barrel categoryBRifle := Or.inl ⟨rfl, by decide⟩
  refine ⟨⟨by unfold Weapon.Long; decide, hb⟩, ?_⟩
  intro f g hf hg
  cases hf; cases hg
  refine ⟨⟨rfl, rfl, ?_⟩, ⟨fun h => Bool.noConfusion h, ?_⟩⟩
  · intro w hw; cases hw; exact fun h => h.2 hb
  · intro w hw; cases hw; exact Or.inl rfl

theorem no_collision (r : LengthOf) (s : Case) : ¬ Collide hunting (ban r) s :=
  fun h => h.2.2 ⟨false, false, none⟩
    ⟨⟨fun h => Bool.noConfusion h, fun _ h => nomatch h⟩, rfl, rfl, fun _ h => nomatch h⟩

/-- On either reading of 'do 60 cm' the two norms are in no genuine conflict. -/
theorem not_genuine (r : LengthOf) : ¬ GenuineConflict hunting (ban r) :=
  fun ⟨s, h⟩ => no_collision r s h.1

/-! ## The category -/

/-- A bolt-action rifle with a rifled barrel of 65 cm, 115 cm in all; roe deer; no document yet. -/
def witness : Case := ⟨⟨.repeating, true, 65, 115, true⟩, true, false⟩

/-- It is in category A on both readings of 'do 60 cm', and the ban governs it. -/
theorem witness_prohibited (r : LengthOf) : (ban r).applies witness := by
  refine ⟨⟨by unfold Weapon.Long; decide, ?_⟩, ?_⟩
  · intro h
    rcases h with ⟨_, h⟩ | ⟨h, _⟩
    · cases r
      · exact absurd h (by decide)
      · exact absurd h (by decide)
    · cases h
  · intro e he
    cases List.mem_singleton.1 he
    exact fun h => Bool.noConfusion h

/-- If 'do 60 cm' measured the whole weapon, item 8 would describe no long weapon at all. -/
theorem whole_weapon_reading_empty (w : Weapon) (h : w.Long) : ¬ LengthOf.wholeWeapon.cm w ≤ 60 :=
  fun hc => h (Or.inr hc)

/-! ## Čl. 54 as a permission -/

/-- Čl. 54 as a permission for a weapon held under a valid document ('dozvole za držanje i nošenje oružja', čl. 86 st. 3). -/
def permissionWithDocument : Norm Case Conduct :=
  { source := huntingSource
    scope := fun s => MeansAllowed s s.weapon ∧ s.validDocument = true
    deontic := .permission fun _ c => c.carries = true ∧ c.shootsWithIt = true ∧ c.shootsWithOther = none }

/-- With a valid document the canton does not prohibit the weapon; without one čl. 54 permits nothing. -/
theorem no_collision_if_document_presupposed (r : LengthOf) : ¬ GenuineConflict permissionWithDocument (ban r) :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (Or.inr ⟨documented, List.mem_singleton.2 rfl, h.1.1.1.2⟩) h

/-- Control: čl. 54 as a permission whatever the weapons law says. -/
def freePermission : Norm Case Conduct :=
  { source := huntingSource
    scope := fun s => MeansAllowed s s.weapon
    deontic := .permission fun _ c => c.carries = true ∧ c.shootsWithIt = true ∧ c.shootsWithOther = none }

/-- The reading not taken: the conflict would be genuine, on both readings of 'do 60 cm'. -/
theorem conflict_if_free_permission (r : LengthOf) : GenuineConflict freePermission (ban r) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl (Or.inl rfl), witness_prohibited r,
    ⟨true, true, none⟩, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2919
