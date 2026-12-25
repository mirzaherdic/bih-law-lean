import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1368, cross-check (MH-1335)

Second formalization, written without reading `BihLaw.Findings.Bih1368` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1335 and the texts in
`corpus/canton-10/zakon-o-drzavnim-sluzbenicima-i-namjestenicima-u-tijelima-drzavne-sluzbe-u-hercegbosanskoj-zupaniji/`
(Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22) and
`corpus/fbih/zakon-o-namjestenicima-u-organima-drzavne-sluzbe-u-federaciji-bosne-i-hercegovine/`
(Službene novine Federacije BiH 49/05, 103/21).

**The texts.**

* Cantonal čl. 69 st. 4: "Teške povrede službene dužnosti su: … h) neopravdan izostanak s posla dva dana uzastopno ili tri dana
  tijekom jednog mjeseca"; čl. 70 st. 1: "… mogu se izreći stegovne mjere i stegovne kazne, i to: … b) za teške povrede
  službene dužnosti izriču se stegovne kazne: 1) suspenzija prava sudjelovanja na internom oglasu i javnom natječaju …
  2) novčana kazna do 30% od mjesečne plaće … za period do šest mjeseci; 3) vraćanje na nižu kategoriju …
  4) prestanak radnog odnosa u državnoj službi."
* Cantonal čl. 98 applies the provisions on civil servants' disciplinary liability ("stegovnu odgovornost") "shodno … i na
  namještenike u tijelima državne službe, ako ovim zakonom nije drukčije propisano"; the part on employees (čl. 79 to 97)
  has no disciplinary rule of its own.
* Federal čl. 53 st. 2: "Lahke povrede službene dužnosti su: … 4) neopravdan izostanak sa posla dva dana uzastopno ili tri dana
  tokom jednog mjeseca"; čl. 54 st. 1 tač. 1: "za lahke povrede službene dužnosti izriču se disciplinske mjere: - opomena,
  - javna opomena".

**Persons.** Federal čl. 1, 3 and 6: employees of the bodies of the Federation, cantons, cities and municipalities who do
supplementary or auxiliary work. Cantonal čl. 1 st. 1, 2 and 4 and čl. 79: employees of the bodies of the canton and of its
municipalities (these unless a special law says otherwise) who do supplementary work, for which the professional exam is
required; auxiliary workers are under labour law (čl. 81). The services of čl. 112 (cantonal) and čl. 73 (federal) are covered by
corresponding application, again unless a special law says otherwise.

**Readings.**

* Both articles speak of the sanction pronounced on an employee found liable. Neither obliges the body to pronounce one
  ('mogu se izreći'), so the situation type has the finding of liability and the decision to sanction as conditions of both
  norms, and the conduct is the sanction pronounced.
* 'Neopravdan izostanak' stands in both articles in the same words. It is counted here in days; in the witness the employee had no
  leave and gave no reason, so there is no excuse to weigh.
* Federal čl. 53 st. 3 takes the severe breaches from the Zakon o državnoj službi, whose čl. 55 st. 2 h) names 'neopravdan izostanak s
  posla' without a number of days. For the absence that čl. 53 st. 2 tač. 4 names by its length, tač. 4 is the special rule of the
  same act: `light_over_severe` proves it settled. On the other reading (both classes open to the body for the same two days)
  tač. 4 would have no effect.
* Federal čl. 52 lets another law or a cantonal regulation add breaches. It does not let them move a breach that čl. 53 classes as
  light, and čl. 54 fixes the sanctions for the breaches of čl. 53.
* Cantonal čl. 118 ends in the canton the application of 'drugi propisi koji su u suprotnosti s odredbama ovog Zakona'. A
  cantonal law cannot end the application of a federal one; the clause is encoded (`overrides`) and has effect only within the
  cantonal order. Federal čl. 79 orders the reverse: the cantons were to repeal their own laws on employees.
-/

namespace BihLaw.Findings.Bih1368CrossCheck

open BihLaw

/-- Where the employee works. -/
inductive Body where
  | federalAdministration
  /-- 'tijela državne službe Hercegbosanske županije' -/
  | cantonalAdministration
  /-- bodies of a municipality in Kanton 10 -/
  | municipalAdministration
  /-- the services of cantonal čl. 112 and federal čl. 73 (legislature, courts, prosecution, …) in Kanton 10 -/
  | otherService
  deriving DecidableEq, Repr

inductive Work where
  /-- 'dopunski poslovi temeljne (osnovne) djelatnosti' -/
  | supplementary
  /-- 'poslovi pomoćne djelatnosti' -/
  | auxiliary
  deriving DecidableEq, Repr

/-- An employee absent from work without excuse. -/
structure Situation where
  body : Body
  work : Work
  /-- a special law governs the matter otherwise (cantonal čl. 1 st. 2, čl. 112; federal čl. 73) -/
  specialLawOtherwise : Bool
  /-- days of unexcused absence in a row -/
  daysInRow : Nat
  /-- days of unexcused absence in one month -/
  daysInMonth : Nat
  /-- the breach is the employee's fault (cantonal čl. 69 st. 1) -/
  atFault : Bool
  /-- the employee has been found liable and a sanction is being pronounced -/
  sanctioned : Bool
  deriving DecidableEq, Repr

/-- The sanction pronounced: those of cantonal čl. 70 st. 1 and federal čl. 54 st. 1. -/
inductive Sanction where
  | warning
  | publicWarning
  /-- a cut of `percent` of the monthly pay for `months` months -/
  | payCut (percent months : Nat)
  | suspensionFromCompetitions
  /-- federal law only: no pay rises for up to two years -/
  | suspensionOfPayRise
  | lowerCategory
  | dismissal
  deriving DecidableEq, Repr

