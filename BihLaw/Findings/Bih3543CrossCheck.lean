import BihLaw.Patterns.Numeric

/-!
# BIH-3543, second formalization (cross-check, MH-2547)

RS Krivični zakonik čl. 352 st. 1 (a doctor or veterinarian who issues a false certificate: a fine or up to one year) against
čl. 349 st. 1 (an official or responsible person who falsifies an official or business document: up to five years).
Written from the articles alone.
-/

namespace BihLaw.Findings.Bih3543CrossCheck

/-- The code as consolidated in `corpus/rs/krivicni-zakonik-republike-srpske`. -/
def kz (article : String) : Source :=
  { jurisdiction := .rs
    rank := .law
    act := "Krivični zakonik Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23"
    article := article }

/-- The principal penalty the court imposes for the act, sentenced as one offence. Čl. 52 st. 1: 'Sud će učiniocu krivičnog
djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'. Čl. 44 st. 4: only one principal penalty.
Mitigation (čl. 53, 54) only goes below the range, so it plays no part in a clash at the upper limit. -/
inductive Penalty where
  | fine
  | prison (months : Nat)

structure Case where
  doctorOrVeterinarian : Bool
  /-- čl. 123 st. 1 tač. 3 (a person in a public institution or service that does 'stručne … poslove' within the powers of its
  founder) or tač. 6 (a responsible person in a legal person) -/
  officialOrResponsible : Bool
  /-- The document is a medical or veterinary certificate ('ljekarsko, odnosno veterinarsko uvjerenje'). -/
  medicalCertificate : Bool
  /-- čl. 123 st. 1 tač. 15: 'podoban ili određen da služi kao dokaz kakve činjenice koja je od značaja za pravne odnose' -/
  servesAsProof : Bool
  /-- It is drawn up in the service or business of the body or legal person the perpetrator acts for. -/
  madeInServiceOrBusiness : Bool
  /-- 'izda' (čl. 352 st. 1) -/
  issued : Bool
  /-- čl. 349 st. 1: enters untrue data or leaves out an important one, or certifies with signature or official stamp -/
  entersOrCertifies : Bool
  untrue : Bool
  /-- čl. 352 st. 1 'iako zna da je neistinito'; čl. 349 names no negligent form, so it too asks for intent -/
  knows : Bool

/-- 'službenu ili poslovnu ispravu': the code defines 'isprava' (čl. 123 st. 1 tač. 15) and not the adjectives; read as a
document made in the service of a body or the business of a legal person. -/
def officialOrBusinessDocument (s : Case) : Prop := s.servesAsProof = true ∧ s.madeInServiceOrBusiness = true

/-- Čl. 349 st. 1: 'Službeno ili odgovorno lice koje u službenu ili poslovnu ispravu, knjigu ili spis unese neistinite podatke
ili ne unese neki važan podatak, ili svojim potpisom, odnosno službenim pečatom ovjeri službenu ili poslovnu ispravu, knjigu ili
spis sa neistinitom sadržinom, …, kazniće se kaznom zatvora do pet godina.' The least prison is three months (čl. 46 st. 1). -/
def falsification : Norm Case Penalty :=
  { source := kz "čl. 349 st. 1"
    scope := fun s => s.officialOrResponsible = true ∧ officialOrBusinessDocument s ∧ s.entersOrCertifies = true ∧
      s.untrue = true ∧ s.knows = true
    deontic := .permission fun _ c => ∃ m, c = .prison m ∧ 3 ≤ m ∧ m ≤ 60 }

/-- Čl. 352 st. 1: 'Ljekar ili veterinar koji izda neistinito ljekarsko, odnosno veterinarsko uvjerenje iako zna da je neistinito,
kazniće se novčanom kaznom ili kaznom zatvora do jedne godine.' -/
def falseCertificate : Norm Case Penalty :=
  { source := kz "čl. 352 st. 1"
    scope := fun s => s.doctorOrVeterinarian = true ∧ s.medicalCertificate = true ∧ s.issued = true ∧
      s.untrue = true ∧ s.knows = true
    deontic := .duty fun _ c => c = .fine ∨ ∃ m, c = .prison m ∧ m ≤ 12 }

/-- A doctor of a public health institution, an official, writes, signs and issues a certificate of an illness that they
know the person does not have. -/
def witness : Case :=
  { doctorOrVeterinarian := true, officialOrResponsible := true, medicalCertificate := true, servesAsProof := true,
    madeInServiceOrBusiness := true, issued := true, entersOrCertifies := true, untrue := true, knows := true }

/-- Čl. 349 st. 1 allows three years of prison, čl. 352 st. 1 at most one. The conditions cross: čl. 349 covers every other
official and document, čl. 352 also a doctor who is neither an official nor a responsible person. -/
theorem conflict : GenuineConflict falsification falseCertificate := by
  refine Patterns.genuine_of_one_act (s := witness)
    (t₁ := { witness with doctorOrVeterinarian := false, medicalCertificate := false })
    (t₂ := { witness with officialOrResponsible := false })
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, ⟨rfl, rfl⟩, rfl, rfl, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl⟩,
      .prison 36, ⟨36, rfl, by decide, by decide⟩, ?_⟩
    rfl ⟨rfl, ⟨rfl, rfl⟩, rfl, rfl, rfl⟩ ?_ ⟨rfl, rfl, rfl, rfl, rfl⟩ ?_
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro h
    rcases h with h | ⟨m, hm, hle⟩
    · cases h
    · cases hm; exact absurd hle (by decide)
  · intro hs; exact absurd hs.1 (by decide)
  · intro hs; exact absurd hs.1 (by decide)

end BihLaw.Findings.Bih3543CrossCheck
