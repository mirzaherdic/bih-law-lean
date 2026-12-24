import BihLaw.Findings.Bih1792

/-!
# BIH-1797: a convicted person may not be a member of the police board, without a limit of time (KS Zakon o policijskim službenicima čl. 121 st. 4 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1308, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the situation type, the general theorems, the three common questions (legal consequence, deletion, reach of
the general part), the priority question and the readings not taken.

**The cantonal law.** Zakon o policijskim službenicima Kantona Sarajevo, Službene novine Kantona Sarajevo 38/18 (13. 9. 2018), in force on the eighth day
after publication, 21. 9. 2018; čl. 121 as replaced by 26/19 čl. 17 (in force 5. 7. 2019) and amended by 18/26 čl. 27 (st. 4 tač. b only).
* čl. 121 st. 1: the board is an independent body of five: one member with the consent of the police union, one serving officer, one retired officer
  'te dva člana iz reda građana'. St. 2: the Government of the canton appoints them. St. 3: they are lawyers.
* čl. 121 st. 4: 'Član policijskog odbora može biti svako lice koje: … f) nije osuđivano za krivično djelo, …'
* čl. 118 tač. i: the service of an officer ends when a final sentence of six months of prison or more is imposed.
The witness after prison is therefore a member from among the citizens; for the serving officer only the fine is a practical case.
-/

namespace BihLaw.Findings.Bih1797

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26", article := article }

/-- KS čl. 121 st. 4 tač. f (quoted above). Conditions: member of the police board; convicted of a criminal offence. -/
def cantonal : Norm Case Decision := bar (cantonalSource "čl. 121 st. 4 tač. f") 20180921 [.policeBoard] Convicted

/-- The witness in words: a lawyer, candidate from among the citizens, sentenced to six years of prison served the sentence eleven years ago, has no later conviction and meets every
other condition of čl. 121. The conviction is not yet deleted, so čl. 121 st. 4 tač. f bars them; under KZ čl. 119 st. 2 every ban from the conviction
ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cantonal :=
  genuine_after_prison "Sarajevo" rfl .policeBoard (by decide) (by simp [Convicted])

/-- The commoner case: a person fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict noConsequence cantonal :=
  genuine_after_fine "Sarajevo" rfl .policeBoard (by decide) (by simp [Convicted])


end BihLaw.Findings.Bih1797
