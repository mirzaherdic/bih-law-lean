import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2781: a larger quantity of category B firearms in Unsko-sanski kanton: up to three years (Zakon o oružju i municiji čl. 73 st. 1 tač. a, b) vs one to ten years (KZ čl. 371 st. 2)

Zakon o oružju i municiji Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 15/21, 16/22; čl. 73 is of 15/21) and Krivični zakon Federacije Bosne
i Hercegovine (36/03 with every amending act applied in corpus/; no official consolidated text). Formalized in MH-1986.

'Kaznom zatvora do tri godine kaznit će se za krivično djelo: a) ko bez važeće isprave o oružju nabavi, posjeduje, drži ili nosi vatreno oružje, bitne dijelove ili
municiju za oružje kategorije B; b) ko proda vatreno oružje ili posreduje u trgovini oružjem, bitnim dijelovima ili municijom kategorije B fizičkom ili pravnom licu
koje nema odobrenje za nabavljanje i posjedovanje tog oružja' (USK čl. 73 st. 1). 'Ko učini krivično djelo iz stava 1. ovog člana u odnosu na veću količinu
vatrenog oružja, municije ili eksplozivnih materija, kaznit će se kaznom zatvora od jedne do deset godina.' (KZ čl. 371 st. 2). St. 1: 'Ko neovlašćeno izradi,
prepravi, proda, nabavi ili razmijeni vatreno oružje … kaznit će se kaznom zatvora do tri godine'.

Modelling choices.
* **Situation**: an adult acquires, holds, carries or sells a number of category B firearms in one act.
* **'Veća količina' is an open term**: the KZ gives no number, the court decides. The theorem takes it as a hypothesis for the witness (forty pistols).
  Without it the act falls under st. 1, whose band is the canton's own: `no_collision_if_not_larger`, `same_band_for_ordinary_quantity`.
* **One offence described twice, or two?** Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela' and does not say when one act is
  several. Test (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person, act and weapon, and the same harm
  (weapons in hands the authorities have not checked); neither description names a harm the other leaves out. KZ čl. 2 st. 1 makes the criminal
  provisions of the KZ and of cantonal laws one 'krivično zakonodavstvo u Federaciji', and the KZ has no rule like čl. 12 st. 3 of the Zakon o prekršajima,
  which keeps the misdemeanours of two bodies apart. So: one. An inference; were they two, nothing collides: `no_collision_if_two`.
* **Conduct**: a band is the permission to choose within it and the duty to stay within it (čl. 49 st. 1: 'u granicama koje su zakonom propisane').
* **Is the larger quantity a harm the canton leaves out?** Read as no: st. 2 grades 'krivično djelo iz stava 1', the same offence, by the amount of the same danger,
  and the cantonal words set no limit of quantity, so forty pistols are within them. If it were, there would be two offences: `no_collision_if_two`.
* **The special offence and the graver paragraph**: within one act a special offence can displace a whole article with its graver paragraphs. That is
  *lex specialis* and does not reach across legal orders.
* **Mitigation** (čl. 50) lowers floors only: it is an exception in `federalFloor` and does not touch the ceiling in `conflict`.
* **Priority**: two legal orders, so neither the special nor the later law prevails, and no clause in either act yields or claims priority.
  Whether a canton may lay down an offence the KZ already has is a question of competence, not claimed.
-/

namespace BihLaw.Findings.Bih2781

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

inductive Act where
  | acquires
  | holds
  | carries
  | sells
  deriving DecidableEq, Repr

/-- One act of an adult with a number of category B firearms. -/
structure Case where
  /-- The act is done in Unsko-sanski kanton. -/
  inCanton : Bool
  /-- The act is done on the territory of the Federation. -/
  inFederation : Bool
  /-- The canton is a part of the Federation. -/
  cantonInFederation : inCanton = true → inFederation = true
  act : Act
  /-- How many firearms. -/
  firearms : Nat
  /-- The person has a valid weapon document for them. -/
  validDocument : Bool
  /-- In a sale: the buyer has an approval to acquire and possess them. -/
  buyerHasApproval : Bool
  /-- A state body acting under special regulations (USK čl. 4: the law does not apply). -/
  stateBody : Bool
  /-- A licence to trade or any other ground of law allows the act. -/
  otherAuthority : Bool
  /-- The court finds 'naročito olakšavajuće okolnosti' (KZ čl. 50 tač. b). -/
  particularlyMitigating : Bool

/-- 'Neovlašćeno': no document, no special regulation and no other ground of law. -/
def Unauthorised (s : Case) : Prop :=
  s.validDocument = false ∧ s.stateBody = false ∧ s.otherAuthority = false

/-- 'Veća količina', KZ čl. 371 st. 2. -/
def largerQuantity : OpenTerm Case :=
  { term := "veću količinu"
    source := kzSource "čl. 371 st. 2"
    decidedBy := "the criminal court"
    why := "the law gives no number of weapons" }

/-- The offence of KZ čl. 371 st. 1 as far as category B firearms go: unauthorised acquiring or selling in the Federation (čl. 12 st. 1). Holding is
an offence there only for weapons citizens may not acquire at all. -/
def BasicOffence (s : Case) : Prop :=
  s.inFederation = true ∧ Unauthorised s ∧ (s.act = .acquires ∨ s.act = .sells)

/-- KZ čl. 371 st. 2, quoted above: the offence of st. 1 'u odnosu na veću količinu'. The court may choose any sentence from one to ten years. -/
def federal : Norm Case Punishment :=
  { source := kzSource "čl. 371 st. 2"
    enacted := 20030801
    scope := fun s => BasicOffence s ∧ largerQuantity.Holds s
    deontic := .permission fun _ p => prisonFromTo 12 120 p }

def cantonalSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o oružju i municiji Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21, 16/22", article := "čl. 73 st. 1 tač. a i b" }

/-- The conditions of USK čl. 73 st. 1 tač. a and b, with čl. 4: any number of category B firearms, acquired, held or carried without a valid document,
or sold to a buyer without an approval. -/
def CantonalOffence (s : Case) : Prop :=
  s.inCanton = true ∧ s.stateBody = false ∧
    (((s.act = .acquires ∨ s.act = .holds ∨ s.act = .carries) ∧ s.validDocument = false) ∨ (s.act = .sells ∧ s.buyerHasApproval = false))

/-- USK čl. 73 st. 1 tač. a and b: the court must stay within three years. -/
def cantonal : Norm Case Punishment :=
  { source := cantonalSource
    enacted := 20210608
    scope := CantonalOffence
    deontic := .duty fun _ p => prisonFromTo 1 36 p }

/-- Witness: a person in Bihać buys forty pistols without any document; nothing particularly mitigating. -/
def witness : Case :=
  { inCanton := true, inFederation := true, cantonInFederation := fun _ => rfl, act := .acquires, firearms := 40, validDocument := false,
    buyerHasApproval := false, stateBody := false, otherAuthority := false, particularlyMitigating := false }

/-- The same person sells forty pistols to a buyer without an approval. -/
def seller : Case := { witness with act := .sells }

theorem unsettled : ¬ Settled federal cantonal ∧ ¬ Settled cantonal federal :=
  unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)

