import BihLaw.Findings.Bih2174
import BihLaw.Findings.Bih2662

/-!
# BIH-4418: a person convicted of a listed offence may not provide counselling or home care independently in Kanton 10, without a limit of time (Zakon o socijalnoj skrbi čl. 143 st. 2) vs bars from a conviction last at most ten years after the punishment and never follow a fine or a suspended sentence (FBiH Krivični zakon čl. 119 st. 2, čl. 121 st. 1, čl. 117 st. 2)

Formalized in MH-3758, with the shape of a bar after listed offences of BIH-2174 (`BihLaw/Findings/Bih2174.lean`), the shared model of BIH-1792 (`BihLaw/Findings/Bih1792.lean`: the federal norms,
Krivični zakon ("KZ") čl. 117 to 121 and 125, quoted there; the three common questions; the readings not taken) and, for an approval already held, the loss of BIH-2662 (`BihLaw/Findings/Bih2662.lean`).

**The cantonal law.** Zakon o socijalnoj skrbi, Narodne novine Hercegbosanske županije 5/98 (28. 3. 1998), 6/23, in force on the eighth day after publication, 5. 4. 1998 (čl. 242).
* čl. 142: 'Samostalno obavljanje socijalne skrbi kao profesionalne djelatnosti obuhvaća poslove savjetovališta i poslove pružanja pomoći i njege.'
* čl. 143 st. 2: 'Poslove iz članka 142. ovoga Zakona ne može obavljati osoba protiv koje se vodi istražni ili kazneni postupak ili je pravomoćno osuđena za kazneno djelo protiv života i tijela,
  protiv slobode i prava čovjeka i građanina, protiv dostojanstva osobe i morala, protiv braka, obitelji i mladeži, protiv imovine te kazneno djelo protiv Županije.'
* čl. 144 st. 1: the ministry gives the approval by a decision 'nakon što utvrdi da su ispunjeni uvjeti za rad propisani ovim Zakonom'.
* čl. 151 st. 1: 'Odobrenje … prestaje po sili zakona ako osoba koja ima odobrenje za rad: … bude pravomoćnom sudskom presudom osuđen za kazneno djelo koje predstavlja zapreku za samostalno
  obavljanje socijalne skrbi kao profesionalne djelatnosti …' St. 2: the ministry establishes the end by a decision.
No article names a sentence, a time or rehabilitation. The bar during proceedings is BIH-4419.

**Is the bar a legal consequence of the conviction? Yes, as decided for BIH-1792 and 2174.** KZ čl. 118 st. 2 tač. b and c name the ban on an occupation and on 'sticanja dozvola ili odobrenja koja se
izdaju odlukom organa vlasti'; the ministry has nothing to weigh. This is an inference. The case after prison does not need it (`conflict_on_either_reading`), the one after a fine does
(`Bih1792.no_conflict_after_fine_if_not_consequence`). For the approval held, čl. 151 uses the very words of KZ čl. 117 st. 3, 'po sili zakona', and KZ čl. 118 st. 1 tač. c names 'oduzimanje dozvola ili
odobrenja'.

Modelling choices.
* The bar is read to end with the deletion of the conviction (KZ čl. 125 st. 7), in favour of no conflict.
* The list of offences is no defect (KZ čl. 117 st. 1). Both witnesses are convicted of an offence against life and body.
* Čl. 151 also names offences committed in the activity or in connection with it, whatever their kind: they only add cases and are left out.
* Convictions under the codes of BiH, RS and Brčko are outside the situation type.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4418

open BihLaw Bih1792

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o socijalnoj skrbi",
    gazette := "Narodne novine Hercegbosanske županije 5/98, 6/23", article := article }

/-- K10 čl. 143 st. 2, its second limb (quoted above). Conditions: independent social care; a final conviction, whatever the sanction, for an offence of a listed group; not deleted. Compliant: no
approval. -/
def cl143 : Norm Bih2174.Conviction Decision :=
  Bih2174.listedBar (cantonalSource "čl. 143 st. 2") 19980405 [.independentSocialCare]
    [.lifeAndBody, .freedomsAndRights, .dignityAndMorals, .marriageAndFamily, .property, .againstCanton]

/-- The witness in words: a social worker sentenced to six years of prison for serious bodily injury (KZ čl. 172 st. 2) served the sentence eleven years ago, has no later conviction and meets every
condition of čl. 143 st. 1. The conviction is deleted only after 15 years, so čl. 143 st. 2 bars them; under KZ čl. 119 st. 2 every ban from the conviction ended a year ago and čl. 121 st. 1 lets them
acquire every right. -/
theorem conflict : GenuineConflict (Bih2174.onConviction rehabilitation) cl143 :=
  Bih2174.listed_after_prison "10" rfl .independentSocialCare (by decide) (by decide) trivial

/-- The same whether or not the bar is a legal consequence of the conviction. -/
theorem conflict_on_either_reading (isConsequence : Bool) :
    GenuineConflict (Bih2174.onConviction (rehabilitationUnder ⟨isConsequence, true⟩)) cl143 :=
  Bih2174.listed_after_prison_on_either_reading isConsequence "10" rfl .independentSocialCare (by decide) (by decide) trivial

/-- The commoner case: a person fined for light bodily injury (KZ čl. 173 st. 1) paid the fine a year ago. KZ čl. 117 st. 2 lets no legal consequence follow a fine; čl. 143 st. 2 bars them. -/
theorem conflict_after_fine : GenuineConflict (Bih2174.onConviction noConsequence) cl143 :=
  Bih2174.listed_after_fine "10" rfl .independentSocialCare (by decide) (by decide) trivial

/-- The groups of čl. 143 st. 2 in the words of BIH-2662. Theft (KZ čl. 286) is an offence against property; neglect and abuse of a child (KZ čl. 219) one against marriage, family and youth. -/
def obstacles : List Bih2662.Offence :=
  [.lifeAndBody, .freedomsAndRights, .dignityAndMorals, .marriageAndFamily, .childNeglectOrAbuse, .theft, .otherProperty, .againstCanton]

/-- K10 čl. 151 st. 1 with čl. 143 st. 2 (quoted above). Conditions: an approval held; a final conviction for an offence that is an obstacle. Compliant: the approval ends because of it. -/
def cl151 : Norm Bih2662.Holder Bih2662.Measure :=
  Bih2662.loss (cantonalSource "čl. 151 st. 1") 19980405 [.independentSocialCare] Convicted (fun h => h.offence ∈ obstacles)

/-- A holder of an approval is fined for light bodily injury: čl. 151 ends the approval by law; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. c lets no such consequence follow a fine. -/
theorem conflict_approval_held : GenuineConflict Bih2662.federal cl151 :=
  ⟨Bih2662.justConvicted .independentSocialCare .lifeAndBody .fine,
    Bih2662.genuineAt "10" rfl _ ⟨by decide, rfl, by simp [Convicted, Bih2662.justConvicted], by decide, Bih2662.justConvicted_not_deleted _ _ _ _⟩ trivial rfl⟩

end BihLaw.Findings.Bih4418
