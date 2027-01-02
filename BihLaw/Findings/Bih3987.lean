import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3987: vice-rectors elected by the senate (Okvirni zakon o visokom obrazovanju čl. 16 st. 2) vs appointed by the rector in Unsko-sanski kanton (Zakon o visokom obrazovanju čl. 84 st. 1 tač. i; Zakon o Univerzitetu u Bihaću čl. 26 tač. i, čl. 30 st. 1)

Formalized in MH-3214, after the certified BIH-0332 and BIH-0797 (powers of the senate given to another organ).

Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 59/07, 59/09; the corpus text is 59/07 with
59/09 applied by hand; 59/09 changed only čl. 6 and čl. 61), čl. 16 st. 2: 'Senat visokoškolske ustanove odlučuje o svim
akademskim pitanjima, a posebno: … bira rektora i prorektora univerziteta, odnosno direktora visoke škole'. Čl. 17 st. 3, the list
of the rector's tasks, names no appointment of vice-rectors.

Zakon o visokom obrazovanju na području Unsko-sanskog kantona (Službeni glasnik Unsko-sanskog kantona 26/24, in force
26 September 2024; no amending law):
* čl. 84 st. 1: 'Rektor univerziteta, odnosno direktor visoke škole obavlja poslove …, a naročito: … i) imenuje i razrješava
  prorektore'.
* čl. 79 st. 2 tač. g, the senate: 'bira i razrješava rektora univerziteta, odnosno direktora visoke škole'.

Zakon o Univerzitetu u Bihaću (24/17 – prečišćeni tekst, 25/17, 19/25; čl. 26 and 30 as replaced by 19/25, published
29 July 2025), čl. 26 tač. i: 'imenuje i razrješava prorektore'. Čl. 30 st. 1: 'Rektoru u radu pomažu prorektori, koje imenuje i
razrješava rektor.' St. 2: 'Broj, uslovi imenovanja i razrješenja i ovlaštenja prorektora bliže se uređuju Statutom.'

Modelling choices.
* Situation: the post of a vice-rector is to be filled at a university in the canton; whether it is the University of Bihać.
* Conduct: which organ chooses the person, and which issues the formal act of appointment.
* How 'imenuje' is read (`Reading`), on which the result rests:
  - `.choice`: the rector chooses whom to appoint. The canton's list of the senate's powers repeats the framework's item and leaves
    the vice-rectors out; the same organ appoints and dismisses; no provision binds the rector to a choice by the senate; the
    mandate follows the rector's (UNI čl. 30 st. 5).
  - `.formalAct`: the rector only issues the act for the person the senate has elected. Then both can be honoured
    (`no_collision_formalAct`). The statute, which regulates the conditions of appointment, is not in the corpus.
* Framework čl. 65 is an `Exception`.
* Binding force: framework čl. 63 st. 1 ('kantonalni zakoni iz oblasti visokog obrazovanja uskladit će se s odredbama ovog
  zakona'). The cantonal law says that it sets its standards 'u skladu sa relevantnim odredbama i principima Okvirnog
  zakona' (čl. 1 st. 2): a statement of aim, no clause by which a norm of it yields. Two legal orders:
  `unsettled_of_order_ne`. Whether the State could bind the cantons in higher education is a constitutional question this
  module does not decide (as in the certified BIH-0326, BIH-0663 and BIH-0836).
-/

namespace BihLaw.Findings.Bih3987

/-- A vice-rector's post to be filled at a university in Unsko-sanski kanton. -/
structure Post where
  /-- The university is the University of Bihać. -/
  bihac : Bool
  /-- The institution is a theological one (framework čl. 65). -/
  theological : Bool
  deriving Repr

inductive Organ where
  | senate
  | rector
  deriving Repr, DecidableEq

/-- How the post is filled. -/
structure Filling where
  /-- Who chooses the person. -/
  chosenBy : Organ
  /-- Who issues the act of appointment. -/
  appointedBy : Organ
  deriving Repr, DecidableEq

/-- How the cantonal 'imenuje' is read. -/
inductive Reading where
  | choice
  | formalAct
  deriving Repr, DecidableEq

def Reading.meets : Reading → Filling → Prop
  | .choice, c => c.chosenBy = .rector ∧ c.appointedBy = .rector
  | .formalAct, c => c.appointedBy = .rector

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o visokom obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 59/07, 59/09",
    article := article }

