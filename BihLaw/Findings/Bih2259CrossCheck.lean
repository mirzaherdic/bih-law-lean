import BihLaw.Defeasible

/-!
# BIH-2259, blind cross-check (MH-1971)

Independent second formalization, from the claim and the corpus text only. Čl. 376 st. 1 (a doctor, dentist or veterinarian who
issues a false medical or veterinary certificate) stops at one year; čl. 389 st. 1 (an official who certifies an official
document with false content) runs from six months to five years. Čl. 49 st. 1 binds the court to 'granicama koje su zakonom
propisane za to krivično djelo'. The witness sentence lies above the lower ceiling, so mitigation (čl. 50, 51) does not touch it.
-/

namespace BihLaw.Findings.Bih2259CrossCheck

/-- The Krivični zakon FBiH, at the article given. -/
def kz (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Krivični zakon Federacije Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25"
    article }

/-- The sentence for the offence: a fine ('novčana kazna', čl. 47) or prison in full months ('kazna zatvora', čl. 43). -/
inductive Sentence where
  | fine
  | prison (months : Nat)

/-- Prison from `lo` to `hi` months, no fine. Where an article names no minimum, `lo` is the one month (30 days) of čl. 43 st. 1. -/
def PrisonBand (lo hi : Nat) : Sentence → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- What the offender knew of the falsity (čl. 37). -/
inductive Awareness where
  /-- 'znajući da je neistinita' -/
  | knew
  /-- thought it possible and accepted it (čl. 37 st. 3) -/
  | accepted
  /-- at most negligent, which neither article punishes -/
  | neither
  deriving DecidableEq

/-- One person's dealing with one document. -/
structure Situation where
  /-- 'doktor medicine, doktor stomatologije ili veterinar' -/
  doctorOrVet : Bool
  /-- 'službena osoba' (čl. 2 st. 3) in the Federation -/
  official : Bool
  /-- 'odgovorna osoba' (čl. 2 st. 6) in the Federation -/
  responsible : Bool
  /-- the document is a 'liječnička ili veterinarska svjedodžba' -/
  certificate : Bool
  /-- 'službena isprava, knjiga ili spis' -/
  officialDocument : Bool
  /-- 'poslovna isprava, knjiga ili spis' -/
  businessDocument : Bool
  /-- its content is untrue -/
  falseContent : Bool
  /-- 'izda' -/
  issues : Bool
  /-- 'unese neistinite podatke ili ne unese kakav važan podatak' -/
  entersUntrueData : Bool
  /-- 'svojim potpisom ili službenim pečatom ovjeri' -/
  certifies : Bool
  /-- 'svojim potpisom ili službenim pečatom omogući izradu' -/
  enablesMaking : Bool
  awareness : Awareness

/-- Čl. 376 st. 1: 'Doktor medicine, doktor stomatologije ili veterinar koji izda neistinitu liječničku ili veterinarsku svjedodžbu
znajući da je neistinita, kaznit će se kaznom zatvora do jedne godine'. It asks for no office. -/
def falseCertificate : Norm Situation Sentence where
  source := kz "čl. 376 st. 1, čl. 49 st. 1"
  scope s := s.doctorOrVet = true ∧ s.issues = true ∧ s.certificate = true ∧ s.falseContent = true ∧ s.awareness = .knew
  deontic := .duty fun _ c => PrisonBand 1 12 c

/-- Čl. 389 st. 1: 'Službena ili odgovorna osoba u Federaciji koja u službenu ili poslovnu ispravu, knjigu ili spis unese neistinite
podatke ili ne unese kakav važan podatak, ili svojim potpisom ili službenim pečatom ovjeri službenu ili poslovnu ispravu … s
neistinitim sadržajem, ili koja svojim potpisom ili službenim pečatom omogući izradu takve isprave …, kaznit će se kaznom zatvora od
šest mjeseci do pet godina'. Intent of either kind is enough (čl. 37). -/
def officialForgery : Norm Situation Sentence where
  source := kz "čl. 389 st. 1, čl. 49 st. 1"
  scope s := (s.official = true ∨ s.responsible = true) ∧ (s.officialDocument = true ∨ s.businessDocument = true) ∧
    (s.entersUntrueData = true ∨ ((s.certifies = true ∨ s.enablesMaking = true) ∧ s.falseContent = true)) ∧
    (s.awareness = .knew ∨ s.awareness = .accepted)
  deontic := .permission fun _ c => PrisonBand 6 60 c

/-- A veterinarian employed by a cantonal administration as an inspector writes, signs and issues, in that office, a certificate that a
sick animal is healthy, knowing that it is not. -/
def witness : Situation :=
  { doctorOrVet := true, official := true, responsible := false, certificate := true, officialDocument := true
    businessDocument := false, falseContent := true, issues := true, entersUntrueData := true, certifies := true
    enablesMaking := false, awareness := .knew }

/-- Only čl. 376: a doctor in private practice, neither an official nor a responsible person of a legal person. -/
def privateDoctor : Situation := { witness with official := false, officialDocument := false }

/-- Only čl. 389: a registry clerk who enters untrue data in an official document. -/
def clerk : Situation := { witness with doctorOrVet := false, certificate := false }

/-- The conditions cross: the profession and the certificate against the office and the official document. -/
theorem unsettled : ¬ Settled officialForgery falseCertificate ∧ ¬ Settled falseCertificate officialForgery :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := clerk)
      (by simp [officialForgery, clerk, witness]) (by simp [falseCertificate, clerk]))
    (not_moreSpecific_of (t := privateDoctor)
      (by simp [falseCertificate, privateDoctor, witness]) (by simp [officialForgery, privateDoctor, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The official veterinarian of `witness` issues a certificate they know to be false (čl. 376) and signs an official document with
untrue content (čl. 389). Čl. 389 st. 1 allows two years of prison; čl. 376 st. 1 stops at one. -/
theorem conflict : GenuineConflict officialForgery falseCertificate := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .prison 24, ?_, ?_⟩, unsettled⟩
  · simp [officialForgery, witness]
  · simp [officialForgery]
  · simp [falseCertificate, witness]
  · simp [falseCertificate]
  · simp [PrisonBand]
  · simp [PrisonBand]

/-- Čl. 376 st. 1 cut down to officials who sign or write the certificate as an official document. -/
def officialsCertificateOnly : Norm Situation Sentence :=
  { falseCertificate with scope := fun s => falseCertificate.scope s ∧ s.official = true ∧ s.officialDocument = true ∧
      (s.entersUntrueData = true ∨ s.certifies = true) }

/-- Control: only if čl. 376 is cut down to officials is it the narrower rule, and then it prevails. The article itself names every doctor
and veterinarian, so the finding compares it whole. -/
theorem settled_if_only_officials : Settled officialsCertificateOnly officialForgery :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => ⟨Or.inl h.2.1, Or.inl h.2.2.1, h.2.2.2.elim Or.inl (fun c => Or.inr ⟨Or.inl c, h.1.2.2.2.1⟩), Or.inl h.1.2.2.2.2⟩,
     clerk, by simp [officialForgery, clerk, witness], by simp [officialsCertificateOnly, falseCertificate, clerk]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- Control: were the one certificate two offences (čl. 54 st. 1), each would have its own sentence and both bands could be honoured. -/
theorem no_collision_if_two : ∃ a b : Sentence, PrisonBand 6 60 a ∧ PrisonBand 1 12 b :=
  ⟨.prison 24, .prison 12, by simp [PrisonBand], by simp [PrisonBand]⟩

end BihLaw.Findings.Bih2259CrossCheck
