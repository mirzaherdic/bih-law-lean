import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2897: firing rockets in a public place without approval: 200–600 KM (ŽP Zakon o prekršajima protiv javnog reda i mira čl. 8 st. 3 tač. i) vs 300–900 KM (čl. 8 st. 5 tač. l)

Formalized in MH-2849, on the shape of BIH-0096 and BIH-0274 (two fine ranges for one misdemeanour).

**The law**: Zakon o prekršajima protiv javnog reda i mira, Narodne novine Županije Posavske 2/16, 18/21 (18/21 changes čl. 4 only), in force 27. 4. 2016.
* čl. 6 st. 1: '… pirotehnička sredstva koristiti na javnim mjestima u skladu sa odredbama ovog i drugih zakona.'
* čl. 8 st. 3: 'Novčanom kaznom od 200,00 do 600,00 KM će se kazniti za prekršaj: … i) tko na javnom mjestu posjeduje, pali, ustupa, prodaje, kupuje ili nudi
  pirotehnička sredstva bez odobrenja nadležnog tijela,'
* čl. 8 st. 5: 'Novčanom kaznom od 300,00 do 900,00 će se kazniti za prekršaj: … l) tko protivno propisima ili u vrijeme kada to nije dozvoljeno pali rakete ili
  sličan eksplozivan materijal ili na drugi način narušava mir i sigurnost građana'. St. 5 prints no currency; KM is read from the other paragraphs.
* Čl. 8 is for natural persons; legal and responsible persons have čl. 9.

**Does 'bez odobrenja' make tač. i the narrower one?** No. Lighting without the approval is one way of acting 'protivno propisima', so on that point tač. i is
narrower; but it covers every pyrotechnic article, tač. l only rockets and similar explosive material. Tač. l has no public place and adds the hours when firing
is not allowed. 'Ili na drugi način narušava mir i sigurnost građana' makes the firing one way of disturbing the peace and safety of citizens: read as a
condition here, and the witness meets it. The conditions cross also when only the lighting of tač. i and only the rockets of tač. l are compared
(`conflict_lighting_alone`), with that condition or without it (`conflict_if_firing_enough`).

**Readings not taken.** If every pyrotechnic article were 'sličan eksplozivan materijal' and the firing were enough, the lighting limb of tač. i would be the
narrower rule and prevail (`settled_if_every_article_explosive`). Against it: tač. l names rockets and what is like them, tač. i 'pirotehnička sredstva' in
general, and čl. 6 st. 4 names torches beside them. If the two are two misdemeanours, each has its own fine (FBiH Zakon o prekršajima, Službene novine
Federacije BiH 63/14, 19/25, čl. 24 st. 1): `no_collision_if_two`. Read as one (čl. 2 st. 1): the rule broken by the firing is the one that asks for the
approval, so the same person breaks it once with the same rocket. An inference: tač. l may guard safety and tač. i the approval.

A range is read as in BIH-0096: a permission to fine within it and a duty to stay within it. Čl. 19 (mitigation) lowers only a minimum and plays no part.
-/

namespace BihLaw.Findings.Bih2897

/-- What is done with the article. -/
inductive Dealing where
  /-- 'pali'. -/
  | lights
  /-- 'posjeduje, ustupa, prodaje, kupuje ili nudi'. -/
  | other
  deriving Repr, DecidableEq

structure Act where
  /-- A natural person fined for their own act (čl. 8). -/
  natural : Bool
  publicPlace : Bool
  dealing : Dealing
  /-- 'rakete ili sličan eksplozivan materijal'; else another pyrotechnic article (a fountain, a torch, a sparkler). -/
  rocketOrLike : Bool
  /-- With the 'odobrenje nadležnog tijela'. -/
  approved : Bool
  /-- Against another rule on firing ('protivno propisima'), the missing approval apart. -/
  otherRuleBroken : Bool
  /-- 'u vrijeme kada to nije dozvoljeno'. -/
  forbiddenHour : Bool
  /-- 'narušava mir i sigurnost građana'. -/
  disturbsPeaceSafety : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira",
    gazette := "Narodne novine Županije Posavske 2/16, 18/21", article }

/-- 'protivno propisima': in a public place the missing approval breaks the rules too (čl. 6 st. 1, čl. 8 st. 3 tač. i). -/
def AgainstRules (s : Act) : Prop := s.otherRuleBroken = true ∨ (s.publicPlace = true ∧ s.approved = false)

/-- Čl. 8 st. 3 tač. i (quoted above). Conditions: a natural person, a public place, any of the listed dealings with a pyrotechnic article, no approval.
Compliant: 200 to 600 KM. -/
def noApproval : Norm Act FineKM :=
  { source := src "čl. 8 st. 3 tač. i"
    enacted := 20160427
    scope := fun s => s.natural = true ∧ s.publicPlace = true ∧ s.approved = false
    deontic := .duty fun _ c => 200 ≤ c ∧ c ≤ 600 }

