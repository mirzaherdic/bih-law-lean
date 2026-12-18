import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects

/-!
# BIH-0538, cross-check (MH-574)

Second formalization, written without reading `BihLaw.Findings.Bih0538` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim in MH-574 and the texts in `corpus/state/`.

**The texts.**

* Pravilnik o provođenju postupka prinudne naplate indirektnih poreza (Službeni glasnik BiH 35/20), čl. 15 st. 1:
  "U slučajevima predviđenim zakonom, supsidijarno odgovorno lice iz člana 23. Zakona o postupku indirektnog
  oporezivanja obavezno je da plati glavni dug nastao po osnovu indirektnih poreza ukoliko je:
  a) utvrđena nesolventnost glavnog dužnika i pojedinačno i solidarno odgovornog lica u skladu sa članom 88. stav (2)
  ovog Pravilnika i
  b) doneseno rješenje o utvrđivanju supsidijarne odgovornosti."
* čl. 88 st. 2 (chapter VII, "Troškovi postupka"; article heading "Naplata troškova postupka prinudne naplate"):
  "Svi troškovi prinudne naplate koji su u vezi sa predmetom, iskazani u obliku potvrde, fakture, specifikacije ili
  druge isprave sastavni su dio spisa predmeta." It is about cost documents and the case file; it says nothing of
  insolvency and lays down no way of establishing it.
* Where the Pravilnik does establish insolvency: čl. 83 st. 1 ("Nesolventnim se smatraju svi dužnici koji, prema
  saznanju UIO, nemaju imovinu iz koje se može namiriti dug."), čl. 84 st. 1 ("Šef grupe za prinudnu naplatu
  proglašava nesolventnost dužnika i nenaplativost duga."), čl. 84 st. 4 (the short procedure: "službena
  zabilješka, u kojoj se konstatira da dužnik nema imovine za namirenje duga") and st. 5 (one decision on
  insolvency and uncollectability).
