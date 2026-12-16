import BihLaw.Benchmark.Bih0075
import BihLaw.Benchmark.Bih0057
import BihLaw.Benchmark.Bih0124
import BihLaw.Benchmark.Bih0076
import BihLaw.Benchmark.Bih0015
import BihLaw.Benchmark.Bih0084
import BihLaw.Benchmark.Bih0074
import BihLaw.Benchmark.Bih0107
import BihLaw.Benchmark.Bih0045
import BihLaw.Benchmark.Bih0058
import BihLaw.Benchmark.Bih0122
import BihLaw.Benchmark.Bih0128
import BihLaw.Benchmark.Bih0096
import BihLaw.Benchmark.Bih0059
import BihLaw.Benchmark.Bih0079
import BihLaw.Benchmark.Bih0108
import BihLaw.Benchmark.Bih0071
import BihLaw.Benchmark.Bih0099
import BihLaw.Benchmark.Bih0115
import BihLaw.Benchmark.Bih0046
import BihLaw.Benchmark.Bih0050
import BihLaw.Benchmark.Bih0098
import BihLaw.Benchmark.Bih0102
import BihLaw.Benchmark.Bih0114
import BihLaw.Benchmark.Bih0127

/-!
# BihLaw.Benchmark

MH-354: six existing BiH findings encoded afresh into the reusable searches (`BihLaw.Threshold`,
`BihLaw.Search`) from the corpus text, to compare the searches' answers with the recorded outcomes.
Nothing here is a finding or changes one; `documentation/benchmark/mh-354.md` has the comparison and
`scripts/benchmark/` the frozen sample and the measurements.

MH-378 (Lexifina 8c) adds three certified permission conflicts encoded afresh into the threshold grid's
permission adapter (`Bih0074`, `Bih0107`, `Bih0045`); `documentation/benchmark/mh-369b.md` classifies
all 27 certified permission conflicts by what the adapters need.

MH-384 (Lexifina 8d) adds three of the nine finite-case fits encoded afresh into the finite-case search's
permission adapter (`Bih0058`, `Bih0122`, `Bih0128`, `BihLaw.Search.MixedNorm`) and BIH-0096 on the grid
with a range read as a permission against a range duty (`Bih0096`).

MH-386 (Lexifina 8e) adds three more finite-case fits encoded afresh into `BihLaw.Search.MixedNorm`
(`Bih0059`, `Bih0079`, `Bih0108`).

MH-388 (Lexifina 8f) adds the last three finite-case fits encoded afresh into `BihLaw.Search.MixedNorm`
(`Bih0071`, `Bih0099`, `Bih0115`).

MH-396 (Lexifina 8g) adds three of the six remaining grid fits encoded afresh into the threshold grid's
permission adapter (`Bih0046`, `Bih0050`, `Bih0098`).

MH-397 (Lexifina 8h) adds the last three grid fits encoded afresh into the threshold grid's permission
adapter (`Bih0102`, `Bih0114`, `Bih0127`).
-/
