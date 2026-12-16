import BihLaw.DefectsDemo

/-!
Disposable fixture for scripts/audit/test_audit.py (MH-357). FICTIONAL. The dead-rule proof of
Defects.lean, unchanged but for the norm's name, on the repaired čl. 5 st. 2 ("mlađe od 18 godina ili …
navršilo 65"). Must not compile: a person of 70 meets the repaired condition.
-/

namespace AuditFixture
open BihLaw BihLaw.DefectsDemo

theorem dead : DeadRule benefitRepaired := fun p h => by
  simp only [benefitRepaired] at h
  omega

end AuditFixture
