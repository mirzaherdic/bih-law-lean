import BihLaw.Defeasible

/-!
# BIH-0415: verification of a health care institution after an unfavourable opinion: open under the law (FBiH Zakon o zdravstvenoj zaštiti čl. 55–58) vs barred by the federal rulebook, which asks for a 'pozitivno mišljenje' (FBiH Pravilnik 5/20 čl. 215 st. 2, 216 st. 1, 217 st. 1)

Formalized in MH-1503, on the permission shape of BIH-1673 (pharmacies). MH-646 and MH-667 left the pair unproved because the
law does not say that the minister *must* find the conditions met after a negative opinion. This module asks only whether the
law *lets* the minister do so.

Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13).
* Čl. 55 st. 1: 'Zdravstvena ustanova može obavljati zdravstvenu djelatnost, ako ispunjava uslove propisane ovim zakonom, i
  to:' six items: staff; equipment; rooms; medicines; safety standards; medical waste. No opinion is among them. St. 5: an
  institution using ionizing radiation must also meet the conditions of that regulation and have the state agency's approval.
  Čl. 244 st. 1: the safety standards apply only once AKAZ has defined them.
* Čl. 55 st. 4: 'Bliži uslovi u pogledu prostora, opreme i kadra … biće utvrđeni pravilnikom federalnog ministra.'
* Čl. 56 st. 1: the founder is obliged 'da priloži mišljenje o opravdanosti osnivanja'; st. 2: the public health institute and
  the chamber give it; st. 4: where several chambers are competent, all of them.
* Čl. 57 st. 1: the institution may work 'ako nadležno ministarstvo zdravstva rješenjem utvrdi da su ispunjeni uslovi propisani
  zakonom'; st. 2 and 3: the federal or the cantonal minister. Čl. 58: čl. 56 and 57 apply to an extension or change of activity.
* Čl. 59 st. 1: a change or extension of activity of an institution founded by the Federation, a canton or a municipality 'ne
  može se obaviti bez saglasnosti nadležnog ministra zdravstva'.
* Čl. 162 st. 1 tač. 9 (private practice): 'da pribavi pozitivno mišljenje nadležne komore'. Čl. 134 st. 3 (leases): 'uz
  prethodno pribavljeno pozitivno mišljenje kantonalnog ministra'. Čl. 222 st. 1 alineja 3: the chambers 'daju mišljenje' to the
  minister on the founding and extension of institutions.

Rulebook (Službene novine Federacije BiH 5/20, 1/26).
* Čl. 215 st. 2: with the request are enclosed 'f) pozitivno mišljenje nadležne komore izdato u smislu člana 56. Zakona o
  zdravstvenoj zaštiti, g) pozitivno mišljenje nadležnog zavoda za javno zdravstvo …, i to samo za javnozdravstvene ustanove'.
* Čl. 216 st. 1: the commission is appointed 'po prijemu uredno dokumentiranog zahtjeva iz člana 215.'; čl. 217 st. 1: 'na
  osnovu podnesenog dokumentiranog zahtjeva, a po provedenom postupku utvrđenom čl. 215. i 216.' the minister rules that the
  conditions are met or refuses the request. 1/26 replaced čl. 217 (applied from 1. 1. 2027); čl. 215 and 216 it left alone, and
  the earlier čl. 217 st. 1 likewise rests the ruling on the documented request, so the pair collides before and after that day.
* Čl. 220: requests filed before the rulebook entered into force are decided under the earlier rules.

**The readings.**
* A favourable opinion is not a condition of the law. The law writes 'pozitivno mišljenje' where it wants one (čl. 134 st. 3,
  162 st. 1 tač. 9) and 'saglasnost' where a body has a veto (čl. 59 st. 1); čl. 56 asks for a 'mišljenje'. The list of čl. 55
  st. 1 is closed ('i to:'). So a minister who has the opinions and finds the conditions met may say so, whatever weight the
  opinions carry.
* Čl. 55 st. 4 does not let the rulebook add the condition: it delegates conditions 'u pogledu prostora, opreme i kadra' only,
  narrower than the clause behind the pharmacy rulebook (BIH-1673), which also names 'kriterije za osnivanje'. The rulebook
  itself rests the opinions on čl. 56.
* Without the positive opinion the request is not the documented request of čl. 215, so the rulebook bars a favourable ruling.

Modelling choices.
* Situation: a request to verify an institution being founded or extending or changing its activity, for an activity the rulebook
  provides for (čl. 218a, on other practices, is left out). Conduct: whether the minister rules that the conditions are met.
* The law's norm takes the opinions of čl. 56 as enclosed, whatever they say. Several chambers' opinions count as positive only
  if all are.
-/

namespace BihLaw.Findings.Bih0415

/-- A request to verify a health care institution (founding, extension or change of activity). -/
structure Request where
  /-- Staff (law čl. 55 st. 1 tač. 1). -/
  staff : Bool
  /-- Equipment (tač. 2). -/
  equipment : Bool
  /-- Rooms (tač. 3). -/
  premises : Bool
  /-- Kinds and quantities of medicines and medical devices (tač. 4). -/
  medicines : Bool
  /-- AKAZ has defined the safety standards (čl. 244 st. 1). -/
  safetyStandardsDefined : Bool
  /-- System of safety standards (tač. 5). -/
  safetyStandards : Bool
  /-- System of medical waste management (tač. 6). -/
  wasteManagement : Bool
  /-- The institution uses sources of ionizing radiation (čl. 55 st. 5). -/
  usesRadiation : Bool
  /-- It meets the radiation rules and has the state agency's approval (čl. 55 st. 5). -/
  radiationApproved : Bool
  /-- It meets what the law asks of its kind of institution (part VIII, for a polyclinic čl. 95). -/
  meetsKindConditions : Bool
  /-- The request concerns an extension or change of activity (čl. 58), not the founding. -/
  extensionOrChange : Bool
  /-- The institution was founded by the Federation, a canton or a municipality. -/
  publicInstitution : Bool
  /-- The minister's consent to the extension or change (čl. 59 st. 1). -/
  ministerConsents : Bool
  /-- The chamber's opinion: not enclosed, or enclosed and positive (`some true`) or negative (`some false`). -/
  chamber : Option Bool
  /-- The public health institute's opinion, likewise. -/
  institute : Option Bool
  /-- The request was filed before the rulebook entered into force (rulebook čl. 220). -/
  beforeRulebook : Bool
  deriving Repr

