import BihLaw.Defeasible

/-!
# BIH-2377, second formalization (MH-2186)

Written from the claim and the articles alone. Two rulebooks of the Federal Minister of Labour let the licence for professional
work on safety at work, and for the expert finding on shorter hours, be issued only to a company or institution with its seat in
the Federation. The Constitution of BiH forbids the entities to hinder the full freedom of movement of services across BiH.

The law gives the licence to every company or institution that meets the staff, organisational, technical and other conditions
(Zakon o zaštiti na radu čl. 64 st. 1) and names no seat. Without the licence the service cannot be provided in the Federation
at all, so a refusal for the seat alone closes the market: the plain case of 'ometati punu slobodu kretanja … usluga'.
The sentence of the Constitution has no exception; `no_collision_if_justified` shows what one would change.
-/

namespace BihLaw.Findings.Bih2377CrossCheck

/-- The two rulebooks of the Federal Minister of Labour, whose articles on this point read alike. -/
inductive Rulebook where
  /-- 23/21: the four kinds of professional work of čl. 4 (periodic examinations of harmful agents, of equipment and
  installations, training of workers, risk assessment). -/
  | authorisedOrganisations
  /-- 24/21: the expert finding on which shorter working hours rest (čl. 4). -/
  | shorterHours
  deriving Repr, DecidableEq

def rulebookSource : Rulebook → Source
  | .authorisedOrganisations =>
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu"
      gazette := "Službene novine Federacije BiH 23/21", article := "čl. 6" }
  | .shorterHours =>
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom"
      gazette := "Službene novine Federacije BiH 24/21", article := "čl. 6" }

/-- In force on the day after publication (čl. 26 and čl. 25): 24 and 26 March 2021. -/
def rulebookEnacted : Rulebook → Nat
  | .authorisedOrganisations => 20210325
  | .shorterHours => 20210327

/-- Where the applicant has its seat. -/
inductive Seat where
  | federation | republikaSrpska | brcko | abroad
  deriving Repr, DecidableEq

/-- An application to the Federal Minister for the licence of one of the rulebooks. -/
structure Situation where
  rulebook : Rulebook
  /-- 'privredno društvo ili ustanova' -/
  companyOrInstitution : Bool
  seat : Seat
  /-- The staff, technical and other conditions and the methodology (čl. 5) are met: with a seat in the Federation the
  applicant would get the licence. -/
  otherConditionsMet : Bool
  deriving Repr, DecidableEq

/-- What the Minister does with the application. -/
structure Conduct where
  issued : Bool
  deriving Repr, DecidableEq

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. I st. 4" }

/-- Čl. 6 of both rulebooks: "Dozvola za obavljanje [stručnih] poslova iz člana 4. ovog pravilnika može se izdati privrednom
društvu ili ustanovi sa sjedištem na teritoriji Federacije Bosne i Hercegovine". The heading ('Organizacijski uvjeti za
izdavanje dozvole') makes the seat a condition, so to anyone else the licence may not be issued. A branch does not help: čl. 7
speaks of branches of a company 'iz člana 6.', one with its seat in the Federation. -/
def seatRule (r : Rulebook) : Norm Situation Conduct :=
  { source := rulebookSource r
    enacted := rulebookEnacted r
    scope := fun s => s.rulebook = r
    deontic := .duty fun s c => c.issued = true → s.companyOrInstitution = true ∧ s.seat = .federation }

/-- Čl. I st. 4: "Postoji sloboda kretanja širom Bosne i Hercegovine. Bosna i Hercegovina i entiteti neće ometati punu slobodu
kretanja, lica, roba, usluga i kapitala širom Bosne i Hercegovine." It governs a decision of an entity's authority on a
provider established elsewhere in BiH that wants to provide the service in the entity. Where everything but the seat is in order,
refusing is the hindrance. A seat abroad is left out: the sentence speaks of movement within BiH. -/
def freeMovement : Norm Situation Conduct :=
  { source := constitutionSource
    enacted := 19951214
    scope := fun s => (s.seat = .republikaSrpska ∨ s.seat = .brcko) ∧ s.companyOrInstitution = true ∧
      s.otherConditionsMet = true
    deontic := .duty fun _ c => c.issued = true }

/-- A company from Republika Srpska that meets every other condition applies for the licence. -/
def witness (r : Rulebook) : Situation :=
  { rulebook := r, companyOrInstitution := true, seat := .republikaSrpska, otherConditionsMet := true }

