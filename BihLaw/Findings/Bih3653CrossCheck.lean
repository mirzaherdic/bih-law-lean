import BihLaw.Defeasible

/-!
# BIH-3653, blind cross-check (MH-2718)

Independent second formalization, from the claim and the corpus text only. Čl. 237 st. 1 punishes a debtor who knows they cannot pay and
sells property for next to nothing; čl. 293 st. 2 punishes whoever worsens their own position by a sham contract and so harms a creditor.

Čl. 49 st. 1: 'Sud će učiniocu krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Prison lasts from 30 days
to 20 years (čl. 43 st. 1). Under čl. 50 the court may go below a minimum, to the limits of čl. 51 st. 1. Sentences are counted in full months;
30 days are written as one month.
-/

namespace BihLaw.Findings.Bih3653CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- The sentence for one offence: months of prison (0: none), and whether a fine is imposed. -/
structure Sentence where
  prison : Nat
  fine : Bool

/-- 'novčanom kaznom ili kaznom zatvora do …': a fine alone, or prison up to `hi` months. A fine beside prison is possible only for an offence
'iz koristoljublja' (čl. 41 st. 5). -/
def FineOrPrison (forGain : Bool) (hi : Nat) (c : Sentence) : Prop :=
  (c.prison = 0 ∧ c.fine = true) ∨ (1 ≤ c.prison ∧ c.prison ≤ hi ∧ (c.fine = true → forGain = true))

/-- 'kaznom zatvora od … do …': prison from `lo` (`low` where čl. 50 is met) to `hi` months. A fine alone is never enough: čl. 51 st. 1 allows it only
where no minimum is laid down (f). -/
def PrisonFrom (mitigating forGain : Bool) (lo low hi : Nat) (c : Sentence) : Prop :=
  (if mitigating then low else lo) ≤ c.prison ∧ 1 ≤ c.prison ∧ c.prison ≤ hi ∧ (c.fine = true → forGain = true)

/-- What a debtor did with their property, and what they knew. -/
structure Situation where
  /-- 'znajući za svoju prezaduženost ili nesposobnost za plaćanje' -/
  knowsInsolvent : Bool
  /-- 'obustavljajući naplaćivanje svojih potraživanja s ciljem da smanji buduću stečajnu masu' -/
  stopsCollecting : Bool
  /-- 'otuđuje imovinu u bescjenje' -/
  sellsForNothing : Bool
  /-- another listed way: 'prekomjerno troši', takes on a disproportionate obligation, reckless loans, a deal with an insolvent, claims not collected in
  time, or 'na drugi način … u očitoj suprotnosti s urednim privređivanjem' -/
  otherWasting : Bool
  /-- 'umanji svoju imovinu' -/
  propertyReduced : Bool
  /-- 'sklopi lažni ugovor' -/
  shamContract : Bool
  /-- another listed fraud: destroys, sells in appearance, makes unusable, acknowledges an untrue claim, 'nekom drugom prevarnom radnjom' -/
  otherFraud : Bool
  /-- 'prividno ili stvarno pogorša svoje imovinsko stanje' -/
  positionWorsened : Bool
  /-- 'umanji mogućnost ili spriječi namirenje najmanje jednog od svojih povjerilaca' -/
  creditorHarmed : Bool
  /-- done on purpose; negligence is čl. 237 st. 3, and čl. 293 names none -/
  intent : Bool
  /-- the act brought about the bankruptcy, to avoid paying (čl. 238 st. 1, one to eight years) -/
  bankruptcyCaused : Bool
  /-- 'iz koristoljublja' (čl. 41 st. 5) -/
  forGain : Bool
  /-- 'naročito olakšavajuće okolnosti' (čl. 50) -/
  mitigating : Bool

/-- Čl. 293 st. 2: 'Kaznom iz stava 1 ovoga člana kaznit će se ko uništi, prividno proda ili učini neupotrebljivom svoju cjelokupnu imovinu ili neki njen
sastavni dio ili prizna neistinito potraživanje, sklopi lažni ugovor ili nekom drugom prevarnom radnjom prividno ili stvarno pogorša svoje imovinsko stanje
i time umanji mogućnost ili spriječi namirenje najmanje jednog od svojih povjerilaca'; st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'. -/
def fraudOnCreditors : Norm Situation Sentence where
  source := kz "čl. 293 st. 2, st. 1, čl. 49 st. 1"
  scope s := s.intent = true ∧ (s.shamContract = true ∨ s.otherFraud = true) ∧ s.positionWorsened = true ∧ s.creditorHarmed = true
  exceptions := [{ source := kz "čl. 238 st. 1", holds := fun s => s.bankruptcyCaused = true }]
  deontic := .permission fun s c => FineOrPrison s.forGain 12 c

/-- Čl. 237 st. 1: 'Ko znajući za svoju prezaduženost ili nesposobnost za plaćanje, obustavljajući naplaćivanje svojih potraživanja s ciljem da smanji buduću
stečajnu masu, prekomjerno troši, otuđuje imovinu u bescjenje, … ili na drugi način koji je u očitoj suprotnosti s urednim privređivanjem umanji svoju imovinu,
kaznit će se kaznom zatvora od šest mjeseci do pet godina.' The words on stopping the collection can be read as a condition of every way, or as one more way;
they are encoded as a condition, the narrower reading. The text asks for no bankruptcy; one caused in order not to pay is čl. 238. -/
def causingBankruptcy : Norm Situation Sentence where
  source := kz "čl. 237 st. 1, čl. 49 st. 1"
  scope s := s.intent = true ∧ s.knowsInsolvent = true ∧ s.stopsCollecting = true ∧ (s.sellsForNothing = true ∨ s.otherWasting = true) ∧
    s.propertyReduced = true
  exceptions := [{ source := kz "čl. 238 st. 1", holds := fun s => s.bankruptcyCaused = true }]
  deontic := .duty fun s c => PrisonFrom s.mitigating s.forGain 6 1 60 c

