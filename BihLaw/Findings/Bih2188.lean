import BihLaw.Findings.Bih2179

/-!
# BIH-2188: a person once sentenced to prison may not become a police officer, without a limit of time (Posavina, Zakon o policijskim službenicima čl. 57 tač. g) vs bars from a conviction last at most ten years after the punishment (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1)

Formalized in MH-1601, with the shared models of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, the three common questions, the priority
question) and BIH-2179 (`BihLaw/Findings/Bih2179.lean`: the candidate, the age limits, the security obstacle, the shape of the bar, the two witnesses).

**The cantonal law.** Zakon o policijskim službenicima Županije Posavske, Narodne novine Županije Posavske 17/25 (20. 12. 2025), in force on the eighth day
after publication, 28. 12. 2025 (čl. 140).
* čl. 57: 'Opći uvjeti koje moraju ispunjavati kandidati za policijskog službenika su: … b) životna dob između 18 i 27 godina za početni čin policajca; c)
  životna dob do 35 godina za početni čin mlađeg inspektora; … f) da protiv njega nije pokrenut kazneni postupak ili potvrđena optužnica; g) da mu nije
  izrečena pravomoćna kazna zatvora za kazneno djelo; …'
* čl. 64, 65 st. 1: candidates are 'podvrgnuti sigurnosnim provjerama sukladno Zakonu o zaštiti tajnih podataka', and those with an obstacle
  'isključuju se iz daljnje procedure'.

**The security obstacle.** Čl. 64 and 65 shut out a candidate with an obstacle. Under the state Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b
a sentence of three months or more is an obstacle. `conflict` therefore rests on a person sentenced to two months, who has none; the case of six years stands
only on the reading that the obstacle is the same conviction under another name (`conflict_long_sentence`; BIH-2179 gives both readings).
-/

namespace BihLaw.Findings.Bih2188

open BihLaw Bih1792 Bih2179

def cantonalSource : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o policijskim službenicima Županije Posavske",
    gazette := "Narodne novine Županije Posavske 17/25",
    article := "čl. 57 tač. g" }

/-- Posavina čl. 57 tač. g (quoted above). Conditions: a candidate for police officer; a final prison sentence. No exception, also not for traffic offences. -/
def cl57 : Norm Candidate Decision := prisonBar cantonalSource 20251228 []

/-- The witness in words: a person sentenced to two months of prison for light bodily injury served them eleven years ago and was fined for another
offence two years later, so the conviction was not deleted. Now 33, with a degree, they apply for the rank of junior inspector. They have no
security obstacle (two months are less than three). čl. 57 tač. g bars them; under KZ čl. 119 st. 2
every ban from the conviction ended a year ago, and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (permission taken noObstacle) cl57 :=
  genuine_short_sentence true "Posavski" rfl (by simp)

/-- The same if the bar is no legal consequence but a mere condition of the post. -/
theorem conflict_if_not_consequence : GenuineConflict (permission ⟨false, true⟩ noObstacle) cl57 :=
  genuine_short_sentence false "Posavski" rfl (by simp)

/-- Six years of prison, remitted eleven years ago: a conflict if the security obstacle is the same conviction under another name. -/
theorem conflict_long_sentence : GenuineConflict (permission taken noMore) cl57 :=
  genuine_long_sentence true "Posavski" rfl (by simp)

end BihLaw.Findings.Bih2188
