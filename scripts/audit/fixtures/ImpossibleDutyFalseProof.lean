import BihLaw.DefectsDemo

/-!
Disposable fixture for scripts/audit/test_audit.py (MH-357). FICTIONAL. The impossible-duty proof of
Defects.lean, unchanged but for the norm's name, on the repaired čl. 7 (the certificate enclosed to an
application for a change of entry, which only an entered association may file). Must not compile: the
witness of the original proof (a first application for entry) is outside the repaired duty's scope
(`impossible`), and with a witness inside it (an entered association applying for a change) the step that
no filing complies fails (`impossible_in_scope`). Both theorems must fail.
-/

namespace AuditFixture
open BihLaw BihLaw.DefectsDemo

theorem impossible : ImpossibleDuty encloseRepaired :=
  ⟨⟨.entry, false⟩, Norm.applies_of_no_exceptions rfl rfl, fun _ h => Bool.false_ne_true h.2⟩

theorem impossible_in_scope : ImpossibleDuty encloseRepaired :=
  ⟨⟨.change, true⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, fun _ h => Bool.false_ne_true h.2⟩

end AuditFixture
