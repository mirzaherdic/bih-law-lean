import BihLaw.Findings.Bih2177

/-!
# BIH-2181: a person convicted of an offence that makes them unworthy may not be a teacher, professional associate, educator or manager in a secondary school or a pupils' home, without a limit of time (Hercegovačko-neretvanski kanton, Zakon o srednjoškolskom odgoju i obrazovanju čl. 94 st. 1) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1597, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2177
(`BihLaw/Findings/Bih2177.lean`: a bar after an offence judged to make the person unfit, its general theorems, controls and witnesses).

**The cantonal law.** Zakon o srednjoškolskom odgoju i obrazovanju, Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06. **The text is
not from the gazette**: it is the unofficial consolidation of the canton's Ministry of Education.
* čl. 94 st. 1: 'Nastavnici, stručni saradnici, odgajatelji i rukovodeći radnici u srednjoj školi i đačkom domu ne mogu biti lica koja su pravosnažno
  osuđena za kazneno djelo koje ih čini nedostojnim za obavljanje odgojno-obrazovne djelatnosti.'
* čl. 94 st. 2: 'Nedostojnost za obavljanje odgojno-obrazovne djelatnosti u skladu sa općim aktom ocjenjuje stručni organ odgojno-obrazovne ustanove.'
* čl. 63 st. 1, čl. 65 st. 3: the professional bodies of a school (Nastavničko vijeće and others) and of a pupils' home (Odgajateljsko vijeće).

**Is the bar still a legal consequence that follows 'po sili zakona' (KZ čl. 117 st. 3), or the decision of the school's own body?** The text allows both
readings, and the finding is proved so that it does not depend on the answer where that is possible.
* *Legal consequence* (the reading taken for the second case): the law itself says who 'ne mogu biti'. The body judges one element of the
  condition, unworthiness, and only of a person convicted by a final judgment; it is given no choice about what follows, and without the conviction
  there is nothing to judge.
* *The body's own decision*: the bar comes about only when the body has judged under the general act, not on the day the judgment becomes final (KZ čl. 119 st. 1).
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
* Čl. 94 st. 1 also bars educators of a pupils' home and managers; the teaching staff is modelled, the others stand under the same words.
-/

namespace BihLaw.Findings.Bih2181

open BihLaw Bih1792 Bih2177

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o srednjoškolskom odgoju i obrazovanju",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 8/00, 4/04, 5/04, 8/06", article := article }

/-- Unworthiness (čl. 94 st. 1). -/
def unworthy : OpenTerm Applicant :=
  { term := "kazneno djelo koje ih čini nedostojnim za obavljanje odgojno-obrazovne djelatnosti"
    source := cantonalSource "čl. 94 st. 1"
    decidedBy := "the professional body of the institution ('stručni organ odgojno-obrazovne ustanove', čl. 94 st. 2), under its general act"
    why := "the law names no offences and gives no measure of unworthiness" }

/-- HNK čl. 94 st. 1 (quoted above). Conditions: to be a teacher or professional associate of a secondary school; a final conviction; an offence that
makes the person unworthy, as the school's professional body judges. The day of entry into force is not known (`0`); it plays no part between two
legal orders. -/
def cl94 : Norm Applicant Decision := judgedBar (cantonalSource "čl. 94 st. 1") 0 [.secondaryTeaching] unworthy

/-- The witness in words: a teacher sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction and meets every other condition; the school's professional body finds the offence makes them unworthy. The conviction is deleted only after
15 years, so čl. 94 st. 1 bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every
right. Proved whether the bar is a legal consequence or the body's own decision. -/
theorem conflict (isConsequence : Bool) (h : Determined [unworthy] (injuryPrison .secondaryTeaching)) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) cl94 :=
  judged_after_prison isConsequence "Hercegovačko-neretvanski" rfl .secondaryTeaching (by decide) h

/-- The same person fined for light bodily injury, the fine paid a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. Holds on the
reading that the bar is a legal consequence. -/
theorem conflict_after_fine (h : Determined [unworthy] (injuryFine .secondaryTeaching)) : GenuineConflict (onApplicant noConsequence) cl94 :=
  judged_after_fine "Hercegovačko-neretvanski" rfl .secondaryTeaching (by decide) h

end BihLaw.Findings.Bih2181
