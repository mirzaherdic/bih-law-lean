import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0347: educators without a preschool qualification in Republika Srpska: educators working with children must have higher education in preschool education (Okvirni zakon o predškolskom odgoju i obrazovanju u BiH čl. 54 st. 1) vs, where no qualified educator applies, a person qualified as a stručni saradnik or a class teacher may be employed as educator for up to two years (RS Zakon o predškolskom vaspitanju i obrazovanju čl. 66 st. 4, 6)

Formalized in MH-527.

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 54 (title
'Prijelazni period za uspostavljanje stručnih standarda', in DIO DEVETI – PRIJELAZNE I ZAVRŠNE ODREDBE):
'(1) Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku
stručnu spremu u oblasti predškolskog odgoja. (2) Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom
školskom spremom mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju. (3) Prijelazni period za zaposlene s
neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti.' čl. 3 binds the RS
education authorities and the registered institutions; čl. 53 st. 2 extends the act to private institutions; čl. 55:
in force the day after publication.

Zakon o predškolskom vaspitanju i obrazovanju (Službeni glasnik Republike Srpske 100/25, 59/26; 59/26 applied by hand,
it did not touch čl. 66 st. 4, 6), čl. 66 st. 4: 'U slučajevima kada se na javni konkurs za prijem vaspitača, u javnoj
ili privatnoj predškolskoj ustanovi, ne prijavi lice koje ispunjava uslove iz člana 53. stav 1. ovog zakona, direktor
raspisuje novi javni konkurs putem kojeg se može na određeno vrijeme primiti lice koje ispunjava uslove za rad na
radnom mjestu stručnog saradnika ili nastavnika razredne nastave pod uslovom da u roku od dvije godine od dana
zasnivanja radnog odnosa stekne zvanje iz člana 53. ovog zakona.' st. 6: if he does not acquire it within two years
'prestaje mu radni odnos'. čl. 53 st. 1 tač. 1: an educator needs 'završen prvi ciklus studija na studijskom programu
predškolskog vaspitanja i obrazovanja ili programu za obrazovanje vaspitača'. čl. 49 st. 1: 'Vaspitno-obrazovni rad u
jasličkim, odnosno vrtićkim grupama obavljaju vaspitači.'

Modelling choices.
* Situation: a person employed, or to be employed, on an educator's post in a preschool institution in Republika
  Srpska, working with a group of children: whether he has higher education in preschool education, the facts of
  framework st. 2 and st. 3, and the conditions of RS čl. 66 st. 4 and st. 6.
* Conduct: whether he is employed on the educator's post and works with the children (`Bool`). A person employed under
  RS st. 4 does the educator's work in a group (čl. 49 st. 1), with a qualified educator's support (st. 7), so he is
  an 'odgajatelj koji radi s djecom u odgojno-obrazovnom procesu' of framework st. 1.
* Framework st. 2 is an `Exception` for every educator with more than 20 years of service (whatever his
  qualification: wider than the text, which narrows the framework norm).
* **The reading of framework st. 3 decides it** (`Reading`). Read as the transition to the 2007 standard, st. 3 leaves
  to the entities' laws a transitional period for staff in post with unsuitable qualifications when the act entered
  into force (`inPostAtEntry`); that is the reading this module takes (`.transitional`): st. 3 sits in the
  transitional part under the title 'Prijelazni period za uspostavljanje stručnih standarda', after st. 1 'Stupanjem na
  snagu ovog zakona' and st. 2 on educators who 'mogu ostati', and a 'prijelazni period' is the passage from the old
  rule to the new. RS čl. 66 st. 4, enacted in 2025, is no such period: it is a standing rule for new hires, in GLAVA VI
  (employment), not in the RS law's transitional provisions. Read broadly (`.anyPeriod`), st. 3 lets the entity law set
  a period to qualify for any employee with unsuitable qualifications, and RS st. 4 with st. 6 (two years) is such a
  period: then the framework norm does not govern the witness and there is no collision (`no_collision_anyPeriod`).
* Binding force: framework čl. 3, čl. 51 (harmonisation within six months), čl. 1 st. 2. Whether the State could bind
  the entities in preschool education is a constitutional question this module does not decide; no clause of either act
  orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0347

