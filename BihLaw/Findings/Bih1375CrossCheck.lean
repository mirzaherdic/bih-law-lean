import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1375, cross-check (MH-1321)

Second formalization, written without reading `BihLaw.Findings.Bih1375` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1321 and the texts in `corpus/`.

**Scope of both laws.** The cantonal law (čl. 1, čl. 2 st. 1 and 3) governs a намјештеник assigned to a post in a body of the
Canton, a city or a municipality of the Canton who does 'допунске послове основне дјелатности и послове помоћне дјелатности'.
The federal law (čl. 1, 3 and 6) governs the namještenici of the bodies 'Federacije …, kantona, grada i općina' who do the
jobs of the same two kinds. An employee of a body in Tuzlanski kanton falls under both.

**The cantonal clause on the federal law.** Čl. 109 st. 2: with the entry into force of 7/17 'на подручју Кантона се престаје
примјењивати Закон о намјештеницима у органима државне службе у Федерацији Босне и Херцеговине (… број: 49/05)'. It is written
below as `overrides`. A canton's law cannot take a federal law out of force, and the framework lets such a clause work only
within one legal order (`unsettled_of_order_ne`): the pair stays unsettled. The federal law yields to no cantonal law; its
čl. 79 told the cantons to repeal theirs.

**The exam.** Both laws put the same employees under it, those on 'допунски послови основне дјелатности' (cantonal čl. 82 st. 1, federal
čl. 31 st. 1), and describe it in the same words (cantonal čl. 82 st. 2, federal čl. 31 st. 4): one exam, sat once. Federal čl. 31 st. 3
makes an exam before its commissions valid 'u svim organima državne službe na svim nivoima vlasti u Federaciji'.

* Cantonal čl. 82 st. 8: 'Садржај и начин полагања стручног испита намјештеника уређује се прописом који доноси министар правосуђа и
  управе Тузланског кантона'; čl. 83: 'пред кантоналном комисијом коју именује министар'.
* Federal čl. 32 st. 6: 'Sadržaj i način polaganja stručnog ispita … uređuje se propisom federalnog ministra pravde'; čl. 31 st. 2:
  employees 'više školske spreme iz organa državne službe na svim nivoima vlasti u Federaciji' and 'srednje školske spreme iz federalnih
  i kantonalnih organa' before a commission 'koju imenuje federalni ministar pravde'; those 'srednje školske spreme iz općinskih i gradskih
  organa' before one appointed by the head of the cantonal body competent for administration.

**Not a way out.** Sitting two exams honours neither text: each says before whom 'the' exam is taken and by whose regulation. Cantonal čl. 96
st. 2 keeps federal bylaws only until the canton's own, and does not touch the commission of čl. 83 (`komisija_dovoljna`).
-/

namespace BihLaw.Findings.Bih1375CrossCheck

open BihLaw

def tkIzvor (clan : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Закон о државној служби у Тузланском кантону"
    gazette := "Službene novine Tuzlanskog kantona 11/24 – prečišćeni tekst", article := clan }

def fbihIzvor (clan : String) : Source :=
  { jurisdiction := .fbih, rank := .law
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article := clan }

/-- Čl. 109 st. 2 of the cantonal law names the federal law on employees. -/
def tkIskljucuje (src : Source) : Prop :=
  src.act = "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine"

/-- Where the body belongs. -/
inductive Tijelo where
  | federalno
  | kantonalno (kanton : String)
  | gradsko (kanton : String)
  | opcinsko (kanton : String)
  deriving Repr, DecidableEq

/-- Čl. 2 st. 1 of the cantonal law: bodies 'Кантона, града и општина на подручју Кантона'. -/
def Tijelo.uTK : Tijelo → Prop
  | .federalno => False
  | .kantonalno k | .gradsko k | .opcinsko k => k = "Tuzlanski"

/-- Whose jobs: 'dopunski poslovi osnovne djelatnosti', 'poslovi pomoćne djelatnosti', or those of a civil servant. -/
inductive Poslovi where
  | dopunski
  | pomocni
  | osnovneDjelatnosti
  deriving Repr, DecidableEq

/-- School qualification: 'srednja' and 'viša školska sprema'. Employees have one of the two for the jobs that need the exam. -/
inductive Sprema where
  | srednja
  | visa
  deriving Repr, DecidableEq

/-- An employee who has to take the exam. -/
structure Slucaj where
  tijelo : Tijelo
  poslovi : Poslovi
  /-- 'у складу са законом распоређено на одређено радно мјесто у том органу' (cantonal čl. 2 st. 3) -/
  rasporedjen : Bool
  sprema : Sprema
  deriving Repr, DecidableEq

