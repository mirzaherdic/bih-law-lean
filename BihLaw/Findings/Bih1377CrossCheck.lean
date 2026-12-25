import BihLaw.Defeasible

/-!
# BIH-1377, cross-check (MH-1325)

Second formalization, written without reading `BihLaw.Findings.Bih1377` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1325 and the texts in
`corpus/canton-posavski/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-zupaniji-posavskoj/`
(the cantonal law, ŽP) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/` (the federal law, FBiH).

**The cantonal law.** Čl. 69 st. 7: "Sadržaj i način polaganja stručnog ispita namještenika uređuje se propisom Vlade." Who must pass the exam: st. 1,
"Namještenici koji se nalaze na radnim mjestima na kojima se obavljaju dopunski poslovi temeljne djelatnosti". 'Vlada' is the Government of the canton (čl. 3 st. 2).

**The federal law.** Čl. 32 st. 6: "Sadržaj i način polaganja stručnog ispita namještenika iz člana 31. st. 1. i 2. ovog Zakona uređuje se propisom
federalnog ministra pravde." Čl. 31 st. 1: the employees on posts with "dopunski poslovi osnovne djelatnosti"; st. 2: those of higher schooling in the
bodies of every level, those of secondary schooling in federal and cantonal bodies (federal commission) and in municipal and city bodies (cantonal commission).
The commission differs by body and schooling; the regulation on content and manner is the federal minister's for all of them.

**Reading.** 'Uređuje se propisom' names the one authority whose regulation governs the content and manner of an employee's exam; the conduct is that authority.

**Priority.** Two legal orders. Neither law gives way to the other in this matter: FBiH čl. 79 orders the cantons to repeal their own laws on
the employment of employees, and the ŽP law has no clause on federal law. So no reconciling rule decides.
-/

namespace BihLaw.Findings.Bih1377CrossCheck

open BihLaw

/-- The body of the civil service in which the person works. -/
inductive Body where
  | federal
  | cantonal
  | city
  | municipal
  deriving DecidableEq, Repr

/-- The employee's schooling (FBiH čl. 31 st. 2 names higher and secondary; ŽP čl. 59 st. 1 also has posts of lower schooling). -/
inductive Schooling where
  | lower
  | secondary
  | higher
  deriving DecidableEq, Repr

/-- An employee whose professional exam is to be regulated. -/
structure Situation where
  body : Body
  /-- the body is one of Županija Posavska or of a municipality in it -/
  inPosavina : Bool
  /-- appointed by a decision to an employee's post -/
  appointedEmployee : Bool
  /-- does supplementary tasks of the basic activity or auxiliary tasks (ŽP čl. 1 st. 4, FBiH čl. 3 and 6) -/
  auxiliaryTasks : Bool
  /-- the post has supplementary tasks of the basic activity, not only auxiliary ones -/
  supplementaryPost : Bool
  schooling : Schooling
  deriving DecidableEq, Repr

/-- The conduct: whose regulation governs the content and manner of the exam. -/
inductive Prescriber where
  | cantonalGovernment
  | federalMinisterOfJustice
  | other
  deriving DecidableEq, Repr

/-- ŽP čl. 1 st. 1, 2 and 4: "tijela državne službe" are "županijska i općinska tijela uprave" of the canton; an employee is "osoba postavljena
rješenjem na radno mjesto namještenika …, koja obavlja dopunske i pomoćne poslove". -/
def Situation.CantonalEmployee (s : Situation) : Prop :=
  s.inPosavina = true ∧ (s.body = .cantonal ∨ s.body = .municipal) ∧ s.appointedEmployee = true ∧ s.auxiliaryTasks = true

/-- FBiH čl. 1 and 3: the administrative bodies "Federacije …, kantona, grada i općina", so every value of `Body`; employees are those who do
the tasks of the list of čl. 6 (supplementary and auxiliary tasks). -/
def Situation.FederalLawEmployee (s : Situation) : Prop :=
  s.auxiliaryTasks = true

/-- ŽP čl. 69 st. 7, for the employees whom st. 1 obliges to pass the exam: the Government of the canton. -/
def cantonalRule : Norm Situation Prescriber where
  source :=
    { jurisdiction := .canton "Posavski", rank := .law
      act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Županiji Posavskoj"
      gazette := "Narodne novine Županije Posavske 9/13, 11/13, 2/14, 6/17"
      article := "čl. 69 st. 7" }
  enacted := 20131128
  scope s := s.CantonalEmployee ∧ s.supplementaryPost = true
  deontic := .duty fun _ c => c = .cantonalGovernment

/-- FBiH čl. 32 st. 6, for the employees of čl. 31 st. 1 and 2: the federal minister of justice. -/
def federalRule : Norm Situation Prescriber where
  source :=
    { jurisdiction := .fbih, rank := .law
      act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
      gazette := "Službene novine Federacije BiH 49/05, 103/21"
      article := "čl. 32 st. 6" }
  enacted := 20050816
  scope s := s.FederalLawEmployee ∧ s.supplementaryPost = true ∧ (s.schooling = .higher ∨ s.schooling = .secondary)
  deontic := .duty fun _ c => c = .federalMinisterOfJustice

/-- Every employee of Posavina bound to the exam, of secondary or higher schooling, is a case. -/
theorem conflict_at (s : Situation) (h : cantonalRule.scope s) (hs : s.schooling = .higher ∨ s.schooling = .secondary) :
    GenuineConflictAt cantonalRule federalRule s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1.2.2.2, h.2, hs⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonalRule, federalRule]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  have h1 : c = .cantonalGovernment := h1
  have h2 : c = .federalMinisterOfJustice := h2
  rw [h1] at h2
  cases h2

/-- An employee of secondary schooling in a cantonal ministry in Posavina, on a post with supplementary tasks of the basic activity. -/
def witness : Situation :=
  { body := .cantonal, inPosavina := true, appointedEmployee := true, auxiliaryTasks := true, supplementaryPost := true, schooling := .secondary }

/-- The witness must pass the exam under both laws (ŽP čl. 69 st. 1; FBiH čl. 31 st. 1 and 2). The one law has its content and manner regulated by
the Government of the canton, the other by the federal minister of justice. -/
theorem conflict : GenuineConflict cantonalRule federalRule :=
  ⟨witness, conflict_at witness (by simp [cantonalRule, Situation.CantonalEmployee, witness]) (Or.inr rfl)⟩

end BihLaw.Findings.Bih1377CrossCheck
