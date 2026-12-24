import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1183: unqualified person as educator in Zapadnohercegovački kanton: may be chosen when no qualified person applies, until the end of the preschool year (Zakon o predškolskom odgoju i naobrazbi čl. 25 st. 5–6) vs educators working with children must have higher education in preschool education (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 54 st. 1)

Formalized in MH-943, the shape of the certified BIH-0561 (Županija Posavska) and BIH-0347 (RS).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 54 st. 1:
'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu
spremu u oblasti predškolskog odgoja.' st. 2: 'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom
spremom mogu ostati u odgojno-obrazovnom procesu do odlaska u penziju.' st. 3: 'Prijelazni period za zaposlene s
neodgovarajućom stručnom spremom regulira se zakonom koji utvrde nadležne obrazovne vlasti.'
čl. 30: persons with 'visokom, višom i srednjom stručnom spremom' may take part 'u svojstvu asistenta i volontera'.

Zakon o predškolskom odgoju i naobrazbi (Narodne novine Županije Zapadnohercegovačke 7/98; paragraphs counted by
position), čl. 25 st. 1: 'Odgojitelji i stručni suradnici biraju se na temelju javnog natječaja.' st. 5 and 6: quoted at
`cantonEducator`. st. 7: the governing board decides on the director's proposal. st. 8: in a kindergarten founded by a
domestic legal or natural person the manner of deciding is set by its general act.

Modelling choices.
* Situation: a person chosen on an educator's post. Conduct: whether the person works with the children as educator
  (`Bool`). St. 5 also covers expert associates; only the educator is modelled. The person fills the educator's post
  ('do popune radnog mjesta') and leads a group, so is not an assistant or volunteer of framework čl. 30.
* St. 8 may leave st. 5 to private kindergartens too; they are left out, which only narrows the cantonal norm.
* Framework st. 2 is an `Exception` for every educator with more than 20 years of service (wider than the text, which
  narrows the framework norm). St. 3 has two readings, as in BIH-0561: staff in post in 2007, or also any employee whom
  a cantonal law gives a period to qualify. Čl. 25 gives no period to qualify and asks for no study, so the conflict
  holds on both. On a still wider reading, any limited time for which a cantonal law tolerates unqualified staff, čl. 25
  st. 6 would itself be a 'prijelazni period' and nothing would collide. It is not taken: čl. 25 is a standing rule,
  usable every year, and st. 3 stands under the title 'Prijelazni period za uspostavljanje stručnih standarda'.
* Binding force: framework čl. 3 (the cantons' education authorities and the registered institutions 'obavezni su
  primjenjivati i poštivati principe i norme utvrđene ovim zakonom'), čl. 51 (cantonal laws to be aligned within six
  months), čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal law; whether the State could bind
  the cantons in preschool education is a constitutional question this module does not decide. No clause of either act
  orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1183

/-- A person chosen on an educator's post in a kindergarten of Zapadnohercegovački kanton. -/
structure Person where
  /-- Higher education in preschool education ('visoku stručnu spremu u oblasti predškolskog odgoja'). -/
  preschoolHigherEd : Bool
  /-- More than 20 years of service as an educator (framework st. 2). -/
  over20Years : Bool
  /-- In post when the framework law entered into force (2007). -/
  inPostAtEntry : Bool
  /-- A cantonal law gives the person a period to acquire the required qualification. -/
  periodToQualify : Bool
  /-- The kindergarten was founded by a domestic legal or natural person (ZZH čl. 25 st. 8). -/
  privateKindergarten : Bool
  /-- Nobody meeting the conditions applied to the public competition. -/
  noQualifiedApplicant : Bool
  /-- The person meets the conditions of ZZH čl. 23. -/
  meetsConditions : Bool
  /-- Convicted of an offence of ZZH čl. 24, or barred from the work. -/
  barred : Bool
  /-- Employed for a fixed term, until a qualified person fills the post (ZZH čl. 25 st. 6). -/
  fixedTerm : Bool
  /-- The preschool year in which the employment began has not ended (ZZH čl. 25 st. 6). -/
  withinPreschoolYear : Bool
  deriving Repr

/-- The two readings of framework čl. 54 st. 3. -/
inductive Reading where
  /-- Staff in post when the framework law entered into force. -/
  | transitional
  /-- Also any employee whom a cantonal law gives a period to qualify. -/
  | anyPeriod
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law,
    act := "Zakon o predškolskom odgoju i naobrazbi",
    gazette := "Narodne novine Županije Zapadnohercegovačke 7/98",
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
        holds := fun p => p.inPostAtEntry = true ∨ p.periodToQualify = true }

