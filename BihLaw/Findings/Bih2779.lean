import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2779: acquiring a category B firearm without a document in Tuzlanski kanton: at least three months of prison (Zakon o oružju i municiji čl. 73) vs from 30 days (KZ čl. 371 st. 1, čl. 43 st. 1)

Zakon o oružju i municiji (Službene novine Tuzlanskog kantona 3/25, 10/26; čl. 73 is of 3/25, in force 19. 3. 2025) and Krivični zakon Federacije Bosne i
Hercegovine (36/03 with every amending act applied in corpus/; no official consolidated text). Formalized in MH-1986.

'Kaznom zatvora od tri mjeseca do tri godine kaznit će se za kazneno djelo: … c) ko bez važeće isprave o oružju nabavi, posjeduje, drži ili nosi vatreno
oružje, bitne dijelove ili municiju za oružje kategorije B' (TK čl. 73 st. 1 tač. c). 'Ko neovlašćeno izradi, prepravi, proda, nabavi ili razmijeni
vatreno oružje, municiju ili eksplozivne materije, ili ko neovlašćeno drži vatreno oružje, municiju ili eksplozivne materije čija nabavka građanima uopće
nije dozvoljena, kaznit će se kaznom zatvora do tri godine' (KZ čl. 371 st. 1). 'Kazna zatvora ne može biti kraća od 30 dana ni duža od 20 godina.' (čl. 43 st. 1).

