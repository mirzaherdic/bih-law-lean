import BihLaw.Defeasible

/-!
# BIH-2084, cross-check (MH-1829)

Second formalization, written without reading `BihLaw.Findings.Bih2084` or the finding's explanation
(`docs/method/cross-check.md`).

* Zakon o prostornom uređenju (Službene novine Srednjobosanskog kantona 11/14, 1/25):
  čl. 91 st. 2: "Iznos naknade troškova uređenja građevinskog zemljišta i ostalih troškova iz stava (5) člana 69. ovoga
  zakona za svaki pojedinačan slučaj utvrđuje se posebnim aktom koji donosi Ministarstvo ili nadležna općinska služba.";
  čl. 69 st. 5: "Urbanistička saglasnost sadrži i određenje da će se o obavezi plaćanja troškova uređenja građevinskog
  zemljišta, ako se građenje obavlja na neuređenom građevinskom zemljištu, … odlučiti zaključkom."
  So the consent itself only announces the later act; it does not set the amount. čl. 91 st. 2 covers every case, čl. 69
  st. 5 the undeveloped land; the witness is on undeveloped land, where both speak (`conflict_developed`: also without
  čl. 69 st. 5). Building on such land with a consent is allowed (čl. 86 st. 3, čl. 90).
* FBiH Zakon o građevinskom zemljištu (Službene novine Federacije BiH 67/05, 94/18 (presuda Ustavnog suda FBiH)), čl. 62 st. 3: "… a iznos
  naknade za uređenje gradskog građevinskog zemljišta utvrđuje se rješenjem o urbanističkoj saglasnosti."; čl. 71:
  "Naknadu za uređenje gradskog građevinskog zemljišta plaćaju investitori građevine koja se gradi na tom zemljištu, prema
  jedinici površine objekta za čiju izgradnju se izdaje urbanistička saglasnost."; čl. 72 st. 1: "Naknada iz člana 71. ovog
  zakona utvrđuje se rješenjem o urbanističkoj saglasnosti."

When a consent is issued: čl. 62 st. 1 and čl. 67 st. 3, 4 (the consent is an administrative act; none is issued where a detailed plan is in force). Where a detailed plan
exists there is no consent, and the federal rule does not speak; the situation asks for `consentIssued`.

The amount for one building is set once, in one act: a separate act is not the consent, and
the consent is not a separate act. Repeating in one act what the other has already set is not setting it there.

Priority: different legal orders, so neither *specialis* nor *posterior* applies. čl. 91 st. 1 ("Naknada … regulisana je propisima o građevinskom zemljištu")
says where the fee is regulated, not that the canton's own next paragraph gives way, so it is not
encoded as `yields`; if it were read so, the cantonal rule would step back.
-/

namespace BihLaw.Findings.Bih2084CrossCheck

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
  /-- The land is not yet developed (neuređeno građevinsko zemljište). -/
  undeveloped : Bool
  /-- The land was allotted undeveloped and its user develops the whole of it himself (FBiH law čl. 72 st. 2). -/
  userDevelopsAll : Bool
  /-- The user is released from the fees by the FBiH law's transitional rule (čl. 91, with čl. 63 st. 6). -/
  releasedByArt91 : Bool
  deriving Repr, DecidableEq

/-- The act in which the amount of the fee for this building is set. -/
inductive SettingAct where
  /-- The ruling on the urban planning consent (rješenje o urbanističkoj saglasnosti). -/
  | consentRuling
  /-- An act of its own (the conclusion or other separate act announced in the consent). -/
  | separate
  deriving Repr, DecidableEq

def cantonSrc : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o prostornom uređenju",
    gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25",
    article := "čl. 91 st. 2, čl. 69 st. 5" }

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

/-- Zakon o prostornom uređenju čl. 91 st. 2, čl. 69 st. 5 (quoted above): the amount of the
development fee is set by a separate act. Conditions: building land in an urban area on which an investor builds.
Where no fee is owed there is no amount to set (the exceptions). -/
def separateAct : Norm Building SettingAct :=
  { source := cantonSrc,
    scope := fun b => b.townBuildingLand = true ∧ b.investorBuilds = true,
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
builds on it while the municipality develops it. -/
def witness : Building :=
  { townBuildingLand := true, investorBuilds := true, consentIssued := true, undeveloped := true,
    userDevelopsAll := false, releasedByArt91 := false }

theorem unsettled : ¬ Settled separateAct inConsent ∧ ¬ Settled inConsent separateAct :=
  unsettled_of_order_ne (by simp [separateAct, inConsent, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)

/-- In the witness the canton wants the amount in a separate act and the federal law in the consent; one amount
is not set by both, and no rule between the two legal orders reconciles them. -/
theorem conflict : GenuineConflict separateAct inConsent :=
  ⟨witness, ⟨⟨by simp [separateAct, witness], by simp [separateAct, selfDeveloped, released, witness]⟩,
    ⟨by simp [inConsent, witness], by simp [inConsent, selfDeveloped, released, witness]⟩,
    fun _ h => by cases h.1.symm.trans h.2⟩, unsettled⟩

/-- The conflict does not rest on čl. 69 st. 5: on developed land čl. 91 st. 2 alone gives the same collision. -/
theorem conflict_developed : GenuineConflictAt separateAct inConsent { witness with undeveloped := false } :=
  ⟨⟨⟨by simp [separateAct, witness], by simp [separateAct, selfDeveloped, released, witness]⟩,
    ⟨by simp [inConsent, witness], by simp [inConsent, selfDeveloped, released, witness]⟩,
    fun _ h => by cases h.1.symm.trans h.2⟩, unsettled⟩

/-- Without a consent (a detailed plan, so a location information) the federal rule does not govern: no conflict. -/
theorem no_conflict_without_consent (b : Building) (h : b.consentIssued = false) :
    ¬ GenuineConflictAt separateAct inConsent b := by
  intro hg
  have := hg.1.2.1.1.2.2
  simp [h] at this

end BihLaw.Findings.Bih2084CrossCheck
