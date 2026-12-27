import BihLaw.Findings.Bih3713

/-!
# BIH-3714: limitation of a creditor's claim against the liquidator of a company (RS Закон о привредним друштвима čl. 354 st. 3 vs Zakon o likvidacionom postupku čl. 19 st. 5)

Formalized in MH-2462 from the corpus text of Službeni glasnik Republike Srpske 127/08 (consolidated to 45/25; čl. 354 never amended), 82/19 and the Zakon o
obligacionim odnosima. The common question of BIH-3713 to 3716 (does the special earlier law still stand beside the general later one) is answered in `Bih3713.lean`.

The claimant here is a creditor. For the owners čl. 18 st. 2 of the liquidation law says the same as čl. 19 st. 5, against the same čl. 354 st. 3, so the result does not
depend on dividing the claimants.
-/

namespace BihLaw.Findings.Bih3714

open BihLaw BihLaw.Findings.Bih3713

/-- A creditor sues the liquidator for damage caused in the liquidation, after the entity was deleted, and the liquidator pleads limitation (without the plea the court may
not look at it: law on obligations čl. 360 st. 3). Outside the type, so outside both norms: damage by a criminal offence with a longer period (čl. 377). Dates are `YYYYMMDD`. -/
structure Case where
  proceeding : Proceeding
  /-- When the damage arose. -/
  damage : Nat
  /-- When the creditor learned of the damage and of who caused it. -/
  known : Nat
  /-- When the entity was deleted from the register. -/
  deleted : Nat
  /-- When the creditor sued. -/
  sued : Nat

/-- Čl. 354 st. 3: 'Захтјеви по основу одговорности ликвидационог управника за штету из става 1. овог члана застаријевају у року од једне године од дана брисања привредног
друштва из регистра пословних субјеката'; st. 1 names 'повјериоцима привредног друштва'. Conduct: whether the court dismisses the claim as barred. A year later is `+ 10000`. -/
def companyLaw : Norm Case Bool :=
  { source := zpd "čl. 354 st. 3"
    enacted := zpdDate
    scope := fun s => s.proceeding.underCompanyLaw
    deontic := .duty fun s dismiss => (dismiss = true ↔ s.deleted + 10000 < s.sued) }

/-- Čl. 19 st. 5: 'Potraživanje povjerilaca prema likvidacionom upravniku zastarijeva u roku propisanom opštim pravilima odgovornosti za štetu, koja su definisana zakonom kojim se
uređuju obligacioni odnosi.' That is čl. 376 of the law on obligations: 'za tri godine od kad je oštećenik doznao za štetu i za lice koje je štetu učinilo' (st. 1), 'u svakom
slučaju … za pet godina od kad je šteta nastala' (st. 2). -/
def liquidationLaw : Norm Case Bool :=
  { source := zlp "čl. 19 st. 5"
    enacted := zlpDate
    scope := fun _ => True
    deontic := .duty fun s dismiss => (dismiss = true ↔ (s.known + 30000 < s.sued ∨ s.damage + 50000 < s.sued)) }

/-- The estate of a company in voluntary liquidation was handed to the owners on 1. 2. 2024 without a creditor the liquidator knew of and left out; the company was deleted on
1. 3. 2024; the creditor learned of it on 1. 4. 2024 and sued on 1. 10. 2025. -/
def witness : Case :=
  { proceeding := { company := true, voluntary := true }, damage := 20240201, known := 20240401, deleted := 20240301, sued := 20251001 }

/-- Barred since 1. 3. 2025 by the company law; running until 1. 4. 2027 by the liquidation law. -/
theorem collision : Collide companyLaw liquidationLaw witness := by
  refine ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, ?_⟩
  intro c ⟨h1, h2⟩
  have hc : c = true := h1.2 (by decide)
  have := h2.1 hc
  revert this
  decide

theorem narrower : MoreSpecific companyLaw liquidationLaw :=
  ⟨fun _ _ => trivial, { witness with proceeding := { company := false, voluntary := true } }, trivial, fun h => Bool.noConfusion h.1⟩

/-- **BIH-3714.** The claim of a creditor of a company liquidated by its owners' decision falls under čl. 354 (a company, voluntary) and čl. 19 (every liquidation). One law has the
court dismiss it as barred, the other forbids that. The special law is the earlier one. -/
theorem conflict : GenuineConflict companyLaw liquidationLaw :=
  ⟨witness, collision, unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-! ## Controls -/

/-- A creditor who sues within the year is in time under both. -/
theorem no_clash_if_sued_within_year :
    ¬ Collide companyLaw liquidationLaw { witness with sued := 20250201 } := by
  intro ⟨_, _, h⟩
  refine h false ⟨?_, ?_⟩ <;> decide

/-- Reading not taken: the liquidation law replaced čl. 338 to 356. -/
theorem no_conflict_if_replaced : ¬ GenuineConflict { companyLaw with exceptions := [replaced Case] } liquidationLaw :=
  not_genuine_if_replaced _ _ (by simp)

/-- Reading not taken: čl. 10 of the liquidation law leaves a company's voluntary liquidation to the company law. The same follows if 'opšta pravila' in čl. 19 st. 5 left room
for a special period of another law; but it names the law on obligations as the place of the period. -/
theorem no_conflict_if_reserved : ¬ GenuineConflict companyLaw { liquidationLaw with exceptions := [reserved Case.proceeding] } :=
  not_genuine_if_reserved Case.proceeding _ _ (by simp) fun _ h => h

end BihLaw.Findings.Bih3714
