import BihLaw.Findings.Bih2179

/-!
# BIH-2191: a person once sentenced to prison may not become a police officer, without a limit of time (KS, Zakon o policijskim službenicima čl. 52 st. 1 tač. f) vs bars from a conviction last at most ten years after the punishment (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1)

Formalized in MH-1601, with the shared models of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, the three common questions, the priority
question) and BIH-2179 (`BihLaw/Findings/Bih2179.lean`: the candidate, the age limits, the security obstacle, the shape of the bar, the two witnesses).

**The cantonal law.** Zakon o policijskim službenicima Kantona Sarajevo, Službene novine Kantona Sarajevo 38/18 (13. 9. 2018), 26/19, 39/20, 18/26, in force on
the eighth day after publication, 21. 9. 2018 (čl. 134).
* čl. 52 st. 1: 'Da bi lice bilo kandidat za kadeta, mora ispunjavati sljedeće opšte uslove: … b) životna dob između 18 i 27 godina života za početni čin
  policajac i do 35 godina života za početni čin mlađi inspektor; … f) da protiv njega nije pokrenut krivični postupak i da nije izrečena pravosnažna kazna
  zatvora za krivično djelo, osim za krivična djela protiv bezbjednosti saobraćaja, u skladu sa krivičnim zakonodavstvom; …'
* čl. 53 tač. a: 'da nema sigurnosnih smetnji shodno utvrđenom stepenu tajnosti za radno mjesto u skladu sa Zakonom o zaštiti tajnih podataka'; čl. 61: the
  candidates undergo the check, and one with an obstacle 'isključuje se iz dalje procedure'.

**The security obstacle.** Čl. 53 tač. a and čl. 61 shut out a candidate with an obstacle. Under the state Zakon o zaštiti tajnih podataka čl. 59 st. 1 tač. b
a sentence of three months or more is an obstacle. `conflict` therefore rests on a person sentenced to two months, who has none; the case of six years stands
only on the reading that the obstacle is the same conviction under another name (`conflict_long_sentence`; BIH-2179 gives both readings).
-/

namespace BihLaw.Findings.Bih2191

open BihLaw Bih1792 Bih2179

def cantonalSource : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o policijskim službenicima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 38/18, 26/19, 39/20, 18/26",
    article := "čl. 52 st. 1 tač. f" }

/-- KS čl. 52 st. 1 tač. f (quoted above). Conditions: a candidate for cadet, the way into the police; a final prison sentence. Exception: traffic offences. -/
def cl52 : Norm Candidate Decision := prisonBar cantonalSource 20180921 [traffic cantonalSource]

/-- The witness in words: a person sentenced to two months of prison for light bodily injury served them eleven years ago and was fined for another
offence two years later, so the conviction was not deleted. Now 33, with a degree, they apply for the rank of junior inspector. They have no
security obstacle (two months are less than three). čl. 52 st. 1 tač. f bars them; under KZ čl. 119 st. 2
every ban from the conviction ended a year ago, and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (permission taken noObstacle) cl52 :=
  genuine_short_sentence true "Sarajevo" rfl (by simp [traffic, shortSentence])

/-- The same if the bar is no legal consequence but a mere condition of the post. -/
theorem conflict_if_not_consequence : GenuineConflict (permission ⟨false, true⟩ noObstacle) cl52 :=
  genuine_short_sentence false "Sarajevo" rfl (by simp [traffic, shortSentence])

/-- Six years of prison, remitted eleven years ago: a conflict if the security obstacle is the same conviction under another name. -/
theorem conflict_long_sentence : GenuineConflict (permission taken noMore) cl52 :=
  genuine_long_sentence true "Sarajevo" rfl (by simp [traffic, longSentence])

end BihLaw.Findings.Bih2191
