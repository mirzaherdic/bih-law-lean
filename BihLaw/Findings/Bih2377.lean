import BihLaw.Defeasible

/-!
# BIH-2377: licence of an authorised organisation only for a seat in the Federation (FBiH rulebooks 23/21 čl. 6, 24/21 čl. 6) vs the entities may not hinder the free movement of services (Ustav BiH čl. I st. 4)

Formalized in MH-1787.

**Modelling choices.**
* Who acts: the federal minister, a body of the entity, on an application (23/21 čl. 4, 18, 19; 24/21 čl. 4, 12). The conduct is whether the licence is issued.
* 'može se izdati privrednom društvu ili ustanovi sa sjedištem na teritoriji Federacije' is read as naming those who alone can get the licence. The article is
  headed 'Organizacijski uvjeti za izdavanje dozvole', and a licence is withdrawn when 'uvjete za dobijanje dozvole' are no longer met (23/21 čl. 21, 24/21
  čl. 14). Read as a mere power that leaves other seats open, it collides with nothing (`no_collision_if_enabling`).
* A branch gives no way round: čl. 7 of each rulebook speaks only of a branch of the company or institution of čl. 6.
* Whether a condition on the seat 'ometa' the full freedom of movement of services is for a court: an open term. The article states no ground of
  justification, so a court that accepts one says that there is no hindrance.
* A foreign company is left out of čl. I st. 4: the article speaks of movement 'širom Bosne i Hercegovine'.
-/

namespace BihLaw.Findings.Bih2377

open BihLaw

inductive Seat where
  | federation
  | republikaSrpska
  | brcko
  | abroad
  deriving Repr, DecidableEq

/-- An application for the licence. -/
structure Application where
  /-- The applicant is a 'privredno društvo ili ustanova'. -/
  companyOrInstitution : Bool
  seat : Seat
  /-- The staff, technical and other conditions of the rulebook are met. -/
  otherConditionsMet : Bool
  deriving Repr

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09",
    article := "čl. I st. 4" }

def organisationsSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
    gazette := "Službene novine Federacije BiH 23/21", article := "čl. 6" }

def shorterHoursSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom",
    gazette := "Službene novine Federacije BiH 24/21", article := "čl. 6" }

/-- `Holds`: refusing this applicant for its seat alone hinders the full freedom of movement of services. -/
def hinders : OpenTerm Application :=
  { term := "neće ometati punu slobodu kretanja, lica, roba, usluga i kapitala"
    source := constitutionSource
    decidedBy := "the court reviewing the refusal, in the end the Constitutional Court of BiH"
    why := "the article does not say which conditions for a service hinder its movement, nor whether a hindrance can be justified" }

/-- 'Dozvola … može se izdati privrednom društvu ili ustanovi sa sjedištem na teritoriji Federacije Bosne i Hercegovine'. It governs every
application; a licence issued to anyone else is unlawful. -/
def seatRule (src : Source) (inForce : Nat) : Norm Application Bool :=
  { source := src
    enacted := inForce
    scope := fun _ => True
    deontic := .duty fun s issued => issued = true → s.companyOrInstitution = true ∧ s.seat = .federation }

/-- 23/21, in force on the day after its publication on 24. 3. 2021 (čl. 26). -/
def organisations : Norm Application Bool := seatRule organisationsSource 20210325

/-- 24/21, in force on the day after its publication on 26. 3. 2021 (čl. 25). -/
def shorterHours : Norm Application Bool := seatRule shorterHoursSource 20210327

/-- 'Bosna i Hercegovina i entiteti neće ometati punu slobodu kretanja, lica, roba, usluga i kapitala širom Bosne i Hercegovine.' Conditions
encoded: a company or institution from another part of BiH; nothing but the seat stands against it; the refusal hinders (open term). Then the entity's
minister may not refuse. -/
def freeMovement : Norm Application Bool :=
  { source := constitutionSource
    scope := fun s => s.companyOrInstitution = true ∧ (s.seat = .republikaSrpska ∨ s.seat = .brcko) ∧ s.otherConditionsMet = true ∧ hinders.Holds s
    deontic := .duty fun _ issued => issued = true }

/-- A company from Banja Luka that meets every condition except the one on the seat. -/
def banjaLuka : Application := { companyOrInstitution := true, seat := .republikaSrpska, otherConditionsMet := true }

theorem genuine_of_seatRule (src : Source) (d : Nat) (hj : src.jurisdiction = .fbih) (h : Determined [hinders] banjaLuka) :
    GenuineConflict (seatRule src d) freeMovement :=
  ⟨banjaLuka,
    ⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl ⟨rfl, Or.inl rfl, rfl, h hinders (List.mem_singleton.mpr rfl)⟩,
      fun _ hc => Seat.noConfusion (hc.1 hc.2).2⟩,
    unsettled_of_order_ne (by simp [seatRule, freeMovement, constitutionSource, hj]) (fun h => h) (fun h => h)⟩

/-- The company from Banja Luka applies for the licence for work on safety at work. Čl. 6 of 23/21 has the minister refuse for the seat alone; čl. I st. 4
forbids the refusal, if it hinders the movement of services. -/
theorem conflict (h : Determined [hinders] banjaLuka) : GenuineConflict organisations freeMovement :=
  genuine_of_seatRule _ _ rfl h

/-- The same for the licence for expert findings on shorter hours (24/21). -/
theorem conflict_shorter_hours (h : Determined [hinders] banjaLuka) : GenuineConflict shorterHours freeMovement :=
  genuine_of_seatRule _ _ rfl h

/-- The Constitution is the norm to apply (čl. III st. 3 tač. b); this names the norm and does not reconcile the two. -/
theorem constitution_superior : PrevailsBy .superior freeMovement organisations :=
  ⟨Or.inr (Or.inl ⟨rfl, rfl, Or.inl rfl⟩), fun h => h⟩

/-- The reading not taken: čl. 6 only empowers the minister towards companies of the Federation and says nothing of others. -/
def enablingOnly : Norm Application Bool :=
  { source := organisationsSource
    scope := fun s => s.companyOrInstitution = true ∧ s.seat = .federation
    deontic := .permission fun _ issued => issued = true }

theorem no_collision_if_enabling (s : Application) : ¬ Collide enablingOnly freeMovement s := by
  intro ⟨ha, hb, _⟩
  have hf := ha.1.2
  rcases hb.1.2.1 with h | h <;> rw [hf] at h <;> cases h

end BihLaw.Findings.Bih2377
