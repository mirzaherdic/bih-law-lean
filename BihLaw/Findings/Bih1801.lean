import BihLaw.Findings.Bih1792

/-!
# BIH-1801: a convicted person may not be a member of the independent board or director of the police administration, without a limit of time (USK Zakon o unutrašnjim poslovima čl. 30 st. 1 tač. f, čl. 38 tač. e) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1308, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the situation type, the general theorems, the three common questions (legal consequence, deletion, reach of
the general part), the priority question and the readings not taken.

**The cantonal law.** Zakon o unutrašnjim poslovima Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 13/16 (1. 9. 2016), in force on the eighth day
after publication, 9. 9. 2016; čl. 38 amended by 8/24 čl. 5 and 17 (the rank and the name of the post, not tač. e).
* čl. 30 st. 1: 'Član Nezavisnog odbora može biti svako lice koje: … f) nije osuđivano za krivično djelo; …' The board is a body of the cantonal
  Assembly (čl. 28 st. 3).
* čl. 38: 'Za radno mjesto direktora Uprave policije kandidat mora ispunjavati sljedeće uvjete: … d) čin glavnog inspektora ili viši čin; e) da mu nije
  pravomoćnom presudom izrečena krivično pravna sankcija; …'
Čl. 38 tač. e speaks of a sanction, not of a conviction: it covers a court admonition, but not a remitted punishment, where no sanction is imposed. A
candidate for director holds a police rank, so the practical case there is the officer who was fined: three months of prison end the service (USK Zakon o
policijskim službenicima, 27/24, čl. 122 st. 1 tač. g).
-/

namespace BihLaw.Findings.Bih1801

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o unutrašnjim poslovima Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 13/16, 16/17, 8/24", article := article }

/-- 'izrečena krivično pravna sankcija' (čl. 38 tač. e): any sanction; none is imposed on a person whose punishment was remitted. -/
def Sanctioned (s : Sanction) : Prop := s ≠ .remitted

/-- USK čl. 30 st. 1 tač. f (quoted above). Conditions: member of the independent board; convicted of a criminal offence. -/
def cl30 : Norm Case Decision := bar (cantonalSource "čl. 30 st. 1 tač. f") 20160909 [.independentBoard] Convicted

/-- USK čl. 38 tač. e (quoted above). Conditions: director of the police administration; a criminal sanction imposed by a final judgment. -/
def cl38 : Norm Case Decision := bar (cantonalSource "čl. 38 tač. e") 20160909 [.policeHead] Sanctioned

/-- The witness in words: a lawyer sentenced to six years of prison served the sentence eleven years ago, has no later conviction and meets every
other condition of čl. 30. The conviction is not yet deleted, so čl. 30 st. 1 tač. f bars them; under KZ čl. 119 st. 2 every ban from the conviction
ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cl30 :=
  genuine_after_prison "Unsko-sanski" rfl .independentBoard (by decide) (by simp [Convicted])

/-- The commoner case: a person fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict noConsequence cl30 :=
  genuine_after_fine "Unsko-sanski" rfl .independentBoard (by decide) (by simp [Convicted])

/-- A chief inspector fined for a criminal offence a year ago is a candidate for director: čl. 38 tač. e bars them, KZ čl. 117 st. 2 lets no legal
consequence follow a fine. -/
theorem conflict_director : GenuineConflict noConsequence cl38 :=
  genuine_after_fine "Unsko-sanski" rfl .policeHead (by decide) (by simp [Sanctioned])


end BihLaw.Findings.Bih1801
