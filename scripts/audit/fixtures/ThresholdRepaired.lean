import BihLaw.ThresholdDemo

/-!
Disposable fixture for scripts/audit/test_threshold.py (MH-351). FICTIONAL: no real act, no finding.
The repaired fee schedule (adjacent intervals) is proved free of overlaps and gaps for every value.
-/

namespace ThresholdFixture
open BihLaw.Threshold BihLaw.ThresholdDemo

theorem repaired_consistent : adjacent.Consistent :=
  Schedule.checkOverlaps_none (sch := adjacent) (limit := defaultLimit) (by decide)

theorem repaired_complete : adjacent.Complete .always :=
  Schedule.checkGaps_none (sch := adjacent) (limit := defaultLimit) (by decide)

end ThresholdFixture
