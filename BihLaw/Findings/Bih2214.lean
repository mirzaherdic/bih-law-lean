import BihLaw.Findings.Bih2183

/-!
# BIH-2214: a convicted person may not become a police officer in Kanton 10, without a limit of time (Zakon o policijskim službenicima čl. 58 st. 1 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1602, with the shared models of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, the common questions, the priority question),
BIH-2179 (the candidate, the security obstacle, the witness after prison) and BIH-2183 (`BihLaw/Findings/Bih2183.lean`: applicants, the shape of the bar,
the witnesses after a fine and a suspended sentence). BIH-1794 holds the same law's bar for promotion.

**The cantonal law.** Zakon o policijskim službenicima Kantona 10, Narodne novine Hercegbosanske županije 11/23 (22. 12. 2023), 10/26 (which leaves čl. 58 and 59
unchanged), in force on the eighth day after publication, 30. 12. 2023 (čl. 136).
* čl. 58 st. 1: 'Kandidat za upošljavanje u policijsko tijelo iz članka 53. stavka (1) točke a) i b) Zakona, mora ispunjavati sljedeće opće uvjete: … b)
  starosna dob između 18 i navršenih 27 godina za početni čin policajac i do navršenih 35 godina za početni čin mlađi inspector - na dan podnošenja prijave;
  … f) da mu nije izrečena pravomoćna osudujuća presuda za kazneno djelo;'
* čl. 53 st. 1 tač. a, b: entry into the ranks 'policajac' and 'mlađi inspektor'.
* čl. 59 st. 1 tač. a: 'da nema sigurnosnu smetnju … u skladu sa Zakonom o zaštiti tajnih podataka' (so the witness after prison is the one of two months).
Tač. f covers every conviction, whatever the offence and the sanction, traffic offences included; a court admonition is left out as in BIH-1792. Unworthiness
under čl. 59 st. 2 rests on misdemeanours and conduct, not on a conviction, and is not claimed.
-/

namespace BihLaw.Findings.Bih2214

open BihLaw Bih1792 Bih2179 Bih2183

def cantonalSource : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o policijskim službenicima Kantona 10",
    gazette := "Narodne novine Hercegbosanske županije 11/23, 10/26", article := "čl. 58 st. 1 tač. f" }

/-- K10 čl. 58 st. 1 tač. f (quoted above). Conditions: a candidate for the police; a final judgment of conviction. -/
def cl58 : Norm Applicant Decision := applicantBar cantonalSource 20231230 (fun a => Convicted a.candidate.person.sanction) []

/-- The witness in words: a person sentenced to two months of prison for light bodily injury served them eleven years ago and was fined for another offence two
years later, so the conviction was not deleted. Now 33, with a degree, they apply for the rank of junior inspector. Čl. 58 st. 1 tač. f bars them; under KZ
čl. 119 st. 2 every ban from the conviction ended a year ago, and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (forApplicants rehabilitation 27) cl58 :=
  genuine_short true "10" rfl (by simp [Convicted, afterShortPrison, shortSentence]) (by simp)

/-- The same if the bar is no legal consequence but a mere condition of the post. -/
theorem conflict_if_not_consequence : GenuineConflict (forApplicants (rehabilitationUnder ⟨false, true⟩) 27) cl58 :=
  genuine_short false "10" rfl (by simp [Convicted, afterShortPrison, shortSentence]) (by simp)

/-- The commoner case: a person of 25 fined for theft paid the fine a year ago. The conviction is deleted only after three years, so čl. 58 st. 1 tač. f bars
them; KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict (forApplicants noConsequence 27) cl58 :=
  genuine_fined (by decide) "10" rfl false false (by simp [Convicted, recent, afterFine])

/-- The same with a suspended sentence, during the probation. -/
theorem conflict_after_suspended : GenuineConflict (forApplicants noConsequence 27) cl58 :=
  genuine_suspended (by decide) "10" rfl false false (by simp [Convicted, recent, onProbation])

end BihLaw.Findings.Bih2214
