import BihLaw.Defeasible

/-!
# BIH-4080: a patient's inspection of their own file on treatment for a mental disorder: every patient's right (Brčko Zakon o zdravstvenoj zaštiti čl. 41 st. 1) vs a file available exclusively to the court (Zakon o zaštiti lica s mentalnim poremećajima čl. 14 st. 1)

Formalized in MH-3550.

* Health care law (in force 11. 11. 2011, čl. 190) čl. 41 st. 1: 'Pacijent ima pravo uvida u svoju medicinsku dokumentaciju i može postavljati pitanja o sadržaju dokumentacije.' The institution is fined if it denies inspection (čl. 176 st. 1 tač. p). No exception for the mentally ill, while čl. 32 st. 1 writes one and čl. 33 st. 1 leaves room
  for a special law.
* Law on persons with mental disorders (12/06) čl. 14 st. 1: 'Ljekarska dokumentacija o liječenju lica s mentalnim poremećajima dostupna je isključivo sudu za potrebe postupka koji je u toku.' Handling the file contrary to čl. 14 is fined (čl. 41 tač. f). St. 4 lets data, not the file, be given to authorities with the person's consent.

**Priority: the result depends on how the two rules are compared, and no words decide.**
* By the file: čl. 41 covers every patient's file, čl. 14 only files on the treatment of mental disorders; who sees the file is what the rules regulate. The earlier rule is the special one, the later the general one, and nothing settles the pair (`conflict`).
* By the request: čl. 41 covers requests of the patient, čl. 14 requests of anybody. Then each covers cases the other does not, and the later law prevails (`settled_if_compared_by_request`).

**A third reading** removes the collision: čl. 14 st. 1 is about other persons only, between the duty of secrecy (čl. 13) and the data for authorities (st. 4), so the person's own inspection is not touched (`no_collision_if_others_only`). Against it: 'isključivo'.

**Outside this pair**: the state Zakon o zaštiti ličnih podataka (12/25) čl. 17 gives a person access to their own data, and čl. 25 lets a special law restrict it under conditions. It is the norm of another legal order and was not formalized.
-/

namespace BihLaw.Findings.Bih4080

open BihLaw

inductive Person where
  | patient
  | court
  /-- a family member, an authority, anybody else -/
  | other
  deriving DecidableEq, Repr

def healthSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zdravstvenoj zaštiti u Brčko distriktu Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 5/23 (prečišćeni tekst), 7/23, 31/24, 38/26", article := "čl. 41 st. 1" }

def mentalSource : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o zaštiti lica s mentalnim poremećajima",
    gazette := "Službeni glasnik Brčko distrikta BiH 12/06", article := "čl. 14 st. 1" }

/-- A patient's medical file. -/
structure File where
  /-- it records the treatment of a person with mental disorders -/
  mentalTreatment : Bool
  /-- court proceedings that need it are pending -/
  proceedings : Bool
  deriving Repr

/-- Čl. 41 st. 1 (quoted above). Condition: a patient's file, of any kind. Allowed: that the patient inspects it. The conduct is the person who is given the file. -/
def patientMayInspect : Norm File Person :=
  { source := healthSource
    enacted := 20111111
    scope := fun _ => True
    deontic := .permission fun _ c => c = .patient }

/-- Čl. 14 st. 1 (quoted above). Condition: a file on the treatment of a person with mental disorders. Compliant: only the court, for pending proceedings. `enacted`: adopted on 25. 1. 2006 and published in 12/06; the day is not known, and only the year matters here. -/
def courtOnly : Norm File Person :=
  { source := mentalSource
    enacted := 20061231
    scope := fun s => s.mentalTreatment = true
    deontic := .duty fun s c => c = .court ∧ s.proceedings = true }

/-- The file of a person treated for depression; no court proceedings. -/
def witness : File := { mentalTreatment := true, proceedings := false }

/-- The person treated asks to see this file. Čl. 41 gives every patient that right; čl. 14 keeps files of this kind for the court alone. -/
theorem conflict : GenuineConflict patientMayInspect courtOnly := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl trivial, Norm.applies_of_no_exceptions rfl rfl, .patient, rfl, fun h => Person.noConfusion h.1⟩, ?_⟩
  have h := unsettled_specialis_posterior (a := courtOnly) (b := patientMayInspect)
    ⟨rfl, rfl, fun _ _ => trivial, { witness with mentalTreatment := false }, trivial, fun h => Bool.noConfusion h⟩
    ⟨rfl, rfl, by decide, by decide, by decide⟩
  exact ⟨h.2, h.1⟩

/-- A request to see a file. The conduct is whether it is granted. -/
structure Request where
  file : File
  by_ : Person
  deriving Repr

def patientsRequest : Norm Request Bool :=
  { source := healthSource
    enacted := 20111111
    scope := fun r => r.by_ = .patient
    deontic := .permission fun _ c => c = true }

def anybodysRequest : Norm Request Bool :=
  { source := mentalSource
    enacted := 20061231
    scope := fun r => r.file.mentalTreatment = true
    deontic := .duty fun r c => c = true → r.by_ = .court ∧ r.file.proceedings = true }

/-- Control: compared by the request, the two rules still collide, but their conditions cross and the later health care law prevails. -/
theorem settled_if_compared_by_request :
    Collide patientsRequest anybodysRequest ⟨witness, .patient⟩ ∧ Settled patientsRequest anybodysRequest := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl, true, rfl, fun h => Person.noConfusion (h rfl).1⟩,
    ⟨.posterior, rfl, rfl, rfl, by decide, by decide, by decide⟩, fun β h => ?_⟩
  cases β with
  | specialis => exact Person.noConfusion (h.2.2.1 ⟨witness, .other⟩ rfl)
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h
  | express =>
    rcases h with h | h
    · exact h
    · exact h.1

/-- Control: if čl. 14 st. 1 speaks only of persons other than the patient, nothing collides. -/
theorem no_collision_if_others_only (s : File) :
    ¬ Collide patientMayInspect { courtOnly with deontic := .duty fun s c => c ≠ .patient → c = .court ∧ s.proceedings = true } s :=
  fun ⟨_, _, _, hp, hn⟩ => hn fun h => absurd hp h

end BihLaw.Findings.Bih4080
