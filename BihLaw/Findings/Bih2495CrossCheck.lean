import BihLaw.Defeasible

/-!
# BIH-2495, second formalization (MH-2704)

Written from the claim and the articles, before the first module was opened. Acts: Zakon o izvršavanju Budžeta Srednjobosanskog kantona
za 2026. godinu (1/26, 2/26, 9/26; "budget law"), FBiH Zakon o radu ("labour law").

* Budget law čl. 21 st. 6: the budget user must deliver to the Ministry of Finance '… kao i rješenje o plati i rješenje o prekovremenom
  radu, do kraja tekućeg mjeseca'. St. 9: 'Ako se u roku iz stava (6) ovog člana rješenje ne dostavi, Ministarstvo finansija neće
  zaposleniku obračunati platu i naknade.'
* Labour law čl. 79 st. 1: 'Plaća se isplaćuje nakon obavljenog rada, u periodima isplate koji ne mogu biti duži od 30 dana.'

**From 'not calculated' to 'not paid'.** St. 9 names the calculation, not the payment, and speaks to the Ministry, while čl. 79 binds the
employer. The two meet only if a budget user's salary cannot be paid without the Ministry's calculation. Grounds: payments go through the
accounts of the single treasury account, on orders signed by the premier, the minister of finance or persons the Government authorises
(čl. 17 st. 2, 3), so the budget user cannot pay by itself; labour law čl. 79 st. 3 has a written calculation handed over with each
payment; and st. 9 would otherwise have no effect. An inference, not a clause: `no_collision_if_paid_without_calculation` is the control.

**How long st. 9 lasts.** It does not say whether the Ministry calculates once the decision arrives late. The milder reading is encoded:
it does, from that day. The conflict then needs a decision still missing when the 30 days end (`no_collision_if_delivered_in_time_to_pay`);
the stricter reading ('neće' for good) is `conflict_if_never_calculated`.

**Labour law čl. 1**: it regulates salaries 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno'. A law that sets another
time of payment is an exception. Is st. 9 itself such a law? Read here: no. St. 9 sets no other period of payment, only what the Ministry
does with an incomplete file; the canton's own salary law has the salary paid 'u skladu sa Zakonom o radu i Zakonom o izvršavanju Budžeta
Kantona' (12/25, čl. 44 st. 1), so it keeps the labour law's period beside the budget law; and the labour law writes 'propisom kantona'
where it gives way to a canton (čl. 33, 40, 53, 63, 81). Against it: 'drugim zakonom' is not limited to federal laws, and a rule under which
the salary is not calculated does say something else on its payment. If st. 9 is such a law, the pair is settled
(`settled_if_budget_law_is_other_law`): the finding rests on this reading.

**Budget law čl. 57**: laws with provisions 'o načinu izvršavanja Budžeta te o pravima i obavezama korisnika budžetskih sredstava' contrary to
it give way. A cantonal law cannot set aside a federal one by its own clause (`conflict_with_priority_clause`).
-/

namespace BihLaw.Findings.Bih2495CrossCheck

/-- A month's salary of one person. Days are counted from the start of the pay period (day 0). -/
structure Case where
  /-- The person works under an employment contract ('radnik', labour law čl. 5, 6). -/
  employmentContract : Bool
  /-- The employer is a user of the budget of Srednjobosanski kanton ('budžetski korisnik'). -/
  budgetUser : Bool
  /-- The work of the period was done ('nakon obavljenog rada'). -/
  workDone : Bool
  /-- The last day of the current month, the time limit of čl. 21 st. 6. -/
  monthEnd : Nat
  /-- The day the decision on salary reached the Ministry of Finance; `none` if it has not. -/
  delivered : Option Nat
  /-- A director (labour law čl. 27 st. 4). -/
  director : Bool
  /-- A law other than the budget law, or a treaty, sets another time of payment (labour law čl. 1). -/
  otherPayTime : Bool

/-- What is done about that salary: the day the Ministry calculates it and the day it is paid, if at all. -/
structure Handling where
  calculated : Option Nat
  paid : Option Nat

