import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2898: a company's notice put up in public against the municipality's rules: 50 KM (ŽZH Zakon o javnom redu i miru čl. 9 st. 1 tač. c) vs 400–800 KM (čl. 11 st. 1 tač. d)

Formalized in MH-2851 together with BIH-2965 (the same two items in another canton).

**The law**: Zakon o javnom redu i miru, Narodne novine Županije Zapadnohercegovačke 4/09, in force 26. 3. 2009.
* čl. 9 st. 1: 'Novčanom kaznom u iznosu od 50,00 KM kaznit će se za prekršaj: … c) tko na javnom mjestu postavlja plakate, objave, oglase i osmrtnice protivno propisima
  jedinice lokalne samouprave,'
* čl. 11 st. 1: 'Novčanom kaznom u iznosu od 400,00 do 800,00 KM kaznit će se za prekršaj: … d) tko neovlašteno ukloni, pocijepa ili na drugi način ošteti javno istaknute
  plakate, objave, oglase, ili predmete tijela vlasti, gospodarskih društava i drugih pravnih osoba ili spriječi njihovo isticanje, ili ističe te objave i oglase
  protivno propisima jedinice lokalne samouprave,'
* čl. 2 tač. a: '”Javno mjesto” je mjesto na koje je slobodan pristup pojedinačno neodređenim osobama bez uvjeta ili pod određenim uvjetima … Iznimno javnim mjestom se
  smatra dio kuće ili stana u stambenoj zgradi, kada je zbog blizine i izloženosti vidiku ili slušnom opažanju s javnog mjesta i izvršenom radnjom narušen javni red i mir.'
* FBiH Zakon o prekršajima (Službene novine Federacije BiH 63/14, 19/25) čl. 2 st. 1, 12 st. 3, 19, 22 st. 4, 24 st. 1.

**How the words are read.**
* 'Te objave i oglase' are the notices and advertisements the item has just named: publicly displayed ('javno istaknute'), of authorities, companies or other legal
  persons. Posters and death notices are not repeated there.
* Removing a notice and putting one up are different facts, so the limb on putting up is compared by itself (`conflict`); the item taken whole gives the same (`conflict_whole_item`).
* **'Javno istaknut' is not 'na javnom mjestu'.** The first asks that the public can see the notice, the second (čl. 2 tač. a) that anyone may enter the place. An
  advertisement on a fenced private field beside a road is the first and not the second. The exposed part of a house counts as a public
  place only where the act disturbed public order.
  The same law writes 'na javnom mjestu' in most neighbouring items and not in this one. So čl. 11 st. 1 tač. d also reaches places that čl. 9 st. 1 tač. c does
  not, and čl. 9 st. 1 tač. c also private persons' notices, posters and death notices: the conditions cross, compared whole and for advertisements alone (`conflict_advertisements_alone`).

**Readings not taken.** If every public display were in a public place, čl. 11 st. 1 tač. d would be the special rule for the notices of authorities and legal persons, and the
heavier fine would prevail (`settled_if_display_means_public_place`). If 'te' reached the notices of anyone and advertisements were compared alone, čl. 9 st. 1 tač. c would be the narrower rule and the
fixed fine would prevail (`settled_if_any_issuer_and_advertisements_alone`). If the two are two misdemeanours, each has its own fine: `no_collision_if_two`. Read as one (ZP čl. 2 st. 1), an inference:
the same person breaks the same municipal rule by putting up the same notice, and one law lays down both fines, so ZP čl. 12 st. 3 does not separate them.

**Mitigation** (ZP čl. 19) lowers the heavier minimum, down to 30 KM (čl. 22 st. 4): encoded, and the witness has none (`shared_if_mitigated`).
-/

namespace BihLaw.Findings.Bih2898

inductive Kind where
  | poster
  /-- 'objava' -/
  | notice
  /-- 'oglas' -/
  | advertisement
  /-- 'osmrtnica' -/
  | deathNotice
  deriving Repr, DecidableEq

/-- Whose notice it is. -/
inductive Issuer where
  | authority
  | company
  | otherLegalPerson
  | privatePerson
  deriving Repr, DecidableEq

inductive Place where
  /-- Anyone may enter: a street, a square. -/
  | openToAll
  /-- The outer part of a house or flat that can be seen from a public place. -/
  | homeFront
  /-- Other private ground in view of the public but closed to it, as a fenced field beside a road. -/
  | closedInView
  /-- Where the public does not see it. -/
  | outOfView
  deriving Repr, DecidableEq

inductive Deed where
  | putsUp
  /-- Removes, damages or hinders the display of another's notice. -/
  | removes
  deriving Repr, DecidableEq

