import BihLaw.Findings.Bih3999

/-!
# BIH-4006: a weapon owner in Srednjobosanski kanton convicted of an offence, also with a fine or a suspended sentence, loses the weapon papers and the approval and is refused a new one (Zakon o nabavci, držanju i nošenju oružja i municije čl. 11 st. 2 tač. c, čl. 17 st. 3, čl. 22 st. 1, čl. 46 st. 1) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3530, with the shared model of BIH-3999 (`BihLaw/Findings/Bih3999.lean`: the situation type, the federal norms with their quotes, the answers
to the common questions, the readings not taken). This module adds the cantonal law.

**The cantonal law.** Zakon o nabavci, držanju i nošenju oružja i municije, Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22.
* čl. 11 st. 2 tač. c: 'da nije pravosnažno osuđeno za krivično djelo, osim krivičnog djela protiv sigurnosti saobraćaja'.
* čl. 17 st. 2: who applies with a valid 'oružni list' for a weapon of the same kind must only have a justified reason, 'dok se ostali uvjeti iz člana 11. ne utvrđuju'.
* čl. 17 st. 3: 'Ako fizičko lice ne ispuni uvjete za nabavku oružja propisane ovim zakonom, nadležna policijska stanica odbit će njegov zahtjev'.
* čl. 22 st. 1: 'Odobrenje za nabavku oružja oduzet će se ako nakon izdavanja odobrenja nastupi neki od slučajeva koji bi bio u suprotnosti s uvjetima utvrđenim
  tačkama b), c), …'.
* čl. 46 st. 1: 'Oružje i municiju, kao i isprave o oružju oduzet će se fizičkom licu ako prestane ispunjavati uvjete utvrđene tačkama b), c), …'.
* čl. 2 st. 3: the law does not cover the named services 'kada drže i nose oružje i municiju prema propisima svojih službi'.

Every traffic offence is left out. Čl. 17 st. 1 says that the station 'može izdati' an approval when all conditions are met, čl. 11 st. 1 that it 'izdat će' one. The
refusal of st. 3 is an order either way, and the federal permission is only that the conviction does not stand in the way. Čl. 46 st. 3 has the weapon taken for
the time of criminal proceedings; once they end the station decides 'u skladu sa stavom (1)', so it gets no discretion after the conviction. The commission of čl.
11 st. 5 judges whether the conditions are met; for a conviction that is a fact.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4006

open BihLaw Bih1792 Bih3999

def sbk (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law, act := "Zakon o nabavci, držanju i nošenju oružja i municije",
    gazette := "Službene novine Srednjobosanskog kantona 12/14, 9/15, 10/22", article }

/-- čl. 46 st. 1 with čl. 11 st. 2 tač. c. Conditions: the owner has the papers; convicted since, not of a traffic offence. -/
def papersTaken : Norm Person Measure := loss (sbk "čl. 46 st. 1") (sbk "čl. 2 st. 3") .weaponPapers (NotMet AnyTraffic)

/-- čl. 22 st. 1 with čl. 11 st. 2 tač. c. The same for an approval not yet used. -/
def approvalTaken : Norm Person Measure := loss (sbk "čl. 22 st. 1") (sbk "čl. 2 st. 3") .approval (NotMet AnyTraffic)

/-- čl. 17 st. 3 with čl. 11 st. 2 tač. c. Conditions: an application; convicted, as above. Exception: čl. 17 st. 2. -/
def applicationRefused : Norm Person Decision :=
  refusal (sbk "čl. 17 st. 3") (sbk "čl. 2 st. 3") (NotMet AnyTraffic) [unchecked (sbk "čl. 17 st. 2")]

/-- The witness in words: the adult owner of a hunting weapon with valid papers is fined for theft by a judgment that has just become final; nothing else
speaks against them. čl. 46 st. 1 orders the police to take the papers because čl. 11 st. 2 tač. c is no longer met; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. c lets
no such consequence follow a fine. -/
theorem conflict : GenuineConflict noLoss papersTaken :=
  owner_conflict "Srednjobosanski" rfl (by simp [AnyTraffic]) .weaponPapers .fine trivial (by decide)

/-- The same owner with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict noLoss papersTaken :=
  owner_conflict "Srednjobosanski" rfl (by simp [AnyTraffic]) .weaponPapers .suspended trivial (by decide)

/-- A person fined for theft who holds an approval not yet used. -/
theorem conflict_approval : GenuineConflict noLoss approvalTaken :=
  owner_conflict "Srednjobosanski" rfl (by simp [AnyTraffic]) .approval .fine trivial (by decide)

/-- A person without weapon papers who paid a fine a year ago applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onPerson noConsequence) applicationRefused :=
  refusal_after_fine "Srednjobosanski" rfl (by simp [AnyTraffic]) (unchecked_fails _ _)

/-- A person without weapon papers who served six years for robbery eleven years ago applies for an approval; whether or not the bar is a legal consequence. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onPerson (rehabilitationUnder ⟨isConsequence, true⟩)) applicationRefused :=
  refusal_after_prison isConsequence "Srednjobosanski" rfl (by simp [AnyTraffic]) (unchecked_fails _ _)

end BihLaw.Findings.Bih4006