/-- A person on an educator's post in a preschool institution in Republika Srpska, working with a group of children. -/
structure Person where
  /-- He has higher education in preschool education ('visoku stručnu spremu u oblasti predškolskog odgoja'). -/
  preschoolHigherEd : Bool
  /-- More than 20 years of service as an educator (framework st. 2). -/
  over20Years : Bool
  /-- He was employed when the framework law entered into force (2007). -/
  inPostAtEntry : Bool
  /-- Nobody meeting RS čl. 53 st. 1 applied to the public competition for an educator. -/
  noQualifiedApplicant : Bool
  /-- He was hired through the new public competition the director then announced. -/
  repeatedCompetition : Bool
  /-- He meets the conditions for a stručni saradnik's or a class teacher's post. -/
  saradnikOrClassTeacher : Bool
  /-- Months since his employment began. -/
  monthsEmployed : Nat
  deriving Repr

/-- The two readings of framework čl. 54 st. 3. -/
inductive Reading where
  /-- The transition to the 2007 standard: staff in post when the act entered into force. -/
  | transitional
  /-- Any period the entity law sets for an employee with unsuitable qualifications to qualify. -/
  | anyPeriod
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def rsSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law,
    act := "Zakon o predškolskom vaspitanju i obrazovanju",
    gazette := "Službeni glasnik Republike Srpske 100/25, 59/26",
    article := article }

/-- The conditions of RS čl. 66 st. 4 within the two years of st. 6. -/
def Person.rsFixedTerm (p : Person) : Prop :=
  p.noQualifiedApplicant = true ∧ p.repeatedCompetition = true ∧ p.saradnikOrClassTeacher = true ∧
    p.monthsEmployed < 24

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
      { source := frameworkSource "čl. 54 st. 3", holds := fun p => p.inPostAtEntry = true ∨ p.rsFixedTerm }

/-- Framework čl. 54 st. 1: 'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu
moraju imati visoku stručnu spremu u oblasti predškolskog odgoja.'

Conditions encoded: a person on an educator's post working with children, without higher education in preschool
education. Exceptions: st. 2, st. 3 on reading `r`. Compliant: he does not work with the children as educator. -/
def frameworkEducator (r : Reading) : Norm Person Bool :=
  { source := frameworkSource "čl. 54 st. 1"
    scope := fun p => p.preschoolHigherEd = false
    exceptions := [longService, transitionalPeriod r]
    deontic := .duty fun _ c => c = false }

/-- RS čl. 66 st. 4 and st. 6: '… direktor raspisuje novi javni konkurs putem kojeg se može na određeno vrijeme primiti
lice koje ispunjava uslove za rad na radnom mjestu stručnog saradnika ili nastavnika razredne nastave pod uslovom da u
roku od dvije godine od dana zasnivanja radnog odnosa stekne zvanje iz člana 53. ovog zakona.'

Conditions encoded: nobody qualified applied, the new competition, the stručni saradnik's or class teacher's
qualifications, and less than two years since employment began (st. 6). Allowed: fixed-term employment on the
educator's post. -/
def rsEducator : Norm Person Bool :=
  ({ source := rsSource "čl. 66 st. 4"
     applies := fun p => p.rsFixedTerm
     allows := fun _ c => c = true } : Permission Person Bool).toNorm

/-- Witness: in 2026 nobody qualified applies to a municipal kindergarten's competition for an educator; in the new
competition the director employs on a fixed term a class teacher (a first-cycle degree in class teaching), who has
never worked in a preschool institution, and three months later she works with a kindergarten group. -/
def witness : Person :=
  { preschoolHigherEd := false, over20Years := false, inPostAtEntry := false, noQualifiedApplicant := true,
    repeatedCompetition := true, saradnikOrClassTeacher := true, monthsEmployed := 3 }

theorem framework_applies : (frameworkEducator .transitional).applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [frameworkEducator, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl <;> simp [longService, transitionalPeriod, witness]

/-- On the transitional reading both norms govern the witness: the RS law allows her fixed-term employment as educator,
the framework requires an educator working with children to have higher education in preschool education, and neither
st. 2 nor st. 3 reaches a teacher hired in 2026. Different legal orders and no deferring clause: genuine. -/
theorem conflict : GenuineConflict (frameworkEducator .transitional) rsEducator :=
  ⟨witness, ⟨framework_applies, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, by decide⟩,
    ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- On the broad reading of st. 3 the RS two-year period is a transitional period the framework leaves to RS law:
wherever the RS permission governs, the framework norm does not, so there is no collision anywhere. -/
theorem no_collision_anyPeriod (p : Person) : ¬ Collide (frameworkEducator .anyPeriod) rsEducator p := by
  intro ⟨⟨_, hall⟩, ⟨hrs, _⟩, _⟩
  exact hall (transitionalPeriod .anyPeriod) (by simp [frameworkEducator]) (Or.inr hrs)

end BihLaw.Findings.Bih0347
