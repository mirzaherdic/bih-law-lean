import BihLaw.Defeasible

/-!
# BIH-1755, cross-check (MH-1544)

Made from the claim and the articles in `corpus/`, before the first formalization was opened.

A police officer of Zeničko-dobojski kanton holds data an authorised person has marked with a level of secrecy. The minister
releases the officer from the duty of secrecy 'iz valjanog razloga' (čl. 37 st. 3 of the cantonal law), so the officer may
tell it to a person with no right of access. The state law on secret data binds the officer to keep it until the
marking is removed (čl. 11 st. 1); a release of the person who holds the data is not among the ways its secrecy ends
(čl. 25 st. 1).
-/

namespace BihLaw.Findings.Bih1755CrossCheck

/-! ## Situations -/

/-- The holder's tie to the cantonal police body ('sadašnjeg ili bivšeg policijskog službenika'). -/
inductive Service where
  | current
  | former
  /-- never a police officer of the canton -/
  | none
  deriving DecidableEq

/-- The data held. -/
structure Data where
  /-- 'povjerljivi podaci i materijali' the holder came upon in the sense of čl. 37 st. 1 of the cantonal law -/
  confidential : Bool
  /-- relates to public security, defence, foreign affairs or intelligence and security, and its disclosure could
  endanger the integrity of BiH (state law, čl. 4 tač. a, čl. 8) -/
  protectedField : Bool
  /-- 'ovlaštena osoba označila oznakom tajnosti' (čl. 4 tač. a, čl. 13, čl. 24 st. 1) -/
  markedByAuthorisedPerson : Bool
  /-- secrecy set to hide a crime, an abuse, an illegality or an administrative error (čl. 9) -/
  markedToHideIllegality : Bool
  /-- the marking has been removed ('skidanje oznake tajnosti', čl. 11 st. 1) -/
  markingRemoved : Bool
  /-- secrecy has ended by date, event, lapse of time or the authorised person's decision (čl. 25 st. 1 and 2) -/
  secrecyEnded : Bool
  /-- data of another state or an international organisation, under an agreement (čl. 4 tač. b, čl. 12) -/
  foreign : Bool

/-- A person who holds data, and the minister's release if any. -/
structure Holder where
  service : Service
  /-- has or had 'zakonsko ovlaštenje za pristup tajnim podacima' for the data (state law, čl. 11 st. 1) -/
  accessAuthority : Bool
  data : Data
  /-- the minister has released the holder from the duty of secrecy for this data -/
  released : Bool
  /-- the release was given 'po zahtjevu ovlaštenog organa' -/
  requestedByAuthorisedBody : Bool

inductive Recipient where
  /-- has access to the data under the state law (čl. 5, 6, 64 to 67) -/
  | entitled
  /-- 'neovlaštena osoba' -/
  | unauthorised
  deriving DecidableEq

/-- What the holder does with the data. -/
inductive Conduct where
  | keep
  | disclose (to : Recipient)
  deriving DecidableEq

/-! ## Sources -/

def cantonArt (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o policijskim službenicima Zeničko-dobojskog kantona",
    gazette := "Službene novine Zeničko-dobojskog kantona 4/14 – prečišćeni tekst, 2/18, 1/25, 16/25", article }

def stateArt (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zaštiti tajnih podataka",
    gazette := "Službeni glasnik BiH 54/05, 12/09", article }

/-! ## The cantonal permission -/

/-- 'iz valjanog razloga' (čl. 37 st. 3). -/
def validReason : OpenTerm Holder :=
  { term := "iz valjanog razloga", source := cantonArt "čl. 37 st. 3",
    decidedBy := "the minister of internal affairs of the canton",
    why := "the law does not say which reasons are valid" }

/-- čl. 37 st. 3: 'Ministar može iz valjanog razloga ili po zahtjevu ovlaštenog organa, osloboditi sadašnjeg ili bivšeg
policijskog službenika obaveze čuvanja tajnosti podataka.'

The conditions: a present or former police officer (čl. 2: employed in the Uprava policije of the cantonal ministry);
data under the duty of čl. 37 st. 1 ('će čuvati kao tajne sve povjerljive podatke i materijale do kojih dođe'), which goes on after the service ends (čl. 37 st. 4); the minister's release, for a
valid reason **or** at the request of an authorised body. The article does not except data marked secret, and čl. 37 st. 2
('podacima koji su određeni kao tajni') shows the article has such data in view. A person released from the duty to
keep data secret may tell it; the article limits neither the recipient nor the extent. -/
def release : Norm Holder Conduct :=
  { source := cantonArt "čl. 37 st. 3"
    scope := fun s => (s.service = .current ∨ s.service = .former) ∧ s.data.confidential = true ∧
      s.released = true ∧ (validReason.Holds s ∨ s.requestedByAuthorisedBody = true)
    deontic := .permission fun _ _ => True }

/-! ## The state duty -/

