import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1376: the professional exam of an employee (namještenik) in the cantonal bodies of Unsko-sanski kanton: regulation and commission of the cantonal minister of justice (USK Zakon o državnoj službi čl. 80 st. 8, 81) vs of the federal minister of justice (FBiH Zakon o namještenicima čl. 31 st. 2, 32 st. 6)

Formalized in MH-1011.

USK Zakon o državnoj službi:
* čl. 80 st. 1: employees on posts with 'dopunski poslovi osnovne djelatnosti' must pass the exam. St. 8: 'Sadržaj i način polaganja
  stručnog ispita namještenika uređuje se propisom koji donosi ministar pravosuđa uz prethodno pribavljeno mišljenje Federalnog
  ministarstva pravde.'
* čl. 81: 'Namještenici srednje i više školske spreme iz organa državne službe stručni ispit polažu pred kantonalnom komisijom za
  polaganje stručnog ispita koju imenuje ministar pravosuđa.'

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
* 'ministar pravosuđa' of the USK law is the canton's minister: čl. 80 st. 8 sets the 'Federalno ministarstvo pravde' beside it, and čl. 81
  speaks of a 'kantonalna komisija'. The opinion of the federal ministry does not make the regulation the federal minister's.
* One exam. USK čl. 80 st. 2 describes its content in the words of ZN čl. 31 st. 4, for the same posts, with the same six months and the
  same consequence (the end of employment, USK čl. 80 st. 3–5, ZN čl. 32 st. 1–3). It is the federal exam taken over, not a further one.
  Were it a second exam, both could be sat (`apart_if_two_exams`).
* Conduct: who prescribes the exam and who appoints the commission. Regulations with the same content would not cure this: each law
  reserves the regulation to its own minister. Neither regulation was read and no clash of their content is claimed.
* Bodies: the administration bodies of the canton itself (USK čl. 1), in both norms. Cities, municipalities and the services of čl. 93 are
  left out: there the cantonal law applies only 'ako posebnim zakonom nije drugačije propisano', which may give way to ZN.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other in a
  cantonal body (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1376

open BihLaw

def uskSource (article : String) : Source :=
  { jurisdiction := .canton "Unsko-sanski", rank := .law,
    act := "Zakon o državnoj službi u Unsko-sanskom kantonu",
    gazette := "Službeni glasnik Unsko-sanskog kantona 14/17, 15/20, 27/25", article }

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
  /-- Any other, for which neither USK čl. 81 nor ZN čl. 31 st. 2 names a commission. -/
  | other
  deriving DecidableEq, Repr

/-- A person who is to sit the exam. -/
structure Candidate where
  /-- An administration body or organisation of the canton (USK čl. 1, ZN čl. 1). -/
  cantonalBody : Bool
  /-- A 'namještenik' (USK čl. 2 st. 2, ZN čl. 3). -/
  employee : Bool
  /-- 'dopunski poslovi osnovne djelatnosti' (USK čl. 80 st. 1, ZN čl. 31 st. 1) -/
  supplementaryTasks : Bool
  education : Education
  deriving DecidableEq, Repr

inductive Authority where
  /-- the canton's 'ministar pravosuđa' -/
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

/-- The employees both laws send to the exam: supplementary tasks, secondary or 'viša' education, a body of the canton. -/
def examScope (c : Candidate) : Prop :=
  c.cantonalBody = true ∧ c.employee = true ∧ c.supplementaryTasks = true ∧ (c.education = .secondary ∨ c.education = .higher)

/-- USK čl. 80 st. 8 and čl. 81 (quoted above).

Conditions encoded: those of `examScope` (čl. 80 st. 1, 81). Compliant: the exam is held by the cantonal minister's regulation, before
a commission that minister appointed. -/
def cantonal : Norm Candidate Exam :=
  { source := uskSource "čl. 80 st. 8, čl. 81"
    enacted := 20170816
    scope := examScope
    deontic := .duty fun _ x => x.regulation = .cantonalMinister ∧ x.commission = .cantonalMinister }

/-- ZN čl. 32 st. 6 and čl. 31 st. 2 with čl. 1 (quoted above).

Conditions encoded: those of `examScope` (čl. 31 st. 1, 2). Compliant: the exam is held by the federal minister of justice's
regulation, before a commission that minister appointed. -/
def federal : Norm Candidate Exam :=
  { source := znSource "čl. 31 st. 2, čl. 32 st. 6"
    enacted := 20050816
    scope := examScope
    deontic := .duty fun _ x => x.regulation = .federalMinister ∧ x.commission = .federalMinister }

/-- Every employee both laws send to the exam is a collision. -/
theorem collide (c : Candidate) (h : examScope c) : Collide cantonal federal c :=
  ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl h,
    fun _ ⟨h₁, h₂⟩ => Authority.noConfusion (h₁.1.symm.trans h₂.1)⟩

/-- Witness: an employee with secondary education is admitted to a cantonal ministry, on supplementary administrative tasks, without the
exam, and has six months to pass it. -/
def witness : Candidate :=
  { cantonalBody := true, employee := true, supplementaryTasks := true, education := .secondary }

/-- In the witness one exam is due; the cantonal law has it prescribed and held by the cantonal minister, ZN by the federal minister of
justice. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide witness ⟨rfl, rfl, rfl, Or.inl rfl⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The regulation and the commission collide each on its own: an exam that meets one half of the cantonal rule breaks ZN. -/
theorem each_half_collides (x : Exam) (h : x.regulation = .cantonalMinister ∨ x.commission = .cantonalMinister) :
    ¬ (x.regulation = .federalMinister ∧ x.commission = .federalMinister) := by
  intro ⟨h₁, h₂⟩
  rcases h with h | h
  · exact Authority.noConfusion (h.symm.trans h₁)
  · exact Authority.noConfusion (h.symm.trans h₂)

/-- The reading not followed: two exams, the canton's own and the federal one. -/
structure TwoExams where
  cantonalExam : Exam
  federalExam : Exam
  deriving DecidableEq, Repr

def cantonalOwn : Norm Candidate TwoExams :=
  { source := cantonal.source
    enacted := cantonal.enacted
    scope := examScope
    deontic := .duty fun _ x => x.cantonalExam = ⟨.cantonalMinister, .cantonalMinister⟩ }

def federalOwn : Norm Candidate TwoExams :=
  { source := federal.source
    enacted := federal.enacted
    scope := examScope
    deontic := .duty fun _ x => x.federalExam = ⟨.federalMinister, .federalMinister⟩ }

/-- On that reading the employee sits both and nothing collides. -/
theorem apart_if_two_exams (c : Candidate) : ¬ Collide cantonalOwn federalOwn c :=
  fun ⟨_, _, h⟩ => h ⟨⟨.cantonalMinister, .cantonalMinister⟩, ⟨.federalMinister, .federalMinister⟩⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1376
