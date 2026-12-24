import BihLaw.Findings.Bih1792

/-!
# BIH-1793: a convicted person may not be a member of the independent board for the police commissioner, without a limit of time (K10 Zakon o unutarnjim poslovima čl. 29 tač. g) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1307, with BIH-1792, whose module holds the federal norms (Krivični zakon čl. 117, 118, 119, 120, 121 and 125, quoted there), the
situation type, the general theorems, the three common questions (legal consequence, deletion, reach of the general part), the priority question
and the readings not taken.

**The cantonal law.** Zakon o unutarnjim poslovima Kantona 10, Narodne novine Hercegbosanske županije 11/23 (22. 12. 2023), in force on the eighth
day after publication, 30. 12. 2023.
* čl. 29: 'Član Neovisnog odbora za izbor i reviziju može biti svaka osoba koja: … g) nije osuđivana za kazneno djelo; …'
The board selects and reviews the police commissioner; its members sit in a public body, a function in the sense of KZ čl. 118 st. 2 tač. a.
Čl. 37 (police commissioner) and čl. 59 (office for complaints) hold the same condition; they are not modelled here, because the gazette prints
the letters of those items wrongly.
-/

namespace BihLaw.Findings.Bih1793

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o unutarnjim poslovima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23", article := article }

/-- K10 čl. 29 tač. g (quoted above). Conditions: member of the independent board; convicted of a criminal offence. -/
def cantonal : Norm Case Decision := bar (cantonalSource "čl. 29 tač. g") 20231230 [.independentBoard] Convicted

/-- The witness in words: a lawyer sentenced to six years of prison served the sentence eleven years ago, has no later conviction and meets every
other condition of čl. 29. The conviction is not yet deleted, so čl. 29 tač. g bars them; under KZ čl. 119 st. 2 every ban from the conviction
ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cantonal :=
  genuine_after_prison "10" rfl .independentBoard (by decide) (by simp [Convicted])

/-- The commoner case: a person fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict noConsequence cantonal :=
  genuine_after_fine "10" rfl .independentBoard (by decide) (by simp [Convicted])


end BihLaw.Findings.Bih1793
