import BihLaw.Defeasible

/-!
# Bih3887, cross-check (MH-2633)

Second formalization, written from the articles without opening the first. Brčko law on enforcement procedure (official consolidated text):

* čl. 155 tač. 2: 'Izuzeti su od izvršenja: … 2. primanja po osnovu nadoknade zbog tjelesnog oštećenja prema propisima o invalidskom osiguranju,'
* čl. 157 st. 4: 'Izvršenje na primanje invalida po osnovu novčane nadoknade za fizičko oštećenje i dodatak za tuđu pomoć i njegu može se sprovesti samo radi naplate potraživanja po osnovu zakonskog izdržavanja, nadoknade štete nastale zbog narušavanja zdravlja ili smanjenja odnosno gubitka radne sposobnosti i naknade štete za izgubljeno izdržavanje zbog smrti davaoca izdržavanja, i to do iznosa od jedne polovine tog primanja.'

No clause of the act orders the two. 'Osim' stands only in tač. 7 of čl. 155. 'Fizičko oštećenje' and 'tjelesno oštećenje' are read as the same thing.
Čl. 156 leaves the court to find whether the conditions of čl. 155 are met; it gives no other test.
-/

namespace BihLaw.Findings.Bih3887CrossCheck

/-- What the enforced monthly income is paid for. -/
inductive Income where
  /-- Compensation for bodily impairment under the regulations on disability insurance. -/
  | impairmentInsurance
  /-- Compensation for bodily impairment under other regulations. -/
  | impairmentOther
  /-- Supplement for another person's help and care. -/
  | careSupplement
  | other
  deriving DecidableEq

/-- The ground of the creditor's claim. -/
inductive Claim where
  | statutoryMaintenance
  /-- Damage from harm to health or from reduced or lost capacity to work. -/
  | healthOrWorkCapacity
  /-- Damage for maintenance lost by the death of the person who gave it. -/
  | lostMaintenance
  | other
  deriving DecidableEq

structure Situation where
  income : Income
  /-- The debtor is a disabled person ('invalid'). -/
  invalid : Bool
  claim : Claim
  /-- The month's payment, in fening. -/
  monthly : Nat
  /-- What the creditor still has to be paid, in fening (čl. 159 st. 1: no more may be taken). -/
  owed : Nat

/-- The conduct: the fening taken from the month's payment by enforcement. -/
abbrev Taken := Nat

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o izvršnom postupku Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 29/26", article }

/-- čl. 155 tač. 2. Condition: the income is compensation for bodily impairment under the regulations on disability
insurance. The article names no claim it leaves out (its item on convicts' pay does: 'osim za potraživanja po osnovu
zakonskog izdržavanja'). Nothing may be taken. -/
def exempt : Norm Situation Taken where
  source := src "čl. 155 tač. 2"
  scope s := s.income = .impairmentInsurance
  deontic := .duty fun _ c => c = 0

/-- The payments čl. 157 st. 4 names: compensation for bodily impairment, whatever the regulations it is paid under, and
the supplement for help and care. -/
def Named (i : Income) : Prop := i = .impairmentInsurance ∨ i = .impairmentOther ∨ i = .careSupplement

/-- čl. 157 st. 4, the enforcement it allows. Conditions: a disabled person's income of the named kinds, and a claim of one of
the three listed grounds. Up to one half may be taken, and no more than is owed (čl. 159 st. 1). -/
def half : Norm Situation Taken where
  source := src "čl. 157 st. 4"
  scope s := s.invalid = true ∧ Named s.income ∧ s.claim ≠ .other
  deontic := .permission fun s c => 2 * c ≤ s.monthly ∧ c ≤ s.owed

/-- A disabled person receives 200 KM a month for bodily impairment from disability insurance; a child's statutory
maintenance of 150 KM is unpaid. -/
def witness : Situation := ⟨.impairmentInsurance, true, .statutoryMaintenance, 20000, 15000⟩

theorem collide : Collide half exempt witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl, ?_⟩
  exact ⟨10000, by decide, by decide⟩

/-- Witness: the payment falls under čl. 155 tač. 2 (bodily impairment, disability insurance) and under čl. 157 st. 4 (a disabled
person's compensation for bodily impairment, a maintenance claim). The second lets 100 KM be taken, the first nothing.
The conditions cross: the exemption also covers every other claim, the permission also the care supplement and
compensation under other regulations. So *lex specialis* does not order them, and they stand in one act. -/
theorem conflict : GenuineConflict half exempt := by
  refine ⟨witness, collide, unsettled_within_act_of_incomparable rfl ?_ ?_ ?_ ?_ ?_ ?_⟩
  · exact not_moreSpecific_of (t := ⟨.careSupplement, true, .statutoryMaintenance, 1, 1⟩)
      ⟨rfl, Or.inr (Or.inr rfl), by decide⟩ (by intro h; cases h)
  · exact not_moreSpecific_of (t := ⟨.impairmentInsurance, true, .other, 1, 1⟩) rfl (fun h => h.2.2 rfl)
  all_goals exact fun _ h => h

/-! ## Controls: the readings that remove the conflict -/

/-- čl. 157 st. 4 compared only for the payments the exemption covers. -/
def halfOfInsurance : Norm Situation Taken :=
  { half with scope := fun s => half.scope s ∧ s.income = .impairmentInsurance }

/-- If only the payments both name are compared, čl. 157 st. 4 is the narrower rule (three kinds of claim) and prevails; the
exemption keeps all other claims. -/
theorem settled_if_common_payments : Settled halfOfInsurance exempt := by
  refine settled_specialis_within_act rfl rfl rfl ⟨fun _ h => h.2, ⟨.impairmentInsurance, true, .other, 1, 1⟩, rfl, ?_⟩
    ?_ ?_ ?_
  · exact fun h => h.1.2.2 rfl
  all_goals exact fun _ h => h

/-- čl. 157 st. 4 read as speaking only of payments the exemption does not name. -/
def halfOfRest : Norm Situation Taken :=
  { half with scope := fun s => half.scope s ∧ s.income ≠ .impairmentInsurance }

/-- Then the two never meet. -/
theorem no_conflict_if_other_payments : ¬ GenuineConflict halfOfRest exempt :=
  fun ⟨_, h, _⟩ => h.1.1.2 h.2.1.1

end BihLaw.Findings.Bih3887CrossCheck
