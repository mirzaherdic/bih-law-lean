import BihLaw.DefinitionsDemo

/-!
Disposable fixture for scripts/audit/test_audit.py (MH-363). FICTIONAL. The definition-defect proofs of
Definitions.lean, unchanged but for the set's name, on the repaired sets: the repaired čl. 2 tač. 4 ("zajednica
lica koja zajedno stanuju") fixes the meanings, so "nobody" no longer satisfies it (`indeterminate`); with čl. 30
moved to its own scope ("u smislu ovog člana") the set holds one definition of "mlado lice", so the second
definition the proof needs is not in it (`unsatisfiable`). Both theorems must fail.
-/

namespace AuditFixture
open BihLaw BihLaw.Definitions BihLaw.DefinitionsDemo

theorem indeterminate : DefinitionIndeterminate householdRepaired :=
  indeterminate_of (m₁ := fun _ _ => false) (m₂ := fun _ p => p.community)
    (by intro d hd; simp [householdRepaired, memberDef, householdDef] at hd
        rcases hd with rfl | rfl <;> funext p <;> simp [memberDef, householdDef])
    (by intro d hd; simp [householdRepaired, memberDef, householdDef] at hd
        rcases hd with rfl | rfl <;> funext p <;> simp [memberDef, householdDef])
    .household ⟨true⟩ (by decide)

theorem unsatisfiable : DefinitionUnsatisfiable youngRepaired := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm young18 (by simp [youngRepaired])) ⟨20⟩
  have h₂ := congrFun (hm young25 (by simp [youngRepaired])) ⟨20⟩
  simp only [young18, young25] at h₁ h₂
  rw [h₁] at h₂
  exact absurd h₂ (by decide)

end AuditFixture
