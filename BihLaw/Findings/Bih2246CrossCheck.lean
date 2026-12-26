import BihLaw.Defeasible

/-!
# BIH-2246, blind cross-check (MH-1963)

Independent second formalization, from the claim and the corpus text only. Čl. 243 st. 1 (causing bankruptcy) and čl. 299 st. 2 (fraud on creditors) both reach
the insolvent debtor who gives property away for next to nothing under a false contract. Čl. 49 st. 1 binds the court to 'granicama koje su
zakonom propisane za to krivično djelo'. The witness sentence breaks a ceiling, so mitigation (čl. 50, 51) plays no part.
-/

namespace BihLaw.Findings.Bih2246CrossCheck

/-- The main punishment for the one offence. -/
inductive Penalty where
  /-- 'novčana kazna' -/
  | fine
  /-- 'kazna zatvora', in full months -/
  | prison (months : Nat)
  deriving DecidableEq

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- One person's dealings with their own property. -/
structure Situation where
  /-- bankruptcy can be opened over the person's property, so that there can be a 'buduća stečajna masa' (Zakon o stečaju čl. 4 st. 1 and 2) -/
  canGoBankrupt : Bool
  /-- 'znajući za svoju prezaduženost ili nesposobnost za plaćanje' -/
  knowsInsolvent : Bool
  /-- 'obustavljajući naplaćivanje svojih tražbina' -/
  stopsCollecting : Bool
  /-- 's ciljem da smanji buduću stečajnu masu' -/
  aimsToShrinkEstate : Bool
  /-- 'otuđuje imovinu u bescjenje' -/
  sellsForNothing : Bool
  /-- another way of čl. 243 st. 1, 'u očitoj suprotnosti s urednim privređivanjem': excessive spending, reckless loans, … -/
  otherImprovidentWay : Bool
  /-- 'umanji svoju imovinu' -/
  reducesProperty : Bool
  /-- 'sklopi lažni ugovor' -/
  falseContract : Bool
  /-- another way of čl. 299 st. 2: destroys the property or makes it unusable, sells it in appearance, admits an untrue claim, another fraudulent act -/
  otherFraudulentWay : Bool
  /-- 'prividno ili stvarno pogorša svoje imovinsko stanje' -/
  worsensPosition : Bool
  /-- 'umanji mogućnost ili spriječi namirenje najmanje jednog od svojih povjeritelja' -/
  harmsCreditor : Bool
  /-- bankruptcy follows from it ('prouzrokuje stečaj', čl. 244 st. 1) -/
  bankruptcyFollows : Bool

/-- Two readings of 'obustavljajući naplaćivanje svojih tražbina' in čl. 243 st. 1. -/
inductive Reading where
  /-- it goes with each way of reducing the property, as the sentence is built -/
  | alwaysNeeded
  /-- it is only one more way of acting -/
  | notNeeded
  deriving DecidableEq

/-- Čl. 243 st. 1: 'Ko znajući za svoju prezaduženost ili nesposobnost za plaćanje, obustavljajući naplaćivanje svojih tražbina s ciljem da smanji
buduću stečajnu masu, prekomjerno troši, otuđuje imovinu u bescjenje, … ili na drugi način koji je u očitoj suprotnosti s urednim privređivanjem
umanji svoju imovinu, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' No creditor need be harmed. The heading 'Prouzrokovanje stečaja'
is no condition of the text. St. 2 is for responsible persons, st. 3 for negligence, which the knowledge and the aim exclude. Where the act
causes the bankruptcy, čl. 244 may apply with its own, higher band: written as an exception, so nothing rests on such a case. -/
def causingBankruptcy (r : Reading) : Norm Situation Penalty where
  source := kz "čl. 243 st. 1, čl. 49 st. 1"
  scope s := s.canGoBankrupt = true ∧ s.knowsInsolvent = true ∧ s.aimsToShrinkEstate = true ∧ s.reducesProperty = true ∧
    match r with
    | .alwaysNeeded => s.stopsCollecting = true ∧ (s.sellsForNothing = true ∨ s.otherImprovidentWay = true)
    | .notNeeded => s.stopsCollecting = true ∨ s.sellsForNothing = true ∨ s.otherImprovidentWay = true
  exceptions := [{ source := kz "čl. 244 st. 1", holds := fun s => s.bankruptcyFollows = true }]
  deontic := .permission fun _ p => match p with
    | .fine => False
    | .prison m => 6 ≤ m ∧ m ≤ 60

