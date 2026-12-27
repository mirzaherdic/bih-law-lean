import BihLaw.Defects

/-!
# BIH-3925, cross-check (MH-2610)

Second formalization, written without reading `BihLaw.Findings.Bih3925` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-2610 and the text in
`corpus/brcko/zakon-o-preduzecima-brcko-distrikta-bosne-i-hercegovine/` and
`corpus/state/zakon-o-centralnoj-banci-bosne-i-hercegovine/` (the latter read whole).

**The duty** (Zakon o preduzećima Brčko distrikta BiH):

* čl. 353: "Član koji ne uplati ili ne uplati u roku određenom u osnivačkom aktu, zahtijevani iznos na ime osnovnog
  uloga, u obavezi je da plati kamatu na iznos sa zakašnjenjem."
* čl. 2 tač. 13: "«Kamata» označava kamatu po godišnjoj kamatnoj stopi koju određuje Centralna banka Bosne i
  Hercegovine za svoje zajmove bankama u zemlji, od dana prispijeća obaveze do dana plaćanja." The definition holds "u
  ovom zakonu"; čl. 353 names no other rate and does not let the founding act set one (čl. 164 does, for shareholders).
* čl. 352 st. 3: on a reduction of the basic capital, members may be released from paying their part: an exception.

**Why it cannot be met** (Zakon o Centralnoj banci BiH):

* čl. 67 st. 1 tač. a: "Osim ako nije drugačije propisano ovim zakonom, Centralna banka neće: a. davati nikakav kredit
  pod bilo kakvim okolnostima".
* čl. 74 tač. a: "“kredit” je svaka direktna ili indirektna obaveza da se isplati suma novca u zamjenu za pravo otplate
  isplaćene, a nevraćene sume, kao i plaćanje kamata …"; not the banks' deposits, and withdrawals from them, held for
  the required reserves. Čl. 74 tač. h: "To znači da Centrana banka ne može davati kredit".
* No article provides otherwise for loans to banks. Čl. 21 st. 1 speaks of credit its own staff may receive from it;
  čl. 36 st. 3 and 5 of the fee it pays on reserves and of the penalty for a shortfall; čl. 54 of interest it pays on
  deposits. None is a loan to a bank. Čl. 37 also bans every operation on the money market.

**Readings.**

* A rate "za svoje zajmove bankama u zemlji" is a rate of loans the Central Bank may give. A figure announced for loans
  it may not give is not counted: the law gives no power to set one.
* The defined word is taken as defined. A court could fill the gap with the default interest of the law on obligations
  (Zakon o obligacionim odnosima, Brčko, čl. 277 st. 1), but that is another rate than the one čl. 2 tač. 13 orders;
  `other_rate_meetable` shows the finding rests on this.
-/

namespace BihLaw.Findings.Bih3925CrossCheck

open BihLaw

/-! ## The Central Bank's transactions -/

inductive Counterparty where
  /-- "bankama u zemlji" -/
  | domesticBank
  | ownStaff
  | other
  deriving DecidableEq

inductive Dealing where
  /-- money paid out for the right to have it repaid ("zajam") -/
  | loan
  /-- deposits of the required reserves and withdrawals from them -/
  | requiredReserve
  deriving DecidableEq

/-- A dealing of the Central Bank and the annual rate (in hundredths of a percent) it sets for it. -/
structure Transaction where
  counterparty : Counterparty
  dealing : Dealing
  rate : Nat

/-- čl. 74 tač. a: a sum paid out for the right of repayment is a "kredit"; the required reserves are not. -/
def Credit (t : Transaction) : Prop := t.dealing = .loan

/-- "Osim ako nije drugačije propisano ovim zakonom": the only words of the law that may be read as allowing a credit
are those of čl. 21 st. 1 on its own staff (taken so in favour of compliance). -/
def OtherwiseProvided (t : Transaction) : Prop := t.counterparty = .ownStaff

/-- čl. 67 st. 1 tač. a: no credit, unless the law provides otherwise. -/
def MayMake (t : Transaction) : Prop := Credit t → OtherwiseProvided t

/-- čl. 2 tač. 13: `r` is a rate the Central Bank sets for its loans to banks in the country, `may` saying which
transactions the Central Bank may make. -/
def CentralBankLoanRate (may : Transaction → Prop) (r : Nat) : Prop :=
  ∃ t : Transaction, t.dealing = .loan ∧ t.counterparty = .domesticBank ∧ t.rate = r ∧ may t

/-- The Central Bank may make no loan to a bank in the country, so there is no such rate. -/
theorem no_loan_rate (r : Nat) : ¬ CentralBankLoanRate MayMake r := by
  intro ⟨t, hl, hb, _, hm⟩
  have h : t.counterparty = .ownStaff := hm hl
  rw [hb] at h
  cases h

