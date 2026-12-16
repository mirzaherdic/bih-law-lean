import BihLaw.Patterns.Numeric

/-!
Disposable fixture for scripts/audit/test_patterns.py (MH-350). FICTIONAL. The passing control of
PatternUnitMismatch.lean: two calendar-day deadlines compare.
-/

namespace PatternFixture
open BihLaw.Patterns

theorem shorter : days 8 ≤ days 15 := by decide

end PatternFixture
