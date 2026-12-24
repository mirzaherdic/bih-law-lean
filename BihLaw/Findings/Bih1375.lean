import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1375: the professional exam of an employee (namještenik) in the bodies of Tuzlanski kanton: regulation and commission of the cantonal minister (TK čl. 82 st. 8, 83) vs of the federal minister of justice (FBiH Zakon o namještenicima čl. 31 st. 2, 32 st. 6)

Formalized in MH-1009.

TK Zakon o državnoj službi:
* čl. 82 st. 1: employees on posts with 'допунски послови основне дјелатности' must pass the exam. St. 8: 'Садржај и начин полагања
  стручног испита намјештеника уређује се прописом који доноси министар правосуђа и управе Тузланског кантона'.
* čl. 83: 'Намјештеници стручни испит полажу пред кантоналном комисијом коју именује министар.'

FBiH Zakon o namještenicima (ZN):
* čl. 31 st. 1: employees on 'dopunski poslovi osnovne djelatnosti' must pass the exam. St. 2: 'Namještenici više školske spreme iz
  organa državne službe na svim nivoima vlasti u Federaciji i namještenici srednje školske spreme iz federalnih i kantonalnih organa
  državne službe stručni ispit polažu pred komisijom koju imenuje federalni ministar pravde, a namještenici srednje školske spreme iz
  općinskih i gradskih organa državne službe … pred komisijom koju imenuje rukovodilac kantonalnog organa uprave nadležnog za poslove
  uprave.'
* čl. 32 st. 6: 'Sadržaj i način polaganja stručnog ispita namještenika iz člana 31. st. 1. i 2. ovog Zakona uređuje se propisom
  federalnog ministra pravde.'

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall.

