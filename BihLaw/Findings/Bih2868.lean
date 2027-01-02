import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2868 (rejected): consent to the statute of the Veterinary Chamber of the Federation: the federal minister's (FBiH Zakon o veterinarstvu čl. 114 st. 4) and the Government's (state Zakon o veterinarstvu u BiH čl. 60 st. 2, čl. 75 tač. b)

Formalized in MH-2017. Acts as in BIH-2867: "ZVS" 34/02, "ZVF" 46/00.

* ZVF čl. 114 st. 4: 'Na statut Veterinarske komore saglasnost daje federalni ministar.'
* ZVS čl. 60 st. 1: 'Veterinarska komora donosi statut …' St. 2: 'Vlada Republike Srpske i Vlada Federacije Bosne i Hercegovine daju
  saglasnost na statut veterinarske komore koja im administrativno pripada u onom dijelu koji se odnosi na javno ovlaštenje.' Čl. 75
  tač. b repeats it.

**Why nothing collides.** Each law asks for one consent and neither says that its own is enough, that the statute takes effect with it,
or that no other body may consent. The Chamber asks the minister and the Government, and each does what its law says. Here the test of
BIH-2867 and BIH-2869 comes out the other way: there the state law says that the organisation 'može' work, or that the import
'dozvoljava se', on the one decision; čl. 60 has no such words. Nor is it one act that only one body can do: a consent is given to an
act of the Chamber, and two bodies can give one each. If one refuses, its law's condition is not met; the other law does not order the
Chamber to apply the statute all the same. This is an inference from silence; the two other readings are proved as controls.
-/

namespace BihLaw.Findings.Bih2868

open BihLaw

/-- A statute, or a change of it, that the Chamber of the Federation has adopted. -/
structure Statute where
  /-- It concerns the Chamber's public powers (ZVS čl. 60 st. 2; for example the licences, čl. 58 st. 3 to 5). -/
  onPublicPowers : Bool
  deriving DecidableEq, Repr

/-- Whose consent the Chamber has when it applies the statute. -/
structure Consents where
  minister : Bool
  government : Bool
  deriving DecidableEq, Repr

def stateSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o veterinarstvu u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 34/02", article := "čl. 60 st. 2, čl. 75 st. 1 tač. b" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o veterinarstvu",
    gazette := "Službene novine Federacije BiH 46/00", article := "čl. 114 st. 4" }

/-- ZVF čl. 114 st. 4 (quoted above). No condition. Compliant: the minister has consented. -/
def fbihConsent : Norm Statute Consents :=
  { source := fbihSrc, enacted := 20001110, scope := fun _ => True
    deontic := .duty fun _ c => c.minister = true }

/-- ZVS čl. 60 st. 2 (quoted above). Condition encoded: the part on public powers. Compliant: the Government has consented. -/
def stateConsent : Norm Statute Consents :=
  { source := stateSrc, enacted := 20021130, scope := fun s => s.onPublicPowers = true
    deontic := .duty fun _ c => c.government = true }

/-- With both consents both laws are honoured, whatever the statute is about. -/
theorem no_collision (s : Statute) : ¬ Collide fbihConsent stateConsent s :=
  fun ⟨_, _, h⟩ => h ⟨true, true⟩ ⟨rfl, rfl⟩

/-- The two consents can stand side by side: no genuine conflict. -/
theorem not_genuine : ¬ GenuineConflict fbihConsent stateConsent :=
  fun ⟨s, hc, _⟩ => no_collision s hc

/-- A change of the part on licences. -/
def witness : Statute := { onPublicPowers := true }

/-- The reading not followed: each law reserves the consent to its body alone. -/
def fbihAlone : Norm Statute Consents :=
  { fbihConsent with deontic := .duty fun _ c => c = ⟨true, false⟩ }

def stateAlone : Norm Statute Consents :=
  { stateConsent with deontic := .duty fun _ c => c = ⟨false, true⟩ }

/-- Control: on that reading the conflict would be genuine. -/
theorem conflict_if_exclusive : GenuineConflict fbihAlone stateAlone :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h, h'⟩ => by rw [h] at h'; exact absurd h' (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The other reading not followed: the Government's consent is enough for the Chamber to apply that part of the statute. -/
def stateEnough : Norm Statute Consents :=
  { stateConsent with deontic := .permission fun _ c => c.government = true }

/-- Control: on that reading too, for a statute the Government approved and the minister did not. -/
theorem conflict_if_enough : GenuineConflict stateEnough fbihConsent :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl trivial,
    ⟨false, true⟩, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih2868
