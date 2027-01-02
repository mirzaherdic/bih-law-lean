import BihLaw.Defeasible

/-!
# BIH-4493: base of sick pay, Kanton Sarajevo: the pay paid in the month before the illness (Pravilnik 42/24 čl. 3 st. 1) vs the pay paid for that month (FBiH Zakon o zdravstvenom osiguranju čl. 46 st. 1)

Formalized in MH-3808.

* Pravilnik čl. 3 st. 1: 'Osnovicu za naknadu plaće čini plaća isplaćena osiguraniku, umanjena za zakonom propisane doprinose iz osnovice, a koja je isplaćena
  osiguraniku u mjesecu koji je prethodio mjesecu u kojem je nastupila privremena spriječenost za rad.' St. 2: the self-employed have another base. St. 3: where no pay
  was earned in that month, the canton's average.
* Law čl. 46 st. 1: 'Naknada plaće utvrđuje se od osnovice za naknadu koju čini plaća isplaćena osiguraniku za mjesec koji prethodi mjesecu u kojem nastupi slučaj …'
  St. 2: where no pay was earned in that month, the canton's average. St. 3: after three months the base is revalued.

Modelling choices.
* Situation: the first base fixed for one illness, before any revaluation. Conduct: the base taken. All amounts net of contributions, so that the deduction the
  rulebook names makes no difference.
* Priority: a federal law and a cantonal bylaw, two legal orders; neither text gives way to the other.

**The other reading** (control, `no_collision_if_same_month`): the rulebook means the pay for the month, loosely worded. For it: čl. 10 asks for the 'neto plaća za
mjesec koji je prethodio' and the payslip 'za mjesec koji je prethodio'; čl. 4 st. 3 speaks of the pay 'koju je osiguranik ostvario u mjesecu'. Against it: čl. 3, 6
and 7 say three times 'isplaćena/isplatio … u mjesecu', and the rulebook before it (25/20 čl. 4 st. 1) had the law's own words, 'za mjesec', which were changed.
-/

namespace BihLaw.Findings.Bih4493

/-- An insured person's illness for which the base is fixed. Amounts in fening, net of contributions. -/
structure Illness where
  /-- an employee (law čl. 19 tač. 1), with the right to sick pay (čl. 42 to 45) -/
  employee : Bool
  /-- self-employed (rulebook čl. 3 st. 2) -/
  selfEmployed : Bool
  /-- earned pay in the month before the illness (rulebook čl. 3 st. 3, law čl. 46 st. 2) -/
  earnedPay : Bool
  /-- pay received during the month before the illness, whatever month it was for -/
  paidInMonth : Nat
  /-- pay received for work in the month before the illness, whenever it was paid -/
  paidForMonth : Nat

/-- The base taken, in fening. -/
abbrev Base := Nat

def rulebook (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o naknadi plaće za vrijeme privremene spriječenosti za rad na teret sredstava Zavoda zdravstvenog osiguranja Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 42/24, 45/24", article := article }

def law (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenom osiguranju"
    gazette := "Službene novine Federacije BiH 30/97, 7/02, 70/08, 48/11, 36/18, 61/22", article := article }

/-- Rulebook čl. 3 st. 1 (quoted above). Conditions: an insured employee. Exceptions: self-employed (st. 2), no pay earned (st. 3). Compliant: the base is the
pay paid in the month before. -/
def inMonth : Norm Illness Base :=
  { source := rulebook "čl. 3 st. 1"
    enacted := 20241101
    scope := fun i => i.employee = true
    exceptions := [{ source := rulebook "čl. 3 st. 2", holds := fun i => i.selfEmployed = true },
                   { source := rulebook "čl. 3 st. 3", holds := fun i => i.earnedPay = false }]
    deontic := .duty fun i b => b = i.paidInMonth }

/-- Law čl. 46 st. 1 (quoted above). Conditions: an insured employee. Exception: no pay earned (st. 2). Compliant: the base is the pay paid for the month before. -/
def forMonth : Norm Illness Base :=
  { source := law "čl. 46 st. 1"
    enacted := 19980102
    scope := fun i => i.employee = true
    exceptions := [{ source := law "čl. 46 st. 2", holds := fun i => i.earnedPay = false }]
    deontic := .duty fun i b => b = i.paidForMonth }

/-- Wherever both govern, they collide exactly when the two sums differ. -/
theorem collide_iff (i : Illness) (ha : inMonth.applies i) (hb : forMonth.applies i) :
    Collide inMonth forMonth i ↔ i.paidInMonth ≠ i.paidForMonth := by
  constructor
  · intro ⟨_, _, h⟩ e
    exact h i.paidInMonth ⟨rfl, e⟩
  · intro hne
    exact ⟨ha, hb, fun b ⟨h1, h2⟩ => hne (h1.symm.trans h2)⟩

/-- Witness: the employer pays each month's pay in the next month; the worker's pay rose from 1.500 to 1.800 KM on 1 April and they fall ill in May. In April they
were paid the 1.500 KM for March; for April they are paid 1.800 KM. -/
def witness : Illness := ⟨true, false, true, 150000, 180000⟩

theorem inMonth_governs : inMonth.applies witness := by
  refine ⟨rfl, fun e he => ?_⟩
  simp only [inMonth, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> exact Bool.noConfusion

theorem forMonth_governs : forMonth.applies witness := by
  refine ⟨rfl, fun e he => ?_⟩
  simp only [forMonth, List.mem_cons, List.not_mem_nil, or_false] at he
  subst he
  exact Bool.noConfusion

/-- In the witness the rulebook takes 1.500 KM as the base and the law 1.800 KM. -/
theorem conflict : GenuineConflict inMonth forMonth :=
  ⟨witness, (collide_iff witness inMonth_governs forMonth_governs).2 (by decide),
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The rulebook read as meaning the pay for the month. -/
def inMonthLoose : Norm Illness Base :=
  { inMonth with deontic := .duty fun i b => b = i.paidForMonth }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_same_month (i : Illness) : ¬ Collide inMonthLoose forMonth i :=
  fun ⟨_, _, h⟩ => h i.paidForMonth ⟨rfl, rfl⟩

end BihLaw.Findings.Bih4493
