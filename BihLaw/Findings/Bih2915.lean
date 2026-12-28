import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2915: acquiring, holding or selling a category A firearm in Bosansko-podrinjski kanton: a fine, or prison from six months (čl. 73 st. 1) vs prison only, from 30 days (KZ čl. 371 st. 1, čl. 43 st. 1)

Formalized in MH-2043, on the shape of BIH-2914.

**The cantonal law** ("BPK"): Закон о набављању, држању и ношењу оружја и муниције, Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23
(čl. 73 is of 10/17, in force 26. 10. 2017; the amending laws leave it alone).
* čl. 73 st. 1: 'Новчаном казном или казном затвора од шест мјесеци до три године казниће се за кривично дјело: а) ко набави, држи или носи ватрено оружје, дијелове за
  ватрено оружје и муницију, када се за набављање тог оружја, дијелова за оружје не може издати одобрење - категорија А …, б) ко прода ватрено оружје, дијелове за
  ватрено оружје или муницију правном или физичком лицу за које се не може издати одобрење за набављање те врсте оружја - категорија А …'.
* čl. 7 st. 2: 'Забрањено је набављање или држање или ношење оружја категорије А, осим ако овим Законом није другачије прописано.' Čl. 6 tač. а item 3: automatic firearms.
* čl. 21 st. 3: exceptionally, an approval for an automatic firearm for companies that make ammunition. Čl. 2 st. 3: not for the army, the police and other state bodies.

**The federal code** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, 36/03 with every amending act applied in corpus/ (no official consolidated text).
* čl. 371 st. 1: 'Ko neovlašćeno izradi, prepravi, proda, nabavi ili razmijeni vatreno oružje, municiju ili eksplozivne materije, ili ko neovlašćeno drži vatreno
  oružje, municiju ili eksplozivne materije čija nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri godine'.
* čl. 43 st. 1: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.'

Modelling choices.
* **Situation**: an adult and one firearm; not parts or ammunition, not a larger quantity (KZ čl. 371 st. 2), not handed in (st. 3; BPK čl. 84 is BIH-2916).
* **Holding**: citizens may not acquire category A at all, so holding it is an offence of the KZ too. The KZ does not name carrying; whether who carries also holds is
  not needed.
* **One offence described twice, or two?** As in BIH-2914: the same person, act, weapon and harm, and KZ čl. 2 st. 1 makes both one 'krivično zakonodavstvo u
  Federaciji'. So: one. An inference; were they two, nothing collides: `no_collision_if_two`.
* **Conduct** and **mitigation** (KZ čl. 14 st. 1, 49 st. 1, 50 tač. b, 51 st. 1 tač. e, f): as in BIH-2914; `no_collision_if_mitigated`. 30 days are one month.
* **Priority**: two legal orders, no clause. For acquiring and holding, the cantonal rule is the narrower one but for carrying (`narrower_but_for_carrying`): in one
  legal order *lex specialis* might then point to it; it does not reach across the two orders. Whether a canton may lay down the offence is a question of
  competence, not claimed.
-/

namespace BihLaw.Findings.Bih2915

/-- Conduct: the punishment the court determines for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- Prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- A fine, or prison from `lo` to `hi` months. -/
def fineOrPrison (lo hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => lo ≤ m ∧ m ≤ hi

inductive Place where
  | bosanskoPodrinjski
  | elsewhereInFederation
  | outsideFederation
  deriving DecidableEq, Repr

inductive Act where
  | acquires
  | holds
  | carries
  | sells
  deriving DecidableEq, Repr

/-- What an adult does with one firearm. -/
structure Case where
  place : Place
  act : Act
  /-- The firearm is of category A. -/
  categoryA : Bool
  /-- An approval to acquire it can be issued to the person (to the buyer, for a sale): BPK čl. 21 st. 3. -/
  approvalPossible : Bool
  /-- An approval, another document, a licence to trade or another ground of law allows the act. -/
  authorised : Bool
  /-- A state body, or its member, acting under the rules of the service (BPK čl. 2 st. 3). -/
  stateBody : Bool
  /-- The court finds 'naročito olakšavajuće okolnosti' (KZ čl. 50 tač. b). -/
  particularlyMitigating : Bool
  deriving Repr

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

def bpkSource : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article := "čl. 73 st. 1" }

