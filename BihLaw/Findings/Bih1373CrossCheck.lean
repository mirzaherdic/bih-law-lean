import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1373, cross-check (MH-1335)

Second formalization, written without reading `BihLaw.Findings.Bih1373` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1335 and the texts in
`corpus/canton-10/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-hercegbosanskoj-zupaniji/`
(Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/`
(Službene novine Federacije BiH 49/05, 103/21).

**The texts.**

* Cantonal čl. 69 st. 3: "Lake povrede službene dužnosti su: … b) napuštanje posla tijekom radnog vremena bez odobrenja ili iz
  neopravdanih razloga"; čl. 70 st. 1: "… mogu se izreći …: a) za lake povrede službene dužnosti izriču se stegovne mjere:
  1) opomena; 2) javna pismena opomena; 3) novčana kazna do 10% od mjesečne plaće državnog službenika za period do tri
  mjeseca"; čl. 98: the provisions on disciplinary liability apply "shodno" to employees "ako ovim zakonom nije drukčije
  propisano", and čl. 79 to 97 have no other rule.
* Federal čl. 53 st. 2: "Lahke povrede službene dužnosti su: … 2) napuštanje posla u toku radnog vremena bez odobrenja, ili iz
  neopravdanih razloga"; čl. 54 st. 1 tač. 1: "za lahke povrede službene dužnosti izriču se disciplinske mjere: - opomena,
  - javna opomena".

**Persons.** Federal čl. 1, 3, 6 and 73; cantonal čl. 1 st. 1, 2 and 4, čl. 79, 81 and 112 (supplementary work only; a special law may
provide otherwise for municipalities and the other services).

**Readings.**

* The breach has two alternatives in the same words in both laws: leaving 'bez odobrenja' (a fact), or 'iz neopravdanih razloga'
  (which the disciplinary body judges). The second is a separate field, and the witness rests on the first alone, so the
  theorem needs no such judgment.
* The cantonal article permits the body to choose among three measures ('mogu se izreći'); the federal one closes the list for light
  breaches at two. A cut in pay is a penalty for severe breaches only in federal čl. 54 st. 1 tač. 2.
* Federal čl. 53 st. 3 takes the severe breaches from the Zakon o državnoj službi, whose čl. 55 st. 2 i) names 'kršenje pravila radne discipline'
  in general. Leaving work without approval is named as a light breach by čl. 53 st. 2 tač. 2 itself, the special rule.
* Federal čl. 52 lets other laws and cantonal regulations add breaches, not sanctions for the breaches of čl. 53.
* Cantonal čl. 118 (the application of other regulations contrary to the law ends) is encoded as `overrides`; it has no effect on a federal law.
-/

namespace BihLaw.Findings.Bih1373CrossCheck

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

/-- An employee has left work during working hours; the body has found a breach and pronounces a sanction. -/
structure Situation where
  body : Body
  work : Work
  /-- a special law governs the matter otherwise (cantonal čl. 1 st. 2, čl. 112; federal čl. 73) -/
  specialLawOtherwise : Bool
  /-- the employee left work during working hours -/
  leftWork : Bool
  /-- a superior had approved it -/
  approved : Bool
  /-- the disciplinary body has judged the reasons unjustified ('iz neopravdanih razloga') -/
  reasonsJudgedUnjustified : Bool
  /-- the breach is the employee's fault (cantonal čl. 69 st. 1) -/
  atFault : Bool
  /-- a sanction for this breach is being pronounced -/
  sanctioned : Bool
  deriving DecidableEq, Repr

inductive Sanction where
  | warning
  | publicWarning
  /-- a cut of `percent` of the monthly pay for `months` months -/
  | payCut (percent months : Nat)
  | dismissal
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22"
    article := "čl. 69 st. 3 tač. b, čl. 70 st. 1 tač. a, čl. 98" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21"
    article := "čl. 53 st. 2 tač. 2, čl. 54 st. 1 tač. 1" }

/-- Employees under the cantonal law: čl. 1 st. 1, 2 and 4, čl. 79, čl. 81 and čl. 112. -/
def cantonalEmployee (s : Situation) : Prop :=
  s.work = .supplementary ∧
    (s.body = .cantonalAdministration ∨
      ((s.body = .municipalAdministration ∨ s.body = .otherService) ∧ s.specialLawOtherwise = false))

/-- Employees under the federal law: čl. 1, 3, 6 and 73. -/
def federalEmployee (s : Situation) : Prop :=
  s.body = .otherService → s.specialLawOtherwise = false

/-- 'napuštanje posla … bez odobrenja ili iz neopravdanih razloga', the same in both laws. -/
def leaving (s : Situation) : Prop :=
  s.leftWork = true ∧ (s.approved = false ∨ s.reasonsJudgedUnjustified = true)

/-- Cantonal čl. 69 st. 3 b) with čl. 70 st. 1 a) and čl. 98: a warning, a public written warning or a cut in pay of up to 10 % for up to
three months may be pronounced. -/
def cantonMeasures : Norm Situation Sanction where
  source := cantonSrc
  enacted := 20140121
  scope s := cantonalEmployee s ∧ leaving s ∧ s.atFault = true ∧ s.sanctioned = true
  overrides src := src.act ≠ cantonSrc.act
  deontic := .permission fun _ c => match c with
    | .warning | .publicWarning => True
    | .payCut p m => p ≤ 10 ∧ m ≤ 3
    | .dismissal => False

/-- Federal čl. 53 st. 2 tač. 2 with čl. 54 st. 1 tač. 1: only a warning or a public warning. -/
def fbihMeasures : Norm Situation Sanction where
  source := fbihSrc
  enacted := 20050816
  scope s := federalEmployee s ∧ leaving s ∧ s.sanctioned = true
  deontic := .duty fun _ c => c = .warning ∨ c = .publicWarning

/-- An employee of a cantonal ministry, on supplementary work, left during working hours without approval. -/
def leftWithoutApproval : Situation :=
  { body := .cantonalAdministration, work := .supplementary, specialLawOtherwise := false
    leftWork := true, approved := false, reasonsJudgedUnjustified := false, atFault := true, sanctioned := true }

/-- For the employee of a cantonal ministry who left without approval the cantonal law allows a cut of 10 % of the pay for three months;
under the federal law only a warning or a public warning may be pronounced. -/
theorem conflict : GenuineConflict cantonMeasures fbihMeasures := by
  refine ⟨leftWithoutApproval, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inl rfl⟩, ⟨rfl, Or.inl rfl⟩, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨(fun h => by cases h), ⟨rfl, Or.inl rfl⟩, rfl⟩,
    .payCut 10 3, ⟨by decide, by decide⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonMeasures, fbihMeasures, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩
  intro h
  rcases h with h | h <;> cases h

/-- The two warnings are lawful under both laws: only the cut in pay collides. -/
theorem warnings_agree (s : Situation) (c : Sanction) (h : c = .warning ∨ c = .publicWarning) :
    (match cantonMeasures.deontic with | .permission p => p s c | .duty _ => False) ∧
      (match fbihMeasures.deontic with | .duty d => d s c | .permission _ => False) := by
  refine ⟨?_, h⟩
  rcases h with h | h <;> subst h <;> trivial

end BihLaw.Findings.Bih1373CrossCheck
