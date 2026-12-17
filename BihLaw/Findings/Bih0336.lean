import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0336: newly licensed institution: only accredited institutions may issue public documents (RS Zakon o visokom obrazovanju čl. 40 st. 3) vs every enrolled student is issued a student book, a public document (čl. 68 st. 7, čl. 114 st. 2 tač. 1)

Zakon o visokom obrazovanju (Republika Srpska; Službeni glasnik Republike Srpske 67/20, 107/24; 107/24 applied by hand
in `corpus/`, not an official consolidated text; čl. 40 as renumbered by 107/24). Formalized in MH-498.

čl. 38 st. 1: the minister issues the licence (dozvola za rad) on the Agency's report after the evaluation for initial
accreditation (čl. 37). čl. 39 st. 1: 'Na osnovu dozvole za rad, visokoškolska ustanova se upisuje u Registar …'; st. 2:
'Visokoškolska ustanova može početi da radi i obavlja djelatnost visokog obrazovanja nakon upisa u Registar iz stava 1.
ovog člana.'
čl. 40 st. 1: 'Visokoškolska ustanova koja je dobila dozvolu za rad dužna je, bez odlaganja, da podnese Agenciji zahtjev
za akreditaciju visokoškolske ustanove i studijskih programa za koje je dobila dozvolu za rad nakon isteka roka od dvije
godine od dana upisa u Registar visokoškolskih ustanova.' St. 3: 'Javne isprave mogu izdavati samo akreditovane
visokoškolske ustanove.'
čl. 68 st. 1: 'Status studenta stiče se upisom na odgovarajući studijski program visokoškolske ustanove.' St. 7:
'Studentu koji je upisan na visokoškolsku ustanovu izdaje se studentska knjižica – indeks.'
čl. 114 st. 2: 'Javne isprave u smislu ovog zakona su: 1) studentska knjižica – indeks, …'

Modelling choices.
* Situation: a higher education institution, whether it is accredited (čl. 40), whether it is registered (čl. 39), and
  whether a student has enrolled in it (čl. 68 st. 1). Conduct: whether it issues the student an indeks.
* 'Akreditovane' in čl. 40 st. 3 is read as the accreditation of čl. 40 st. 1, not the evaluation 'u svrhu početne
  akreditacije' that precedes the licence (čl. 36 st. 4, čl. 37): st. 3 follows st. 1 in one article; čl. 35 st. 4
  asks a new private institution for an agreement with 'drugom akreditovanom visokoškolskom ustanovom', and čl. 43
  tač. 5 ends an institution whose request for accreditation is refused. A licensed institution is not yet accredited.
* čl. 68 st. 7 ('izdaje se') is a duty, on every institution with an enrolled student. čl. 40 st. 3 is a prohibition on
  every institution that is not accredited, for every public document; with čl. 114 st. 2 tač. 1 it reaches the
  indeks. Registration is in the situation type and the witness is registered: the article on enrolment does not make
  it a condition, and it is the case the law allows (čl. 39 st. 2).
* One act: posterior does not apply, no express clause; the scopes cross (`unsettled_within_act_of_incomparable`).
-/

namespace BihLaw.Findings.Bih0336

/-- A higher education institution and one prospective student. -/
structure Institution where
  /-- Accredited under čl. 40. -/
  accredited : Bool
  /-- Entered in the Register on the basis of its licence (čl. 39 st. 1). -/
  registered : Bool
  /-- A student has enrolled in one of its study programmes (čl. 68 st. 1). -/
  studentEnrolled : Bool
  deriving Repr

/-- What the institution does. -/
structure Act where
  /-- Issues the student a studentska knjižica – indeks. -/
  issuesIndeks : Bool
  deriving DecidableEq, Repr

def src (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

/-- čl. 68 st. 7: "Studentu koji je upisan na visokoškolsku ustanovu izdaje se studentska knjižica – indeks."

Conditions encoded: a student enrolled in the institution. Compliant: the indeks is issued. -/
def indeksIssued : Norm Institution Act :=
  { source := src "čl. 68 st. 7"
    scope := fun i => i.studentEnrolled = true
    deontic := .duty fun _ a => a.issuesIndeks = true }

/-- čl. 40 st. 3: "Javne isprave mogu izdavati samo akreditovane visokoškolske ustanove."; čl. 114 st. 2: "Javne
isprave u smislu ovog zakona su: 1) studentska knjižica – indeks, …"

Conditions encoded: the institution is not accredited. Compliant: it issues no indeks. -/
def onlyAccredited : Norm Institution Act :=
  { source := src "čl. 40 st. 3"
    scope := fun i => i.accredited = false
    deontic := .duty fun _ a => a.issuesIndeks = false }

/-- Witness: a private visoka škola, licensed and registered, enrols its first students in the first month of its
work; it is not accredited. -/
def witness : Institution := { accredited := false, registered := true, studentEnrolled := true }

theorem collide : Collide indeksIssued onlyAccredited witness :=
  ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl rfl,
    fun _ h => Bool.noConfusion (h.1.symm.trans h.2)⟩

/-- An accredited institution with an enrolled student: under čl. 68 st. 7, not under čl. 40 st. 3. -/
def accreditedWithStudent : Institution := { accredited := true, registered := true, studentEnrolled := true }

/-- An unaccredited institution with no student yet: under čl. 40 st. 3, not under čl. 68 st. 7. -/
def unaccreditedNoStudent : Institution := { accredited := false, registered := true, studentEnrolled := false }

/-- The witness in words: a private visoka škola obtains its licence and is entered in the Register on 1 September
2025; čl. 39 st. 2 lets it start work, and in October 2025 it enrols students in a first-cycle programme. It cannot be
accredited before it applies, which čl. 40 st. 1 has it do after two years from registration. čl. 68 st. 7 requires
it to issue each enrolled student an indeks; čl. 40 st. 3 with čl. 114 st. 2 tač. 1 forbids it, not being accredited,
to issue one. No conduct honours both. One act, so posterior does not apply; no clause says which prevails; and
neither scope is narrower (an accredited institution with students falls only under čl. 68 st. 7, an unaccredited one
without students only under čl. 40 st. 3), so specialis does not decide. -/
theorem conflict : GenuineConflict indeksIssued onlyAccredited :=
  ⟨witness, collide,
    unsettled_within_act_of_incomparable rfl
      (not_moreSpecific_of (t := accreditedWithStudent) rfl (fun h => Bool.noConfusion h))
      (not_moreSpecific_of (t := unaccreditedNoStudent) rfl (fun h => Bool.noConfusion h))
      (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)⟩

end BihLaw.Findings.Bih0336
