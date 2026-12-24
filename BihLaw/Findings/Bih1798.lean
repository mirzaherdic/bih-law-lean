import BihLaw.Findings.Bih1792

/-!
# BIH-1798: a convicted person may not be a member of the independent board, police commissioner or member of the public complaints board, without a limit of time (KS Zakon o unutrašnjim poslovima čl. 27 tač. f, čl. 35 tač. e, čl. 64 st. 4 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1308, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the situation type, the general theorems, the three common questions (legal consequence, deletion, reach of
the general part), the priority question and the readings not taken.

**The cantonal law.** Zakon o unutrašnjim poslovima Kantona Sarajevo, Službene novine Kantona Sarajevo 1/16 (7. 1. 2016), in force on the eighth day after
publication, 15. 1. 2016; čl. 27 as replaced by 26/19 čl. 6, čl. 64 st. 4 inserted by 26/19 čl. 19 (in force 5. 7. 2019), its points relettered by 31/19 čl. 2.
* čl. 27: 'Član Nezavisnog odbora može biti svako lice koje: … f) nije osuđivano za krivično djelo, …' The board is a body of the cantonal
  Assembly (čl. 25 st. 3).
* čl. 35: 'Za radno mjesto policijskog komesara kandidat mora ispunjavati sljedeće uslove: … d) da ima čin glavnog inspektora; e) da mu nije
  pravomoćnom presudom izrečena krivično pravna sankcija; …'
* čl. 64 st. 4: 'Član Odbora za žalbe javnosti može biti svako lice koje: … f) nije osuđivano za krivično djelo, …' Its five members represent the
  citizens (st. 1).
Čl. 35 tač. e speaks of a sanction, not of a conviction: it covers a court admonition, but not a remitted punishment, where no sanction is imposed. A
candidate for commissioner holds a police rank, so the practical case there is the officer who was fined: six months of prison end the service (KS Zakon
o policijskim službenicima, 38/18, čl. 118 tač. i).
-/

namespace BihLaw.Findings.Bih1798

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o unutrašnjim poslovima Kantona Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 1/16, 26/19, 31/19, 39/20, 18/26", article := article }

/-- 'izrečena krivično pravna sankcija' (čl. 35 tač. e): any sanction; none is imposed on a person whose punishment was remitted. -/
def Sanctioned (s : Sanction) : Prop := s ≠ .remitted

/-- KS čl. 27 tač. f (quoted above). Conditions: member of the independent board; convicted of a criminal offence. -/
def cl27 : Norm Case Decision := bar (cantonalSource "čl. 27 tač. f") 20160115 [.independentBoard] Convicted

/-- KS čl. 35 tač. e (quoted above). Conditions: police commissioner; a criminal sanction imposed by a final judgment. -/
def cl35 : Norm Case Decision := bar (cantonalSource "čl. 35 tač. e") 20160115 [.policeHead] Sanctioned

/-- KS čl. 64 st. 4 tač. f (quoted above). Conditions: member of the public complaints board; convicted of a criminal offence. -/
def cl64 : Norm Case Decision := bar (cantonalSource "čl. 64 st. 4 tač. f") 20160115 [.complaintsOffice] Convicted

/-- The witness in words: a lawyer sentenced to six years of prison served the sentence eleven years ago, has no later conviction and meets every
other condition of čl. 27. The conviction is not yet deleted, so čl. 27 tač. f bars them; under KZ čl. 119 st. 2 every ban from the conviction
ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict rehabilitation cl27 :=
  genuine_after_prison "Sarajevo" rfl .independentBoard (by decide) (by simp [Convicted])

/-- The same for a representative of the citizens in the public complaints board. -/
theorem conflict_complaints_board : GenuineConflict rehabilitation cl64 :=
  genuine_after_prison "Sarajevo" rfl .complaintsOffice (by decide) (by simp [Convicted])

/-- The commoner case: a person fined for a criminal offence paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict noConsequence cl27 :=
  genuine_after_fine "Sarajevo" rfl .independentBoard (by decide) (by simp [Convicted])

/-- The same after a fine for the public complaints board. -/
theorem conflict_complaints_board_after_fine : GenuineConflict noConsequence cl64 :=
  genuine_after_fine "Sarajevo" rfl .complaintsOffice (by decide) (by simp [Convicted])

/-- A chief inspector fined for a criminal offence a year ago is a candidate for police commissioner: čl. 35 tač. e bars them, KZ čl. 117 st. 2 lets
no legal consequence follow a fine. -/
theorem conflict_commissioner : GenuineConflict noConsequence cl35 :=
  genuine_after_fine "Sarajevo" rfl .policeHead (by decide) (by simp [Sanctioned])


end BihLaw.Findings.Bih1798
