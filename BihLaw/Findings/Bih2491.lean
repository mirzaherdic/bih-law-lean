import BihLaw.Defeasible

/-!
# BIH-2491: the minister of finance of Srednjobosanski kanton approves spending from the budget reserve

Formalized in MH-1864. Twin of BIH-1588 (Zapadnohercegovački kanton).

Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu (Službene novine SBK 1/26, 2/26, 9/26; "SBK"):
* čl. 13 st. 3: 'Ministar finansija odobrava sredstva Tekuće rezerve Budžeta u iznosu do 150.950,00 KM.' St. 1 and 2 give the Government and
  the prime minister their own amounts.
* čl. 12 st. 1: the purposes of the reserve, the same as in čl. 60 st. 1 of the federal law.
* čl. 58: applied 'za 2026. fiskalnu godinu'.

Zakon o budžetima u Federaciji BiH (102/13 … 6/26; "B"):
* čl. 61 st. 1: 'Korištenje sredstava tekuće rezerve iz člana 60. ovog zakona odobrava do određenih iznosa u skladu sa zakonom o izvršavanju
  budžeta Vlada na prijedlog Ministarstva finansija, premijer i zamjenici premijera.'
* čl. 66: 'Odredbe čl. od 46. do 65. ovog zakona shodno se primjenjuju kod izvršavanja budžeta kantona, …'

**The list is read as closed.** It gives a power over public money to named holders and leaves only the amounts ('do određenih iznosa') to the
yearly law. It does not say 'only'.

**'Shodno', and the difference from BIH-1588.** Under the Constitution of the canton the Government is 'premijer Kantona i ministri' (čl. 49 st. 1)
and 'ministri nemaju zamjenike' (čl. 50 st. 3); no article in force provides for the choice of a deputy prime minister. (Čl. 57 still names a
'zamjenik predsjednika Vlade' in the rule on immunity.) So the third holder of the federal list has no counterpart here. Adapted to the canton,
the list is read as the Government and the prime minister: the offices it has. The other reading, that the canton may put its minister of finance
in the place of the deputies it lacks, removes the collision (`compatible_if_substitute`).

**Priority.** Two legal orders: neither the later nor the more special law displaces the other. SBK čl. 57 puts that law before 'drugi zakoni i
propisi' on the execution of the budget; a clause of a cantonal law works only within its own order. B čl. 105 names B as the law to apply, which
makes the cantonal rule unlawful where they collide and does not settle the pair.

Modelling choices. Situation: one payment from the reserve. Conduct: who approves it. Whether the 150.950 KM are for one decision or for the year
is not said; the norm takes the stricter reading (the sum of the year).
-/

namespace BihLaw.Findings.Bih2491

open BihLaw

inductive Approver where
  | government
  | primeMinister
  /-- on the federal list; the canton has no such office -/
  | deputyPrimeMinister
  | ministerOfFinance
  deriving DecidableEq, Repr

structure Payment where
  fiscalYear : Nat
  /-- KM -/
  amount : Nat
  /-- what the minister has already approved from the reserve in the year, KM -/
  approvedBefore : Nat
  /-- a purpose the reserve may serve (SBK čl. 12 st. 1, B čl. 60 st. 1: the same words) -/
  reservePurpose : Bool

/-- SBK čl. 13 st. 3 (quoted above). Conditions: the fiscal year 2026; a purpose of the reserve; within 150.950 KM. Allows: approval by the
minister alone. The amount is that of 9/26, in force on 30. 7. 2026; from 6. 1. 2026 it was 297.000,00 KM (1/26). Date corrected in MH-2294. -/
def sbk : Norm Payment Approver :=
  { source := { jurisdiction := .canton "Srednjobosanski", rank := .law,
                act := "Zakon o izvršavanju Budžeta Srednjobosanskog kantona za 2026. godinu",
                gazette := "Službene novine Srednjobosanskog kantona 1/26, 2/26, 9/26", article := "čl. 13 st. 3" }
    enacted := 20260730
    scope := fun p => p.fiscalYear = 2026 ∧ p.reservePurpose = true ∧ p.approvedBefore + p.amount ≤ 150950
    deontic := .permission fun _ a => a = .ministerOfFinance }

/-- B čl. 61 st. 1, applied by čl. 66 (quoted above). Conditions: use of the reserve for its purposes in executing a cantonal budget.
Compliant: approved by a holder on the list. -/
def fbih : Norm Payment Approver :=
  { source := { jurisdiction := .fbih, rank := .law, act := "Zakon o budžetima u Federaciji Bosne i Hercegovine",
                gazette := "Službene novine Federacije BiH 102/13, 9/14 (ispravka), 13/14, 8/15, 91/15, 102/15, 104/16, 5/18, 11/19, 99/19, 25a/22, 7/25, 6/26",
                article := "čl. 61 st. 1, čl. 66" }
    enacted := 20140102
    scope := fun p => p.reservePurpose = true
    deontic := .duty fun _ a => a = .government ∨ a = .primeMinister ∨ a = .deputyPrimeMinister }

/-- 40.000 KM for an unforeseen purpose, the minister's first approval of the year. -/
def witness : Payment := { fiscalYear := 2026, amount := 40000, approvedBefore := 0, reservePurpose := true }

/-- In 2026 the minister of finance of the canton alone approves 40.000 KM from the reserve for an unforeseen purpose. SBK čl. 13 st. 3 allows it;
the minister is not among those who may approve such use under B čl. 61 st. 1. -/
theorem conflict : GenuineConflict sbk fbih :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide⟩, Norm.applies_of_no_exceptions rfl rfl,
      ⟨.ministerOfFinance, rfl, by simp [fbih]⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: if 'shodno' lets the canton put the minister of finance in the place of the deputy prime ministers it does not have, nothing
collides. -/
theorem compatible_if_substitute (p : Payment) :
    ¬ Collide sbk { fbih with deontic := .duty fun _ a => a = .government ∨ a = .primeMinister ∨ a = .ministerOfFinance } p :=
  fun ⟨_, _, _, h, hn⟩ => hn (Or.inr (Or.inr h))

/-- Control: above 150.950 KM the cantonal law gives the minister nothing, so nothing collides. -/
theorem compatible_above_limit (p : Payment) (h : 150950 < p.amount) : ¬ Collide sbk fbih p := by
  intro ⟨⟨⟨_, _, hl⟩, _⟩, _⟩
  omega

end BihLaw.Findings.Bih2491
