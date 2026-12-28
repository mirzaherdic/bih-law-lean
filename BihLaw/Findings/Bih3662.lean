import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3662: an official veterinarian or doctor who issues a false certificate: up to one year (Brčko Krivični zakon čl. 370 st. 1) vs six months to five years (čl. 383 st. 1)

The Krivični zakon Brčko distrikta Bosne i Hercegovine (Službeni glasnik Brčko distrikta BiH 19/20, consolidated text, with 3/24 and 14/24 applied in corpus/).
Formalized in MH-2655.

The law: 'Doktor medicine, doktor stomatologije ili veterinar koji izda neistinitu ljekarsku ili veterinarsku svjedodžbu znajući da je neistinita, kaznit će se kaznom zatvora
do jedne godine.' (čl. 370 st. 1). 'Službeno ili odgovorno lice u Brčko distriktu koje u službenu ili poslovnu ispravu, knjigu ili spis, unese neistinite podatke …, ili
svojim potpisom ili službenim pečatom ovjeri službenu ili poslovnu ispravu, knjigu ili spis s neistinitim sadržajem, … kaznit će se kaznom zatvora od šest mjeseci do pet
godina.' (čl. 383 st. 1). An official is also the 'lice koje stalno ili povremeno vrši službenu dužnost' in the bodies of the District's executive and its public institutions
(čl. 2 st. 3). 'Isprava ili dokument je svaki predmet koji je pogodan ili određen da služi kao dokaz za neku činjenicu koja je od značaja za pravne odnose.' (čl. 2 st. 28).

Modelling choices.
* Who is an official. A veterinarian employed in the District's administration, who signs the certificate in that service, is one under čl. 2 st. 3 without any further
  reading: the witness. Whether a doctor of a public health institution is one when writing a certificate is open, and is not claimed.
* An official document. A certificate proves a fact that matters in law (čl. 2 st. 28), and one issued by an authority within its service is a document of that service.
* Specialty. The conditions cross: čl. 370 st. 1 also reaches the doctor in private practice, who is no official; čl. 383 every official and every document. If whoever issues
  such a certificate were by that alone an official (čl. 2 st. 3: 'drugo lice koje vrši određenu službenu dužnost na osnovu ovlaštenja iz zakona'), čl. 370 would be the
  narrower rule and prevail: `settled_if_every_issuer_official`. Not taken: čl. 370 names the profession and no office.
* Čl. 370 as the rule for every false certificate, whoever signs it, would remove the conflict too (`not_genuine_if_certificate_special`). No words say so.
* One offence described twice (`docs/method/conflicts--fines-and-penalties.md`, "Two penalty bands for one act"): the same person, the same signature on the same paper, the
  same harm, an untrue proof in legal dealings. Čl. 383 adds the office of the offender. The chapters differ (public order and legal transactions; office), which decides
  nothing alone. That the trust in the office is a harm of its own is the main objection: then they are two, `no_collision_if_two`.
