import BihLaw.Defeasible

/-!
# BIH-0751, cross-check (MH-1128)

Written from the articles, without the first module. Houses, small business buildings and the works of čl. 109 get a
completion certificate ('uvjerenje o završetku objekta') and no use permit ('odobrenje za upotrebu') (čl. 129 st. 2);
the inspector must ban the use of every building without a use permit, except those of čl. 135 st. 1 and 2 (čl. 162
st. 1).
-/

namespace BihLaw.Findings.Bih0751CrossCheck

/-- Zakon o prostornom uređenju i građenju BPK Goražde: the consolidated text 7/13 with 16/13, 6/15, 7/17, 8/22,
11/24 and 7/26 applied (`corpus/canton-bosansko-podrinjski/zakon-o-prostornom-uredjenju-i-gradjenju`). -/
def src (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski"
    rank := .law
    act := "Zakon o prostornom uređenju i građenju Bosansko-podrinjskog kantona Goražde"
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 7/13 (Prečišćeni tekst of 15/09 and 4/13), 16/13, 6/15, 7/17, 8/22, 11/24, 7/26"
    article := article }

/-- The municipalities of čl. 135 st. 1. -/
inductive Municipality where
  | gorazde
  | focaUstikolina
  | palePraca

/-- The classes čl. 129 st. 2 names, and the rest. -/
inductive BuildingClass where
  /-- 'individualni stambeni' or 'stambeno-poslovni' object (čl. 2 st. 1 tač. 32, 33) -/
  | individualHouse
  /-- 'poslovni objekat', with its useful area in m² -/
  | business (usefulAreaM2 : Nat)
  /-- 'zahvat u prostoru definisan članom 109' -/
  | article109Work
  | other

/-- A finished building in use. -/
structure Building where
  cls : BuildingClass
  municipality : Municipality
  /-- Day it was entered in the cadastre (`YYYYMMDD`), if it was. -/
  cadastre : Option Nat
  buildingPermit : Bool
  /-- 'uvjerenje o završetku objekta' issued after the technical inspection -/
  completionCertificate : Bool
  /-- 'odobrenje za upotrebu' obtained -/
  usePermit : Bool
  /-- Its purpose was changed, which needs a use permit for the new purpose (čl. 139 st. 1). -/
  purposeChanged : Bool

/-- What becomes of its use. -/
inductive Outcome where
  | usedUndisturbed
  | useBanned
  deriving DecidableEq

/-- Čl. 129 st. 2: 'individualne stambene i stambeno-poslovne objekte, poslovne objekte korisne površine do 100 m², te
zahvate u prostoru definisane članom 109'. -/
def CertificateClass : BuildingClass → Prop
  | .individualHouse => True
  | .business a => a ≤ 100
  | .article109Work => True
  | .other => False

/-- Čl. 135 st. 1: entered in the cadastre 'do 01.09.1975. godine u Općini Goražde, do 01.01.1983. godine u Općini
Foča–Ustikolina i do 10.11.2000. godine u Općini Pale - Prača'. -/
def cadastreLimit : Municipality → Nat
  | .gorazde => 19750901
  | .focaUstikolina => 19830101
  | .palePraca => 20001110

/-- The buildings of čl. 135 st. 1 and 2; st. 2: entered later, 'a do stupanja na snagu ovog Zakona' (6. 1. 2010),
'ukoliko posjeduju odobrenje za građenje'. -/
def OldBuilding (b : Building) : Prop :=
  match b.cadastre with
  | none => False
  | some d => d ≤ cadastreLimit b.municipality ∨ (d < 20100106 ∧ b.buildingPermit = true)

/-- Čl. 129 st. 2: "Izuzetno od prethodnog stava, za individualne stambene i stambeno-poslovne objekte, poslovne objekte
korisne površine do 100 m², te zahvate u prostoru definisane članom 109. Ovog Zakona, izdaje se uvjerenje o završetku
objekta nakon izvršenog tehničkog pregleda." St. 1 makes the start of use depend on the use permit; st. 2 is the
exception to it, and čl. 169 st. 1 punishes use 'bez odobrenja za upotrebu, odnosno uvjerenja o završetku objekta': with
the certificate the building may be used without a use permit. Čl. 139 st. 1 takes a changed purpose out. -/
def useOnCertificate : Norm Building Outcome :=
  { source := src "čl. 129 st. 2 (with čl. 129 st. 1, čl. 169 st. 1)"
    enacted := 20100106
    scope := fun b => CertificateClass b.cls ∧ b.completionCertificate = true ∧ b.usePermit = false
    exceptions := [{ source := src "čl. 139 st. 1", holds := fun b => b.purposeChanged = true }]
    deontic := .permission fun _ c => c = .usedUndisturbed }

