import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1627, cross-check (MH-1491)

Second formalization, written without reading `BihLaw.Findings.Bih1627` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1491 and the text in `corpus/` of the Zakon o prostornom uređenju of Srednjobosanski kanton (11/14, 1/25, "ZPU")
and the FBiH Zakon o upravnom postupku (2/98, 48/99, 61/22, "ZUP").

**The ZUP binds the body.** Čl. 1 st. 1: "Po ovom zakonu dužni su postupati organi uprave Federacije … i organi uprave
kantona, kao i gradske i općinske službe za upravu". A canton may adopt only "dopunska pravila upravnog postupka, koja
moraju biti sukladna ovom zakonu" (čl. 1 st. 2); a question of procedure may be regulated otherwise "samo izuzetno, posebnim
federalnim zakonom" (čl. 2; čl. 3 also speaks of a federal law only).

**The document is a public document on facts of an official record.** ZUP čl. 169 st. 4: official records are those
"ustanovljene zakonom ili drugim propisom"; st. 3: documents on their facts "imaju značaj javne isprave". The cadastre is
set up by law: Zakon o premjeru i katastru zemljišta čl. 9 ("Katastarski operat i planovi … imaju snagu javne isprave")
and čl. 11 (the body issues "kopiju plana, prepis podataka iz katastarskog operata"), and, where the real property cadastre
is established, Zakon o premjeru i katastru nekretnina čl. 9 and čl. 96 ("Izvodi, uvjerenja, kopije i drugi podaci iz
katastra nekretnina imaju značaj javne isprave").

**No clause orders the two.** ZPU čl. 70 st. 1: "U postupku izdavanje urbanističke saglasnosti primjenjuje se Zakon o
upravnom postupku ako ovim zakonom nije drugačije određeno" puts the cantonal rule first; it does not yield, and a canton
cannot so displace the ZUP. The ZUP has no words giving way to a cantonal law. Čl. 69 st. 3 lets the body obtain ex officio
only the consents and conditions of čl. 69 st. 1 tač. c, not the extract.
-/

namespace BihLaw.Findings.Bih1627CrossCheck

open BihLaw

/-- Where the procedure on the request stands. -/
inductive Stage where
  /-- the request has come in and the body examines whether it is complete -/
  | examined
  /-- the applicant was told to complete it, and the time limit passed without that (čl. 65 st. 4) -/
  | notCompletedInTime
  deriving DecidableEq, Repr

/-- A request before an administrative body. -/
structure Request where
  /-- a request for an urban planning consent, filed with the Ministry or the municipal service (ZPU čl. 64 st. 1) -/
  urbanConsentRequest : Bool
  /-- the body decides in an administrative matter on a right, duty or legal interest (ZUP čl. 1 st. 1) -/
  administrativeMatter : Bool
  /-- the extract from the cadastral plan is with the request -/
  extractEnclosed : Bool
  /-- a body of administration or an institution with public powers keeps an official record of the facts the document
  shows (ZUP čl. 158 st. 4, čl. 169 st. 4) -/
  officialRecordKept : Bool
  /-- a special federal law regulates this question of procedure otherwise (ZUP čl. 2, 3) -/
  specialFederalLaw : Bool
  stage : Stage
  deriving DecidableEq, Repr

/-- What the body does about the missing document. -/
structure Conduct where
  /-- it calls on the applicant to complete the request with the document -/
  callsForExtract : Bool
  /-- it dismisses the request because the document was not supplied -/
  turnsDownForLack : Bool
  /-- it obtains the data from the record itself -/
  obtainsExOfficio : Bool
  deriving DecidableEq, Repr

def canton (article : String) : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law
    act := "Zakon o prostornom uređenju"
    gazette := "Službene novine Srednjobosanskog kantona 11/14, 1/25", article }

def zup (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o upravnom postupku"
    gazette := "Službene novine Federacije BiH 2/98, 48/99, 61/22", article }

/-- The request falls under the cantonal rules and lacks the document they prescribe: ZPU čl. 65 st. 1: "Zahtjev za
izdavanje urbanističke saglasnosti sadrži: … c) izvod iz katastarskog plana, s brojevima parcele ili podacima o postojećoj
građevini". -/
def LacksExtract (r : Request) : Prop :=
  r.urbanConsentRequest = true ∧ r.extractEnclosed = false

/-- ZPU čl. 65 st. 3: the bodies "obavezni su, u roku od 15 dana nakon prijema zahtjeva …, izvijestiti podnosioca zahtjeva
o osnovanosti zahtjeva i potrebi njegove dopune". A request without a part čl. 65 st. 1 prescribes needs completing, and st. 4
gives the notice its consequence, so to tell the applicant so is to require the part. -/
def callToComplete : Norm Request Conduct :=
  { source := canton "čl. 65 st. 3"
    scope := fun r => LacksExtract r ∧ r.stage = .examined
    deontic := .duty fun _ c => c.callsForExtract = true }

/-- ZPU čl. 65 st. 4: "Ako podnosilac zahtjeva ne dopuni zahtjev u roku od 30 dana, rješenjem će se odbaciti zahtjev za
izdavanje urbanističke saglasnosti." -/
def turnDown : Norm Request Conduct :=
  { source := canton "čl. 65 st. 4"
    scope := fun r => LacksExtract r ∧ r.stage = .notCompletedInTime
    deontic := .duty fun _ c => c.turnsDownForLack = true }

