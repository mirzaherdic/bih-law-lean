import BihLaw.Findings.Bih2187

/-!
# BIH-2208: a person convicted of a listed offence may not be a preschool teacher or professional associate, without a limit of time (ŽZH, Zakon o predškolskom odgoju i naobrazbi čl. 24) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1596, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117–121 and 125, quoted
there, the three common questions, the priority question and the readings not taken). The kinds of offences, the shape
of the bar and the general theorems are in `BihLaw/Findings/Bih2187.lean`.

**The cantonal law.** Zakon o predškolskom odgoju i naobrazbi, Narodne novine Županije Zapadnohercegovačke 7/98 (16. 6. 1998), in force on the eighth day after
publication, 24. 6. 1998 (čl. 53).
* čl. 24: 'Odgojitelji i stručni suradnici ne mogu biti osobe koje su pravomoćno osuđene za kazneno djelo protiv dostojanstva ličnosti i morala, kazneno
  djelo protiv braka, obitelji i mladeži, kazneno djelo protiv života i tijela te za kazneno djelo protiv Ustavom utvrđenog ustroja Županije, kao ni osobe
  kojima je izrečena siguronosna ili zaštitna mjera zabrane obavljanja djelatnosti odgoja i naobrazbe.'

**An older law.** The cantonal law is of 1998, KZ of 2003. Between two legal orders the later law does not prevail by its date, so this settles nothing. The
list names only the constitutional order of the canton, not that of the Federation. The article leaves nothing to a body's judgment.

**The witnesses.** After prison: grave bodily injury, KZ čl. 172 st. 2, 'kaznom zatvora od jedne do osam godina', so six years can be imposed. After a fine:
light bodily injury, čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'. Neither conviction is of the kind never deleted (čl. 125 st. 4).
The bar after a security or protective measure is not claimed.
-/

namespace BihLaw.Findings.Bih2208

open BihLaw Bih1792 Bih2187

/-- The offences of čl. 24. -/
def offences : List Offence :=
  [.dignityAndMorals, .marriageFamilyYouth, .childNeglectOrAbuse, .lifeAndBody, .constitutionalOrderCanton]

/-- Čl. 24 (quoted above). Conditions: preschool teacher or professional associate; a final conviction for a listed offence. -/
def cl24 : Norm Applicant Decision :=
  listedBar
    { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o predškolskom odgoju i naobrazbi",
      gazette := "Narodne novine Županije Zapadnohercegovačke 7/98", article := "čl. 24" }
    19980624 [.preschoolTeacherOrAssociate] offences noMore

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury served the sentence eleven years ago, has no later conviction, meets every
other condition and applies as a preschool teacher. The conviction is deleted only after 15 years, so čl. 24 bars them; under KZ čl. 119 st. 2 every ban
from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onApplicant rehabilitation) cl24 :=
  listed_genuine_after_prison true "Zapadnohercegovački" rfl .preschoolTeacherOrAssociate (by decide) .lifeAndBody (by decide) trivial

/-- The commoner case: a person fined for light bodily injury paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine; čl. 24 bars
them. -/
theorem conflict_after_fine : GenuineConflict (onApplicant noConsequence) cl24 :=
  listed_genuine_without_prison "Zapadnohercegovački" rfl (afterFine .preschoolTeacherOrAssociate) (by simp [afterFine]) trivial (by simp [Convicted, afterFine])
    (afterFine_not_deleted _) rfl rfl .lifeAndBody (by decide) trivial

end BihLaw.Findings.Bih2208
