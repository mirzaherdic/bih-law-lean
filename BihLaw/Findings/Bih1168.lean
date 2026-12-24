import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1168: by whose regulation a trainee namještenik of the SBK Ministry of Internal Affairs sits the professional exam: the cantonal minister's (SBK Zakon o unutarnjim poslovima čl. 59) vs the federal minister of justice's (FBiH Zakon o namještenicima čl. 32 st. 6, čl. 37 st. 3)

Formalized in MH-938.

SBK Zakon o unutarnjim poslovima:
* čl. 59: 'Djelatnici Ministarstva u svojstvu pripravnika polažu stručni ispit. Program i način polaganja stručnog ispita propisuje
  ministar.' Čl. 79 st. 1, fourth indent, repeats the power: 'programu i načinu polaganja stručnog ispita … u Ministarstvu'.
* čl. 1, 55: 'djelatnici' are the whole staff of the Ministry; for police the law says 'ovlaštene službene osobe' or 'policajac'.

FBiH Zakon o namještenicima (ZN), which governs the employees of cantonal bodies (čl. 1; on U-27/09 see the note in BIH-1164):
* čl. 31 st. 1: employees on 'dopunski poslovi osnovne djelatnosti' must pass the professional exam. St. 2: those with 'viša' and,
  in federal and cantonal bodies, 'srednja školska sprema' sit it before a commission the federal minister of justice appoints.
  St. 3: such an exam is valid 'u svim organima državne službe na svim nivoima vlasti u Federaciji'.
* čl. 32 st. 6: 'Sadržaj i način polaganja stručnog ispita namještenika iz člana 31. st. 1. i 2. ovog Zakona uređuje se propisom
  federalnog ministra pravde.'
* čl. 37 st. 3: the trainee sits the exam within three months of the end of the traineeship (six months for secondary, nine for
  'viša' education): 'Taj ispit polaže se pred odgovarajućom komisijom iz člana 31. stav 2. ovog Zakona, a prema propisu koji se
  donosi na osnovu člana 32. stav 6. ovog Zakona.'

Modelling choices.
* One exam. Both laws speak of 'stručni ispit' of a 'pripravnik', the exam that ends the traineeship, without marking the cantonal
  one as a further exam. ZN gives the exam of čl. 31 validity in every body (st. 3) and a vacant post, if there is one, to the trainee who passed it
  (čl. 38), so it leaves no second condition for the same trainee. Were čl. 59 a separate exam, both could be sat
  (`apart_if_two_exams`); the finding rests on rejecting that reading.
* Conduct: whose regulation sets the content and manner of the exam. That the two regulations might happen to have the same content is
  not a way to comply: each law reserves the regulation to its own minister. Neither regulation was read, and no clash of their
  content is claimed.
* Priority: two legal orders. SBK čl. 55 ('ako zakonom nije drugačije propisano') limits what applies through čl. 55; ZN applies by
  its own čl. 1, and nothing in ZN čl. 32, 37 gives way to a cantonal rule.
-/

namespace BihLaw.Findings.Bih1168

open BihLaw

/-- Education of a namještenik (ZN čl. 31 st. 2, 37 st. 3). -/
inductive Education where
  /-- 'srednja školska sprema' -/
  | secondary
  /-- 'viša školska sprema' -/
  | higher
  /-- Any other, for which čl. 31 st. 2 names no commission. -/
  | other
  deriving DecidableEq, Repr

/-- A person who is to sit a professional exam. -/
structure Candidate where
  /-- Employed in the SBK Ministry of Internal Affairs, a cantonal body (ZN čl. 1). -/
  inMinistry : Bool
  /-- 'u svojstvu pripravnika' -/
  trainee : Bool
  /-- A 'namještenik' (ZN čl. 3), not a civil servant or police officer. -/
  employee : Bool
  /-- 'dopunski poslovi osnovne djelatnosti' (ZN čl. 31 st. 1) -/
  supplementaryTasks : Bool
  education : Education
  deriving DecidableEq, Repr

