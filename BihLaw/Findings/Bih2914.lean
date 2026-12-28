import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2914: buying or selling a firearm without an approval in Kanton Sarajevo: a fine, or prison from six months (čl. 75 st. 1 tač. a, b) vs prison only, from 30 days (KZ čl. 371 st. 1, čl. 43 st. 1)

Formalized in MH-2043, on the shape of BIH-2779 and BIH-2780.

**The cantonal law** ("KS"): Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Kantona Sarajevo 18/26 (published 7. 5. 2026, in force on the
eighth day after publication, čl. 92).
* čl. 75 st. 1: 'Novčanom kaznom ili kaznom zatvora od šest mjeseci do tri godine kaznit će se za krivično djelo: a) ko bez odobrenja nabavi, drži ili nosi vatreno
  oružje kategorije A, A1 i B (čl. 11. i 21 ovog zakona); b) ko proda vatreno oružje kategorije A, A1 i B pravnom licu, obrtniku ili fizičkom licu koji nemaju
  odobrenje za nabavljanje te vrste oružja (član 30. stav (4) ovog zakona); …'.
* čl. 11 st. 1: 'Oružje iz kategorije A1 i B može se nabavljati samo na osnovu odobrenja nadležne policijske uprave.'
* čl. 3: the law does not cover the army, the police and other state bodies acting 'po posebnim propisima'.

**The federal code** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, 36/03 with every amending act applied in corpus/ (no official consolidated text).
* čl. 371 st. 1: 'Ko neovlašćeno izradi, prepravi, proda, nabavi ili razmijeni vatreno oružje, municiju ili eksplozivne materije, ili ko neovlašćeno drži vatreno
  oružje, municiju ili eksplozivne materije čija nabavka građanima uopće nije dozvoljena, kaznit će se kaznom zatvora do tri godine'.
* čl. 43 st. 1: 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.'

Modelling choices.
* **Situation**: an adult and one firearm; not a larger quantity (KZ čl. 371 st. 2) and not handed in (st. 3).
* **'Neovlašćeno'**: no approval or document and no other ground of law. Whether an owner with a document, or a licensed dealer, who sells to a buyer without an
  approval sells 'neovlašćeno' is left open: the seller of `saleWitness` has neither.
