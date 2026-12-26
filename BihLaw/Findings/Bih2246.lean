import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2246: a partner with unlimited liability who cannot pay gives property away by a false contract, to shrink the bankruptcy estate, and harms a creditor: six months to five years (čl. 243 st. 1) vs a fine or up to one year (čl. 299 st. 2)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1612.

The law: 'Ko znajući za svoju prezaduženost ili nesposobnost za plaćanje, obustavljajući naplaćivanje svojih tražbina s ciljem da smanji buduću stečajnu masu, prekomjerno
troši, otuđuje imovinu u bescjenje, preuzme nesrazmjernu obavezu, … ili na drugi način koji je u očitoj suprotnosti s urednim privređivanjem umanji svoju imovinu, kaznit će se kaznom
zatvora od šest mjeseci do pet godina.' (čl. 243 st. 1). 'Kaznom iz stava 1 ovog člana kaznit će se ko uništi, prividno proda ili učini neupotrebljivom svoju cjelokupnu
imovinu ili neki njen sastavni dio ili prizna neistinitu tražbinu, sklopi lažni ugovor ili nekom drugom prijevarnom radnjom prividno ili stvarno pogorša svoje imovinsko stanje i time
umanji mogućnost ili spriječi namirenje najmanje jednog od svojih povjeritelja.' (čl. 299 st. 2); the punishment of st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'.

Modelling choices.
* Situation: a person diminishes their own property. The act does not itself cause the opening of bankruptcy (`notCaused`): then čl. 244 st. 1 ('Lažni stečaj') would be the
  special offence. Čl. 243 speaks of the 'buduća stečajna masa', so no bankruptcy need follow. But there must be a person whose property can become one: of natural
  persons, only a 'komplementar' or a member with unlimited joint liability (Zakon o stečaju, Službene novine Federacije BiH 53/21, 19/25, čl. 4 st. 1 and 2). Added in MH-1963
  (`canGoBankrupt`), after the cross-check. A legal person's responsible person (čl. 243 st. 2, 246 st. 2) is not modelled.
* 'Obustavljajući naplaćivanje svojih tražbina s ciljem …' stands before the list and is read as a condition of every act in it. Selling a warehouse for one mark is a disposal
  'u bescjenje' by any measure; čl. 299 is met by a contract that states a price never paid ('sklopi lažni ugovor').
* Does the aim against the bankruptcy estate make čl. 243 special? Read: no. The aim narrows čl. 243 on one side, but it asks neither for a deceit nor for a creditor who
  is in fact left with less: open overspending is enough. Čl. 299 asks for both, and for no insolvency. Only if čl. 243 were confined to deceit that harms a creditor
  would it be strictly narrower and prevail: `settled_if_always_deceit`.
