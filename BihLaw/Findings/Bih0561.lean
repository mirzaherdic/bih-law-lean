import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0561: unqualified person on an educator's post in Županija Posavska: educators working with children must have higher education in preschool education (Okvirni zakon o predškolskom odgoju i obrazovanju u BiH čl. 54 st. 1) vs, after a repeated competition with no qualified applicant, a person who does not meet the conditions may be engaged as educator on an external contract for up to 90 days (Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj čl. 49 st. 1–2)

Formalized in MH-602.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 54 (title
'Prijelazni period za uspostavljanje stručnih standarda', in DIO DEVETI – PRIJELAZNE I ZAVRŠNE ODREDBE):
'(1) Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku
stručnu spremu u oblasti predškolskog odgoja. (2) Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom
školskom spremom mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju. (3) Prijelazni period za zaposlene s
neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti.' čl. 30: persons with
higher, 'viša' or secondary education of educational or medical orientation 'mogu učestvovati … u svojstvu asistenta
i volontera'. čl. 3 binds the cantons' education authorities and the registered institutions; čl. 51 (harmonisation
within six months); čl. 53 st. 2 (private institutions too).

Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj (Narodne novine Županije Posavske 8/08, 10/16, 11/22,
6/26; amending laws applied by hand, MH-528; 6/26 renamed the board in čl. 49 st. 1 and did not otherwise touch čl. 49),
čl. 49 st. 1: 'Ako se na raspisani i ponovljeni natječaj za odgojitelja ne javi osoba koja ispunjava uvjete iz članka
45. ovoga Zakona, sa osoba koja ne ispunjava uvjete može se sklopiti ugovor o vanjskoj suradnji uz suglasnost Upravnog
vijeća.' st. 2: 'S osobom iz stavka (2) ovoga članka zaključuje se ugovor o vanjskoj suradnji do popune radnog mjesta
osobom koja ispunjava propisane uvjete, a najdulje do 90 dana.' čl. 46 st. 1–2: educators need the qualification the
act prescribes, the professional exam and health fitness, and 'Odgojitelji … imaju visoku stručnu spremu'; čl. 92 st. 1
repeats framework čl. 54 st. 1 word for word.

Modelling choices.
* Two slips of čl. 49 are read over (mechanical, not this finding): 'uvjete iz članka 45.' is read as the educators'
  conditions of čl. 46 (čl. 45 is on supervision and sets no conditions), and 'osobom iz stavka (2)' in st. 2 as the
  person of st. 1. Whatever the conditions are, a person without higher education fails čl. 46 st. 2, so the witness
  is an 'osoba koja ne ispunjava uvjete' on any reading.
* Situation: a person engaged on an educator's post in a preschool institution of the canton, working with a group of
  children: whether he has higher education in preschool education, the facts of framework st. 2 and st. 3, and the
  conditions of ŽP čl. 49.
* Conduct: whether he works with the children as educator (`Bool`). A person engaged under čl. 49 is engaged 'za
  odgojitelja', on the contract that runs 'do popune radnog mjesta', so he fills the educator's post and is an
  'odgajatelj koji radi s djecom u odgojno-obrazovnom procesu' of framework st. 1 although he is not employed (the
  reading BIH-0347 was certified on). He is not an assistant or volunteer of framework čl. 30: he leads the group.
* Framework st. 2 is an `Exception` for every educator with more than 20 years of service (whatever his
  qualification: wider than the text, which narrows the framework norm).
* Framework st. 3 on two readings (`Reading`). `.transitional` (BIH-0347, BIH-0541): a period for staff in post with
  unsuitable qualifications when the act entered into force in 2007 (`inPostAtEntry`); ŽP čl. 92 st. 3 is that period
  for the canton. `.anyPeriod`: any period a cantonal law gives an **employee** ('zaposlene') with unsuitable
  qualifications to acquire them. On both readings the witness stays inside framework st. 1: čl. 49 engages him on an
  external contract, not in employment, and gives him no period to qualify (the contract ends when a qualified person
  fills the post, at the latest after 90 days). So the conflict holds on either reading (`conflict_anyReading`), unlike
  BIH-0347, where the RS law employed the person for two years to qualify.
* 'najdulje do 90 dana' is read as at most 90 days, the 90th included.
* Binding force: framework čl. 3, čl. 51, čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal
  law; whether the State could bind the cantons in preschool education is a constitutional question this module does
  not decide. No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0561

/-- A person engaged on an educator's post in a preschool institution of Županija Posavska, working with children. -/
structure Person where
  /-- He has higher education in preschool education ('visoku stručnu spremu u oblasti predškolskog odgoja'). -/
  preschoolHigherEd : Bool
  /-- More than 20 years of service as an educator (framework st. 2). -/
  over20Years : Bool
  /-- He was in post when the framework law entered into force (2007). -/
  inPostAtEntry : Bool
  /-- He is employed ('zaposlen'), not engaged on another contract. -/
  employed : Bool
  /-- A cantonal law gives him a period to acquire the required qualification. -/
  periodToQualify : Bool
  /-- Nobody meeting the conditions applied to the competition for an educator and to its repetition. -/
  noQualifiedApplicant : Bool
  /-- He meets the conditions the act sets for an educator. -/
  meetsConditions : Bool
  /-- The governing board consented to the contract. -/
  boardConsent : Bool
  /-- Days since the external contract began. -/
  contractDays : Nat
  deriving Repr

