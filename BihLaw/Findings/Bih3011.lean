import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3011: sick pay of Srednjobosanski kanton officials after 42 days: 70 % of the earlier pay (pay law čl. 10 st. 2) vs at least 80 % (FBiH Zakon o zdravstvenom osiguranju čl. 47 st. 1, 46 st. 1)

Formalized in MH-2090, on the shape of its twin BIH-1520.

Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona (12/25), čl. 10:
* st. 1: the persons: 'izabrani dužnosnik, nosilac izvršne funkcije, savjetnik, kantonalni pravobranilac i zamjenik kantonalnog
  pravobranioca'; full pay for the first 42 days.
* st. 2: 'Lice iz stava (1) ovog člana ima pravo na naknadu plate u iznosu od 70 % plate koju je ostvarilo za prethodni mjesec prije
  odsutnosti s posla zbog bolesti ili ozljede, za odsutnost s posla duže od 42 dana, a najduže 12 mjeseci, odnosno do kraja mandata.'
* st. 3: full pay 'ako je do odsutnosti s posla došlo zbog ozljede na radu'.
* čl. 7 st. 4: an adviser has the right to pay 'danom postavljenja na radno mjesto'; čl. 9, VIII: coefficient 5,70.
* čl. 29 st. 2, for civil servants: compensation after 42 days 'prema propisu Kantona kojim se uređuje naknada za to bolovanje, s tim da
  razliku do iznosa pune plate isplaćuje kantonalni organ'. Čl. 10 has no such words.

FBiH Zakon o zdravstvenom osiguranju:
* čl. 19 tač. 3: insured are 'lica koja su izabrana ili imenovana na stalne dužnosti u određenim organima državne ili sudske uprave u
  Federaciji ili kantonu, ako za taj rad primaju plaću'; tač. 1: persons in an employment relationship. Čl. 42 st. 1: both have the right to
  compensation while unfit for work. St. 2: only for days for which pay or compensation would be due; st. 3: not during unpaid leave.
* čl. 45: loss of the right. Čl. 46 st. 1: the base is the pay paid for the month before the one in which the case arose.
* čl. 47 st. 1: 'Naknada plaće određuje se u visini od najmanje 80% osnovice za naknadu s tim da ne može biti niža od iznosa minimalne plaće
  važeće za mjesec za koji se utvrđuje naknada.' St. 2: 100 % in three cases. St. 3: the board of the cantonal institute sets 'Visinu naknade
  plaće i najviši iznos naknade plaće koja se isplaćuje na teret kantonalnog zavoda osiguranja'.
* čl. 56 st. 3: the employer calculates and pays it also after 42 days, at the charge of the cantonal institute.

The institute's rulebook on sick pay (Službene novine Srednjobosanskog kantona 2/16 to 12/26), made under čl. 47 st. 3:
* čl. 5 st. 1: 80 % of the base. Čl. 6: 'Najviši iznos naknade koja se isplaćuje na teret sredstava obaveznog zdravstvenog osiguranja Zavoda
  utvrđuje se u visini od 80% dvostrukog iznosa prosječne netoplaće u Federaciji'.

Modelling choices.
* Situation: a full calendar month of the absence. Conduct: what the person's body pays for that month from its own funds and at the charge of
  the institute, net, in fening.
* The cantonal 70 % are read as the whole compensation: st. 1 to 3 set one compensation, and where the law wants the institute's payment and
  the body's side by side it says so (čl. 29 st. 2). That they are only the body's own share is the control `no_collision_if_own_share`.
* The board's maximum is read as lowering what the federal norm asks for (80 % of the base, or the maximum where that is less), the reading
  that leaves that norm least. So the two collide wherever 70 % of the pay is less than the maximum (`collide_of_pay`), and a high salary may
  escape (`no_collision_above_maximum`). If the maximum only says who bears the cost, every official is reached
  (`collide_whatever_maximum`).
* The witness is an adviser, the lowest paid of these officials, who holds a 'radno mjesto' and so an employment (čl. 19 tač. 1). That leaves
  open how far čl. 19 tač. 3 reaches for members of the Assembly and the Government. A person under neither item is outside the federal norm
  (`no_collision_if_not_insured`).
* One base for both norms. A revaluation (čl. 46 st. 3) could only raise the federal amount; the witness month lies before it.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms; neither text gives way to the other.
-/

