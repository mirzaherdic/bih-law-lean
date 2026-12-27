import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3543: a doctor or veterinarian in public service who issues a false certificate: a fine or up to one year (čl. 352 st. 1) vs up to five years (čl. 349 st. 1)

Krivični zakonik Republike Srpske (64/17 with every amendment to 78/26 applied in `corpus/`; no official consolidated text). Formalized in MH-2465.

The law: 'Ljekar ili veterinar koji izda neistinito ljekarsko, odnosno veterinarsko uvjerenje iako zna da je neistinito, kazniće se novčanom kaznom ili kaznom zatvora do jedne godine.'
(čl. 352 st. 1). 'Službeno ili odgovorno lice koje u službenu ili poslovnu ispravu, knjigu ili spis unese neistinite podatke ili ne unese neki važan podatak, ili svojim potpisom, odnosno
službenim pečatom ovjeri službenu ili poslovnu ispravu, knjigu ili spis sa neistinitom sadržinom, ili koje … omogući pravljenje takve isprave, … kazniće se kaznom zatvora do pet godina.'
(čl. 349 st. 1). 'službeno lice je … lice koje stalno ili povremeno vrši službenu dužnost u navedenim javnim organima ili ustanovama, …' (čl. 123 st. 1 tač. 3); 'odgovornim licem u pravnom
licu smatra se lice koje na osnovu zakona, propisa ili ovlaštenja vrši određene poslove upravljanja, nadzora ili druge poslove iz djelatnosti pravnog lica …' (tač. 6); 'dokument ili isprava je
svaki predmet koji je podoban ili određen da služi kao dokaz kakve činjenice koja je od značaja za pravne odnose' (tač. 15).

Modelling choices.
* **Who is an official.** The witness is a veterinary inspector of a public body who signs in that service: an official by tač. 3. Doctors of public health institutions, and doctors
  employed by a private clinic as responsible persons (tač. 6: 'druge poslove iz djelatnosti pravnog lica'), are likely covered too; the theorem does not claim it.
* **Specialty.** The conditions cross. Čl. 352 names the profession and no office: it also reaches one who practises alone, outside any body or legal person. Čl. 349 reaches every
  official and responsible person and every such document, and needs no knowledge that the content is untrue where the offender accepts that it may be (čl. 32). On the widest reading of tač. 3 and 6 every
  issuer would be an official or responsible person, and čl. 352 would be special and prevail: `settled_if_every_issuer_covered`.
* Čl. 352 as the milder rule for every such certificate would remove the conflict too (`not_genuine_if_certificate_special`). No words say so, but the milder rule for one kind of document is a
  serious doubt.
* **One offence**: the same person, signature and paper, and the same harm, an untrue proof in legal dealings; both articles stand in one chapter (XXVII, offences against legal dealings). Čl. 349 adds the
  position of the offender. Were they two, nothing would collide: `no_collision_if_two`.
