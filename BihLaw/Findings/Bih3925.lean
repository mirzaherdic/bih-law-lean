import BihLaw.Defects
import BihLaw.Definitions

/-!
# BIH-3925: interest on a late contribution at the rate the Central Bank of BiH sets for its loans to domestic banks, which the Central Bank may not give

Brčko Zakon o preduzećima (49/11 consolidated, 11/20) against the state Zakon o Centralnoj banci BiH (1/97 to 32/07). Formalized in MH-2609.

**The duty**, čl. 353: 'Član koji ne uplati ili ne uplati u roku određenom u osnivačkom aktu, zahtijevani iznos na ime osnovnog uloga, u obavezi je da
plati kamatu na iznos sa zakašnjenjem.' Čl. 66 says the same for a general partnership.

**What interest is**, čl. 2 item 13: '«Kamata» označava kamatu po godišnjoj kamatnoj stopi koju određuje Centralna banka Bosne i Hercegovine za svoje
zajmove bankama u zemlji, od dana prispijeća obaveze do dana plaćanja.' The article opens 'U ovom zakonu, izraz', so this holds for čl. 353.

**What the Central Bank may do**, čl. 67 st. 1: 'Osim ako nije drugačije propisano ovim zakonom, Centralna banka neće: a. davati nikakav kredit pod bilo
kakvim okolnostima'. Čl. 74 a: 'kredit' is 'svaka direktna ili indirektna obaveza da se isplati suma novca u zamjenu za pravo otplate isplaćene, a
nevraćene sume, kao i plaćanje kamata …', so every loan. Čl. 74 h, on the currency board: 'To znači da Centrana banka ne može davati kredit'.

**Exceptions 'ovim zakonom'.** The act was read whole. None lets the Central Bank lend to a domestic bank. Čl. 74 a leaves out of 'kredit' the deposits
that banks hold there as reserves and withdrawals from them: money of the banks. Čl. 36 st. 3 (a payment to the banks on the reserves) and čl. 54 (interest
on deposits of institutions) are paid *by* the Central Bank; čl. 36 st. 5 is a penalty. Čl. 58 allows help with clearing, not credit. Čl. 31 st. 2
(liabilities, C) names credits in dealings with foreign institutions. Čl. 37 bars every operation on the money market. The only borrower the act seems
to admit is the staff (čl. 21 st. 1: no credit 'od bilo koga drugog osim Centralne banke'); it is written here as an exception, in favour of the other side.

**The inference** (`RateReading`): a rate set 'za svoje zajmove' is the rate of loans the bank gives. No clause says so. If the bank could set such a rate
without lending, its law would not exclude the rate (`announced_rate_possible`).

**Not taken: filling the gap** (`Gap`). A court might apply another rate, or hold that nothing is owed; either way the duty can be met
(`not_defect_if_other_rate`, `not_defect_if_nothing_owed`). The general rule on default interest (Zakon o obligacionim odnosima, Službeni list SFRJ
29/78, as applied in Brčko, čl. 277 st. 1) has the 'stopa utvrđena saveznim zakonom' and is silent on a rate another law defines. The company law says neither: čl. 353 orders the payment without condition, and where the law
wants another rate to come first it says so (čl. 164, the statute of a joint-stock company, which then falls back on 'stopa predviđena ovim zakonom').

**Not a definition defect.** The definition is one, without a circle, and fixes what the word means, whether or not the rate exists
(`definition_not_unsatisfiable`, `definition_not_indeterminate`). What fails is the duty built on it.
-/

namespace BihLaw.Findings.Bih3925

open BihLaw.Definitions

/-! ## The Central Bank -/

/-- To whom the Central Bank might lend. -/
inductive Borrower where
  | domesticBank
  | staff
  | other
  deriving Repr, DecidableEq

/-- What the Central Bank does during the delay. Rates in hundredths of a percent a year. -/
structure CentralBank where
  /-- it gives loans to this kind of borrower -/
  lends : Borrower → Bool
  /-- the yearly rate it has set for its loans to this kind of borrower, if any -/
  rate : Borrower → Option Nat

def cbSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o Centralnoj banci Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 1/97, 29/02, 8/03, 13/03, 14/03, 9/05, 76/06, 32/07", article }

/-- čl. 21 st. 1: 'osoblje Centralne banke ne može … primati kredit, od bilo koga drugog osim Centralne banke', read as letting the bank lend to staff. -/
def staffCredit : Exception Borrower := { source := cbSource "čl. 21 st. 1", holds := fun b => b = .staff }

/-- čl. 67 st. 1 a (quoted above), for every borrower ('nikakav kredit pod bilo kakvim okolnostima'); conduct: whether credit is given. A loan is a
'kredit' by čl. 74 a. 'Osim ako nije drugačije propisano ovim zakonom' is the exception. -/
def creditBan : Norm Borrower Bool :=
  { source := cbSource "čl. 67 st. 1 tač. a"
    scope := fun _ => True
    exceptions := [staffCredit]
    deontic := .duty fun _ gives => gives = false }

