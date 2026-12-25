import BihLaw.Findings.Bih2177

/-!
# BIH-2203: a person convicted of an offence that makes them unsafe or unsuitable for work with children may not be employed by a preschool institution, without a limit of time (Unsko-sanski kanton, Zakon o predškolskom odgoju i obrazovanju čl. 42 st. 1 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1597, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2177
(`BihLaw/Findings/Bih2177.lean`: a bar after an offence judged to make the person unfit, its general theorems, controls and witnesses).

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju, Službeni glasnik Unsko-sanskog kantona 5/26 (10. 3. 2026), in force on the eighth day after
publication, 18. 3. 2026 (čl. 98).
* čl. 42 st. 1: 'Kandidati koji konkurišu na radna mjesta u predškolskim ustanovama moraju ispunjavati sljedeće opće uvjete: … f) da nisu osuđivani za
  krivično djelo koje ih s obzirom na prirodu krivičnog djela čini nesigurnim ili na drugi način nepodobnim za rad s djecom, …'
The law names no sentence, no time and no rehabilitation. BIH-1803 holds its bars on founders.

**A legal consequence, as in BIH-2177.** The law measures by the nature of the offence, gives no body the power to decide and says 'moraju ispunjavati': once
the offence is of the kind described, the candidate is out. That the bar is written as a general condition for a job does not change its content (KZ
čl. 118 st. 2 tač. b); read as a mere condition, the case after prison still stands (`conflict_on_either_reading`), the case after a fine falls.
'Osuđivani' is read to end with the deletion of the conviction (KZ čl. 125 st. 7).

Modelling choices.
* The witnesses are those of BIH-2177: six years of prison for serious bodily injury (KZ čl. 172 st. 2) served eleven years ago; a fine for light bodily
  injury (KZ čl. 173 st. 1) paid a year ago. Neither offence is one whose conviction is never deleted (čl. 125 st. 4).
* Item f covers every job in a preschool institution; the teaching staff is modelled, the others stand under the same words.
* The bar during criminal proceedings (item g) is not a consequence of a conviction and is not claimed.
-/

namespace BihLaw.Findings.Bih2203

open BihLaw Bih1792 Bih2177

def cantonalSource : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službeni glasnik Unsko-sanskog kantona 5/26", article := "čl. 42 st. 1 tač. f" }

/-- The description of the offence in item f. -/
def unsafeForChildren : OpenTerm Applicant :=
  { term := "krivično djelo koje ih s obzirom na prirodu krivičnog djela čini nesigurnim ili na drugi način nepodobnim za rad s djecom"
    source := cantonalSource
    decidedBy := "the preschool institution that takes the person on, under inspection and court review; the law names no body for it"
    why := "the law lists no offences and gives no measure beyond the nature of the offence" }

/-- USK čl. 42 st. 1 tač. f (quoted above). Conditions: a candidate for a job in a preschool institution; a conviction; an offence that by its nature makes
the person unsafe or otherwise unsuitable for work with children. -/
def cl42 : Norm Applicant Decision := judgedBar cantonalSource 20260318 [.preschoolTeaching] unsafeForChildren

theorem conflict_on_either_reading (isConsequence : Bool) (h : Determined [unsafeForChildren] (injuryPrison .preschoolTeaching)) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) cl42 :=
  judged_after_prison isConsequence "Unsko-sanski" rfl .preschoolTeaching (by decide) h

/-- The witness in words: a preschool teacher sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no
later conviction, meets every other condition and applies to a preschool institution, which finds that the offence makes them unsuitable for work with
children. The conviction is deleted only after 15 years, so item f bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and
čl. 121 st. 1 lets them acquire every right. -/
theorem conflict (h : Determined [unsafeForChildren] (injuryPrison .preschoolTeaching)) : GenuineConflict (onApplicant rehabilitation) cl42 :=
  conflict_on_either_reading true h

/-- The same person fined for light bodily injury, the fine paid a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine; item f bars
them. -/
theorem conflict_after_fine (h : Determined [unsafeForChildren] (injuryFine .preschoolTeaching)) : GenuineConflict (onApplicant noConsequence) cl42 :=
  judged_after_fine "Unsko-sanski" rfl .preschoolTeaching (by decide) h

end BihLaw.Findings.Bih2203
