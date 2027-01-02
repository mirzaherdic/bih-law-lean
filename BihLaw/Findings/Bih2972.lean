import BihLaw.Defeasible

/-!
# BIH-2972: threatening a person's life with a gun in public in Srednjobosanski kanton: at most 1.000 KM for a threat (Zakon o prekršajima protiv javnog reda i mira čl. 8 tač. ć, čl. 9 tač. b) vs up to 1.500 KM for unauthorised use of a weapon (čl. 8 tač. nj, čl. 4 tač. c, čl. 9 tač. c)

Formalized in MH-2852, on the shape of BIH-0096 and BIH-2897 (two fine ranges for one misdemeanour).

**The law**: Zakon o prekršajima protiv javnog reda i mira Kantona Središnja Bosna, Službene novine Srednjobosanskog kantona 3/10.
* čl. 8 tač. ć: 'tko ugrožava sigurnost ili izaziva osjećaj ugroženosti druge osobe prijetnjom da će napasti na njezin život ili tijelo.'
* čl. 9 tač. b: 'od 200,00 KM do 1.000,00 KM' for čl. 8 tač. ć.
* čl. 8 tač. nj: 'tko neovlašteno uporabi oružje kojim može ugroziti sigurnost ljudi ili imovine ili izazove osjećaj uznemirenosti ili negodovanja građana;'
* čl. 4 tač. c: '„Neovlaštena uporaba oružja“ je ispaljivanje hitaca iz oružja, prijetnja oružjem, rukovanje oružjem ili pokazivanje oružja na javnom mjestu;'
* čl. 9 tač. c: 'od 300,00 KM do 1.500,00 KM' for čl. 8 tač. nj.

**Which conditions are compared.** Firing, threatening, handling and showing are different facts, so the limb 'prijetnja oružjem' is also compared alone
(`docs/method/conflicts--fines-and-penalties.md`, "Two fine ranges for one act"). The conditions cross on both divisions (`conflict`, `conflict_threat_alone`):
tač. ć covers a threat in words, without a weapon; 'prijetnja oružjem' names no target, so it covers a gun pointed at a car or a dog with the words 'I will
shoot it', which is no threat to attack anyone's life or body. Tač. nj itself speaks of 'imovine'.

**Readings not taken.** If threats with a weapon at a person were a rule of their own inside tač. nj, that rule would be the narrower one and prevail
(`settled_if_threats_at_persons_apart`); the law does not divide the limb so. If they are two misdemeanours, each has its own fine (FBiH Zakon o
prekršajima, Službene novine Federacije BiH 63/14, 19/25, čl. 24 st. 1): `no_collision_if_two`. Read as one (čl. 2 st. 1 and 2): the same person, the same
gesture, the same fear; čl. 4 tač. c names the threat itself as the use of the weapon. An inference: tač. nj may guard everyone's safety, tač. ć the person's.

**The canton's later weapons law** (Zakon o nabavci, držanju i nošenju oružja i municije 12/14, 9/15, 10/22) bans the use of weapons in public (čl. 34 st. 2) and
names no fine for that paragraph. It fines carrying a weapon in public 'na način kojim se može izazvati osjećaj fizičke ugroženosti' (čl. 30 st. 6, čl. 74 st. 1
tač. f) with 50 to 500 KM. It keeps 'nošenje' (čl. 30) apart from 'upotreba' (čl. 34), so pointing a gun at someone is not read as carrying. If it were, and were the
same misdemeanour, the later law would prevail over both items (`both_give_way_if_threat_is_carrying`).

A range is read as in BIH-0096: a permission to fine within it and a duty to stay within it. Čl. 19 of the FBiH law (mitigation) lowers only a minimum, and the
witness lies above a ceiling. Every case is a culpable and unlawful act of an adult natural person (FBiH Zakon o prekršajima čl. 2 st. 2 and 3).
-/

namespace BihLaw.Findings.Bih2972

/-- What the person does. -/
inductive Deed where
  /-- 'prijetnja'. -/
  | threatens
  /-- 'ispaljivanje hitaca'. -/
  | fires
  /-- 'rukovanje'. -/
  | handles
  /-- 'pokazivanje'. -/
  | shows
  deriving Repr, DecidableEq

/-- What the threat is aimed at. -/
inductive Target where
  /-- An attack 'na … život ili tijelo' of another person. -/
  | lifeOrBody
  /-- A thing or an animal only. -/
  | property
  /-- No threat. -/
  | none
  deriving Repr, DecidableEq

structure Act where
  deed : Deed
  target : Target
  /-- Done with a weapon. -/
  weapon : Bool
  /-- 'na javnom mjestu' (čl. 3). -/
  publicPlace : Bool
  /-- 'ugrožava sigurnost ili izaziva osjećaj ugroženosti druge osobe'. -/
  personEndangeredOrAfraid : Bool
  /-- The weapon is one 'kojim može ugroziti sigurnost ljudi ili imovine'. -/
  weaponCanEndanger : Bool
  /-- 'izazove osjećaj uznemirenosti ili negodovanja građana'. -/
  citizensAlarmed : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o prekršajima protiv javnog reda i mira Kantona Središnja Bosna",
    gazette := "Službene novine Srednjobosanskog kantona 3/10", article }

