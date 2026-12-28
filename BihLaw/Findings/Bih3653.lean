import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3653: an insolvent debtor gives property away by a false contract to shrink the bankruptcy estate, and harms a creditor: six months to five years (Brčko Krivični zakon čl. 237 st. 1) vs a fine or up to one year (čl. 293 st. 2)

The Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, consolidated text, with 3/24 and 14/24 applied in corpus/).
Formalized in MH-2653.

The law: 'Ko znajući za svoju prezaduženost ili nesposobnost za plaćanje, obustavljajući naplaćivanje svojih potraživanja s ciljem da smanji buduću stečajnu masu, prekomjerno
troši, otuđuje imovinu u bescjenje, … ili na drugi način koji je u očitoj suprotnosti s urednim privređivanjem umanji svoju imovinu, kaznit će se kaznom zatvora od šest
mjeseci do pet godina.' (čl. 237 st. 1). 'Kaznom iz stava 1 ovoga člana kaznit će se ko uništi, prividno proda ili učini neupotrebljivom svoju cjelokupnu imovinu ili neki
njen sastavni dio ili prizna neistinito potraživanje, sklopi lažni ugovor ili nekom drugom prevarnom radnjom prividno ili stvarno pogorša svoje imovinsko stanje i time
umanji mogućnost ili spriječi namirenje najmanje jednog od svojih povjerilaca.' (čl. 293 st. 2); the punishment of st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'.

Modelling choices.
* Who: čl. 237 st. 1 speaks of 'svoju imovinu' and a 'buduća stečajna masa', so of a person over whose own property bankruptcy can be opened (`canGoBankrupt`). Of natural
  persons that is only the 'komplementar' and the member with unlimited joint liability (Brčko Zakon o stečaju, 18/25, čl. 4 st. 2), not every trader. The
  responsible person of a company (čl. 237 st. 2) is not modelled.
* 'Obustavljajući naplaćivanje … s ciljem …' stands before the list and is read as a condition of every act in it; the witness meets it on either reading.
* An act that itself causes the bankruptcy, with the aim of not paying, is čl. 238 ('Lažni stečaj', one to eight years): an exception of both norms.
* Is čl. 237 special because of its aim? No: it asks neither for a deceit nor for a creditor who is in fact left with less; open overspending is enough. Only if it were
  confined to deceit that harms a creditor would it be narrower and prevail: `settled_if_always_deceit`.
* Conduct: the punishment the court determines for the act. A band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within it, the other the duty to
  stay within it. As two duties only, overlapping bands would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling. Prison lasts from 30 days, written as one month, to
  20 years (čl. 43 st. 1); terms counted in days are not modelled.
