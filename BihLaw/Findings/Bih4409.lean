import BihLaw.Patterns.Numeric

/-!
# BIH-4409: the permanent allowance in Kanton Sarajevo: a fixed 240 KM (instruction on amounts) vs the difference from income (law)

Formalized in MH-3756.

Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom (KSS; 38/14 to 13/25):
* čl. 18 st. 1: sufficient for one person is '30% prosječne plaće, koji se za svakog slijedećeg člana domaćinstva uvećava za 20% od ovog iznosa'; st. 2: where a
  member has a care allowance the amount 'uvećava se za 20% iznosa dovoljnog za izdržavanje jednočlanog domaćinstva';
* čl. 19 st. 1: 'Stalna novčana pomoć utvrđuje se u mjesečnom iznosu u visini razlike ukupnih prihoda članova domaćinstva i iznosa najnižeg primanja domaćinstva
  koji se smatra dovoljnim za izdržavanje u smislu člana 18. ovog zakona.' St. 2: for persons with a care allowance 30 % of the amount for one person is added.
  (FBiH law 36/99 čl. 25 has the same rule of the difference.)

Instrukcija o iznosima novčanih davanja (20/26), made under KSS čl. 13 st. 3, čl. 2 st. 1:
* a) sufficient: 240 KM, and 48 KM for each further member; b) 48 KM more for households of čl. 18 st. 2;
* c) 'Iznos stalne novčane pomoći za jednog člana domaćinstva iznosi 240,00 KM, a za svakog narednog člana domaćinstva se uvećava za 48,00 KM.'
* d) 'Za osobe iz člana 19. stav (2) Zakona, iznos stalne novčane pomoći uvećava se za 72,00 KM.'

**What item c fixes.** Taken by its words: the amount of the allowance ('iznosi'; st. 3 says 'do visine' where it means an upper limit). The other reading:
the amount where there is no income, the most the allowance can be (`Meaning.noIncome`). Then a person with income is left to the law and nothing
collides there (`no_collision_with_income`). But on that reading too the instruction departs from the law for a person who lives alone, has a care
allowance and no income: čl. 18 st. 2 raises the sufficient amount to 288 KM, so the law gives 288 + 72 = 360 KM, items c and d 240 + 72 = 312 KM
(`conflict_without_income`). The care allowance is not income (KSS čl. 9 item 5).

**Priority.** The law stands over the instruction; the instruction's clause of authority ('utvrditi visine') gives no power to change the law's rule. Rank names the
norm to apply and does not settle (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih4409

open BihLaw BihLaw.Patterns

/-- A household in 2026 that meets every condition of the allowance other than income (FBiH law čl. 22, KSS čl. 6 to 8, 21, 22). Amounts per month. -/
structure Household where
  otherConditions : Bool
  /-- members beside the first -/
  furtherMembers : Nat
  /-- one member has a care allowance (KSS čl. 18 st. 2, 19 st. 2) -/
  careAllowance : Bool
  /-- the income that counts (KSS čl. 9), in fening -/
  income : Nat
  deriving Repr

inductive Meaning where
  /-- item c fixes the allowance -/
  | everyCase
  /-- item c gives the allowance of a household without income -/
  | noIncome
  deriving DecidableEq, Repr

def lawSrc : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 38/14 (prečišćeni tekst), 38/16, 44/17, 28/18, 52/21, 40/22, 13/25", article := "čl. 19 st. 1, 2" }

def instructionSrc : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Instrukcija o iznosima novčanih davanja po Zakonu o socijalnoj zaštiti, zaštiti civilnih žrtava rata i zaštiti porodice sa djecom"
    gazette := "Službene novine Kantona Sarajevo 20/26", article := "čl. 2 st. 1 tač. c, d" }

/-- 30 % of the average wage of 800 KM (KSS čl. 13 and 18; instruction čl. 1 st. 1): 240 KM, in fening. -/
def single : Nat := 80000 * 30 / 100

/-- KSS čl. 18: the sufficient amount. -/
def enough (s : Household) : Nat :=
  single + s.furtherMembers * (single * 20 / 100) + (if s.careAllowance then single * 20 / 100 else 0)

/-- KSS čl. 19 (quoted above). Conditions encoded: the other conditions of the allowance and an income below the sufficient amount. Compliant: the
difference, and 30 % of the amount for one person more where a member has a care allowance. -/
def difference : Norm Household (Qty .fening) :=
  { source := lawSrc
    scope := fun s => s.otherConditions = true ∧ s.income < enough s
    deontic := exactly fun s => ⟨enough s - s.income + (if s.careAllowance then single * 30 / 100 else 0)⟩ }

/-- Instruction čl. 2 st. 1 items c and d (quoted above). Conditions encoded: as for the law; on the other reading, no income. -/
def fixedAmount (m : Meaning) : Norm Household (Qty .fening) :=
  { source := instructionSrc
    scope := fun s => s.otherConditions = true ∧ s.income < enough s ∧ (m = .noIncome → s.income = 0)
    deontic := exactly fun s => ⟨24000 + s.furtherMembers * 4800 + (if s.careAllowance then 7200 else 0)⟩ }

theorem unsettled (m : Meaning) : ¬ Settled (fixedAmount m) difference ∧ ¬ Settled difference (fixedAmount m) :=
  unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)

/-- Alone, with an income of 100 KM. -/
def witness : Household := { otherConditions := true, furtherMembers := 0, careAllowance := false, income := 10000 }

/-- Alone, with a care allowance and no income. -/
def careWitness : Household := { otherConditions := true, furtherMembers := 0, careAllowance := true, income := 0 }

/-- The witness in words: a person living alone with 100 KM a month in 2026. The law gives the difference to 240 KM, 140 KM; the instruction says that the
allowance is 240 KM. -/
theorem conflict : GenuineConflict (fixedAmount .everyCase) difference :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, fun h => Meaning.noConfusion h⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, clash_exactly (Qty.ne_of_val_ne (by decide))⟩, unsettled _⟩

/-- On either reading of item c: alone, with a care allowance and no income, 312 KM by the instruction and 360 KM by the law. -/
theorem conflict_without_income (m : Meaning) : GenuineConflict (fixedAmount m) difference :=
  ⟨careWitness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide, fun _ => rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, clash_exactly (Qty.ne_of_val_ne (by decide))⟩, unsettled _⟩

/-- Control, the reading not taken: if item c is the amount without income, nothing collides for a household that has some. -/
theorem no_collision_with_income (s : Household) (h : 0 < s.income) : ¬ Collide (fixedAmount .noIncome) difference s :=
  fun hc => Nat.ne_of_gt h (hc.1.1.2.2 rfl)

/-- Control: without income and without a care allowance the two amounts agree, whatever the size of the household. -/
theorem agree_without_income_or_care (m : Meaning) (s : Household) (hi : s.income = 0) (hc : s.careAllowance = false) :
    ¬ Collide (fixedAmount m) difference s := by
  intro h
  refine h.2.2 ⟨24000 + s.furtherMembers * 4800⟩ ⟨?_, ?_⟩
  · simp [hc]
  · simp [hc, hi, enough, single]

end BihLaw.Findings.Bih4409
