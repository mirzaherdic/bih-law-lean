import BihLaw.Defeasible

/-!
# BIH-3067: foreign child under 14 on a school trip, on the school's list, without the parents' certified consent (state Zakon o graničnoj kontroli čl. 45 st. 2, Zakon o strancima čl. 17 st. 3 vs rulebook čl. 6 st. 4)

Formalized in MH-2122.

**The border control law**, čl. 45 st. 2: 'Za prelazak državne granice maloljetno lice mlađe od 14 godina odnosno poslovno nesposobno lice, kada putuje u pratnji drugog lica koje mu nije roditelj ili zakonski zastupnik, mora imati ovjerenu saglasnost oba roditelja, ako
zajednički ostvaruju roditeljsko pravo, ili zakonskog zastupnika.' It covers foreigners too ('maloljetno lice'), and has no exception for groups, schools or events, and no clause that leaves one to a bylaw or a treaty.

**The aliens law**, čl. 17 st. 3: a foreigner under 14 with an own travel document may cross with a parent, legal representative or guardian, or with a person authorised 'uz potpisanu i ovjerenu punomoć', 'ili mora imati saglasnost roditelja, odnosno zakonskog zastupnika ili
staratelja ako putuje bez pratnje'.

**The rulebook** (issued under the aliens law), čl. 6 st. 4: 'Smatra se da stranac maloljetnik posjeduje saglasnost zakonskog zastupnika ako: … b) ako je u sastavu školske ekskurzije, a nalazi se na spisku učesnika ekskurzije ovjerenom od nadležne školske ustanove ili
c) učestvuje u sportskoj, kulturnoj ili sličnoj manifestaciji i nalazi se na spisku učesnika.' A child under 14 with the consent may enter (st. 2); only one who fails a condition of the article is returned (st. 5). So the child on the list may cross without the consent.

**The doubts, settled from the text.**
* *Does the list only prove that the parents agreed?* The border control law asks for more than an agreement: the child must have the 'ovjerenu saglasnost', a certified document of the parents. The rulebook's own st. 3 says what the document holds, among others the 'potpis davaoca'. The
  school certifies who takes part, not what the parents signed; for an event (tač. c) nobody certifies the list. 'Smatra se da … posjeduje' is used because the child does not have the document. The reading not taken: `no_collision_if_list_is_consent`.
* *Does a child with a teacher still need the power of attorney of st. 2?* Then tač. b would do nothing for a school trip, which always has an escort. The reading not taken: `no_collision_if_paper_still_needed`.
* *The aliens law* asks for no form of the consent of a child without an authorised escort. If the parents did agree, a bylaw may say how that is shown, and nothing collides with čl. 17 st. 3 (`no_collision_aliens_law_if_agreed`); it collides where they gave neither power nor consent
  (`conflict_aliens_law`). The main theorem therefore rests on the border control law.

Whose consent the two laws ask for is another question (BIH-1705): here `certifiedConsent` is the document of everybody čl. 45 st. 2 names for the child.

**Priority.** A bylaw against a law: neither *specialis* nor *posterior* reaches across ranks; the law is the norm to apply (`law_prevails`), and it is also the later one. That the rulebook was not issued under the border control law changes nothing: a bylaw gives way to every law of its order.
-/

namespace BihLaw.Findings.Bih3067

open BihLaw

inductive Escort where
  | parentOrRepresentative
  /-- another person, such as a teacher or coach -/
  | other
  | none
  deriving DecidableEq, Repr

inductive Journey where
  /-- 'u sastavu školske ekskurzije' (tač. b) -/
  | schoolTrip
  /-- 'učestvuje u sportskoj, kulturnoj ili sličnoj manifestaciji' (tač. c) -/
  | event
  | individual
  deriving DecidableEq, Repr

structure Crossing where
  foreigner : Bool
  under14 : Bool
  withoutLegalCapacity : Bool
  ownTravelDocument : Bool
  escort : Escort
  journey : Journey
  /-- on the list of participants -/
  onList : Bool
  /-- the list is certified by the competent school -/
  listCertified : Bool
  deriving DecidableEq, Repr

/-- What the child crosses with. -/
structure Papers where
  /-- the certified consent of those čl. 45 st. 2 names -/
  certifiedConsent : Bool
  /-- a signed and certified power of attorney for the escort -/
  powerOfAttorney : Bool
  /-- the parents, legal representative or guardian consented, in whatever form -/
  consented : Bool
  deriving DecidableEq, Repr

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 6 st. 4" }

/-- Rulebook čl. 6 st. 4 tač. b, c, with st. 2, 5 (quoted above), for the children the laws are about: a foreigner under 14 with an own travel document, on the list, may cross whatever else the child carries. Tač. a (a child travelling by air) is left out. -/
def listIsEnough : Norm Crossing Papers :=
  { source := rulebook
    scope := fun s => s.foreigner = true ∧ s.under14 = true ∧ s.ownTravelDocument = true ∧ s.onList = true ∧
      ((s.journey = .schoolTrip ∧ s.listCertified = true) ∨ s.journey = .event)
    deontic := .permission fun _ _ => True }