* One offence described twice (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person by the same sale takes the same
  property from the same creditors, whom the estate serves too. Čl. 237 adds the knowledge and the aim, čl. 293 the deceit; no other harm. Were they two:
  `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence; the conditions cross, so specialis does not
  order them either.
-/

namespace BihLaw.Findings.Bih3653

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- A person diminishes their own property. -/
structure Case where
  /-- Bankruptcy can be opened over their property (Zakon o stečaju čl. 4 st. 1, 2). -/
  canGoBankrupt : Bool
  /-- They know that they are over-indebted or unable to pay (čl. 237 st. 1). -/
  knowsInsolvency : Bool
  /-- They stop collecting their claims, aiming to diminish the future bankruptcy estate (čl. 237 st. 1). -/
  stopsCollecting : Bool
  /-- They overspend, sell for next to nothing or otherwise diminish their property plainly against orderly business (the list of čl. 237 st. 1). -/
  againstOrderlyBusiness : Bool
  /-- A false contract, another act of deceit, or one of the other acts listed in čl. 293 st. 2. -/
  deceit : Bool
  /-- By it a creditor's chance to be paid is diminished or gone (čl. 293 st. 2). -/
  creditorHarmed : Bool
  /-- The act causes the bankruptcy itself, with the aim of not paying (čl. 238 st. 1). -/
  causesBankruptcy : Bool

/-- Čl. 238, the special offence where the act causes the bankruptcy. -/
def falseBankruptcy : Exception Case := { source := kzSource "čl. 238", holds := fun s => s.causesBankruptcy = true }

/-- Čl. 237 st. 1, quoted above. The court may impose six months to five years. -/
def shrinkingEstate : Norm Case Punishment :=
  { source := kzSource "čl. 237 st. 1"
    scope := fun s => s.canGoBankrupt = true ∧ s.knowsInsolvency = true ∧ s.stopsCollecting = true ∧ s.againstOrderlyBusiness = true
    exceptions := [falseBankruptcy]
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 293 st. 2 with the punishment of st. 1, quoted above. The court must stay within a fine or one year. -/
def creditorFraud : Norm Case Punishment :=
  { source := kzSource "čl. 293 st. 2"
    scope := fun s => s.deceit = true ∧ s.creditorHarmed = true
    exceptions := [falseBankruptcy]
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: an insolvent partner with unlimited liability stops collecting debts and gives a warehouse to a relative for one mark, under a contract that states a full price. -/
def witness : Case :=
  { canGoBankrupt := true, knowsInsolvency := true, stopsCollecting := true, againstOrderlyBusiness := true, deceit := true, creditorHarmed := true,
    causesBankruptcy := false }

/-- The partner openly spends the money instead: čl. 237 only. -/
def openSpending : Case := { witness with deceit := false }

/-- A debtor who could pay hides property from one creditor by a false contract: čl. 293 only. -/
def solventDebtor : Case := { witness with knowsInsolvency := false, stopsCollecting := false, againstOrderlyBusiness := false }

theorem not_excepted : ∀ e ∈ [falseBankruptcy], ¬ e.holds witness := by
  intro e he h
  cases List.mem_singleton.1 he
  exact Bool.noConfusion h

theorem estate_applies : shrinkingEstate.applies witness := ⟨⟨rfl, rfl, rfl, rfl⟩, not_excepted⟩

theorem fraud_applies : creditorFraud.applies witness := ⟨⟨rfl, rfl⟩, not_excepted⟩

theorem not_narrower : ¬ MoreSpecific shrinkingEstate creditorFraud ∧ ¬ MoreSpecific creditorFraud shrinkingEstate :=
  ⟨not_moreSpecific_of (t := openSpending) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := solventDebtor) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)⟩

/-- The witness in words: a partner with unlimited liability who knows that they cannot pay stops collecting what others owe them, to leave less for the bankruptcy, and
transfers a warehouse to a relative for one mark under a contract that states a full price; a creditor is left unpaid. They dispose of property for next to nothing with that
aim (čl. 237 st. 1), and by a false contract worsen their position so that a creditor cannot be paid (čl. 293 st. 2). Three years of prison are allowed by the first and
above the ceiling of the second. -/
theorem conflict : GenuineConflict shrinkingEstate creditorFraud :=
  ⟨witness, ⟨estate_applies, fraud_applies, .prison 36, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The other way round -/

/-- Čl. 293 st. 2 as what the court may impose. -/
def fraudMay : Norm Case Punishment := { creditorFraud with deontic := .permission fun _ p => fineOrPrisonTo 12 p }

/-- Čl. 237 st. 1 as the band the court must keep. Mitigation brings its floor to 30 days of prison (čl. 51 st. 1 tač. e), never to a fine. -/
def estateMust : Norm Case Punishment := { shrinkingEstate with deontic := .duty fun _ p => prisonFromTo 1 60 p }

/-- A fine is allowed by čl. 293 and never by čl. 237 st. 1, even with mitigation. -/
theorem conflict_fine : GenuineConflict fraudMay estateMust :=
  ⟨witness, ⟨fraud_applies, estate_applies, .fine, trivial, fun h => h⟩,
    unsettled_within_act_of_incomparable rfl not_narrower.2 not_narrower.1
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading not taken -/

/-- Čl. 237 st. 1 if it were confined to deceit that harms a creditor. -/
def shrinkingByDeceit : Norm Case Punishment :=
  { shrinkingEstate with scope := fun s => shrinkingEstate.scope s ∧ s.deceit = true ∧ s.creditorHarmed = true }

/-- Then čl. 237 is the special offence and prevails. -/
theorem settled_if_always_deceit : Settled shrinkingByDeceit creditorFraud :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, solventDebtor, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 237 st. 1. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 237 st. 1, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := shrinkingEstate.source
    scope := shrinkingEstate.scope
    exceptions := shrinkingEstate.exceptions
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- The band of čl. 293 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := creditorFraud.source
    scope := creditorFraud.scope
    exceptions := creditorFraud.exceptions
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3653
