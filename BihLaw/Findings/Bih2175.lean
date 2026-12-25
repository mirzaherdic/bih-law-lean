import BihLaw.Findings.Bih2174

/-!
# BIH-2175: a person convicted of a listed offence may not teach in a secondary school, without a limit of time (Kanton 10, Zakon o srednjem školstvu čl. 97 st. 1) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1595, with the shape of a bar after listed offences of BIH-2174 (`BihLaw/Findings/Bih2174.lean`: the offence groups, `listedBar`, the two
witnesses) and the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117, 118, 119, 120, 121 and 125, the
three common questions, the priority question and the readings not taken).

**The cantonal law.** Zakon o srednjem školstvu, Narodne novine Hercegbosanske županije 12/04 (31. 12. 2004), 12/08, in force on the day of publication
(čl. 118).
* čl. 97 st. 1: 'Učitelji i stručni suradnici ne mogu biti osobe koje su pravomoćno osuđene za kazneno djelo protiv ustavnog ustrojstva, kazneno djelo
  protiv života i tijela, kazneno djelo protiv spolne slobode i ćudoređa, kazneno djelo protiv braka, obitelji i mladeži, ili neko drugo kazneno djelo koje
  ih čini nedostojnim za obavljanje nastavničkih poslova.'
* čl. 96 st. 2 and 3: the law's own word for teachers is 'nastavnici', chosen under the conditions of st. 3. Čl. 97 says 'učitelji'; it stands in the part
  on teachers of secondary schools ('Nastavnici, stručni suradnici i suradnici u nastavi') and is read as speaking of them.
The open term of the last words ('neko drugo … djelo koje ih čini nedostojnim') only adds persons and is left out, as in BIH-2174.
-/

namespace BihLaw.Findings.Bih2175

open BihLaw Bih1792 Bih2174

/-- Kanton 10 čl. 97 st. 1 (quoted above). Conditions: teacher or professional associate of a secondary school; a final conviction for an offence of one
of the four named groups. -/
def cl97 : Norm Conviction Decision :=
  listedBar
    { jurisdiction := .canton "10", rank := .law, act := "Zakon o srednjem školstvu",
      gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article := "čl. 97 st. 1" }
    20041231 [.secondaryTeaching]
    [.constitutionalOrder, .lifeAndBody, .sexualFreedom, .marriageAndFamily]

/-- The witness in words: a person sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction, meets every other condition and applies to a secondary school. The conviction is deleted only after 15 years, so čl. 97 st. 1 bars them;
under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onConviction rehabilitation) cl97 :=
  listed_after_prison "10" rfl .secondaryTeaching (by decide) (by decide) trivial

/-- The commoner case: a person fined for light bodily injury paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine;
the cantonal law bars them all the same. -/
theorem conflict_after_fine : GenuineConflict (onConviction noConsequence) cl97 :=
  listed_after_fine "10" rfl .secondaryTeaching (by decide) (by decide) trivial

end BihLaw.Findings.Bih2175
