import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1180: who appoints the director of a municipal kindergarten in Zapadnohercegovački kanton: the founder on the governing board's proposal (Zakon o predškolskom odgoju i naobrazbi čl. 34 st. 3) vs the governing board (Okvirni zakon o predškolskom odgoju i obrazovanju čl. 37 st. 1)

Formalized in MH-942, in the shape of the certified BIH-0341 and BIH-0344.

Zakon o predškolskom odgoju i naobrazbi (Narodne novine Županije Zapadnohercegovačke 7/98; paragraphs counted by position):
* čl. 34 st. 2: 'Ravnatelj se bira na temelju javnog natječaja koji raspisuje upravno vijeće dječjeg vrtića sukladno zakonu i
  statutu.' st. 3: 'Ravnatelja imenuje i razrješava osnivač dječjeg vrtića na prijedlog upravnog vijeća dječjeg vrtića.'
* čl. 35: 'Odredbe ovoga Zakona koje se odnose na način izbora i trajanje mandata upravnog vijeća i ravnatelja ne primjenjuju
  se na dječji vrtić koji je osnivala domaća pravna ili fizička osoba iz članka 6. stavka 1. točke 2. ovoga Zakona.'
* čl. 31 st. 1: 'Dječjim vrtićem upravlja upravno vijeće.' čl. 32 lists the board's powers; appointing the director is not one.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 37 st. 1:
'Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje zakonima ili propisima Republike Srpske,
kantona u Federaciji Bosne i Hercegovine i Brčko Distrikta i općim aktima predškolske ustanove.' st. 4: 'Direktora privatne
predškolske ustanove imenuje osnivač.' čl. 36 st. 1: the board is the organ of management of a public institution. čl. 3 and
čl. 51 bind the cantons.

Modelling choices.
* Situation: a kindergarten of the canton whose director is to be appointed for a regular term (not an acting director,
  čl. 34 st. 5 and 7), founded by a municipality or by a domestic person. Joint founding (čl. 6 st. 2) is left out of the
  situation type, so for both norms alike: neither act says whether such a kindergarten is private.
* Conduct: the organ that issues the appointment, and whether the board proposed the person. An appointment is one act of one
  organ. 'upravno vijeće' and 'upravni odbor' name the same organ, the one that manages the institution.
* Both carve-outs for private founders are exceptions: canton čl. 35, framework čl. 37 st. 4.
* **The procedure left to the cantons.** 'po postupku koji se određuje zakonima … kantona' leaves how the board appoints, not
  who does. A canton may ask for a competition, a proposal or a consent; under čl. 34 st. 3 the board does not appoint at all.
  Framework čl. 35 (the laws of the competent authorities regulate 'nadležnosti tijela') is the general clause; čl. 37 st. 1
  is the specific one. On the other reading, where the canton may also name the organ, nothing collides
  (`delegated_no_collision`).
* The board's proposal does not make it the appointing organ: the framework's own verb is 'imenuje', the canton's law gives
  that verb to the founder.
* Two legal orders and no clause of either yields (`unsettled_of_order_ne`). Whether the State could bind the cantons in
  preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1180

/-- Who founded the kindergarten (čl. 6 st. 1). -/
inductive Founder where
  /-- 'općine' -/
  | municipality
  /-- 'domaće pravne i fizičke osobe' -/
  | domesticPerson
  deriving Repr, DecidableEq

/-- A kindergarten of the canton whose director is to be appointed for a regular term. -/
structure Kindergarten where
  founder : Founder
  deriving Repr

inductive Organ where
  | governingBoard
  | founder
  deriving Repr, DecidableEq

/-- The appointment. -/
structure Appointment where
  /-- The organ that issues it. -/
  issuedBy : Organ
  /-- The governing board proposed the person. -/
  proposedByBoard : Bool
  deriving Repr

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o predškolskom odgoju i naobrazbi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98",
    article := article }

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

/-- Canton čl. 35: the rules on the manner of choosing the director 'ne primjenjuju se na dječji vrtić koji je osnivala domaća
pravna ili fizička osoba'. -/
def cantonPrivate : Exception Kindergarten :=
  { source := cantonSource "čl. 35"
    holds := fun k => k.founder = .domesticPerson }

/-- Framework čl. 37 st. 4: 'Direktora privatne predškolske ustanove imenuje osnivač.' -/
def frameworkPrivate : Exception Kindergarten :=
  { source := frameworkSource "čl. 37 st. 4"
    holds := fun k => k.founder = .domesticPerson }

/-- Canton čl. 34 st. 3: 'Ravnatelja imenuje i razrješava osnivač dječjeg vrtića na prijedlog upravnog vijeća dječjeg vrtića.'
Conditions encoded: a kindergarten; exception čl. 35. Compliant: the founder appoints, on the board's proposal. -/
def cantonDirector : Norm Kindergarten Appointment :=
  { source := cantonSource "čl. 34 st. 3"
    scope := fun _ => True
    exceptions := [cantonPrivate]
    deontic := .duty fun _ c => c.issuedBy = .founder ∧ c.proposedByBoard = true }

/-- Framework čl. 37 st. 1: 'Direktora predškolske ustanove imenuje upravni odbor po postupku koji se određuje zakonima …'
Conditions encoded: a preschool institution; exception čl. 37 st. 4. Compliant: the governing board appoints. -/
def frameworkDirector : Norm Kindergarten Appointment :=
  { source := frameworkSource "čl. 37 st. 1"
    scope := fun _ => True
    exceptions := [frameworkPrivate]
    deontic := .duty fun _ c => c.issuedBy = .governingBoard }

/-- Witness: in 2026 the four-year term of the director of a kindergarten founded by the municipality of Grude ends; after the
competition the board proposes a candidate. -/
def witness : Kindergarten := { founder := .municipality }

theorem canton_applies : cantonDirector.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [cantonDirector, List.mem_singleton] at he
  subst he
  exact Founder.noConfusion

theorem framework_applies : frameworkDirector.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [frameworkDirector, List.mem_singleton] at he
  subst he
  exact Founder.noConfusion

/-- A municipal kindergarten is under both articles and under neither private-founder exception. The canton's law has the
municipality appoint, the framework law the board: no single appointment honours both. Different legal orders and no
deferring clause: genuine. -/
theorem conflict : GenuineConflict cantonDirector frameworkDirector :=
  ⟨witness, ⟨canton_applies, framework_applies,
    fun _ ⟨h1, h2⟩ => Organ.noConfusion (h1.1.symm.trans h2)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: in a kindergarten founded by a domestic person both articles step back. -/
theorem no_collision_private : ¬ Collide cantonDirector frameworkDirector { founder := .domesticPerson } :=
  not_collide_of_defeated_left ⟨cantonPrivate, by simp [cantonDirector], rfl⟩

/-- The reading not taken: the canton's law may also decide which organ appoints, the board only taking part. -/
def frameworkDelegating : Norm Kindergarten Appointment :=
  { frameworkDirector with deontic := .duty fun _ c => c.issuedBy = .governingBoard ∨ c.proposedByBoard = true }

/-- On that reading nothing collides: the founder's appointment on the board's proposal meets both. -/
theorem delegated_no_collision (k : Kindergarten) : ¬ Collide cantonDirector frameworkDelegating k :=
  fun ⟨_, _, h⟩ => h { issuedBy := .founder, proposedByBoard := true } ⟨⟨rfl, rfl⟩, Or.inr rfl⟩

end BihLaw.Findings.Bih1180