/-- A partner with unlimited liability in a general partnership (Zakon o stečaju čl. 4 st. 2: such a person can be a bankruptcy debtor) knows they cannot pay.
To shrink the future estate they stop collecting what others owe them and sell their business premises to a friend for 1 KM, under a contract that states a
false price already paid. A creditor can no longer be paid from the premises. No bankruptcy has been opened. -/
def witness : Situation :=
  { knowsInsolvent := true, stopsCollecting := true, sellsForNothing := true, otherWasting := false, propertyReduced := true, shamContract := true
    otherFraud := false, positionWorsened := true, creditorHarmed := true, intent := true, bankruptcyCaused := false, forGain := false
    mitigating := false }

/-- Only čl. 293: a debtor who can pay hides one thing under a sham contract from one creditor. -/
def solvent : Situation :=
  { witness with knowsInsolvent := false, stopsCollecting := false, sellsForNothing := false, propertyReduced := false }

/-- Only čl. 237: the sale for next to nothing is open and real, with no fraud. -/
def openSale : Situation := { witness with shamContract := false }

/-- The conditions cross within one act, with no clause on priority. -/
theorem unsettled : ¬ Settled fraudOnCreditors causingBankruptcy ∧ ¬ Settled causingBankruptcy fraudOnCreditors :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := solvent) (by simp [fraudOnCreditors, solvent, witness]) (by simp [causingBankruptcy, solvent, witness]))
    (not_moreSpecific_of (t := openSale) (by simp [causingBankruptcy, openSale, witness]) (by simp [fraudOnCreditors, openSale, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The partner who sells the premises for 1 KM under a sham contract. One sentence has to be prison of at least six months (čl. 237 st. 1), and may be a fine alone
(čl. 293 st. 2). -/
theorem conflict : GenuineConflict fraudOnCreditors causingBankruptcy := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨0, true⟩, ?_, ?_⟩⟩, unsettled⟩
  · simp [fraudOnCreditors, witness]
  · simp [fraudOnCreditors, witness]
  · simp [causingBankruptcy, witness]
  · simp [causingBankruptcy, witness]
  · simp [FineOrPrison, PrisonFrom, witness]
  · simp [FineOrPrison, PrisonFrom, witness]

/-- Čl. 237 st. 1 for the sale for next to nothing alone: the comparison way by way. -/
def saleForNothing : Norm Situation Sentence :=
  { causingBankruptcy with scope := fun s => causingBankruptcy.scope s ∧ s.sellsForNothing = true }

/-- Control: the conditions cross also in that comparison. -/
theorem unsettled_saleForNothing : ¬ Settled fraudOnCreditors saleForNothing ∧ ¬ Settled saleForNothing fraudOnCreditors :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := solvent) (by simp [fraudOnCreditors, solvent, witness]) (by simp [saleForNothing, causingBankruptcy, solvent, witness]))
    (not_moreSpecific_of (t := openSale) (by simp [saleForNothing, causingBankruptcy, openSale, witness]) (by simp [fraudOnCreditors, openSale, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Čl. 237 st. 1 with the stopped collection as one more way, not a condition of all. -/
def collectionAsWay : Norm Situation Sentence :=
  { causingBankruptcy with
    scope := fun s => s.intent = true ∧ s.knowsInsolvent = true ∧ (s.stopsCollecting = true ∨ s.sellsForNothing = true ∨ s.otherWasting = true) ∧
      s.propertyReduced = true }

/-- Control: the conflict holds on that reading too, and also where the debtor goes on collecting. -/
theorem conflict_collection_as_way :
    GenuineConflictAt fraudOnCreditors collectionAsWay { witness with stopsCollecting := false } := by
  refine ⟨⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, ⟨⟨0, true⟩, ?_, ?_⟩⟩, unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := solvent) (by simp [fraudOnCreditors, solvent, witness]) (by simp [collectionAsWay, solvent, witness]))
    (not_moreSpecific_of (t := openSale) (by simp [collectionAsWay, openSale, witness]) (by simp [fraudOnCreditors, openSale, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩
  · simp [fraudOnCreditors, witness]
  · simp [fraudOnCreditors, witness]
  · simp [collectionAsWay, witness]
  · simp [collectionAsWay, causingBankruptcy, witness]
  · simp [FineOrPrison]
  · simp [collectionAsWay, causingBankruptcy, PrisonFrom]

/-- Control: the clash does not depend on the absence of mitigating circumstances. Čl. 51 st. 1 lowers the prison sentence and gives no fine in its place,
whatever the case. -/
theorem fine_never_enough (m g h : Bool) :
    FineOrPrison g 12 ⟨0, true⟩ ∧ ¬ PrisonFrom m h 6 1 60 ⟨0, true⟩ := by
  simp [FineOrPrison, PrisonFrom]

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ x y, FineOrPrison false 12 x ∧ PrisonFrom false false 6 1 60 y :=
  ⟨⟨0, true⟩, ⟨12, false⟩, by simp [FineOrPrison], by simp [PrisonFrom]⟩

end BihLaw.Findings.Bih3653CrossCheck
