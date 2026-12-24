import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1379: the professional exam of an employee (namještenik) in the cantonal bodies of Zapadnohercegovački kanton: regulation and commission of the cantonal minister of justice (ŽZH Zakon o namještenicima čl. 31 st. 2, 32 st. 6) vs of the federal minister of justice (FBiH Zakon o namještenicima čl. 31 st. 2, 32 st. 6)

Formalized in MH-1017. "ŽZH" is the Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj, "ZN" the FBiH Zakon o
namještenicima u organima državne službe.

ŽZH:
* čl. 31 st. 1: employees on 'dopunski poslovi temeljne djelatnosti' must pass the 'stručni upravni ispit'. St. 2: 'Namještenici iz tijela
  državne službe na svim razinama vlasti u Županiji stručni upravni ispit polažu pred povjerenstvom kojeg imenuje ministar pravosuđa i
  uprave Županije.'
* čl. 32 st. 6: 'Sadržaj i način polaganja stručnog upravnog ispita namještenika iz članka 32. stavak (1) i (2) ovog Zakona uređuje se
  propisom ministra pravosuđa i uprave Županije.' St. 1: those employed when the law entered into force; st. 2: those admitted without
  the exam, who have six months to pass it.

ZN:
* čl. 31 st. 1: employees on 'dopunski poslovi osnovne djelatnosti' must pass the exam. St. 2: 'Namještenici više školske spreme iz
  organa državne službe na svim nivoima vlasti u Federaciji i namještenici srednje školske spreme iz federalnih i kantonalnih organa
  državne službe stručni ispit polažu pred komisijom koju imenuje federalni ministar pravde, a namještenici srednje školske spreme iz
  općinskih i gradskih organa … pred komisijom koju imenuje rukovodilac kantonalnog organa uprave nadležnog za poslove uprave.'
* čl. 32 st. 6: 'Sadržaj i način polaganja stručnog ispita namještenika iz člana 31. st. 1. i 2. ovog Zakona uređuje se propisom
  federalnog ministra pravde.'

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
struck 'kantona, grada i općine' from čl. 1 st. 1 of the Zakon o državnoj službi only. Its reasoning (employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it
to ZN, this pair would fall. ŽZH čl. 62 ends the application of ZN in the canton; that is the clash of BIH-1341, not a clause by which
ZN gives way.

Modelling choices.
* One exam. ŽZH čl. 31 st. 4 describes its content in the words of ZN čl. 31 st. 4, for the same posts, with the same six months and the
  same consequence (the end of employment, čl. 32 st. 3 of both). It is the federal exam taken over, not a further one, though the canton
  calls it 'stručni upravni ispit'. Were it a second exam, both could be sat (`apart_if_two_exams`).
* Conduct: who prescribes the exam and who appoints the commission. Regulations with the same content would not cure this: each law
  reserves the regulation to its own minister. Neither regulation was read and no clash of their content is claimed.
* ŽZH čl. 32 st. 6 reaches by its words only the employees of its st. 1 and 2 (`art32Group`); the commission of čl. 31 st. 2 is for all.
  The witness is in the group, and the commission alone is enough for the clash (`collide`).
* The canton's city and municipal employees are modelled too. For those with secondary education ZN leaves the commission to the head of
  the cantonal body in charge of administration, so there the commissions need not differ; they are outside ZN's norm here.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`). ŽZH čl. 56 yields to special laws only for other bodies than those of čl. 1, which are left out.
-/

namespace BihLaw.Findings.Bih1379

open BihLaw

def zzhSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj",
    gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)", article }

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
  /-- Any other, for which ZN čl. 31 st. 2 names no commission. -/
  | other
  deriving DecidableEq, Repr

/-- A person who is to sit the exam. -/
structure Candidate where
  /-- An administration body of the canton, its cities or municipalities (ŽZH čl. 1, ZN čl. 1). -/
  inCanton : Bool
  /-- Of these, a body of the canton itself. -/
  cantonalBody : Bool
  /-- A 'namještenik' (ŽZH čl. 3, ZN čl. 3). -/
  employee : Bool
  /-- 'dopunski poslovi temeljne (osnovne) djelatnosti' (čl. 31 st. 1 of both laws) -/
  supplementaryTasks : Bool
  /-- One of the employees of ŽZH čl. 32 st. 1 or 2. -/
  art32Group : Bool
  education : Education
  deriving DecidableEq, Repr

