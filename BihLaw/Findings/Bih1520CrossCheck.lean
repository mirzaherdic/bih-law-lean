import BihLaw.Defeasible

/-!
# BIH-1520, second formalization (cross-check, MH-1410)

Sick pay after the 42nd day of an official of Bosansko-podrinjski kanton: 70 % of last month's salary under the
cantonal pay law, at least 80 % under the federal health insurance law. The conduct is the monthly amount
(in fening) the official's body pays as compensation.

Written from the articles in `corpus/`, without sight of the first module.
-/

namespace BihLaw.Findings.Bih1520CrossCheck

/-- The five cases of čl. 42 st. 1 of the health insurance law: 1. illness or injury, or a stay in a health
institution for treatment or tests; 2. treatment or tests that cannot be done outside working hours;
3. isolation; 4. accompanying a patient; 5. caring for a spouse or child. -/
inductive Case42 where
  | illnessInjuryOrStay | treatmentOrTests | isolation | companion | carer
  deriving DecidableEq

/-- What brought the inability to work about, as far as either law tells causes apart. -/
inductive Cause where
  | ordinaryIllness | injuryOffWork | workInjury | occupationalDisease | pregnancyComplication | donation | other
  deriving DecidableEq

/-- The groups named in čl. 12 of the pay law (defined in its čl. 2), and anyone else. -/
inductive Office where
  | elected | executive | adviser | appointed | attorney | other
  deriving DecidableEq

structure Sit where
  office : Office
  /-- Holds the office permanently and is paid a salary for it (pay law čl. 7; health insurance law čl. 19 tač. 3).
  A non-professional member of the Assembly does not. -/
  paidOffice : Bool
  /-- Otherwise in an employment relationship in the Federation (health insurance law čl. 19 tač. 1). -/
  employee : Bool
  /-- Still in office: the mandate or the employment has not ended. -/
  inService : Bool
  case42 : Option Case42
  cause : Cause
  /-- Day of the absence, counted from 1. -/
  day : Nat
  /-- The last day of the twelve months of čl. 12 st. 2. -/
  lastDayOf12Months : Nat
  /-- The inability still lasts (čl. 43 st. 2: neither work ability restored nor disability finally found). -/
  unable : Bool
  /-- But for the inability, salary would be due for the time (čl. 42 st. 2 and 3: no unpaid leave). -/
  salaryWouldBeDue : Bool
  forfeits : Bool
  /-- Salary earned for the month before the absence (pay law čl. 12). -/
  cantonalBase : Nat
  /-- Salary paid for the month before the one in which the case arose (čl. 46 st. 1), adjusted under st. 3 where the
  compensation has run over three months. -/
  federalBase : Nat
  /-- A salary was earned in that month (else čl. 46 st. 2 takes the cantonal average). -/
  salaryInBaseMonth : Bool
  minimumWage : Nat
  boardMaximum : Option Nat

/-- Monthly compensation, in fening. -/
abbrev Amount := Nat

