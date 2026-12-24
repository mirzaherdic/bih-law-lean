import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1520: sick pay of Bosansko-podrinjski kanton officials after 42 days: 70 % of the earlier pay (BPK pay law čl. 12 st. 2) vs at least 80 % (FBiH Zakon o zdravstvenom osiguranju čl. 47 st. 1, 46 st. 1)

Formalized in MH-1058.

BPK Zakon o plaćama i naknadama u organima vlasti, čl. 12:
* st. 2: 'Izabrani zvaničnici, nosioci izvršnih funkcija i savjetnici, imenovano lice, pravobranilac i zamjenik pravobranioca imaju pravo na
  naknadu plaće u visini od 70% plaće koju je ostvario za prethodni mjesec prije odsutnosti s posla zbog bolesti ili povrede za odsutnost s
  posla duže od 42 dana, a najduže 12 mjeseci, odnosno do kraja mandata.'
* st. 3: full pay 'ako je do odsutnosti s posla došlo iz razloga povrede na radu'.
* čl. 2 tač. d: the 'imenovana lica', among them the 'rukovodilac samostalne uprave i samostalne upravne organizacije'.

FBiH Zakon o zdravstvenom osiguranju:
* čl. 42 st. 1: insured persons of čl. 19 tač. 1 to 7, 16 and 17 have the right to compensation while temporarily unfit for work (tač. 1:
  illness or injury). Čl. 19 tač. 1: persons in an employment relationship; tač. 3: 'lica koja su izabrana ili imenovana na stalne dužnosti u
  određenim organima državne ili sudske uprave u Federaciji ili kantonu, ako za taj rad primaju plaću'.
* čl. 42 st. 2: only for days for which pay or compensation would be due under the employment rules; st. 3: not during unpaid leave.
* čl. 43 st. 1: from the first day and as long as the unfitness lasts. Čl. 44: at most 30 days after the employment ends.
* čl. 45: the grounds on which the right is lost.
* čl. 46 st. 1: the base is the pay paid for the month before the month in which the case arose.
* čl. 47 st. 1: 'Naknada plaće određuje se u visini od najmanje 80% osnovice za naknadu s tim da ne može biti niža od iznosa minimalne plaće
  važeće za mjesec za koji se utvrđuje naknada.' St. 2: 100 % in three cases.
* čl. 56 st. 3: the employer calculates and pays it also after 42 days, at the charge of the cantonal institute.

Modelling choices.
* Situation: a full calendar month of the absence. Conduct: the compensation for that month, net, in fening.
* The witness is the head of an independent cantonal administration, not a member of the Assembly or the Government: that post is in an 'organ
  uprave', so the doubt how far the words 'organi državne ili sudske uprave' of čl. 19 tač. 3 reach does not touch it.
* The base is one amount for both norms: both take the pay of the month before the absence. The revaluation of čl. 46 st. 3 (after three
  months, if pay rose by more than 5 %) could only raise the federal amount; the witness month lies before it.
* The FBiH pay law of the authorities (45/10) čl. 10 st. 2 has the same 70 % for the officials of the Federation. It is no exception here: it
  governs federal officials, and allowances in cantonal bodies are outside that law (Constitutional Court of FBiH, U-25/17; MH-982).
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms; neither text gives way to the other.
-/

namespace BihLaw.Findings.Bih1520

/-- The groups of persons the cantonal law pays. -/
inductive Post where
  | electedOfficial
  | executive
  | adviser
  /-- 'imenovano lice' (čl. 2 tač. d), e.g. the head of an independent administration -/
  | appointed
  | attorney
  /-- 'državni službenik' or 'namještenik': čl. 27, not čl. 12 -/
  | staff
  deriving DecidableEq, Repr

/-- Why the person is absent. -/
inductive Cause where
  | illness
  | injury
  | workInjury
  | occupationalDisease
  | pregnancyComplication
  | tissueDonation
  deriving DecidableEq, Repr

/-- A full calendar month of a person's absence from work. -/
structure Month where
  post : Post
  /-- In an employment relationship (health insurance law čl. 19 tač. 1). -/
  employed : Bool
  /-- Elected or appointed to a permanent duty in a body named in čl. 19 tač. 3, and paid for it. -/
  permanentPaidDuty : Bool
  cause : Cause
  /-- Which day of the uninterrupted absence the first day of the month is. -/
  firstDay : Nat
  /-- The month lies within twelve months of the absence. -/
  withinTwelveMonths : Bool
  /-- The mandate (the employment) lasts through the month. -/
  inOffice : Bool
  /-- Pay or compensation would be due for the days of the month under the employment rules (čl. 42 st. 2). -/
  payDays : Bool
  /-- One of the grounds of čl. 45 of the health insurance law on which the right is lost. -/
  rightLost : Bool
  /-- On unpaid leave (čl. 42 st. 3). -/
  unpaidLeave : Bool
  /-- The pay for the month before the absence, in fening. -/
  earlierPay : Nat
  /-- The minimum pay valid for the month, in fening. -/
  minimumPay : Nat
  deriving Repr

