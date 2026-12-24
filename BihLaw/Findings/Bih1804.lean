import BihLaw.Findings.Bih1792

/-!
# BIH-1804: a convicted person may not be a member of the independent board, police commissioner or member of the Office for complaints, without a limit of time (ZDK Zakon o unutrašnjim poslovima čl. 26 tač. f, čl. 33 tač. e, čl. 56 st. 1 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1309, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the situation type, the general theorems, the three common questions (legal consequence, deletion, reach of
the general part), the priority question and the readings not taken.

**The cantonal law.** Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona, Službene novine Zeničko-dobojskog kantona 13/18 (27. 9. 2018), in force on
the eighth day after publication, 5. 10. 2018, applied from 1. 1. 2019 (čl. 90); amended by 6/19, 22/19, 21/20, 10/21 and 8/23, none of which changed
the three points (applied in `corpus/`; no official consolidation).
* čl. 26: 'Član Nezavisnog odbora mora ispunjavati sljedeće uslove: … f) da nije osuđivan za krivično djelo; …' The board is a body of the cantonal
  Assembly (čl. 24 st. 1).
* čl. 33: 'Kandidat za policijskog komesara mora ispunjavati sljedeće uslove: … d) da ima čin glavnog inspektora i najmanje tri godine radnog iskustva u tom
  činu; e) da nije pravosnažno osuđivan za krivično djelo; …'
* čl. 56 st. 1: 'Član Ureda mora ispunjavati sljedeće uslove: … f) da nije osuđivan za krivično djelo; …' The chair and three of the four members are
  citizens (čl. 55 st. 1, 2).
All three are functions in a body of authority (KZ čl. 118 st. 2 tač. a). A candidate for commissioner holds a police rank, so the practical case there is
the officer who was fined: six months of prison end the service (ZDK Zakon o policijskim službenicima čl. 122 st. 2 tač. g).
-/

namespace BihLaw.Findings.Bih1804

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law, act := "Zakon o unutrašnjim poslovima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 13/18, 6/19, 22/19, 21/20, 10/21, 8/23", article := article }

/-- ZDK čl. 26 tač. f (quoted above). Conditions: member of the independent board; convicted of a criminal offence. -/
def cl26 : Norm Case Decision := bar (cantonalSource "čl. 26 tač. f") 20181005 [.independentBoard] Convicted

/-- ZDK čl. 33 tač. e (quoted above). Conditions: police commissioner; convicted of a criminal offence by a final judgment. -/
def cl33 : Norm Case Decision := bar (cantonalSource "čl. 33 tač. e") 20181005 [.policeHead] Convicted

/-- ZDK čl. 56 st. 1 tač. f (quoted above). Conditions: member of the Office for complaints; convicted of a criminal offence. -/
def cl56 : Norm Case Decision := bar (cantonalSource "čl. 56 st. 1 tač. f") 20181005 [.complaintsOffice] Convicted

/-- The witness in words: a lawyer sentenced to six years of prison served the sentence eleven years ago, has no later conviction and meets every other
condition of čl. 26. The conviction is not yet deleted, so čl. 26 tač. f bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year
ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cl26 :=
  genuine_after_prison "Zeničko-dobojski" rfl .independentBoard (by decide) (by simp [Convicted])

/-- The same for a member of the Office from among the citizens. -/
theorem conflict_complaints_office : GenuineConflict rehabilitation cl56 :=
  genuine_after_prison "Zeničko-dobojski" rfl .complaintsOffice (by decide) (by simp [Convicted])

/-- The commoner case: a person fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict noConsequence cl26 :=
  genuine_after_fine "Zeničko-dobojski" rfl .independentBoard (by decide) (by simp [Convicted])

/-- The same for a member of the Office. -/
theorem conflict_complaints_office_after_fine : GenuineConflict noConsequence cl56 :=
  genuine_after_fine "Zeničko-dobojski" rfl .complaintsOffice (by decide) (by simp [Convicted])

/-- A chief inspector fined for a criminal offence a year ago is a candidate for police commissioner. -/
theorem conflict_commissioner : GenuineConflict noConsequence cl33 :=
  genuine_after_fine "Zeničko-dobojski" rfl .policeHead (by decide) (by simp [Convicted])

end BihLaw.Findings.Bih1804
