import BihLaw.Defeasible

/-!
# BIH-2378, second formalization (MH-2186)

Written from the claim and the articles alone. Two rulebooks of the Federal Minister of Labour keep from the licensed work of an
authorised organisation every worker who is registered for compulsory insurance through employment in Republika Srpska. The
Constitution of BiH forbids the entities to hinder the full freedom of movement of persons and services across BiH.

The minimum staff of an organisation must be employed there full time (23/21 čl. 8 to 11, 24/21 čl. 8), so such a worker is as a
rule insured in the Federation. The bar has its own field beside that: the doctor or psychologist engaged under a contract with
a health institution (23/21 čl. 11 st. 4 and 5, 24/21 čl. 8 st. 2 and 5), and anyone who works beyond the minimum staff.
A worker with another job in the Federation or in Brčko is not barred, only one with a job in Republika Srpska. So the bar turns
on the entity and not on the second job. The sentence of the Constitution has no exception; `no_collision_if_justified` shows
what one would change.
-/

namespace BihLaw.Findings.Bih2378CrossCheck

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
      gazette := "Službene novine Federacije BiH 23/21", article := "čl. 12 st. 2; čl. 11 st. 5" }
  | .shorterHours =>
    { jurisdiction := .fbih, rank := .bylaw
      act := "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom"
      gazette := "Službene novine Federacije BiH 24/21", article := "čl. 9; čl. 8 st. 5" }

/-- In force on the day after publication (čl. 26 and čl. 25): 24 and 26 March 2021. -/
def rulebookEnacted : Rulebook → Nat
  | .authorisedOrganisations => 20210325
  | .shorterHours => 20210327

/-- Where a person is registered for compulsory insurance on the basis of employment. -/
inductive InsuredIn where
  | federation | republikaSrpska | brcko | nowhere
  deriving Repr, DecidableEq

/-- How the person would work in the authorised organisation. -/
inductive Engagement where
  /-- Minimum staff: 'u radnom odnosu na neodređeno vrijeme sa punim radnim vremenom'. -/
  | minimumStaff
  /-- A doctor or psychologist under the 'poseban ugovor' with a health institution. -/
  | healthInstitutionContract
  /-- Anyone beyond the minimum. -/
  | additional
  deriving Repr, DecidableEq

/-- Whether a person may do licensed work of an authorised organisation, as the Ministry decides it when it issues, supervises
or withdraws the licence (23/21 čl. 18, 21, 22; 24/21 čl. 12, 14, 15). -/
structure Situation where
  rulebook : Rulebook
  engagement : Engagement
  insuredIn : InsuredIn
  /-- 'ispunilo uvjete za prestanak radnog odnosa, odnosno uvjete za sticanje prava iz penzijsko-invalidskog osiguranja' -/
  meetsPensionConditions : Bool
  /-- 'radnik koji obavlja poslove direktora u drugom pravnom licu' -/
  directorElsewhere : Bool
  /-- Everything else is in order (profession, experience, professional examination, contract): were the person insured in the
  Federation, they would be accepted. -/
  otherConditionsMet : Bool
  deriving Repr, DecidableEq

/-- Whether the person is accepted for the work. -/
structure Conduct where
  accepted : Bool
  deriving Repr, DecidableEq

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. I st. 4" }

/-- 23/21 čl. 12 st. 2, 24/21 čl. 9: "Poslove iz člana 4. ovog pravilnika ne može obavljati lice koje je … ispunilo uvjete za
prestanak radnog odnosa, odnosno uvjete za sticanje prava iz penzijsko-invalidskog osiguranja, radnik koji obavlja poslove
direktora u drugom pravnom licu ili radnik koji je po osnovu radnog odnosa prijavljen na obavezna osiguranja u entitetu
Republika Srpska." Three separate bars ('ili'), whatever the engagement; 23/21 čl. 11 st. 5 and 24/21 čl. 8 st. 5 repeat them for
those engaged through a health institution. The Minister withdraws the licence of an organisation that lets such a person work
(čl. 21 st. 1 tač. a and c; čl. 14 st. 1 tač. a and c). -/
def insuranceBar (r : Rulebook) : Norm Situation Conduct :=
  { source := rulebookSource r
    enacted := rulebookEnacted r
    scope := fun s => s.rulebook = r ∧
      (s.meetsPensionConditions = true ∨ s.directorElsewhere = true ∨ s.insuredIn = .republikaSrpska)
    deontic := .duty fun _ c => c.accepted = false }

/-- Čl. I st. 4: "Postoji sloboda kretanja širom Bosne i Hercegovine. Bosna i Hercegovina i entiteti neće ometati punu slobodu
kretanja, lica, roba, usluga i kapitala širom Bosne i Hercegovine." It governs a rule or decision of the Federation on a person
who works from another part of BiH and is to work, or provide a service, in the Federation. Where all else is in order, turning
the person away for that link is the hindrance. -/
def freeMovement : Norm Situation Conduct :=
  { source := constitutionSource
    enacted := 19951214
    scope := fun s => (s.insuredIn = .republikaSrpska ∨ s.insuredIn = .brcko) ∧ s.meetsPensionConditions = false ∧
      s.directorElsewhere = false ∧ s.otherConditionsMet = true
    deontic := .duty fun _ c => c.accepted = true }

