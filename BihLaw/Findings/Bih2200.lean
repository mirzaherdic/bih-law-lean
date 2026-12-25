import BihLaw.Findings.Bih2183

/-!
# BIH-2200: a convicted person may not become a police officer in Tuzlanski kanton, without a limit of time (Zakon o policijskim službenicima čl. 53 st. 1 tač. b, čl. 52 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1602, with the shared models of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, the common questions, the priority question),
BIH-2179 (the candidate, the security obstacle, the witness after prison) and BIH-2183 (`BihLaw/Findings/Bih2183.lean`: applicants, the shape of the two
bars, the witnesses after a fine and a suspended sentence, why the unworthiness rule is read as a legal consequence).

**The cantonal law.** Zakon o policijskim službenicima Tuzlanskog kantona, Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst (21. 4. 2022), 17/23, 10/26.
The original, 6/06, was not read; `inForce` is the day of the consolidated text, from which it is applied (čl. 150). The date decides nothing between two
legal orders.
* čl. 52: 'Da bi bila zaposlena kao policijski službenik, osoba mora ispunjavati sljedeće opće uvjete: … b) životna dob između 18 i 27 godina za početni čin
  policajca i do 35 godina za početni čin mlađeg inspektora; … f) da protiv nje nije pokrenut kazneni postupak i da nije izrečena pravomoćna kazna zatvora
  za kazneno djelo, osim za kaznena djela protiv sigurnosti prometa sukladno kaznenom zakonodavstvu.'
* čl. 53 st. 1: '… kandidat … mora da ispunjava i posebne uvjete: a) da nema sigurnosnih smetnji … sukladno Zakonu o zaštiti tajnih podataka; b) da je osoba
  dostojna za obavljanje poslova policijskog službenika. Nije dostojna za obavljanje policijskih poslova osoba … koja je pravomoćnom presudom osuđena za
  kazneno djelo počinjeno iz koristoljublja ili nečasnih pobuda; osoba koja je osuđena zbog kaznenog djela ugrožavanja prometa na putevima učinjeno pod
  dejstvom alkohola, droge ili drugih psihoaktivnih materija; …'; the check is made by the competent police station.
* čl. 61 st. 2: a candidate with a security obstacle is excluded.
Not claimed: pending proceedings, misdemeanours, and unworthiness because of conduct or habits.
-/

namespace BihLaw.Findings.Bih2200

open BihLaw Bih1792 Bih2179 Bih2183

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o policijskim službenicima Tuzlanskog kantona",
    gazette := "Službene novine Tuzlanskog kantona 7/22 – prečišćeni tekst, 17/23, 10/26", article := article }

/-- The motive (čl. 53 st. 1 tač. b). -/
def baseMotive : OpenTerm Applicant :=
  { term := "kazneno djelo počinjeno iz koristoljublja ili nečasnih pobuda"
    source := cantonalSource "čl. 53 st. 1 tač. b"
    decidedBy := "the competent police station in its check of the candidate, on the criminal judgment"
    why := "the law does not say which offences or motives these are" }

/-- TK čl. 52 tač. f (quoted above). Conditions: a candidate for the police; a final prison sentence. Exception: traffic offences. -/
def cl52 : Norm Applicant Decision :=
  applicantBar (cantonalSource "čl. 52 tač. f") 20220421 sentencedToPrison [trafficExcepted (cantonalSource "čl. 52 tač. f")]

/-- TK čl. 53 st. 1 tač. b (quoted above). Conditions: a candidate for the police; convicted of an offence for gain or from dishonourable motives, or of
endangering traffic under the influence. -/
def cl53 : Norm Applicant Decision := applicantBar (cantonalSource "čl. 53 st. 1 tač. b") 20220421 (Unworthy baseMotive) []

/-- The witness in words: a person sentenced to two months of prison for light bodily injury served them eleven years ago and was fined for another offence two
years later, so the conviction was not deleted. Now 33, with a degree, they apply for the rank of junior inspector. Čl. 52 tač. f bars them; under KZ čl. 119
st. 2 every ban from the conviction ended a year ago, and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (forApplicants rehabilitation 27) cl52 :=
  genuine_short true "Tuzlanski" rfl trivial (by simp [trafficExcepted, afterShortPrison, shortSentence])

/-- The same if the bar is no legal consequence but a mere condition of the post. -/
theorem conflict_if_not_consequence : GenuineConflict (forApplicants (rehabilitationUnder ⟨false, true⟩) 27) cl52 :=
  genuine_short false "Tuzlanski" rfl trivial (by simp [trafficExcepted, afterShortPrison, shortSentence])

/-- The commoner case: a person of 25, fined for endangering traffic under the influence of alcohol, paid the fine a year ago. The conviction is deleted only
after three years, so čl. 53 st. 1 tač. b bars them; KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine : GenuineConflict (forApplicants noConsequence 27) cl53 :=
  genuine_fined (by decide) "Tuzlanski" rfl true true ⟨by simp [Convicted, recent, afterFine], .inr ⟨rfl, rfl⟩⟩

/-- The same with a suspended sentence, during the probation. -/
theorem conflict_after_suspended : GenuineConflict (forApplicants noConsequence 27) cl53 :=
  genuine_suspended (by decide) "Tuzlanski" rfl true true ⟨by simp [Convicted, recent, onProbation], .inr ⟨rfl, rfl⟩⟩

/-- A person of 25 fined for theft, if the offence is found to be one 'iz koristoljublja ili nečasnih pobuda'. -/
theorem conflict_after_fine_for_gain (h : Determined [baseMotive] (recent (afterFine .policeEntry) false false)) :
    GenuineConflict (forApplicants noConsequence 27) cl53 :=
  genuine_fined (by decide) "Tuzlanski" rfl false false ⟨by simp [Convicted, recent, afterFine], .inl (h _ (by simp))⟩

end BihLaw.Findings.Bih2200