/-- The witness in words: a person in Bihać buys forty pistols (category B) without a document. That is 'bez važeće isprave o oružju nabavi' (USK) and, if the
court finds forty pistols a larger quantity, the offence of KZ čl. 371 st. 2. Five years of prison is within the federal band and above the cantonal ceiling
of three. Two legal orders, no clause on priority. -/
theorem conflict (h : Determined [largerQuantity] witness) : GenuineConflict federal cantonal :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩, h _ (List.Mem.head _)⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl ⟨Or.inl rfl, rfl⟩⟩,
      .prison 60, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-- The same for the seller (USK čl. 73 st. 1 tač. b). -/
theorem conflict_seller (h : Determined [largerQuantity] seller) : GenuineConflict federal cantonal :=
  ⟨seller,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, ⟨rfl, rfl, rfl⟩, Or.inr rfl⟩, h _ (List.Mem.head _)⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩,
      .prison 60, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled⟩

/-! ## The floor: a sentence under one year -/

/-- KZ čl. 50 tač. b: a sentence under the limit with 'naročito olakšavajuće okolnosti'. -/
def mitigation : Exception Case :=
  { source := kzSource "čl. 50 tač. b", holds := fun s => s.particularlyMitigating = true }

/-- KZ čl. 371 st. 2 as a duty: at least one year, unless mitigated. -/
def federalFloor : Norm Case Punishment :=
  { federal with exceptions := [mitigation], deontic := .duty fun _ p => prisonFromTo 12 120 p }

/-- USK čl. 73 st. 1 as a permission: any prison up to three years. -/
def cantonalChoice : Norm Case Punishment :=
  { cantonal with deontic := .permission fun _ p => prisonFromTo 1 36 p }

/-- Six months of prison: allowed by the canton, under the federal floor of one year. -/
theorem conflict_floor (h : Determined [largerQuantity] witness) : GenuineConflict cantonalChoice federalFloor := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, Or.inl ⟨Or.inl rfl, rfl⟩⟩, ⟨⟨⟨rfl, ⟨rfl, rfl, rfl⟩, Or.inl rfl⟩, h _ (List.Mem.head _)⟩, ?_⟩,
      .prison 6, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

/-! ## Controls -/

/-- If the court does not find a larger quantity, st. 2 does not apply and nothing collides. -/
theorem no_collision_if_not_larger (s : Case) (h : ¬ largerQuantity.Holds s) : ¬ Collide federal cantonal s :=
  fun hc => h hc.1.1.2

/-- KZ čl. 371 st. 1 for an ordinary quantity: prison up to three years. -/
def federalOrdinary : Norm Case Punishment :=
  { source := kzSource "čl. 371 st. 1"
    enacted := 20030801
    scope := fun s => BasicOffence s ∧ ¬ largerQuantity.Holds s
    deontic := .permission fun _ p => prisonFromTo 1 36 p }

/-- For an ordinary quantity the bands are the same and nothing collides. -/
theorem same_band_for_ordinary_quantity (s : Case) : ¬ Collide federalOrdinary cantonal s :=
  fun ⟨_, _, _, hp, hn⟩ => hn hp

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
    deontic := .permission fun _ f => f.cantonal = false ∧ prisonFromTo 12 120 f.punishment }

def cantonalIfTwo : Norm Case Fixing :=
  { source := cantonal.source
    scope := cantonal.scope
    deontic := .duty fun _ f => f.cantonal = true → prisonFromTo 1 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide federalIfTwo cantonalIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2781
