import BihLaw.Defeasible

/-!
# BIH-2082, cross-check (MH-1829)

Second formalization, written without reading `BihLaw.Findings.Bih2082` or the finding's explanation
(`docs/method/cross-check.md`).

* Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde (Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26):
  čl. 60 st. 2: "Iznos naknade troškova uređenja građevinskog zemljišta za svaki pojedinačan slučaj se utvrđuje posebnim
  upravnim aktom koji donosi nadležni organ Kantona ili nadležna služba jedinice lokalne samouprave na temelju tarife …";
  čl. 115 st. 7: "U postupku izdavanja odobrenja za građenje, nadležni organ kao prethodno pitanje rješava naknadu za
  uređenje građevinskog zemljišta … Odmah po prijemu kompletnog zahtjeva, organ je dužan da utvrdi iznose spomenutih
  naknada i da izda rješenje investitoru u roku od 10 dana …"; its last sentence is an exception (`garageOrKiosk`):
  "Izuzetno, za objekte iz člana 109. stav (1) alineja 5. … individualne garaže, spremišta i drvarnice bruto površine do
  40 m² …, te za objekte iz alineje 8, … montažne objekte i kioske gotove konstrukcije do 12 m², naknada … će se
  obračunavati u postupku izdavanja lokacijske informacije, odnosno urbanističke saglasnosti."
* FBiH Zakon o građevinskom zemljištu (Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)), čl. 62 st. 3: "… a iznos
  naknade za uređenje gradskog građevinskog zemljišta utvrđuje se rješenjem o urbanističkoj saglasnosti."; čl. 71:
  "Naknadu za uređenje gradskog građevinskog zemljišta plaćaju investitori građevine koja se gradi na tom zemljištu, prema
  jedinici površine objekta za čiju izgradnju se izdaje urbanistička saglasnost."; čl. 72 st. 1: "Naknada iz člana 71. ovog
  zakona utvrđuje se rješenjem o urbanističkoj saglasnosti."

When a consent is issued: čl. 69 st. 1 (the consent is an administrative act issued "kada ne postoji adekvatan provedbeni plan za to područje"). Where a detailed plan
exists there is no consent, and the federal rule does not speak; the situation asks for `consentIssued`.

The amount for one building is set once, in one act: a separate act issued on the permit application is not the consent, and
the consent is not a separate act. Repeating in one act what the other has already set is not setting it there.

Priority: different legal orders, so neither *specialis* nor *posterior* applies. čl. 60 st. 1 ("Naknada … regulirana je Zakonom o građevinskom zemljištu")
says where the fee is regulated, not that the canton's own next paragraph gives way, so it is not
encoded as `yields`; if it were read so, the cantonal rule would step back.
-/

namespace BihLaw.Findings.Bih2082CrossCheck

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
  /-- A garage, store or woodshed up to 40 m², or a prefabricated building or kiosk up to 12 m² (čl. 115 st. 7, last
  sentence). -/
  garageOrKiosk : Bool
  deriving Repr, DecidableEq

/-- The act in which the amount of the fee for this building is set. -/
inductive SettingAct where
  /-- The ruling on the urban planning consent (rješenje o urbanističkoj saglasnosti). -/
  | consentRuling
  /-- An act of its own (rješenje in the permit procedure). -/
  | separate
  deriving Repr, DecidableEq

def cantonSrc : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law,
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26",
    article := "čl. 60 st. 2, čl. 115 st. 7" }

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

/-- čl. 115 st. 7, last sentence: for garages, stores, woodsheds and kiosks the fee "će se obračunavati u postupku izdavanja
lokacijske informacije, odnosno urbanističke saglasnosti". -/
def kiosk : Exception Building :=
  { source := { cantonSrc with article := "čl. 115 st. 7" }, holds := fun b => b.garageOrKiosk = true }

/-- Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde čl. 60 st. 2, čl. 115 st. 7 (quoted above): the amount of the
development fee is set by a separate act. Conditions: building land in an urban area on which an investor builds and a complete permit application received.
Where no fee is owed there is no amount to set (the exceptions). -/
def separateAct : Norm Building SettingAct :=
  { source := cantonSrc,
    scope := fun b => b.townBuildingLand = true ∧ b.investorBuilds = true ∧ b.permitProcedure = true,
    exceptions := [selfDeveloped, released, kiosk],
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
    userDevelopsAll := false, releasedByArt91 := false, garageOrKiosk := false }

theorem unsettled : ¬ Settled separateAct inConsent ∧ ¬ Settled inConsent separateAct :=
  unsettled_of_order_ne (by simp [separateAct, inConsent, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)

/-- In the witness the canton wants the amount in a separate act and the federal law in the consent; one amount
is not set by both, and no rule between the two legal orders reconciles them. -/
theorem conflict : GenuineConflict separateAct inConsent :=
  ⟨witness, ⟨⟨by simp [separateAct, witness], by simp [separateAct, selfDeveloped, released, kiosk, witness]⟩,
    ⟨by simp [inConsent, witness], by simp [inConsent, selfDeveloped, released, witness]⟩,
    fun _ h => by cases h.1.symm.trans h.2⟩, unsettled⟩

/-- For a garage or kiosk of čl. 115 st. 7, last sentence, the cantonal rule steps back: no conflict there. -/
theorem no_conflict_for_kiosk (b : Building) (h : b.garageOrKiosk = true) :
    ¬ GenuineConflictAt separateAct inConsent b :=
  not_genuine_of_defeated (Or.inl ⟨kiosk, by simp [separateAct], h⟩)

/-- Without a consent (a detailed plan, so a location information) the federal rule does not govern: no conflict. -/
theorem no_conflict_without_consent (b : Building) (h : b.consentIssued = false) :
    ¬ GenuineConflictAt separateAct inConsent b := by
  intro hg
  have := hg.1.2.1.1.2.2
  simp [h] at this

end BihLaw.Findings.Bih2082CrossCheck
