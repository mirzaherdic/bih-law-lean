import BihLaw.Defeasible

/-!
# BIH-1379, cross-check (MH-1337)

Professional exam of an employee in the bodies of Zapadnohercegovački kanton: commission and content by the cantonal
minister of justice and administration (canton) against the federal minister of justice (FBiH).

Written from the claim and the articles in `corpus/` alone, before the first module was opened.

The two laws call the exam 'stručni upravni ispit' and 'stručni ispit'. It is one exam: the same employees (posts with
'dopunski poslovi' of the basic activity, čl. 31 st. 1 of both) owe it, on the same subject (čl. 31 st. 4 of both), with
the same loss of employment for failing it (čl. 32 st. 3 of both).

The federal čl. 31 st. 2 splits the commissions: employees with secondary education in city and municipal bodies go
before one appointed by the head of the cantonal body for administration. There only the content collides
(`conflict_content`); for the others both do.

Priority. ŽZH law čl. 62 says that on the canton's territory 'se prestaje primjenjivati' the federal law (49/05).
It is a clause of another legal order, so it settles nothing here (`Norm.overrides` works within one order); the
federal law does not yield to cantonal laws: its čl. 79 obliges the cantons to repeal ('staviti van snage') their
own laws on employees. Which law governs at all is a separate question and is not decided here.
-/

namespace BihLaw.Findings.Bih1379CrossCheck

open BihLaw

