import BihLaw.Findings.Bih2179

/-!
# BIH-2213: a person once sentenced to prison may not become a police officer in Zeničko-dobojski kanton, without a limit of time (Zakon o policijskim službenicima čl. 46 tač. h) vs bars from a conviction last at most ten years after the punishment (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1)

Formalized in MH-1602, with the shared models of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, the three common questions, the priority
question) and BIH-2179 (`BihLaw/Findings/Bih2179.lean`: the candidate, the age limits, the security obstacle, the shape of the bar, the two witnesses).

**The cantonal law.** Zakon o policijskim službenicima Zeničko-dobojskog kantona, Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst (28. 8. 2014),
2/18, 1/25, 16/25. The original, 8/06, was not read; `prisonBar` gets the day of the consolidated text. The date decides nothing between two legal orders.
* čl. 46: 'Kandidat za policijskog službenika mora ispunjavati sljedeće opće uslove: … b) životna dob između 18 i 27 godina za početni čin policajac i do 35
  godina za početni čin mlađi inspektor računajući do isteka roka za podnošenje prijava na javni konkurs; … f) da nema bezbjednosnih smetnji u skladu sa
  Zakonom o zaštiti tajnih podataka …; g) da protiv njega nije pokrenut krivični postupak; h) da mu nije izrečena pravomoćna kazna zatvora za krivično
  djelo; …'

**The security obstacle.** Tač. f shuts out a candidate with an obstacle. Under the state Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b a sentence of three
months or more is an obstacle. `conflict` therefore rests on a person sentenced to two months, who has none; the case of six years stands only on the
reading that the obstacle is the same conviction under another name (`conflict_long_sentence`; BIH-2179 gives both readings).
-/

namespace BihLaw.Findings.Bih2213

open BihLaw Bih1792 Bih2179

def cantonalSource : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o policijskim službenicima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25", article := "čl. 46 tač. h" }

/-- ZDK čl. 46 tač. h (quoted above). Conditions: a candidate for police officer; a final prison sentence. No exception, also not for traffic offences. -/
def cl46 : Norm Candidate Decision := prisonBar cantonalSource 20140828 []

/-- The witness in words: a person sentenced to two months of prison for light bodily injury served them eleven years ago and was fined for another offence two
years later, so the conviction was not deleted. Now 33, with a degree, they apply for the rank of junior inspector. They have no security obstacle (two
months are less than three). Čl. 46 tač. h bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago, and čl. 121 st. 1 lets them
acquire every right. -/
theorem conflict : GenuineConflict (permission taken noObstacle) cl46 :=
  genuine_short_sentence true "Zeničko-dobojski" rfl (by simp)

/-- The same if the bar is no legal consequence but a mere condition of the post. -/
theorem conflict_if_not_consequence : GenuineConflict (permission ⟨false, true⟩ noObstacle) cl46 :=
  genuine_short_sentence false "Zeničko-dobojski" rfl (by simp)

/-- Six years of prison, remitted eleven years ago: a conflict if the security obstacle of tač. f is the same conviction under another name. -/
theorem conflict_long_sentence : GenuineConflict (permission taken noMore) cl46 :=
  genuine_long_sentence true "Zeničko-dobojski" rfl (by simp)

end BihLaw.Findings.Bih2213
