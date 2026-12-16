import BihLaw.ThresholdDemo

/-!
Disposable fixture for scripts/audit/test_threshold.py (MH-351). FICTIONAL. The repaired proof of
ThresholdRepaired.lean, unchanged, on the schedule with the endpoint gap ("above 1.000 KM"). Must not
compile: the gap at exactly 1.000 KM is not hidden by a proof that worked on another schedule.
-/

namespace ThresholdFixture
open BihLaw.Threshold BihLaw.ThresholdDemo

theorem repaired_complete : endpointGap.Complete .always :=
  Schedule.checkGaps_none (sch := endpointGap) (limit := defaultLimit) (by decide)

end ThresholdFixture