/-- Čl. 8 tač. ć with čl. 9 tač. b (quoted above). Conditions: a threat to attack another person's life or body that endangers that person's safety or makes them
feel in danger. The item names no place; `conflict_if_public_only` adds the public place of čl. 2. Compliant: 200 to 1.000 KM. The day of issue 3/10 is not
known (the law is of 9. 2. 2010); within one act the date decides nothing. -/
def threat : Norm Act FineKM :=
  { source := src "čl. 8 tač. ć, čl. 9 tač. b"
    enacted := 20100301
    scope := fun s => s.deed = .threatens ∧ s.target = .lifeOrBody ∧ s.personEndangeredOrAfraid = true
    deontic := .duty fun _ c => 200 ≤ c ∧ c ≤ 1000 }

/-- Čl. 8 tač. nj with čl. 4 tač. c and čl. 9 tač. c (quoted above). Conditions: a weapon fired, used for a threat, handled or shown, in a public place; the
weapon can endanger people or property, or citizens are alarmed. Allowed: 300 to 1.500 KM. -/
def weaponUse : Norm Act FineKM :=
  { source := src "čl. 8 tač. nj, čl. 4 tač. c, čl. 9 tač. c"
    enacted := 20100301
    scope := fun s => s.weapon = true ∧ s.publicPlace = true ∧ (s.weaponCanEndanger = true ∨ s.citizensAlarmed = true)
    deontic := .permission fun _ c => 300 ≤ c ∧ c ≤ 1500 }

/-- A gun pointed at a neighbour in the street with the words 'I will shoot you'. -/
def street : Act :=
  { deed := .threatens, target := .lifeOrBody, weapon := true, publicPlace := true, personEndangeredOrAfraid := true,
    weaponCanEndanger := true, citizensAlarmed := true }

/-- The same words in the street without a weapon. -/
def words : Act := { street with weapon := false, weaponCanEndanger := false }

/-- A gun pointed at the neighbour's empty car with the words 'I will shoot it'. -/
def car : Act := { street with target := .property }