Modelling choices.
* **Situation**: an adult and a firearm, not a larger quantity (KZ čl. 371 st. 2 has its own band) and not handed in voluntarily (st. 3).
* **One offence described twice, or two?** Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela' and does not say when one act is
  several. Test (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person, act and weapon, and the same harm
  (weapons in hands the authorities have not checked); neither description names a harm the other leaves out. KZ čl. 2 st. 1 makes the criminal
  provisions of the KZ and of cantonal laws one 'krivično zakonodavstvo u Federaciji', and the KZ has no rule like čl. 12 st. 3 of the Zakon o prekršajima,
  which keeps the misdemeanours of two bodies apart. So: one. An inference; were they two, nothing collides: `no_collision_if_two`.
* **Conduct**: a band is the permission to choose within it and the duty to stay within it (čl. 49 st. 1: 'u granicama koje su zakonom propisane').
* The 30 days of čl. 43 st. 1 are written as one month; days are not modelled.
* **Mitigation**: čl. 50 lets the court go below a floor 'kad sud utvrdi da postoje naročito olakšavajuće okolnosti'; for this floor down to 30 days
  (čl. 51 st. 1 tač. e). It is an exception of the cantonal floor; the witness has no such circumstances: `no_collision_if_mitigated`.
* **Priority**: two legal orders, so neither the special nor the later law prevails, and no clause in either act yields or claims priority.
  Whether a canton may lay down an offence the KZ already has is a question of competence, not claimed.
-/

namespace BihLaw.Findings.Bih2779

/-- Conduct: the punishment the court determines for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- Prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

inductive Place where
  | tuzlanskiKanton
  | elsewhereInFederation
  | outsideFederation
  deriving DecidableEq, Repr

inductive Category where
  | a
  | b
  | c
  deriving DecidableEq, Repr

inductive Act where
  | acquires
  | holds
  | carries
  | sells
  deriving DecidableEq, Repr

/-- What an adult does with a firearm. -/
structure Case where
  place : Place
  act : Act
  category : Category
  /-- The person has a valid weapon document for it ('važeća isprava o oružju'). -/
  validDocument : Bool
  /-- The weapon is for the army, the police or another state body acting under special regulations (TK čl. 4 st. 3: the law does not apply). -/
  stateBody : Bool
  /-- Any other ground of law allows the act; with `validDocument` and `stateBody` it decides 'neovlašćeno' (KZ čl. 371 st. 1). -/
  otherAuthority : Bool
  /-- The court finds 'naročito olakšavajuće okolnosti' (KZ čl. 50 tač. b). -/
  particularlyMitigating : Bool
  deriving Repr

/-- 'Neovlašćeno': no document, no special regulation and no other ground of law allows the act. -/
def Unauthorised (s : Case) : Prop :=
  s.validDocument = false ∧ s.stateBody = false ∧ s.otherAuthority = false

/-- KZ čl. 371 st. 1, quoted above, with čl. 12 st. 1 (whoever commits an offence on the territory of the Federation). Conditions: unauthorised
acquiring or selling of any firearm, or holding one that citizens may not acquire at all (category A). The court may choose any sentence of the band. -/
def federal : Norm Case Punishment :=
  { source := kzSource "čl. 371 st. 1, čl. 43 st. 1"
    enacted := 20030801
    scope := fun s => s.place ≠ .outsideFederation ∧ Unauthorised s ∧
      (s.act = .acquires ∨ s.act = .sells ∨ (s.act = .holds ∧ s.category = .a))
    deontic := .permission fun _ p => prisonFromTo 1 36 p }

/-- KZ čl. 50 tač. b: 'Sud može učinitelju odmjeriti kaznu ispod granice propisane zakonom … kad sud utvrdi da postoje naročito olakšavajuće okolnosti'. -/
def mitigation : Exception Case :=
  { source := kzSource "čl. 50 tač. b", holds := fun s => s.particularlyMitigating = true }

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o oružju i municiji",
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26", article := "čl. 73 st. 1 tač. c" }

/-- TK čl. 73 st. 1 tač. c, quoted above, with čl. 4 st. 3 (state bodies). Conditions: in the canton, a category B firearm, acquired, held or carried
without a valid document. The court must stay within three months to three years. -/
def cantonal : Norm Case Punishment :=
  { source := cantonalSource
    enacted := 20250319
    scope := fun s => s.place = .tuzlanskiKanton ∧ s.stateBody = false ∧ s.category = .b ∧ s.validDocument = false ∧
      (s.act = .acquires ∨ s.act = .holds ∨ s.act = .carries)
    exceptions := [mitigation]
    deontic := .duty fun _ p => prisonFromTo 3 36 p }

/-- Witness: a person in Tuzla buys a pistol without an approval; nothing particularly mitigating. -/
def witness : Case :=
  { place := .tuzlanskiKanton, act := .acquires, category := .b, validDocument := false, stateBody := false, otherAuthority := false,
    particularlyMitigating := false }

theorem federal_applies : federal.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩

theorem cantonal_applies : cantonal.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩, ?_⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

theorem collide : Collide federal cantonal witness :=
  ⟨federal_applies, cantonal_applies, .prison 2, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩

/-- The witness in words: a person in Tuzla buys a pistol (category B) without an approval. That is 'neovlašćeno … nabavi … vatreno oružje' (KZ) and 'bez
važeće isprave o oružju nabavi' (TK). Two months of prison is within the federal band and below the cantonal floor of three. Two legal orders, no clause on
priority. -/
theorem conflict : GenuineConflict federal cantonal :=
  ⟨witness, collide, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- With particularly mitigating circumstances the cantonal floor gives way (KZ čl. 50, 51 st. 1 tač. e) and nothing collides. -/
theorem no_collision_if_mitigated (s : Case) (h : s.particularlyMitigating = true) : ¬ Collide federal cantonal s :=
  not_collide_of_defeated_right ⟨mitigation, List.Mem.head _, h⟩

/-- Merely holding or carrying a category B firearm is punished by the canton only. -/
theorem holding_is_cantonal_only (s : Case) (hb : s.category = .b) (ha : s.act = .holds ∨ s.act = .carries) : ¬ federal.applies s := by
  intro ⟨⟨_, _, h⟩, _⟩
  rcases h with h | h | ⟨_, h⟩
  · rcases ha with ha | ha <;> rw [ha] at h <;> cases h
  · rcases ha with ha | ha <;> rw [ha] at h <;> cases h
  · rw [hb] at h; cases h

/-- *Lex specialis* would not order the two provisions as a whole even in one legal order: each reaches cases the other lacks. -/
theorem conditions_cross : ¬ MoreSpecific federal cantonal ∧ ¬ MoreSpecific cantonal federal :=
  ⟨not_moreSpecific_of (t := { witness with place := .elsewhereInFederation })
      ⟨by decide, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩ (fun h => Place.noConfusion h.1),
    not_moreSpecific_of (t := { witness with act := .carries })
      ⟨rfl, rfl, rfl, rfl, Or.inr (Or.inr rfl)⟩
      (fun h => by rcases h.2.2 with h | h | ⟨h, _⟩ <;> cases h)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `cantonal` tells whether it is the one for the cantonal offence. -/
structure Fixing where
  cantonal : Bool
  punishment : Punishment

def federalIfTwo : Norm Case Fixing :=
  { source := federal.source
    scope := federal.scope
    deontic := .permission fun _ f => f.cantonal = false ∧ prisonFromTo 1 36 f.punishment }

def cantonalIfTwo : Norm Case Fixing :=
  { source := cantonal.source
    scope := cantonal.scope
    exceptions := cantonal.exceptions
    deontic := .duty fun _ f => f.cantonal = true → prisonFromTo 3 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide federalIfTwo cantonalIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2779