theorem seatRule_applies (r : Rulebook) : (seatRule r).applies (witness r) := Norm.applies_of_no_exceptions rfl rfl

theorem freeMovement_applies (r : Rulebook) : freeMovement.applies (witness r) :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl⟩

/-- Each rulebook conflicts with the Constitution. -/
theorem conflict_each (r : Rulebook) : GenuineConflict (seatRule r) freeMovement :=
  ⟨witness r, ⟨seatRule_applies r, freeMovement_applies r, fun _ h => Seat.noConfusion (h.1 h.2).2⟩,
    unsettled_of_order_ne (by cases r <;> exact (by decide : Jurisdiction.fbih ≠ Jurisdiction.state))
      (fun h => h) (fun h => h)⟩

/-- **BIH-2377.** The company from Republika Srpska: the rulebook has the Minister refuse the licence for its seat, the
Constitution forbids the Federation to keep its services out. The later date of the rulebook does not matter, since the two are
norms of different legal orders, and neither gives way in its text. -/
theorem conflict : GenuineConflict (seatRule .authorisedOrganisations) freeMovement := conflict_each _

/-- The Constitution is the norm to apply (čl. III st. 3 tač. b). -/
theorem constitution_prevails (r : Rulebook) : Prevails freeMovement (seatRule r) (witness r) := by
  refine ⟨freeMovement_applies r, seatRule_applies r,
    ⟨.superior, Or.inr (Or.inl ⟨rfl, rfl, Or.inl (by cases r <;> rfl)⟩), fun h => h⟩, ?_⟩
  have hne : (seatRule r).source.jurisdiction ≠ freeMovement.source.jurisdiction := by
    cases r <;> exact (by decide : Jurisdiction.fbih ≠ Jurisdiction.state)
  intro β hp
  cases β with
  | specialis => exact hne hp.1
  | posterior => exact hne hp.1
  | superior =>
    rcases hp.1 with h | h | h
    · exact hne h.1
    · exact hne h.1
    · exact h
  | express =>
    rcases hp with h | h
    · exact h
    · exact h.1

/-- The same collision for a company from Brčko. -/
theorem collides_for_brcko (r : Rulebook) : Collide (seatRule r) freeMovement { witness r with seat := .brcko } :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨Or.inr rfl, rfl, rfl⟩,
    fun _ h => Seat.noConfusion (h.1 h.2).2⟩

/-- Control: a reading of čl. I st. 4 that lets an entity limit the freedom where that is `justified`. -/
def freeMovementUnless (justified : Situation → Prop) : Norm Situation Conduct :=
  { freeMovement with exceptions := [{ source := constitutionSource, holds := justified }] }

/-- Control: nothing collides where the seat condition were such a justified limit. The text writes no such exception, and the
rulebooks give no reason for the condition. -/
theorem no_collision_if_justified (r : Rulebook) (justified : Situation → Prop) (h : justified (witness r)) :
    ¬ Collide (seatRule r) (freeMovementUnless justified) (witness r) :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

/-! ### Added after the comparison

The first module leaves to a court whether the refusal hinders the freedom. The theorems above take it from the plain words; this
one states the same conflict with the determination as a hypothesis, as the finding lists it in `open_terms`. -/

/-- `Holds`: refusing this applicant for its seat alone hinders the full freedom of movement of services. -/
def hinders : OpenTerm Situation :=
  { term := "neće ometati punu slobodu kretanja, lica, roba, usluga i kapitala", source := constitutionSource
    decidedBy := "the court reviewing the refusal, in the end the Constitutional Court of BiH"
    why := "the article does not say which conditions for a service hinder its movement, nor whether a hindrance can be justified" }

def freeMovementIfHinders : Norm Situation Conduct :=
  { freeMovement with scope := fun s => freeMovement.scope s ∧ hinders.Holds s }

theorem conflict_if_hinders (r : Rulebook) (h : Determined [hinders] (witness r)) :
    GenuineConflict (seatRule r) freeMovementIfHinders := by
  exact ⟨witness r, ⟨seatRule_applies r, Norm.applies_of_no_exceptions rfl
      ⟨(freeMovement_applies r).1, h hinders (List.mem_singleton.mpr rfl)⟩, fun _ h => Seat.noConfusion (h.1 h.2).2⟩,
    unsettled_of_order_ne (by cases r <;> exact (by decide : Jurisdiction.fbih ≠ Jurisdiction.state))
      (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2377CrossCheck