/-- The cantonal pay law, 12/21 with 13/23 and 5/24 applied in `corpus/`. -/
def payLaw (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 12/21, 13/23, 5/24", article }

/-- FBiH Zakon o zdravstvenom osiguranju, consolidated from the original and its five amending laws in `corpus/`. -/
def healthLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- Čl. 12 st. 3: "imaju pravo na naknadu plaće u punom iznosu … ako je do odsutnosti s posla došlo iz razloga povrede
na radu". -/
def workInjuryFullPay : Exception Sit :=
  { source := payLaw "čl. 12 st. 3", holds := fun s => s.cause = .workInjury }

/-- Čl. 12 st. 2: "Izabrani zvaničnici, nosioci izvršnih funkcija i savjetnici, imenovano lice, pravobranilac i
zamjenik pravobranioca imaju pravo na naknadu plaće u visini od 70% plaće koju je ostvario za prethodni mjesec prije
odsutnosti s posla zbog bolesti ili povrede za odsutnost s posla duže od 42 dana, a najduže 12 mjeseci, odnosno do
kraja mandata." -/
def cantonal : Norm Sit Amount :=
  { source := payLaw "čl. 12 st. 2"
    scope := fun s => s.office ≠ .other ∧ s.paidOffice = true ∧ s.inService = true ∧
      s.case42 = some .illnessInjuryOrStay ∧ s.unable = true ∧ 42 < s.day ∧ s.day ≤ s.lastDayOf12Months
    exceptions := [workInjuryFullPay]
    deontic := .duty fun s c => c * 100 = 70 * s.cantonalBase }

/-- Čl. 47 st. 2: 100 % for a work injury or occupational disease, for illness and complications caused by pregnancy
and childbirth, and for the donation of tissue or an organ. -/
def fullRate : Exception Sit :=
  { source := healthLaw "čl. 47 st. 2"
    holds := fun s => s.cause = .workInjury ∨ s.cause = .occupationalDisease ∨ s.cause = .pregnancyComplication ∨
      s.cause = .donation }

/-- Čl. 45: no right while the insured caused the inability knowingly, prevents recovery on purpose, "prima plaću ili
obavlja drugu djelatnost", ignores a summons or the treatment, or did not report within three days. -/
def forfeited : Exception Sit := { source := healthLaw "čl. 45", holds := fun s => s.forfeits = true }

/-- Čl. 44: after the employment ends the compensation runs 30 days (12 months for a work injury or occupational
disease). Every case of ended employment is left out here, which only narrows the norm. -/
def employmentEnded : Exception Sit := { source := healthLaw "čl. 44", holds := fun s => s.inService = false }

/-- Čl. 47 st. 3: "Visinu naknade plaće i najviši iznos naknade plaće koja se isplaćuje na teret kantonalnog zavoda
osiguranja utvrđuje upravni odbor kantonalnog zavoda osiguranja." Read in favour of harmony: where the board has
set a maximum below the statutory rate, the rate is not claimed. -/
def cappedByBoard : Exception Sit :=
  { source := healthLaw "čl. 47 st. 3", holds := fun s => ∃ k, s.boardMaximum = some k ∧ k * 100 < 80 * s.federalBase }

/-- Čl. 47 st. 1: "Naknada plaće određuje se u visini od najmanje 80% osnovice za naknadu s tim da ne može biti niža
od iznosa minimalne plaće". The base is "plaća isplaćena osiguraniku za mjesec koji prethodi mjesecu u kojem nastupi
slučaj" (čl. 46 st. 1). Who has it: the insured of čl. 19 tač. 1 to 7, 16 and 17 (čl. 42 st. 1), here employees (tač. 1)
and "lica koja su izabrana ili imenovana na stalne dužnosti u određenim organima državne ili sudske uprave u
Federaciji ili kantonu, ako za taj rad primaju plaću" (tač. 3), while the inability lasts (čl. 43). After 42 days the
employer still computes and pays it, at the cost of the cantonal institute (čl. 56 st. 3), so both norms speak of the
same payment. The board's power in čl. 47 st. 3 is an exception below; čl. 56 st. 2 (the employer sets the amount)
concerns the first 42 days only. -/
def federal : Norm Sit Amount :=
  { source := healthLaw "čl. 47 st. 1, čl. 46 st. 1"
    scope := fun s => ((s.office ≠ .other ∧ s.paidOffice = true) ∨ s.employee = true) ∧ s.case42.isSome = true ∧
      s.unable = true ∧ s.salaryWouldBeDue = true ∧ s.salaryInBaseMonth = true
    exceptions := [fullRate, forfeited, employmentEnded, cappedByBoard]
    deontic := .duty fun s c => 80 * s.federalBase ≤ c * 100 ∧ s.minimumWage ≤ c }

/-- Laws of two legal orders, and neither article gives way to the other. -/
theorem unsettled : ¬ Settled cantonal federal ∧ ¬ Settled federal cantonal :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- Wherever both norms apply and take the same positive base, they collide: the witness is not a corner case. -/
theorem collide_of_same_base {s : Sit} (ha : cantonal.applies s) (hb : federal.applies s)
    (hbase : s.cantonalBase = s.federalBase) (hpos : 0 < s.federalBase) : Collide cantonal federal s := by
  refine ⟨ha, hb, ?_⟩
  intro (c : Nat) ⟨h1, h2, _⟩
  have h1' : @Eq Nat (c * 100) (70 * s.cantonalBase) := h1
  have h2' : 80 * s.federalBase ≤ c * 100 := h2
  omega

/-- A minister of the canton on the 50th day of an ordinary illness; 2.000 KM earned and paid for the month before. -/
def witness : Sit :=
  { office := .executive, paidOffice := true, employee := false, inService := true
    case42 := some .illnessInjuryOrStay, cause := .ordinaryIllness, day := 50, lastDayOf12Months := 365
    unable := true, salaryWouldBeDue := true, forfeits := false, cantonalBase := 200000, federalBase := 200000
    salaryInBaseMonth := true, minimumWage := 100000, boardMaximum := none }

theorem cantonal_applies : cantonal.applies witness := by
  simp [Norm.applies, cantonal, workInjuryFullPay, witness]

theorem federal_applies : federal.applies witness := by
  simp [Norm.applies, federal, fullRate, forfeited, employmentEnded, cappedByBoard, witness]

/-- The minister of the witness is ill beyond 42 days, within twelve months and the mandate, so the pay law gives
exactly 1.400 KM; as a paid holder of a permanent cantonal office they are insured, so the health insurance law gives at
least 1.600 KM. One payment by one payer cannot be both. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of_same_base cantonal_applies federal_applies rfl (by decide), unsettled⟩

end BihLaw.Findings.Bih1520CrossCheck
