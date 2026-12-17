import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0332: who appoints the commissions in the doctoral procedure at a university in Republika Srpska: the senate (Okvirni zakon o visokom obrazovanju čl. 16 st. 2) vs the faculty's scientific-teaching council (RS Zakon o visokom obrazovanju čl. 61 st. 1 tač. 16), the senate only consenting to the reports (čl. 54 st. 1 tač. 12)

Formalized in MH-519.

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09), čl. 16 st. 2: 'Senat
visokoškolske ustanove odlučuje o svim akademskim pitanjima, a posebno: … imenuje komisije u postupku sticanja
doktorata nauka;'. st. 3: 'Senat visokoškolske ustanove odlučuje o akademskim pitanjima na prijedlog stručnih tijela
organizacionih jedinica …'. Text: 59/07 with 59/09 applied by hand (59/09 changed only čl. 6 and čl. 61).

Zakon o visokom obrazovanju (Službeni glasnik Republike Srpske 67/20, 107/24), čl. 60 st. 1: 'Stručni organ fakulteta,
odnosno umjetničke akademije je naučno-nastavno vijeće, odnosno umjetničko-naučno-nastavno vijeće (u daljem tekstu:
vijeće).' čl. 61 st. 1: 'Vijeće u okviru svoje nadležnosti: … 16) imenuje komisije za izradu završnog rada na prvom,
drugom i doktorske disertacije na trećem ciklusu studija,'. čl. 54 st. 1 tač. 12: 'senat univerziteta daje saglasnost
na izvještaje u postupku sticanja naučnog zvanja doktora nauka,'. čl. 25 st. 3: 'Studijski program trećeg ciklusa
sadrži obavezu izrade doktorske disertacije.' 107/24 changed neither tač. 16 nor tač. 12.

Modelling choices.
* Situation: a commission to be appointed at a university in Republika Srpska: `doctoralProcedure` (a commission in the
  procedure for a doctorate, framework čl. 16 st. 2), `dissertationThirdCycle` (a commission for a doctoral
  dissertation on the third cycle, RS čl. 61 st. 1 tač. 16) and `atFaculty` (the programme is run by a faculty or art
  academy, whose council is the 'vijeće' of RS čl. 60 st. 1).
* Conduct: the organ that issues the act appointing the commission (`Appointer`). An appointment is one act of one
  organ; the framework lets the units' expert bodies propose (st. 3), and the RS law gives the senate consent to the
  reports (čl. 54 st. 1 tač. 12), not the appointment.
* Reading: a commission 'za izradu … doktorske disertacije' is a commission in the procedure for a doctorate: the
  third cycle leads to the doctorate through the dissertation (RS čl. 25 st. 3), and the RS law itself calls the
  procedure in which reports go to the senate the 'postupak sticanja naučnog zvanja doktora nauka' (čl. 54 st. 1
  tač. 12). The framework names 'komisije' in that procedure without restriction, so whether the RS commission guides
  the writing or assesses the finished dissertation, it falls under both.
* Doctorates still acquired under the Zakon o univerzitetu (RS čl. 141, until 30 September 2022) are not third-cycle
  commissions and are not the witness.
* Binding force: framework čl. 63 st. 1. Whether the State could bind the entities in higher education at all is a
  constitutional question this module does not decide; no clause of either act orders the norms, so no reconciling
  priority rule applies (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0332

/-- A commission to be appointed at a university in Republika Srpska. -/
structure Commission where
  /-- A commission in the procedure for a doctorate ('komisije u postupku sticanja doktorata nauka', framework
  čl. 16 st. 2). -/
  doctoralProcedure : Bool
  /-- A commission for a doctoral dissertation on the third cycle ('komisije za izradu … doktorske disertacije na
  trećem ciklusu studija', RS čl. 61 st. 1 tač. 16). -/
  dissertationThirdCycle : Bool
  /-- The programme is run by a faculty or art academy, whose council is the 'vijeće' (RS čl. 60 st. 1). -/
  atFaculty : Bool
  deriving Repr

/-- The organ that issues the act appointing the commission. -/
inductive Appointer where
  | senate
  | facultyCouncil
  deriving Repr, DecidableEq

/-- Framework čl. 16 st. 2: 'Senat visokoškolske ustanove … imenuje komisije u postupku sticanja doktorata nauka'.

Conditions encoded: a commission in the procedure for a doctorate. Compliant: the senate appoints. -/
def framework : Norm Commission Appointer :=
  (fixes
    { jurisdiction := .state, rank := .law,
      act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
      gazette := "Službeni glasnik BiH 59/07, 59/09",
      article := "čl. 16 st. 2" }
    (fun s => s.doctoralProcedure = true) Appointer.senate).toNorm

/-- RS čl. 61 st. 1 tač. 16: 'Vijeće … imenuje komisije za izradu … doktorske disertacije na trećem ciklusu studija'.

Conditions encoded: a commission for a third-cycle doctoral dissertation at a faculty or art academy (the vijeće's
unit, čl. 60 st. 1). Compliant: the council appoints. -/
def rsLaw : Norm Commission Appointer :=
  (fixes
    { jurisdiction := .rs, rank := .law,
      act := "Zakon o visokom obrazovanju",
      gazette := "Službeni glasnik Republike Srpske 67/20, 107/24",
      article := "čl. 61 st. 1 tač. 16" }
    (fun s => s.dissertationThirdCycle = true ∧ s.atFaculty = true) Appointer.facultyCouncil).toNorm

/-- Witness: a doctoral candidate on a third-cycle programme of a faculty of a university in Republika Srpska submits
the dissertation, and a commission for it is to be appointed. -/
def witness : Commission := { doctoralProcedure := true, dissertationThirdCycle := true, atFaculty := true }

/-- In the witness both norms govern: the commission is one in the doctoral procedure (framework) and one for a
third-cycle doctoral dissertation at a faculty (RS). The framework makes the senate the appointing organ, the RS law
the faculty council. One appointment, one appointing organ: no conduct honours both. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict framework rsLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    fun _ ⟨h1, h2⟩ => Appointer.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0332
