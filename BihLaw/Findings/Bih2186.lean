import BihLaw.Findings.Bih2174

/-!
# BIH-2186: a person convicted of a listed offence may not be chosen as a teacher of a secondary school, without a limit of time (Županija Posavska, Zakon o srednjem školstvu čl. 73 st. 1) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-1595, with the shape of a bar after listed offences of BIH-2174 (`BihLaw/Findings/Bih2174.lean`: the offence groups, `listedBar`, the two
witnesses) and the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms, Krivični zakon čl. 117, 118, 119, 120, 121 and 125, the
three common questions, the priority question and the readings not taken).

**The cantonal law.** Zakon o srednjem školstvu, Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 7/24.
* čl. 73 st. 1: 'Za nastavnika ne može biti izabrana osoba koja je pravomoćno osuđena za kazneno djelo koje ju čini nedostojnom za obavljanje nastavničkog
  poziva, a to su: kazneno djelo protiv dostojanstva ličnosti i morala, kazneno djelo protiv braka i obitelji, kazneno djelo protiv života i tijela i kazneno
  djelo protiv Ustavom utvrđenog ustroja Županije, Federacije Bosne i Hercegovine i Bosne i Hercegovine, kazneno djelo protiv spolne slobode ili spolnog
  ćudoređa, kazneno djelo zapuštanja i zlostavljanja djeteta ili maloljetne osobe ili neko drugo kazneno djelo protiv tjelesne zlouporabe djeteta ili
  maloljetne osobe.'
* čl. 72 st. 1: 'Nastavnici u srednjim školama jesu: nastavnici, stručni suradnici, odgajatelji i suradnici u nastavi.'
'a to su' lists the offences that make a person unworthy: the law itself decides it, nobody weighs the single case, so there is no open term.
The corpus holds the consolidated text 12/19 with the later amendments applied; the law first appeared in 3/04, the issue of 27. 4. 2004 (BIH-0556), and
entered into force on the eighth day after publication, 5. 5. 2004. No priority rule uses the date: the two laws belong to two legal orders.
-/

namespace BihLaw.Findings.Bih2186

open BihLaw Bih1792 Bih2174

/-- Županija Posavska čl. 73 st. 1 (quoted above). Conditions: to be chosen as a teacher ('nastavnik', čl. 72 st. 1) of a secondary school; a final
conviction for an offence of one of the listed groups. -/
def cl73 : Norm Conviction Decision :=
  listedBar
    { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o srednjem školstvu",
      gazette := "Narodne novine Županije Posavske 12/19 – prečišćeni tekst, 18/21, 11/22, 7/24", article := "čl. 73 st. 1" }
    20040505 [.secondaryTeaching]
    [.dignityAndMorals, .marriageAndFamily, .lifeAndBody, .constitutionalOrder, .sexualFreedom, .abuseOfChild]

/-- The witness in words: a person sentenced to six years of prison for serious bodily injury served the sentence eleven years ago, has no later
conviction, meets every other condition and applies to a secondary school. The conviction is deleted only after 15 years, so čl. 73 st. 1 bars them;
under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them acquire every right. -/
theorem conflict : GenuineConflict (onConviction rehabilitation) cl73 :=
  listed_after_prison "Posavski" rfl .secondaryTeaching (by decide) (by decide) trivial

/-- The commoner case: a person fined for light bodily injury paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine;
the cantonal law bars them all the same. -/
theorem conflict_after_fine : GenuineConflict (onConviction noConsequence) cl73 :=
  listed_after_fine "Posavski" rfl .secondaryTeaching (by decide) (by decide) trivial

end BihLaw.Findings.Bih2186