/-- BPK čl. 73 st. 1 with čl. 2 st. 3 (quoted above): in the canton, a category A firearm for which no approval can be issued, acquired, held or carried, or sold to a
person for whom none can be issued. -/
def CantonalOffence (s : Case) : Prop :=
  s.place = .bosanskoPodrinjski ∧ s.stateBody = false ∧ s.categoryA = true ∧ s.approvalPossible = false ∧
    (s.act = .acquires ∨ s.act = .holds ∨ s.act = .carries ∨ s.act = .sells)

/-- KZ čl. 371 st. 1 with čl. 12 st. 1 (quoted above): on the territory of the Federation, acquiring or selling any firearm without authority, or holding one that
citizens may not acquire at all (category A). -/
def FederalOffence (s : Case) : Prop :=
  s.place ≠ .outsideFederation ∧ s.authorised = false ∧ s.stateBody = false ∧
    (s.act = .acquires ∨ s.act = .sells ∨ (s.act = .holds ∧ s.categoryA = true))

/-- KZ čl. 50 tač. b: 'Sud može učinitelju odmjeriti kaznu ispod granice propisane zakonom ili izreći blažu vrstu kazne: … kad sud utvrdi da postoje naročito
olakšavajuće okolnosti'; limits in čl. 51 st. 1 tač. e and f. -/
def mitigation : Exception Case :=
  { source := kzSource "čl. 50 tač. b, čl. 51 st. 1 tač. e, f", holds := fun s => s.particularlyMitigating = true }

/-- What the canton lets the court choose: a fine, or prison from six months to three years. -/
def cantonalMay : Norm Case Punishment :=
  { source := bpkSource, enacted := 20171026, scope := CantonalOffence, deontic := .permission fun _ p => fineOrPrison 6 36 p }

/-- The same band as the limit the court must keep. -/
def cantonalMust : Norm Case Punishment :=
  { source := bpkSource, enacted := 20171026, scope := CantonalOffence, exceptions := [mitigation], deontic := .duty fun _ p => fineOrPrison 6 36 p }

/-- What the KZ lets the court choose: prison from the general minimum to three years. -/
def federalMay : Norm Case Punishment :=
  { source := kzSource "čl. 371 st. 1, čl. 43 st. 1", enacted := 20030801, scope := FederalOffence, deontic := .permission fun _ p => prisonFromTo 1 36 p }

/-- The same band as the limit the court must keep. -/
def federalMust : Norm Case Punishment :=
  { source := kzSource "čl. 371 st. 1, čl. 43 st. 1", enacted := 20030801, scope := FederalOffence, exceptions := [mitigation],
    deontic := .duty fun _ p => prisonFromTo 1 36 p }

/-- A person in Goražde keeps an automatic rifle at home without authority; nothing particularly mitigating. -/
def witness : Case :=
  { place := .bosanskoPodrinjski, act := .holds, categoryA := true, approvalPossible := false, authorised := false, stateBody := false,
    particularlyMitigating := false }

theorem not_mitigated {s : Case} (h : s.particularlyMitigating = false) : ∀ e ∈ [mitigation], ¬ e.holds s := by
  intro e he
  cases he with
  | head => exact fun hm => Bool.noConfusion (h.symm.trans hm)
  | tail _ h => cases h

theorem cantonal_witness : CantonalOffence witness := ⟨rfl, rfl, rfl, rfl, Or.inr (Or.inl rfl)⟩
theorem federal_witness : FederalOffence witness := ⟨by decide, rfl, rfl, Or.inr (Or.inr ⟨rfl, rfl⟩)⟩

