import BihLaw.Findings.Bih2177

/-!
# BIH-2193: a person convicted of an offence that makes them unworthy may not be a teacher or professional associate of a secondary school, without a limit of time (Srednjobosanski kanton, Zakon o srednjoj školi čl. 95 st. 1) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1598, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2177
(`BihLaw/Findings/Bih2177.lean`: a bar after an offence judged to make the person unfit, its general theorems, controls and witnesses).

**The cantonal law.** Zakon o srednjoj školi, Službene novine Srednjobosanskog kantona 11/01 (24. 8. 2001), 17/04, in force on the eighth day after publication, 1. 9. 2001
(čl. 127).
* čl. 95 st. 1: 'Za nastavnika i stručnog saradnika ne može biti izabrana osoba koja je pravosnažno osuđena za krivično djelo koje ga čini nedostojnim za
  obavljanje toga poziva.'
* čl. 95 st. 2: 'Nedostojnost za obavljanje poziva iz prethodnoga stava ovoga člana u svakom pojedinačnom slučaju procjenjuje upravni odbor škole.'
An amending act of 2012 (15/12) is not in the corpus; by an unofficial copy it changes only čl. 64.
The law names no offence, no sentence, no time and no rehabilitation.

**Is the bar a legal consequence that follows 'po sili zakona' (KZ čl. 117 st. 3), or the decision of the school's own body?** The question of BIH-2180,
answered the same way: the text allows both readings.
* *Legal consequence* (the reading taken for the second case): the law itself says who 'ne može biti izabrana'. The body judges one element of the condition,
  unworthiness, and only of a person convicted by a final judgment; it is given no choice about what follows.
* *The body's own decision*: the bar comes about only when the governing board has judged, 'u svakom pojedinačnom slučaju', not on the day the judgment becomes final (KZ
  čl. 119 st. 1). These words make this reading stronger here than in BIH-2180 and 2192.
* **After prison the conflict stands on either reading** (`conflict`, for both values of `isConsequence`): KZ čl. 121 st. 1 leaves only security measures and
  legal consequences as limits on the rights of a person who served the sentence.
* **After a fine it rests on the first reading** (`conflict_after_fine`; on the second, `Bih2177.no_conflict_after_fine_if_own_decision`).
The body could honour both laws by never finding a person unworthy once KZ ended the consequences (`Bih2177.no_collision_if_judged_within_limits`); the
cantonal law does not tell it so. Not modelled: unworthiness as a trait of the person weighed apart from the conviction; the post's conditions would then
not be met (`eligible`) and nothing would collide.

Modelling choices.
* The witnesses are those of BIH-2177: six years of prison for serious bodily injury (KZ čl. 172 st. 2) served eleven years ago; a fine for light bodily
  injury (KZ čl. 173 st. 1) paid a year ago. Neither offence is one whose conviction is never deleted (čl. 125 st. 4).
-/

namespace BihLaw.Findings.Bih2193

open BihLaw Bih1792 Bih2177

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o srednjoj školi",
    gazette := "Službene novine Srednjobosanskog kantona 11/01, 17/04", article := article }

/-- Unworthiness (čl. 95 st. 1, 2). -/
def unworthy : OpenTerm Applicant :=
  { term := "krivično djelo koje ga čini nedostojnim za obavljanje toga poziva"
    source := cantonalSource "čl. 95 st. 1"
    decidedBy := "the governing board of the school ('upravni odbor škole'), in each single case (čl. 95 st. 2)"
    why := "the law names no offences and gives no measure of unworthiness" }

/-- SBK čl. 95 st. 1 (quoted above). Conditions: to be a teacher or professional associate of a secondary school; a final conviction; an offence that makes the person
unworthy, as the school's body judges. -/
def cl95 : Norm Applicant Decision := judgedBar (cantonalSource "čl. 95 st. 1") 20010901 [.secondaryTeaching] unworthy

/-- The witness in words: a teacher sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction and meets every other condition; the school's body finds the offence makes them unworthy. The conviction is deleted only after 15 years, so
čl. 95 bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. Proved whether the
bar is a legal consequence or the body's own decision. -/
theorem conflict (isConsequence : Bool) (h : Determined [unworthy] (injuryPrison .secondaryTeaching)) :
    GenuineConflict (onApplicant (rehabilitationUnder ⟨isConsequence, true⟩)) cl95 :=
  judged_after_prison isConsequence "Srednjobosanski" rfl .secondaryTeaching (by decide) h

/-- The same person fined for light bodily injury, the fine paid a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine. Holds on the reading
that the bar is a legal consequence. -/
theorem conflict_after_fine (h : Determined [unworthy] (injuryFine .secondaryTeaching)) : GenuineConflict (onApplicant noConsequence) cl95 :=
  judged_after_fine "Srednjobosanski" rfl .secondaryTeaching (by decide) h

end BihLaw.Findings.Bih2193
