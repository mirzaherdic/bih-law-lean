import BihLaw.Defects

/-!
# BIH-2750 (rejected): entry as a trainee lawyer (FBiH Zakon o advokaturi čl. 77 st. 1)

Formalized in MH-2677 from the Parliament's text of the law as adopted (1/25; the gazette page was not read).

* Čl. 77 st. 1: 'Svojstvo advokatskog pripravnika može steći svaka osoba koja ispunjava uvjete propisane članom 6. ovog zakona, izuzev uvjeta iz člana 6. stav (1) tač. c), d), e) i l) ovog zakona, a koji je
  zaključio ugovor o radu na poslovima advokatski pripravnik s advokatom, advokatom iz zajedničke kancelarije ili advokatskim društvom.'
* Čl. 6 st. 1 tač. i: 'da nije u radnom odnosu u trenutku upisa u Imenik advokata'.
* Čl. 42 st. 1 tač. m: a lawyer's right ends 'ukoliko osnuje radni odnos izvan advokatske djelatnosti'; st. 6 applies this 'shodno' to associates and trainees.
* Čl. 79 tač. a: trainees are deleted from the register 'prestankom ugovora o radu'.
* Čl. 76 st. 4: 'Advokatskog pripravnika može primiti u radni odnos i obučavati samo advokat koji je upisan u Imenik advokata i koji obavlja advokatsku djelatnost duže od pet godina.' Čl. 83 st. 2: during
  the traineeship the trainee has 'pravo na plaću i ostala prava iz radnog odnosa'. Čl. 76 st. 2: whoever has already met the conditions for the bar exam cannot become a trainee.
* Zakon o radu čl. 4 st. 1: 'Stupanjem na rad radnika na osnovu zaključenog ugovora o radu zasniva se radni odnos.' Čl. 20a st. 1 (inserted by 89/18): 'Radni odnos zasniva se zaključivanjem ugovora
  o radu, a nakon provođenja procedure prijema propisane pravilnikom o radu poslodavca.' Čl. 24 st. 1 tač. d: the contract states the 'dan otpočinjanja rada'.

**The reading taken** (`live`): item i, carried over by čl. 77, means employment other than the contract čl. 77 itself asks for in the same sentence. The act has the trainee employed with a lawyer for the
whole time of the status and strikes them out when the contract ends; čl. 42 st. 1 tač. m with st. 6 shows which employment is incompatible: that outside the lawyer's profession. This is an inference:
no clause says it, and the list of exceptions leaves item i out.

**The words alone** (`live_if_founded_by_work`): even if item i means any employment, by Zakon o radu čl. 4 st. 1 a contract concluded before the first day of work has founded none yet, and čl. 77 asks
only that it is concluded.

**The reading not taken** (`dead_if_any_and_founded_by_contract`): any employment counts, and by čl. 20a st. 1 the contract alone founds it. Only then does nobody qualify.
-/

namespace BihLaw.Findings.Bih2750

open BihLaw

/-- When an employment relationship is founded: Zakon o radu čl. 4 st. 1 or čl. 20a st. 1. -/
inductive Founding where
  /-- 'Stupanjem na rad radnika na osnovu zaključenog ugovora o radu' (čl. 4 st. 1) -/
  | startOfWork
  /-- 'zaključivanjem ugovora o radu' (čl. 20a st. 1) -/
  | contract
  deriving Repr, DecidableEq

/-- Which employment čl. 6 st. 1 tač. i forbids when čl. 77 st. 1 carries it over. -/
inductive Barred where
  /-- every employment, as the words of item i alone say -/
  | anyEmployment
  /-- employment other than the contract čl. 77 st. 1 itself requires -/
  | otherEmployment
  deriving Repr, DecidableEq

/-- A person on the day of entry in the register of trainee lawyers. -/
structure Applicant where
  /-- čl. 6 st. 1 tač. a -/
  citizenBiH : Bool
  /-- tač. b, a foreign diploma recognised -/
  lawDegree : Bool
  /-- čl. 76 st. 2: has already met the conditions for taking the bar exam -/
  readyForBarExam : Bool
  /-- čl. 76 st. 4: the lawyer who takes the trainee on is entered and has practised for more than five years -/
  lawyerOverFiveYears : Bool
  /-- tač. g with čl. 7 st. 1 and 2: a final conviction for an offence listed there -/
  convictedUnworthy : Bool
  /-- tač. h: dismissed from the judiciary or civil service as a disciplinary measure in the last three years -/
  dismissedLastThreeYears : Bool
  /-- tač. j -/
  registeredBusiness : Bool
  /-- tač. k, outside a law firm -/
  publicCompanyOffice : Bool
  /-- tač. m: a restriction laid down by the Statute (not in the corpus) applies to the person -/
  statuteRestriction : Bool
  /-- a contract for this work with a lawyer, a lawyer of a joint office or a law firm is concluded -/
  contractConcluded : Bool
  /-- work under that contract has begun -/
  workBegun : Bool
  /-- employed under any other contract -/
  otherEmployment : Bool
  deriving Repr, DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o advokaturi Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 1/25", article }