/-- The compensation paid for the month, in fening. -/
structure Payment where
  paid : Nat
  deriving DecidableEq, Repr

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o plaćama i naknadama u organima vlasti Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 12/21, 13/23, 5/24", article }

def healthSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- BPK pay law čl. 12 st. 2 (quoted above).

Conditions encoded: one of the persons named (all groups but the staff); absent for illness or injury (every cause of the type is one, save
the donation of tissue, which is neither); after the 42nd day; within twelve months; before the end of the mandate. Exception: an injury at
work (st. 3). Compliant: exactly 70 % of the earlier pay. -/
def cantonal : Norm Month Payment :=
  { source := cantonalSource "čl. 12 st. 2"
    enacted := 20220101
    scope := fun m => m.post ≠ .staff ∧ m.cause ≠ .tissueDonation ∧ 42 < m.firstDay ∧
      m.withinTwelveMonths = true ∧ m.inOffice = true
    exceptions := [{ source := cantonalSource "čl. 12 st. 3", holds := fun m => m.cause = .workInjury }]
    deontic := .duty fun m p => 100 * p.paid = 70 * m.earlierPay }

/-- The cases of 100 % (health insurance law čl. 47 st. 2). -/
def FullRate (c : Cause) : Prop :=
  c = .workInjury ∨ c = .occupationalDisease ∨ c = .pregnancyComplication ∨ c = .tissueDonation

/-- Health insurance law čl. 47 st. 1 with čl. 19 tač. 1 and 3, 42, 43, 44, 45 and 46 st. 1 (quoted above).

Conditions encoded: insured as an employee or as the holder of a permanent paid duty; absent as unfit for work (the situation type); still in
office (after that čl. 44 gives 30 days, left out); days for which pay or compensation would be due. Exceptions: loss of the right (čl. 45),
unpaid leave (čl. 42 st. 3), the cases of 100 % (čl. 47 st. 2). Compliant: at least 80 % of the base and at least the minimum pay. -/
def federal : Norm Month Payment :=
  { source := healthSource "čl. 47 st. 1"
    enacted := 19980102
    scope := fun m => (m.employed = true ∨ m.permanentPaidDuty = true) ∧ m.inOffice = true ∧ m.payDays = true
    exceptions :=
      [ { source := healthSource "čl. 45", holds := fun m => m.rightLost = true },
        { source := healthSource "čl. 42 st. 3", holds := fun m => m.unpaidLeave = true },
        { source := healthSource "čl. 47 st. 2", holds := fun m => FullRate m.cause } ]
    deontic := .duty fun m p => 80 * m.earlierPay ≤ 100 * p.paid ∧ m.minimumPay ≤ p.paid }

/-- Wherever both govern and there was any earlier pay, they collide, whatever the minimum pay is. -/
theorem collide_of_pay (m : Month) (ha : cantonal.applies m) (hb : federal.applies m) (hp : 0 < m.earlierPay) :
    Collide cantonal federal m := by
  refine ⟨ha, hb, fun p ⟨h₁, h₂⟩ => ?_⟩
  have h₁ : 100 * p.paid = 70 * m.earlierPay := h₁
  have h₂ : 80 * m.earlierPay ≤ 100 * p.paid ∧ m.minimumPay ≤ p.paid := h₂
  omega

/-- Witness: the appointed head of an independent administration of the canton, employed and paid, falls ill (no injury at work). In the
calendar month that begins on the 45th day of the absence the mandate still runs. Pay before the illness 2.000 KM; minimum pay 1.000 KM (an
invented figure, chosen so that it decides nothing). -/
def witness : Month :=
  { post := .appointed, employed := true, permanentPaidDuty := true, cause := .illness, firstDay := 45, withinTwelveMonths := true,
    inOffice := true, payDays := true, rightLost := false, unpaidLeave := false, earlierPay := 200000, minimumPay := 100000 }

theorem cantonal_governs : cantonal.applies witness := by
  refine ⟨⟨by decide, by decide, by decide, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [cantonal, List.mem_singleton] at he
  subst he
  exact Cause.noConfusion

theorem federal_governs : federal.applies witness := by
  refine ⟨⟨Or.inl rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [federal, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact Bool.noConfusion
  · exact Bool.noConfusion
  · intro h
    rcases h with h | h | h | h <;> exact Cause.noConfusion h

/-- In the witness the body owes 1.400 KM by the cantonal law and at least 1.600 KM by the federal one. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of_pay witness cantonal_governs federal_governs (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih1520
