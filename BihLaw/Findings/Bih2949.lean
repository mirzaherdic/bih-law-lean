import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2949: long single-shot weapon with smooth and rifled barrels in Srednjobosanski kanton: category B, forbidden without an approval (čl. 7 tač. b item 12, čl. 8 st. 3) vs category C, may be acquired and is only reported (čl. 7 tač. c item 2, čl. 28 st. 1)

Formalized in MH-3880. Zakon o nabavci, držanju i nošenju oružja i municije, Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22 (the
amendments are applied in `corpus/`; 10/22 wrote čl. 7 anew).

**The text.**
* čl. 7 tač. b (weapons 'za koje je potrebno odobrenje') item 12: 'dugocijevno oružje s kombinacijom glatkih i užlijebljenih cijevi za jedinačnu paljbu.'
* čl. 7 tač. c (weapons 'koje je potrebno prijaviti') item 2: 'jednostrijelno dugocijevno oružje s kombinacijom glatkih i užlijebljenih cijevi'.
  Last sentence of tač. c: 'Pravo na nabavku oružja C kategorije ostvaruje lice koje već ima dozvolu za posjedovanje i nošenje oružja.'
* čl. 8 st. 3: 'Zabranjeno je nabavljati, držati i nositi oružja B kategorije bez odgovarajuće isprave o oružju.'
* čl. 28 st. 1: 'Nabavljati i držati oružje C kategorije smije fizičko lice starije od 18 godina i pravno lice, s tim da su obavezni to prijaviti
  nadležnoj policijskoj stanici.' (St. 2: within eight days of acquiring it.)

**Modelling choices.**
* Situation: a natural person and one weapon. Conduct: whether the person acquires it. The persons of čl. 2 st. 3 (police and others under the rules of
  their service) are left out of the situation.
* **The reading of the two items.** The act defines neither 'jednostrijelno' nor 'za jedinačnu paljbu'. A gun with one smooth and one rifled barrel, each
  loaded by hand with one round, has no magazine and repeating mechanism (single-shot) and fires one round at each pull (single fire). So it is under both items, whatever
  else each may reach. That a weapon of several barrels can be 'jednostrijelno' follows from item 2 itself, which names a combination of barrels, and
  from tač. b item 10 ('jednostrijelnih olučenih (užlijebljenih) cijevi'). The two features are kept apart as two facts.
* 'Odgovarajuća isprava' for acquiring a category B weapon is the approval of čl. 11 st. 1. The person's licence for another weapon is none for this
  one; the certificate for category C (čl. 9 st. 1 tač. e) comes only after the report.
* The report (čl. 28 st. 2) is a duty after the acquisition, no condition of it.
* The last sentence of čl. 7 tač. c is encoded as a condition of the permission, so the doubt of BIH-2948 on it does not matter here.
* *Specialis*: the rules compared are those on the two categories, each a class with other weapons in it, so the conditions cross. **The main objection**:
  the comparison item against item. If 'za jedinačnu paljbu' only means 'not automatic', item 12 also has repeating guns, and item 2 is the narrower
  description. With the approval read as an exception of the ban, the permission would then be the special rule and prevail (`settled_if_item_alone`).
  Against it: the ban of čl. 8 st. 3 is written for the category, and its condition 'bez odgovarajuće isprave' is part of it
  (`crosses_even_by_item`: then the conditions cross also item against item). No clause decides; the act writes 'osim onog navedenog u …' where one item
  is to give way to another category (tač. c items 1 and 3), and not here.
* That the stricter category goes first for safety is said nowhere in the act.
-/

namespace BihLaw.Findings.Bih2949

/-- A weapon, by the facts the items used here ask for. -/
structure Weapon where
  /-- Long ('dugocijevno'). -/
  long : Bool
  /-- Smooth and rifled barrels together. -/
  combinedBarrels : Bool
  /-- 'jednostrijelno': no magazine, each barrel loaded by hand with one round. -/
  singleShot : Bool
  /-- 'za jedinačnu paljbu': fires one round at each pull. -/
  singleFire : Bool
  /-- 'repetirajuće kratko vatreno oružje' (category B item 1). -/
  repeatingShort : Bool
  /-- 'jednostrijelno kratkocijevno oružje s ivičnim paljenjem ukupne dužine najmanje 28 cm' (category C item 4). -/
  rimfireSingleShot28 : Bool
  deriving DecidableEq, Repr

structure Case where
  weapon : Weapon
  /-- 'starije od 18 godina'. -/
  over18 : Bool
  /-- Has a licence to hold and carry some other weapon (čl. 7 tač. c, last sentence). -/
  hasLicence : Bool
  /-- Has an approval to acquire this weapon (čl. 11). -/
  approval : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  | acquire
  | abstain
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article }

/-- Category B item 12. -/
def ItemB12 (w : Weapon) : Prop := w.long = true ∧ w.combinedBarrels = true ∧ w.singleFire = true

/-- Category C item 2. -/
def ItemC2 (w : Weapon) : Prop := w.long = true ∧ w.combinedBarrels = true ∧ w.singleShot = true

