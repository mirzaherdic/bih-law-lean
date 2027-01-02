import BihLaw.Defeasible

/-!
# BIH-4281: a pupil who moves home within Kanton 10 and the certificate of the former school (Zakon o osnovnom školstvu čl. 42 st. 3, čl. 44 st. 2, čl. 95 st. 1 tač. 6)

Rejected in MH-3703. Text: 12/04 with 12/08 applied (corpus `meta.json`); 12/08 wrote čl. 44 (until then a ban on expulsion), čl. 42 and 95 are of 12/04.

* čl. 42 st. 3: 'Kada učenik promijeni mjesto stanovanja, škola na čije se upisno područje učenik doselio, dužna je upisati učenika.'
* čl. 42 st. 6: 'Nakon upisa škola je dužna učenika unijeti u Registar i upisati u Matičnu knjigu učenika.'
* čl. 42 st. 7: 'Učeniku koji prelazi u drugu školu izdaje se svjedodžba "prijelaznica" temeljem koje nova škola učenika upisuje u svoj Registar i Matičnu knjigu učenika.'
* čl. 44 st. 1: 'učenik prelazi iz jedne u drugu osnovnu školu na temelju svjedodžbe prijevodnice.'
* čl. 44 st. 2: 'Osnovna škola iz koje učenik odlazi izdaje svjedodžbu prijevodnicu i ispisuje učenika u roku sedam dana od dana primitka obavijesti o upisu učenika u drugu osnovnu školu'
* čl. 95 st. 1 tač. 6: fined is the director 'ako upiše učenika bez prevodnice, koju popunjava škola iz koje je došao.'

'Prijelaznica', 'prijevodnica' and 'prevodnica' are read as one document.

**The reading** (`Issue.toPupilMoving`): the certificate is owed to a pupil 'koji prelazi', who passes to the other school on the strength of it (čl. 42 st. 7, čl. 44 st. 1). The seven days of čl. 44 st. 2 are the last day for issuing it and for striking
the pupil off; no words forbid it earlier. So the former school can issue it when the pupil leaves, the pupil brings it, and the new school enrols on it: both duties are kept. Čl. 42 st. 3 sets no day, so waiting for the paper is no refusal. It is an
inference, no express clause. MH-158 and MH-230 read the same words so in two cantons.

**Other readings, none with a genuine conflict.** The notice may be one that the school will take the pupil, sent before the enrolment (`Issue.onNoticeOfPlace`). Tač. 6 may mean the entry in the books, which follows the enrolment (`Issue.entryOnly`, čl. 42
st. 6, 7). And if the certificate could exist only after the enrolment (`Issue.onlyAfterEnrolment`), the two do collide (`collide_if_only_after`), but čl. 42 st. 3 speaks of the pupil who moved home, and čl. 95 of every pupil from another school (also the one
of čl. 42 st. 4): the narrower rule of the same act prevails (`settled_if_only_after`).
-/

namespace BihLaw.Findings.Bih4281

open BihLaw

/-- A pupil who asks a primary school of Kanton 10 for a place. -/
structure Pupil where
  /-- comes from another primary school -/
  fromOtherSchool : Bool
  /-- 'promijeni mjesto stanovanja', into this school's area -/
  movedIntoArea : Bool
  /-- already brings the certificate -/
  brings : Bool
  deriving DecidableEq, Repr

/-- What the new school does. -/
structure Conduct where
  /-- asks for the certificate, or sends notice that it will take the pupil, before it enrols -/
  asksFirst : Bool
  enrols : Bool
  /-- the certificate is there when the school enrols the pupil -/
  certificateAtEnrolment : Bool
  /-- enters the pupil in the Register and the Matična knjiga -/
  enters : Bool
  /-- the certificate is there when the school makes the entry -/
  certificateAtEntry : Bool
  deriving DecidableEq, Repr

