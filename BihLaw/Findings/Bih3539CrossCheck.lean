import BihLaw.Defeasible

/-!
# BIH-3539, blind cross-check (MH-2551)

Independent second formalization, from the claim and the corpus text only. Čl. 254 st. 2 (harm to creditors) and čl. 242 st. 2 (harm to
another's rights) both punish the insolvent sole trader who by a false contract moves property away and so harms a creditor: one to five
years, and a fine or up to one year. The court keeps to the limits laid down for the offence (čl. 52 st. 1).
-/

namespace BihLaw.Findings.Bih3539CrossCheck

/-- The Krivični zakonik Republike Srpske, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article }

/-- The sentence for the one offence: prison in full months (`none`: no prison) and whether a fine is imposed. -/
structure Sentence where
  prison : Option Nat
  fine : Bool

/-- Prison of `lo` to `hi` months is part of the sentence. -/
def Prison (lo hi : Nat) (p : Sentence) : Prop := ∃ m, p.prison = some m ∧ lo ≤ m ∧ m ≤ hi

/-- One act of one person towards the creditors of a debtor. -/
structure Situation where
  /-- 'u subjektu privrednog poslovanja'. A sole trader's business is one: čl. 251 st. 1 and 252 st. 1 add 'koji ima svojstvo pravnog lica'
  where only legal persons are meant, čl. 254 does not. -/
  inBusinessEntity : Bool
  /-- the business has no legal personality: the trader's property is the property of the business -/
  soleTrader : Bool
  /-- 'znajući da je taj subjekt postao nesposoban za plaćanje' -/
  knowsInsolvent : Bool
  /-- 'u namjeri da izigra ili ošteti povjerioca' -/
  aimHarmCreditor : Bool
  /-- 'prizna neistinito potraživanje, sastavi lažni ugovor ili nekom drugom prevarnom radnjom' (čl. 242: 'radnjom koja za cilj ima prevaru') -/
  fraudulentAct : Bool
  /-- čl. 242 only: 'uništi, ošteti, prikrije, prividno proda ili učini neupotrebljivom' own property -/
  destroysOrHidesOwnProperty : Bool
  /-- 'ošteti povjerioca' -/
  harmsCreditor : Bool
  /-- 'prividno ili stvarno pogorša svoje imovinsko stanje': the offender's own -/
  worsensOwnAssets : Bool
  /-- 'umanji mogućnost ili spriječi namirenje najmanje jednog od svojih povjerilaca' -/
  hindersOwnCreditor : Bool
  /-- čl. 254 st. 3: 'ako je prema oštećenom zbog toga došlo do pokretanja postupka restrukturiranja ili stečaja' -/
  proceedingsOpened : Bool

/-- 'Znatna šteta' of the creditor (čl. 254 st. 3). -/
def large : OpenTerm Situation :=
  { term := "znatna šteta"
    source := kz "čl. 254 st. 3"
    decidedBy := "the criminal court"
    why := "the code gives no amount and no criterion for considerable harm to a creditor" }

/-- The graver form of čl. 254 st. 3, on either of its grounds. -/
def Graver (s : Situation) : Prop := large.Holds s ∨ s.proceedingsOpened = true

/-- Čl. 254: st. 2 'od jedne do pet godina'; st. 3 'od dvije do deset godina'. -/
def CreditorsBand (s : Situation) (p : Sentence) : Prop :=
  (¬ Graver s → Prison 12 60 p) ∧ (Graver s → Prison 24 120 p)

/-- Čl. 254 st. 2, with st. 3 in its band. 'Lice iz stava 1.' is whoever acts in the business. -/
def creditors : Norm Situation Sentence where
  source := kz "čl. 254 st. 2, čl. 52 st. 1"
  scope s := s.inBusinessEntity = true ∧ s.knowsInsolvent = true ∧ s.aimHarmCreditor = true ∧ s.fraudulentAct = true ∧ s.harmsCreditor = true
  deontic := .permission CreditorsBand

/-- Čl. 242 st. 2 with st. 1: 'novčanom kaznom ili kaznom zatvora do jedne godine'. -/
def RightsBand (p : Sentence) : Prop := (p.prison = none ∧ p.fine = true) ∨ Prison 3 12 p

