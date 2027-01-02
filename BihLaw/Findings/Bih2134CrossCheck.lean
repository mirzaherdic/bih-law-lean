import BihLaw.Defects

/-!
# BIH-2134, cross-check (MH-3085): an action to recover 'novčana primanja iz stava 2. ovog člana'

Written from the claim and the articles, before the first module was opened. Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i
zaštiti porodice sa djecom, Službene novine Kantona Sarajevo 38/14 (official consolidated text), 38/16 to 13/25, čl. 13a:

* st. 1: the beneficiary, guardian or proxy must report a change that could affect the rights within 15 days.
* st. 2 (inserted by 52/21 čl. 5): 'O obavezi iz stava 1. ovog člana, korisnika prava upoznaje nadležni prvostepeni organ u dispozitivu
  prvostepenog rješenja.'
* st. 3 (st. 2 until 52/21): 'Osobe iz stava 1. ovog člana, odnosno osoba koja je preuzimala isplatu novčanih primanja u ime korisnika, a na
  koje korisnik nije imao pravo, dužne su vratiti primljeni iznos, o čemu prvostepeni organ odlučuje rješenjem u kojem određuje način i
  rok povrata sredstava.'
* st. 4 (st. 3 until 52/21, which did not change its words): 'Ukoliko se novčana primanja iz stava 2. ovog člana ne vrate u roku koji odredi
  prvostepeni organ, povrat tog iznosa ostvariće se tužbom kod nadležnog suda, a putem Pravobranilaštva Kantona Sarajevo.'

**The reading.** Cash benefits 'iz stava 2.' are those st. 2 speaks of. Each paragraph is modelled by the things it speaks of (`speaksOf`), read from the
words above. St. 2 has a duty to report, a beneficiary, a body and a decision, and no benefit, payment or repayment. That the decision it names may itself grant a
benefit does not put the benefit into st. 2: it says where the notice stands, not what is paid.
-/

namespace BihLaw.Findings.Bih2134CrossCheck

/-- What the paragraphs of čl. 13a speak of. -/
inductive Matter where
  | dutyToReport
  | beneficiary
  | firstInstanceBody
  | firstInstanceDecision
  /-- cash benefits the beneficiary had no right to -/
  | benefitWithoutRight
  | repaymentDecision
  deriving DecidableEq

/-- The matters of each paragraph of čl. 13a since 52/21. St. 4 is the rule itself. -/
def today : Nat → List Matter
  | 1 => [.beneficiary, .firstInstanceBody, .dutyToReport]
  | 2 => [.dutyToReport, .beneficiary, .firstInstanceBody, .firstInstanceDecision]
  | 3 => [.beneficiary, .benefitWithoutRight, .firstInstanceBody, .repaymentDecision]
  | _ => []

/-- The same before 52/21 (38/16 and 28/18): st. 2 was the paragraph on repayment. -/
def before2021 : Nat → List Matter
  | 1 => today 1
  | 2 => today 3
  | _ => []

/-- A sum received. -/
structure Receipt where
  /-- what was received, in the terms of čl. 13a -/
  matter : Matter
  /-- it is a cash benefit ('novčana primanja') -/
  isCashBenefit : matter = .benefitWithoutRight
  amount : Nat
  /-- the first-instance body set a time for the return -/
  timeSet : Bool
  returnedInTime : Bool

/-- How the canton recovers. -/
inductive Recovery where
  | actionThroughAttorney
  | other

def source : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25"
    article := "čl. 13a st. 4" }

/-- Čl. 13a st. 4, given the text of the article and the paragraph it names. Conditions: cash benefits of that paragraph; a time set by the first-instance
body; no return in it. -/
def recovery (speaksOf : Nat → List Matter) (paragraph : Nat) : Norm Receipt Recovery :=
  { source := source
    scope := fun s => s.matter ∈ speaksOf paragraph ∧ s.timeSet = true ∧ s.returnedInTime = false
    deontic := .duty fun _ c => c = .actionThroughAttorney }

/-- **BIH-2134.** No cash benefit is one of st. 2. -/
theorem defect : DeadRule (recovery today 2) := by
  intro s ⟨h, _, _⟩
  rw [s.isCashBenefit] at h
  revert h
  decide

/-- 500 KM received without a right and not returned in the time set. -/
def unpaid : Receipt := ⟨.benefitWithoutRight, rfl, 50000, true, false⟩

/-- Control: before 52/21 the same words reached such a debt. -/
theorem live_before_2021 : ¬ DeadRule (recovery before2021 2) :=
  not_deadRule_of_scope (s := unpaid) ⟨by decide, rfl, rfl⟩

/-- Control: with 'iz stava 3.' the rule lives today. The inserted paragraph alone kills it. -/
theorem live_if_third : ¬ DeadRule (recovery today 3) :=
  not_deadRule_of_scope (s := unpaid) ⟨by decide, rfl, rfl⟩

end BihLaw.Findings.Bih2134CrossCheck