/-- One act of a natural person with one notice. -/
structure Act where
  deed : Deed
  kind : Kind
  issuer : Issuer
  place : Place
  /-- Against the rules of the unit of local self-government. -/
  againstMunicipalRules : Bool
  /-- Without authority (for the limb on removing). -/
  unauthorised : Bool
  /-- The act disturbed public order. -/
  disturbsOrder : Bool
  /-- No graver consequences and mitigating circumstances (ZP čl. 19). -/
  mitigating : Bool
  deriving Repr

/-- The fine imposed, in KM. -/
abbrev FineKM := Nat

def src (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act := "Zakon o javnom redu i miru",
    gazette := "Narodne novine Županije Zapadnohercegovačke 4/09", article }

/-- Čl. 2 tač. a: a place open to all; by way of exception an exposed part of a house or flat, where the act disturbed public order. -/
def PublicPlace (s : Act) : Prop := s.place = .openToAll ∨ (s.place = .homeFront ∧ s.disturbsOrder = true)

/-- čl. 9 st. 1 tač. c (quoted above). Conditions: a poster, notice, advertisement or death notice (the whole type `Kind`), whoever issued it, put up in a public place against the
municipality's rules. Compliant: exactly 50 KM. -/
def anyNotice : Norm Act FineKM :=
  { source := src "čl. 9 st. 1 tač. c"
    enacted := 20090326
    scope := fun s => s.deed = .putsUp ∧ PublicPlace s ∧ s.againstMunicipalRules = true
    deontic := .duty fun _ c => c = 50 }

/-- The heavier range, or below it down to 30 KM with mitigating circumstances. -/
def Range (s : Act) (c : FineKM) : Prop := c ≤ 800 ∧ (400 ≤ c ∨ (s.mitigating = true ∧ 30 ≤ c))

/-- A publicly displayed notice or advertisement of an authority, a company or another legal person. -/
def Those (s : Act) : Prop :=
  (s.kind = .notice ∨ s.kind = .advertisement) ∧ s.issuer ≠ .privatePerson ∧ s.place ≠ .outOfView

/-- čl. 11 st. 1 tač. d (quoted above), its limb on putting up. Conditions: one of 'those' notices or advertisements, against the municipality's rules. -/
def legalPersonsNotice : Norm Act FineKM :=
  { source := src "čl. 11 st. 1 tač. d"
    enacted := 20090326
    scope := fun s => s.deed = .putsUp ∧ Those s ∧ s.againstMunicipalRules = true
    deontic := .duty Range }

/-- Someone sticks a company's advertisement on a wall in the street, where the municipality's rules forbid it. -/
def street : Act :=
  { deed := .putsUp, kind := .advertisement, issuer := .company, place := .openToAll, againstMunicipalRules := true, unauthorised := false,
    disturbsOrder := false, mitigating := false }

/-- The same with a private person's advertisement: čl. 9 st. 1 tač. c only. -/
def privateAdvertisement : Act := { street with issuer := .privatePerson }

/-- The company's advertisement on a fenced field beside the road: čl. 11 st. 1 tač. d only. -/
def onTheField : Act := { street with place := .closedInView }

theorem no_common_fine {s : Act} (h : s.mitigating = false) (c : FineKM) : ¬ (c = 50 ∧ Range s c) := by
  intro ⟨hc, _, h2⟩
  subst hc
  rcases h2 with h2 | ⟨h2, _⟩
  · exact absurd h2 (by decide)
  · rw [h] at h2; exact Bool.noConfusion h2

