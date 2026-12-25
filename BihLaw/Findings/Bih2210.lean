import BihLaw.Findings.Bih2184

/-!
# BIH-2210: an officer fined or given a suspended sentence for an intentional offence, once punished for a graver breach of duty, may not become police commissioner (ŽZH Zakon o unutarnjim poslovima čl. 24 st. 3) vs no legal consequence of a conviction, a ban on a function in a body of authority included, can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 2 tač. a)

Formalized in MH-1603, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117–121 and
125, quoted there), the situation type, the three common questions (legal consequence, deletion, reach of the general part), the priority question and the
readings not taken. The candidate
for commissioner, the shape of the bar, its general theorems and the reading of the two joined conditions are in `BihLaw/Findings/Bih2184.lean`.

**The cantonal law.** Zakon o unutarnjim poslovima, Narodne novine Županije Zapadnohercegovačke 12/03 (31. 12. 2003) with its amendments to 15/21 (applied in `corpus/`), in force on the
eighth day after publication (čl. 42), 8. 1. 2004. Čl. 24 was čl. 27 until 16/08 renumbered it; its st. 3 was not amended.
* čl. 24 st. 3: 'Osobe kojima je izrečena pravomoćna presuda za kaznena djela s nakanom ili za zlouporabu položaja kako je to utvrđeno Kaznenim zakonom i Zakonom o
  kaznenom postupku i protiv kojih su ikada izrečene disciplinske mjere za teže povrede službene dužnosti, ne mogu biti imenovane na to mjesto.' ('S nakanom' is
  read as 'with intent', KZ čl. 35 and 37.)
* čl. 24 st. 4: the candidate has at least ten years of police experience and four in leading posts.
* Still in force: ŽZH Zakon o policijskim službenicima čl. 137 ends earlier provisions on 'pitanja propisana ovim Zakonom', but its čl. 60 leaves the procedure and
  the body that select and appoint the commissioner to the law on the police body, which is this one.

**The witness is an officer who was fined.** ŽZH Zakon o policijskim službenicima čl. 122 ends the service at a final sentence of six months of prison (tač. g; čl. 112 st. 10 makes the dismissal obligatory); a
fine for light bodily injury (KZ čl. 173 st. 1) does not, nor does a disciplinary fine for a graver breach of duty (čl. 112 st. 2 tač. a). Čl. 24 st. 4 asks for police
experience and not in so many words for a serving officer; a former officer who served a long sentence is left aside, and only the case after a fine is claimed.
-/

namespace BihLaw.Findings.Bih2210

open BihLaw Bih1792 Bih2184

/-- ŽZH čl. 24 st. 3 (quoted above). Conditions: police commissioner; a conviction, not deleted, for an intentional offence or the abuse of office; a disciplinary
measure ever imposed for a graver breach of duty. -/
def cantonal : Norm Candidate Decision :=
  commissionerBar
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o unutarnjim poslovima",
      gazette := "Narodne novine Županije Zapadnohercegovačke 12/03, 1/04 (ispravka), 16/08, 14/16, 15/21", article := "čl. 24 st. 3" } 20040108

/-- The witness in words: a police officer with ten years of experience, fined for light bodily injury, paid the fine a year ago and was once punished for a graver breach of
duty by a deduction from the salary; they stayed in service and meet every other condition. The conviction is deleted only after three years, so čl. 24 st. 3 bars them;
under KZ čl. 117 st. 2 no legal consequence can follow a fine. -/
theorem conflict : GenuineConflict federal cantonal :=
  commissioner_genuine "Zapadnohercegovački" rfl

end BihLaw.Findings.Bih2210
