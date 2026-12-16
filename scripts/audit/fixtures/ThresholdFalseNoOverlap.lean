import BihLaw.ThresholdDemo

/-!
Disposable fixture for scripts/audit/test_threshold.py (MH-351). FICTIONAL. The repaired proof of
ThresholdRepaired.lean, unchanged, on the schedule whose tariffs overlap at exactly 1.000 KM ("up to
1.000 KM" / "1.000 KM or more"). Must not compile.
-/

namespace ThresholdFixture
open BihLaw.Threshold BihLaw.ThresholdDemo

theorem repaired_consistent : overlapping.Consistent :=
  Schedule.checkOverlaps_none (sch := overlapping) (limit := defaultLimit) (by decide)

end ThresholdFixture