def sbkSrc (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu",
    gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26", article }

def fbihSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- St. 6: the decision reached the Ministry by the end of the month. -/
def InTime (s : Case) : Prop := ∃ d, s.delivered = some d ∧ d ≤ s.monthEnd

/-- St. 9, milder reading: no calculation before the decision has arrived. -/
def NoCalculationWithoutDecision (s : Case) (c : Handling) : Prop :=
  ∀ d, c.calculated = some d → ∃ e, s.delivered = some e ∧ e ≤ d

/-- No payment before the Ministry's calculation (čl. 21 st. 9 with čl. 17 st. 2 and 3; an inference, see the head of the module). -/
def PaidOnlyIfCalculated (c : Handling) : Prop :=
  ∀ p, c.paid = some p → ∃ d, c.calculated = some d ∧ d ≤ p

/-- Budget law čl. 21 st. 9 with st. 6 (quoted above). Conditions encoded: an employee of a budget user; the decision on salary not
delivered by the end of the month. In force 6 January 2026 (čl. 58). -/
def notCalculated : Norm Case Handling :=
  { source := sbkSrc "čl. 21 st. 9"
    enacted := 20260106
    scope := fun s => s.budgetUser = true ∧ ¬ InTime s
    deontic := .duty fun s c => NoCalculationWithoutDecision s c ∧ PaidOnlyIfCalculated c }

/-- Labour law čl. 1: 'ako drugim zakonom ili međunarodnim ugovorom nije drugačije određeno'. -/
def otherLaw : Exception Case := { source := fbihSrc "čl. 1", holds := fun s => s.otherPayTime = true }

/-- Labour law čl. 27 st. 4: 'Na direktora se ne primjenjuju odredbe Glave IV-VII i XI ovog zakona.' Čl. 79 is in Glava VII. -/
def directorRule : Exception Case := { source := fbihSrc "čl. 27 st. 4", holds := fun s => s.director = true }

/-- Labour law čl. 79 st. 1 (quoted above). Conditions encoded: a worker under a contract, the work done. The salary is paid within 30
days from the start of the period. Exceptions: čl. 1 and 27 st. 4. -/
def paidWithin30Days : Norm Case Handling :=
  { source := fbihSrc "čl. 79 st. 1"
    scope := fun s => s.employmentContract = true ∧ s.workDone = true
    exceptions := [otherLaw, directorRule]
    deontic := .duty fun _ c => ∃ p, c.paid = some p ∧ p ≤ 30 }

/-- A worker under a contract at a budget user; the month ends on day 30 and the decision on salary has not been delivered. -/
def witness : Case :=
  { employmentContract := true, budgetUser := true, workDone := true, monthEnd := 30, delivered := none, director := false,
    otherPayTime := false }

theorem witness_cantonal : notCalculated.applies witness := by
  refine Norm.applies_of_no_exceptions rfl ⟨rfl, ?_⟩
  intro ⟨d, h, _⟩
  cases h

theorem witness_federal : paidWithin30Days.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  simp [paidWithin30Days, otherLaw, directorRule, witness]

theorem collision : Collide notCalculated paidWithin30Days witness := by
  refine ⟨witness_cantonal, witness_federal, ?_⟩
  intro c ⟨⟨hcalc, hpay⟩, p, hp, _⟩
  obtain ⟨d, hd, _⟩ := hpay p hp
  obtain ⟨e, he, _⟩ := hcalc d hd
  cases he

/-- A worker employed under a contract by a user of the canton's budget works the whole month; the head does not send the decision on
salary to the Ministry of Finance by the end of the month, nor later. The Ministry may not calculate the salary, so it is not paid; the
labour law has it paid within 30 days, and makes no exception for a decision the employer failed to send. -/
theorem conflict : GenuineConflict notCalculated paidWithin30Days :=
  ⟨witness, collision, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

theorem order_ne : paidWithin30Days.source.jurisdiction ≠ notCalculated.source.jurisdiction := by decide

/-- Control, the reading not taken of labour law čl. 1: if st. 9 is the 'drugi zakon' that provides otherwise, the labour law yields to it
and the pair is settled for the canton. -/
theorem settled_if_budget_law_is_other_law :
    Settled notCalculated { paidWithin30Days with yields := fun src => src = notCalculated.source } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 order_ne
  | posterior => exact absurd hp.1 order_ne
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨h, _⟩ | ⟨h, _⟩ | h
    · exact absurd h order_ne
    · exact absurd h (by decide)
    · exact h

/-- Control: čl. 57 of the budget law, at full strength, does not settle the pair: it cannot reach a law of the Federation. -/
theorem conflict_with_priority_clause :
    GenuineConflict { notCalculated with overrides := fun _ => True } paidWithin30Days :=
  ⟨witness, collision, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if the salary could be paid without the Ministry's calculation, one conduct would honour both in every situation. -/
theorem no_collision_if_paid_without_calculation (s : Case) :
    ¬ Collide { notCalculated with deontic := .duty NoCalculationWithoutDecision } paidWithin30Days s := by
  intro ⟨_, _, h⟩
  exact h ⟨none, some 30⟩ ⟨(fun _ hd => by cases hd), 30, rfl, Nat.le_refl _⟩

/-- Control, milder reading: a decision that is late but arrives within the 30 days can still be calculated and paid in time. -/
theorem no_collision_if_delivered_in_time_to_pay (s : Case) (e : Nat) (he : s.delivered = some e) (h30 : e ≤ 30) :
    ¬ Collide notCalculated paidWithin30Days s := by
  intro ⟨_, _, h⟩
  refine h ⟨some e, some e⟩ ⟨⟨?_, ?_⟩, e, rfl, h30⟩
  · intro d hd
    cases hd
    exact ⟨e, he, Nat.le_refl _⟩
  · intro p hp
    cases hp
    exact ⟨e, rfl, Nat.le_refl _⟩

/-- St. 9, stricter reading: once the time limit has passed, that salary is not calculated at all. -/
def neverCalculated : Norm Case Handling :=
  { notCalculated with deontic := .duty fun _ c => c.calculated = none ∧ PaidOnlyIfCalculated c }

/-- Control: the conflict stands on the stricter reading too. -/
theorem conflict_if_never_calculated : GenuineConflict neverCalculated paidWithin30Days := by
  refine ⟨witness, ⟨witness_cantonal, witness_federal, ?_⟩, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩
  intro c ⟨⟨hcalc, hpay⟩, p, hp, _⟩
  obtain ⟨d, hd, _⟩ := hpay p hp
  rw [hcalc] at hd
  cases hd

end BihLaw.Findings.Bih2495CrossCheck
