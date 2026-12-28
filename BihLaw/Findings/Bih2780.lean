import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2780: selling a firearm to a buyer without an approval in Zeničko-dobojski kanton: a fine or prison (čl. 53 st. 1 tač. a) vs prison only (KZ čl. 371 st. 1)

Zakon o nabavljanju, držanju i nošenju oružja i municije (Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18; no later amendment
found in the gazette to 29/26) and Krivični zakon Federacije Bosne i Hercegovine (36/03 with every amending act applied in corpus/; no official
consolidated text). Formalized in MH-1986.

'Novčanom kaznom ili kaznom zatvora do tri godine, kaznit će se za krivično djelo: a) ko proda vatreno oružje, dijelove za vatreno oružje ili municiju
pravnom licu ili pojedincu koji nemaju odobrenje za nabavljanje te vrste oružja' (ZDK čl. 53 st. 1 tač. a). 'Ko neovlašćeno izradi, prepravi, proda, nabavi ili
razmijeni vatreno oružje, municiju ili eksplozivne materije, … kaznit će se kaznom zatvora do tri godine' (KZ čl. 371 st. 1).

Modelling choices.
* **Situation**: an adult sells one category B firearm, for which an approval is needed (čl. 6b st. 1 tač. b); not a larger quantity (KZ čl. 371 st. 2).
* **'Neovlašćeno' of the seller**: a licensed dealer who sells to a buyer without an approval breaks the rules of the trade; whether that dealer sells
  'neovlašćeno' is not claimed. The witness is a private person with no licence to trade (čl. 40 st. 1) and no document for the weapon, so nothing in the law
  lets them sell it.
