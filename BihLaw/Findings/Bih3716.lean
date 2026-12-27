import BihLaw.Findings.Bih3713

/-!
# BIH-3716: degree of fault and cap of the liquidator's liability to a creditor (RS Закон о привредним друштвима čl. 354 st. 1, 32 st. 1 vs Zakon o likvidacionom postupku čl. 19 st. 2)

Formalized in MH-2462 from the corpus text of Službeni glasnik Republike Srpske 127/08 (consolidated to 45/25; čl. 31, 32 and 354 never amended) and 82/19. The common question of
BIH-3713 to 3716 is answered in `Bih3713.lean`.

**Čl. 46 of the liquidation law** makes the liquidator liable 'za skrivljenu povredu' of the duty to sell the assets as well as possible and to distribute the proceeds, so for any
fault and without a cap; čl. 42 st. 2 and čl. 39 st. 2 have rules of their own too. They are written as exceptions of čl. 19 st. 2, and the witness is a damage outside them. The candidate's
first witness (a claim overlooked in the distribution) falls under čl. 46, where the two laws may agree (`no_collision_in_distribution`).
-/

namespace BihLaw.Findings.Bih3716

open BihLaw BihLaw.Findings.Bih3713

/-- How the liquidator was at fault. -/
inductive Fault where
  | none
  /-- Less than 'пажња доброг привредника', but no gross negligence. -/
  | ordinary
  /-- 'krajnja nepažnja'. -/
  | gross
  /-- 'namjerno'. -/
  | intent
  deriving DecidableEq, Repr

/-- In what work the damage arose. -/
inductive Work where
  /-- Selling the assets or distributing the proceeds (čl. 46). -/
  | saleOrDistribution
  /-- The proposal for bankruptcy not filed or filed late (čl. 42 st. 2). -/
  | bankruptcyProposal
  /-- Deliberate delay in selling an encumbered asset (čl. 39 st. 2). -/
  | delayedSale
  /-- Any other duty: taking possession and securing the property, inventory, reports, notices (čl. 15, 36 st. 4). -/
  | other
  deriving DecidableEq, Repr

/-- A claim for damages against the liquidator, not barred, after the entity was deleted. Amounts in KM. -/
structure Case where
  proceeding : Proceeding
  /-- The claimant is an owner; otherwise a creditor. -/
  owner : Bool
  work : Work
  fault : Fault
  damage : Nat
  /-- 'nagrada koju je primio za svoj rad'. -/
  fee : Nat
  /-- The loss comes from a careful and reasonable business decision (čl. 354 st. 2). -/
  businessDecision : Bool
  /-- The creditor did not report in time a claim the liquidator neither knew nor could have known (čl. 19 st. 4). -/
  unreported : Bool

/-- Čl. 354 st. 2: 'не одговара повјериоцима … за … губитке … као резултат доношења савјесних и разумних пословних одлука'. -/
def reasonableDecision : Exception Case := { source := zpd "čl. 354 st. 2", holds := fun s => s.businessDecision = true }

/-- Čl. 354 st. 1: 'Ликвидациони управник одговара … повјериоцима привредног друштва за штету коју им проузрокује у извршењу својих дужности, у складу са чл. 32. до 34. и чл. 36.
и 37. овог закона'; čl. 32 st. 1 (with čl. 31 st. 1 đ): 'савјесно, са пажњом доброг привредника'. No degree above that care and no cap. Conduct: what the court awards. The owners, whom
st. 1 names beside the creditors, are other persons and are compared apart (`settled_if_persons_together`). -/
def companyLaw : Norm Case Nat :=
  { source := zpd "čl. 354 st. 1, čl. 32 st. 1"
    enacted := zpdDate
    scope := fun s => s.proceeding.underCompanyLaw ∧ s.owner = false
    exceptions := [reasonableDecision]
    deontic := .duty fun s award => award = if s.fault = .none then 0 else s.damage }

/-- Čl. 46: 'Likvidacioni upravnik lično odgovara za skrivljenu povredu svoje obaveze da imovinu unovči što je najbolje moguće i da prikupljeni iznos podijeli povjeriocima …'. -/
def saleRule : Exception Case := { source := zlp "čl. 46", holds := fun s => s.work = .saleOrDistribution }

/-- Čl. 42 st. 2: damage 'zbog nepodnošenja ili zakasnjelog podnošenja prijedloga za otvaranje stečajnog postupka'. -/
def bankruptcyRule : Exception Case := { source := zlp "čl. 42 st. 2", holds := fun s => s.work = .bankruptcyProposal }

/-- Čl. 39 st. 2: the other creditors 'mogu tražiti da im likvidacioni upravnik nadoknadi štetu' of a deliberate delay. -/
def delayRule : Exception Case := { source := zlp "čl. 39 st. 2", holds := fun s => s.work = .delayedSale }

/-- Čl. 19 st. 4: 'Štetom u smislu stava 2. ovog člana ne smatra se ako povjerilac blagovremeno ne prijavi svoje potraživanje …'. -/
def unreportedRule : Exception Case := { source := zlp "čl. 19 st. 4", holds := fun s => s.unreported = true }