/-- The bank keeps to čl. 67 st. 1 a. -/
def Lawful (cb : CentralBank) : Prop :=
  ∀ b, creditBan.applies b → cb.lends b = false

/-- What a rate 'za svoje zajmove' presupposes. -/
inductive RateReading where
  /-- the rate of loans the bank gives (taken) -/
  | ofLoansGiven
  /-- a figure the bank may set without lending -/
  | announcedOnly
  deriving Repr, DecidableEq

/-- The bank's rates are rates of the kind čl. 2 item 13 means. -/
def RatesFit : RateReading → CentralBank → Prop
  | .ofLoansGiven, cb => ∀ b r, cb.rate b = some r → cb.lends b = true
  | .announcedOnly, _ => True

theorem ban_covers_domestic_banks : creditBan.applies .domesticBank := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [creditBan, List.mem_singleton] at he
  subst he
  simp [staffCredit]

/-- A Central Bank that keeps to its law has no rate for loans to domestic banks. -/
theorem no_rate_while_lawful (cb : CentralBank) (hl : Lawful cb) (hf : RatesFit .ofLoansGiven cb) :
    cb.rate .domesticBank = none := by
  cases h : cb.rate .domesticBank with
  | none => rfl
  | some r =>
    have h1 := hf _ _ h
    rw [hl _ ban_covers_domestic_banks] at h1
    exact Bool.noConfusion h1

/-! ## The late contribution -/

/-- A member's contribution to a limited liability company, in fening; days on one count. -/
structure Contribution where
  /-- the debtor is a member of the company -/
  member : Bool
  /-- the amount demanded on account of the basic contribution -/
  amount : Nat
  /-- the last day to pay under the founding act -/
  due : Nat
  /-- a day on which the amount was still unpaid -/
  unpaidOn : Nat
  bank : CentralBank

/-- What the member does: the day the contribution is paid and the interest paid on it, in fening. -/
structure Payment where
  day : Nat
  interest : Nat
  deriving Repr

/-- What applies if the rate of čl. 2 item 13 does not exist. -/
inductive Gap where
  /-- nothing else: the act as written (taken) -/
  | asWritten
  /-- another rate, taken from other rules -/
  | otherRate (r : Nat)
  /-- no interest is owed -/
  | nothingOwed
  deriving Repr

/-- The interest paid is the interest čl. 353 orders. `interestOn amount rate days` is the method of calculation, which the act does not give; nothing depends on it. -/
def Owed (interestOn : Nat → Nat → Nat → Nat) (g : Gap) (s : Contribution) (c : Payment) : Prop :=
  match s.bank.rate .domesticBank, g with
  | some r, _ => c.interest = interestOn s.amount r (c.day - s.due)
  | none, .asWritten => ∃ r, s.bank.rate .domesticBank = some r ∧ c.interest = interestOn s.amount r (c.day - s.due)
  | none, .otherRate r => c.interest = interestOn s.amount r (c.day - s.due)
  | none, .nothingOwed => c.interest = 0

/-- čl. 353 with čl. 2 item 13. Conditions: a member ('Član'); an amount demanded on account of the basic contribution; not paid, or not paid in the time
set in the founding act (unpaid on a day after the last one). Complying: the amount is paid, no earlier than it was still unpaid, with interest at the
rate of čl. 2 item 13 from the day it fell due to the day of payment. -/
def payInterest (interestOn : Nat → Nat → Nat → Nat) (g : Gap) : Norm Contribution Payment :=
  { source :=
      { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
        gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article := "čl. 353, čl. 2 st. 1 tač. 13" }
    scope := fun s => s.member = true ∧ 0 < s.amount ∧ s.due < s.unpaidOn
    deontic := .duty fun s c => s.unpaidOn ≤ c.day ∧ Owed interestOn g s c }

/-- In every case of delay, not only the witness: while the Central Bank keeps to its law, no payment is the interest čl. 353 orders. -/
theorem impossible_while_lawful (interestOn : Nat → Nat → Nat → Nat) (s : Contribution) (hl : Lawful s.bank)
    (hf : RatesFit .ofLoansGiven s.bank) :
    ∀ c, ¬ (s.unpaidOn ≤ c.day ∧ Owed interestOn .asWritten s c) := by
  intro c ⟨_, h⟩
  have hn := no_rate_while_lawful s.bank hl hf
  simp [Owed, hn] at h

/-- A Central Bank that lends to nobody and has set no rate for loans. -/
def currencyBoard : CentralBank := { lends := fun _ => false, rate := fun _ => none }

theorem currencyBoard_lawful : Lawful currencyBoard := fun _ _ => rfl

theorem currencyBoard_fits : RatesFit .ofLoansGiven currencyBoard := by
  intro b r h
  simp [currencyBoard] at h

/-- KM 1,000 due on day 1 and still unpaid 90 days later. -/
def witness : Contribution :=
  { member := true, amount := 100000, due := 1, unpaidOn := 91, bank := currencyBoard }