* Conduct: the punishment the court determines for the act. A statutory band bounds the court and leaves the choice within it to the court
  (čl. 49 st. 1: 'Sud će učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in
  BIH-0096, one band is the permission to choose within it, the other the duty to stay within it. As two duties only, overlapping bands
  would not collide.
* Mitigation (čl. 50, 51 st. 1) lowers a floor and never lifts a ceiling: the witness sentence is above a ceiling, so mitigation does not touch it.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month, and the general maximum of 20 years; terms counted in days are not modelled.
* One offence described twice, or two? Čl. 54 st. 1 has a sentence determined for each of 'više krivičnih djela'; it does not say when one act
  is several. The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Here there is one: the same person, by the same sale, takes the same property from the same creditors; the bankruptcy estate serves their settlement. Čl. 243 adds the knowledge and the aim, čl. 299 the deceit: ways of acting, not another harm.
  Were they two, each band would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order them; neither article names the other or gives way to a graver offence (as čl. 216 st. 2,
  227, 270 and 315 do). The conditions cross, so specialis does not order them either.
-/

namespace BihLaw.Findings.Bih2246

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
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- A person diminishes their own property. -/
structure Case where
  /-- Bankruptcy can be opened over their property, so that there can be a 'buduća stečajna masa' (Zakon o stečaju čl. 4 st. 1, 2). -/
  canGoBankrupt : Bool
  /-- They know that they are over-indebted or unable to pay (čl. 243 st. 1). -/
  knowsInsolvency : Bool
  /-- They stop collecting their claims, aiming to diminish the future bankruptcy estate (čl. 243 st. 1). -/
  stopsCollecting : Bool
  /-- They overspend, sell for next to nothing or otherwise act plainly against orderly business (the list of čl. 243 st. 1). -/
  againstOrderlyBusiness : Bool
  /-- A false contract or another act of deceit, or one of the other acts listed in čl. 299 st. 2. -/
  deceit : Bool
  /-- By it a creditor's chance to be paid is diminished or gone (čl. 299 st. 2). -/
  creditorHarmed : Bool
  /-- The act causes the bankruptcy itself (čl. 244 st. 1). -/
  causesBankruptcy : Bool
  /-- The cases of čl. 244 are left out. -/
  notCaused : causesBankruptcy = false

/-- Čl. 243 st. 1, quoted above. The court may impose six months to five years. -/
def shrinkingEstate : Norm Case Punishment :=
  { source := kzSource "čl. 243 st. 1"
    scope := fun s => s.canGoBankrupt = true ∧ s.knowsInsolvency = true ∧ s.stopsCollecting = true ∧ s.againstOrderlyBusiness = true
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 299 st. 2 with the punishment of st. 1, quoted above. The court must stay within a fine or one year. -/
def creditorFraud : Norm Case Punishment :=
  { source := kzSource "čl. 299 st. 1, 2"
    scope := fun s => s.deceit = true ∧ s.creditorHarmed = true
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: an over-indebted partner with unlimited liability stops collecting debts and gives a warehouse to a relative for one mark, under a contract that states a full price. -/
def witness : Case :=
  { canGoBankrupt := true, knowsInsolvency := true, stopsCollecting := true, againstOrderlyBusiness := true, deceit := true, creditorHarmed := true,
    causesBankruptcy := false, notCaused := rfl }

/-- The partner openly spends the money instead: čl. 243 only. -/
def openSpending : Case := { witness with deceit := false }

/-- A debtor who could pay hides property from one creditor by a false contract: čl. 299 only. -/
def solventDebtor : Case := { witness with knowsInsolvency := false, stopsCollecting := false, againstOrderlyBusiness := false }

theorem collide : Collide shrinkingEstate creditorFraud witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .prison 36, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

theorem not_narrower : ¬ MoreSpecific shrinkingEstate creditorFraud ∧ ¬ MoreSpecific creditorFraud shrinkingEstate :=
  ⟨not_moreSpecific_of (t := openSpending) ⟨rfl, rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1),
    not_moreSpecific_of (t := solventDebtor) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.2.1)⟩

/-- The witness in words: a partner with unlimited liability who knows that they cannot pay stops collecting what others owe them, to leave less for the bankruptcy, and transfers a warehouse to a
relative for one mark under a contract that states a full price; a creditor is left unpaid. They give property away for next to nothing with that aim (čl. 243 st. 1), and by a false
contract worsen their position so that a creditor cannot be paid (čl. 299 st. 2). Three years of prison are allowed by the first and above the ceiling of the second. -/
theorem conflict : GenuineConflict shrinkingEstate creditorFraud :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl not_narrower.1 not_narrower.2
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The reading not taken -/

/-- Čl. 243 st. 1 if it were confined to deceit that harms a creditor. -/
def shrinkingByDeceit : Norm Case Punishment :=
  { shrinkingEstate with scope := fun s => shrinkingEstate.scope s ∧ s.deceit = true ∧ s.creditorHarmed = true }

/-- Then čl. 243 is the special offence and prevails. -/
theorem settled_if_always_deceit : Settled shrinkingByDeceit creditorFraud :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, solventDebtor, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1.2.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for čl. 243 st. 1. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- The band of čl. 243 st. 1, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := shrinkingEstate.source
    scope := shrinkingEstate.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- The band of čl. 299 st. 2, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := creditorFraud.source
    scope := creditorFraud.scope
    deontic := .duty fun _ f => f.first = false → fineOrPrisonTo 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2246