* **One offence described twice, or two?** Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela' and does not say when one act is several. Test
  (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person, act and weapon, and the same harm (weapons in hands the
  authorities have not checked). KZ čl. 2 st. 1 makes the criminal provisions of the KZ and of cantonal laws one 'krivično zakonodavstvo u Federaciji', and the KZ has
  no rule like čl. 12 st. 3 of the Zakon o prekršajima. So: one. An inference; were they two, nothing collides: `no_collision_if_two`.
* **Conduct**: a band is the permission to choose within it and the duty to stay within it (KZ čl. 49 st. 1: 'u granicama koje su zakonom propisane').
  30 days are written as one month.
* **Mitigation**: KZ čl. 50 tač. b lets the court go below a floor (čl. 51 st. 1 tač. e: to 30 days) or give a fine instead of prison laid down without a minimum
  (tač. f). The general part covers cantonal offences too (čl. 14 st. 1). An exception of both duties: `no_collision_if_mitigated`.
* **Priority**: two legal orders, and no clause in either act yields or claims priority. Whether a canton may lay down an offence the KZ already has is a question
  of competence, not claimed.
-/

namespace BihLaw.Findings.Bih2914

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
  | kantonSarajevo
  | elsewhereInFederation
  | outsideFederation
  deriving DecidableEq, Repr

inductive Category where
  | a
  | a1
  | b
  /-- A firearm of category C, such as a reproduction. -/
  | c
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
  category : Category
  /-- The person has the approval or other weapon document for it. -/
  approval : Bool
  /-- Any other ground of law allows the act, such as a licence to trade in weapons. -/
  otherAuthority : Bool
  /-- A state body, or its member, acting under special regulations (KS čl. 3). -/
  stateBody : Bool
  /-- For a sale: the buyer has an approval to acquire that kind of weapon. -/
  buyerHasApproval : Bool
  /-- The court finds 'naročito olakšavajuće okolnosti' (KZ čl. 50 tač. b). -/
  particularlyMitigating : Bool
  deriving Repr

/-- 'Neovlašćeno': no document, no special regulation and no other ground of law allows the act. -/
def Unauthorised (s : Case) : Prop :=
  s.approval = false ∧ s.otherAuthority = false ∧ s.stateBody = false

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

def ksSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Kantona Sarajevo 18/26", article := "čl. 75 st. 1 tač. a, b" }

/-- KS čl. 75 st. 1 tač. a and b with čl. 3 (quoted above): in the canton, a firearm of category A, A1 or B, acquired, held or carried without an approval, or sold to a
buyer without one. -/
def CantonalOffence (s : Case) : Prop :=
  s.place = .kantonSarajevo ∧ s.stateBody = false ∧ s.category ≠ .c ∧
    (((s.act = .acquires ∨ s.act = .holds ∨ s.act = .carries) ∧ s.approval = false) ∨ (s.act = .sells ∧ s.buyerHasApproval = false))

/-- KZ čl. 371 st. 1 with čl. 12 st. 1 (quoted above): on the territory of the Federation, acquiring or selling any firearm without authority, or holding one that
citizens may not acquire at all (category A). -/
def FederalOffence (s : Case) : Prop :=
  s.place ≠ .outsideFederation ∧ Unauthorised s ∧ (s.act = .acquires ∨ s.act = .sells ∨ (s.act = .holds ∧ s.category = .a))

/-- KZ čl. 50 tač. b: 'Sud može učinitelju odmjeriti kaznu ispod granice propisane zakonom ili izreći blažu vrstu kazne: … kad sud utvrdi da postoje naročito
olakšavajuće okolnosti'; limits in čl. 51 st. 1 tač. e and f. -/
def mitigation : Exception Case :=
  { source := kzSource "čl. 50 tač. b, čl. 51 st. 1 tač. e, f", holds := fun s => s.particularlyMitigating = true }

/-- What the canton lets the court choose: a fine, or prison from six months to three years. -/
def cantonalMay : Norm Case Punishment :=
  { source := ksSource, enacted := 20260515, scope := CantonalOffence, deontic := .permission fun _ p => fineOrPrison 6 36 p }

/-- The same band as the limit the court must keep. -/
def cantonalMust : Norm Case Punishment :=
  { source := ksSource, enacted := 20260515, scope := CantonalOffence, exceptions := [mitigation], deontic := .duty fun _ p => fineOrPrison 6 36 p }

/-- What the KZ lets the court choose: prison from the general minimum to three years. -/
def federalMay : Norm Case Punishment :=
  { source := kzSource "čl. 371 st. 1, čl. 43 st. 1", enacted := 20030801, scope := FederalOffence, deontic := .permission fun _ p => prisonFromTo 1 36 p }

/-- The same band as the limit the court must keep. -/
def federalMust : Norm Case Punishment :=
  { source := kzSource "čl. 371 st. 1, čl. 43 st. 1", enacted := 20030801, scope := FederalOffence, exceptions := [mitigation],
    deontic := .duty fun _ p => prisonFromTo 1 36 p }

/-- A person in Sarajevo buys a pistol (category B) without an approval; nothing particularly mitigating. -/
def witness : Case :=
  { place := .kantonSarajevo, act := .acquires, category := .b, approval := false, otherAuthority := false, stateBody := false,
    buyerHasApproval := false, particularlyMitigating := false }

/-- A private person in Sarajevo without any document sells the pistol to someone without an approval. -/
def saleWitness : Case := { witness with act := .sells }

theorem not_mitigated {s : Case} (h : s.particularlyMitigating = false) : ∀ e ∈ [mitigation], ¬ e.holds s := by
  intro e he
  cases he with
  | head => exact fun hm => Bool.noConfusion (h.symm.trans hm)
  | tail _ h => cases h

theorem cantonal_witness : CantonalOffence witness := ⟨rfl, rfl, by decide, Or.inl ⟨Or.inl rfl, rfl⟩⟩
theorem federal_witness : FederalOffence witness := ⟨by decide, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩
theorem cantonal_sale : CantonalOffence saleWitness := ⟨rfl, rfl, by decide, Or.inr ⟨rfl, rfl⟩⟩
theorem federal_sale : FederalOffence saleWitness := ⟨by decide, ⟨rfl, rfl, rfl⟩, Or.inr (Or.inl rfl)⟩

/-- A person in Sarajevo buys a pistol without an approval: 'bez odobrenja nabavi' (KS) and 'neovlašćeno … nabavi' (KZ). The canton lets the court give a fine; the KZ
orders prison. Two legal orders, no clause on priority. -/
theorem conflict : GenuineConflict cantonalMay federalMust :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl cantonal_witness, ⟨federal_witness, not_mitigated rfl⟩, .fine, trivial, fun h => h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The same buyer, the other way round: two months of prison is within the federal band and is neither a fine nor six months. -/
theorem conflict_two_months : GenuineConflict federalMay cantonalMust :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl federal_witness, ⟨cantonal_witness, not_mitigated rfl⟩, .prison 2, ⟨by decide, by decide⟩,
      fun h => absurd h.1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-- The seller: the canton lets the court give a fine, the KZ orders prison. -/
theorem conflict_sale : GenuineConflict cantonalMay federalMust :=
  ⟨saleWitness, ⟨Norm.applies_of_no_exceptions rfl cantonal_sale, ⟨federal_sale, not_mitigated rfl⟩, .fine, trivial, fun h => h⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) id id⟩

