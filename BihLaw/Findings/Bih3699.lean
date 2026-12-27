import BihLaw.Defects

/-!
# BIH-3699 (rejected): tax certificates the liquidation trustee must file within 30 days (Brčko Zakon o likvidacionom postupku čl. 14 st. 1 tač. d, e)

Formalized in MH-2447. Liquidation law ("L"): Službeni glasnik Brčko distrikta BiH 16/19.

* L čl. 14 st. 1: 'Likvidacioni upravnik je dužan odmah nakon stupanja na dužnost, a najkasnije u roku od 30 dana od dana imenovanja, sudu dostaviti: … d) uvjerenje Porezne uprave … o
  izmirenim poreznim obavezama, ne starije od 15 dana od dana podnošenja prijedloga za pokretanje likvidacionog postupka, ako isto nije dostavio predlagač, e) uvjerenje Uprave za
  indirektno oporezivanje … o izmirenim obavezama po indirektnim porezima, ne starije od 15 dana …, ako isto nije dostavio predlagač'.
* L čl. 2 st. 1: 'Likvidacioni postupak služi potpunom namirenju svih povjerilaca pravnog lica unovčenjem njegove imovine.' L čl. 43 st. 6: creditors are paid in full after the sale.
* Brčko Zakon o Poreznoj upravi čl. 14 st. 1: 'Porezno uvjerenje izdaje se na osnovu pismenog zahtjeva poreznog obveznika, njegovog zakonskog zastupnika ili punomoćnika u roku od pet
  dana od dana podnošenja zahtjeva'. St. 3: 'Porezno uvjerenje se izdaje na osnovu podataka iz Jedinstvene evidencije.' St. 6: the court asks for the certificate 'te ukoliko postoje
  neizmirene porezne obaveze' summons the Tax Administration.
* State Zakon o upravnom postupku čl. 162 st. 1, 3 and 5 (for the Indirect Taxation Authority): certificates on facts of official records must be issued, 'u skladu s podacima službene
  evidencije', at the latest within five days.
* Brčko Zakon o obligacionim odnosima čl. 296 st. 1: 'Obavezu može ispuniti ne samo dužnik nego i treće lice.'

**The certificate shows the record; it is not issued only to those who owe nothing.** The tax law has one tax certificate, issued on request from the record. No condition asks
that nothing be owed, and st. 6 reckons with a certificate that shows unpaid tax. The law on procedure says the same for certificates of the indirect tax authority. The liquidation law
exists to pay creditors by selling the property (čl. 2 st. 1), so a certificate that shows the debts serves it, while the strict reading would bar every debtor that owes tax. The trustee
can therefore always file both in time (`meetable`, `not_impossible`). This is an inference: 'o izmirenim' taken by itself can mean that everything is settled.

**The reading not taken** (`impossible_if_only_when_settled`): a certificate exists only once nothing is owed. Then the duty fails where the estate has no cash and nobody else pays; a
member or third person may pay, and the duty can then be met (`strict_met_if_third_person_pays`).
-/

namespace BihLaw.Findings.Bih3699

open BihLaw

/-- A legal person in liquidation whose applicant did not file the certificates. Days are counted from the filing of the proposal (day 0); amounts are in KM. -/
structure Estate where
  /-- the trustee's appointment -/
  appointed : Nat
  /-- tax owed to the Tax Administration, and indirect tax owed -/
  tax : Nat
  indirectTax : Nat
  /-- cash there is before anything is sold -/
  cash : Nat
  /-- the applicant had filed the two certificates (čl. 24 st. 2 b, c) -/
  filedByApplicant : Bool
  deriving Repr

/-- What the trustee does within the period. -/
structure Filing where
  /-- day on which the certificates are requested, issued and given to the court -/
  requested : Nat
  issued : Nat
  delivered : Nat
  /-- tax paid before the certificates are issued, from the cash of the estate and by others -/
  paidFromCash : Nat
  paidByOthers : Nat
  /-- what the certificates show as still owed -/
  shownOwed : Nat
  deriving Repr

def Estate.owed (s : Estate) : Nat := s.tax + s.indirectTax

def src : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o likvidacionom postupku",
    gazette := "Službeni glasnik Brčko distrikta BiH 16/19", article := "čl. 14 st. 1 tač. d, e" }

/-- Common to both readings: the trustee asks after appointment, the certificates are issued within five days and show what is still owed, no more is paid from cash than there is, and
they reach the court within 30 days of the appointment. Certificates issued after the filing of the proposal are never older than 15 days on that day. -/
def filedInTime (s : Estate) (c : Filing) : Prop :=
  s.appointed ≤ c.requested ∧ c.requested ≤ c.issued ∧ c.issued ≤ c.requested + 5 ∧ c.issued ≤ c.delivered ∧ c.delivered ≤ s.appointed + 30 ∧
  c.paidFromCash ≤ s.cash ∧ c.shownOwed = s.owed - (c.paidFromCash + c.paidByOthers)

/-- L čl. 14 st. 1 tač. d and e (quoted above). Condition: the applicant did not file the certificates. -/
def fileCertificates : Norm Estate Filing :=
  { source := src
    scope := fun s => s.filedByApplicant = false
    deontic := .duty filedInTime }

/-- The trustee asks on the day of the appointment and files the certificates five days later, whatever is owed. -/
theorem meetable (s : Estate) : filedInTime s ⟨s.appointed, s.appointed + 5, s.appointed + 5, 0, 0, s.owed⟩ := by
  simp [filedInTime]

/-- The rejection. -/
theorem not_impossible : ¬ ImpossibleDuty fileCertificates :=
  not_impossibleDuty_of_meetable rfl fun s _ => ⟨_, meetable s⟩

/-! ## The reading not taken -/

/-- The strict reading: only a certificate that shows nothing owed is one 'o izmirenim poreznim obavezama'. `others` says how much others are ready to pay. -/
def fileClean (others : Estate → Nat) : Norm Estate Filing :=
  { fileCertificates with deontic := .duty fun s c => filedInTime s c ∧ c.paidByOthers ≤ others s ∧ c.shownOwed = 0 }

/-- The finding's case: 10.000 KM of tax, a building and no cash, and the certificates not filed with the proposal. -/
def witness : Estate := { appointed := 20, tax := 10000, indirectTax := 0, cash := 0, filedByApplicant := false }

/-- On the strict reading the duty cannot be met when nobody else pays. -/
theorem impossible_if_only_when_settled : ImpossibleDuty (fileClean fun _ => 0) := by
  refine ⟨witness, Norm.applies_of_no_exceptions rfl rfl, fun c hc => ?_⟩
  obtain ⟨⟨_, _, _, _, _, h1, h2⟩, h3, h4⟩ := hc
  have h3 : c.paidByOthers ≤ 0 := h3
  simp only [witness, Estate.owed] at h1 h2
  omega

/-- Even on the strict reading it can be met when a member or a third person pays the tax (čl. 296 st. 1 of the law on obligations). -/
theorem strict_met_if_third_person_pays : ¬ ImpossibleDuty (fileClean Estate.owed) :=
  not_impossibleDuty_of_meetable rfl fun s _ =>
    ⟨⟨s.appointed, s.appointed + 5, s.appointed + 5, 0, s.owed, 0⟩, by simp [filedInTime], Nat.le_refl _, rfl⟩

end BihLaw.Findings.Bih3699
