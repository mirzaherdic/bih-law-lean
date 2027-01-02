import BihLaw.Findings.Bih3999

/-!
# BIH-4000: a weapon owner in Tuzlanski kanton convicted of an offence, also with a fine or a suspended sentence, loses the weapon papers and the approval and is refused a new one (Zakon o oružju i municiji čl. 10 st. 2 tač. d, čl. 22 st. 3, čl. 23, čl. 48 st. 2) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3529, with the shared model of BIH-3999 (`BihLaw/Findings/Bih3999.lean`: the situation type, the federal norms with their quotes, the answers
to the common questions, the readings not taken). This module adds the cantonal law.

**The cantonal law.** Zakon o oružju i municiji, Službene novine Tuzlanskog kantona 3/25, 10/26.
* čl. 10 st. 2 tač. d: 'da nije osuđivana za kazneno djelo ili da se protiv iste osobe ne vodi kazneni postupak, osim za kaznena djela protiv sigurnosti javnog
  prometa učinjena iz nehata, koja za posljedicu imaju tjelesnu povredu ili materijalnu štetu'.
* čl. 11 st. 9 (10/26): an applicant who has a 'оружни лист' proves the general conditions by showing it.
* čl. 22 st. 3: 'Odobrenje iz stavka (1) ovog članka, će se ukinuti ako fizička osoba prestane ispunjavati uvjete iz članka 10. ovog zakona'.
* čl. 23: 'Zahtjev … će se odbiti rješenjem ako podnositelj zahtjeva ne ispunjava uvjete iz članka 10.'
* čl. 48 st. 2: 'Vatreno oružje, bitni dijelovi, municija i isprave o oružju oduzimaju se od vlasnika oružja ako prestane ispunjavati uvjete iz članka 10.'
* čl. 25 st. 3, 5: the police check the condition at least every ten years and 'će oduzeti' the weapon and papers of an owner who does not meet it: the same
  loss, not modelled apart.
* čl. 4 st. 3: the law does not cover weapons 'za potrebe' of the named services 'po posebnim propisima'.

'Ili' is read as asking for both conditions, as there; čl. 11 st. 6 has each of the two proved.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4000

open BihLaw Bih1792 Bih3999

def tk (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o oružju i municiji",
    gazette := "Službene novine Tuzlanskog kantona 3/25, 10/26", article }

/-- čl. 48 st. 2 with čl. 10 st. 2 tač. d. Conditions: the owner has the papers; convicted since, not of a negligent traffic offence with injury or damage. -/
def papersTaken : Norm Person Measure := loss (tk "čl. 48 st. 2") (tk "čl. 4 st. 3") .weaponPapers (NotMet NegligentTraffic)

/-- čl. 22 st. 3 with čl. 10 st. 2 tač. d. The same for an approval not yet used. -/
def approvalTaken : Norm Person Measure := loss (tk "čl. 22 st. 3") (tk "čl. 4 st. 3") .approval (NotMet NegligentTraffic)

/-- čl. 23 with čl. 10 st. 2 tač. d. Conditions: an application; convicted, as above. Exception: čl. 11 st. 9. -/
def applicationRefused : Norm Person Decision := refusal (tk "čl. 23") (tk "čl. 4 st. 3") (NotMet NegligentTraffic) [unchecked (tk "čl. 11 st. 9")]

/-- The witness in words: the adult owner of a hunting weapon with valid papers is fined for theft by a judgment that has just become final; no proceedings run
and nothing else speaks against them. čl. 48 st. 2 orders the police to take the papers because čl. 10 st. 2 tač. d is no longer met; KZ čl. 117 st. 2 with
čl. 118 st. 1 tač. c lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict noLoss papersTaken :=
  owner_conflict "Tuzlanski" rfl (by simp [NegligentTraffic]) .weaponPapers .fine trivial (by decide)

/-- The same owner with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict noLoss papersTaken :=
  owner_conflict "Tuzlanski" rfl (by simp [NegligentTraffic]) .weaponPapers .suspended trivial (by decide)

/-- A person fined for theft who holds an approval not yet used. -/
theorem conflict_approval : GenuineConflict noLoss approvalTaken :=
  owner_conflict "Tuzlanski" rfl (by simp [NegligentTraffic]) .approval .fine trivial (by decide)

/-- A person who paid a fine a year ago applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onPerson noConsequence) applicationRefused :=
  refusal_after_fine "Tuzlanski" rfl (by simp [NegligentTraffic]) (unchecked_fails _ _)

/-- A person who served six years for robbery eleven years ago applies for an approval; whether or not the bar is a legal consequence. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onPerson (rehabilitationUnder ⟨isConsequence, true⟩)) applicationRefused :=
  refusal_after_prison isConsequence "Tuzlanski" rfl (by simp [NegligentTraffic]) (unchecked_fails _ _)

end BihLaw.Findings.Bih4000