def cantonSrc : Source :=
  { jurisdiction := .canton "10", rank := .law
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji"
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22"
    article := "čl. 69 st. 4 tač. h, čl. 70 st. 1 tač. b, čl. 98" }

def fbihSrc : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21"
    article := "čl. 53 st. 2 tač. 4, čl. 54 st. 1 tač. 1" }

/-- Employees under the cantonal law: čl. 1 st. 1, 2 and 4, čl. 79, čl. 81 and čl. 112. -/
def cantonalEmployee (s : Situation) : Prop :=
  s.work = .supplementary ∧
    (s.body = .cantonalAdministration ∨
      ((s.body = .municipalAdministration ∨ s.body = .otherService) ∧ s.specialLawOtherwise = false))

/-- Employees under the federal law: čl. 1, 3, 6 and 73. -/
def federalEmployee (s : Situation) : Prop :=
  s.body = .otherService → s.specialLawOtherwise = false

/-- 'dva dana uzastopno ili tri dana tijekom (tokom) jednog mjeseca', the same in both laws. -/
def absence (s : Situation) : Prop := 2 ≤ s.daysInRow ∨ 3 ≤ s.daysInMonth

/-- Cantonal čl. 69 st. 4 h) with čl. 70 st. 1 b) and čl. 98: the absence is a severe breach, for which the disciplinary penalties of
point b) are pronounced. -/
def cantonSevere : Norm Situation Sanction where
  source := cantonSrc
  enacted := 20140121
  scope s := cantonalEmployee s ∧ absence s ∧ s.atFault = true ∧ s.sanctioned = true
  overrides src := src.act ≠ cantonSrc.act
  deontic := .duty fun _ c => match c with
    | .suspensionFromCompetitions | .lowerCategory | .dismissal => True
    | .payCut p m => p ≤ 30 ∧ m ≤ 6
    | _ => False

/-- Federal čl. 53 st. 2 tač. 4 with čl. 54 st. 1 tač. 1: the same absence is a light breach, for which a warning or a public warning is
pronounced. -/
def fbihLight : Norm Situation Sanction where
  source := fbihSrc
  enacted := 20050816
  scope s := federalEmployee s ∧ absence s ∧ s.sanctioned = true
  deontic := .duty fun _ c => c = .warning ∨ c = .publicWarning

/-- An employee of a cantonal ministry, on supplementary work, stayed away from work two days in a row, without leave and without
giving any reason; a sanction is being pronounced. -/
def twoDays : Situation :=
  { body := .cantonalAdministration, work := .supplementary, specialLawOtherwise := false
    daysInRow := 2, daysInMonth := 2, atFault := true, sanctioned := true }

/-- For the two days' absence of an employee of a cantonal ministry the cantonal law has a penalty for a severe breach pronounced (up to
dismissal), the federal law only a warning or a public warning: no sanction is lawful under both. The laws are of two legal
orders and the federal one gives no way. -/
theorem conflict : GenuineConflict cantonSevere fbihLight := by
  refine ⟨twoDays, ⟨Norm.applies_of_no_exceptions rfl ⟨⟨rfl, Or.inl rfl⟩, Or.inl (by decide), rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨(fun h => by cases h), Or.inl (by decide), rfl⟩, ?_⟩,
    unsettled_of_order_ne (by simp [cantonSevere, fbihLight, cantonSrc, fbihSrc]) (fun h => h) (fun h => h)⟩
  intro c ⟨h1, h2⟩
  rcases h2 with h | h <;> subst h <;> exact h1

/-- Federal čl. 53 st. 3 with čl. 54 st. 1 tač. 2: the severe breaches of the Zakon o državnoj službi, here its čl. 55 st. 2 h), 'neopravdan
izostanak s posla', of whatever length. -/
def fbihSevere : Norm Situation Sanction where
  source := { fbihSrc with article := "čl. 53 st. 3, čl. 54 st. 1 tač. 2" }
  enacted := 20050816
  scope s := federalEmployee s ∧ (1 ≤ s.daysInRow ∨ 1 ≤ s.daysInMonth) ∧ s.sanctioned = true
  deontic := .duty fun _ c => match c with
    | .payCut p m => p ≤ 40 ∧ m ≤ 6
    | .suspensionOfPayRise | .dismissal => True
    | _ => False

/-- Within the federal act the light breach named by its length prevails over the general severe one, as the special rule. -/
theorem light_over_severe : Settled fbihLight fbihSevere := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨h1, h2, h3⟩
    refine ⟨h1, ?_, h3⟩
    rcases h2 with h | h
    · exact Or.inl (Nat.le_trans (by decide) h)
    · exact Or.inr (Nat.le_trans (by decide) h)
  · refine ⟨{ twoDays with daysInRow := 1, daysInMonth := 1 }, ⟨(fun h => by cases h), Or.inl (by decide), rfl⟩, ?_⟩
    intro ⟨_, h, _⟩
    rcases h with h | h <;> exact absurd h (by decide)

/-- Workers on auxiliary jobs are not employees under the cantonal law (čl. 81): nothing collides for them. -/
theorem no_clash_auxiliary (s : Situation) (h : s.work = .auxiliary) : ¬ Collide cantonSevere fbihLight s := by
  intro ⟨⟨⟨⟨hw, _⟩, _⟩, _⟩, _⟩
  rw [h] at hw; cases hw

end BihLaw.Findings.Bih1368CrossCheck