/-- A person in Goražde keeps an automatic rifle at home: 'држи ватрено оружје … категорија А' (BPK) and 'neovlašćeno drži vatreno oružje … čija nabavka građanima uopće
nije dozvoljena' (KZ). The canton lets the court give a fine; the KZ orders prison. Two legal orders, no clause on priority. -/
theorem conflict : GenuineConflict cantonalMay federalMust :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl cantonal_witness, ⟨federal_witness, not_mitigated rfl⟩, .fine, trivial, fun h => h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The other way round: two months of prison is within the federal band and is neither a fine nor six months. -/
theorem conflict_two_months : GenuineConflict federalMay cantonalMust :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl federal_witness, ⟨cantonal_witness, not_mitigated rfl⟩, .prison 2, ⟨by decide, by decide⟩,
      fun h => absurd h.1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- With particularly mitigating circumstances nothing collides, in either direction. -/
theorem no_collision_if_mitigated (s : Case) (h : s.particularlyMitigating = true) :
    ¬ Collide cantonalMay federalMust s ∧ ¬ Collide federalMay cantonalMust s :=
  ⟨not_collide_of_defeated_right ⟨mitigation, List.Mem.head _, h⟩, not_collide_of_defeated_right ⟨mitigation, List.Mem.head _, h⟩⟩

/-- Prison from six months to three years honours both laws. -/
theorem shared_sentences (m : Nat) (h : 6 ≤ m ∧ m ≤ 36) : fineOrPrison 6 36 (.prison m) ∧ prisonFromTo 1 36 (.prison m) :=
  ⟨h, Nat.le_trans (by decide) h.1, h.2⟩

/-- Every cantonal case without authority, other than carrying, is a case of the KZ: the main objection, were the two laws of one legal order. -/
theorem narrower_but_for_carrying (s : Case) (h : CantonalOffence s) (ha : s.authorised = false) (hc : s.act ≠ .carries) : FederalOffence s := by
  obtain ⟨hp, hs, hA, _, hact⟩ := h
  refine ⟨fun h' => ?_, ha, hs, ?_⟩
  · rw [hp] at h'; cases h'
  · rcases hact with h | h | h | h
    · exact Or.inl h
    · exact Or.inr (Or.inr ⟨h, hA⟩)
    · exact absurd h hc
    · exact Or.inr (Or.inl h)

/-! ## Were they two offences (KZ čl. 54 st. 1) -/

/-- A sentence determined for one of two offences: `cantonal` tells whether it is the one for the cantonal offence. -/
structure Fixing where
  cantonal : Bool
  punishment : Punishment

/-- `n`'s band as a permission for the sentence of its own offence. -/
def ownMay (n : Norm Case Punishment) (own : Bool) (band : Punishment → Prop) : Norm Case Fixing :=
  { source := n.source, scope := n.scope, exceptions := n.exceptions, deontic := .permission fun _ f => f.cantonal = own ∧ band f.punishment }

/-- `n`'s band as a limit for the sentence of its own offence. -/
def ownMust (n : Norm Case Punishment) (own : Bool) (band : Punishment → Prop) : Norm Case Fixing :=
  { source := n.source, scope := n.scope, exceptions := n.exceptions, deontic := .duty fun _ f => f.cantonal = own → band f.punishment }

/-- On the reading not taken nothing collides, in either direction. -/
theorem no_collision_if_two (s : Case) :
    ¬ Collide (ownMay cantonalMay true (fineOrPrison 6 36)) (ownMust federalMust false (prisonFromTo 1 36)) s ∧
      ¬ Collide (ownMay federalMay false (prisonFromTo 1 36)) (ownMust cantonalMust true (fineOrPrison 6 36)) s := by
  constructor
  · intro ⟨_, _, _, ⟨h, _⟩, hn⟩
    exact hn fun h' => Bool.noConfusion (h.symm.trans h')
  · intro ⟨_, _, _, ⟨h, _⟩, hn⟩
    exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2915
