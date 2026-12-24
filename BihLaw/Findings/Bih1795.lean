import BihLaw.Findings.Bih1792

/-!
# BIH-1795: a convicted person may not be a member of the independent board or police commissioner, without a limit of time (BPK Zakon o unutrašnjim poslovima čl. 26 tač. f, čl. 35 tač. e) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1307, with BIH-1792, whose module holds the federal norms (Krivični zakon čl. 117, 118, 119, 120, 121 and 125, quoted there), the
situation type, the general theorems, the three common questions (legal consequence, deletion, reach of the general part), the priority question
and the readings not taken.

**The cantonal law.** Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde, Službene novine Bosansko-podrinjskog kantona Goražde 6/15
(25. 6. 2015), in force on the eighth day after publication, 3. 7. 2015.
* čl. 26, on members of the independent board: '… f) nije osuđivano za krivično djelo, …' The board is a body of the cantonal Assembly (čl. 24
  st. 2).
* čl. 35: 'Kandidat za policijskog komesara može biti lice koje ispunjava sljedeće uvjete: … d) da ima čin glavnog inspektora ili viši čin, e) da mu
  nije pravomoćnom presudom izrečena krivičnopravna sankcija, …'
Čl. 35 tač. e speaks of a sanction, not of a conviction: it covers a court admonition, but not a remitted punishment, where no sanction is imposed. A
candidate for commissioner holds a police rank, so the practical case there is the officer who was fined.
-/

namespace BihLaw.Findings.Bih1795

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Zakon o unutrašnjim poslovima Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 6/15", article := article }

/-- 'izrečena krivičnopravna sankcija' (čl. 35 tač. e): any sanction; none is imposed on a person whose punishment was remitted. -/
def Sanctioned (s : Sanction) : Prop := s ≠ .remitted

/-- BPK čl. 26 tač. f (quoted above). Conditions: member of the independent board; convicted of a criminal offence. -/
def cl26 : Norm Case Decision := bar (cantonalSource "čl. 26 tač. f") 20150703 [.independentBoard] Convicted

/-- BPK čl. 35 tač. e (quoted above). Conditions: police commissioner; a criminal sanction imposed by a final judgment. -/
def cl35 : Norm Case Decision := bar (cantonalSource "čl. 35 tač. e") 20150703 [.policeHead] Sanctioned

/-- The witness in words: a lawyer sentenced to six years of prison served the sentence eleven years ago, has no later conviction and meets every
other condition of čl. 26. The conviction is not yet deleted, so čl. 26 tač. f bars them; under KZ čl. 119 st. 2 every ban from the conviction
ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cl26 :=
  genuine_after_prison "Bosansko-podrinjski" rfl .independentBoard (by decide) (by simp [Convicted])

/-- The commoner case: a person fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict noConsequence cl26 :=
  genuine_after_fine "Bosansko-podrinjski" rfl .independentBoard (by decide) (by simp [Convicted])

/-- A chief inspector fined for a criminal offence a year ago is a candidate for police commissioner: čl. 35 tač. e bars them, KZ čl. 117 st. 2 lets
no legal consequence follow a fine. -/
theorem conflict_commissioner : GenuineConflict noConsequence cl35 :=
  genuine_after_fine "Bosansko-podrinjski" rfl .policeHead (by decide) (by simp [Sanctioned])


end BihLaw.Findings.Bih1795
