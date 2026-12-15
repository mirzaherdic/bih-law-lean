-- Agents: add one `import BihLaw.Findings.<Module>` line per finding module, sorted.
-- Imports must come first in a Lean file, above the module doc.
import BihLaw.Findings.Bih0001
import BihLaw.Findings.Bih0001CrossCheck
import BihLaw.Findings.Bih0002
import BihLaw.Findings.Bih0002CrossCheck
import BihLaw.Findings.Bih0003
import BihLaw.Findings.Bih0003CrossCheck
import BihLaw.Findings.Bih0005
import BihLaw.Findings.Bih0007
import BihLaw.Findings.Bih0007CrossCheck
import BihLaw.Findings.Bih0008
import BihLaw.Findings.Bih0008CrossCheck
import BihLaw.Findings.Bih0009
import BihLaw.Findings.Bih0009CrossCheck
import BihLaw.Findings.Bih0010
import BihLaw.Findings.Bih0011
import BihLaw.Findings.Bih0011CrossCheck
import BihLaw.Findings.Bih0012
import BihLaw.Findings.Bih0012CrossCheck
import BihLaw.Findings.Bih0014
import BihLaw.Findings.Bih0015
import BihLaw.Findings.Bih0019
import BihLaw.Findings.Bih0021
import BihLaw.Findings.Bih0022
import BihLaw.Findings.Bih0022CrossCheck
import BihLaw.Findings.Bih0029
import BihLaw.Findings.Bih0029CrossCheck
import BihLaw.Findings.Bih0035
import BihLaw.Findings.Bih0035CrossCheck
import BihLaw.Findings.Bih0036
import BihLaw.Findings.Bih0036CrossCheck
import BihLaw.Findings.Bih0037
import BihLaw.Findings.Bih0038
import BihLaw.Findings.Bih0039
import BihLaw.Findings.Bih0041
import BihLaw.Findings.Bih0041CrossCheck
import BihLaw.Findings.Bih0043
import BihLaw.Findings.Bih0044
import BihLaw.Findings.Bih0045
import BihLaw.Findings.Bih0045CrossCheck
import BihLaw.Findings.Bih0046
import BihLaw.Findings.Bih0046CrossCheck
import BihLaw.Findings.Bih0047
import BihLaw.Findings.Bih0047CrossCheck
import BihLaw.Findings.Bih0048
import BihLaw.Findings.Bih0049
import BihLaw.Findings.Bih0049CrossCheck
import BihLaw.Findings.Bih0050
import BihLaw.Findings.Bih0050CrossCheck
import BihLaw.Findings.Bih0051
import BihLaw.Findings.Bih0051CrossCheck
import BihLaw.Findings.Bih0054
import BihLaw.Findings.Bih0054CrossCheck
import BihLaw.Findings.Bih0057
import BihLaw.Findings.Bih0057CrossCheck
import BihLaw.Findings.Bih0058
import BihLaw.Findings.Bih0058CrossCheck
import BihLaw.Findings.Bih0059
import BihLaw.Findings.Bih0059CrossCheck
import BihLaw.Findings.Bih0060
import BihLaw.Findings.Bih0060CrossCheck
import BihLaw.Findings.Bih0065
import BihLaw.Findings.Bih0066
import BihLaw.Findings.Bih0066CrossCheck
import BihLaw.Findings.Bih0070
import BihLaw.Findings.Bih0070CrossCheck
import BihLaw.Findings.Bih0071
import BihLaw.Findings.Bih0071CrossCheck
import BihLaw.Findings.Bih0072
import BihLaw.Findings.Bih0072CrossCheck
import BihLaw.Findings.Bih0073
import BihLaw.Findings.Bih0074
import BihLaw.Findings.Bih0074CrossCheck
import BihLaw.Findings.Bih0075
import BihLaw.Findings.Bih0076
import BihLaw.Findings.Bih0077
import BihLaw.Findings.Bih0078
import BihLaw.Findings.Bih0079

/-!
# BihLaw.Findings

Imports every finding module. A certified finding in `findings/findings.json` must name a
theorem in a module imported here; `scripts/check_findings.py` enforces it.
-/