/-- 'Tajni podatak' (state law, čl. 4 tač. a and čl. 8), without what čl. 9 takes out ('Ne može imati karakter tajnosti
onaj podatak kojem se tajnost određuje s namjerom prikrivanja …'), and before its secrecy ends. čl. 25 st. 1: 'Tajnost
podatka, odnosno dokumenta prestaje: a) određenog datuma, b) završetkom određenog događaja, c) istekom određenog
vremena, i d) ukidanjem tajnosti od strane ovlaštene osobe.' The last is a decision on the data, reasoned in
writing (čl. 22), not on one person's duty: `Holder.released` does not enter here. -/
def Data.Secret (d : Data) : Prop :=
  d.protectedField = true ∧ d.markedByAuthorisedPerson = true ∧ d.markedToHideIllegality = false ∧
    d.secrecyEnded = false

/-- čl. 12 st. 1: data of another state or an international organisation is kept 'u skladu sa sporazumom'. Read
widely: all of it is taken out. -/
def foreignData : Exception Holder :=
  { source := stateArt "čl. 12 st. 1", holds := fun s => s.data.foreign = true }

/-- čl. 11 st. 1: 'Svi zvaničnici iz člana 5., odnosno člana 6. Zakona, kao i ostali zvaničnici i zaposlenici, koji
imaju zakonsko ovlaštenje za pristup tajnim podacima, imaju obavezu čuvati tajnim podatke sve do skidanja oznake
tajnosti s njih bez obzira na to kako su do njih došli, a to važi i nakon isteka njihovog mandata, prestanka radnog
odnosa, …'

Employees of 'organi uprave na svim drugim nivoima vlasti' are bound (čl. 2), so those of a cantonal ministry are.
Keeping is 'sprečavanje njihovog otkrivanja … od neovlaštene osobe' (čl. 4 tač. h): telling a person entitled to the
data is not a breach of this duty. -/
def keepSecret : Norm Holder Conduct :=
  { source := stateArt "čl. 11 st. 1"
    scope := fun s => (s.service = .current ∨ s.service = .former) ∧ s.accessAuthority = true ∧
      s.data.Secret ∧ s.data.markingRemoved = false
    exceptions := [foreignData]
    deontic := .duty fun _ c => c ≠ .disclose .unauthorised }

/-! ## The conflict -/

/-- No rule settles the pair: the laws are of different legal orders and čl. 37 st. 3 has no clause giving way. -/
theorem unsettled : ¬ Settled release keepSecret ∧ ¬ Settled keepSecret release :=
  unsettled_of_order_ne (by simp [release, keepSecret, cantonArt, stateArt]) (fun h => h) (fun h => h)

/-- Wherever both govern, the released holder may tell an unauthorised person and may not. -/
theorem genuine_at (s : Holder) (hr : release.scope s) (hk : keepSecret.scope s) (hf : s.data.foreign = false) :
    GenuineConflictAt release keepSecret s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hr, ⟨hk, ?_⟩, .disclose .unauthorised, trivial, fun h => h rfl⟩,
    unsettled⟩
  intro e he
  simp only [keepSecret, List.mem_singleton] at he
  subst he
  simp [foreignData, hf]

/-- Police data marked by an authorised person, its marking still on it. -/
def markedData : Data :=
  { confidential := true, protectedField := true, markedByAuthorisedPerson := true, markedToHideIllegality := false,
    markingRemoved := false, secrecyEnded := false, foreign := false }

/-- An officer with access to the data, released by the minister on the minister's own motion. -/
def officer (service : Service) : Holder :=
  { service, accessAuthority := true, data := markedData, released := true, requestedByAuthorisedBody := false }

/-- A serving officer of the canton's Uprava policije, with authority for access, holds data marked secret. The
minister, for a reason the minister finds valid (the hypothesis), releases the officer. čl. 37 st. 3 then lets the officer
tell it to a person without access; čl. 11 st. 1 of the state law forbids it while the marking stands. -/
theorem conflict (h : Determined [validReason] (officer .current)) : GenuineConflict release keepSecret :=
  ⟨officer .current, genuine_at _ ⟨.inl rfl, rfl, rfl, .inl (h _ (List.mem_singleton.mpr rfl))⟩
    ⟨.inl rfl, rfl, ⟨rfl, rfl, rfl, rfl⟩, rfl⟩ rfl⟩

/-- The same after the officer has left the service. -/
theorem conflict_former (h : validReason.Holds (officer .former)) :
    GenuineConflictAt release keepSecret (officer .former) :=
  genuine_at _ ⟨.inr rfl, rfl, rfl, .inl h⟩ ⟨.inr rfl, rfl, ⟨rfl, rfl, rfl, rfl⟩, rfl⟩ rfl

/-- čl. 87 st. 2 of the state law: 'Do usaglašavanja zakona … trenutno važeći propisi primjenjivat će se uporedo sa
Zakonom, a u slučaju različitih rješenja, primjenjivat će se odredbe ovoga zakona.' It speaks of the rules in force in
2005. Even read as covering the cantonal law, it says which norm to apply across legal orders and leaves the
cantonal provision defective: the pair stays unsettled. -/
theorem unsettled_with_priority_clause :
    ¬ Settled release { keepSecret with overrides := fun src => src.act = release.source.act } ∧
      ¬ Settled { keepSecret with overrides := fun src => src.act = release.source.act } release :=
  unsettled_of_order_ne (by simp [release, keepSecret, cantonArt, stateArt]) (fun h => h) (fun h => h)

end BihLaw.Findings.Bih1755CrossCheck