/-- The conditions the law sets for the work of an institution (čl. 55 st. 1 and 5, 244 st. 1, part VIII). -/
def Request.MeetsConditions (r : Request) : Prop :=
  r.staff = true ∧ r.equipment = true ∧ r.premises = true ∧ r.medicines = true ∧
    (r.safetyStandardsDefined = true → r.safetyStandards = true) ∧ r.wasteManagement = true ∧
    (r.usesRadiation = true → r.radiationApproved = true) ∧ r.meetsKindConditions = true

/-- The minister's ruling. -/
structure Ruling where
  /-- The ruling finds the conditions for the work met. -/
  findsConditionsMet : Bool
  deriving Repr

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima prostora, opreme i kadra za osnivanje i obavljanje zdravstvene djelatnosti u zdravstvenim ustanovama",
    gazette := "Službene novine Federacije BiH 5/20, 1/26", article }

/-- Rulebook čl. 220: requests 'podneseni prije stupanja na snagu ovog pravilnika' are decided under the earlier rules. -/
def earlierRequest : Exception Request :=
  { source := rulebookSrc "čl. 220", holds := fun r => r.beforeRulebook = true }

/-- Law čl. 57 st. 1–3 with čl. 55 st. 1 and 5, 56, 58 and 59 st. 1 (quoted above). Conditions encoded: the conditions the law
sets are met; both opinions are enclosed, whatever they say; for a public institution's extension or change, the minister
consents. Allows: the minister rules that the conditions are met. -/
def mayVerify : Norm Request Ruling :=
  { source := lawSrc "čl. 57 st. 1"
    enacted := 20100810
    scope := fun r => r.MeetsConditions ∧ r.chamber.isSome = true ∧ r.institute.isSome = true ∧
      (r.extensionOrChange = true → r.publicInstitution = true → r.ministerConsents = true)
    deontic := .permission fun _ c => c.findsConditionsMet = true }

/-- Rulebook čl. 215 st. 2 tač. f with čl. 216 st. 1 and 217 st. 1 (quoted above). Conditions encoded: none beyond the situation
type. Exception: čl. 220. Compliant: the minister rules that the conditions are met only on a request with the chamber's positive
opinion. -/
def chamberPositive : Norm Request Ruling :=
  { source := rulebookSrc "čl. 215 st. 2"
    enacted := 20200130
    scope := fun _ => True
    exceptions := [earlierRequest]
    deontic := .duty fun r c => c.findsConditionsMet = true → r.chamber = some true }

/-- Rulebook čl. 215 st. 2 tač. g, likewise for the public health institute's positive opinion. Condition encoded: 'samo za
javnozdravstvene ustanove'. Exception: čl. 220. -/
def institutePositive : Norm Request Ruling :=
  { source := rulebookSrc "čl. 215 st. 2"
    enacted := 20200130
    scope := fun r => r.publicInstitution = true
    exceptions := [earlierRequest]
    deontic := .duty fun r c => c.findsConditionsMet = true → r.institute = some true }

/-- Witness: a private polyclinic extends its activity to a new specialty and meets every condition of the law; the institute's
opinion is positive, the chamber's negative. -/
def witness : Request :=
  { staff := true, equipment := true, premises := true, medicines := true, safetyStandardsDefined := true,
    safetyStandards := true, wasteManagement := true, usesRadiation := false, radiationApproved := false,
    meetsKindConditions := true, extensionOrChange := true, publicInstitution := false, ministerConsents := false,
    chamber := some false, institute := some true, beforeRulebook := false }

/-- The polyclinic meets the law's conditions and has enclosed the opinions, so the law lets the minister say so; the chamber's
opinion is negative, so the rulebook does not. A bylaw against its law, neither giving way: genuine. -/
theorem conflict : GenuineConflict mayVerify chamberPositive :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [mayVerify, Request.MeetsConditions, witness]),
      ⟨trivial, by simp [chamberPositive, earlierRequest, witness]⟩,
      ⟨true⟩, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The second limb: a canton founds a public institution; the chamber's opinion is positive, the institute's negative. -/
theorem conflict_institute : GenuineConflict mayVerify institutePositive :=
  ⟨{ witness with
      extensionOrChange := false, publicInstitution := true, chamber := some true, institute := some false },
    ⟨Norm.applies_of_no_exceptions rfl (by simp [mayVerify, Request.MeetsConditions, witness]),
      ⟨rfl, by simp [institutePositive, earlierRequest, witness]⟩,
      ⟨true⟩, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: after a positive opinion of the chamber nothing collides on the first limb. -/
theorem no_collision_positive (r : Request) (h : r.chamber = some true) : ¬ Collide mayVerify chamberPositive r :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: a request filed before the rulebook goes on under the earlier rules. -/
theorem no_collision_earlier (r : Request) (h : r.beforeRulebook = true) : ¬ Collide mayVerify chamberPositive r :=
  not_collide_of_defeated_right ⟨earlierRequest, by simp [chamberPositive], h⟩

end BihLaw.Findings.Bih0415
