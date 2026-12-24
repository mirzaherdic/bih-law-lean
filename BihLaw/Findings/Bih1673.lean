import BihLaw.Defeasible

/-!
# BIH-1673: verification of a pharmacy (health care institution) after an unfavourable opinion: open under the laws (FBiH Zakon o zdravstvenoj zaštiti čl. 56, 57; Zakon o apotekarskoj djelatnosti čl. 12 st. 1) vs barred by the rulebook, which asks for a 'pozitivno mišljenje' (FBiH pharmacy rulebook 44/12 čl. 41 st. 2, 45 st. 1, 46 st. 1)

Formalized in MH-1244. The twins BIH-0389 and BIH-0415 were left unproved by MH-646 and MH-667 because the law does not say
that the minister *must* find the conditions met after a negative opinion. This module does not need that: it asks only whether
the law *lets* the minister do so.

Zakon o zdravstvenoj zaštiti (Službene novine Federacije BiH 46/10, 75/13).
* Čl. 57 st. 1: 'Zdravstvena ustanova može obavljati zdravstvenu djelatnost, ako nadležno ministarstvo zdravstva rješenjem
  utvrdi da su ispunjeni uslovi propisani zakonom za obavljanje zdravstvene djelatnosti.' St. 3: for institutions of čl. 53
  st. 4–6 (pharmacies among them) 'ispunjenost uslova … rješenjem utvrđuje nadležni kantonalni ministar'.
* Čl. 56 st. 1: the founder is obliged 'da priloži mišljenje o opravdanosti osnivanja'; st. 2: the public health institute and
  the chamber give it. Čl. 222 st. 1 alineja 3: the chambers 'daju mišljenje … kantonalnom ministru o opravdanosti … početka …
  rada zdravstvenih ustanova'.
* Čl. 162 st. 1 tač. 9, for private practice: 'da pribavi pozitivno mišljenje nadležne komore'. Čl. 59 st. 1, for a change of
  activity of a public institution: 'ne može se obaviti bez saglasnosti nadležnog ministra'.

Zakon o apotekarskoj djelatnosti (Službene novine Federacije BiH 40/10).
* Čl. 12 st. 1: 'Apoteka zdravstvena ustanova može obavljati apotekarsku djelatnost, ako ispunjava uslove propisane ovim
  zakonom, i to:' six items: staff; premises and equipment; medicines; safety standards; pharmaceutical waste; 'zadovoljene
  geografske i demografske kriterije'. No opinion is among them.
* St. 4: the federal minister sets by rulebook 'bliže uslove u pogledu prostora, opreme i kadra, kao i kriterije za osnivanje
  i obavljanje apotekarske djelatnosti … iz stava 1. ovog člana'.
* Čl. 20 st. 1 tač. 9, for private practice: 'da pribavi pozitivno mišljenje nadležne komore'.

Rulebook (Službene novine Federacije BiH 44/12, 23/13, 27/14, 36/19).
* Čl. 41 st. 2: with the request are enclosed 'pozitivno mišljenje nadležne farmaceutske komore izdato u smislu člana 56.
  Zakona o zdravstvenoj zaštiti' and 'pozitivno mišljenje zavoda za javno zdravstvo kantona …, samo u slučaju osnivanja apoteke
  kao javno-zdravstvene ustanove'.
* Čl. 45 st. 1: the commission is appointed 'po prijemu uredno dokumentiranih zahtjeva iz čl. 41'; čl. 46 st. 1: the ruling is
  made 'na osnovu podnijetog dokumentiranog zahtjeva iz čl. 41', or the request is refused.

**The readings.**
* The laws do not make a favourable opinion a condition for an institution. Both ask for a 'pozitivno mišljenje' where they
  want one (private practice) and for a 'saglasnost' where a body has a veto; čl. 56 asks for a 'mišljenje'. The list of
  čl. 12 st. 1 is closed ('i to:'). So a minister who has the opinions and finds the six conditions met may say so, whatever
  weight the opinions carry (the certified BIH-0842 reads 'mišljenje' against 'pozitivno mišljenje' the same way).
* Čl. 12 st. 4 does not let the rulebook add the condition: it details the conditions and criteria 'iz stava 1.', and the
  criteria there are the geographic and demographic ones (rulebook čl. 3–5). The rulebook itself rests the opinion on čl. 56,
  not on čl. 12.
* Without the positive opinion the request is not the documented request of čl. 41, so the rulebook bars a favourable ruling.

Modelling choices.
* Situation: a founder's request for a pharmacy institution. Conduct: whether the minister rules that the conditions are met.
* The laws' norm takes both opinions as enclosed (čl. 56 st. 1–2, as in BIH-1672), whatever they say.
* `conflict` rests on the chamber's opinion alone; `conflict_institute` on the institute's, for a public pharmacy.
-/

namespace BihLaw.Findings.Bih1673

/-- A founder's request to verify a pharmacy as a health care institution. -/
structure Request where
  /-- Staff (pharmacy law čl. 12 st. 1 tač. 1). -/
  staff : Bool
  /-- Premises and equipment (tač. 2). -/
  premisesAndEquipment : Bool
  /-- Kinds and quantities of medicines and medical devices (tač. 3). -/
  medicines : Bool
  /-- System of safety standards (tač. 4). -/
  safetyStandards : Bool
  /-- System of pharmaceutical waste management (tač. 5). -/
  wasteManagement : Bool
  /-- Geographic and demographic criteria (tač. 6). -/
  geographicAndDemographic : Bool
  /-- The chamber's opinion: not enclosed, or enclosed and positive (`some true`) or negative (`some false`). -/
  chamber : Option Bool
  /-- The public health institute's opinion, likewise. -/
  institute : Option Bool
  /-- The pharmacy is founded as a public health institution. -/
  publicInstitution : Bool
  /-- The request was filed before the rulebook entered into force (rulebook čl. 52). -/
  beforeRulebook : Bool
  deriving Repr

