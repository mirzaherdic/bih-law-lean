import BihLaw.Defeasible

/-!
# BIH-3831, blind cross-check (MH-2579)

Independent second formalization, from the claim and the corpus text only. The Brčko Tax Administration seizes money on a payer's
foreign-currency account. Čl. 56 st. 1 has the marks paid by the Central Bank's rate list; čl. 56 st. 5 has the same transfer made at
the rate set by the 'nadležna banka'.
-/

namespace BihLaw.Findings.Bih3831CrossCheck

/-- Zakon o Poreznoj upravi of Brčko District, at the article given. -/
def zpu (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 11/20"
    article }

/-- Which bank 'nadležna banka' (čl. 56 st. 5) is; the act does not define it. -/
inductive CompetentBank where
  /-- the bank that keeps the account and makes the transfer (st. 3, 6) -/
  | accountBank
  /-- the Central Bank of BiH -/
  | centralBank

/-- One seizure from one account. Rates are in marks for 10,000 units of the currency. -/
structure Situation where
  /-- a ruling on seizure of money on the payer's accounts was served on the bank (čl. 56 st. 2, 3) -/
  seizureRuling : Bool
  /-- the account is in a foreign currency -/
  foreignCurrency : Bool
  /-- money on the account, in cents of the currency (čl. 56 st. 4) -/
  balance : Nat
  centralRate : Nat
  accountBankRate : Nat
  /-- čl. 56 st. 7: the seizure was stopped or put off by a notice to the banks -/
  stopped : Bool

/-- The transfer: what leaves the account and what reaches the single treasury account (JRT). -/
structure Conduct where
  /-- cents of the foreign currency taken -/
  taken : Nat
  /-- fening paid to the JRT -/
  paid : Nat

def scope (s : Situation) : Prop := s.seizureRuling = true ∧ s.foreignCurrency = true ∧ 0 < s.balance

def stop : Exception Situation := { source := zpu "čl. 56 st. 7", holds := fun s => s.stopped = true }

/-- Money is taken (st. 3: 'dužna bezuslovno izvršiti') and the marks paid are its value at `rate`. -/
def At (rate : Nat) (c : Conduct) : Prop := 0 < c.taken ∧ c.paid * 10000 = c.taken * rate

/-- Čl. 56 st. 1: the seizure is the transfer to the JRT ('Pljenidbom … vrši se prenos'), also from foreign-currency accounts 'u iznosu jednakom iznosu
u konvertibilnim markama koji se plaća po kursnoj listi utvrđenoj od Centralne banke za odgovarajuću stranu valutu'. The amount in marks is
the one 'koji se plaća': what is paid is the value on the list. -/
def centralList : Norm Situation Conduct where
  source := zpu "čl. 56 st. 1, 3"
  scope := scope
  exceptions := [stop]
  deontic := .duty fun s c => At s.centralRate c

def bankRate : CompetentBank → Situation → Nat
  | .accountBank, s => s.accountBankRate
  | .centralBank, s => s.centralRate

/-- Čl. 56 st. 5: 'Prenos sredstava s deviznog računa poreznog obveznika vrši se u protuvrijednosti u konvertibilnim markama, po kursu utvrđenom od
strane nadležne banke za odgovarajuću stranu valutu'. -/
def competentRate (b : CompetentBank) : Norm Situation Conduct where
  source := zpu "čl. 56 st. 5, 3"
  scope := scope
  exceptions := [stop]
  deontic := .duty fun s c => At (bankRate b s) c

/-- Money in a floating currency; the rates are examples: 1.7000 on the Central Bank's list, 1.6600 at the bank that keeps the account. -/
def witness : Situation :=
  { seizureRuling := true, foreignCurrency := true, balance := 100000, centralRate := 17000, accountBankRate := 16600, stopped := false }

theorem unsettled (b : CompetentBank) :
    ¬ Settled centralList (competentRate b) ∧ ¬ Settled (competentRate b) centralList :=
  unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Whenever the two rates differ, no transfer of any amount meets both. -/
theorem clash_of_rates_ne (s : Situation) (h : s.centralRate ≠ s.accountBankRate) :
    Deontic.Clash centralList.deontic (competentRate .accountBank).deontic s := by
  intro c ⟨⟨h0, h1⟩, ⟨_, h2⟩⟩
  exact h (Nat.eq_of_mul_eq_mul_left h0 (h1.symm.trans h2))

/-- The seizure from the witness's account is governed by both paragraphs. The act names the Central Bank in st. 1 and writes 'nadležna banka' in
st. 5 of the same article, so another bank is meant: the one that keeps the account. The Brčko enforcement law, which fills gaps
(čl. 6 st. 2), also converts at the rate of 'banka kod koje se vodi račun' (Zakon o izvršnom postupku čl. 195). An inference: see
`no_collision_if_centralBank`. -/
theorem conflict : GenuineConflict centralList (competentRate .accountBank) := by
  refine ⟨witness, ⟨⟨by simp [centralList, scope, witness], ?_⟩, ⟨by simp [competentRate, scope, witness], ?_⟩,
    clash_of_rates_ne witness (by decide)⟩, unsettled _⟩
  · simp [centralList, stop, witness]
  · simp [competentRate, stop, witness]

/-- Control: if 'nadležna banka' were the Central Bank, a transfer at its list meets both. -/
theorem no_collision_if_centralBank (s : Situation) : ¬ Collide centralList (competentRate .centralBank) s := by
  intro ⟨_, _, h⟩
  have h1 : At s.centralRate ⟨10000, s.centralRate⟩ := ⟨by simp, by simp [Nat.mul_comm]⟩
  exact h ⟨10000, s.centralRate⟩ ⟨h1, h1⟩

/-- The two-step reading of st. 1: the list only measures how much currency is taken for a debt of `debt` fening; what is then paid is left to
st. 5. It reads 'koji se plaća' as 'koji se duguje'. -/
def measureOnly (debt : Nat) (s : Situation) (c : Conduct) : Prop := c.taken * s.centralRate = debt * 10000

/-- Control: on that reading the witness's bank can meet both (a debt of 1,700 KM: 1,000.00 units taken, 1,660 KM paid), at the price that the
debt is not covered. -/
theorem both_met_if_two_steps : ∃ c, measureOnly 170000 witness c ∧ At witness.accountBankRate c :=
  ⟨⟨100000, 166000⟩, by simp [measureOnly, witness], by simp [At, witness]⟩

end BihLaw.Findings.Bih3831CrossCheck
