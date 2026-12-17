import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0322, cross-check (MH-526)

Second formalization, written without reading `BihLaw.Findings.Bih0322` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09):

* čl. 15 st. 2: "Senat univerziteta imenuje i razrješava članove upravnog odbora na mandat od četiri
  godine, u javnoj i transparentnoj proceduri javnog konkursa."
* čl. 15 st. 1: the founder appoints at least a third of the members, "a ostale imenuje senat". Whether
  st. 2 speaks of all members or of those the senate appoints, it covers a member the senate appoints.
* čl. 14 st. 1: "upravni odbor" is the board of a licensed public higher-education institution.
* čl. 63 st. 1: RS laws in the field are to be harmonized with the act.
* čl. 65: not for theological faculties, schools and academies (an exception).

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 50 st. 6: "Članove upravnog odbora javnog univerziteta koji su predstavnici studenata i privrednika
  imenuje senat visokoškolske ustanove na prijedlog studentskog predstavničkog tijela, …".
* čl. 50 st. 7: "Članovi upravnog odbora imenuju se na period od četiri godine, sa mogućnošću još jednog
  izbora, osim predstavnika studenata čiji mandat traje godinu dana."
* čl. 50 st. 9: "Član upravnog odbora koji je predstavnik studenata mora biti redovan student koji je prvi
  put upisao godinu studija." (a requirement the witness meets)
* čl. 150 st. 1: not for theological institutions.

**Conduct.** The term (mandate) in months for which the senate appoints the member, and whether the
appointment follows a public competition. The clash is on the term only: a public competition and the
student body's proposal are not shown to exclude each other.
-/

namespace BihLaw.Findings.Bih0322CrossCheck

open BihLaw

/-- The senate's appointment of one member of a university's governing board. -/
structure Situation where
  /-- a higher-education institution in BiH (Okvirni zakon čl. 10 st. 1) -/
  higherEducationInstitution : Bool
  /-- a university -/
  university : Bool
  /-- public (RS čl. 34 st. 2) -/
  publicInstitution : Bool
  /-- licensed (Okvirni zakon čl. 14 st. 1) -/
  licensed : Bool
  /-- an RS institution under the RS law (čl. 1) -/
  inRS : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65, RS čl. 150) -/
  theological : Bool
  /-- the senate appoints a member of the governing board -/
  senateAppointsBoardMember : Bool
  /-- the member is the students' representative -/
  studentRepresentative : Bool
  /-- proposed by the student representative body (RS čl. 50 st. 6) -/
  proposedByStudentBody : Bool
  /-- a regular student enrolled in the year for the first time (RS čl. 50 st. 9) -/
  regularFirstTimeStudent : Bool
  deriving Repr, DecidableEq

structure Conduct where
  /-- the term of office in months -/
  termMonths : Nat
  /-- appointed after a public competition -/
  publicCompetition : Bool
  deriving Repr, DecidableEq

def ozvo (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09", article }

def zvoRS (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o visokom obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 67/20, 107/24", article }

def stateTheological : Exception Situation :=
  { source := ozvo "čl. 65", holds := fun s => s.theological = true }

def rsTheological : Exception Situation :=
  { source := zvoRS "čl. 150 st. 1", holds := fun s => s.theological = true }

/-- Okvirni zakon čl. 15 st. 2: "Senat univerziteta imenuje … članove upravnog odbora na mandat od četiri
godine, u … proceduri javnog konkursa." Conditions: a higher-education institution that is a university,
public and licensed (čl. 14 st. 1), the senate appointing a board member. Exception: čl. 65. -/
def stateTerm : Norm Situation Conduct :=
  { source := ozvo "čl. 15 st. 2",
    scope := fun s => s.higherEducationInstitution = true ∧ s.university = true ∧
      s.publicInstitution = true ∧ s.licensed = true ∧ s.senateAppointsBoardMember = true,
    exceptions := [stateTheological],
    deontic := .duty fun _ c => c.termMonths = 48 ∧ c.publicCompetition = true }

/-- RS čl. 50 st. 6, 7 (with st. 9): the senate appoints the students' representative on the board of a
public university, on the student body's proposal; "osim predstavnika studenata čiji mandat traje godinu
dana". Conditions: an RS public university, the senate appointing the students' representative on the
student body's proposal, a regular first-time-enrolled student. Exception: čl. 150 st. 1. -/
def rsStudentTerm : Norm Situation Conduct :=
  { source := zvoRS "čl. 50 st. 6, 7",
    scope := fun s => s.inRS = true ∧ s.university = true ∧ s.publicInstitution = true ∧
      s.senateAppointsBoardMember = true ∧ s.studentRepresentative = true ∧
      s.proposedByStudentBody = true ∧ s.regularFirstTimeStudent = true,
    exceptions := [rsTheological],
    deontic := .duty fun _ c => c.termMonths = 12 }

theorem clash (s : Situation) : Deontic.Clash stateTerm.deontic rsStudentTerm.deontic s := by
  intro c ⟨⟨h1, _⟩, h2⟩
  omega

/-- The witness: the senate of a licensed public RS university appoints the students' representative on
the governing board, proposed by the student body, a regular student enrolled for the first time. -/
def witness : Situation :=
  { higherEducationInstitution := true, university := true, publicInstitution := true, licensed := true,
    inRS := true, theological := false, senateAppointsBoardMember := true, studentRepresentative := true,
    proposedByStudentBody := true, regularFirstTimeStudent := true }

theorem state_applies : stateTerm.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateTerm, List.mem_singleton] at he
  subst he
  simp [stateTheological, witness]

theorem rs_applies : rsStudentTerm.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [rsStudentTerm, List.mem_singleton] at he
  subst he
  simp [rsTheological, witness]

/-- The students' representative on the board of a public RS university, appointed by the senate: the
Okvirni zakon fixes a four-year term (48 months), the RS law one year (12 months). Different legal
orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateTerm rsStudentTerm :=
  ⟨witness, ⟨state_applies, rs_applies, clash witness⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0322CrossCheck
