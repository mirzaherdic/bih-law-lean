import BihLaw.Findings.Bih1792

/-!
# BIH-1799: a police officer fined or given a suspended sentence for a criminal offence may not become director of the police administration (TK Zakon o unutarnjim poslovima čl. 33 tač. e) vs no legal consequence, a ban on a function in a body of authority included, can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 2 tač. a)

Formalized in MH-1308, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117,
118, 119, 120, 121 and 125, quoted there), the situation type, the general theorems, the three common questions (legal consequence, deletion, reach of
the general part), the priority question and the readings not taken.

**The cantonal law.** Zakon o unutarnjim poslovima Tuzlanskog kantona, Službene novine Tuzlanskog kantona 4/10 (12. 4. 2010), in force on the eighth day after
publication, 20. 4. 2010; čl. 33 tač. d as amended by 2/12 čl. 1, the name of the post by 11/18 čl. 1 (printed in Cyrillic).
* čl. 33: 'Za radno mjesto директора Управе полиције, kandidat mora ispunjavati sljedeće uvjete: … d) da ima čin glavnog inspektora e) da mu nije
  pravomoćnom presudom izrečena krivično pravna sankcija; …' Tač. i, j and k speak of the police body 'gdje je zaposlen u vrijeme prijavljivanja na
  konkurs': the candidate is a serving officer.
* TK Zakon o policijskim službenicima čl. 130 st. 1 tač. i: service ends when a final sentence of more than three months of prison is imposed; čl. 52
  tač. f lets no one in who was sentenced to prison, traffic offences aside.

**The witness is an officer who was fined.** An officer sentenced to more than three months loses the service, so the case of BIH-1792 (more than five years
of prison, the ten years over) does not arise here, as in BIH-1794. The conflict is with KZ čl. 117 st. 2 alone. It rests on the bar being a legal
consequence (KZ čl. 118 st. 2 tač. a: 'zabrana vršenja određenih poslova ili funkcija u organima vlasti …').
Tač. e speaks of a sanction, not of a conviction: it covers a court admonition, but not a remitted punishment, where no sanction is imposed.
-/

namespace BihLaw.Findings.Bih1799

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o unutarnjim poslovima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 4/10, 5/11, 14/11, 2/12, 8/13, 10/14, 9/15, 13/16, 14/17, 11/18, 14/18", article := article }

/-- 'izrečena krivično pravna sankcija' (čl. 33 tač. e): any sanction; none is imposed on a person whose punishment was remitted. -/
def Sanctioned (s : Sanction) : Prop := s ≠ .remitted

/-- TK čl. 33 tač. e (quoted above). Conditions: director of the police administration; a criminal sanction imposed by a final judgment. -/
def cantonal : Norm Case Decision := bar (cantonalSource "čl. 33 tač. e") 20100420 [.policeHead] Sanctioned

/-- The witness in words: a chief inspector fined for a criminal offence paid the fine a year ago, stayed in service and meets every other condition of
čl. 33. The conviction is deleted only after three years, so čl. 33 tač. e bars them from the post of director; under KZ čl. 117 st. 2 no legal
consequence, a ban on a function in a body of authority among them (čl. 118 st. 2 tač. a), can follow a fine. -/
theorem conflict : GenuineConflict noConsequence cantonal :=
  genuine_after_fine "Tuzlanski" rfl .policeHead (by decide) (by simp [Sanctioned])


end BihLaw.Findings.Bih1799