namespace BihLaw.Findings.Bih3011

/-- The groups of persons the cantonal law pays. -/
inductive Post where
  | electedOfficial
  | executive
  | adviser
  | attorney
  | deputyAttorney
  /-- 'državni službenik' or 'namještenik': part three of the law, not čl. 10 -/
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
  /-- One of the grounds of čl. 45 on which the right is lost. -/
  rightLost : Bool
  /-- On unpaid leave (čl. 42 st. 3). -/
  unpaidLeave : Bool
  /-- The pay for the month before the absence, in fening. -/
  earlierPay : Nat
  /-- The minimum pay valid for the month, in fening. -/
  minimumPay : Nat
  /-- The highest monthly compensation the institute's board has set (čl. 47 st. 3; rulebook čl. 6), in fening. -/
  boardMaximum : Option Nat
  deriving Repr

/-- The compensation the body pays for the month, in fening. -/
structure Payment where
  /-- From the body's own funds. -/
  own : Nat
  /-- At the charge of the cantonal institute. -/
  fund : Nat
  deriving DecidableEq, Repr

def Payment.total (p : Payment) : Nat := p.own + p.fund

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o platama i naknadama u organima vlasti Srednjobosanskog kantona",
    gazette := "Službene novine Srednjobosanskog kantona 12/25", article }

def healthSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju",
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article }

/-- Pay law čl. 10 st. 2 (quoted above).

Conditions encoded: one of the persons of st. 1; absent for illness or injury (every cause of the type is one, save the donation of tissue);
after the 42nd day; within twelve months; before the end of the mandate. Exception: an injury at work (st. 3). Compliant: exactly 70 % of the
earlier pay in all. -/
def cantonal : Norm Month Payment :=
  { source := cantonalSource "čl. 10 st. 2"
    enacted := 20251204
    scope := fun m => m.post ≠ .staff ∧ m.cause ≠ .tissueDonation ∧ 42 < m.firstDay ∧
      m.withinTwelveMonths = true ∧ m.inOffice = true
    exceptions := [{ source := cantonalSource "čl. 10 st. 3", holds := fun m => m.cause = .workInjury }]
    deontic := .duty fun m p => 100 * p.total = 70 * m.earlierPay }

/-- The cases of 100 % (health insurance law čl. 47 st. 2). -/
def FullRate (c : Cause) : Prop :=
  c = .workInjury ∨ c = .occupationalDisease ∨ c = .pregnancyComplication ∨ c = .tissueDonation

/-- Health insurance law čl. 47 st. 1 with čl. 19 tač. 1 and 3, 42, 43, 45 and 46 st. 1 (quoted above).

Conditions encoded: insured as an employee or as the holder of a permanent paid duty; absent as unfit for work (the situation type); still in
office (after that čl. 44 gives 30 days, left out); days for which pay or compensation would be due. Exceptions: loss of the right (čl. 45),
unpaid leave (čl. 42 st. 3), the cases of 100 % (čl. 47 st. 2). Compliant: at least 80 % of the base, or the board's maximum where that is
less (čl. 47 st. 3), and at least the minimum pay. -/
def federal : Norm Month Payment :=
  { source := healthSource "čl. 47 st. 1"
    enacted := 19980102
    scope := fun m => (m.employed = true ∨ m.permanentPaidDuty = true) ∧ m.inOffice = true ∧ m.payDays = true
    exceptions :=
      [ { source := healthSource "čl. 45", holds := fun m => m.rightLost = true },
        { source := healthSource "čl. 42 st. 3", holds := fun m => m.unpaidLeave = true },
        { source := healthSource "čl. 47 st. 2", holds := fun m => FullRate m.cause } ]
    deontic := .duty fun m p =>
      (80 * m.earlierPay ≤ 100 * p.total ∨ ∃ x, m.boardMaximum = some x ∧ x ≤ p.total) ∧ m.minimumPay ≤ p.total }