/-- Whose regulation sets the content and manner of the exam. -/
inductive Regulator where
  /-- 'ministar' of the SBK law: the cantonal minister of internal affairs. -/
  | cantonalInteriorMinister
  /-- 'federalni ministar pravde' -/
  | federalJusticeMinister
  deriving DecidableEq, Repr

def sbkSource : Source :=
  { jurisdiction := .canton "Srednjobosanski", rank := .law,
    act := "Zakon o unutarnjim poslovima Kantona Središnja Bosna",
    gazette := "Službene novine Kantona Središnja Bosna 3/97, 8/02, 10/02, 17/02, 2/03, 4/05",
    article := "čl. 59" }

def znSource : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := "čl. 32 st. 6, čl. 37 st. 3" }

/-- The trainees of SBK čl. 59: staff of the Ministry, 'u svojstvu pripravnika'. -/
def cantonalScope (c : Candidate) : Prop := c.inMinistry = true ∧ c.trainee = true

/-- The trainees of ZN čl. 37 st. 3 with čl. 31 st. 1, 2: a trainee namještenik of a cantonal body (here the Ministry), on
supplementary tasks, with secondary or 'viša' education. -/
def federalScope (c : Candidate) : Prop :=
  c.inMinistry = true ∧ c.trainee = true ∧ c.employee = true ∧ c.supplementaryTasks = true ∧
    (c.education = .secondary ∨ c.education = .higher)

/-- SBK čl. 59 (quoted above).

Conditions encoded: staff of the Ministry; a trainee. Compliant: the exam is held by the cantonal minister's regulation. -/
def cantonal : Norm Candidate Regulator :=
  { source := sbkSource
    enacted := 19970314
    scope := cantonalScope
    deontic := .duty fun _ r => r = .cantonalInteriorMinister }

/-- ZN čl. 32 st. 6 and čl. 37 st. 3 (quoted above).

Conditions encoded: those of `federalScope`. Compliant: the exam is held by the federal minister of justice's regulation. -/
def federal : Norm Candidate Regulator :=
  { source := znSource
    enacted := 20050816
    scope := federalScope
    deontic := .duty fun _ r => r = .federalJusticeMinister }

/-- Witness: a trainee with secondary education in the Ministry's administration, on supplementary administrative tasks, at the end of
the six months of traineeship. -/
def witness : Candidate :=
  { inMinistry := true, trainee := true, employee := true, supplementaryTasks := true, education := .secondary }

/-- One exam ends the traineeship; the cantonal law has it held by the regulation of the cantonal minister of internal affairs, the
federal law by that of the federal minister of justice. Two legal orders, no clause giving way: genuine. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, Or.inl rfl⟩,
    fun _ ⟨h, h'⟩ => Regulator.noConfusion (h.symm.trans h')⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a trainee who is no namještenik (a police officer, a civil servant) is outside ZN. -/
theorem no_collision_other_staff (c : Candidate) (h : c.employee = false) : ¬ Collide cantonal federal c :=
  fun ⟨_, hf, _⟩ => Bool.noConfusion (h.symm.trans hf.1.2.2.1)

/-- The reading not followed: two exams, one of the Ministry's own and the general one, each with its regulation. -/
structure TwoExams where
  ministryExam : Regulator
  generalExam : Regulator
  deriving DecidableEq, Repr

def cantonalOwnExam : Norm Candidate TwoExams :=
  { source := sbkSource
    enacted := 19970314
    scope := cantonalScope
    deontic := .duty fun _ x => x.ministryExam = .cantonalInteriorMinister }

def federalGeneralExam : Norm Candidate TwoExams :=
  { source := znSource
    enacted := 20050816
    scope := federalScope
    deontic := .duty fun _ x => x.generalExam = .federalJusticeMinister }

/-- On that reading the trainee sits both and nothing collides. -/
theorem apart_if_two_exams (c : Candidate) : ¬ Collide cantonalOwnExam federalGeneralExam c :=
  fun ⟨_, _, h⟩ => h ⟨.cantonalInteriorMinister, .federalJusticeMinister⟩ ⟨rfl, rfl⟩

end BihLaw.Findings.Bih1168