* **One offence described twice, or two?** Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela' and does not say when one act is
  several. Test (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person, act and weapon, and the same harm
  (weapons in hands the authorities have not checked); neither description names a harm the other leaves out. KZ čl. 2 st. 1 makes the criminal
  provisions of the KZ and of cantonal laws one 'krivično zakonodavstvo u Federaciji', and the KZ has no rule like čl. 12 st. 3 of the Zakon o prekršajima,
  which keeps the misdemeanours of two bodies apart. So: one. An inference; were they two, nothing collides: `no_collision_if_two`.
* **Conduct**: a band is the permission to choose within it and the duty to stay within it (čl. 49 st. 1: 'u granicama koje su zakonom propisane').
* **Mitigation**: with 'naročito olakšavajuće okolnosti' (čl. 50 tač. b) the court may give a fine instead of a prison term laid down without a minimum
  (čl. 51 st. 1 tač. f). It is an exception of the federal duty; the witness has no such circumstances: `no_collision_if_mitigated`.
* The general minimum of prison, 30 days (KZ čl. 43 st. 1), is written as one month in both bands.
* **Priority**: two legal orders, so neither the special nor the later law prevails, and no clause in either act yields or claims priority.
  Whether a canton may lay down an offence the KZ already has is a question of competence, not claimed.
-/

namespace BihLaw.Findings.Bih2780

/-- Conduct: the punishment the court determines for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- Prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- A fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A sale of a category B firearm by an adult. -/
structure Case where
  /-- The sale is made in Zeničko-dobojski kanton. -/
  inCanton : Bool
  /-- The sale is made on the territory of the Federation. -/
  inFederation : Bool
  /-- The canton is a part of the Federation. -/
  cantonInFederation : inCanton = true → inFederation = true
  /-- The buyer has an approval to acquire that kind of weapon. -/
  buyerHasApproval : Bool
  /-- The seller has a licence to trade in weapons (ZDK čl. 40 st. 1). -/
  sellerLicensedDealer : Bool
  /-- The seller holds the weapon with a valid document. -/
  sellerHasDocument : Bool
  /-- The weapon is for the army or the police, under the rules of the service (ZDK čl. 1 st. 2: the law does not apply). -/
  serviceWeapon : Bool
  /-- The court finds 'naročito olakšavajuće okolnosti' (KZ čl. 50 tač. b). -/
  particularlyMitigating : Bool

/-- 'Neovlašćeno' sells, in the narrowest sense the text can have: someone with neither a licence to trade nor a document for the weapon, outside any service. -/
def Unauthorised (s : Case) : Prop :=
  s.sellerLicensedDealer = false ∧ s.sellerHasDocument = false ∧ s.serviceWeapon = false

/-- ZDK čl. 53 st. 1 tač. a, quoted above, with čl. 1 st. 2. Conditions: a sale in the canton to a buyer without an approval for that kind of
weapon, whoever the seller is. The court may choose a fine or prison up to three years. -/
def cantonal : Norm Case Punishment :=
  { source :=
      { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
        gazette := "Službene novine Zeničko-dobojskog kantona 9/13 – prečišćeni tekst, 1/14, 13/18", article := "čl. 53 st. 1 tač. a" }
    scope := fun s => s.inCanton = true ∧ s.serviceWeapon = false ∧ s.buyerHasApproval = false
    deontic := .permission fun _ p => fineOrPrisonTo 36 p }

/-- KZ čl. 50 tač. b with čl. 51 st. 1 tač. f: 'ako je za krivično djelo propisana kazna zatvora bez naznake najmanje mjere, umjesto kazne zatvora može se
izreći novčana kazna'. -/
def mitigation : Exception Case :=
  { source := kzSource "čl. 50 tač. b, čl. 51 st. 1 tač. f", holds := fun s => s.particularlyMitigating = true }

/-- KZ čl. 371 st. 1, quoted above, with čl. 12 st. 1. Conditions: an unauthorised sale of a firearm in the Federation. The court must give prison, up
to three years. -/
def federal : Norm Case Punishment :=
  { source := kzSource "čl. 371 st. 1"
    enacted := 20030801
    scope := fun s => s.inFederation = true ∧ Unauthorised s
    exceptions := [mitigation]
    deontic := .duty fun _ p => prisonFromTo 1 36 p }

/-- Witness: a private person in Zenica, without any document, sells a pistol to a person without an approval; nothing particularly mitigating. -/
def witness : Case :=
  { inCanton := true, inFederation := true, cantonInFederation := fun _ => rfl, buyerHasApproval := false, sellerLicensedDealer := false,
    sellerHasDocument := false, serviceWeapon := false, particularlyMitigating := false }

theorem federal_applies : federal.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  cases he with
  | head => exact fun h => Bool.noConfusion h
  | tail _ h => cases h

theorem collide : Collide cantonal federal witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, federal_applies, .fine, trivial, fun h => h⟩

/-- The witness in words: a private person in Zenica with no document for a pistol sells it to someone without an approval. That is a sale to an 'pojedincu
koji nema odobrenje' (ZDK) and 'neovlašćeno … proda' (KZ). A fine is allowed by the canton; the KZ orders prison. Two legal orders, no clause on priority. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-! ## Controls -/

/-- With particularly mitigating circumstances the KZ allows a fine too, and nothing collides. -/
theorem no_collision_if_mitigated (s : Case) (h : s.particularlyMitigating = true) : ¬ Collide cantonal federal s :=
  not_collide_of_defeated_right ⟨mitigation, List.Mem.head _, h⟩

/-- Any prison sentence the canton allows is within the federal band: only the fine collides. -/
theorem prison_never_collides (m : Nat) (h : fineOrPrisonTo 36 (.prison m)) : prisonFromTo 1 36 (.prison m) := h

/-- *Lex specialis* would not order the two even in one legal order: a licensed dealer selling to such a buyer is reached by the canton alone on the narrow
sense of 'neovlašćeno', a seller without a document who sells to an approved buyer by the KZ alone. -/
theorem conditions_cross : ¬ MoreSpecific cantonal federal ∧ ¬ MoreSpecific federal cantonal :=
  ⟨not_moreSpecific_of (t := { witness with sellerLicensedDealer := true }) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1),
    not_moreSpecific_of (t := { witness with buyerHasApproval := true }) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.2.2)⟩

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `cantonal` tells whether it is the one for the cantonal offence. -/
structure Fixing where
  cantonal : Bool
  punishment : Punishment

def cantonalIfTwo : Norm Case Fixing :=
  { source := cantonal.source
    scope := cantonal.scope
    deontic := .permission fun _ f => f.cantonal = true ∧ fineOrPrisonTo 36 f.punishment }

def federalIfTwo : Norm Case Fixing :=
  { source := federal.source
    scope := federal.scope
    exceptions := federal.exceptions
    deontic := .duty fun _ f => f.cantonal = false → prisonFromTo 1 36 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide cantonalIfTwo federalIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2780
