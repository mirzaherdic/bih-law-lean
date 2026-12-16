import BihLaw.Patterns.Numeric

/-!
Disposable fixture for scripts/audit/test_patterns.py (MH-350). FICTIONAL. A deadline of eight working
days compared with one of fifteen calendar days: the templates count the two in different units and
have no calendar to convert them, so this must not compile.
-/

namespace PatternFixture
open BihLaw.Patterns

theorem shorter : workingDays 8 ≤ days 15 := by decide

end PatternFixture