/-! ## The duty to pay interest -/

/-- One contribution of one person to a limited liability company; days are counted from a fixed day. -/
structure Situation where
  /-- "Član" of a "društvo sa ograničenom odgovornošću" under the Brčko law -/
  member : Bool
  /-- "zahtijevani iznos na ime osnovnog uloga", in fening -/
  required : Nat
  /-- the last day of the time "određenom u osnivačkom aktu" -/
  due : Nat
  /-- the day the amount is paid, if it is -/
  paid : Option Nat
  /-- the day of the reckoning, for an amount still unpaid -/
  today : Nat
  /-- čl. 352 st. 3: released from this payment on a reduction of the basic capital -/
  released : Bool

/-- "do dana plaćanja" -/
def lastDay (s : Situation) : Nat := s.paid.getD s.today

/-- "ne uplati ili ne uplati u roku": unpaid after the due day, or paid after it. -/
def Late (s : Situation) : Prop := s.due < lastDay s

/-- A payment of interest: on what amount, at what annual rate, for what days. -/
structure Payment where
  principal : Nat
  rate : Nat
  fromDay : Nat
  toDay : Nat

/-- Interest on the late amount from the due day to the day of payment, at a rate `IsRate` admits. -/
def PaysInterest (IsRate : Nat → Prop) (s : Situation) (c : Payment) : Prop :=
  c.principal = s.required ∧ c.fromDay = s.due ∧ c.toDay = lastDay s ∧ IsRate c.rate

def companyLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article }

/-- čl. 353, with the rate left open. -/
def lateInterestAt (IsRate : Nat → Prop) : Norm Situation Payment :=
  { source := companyLaw "čl. 353",
    scope := fun s => s.member = true ∧ 0 < s.required ∧ Late s,
    exceptions := [{ source := companyLaw "čl. 352 st. 3", holds := fun s => s.released = true }],
    deontic := .duty (PaysInterest IsRate) }

/-- čl. 353 with "kamata" as čl. 2 tač. 13 defines it and the Central Bank bound by čl. 67. -/
def lateInterest : Norm Situation Payment := lateInterestAt (CentralBankLoanRate MayMake)

/-- The duty is impossible in every situation it governs, not only in the witness. -/
theorem impossible_everywhere (s : Situation) (h : lateInterest.applies s) : ImpossibleDutyAt lateInterest s :=
  ⟨h, fun c hc => no_loan_rate c.rate hc.2.2.2⟩

/-- A member owes 1,000 KM of the contribution on day 0 and pays on day 90. -/
def witness : Situation :=
  { member := true, required := 100000, due := 0, paid := some 90, today := 90, released := false }

theorem witness_governed : lateInterest.applies witness := by
  refine ⟨⟨rfl, by decide, by unfold Late; decide⟩, ?_⟩
  intro e he
  simp only [lateInterest, lateInterestAt, List.mem_singleton] at he
  subst he
  exact Bool.false_ne_true

/-- A member of a Brčko limited liability company pays the due 1,000 KM ninety days late, was not released from it, and
must pay interest (čl. 353). The interest is one at the Central Bank's rate for its loans to domestic banks (čl. 2
tač. 13); the Central Bank may give none (čl. 67 st. 1 tač. a), so no payment complies. -/
theorem defect : ImpossibleDuty lateInterest := ⟨witness, impossible_everywhere witness witness_governed⟩

/-! ## Controls -/

/-- With any rate that exists (the law on obligations' default interest, one in the founding act), the duty can be met. -/
theorem other_rate_meetable (IsRate : Nat → Prop) (r : Nat) (h : IsRate r) :
    ¬ ImpossibleDuty (lateInterestAt IsRate) :=
  not_impossibleDuty_of_meetable (compliant := PaysInterest IsRate) rfl
    fun s _ => ⟨⟨s.required, r, s.due, lastDay s⟩, rfl, rfl, rfl, h⟩

/-- Without the ban of čl. 67 the Central Bank could lend to banks at a rate, and the duty could be met: the ban is what
makes it impossible. -/
theorem without_ban_meetable : ¬ ImpossibleDuty (lateInterestAt (CentralBankLoanRate fun _ => True)) :=
  other_rate_meetable _ 500 ⟨⟨.domesticBank, .loan, 500⟩, rfl, rfl, rfl, trivial⟩

/-- A member who pays on the due day owes no interest. -/
theorem on_time_not_governed (s : Situation) (h : s.paid = some s.due) : ¬ lateInterest.applies s := by
  intro ha
  have hl : s.due < s.paid.getD s.today := ha.1.2.2
  rw [h] at hl
  exact Nat.lt_irrefl _ hl

end BihLaw.Findings.Bih3925CrossCheck