/-- The body the employee works in. ŽZH law čl. 1: 'tijelima državne uprave Županije Zapadnohercegovačke …,
grada i općina'; FBiH law čl. 1: 'organima državne uprave Federacije …, kantona, grada i općina'. Bodies of
another kind (courts, prosecutors, assemblies' services: ŽZH čl. 56, FBiH čl. 73) are `other`. -/
inductive Body where
  | federal | cantonal | city | municipal | other
  deriving DecidableEq

/-- School education of the employee: 'srednja' or 'viša školska sprema'. -/
inductive Education where
  | secondary | higherSchool
  deriving DecidableEq

/-- Why the exam is owed now: čl. 32 st. 1 of both laws (in service on the day the law entered into force, without the
exam), čl. 32 st. 2 (admitted without it), or čl. 37 st. 3 (a trainee). -/
inductive Ground where
  | inServiceAtEntry | admittedWithout | trainee
  deriving DecidableEq

structure Situation where
  /-- the person is a namještenik (čl. 3 of both laws) -/
  employee : Bool
  body : Body
  /-- the body belongs to Zapadnohercegovački kanton, its cities or municipalities -/
  inCanton : Bool
  education : Education
  /-- the post has supplementary tasks of the basic activity ('dopunski poslovi temeljne / osnovne djelatnosti') -/
  supplementaryTasks : Bool
  /-- the exam has not been passed yet -/
  examOutstanding : Bool
  ground : Ground

/-- An authority that appoints the commission or prescribes the content and manner of the exam. -/
inductive Authority where
  | federalJusticeMinister
  | cantonalJusticeMinister
  | headOfCantonalAdministrationBody
  deriving DecidableEq

/-- How the exam is held: who appointed the commission, and whose regulation sets its content and manner. -/
structure Exam where
  commissionBy : Authority
  contentBy : Authority

def fedLaw (article : String) : Source where
  jurisdiction := .fbih
  rank := .law
  act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
  gazette := "Službene novine Federacije BiH 49/05, 103/21"
  article := article

def cantonLaw (article : String) : Source where
  jurisdiction := .canton "Zapadnohercegovački"
  rank := .law
  act := "Zakon o namještenicima u tijelima državne službe u Županiji Zapadnohercegovačkoj"
  gazette := "Narodne novine Županije Zapadnohercegovačke 6/21 – pročišćeni tekst (16/08, 14/13, 6/20)"
  article := article

/-- ŽZH law čl. 1: the body is an administrative body of the canton, or of a city or municipality in it. -/
def InCantonScope (s : Situation) : Prop :=
  s.inCanton = true ∧ (s.body = .cantonal ∨ s.body = .city ∨ s.body = .municipal)

/-- FBiH law čl. 1: the body is an administrative body of the Federation, a canton, a city or a municipality. -/
def InFederalScope (s : Situation) : Prop :=
  s.body = .federal ∨ s.body = .cantonal ∨ s.body = .city ∨ s.body = .municipal

/-- ŽZH law čl. 31 st. 1: 'Namještenici … na radnim mjestima na kojima se obavljaju dopunski poslovi temeljne
djelatnosti … podliježu obvezi polaganja stručnog upravnog ispita'. St. 2: 'Namještenici iz tijela državne službe na svim
razinama vlasti u Županiji stručni upravni ispit polažu pred povjerenstvom kojeg imenuje ministar pravosuđa i uprave
Županije.' Čl. 32 st. 6: 'Sadržaj i način polaganja … namještenika iz članka 32. stavak (1) i (2) … uređuje se propisom
ministra pravosuđa i uprave Županije'; čl. 37 st. 3 applies both to trainees. Every `Ground` is one of these. -/
def cantonExam : Norm Situation Exam where
  source := cantonLaw "čl. 31 st. 2; čl. 32 st. 6"
  enacted := 20081118
  scope := fun s => s.employee = true ∧ InCantonScope s ∧ s.supplementaryTasks = true ∧ s.examOutstanding = true
  deontic := .duty fun _ e => e.commissionBy = .cantonalJusticeMinister ∧ e.contentBy = .cantonalJusticeMinister

/-- FBiH law čl. 31 st. 2: 'Namještenici više školske spreme iz organa državne službe na svim nivoima vlasti u
Federaciji i namještenici srednje školske spreme iz federalnih i kantonalnih organa državne službe stručni ispit polažu
pred komisijom koju imenuje federalni ministar pravde, a namještenici srednje školske spreme iz općinskih i gradskih
organa … pred komisijom koju imenuje rukovodilac kantonalnog organa uprave nadležnog za poslove uprave.' -/
def federalCommission (s : Situation) : Authority :=
  if s.education = .secondary ∧ (s.body = .city ∨ s.body = .municipal) then .headOfCantonalAdministrationBody
  else .federalJusticeMinister

/-- FBiH law čl. 31 st. 1 (posts with 'dopunski poslovi osnovne djelatnosti') and st. 2 (above); čl. 32 st. 6: 'Sadržaj
i način polaganja stručnog ispita namještenika iz člana 31. st. 1. i 2. ovog Zakona uređuje se propisom federalnog
ministra pravde.' -/
def federalExam : Norm Situation Exam where
  source := fedLaw "čl. 31 st. 2; čl. 32 st. 6"
  enacted := 20050816
  scope := fun s => s.employee = true ∧ InFederalScope s ∧ s.supplementaryTasks = true ∧ s.examOutstanding = true
  deontic := .duty fun s e => e.commissionBy = federalCommission s ∧ e.contentBy = .federalJusticeMinister

/-- An employee with secondary education, admitted to a cantonal ministry without the exam, on a post with supplementary
tasks of the basic activity. -/
def witness : Situation where
  employee := true
  body := .cantonal
  inCanton := true
  education := .secondary
  supplementaryTasks := true
  examOutstanding := true
  ground := .admittedWithout

theorem unsettled : ¬ Settled cantonExam federalExam ∧ ¬ Settled federalExam cantonExam :=
  unsettled_of_order_ne (by simp [cantonExam, federalExam, cantonLaw, fedLaw]) (fun h => h) (fun h => h)

/-- Witness: an employee with secondary education, admitted to a ministry of the canton without the exam. The canton's
law sends the employee before the commission of the cantonal minister, under that minister's regulation; the federal law
before the commission of the federal minister of justice, under the federal one. No exam meets both. -/
theorem conflict : GenuineConflict cantonExam federalExam := by
  refine ⟨witness, ⟨?_, ?_, ?_⟩, unsettled⟩
  · simp [Norm.applies, cantonExam, InCantonScope, witness]
  · simp [Norm.applies, federalExam, InFederalScope, witness]
  · intro e ⟨⟨h1, _⟩, ⟨h2, _⟩⟩
    rw [h1] at h2
    exact absurd h2 (by decide)

/-- The commission alone collides in the witness: the two appointing authorities differ. -/
theorem commission_differs : federalCommission witness ≠ .cantonalJusticeMinister := by decide

/-- The content alone collides wherever both laws govern, also for employees with secondary education in a municipality,
whose commission the federal law leaves to the canton. -/
theorem conflict_content (s : Situation) (hc : cantonExam.applies s) (hf : federalExam.applies s) :
    Collide cantonExam federalExam s := by
  refine ⟨hc, hf, ?_⟩
  intro e ⟨⟨_, h1⟩, ⟨_, h2⟩⟩
  rw [h1] at h2
  cases h2

end BihLaw.Findings.Bih1379CrossCheck