/-- Category B, by items 1 and 12. -/
def CategoryB (w : Weapon) : Prop := w.repeatingShort = true ∨ ItemB12 w

/-- Category C, by items 2 and 4. -/
def CategoryC (w : Weapon) : Prop := w.rimfireSingleShot28 = true ∨ ItemC2 w

/-- čl. 28 st. 1 with čl. 7 tač. c (quoted above). Conditions encoded: a category C weapon, over 18, a licence for another weapon. Allowed: to acquire it. -/
def permission : Norm Case Conduct :=
  { source := src "čl. 28 st. 1, čl. 7 tač. c"
    scope := fun s => CategoryC s.weapon ∧ s.over18 = true ∧ s.hasLicence = true
    deontic := .permission fun _ c => c = .acquire }

/-- čl. 8 st. 3 with čl. 7 tač. b (quoted above). Conditions encoded: a category B weapon, no approval for it. Compliant: not to acquire it. -/
def ban : Norm Case Conduct :=
  { source := src "čl. 8 st. 3, čl. 7 tač. b"
    scope := fun s => CategoryB s.weapon ∧ s.approval = false
    deontic := .duty fun _ c => c = .abstain }

/-- A hunting gun with one smooth and one rifled barrel, each loaded by hand with one round. -/
def combinationGun : Weapon :=
  { long := true, combinedBarrels := true, singleShot := true, singleFire := true, repeatingShort := false, rimfireSingleShot28 := false }

/-- A hunter of 30 with a licence for another rifle and no approval for this gun. -/
def witness : Case := { weapon := combinationGun, over18 := true, hasLicence := true, approval := false }

/-- The same hunter and a long single-shot rimfire pistol: category C only. -/
def rimfirePistol : Case :=
  { witness with weapon := { combinationGun with long := false, combinedBarrels := false, rimfireSingleShot28 := true } }

/-- The same hunter and a repeating handgun: category B only. -/
def revolver : Case :=
  { witness with weapon := { combinationGun with long := false, combinedBarrels := false, singleShot := false, repeatingShort := true } }

theorem collide : Collide permission ban witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl, rfl⟩, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inr ⟨rfl, rfl, rfl⟩, rfl⟩, .acquire, rfl, fun h => Conduct.noConfusion h⟩

/-- The witness in words: a hunter of 30 with a licence for a rifle buys a gun with one smooth and one rifled barrel, without an approval. It is a
category C weapon, which čl. 28 st. 1 lets them acquire and report; it is a category B weapon, which čl. 8 st. 3 forbids them to acquire. Each
rule covers other weapons too, both stand in one act and no clause orders them: the conflict is genuine. -/
theorem conflict : GenuineConflict permission ban :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := rimfirePistol) ⟨Or.inl rfl, rfl, rfl⟩
        (fun h => h.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.1)))
      (not_moreSpecific_of (t := revolver) ⟨Or.inl rfl, rfl⟩
        (fun h => h.1.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h.1)))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Controls and readings not taken -/

/-- With the approval in hand nothing collides. -/
theorem no_collision_with_approval (s : Case) (h : s.approval = true) : ¬ Collide permission ban s :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- The permission cut down to item 2. -/
def permissionItem : Norm Case Conduct :=
  { permission with scope := fun s => ItemC2 s.weapon ∧ s.over18 = true ∧ s.hasLicence = true }

/-- The ban cut down to item 12. -/
def banItem : Norm Case Conduct := { ban with scope := fun s => ItemB12 s.weapon ∧ s.approval = false }

/-- Item against item, with the ban's own condition on the document, neither rule is narrower: a buyer with the approval, a buyer under 18. -/
theorem crosses_even_by_item : ¬ MoreSpecific permissionItem banItem ∧ ¬ MoreSpecific banItem permissionItem :=
  ⟨not_moreSpecific_of (t := { witness with approval := true }) ⟨⟨rfl, rfl, rfl⟩, rfl, rfl⟩ (fun h => Bool.noConfusion h.2),
    not_moreSpecific_of (t := { witness with over18 := false }) ⟨⟨rfl, rfl, rfl⟩, rfl⟩ (fun h => Bool.noConfusion h.2.1)⟩

/-- The ban of item 12 with the approval as an exception. -/
def banItemExcept : Norm Case Conduct :=
  { ban with
    scope := fun s => ItemB12 s.weapon
    exceptions := [{ source := src "čl. 8 st. 3, čl. 11 st. 1", holds := fun s => s.approval = true }] }

/-- The permission of item 2, if every single-shot weapon also fires single rounds. -/
def permissionItemFires : Norm Case Conduct :=
  { permission with scope := fun s => (ItemC2 s.weapon ∧ s.weapon.singleFire = true) ∧ s.over18 = true ∧ s.hasLicence = true }

/-- On that reading the permission is the narrower rule and prevails. The main objection. -/
theorem settled_if_item_alone : Settled permissionItemFires banItemExcept :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1.1, h.1.1.2.1, h.1.2⟩, { witness with over18 := false }, ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih2949
