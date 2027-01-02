import BihLaw.Findings.Bih3999

/-!
# BIH-4004: a weapon owner in Kanton Sarajevo convicted of an offence, also with a fine or a suspended sentence, loses the weapon papers and the approval and is refused a new one (Zakon o nabavljanju, držanju i nošenju oružja i municije čl. 11 st. 3, st. 4 tač. c, čl. 28 st. 1, čl. 51 st. 1) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3530, with the shared model of BIH-3999 (`BihLaw/Findings/Bih3999.lean`: the situation type, the federal norms with their quotes, the answers
to the common questions, the readings not taken). This module adds the cantonal law.

**The cantonal law.** Zakon o nabavljanju, držanju i nošenju oružja i municije, Službene novine Kantona Sarajevo 18/26.
* čl. 11 st. 3: 'Nadležna policijska uprava izdaje fizičkom licu odobrenje … ukoliko ispunjava opće i posebne uslove.' St. 4 tač. c: 'da nije pravosnažno osuđeno za
  krivično djelo, osim za krivično djelo protiv bezbjednosti javnog saobraćaja iz nehata koje za posljedicu ima tjelesnu povredu ili materijalnu štetu'.
* čl. 11 st. 7: who applies with a valid 'oružni list' for a weapon of the same kind has no conditions checked; st. 8 and 13 leave them out too, for a weapon of
  another kind and for members of the services.
* čl. 28 st. 1: 'Odobrenje … oduzima se fizičkom licu ako nakon izdavanja odobrenja nastupi neki od slučajeva koji bi bio u suprotnosti sa uslovima propisanim u
  članu 11. st. (4) tač. a), c), …'.
* čl. 51 st. 1: 'Nadležna policijska uprava donosi rješenje o oduzimanju oružja i municije i isprava o oružju od fizičkog lica ako nastupi neki od slučajeva koji
  bi bili u suprotnosti sa uslovima utvrđenim u čl. 11. st. (4) tač. a), c), …'.
* čl. 3: the law does not cover members of the named services 'kada nabavljaju, drže i nose oružje i municiju po posebnim propisima'.

'Oduzima se' and 'donosi rješenje' are orders: no 'može' stands beside them and nobody weighs the case. Čl. 20 regulates what a refusal says and does not itself order
one; that the approval is not issued to who fails a condition follows from čl. 11 st. 1 and 3 (a weapon only with an approval, an approval only 'ukoliko
ispunjava' the conditions), so the refusal is sourced there. Tač. c and d are two points of a list here, so the question of 'ili' (BIH-3999) does not arise.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4004

open BihLaw Bih1792 Bih3999

def ks (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o nabavljanju, držanju i nošenju oružja i municije",
    gazette := "Službene novine Kantona Sarajevo 18/26", article }

/-- čl. 51 st. 1 with čl. 11 st. 4 tač. c. Conditions: the owner has the papers; convicted since, not of a negligent traffic offence with injury or damage. -/
def papersTaken : Norm Person Measure := loss (ks "čl. 51 st. 1") (ks "čl. 3") .weaponPapers (NotMet NegligentTraffic)

/-- čl. 28 st. 1 with čl. 11 st. 4 tač. c. The same for an approval not yet used. -/
def approvalTaken : Norm Person Measure := loss (ks "čl. 28 st. 1") (ks "čl. 3") .approval (NotMet NegligentTraffic)

/-- čl. 11 st. 3 with čl. 11 st. 4 tač. c. Conditions: an application; convicted, as above. Exception: čl. 11 st. 7, 8, 13. -/
def applicationRefused : Norm Person Decision :=
  refusal (ks "čl. 11 st. 3") (ks "čl. 3") (NotMet NegligentTraffic) [unchecked (ks "čl. 11 st. 7, 8, 13")]

/-- The witness in words: the adult owner of a hunting weapon with valid papers is fined for theft by a judgment that has just become final; nothing else
speaks against them. čl. 51 st. 1 orders the police to take the papers because čl. 11 st. 4 tač. c is no longer met; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. c lets
no such consequence follow a fine. -/
theorem conflict : GenuineConflict noLoss papersTaken :=
  owner_conflict "Sarajevo" rfl (by simp [NegligentTraffic]) .weaponPapers .fine trivial (by decide)

/-- The same owner with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict noLoss papersTaken :=
  owner_conflict "Sarajevo" rfl (by simp [NegligentTraffic]) .weaponPapers .suspended trivial (by decide)

/-- A person fined for theft who holds an approval not yet used. -/
theorem conflict_approval : GenuineConflict noLoss approvalTaken :=
  owner_conflict "Sarajevo" rfl (by simp [NegligentTraffic]) .approval .fine trivial (by decide)

/-- A person without weapon papers who paid a fine a year ago applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onPerson noConsequence) applicationRefused :=
  refusal_after_fine "Sarajevo" rfl (by simp [NegligentTraffic]) (unchecked_fails _ _)

/-- A person without weapon papers who served six years for robbery eleven years ago applies for an approval; whether or not the bar is a legal consequence. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onPerson (rehabilitationUnder ⟨isConsequence, true⟩)) applicationRefused :=
  refusal_after_prison isConsequence "Sarajevo" rfl (by simp [NegligentTraffic]) (unchecked_fails _ _)

end BihLaw.Findings.Bih4004
