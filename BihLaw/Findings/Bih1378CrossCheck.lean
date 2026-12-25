import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1378, cross-check (MH-1335)

Second formalization, written without reading `BihLaw.Findings.Bih1378` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1335 and the texts in
`corpus/canton-10/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-hercegbosanskoj-zupaniji/`
(Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/`
(Službene novine Federacije BiH 49/05, 103/21).

**The texts.**

* Cantonal čl. 94 st. 1: employees on posts with 'dopunski poslovi temeljne djelatnosti' "podliježu obvezi polaganja stručnog upravnog
  ispita"; st. 6: "Vlada Županije na prijedlog Ministarstva podzakonskim propisom utvrđuje način uvjete i program polaganja
  stručnog upravnog ispita za namještenike."; čl. 95 st. 1: "Namještenici više ili srednje školske spreme iz tijela državne
  službe Županije i namještenici više ili srednje školske spreme iz općinskih tijela državne službe stručni upravni ispit
  polažu pred povjerenstvom koje imenuje Županijski ministar pravosuđa i uprave."; st. 3: "Kandidati koji su položili stručni
  upravni ispit pred mjerodavnim tijelom u Bosni i Hercegovini oslobođeni su polaganja tog ispita."
* Federal čl. 31 st. 1: employees on posts with 'dopunski poslovi osnovne djelatnosti' must take the exam; st. 2: "Namještenici više
  školske spreme iz organa državne službe na svim nivoima vlasti u Federaciji i namještenici srednje školske spreme iz
  federalnih i kantonalnih organa državne službe stručni ispit polažu pred komisijom koju imenuje federalni ministar pravde, a
  namještenici srednje školske spreme iz općinskih i gradskih organa državne službe stručni ispit polažu pred komisijom koju
  imenuje rukovodilac kantonalnog organa uprave nadležnog za poslove uprave."; čl. 32 st. 6: "Sadržaj i način polaganja
  stručnog ispita namještenika iz člana 31. st. 1. i 2. ovog Zakona uređuje se propisom federalnog ministra pravde."

**Readings.**

* It is one exam, the condition for work on supplementary jobs. The conduct is taking it: who appointed the commission, and whose
  regulation sets the programme.
* The cantonal law is read as a permission: the exam before the cantonal commission, on the Government's programme, discharges the
  obligation. It is not the only way, since čl. 95 st. 3 frees whoever has passed before a competent body elsewhere in BiH. That
  paragraph is an exception here: such a person takes no cantonal exam.
* Federal čl. 31 st. 2 says before which commission the exam is taken: a duty. An exam before another commission is not the one it
  asks for, and st. 3 gives validity only to exams before the commissions of st. 2.
* For the secondary-school employees of municipal bodies the federal commission is appointed by the head of the cantonal body for
  administration. In Kanton 10 that is the cantonal minister of justice and administration, so there the commissions coincide
  and only the programme differs (`municipal_secondary`). The witness is an employee of a cantonal body, where both differ.
* Cantonal čl. 118 (the application of other regulations contrary to the law ends) is encoded as `overrides`; it has no effect on a federal law.
-/

namespace BihLaw.Findings.Bih1378CrossCheck

open BihLaw

inductive Body where
  | federalAdministration
  /-- bodies of Kanton 10 -/
  | cantonalAdministration
  /-- bodies of a municipality in Kanton 10 -/
  | municipalAdministration
  deriving DecidableEq, Repr

inductive Schooling where
  /-- 'viša školska sprema' -/
  | higher
  /-- 'srednja školska sprema' -/
  | secondary
  deriving DecidableEq, Repr

/-- An employee and the professional exam. -/
structure Situation where
  body : Body
  schooling : Schooling
  /-- the post is one with supplementary work of the basic activity, for which the exam is required -/
  supplementaryWork : Bool
  /-- a special law governs the status of municipal employees otherwise (cantonal čl. 1 st. 2) -/
  specialLawOtherwise : Bool
  /-- the employee has already passed the exam before a competent body in BiH -/
  alreadyPassed : Bool
  deriving DecidableEq, Repr

inductive Authority where
  | cantonalGovernment
  /-- the cantonal minister of justice and administration, who heads the cantonal body for administration -/
  | cantonalMinister
  | federalMinister
  deriving DecidableEq, Repr

/-- Taking the exam. -/
structure Exam where
  /-- who appointed the commission -/
  commissionBy : Authority
  /-- whose regulation sets the content and manner -/
  programmeBy : Authority
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22"
    article := "čl. 94 st. 1 i 6, čl. 95 st. 1" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21"
    article := "čl. 31 st. 1 i 2, čl. 32 st. 6" }

/-- Cantonal čl. 94 st. 1 and 6 and čl. 95 st. 1: employees of higher or secondary schooling in the cantonal and municipal bodies take
the exam before the commission of the cantonal minister, on the Government's programme; čl. 95 st. 3 frees those who have passed. -/
def cantonExam : Norm Situation Exam where
  source := cantonSrc
  enacted := 20140121
  scope s := s.supplementaryWork = true ∧
    (s.body = .cantonalAdministration ∨ (s.body = .municipalAdministration ∧ s.specialLawOtherwise = false))
  exceptions := [{ source := { cantonSrc with article := "čl. 95 st. 3" }, holds := fun s => s.alreadyPassed = true }]
  overrides src := src.act ≠ cantonSrc.act
  deontic := .permission fun _ c => c.commissionBy = .cantonalMinister ∧ c.programmeBy = .cantonalGovernment

/-- Whose commission federal čl. 31 st. 2 names. -/
def federalCommission (s : Situation) : Authority :=
  match s.schooling, s.body with
  | .secondary, .municipalAdministration => .cantonalMinister
  | _, _ => .federalMinister

/-- Federal čl. 31 st. 1 and 2 with čl. 32 st. 6: whoever still has to pass takes the exam before the commission of st. 2, on the content the federal
minister of justice prescribes. -/
def fbihExam : Norm Situation Exam where
  source := fbihSrc
  enacted := 20050816
  scope s := s.supplementaryWork = true ∧ s.alreadyPassed = false
  deontic := .duty fun s c => c.commissionBy = federalCommission s ∧ c.programmeBy = .federalMinister

/-- An employee of a cantonal ministry with secondary schooling, on supplementary work, has yet to pass the exam. -/
def ministryClerk : Situation :=
  { body := .cantonalAdministration, schooling := .secondary, supplementaryWork := true
    specialLawOtherwise := false, alreadyPassed := false }

/-- The cantonal law lets the clerk of a cantonal ministry discharge the obligation before the cantonal minister's commission on the
Government's programme; the federal law asks for the federal minister's commission and programme. -/
theorem conflict : GenuineConflict cantonExam fbihExam := by
  refine ⟨ministryClerk, ⟨⟨⟨rfl, Or.inl rfl⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
    ⟨.cantonalMinister, .cantonalGovernment⟩, ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonExam, fbihExam, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [cantonExam, List.mem_singleton] at he
    subst he
    simp [ministryClerk]
  · intro h; exact absurd h.1 (by decide)

/-- For a municipal employee with secondary schooling the commission is the same in both laws; the programme still differs. -/
theorem municipal_secondary (s : Situation) (hb : s.body = .municipalAdministration) (hs : s.schooling = .secondary) :
    federalCommission s = .cantonalMinister ∧
      ∀ c : Exam, c.programmeBy = .cantonalGovernment → c.programmeBy ≠ .federalMinister := by
  refine ⟨by simp [federalCommission, hb, hs], ?_⟩
  intro c h h'
  rw [h] at h'; cases h'

/-- Whoever has already passed before a competent body takes no cantonal exam: nothing collides. -/
theorem no_clash_after_passing (s : Situation) (h : s.alreadyPassed = true) : ¬ Collide cantonExam fbihExam s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.mpr rfl, h⟩

end BihLaw.Findings.Bih1378CrossCheck
