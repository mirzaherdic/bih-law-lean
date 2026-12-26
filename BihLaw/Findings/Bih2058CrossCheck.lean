import BihLaw.Defeasible

/-!
# BIH-2058, cross-check (MH-1821)

Second formalization, written without reading `BihLaw.Findings.Bih2058` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1821 and the text in `corpus/`.

**The rulebook**, čl. 45b st. 1 (inserted by 99/21, printed in Cyrillic): "Изузетно од одредби овог правилника,
специјализација из медицинске физике може се признати здравственом сараднику инжињеру физике … и електроинжињеру …, који
испуњава сљедеће услове: a) седам година радног искуства у здравственој установи на пословима медицинске физике и b) да је
квалифициран да обавља послове специјалисте медицинске физике, и то у сљедећим областима: радиодијагностике, радиотерапије и
нуклеарне медицине, у складу са Законом о радијацијској и нуклеарној сигурности …". St. 3 lists the proofs: neither training
nor an examination is among them. The exception is from the rulebook only; it cannot be one from the law.

*What recognition gives*: the rulebook calls the person whose specialisation is so recognised a "specijalista medicinske
fizike kojem je priznata specijalizacija" (čl. 43 st. 2 b, čl. 44 b), that is, the title.

**The law**, čl. 157 st. 1: "Nakon uspješno završenog specijalističkog, odnosno subspecijalističkog staža kandidat polaže
specijalistički odnosno subspecijalistički ispit pred ispitnom komisijom i stiče pravo na naziv specijaliste određene
specijalnosti". It covers associates (čl. 153 st. 1). Its only recognitions are of training done abroad (čl. 158 st. 1) and,
after that, of an examination passed abroad (st. 3), both exceptions below, and of postgraduate study towards a
subspecialisation (čl. 156), which is not in issue. So a specialist's title without training and examination has no basis in
the law. Čl. 240 keeps what health workers could do before the law; it is not about associates or titles.
-/

namespace BihLaw.Findings.Bih2058CrossCheck

open BihLaw

def pravilnik (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw
    act := "Pravilnik o specijalizacijama i subspecijalizacijama zdravstvenih radnika i zdravstvenih saradnika"
    gazette := "Službene novine Federacije BiH 75/20, 99/21, 53/26, 84/26"
    article }

def zakon (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o zdravstvenoj zaštiti"
    gazette := "Službene novine Federacije BiH 46/10, 75/13"
    article }

/-- A person asking for a decision that gives the standing of a specialist. -/
structure Situation where
  /-- the branch is 'medicinska fizika' -/
  medicalPhysics : Bool
  /-- a health associate, engineer of physics or electrical engineer, with VSS (VII) or the second Bologna cycle -/
  eligibleEngineer : Bool
  /-- years of work in a health institution on tasks of medical physics -/
  years : Nat
  /-- qualified under the state radiation-safety law for the tasks of a specialist in radiodiagnostics, radiotherapy and
  nuclear medicine -/
  qualified : Bool
  /-- the documented request of st. 2 and 3 -/
  documented : Bool
  /-- 'uspješno završen specijalistički staž' in the Federation -/
  trainingDone : Bool
  /-- 'specijalistički ispit pred ispitnom komisijom' passed -/
  examPassed : Bool
  /-- training done abroad whose programme does not differ in essentials (law čl. 158 st. 1) -/
  trainingAbroad : Bool
  /-- examination passed abroad that does not differ in essentials (law čl. 158 st. 3) -/
  examAbroad : Bool
  deriving DecidableEq, Repr

inductive Conduct where
  /-- the minister recognises the specialisation, and the person is a specialist -/
  | recognise
  | refuse
  deriving DecidableEq, Repr

/-- Čl. 45b st. 1 with st. 2 and 3. In force from 16. 12. 2021 (99/21). -/
def recognitionByWork : Norm Situation Conduct where
  source := pravilnik "čl. 45b st. 1"
  enacted := 20211216
  scope s := s.medicalPhysics = true ∧ s.eligibleEngineer = true ∧ 7 ≤ s.years ∧ s.qualified = true ∧
    s.documented = true
  deontic := .permission fun _ c => c = .recognise

/-- Čl. 158 st. 1 and 3: training done abroad and recognised, with the examination passed there or before the commission
in the Federation. -/
def recognitionFromAbroad : Exception Situation where
  source := zakon "čl. 158 st. 1 i 3"
  holds s := s.trainingAbroad = true ∧ (s.examAbroad = true ∨ s.examPassed = true)

/-- Čl. 157 st. 1: the standing of specialist, in any branch, only after the training and the examination. -/
def titleByExam : Norm Situation Conduct where
  source := zakon "čl. 157 st. 1"
  enacted := 20100810
  scope _ := True
  exceptions := [recognitionFromAbroad]
  deontic := .duty fun s c => c = .recognise → s.trainingDone = true ∧ s.examPassed = true

/-- An engineer of physics has worked for seven years in a hospital on tasks of medical physics and is qualified in all three
fields, but has done no specialist training and passed no specialist examination, here or abroad. -/
def witness : Situation := ⟨true, true, 7, true, true, false, false, false, false⟩

/-- The rulebook lets the minister recognise the specialisation of the engineer of `witness`; the law gives the title only
after training and examination. A bylaw against its law is not settled. -/
theorem conflict : GenuineConflict recognitionByWork titleByExam :=
  ⟨witness,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, by decide, rfl, rfl⟩,
      ⟨trivial, by
        intro e he hs
        cases he with
        | head => cases hs.1
        | tail _ h => cases h⟩,
      .recognise, rfl, fun hc => by have := (hc rfl).1; cases this⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- For one who has the training and the examination nothing collides. -/
theorem no_collision_after_exam {s : Situation} (ht : s.trainingDone = true) (he : s.examPassed = true) :
    ¬ Collide recognitionByWork titleByExam s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => ⟨ht, he⟩

end BihLaw.Findings.Bih2058CrossCheck
