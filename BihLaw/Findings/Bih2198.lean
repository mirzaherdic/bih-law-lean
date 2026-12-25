import BihLaw.Findings.Bih2197

/-!
# BIH-2198: a person convicted of a listed offence may not be appointed head of a secondary school, without a limit of time (Tuzlanski kanton, Zakon o srednjem obrazovanju i odgoju čl. 128 tač. f) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1598, with the shared model of BIH-1792 (federal norms, common questions, priority, readings not taken) and the shape of BIH-2197
(`BihLaw/Findings/Bih2197.lean`: the listed offences, the bar on heads on its two readings, the general theorems, controls and witnesses).

**The cantonal law.** Закон о средњем образовању и одгоју, Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, with its amendments to 18/25. No
amendment after 10/20 touched čl. 105 or 128; `enacted` is left at 0 (not given) as in BIH-2197.
* čl. 128: 'За директора школе не може бити именовано лице: а) које је правоснажно осуђивано за кривично дјело које га по члану 105. став (1) овог закона
  чини неподобним за рад са дјецом, … ф) које је правоснажно осуђено за неко од кривичних дјела из члана 105. став (1) овог закона, …'
* čl. 105 st. 1: 'За рад са дјецом неподобан је запосленик који је правоснажном пресудом осуђен на казну затвора за кривично дјело против …', the kinds of
  čl. 87 st. 1 of the primary schools law, 'осим ако је наступила рехабилитација по посебном закону'.

**The limits of čl. 105 and item f.** As in BIH-2197: item f names the offences of čl. 105 st. 1 and neither the prison sentence nor the rehabilitation;
item а refers to the unfitness itself and so carries both. Item а is worded here by the conviction too ('осуђивано за кривично дјело које га … чини
неподобним'), but still asks that čl. 105 st. 1 make the person unfit. If both limits are read into item f, nothing collides
(`Bih2197.no_collision_if_limits_read_in`).
The other cases of item f and item г ('у другим случајевима утврђеним законом …') are not claimed.
-/

namespace BihLaw.Findings.Bih2198

open BihLaw Bih1792 Bih2197

def cantonalSource : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о средњем образовању и одгоју",
    gazette := "Službene novine Tuzlanskog kantona 10/20 – prečišćeni tekst, 11/20, 8/21, 11/21, 22/21, 5/22, 10/22, 11/22, 9/23, 12/23, 5/25, 18/25",
    article := "čl. 128" }

/-- TK čl. 128 tač. f (quoted above), on its words. Conditions: to be appointed head of a secondary school; a final conviction for an offence of the kinds
čl. 105 st. 1 lists. -/
def cl128f : Norm Candidate Decision := headBar cantonalSource 0 false

/-- The witness in words: a person sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction, meets every other condition and applies for head of a secondary school. The conviction is deleted only after 15 years, so item f bars them;
under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onCandidate rehabilitation) cl128f :=
  head_after_prison true "Tuzlanski" rfl

/-- The commoner case: a teacher fined for light bodily injury paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine; item f bars
them. -/
theorem conflict_after_fine : GenuineConflict (onCandidate noConsequence) cl128f :=
  head_after_fine "Tuzlanski" rfl

end BihLaw.Findings.Bih2198
