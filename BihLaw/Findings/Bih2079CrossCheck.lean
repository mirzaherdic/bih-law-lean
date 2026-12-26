import BihLaw.Defeasible

/-!
# BIH-2079, cross-check (MH-1829)

Second formalization, written without reading `BihLaw.Findings.Bih2079` or the finding's explanation
(`docs/method/cross-check.md`).

* Zakon o prostornom uređenju i građenju Županije Posavske (Narodne novine Županije Posavske 6/16, 10/19, 9/24):
  čl. 62 st. 2: "Iznos naknade troškova uređenja građevinskog zemljišta za svaki pojedinačan slučaj utvrđuje se
  posebnim upravnim aktom koji donosi nadležna gradska/općinska služba, na temelju tarife iz odluke
  gradskog/općinskog vijeća o građevinskom zemljištu …"; čl. 127 st. 7: "U postupku izdavanja odobrenja za građenje,
  nadležna gradska/općinska služba kao prethodno pitanje rješava naknadu za uređenje građevinskog zemljišta … Odmah po
  prijemu kompletnog zahtjeva, služba je dužna da utvrdi iznose spomenutih naknada i da izda rješenje investitoru u roku
  od 10 dana o obvezi i uvjetima plaćanja tih naknada."
* FBiH Zakon o građevinskom zemljištu (Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)), čl. 62 st. 3: "… a iznos
  naknade za uređenje gradskog građevinskog zemljišta utvrđuje se rješenjem o urbanističkoj saglasnosti."; čl. 71:
  "Naknadu za uređenje gradskog građevinskog zemljišta plaćaju investitori građevine koja se gradi na tom zemljištu, prema
  jedinici površine objekta za čiju izgradnju se izdaje urbanistička saglasnost."; čl. 72 st. 1: "Naknada iz člana 71. ovog
  zakona utvrđuje se rješenjem o urbanističkoj saglasnosti."

When a consent is issued: čl. 71 st. 1 (the consent is an administrative act issued "kada ne postoji provedbeni planski dokument za to područje"). Where a detailed plan
exists there is no consent, and the federal rule does not speak; the situation asks for `consentIssued`.

The amount for one building is set once, in one act: a separate act issued on the permit application is not the consent, and
the consent is not a separate act. Repeating in one act what the other has already set is not setting it there.

Priority: different legal orders, so neither *specialis* nor *posterior* applies. čl. 62 st. 1 ("Naknada … regulirana je Zakonom o građevinskom zemljištu")
says where the fee is regulated, not that the canton's own next paragraph gives way, so it is not
encoded as `yields`; if it were read so, the cantonal rule would step back.
-/

namespace BihLaw.Findings.Bih2079CrossCheck

open BihLaw

/-- A building and its land, for which the amount of the land development fee is to be set. -/
structure Building where
  /-- The land is town building land (gradsko građevinsko zemljište, FBiH law čl. 2 st. 1), so in an urban area. -/
  townBuildingLand : Bool
  /-- An investor builds a building on that land (FBiH law čl. 71: "investitori građevine koja se gradi na tom
  zemljištu"). -/
  investorBuilds : Bool
  /-- No detailed plan covers the place, so an urban planning consent is issued for the building, not a location
  information. -/
  consentIssued : Bool
  /-- A building permit is needed and the investor's complete application for it has been received. -/
  permitProcedure : Bool
  /-- The land was allotted undeveloped and its user develops the whole of it himself (FBiH law čl. 72 st. 2). -/
  userDevelopsAll : Bool
  /-- The user is released from the fees by the FBiH law's transitional rule (čl. 91, with čl. 63 st. 6). -/
  releasedByArt91 : Bool
  deriving Repr, DecidableEq

/-- The act in which the amount of the fee for this building is set. -/
inductive SettingAct where
  /-- The ruling on the urban planning consent (rješenje o urbanističkoj saglasnosti). -/
  | consentRuling
  /-- An act of its own (rješenje in the permit procedure). -/
  | separate
  deriving Repr, DecidableEq

def cantonSrc : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Županije Posavske",
    gazette := "Narodne novine Županije Posavske 6/16, 10/19, 9/24",
    article := "čl. 62 st. 2, čl. 127 st. 7" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o građevinskom zemljištu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)",
    article := "čl. 62 st. 3, čl. 72 st. 1" }

/-- FBiH law čl. 72 st. 2: "… u kojem slučaju korisnik zemljišta nije dužan da plati naknadu za uređenje zemljišta." -/
def selfDeveloped : Exception Building :=
  { source := { fbihSrc with article := "čl. 72 st. 2" }, holds := fun b => b.userDevelopsAll = true }

/-- FBiH law čl. 91 (čl. 63 st. 6 names it as the only release besides čl. 90): "Dodjela građevinskog zemljišta u skladu
sa članom 90. bit će oslobođena … obaveze plaćanja naknade ukoliko je podnosilac zahtjeva platio takvu naknadu prije …" -/
def released : Exception Building :=
  { source := { fbihSrc with article := "čl. 91 st. 1" }, holds := fun b => b.releasedByArt91 = true }

/-- Zakon o prostornom uređenju i građenju Županije Posavske čl. 62 st. 2, čl. 127 st. 7 (quoted above): the amount of the
development fee is set by a separate act. Conditions: building land in an urban area on which an investor builds and a complete permit application received.
Where no fee is owed there is no amount to set (the exceptions). -/
def separateAct : Norm Building SettingAct :=
  { source := cantonSrc,
    scope := fun b => b.townBuildingLand = true ∧ b.investorBuilds = true ∧ b.permitProcedure = true,
    exceptions := [selfDeveloped, released],
    deontic := .duty fun _ a => a = .separate }

/-- FBiH law čl. 62 st. 3 and čl. 72 st. 1 with čl. 71 (quoted above): the amount is set in the ruling on the urban planning
consent. Conditions: town building land, an investor who builds on it, a consent issued for the building. -/
def inConsent : Norm Building SettingAct :=
  { source := fbihSrc,
    scope := fun b => b.townBuildingLand = true ∧ b.investorBuilds = true ∧ b.consentIssued = true,
    exceptions := [selfDeveloped, released],
    deontic := .duty fun _ a => a = .consentRuling }

/-- An investor owes the fee for a building on town building land without a detailed plan, has the consent and
applies for the building permit with a complete application. -/
def witness : Building :=
  { townBuildingLand := true, investorBuilds := true, consentIssued := true, permitProcedure := true,
    userDevelopsAll := false, releasedByArt91 := false }

theorem unsettled : ¬ Settled separateAct inConsent ∧ ¬ Settled inConsent separateAct :=
  unsettled_of_order_ne (by simp [separateAct, inConsent, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)

/-- In the witness the canton wants the amount in a separate act and the federal law in the consent; one amount
is not set by both, and no rule between the two legal orders reconciles them. -/
theorem conflict : GenuineConflict separateAct inConsent :=
  ⟨witness, ⟨⟨by simp [separateAct, witness], by simp [separateAct, selfDeveloped, released, witness]⟩,
    ⟨by simp [inConsent, witness], by simp [inConsent, selfDeveloped, released, witness]⟩,
    fun _ h => by cases h.1.symm.trans h.2⟩, unsettled⟩

/-- Without a consent (a detailed plan, so a location information) the federal rule does not govern: no conflict. -/
theorem no_conflict_without_consent (b : Building) (h : b.consentIssued = false) :
    ¬ GenuineConflictAt separateAct inConsent b := by
  intro hg
  have := hg.1.2.1.1.2.2
  simp [h] at this

end BihLaw.Findings.Bih2079CrossCheck