/-- Framework čl. 54 st. 1: '… odgajatelji koji rade s djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu
spremu u oblasti predškolskog odgoja.'

Conditions encoded: a person on an educator's post. Compliant: does not work with the children, or has higher education in
preschool education. Exceptions: st. 2, st. 3 on reading `r`. -/
def frameworkEducator (r : Reading) : Norm Person Bool :=
  { source := frameworkSource "čl. 54 st. 1"
    scope := fun _ => True
    exceptions := [longService, transitionalPeriod r]
    deontic := .duty fun p works => works = true → p.preschoolHigherEd = true }

/-- ZZH čl. 25 st. 5–6: 'Ako se na raspisani natječaj ne javi osoba koja ispunjava uvjete iz članka 23. ovoga Zakona, može se
izabrati osoba koja ne ispunjava te uvjete.' 'S osobom iz stavka 5. ovoga članka zaključuje se ugovor o radu na određeno
vrijeme, do popune radnog mjesta osobom koja ispunjava propisane uvjete, a najdulje do kraja predškolske godine u kojoj je
zasnovan radni odnos.'

Conditions encoded: a municipal kindergarten (st. 8), no qualified applicant, the person does not meet čl. 23, no bar of
čl. 24, a fixed-term contract, and the preschool year of employment still running. Allowed: work as educator. -/
def cantonEducator : Norm Person Bool :=
  { source := cantonSource "čl. 25 st. 5"
    scope := fun p => p.privateKindergarten = false ∧ p.noQualifiedApplicant = true ∧ p.meetsConditions = false ∧
      p.barred = false ∧ p.fixedTerm = true ∧ p.withinPreschoolYear = true
    deontic := .permission fun _ works => works = true }

/-- Witness: in October 2026 nobody qualified applies for an educator's post in the municipal kindergarten in Posušje; the
governing board chooses a person who finished a gymnasium, never worked in a kindergarten and is given no period to
qualify, on a fixed-term contract until 31 August 2027. In January 2027 the person leads a group. -/
def witness : Person :=
  { preschoolHigherEd := false, over20Years := false, inPostAtEntry := false, periodToQualify := false,
    privateKindergarten := false, noQualifiedApplicant := true, meetsConditions := false, barred := false,
    fixedTerm := true, withinPreschoolYear := true }

theorem framework_applies (r : Reading) : (frameworkEducator r).applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [frameworkEducator, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · simp [longService, witness]
  · cases r <;> simp [transitionalPeriod, witness]

/-- On either reading of framework st. 3 both norms govern the witness: the cantonal law lets the person fill the
educator's post, the framework law requires an educator working with children to have higher education in preschool
education. Different legal orders and no deferring clause: genuine. -/
theorem conflict_anyReading (r : Reading) : GenuineConflict (frameworkEducator r) cantonEducator :=
  ⟨witness, ⟨framework_applies r, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl, rfl, rfl⟩,
    ⟨true, rfl, fun h => Bool.noConfusion (h rfl)⟩⟩,
    unsettled_of_order_ne (by cases r <;> decide) (fun h => h) (fun h => h)⟩

/-- The conflict on the reading BIH-0347 and BIH-0561 were certified on. -/
theorem conflict : GenuineConflict (frameworkEducator .transitional) cantonEducator :=
  conflict_anyReading .transitional

/-- Control: a person with higher education in preschool education who fails another condition (no professional
examination) collides with nothing. -/
theorem no_collision_preschoolGraduate (r : Reading) :
    ¬ Collide (frameworkEducator r) cantonEducator { witness with preschoolHigherEd := true } := by
  intro ⟨_, _, c, _, h⟩
  exact h (fun _ => rfl)

/-- Control: on the wide reading, a person whom a cantonal law gives a period to qualify falls under st. 3. -/
theorem no_collision_periodToQualify :
    ¬ Collide (frameworkEducator .anyPeriod) cantonEducator { witness with periodToQualify := true } :=
  not_collide_of_defeated_left ⟨transitionalPeriod .anyPeriod, by simp [frameworkEducator], Or.inr rfl⟩

end BihLaw.Findings.Bih1183