* Conduct: the punishment determined for the act. One band is the permission to choose within it, the other the duty to stay within it, as in BIH-0096 (čl. 52 st. 1: 'Sud će učiniocu
  krivičnog djela odmjeriti kaznu u granicama koje su zakonom propisane za to krivično djelo'). As two duties only, overlapping bands would not collide.
* Prison is at least three months (čl. 46 st. 1). Mitigation (čl. 53, 54) lowers floors and never lifts a ceiling: the witness sentence is above one.
* Priority: one act, so posterior orders nothing; neither provision names the other or gives way to it.
-/

namespace BihLaw.Findings.Bih3543

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Conduct: the punishment determined for the act. -/
inductive Punishment where
  | fine
  | prison (months : Nat)
  deriving DecidableEq, Repr

/-- 'Kaznom zatvora od … do …': prison from `lo` to `hi` months, no fine. -/
def prisonFromTo (lo hi : Nat) : Punishment → Prop
  | .fine => False
  | .prison m => lo ≤ m ∧ m ≤ hi

/-- 'Novčanom kaznom ili kaznom zatvora do …': a fine, or prison from the general minimum of three months (čl. 46 st. 1) to `hi` months. -/
def fineOrPrisonTo (hi : Nat) : Punishment → Prop
  | .fine => True
  | .prison m => 3 ≤ m ∧ m ≤ hi

/-- Someone acts on a paper with untrue content. -/
structure Case where
  /-- A doctor or veterinarian (čl. 352 st. 1). -/
  doctorOrVet : Bool
  /-- They issue a medical or veterinary certificate (čl. 352 st. 1). -/
  issuesCertificate : Bool
  /-- They know that it is untrue (čl. 352 st. 1: 'iako zna'); otherwise they accept that it may be (čl. 32 st. 3). -/
  knows : Bool
  /-- They act as an official or responsible person (čl. 349 st. 1; čl. 123 st. 1 tač. 3, 6). -/
  officialOrResponsible : Bool
  /-- The paper is an official or business document, book or file (čl. 349 st. 1). -/
  officialOrBusinessDocument : Bool
  /-- They enter untrue data, leave out an important one, certify by signature or seal, or so enable the making of the paper (čl. 349 st. 1). -/
  entersOrCertifies : Bool
  deriving DecidableEq, Repr

/-- The conditions of čl. 352 st. 1. -/
def FalseCertificate (s : Case) : Prop := s.doctorOrVet = true ∧ s.issuesCertificate = true ∧ s.knows = true

/-- The conditions of čl. 349 st. 1. -/
def FalseDocument (s : Case) : Prop :=
  s.officialOrResponsible = true ∧ s.officialOrBusinessDocument = true ∧ s.entersOrCertifies = true

/-- Čl. 349 st. 1, quoted above. The court may impose prison up to five years (from three months, čl. 46 st. 1). -/
def forgery349 : Norm Case Punishment :=
  { source := kzSource "čl. 349 st. 1"
    scope := FalseDocument
    deontic := .permission fun _ p => prisonFromTo 3 60 p }

/-- Čl. 352 st. 1, quoted above. The court must stay within a fine or one year. -/
def certificate352 : Norm Case Punishment :=
  { source := kzSource "čl. 352 st. 1"
    scope := FalseCertificate
    deontic := .duty fun _ p => fineOrPrisonTo 12 p }

/-- Witness: a veterinary inspector signs, in that service, a certificate that cattle are healthy, knowing that they are sick. -/
def witness : Case :=
  { doctorOrVet := true, issuesCertificate := true, knows := true, officialOrResponsible := true, officialOrBusinessDocument := true, entersOrCertifies := true }

/-- A veterinarian who practises alone, outside any body or legal person, does the like: čl. 352 only. -/
def alone : Case := { witness with officialOrResponsible := false, officialOrBusinessDocument := false }

/-- A registry clerk certifies an untrue extract: čl. 349 only. -/
def clerk : Case := { witness with doctorOrVet := false, issuesCertificate := false }

theorem collide : Collide forgery349 certificate352 witness :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩,
    .prison 36, ⟨by decide, by decide⟩, fun h => absurd h.2 (by decide)⟩

/-- The witness in words: a veterinary inspector signs, in that service, a certificate that sick cattle are healthy. A veterinarian knowingly issued an untrue veterinary certificate (čl. 352 st. 1),
and an official certified by signature an official document with untrue content (čl. 349 st. 1). Three years are allowed by the second and above the ceiling of the first. -/
theorem conflict : GenuineConflict forgery349 certificate352 :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := clerk) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (not_moreSpecific_of (t := alone) ⟨rfl, rfl, rfl⟩ (fun h => Bool.noConfusion h.1))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## The readings that would order the two articles -/

/-- Čl. 349 st. 1 if everyone who issues such a certificate were an official or responsible person and the certificate their document. -/
def forgery349Wide : Norm Case Punishment :=
  { forgery349 with scope := fun s => FalseCertificate s ∨ FalseDocument s }

/-- Not taken: čl. 352 st. 1 would then be special and prevail. -/
theorem settled_if_every_issuer_covered : Settled certificate352 forgery349Wide :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => Or.inl h, clerk, Or.inr ⟨rfl, rfl, rfl⟩, fun h => Bool.noConfusion h.1⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The false certificate as an exception to čl. 349. -/
def certificateException : Exception Case := { source := kzSource "čl. 352", holds := FalseCertificate }

/-- Not taken: nothing would collide. -/
theorem not_genuine_if_certificate_special :
    ¬ GenuineConflict { forgery349 with exceptions := [certificateException] } certificate352 :=
  fun ⟨_, h⟩ => not_genuine_of_defeated (.inl ⟨certificateException, List.mem_cons_self .., h.1.2.1.1⟩) h

/-! ## Were they two offences

Čl. 56 st. 1: 'Ako je učinilac jednom radnjom ili sa više radnji učinio više krivičnih djela za koja mu se istovremeno sudi, sud će prethodno utvrditi kazne za svako od tih djela …'. -/

/-- The norm `n`, bounding only the sentence for its own offence (`mine`: `true` for the first of the two). -/
def ifTwo (mine : Bool) (n : Norm Case Punishment) : Norm Case (Bool × Punishment) :=
  { source := n.source
    scope := n.scope
    exceptions := n.exceptions
    deontic := match n.deontic with
      | .permission p => .permission fun s f => f.1 = mine ∧ p s f.2
      | .duty d => .duty fun s f => f.1 = mine → d s f.2 }

/-- On the reading not taken nothing collides. -/
theorem no_collision_if_two (s : Case) : ¬ Collide (ifTwo true forgery349) (ifTwo false certificate352) s := by
  intro ⟨_, _, _, ⟨h, _⟩, hn⟩
  exact hn fun h' => Bool.noConfusion (h.symm.trans h')

end BihLaw.Findings.Bih3543