* Mitigation (čl. 50, 51) never lifts a ceiling: the witness sentence is above one.
* Conduct: the punishment the court determines for the act. A band bounds the court and leaves the choice within it to the court (čl. 49 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'): one band is the permission to choose within it, the other the duty to
  stay within it. As two duties only, overlapping bands would not collide. Prison lasts from 30 days, written as one month, to 20 years (čl. 43 st. 1).
* Priority: one act, so posterior does not order the two; neither article names the other or gives way to a graver offence; the conditions cross, so specialis does not
  order them either.
-/

namespace BihLaw.Findings.Bih3662

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- An article of the Krivični zakon. -/
def kzSource (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Krivični zakon Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 19/20 (prečišćeni tekst), 3/24, 14/24", article }

/-- Someone signs and issues a paper with untrue content, knowing it to be untrue. -/
structure Case where
  /-- A doctor of medicine, a dentist or a veterinarian (čl. 370 st. 1). -/
  doctorOrVet : Bool
  /-- The paper is a medical or veterinary certificate (čl. 370 st. 1). -/
  certificate : Bool
  /-- The signer is an official or responsible person (čl. 2 st. 3, 5, 6) and signs in that capacity (čl. 383 st. 1). -/
  officialOrResponsible : Bool
  /-- The paper is an official or business document, book or file (čl. 383 st. 1). -/
  officialOrBusinessDocument : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 370 st. 1. -/
def FalseCertificate (s : Case) : Prop := s.doctorOrVet = true ∧ s.certificate = true

/-- Čl. 383 st. 1, quoted above. The court may impose six months to five years. -/
def forgery383 : Norm Case Punishment :=
  { source := kzSource "čl. 383 st. 1"
    scope := fun s => s.officialOrResponsible = true ∧ s.officialOrBusinessDocument = true
    deontic := .permission fun _ p => prisonFromTo 6 60 p }

/-- Čl. 370 st. 1, quoted above. The court must stay within one year. -/
def certificate370 : Norm Case Punishment :=
  { source := kzSource "čl. 370 st. 1"
    scope := FalseCertificate
    deontic := .duty fun _ p => prisonFromTo 1 12 p }

/-- Witness: a veterinarian employed in the administration of the District signs in that service a certificate that sick cattle are healthy. -/
def witness : Case :=
  { doctorOrVet := true, certificate := true, officialOrResponsible := true, officialOrBusinessDocument := true }

/-- A doctor in private practice does the like: čl. 370 only. -/
def privatePractice : Case := { witness with officialOrResponsible := false, officialOrBusinessDocument := false }

/-- A registry clerk certifies an untrue extract: čl. 383 only. -/
def clerk : Case := { witness with doctorOrVet := false, certificate := false }

theorem collide : Collide forgery383 certificate370 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    .prison 36, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a veterinarian employed in the administration of the District signs, in that service, a certificate that cattle are healthy, knowing that they are sick. A
veterinarian issued an untrue veterinary certificate (čl. 370 st. 1), and an official certified by signature an official document with untrue content (čl. 383 st. 1). Three years
are allowed by the second and above the ceiling of the first. Neither article names the other, and each has cases the other lacks. -/
theorem conflict : GenuineConflict forgery383 certificate370 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := clerk) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := privatePractice) ⟨rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings that would order the two articles -/

/-- Čl. 383 st. 1 if every doctor or veterinarian who issues such a certificate were an official and the certificate an official document. -/
def forgery383Wide : Norm Case Punishment :=
  { forgery383 with scope := fun s => FalseCertificate s ∨ (s.officialOrResponsible = true ∧ s.officialOrBusinessDocument = true) }

/-- Not taken: on that reading čl. 370 st. 1 is the special rule and prevails. -/
theorem settled_if_every_issuer_official : Settled certificate370 forgery383Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, clerk, Or.inr ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The false certificate as an exception to čl. 383. -/
def falseCertificate : Exception Case := { source := kzSource "čl. 370", holds := FalseCertificate }

/-- Not taken: if čl. 370 were the rule for every such certificate, also an official's, nothing would collide. -/
theorem not_genuine_if_certificate_special :
    ¬ GenuineConflict { forgery383 with exceptions := [falseCertificate] } certificate370 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨falseCertificate, List.mem_cons_self .., h.1.2.1.1⟩) h

/-! ## Were they two offences

Čl. 54 st. 1: 'Ako je izvršilac jednom radnjom ili s više radnji izvršio više krivičnih djela za koja mu se istovremeno sudi, sud će prvo utvrditi kazne za svako od tih
krivičnih djela …'. -/

/-- A sentence determined for one of two offences: `first` tells whether it is the one for `forgery383`. -/
structure Fixing where
  first : Bool
  punishment : Punishment

/-- `forgery383`, bounding only the sentence for its own offence. -/
def firstIfTwo : Norm Case Fixing :=
  { source := forgery383.source
    scope := forgery383.scope
    deontic := .permission fun _ f => f.first = true ∧ prisonFromTo 6 60 f.punishment }

/-- `certificate370`, bounding only the sentence for its own offence. -/
def secondIfTwo : Norm Case Fixing :=
  { source := certificate370.source
    scope := certificate370.scope
    deontic := .duty fun _ f => f.first = false → prisonFromTo 1 12 f.punishment }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide firstIfTwo secondIfTwo s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3662