/-- Čl. 299 st. 2: 'Kaznom iz stava 1 ovog člana kaznit će se ko uništi, prividno proda ili učini neupotrebljivom svoju cjelokupnu imovinu ili neki
njen sastavni dio ili prizna neistinitu tražbinu, sklopi lažni ugovor ili nekom drugom prijevarnom radnjom prividno ili stvarno pogorša svoje
imovinsko stanje i time umanji mogućnost ili spriječi namirenje najmanje jednog od svojih povjeritelja'; st. 1: 'novčanom kaznom ili kaznom
zatvora do jedne godine'. St. 2 takes over only the punishment of st. 1, not its conditions (a pledged thing). -/
def creditorFraud : Norm Situation Penalty where
  source := kz "čl. 299 st. 2, čl. 299 st. 1, čl. 49 st. 1"
  scope s := (s.falseContract = true ∨ s.otherFraudulentWay = true) ∧ s.worsensPosition = true ∧ s.harmsCreditor = true
  deontic := .duty fun _ p => match p with
    | .fine => True
    | .prison m => m ≤ 12

/-- A partner with unlimited liability (a 'dužnik pojedinac'), who knows they cannot pay, stops collecting what is owed to them and, to shrink
the coming estate, passes a car to a friend for next to nothing under a contract that states a full price. A creditor goes unpaid. No
bankruptcy is opened. -/
def witness : Situation :=
  { canGoBankrupt := true, knowsInsolvent := true, stopsCollecting := true, aimsToShrinkEstate := true, sellsForNothing := true
    otherImprovidentWay := false, reducesProperty := true, falseContract := true, otherFraudulentWay := false, worsensPosition := true
    harmsCreditor := true, bankruptcyFollows := false }

/-- Only čl. 243: the same sale under a true contract, with no fraud. -/
def openSale : Situation := { witness with falseContract := false }

/-- Only čl. 299: the debtor is solvent, or believes so, and dodges one creditor. -/
def solventDebtor : Situation := { witness with knowsInsolvent := false }

/-- The conditions cross on both readings and one act holds both articles, with no clause on priority. -/
theorem unsettled (r : Reading) : ¬ Settled (causingBankruptcy r) creditorFraud ∧ ¬ Settled creditorFraud (causingBankruptcy r) :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := openSale) (by cases r <;> simp [causingBankruptcy, openSale, witness]) (by simp [creditorFraud, openSale, witness]))
    (not_moreSpecific_of (t := solventDebtor) (by simp [creditorFraud, solventDebtor, witness]) (by simp [causingBankruptcy, solventDebtor]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem conflict_on_each_reading (r : Reading) : GenuineConflict (causingBankruptcy r) creditorFraud := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 36, ?_, ?_⟩, unsettled r⟩
  · cases r <;> simp [causingBankruptcy, witness]
  · simp [causingBankruptcy, witness]
  · simp [creditorFraud, witness]
  · simp [creditorFraud]
  · simp
  · simp

/-- The partner of `witness` reduces their property knowing of their insolvency and to shrink the estate (čl. 243 st. 1, also where stopping the
collection of claims is always needed), and by a false contract worsens their position so that a creditor goes unpaid (čl. 299 st. 2). Three
years lie within čl. 243 st. 1 and above the one year of čl. 299 st. 2. -/
theorem conflict : GenuineConflict (causingBankruptcy .alwaysNeeded) creditorFraud := conflict_on_each_reading .alwaysNeeded

/-- Control: were the one act two offences (čl. 54 st. 1), each would get a sentence in its own band. -/
theorem no_collision_if_two : ∃ a b : Nat, (6 ≤ a ∧ a ≤ 60) ∧ b ≤ 12 := ⟨36, 12, by decide⟩

end BihLaw.Findings.Bih2246CrossCheck
