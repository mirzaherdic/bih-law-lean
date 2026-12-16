import BihLaw.DefinitionsDemo

/-!
Disposable fixture for scripts/audit/test_audit.py (MH-363). FICTIONAL: the definition sets are those of
`BihLaw/DefinitionsDemo.lean` (fixture BIH-9004 of scripts/schema/fixtures/defect_kinds.json, the double
definition, the circle through a negation). The failure proofs, written out here, pass on the defective sets;
the repaired sets are proved not to fail. DefinitionFalseProof.lean reuses these proofs on the repaired sets.
-/

namespace AuditFixture
open BihLaw BihLaw.Definitions BihLaw.DefinitionsDemo

/-- Fixture BIH-9004: "nobody" and "everyone in a community" both satisfy čl. 2 tač. 3 and 4. -/
theorem indeterminate : DefinitionIndeterminate household :=
  indeterminate_of (m₁ := fun _ _ => false) (m₂ := fun _ p => p.community)
    (by intro d hd; simp [household, memberDef, householdDef] at hd
        rcases hd with rfl | rfl <;> funext p <;> simp [memberDef, householdDef])
    (by intro d hd; simp [household, memberDef, householdDef] at hd
        rcases hd with rfl | rfl <;> funext p <;> simp [memberDef, householdDef])
    .household ⟨true⟩ (by decide)

/-- Two definitions of "mlado lice" in one scope disagree on a person of 20. -/
theorem unsatisfiable : DefinitionUnsatisfiable young := by
  apply unsatisfiable_of
  intro m hm
  have h₁ := congrFun (hm young18 (by simp [young])) ⟨20⟩
  have h₂ := congrFun (hm young25 (by simp [young])) ⟨20⟩
  simp only [young18, young25] at h₁ h₂
  rw [h₁] at h₂
  exact absurd h₂ (by decide)

theorem repaired_determined : householdRepaired.Determined := householdRepaired_determined

theorem repaired_satisfiable : ¬ DefinitionUnsatisfiable youngRepaired := youngRepaired_satisfiable

end AuditFixture
