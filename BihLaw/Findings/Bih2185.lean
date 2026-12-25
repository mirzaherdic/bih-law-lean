import BihLaw.Findings.Bih2174

/-!
# BIH-2185: a person convicted of a listed offence may not teach in a primary school, without a limit of time (Županija Posavska, Zakon o osnovnom školstvu čl. 68) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1595, with the shape of a bar after listed offences of BIH-2174 (`BihLaw/Findings/Bih2174.lean`: the offence groups, `listedBar`, the two
witnesses) and the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117, 118, 119, 120, 121 and 125, the
three common questions, the priority question and the readings not taken).

**The cantonal law.** Zakon o osnovnom školstvu, Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24.
* čl. 68: 'Učitelj i stručni suradnici ne mogu biti osobe koje su pravomoćno osuđene za kazneno djelo protiv dostojanstva osobe i morala, kazneno djelo
  protiv braka i obitelji, kazneno djelo protiv života i tijela, kazneno djelo protiv ustavima utvrđenog ustroja Županije i Federacije BiH i BiH, kazneno
  djelo protiv spolne slobode ili spolnog ćudoređa, kazneno djelo zapuštanja i zlostavljanja djeteta ili maloljetne osobe ili neko drugo kazneno djelo
  protiv tjelesne zlouporabe djeteta ili maloljetne osobe.'
The list is closed: no open term of unworthiness.
The corpus holds the consolidated text 12/19 with the later amendments applied; the law first appeared in 3/04, the issue of 27. 4. 2004 (BIH-0556), and
entered into force on the eighth day after publication, 5. 5. 2004. No priority rule uses the date: the two laws belong to two legal orders.
-/

namespace BihLaw.Findings.Bih2185

open BihLaw Bih1792 Bih2174

/-- Županija Posavska čl. 68 (quoted above). Conditions: teacher or professional associate of a primary school; a final conviction for an offence of one of
the listed groups. -/
def cl68 : Norm Conviction Decision :=
  listedBar
    { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o osnovnom školstvu",
      gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 14/22, 7/23, 7/24", article := "čl. 68" }
    20040505 [.primaryTeaching]
    [.dignityAndMorals, .marriageAndFamily, .lifeAndBody, .constitutionalOrder, .sexualFreedom, .abuseOfChild]

/-- The witness in words: a person sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction, meets every other condition and applies to a primary school. The conviction is deleted only after 15 years, so čl. 68 bars them;
under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onConviction rehabilitation) cl68 :=
  listed_after_prison "Posavski" rfl .primaryTeaching (by decide) (by decide) trivial

/-- The commoner case: a person fined for light bodily injury paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine;
the cantonal law bars them all the same. -/
theorem conflict_after_fine : GenuineConflict (onConviction noConsequence) cl68 :=
  listed_after_fine "Posavski" rfl .primaryTeaching (by decide) (by decide) trivial

end BihLaw.Findings.Bih2185