/-- Čl. 242 st. 2: any debtor, in business or not, who worsens their own property. -/
def rights : Norm Situation Sentence where
  source := kz "čl. 242 st. 2, čl. 242 st. 1, čl. 52 st. 1"
  scope s := (s.destroysOrHidesOwnProperty = true ∨ s.fraudulentAct = true) ∧ s.worsensOwnAssets = true ∧ s.hindersOwnCreditor = true
  deontic := .duty fun _ p => RightsBand p

/-- A sole trader who knows the business can no longer pay sells the workshop by a false contract to a relative, so that a supplier gets
nothing. -/
def witness : Situation :=
  { inBusinessEntity := true, soleTrader := true, knowsInsolvent := true, aimHarmCreditor := true, fraudulentAct := true
    destroysOrHidesOwnProperty := false, harmsCreditor := true, worsensOwnAssets := true, hindersOwnCreditor := true, proceedingsOpened := false }

/-- Only čl. 254: a company's director does it with the company's property. -/
def companyDirector : Situation := { witness with soleTrader := false, worsensOwnAssets := false, hindersOwnCreditor := false }

/-- Only čl. 254, also for a sole trader: a fraud harms a creditor (talked out of a security) and leaves the trader's property as it was. -/
def traderKeepsAssets : Situation := { witness with worsensOwnAssets := false, hindersOwnCreditor := false }

/-- Only čl. 242: a private debtor. -/
def privateDebtor : Situation := { witness with inBusinessEntity := false, soleTrader := false }

/-- The conditions cross, and one act holds both articles, with no clause on priority. -/
theorem unsettled : ¬ Settled creditors rights ∧ ¬ Settled rights creditors :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := companyDirector)
      (by simp [creditors, companyDirector, witness]) (by simp [rights, companyDirector, witness]))
    (not_moreSpecific_of (t := privateDebtor)
      (by simp [rights, privateDebtor, witness]) (by simp [creditors, privateDebtor, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Both articles cover the witness. Three years of prison lie in the band of čl. 254, in its graver form or not, and above
the ceiling of čl. 242 st. 2, which mitigation never lifts. -/
theorem conflict : GenuineConflict creditors rights := by
  refine ⟨witness, ⟨⟨by simp [creditors, witness], by simp [creditors]⟩, ⟨by simp [rights, witness], by simp [rights]⟩,
    ⟨some 36, false⟩, ?_, ?_⟩, unsettled⟩
  · exact ⟨fun _ => ⟨36, rfl, by decide, by decide⟩, fun _ => ⟨36, rfl, by decide, by decide⟩⟩
  · simp [RightsBand, Prison]

/-- Control: čl. 254 st. 2 for sole traders alone. -/
def creditorsTrader : Norm Situation Sentence :=
  { creditors with scope := fun s => creditors.scope s ∧ s.soleTrader = true }

/-- Even so cut down it is not narrower than čl. 242 st. 2, which asks for worsened property of the offender. -/
theorem unsettled_for_traders_alone : ¬ Settled creditorsTrader rights ∧ ¬ Settled rights creditorsTrader :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := traderKeepsAssets)
      (by simp [creditorsTrader, creditors, traderKeepsAssets, witness]) (by simp [rights, traderKeepsAssets, witness]))
    (not_moreSpecific_of (t := privateDebtor)
      (by simp [rights, privateDebtor, witness]) (by simp [creditorsTrader, creditors, privateDebtor, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the act two offences (čl. 56 st. 1), a sentence would be fixed for each in its own band and nothing would collide.
Here the person, the contract and the harm to the same creditor are the same, so it is read as one offence described twice. -/
theorem no_collision_if_two : ∃ a b : Sentence, CreditorsBand witness a ∧ RightsBand b :=
  ⟨⟨some 36, false⟩, ⟨some 6, false⟩,
    ⟨fun _ => ⟨36, rfl, by decide, by decide⟩, fun _ => ⟨36, rfl, by decide, by decide⟩⟩, by simp [RightsBand, Prison]⟩

end BihLaw.Findings.Bih3539CrossCheck
