import BihLaw.Defeasible

/-!
# BIH-3831: the rate at which money seized on a foreign-currency account is converted: the Central Bank's list (Brčko Zakon o Poreznoj upravi čl. 56 st. 1) and the rate of the 'nadležna banka' (čl. 56 st. 5)

Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine, Službeni glasnik Brčko distrikta BiH 11/20. Formalized in MH-78.

* čl. 56 st. 1: "Pljenidbom novčanih sredstava s računa poreznog obveznika vrši se prenos novčanih sredstava s računa poreznog obveznika u banci na JRT.
  Pljenidbom novčanih sredstava se vrši i s bilo kojih deviznih računa poreznog obveznika u iznosu jednakom iznosu u konvertibilnim markama koji se
  plaća po kursnoj listi utvrđenoj od Centralne banke za odgovarajuću stranu valutu."
* čl. 56 st. 5: "Prenos sredstava s deviznog računa poreznog obveznika vrši se u protuvrijednosti u konvertibilnim markama, po kursu utvrđenom od
  strane nadležne banke za odgovarajuću stranu valutu."

**What the finding rests on: 'nadležna banka'.** The act does not define it.
* `Reading.accountBank`: the bank that keeps the account. For it: st. 1 names the Central Bank by its name, st. 5 does not; the Brčko law on enforcement
  procedure, which applies subsidiarily (čl. 6 st. 2), converts a debtor's foreign currency "po kursu po kojem bi banka kod koje se vodi račun
  obavila to preračunavanje" (čl. 195); and read otherwise st. 5 only repeats st. 1.
* `Reading.centralBank`: the Central Bank, the one bank the article names as setting a rate, in nearly the same words ("za odgovarajuću stranu
  valutu"). For it: st. 2 to 4 and 6 call the bank that keeps the account plain 'banka', and 'nadležna' suits a public body. Nothing collides then
  (`apart_if_central_bank`).
No words of the act choose between them.

**One conversion.** By its first sentence the seizure *is* the transfer to the treasury account, so both paragraphs convert one sum once. If st. 1 only
measured the seizure and st. 5 only the transfer, both could be met (`apart_if_two_steps`).
-/

namespace BihLaw.Findings.Bih3831

open BihLaw

/-- Money seized for a tax debt. Rates in ten-thousandths of a KM for one unit of the currency. -/
structure Seizure where
  /-- it is on a foreign-currency account ("devizni račun") -/
  foreignAccount : Bool
  /-- the rate on the Central Bank's list for the currency that day -/
  centralRate : Nat
  /-- the rate the bank that keeps the account has set for it that day -/
  accountBankRate : Nat

inductive Reading where
  | accountBank
  | centralBank

def rateOf : Reading → Seizure → Nat
  | .accountBank => Seizure.accountBankRate
  | .centralBank => Seizure.centralRate

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o Poreznoj upravi Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 11/20", article }

/-- Čl. 56 st. 1. Condition: a seizure from a foreign-currency account. Compliant (conduct: the rate used): the Central Bank's list. -/
def byList : Norm Seizure Nat :=
  { source := src "čl. 56 st. 1", scope := fun s => s.foreignAccount = true, deontic := .duty fun s r => r = s.centralRate }

/-- Čl. 56 st. 5. Condition: a transfer from the taxpayer's foreign-currency account, in the article on seizure. Compliant: the rate of the 'nadležna
banka', on the reading `r`. -/
def byBankAt (r : Reading) : Norm Seizure Nat :=
  { source := src "čl. 56 st. 5", scope := fun s => s.foreignAccount = true, deontic := .duty fun s x => x = rateOf r s }

def byBank : Norm Seizure Nat := byBankAt .accountBank

/-- The witness in words (the figures are an example): a tax debt is collected from a US-dollar account on a day when the Central Bank's list has 1,7000
KM for a dollar and the bank that keeps the account buys dollars at 1,6800. St. 1 converts at the first rate, st. 5 at the second. -/
theorem conflict : GenuineConflict byList byBank :=
  ⟨⟨true, 17000, 16800⟩,
    ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
      fun _ h => absurd (h.1.symm.trans h.2) (by decide)⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- Control: where the two rates are equal (the euro at the legal rate of the Zakon o Centralnoj banci čl. 32), nothing collides. -/
theorem apart_if_equal (s : Seizure) (h : s.centralRate = s.accountBankRate) : ¬ Collide byList byBank s :=
  fun hc => hc.2.2 s.centralRate ⟨rfl, h⟩

/-- The other reading: the 'nadležna banka' is the Central Bank, and the paragraphs say the same. -/
theorem apart_if_central_bank : ¬ GenuineConflict byList (byBankAt .centralBank) :=
  fun ⟨s, hc, _⟩ => hc.2.2 s.centralRate ⟨rfl, rfl⟩

/-- Control: if the seizure were measured at one rate (first component) and the transfer made at another (second), both could be met. -/
theorem apart_if_two_steps (s : Seizure) :
    ∃ c : Nat × Nat, c.1 = s.centralRate ∧ c.2 = s.accountBankRate :=
  ⟨(s.centralRate, s.accountBankRate), rfl, rfl⟩

end BihLaw.Findings.Bih3831
