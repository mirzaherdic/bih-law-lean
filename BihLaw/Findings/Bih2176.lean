import BihLaw.Findings.Bih2174

/-!
# BIH-2176: a person convicted of a listed offence may not be a preschool teacher, without a limit of time (Kanton 10, Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji čl. 39 st. 1) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1595, with the shape of a bar after listed offences of BIH-2174 (`BihLaw/Findings/Bih2174.lean`: the offence groups, `listedBar`, the two
witnesses) and the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117, 118, 119, 120, 121 and 125, the
three common questions, the priority question and the readings not taken).

**The cantonal law.** Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji, Narodne novine Hercegbosanske županije 8/09 (23. 10. 2009), in
force on the eighth day after publication (čl. 82), 31. 10. 2009.
* čl. 39 st. 1: 'Odgojitelji i stručni suradnici ne mogu biti osobe koje su pravomoćno osuđene za kazneno djelo protiv dostojanstva ličnosti i morala,
  kazneno djelo protiv braka, obitelji i mladeži, kazneno djelo protiv života i tijela te za kazneno djelo protiv Ustavom utvrđenog ustroja Županije, FBiH i
  BiH, kao ni osobe kojima je izrečena sigurnosna, ili zaštitna mjera zabrane obavljanja djelatnosti odgoja i obrazovanja.'
* čl. 39 st. 2: 'Nedostojnost za obavljanje predškolskog odgoja iz stavka (1) ovog članka u svakom pojedinačnom slučaju cijeni Upravno vijeće predškolske
  ustanove.'
* čl. 38 st. 3: the governing council also decides on the choice of preschool teachers.
(The corpus keeps a stray '\' the gazette prints after 'kazneno' in st. 1.) The bar on a person under a security measure is what KZ čl. 121 st. 1 allows and is not modelled.

**What st. 2 does to the bar.** St. 1 bars by itself and does not speak of unworthiness; st. 2 says the council judges the unworthiness 'iz stavka (1)' in
each case. Two readings:
* `cl39`, used for `conflict`: a listed conviction bars only where the council finds the person unworthy (`unworthiness`, an open term). This is the reading
  kinder to the law, and the theorem says what it needs: that the council so decides. A council that finds nobody unworthy after the ten years avoids the
  conflict (`no_bar_unless_unworthy`).
* `cl39st1`: st. 1 alone. The conflict then needs no determination (`conflict_st1_alone`).
A bar that waits for a council's decision may not be a consequence 'po sili zakona' (KZ čl. 117 st. 3). After prison that changes nothing, since čl. 121
st. 1 leaves no limits but security measures and legal consequences (`conflict_on_either_reading`). After a fine the finding rests on the bar being a legal
consequence (BIH-1792, `no_conflict_after_fine_if_not_consequence`), which is surer for st. 1 alone.
-/

namespace BihLaw.Findings.Bih2176

open BihLaw Bih1792 Bih2174

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o predškolskom odgoju i obrazovanju u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 8/09", article := article }

/-- 'Nedostojnost za obavljanje predškolskog odgoja' (čl. 39 st. 2, quoted above). -/
def unworthiness : OpenTerm Conviction :=
  { term := "Nedostojnost za obavljanje predškolskog odgoja"
    source := cantonalSource "čl. 39 st. 2"
    decidedBy := "the governing council (Upravno vijeće) of the preschool institution, in each case"
    why := "the law names the offences but gives no measure for the unworthiness the council judges" }

/-- The groups of offences čl. 39 st. 1 lists. -/
def listed : List OffenceGroup := [.dignityAndMorals, .marriageAndFamily, .lifeAndBody, .constitutionalOrder]

/-- Kanton 10 čl. 39 st. 1 with st. 2 (quoted above). Conditions: preschool teacher or professional associate; a final conviction for an offence of one of
the listed groups; found unworthy by the governing council. -/
def cl39 : Norm Conviction Decision :=
  listedBar (cantonalSource "čl. 39 st. 1") 20091031 [.preschoolTeaching] listed unworthiness.Holds

/-- Čl. 39 st. 1 by itself: the same without the council's judgment. -/
def cl39st1 : Norm Conviction Decision :=
  listedBar (cantonalSource "čl. 39 st. 1") 20091031 [.preschoolTeaching] listed

/-- The witness in words: a person sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction, meets every other condition and applies to a preschool institution, whose council finds them unworthy for the conviction. The conviction is
deleted only after 15 years, so čl. 39 bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire
every right. -/
theorem conflict (h : Determined [unworthiness] (injuryPrison .preschoolTeaching)) : GenuineConflict (onConviction rehabilitation) cl39 :=
  listed_after_prison "10" rfl .preschoolTeaching (by decide) (by decide) (h unworthiness (by simp))

/-- The same whether or not the bar is a legal consequence of the conviction. -/
theorem conflict_on_either_reading (isConsequence : Bool) (h : Determined [unworthiness] (injuryPrison .preschoolTeaching)) :
    GenuineConflict (onConviction (rehabilitationUnder ⟨isConsequence, true⟩)) cl39 :=
  listed_after_prison_on_either_reading isConsequence "10" rfl .preschoolTeaching (by decide) (by decide) (h unworthiness (by simp))

/-- A person fined for light bodily injury paid the fine a year ago and is found unworthy for it. KZ čl. 117 st. 2 lets no legal consequence follow a fine. -/
theorem conflict_after_fine (h : Determined [unworthiness] (injuryFine .preschoolTeaching)) : GenuineConflict (onConviction noConsequence) cl39 :=
  listed_after_fine "10" rfl .preschoolTeaching (by decide) (by decide) (h unworthiness (by simp))

/-- If st. 1 bars by itself, the conflict after prison needs no determination. -/
theorem conflict_st1_alone : GenuineConflict (onConviction rehabilitation) cl39st1 :=
  listed_after_prison "10" rfl .preschoolTeaching (by decide) (by decide) trivial

/-- The same after a fine. -/
theorem conflict_after_fine_st1_alone : GenuineConflict (onConviction noConsequence) cl39st1 :=
  listed_after_fine "10" rfl .preschoolTeaching (by decide) (by decide) trivial

/-- Where the council does not find the person unworthy, čl. 39 read with st. 2 bars nobody. -/
theorem no_bar_unless_unworthy {a : Conviction} (h : ¬ unworthiness.Holds a) : ¬ cl39.applies a :=
  fun ha => h ha.1.2.2

end BihLaw.Findings.Bih2176