/-- The cantonal law on higher education (in force 26 September 2024, čl. 145). -/
def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o visokom obrazovanju na području Unsko-sanskog kantona",
    gazette := "Službeni glasnik Unsko-sanskog kantona 26/24",
    article := article }

/-- The cantonal law on the University of Bihać. -/
def uniSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o Univerzitetu u Bihaću",
    gazette := "Službeni glasnik Unsko-sanskog kantona 24/17 – prečišćeni tekst, 25/17, 19/25",
    article := article }

/-- Framework čl. 65 st. 1: 'Odredbe ovog zakona ne odnose se na teološke fakultete, visoke teološke škole i akademije.'
The cantonal laws have no such clause. -/
def theologicalInstitution : Exception Post :=
  { source := frameworkSource "čl. 65 st. 1", holds := fun s => s.theological = true }

/-- Framework čl. 16 st. 2: 'Senat … bira rektora i prorektora univerziteta'.

Conditions encoded: a vice-rector of a university (the situation type). Exception: čl. 65. Compliant: the senate chooses. -/
def framework : Norm Post Filling :=
  { source := frameworkSource "čl. 16 st. 2"
    scope := fun _ => True
    exceptions := [theologicalInstitution]
    deontic := .duty fun _ c => c.chosenBy = .senate }

/-- VIS čl. 84 st. 1 tač. i: 'Rektor … imenuje i razrješava prorektore'.

Conditions encoded: a vice-rector of a university in the canton (the situation type). Compliant: as the reading says. -/
def uskLaw (r : Reading) : Norm Post Filling :=
  { source := uskSource "čl. 84 st. 1 tač. i"
    scope := fun _ => True
    deontic := .duty fun _ c => r.meets c }

/-- UNI čl. 26 tač. i and čl. 30 st. 1: 'prorektori, koje imenuje i razrješava rektor'.

Conditions encoded: the University of Bihać. Compliant: as the reading says. -/
def uniLaw (r : Reading) : Norm Post Filling :=
  { source := uniSource "čl. 26 tač. i, čl. 30 st. 1"
    scope := fun s => s.bihac = true
    deontic := .duty fun _ c => r.meets c }

/-- Witness: in 2026 the post of vice-rector for teaching at the University of Bihać is to be filled. -/
def witness : Post := { bihac := true, theological := false }

theorem framework_applies : framework.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e h
  cases List.mem_singleton.mp h
  exact Bool.noConfusion

/-- The framework has the senate elect the vice-rector, VIS has the rector choose and appoint. One person is chosen once, by one
organ. Two legal orders, no deferring clause: genuine, on the `.choice` reading. -/
theorem conflict : GenuineConflict framework (uskLaw .choice) :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl trivial,
    fun _ ⟨h1, h2, _⟩ => Organ.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same with the law on the University. -/
theorem conflict_university : GenuineConflict framework (uniLaw .choice) :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl rfl,
    fun _ ⟨h1, h2, _⟩ => Organ.noConfusion (h1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- If 'imenuje' is only the formal act, the senate can elect and the rector appoint that person: nothing collides in any
situation, with either cantonal law. -/
theorem no_collision_formalAct (s : Post) :
    ¬ Collide framework (uskLaw .formalAct) s ∧ ¬ Collide framework (uniLaw .formalAct) s :=
  ⟨fun ⟨_, _, h⟩ => h { chosenBy := .senate, appointedBy := .rector } ⟨rfl, rfl⟩,
    fun ⟨_, _, h⟩ => h { chosenBy := .senate, appointedBy := .rector } ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih3987