/-- Čl. 19 st. 2: 'Likvidacioni upravnik odgovara za štetu prouzrokovanu u toku likvidacionog postupka namjerno ili iz krajnje nepažnje, do visine petorostrukog iznosa nagrade koju je
primio za svoj rad.' Read as the measure of the creditors' claim of st. 1: nothing for less fault, nothing over the cap; st. 3 sends the rest to the owners. -/
def liquidationLaw : Norm Case Nat :=
  { source := zlp "čl. 19 st. 2"
    enacted := zlpDate
    scope := fun s => s.owner = false
    exceptions := [saleRule, bankruptcyRule, delayRule, unreportedRule]
    deontic := .duty fun s award => award = if s.fault = .gross ∨ s.fault = .intent then min s.damage (5 * s.fee) else 0 }

/-- In the voluntary liquidation of a company the liquidator takes over a machine that a creditor had leased to it and, by a carelessness that is not gross, leaves it unprotected; it
is ruined. The creditor finds out after the company was deleted. Damage 50.000 KM, fee 2.000 KM. -/
def witness : Case :=
  { proceeding := { company := true, voluntary := true }, owner := false, work := .other, fault := .ordinary, damage := 50000, fee := 2000,
    businessDecision := false, unreported := false }

theorem company_applies (f : Fault) : companyLaw.applies { witness with fault := f } := by
  refine ⟨⟨⟨rfl, rfl⟩, rfl⟩, ?_⟩
  intro e he
  simp only [companyLaw, List.mem_singleton] at he
  subst he
  exact fun h => Bool.noConfusion h

theorem liquidation_applies (f : Fault) : liquidationLaw.applies { witness with fault := f } := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [liquidationLaw, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl | rfl | rfl <;> intro h <;> cases h

theorem unsettled : ¬ Settled companyLaw liquidationLaw ∧ ¬ Settled liquidationLaw companyLaw :=
  unsettled_specialis_posterior
    ⟨rfl, rfl, fun _ h => h.2, { witness with proceeding := { company := false, voluntary := true } }, rfl, fun h => Bool.noConfusion h.1.1⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- **BIH-3716.** The damage to a creditor of a company liquidated by its owners' decision falls under čl. 354 (a company, voluntary) and čl. 19 st. 2 (every liquidation, no special rule
of the act). For ordinary negligence the court must award 50.000 KM by the first and nothing by the second. The special law is the earlier one. -/
theorem conflict : GenuineConflict companyLaw liquidationLaw := by
  refine ⟨witness, ⟨company_applies .ordinary, liquidation_applies .ordinary, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  have e1 : c = 50000 := h1
  have e2 : c = 0 := h2
  omega

/-- The same with gross negligence, where only the cap differs (50.000 against 10.000 KM): the conflict does not rest on reading čl. 19 st. 2 as freeing ordinary negligence. -/
theorem conflict_cap : GenuineConflict companyLaw liquidationLaw := by
  refine ⟨{ witness with fault := .gross }, ⟨company_applies .gross, liquidation_applies .gross, ?_⟩, unsettled⟩
  intro c ⟨h1, h2⟩
  have e1 : c = 50000 := h1
  have e2 : c = 10000 := h2
  omega

/-! ## Controls -/

/-- A claim overlooked in the distribution: čl. 46 takes it out of čl. 19 st. 2. -/
theorem no_collision_in_distribution (s : Case) (h : s.work = .saleOrDistribution) : ¬ Collide companyLaw liquidationLaw s :=
  not_collide_of_defeated_right ⟨saleRule, by simp [liquidationLaw], h⟩

/-- Čl. 354 st. 1 compared whole, for owners and creditors together. -/
def bothPersons : Norm Case Nat := { companyLaw with scope := fun s => s.proceeding.underCompanyLaw }

/-- Division not taken: with čl. 19 st. 2 only for creditors (čl. 18 st. 1 has no degree or cap for the owners), the conditions then cross and the later law prevails. -/
theorem settled_if_persons_together : Settled liquidationLaw bothPersons :=
  settled_posterior ⟨rfl, rfl, by decide, by decide, by decide⟩
    (not_moreSpecific_of (t := { witness with owner := true }) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h))
    rfl (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Reading not taken: the liquidation law replaced čl. 338 to 356. -/
theorem no_conflict_if_replaced : ¬ GenuineConflict { companyLaw with exceptions := [reasonableDecision, replaced Case] } liquidationLaw :=
  not_genuine_if_replaced _ _ (by simp)

/-- Reading not taken: čl. 10 of the liquidation law leaves a company's voluntary liquidation to the company law. -/
theorem no_conflict_if_reserved :
    ¬ GenuineConflict companyLaw { liquidationLaw with exceptions := reserved Case.proceeding :: liquidationLaw.exceptions } :=
  not_genuine_if_reserved Case.proceeding _ _ (by simp) fun _ h => h.1

end BihLaw.Findings.Bih3716
