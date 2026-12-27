import BihLaw.Findings.Bih3713

/-!
# BIH-3715: preferred shares in the distribution of what is left (RS Закон о привредним друштвима čl. 351 st. 2, 204 st. 3 vs Zakon o likvidacionom postupku čl. 2 st. 2, 45 st. 1)

Formalized in MH-2462 from the corpus text of Službeni glasnik Republike Srpske 127/08 (consolidated to 45/25; čl. 204 and 351 never amended) and 82/19. The common question of
BIH-3713 to 3716 is answered in `Bih3713.lean`.

Čl. 204 st. 3 stands outside the company law's part on liquidation: it is a right the share carries, in every liquidation of the company. So the conflict remains even if the
liquidation law had replaced čl. 338 to 356 (`conflict_with_share_right`).
-/

namespace BihLaw.Findings.Bih3715

open BihLaw BihLaw.Findings.Bih3713

/-- The estate after the costs and all creditors are paid. Amounts in KM. -/
structure Case where
  proceeding : Proceeding
  /-- What is left. -/
  remainder : Nat
  /-- Preferred shares' part of the capital. -/
  preferredCapital : Nat
  /-- The other owners' part of the capital. -/
  ordinaryCapital : Nat
  /-- What the founding act gives the preferred shares first in liquidation (0: there are none). -/
  priority : Nat
  /-- The founding act, a members' contract, the statute or a court orders another distribution than čl. 351 st. 2. -/
  otherwise : Bool
  /-- The owners' decision on distributing the remainder: how much of it goes to the preferred shares. -/
  decision : Option Nat

/-- What the liquidator hands out. -/
structure Payment where
  preferred : Nat
  ordinary : Nat

/-- Čl. 351 st. 2: 'Ако оснивачким актом, уговором чланова, уговором ортака, статутом друштва или одлуком надлежног суда није другачије одређено, расподјела … врши се у складу
са правилима приоритета, и то: а) за плаћање … акционара са повлашћеним акцијама који имају право приоритета на плаћање у ликвидацији у складу са оснивачким актом …'. Only item a) is
encoded; the rest goes by item b) in proportion. -/
def companyLaw : Norm Case Payment :=
  { source := zpd "čl. 351 st. 2"
    enacted := zpdDate
    scope := fun s => s.proceeding.underCompanyLaw ∧ s.otherwise = false
    deontic := .duty fun s p => p.preferred + p.ordinary = s.remainder ∧ min s.priority s.remainder ≤ p.preferred }

/-- Čl. 45 st. 1: 'preostala imovina se uručuje vlasnicima kapitala poslovnog subjekta srazmjerno učešću u vlasništvu ili njihovoj odluci o raspodjeli ostatka likvidacione mase'; čl. 2
st. 2 has only 'srazmjerno učešću u vlasništvu'. -/
def liquidationLaw : Norm Case Payment :=
  { source := zlp "čl. 2 st. 2, čl. 45 st. 1"
    enacted := zlpDate
    scope := fun _ => True
    deontic := .duty fun s p => p.preferred + p.ordinary = s.remainder ∧
      (p.preferred * s.ordinaryCapital = p.ordinary * s.preferredCapital ∨ s.decision = some p.preferred) }

/-- A joint-stock company in voluntary liquidation; preferred and ordinary shares are each half of the capital of 100.000 KM; the founding act gives the preferred ones 80.000 KM first;
100.000 KM is left; the owners made no decision on the distribution. -/
def witness : Case :=
  { proceeding := { company := true, voluntary := true }, remainder := 100000, preferredCapital := 50000, ordinaryCapital := 50000, priority := 80000,
    otherwise := false, decision := none }

/-- At least 80.000 KM and exactly 50.000 KM. -/
theorem clash (p : Payment) :
    ¬ ((p.preferred + p.ordinary = witness.remainder ∧ min witness.priority witness.remainder ≤ p.preferred) ∧
      (p.preferred + p.ordinary = witness.remainder ∧
        (p.preferred * witness.ordinaryCapital = p.ordinary * witness.preferredCapital ∨ witness.decision = some p.preferred))) := by
  intro ⟨⟨h1, h2⟩, _, h3⟩
  simp only [witness] at h1 h2 h3
  rcases h3 with h3 | h3
  · omega
  · cases h3

theorem narrower : MoreSpecific companyLaw liquidationLaw :=
  ⟨fun _ _ => trivial, { witness with proceeding := { company := false, voluntary := true } }, trivial, fun h => Bool.noConfusion h.1.1⟩

/-- **BIH-3715.** The remainder of a joint-stock company liquidated by its shareholders' decision falls under čl. 351 (a company, voluntary, nothing else ordered) and čl. 45 (every
liquidation). The preferred shares get at least 80.000 KM by the first and 50.000 KM by the second. The special law is the earlier one. -/
theorem conflict : GenuineConflict companyLaw liquidationLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl⟩, rfl⟩, Norm.applies_of_no_exceptions rfl trivial, clash⟩,
    unsettled_specialis_posterior ⟨rfl, rfl, narrower⟩ ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-- Čl. 204 st. 3: 'Права акционара са повлашћеним акцијама укључују нарочито предност у односу на обичне акције … и код првенства наплате приликом ликвидације друштва'; what the
preference is, the founding act says (st. 2). In every liquidation of a company with such shares, voluntary or not. -/
def shareRight : Norm Case Payment :=
  { companyLaw with
    source := zpd "čl. 204 st. 3"
    scope := fun s => s.proceeding.company = true ∧ 0 < s.priority }

/-- The conflict without čl. 338 to 356: the right of the preferred share is itself the special and earlier rule. -/
theorem conflict_with_share_right : GenuineConflict shareRight liquidationLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, by decide⟩, Norm.applies_of_no_exceptions rfl trivial, clash⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ _ => trivial, { witness with priority := 0 }, trivial, fun h => Nat.lt_irrefl 0 h.2⟩
      ⟨rfl, rfl, by decide, by decide, by decide⟩⟩

/-! ## Controls -/

/-- If the founding act that gives the priority counted as the owners' 'odluka o raspodjeli', or the owners decided so, one payment satisfies both laws. -/
theorem no_clash_if_decided : ¬ Collide companyLaw liquidationLaw { witness with decision := some 80000 } := by
  intro ⟨_, _, h⟩
  exact h ⟨80000, 20000⟩ ⟨⟨rfl, by decide⟩, rfl, Or.inr rfl⟩

/-- Reading not taken: the liquidation law replaced čl. 338 to 356. It removes čl. 351, not čl. 204 st. 3 (above). -/
theorem no_conflict_if_replaced : ¬ GenuineConflict { companyLaw with exceptions := [replaced Case] } liquidationLaw :=
  not_genuine_if_replaced _ _ (by simp)

/-- Reading not taken: čl. 10 of the liquidation law leaves a company's voluntary liquidation to the company law. -/
theorem no_conflict_if_reserved : ¬ GenuineConflict companyLaw { liquidationLaw with exceptions := [reserved Case.proceeding] } :=
  not_genuine_if_reserved Case.proceeding _ _ (by simp) fun _ h => h.1

end BihLaw.Findings.Bih3715