/-- The witness in words: a person sticks a company's advertisement on a wall in the street against the municipality's rules, without mitigating circumstances. It is an
advertisement put up in a public place against those rules (čl. 9 st. 1 tač. c: exactly 50 KM) and a company's publicly displayed advertisement put up against the same
rules (čl. 11 st. 1 tač. d: at least 400 KM). No amount is both. The conditions cross (`privateAdvertisement`, `onTheField`), it is one act, and no clause orders the items. -/
theorem conflict : GenuineConflict anyNotice legalPersonsNotice :=
  ⟨street,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [anyNotice, PublicPlace, street]),
      Norm.applies_of_no_exceptions rfl (by simp [legalPersonsNotice, Those, street]), no_common_fine rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := privateAdvertisement) (by simp [anyNotice, PublicPlace, privateAdvertisement, street])
        (by simp [legalPersonsNotice, Those, privateAdvertisement, street]))
      (not_moreSpecific_of (t := onTheField) (by simp [legalPersonsNotice, Those, onTheField, street])
        (by simp [anyNotice, PublicPlace, onTheField, street]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Other ways to compare -/

/-- čl. 11 st. 1 tač. d with both limbs. -/
def wholeItem : Norm Act FineKM :=
  { legalPersonsNotice with
    scope := fun s => legalPersonsNotice.scope s ∨ (s.deed = .removes ∧ s.issuer ≠ .privatePerson ∧ s.place ≠ .outOfView ∧ s.unauthorised = true) }

theorem conflict_whole_item : GenuineConflict anyNotice wholeItem :=
  ⟨street,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [anyNotice, PublicPlace, street]),
      Norm.applies_of_no_exceptions rfl (by simp [wholeItem, legalPersonsNotice, Those, street]), no_common_fine rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := privateAdvertisement) (by simp [anyNotice, PublicPlace, privateAdvertisement, street])
        (by simp [wholeItem, legalPersonsNotice, Those, privateAdvertisement, street]))
      (not_moreSpecific_of (t := onTheField) (by simp [wholeItem, legalPersonsNotice, Those, onTheField, street])
        (by simp [anyNotice, PublicPlace, onTheField, street]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-- čl. 9 st. 1 tač. c for advertisements alone. -/
def anyAdvertisement : Norm Act FineKM := { anyNotice with scope := fun s => anyNotice.scope s ∧ s.kind = .advertisement }

/-- čl. 11 st. 1 tač. d for advertisements alone. -/
def legalPersonsAdvertisement : Norm Act FineKM :=
  { legalPersonsNotice with scope := fun s => legalPersonsNotice.scope s ∧ s.kind = .advertisement }

theorem conflict_advertisements_alone : GenuineConflict anyAdvertisement legalPersonsAdvertisement :=
  ⟨street,
    ⟨Norm.applies_of_no_exceptions rfl (by simp [anyAdvertisement, anyNotice, PublicPlace, street]),
      Norm.applies_of_no_exceptions rfl (by simp [legalPersonsAdvertisement, legalPersonsNotice, Those, street]), no_common_fine rfl⟩,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := privateAdvertisement) (by simp [anyAdvertisement, anyNotice, PublicPlace, privateAdvertisement, street])
        (by simp [legalPersonsAdvertisement, legalPersonsNotice, Those, privateAdvertisement, street]))
      (not_moreSpecific_of (t := onTheField) (by simp [legalPersonsAdvertisement, legalPersonsNotice, Those, onTheField, street])
        (by simp [anyAdvertisement, anyNotice, PublicPlace, onTheField, street]))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

/-! ## Readings not taken -/

/-- čl. 11 st. 1 tač. d if 'javno istaknute' meant 'in a public place'. -/
def displayedInPublicPlace : Norm Act FineKM :=
  { legalPersonsNotice with scope := fun s => legalPersonsNotice.scope s ∧ PublicPlace s }

theorem settled_if_display_means_public_place : Settled displayedInPublicPlace anyNotice :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ ⟨⟨h1, _, h3⟩, h4⟩ => ⟨h1, h4, h3⟩,
      privateAdvertisement, by simp [anyNotice, PublicPlace, privateAdvertisement, street],
      by simp [displayedInPublicPlace, legalPersonsNotice, Those, privateAdvertisement, street]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- čl. 11 st. 1 tač. d for advertisements alone, if 'te' reached the advertisements of anyone. -/
def anyonesAdvertisement : Norm Act FineKM :=
  { legalPersonsNotice with
    scope := fun s => s.deed = .putsUp ∧ s.kind = .advertisement ∧ s.place ≠ .outOfView ∧ s.againstMunicipalRules = true }

theorem settled_if_any_issuer_and_advertisements_alone : Settled anyAdvertisement anyonesAdvertisement :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun s ⟨⟨h1, h2, h3⟩, h4⟩ => ⟨h1, h4, fun h => by simp [PublicPlace, h] at h2, h3⟩,
      onTheField, by simp [anyonesAdvertisement, onTheField, street], by simp [anyAdvertisement, anyNotice, PublicPlace, onTheField, street]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- With mitigating circumstances 50 KM honours both items. -/
theorem shared_if_mitigated : (50 : FineKM) = 50 ∧ Range { street with mitigating := true } 50 :=
  ⟨rfl, by decide, Or.inr ⟨rfl, by decide⟩⟩

/-- The fines fixed for each of two misdemeanours (ZP čl. 24 st. 1). -/
structure Fixings where
  forAnyNotice : FineKM
  forLegalPersonsNotice : FineKM
  deriving Repr, DecidableEq

def anyNoticeIfTwo : Norm Act Fixings :=
  { source := anyNotice.source, scope := anyNotice.scope, deontic := .duty fun _ f => f.forAnyNotice = 50 }

def legalPersonsNoticeIfTwo : Norm Act Fixings :=
  { source := legalPersonsNotice.source, scope := legalPersonsNotice.scope, deontic := .duty fun s f => Range s f.forLegalPersonsNotice }

theorem no_collision_if_two (s : Act) : ¬ Collide anyNoticeIfTwo legalPersonsNoticeIfTwo s :=
  fun ⟨_, _, h⟩ => h ⟨50, 400⟩ ⟨rfl, by decide, Or.inl (by decide)⟩

end BihLaw.Findings.Bih2898
