import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1378: the professional exam of an employee (namještenik) in the cantonal bodies of Kanton 10: regulation of the cantonal Government, commission of the cantonal minister of justice (Kanton 10 Zakon o državnim službenicima i namještenicima čl. 94 st. 6, 95 st. 1) vs regulation and commission of the federal minister of justice (FBiH Zakon o namještenicima čl. 31 st. 2, 32 st. 6)

Formalized in MH-1015.

Kanton 10 Zakon o državnim službenicima i namještenicima:
* čl. 94 st. 1: employees on posts with 'dopunski poslovi temeljne djelatnosti' must pass the exam. St. 3: those admitted who 'nisu
  položili' it must pass it within six months. St. 6: 'Vlada Županije na prijedlog Ministarstva podzakonskim propisom utvrđuje način
  uvjete i program polaganja stručnog upravnog ispita za namještenike.'
* čl. 95 st. 1: 'Namještenici više ili srednje školske spreme iz tijela državne službe Županije … stručni upravni ispit polažu pred
  povjerenstvom koje imenuje Županijski ministar pravosuđa i uprave.' St. 3: 'Kandidati koji su položili stručni upravni ispit pred
  mjerodavnim tijelom u Bosni i Hercegovini oslobođeni su polaganja tog ispita.'

FBiH Zakon o namještenicima (ZN):
* čl. 31 st. 1: employees on 'dopunski poslovi osnovne djelatnosti' must pass the exam. St. 2: 'Namještenici više školske spreme iz
  organa državne službe na svim nivoima vlasti u Federaciji i namještenici srednje školske spreme iz federalnih i kantonalnih organa
  državne službe stručni ispit polažu pred komisijom koju imenuje federalni ministar pravde, …'.
* čl. 32 st. 6: 'Sadržaj i način polaganja stručnog ispita namještenika iz člana 31. st. 1. i 2. ovog Zakona uređuje se propisom
  federalnog ministra pravde.'

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* One exam. Kanton 10 čl. 94 st. 2 to 5 repeat ZN čl. 31 st. 4 and čl. 32 st. 2 to 4: the same knowledge, the same posts, the same six
  months, the same end of employment on failure. It is the federal exam taken over. Were it a second exam, both could be sat
  (`apart_if_two_exams`).
* Conduct: the exam the employee sits to keep the job: whose regulation governs it and who appointed its commission. Regulations with
  the same content would not cure this: each law reserves the regulation to its own authority. Neither regulation was read and no
  clash of their content is claimed.
* Čl. 95 st. 3 can be read in two ways, and the pair stands on both.
  (a) An employee who, once admitted, passes the federal exam in time is freed too. The federal minister's commission is then a second way to
  meet the cantonal duty, and the law allows the cantonal exam rather than insists on it: a permission of what ZN forbids
  (`conflict`, the main theorem, since it asks less of the text). On this reading an employee can meet both laws by sitting the
  federal exam (`both_met_by_federal_exam`).
  (b) It frees only those who had passed before they were admitted; the others must sit the cantonal exam: two duties
  (`conflict_if_duty`).
* An employee who has already passed the exam is outside both rules: čl. 95 st. 3 is an `Exception` of the cantonal norm, and ZN čl. 32 st. 2
  speaks only of those who 'nisu položili stručni ispit'.
