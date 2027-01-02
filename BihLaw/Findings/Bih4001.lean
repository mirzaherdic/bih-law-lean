import BihLaw.Findings.Bih3999

/-!
# BIH-4001: a weapon owner in Unsko-sanski kanton convicted of an offence, also with a fine or a suspended sentence, loses the weapon papers and the approval and is refused a new one (Zakon o oružju i municiji Unsko-sanskog kantona čl. 9 st. 2 tač. d, čl. 21 st. 3, čl. 22 st. 1, čl. 48 st. 2) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3529, with the shared model of BIH-3999 (`BihLaw/Findings/Bih3999.lean`: the situation type, the federal norms with their quotes, the answers
to the common questions, the readings not taken). This module adds the cantonal law.

**The cantonal law.** Zakon o oružju i municiji Unsko-sanskog kantona, Službeni glasnik Unsko-sanskog kantona 15/21, 16/22.
* čl. 9 st. 2 tač. d: 'da nije osuđivan za krivično djelo ili da se protiv lica ne vodi krivični postupak, osim za krivična djela protiv sigurnosti javnog
  prometa'.
* čl. 21 st. 3: 'Odobrenje iz stava (1) ovog člana će se ukinuti ako fizičko lice prestane ispunjavati uvjete iz člana 9. ovog zakona'.
* čl. 22 st. 1: 'Zahtjev … će se odbiti rješenjem ako podnosilac zahtjeva ne ispunjava uvjete iz člana 9.'
* čl. 48 st. 2: 'Vatreno oružje, bitni dijelovi, municija i isprave o oružju oduzimaju se od vlasnika oružja ako prestane ispunjavati uvjete iz člana 9.'
* čl. 4 st. 1: the law does not cover weapons 'za potrebe' of the named services 'po posebnim propisima'.

Every traffic offence is left out. 'Ili' is read as asking for both conditions, as there; čl. 10 st. 6 has each of the two established.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4001

open BihLaw Bih1792 Bih3999

def usk (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o oružju i municiji Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 15/21, 16/22", article }

/-- čl. 48 st. 2 with čl. 9 st. 2 tač. d. Conditions: the owner has the papers; convicted since, not of a traffic offence. -/
def papersTaken : Norm Person Measure := loss (usk "čl. 48 st. 2") (usk "čl. 4 st. 1") .weaponPapers (NotMet AnyTraffic)

/-- čl. 21 st. 3 with čl. 9 st. 2 tač. d. The same for an approval not yet used. -/
def approvalTaken : Norm Person Measure := loss (usk "čl. 21 st. 3") (usk "čl. 4 st. 1") .approval (NotMet AnyTraffic)

/-- čl. 22 st. 1 with čl. 9 st. 2 tač. d. Conditions: an application; convicted, as above. -/
def applicationRefused : Norm Person Decision := refusal (usk "čl. 22 st. 1") (usk "čl. 4 st. 1") (NotMet AnyTraffic)

/-- The witness in words: the adult owner of a hunting weapon with valid papers is fined for theft by a judgment that has just become final; no proceedings run
and nothing else speaks against them. čl. 48 st. 2 orders the police to take the papers because čl. 9 st. 2 tač. d is no longer met; KZ čl. 117 st. 2 with
čl. 118 st. 1 tač. c lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict noLoss papersTaken :=
  owner_conflict "Unsko-sanski" rfl (by simp [AnyTraffic]) .weaponPapers .fine trivial (by decide)

/-- The same owner with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict noLoss papersTaken :=
  owner_conflict "Unsko-sanski" rfl (by simp [AnyTraffic]) .weaponPapers .suspended trivial (by decide)

/-- A person fined for theft who holds an approval not yet used. -/
theorem conflict_approval : GenuineConflict noLoss approvalTaken :=
  owner_conflict "Unsko-sanski" rfl (by simp [AnyTraffic]) .approval .fine trivial (by decide)

/-- A person who paid a fine a year ago applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onPerson noConsequence) applicationRefused :=
  refusal_after_fine "Unsko-sanski" rfl (by simp [AnyTraffic]) (fun _ h => nomatch h)

/-- A person who served six years for robbery eleven years ago applies for an approval; whether or not the bar is a legal consequence. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onPerson (rehabilitationUnder ⟨isConsequence, true⟩)) applicationRefused :=
  refusal_after_prison isConsequence "Unsko-sanski" rfl (by simp [AnyTraffic]) (fun _ h => nomatch h)

end BihLaw.Findings.Bih4001
