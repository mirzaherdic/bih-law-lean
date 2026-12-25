import BihLaw.Findings.Bih2184

/-!
# BIH-2196: an officer fined or given a suspended sentence for an intentional offence, once punished for a graver breach of duty, may not become police commissioner (SBK Zakon o unutarnjim poslovima čl. 19c st. 3) vs no legal consequence of a conviction, a ban on a function in a body of authority included, can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 2 tač. a)

Formalized in MH-1603, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`), whose module holds the federal norms (Krivični zakon čl. 117–121 and
125, quoted there), the situation type, the three common questions (legal consequence, deletion, reach of the general part), the priority question and the
readings not taken. The candidate
for commissioner, the shape of the bar, its general theorems and the reading of the two joined conditions are in `BihLaw/Findings/Bih2184.lean`.

**The cantonal law.** Zakon o unutarnjim poslovima Kantona Središnja Bosna, Službene novine Kantona Središnja Bosna 3/97 with its amendments to 4/05 (applied in `corpus/`). Čl. 19c
was written by the High Representative's Decision 192/02 (8/02, in force 20. 6. 2002), adopted by the Assembly in 10/02.
* čl. 19c st. 3: 'Osoba kojoj je izrečena pravomoćna presuda za kaznena djela s umišljajem ili za zlouporabu položaja, kako je to utvrđeno Kaznenim zakonom i
  Zakonom o kaznenom postupku, i protiv koje su ikada izrečene stegovne kazne za teže povrede službene dužnosti, ne može biti imenovana na to mjesto.'
* čl. 19c st. 4: the candidate has at least the rank of chief inspector, held for three years, so is a police officer.
* Still in force: SBK Zakon o policijskim službenicima (12/06) čl. 137 st. 1 ends earlier provisions on 'pitanja propisana ovim zakonom', but its čl. 60 leaves
  the procedure and the body that select and appoint the commissioner to the law on the police body, which is this one, and it has no rule of its own on the
  convictions of a candidate for commissioner.

**The witness is an officer who was fined.** SBK Zakon o policijskim službenicima čl. 122 st. 1 tač. i ends the service at a final sentence of six months of prison; a fine for light bodily injury (KZ čl. 173
st. 1) does not, nor does a disciplinary fine for a graver breach of duty (čl. 112 st. 2 tač. a). So the ten years of KZ čl. 119 st. 2 do not matter here.
-/

namespace BihLaw.Findings.Bih2196

open BihLaw Bih1792 Bih2184

/-- SBK čl. 19c st. 3 (quoted above). Conditions: police commissioner; a conviction, not deleted, for an intentional offence or the abuse of office; a disciplinary
punishment ever imposed for a graver breach of duty. -/
def cantonal : Norm Candidate Decision :=
  commissionerBar
    { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
      gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05", article := "čl. 19c st. 3" } 20020620

/-- The witness in words: a chief inspector fined for light bodily injury paid the fine a year ago and was once punished for a graver breach of duty by a deduction from the
salary; they stayed in service and meet every other condition. The conviction is deleted only after three years, so čl. 19c st. 3 bars them; under KZ čl. 117 st. 2 no
legal consequence can follow a fine. -/
theorem conflict : GenuineConflict federal cantonal :=
  commissioner_genuine "Srednjobosanski" rfl

end BihLaw.Findings.Bih2196
