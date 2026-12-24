import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1377: who prescribes the professional exam of an employee (namještenik) in Županija Posavska: the cantonal Government (čl. 69 st. 7) vs the federal minister of justice (FBiH Zakon o namještenicima čl. 32 st. 6)

Formalized in MH-1013.

Posavina Zakon o državnim službenicima i namještenicima:
* čl. 1 st. 2: the bodies are 'županijska i općinska tijela uprave'.
* čl. 69 st. 1: employees on posts with 'dopunski poslovi temeljne djelatnosti' must pass the exam. St. 7: 'Sadržaj i način polaganja
  stručnog ispita namještenika uređuje se propisom Vlade.' 'Vlada' is the Vlada Županije Posavske (čl. 3 st. 2).

FBiH Zakon o namještenicima (ZN):
* čl. 31 st. 1: employees on 'dopunski poslovi osnovne djelatnosti' must pass the exam. St. 2 deals with employees with 'viša' and
  'srednja školska sprema'.
* čl. 32 st. 6: 'Sadržaj i način polaganja stručnog ispita namještenika iz člana 31. st. 1. i 2. ovog Zakona uređuje se propisom
  federalnog ministra pravde.'

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* One exam. Čl. 69 st. 2 to 5 repeat ZN čl. 31 st. 4 and čl. 32 st. 2 to 4: the same knowledge, the same posts, the same six months, the
  same end of employment on failure. It is the federal exam taken over. Were it a second exam, both could be prescribed
  (`apart_if_two_exams`).
* Conduct: whose regulation sets the content and manner. Regulations with the same content would not cure this: each law reserves
  the regulation to its own authority. Neither regulation was read and no clash of content is claimed.
* ZN is encoded for secondary and 'viša' education (čl. 31 st. 2); st. 1 alone could reach further, which only adds cases.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1377

open BihLaw

def zpSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- Education of an employee (ZN čl. 31 st. 2). -/
inductive Education where
  /-- 'srednja školska sprema' -/
  | secondary
  /-- 'viša školska sprema' -/
  | higher
  | other
  deriving DecidableEq, Repr

/-- A person who is to sit the exam. -/
structure Candidate where
  /-- A cantonal or municipal administrative body of the canton (čl. 1 st. 2, ZN čl. 1). -/
  inCanton : Bool
  /-- A 'namještenik' (čl. 1 st. 4, ZN čl. 3). -/
  employee : Bool
  /-- 'dopunski poslovi temeljne djelatnosti' (čl. 69 st. 1), 'dopunski poslovi osnovne djelatnosti' (ZN čl. 31 st. 1) -/
  supplementaryTasks : Bool
  education : Education
  deriving DecidableEq, Repr

/-- Whose regulation sets the content and manner of the exam. -/
inductive Regulator where
  /-- 'Vlada' Županije Posavske -/
  | cantonalGovernment
  /-- 'federalni ministar pravde' -/
  | federalMinister
  deriving DecidableEq, Repr

/-- Čl. 69 st. 7 with st. 1 (quoted above).

Conditions encoded: a body of the canton; an employee; supplementary tasks. Compliant: the Government's regulation governs the exam. -/
def cantonal : Norm Candidate Regulator :=
  { source := zpSource "čl. 69 st. 7"
    enacted := 20131128
    scope := fun c => c.inCanton = true ∧ c.employee = true ∧ c.supplementaryTasks = true
    deontic := .duty fun _ r => r = .cantonalGovernment }

/-- ZN čl. 32 st. 6 with čl. 1 and 31 st. 1, 2 (quoted above).

Conditions encoded: those of the cantonal norm, and secondary or 'viša' education. Compliant: the federal minister's regulation governs
the exam. -/
def federal : Norm Candidate Regulator :=
  { source := znSource "čl. 32 st. 6"
    enacted := 20050816
    scope := fun c => c.inCanton = true ∧ c.employee = true ∧ c.supplementaryTasks = true ∧
      (c.education = .secondary ∨ c.education = .higher)
    deontic := .duty fun _ r => r = .federalMinister }

/-- Every employee ZN sends to the exam in the canton is a collision. -/
theorem collide (c : Candidate) (h : federal.scope c) : Collide cantonal federal c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.1⟩, Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨h₁, h₂⟩ => Regulator.noConfusion (h₁.symm.trans h₂)⟩

/-- Witness: an employee with secondary education is admitted to a cantonal ministry, on supplementary tasks, without the exam. -/
def witness : Candidate :=
  { inCanton := true, employee := true, supplementaryTasks := true, education := .secondary }

/-- In the witness one exam is due within six months; the cantonal law has it prescribed by the cantonal Government, ZN by the federal
minister of justice. Both articles reach the employee: a cantonal body, supplementary tasks, secondary education. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, Or.inl rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not followed: two exams, each with its own regulation. -/
structure TwoExams where
  cantonalExam : Regulator
  federalExam : Regulator
  deriving DecidableEq, Repr

def cantonalOwn : Norm Candidate TwoExams :=
  { source := cantonal.source
    enacted := cantonal.enacted
    scope := cantonal.scope
    deontic := .duty fun _ x => x.cantonalExam = .cantonalGovernment }

def federalOwn : Norm Candidate TwoExams :=
  { source := federal.source
    enacted := federal.enacted
    scope := federal.scope
    deontic := .duty fun _ x => x.federalExam = .federalMinister }

/-- On that reading nothing collides. -/
theorem apart_if_two_exams (c : Candidate) : ¬ Collide cantonalOwn federalOwn c :=
  fun ⟨_, _, h⟩ => h ⟨.cantonalGovernment, .federalMinister⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1377