/-- čl. 6 st. 1 tač. f. -/
def fit : OpenTerm Applicant :=
  { term := "da ima zdravstvenu i poslovnu sposobnost za obavljanje poslova advokature"
    source := src "čl. 6 st. 1 tač. f"
    decidedBy := "the bar association deciding on the entry, under court review (čl. 9)"
    why := "the law does not say what health the work requires" }

/-- čl. 6 st. 1 tač. g with čl. 7 st. 3. -/
def worthy : OpenTerm Applicant :=
  { term := "čija ranija djelatnost … ne garantira da će ona savjesno obavljati advokatsku djelatnost"
    source := src "čl. 7 st. 3"
    decidedBy := "the bar association deciding on the entry, under court review (čl. 9)"
    why := "all facts and circumstances are weighed; holds here when the earlier activity gives that guarantee" }

/-- The contract with the lawyer has founded an employment relationship. -/
def employedWithLawyer : Founding → Applicant → Prop
  | .startOfWork, s => s.contractConcluded = true ∧ s.workBegun = true
  | .contract, s => s.contractConcluded = true

/-- The employment item i forbids. -/
def barred (f : Founding) : Barred → Applicant → Prop
  | .anyEmployment, s => s.otherEmployment = true ∨ employedWithLawyer f s
  | .otherEmployment, s => s.otherEmployment = true

/-- čl. 77 st. 1: the conditions of čl. 6 st. 1 without tač. c), d), e) i l), with čl. 76 st. 2 and 4, joined ('a koji je zaključio') with a concluded contract. The conduct is
whether the person is entered. -/
def entry (f : Founding) (b : Barred) : Norm Applicant Bool :=
  { source := src "čl. 77 st. 1"
    scope := fun s =>
      s.citizenBiH = true ∧ s.lawDegree = true ∧ s.readyForBarExam = false ∧ s.lawyerOverFiveYears = true ∧
      fit.Holds s ∧ s.convictedUnworthy = false ∧ worthy.Holds s ∧ s.dismissedLastThreeYears = false ∧
      ¬ barred f b s ∧ s.registeredBusiness = false ∧ s.publicCompanyOffice = false ∧
      s.statuteRestriction = false ∧ s.contractConcluded = true
    deontic := .permission fun _ entered => entered = true }

/-- A fresh law graduate with a signed contract with a lawyer, whose work begins after the entry, and no other employment. -/
def witness : Applicant :=
  { citizenBiH := true, lawDegree := true, readyForBarExam := false, lawyerOverFiveYears := true,
    convictedUnworthy := false, dismissedLastThreeYears := false, registeredBusiness := false,
    publicCompanyOffice := false, statuteRestriction := false,
    contractConcluded := true, workBegun := false, otherEmployment := false }

/-- The same person, already at work with the lawyer. -/
def atWork : Applicant := { witness with workBegun := true }

/-- The rejection: the rule has cases, whichever article of the Zakon o radu says when employment is founded. The person already works for the lawyer and has no other employment. -/
theorem live (f : Founding) (h : Determined [fit, worthy] atWork) :
    ¬ DeadRule (entry f .otherEmployment) :=
  not_deadRule_of_scope (s := atWork)
    ⟨rfl, rfl, rfl, rfl, h fit (by simp), rfl, h worthy (by simp), rfl,
      by simp [barred, atWork, witness], rfl, rfl, rfl, rfl⟩

/-- Even if item i means any employment, the rule has a case by Zakon o radu čl. 4 st. 1: the contract is concluded and work has not begun. -/
theorem live_if_founded_by_work (h : Determined [fit, worthy] witness) :
    ¬ DeadRule (entry .startOfWork .anyEmployment) :=
  not_deadRule_of_scope (s := witness)
    ⟨rfl, rfl, rfl, rfl, h fit (by simp), rfl, h worthy (by simp), rfl,
      by simp [barred, employedWithLawyer, witness], rfl, rfl, rfl, rfl⟩

/-! ## The reading not taken -/

/-- If any employment counts and the contract alone founds it (čl. 20a st. 1), nobody meets the conditions. -/
theorem dead_if_any_and_founded_by_contract : DeadRule (entry .contract .anyEmployment) := by
  intro s ⟨_, _, _, _, _, _, _, _, hno, _, _, _, hc⟩
  exact hno (Or.inr hc)

end BihLaw.Findings.Bih2750
