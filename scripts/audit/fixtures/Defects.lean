import BihLaw.DefectsDemo

/-!
Disposable fixture for scripts/audit/test_audit.py (MH-357). FICTIONAL: the norms are those of
`BihLaw/DefectsDemo.lean` (the fixtures BIH-9002 and BIH-9003 of scripts/schema/fixtures/defect_kinds.json). The
defect proofs, written out here, pass on the defective norms; the repaired norms are proved not to be
defects. DeadRuleFalseProof.lean and ImpossibleDutyFalseProof.lean reuse these proofs on the repaired norms.
-/

namespace AuditFixture
open BihLaw BihLaw.DefectsDemo

/-- čl. 5 st. 2: under 18 and at least 65. -/
theorem dead : DeadRule benefit := fun p h => by
  simp only [benefit] at h
  omega

/-- čl. 7 with čl. 12: the certificate of entry must be enclosed to the application for entry. -/
theorem impossible : ImpossibleDuty enclose :=
  ⟨⟨.entry, false⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ h => Bool.false_ne_true h.2⟩

theorem repaired_live : ¬ DeadRule benefitRepaired :=
  not_deadRule_of_scope (s := ⟨70⟩) (Or.inr (by decide))

theorem repaired_possible : ¬ ImpossibleDuty encloseRepaired :=
  not_impossibleDuty_of_meetable rfl fun _ ha => ⟨⟨true⟩, rfl, ha.1.2⟩

end AuditFixture
