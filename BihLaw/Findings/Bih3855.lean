import BihLaw.Findings.Bih3854

/-!
# BIH-3855: Holding people found at a crime scene for up to six hours so that they give statements (RS Zakon o krivičnom postupku čl. 228 st. 1) vs the closed list of grounds for depriving a person of liberty (European Convention čl. 5 st. 1)

Formalized in MH-2588, on the model of BIH-3369. The situation, the norm of the Convention, its two open terms ('lišen slobode', and whether the officer's right to hold is itself a duty of the person under point b) and the controls are in
`BihLaw/Findings/Bih3854.lean`.

**The criminal procedure law of Republika Srpska** ("ZKP"):
* čl. 228 st. 1: 'Овлашћено службено лице има право да лица затечена на мјесту извршења кривичног дјела задржи ради прикупљања обавјештења ако та лица могу дати обавјештења важна за кривични поступак и о томе је дужно да обавијести тужиоца.
  Задржавање тих лица на мјесту извршења кривичног дјела не може трајати дуже од шест часова.'
* čl. 227 st. 2: 'Лице не мора дати никакву изјаву или одговарати на питања која му овлашћено службено лице поставља, осим давања личних података'.
* čl. 146 st. 2, 5 and 7: only the prosecutor or the court summons a witness, and only a witness so summoned must come and testify.

**The Convention** (Bosnian translation of the Council of Europe), čl. 5 st. 1: 'Niko ne smije biti lišen slobode izuzev u niže navedenim slučajevima i u skladu sa zakonom propisanim postupkom', then points a to f. Point a: 'zakonitog lišenja slobode po
presudi nadležnog suda'. Point b: 'zakonitog hapšenja ili lišenja slobode zbog nepovinovanja zakonitom nalogu suda ili u cilju osiguranja izvršenja bilo koje obaveze propisane zakonom'.

**Priority.** Constitution of BiH čl. II st. 2: the rights of the Convention 'se direktno primjenjuju u Bosni i Hercegovini. Ovi akti imaju prioritet nad svim ostalim zakonima' (`outranks`). So the Convention is applied (`convention_prevails`); that names the
norm to apply and does not cure the law. Between two legal orders neither *lex posterior* nor *lex specialis* applies; the law is given no date.

**Difference from the other laws.** The holding serves 'прикупљања обавјештења' (information), where the parallel laws have 'prikupljanja izjava' (statements). A statement is how a person gives information (čl. 227 st. 2, 3), so `forStatements` stands for both.
-/

namespace BihLaw.Findings.Bih3855

open BihLaw Bih3854

def zkpSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о кривичном поступку Републике Српске",
    gazette := "Službeni glasnik Republike Srpske 53/12, 91/17, 66/18, 15/21", article }

/-- ZKP čl. 228 st. 1 (quoted above). -/
def mayHold : Norm Holding Holds := Bih3854.mayHold (zkpSource "čl. 228 st. 1") 0

/-- The witness in words: a passer-by saw a robbery. Nobody suspects them, and they have given their name. The officer keeps them at the scene for five hours, not free to leave, until somebody has time to take statements. ZKP čl. 228 st. 1 allows it;
the passer-by owes the police no statement, so, unless staying is itself such a duty, no point of the Convention's list covers it and the Convention forbids it. -/
theorem conflict (h : Determined [deprived] witness) (hb : ¬ stayingIsDuty.Holds witness) : GenuineConflict mayHold liberty :=
  ⟨witness, collision _ _ h hb, unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The Convention is the norm to apply in the witness situation. -/
theorem convention_prevails (h : Determined [deprived] witness) (hb : ¬ stayingIsDuty.Holds witness) : Prevails liberty mayHold witness := by
  refine ⟨liberty_applies h hb, (collision _ _ h hb).1, ⟨.superior, Or.inr (Or.inr (fun h => Rank.noConfusion h)), fun h => h⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact Jurisdiction.noConfusion h.1
  | posterior => exact Jurisdiction.noConfusion h.1
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact Jurisdiction.noConfusion h.1
    · exact Jurisdiction.noConfusion h.1
    · exact h

end BihLaw.Findings.Bih3855
