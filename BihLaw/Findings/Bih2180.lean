import BihLaw.Findings.Bih2177

/-!
# BIH-2180: a person convicted of an offence that makes them unworthy may not be a teacher, professional associate or manager of a primary school, without a limit of time (Hercegovačko-neretvanski kanton, Zakon o osnovnom odgoju i obrazovanju čl. 82) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1597, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2177
(`BihLaw/Findings/Bih2177.lean`: a bar after an offence judged to make the person unfit, its general theorems, controls and witnesses).

**The cantonal law.** Zakon o osnovnom odgoju i obrazovanju, Narodne novine Hercegovačko-neretvanske županije 5/00 (7. 8. 2000), 4/04, 5/04, 1/14, 7/16, 7/22,
in force on the eighth day after publication, 15. 8. 2000 (čl. 125). **The text is not from the gazette**: it is an unofficial consolidation of the
Zavod za školstvo Mostar.
* čl. 82, one paragraph: 'Učitelji, stručni suradnici i rukovodni djelatnici ne mogu biti osobe koje su pravomoćno osuđene za kazneno djelo koje ih čini
  nedostojnim za obavljanje djelatnosti osnovnog školstva. Nedostojnost za obavljanje odgojno-obrazovne djelatnosti, sukladno općem aktu škole
  ocjenjuje učiteljsko vijeće.'
* čl. 106 st. 3: the teachers' council is all teachers and professional associates, led by the head of the school.

**Is the bar still a legal consequence that follows 'po sili zakona' (KZ čl. 117 st. 3), or the decision of the school's own body?** The text allows both
readings, and the finding is proved so that it does not depend on the answer where that is possible.
* *Legal consequence* (the reading taken for the second case): the law itself says who 'ne mogu biti'. The body judges one element of the
  condition, unworthiness, and only of a person convicted by a final judgment; it is given no choice about what follows, and without the conviction
  there is nothing to judge.
* *The body's own decision*: the bar comes about only when the body has judged under the school's general act, not on the day the judgment becomes final (KZ čl. 119 st. 1).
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
* Čl. 82 also bars managers ('rukovodni djelatnici'); the teaching staff is modelled, the managers stand under the same words.
-/

namespace BihLaw.Findings.Bih2180

open BihLaw Bih1792 Bih2177

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o osnovnom odgoju i obrazovanju",
    gazette := "Narodne novine Hercegovačko-neretvanske županije 5/00, 4/04, 5/04, 1/14, 7/16, 7/22", article := article }

/-- Unworthiness (čl. 82). -/
def unworthy : OpenTerm Applicant :=
  { term := "kazneno djelo koje ih čini nedostojnim za obavljanje djelatnosti osnovnog školstva"
    source := cantonalSource "čl. 82"
    decidedBy := "the teachers' council of the school ('učiteljsko vijeće'), under the school's general act"
    why := "the law names no offences and gives no measure of unworthiness" }

/-- HNK čl. 82 (quoted above). Conditions: to be a teacher or professional associate of a primary school; a final conviction; an offence that makes
the person unworthy, as the teachers' council judges. -/
def cl82 : Norm Applicant Decision := judgedBar (cantonalSource "čl. 82") 20000815 [.primaryTeaching] unworthy

/-- The witness in words: a teacher sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction and meets every other condition; the teachers' council finds the offence makes them unworthy. The conviction is deleted only after 15
years, so čl. 82 bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right.
Proved whether the bar is a legal consequence or the body's own decision. -/
theorem conflict (isConsequence : Bool) (h : Determined [unworthy] (injuryPrison .primaryTeaching)) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) cl82 :=
  judged_after_prison isConsequence "Hercegovačko-neretvanski" rfl .primaryTeaching (by decide) h

/-- The same person fined for light bodily injury, the fine paid a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. Holds on the
reading that the bar is a legal consequence. -/
theorem conflict_after_fine (h : Determined [unworthy] (injuryFine .primaryTeaching)) : GenuineConflict (onApplicant noConsequence) cl82 :=
  judged_after_fine "Hercegovačko-neretvanski" rfl .primaryTeaching (by decide) h

end BihLaw.Findings.Bih2180