/-- ZUP čl. 2: "Pojedina pitanja postupka za određenu upravnu oblast mogu se samo izuzetno, posebnim federalnim zakonom,
urediti drukčije nego što su uređena ovim zakonom". A cantonal law is not such a law. -/
def federalSpecialProcedure : Exception Request :=
  { source := zup "čl. 2", holds := fun r => r.specialFederalLaw = true }

/-- ZUP čl. 158 st. 4: "Prilikom rješavanja u upravnom postupku ne smije se od stranaka zahtijevati da pribavljaju uvjerenja
i druge javne isprave o činjenicama o kojima organi uprave i institucije iz člana (1) stav (3) ovog zakona vode službene
evidencije. Podaci o tim činjenicama pribavljaju se po službenoj dužnosti." Čl. 14 and čl. 134 st. 3 repeat the second
sentence. The document is required of the party when the body calls for it, and also when the request fails for want of it. -/
def noPublicDocuments : Norm Request Conduct :=
  { source := zup "čl. 158 st. 4"
    scope := fun r => r.administrativeMatter = true ∧ r.officialRecordKept = true
    exceptions := [federalSpecialProcedure]
    deontic := .duty fun r c => c.callsForExtract = false ∧ c.turnsDownForLack = false ∧
      (r.extractEnclosed = false → c.obtainsExOfficio = true) }

theorem zupApplies {r : Request} (ha : r.administrativeMatter = true) (ho : r.officialRecordKept = true)
    (hf : r.specialFederalLaw = false) : noPublicDocuments.applies r :=
  ⟨⟨ha, ho⟩, by simp [noPublicDocuments, federalSpecialProcedure, hf]⟩

/-- Wherever the document is missing and its facts are in an official record, the call for it breaks čl. 158 st. 4. -/
theorem conflict_at {r : Request} (hl : LacksExtract r) (hs : r.stage = .examined) (ha : r.administrativeMatter = true)
    (ho : r.officialRecordKept = true) (hf : r.specialFederalLaw = false) :
    GenuineConflictAt callToComplete noPublicDocuments r := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hl, hs⟩, zupApplies ha ho hf, fun c ⟨h, h', _⟩ => ?_⟩,
    unsettled_of_order_ne (by simp [callToComplete, noPublicDocuments, canton, zup]) id id⟩
  exact Bool.noConfusion (h.symm.trans h')

/-- The same after the time limit: the body may not let the request fail for want of the document. -/
theorem conflict_turnDown_at {r : Request} (hl : LacksExtract r) (hs : r.stage = .notCompletedInTime)
    (ha : r.administrativeMatter = true) (ho : r.officialRecordKept = true) (hf : r.specialFederalLaw = false) :
    GenuineConflictAt turnDown noPublicDocuments r := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ⟨hl, hs⟩, zupApplies ha ho hf, fun c ⟨h, _, h', _⟩ => ?_⟩,
    unsettled_of_order_ne (by simp [turnDown, noPublicDocuments, canton, zup]) id id⟩
  exact Bool.noConfusion (h.symm.trans h')

/-- An investor asks the municipal service for an urban planning consent for a house on a parcel they name, outside the areas
of detailed plans (ZPU čl. 67 st. 4), and encloses all but the extract from the cadastral plan. -/
def witness : Request :=
  { urbanConsentRequest := true, administrativeMatter := true, extractEnclosed := false, officialRecordKept := true
    specialFederalLaw := false, stage := .examined }

/-- **The conflict.** ZPU čl. 65 st. 3 makes the service tell the investor to complete the request with the extract; ZUP čl. 158
st. 4 forbids asking for it and makes the service obtain the data from the cadastre. -/
theorem conflict : GenuineConflict callToComplete noPublicDocuments :=
  ⟨witness, conflict_at ⟨rfl, rfl⟩ rfl rfl rfl rfl⟩

/-- The second half of the claim: once the time limit has passed, the canton makes the body turn the request down. -/
theorem conflict_turnDown : GenuineConflict turnDown noPublicDocuments :=
  ⟨{ witness with stage := .notCompletedInTime }, conflict_turnDown_at ⟨rfl, rfl⟩ rfl rfl rfl rfl⟩

/-- Control: with the document enclosed the canton asks for nothing more, and nothing collides. -/
theorem no_collision_when_enclosed {r : Request} (h : r.extractEnclosed = true) :
    ¬ Collide callToComplete noPublicDocuments r ∧ ¬ Collide turnDown noPublicDocuments r := by
  constructor <;> exact fun hc => Bool.noConfusion (h.symm.trans hc.1.1.1.2)

/-- Control: were the matter regulated otherwise by a special federal law, čl. 158 st. 4 would give way (čl. 2). -/
theorem no_collision_under_federal_law {r : Request} (h : r.specialFederalLaw = true) :
    ¬ Collide callToComplete noPublicDocuments r ∧ ¬ Collide turnDown noPublicDocuments r :=
  have hd : noPublicDocuments.Defeated r := ⟨federalSpecialProcedure, by simp [noPublicDocuments], h⟩
  ⟨not_collide_of_defeated_right hd, not_collide_of_defeated_right hd⟩

end BihLaw.Findings.Bih1627CrossCheck