/-- Namještenik of the cantonal law: čl. 2 st. 1 and 3. -/
def Slucaj.tkNamjestenik (s : Slucaj) : Prop :=
  s.tijelo.uTK ∧ s.poslovi ≠ .osnovneDjelatnosti ∧ s.rasporedjen = true

/-- Namještenik of the federal law: čl. 1, 3 and 6 (every level of authority in the Federation). -/
def Slucaj.fbihNamjestenik (s : Slucaj) : Prop :=
  s.poslovi ≠ .osnovneDjelatnosti

/-- Who may regulate the exam or appoint its commission. The minister of justice and administration of the canton is also the head of the
cantonal body competent for administration. -/
inductive Organ where
  | federalniMinistarPravde
  | kantonalniMinistar (kanton : String)
  deriving Repr, DecidableEq

/-- How the exam is held: whose regulation sets its content and manner, and who appointed the commission. -/
structure Ispit where
  propis : Organ
  komisija : Organ
  deriving Repr, DecidableEq

/-- Federal čl. 31 st. 2: who appoints the commission. -/
def fbihKomisija : Tijelo → Sprema → Organ
  | .gradsko k, .srednja | .opcinsko k, .srednja => .kantonalniMinistar k
  | _, _ => .federalniMinistarPravde

/-- Čl. 82 st. 1: employees in posts with 'допунски послови основне дјелатности'. -/
def tkScope (s : Slucaj) : Prop :=
  s.tkNamjestenik ∧ s.poslovi = .dopunski

/-- Čl. 31 st. 1: employees in posts with 'dopunski poslovi osnovne djelatnosti'. -/
def fbihScope (s : Slucaj) : Prop :=
  s.fbihNamjestenik ∧ s.poslovi = .dopunski

/-- The cantonal law: the regulation and the commission are the cantonal minister's. -/
def tk : Norm Slucaj Ispit where
  source := tkIzvor "čl. 82 st. 8; čl. 83"
  scope := tkScope
  overrides := tkIskljucuje
  deontic := .duty fun _ c => c.propis = .kantonalniMinistar "Tuzlanski" ∧ c.komisija = .kantonalniMinistar "Tuzlanski"

/-- The federal law: the regulation is the federal minister's, the commission as čl. 31 st. 2 says. -/
def fbih : Norm Slucaj Ispit where
  source := fbihIzvor "čl. 32 st. 6; čl. 31 st. 2; čl. 1"
  scope := fbihScope
  deontic := .duty fun s c => c.propis = .federalniMinistarPravde ∧ c.komisija = fbihKomisija s.tijelo s.sprema

/-- The witness: an employee with secondary education, on supporting jobs in a cantonal body of Tuzlanski kanton. -/
def svjedok : Slucaj := ⟨.kantonalno "Tuzlanski", .dopunski, true, .srednja⟩

theorem tk_vazi : tkScope svjedok := by
  refine ⟨⟨rfl, by decide, rfl⟩, rfl⟩

theorem fbih_vazi : fbihScope svjedok := by
  refine ⟨?_, rfl⟩
  show Poslovi.dopunski ≠ Poslovi.osnovneDjelatnosti
  decide

/-- The witness must sit the exam before the cantonal minister's commission by the cantonal minister's regulation, and before the federal
minister's commission by the federal minister's regulation. No exam is both. -/
theorem conflict : GenuineConflict tk fbih :=
  ⟨svjedok, ⟨Norm.applies_of_no_exceptions rfl tk_vazi, Norm.applies_of_no_exceptions rfl fbih_vazi,
    fun _ h => by
      have h1 := h.1.1
      have h2 := h.2.1
      rw [h1] at h2
      cases h2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- In a cantonal body the commission alone collides, for either qualification and whoever regulates the content. -/
theorem komisija_dovoljna (sp : Sprema) (c : Ispit) :
    ¬ (c.komisija = .kantonalniMinistar "Tuzlanski" ∧ c.komisija = fbihKomisija (.kantonalno "Tuzlanski") sp) := by
  intro ⟨h1, h2⟩
  rw [h1] at h2
  cases sp <;> cases h2

/-- Control: for secondary education in a municipality of the canton both laws name the same appointer; only the regulation differs there. -/
theorem opcina_ista_komisija :
    fbihKomisija (.opcinsko "Tuzlanski") .srednja = .kantonalniMinistar "Tuzlanski" := rfl

end BihLaw.Findings.Bih1375CrossCheck