Modelling choices.
* One exam. TK čl. 82 st. 2 describes its content in the words of ZN čl. 31 st. 4 (knowledge 'из области које су потребне за обављање
  послова из надлежности органа државне службе који се односе на послове намјештеника'), for the same posts, the same six months and
  the same consequence (the end of employment, TK čl. 82 st. 4, 5, ZN čl. 32 st. 2, 3). It is the federal exam taken over, not a further
  one. Were it a second exam, both could be sat (`apart_if_two_exams`).
* Conduct: who prescribes the exam and who appoints the commission. Regulations with the same content would not cure this: each law
  reserves the regulation to its own minister. Neither regulation was read and no clash of their content is claimed.
* The minister of justice and administration is read as the 'rukovodilac kantonalnog organa uprave nadležnog za poslove uprave', so for
  secondary education in city and municipal bodies the commission is the same in both laws; the regulation still differs
  (`municipal_regulation`).
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1375

open BihLaw

def tkSource (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law,
    act := "Закон о државној служби у Тузланском кантону",
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article }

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
  /-- Any other, for which čl. 31 st. 2 names no commission. -/
  | other
  deriving DecidableEq, Repr

/-- The level of the body. -/
inductive Level where
  | canton
  /-- a city or municipality on the canton's territory -/
  | municipal
  deriving DecidableEq, Repr

/-- A person in a body on the canton's territory who is to sit the exam. -/
structure Candidate where
  level : Level
  /-- A 'namještenik' (TK čl. 2 st. 3, ZN čl. 3). -/
  employee : Bool
  /-- 'допунски послови основне дјелатности' (TK čl. 82 st. 1, ZN čl. 31 st. 1) -/
  supplementaryTasks : Bool
  education : Education
  deriving DecidableEq, Repr

inductive Authority where
  /-- the canton's minister of justice and administration -/
  | cantonalMinister
  /-- 'federalni ministar pravde' -/
  | federalMinister
  deriving DecidableEq, Repr

/-- How the exam is held. -/
structure Exam where
  /-- whose regulation sets its content and manner -/
  regulation : Authority
  /-- who appointed the commission -/
  commission : Authority
  deriving DecidableEq, Repr

/-- TK čl. 82 st. 1: an employee on supplementary tasks. -/
def cantonalScope (c : Candidate) : Prop := c.employee = true ∧ c.supplementaryTasks = true

/-- ZN čl. 31 st. 1 and 2: the same, with secondary or 'viša' education. -/
def federalScope (c : Candidate) : Prop :=
  c.employee = true ∧ c.supplementaryTasks = true ∧ (c.education = .secondary ∨ c.education = .higher)

/-- Who appoints the commission by ZN čl. 31 st. 2. -/
def federalCommission (c : Candidate) : Authority :=
  if c.level = .municipal ∧ c.education = .secondary then .cantonalMinister else .federalMinister

/-- TK čl. 82 st. 8 and čl. 83 (quoted above).

Conditions encoded: those of `cantonalScope`, in a body on the canton's territory (čl. 2 st. 1). Compliant: the exam is held by the
cantonal minister's regulation, before a commission that minister appointed. -/
def cantonal : Norm Candidate Exam :=
  { source := tkSource "čl. 82 st. 8, čl. 83"
    enacted := 20170518
    scope := cantonalScope
    deontic := .duty fun _ x => x.regulation = .cantonalMinister ∧ x.commission = .cantonalMinister }

/-- ZN čl. 32 st. 6 and čl. 31 st. 2 with čl. 1 (quoted above).

Conditions encoded: those of `federalScope`. Compliant: the exam is held by the federal minister of justice's regulation, before the
commission čl. 31 st. 2 names. -/
def federal : Norm Candidate Exam :=
  { source := znSource "čl. 31 st. 2, čl. 32 st. 6"
    enacted := 20050816
    scope := federalScope
    deontic := .duty fun c x => x.regulation = .federalMinister ∧ x.commission = federalCommission c }

/-- Every employee both laws send to the exam is a collision, by the regulation alone. -/
theorem collide (c : Candidate) (h : federalScope c) : Collide cantonal federal c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1⟩, Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨h₁, h₂⟩ => Authority.noConfusion (h₁.1.symm.trans h₂.1)⟩

/-- Witness: an employee with secondary education is admitted to a cantonal ministry, on supplementary administrative tasks, without the
exam, and has six months to pass it. -/
def witness : Candidate :=
  { level := .canton, employee := true, supplementaryTasks := true, education := .secondary }

/-- In the witness one exam is due; the cantonal law has it prescribed and held by the cantonal minister, ZN by the federal minister of
justice. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, Or.inl rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- In a cantonal body the commission alone collides too, whatever the regulation. -/
theorem commission_collides (x : Exam) (h : x.commission = .cantonalMinister) : x.commission ≠ federalCommission witness := by
  rw [h]; decide

/-- For secondary education in a municipal body both laws name the same commission; the regulation still collides. -/
theorem municipal_regulation :
    federalCommission { witness with level := .municipal } = .cantonalMinister ∧
      Collide cantonal federal { witness with level := .municipal } :=
  ⟨by decide, collide _ ⟨rfl, rfl, Or.inl rfl⟩⟩

/-- The reading not followed: two exams, the canton's own and the federal one. -/
structure TwoExams where
  cantonalExam : Exam
  federalExam : Exam
  deriving DecidableEq, Repr

def cantonalOwn : Norm Candidate TwoExams :=
  { source := cantonal.source
    enacted := cantonal.enacted
    scope := cantonalScope
    deontic := .duty fun _ x => x.cantonalExam = ⟨.cantonalMinister, .cantonalMinister⟩ }

def federalOwn : Norm Candidate TwoExams :=
  { source := federal.source
    enacted := federal.enacted
    scope := federalScope
    deontic := .duty fun c x => x.federalExam = ⟨.federalMinister, federalCommission c⟩ }

/-- On that reading the employee sits both and nothing collides. -/
theorem apart_if_two_exams (c : Candidate) : ¬ Collide cantonalOwn federalOwn c :=
  fun ⟨_, _, h⟩ => h ⟨⟨.cantonalMinister, .cantonalMinister⟩, ⟨.federalMinister, federalCommission c⟩⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1375