/-- Border control law čl. 45 st. 2 (quoted above). -/
def certifiedConsentRequired : Norm Crossing Papers :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o graničnoj kontroli",
                gazette := "Službeni glasnik BiH 7/25", article := "čl. 45 st. 2" }
    scope := fun s => (s.under14 = true ∨ s.withoutLegalCapacity = true) ∧ s.escort = .other
    deontic := .duty fun _ p => p.certifiedConsent = true }

/-- Aliens law čl. 17 st. 3 (quoted above), for a child not with a parent, legal representative or guardian: the power of attorney of the escort or the parents' consent. -/
def powerOrConsentRequired : Norm Crossing Papers :=
  { source := { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
                gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article := "čl. 17 st. 3" }
    scope := fun s => s.foreigner = true ∧ s.under14 = true ∧ s.ownTravelDocument = true ∧ s.escort ≠ .parentOrRepresentative
    deontic := .duty fun _ p => p.powerOfAttorney = true ∨ p.consented = true }

def pupil : Crossing :=
  { foreigner := true, under14 := true, withoutLegalCapacity := false, ownTravelDocument := true, escort := .other,
    journey := .schoolTrip, onList := true, listCertified := true }

/-- The same child with a club at a tournament, on a list nobody certified. -/
def player : Crossing := { pupil with journey := .event, listCertified := false }

/-- The parents agreed to the trip, and there is no certified document. -/
def listOnly : Papers := { certifiedConsent := false, powerOfAttorney := false, consented := true }

def nothing : Papers := { certifiedConsent := false, powerOfAttorney := false, consented := false }

theorem collide : Collide listIsEnough certifiedConsentRequired pupil :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
    listOnly, trivial, fun h => Bool.noConfusion h⟩

/-- The witness in words: a foreign pupil of twelve with an own passport crosses the border with a teacher on a school trip. The school certified the list of participants, on which the child is; the parents agreed to the trip but signed no certified consent. The rulebook deems the child
to have the consent and lets the child cross; the border control law says the child must have the parents' certified consent. -/
theorem conflict : GenuineConflict listIsEnough certifiedConsentRequired :=
  ⟨pupil, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same for a sports or cultural event (tač. c). -/
theorem conflict_event : GenuineConflict listIsEnough certifiedConsentRequired :=
  ⟨player,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inr rfl⟩, Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl⟩,
      listOnly, trivial, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Against the aliens law: the parents gave neither a power of attorney nor any consent. -/
theorem conflict_aliens_law : GenuineConflict listIsEnough powerOrConsentRequired :=
  ⟨pupil,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl ⟨rfl, rfl⟩⟩,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, fun h => Escort.noConfusion h⟩,
      nothing, trivial, fun h => h.elim (fun h => Bool.noConfusion h) (fun h => Bool.noConfusion h)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails certifiedConsentRequired listIsEnough pupil :=
  (superior_beats_posterior (a := certifiedConsentRequired) (b := listIsEnough) rfl (by decide) (fun h => h) (fun h => h) collide.2.1 collide.1).2

/-- The rulebook read as a rule on proof only: the child may cross if the parents in fact agreed. -/
def listProvesAgreement : Norm Crossing Papers :=
  { listIsEnough with deontic := .permission fun _ p => p.consented = true }

/-- Control: read so, it does not collide with the aliens law. -/
theorem no_collision_aliens_law_if_agreed (s : Crossing) : ¬ Collide listProvesAgreement powerOrConsentRequired s :=
  fun ⟨_, _, _, h, hn⟩ => hn (Or.inr h)

/-- Control: with the border control law it collides even so, for the document is missing. -/
theorem conflict_even_if_agreed : GenuineConflict listProvesAgreement certifiedConsentRequired :=
  ⟨pupil, ⟨collide.1, collide.2.1, listOnly, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A reading not taken: the list counts as the certified consent of čl. 45 st. 2 itself. -/
def consentOrList : Norm Crossing Papers :=
  { certifiedConsentRequired with deontic := .duty fun s p => p.certifiedConsent = true ∨ s.onList = true }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_list_is_consent (s : Crossing) : ¬ Collide listIsEnough consentOrList s :=
  fun ⟨h, _, _, _, hn⟩ => hn (Or.inr h.1.2.2.2.1)

/-- A reading not taken: a child with a teacher still needs the certified paper of the rulebook's st. 2, here taken as the consent of čl. 45 st. 2. -/
def paperStillNeeded : Norm Crossing Papers :=
  { listIsEnough with deontic := .permission fun _ p => p.certifiedConsent = true }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_paper_still_needed (s : Crossing) : ¬ Collide paperStillNeeded certifiedConsentRequired s :=
  fun ⟨_, _, _, h, hn⟩ => hn h

end BihLaw.Findings.Bih3067
