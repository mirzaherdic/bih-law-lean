import BihLaw.Findings.Bih2177

/-!
# BIH-2182: a person convicted of an offence that makes them unworthy may not be chosen as preschool teacher, professional associate or manager, without a limit of time (Hercegovačko-neretvanski kanton, Zakon o predškolskom odgoju čl. 29 st. 1) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1597, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2177
(`BihLaw/Findings/Bih2177.lean`: a bar after an offence judged to make the person unfit, its general theorems, controls and witnesses).

**The cantonal law.** Zakon o predškolskom odgoju, Narodne novine Hercegovačko-neretvanske županije 5/00 (7. 8. 2000), in force on the eighth day after
publication, 15. 8. 2000 (čl. 92).
* čl. 29 st. 1: 'Za odgojitelja, stručnog suradnika i rukovodnog djelatnika ne može biti izabrana osoba koja je pravomoćno osuđena za kazneno djelo koje
  ih čini nedostojnim za obavljanje poslova i radnih zadaća predškolskog odgoja.'
* čl. 29 st. 2: 'Nedostojnost za obavljanje predškolskog odgoja iz stavka 1. ovog članka u svakom pojedinačnom slučaju cijeni nadležni organ dječjeg
  vrtića.'
* čl. 31 st. 1: the governing board ('upravno vijeće') decides on the choice of preschool teachers and professional associates.

**Is the bar still a legal consequence that follows 'po sili zakona' (KZ čl. 117 st. 3), or the decision of the school's own body?** The text allows both
readings, and the finding is proved so that it does not depend on the answer where that is possible.
* *Legal consequence* (the reading taken for the second case): the law itself says who 'ne može biti izabrana'. The body judges one element of the
  condition, unworthiness, and only of a person convicted by a final judgment; it is given no choice about what follows, and without the conviction
  there is nothing to judge.
* *The body's own decision*: the bar comes about only when the body has judged, here even 'u svakom pojedinačnom slučaju', not on the day the judgment becomes final (KZ čl. 119 st. 1).
* **After prison the conflict stands on either reading** (`conflict`, for both values of `isConsequence`): KZ čl. 121 st. 1 lets the person acquire all
  rights but those limited by a security measure or a legal consequence. If the bar is a legal consequence it ended after ten years; if it is not, čl. 121
  has no place for it, for its only ground is still the conviction.
* **After a fine it rests on the first reading** (`conflict_after_fine`; on the second, `Bih2177.no_conflict_after_fine_if_own_decision`).
The body could honour both laws by never finding a person unworthy once KZ ended the consequences (`Bih2177.no_collision_if_judged_within_limits`). The
cantonal law does not tell it so; the theorems say what follows when it does find unworthiness. Not modelled: a reading on which unworthiness is a trait of
the person weighed apart from the conviction; the post's conditions would then not be met (`eligible`) and nothing would collide.

Modelling choices.
* The witnesses are those of BIH-2177: six years of prison for serious bodily injury (KZ čl. 172 st. 2) served eleven years ago; a fine for light bodily
  injury (KZ čl. 173 st. 1) paid a year ago. Neither offence is one whose conviction is never deleted (čl. 125 st. 4).
* Čl. 29 st. 1 also bars managers ('rukovodni djelatnik'); the teaching staff is modelled, the managers stand under the same words.
-/

namespace BihLaw.Findings.Bih2182

open BihLaw Bih1792 Bih2177

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o predškolskom odgoju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00", article := article }

/-- Unworthiness (čl. 29 st. 1). -/
def unworthy : OpenTerm Applicant :=
  { term := "kazneno djelo koje ih čini nedostojnim za obavljanje poslova i radnih zadaća predškolskog odgoja"
    source := cantonalSource "čl. 29 st. 1"
    decidedBy := "the competent body of the kindergarten ('nadležni organ dječjeg vrtića'), in each case (čl. 29 st. 2)"
    why := "the law names no offences and gives no measure of unworthiness" }

/-- HNK čl. 29 st. 1 (quoted above). Conditions: to be chosen as preschool teacher or professional associate; a final conviction; an offence that
makes the person unworthy, as the kindergarten's competent body judges. -/
def cl29 : Norm Applicant Decision := judgedBar (cantonalSource "čl. 29 st. 1") 20000815 [.preschoolTeaching] unworthy

/-- The witness in words: a preschool teacher sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no
later conviction and meets every other condition; the kindergarten's competent body finds the offence makes them unworthy. The conviction is deleted
only after 15 years, so čl. 29 st. 1 bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them
acquire every right. Proved whether the bar is a legal consequence or the body's own decision. -/
theorem conflict (isConsequence : Bool) (h : Determined [unworthy] (injuryPrison .preschoolTeaching)) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) cl29 :=
  judged_after_prison isConsequence "Hercegovačko-neretvanski" rfl .preschoolTeaching (by decide) h

/-- The same person fined for light bodily injury, the fine paid a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. Holds on the
reading that the bar is a legal consequence. -/
theorem conflict_after_fine (h : Determined [unworthy] (injuryFine .preschoolTeaching)) : GenuineConflict (onApplicant noConsequence) cl29 :=
  judged_after_fine "Hercegovačko-neretvanski" rfl .preschoolTeaching (by decide) h

end BihLaw.Findings.Bih2182