/-- Čl. 162 st. 1, first indent: "Inspektor ima pravo i dužnost rješenjem narediti zabranu upotrebe građevine ili njenog
dijela u slučaju - da nije pribavljeno odobrenje za upotrebu za građevinu ili njen dio, osim za građevine iz člana 135.
stavovi 1. i 2. ovog Zakona". The exception is in the article itself, so it is in `scope`. The certificate is not
mentioned. The second indent (a danger to life and health) is another ground, not modelled. -/
def banWithoutUsePermit : Norm Building Outcome :=
  { source := src "čl. 162 st. 1"
    enacted := 20100106
    scope := fun b => b.usePermit = false ∧ ¬ OldBuilding b
    deontic := .duty fun _ c => c = .useBanned }

/-- An individual house in Goražde built with a permit, entered in the cadastre in 2020, with its certificate. -/
def newHouse : Building :=
  { cls := .individualHouse, municipality := .gorazde, cadastre := some 20200601, buildingPermit := true,
    completionCertificate := true, usePermit := false, purposeChanged := false }

/-- A house in the cadastre since 1970, later rebuilt with a permit and given a certificate: čl. 129 only. -/
def rebuiltOldHouse : Building := { newHouse with cadastre := some 19700601 }

/-- A new hotel without a use permit: čl. 162 only. -/
def hotel : Building := { newHouse with cls := .other, completionCertificate := false }

/-- The conditions cross, but only through the old buildings čl. 162 itself excepts. -/
theorem unsettled : ¬ Settled useOnCertificate banWithoutUsePermit ∧
    ¬ Settled banWithoutUsePermit useOnCertificate :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := rebuiltOldHouse)
      (by simp [useOnCertificate, rebuiltOldHouse, newHouse, CertificateClass])
      (by simp [banWithoutUsePermit, rebuiltOldHouse, newHouse, OldBuilding, cadastreLimit]))
    (not_moreSpecific_of (t := hotel)
      (by simp [banWithoutUsePermit, hotel, newHouse, OldBuilding, cadastreLimit])
      (by simp [useOnCertificate, hotel, newHouse, CertificateClass]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Witness: an individual house in Goražde built with a permit and entered in the cadastre in 2020, with its completion
certificate. Čl. 129 st. 2 gives it that certificate instead of a use permit, so it may be used; no use permit was
obtained and it is no old building of čl. 135, so čl. 162 st. 1 as written obliges the inspector to ban its use. -/
theorem conflict : GenuineConflict useOnCertificate banWithoutUsePermit :=
  ⟨newHouse,
    ⟨⟨by simp [useOnCertificate, newHouse, CertificateClass], by simp [useOnCertificate, newHouse]⟩,
      Norm.applies_of_no_exceptions rfl
        (by simp [banWithoutUsePermit, newHouse, OldBuilding, cadastreLimit]),
      .usedUndisturbed, rfl, by simp⟩,
    unsettled⟩

/-! ## How far the result rests on the wording of čl. 162 -/

/-- Čl. 162 read so that 'odobrenje za upotrebu' includes the certificate that replaces it. -/
def banWithoutEither : Norm Building Outcome :=
  { banWithoutUsePermit with
    scope := fun b => b.usePermit = false ∧ b.completionCertificate = false ∧ ¬ OldBuilding b }

/-- On that reading nothing collides. The act's words speak against it: it writes 'odobrenje za upotrebu, odnosno
uvjerenje' where it means both (čl. 129 st. 5, 129a st. 1, 130 st. 1, 131 st. 4, 134 st. 9, 169 st. 1), and čl. 137 st. 2
extends only čl. 129 to 136 to the certificate. -/
theorem no_conflict_if_certificate_included : ¬ GenuineConflict useOnCertificate banWithoutEither := by
  intro ⟨s, ⟨ha, hb, _⟩, _⟩
  have h1 : s.completionCertificate = true := ha.1.2.1
  have h2 : s.completionCertificate = false := hb.1.2.1
  rw [h1] at h2; cases h2

end BihLaw.Findings.Bih0751CrossCheck
