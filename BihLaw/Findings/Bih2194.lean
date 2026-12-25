import BihLaw.Findings.Bih2187

/-!
# BIH-2194: a person convicted of a listed offence may not be a preschool teacher or professional associate, without a limit of time (SBK, Zakon o predškolskom odgoju i obrazovanju čl. 46 st. 6) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1596, with the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117–121 and 125, quoted
there, the three common questions, the priority question and the readings not taken). The kinds of offences, the shape
of the bar and the general theorems are in `BihLaw/Findings/Bih2187.lean`.

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju, Službene novine Srednjobosanskog kantona 10/17 (8. 8. 2017), 11/21, in force on the eighth day
after publication, 16. 8. 2017 (čl. 80). 11/21 did not touch čl. 46.
* čl. 46 st. 6: 'Odgajatelj i stručni saradnik ne može biti lice koje je pravosnažno osuđeno za krivično djelo protiv dostojanstva lica i morala, krivično
  djelo protiv braka, porodice i mladeži te krivično djelo protiv života i tijela, a ni lice kojem je izrečena sigurnosna ili zaštitna mjera zabrana
  obavljanja djelatnosti odgoja i obrazovanja.'

**'te' joins the kinds of a list.** Each kind bars alone, as in the twin laws of the other cantons; a person need not have committed all three. The article
leaves nothing to a body's judgment.

**The witnesses.** After prison: grave bodily injury, KZ čl. 172 st. 2, 'kaznom zatvora od jedne do osam godina', so six years can be imposed. After a fine:
light bodily injury, čl. 173 st. 1, 'novčanom kaznom ili kaznom zatvora do jedne godine'. Neither conviction is of the kind never deleted (čl. 125 st. 4).
The bar after a security or protective measure is not claimed.
-/

namespace BihLaw.Findings.Bih2194

open BihLaw Bih1792 Bih2187

/-- The offences of čl. 46 st. 6. -/
def offences : List Offence :=
  [.dignityAndMorals, .marriageFamilyYouth, .childNeglectOrAbuse, .lifeAndBody]

/-- Čl. 46 st. 6 (quoted above). Conditions: preschool teacher or professional associate; a final conviction for a listed offence. -/
def cl46 : Norm Applicant Decision :=
  listedBar
    { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju",
      gazette := "Službene novine Srednjobosanskog kantona 10/17, 11/21", article := "čl. 46 st. 6" }
    20170816 [.preschoolTeacherOrAssociate] offences noMore

/-- The witness in words: a person sentenced to six years of prison for grave bodily injury served the sentence eleven years ago, has no later conviction, meets every
other condition and applies as a preschool teacher. The conviction is deleted only after 15 years, so čl. 46 st. 6 bars them; under KZ čl. 119 st. 2 every ban
from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onApplicant rehabilitation) cl46 :=
  listed_genuine_after_prison true "Srednjobosanski" rfl .preschoolTeacherOrAssociate (by decide) .lifeAndBody (by decide) trivial

/-- The commoner case: a person fined for light bodily injury paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine; čl. 46 st. 6 bars
them. -/
theorem conflict_after_fine : GenuineConflict (onApplicant noConsequence) cl46 :=
  listed_genuine_without_prison "Srednjobosanski" rfl (afterFine .preschoolTeacherOrAssociate) (by simp [afterFine]) trivial (by simp [Convicted, afterFine])
    (afterFine_not_deleted _) rfl rfl .lifeAndBody (by decide) trivial

end BihLaw.Findings.Bih2194
