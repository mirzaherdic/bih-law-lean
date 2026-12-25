import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1384, cross-check (MH-1335)

Second formalization, written without reading `BihLaw.Findings.Bih1384` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1335 and the texts in
`corpus/canton-10/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-hercegbosanskoj-zupaniji/`
(Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/`
(Službene novine Federacije BiH 49/05, 103/21).

**The texts.**

* Cantonal čl. 66 st. 1: "Državnom službeniku prestaje radni odnos u tijelu državne službe u sljedećim slučajevima: … b) kada navrši 65
  godina života bez obzira na godine mirovinskog staža, odnosno kada navrši 40 godina mirovinskog staža bez obzira na godine
  života- na dan dostave pravomoćnog rješenja o prestanku radnog odnosa zbog ispunjenja navedenih uvjeta"; čl. 98 applies the
  provisions on 'prestanak radnog odnosa' "shodno … i na namještenike", "ako ovim zakonom nije drukčije propisano". The part on
  employees ends employment after a bad trial period (čl. 92) or a failed exam (čl. 94); it has nothing on age.
* Federal čl. 70 st. 1: "Namješteniku prestaje radni odnos u organu državne službe u sljedećim slučajevima i to: … 4) kada navrši 65
  godina života i najmanje 15 godina staža osiguranja, odnosno najmanje 20 godina penzijskog staža ili kada navrši 40 godina
  staža osiguranja bez obzira na godine života" (as 103/21 worded it).

**Readings.**

* Federal čl. 70 is a closed list ('u sljedećim slučajevima i to'), read with the act's other cases (čl. 28, čl. 32 st. 3, čl. 39 st. 3): where
  none is met, the employment does not end and the head of the body may not issue the rješenje of čl. 71. Labour law applies only
  to what the act does not regulate (čl. 2), and it too asks for 15 years of insurance at 65 (Zakon o radu čl. 94 st. 1 c).
* 'odnosno' in tač. 4 is an alternative: 15 years of insurance or 20 years of pensionable service, as in čl. 40 of the Zakon o penzijskom i
  invalidskom osiguranju, which has the same words. The witness has neither, so the finding does not depend on it.
* The conduct is whether the employment is ended. Cantonal čl. 66 'prestaje' is a duty of the head to end it by a rješenje (čl. 67).
* Pensionable service ('mirovinski staž', 'penzijski staž') is insurance service plus special service (Zakon o penzijskom i invalidskom osiguranju
  čl. 2 d), čl. 22), so it is kept as insurance service and special service.
* Cantonal čl. 118 (the application of other regulations contrary to the law ends) is encoded as `overrides`; it has no effect on a federal law.
-/

namespace BihLaw.Findings.Bih1384CrossCheck

open BihLaw

/-- Where the employee works. -/
inductive Body where
  | federalAdministration
  | cantonalAdministration
  /-- bodies of a municipality in Kanton 10 -/
  | municipalAdministration
  /-- the services of cantonal čl. 112 and federal čl. 73 in Kanton 10 -/
  | otherService
  deriving DecidableEq, Repr

inductive Work where
  | supplementary
  | auxiliary
  deriving DecidableEq, Repr

structure Situation where
  body : Body
  work : Work
  /-- a special law governs the matter otherwise (cantonal čl. 1 st. 2, čl. 112; federal čl. 73) -/
  specialLawOtherwise : Bool
  /-- completed years of age -/
  age : Nat
  /-- completed years of insurance ('staž osiguranja') -/
  insuranceYears : Nat
  /-- completed years of special service ('poseban staž') -/
  specialServiceYears : Nat
  /-- a case other than age and service in which the federal act ends the employment (čl. 70 st. 1 tač. 1 to 3 and 5 to 12, čl. 28, čl. 32
  st. 3, čl. 39 st. 3) -/
  otherFederalCase : Bool
  deriving DecidableEq, Repr

/-- 'penzijski (mirovinski) staž' -/
def Situation.pensionYears (s : Situation) : Nat := s.insuranceYears + s.specialServiceYears

inductive Conduct where
  | endsEmployment
  | keepsEmployment
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22"
    article := "čl. 66 st. 1 tač. b, čl. 98" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21"
    article := "čl. 70 st. 1 tač. 4" }

/-- Employees under the cantonal law: čl. 1 st. 1, 2 and 4, čl. 79, čl. 81 and čl. 112. -/
def cantonalEmployee (s : Situation) : Prop :=
  s.work = .supplementary ∧
    (s.body = .cantonalAdministration ∨
      ((s.body = .municipalAdministration ∨ s.body = .otherService) ∧ s.specialLawOtherwise = false))

/-- Employees under the federal law: čl. 1, 3, 6 and 73. -/
def federalEmployee (s : Situation) : Prop :=
  s.body = .otherService → s.specialLawOtherwise = false

/-- Federal čl. 70 st. 1 tač. 4. -/
def federalAgeCase (s : Situation) : Prop :=
  (65 ≤ s.age ∧ (15 ≤ s.insuranceYears ∨ 20 ≤ s.pensionYears)) ∨ 40 ≤ s.insuranceYears

/-- Cantonal čl. 66 st. 1 b) with čl. 98: at 65 whatever the service, or with 40 years of service whatever the age, the employment ends. -/
def cantonEnd : Norm Situation Conduct where
  source := cantonSrc
  enacted := 20140121
  scope s := cantonalEmployee s ∧ (65 ≤ s.age ∨ 40 ≤ s.pensionYears)
  overrides src := src.act ≠ cantonSrc.act
  deontic := .duty fun _ c => c = .endsEmployment

/-- Federal čl. 70 st. 1: outside the cases it lists the employment does not end. `enacted` is left out: the day 103/21 entered into force is
not recorded with the text, and no date orders norms of two legal orders. -/
def fbihNoEnd : Norm Situation Conduct where
  source := fbihSrc
  scope s := federalEmployee s ∧ ¬ federalAgeCase s ∧ s.otherFederalCase = false
  deontic := .duty fun _ c => c = .keepsEmployment

/-- An employee of a cantonal ministry, on supplementary work, turns 65 with 10 years of insurance and no special service. -/
def shortService : Situation :=
  { body := .cantonalAdministration, work := .supplementary, specialLawOtherwise := false
    age := 65, insuranceYears := 10, specialServiceYears := 0, otherFederalCase := false }

/-- At 65 with 10 years of insurance the cantonal law ends the employment and the federal law does not. -/
theorem conflict : GenuineConflict cantonEnd fbihNoEnd := by
  refine ⟨shortService, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inl rfl⟩, Or.inl (by decide)⟩,
    Norm.applies_of_no_exceptions rfl ⟨(fun h => by cases h), ?_, rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonEnd, fbihNoEnd, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩
  · simp [federalAgeCase, shortService, Situation.pensionYears]
  · intro c ⟨h1, h2⟩
    have h : Conduct.endsEmployment = .keepsEmployment := h1.symm.trans h2
    cases h

/-- With 15 years of insurance at 65 both laws end the employment: nothing collides. -/
theorem no_clash_with_service (s : Situation) (ha : 65 ≤ s.age) (hi : 15 ≤ s.insuranceYears) :
    ¬ Collide cantonEnd fbihNoEnd s :=
  fun ⟨_, ⟨⟨_, h, _⟩, _⟩, _⟩ => h (Or.inl ⟨ha, Or.inl hi⟩)

end BihLaw.Findings.Bih1384CrossCheck
