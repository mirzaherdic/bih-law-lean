import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2259: an official veterinarian or doctor who issues a false certificate: up to one year (čl. 376 st. 1) vs six months to five years (čl. 389 st. 1)

Krivični zakon Federacije Bosne i Hercegovine (Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25;
36/03 with every amending act applied in corpus/, no official consolidated text). Formalized in MH-1623.

The law: 'Doktor medicine, doktor stomatologije ili veterinar koji izda neistinitu liječničku ili veterinarsku svjedodžbu znajući da je neistinita, kaznit će se kaznom zatvora do
jedne godine.' (čl. 376 st. 1). 'Službena ili odgovorna osoba u Federaciji koja u službenu ili poslovnu ispravu, knjigu ili spis unese neistinite podatke …, ili svojim potpisom
ili službenim pečatom ovjeri službenu ili poslovnu ispravu, knjigu ili spis s neistinitim sadržajem, …, kaznit će se kaznom zatvora od šest mjeseci do pet godina.' (čl. 389 st. 1).
'Službena osoba je izabrani ili imenovani službenik ili druga službena osoba u … organima uprave i službama za upravu Federacije, kantona, gradova i općina …' (čl. 2 st. 3);
'Isprava je svaki predmet koji je podoban ili određen da služi kao dokaz kakve činjenice koja je od značenja za pravne odnose.' (čl. 2 st. 32).

Modelling choices.
* Who is an official. A veterinarian employed in a cantonal administration, who signs the certificate in that service, is one under čl. 2 st. 3 without any further reading: the
  witness. Whether a doctor of a public health institution is an official or a responsible person when writing a certificate is open, and is not claimed.
* An official document. A certificate proves a fact that matters in law (čl. 2 st. 32), and one issued by an authority within its service is a document of that service.
* Specialty. The conditions cross: čl. 376 st. 1 also reaches the doctor in private practice, who is no official; čl. 389 every official and every document. If whoever issues such
  a certificate were by that alone an official (čl. 2 st. 3, last part: 'druga osoba koja obavlja određenu službenu funkcija na osnovu ovlašćenja iz zakona'), čl. 376 would be the
  narrower rule and prevail: `settled_if_every_issuer_official`. Not taken: čl. 376 names the profession and no office.
* Čl. 376 as the rule for every false certificate, whoever signs it, would remove the conflict too (`not_genuine_if_certificate_special`). No words say so.
* One offence: the same person, the same signature on the same paper, the same harm, an untrue proof in legal dealings. Čl. 389 adds the office, a duty of the offender. The chapters
  differ (public order and legal transactions; office), which decides nothing alone. That the trust in the office is a harm of its own is the main objection.
* Mitigation (čl. 50, 51) never lifts a ceiling: the witness sentence is above one.
* Conduct: the punishment determined for the act. A statutory band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će
  učinitelju krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): as in BIH-0096, one band is the permission
  to choose within it, the other the duty to stay within it. As two duties only, overlapping bands would not collide.
  Prison has the general minimum of 30 days (čl. 43 st. 1), written as one month; terms counted in days are not modelled.
* One offence described twice, or two (čl. 54 st. 1)? The test is in `docs/method/conflicts.md`, "Two penalty bands for one act". Were they two, each band
  would bound its own sentence: `no_collision_if_two`.
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence (as čl. 216 st. 2, 227, 270 and
  315 do).
-/

namespace BihLaw.Findings.Bih2259

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 1 ≤ m ∧ m ≤ hi

def kzSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Krivični zakon Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 36/03, 37/03 (ispr.), 21/04 (ispr.), 69/04, 18/05, 42/10, 42/11, 59/14, 76/14, 46/16, 75/17, 31/23, 58/25", article }

/-- Someone signs and issues a paper with untrue content, knowing it to be untrue. -/
structure Case where
  /-- A doctor of medicine, a dentist or a veterinarian (čl. 376 st. 1). -/
  doctorOrVet : Bool
  /-- The paper is a medical or veterinary certificate (čl. 376 st. 1). -/
  certificate : Bool
  /-- The signer is an official or responsible person (čl. 2 st. 3, 6) and signs in that capacity (čl. 389 st. 1). -/
  officialOrResponsible : Bool
  /-- The paper is an official or business document, book or file (čl. 389 st. 1). -/
  officialOrBusinessDocument : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 376 st. 1. -/
def FalseCertificate (s : Case) : Prop := s.doctorOrVet = true ∧ s.certificate = true

/-- Čl. 389 st. 1, quoted above. The court may impose six months to five years. -/
def forgery389 : Norm Case Punishment :=
  { source := kzSource "čl. 389 st. 1"
    scope := fun s => s.officialOrResponsible = true ∧ s.officialOrBusinessDocument = true
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 376 st. 1, quoted above. The court must stay within one year. -/
def certificate376 : Norm Case Punishment :=
  { source := kzSource "čl. 376 st. 1"
    scope := FalseCertificate
    deontic := .duty fun _ p => prisonFromTo 1 12 p }

/-- Witness: a veterinarian employed in a cantonal administration signs in that service a certificate that sick cattle are healthy. -/
def witness : Case :=
  { doctorOrVet := true, certificate := true, officialOrResponsible := true, officialOrBusinessDocument := true }

/-- A doctor in private practice does the like: čl. 376 only. -/
def privatePractice : Case := { witness with officialOrResponsible := false, officialOrBusinessDocument := false }

/-- A registry clerk certifies an untrue extract: čl. 389 only. -/
def clerk : Case := { witness with doctorOrVet := false, certificate := false }

theorem collide : Collide forgery389 certificate376 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .prison 36, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a veterinarian employed in a cantonal administration signs, in that service, a certificate that cattle are healthy, knowing that they are sick. A
veterinarian issued an untrue veterinary certificate (čl. 376 st. 1), and an official certified by signature an official document with untrue content (čl. 389 st. 1). Three years
are allowed by the second and above the ceiling of the first. Neither article names the other, and each has cases the other lacks. -/
theorem conflict : GenuineConflict forgery389 certificate376 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := clerk) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := privatePractice) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings that would order the two articles -/

/-- Čl. 389 st. 1 if every doctor or veterinarian who issues such a certificate were an official and the certificate an official document. -/
def forgery389Wide : Norm Case Punishment :=
  { forgery389 with scope := fun s => FalseCertificate s ∨ (s.officialOrResponsible = true ∧ s.officialOrBusinessDocument = true) }

/-- Not taken: on that reading čl. 376 st. 1 is the special rule and prevails. -/
theorem settled_if_every_issuer_official : Settled certificate376 forgery389Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, clerk, Or.inr ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The false certificate as an exception to čl. 389. -/
def falseCertificate : Exception Case := { source := kzSource "čl. 376", holds := FalseCertificate }

/-- Not taken: if čl. 376 were the rule for every such certificate, also an official's, nothing would collide. -/
theorem not_genuine_if_certificate_special :
    ¬ GenuineConflict { forgery389 with exceptions := [falseCertificate] } certificate376 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨falseCertificate, List.mem_cons_self .., h.1.2.1.1⟩) h

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je počinitelj jednom radnjom ili s više radnji počinio više krivičnih djela za koja mu se istovremeno sudi, sud će najprije
utvrditi kazne za svako od tih krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `forgery389`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `forgery389`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := forgery389.source
    scope := forgery389.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- `certificate376`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := certificate376.source
    scope := certificate376.scope
    deontic := .duty fun _ f => f.first = false → prisonFromTo 1 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih2259