/-! ## Controls -/

/-- With particularly mitigating circumstances nothing collides, in either direction. -/
theorem no_collision_if_mitigated (s : Case) (h : s.particularlyMitigating = true) :
    ¬ Collide cantonalMay federalMust s ∧ ¬ Collide federalMay cantonalMust s :=
  ⟨not_collide_of_defeated_right ⟨mitigation, List.Mem.head _, h⟩, not_collide_of_defeated_right ⟨mitigation, List.Mem.head _, h⟩⟩

/-- Prison from six months to three years honours both laws. -/
theorem shared_sentences (m : Nat) (h : 6 ≤ m ∧ m ≤ 36) : fineOrPrison 6 36 (.prison m) ∧ prisonFromTo 1 36 (.prison m) :=
  ⟨h, Nat.le_trans (by decide) h.1, h.2⟩

/-- Merely holding a firearm that may be acquired with an approval is punished by the canton only. -/
theorem holding_a1_b_is_cantonal_only (s : Case) (hh : s.act = .holds) (hc : s.category ≠ .a) : ¬ FederalOffence s := by
  rintro ⟨_, _, h | h | ⟨_, h⟩⟩
  · rw [hh] at h; cases h
  · rw [hh] at h; cases h
  · exact hc h

/-- *Lex specialis* would not order the two even in one legal order: each reaches cases the other lacks. -/
theorem conditions_cross : ¬ MoreSpecific cantonalMay federalMust ∧ ¬ MoreSpecific federalMust cantonalMay :=
  ⟨not_moreSpecific_of (t := { witness with act := .holds }) (show CantonalOffence _ from ⟨rfl, rfl, by decide, Or.inl ⟨Or.inr (Or.inl rfl), rfl⟩⟩)
      (holding_a1_b_is_cantonal_only _ rfl (by decide)),
    not_moreSpecific_of (t := { witness with place := .elsewhereInFederation }) (show FederalOffence _ from ⟨by decide, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩)
      (fun h => Place.noConfusion h.1)⟩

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

end BihLaw.Findings.Bih2914