/-- When the former school may issue the certificate, and what čl. 95 st. 1 tač. 6 calls 'upiše'. -/
inductive Issue where
  /-- to the pupil who is moving, at the latest seven days after the notice (the reading taken) -/
  | toPupilMoving
  /-- after notice that the new school will take the pupil -/
  | onNoticeOfPlace
  /-- only after the enrolment, but tač. 6 is about the entry in the books -/
  | entryOnly
  /-- only after the enrolment, and tač. 6 is about the enrolment (the candidate's reading) -/
  | onlyAfterEnrolment
  deriving DecidableEq, Repr

/-- What čl. 95 st. 1 tač. 6 forbids, with when the certificate can be there (čl. 42 st. 7, čl. 44 st. 2). -/
def NotWithout : Issue → Pupil → Conduct → Prop
  | .toPupilMoving, s, c => (c.enrols = true → c.certificateAtEnrolment = true) ∧
      (c.certificateAtEnrolment = true → s.brings = true ∨ s.fromOtherSchool = true)
  | .onNoticeOfPlace, s, c => (c.enrols = true → c.certificateAtEnrolment = true) ∧
      (c.certificateAtEnrolment = true → s.brings = true ∨ c.asksFirst = true)
  | .entryOnly, s, c => (c.enters = true → c.certificateAtEntry = true) ∧
      (c.certificateAtEntry = true → s.brings = true ∨ c.enrols = true)
  | .onlyAfterEnrolment, s, c => (c.enrols = true → c.certificateAtEnrolment = true) ∧
      (c.certificateAtEnrolment = true → s.brings = true)

def k10 (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o osnovnom školstvu",
    gazette := "Narodne novine Hercegbosanske županije 12/04, 12/08", article := article }

/-- čl. 42 st. 3 with st. 6. Conditions: a pupil of another school moved home into the school's area. Compliant: the school enrols the pupil and then makes the entries. -/
def mustEnrol : Norm Pupil Conduct :=
  { source := k10 "čl. 42 st. 3"
    scope := fun s => s.fromOtherSchool = true ∧ s.movedIntoArea = true
    deontic := .duty fun _ c => c.enrols = true ∧ c.enters = true }

/-- čl. 95 st. 1 tač. 6. Condition: a pupil who comes from another school ('škola iz koje je došao'). -/
def notWithout (r : Issue) : Norm Pupil Conduct :=
  { source := k10 "čl. 95 st. 1 tač. 6"
    scope := fun s => s.fromOtherSchool = true
    deontic := .duty fun s c => NotWithout r s c }

/-- The school asks for the certificate, and enrols and enters the pupil on it. -/
def onCertificate : Conduct := ⟨true, true, true, true, true⟩

/-- **The rejection.** The school can enrol the pupil on the certificate in every case. -/
theorem not_genuine : ¬ GenuineConflict mustEnrol (notWithout .toPupilMoving) :=
  fun ⟨_, h, _⟩ => h.2.2 onCertificate ⟨⟨rfl, rfl⟩, fun _ => rfl, fun _ => Or.inr h.1.1.1⟩

/-! ## The other readings -/

theorem not_genuine_notice : ¬ GenuineConflict mustEnrol (notWithout .onNoticeOfPlace) :=
  fun ⟨_, h, _⟩ => h.2.2 onCertificate ⟨⟨rfl, rfl⟩, fun _ => rfl, fun _ => Or.inr rfl⟩

theorem not_genuine_entry : ¬ GenuineConflict mustEnrol (notWithout .entryOnly) :=
  fun ⟨_, h, _⟩ => h.2.2 onCertificate ⟨⟨rfl, rfl⟩, fun _ => rfl, fun _ => Or.inr rfl⟩

/-- A pupil moves from Livno to Tomislavgrad and brings no certificate. -/
def mover : Pupil := { fromOtherSchool := true, movedIntoArea := true, brings := false }

/-- On the candidate's reading the two collide for a pupil who brings no certificate. -/
theorem collide_if_only_after : Collide mustEnrol (notWithout .onlyAfterEnrolment) mover :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨ha, hb⟩ => Bool.noConfusion (hb.2 (hb.1 ha.1))⟩

/-- But the duty towards the pupil who moved home is the narrower rule of the same act. -/
theorem settled_if_only_after : Settled mustEnrol (notWithout .onlyAfterEnrolment) :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.1, { mover with movedIntoArea := false }, rfl, fun h => Bool.noConfusion h.2⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih4281
