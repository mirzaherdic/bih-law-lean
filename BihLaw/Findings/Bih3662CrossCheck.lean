import BihLaw.Defeasible

/-!
# BIH-3662, blind cross-check (MH-2727)

Independent second formalization, from the claim and the corpus text only. Čl. 370 st. 1 punishes the doctor, dentist or veterinarian who
issues a certificate they know to be untrue; čl. 383 st. 1 punishes the official or responsible person who makes an official or business
document with untrue content. Neither article mentions the other, and čl. 370 does not say whether its doctor may be an official.

Čl. 49 st. 1 binds the court to 'granicama koje su zakonom propisane za to krivično djelo'. A sentence is a number of full months; the least
prison sentence, 30 days (čl. 43 st. 1), is written as one month. The proof uses a sentence above the lower ceiling: mitigation (čl. 50,
51) lowers minimums and never raises a maximum.
-/

namespace BihLaw.Findings.Bih3662CrossCheck

/-- Krivični zakon Brčko distrikta BiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Krivični zakon Brčko distrikta Bosne i Hercegovine"
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24"
    article }

/-- One person's making of one document. -/
structure Situation where
  /-- 'Doktor medicine, doktor stomatologije ili veterinar' -/
  medicalProfession : Bool
  /-- 'Službeno … lice u Brčko distriktu' (čl. 2 st. 3: also one who 'stalno ili povremeno vrši službenu dužnost u navedenim javnim organima ili
  ustanovama') -/
  official : Bool
  /-- '… ili odgovorno lice u Brčko distriktu' (čl. 2 st. 5) -/
  responsible : Bool
  /-- the document is a 'ljekarska ili veterinarska svjedodžba' that the person issues -/
  issuesCertificate : Bool
  /-- the document is a 'službena ili poslovna isprava, knjiga ili spis' -/
  officialOrBusinessDocument : Bool
  /-- untrue data entered, an important fact left out, or untrue content certified by signature or official seal -/
  untrueContent : Bool
  /-- the person knows that the content is untrue ('znajući da je neistinita'; for čl. 383 the intent of čl. 37) -/
  knowing : Bool

/-- Čl. 370 st. 1: 'Doktor medicine, doktor stomatologije ili veterinar koji izda neistinitu ljekarsku ili veterinarsku svjedodžbu znajući da
je neistinita, kaznit će se kaznom zatvora do jedne godine.' -/
def falseCertificate : Norm Situation Nat where
  source := kz "čl. 370 st. 1, čl. 43 st. 1, čl. 49 st. 1"
  scope s := s.medicalProfession = true ∧ s.issuesCertificate = true ∧ s.untrueContent = true ∧ s.knowing = true
  deontic := .duty fun _ p => 1 ≤ p ∧ p ≤ 12

/-- Čl. 383 st. 1: 'Službeno ili odgovorno lice u Brčko distriktu koje u službenu ili poslovnu ispravu, knjigu ili spis, unese neistinite
podatke ili ne unese kakav važan podatak, ili svojim potpisom ili službenim pečatom ovjeri službenu ili poslovnu ispravu … s neistinitim
sadržajem, … kaznit će se kaznom zatvora od šest mjeseci do pet godina.' The court may choose any sentence in that range (čl. 49 st. 1). -/
def officialForgery : Norm Situation Nat where
  source := kz "čl. 383 st. 1, čl. 2 st. 3, 5 i 28, čl. 49 st. 1"
  scope s := (s.official = true ∨ s.responsible = true) ∧ s.officialOrBusinessDocument = true ∧ s.untrueContent = true ∧ s.knowing = true
  deontic := .permission fun _ p => 6 ≤ p ∧ p ≤ 60

/-- A veterinarian employed by a public body of the District, whose duty is to certify the health of animals before transport, signs and seals
an official certificate that a herd is healthy, knowing that it is infected. -/
def witness : Situation :=
  { medicalProfession := true, official := true, responsible := false, issuesCertificate := true, officialOrBusinessDocument := true
    untrueContent := true, knowing := true }

/-- Only čl. 370: a doctor in a practice of their own, holding no office, issues a false certificate to a patient. -/
def privateDoctor : Situation := { witness with official := false, officialOrBusinessDocument := false }

/-- Only čl. 383: a registrar enters a false date in a register. -/
def registrar : Situation := { witness with medicalProfession := false, issuesCertificate := false }

theorem unsettled : ¬ Settled officialForgery falseCertificate ∧ ¬ Settled falseCertificate officialForgery :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := registrar) (by simp [officialForgery, registrar, witness]) (by simp [falseCertificate, registrar, witness]))
    (not_moreSpecific_of (t := privateDoctor) (by simp [falseCertificate, privateDoctor, witness])
      (by simp [officialForgery, privateDoctor, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The official veterinarian who certifies a sick herd as healthy. Both articles describe the one act; čl. 383 lets the court impose three
years, which čl. 370 forbids. -/
theorem conflict : GenuineConflict officialForgery falseCertificate := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, 36, ?_, ?_⟩, unsettled⟩
  · simp [officialForgery, witness]
  · simp [officialForgery]
  · simp [falseCertificate, witness]
  · simp [falseCertificate]
  · simp
  · simp

/-- Control, the minimum: čl. 370 also allows three months, which čl. 383 does not reach unless there are mitigating circumstances. -/
theorem floors_differ : (1 ≤ 3 ∧ 3 ≤ 12) ∧ ¬ (6 ≤ 3 ∧ 3 ≤ 60) := by omega

/-- Čl. 370 st. 1 for officials issuing official certificates alone, compared as a case of its own. -/
def falseCertificateByOfficial : Norm Situation Nat :=
  { falseCertificate with scope := fun s => falseCertificate.scope s ∧ s.official = true ∧ s.officialOrBusinessDocument = true }

/-- Control: were čl. 370 compared only for official doctors, it would be the narrower rule and prevail. Its text names a profession as a
whole and does not single out officials. -/
theorem settled_if_officials_alone : Settled falseCertificateByOfficial officialForgery :=
  settled_specialis_within_act rfl rfl rfl
    ⟨by
      intro t h
      obtain ⟨⟨_, _, hu, hk⟩, ho, hd⟩ := h
      exact ⟨Or.inl ho, hd, hu, hk⟩,
     registrar, by simp [officialForgery, registrar, witness],
     by simp [falseCertificateByOfficial, falseCertificate, registrar, witness]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one act two offences (čl. 54 st. 1), each range would bound its own sentence. -/
theorem no_collision_if_two : ∃ a b : Nat, (1 ≤ a ∧ a ≤ 12) ∧ (6 ≤ b ∧ b ≤ 60) := ⟨6, 36, by omega⟩

end BihLaw.Findings.Bih3662CrossCheck