/-- The witness in words: a member of a Brčko limited liability company had to pay KM 1,000 of their basic contribution by the day set in the founding act
and pays about three months late. Čl. 353 governs it: a member, an amount demanded, the time missed. The interest is that of the rate the Central Bank
sets for its loans to domestic banks. The Central Bank keeps to čl. 67 st. 1 a, gives none and has no such rate, so no sum is the interest owed. -/
theorem defect (interestOn : Nat → Nat → Nat → Nat) : ImpossibleDuty (payInterest interestOn .asWritten) :=
  (impossibleDuty_iff rfl).2
    ⟨witness, ⟨⟨rfl, by decide, by decide⟩, by simp [payInterest]⟩,
      impossible_while_lawful interestOn witness currencyBoard_lawful currencyBoard_fits⟩

/-! ## Controls -/

/-- With a rate, the duty can be met: only the missing rate makes it impossible. -/
theorem meetable_if_rate_exists (interestOn : Nat → Nat → Nat → Nat) (g : Gap) (s : Contribution) (r : Nat)
    (h : s.bank.rate .domesticBank = some r) : ∃ c, s.unpaidOn ≤ c.day ∧ Owed interestOn g s c :=
  ⟨⟨s.unpaidOn, interestOn s.amount r (s.unpaidOn - s.due)⟩, Nat.le_refl _, by simp [Owed, h]⟩

/-- On the other reading of 'za svoje zajmove' a Central Bank that lends to nobody could still have the rate, and the ban on credit would not stand in the way. -/
theorem announced_rate_possible :
    ∃ cb, Lawful cb ∧ RatesFit .announcedOnly cb ∧ ∃ r, cb.rate .domesticBank = some r :=
  ⟨{ lends := fun _ => false, rate := fun _ => some 500 }, fun _ _ => rfl, trivial, 500, rfl⟩

/-- If a court fills the gap with another rate, the duty can always be met. -/
theorem not_defect_if_other_rate (interestOn : Nat → Nat → Nat → Nat) (r : Nat) :
    ¬ ImpossibleDuty (payInterest interestOn (.otherRate r)) := by
  refine not_impossibleDuty_of_meetable rfl ?_
  intro s _
  cases h : s.bank.rate .domesticBank with
  | none => exact ⟨⟨s.unpaidOn, interestOn s.amount r (s.unpaidOn - s.due)⟩, Nat.le_refl _, by simp [Owed, h]⟩
  | some q => exact meetable_if_rate_exists interestOn _ s q h

/-- If no interest were owed without the rate, the duty can always be met. -/
theorem not_defect_if_nothing_owed (interestOn : Nat → Nat → Nat → Nat) :
    ¬ ImpossibleDuty (payInterest interestOn .nothingOwed) := by
  refine not_impossibleDuty_of_meetable rfl ?_
  intro s _
  cases h : s.bank.rate .domesticBank with
  | none => exact ⟨⟨s.unpaidOn, 0⟩, Nat.le_refl _, by simp [Owed, h]⟩
  | some q => exact meetable_if_rate_exists interestOn _ s q h

/-! ## Why not `definition_defect` -/

/-- A charge on a late payment: its yearly rate, and the Central Bank at the time. -/
structure Charge where
  rate : Nat
  bank : CentralBank

/-- čl. 2 item 13 as the only definition of 'Kamata' in the act. The word 'kamatu' inside it is the ordinary word, not the term, so there is no circle. -/
def interestDefinition : DefinitionSet Unit Charge :=
  { defs := [
      { term := ()
        source := (payInterest (fun _ _ _ => 0) .asWritten).source
        scope := "U ovom zakonu"
        quote := "«Kamata» označava kamatu po godišnjoj kamatnoj stopi koju određuje Centralna banka Bosne i Hercegovine za svoje zajmove bankama u zemlji, od dana prispijeća obaveze do dana plaćanja."
        meaning := fun _ x => decide (x.bank.rate .domesticBank = some x.rate) }]
    defined := fun _ => ⟨_, List.mem_singleton.2 rfl, rfl⟩ }

/-- The definition has a meaning: nothing falls under it while there is no rate, but that is a meaning. -/
theorem definition_not_unsatisfiable : ¬ DefinitionUnsatisfiable interestDefinition := by
  refine not_unsatisfiable_of_satisfied (m := fun _ x => decide (x.bank.rate .domesticBank = some x.rate)) ?_
  intro d hd
  simp only [interestDefinition, List.mem_singleton] at hd
  subst hd
  rfl

/-- And only one. -/
theorem definition_not_indeterminate : ¬ DefinitionIndeterminate interestDefinition := by
  refine not_indeterminate_of_determined (determined_of ?_)
  intro m₁ m₂ h₁ h₂ t
  have e₁ := h₁ _ (List.mem_singleton.2 rfl)
  have e₂ := h₂ _ (List.mem_singleton.2 rfl)
  exact e₁.trans e₂.symm

end BihLaw.Findings.Bih3925
