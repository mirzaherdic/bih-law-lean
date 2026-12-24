import BihLaw.Findings.Bih1792

/-!
# BIH-1794: a police officer fined or given a suspended sentence for a criminal offence may not be promoted (K10 Zakon o policijskim službenicima čl. 86 st. 2 tač. h) vs no legal consequence, a ban on promotion included, can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 2 tač. b)

Formalized in MH-1307, with BIH-1792, whose module holds the federal norms (Krivični zakon čl. 117, 118, 119, 120, 121 and 125, quoted there), the
situation type, the general theorems, the three common questions (legal consequence, deletion, reach of the general part), the priority question
and the readings not taken.

**The cantonal law.** Zakon o policijskim službenicima Kantona 10, Narodne novine Hercegbosanske županije 11/23 (22. 12. 2023), in force on the
eighth day after publication, 30. 12. 2023.
* čl. 86 st. 1 tač. c: promotion needs the recommendation of the promotion commission. St. 2: 'Prije davanja preporuke … povjerenstvo za
  promicanje utvrđuje da policijski službenik ispunjava sve sljedeće kriterije: … h) da mu nije izrečena pravomoćna osuđujuća presuda za kazneno
  djelo.'
* čl. 124 st. 1 tač. i: service ends when a final sentence of six months of prison or more is imposed.

**The witness is an officer who was fined.** An officer sentenced to six months or more loses the service (čl. 124), and čl. 58 st. 1 tač. f lets no
convicted person in, so the case of BIH-1792 (more than five years of prison, the ten years over) does not arise here. The conflict is with KZ
čl. 117 st. 2 alone. It rests on the bar being a legal consequence, which KZ čl. 118 st. 2 tač. b answers by name: 'zabrana sticanja određenih
zvanja, poziva ili zanimanja ili unapređenja u službi'.
-/

namespace BihLaw.Findings.Bih1794

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o policijskim službenicima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23", article := article }

/-- K10 čl. 86 st. 2 tač. h (quoted above). Conditions: promotion of a police officer; a final judgment of conviction for a criminal offence. -/
def cantonal : Norm Case Decision := bar (cantonalSource "čl. 86 st. 2 tač. h") 20231230 [.policePromotion] Convicted

/-- The witness in words: a police officer fined for a criminal offence paid the fine a year ago, stayed in service and meets every other
criterion of čl. 86. The conviction is deleted only after three years, so čl. 86 st. 2 tač. h bars the promotion; under KZ čl. 117 st. 2 no legal
consequence, a ban on promotion among them (čl. 118 st. 2 tač. b), can follow a fine. -/
theorem conflict : GenuineConflict noConsequence cantonal :=
  genuine_after_fine "10" rfl .policePromotion (by decide) (by simp [Convicted])


end BihLaw.Findings.Bih1794