* Bodies: the bodies of the civil service of the canton itself (Kanton 10 čl. 1 st. 1), in both norms. Municipalities are left out: for
  secondary education ZN names another commission there, and a special law that provides
  otherwise goes first (čl. 1 st. 2, 112), and ZN may be one.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in a
  cantonal body (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1378

open BihLaw

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- Education of an employee. -/
inductive Education where
  /-- 'srednja školska sprema' -/
  | secondary
  /-- 'viša školska sprema' -/
  | higher
  /-- Any other, for which neither Kanton 10 čl. 95 st. 1 nor ZN čl. 31 st. 2 names a commission. -/
  | other
  deriving DecidableEq, Repr

/-- An employee who needs the exam. -/
structure Candidate where
  /-- A body of the civil service of the canton (Kanton 10 čl. 1 st. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- A 'namještenik' (Kanton 10 čl. 1 st. 4, ZN čl. 3). -/
  employee : Bool
  /-- 'dopunski poslovi temeljne djelatnosti' (Kanton 10 čl. 94 st. 1), 'dopunski poslovi osnovne djelatnosti' (ZN čl. 31 st. 1) -/
  supplementaryTasks : Bool
  education : Education
  /-- has already passed the exam before a competent body (Kanton 10 čl. 95 st. 3, ZN čl. 31 st. 3) -/
  passed : Bool
  deriving DecidableEq, Repr

inductive Authority where
  /-- 'Vlada Županije' -/
  | cantonalGovernment
  /-- 'Županijski ministar pravosuđa i uprave' -/
  | cantonalMinister
  /-- 'federalni ministar pravde' -/
  | federalMinister
  deriving DecidableEq, Repr

/-- How the exam the employee sits is held. -/
structure Exam where
  /-- whose regulation sets its content and manner -/
  regulation : Authority
  /-- who appointed the commission -/
  commission : Authority
  deriving DecidableEq, Repr

/-- The exam of Kanton 10 čl. 94 st. 6, 95 st. 1. -/
def cantonalExam : Exam := ⟨.cantonalGovernment, .cantonalMinister⟩

/-- The exam of ZN čl. 31 st. 2, 32 st. 6. -/
def federalExam : Exam := ⟨.federalMinister, .federalMinister⟩

/-- The employees both laws send to the exam: supplementary tasks, secondary or 'viša' education, a body of the canton. -/
def examScope (c : Candidate) : Prop :=
  c.cantonalBody = true ∧ c.employee = true ∧ c.supplementaryTasks = true ∧ (c.education = .secondary ∨ c.education = .higher)

/-- Kanton 10 čl. 95 st. 3: 'oslobođeni su polaganja tog ispita'. -/
def alreadyPassed : Exception Candidate :=
  { source := k10Source "čl. 95 st. 3", holds := fun c => c.passed = true }

/-- Kanton 10 čl. 94 st. 6 and čl. 95 st. 1, 3 (quoted above).

Conditions encoded: those of `examScope` (čl. 94 st. 1, 95 st. 1); exception: the exam already passed. Allows: the exam by the
Government's regulation before the cantonal minister's commission, or (čl. 95 st. 3, reading (a)) the federal one. -/
def cantonal : Norm Candidate Exam :=
  { source := k10Source "čl. 94 st. 6, čl. 95 st. 1"
    enacted := 20140121
    scope := examScope
    exceptions := [alreadyPassed]
    deontic := .permission fun _ x => x = cantonalExam ∨ x = federalExam }

/-- ZN čl. 32 st. 6 and čl. 31 st. 2 with čl. 1 (quoted above).

Conditions encoded: those of `examScope` (čl. 31 st. 1, 2); the exam not yet passed (čl. 32 st. 2). Compliant: the exam is held by the
federal minister of justice's regulation, before a commission that minister appointed. -/
def federal : Norm Candidate Exam :=
  { source := znSource "čl. 31 st. 2, čl. 32 st. 6"
    enacted := 20050816
    scope := fun c => examScope c ∧ c.passed = false
    deontic := .duty fun _ x => x = federalExam }

/-- Any norm with the cantonal conditions and exception applies to an employee who has not passed. -/
theorem applies_of_not_passed {C : Type} (n : Norm Candidate C) (hs : n.scope = examScope) (he : n.exceptions = [alreadyPassed])
    (c : Candidate) (h : federal.scope c) : n.applies c := by
  refine ⟨hs ▸ h.1, ?_⟩
  rw [he]
  intro e hm hh
  cases hm with
  | head => exact Bool.noConfusion (h.2.symm.trans hh)
  | tail _ hm => cases hm

/-- Every employee ZN sends to the exam in a cantonal body is a collision: the cantonal exam is allowed by one law and is not the exam
of the other. -/
theorem collide (c : Candidate) (h : federal.scope c) : Collide cantonal federal c :=
  ⟨applies_of_not_passed cantonal rfl rfl c h, Norm.applies_of_no_exceptions rfl h, cantonalExam, Or.inl rfl,
    fun he => by cases he⟩

/-- Witness: an employee with secondary education is admitted to a cantonal ministry, on supplementary administrative tasks, without the
exam, and has six months to pass it. -/
def witness : Candidate :=
  { cantonalBody := true, employee := true, supplementaryTasks := true, education := .secondary, passed := false }

/-- In the witness one exam is due. The cantonal law has it held by the Government's regulation before the cantonal minister's
commission; ZN accepts only the federal minister's regulation and commission. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: on reading (a) the employee who sits the federal exam does what both laws accept. -/
theorem both_met_by_federal_exam (c : Candidate) :
    (match cantonal.deontic with | .permission a => a c federalExam | .duty k => k c federalExam) ∧
    (match federal.deontic with | .permission a => a c federalExam | .duty k => k c federalExam) :=
  ⟨Or.inr rfl, rfl⟩

/-- Reading (b): an employee admitted without the exam must sit the cantonal one. -/
def cantonalDuty : Norm Candidate Exam :=
  { cantonal with deontic := .duty fun _ x => x = cantonalExam }

/-- On that reading the two laws order two different exams. -/
theorem conflict_if_duty : GenuineConflict cantonalDuty federal :=
  ⟨witness, ⟨applies_of_not_passed cantonalDuty rfl rfl witness ⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, rfl⟩,
      Norm.applies_of_no_exceptions rfl ⟨⟨rfl, rfl, rfl, Or.inl rfl⟩, rfl⟩,
      fun _ ⟨h₁, h₂⟩ => by cases h₁.symm.trans h₂⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an employee who has already passed falls under neither rule. -/
theorem no_collision_if_passed (c : Candidate) (h : c.passed = true) : ¬ Collide cantonal federal c :=
  fun hc => Bool.noConfusion (h.symm.trans hc.2.1.1.2)

/-- The reading not followed: two exams, the canton's own and the federal one. -/
structure TwoExams where
  cantonalOne : Exam
  federalOne : Exam
  deriving DecidableEq, Repr

def cantonalOwn : Norm Candidate TwoExams :=
  { source := cantonal.source
    enacted := cantonal.enacted
    scope := examScope
    exceptions := [alreadyPassed]
    deontic := .duty fun _ x => x.cantonalOne = cantonalExam }

def federalOwn : Norm Candidate TwoExams :=
  { source := federal.source
    enacted := federal.enacted
    scope := federal.scope
    deontic := .duty fun _ x => x.federalOne = federalExam }

/-- On that reading the employee sits both and nothing collides. -/
theorem apart_if_two_exams (c : Candidate) : ¬ Collide cantonalOwn federalOwn c :=
  fun ⟨_, _, h⟩ => h ⟨cantonalExam, federalExam⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1378