/-- A specialist in occupational medicine employed by a health institution in Republika Srpska, engaged under a contract with
it, meets every other condition. -/
def witness (r : Rulebook) : Situation :=
  { rulebook := r, engagement := .healthInstitutionContract, insuredIn := .republikaSrpska
    meetsPensionConditions := false, directorElsewhere := false, otherConditionsMet := true }

theorem insuranceBar_applies (r : Rulebook) : (insuranceBar r).applies (witness r) :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr rfl)⟩

theorem freeMovement_applies (r : Rulebook) : freeMovement.applies (witness r) :=
  Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩

theorem clash (r : Rulebook) (s : Situation) : Deontic.Clash (insuranceBar r).deontic freeMovement.deontic s :=
  fun _ h => Bool.noConfusion (Eq.trans (Eq.symm h.1) h.2)

/-- Each rulebook conflicts with the Constitution. -/
theorem conflict_each (r : Rulebook) : GenuineConflict (insuranceBar r) freeMovement :=
  ⟨witness r, ⟨insuranceBar_applies r, freeMovement_applies r, clash r _⟩,
    unsettled_of_order_ne (by cases r <;> exact (by decide : Jurisdiction.fbih ≠ Jurisdiction.state))
      (fun h => h) (fun h => h)⟩

/-- **BIH-2378.** The doctor from the health institution in Republika Srpska: the rulebook keeps them from the work because they
are insured there, the Constitution forbids the Federation to keep them out. Norms of different legal orders, neither of
which gives way in its text. -/
theorem conflict : GenuineConflict (insuranceBar .authorisedOrganisations) freeMovement := conflict_each _

/-- The result does not depend on whether 'zdravstvena ustanova' takes in one of Republika Srpska: a person engaged
beyond the minimum staff meets the same bar. -/
theorem collides_beyond_minimum_staff (r : Rulebook) :
    Collide (insuranceBar r) freeMovement { witness r with engagement := .additional } :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inr (Or.inr rfl)⟩,
    Norm.applies_of_no_exceptions rfl ⟨Or.inl rfl, rfl, rfl, rfl⟩, clash r _⟩

/-- The Constitution is the norm to apply (čl. III st. 3 tač. b). -/
theorem constitution_prevails (r : Rulebook) : Prevails freeMovement (insuranceBar r) (witness r) := by
  refine ⟨freeMovement_applies r, insuranceBar_applies r,
    ⟨.superior, Or.inr (Or.inl ⟨rfl, rfl, Or.inl (by cases r <;> rfl)⟩), fun h => h⟩, ?_⟩
  have hne : (insuranceBar r).source.jurisdiction ≠ freeMovement.source.jurisdiction := by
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

/-- The same person insured in the Federation is not barred: the bar turns on the entity. -/
theorem not_barred_if_insured_in_federation (r : Rulebook) :
    ¬ (insuranceBar r).applies { witness r with insuredIn := .federation } := by
  intro h
  rcases h.1.2 with h | h | h <;> cases h

/-- Control: a reading of čl. I st. 4 that lets an entity limit the freedom where that is `justified`. -/
def freeMovementUnless (justified : Situation → Prop) : Norm Situation Conduct :=
  { freeMovement with exceptions := [{ source := constitutionSource, holds := justified }] }

/-- Control: nothing collides where the bar were such a justified limit. The text writes no such exception, and the rulebooks
give no reason for the bar. -/
theorem no_collision_if_justified (r : Rulebook) (justified : Situation → Prop) (h : justified (witness r)) :
    ¬ Collide (insuranceBar r) (freeMovementUnless justified) (witness r) :=
  not_collide_of_defeated_right ⟨_, List.mem_singleton.mpr rfl, h⟩

/-! ### Added after the comparison

The first module leaves to a court whether the refusal hinders the freedom. The theorems above take it from the plain words; this
one states the same conflict with the determination as a hypothesis, as the finding lists it in `open_terms`. -/

/-- `Holds`: turning the person away for the insurance in Republika Srpska hinders the full freedom of movement of persons or services. -/
def hinders : OpenTerm Situation :=
  { term := "neće ometati punu slobodu kretanja, lica, roba, usluga i kapitala", source := constitutionSource
    decidedBy := "the court reviewing the refusal, in the end the Constitutional Court of BiH"
    why := "the article does not say which conditions for work or a service hinder movement, nor whether a hindrance can be justified" }

def freeMovementIfHinders : Norm Situation Conduct :=
  { freeMovement with scope := fun s => freeMovement.scope s ∧ hinders.Holds s }

theorem conflict_if_hinders (r : Rulebook) (h : Determined [hinders] (witness r)) :
    GenuineConflict (insuranceBar r) freeMovementIfHinders := by
  exact ⟨witness r, ⟨insuranceBar_applies r, Norm.applies_of_no_exceptions rfl
      ⟨(freeMovement_applies r).1, h hinders (List.mem_singleton.mpr rfl)⟩, clash r _⟩,
    unsettled_of_order_ne (by cases r <;> exact (by decide : Jurisdiction.fbih ≠ Jurisdiction.state))
      (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2378CrossCheck