/-- The six conditions of pharmacy law čl. 12 st. 1. -/
def Request.MeetsConditions (r : Request) : Prop :=
  r.staff = true ∧ r.premisesAndEquipment = true ∧ r.medicines = true ∧ r.safetyStandards = true ∧
    r.wasteManagement = true ∧ r.geographicAndDemographic = true

/-- What the cantonal minister does. -/
structure Ruling where
  /-- The minister rules that the conditions are met. -/
  findsConditionsMet : Bool
  deriving DecidableEq, Repr

def pharmacyLaw : String := "Zakon o apotekarskoj djelatnosti"

def healthLawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o zdravstvenoj zaštiti",
    gazette := "Službene novine Federacije BiH 46/10, 75/13", article }

def rulebookSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o bližim uvjetima u pogledu prostora, opreme i kadra, kriterijima za osnivanje i obavljanje apotekarske djelatnosti u svim organizacionim oblicima, kao i načinu i postupku njihove verifikacije",
    gazette := "Službene novine Federacije BiH 44/12, 23/13, 27/14, 36/19", article }

/-- Rulebook čl. 52: requests started before it entered into force 'nastavit će se prema ranijim propisima'. -/
def earlierRequest : Exception Request :=
  { source := rulebookSrc "čl. 52", holds := fun r => r.beforeRulebook = true }

/-- Health care law čl. 57 st. 1 and 3 with čl. 56 st. 1–2 and pharmacy law čl. 12 st. 1 (quoted above). Conditions encoded:
the six conditions the law sets are met and both opinions are enclosed, whatever they say. Yields to the pharmacy law
(its čl. 13: 'ako drugačije nije uređeno ovim zakonom'), not to its bylaws. Allows: the minister rules that the conditions are
met. -/
def mayVerify : Norm Request Ruling :=
  { source := healthLawSrc "čl. 57 st. 1"
    enacted := 20100810
    scope := fun r => r.MeetsConditions ∧ r.chamber.isSome = true ∧ r.institute.isSome = true
    yields := fun src => src.act = pharmacyLaw
    deontic := .permission fun _ c => c.findsConditionsMet = true }

/-- Rulebook čl. 41 st. 2 alineja 16 with čl. 45 st. 1 and 46 st. 1 (quoted above). Conditions encoded: none beyond the
situation type. Exception: čl. 52. Compliant: the minister rules that the conditions are met only on a request with the
chamber's positive opinion. -/
def chamberPositive : Norm Request Ruling :=
  { source := rulebookSrc "čl. 41 st. 2"
    enacted := 20120531
    scope := fun _ => True
    exceptions := [earlierRequest]
    deontic := .duty fun r c => c.findsConditionsMet = true → r.chamber = some true }

/-- Rulebook čl. 41 st. 2 alineja 17, likewise for the public health institute's positive opinion. Conditions encoded: the
pharmacy is founded as a public institution. Exception: čl. 52. -/
def institutePositive : Norm Request Ruling :=
  { source := rulebookSrc "čl. 41 st. 2"
    enacted := 20120531
    scope := fun r => r.publicInstitution = true
    exceptions := [earlierRequest]
    deontic := .duty fun r c => c.findsConditionsMet = true → r.institute = some true }

/-- Witness: a company's pharmacy meets the six conditions; the institute's opinion is positive, the chamber's negative. -/
def witness : Request :=
  { staff := true, premisesAndEquipment := true, medicines := true, safetyStandards := true, wasteManagement := true,
    geographicAndDemographic := true, chamber := some false, institute := some true, publicInstitution := false,
    beforeRulebook := false }

/-- In the witness every condition the laws set is met and the opinions are enclosed, so the minister may rule that the
pharmacy can work; the chamber's opinion is negative, so the rulebook does not let the minister. A bylaw against a law, and
the law gives way only to the pharmacy law: genuine. -/
theorem conflict : GenuineConflict mayVerify chamberPositive :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, rfl, rfl⟩,
      ⟨trivial, by simp [chamberPositive, earlierRequest, witness]⟩,
      ⟨true⟩, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (by simp [mayVerify, chamberPositive, rulebookSrc, pharmacyLaw]) (fun h => h)⟩

/-- The second limb: a municipality founds a public pharmacy; the chamber's opinion is positive, the institute's negative. -/
theorem conflict_institute : GenuineConflict mayVerify institutePositive :=
  ⟨{ witness with chamber := some true, institute := some false, publicInstitution := true },
    ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, rfl, rfl⟩,
      ⟨rfl, by simp [institutePositive, earlierRequest, witness]⟩,
      ⟨true⟩, rfl, fun h => absurd (h rfl) (by decide)⟩,
    unsettled_of_rank_ne (by decide) (by simp [mayVerify, institutePositive, rulebookSrc, pharmacyLaw]) (fun h => h)⟩

/-- Control: after a positive opinion of the chamber nothing collides on the first limb. -/
theorem no_collision_positive (r : Request) (h : r.chamber = some true) : ¬ Collide mayVerify chamberPositive r :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => h

/-- Control: a request filed before the rulebook goes on under the earlier rules. -/
theorem no_collision_earlier (r : Request) (h : r.beforeRulebook = true) : ¬ Collide mayVerify chamberPositive r :=
  not_collide_of_defeated_right ⟨earlierRequest, by simp [chamberPositive], h⟩

end BihLaw.Findings.Bih1673