/-- Wherever both govern, there was any earlier pay and 70 % of it is less than the board's maximum, they collide, whatever the minimum pay
is. With the maximum of the rulebook (80 % of twice the average) that is every pay under 16/7 of the average. -/
theorem collide_of_pay (m : Month) (ha : cantonal.applies m) (hb : federal.applies m) (hp : 0 < m.earlierPay)
    (hx : ∀ x, m.boardMaximum = some x → 70 * m.earlierPay < 100 * x) : Collide cantonal federal m := by
  refine ⟨ha, hb, fun p ⟨h₁, h₂⟩ => ?_⟩
  have h₁ : 100 * p.total = 70 * m.earlierPay := h₁
  have h₂ : (80 * m.earlierPay ≤ 100 * p.total ∨ ∃ x, m.boardMaximum = some x ∧ x ≤ p.total) ∧ m.minimumPay ≤ p.total := h₂
  rcases h₂.1 with h | ⟨x, h, hle⟩
  · omega
  · have := hx x h
    omega

/-- Witness: an adviser to the premier, appointed to the post and paid for it, falls ill (no injury at work). In the calendar month that
begins on the 45th day of the absence the mandate still runs. Pay before the illness 2.850 KM (5,70 × 500 KM, without the increase for years of service). The average pay is taken as
1.500 KM, so the board's maximum is 2.400 KM, and the minimum pay as 1.000 KM: invented figures. The maximum matters only if it is 1.995 KM or
less, that is, at an average pay under 1.247 KM. -/
def witness : Month :=
  { post := .adviser, employed := true, permanentPaidDuty := false, cause := .illness, firstDay := 45, withinTwelveMonths := true,
    inOffice := true, payDays := true, rightLost := false, unpaidLeave := false, earlierPay := 285000, minimumPay := 100000,
    boardMaximum := some 240000 }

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

/-- In the witness the body owes 1.995 KM by the cantonal law and at least 2.280 KM by the federal one. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of_pay witness cantonal_governs federal_governs (by decide)
      (fun x h => by cases h; decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-! ## Controls: the readings not taken -/

/-- Control: the 70 % are only what the body owes from its own funds, beside the institute's payment. -/
def cantonalOwnShare : Norm Month Payment :=
  { cantonal with deontic := .duty fun m p => 100 * p.own = 70 * m.earlierPay }

theorem no_collision_if_own_share : ¬ Collide cantonalOwnShare federal witness := by
  intro hc
  refine hc.2.2 ⟨199500, 28500⟩ ⟨?_, Or.inl ?_, ?_⟩ <;> decide

/-- Where 70 % of the pay reaches the board's maximum (and the minimum pay), paying them honours both norms: on this reading of čl. 47 st. 3 the
highest salaries are outside the conflict. -/
theorem no_collision_above_maximum (m : Month) (x t : Nat) (hx : m.boardMaximum = some x) (ht : 100 * t = 70 * m.earlierPay)
    (hle : x ≤ t) (hmin : m.minimumPay ≤ t) : ¬ Collide cantonal federal m := fun hc =>
  hc.2.2 ⟨t, 0⟩ ⟨ht, Or.inr ⟨x, hx, hle⟩, hmin⟩

/-- Control: the board's maximum only says how much the institute bears, and the insured person is due 80 % in any case. -/
def federalNoMaximum : Norm Month Payment :=
  { federal with deontic := .duty fun m p => 80 * m.earlierPay ≤ 100 * p.total ∧ m.minimumPay ≤ p.total }

theorem collide_whatever_maximum (m : Month) (ha : cantonal.applies m) (hb : federalNoMaximum.applies m) (hp : 0 < m.earlierPay) :
    Collide cantonal federalNoMaximum m := by
  refine ⟨ha, hb, fun p ⟨h₁, h₂⟩ => ?_⟩
  have h₁ : 100 * p.total = 70 * m.earlierPay := h₁
  have h₂ : 80 * m.earlierPay ≤ 100 * p.total ∧ m.minimumPay ≤ p.total := h₂
  omega

/-- Control: if neither čl. 19 tač. 1 nor tač. 3 reaches the person, the federal norm does not govern. -/
theorem no_collision_if_not_insured (m : Month) (h₁ : m.employed = false) (h₃ : m.permanentPaidDuty = false) :
    ¬ Collide cantonal federal m := by
  intro hc
  rcases hc.2.1.1.1 with h | h
  · rw [h₁] at h; exact Bool.noConfusion h
  · rw [h₃] at h; exact Bool.noConfusion h

end BihLaw.Findings.Bih3011