* The laws require that declaration before subsidiary liability: Zakon o postupku prinudne naplate indirektnih
  poreza (89/05, 62/11) čl. 20 st. 1 ("UIO poslije proglašenja nesolventnosti glavnog dužnika i pojedinačno i
  solidarno odgovornih lica, ako postoje, izdaje rješenje o proglašenju supsidijarne odgovornosti"); Zakon o
  postupku indirektnog oporezivanja (89/05, 100/13) čl. 21 st. 6 ("Da bi se proglasila supsidijarna odgovornost,
  potrebno je proglasiti nesolventnost (neuspjeh) glavnog dužnika i pojedinačno i solidarno odgovornih lica.").

**The conditions of čl. 15 st. 1**, joined ("ukoliko je: a) … i b) …"): (1) a case provided by law, (2) the person
is subsidiarily liable under ZPIO čl. 23, (3) point a, (4) point b. Point a is read generously for the jointly
liable person: their insolvency is required only if such a person exists (as ZPNIP čl. 20 st. 1 says, "ako
postoje"); the principal debtor's insolvency is required in every case. The defect rests on the principal debtor
alone, so this generous reading only strengthens it.

**The reading.** "utvrđena … u skladu sa članom 88. stav (2)" is read as *established under* čl. 88 st. 2: that
provision is the basis of the establishment (`Reading.basis`). A situation records, for each insolvency
established, the provision it was established under, and an insolvency is established only under a provision that
provides for establishing one (`Provision.providesForInsolvency`, from each provision's text above). čl. 88 st. 2
provides for none, so point a never holds and the rule has no case (`defect`).

Two readings not taken, both live: "in conformity with" čl. 88 st. 2 (established on any basis, čl. 88 st. 2 not
being contradicted: the reference then adds nothing, `conformity_reading_live`), and the reference the rulebook
very likely meant, čl. 84 (`article84_reading_live`).
-/

namespace BihLaw.Findings.Bih0538CrossCheck

open BihLaw

/-- Provisions a situation can name as the basis on which an insolvency was established. -/
inductive Provision where
  /-- Pravilnik čl. 84 st. 1: "Šef grupe za prinudnu naplatu proglašava nesolventnost dužnika …" -/
  | p84st1
  /-- Pravilnik čl. 84 st. 4 (short procedure, an official note that the debtor has no assets) -/
  | p84st4
  /-- Pravilnik čl. 88 st. 2 (cost documents are part of the case file) -/
  | p88st2
  /-- any other provision of the legal order (taken, conservatively, as one that may provide for it) -/
  | other
  deriving DecidableEq, Repr

/-- The provision's text provides for establishing a debtor's insolvency. Only čl. 88 st. 2 is `false`: its words
are about costs and the case file. -/
def Provision.providesForInsolvency : Provision → Bool
  | .p84st1 => true
  | .p84st4 => true
  | .p88st2 => false
  | .other => true

/-- A claim of the principal indirect-tax debt against a person. -/
structure Situation where
  /-- "U slučajevima predviđenim zakonom" -/
  caseProvidedByLaw : Bool
  /-- "supsidijarno odgovorno lice iz člana 23. Zakona o postupku indirektnog oporezivanja" -/
  subsidiaryUnder23 : Bool
  /-- the provision under which the principal debtor's insolvency was established (`none`: not established) -/
  principalInsolvency : Option Provision
  /-- there is a jointly liable person ("pojedinačno i solidarno odgovorno lice") -/
  jointExists : Bool
  /-- the provision under which that person's insolvency was established -/
  jointInsolvency : Option Provision
  /-- "doneseno rješenje o utvrđivanju supsidijarne odgovornosti" -/
  decisionAdopted : Bool
  /-- An insolvency is established only under a provision that provides for establishing one. -/
  principal_basis : ∀ p, principalInsolvency = some p → p.providesForInsolvency = true
  joint_basis : ∀ p, jointInsolvency = some p → p.providesForInsolvency = true

/-- Whether the person pays the principal debt. -/
structure Conduct where
  pays : Bool

/-- How "u skladu sa članom 88. stav (2)" is read. -/
inductive Reading where
  /-- established under čl. 88 st. 2 (the claim's literal reading) -/
  | basis
  /-- established on any basis, in conformity with čl. 88 st. 2 -/
  | conformity
  /-- established under čl. 84 (the reference likely meant) -/
  | article84
  deriving DecidableEq

/-- An insolvency, recorded as the provision it was established under, is "u skladu sa članom 88. stav (2)" on
reading `r`. -/
def Reading.accords : Reading → Option Provision → Prop
  | .basis, e => e = some .p88st2
  | .conformity, e => e.isSome = true
  | .article84, e => e = some .p84st1 ∨ e = some .p84st4

def pravilnik (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw
    act := "Pravilnik o provođenju postupka prinudne naplate indirektnih poreza"
    gazette := "Službeni glasnik BiH 35/20"
    article }

/-- čl. 15 st. 1 on reading `r`: every condition of the paragraph, joined by 'i'; the duty to pay the principal
debt. -/
def ruleOn (r : Reading) : Norm Situation Conduct :=
  { source := pravilnik "čl. 15 st. 1"
    enacted := 20200627
    scope := fun s =>
      s.caseProvidedByLaw = true ∧ s.subsidiaryUnder23 = true ∧
      (r.accords s.principalInsolvency ∧ (s.jointExists = true → r.accords s.jointInsolvency)) ∧
      s.decisionAdopted = true
    deontic := .duty fun _ c => c.pays = true }

/-- čl. 15 st. 1 as written (the claim's reading). -/
def rule : Norm Situation Conduct := ruleOn .basis

/-- čl. 15 st. 1 read literally is a dead rule: point a needs the principal debtor's insolvency established under
čl. 88 st. 2, and an insolvency is established only under a provision that provides for it, which čl. 88 st. 2
does not. -/
theorem defect : DeadRule rule := by
  intro s ⟨_, _, ⟨hp, _⟩, _⟩
  have h := s.principal_basis _ hp
  simp [Provision.providesForInsolvency] at h

/-- A claim where both insolvencies were declared under čl. 84 st. 1 and the decision on subsidiary liability was
adopted. -/
def declaredUnder84 : Situation :=
  { caseProvidedByLaw := true, subsidiaryUnder23 := true
    principalInsolvency := some .p84st1, jointExists := true, jointInsolvency := some .p84st1
    decisionAdopted := true
    principal_basis := by intro p h; cases h; rfl
    joint_basis := by intro p h; cases h; rfl }

/-- Read as "in conformity with" čl. 88 st. 2, the rule is live. -/
theorem conformity_reading_live : ¬ DeadRule (ruleOn .conformity) :=
  not_deadRule_of_scope (s := declaredUnder84) ⟨rfl, rfl, ⟨rfl, fun _ => rfl⟩, rfl⟩

/-- Read as a reference to čl. 84, the rule is live. -/
theorem article84_reading_live : ¬ DeadRule (ruleOn .article84) :=
  not_deadRule_of_scope (s := declaredUnder84) ⟨rfl, rfl, ⟨Or.inl rfl, fun _ => Or.inl rfl⟩, rfl⟩

end BihLaw.Findings.Bih0538CrossCheck