inductive Authority where
  /-- 'ministar pravosuđa i uprave Županije' -/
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

/-- ŽZH čl. 31 st. 2 and čl. 32 st. 6 (quoted above).

Conditions encoded: a body in the canton; an employee; supplementary tasks (čl. 31 st. 1); for the regulation, the employees of čl. 32
st. 1 and 2. Compliant: a commission the cantonal minister appointed and, for those employees, that minister's regulation. -/
def cantonal : Norm Candidate Exam :=
  { source := zzhSource "čl. 31 st. 2, čl. 32 st. 6"
    enacted := 20081118
    scope := fun c => c.inCanton = true ∧ c.employee = true ∧ c.supplementaryTasks = true
    deontic := .duty fun c x =>
      x.commission = .cantonalMinister ∧ (c.art32Group = true → x.regulation = .cantonalMinister) }

/-- ZN čl. 31 st. 2 and čl. 32 st. 6 with čl. 1 (quoted above).

Conditions encoded: a cantonal, city or municipal body; an employee; supplementary tasks; 'viša' education, or secondary education in a
cantonal body. Compliant: the federal minister of justice's regulation, and a commission that minister appointed. -/
def federal : Norm Candidate Exam :=
  { source := znSource "čl. 31 st. 2, čl. 32 st. 6"
    enacted := 20050816
    scope := fun c => c.inCanton = true ∧ c.employee = true ∧ c.supplementaryTasks = true ∧
      (c.education = .higher ∨ (c.education = .secondary ∧ c.cantonalBody = true))
    deontic := .duty fun _ x => x.regulation = .federalMinister ∧ x.commission = .federalMinister }

/-- Every employee ZN sends before the federal commission is a collision: the commission alone is enough. -/
theorem collide (c : Candidate) (h : federal.scope c) : Collide cantonal federal c :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨h.1, h.2.1, h.2.2.1⟩, Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨h₁, h₂⟩ => Authority.noConfusion (h₁.1.symm.trans h₂.2)⟩

/-- Witness: an employee with secondary education is admitted to a cantonal ministry, on supplementary administrative tasks, without the
exam, and has six months to pass it (čl. 32 st. 2). -/
def witness : Candidate :=
  { inCanton := true, cantonalBody := true, employee := true, supplementaryTasks := true, art32Group := true,
    education := .secondary }

/-- In the witness one exam is due; the cantonal law has it prescribed and held by the cantonal minister, ZN by the federal minister of
justice. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, Or.inr ⟨rfl, rfl⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- For the employees of čl. 32 st. 1 and 2 the regulations collide on their own, whoever appoints the commission. -/
theorem regulation_collides (c : Candidate) (h : c.art32Group = true) (x : Exam)
    (hx : c.art32Group = true → x.regulation = .cantonalMinister) : x.regulation ≠ .federalMinister :=
  fun hf => Authority.noConfusion ((hx h).symm.trans hf)

/-- The reading not followed: two exams, the canton's own and the federal one. -/
structure TwoExams where
  cantonalExam : Exam
  federalExam : Exam
  deriving DecidableEq, Repr

def cantonalOwn : Norm Candidate TwoExams :=
  { source := cantonal.source
    enacted := cantonal.enacted
    scope := cantonal.scope
    deontic := .duty fun _ x => x.cantonalExam = ⟨.cantonalMinister, .cantonalMinister⟩ }

def federalOwn : Norm Candidate TwoExams :=
  { source := federal.source
    enacted := federal.enacted
    scope := federal.scope
    deontic := .duty fun _ x => x.federalExam = ⟨.federalMinister, .federalMinister⟩ }

/-- On that reading the employee sits both and nothing collides. -/
theorem apart_if_two_exams (c : Candidate) : ¬ Collide cantonalOwn federalOwn c :=
  fun ⟨_, _, h⟩ => h ⟨⟨.cantonalMinister, .cantonalMinister⟩, ⟨.federalMinister, .federalMinister⟩⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1379