/-- The witness in words: in a street someone points a gun at a neighbour and says they will shoot them. That is a threat to attack a person's life (tač. ć) and a
threat with a weapon in a public place (tač. nj with čl. 4 tač. c). The court may fine them 1.300 KM under tač. nj; tač. ć stops at 1.000 KM. The conditions
cross (`words`, `car`), it is one act, and no clause orders the items. -/
theorem conflict : GenuineConflict weaponUse threat :=
  ⟨street,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [weaponUse, street]),
      Norm.applies_of_no_exceptions rfl (by simp [threat, street]),
      1300, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := car) (by simp [weaponUse, car, street]) (by simp [threat, car, street]))
      (not_moreSpecific_of (t := words) (by simp [threat, words, street]) (by simp [weaponUse, words, street]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Other divisions and readings -/

/-- Tač. nj with its limb 'prijetnja oružjem' only. -/
def weaponThreat : Norm Act FineKM :=
  { weaponUse with scope := fun s => weaponUse.scope s ∧ s.deed = .threatens }

/-- The conflict stands with the limb compared alone. -/
theorem conflict_threat_alone : GenuineConflict weaponThreat threat :=
  ⟨street,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [weaponThreat, weaponUse, street]),
      Norm.applies_of_no_exceptions rfl (by simp [threat, street]),
      1300, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := car) (by simp [weaponThreat, weaponUse, car, street]) (by simp [threat, car, street]))
      (not_moreSpecific_of (t := words) (by simp [threat, words, street]) (by simp [weaponThreat, weaponUse, words, street]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Tač. ć if čl. 2 ('na javnome mjestu') makes the public place a condition of every item. -/
def threatInPublic : Norm Act FineKM :=
  { threat with scope := fun s => threat.scope s ∧ s.publicPlace = true }

theorem conflict_if_public_only : GenuineConflict weaponThreat threatInPublic :=
  ⟨street,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [weaponThreat, weaponUse, street]),
      Norm.applies_of_no_exceptions rfl (by simp [threatInPublic, threat, street]),
      1300, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := car) (by simp [weaponThreat, weaponUse, car, street]) (by simp [threatInPublic, threat, car, street]))
      (not_moreSpecific_of (t := words) (by simp [threatInPublic, threat, words, street]) (by simp [weaponThreat, weaponUse, words, street]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Tač. nj for threats with a weapon at a person's life or body alone, as if the law made them a rule of their own. -/
def weaponThreatAtPerson : Norm Act FineKM :=
  { weaponUse with
    scope := fun s => weaponThreat.scope s ∧ s.target = .lifeOrBody ∧ s.personEndangeredOrAfraid = true }

/-- Then that rule is the narrower one and prevails: 300 to 1.500 KM. -/
theorem settled_if_threats_at_persons_apart : Settled weaponThreatAtPerson threat :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨h.1.2, h.2.1, h.2.2⟩,
      words, by simp [threat, words, street], by simp [weaponThreatAtPerson, weaponThreat, weaponUse, words, street]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## The fine of the later weapons law for carrying -/

/-- Weapons law čl. 74 st. 1: 'Novčanom kaznom u iznosu od 50,00 KM do 500,00 KM kaznit će se za prekršaj fizičko lice: … f) ako postupi protivno odredbama stavova
(6), (8), (9) i (10) člana 30. ovoga zakona'; čl. 30 st. 6: 'Oružje se ne smije nositi na javnom mjestu na način kojim se može izazvati osjećaj fizičke ugroženosti,
uznemirenosti ili negodovanje građana.' Written as if pointing a gun were carrying it so. The day of issue 12/14 (October 2014) is not known; any day after the law of
2010 gives the same result. -/
def carrying : Norm Act FineKM :=
  { source := { src "čl. 30 st. 6, čl. 74 st. 1 tač. f" with
      act := "Zakon o nabavci, držanju i nošenju oružja i municije", gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22" }
    enacted := 20141031
    scope := fun s => s.weapon = true ∧ s.publicPlace = true ∧ (s.personEndangeredOrAfraid = true ∨ s.citizensAlarmed = true)
    deontic := .duty fun _ c => 50 ≤ c ∧ c ≤ 500 }

/-- The later law prevails over an item whose rule is not strictly narrower. -/
theorem settled_of_later {b : Norm Act FineKM} (hj : b.source.jurisdiction = .canton "Srednjobosanski") (hr : b.source.rank = .law)
    (ha : b.source.act = "Zakon o prekršajima protiv javnog reda i mira Kantona Središnja Bosna") (he : b.enacted = 20100301)
    (hs : ¬ MoreSpecific b carrying) (hout : ∀ x, ¬ b.outranks x) (hov : ∀ x, ¬ b.overrides x) : Settled carrying b := by
  refine ⟨⟨.posterior, rfl, hj.symm, hr.symm, by rw [ha]; decide, by rw [he]; decide, by rw [he]; decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact hs h.2.2
  | posterior =>
    have := h.2.2.2.2
    rw [he] at this
    exact absurd this (by decide)
  | superior =>
    rcases h.1 with ⟨_, h⟩ | ⟨h, _⟩ | h
    · rw [hr] at h; exact absurd h (by decide)
    · rw [hj] at h; exact absurd h (by decide)
    · exact hout _ h
  | express =>
    rcases h with h | h
    · exact h
    · exact hov _ h.1

/-- Control: if pointing a gun were 'nošenje' and the same misdemeanour, both items would give way to the later law: 50 to 500 KM. -/
theorem both_give_way_if_threat_is_carrying : Settled carrying weaponUse ∧ Settled carrying threat :=
  ⟨settled_of_later rfl rfl rfl rfl
      (not_moreSpecific_of (t := { car with personEndangeredOrAfraid := false, citizensAlarmed := false })
        (by simp [weaponUse, car, street]) (by simp [carrying, car, street])) (fun _ h => h) (fun _ h => h),
    settled_of_later rfl rfl rfl rfl
      (not_moreSpecific_of (t := words) (by simp [threat, words, street]) (by simp [carrying, words, street])) (fun _ h => h) (fun _ h => h)⟩

/-! ## Two misdemeanours (FBiH Zakon o prekršajima čl. 24 st. 1)

'Ukoliko okrivljeni jednom ili sa više radnji počini više prekršaja, novčana kazna utvrdit će se za svaki pojedini prekršaj …' -/

inductive Item where
  | threat
  | weaponUse
  deriving Repr, DecidableEq

/-- A fine fixed for one of two misdemeanours. -/
structure Fixing where
  item : Item
  amount : FineKM
  deriving Repr, DecidableEq

def threatIfTwo : Norm Act Fixing :=
  { source := threat.source, scope := threat.scope
    deontic := .duty fun _ f => f.item = .threat → 200 ≤ f.amount ∧ f.amount ≤ 1000 }

def weaponUseIfTwo : Norm Act Fixing :=
  { source := weaponUse.source, scope := weaponUse.scope
    deontic := .permission fun _ f => f.item = .weaponUse ∧ 300 ≤ f.amount ∧ f.amount ≤ 1500 }

/-- Control: nothing collides if they are two misdemeanours. -/
theorem no_collision_if_two (s : Act) : ¬ Collide weaponUseIfTwo threatIfTwo s := by
  intro ⟨_, _, f, ⟨h, _⟩, hn⟩
  exact hn fun h' => Item.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2972
