import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0322: the term of the student member of the governing board of a public university in Republika Srpska: four years for the members the senate appoints (Okvirni zakon o visokom obrazovanju čl. 15 st. 2) vs one year for the student member the senate appoints (RS Zakon o visokom obrazovanju čl. 50 st. 6, 7)

Formalized in MH-519.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 15 st. 2: 'Senat
univerziteta imenuje i razrješava članove upravnog odbora na mandat od četiri godine, u javnoj i transparentnoj
proceduri javnog konkursa.' The 'upravni odbor' is that of a licensed public institution (čl. 14 st. 1: 'Odgovornost za
poslovanje licencirane javne visokoškolske ustanove nosi upravni odbor univerziteta ili visoke škole (u daljnjem
tekstu: upravni odbor)'). Text: 59/07 with 59/09 applied by hand (59/09 changed only čl. 6 and čl. 61).

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24), čl. 50 st. 6: 'Članove upravnog odbora
javnog univerziteta koji su predstavnici studenata i privrednika imenuje senat visokoškolske ustanove na prijedlog
studentskog predstavničkog tijela …'; st. 7: 'Članovi upravnog odbora imenuju se na period od četiri godine, sa
mogućnošću još jednog izbora, osim predstavnika studenata čiji mandat traje godinu dana.' 107/24 did not change čl. 50.

Modelling choices.
* Situation: a member of the governing board of a higher education institution in Republika Srpska being appointed:
  `licensed`, `isPublic`, `university` (framework čl. 14 st. 1, čl. 15 st. 2 'Senat univerziteta'), `bySenate` (the
  university's senate appoints him) and `student` (a representative of students, RS čl. 50 st. 7).
* Conduct: the term, in years, the appointing act gives the member.
* Reading: 'na mandat od četiri godine' fixes the term of the members the senate appoints, whichever group they
  represent; it is not a maximum (the RS law uses the same words, 'na period od četiri godine', for a fixed term in
  st. 7). A reading of st. 2 as a ceiling, or as concerning only the academic members, removes the collision.
* Only the term is formalized; the procedure (a public competition in the framework, a proposal of the student body in
  RS st. 6) differs too, but is not claimed.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the entities in higher education at all is a
  constitutional question this module does not decide; no clause of either act orders the norms, so no reconciling
  priority rule applies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0322

/-- A member of the governing board of a higher education institution in Republika Srpska being appointed. -/
structure Appointment where
  /-- The institution is licensed ('licencirane', framework čl. 14 st. 1). -/
  licensed : Bool
  /-- The institution is public ('javne', framework čl. 14 st. 1). -/
  isPublic : Bool
  /-- The institution is a university ('Senat univerziteta', framework čl. 15 st. 2). -/
  university : Bool
  /-- The senate appoints the member. -/
  bySenate : Bool
  /-- The member is a representative of students ('predstavnika studenata', RS čl. 50 st. 7). -/
  student : Bool
  deriving Repr

/-- Framework čl. 15 st. 2 with čl. 14 st. 1: 'Senat univerziteta imenuje … članove upravnog odbora na mandat od četiri
godine'.

Conditions encoded: a member of the board of a licensed public university, appointed by its senate. Compliant: a term
of four years. -/
def framework : Norm Appointment Nat :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 59/07, 59/09",
      article := "čl. 15 st. 2" }
    (fun s => s.licensed = true ∧ s.isPublic = true ∧ s.university = true ∧ s.bySenate = true) 4).toNorm

/-- RS čl. 50 st. 7: '… osim predstavnika studenata čiji mandat traje godinu dana.'

Conditions encoded: a board member who represents students (st. 7 covers every board, st. 2–3). Compliant: a term of
one year. -/
def rsLaw : Norm Appointment Nat :=
  (fixes
    { jurisdiction := .rs, rank := .law,
      act := "Zakon o visokom obrazovanju",
      gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
      article := "čl. 50 st. 7" }
    (fun s => s.student = true) 1).toNorm

/-- Witness: the senate of a licensed public university in Republika Srpska appoints, on the student body's proposal
(RS čl. 50 st. 6), a regular student enrolled in a year for the first time (st. 9) to the governing board. -/
def witness : Appointment :=
  { licensed := true, isPublic := true, university := true, bySenate := true, student := true }

/-- In the witness both norms govern: the framework gives every member the senate appoints four years, the RS law the
student member one. The appointing act states one term: no conduct honours both. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict framework rsLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2⟩ => absurd (h1.symm.trans h2) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0322
