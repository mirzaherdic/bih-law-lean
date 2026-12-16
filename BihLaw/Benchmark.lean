import BihLaw.Benchmark.Bih0075
import BihLaw.Benchmark.Bih0057
import BihLaw.Benchmark.Bih0124
import BihLaw.Benchmark.Bih0076
import BihLaw.Benchmark.Bih0015
import BihLaw.Benchmark.Bih0084
import BihLaw.Benchmark.Bih0074
import BihLaw.Benchmark.Bih0107
import BihLaw.Benchmark.Bih0045

/-!
# BihLaw.Benchmark

MH-354: six existing BiH findings encoded afresh into the reusable searches (`BihLaw.Threshold`,
`BihLaw.Search`) from the corpus text, to compare the searches' answers with the recorded outcomes.
Nothing here is a finding or changes one; `documentation/benchmark/mh-354.md` has the comparison and
`scripts/benchmark/` the frozen sample and the measurements.

MH-378 (Lexifina 8c) adds three certified permission conflicts encoded afresh into the threshold grid's
permission adapter (`Bih0074`, `Bih0107`, `Bih0045`); `documentation/benchmark/mh-369b.md` classifies
all 27 certified permission conflicts by what the adapters need.
-/