/-- The two readings of framework čl. 54 st. 3. -/
inductive Reading where
  /-- The transition to the 2007 standard: staff in post when the act entered into force. -/
  | transitional
  /-- Any period a cantonal law gives an employee with unsuitable qualifications to qualify. -/
  | anyPeriod
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Posavski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Županiji Posavskoj",
    gazette := "Narodne novine Županije Posavske 8/08, 10/16, 11/22, 6/26",
    article := article }

/-- Framework čl. 54 st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu
ostati u odgojno-obrazovnom procesu do odlaska u penziju.' -/
def longService : Exception Person :=
  { source := frameworkSource "čl. 54 st. 2"
    holds := fun p => p.over20Years = true }

/-- Framework čl. 54 st. 3: 'Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se zakonom koji
utvrde nadležne obrazovne vlasti.', on each reading. -/
def transitionalPeriod : Reading → Exception Person
  | .transitional =>
      { source := frameworkSource "čl. 54 st. 3", holds := fun p => p.inPostAtEntry = true }
  | .anyPeriod =>
      { source := frameworkSource "čl. 54 st. 3",
        holds := fun p => p.inPostAtEntry = true ∨ (p.employed = true ∧ p.periodToQualify = true) }

/-- Framework čl. 54 st. 1: 'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu
moraju imati visoku stručnu spremu u oblasti predškolskog odgoja.'

Conditions encoded: a person on an educator's post working with children, without higher education in preschool
education. Exceptions: st. 2, st. 3 on reading `r`. Compliant: he does not work with the children as educator. -/
def frameworkEducator (r : Reading) : Norm Person Bool :=
  { source := frameworkSource "čl. 54 st. 1"
    scope := fun p => p.preschoolHigherEd = false
    exceptions := [longService, transitionalPeriod r]
    deontic := .duty fun _ c => c = false }

/-- ŽP čl. 49 st. 1–2: 'Ako se na raspisani i ponovljeni natječaj za odgojitelja ne javi osoba koja ispunjava uvjete …,
sa osoba koja ne ispunjava uvjete može se sklopiti ugovor o vanjskoj suradnji uz suglasnost Upravnog vijeća.'; '…
do popune radnog mjesta osobom koja ispunjava propisane uvjete, a najdulje do 90 dana.'

Conditions encoded: nobody qualified applied to the competition and its repetition, the person does not meet the
conditions, the board consented, at most 90 days of the contract. Allowed: he works as educator. -/
def cantonEducator : Norm Person Bool :=
  ({ source := cantonSource "čl. 49 st. 1"
     applies := fun p => p.noQualifiedApplicant = true ∧ p.meetsConditions = false ∧ p.boardConsent = true ∧
       p.contractDays ≤ 90
     allows := fun _ c => c = true } : Permission Person Bool).toNorm

/-- Witness: in 2026 nobody qualified applies to a municipal kindergarten's competition for an educator, nor to its
repetition; with the governing board's consent the director engages on an external contract a person who finished a
gymnasium, has no higher education and never worked in a kindergarten, and on the 60th day of the contract she leads a
kindergarten group. -/
def witness : Person :=
  { preschoolHigherEd := false, over20Years := false, inPostAtEntry := false, employed := false,
    periodToQualify := false, noQualifiedApplicant := true, meetsConditions := false, boardConsent := true,
    contractDays := 60 }

theorem framework_applies (r : Reading) : (frameworkEducator r).applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkEducator, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · simp [longService, witness]
  · cases r <;> simp [transitionalPeriod, witness]

/-- On every reading of framework st. 3 both norms govern the witness: the cantonal law allows her engagement as
educator, the framework requires an educator working with children to have higher education in preschool education,
and neither st. 2 nor st. 3 reaches a person engaged in 2026 on an external contract with no period to qualify.
Different legal orders and no deferring clause: genuine. -/
theorem conflict_anyReading (r : Reading) : GenuineConflict (frameworkEducator r) cantonEducator :=
  ⟨witness, ⟨framework_applies r, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by cases r <;> decide) (fun h => h) (fun h => h)⟩

/-- The conflict on the transitional reading, the one BIH-0347 and BIH-0541 were certified on. -/
theorem conflict : GenuineConflict (frameworkEducator .transitional) cantonEducator :=
  conflict_anyReading .transitional

/-- Control: a person with higher education in preschool education who fails another condition (no professional exam)
is outside framework st. 1, so nothing collides. -/
theorem no_collision_preschoolGraduate (r : Reading) :
    ¬ Collide (frameworkEducator r) cantonEducator { witness with preschoolHigherEd := true } := by
  intro ⟨⟨h, _⟩, _⟩
  exact Bool.noConfusion h

/-- Control: on the broad reading, an employee whom a cantonal law gives a period to qualify falls under st. 3. -/
theorem no_collision_employedWithPeriod :
    ¬ Collide (frameworkEducator .anyPeriod) cantonEducator
      { witness with employed := true, periodToQualify := true } :=
  not_collide_of_defeated_left ⟨transitionalPeriod .anyPeriod, by simp [frameworkEducator], Or.inr ⟨rfl, rfl⟩⟩

end BihLaw.Findings.Bih0561
