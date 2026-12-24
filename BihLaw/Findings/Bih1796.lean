import BihLaw.Findings.Bih1792

/-!
# BIH-1796: a convicted person may not be a member of the independent board, police director or member of the complaints office, without a limit of time (ŽP Zakon o unutarnjim poslovima čl. 28 tač. g, čl. 36 tač. e, čl. 57 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1307, with BIH-1792, whose module holds the federal norms (Krivični zakon čl. 117, 118, 119, 120, 121 and 125, quoted there), the
situation type, the general theorems, the three common questions (legal consequence, deletion, reach of the general part), the priority question
and the readings not taken.

**The cantonal law.** Zakon o unutarnjim poslovima Županije Posavske, Narodne novine Županije Posavske 14/21 (5. 10. 2021), in force on the eighth day
after publication, 13. 10. 2021.
* čl. 28: 'Član Neovisnog odbora može biti svaka osoba: … g) koja nije osuđivana za kazneno djelo; …' The board is a body of the Assembly (čl. 26
  st. 3).
* čl. 36: 'Za radno mjesto ravnatelja policijekandidat mora ispunjavati sljedeće uvjete: … d) da ima najmanje tri godine radnog iskustva u činu
  glavnog inspektora ili višem činu; e) da nije osuđivan za kazneno djelo; …'
* čl. 57: 'Član Ureda mora ispunjavati sljedeće uvjete: … f) da nije osuđivan za kazneno djelo; …' Two of the three members represent the
  citizens (čl. 56 st. 2).
A candidate for director holds a police rank, so the practical case there is the officer who was fined.
-/

namespace BihLaw.Findings.Bih1796

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o unutarnjim poslovima Županije Posavske",
    gazette := "Narodne novine Županije Posavske 14/21", article := article }

/-- ŽP čl. 28 tač. g (quoted above). Conditions: member of the independent board; convicted of a criminal offence. -/
def cl28 : Norm Case Decision := bar (cantonalSource "čl. 28 tač. g") 20211013 [.independentBoard] Convicted

/-- ŽP čl. 36 tač. e (quoted above). Conditions: police director; convicted of a criminal offence. -/
def cl36 : Norm Case Decision := bar (cantonalSource "čl. 36 tač. e") 20211013 [.policeHead] Convicted

/-- ŽP čl. 57 tač. f (quoted above). Conditions: member of the office for complaints; convicted of a criminal offence. -/
def cl57 : Norm Case Decision := bar (cantonalSource "čl. 57 tač. f") 20211013 [.complaintsOffice] Convicted

/-- The witness in words: a lawyer sentenced to six years of prison served the sentence eleven years ago, has no later conviction and meets every
other condition of čl. 28. The conviction is not yet deleted, so čl. 28 tač. g bars them; under KZ čl. 119 st. 2 every ban from the conviction
ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cl28 :=
  genuine_after_prison "Posavski" rfl .independentBoard (by decide) (by simp [Convicted])

/-- The same for a representative of the citizens in the office for complaints. -/
theorem conflict_complaints_office : GenuineConflict rehabilitation cl57 :=
  genuine_after_prison "Posavski" rfl .complaintsOffice (by decide) (by simp [Convicted])

/-- The commoner case: a person fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict noConsequence cl28 :=
  genuine_after_fine "Posavski" rfl .independentBoard (by decide) (by simp [Convicted])

/-- A chief inspector fined for a criminal offence a year ago is a candidate for police director. -/
theorem conflict_director : GenuineConflict noConsequence cl36 :=
  genuine_after_fine "Posavski" rfl .policeHead (by decide) (by simp [Convicted])


end BihLaw.Findings.Bih1796
