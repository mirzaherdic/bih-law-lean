import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0332, cross-check (MH-526)

Second formalization, written without reading `BihLaw.Findings.Bih0332` or the finding's explanation
(docs/method.md, "Cross-check"). Written from the claim and the text in `corpus/`.

**State law.** Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07,
59/09):

* čl. 16 st. 2: "Senat visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: … imenuje
  komisije u postupku sticanja doktorata nauka; …".
* čl. 16 st. 3: the senate decides "na prijedlog stručnih tijela organizacionih jedinica": a faculty body
  may propose; the senate appoints.
* čl. 5 st. 1: the third cycle "vodi do akademskog zvanja doktora".
* čl. 63 st. 1: RS laws in the field are to be harmonized with the act.
* čl. 65: not for theological faculties, schools and academies (an exception).

**RS law.** Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24):

* čl. 61 st. 1 tač. 16: "Vijeće u okviru svoje nadležnosti: … imenuje komisije za izradu završnog rada na
  prvom, drugom i doktorske disertacije na trećem ciklusu studija".
* čl. 60 st. 1: "Stručni organ fakulteta, odnosno umjetničke akademije je naučno-nastavno vijeće, odnosno
  umjetničko-naučno-nastavno vijeće (u daljem tekstu: vijeće)." čl. 49 st. 3: an organ of the member of
  the university, not of the university.
* čl. 54 st. 1 tač. 12: "senat univerziteta daje saglasnost na izvještaje u postupku sticanja naučnog
  zvanja doktora nauka": the senate consents to the reports; it does not appoint the commissions.
* čl. 25 st. 3, 5: the third-cycle programme requires a doctoral dissertation; the procedure of its
  preparation and defence is set by the institution's general act (not the appointing body, which
  čl. 61 fixes).
* čl. 150 st. 1: not for theological institutions.

**Conduct.** Which body issues the act appointing the commission. One act, one body.

**Reading.** A commission "za izradu … doktorske disertacije na trećem ciklusu studija" is a commission "u
postupku sticanja doktorata nauka": the doctorate is acquired by the dissertation on the third cycle.
Neither text lets the other body appoint (no 'ako statutom nije drugačije određeno'), so neither norm
yields.
-/

namespace BihLaw.Findings.Bih0332CrossCheck

open BihLaw

inductive Appointer where
  | senate
  /-- the naučno-nastavno (umjetničko-naučno-nastavno) vijeće of the faculty or art academy -/
  | facultyCouncil
  | other
  deriving Repr, DecidableEq

/-- The appointment of a commission for a doctoral dissertation. -/
structure Situation where
  /-- a higher-education institution in BiH (Okvirni zakon čl. 10 st. 1) -/
  higherEducationInstitution : Bool
  /-- a university -/
  university : Bool
  /-- an RS institution under the RS law (čl. 1) -/
  inRS : Bool
  /-- a theological faculty, school or academy (Okvirni zakon čl. 65, RS čl. 150) -/
  theological : Bool
  /-- the third-cycle study is carried out at a faculty or art academy (which has a vijeće, čl. 60) -/
  atFaculty : Bool
  /-- the commission is one in the procedure of acquiring a doctorate: for a doctoral dissertation on the
  third cycle -/
  doctoralDissertationCommission : Bool
  deriving Repr, DecidableEq

structure Conduct where
  appointer : Appointer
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

/-- Okvirni zakon čl. 16 st. 2, alineja 7: the senate "imenuje komisije u postupku sticanja doktorata
nauka". Conditions: a higher-education institution, a commission in the doctoral procedure. Exception:
čl. 65. -/
def stateSenate : Norm Situation Conduct :=
  { source := ozvo "čl. 16 st. 2",
    scope := fun s => s.higherEducationInstitution = true ∧ s.doctoralDissertationCommission = true,
    exceptions := [stateTheological],
    deontic := .duty fun _ c => c.appointer = .senate }

/-- RS čl. 61 st. 1 tač. 16 (with čl. 60 st. 1, čl. 54 st. 1 tač. 12): the faculty's vijeće "imenuje
komisije za izradu … doktorske disertacije na trećem ciklusu studija". Conditions: an RS university, the
study at a faculty or art academy, a commission for a doctoral dissertation. Exception: čl. 150 st. 1. -/
def rsCouncil : Norm Situation Conduct :=
  { source := zvoRS "čl. 61 st. 1 tač. 16",
    scope := fun s => s.inRS = true ∧ s.university = true ∧ s.atFaculty = true ∧
      s.doctoralDissertationCommission = true,
    exceptions := [rsTheological],
    deontic := .duty fun _ c => c.appointer = .facultyCouncil }

theorem clash (s : Situation) : Deontic.Clash stateSenate.deontic rsCouncil.deontic s := by
  intro c ⟨h1, h2⟩
  exact Appointer.noConfusion (h1.symm.trans h2)

/-- The witness: the commission for a doctoral dissertation on a third-cycle programme of a faculty of a
(non-theological) RS university. -/
def witness : Situation :=
  { higherEducationInstitution := true, university := true, inRS := true, theological := false,
    atFaculty := true, doctoralDissertationCommission := true }

theorem state_applies : stateSenate.applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he
  simp only [stateSenate, List.mem_singleton] at he
  subst he
  simp [stateTheological, witness]

theorem rs_applies : rsCouncil.applies witness := by
  refine ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [rsCouncil, List.mem_singleton] at he
  subst he
  simp [rsTheological, witness]

/-- The doctoral dissertation commission at a faculty of an RS university: the Okvirni zakon has the
senate appoint it, the RS law the faculty's vijeće (the senate only consents to the reports). Different
legal orders, neither yielding: genuine. -/
theorem conflict : GenuineConflict stateSenate rsCouncil :=
  ⟨witness, ⟨state_applies, rs_applies, clash witness⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0332CrossCheck