/-- Čl. 8 st. 5 tač. l (quoted above), as to firing. Conditions: a natural person, rockets or similar explosive material lit, against the rules or at a forbidden
hour, the peace and safety of citizens disturbed. Allowed: 300 to 900 KM. -/
def rockets : Norm Act FineKM :=
  { source := src "čl. 8 st. 5 tač. l"
    enacted := 20160427
    scope := fun s => s.natural = true ∧ s.dealing = .lights ∧ s.rocketOrLike = true ∧ (AgainstRules s ∨ s.forbiddenHour = true) ∧
      s.disturbsPeaceSafety = true
    deontic := .permission fun _ c => 300 ≤ c ∧ c ≤ 900 }

/-- Rockets fired in a square among people, without approval, at an hour that is not forbidden. -/
def square : Act :=
  { natural := true, publicPlace := true, dealing := .lights, rocketOrLike := true, approved := false, otherRuleBroken := false,
    forbiddenHour := false, disturbsPeaceSafety := true }

/-- A fountain lit in the square without approval. -/
def fountain : Act := { square with rocketOrLike := false }

/-- Rockets fired from a private field at a forbidden hour. -/
def field : Act := { square with publicPlace := false, forbiddenHour := true }

/-- The witness in words: someone fires rockets in a square among people without the authority's approval. That is lighting pyrotechnic articles without approval
(tač. i) and firing rockets against the rules (tač. l). The court may fine them 800 KM under tač. l; tač. i stops at 600 KM. The conditions cross (`fountain`,
`field`), it is one act, and no clause orders the items. -/
theorem conflict : GenuineConflict rockets noApproval :=
  ⟨square,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [rockets, AgainstRules, square]),
      Norm.applies_of_no_exceptions rfl (by simp [noApproval, square]),
      800, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := field) (by simp [rockets, field, square]) (by simp [noApproval, field, square]))
      (not_moreSpecific_of (t := fountain) (by simp [noApproval, fountain, square]) (by simp [rockets, fountain, square]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Other divisions and readings -/

/-- Tač. i with its limb on lighting only. -/
def lightingAlone : Norm Act FineKM :=
  { noApproval with scope := fun s => noApproval.scope s ∧ s.dealing = .lights }

theorem conflict_lighting_alone : GenuineConflict rockets lightingAlone :=
  ⟨square,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [rockets, AgainstRules, square]),
      Norm.applies_of_no_exceptions rfl (by simp [lightingAlone, noApproval, square]),
      800, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := field) (by simp [rockets, field, square]) (by simp [lightingAlone, noApproval, field, square]))
      (not_moreSpecific_of (t := fountain) (by simp [lightingAlone, noApproval, fountain, square]) (by simp [rockets, fountain, square]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Tač. l if the firing is enough, without a disturbance of peace and safety. -/
def firingEnough : Norm Act FineKM :=
  { rockets with
    scope := fun s => s.natural = true ∧ s.dealing = .lights ∧ s.rocketOrLike = true ∧ (AgainstRules s ∨ s.forbiddenHour = true) }

theorem conflict_if_firing_enough : GenuineConflict firingEnough lightingAlone :=
  ⟨square,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [firingEnough, AgainstRules, square]),
      Norm.applies_of_no_exceptions rfl (by simp [lightingAlone, noApproval, square]),
      800, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := field) (by simp [firingEnough, field, square]) (by simp [lightingAlone, noApproval, field, square]))
      (not_moreSpecific_of (t := fountain) (by simp [lightingAlone, noApproval, fountain, square]) (by simp [firingEnough, fountain, square]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Tač. l if, besides, every pyrotechnic article were 'sličan eksplozivan materijal'. -/
def everyArticle : Norm Act FineKM :=
  { rockets with scope := fun s => s.natural = true ∧ s.dealing = .lights ∧ (AgainstRules s ∨ s.forbiddenHour = true) }

/-- Then lighting without approval in a public place is the narrower rule and prevails: 200 to 600 KM. -/
theorem settled_if_every_article_explosive : Settled lightingAlone everyArticle :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.1, h.2, Or.inl (Or.inr ⟨h.1.2.1, h.1.2.2⟩)⟩,
      field, by simp [everyArticle, field, square], by simp [lightingAlone, noApproval, field, square]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1)

'Ukoliko okrivljeni jednom ili sa više radnji počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini prekršaj …' -/

inductive Item where
  | noApproval
  | rockets
  deriving Repr, DecidableEq

/-- A fine fixed for one of two misdemeanours. -/
structure Fixing where
  item : Item
  amount : FineKM
  deriving Repr, DecidableEq

def noApprovalIfTwo : Norm Act Fixing :=
  { source := noApproval.source, scope := noApproval.scope
    deontic := .duty fun _ f => f.item = .noApproval → 200 ≤ f.amount ∧ f.amount ≤ 600 }

def rocketsIfTwo : Norm Act Fixing :=
  { source := rockets.source, scope := rockets.scope
    deontic := .permission fun _ f => f.item = .rockets ∧ 300 ≤ f.amount ∧ f.amount ≤ 900 }

theorem no_collision_if_two (s : Act) : ¬ Collide rocketsIfTwo noApprovalIfTwo s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun h' => Item.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2897
