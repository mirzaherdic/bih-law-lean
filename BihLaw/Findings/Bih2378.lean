import BihLaw.Defeasible

/-!
# BIH-2378: a worker registered for insurance through employment in Republika Srpska may not do the licensed work (FBiH rulebooks 23/21 čl. 12 st. 2, 24/21 čl. 9) vs the entities may not hinder the free movement of persons and services (Ustav BiH čl. I st. 4)

Formalized in MH-1787.

**Modelling choices.**
* Who acts: the federal minister on an application for the licence that names this specialist. The licence needs a specialist in occupational medicine
  (23/21 čl. 11 st. 1 tač. a, 24/21 čl. 8 st. 1 tač. d). The specialist may be engaged by contract with a health institution (čl. 11 st. 4; čl. 8 st. 2), but
  must then meet the general conditions too (čl. 11 st. 5; čl. 8 st. 5). So the bar on the person decides the application.
* Those paragraphs exclude the objection that the staff must work full time for the organisation: a specialist engaged under them need not.
* The health institution may be anywhere, also in the Federation: the bar looks only at where the specialist is insured through employment. A specialist with one
  part-time job in each entity is barred even if the contracting institution is in the Federation. Nothing here depends on the institution's seat.
* Whether the bar 'ometa' the full freedom of movement is for a court: an open term. A justification from supervision could be argued (the rulebooks
  state none). Against it: a worker with a second job in the Federation or in Brčko is not barred.
-/

namespace BihLaw.Findings.Bih2378

open BihLaw

/-- Where the specialist is registered for compulsory insurance through employment. -/
structure Registration where
  federation : Bool
  republikaSrpska : Bool
  brcko : Bool
  deriving Repr

/-- An application that names a specialist engaged by contract with a health institution. -/
structure Application where
  registration : Registration
  /-- Another alternative of the bar holds: conditions for the end of employment or for rights from pension and disability insurance, or a post of director in
  another legal person. -/
  otherwiseBarred : Bool
  /-- The specialist has the education, experience and examination asked for. -/
  specialistQualified : Bool
  /-- The organisation meets all other conditions, the seat in the Federation included. -/
  otherConditionsMet : Bool
  deriving Repr

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine",
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09",
    article := "čl. I st. 4" }

def organisationsSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o uvjetima koje moraju ispunjavati ovlaštene organizacije za obavljanje stručnih poslova iz oblasti zaštite na radu",
    gazette := "Službene novine Federacije BiH 23/21", article := "čl. 12 st. 2, čl. 11 st. 5" }

def shorterHoursSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku skraćivanja radnog vremena na poslovima sa povećanim rizikom",
    gazette := "Službene novine Federacije BiH 24/21", article := "čl. 9, čl. 8 st. 5" }

/-- `Holds`: refusing the licence because of this specialist's insurance in Republika Srpska hinders the full freedom of movement of persons or services. -/
def hinders : OpenTerm Application :=
  { term := "neće ometati punu slobodu kretanja, lica, roba, usluga i kapitala"
    source := constitutionSource
    decidedBy := "the court reviewing the refusal, in the end the Constitutional Court of BiH"
    why := "the article does not say which conditions for work or a service hinder movement, nor whether a hindrance can be justified" }

/-- 'Poslove iz člana 4. ovog pravilnika ne može obavljati … radnik koji je po osnovu radnog odnosa prijavljen na obavezna osiguranja u entitetu Republika
Srpska', with the other alternatives of the same sentence. -/
def Barred (s : Application) : Prop := s.otherwiseBarred = true ∨ s.registration.republikaSrpska = true

/-- The licence is lawful only if the named specialist is not barred and all other conditions are met. -/
def insuranceRule (src : Source) (inForce : Nat) : Norm Application Bool :=
  { source := src
    enacted := inForce
    scope := fun _ => True
    deontic := .duty fun s issued => issued = true → ¬ Barred s ∧ s.specialistQualified = true ∧ s.otherConditionsMet = true }

/-- 23/21, in force on the day after its publication on 24. 3. 2021 (čl. 26). -/
def organisations : Norm Application Bool := insuranceRule organisationsSource 20210325

/-- 24/21, in force on the day after its publication on 26. 3. 2021 (čl. 25). -/
def shorterHours : Norm Application Bool := insuranceRule shorterHoursSource 20210327

/-- 'Bosna i Hercegovina i entiteti neće ometati punu slobodu kretanja, lica, roba, usluga i kapitala širom Bosne i Hercegovine.' Conditions encoded: only the
insurance in Republika Srpska stands against the application; the refusal hinders (open term). Then the entity's minister may not refuse. -/
def freeMovement : Norm Application Bool :=
  { source := constitutionSource
    scope := fun s => s.registration.republikaSrpska = true ∧ s.otherwiseBarred = false ∧ s.specialistQualified = true ∧
      s.otherConditionsMet = true ∧ hinders.Holds s
    deontic := .duty fun _ issued => issued = true }

/-- A qualified specialist in occupational medicine with one part-time job at a health institution in each entity. -/
def specialist : Application :=
  { registration := { federation := true, republikaSrpska := true, brcko := false }
    otherwiseBarred := false, specialistQualified := true, otherConditionsMet := true }

theorem genuine_of_insuranceRule (src : Source) (d : Nat) (hj : src.jurisdiction = .fbih) (h : Determined [hinders] specialist) :
    GenuineConflict (insuranceRule src d) freeMovement :=
  ⟨specialist,
    ⟨Norm.applies_of_no_exceptions rfl trivial,
      Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, h hinders (List.mem_singleton.mpr rfl)⟩,
      fun _ hc => (hc.1 hc.2).1 (Or.inr rfl)⟩,
    unsettled_of_order_ne (by simp [insuranceRule, freeMovement, constitutionSource, hj]) (fun h => h) (fun h => h)⟩

/-- An organisation applies for the licence for risk assessment and names the specialist, engaged by contract with the institution in the Federation. The
rulebook has the minister refuse because of the job in Republika Srpska; čl. I st. 4 forbids it, if it hinders movement. -/
theorem conflict (h : Determined [hinders] specialist) : GenuineConflict organisations freeMovement :=
  genuine_of_insuranceRule _ _ rfl h

/-- The same for the licence for expert findings on shorter hours (24/21). -/
theorem conflict_shorter_hours (h : Determined [hinders] specialist) : GenuineConflict shorterHours freeMovement :=
  genuine_of_insuranceRule _ _ rfl h

/-- The Constitution is the norm to apply (čl. III st. 3 tač. b); this names the norm and does not reconcile the two. -/
theorem constitution_superior : PrevailsBy .superior freeMovement organisations :=
  ⟨Or.inr (Or.inl ⟨rfl, rfl, Or.inl rfl⟩), fun h => h⟩

/-- Control: the same specialist with the second job in Brčko instead may be named; only the entity of the insurance makes the difference. -/
theorem not_barred_in_brcko :
    ¬ Barred { specialist with registration := { federation := true, republikaSrpska := false, brcko := true } } := by
  intro h
  rcases h with h | h <;> cases h

end BihLaw.Findings.Bih2378
