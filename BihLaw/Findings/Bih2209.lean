import BihLaw.Findings.Bih2179

/-!
# BIH-2209: a person once sentenced to prison may not become a police officer, without a limit of time (ŽZH, Zakon o policijskim službenicima čl. 46 tač. f) vs bars from a conviction last at most ten years after the punishment (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1)

Formalized in MH-1601, with the shared models of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, the three common questions, the priority
question) and BIH-2179 (`BihLaw/Findings/Bih2179.lean`: the candidate, the age limits, the security obstacle, the shape of the bar, the two witnesses).

**The cantonal law.** Zakon o policijskim službenicima Županije Zapadnohercegovačke, Narodne novine Županije Zapadnohercegovačke 8/07 (29. 6. 2007) with its
amendments to 2/25; `prisonBar` gets the eighth day after publication, 7. 7. 2007.
* čl. 46: 'Kako bi bila uposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … b) životna dob između 18 i 27 godina za početni čin
  policajac i do 35 godina za početni čin mlađi inspektor; … f) da protiv nje nije pokrenut kazneni postupak i da nije izrečena pravomoćna kazna zatvora za
  kazneno djelo, osim za kaznena djela protiv sigurnosti prometa sukladno kaznenom zakonodavstvu; …'

**No security check of candidates.** Čl. 46 to 54 name none. Further conditions may be set by a decision and a rulebook (čl. 47), which were not read. So the case of six years stands without the doubt of
BIH-2179; the case of two months is proved as well, in case a rulebook adds the check.
-/

namespace BihLaw.Findings.Bih2209

open BihLaw Bih1792 Bih2179

def cantonalSource : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o policijskim službenicima Županije Zapadnohercegovačke",
    gazette := "Narodne novine Županije Zapadnohercegovačke 8/07, 16/07, 13/08, 17/08, 12/15, 4/18, 21/21, 29/21, 27/23, 2/25",
    article := "čl. 46 tač. f" }

/-- ŽZH čl. 46 tač. f (quoted above). Conditions: employment as a police officer; a final prison sentence. Exception: traffic offences. -/
def cl46 : Norm Candidate Decision := prisonBar cantonalSource 20070707 [traffic cantonalSource]

/-- The witness in words: a person sentenced to six years of prison was pardoned at 23, eleven years ago, and has no later conviction. Now 34, with a
degree, they apply for the rank of junior inspector. The conviction is deleted only after 15 years, so čl. 46 tač. f bars them; under KZ čl. 119 st. 2 every ban
from the conviction ended a year ago, and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (permission taken noMore) cl46 :=
  genuine_long_sentence true "Zapadnohercegovački" rfl (by simp [traffic, longSentence])

/-- The same if the bar is no legal consequence but a mere condition of the post. -/
theorem conflict_if_not_consequence : GenuineConflict (permission ⟨false, true⟩ noMore) cl46 :=
  genuine_long_sentence false "Zapadnohercegovački" rfl (by simp [traffic, longSentence])

/-- Two months of prison served eleven years ago, the deletion stopped by a later offence punished with a fine: a conflict even if a rulebook makes the
absence of a security obstacle a condition. -/
theorem conflict_short_sentence : GenuineConflict (permission taken noObstacle) cl46 :=
  genuine_short_sentence true "Zapadnohercegovački" rfl (by simp [traffic, shortSentence])

end BihLaw.Findings.Bih2209
