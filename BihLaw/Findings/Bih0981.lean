import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0981: unqualified person on an educator's post in Zeničko-dobojski kanton: educators working with children must have higher education in preschool education (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 54 st. 1) vs, where no qualified educator applies, a final-year student, a class teacher or a person qualified as an expert associate may be taken on as educator for up to six months (ZDK Zakon o predškolskom odgoju i obrazovanju čl. 53 st. 1–2)

Formalized in MH-904, the shape of the certified BIH-0347 (Republika Srpska) and BIH-0561 (Županija Posavska).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07), čl. 54 (title
'Prijelazni period za uspostavljanje stručnih standarda') st. 1: 'Stupanjem na snagu ovog zakona, odgajatelji koji rade s
djecom u odgojno-obrazovnom procesu moraju imati visoku stručnu spremu u oblasti predškolskog odgoja.' st. 2:
'Odgajatelji koji imaju više od 20 godina staža sa višom i srednjom školskom spremom mogu ostati u odgojno-obrazovnom
procesu do odlaska u penziju.' st. 3: 'Prijelazni period za zaposlene s neodgovarajućom stručnom spremom regulira se
zakonom koji utvrde nadležne obrazovne vlasti.' čl. 29 st. 2: programmes are carried out by educators and 'specijalizirani
stručnjaci različitih profila (pedagozi, specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni radnici) s visokom
stručnom spremom'. čl. 30: others 'mogu učestvovati … u svojstvu asistenta i volontera'.

Zakon o predškolskom odgoju i obrazovanju (Službene novine Zeničko-dobojskog kantona 12/26), čl. 53 st. 1: 'Ako se na
javni konkurs za odgajatelja ne javi osoba koja ispunjava uvjete iz člana 42. stav (2) ovog Zakona, kao nestručna osoba
može se, najduže na period od šest mjeseci, na poslove odgajatelja primiti osoba koja ispunjava uvjete za stručne
saradnike u predškolskoj ustanovi propisane ovim Zakonom i Standardima i normativima, apsolvente predškolskog odgoja i
obrazovanja, profesore razredne nastave.' st. 2: 'Osoba iz stava (1) ovog člana može izvoditi odgojno-obrazovni rad s
djecom kao jedan od dvaju odgajatelja u vrtićkoj odgojnoj grupi uz odgajatelja koji ispunjava uvjete iz člana 42. stav (2)
ovog Zakona.' st. 3: 'Licu iz stava (1) ovog člana radni odnos ne može prerasti iz određenog na neodređeno radno vrijeme.'

Modelling choices.
* Situation: a person taken on for an educator's post in a preschool institution of the canton, with her profile, the
  facts of framework st. 2 and st. 3 and the conditions of ZDK čl. 53 st. 1–2.
* Conduct: whether she works with the children as educator (`Bool`).
* She is an 'odgajatelj koji radi s djecom' of framework st. 1, not an assistant of framework čl. 30: she is taken on 'na
  poslove odgajatelja' and works 'kao jedan od dvaju odgajatelja', and the act has a separate post for those who take part
  'uz odgajatelja … u svojstvu saradnika i volontera' (čl. 43 st. 1). That the second educator is qualified (`besideQualified`)
  is a condition of the cantonal permission; framework st. 1 speaks of educators, each of them.
* ZDK st. 1 lists three groups (the last two in the accusative, a slip); they are read as alternatives. The expert
  associates include specialists framework čl. 29 st. 2 lists, who may carry out programmes themselves, so that clause is
  an `Exception` for them (as in BIH-0347's cross-check) and the witness is of another group.
* Framework st. 2 is an `Exception` for every educator with more than 20 years of service (wider than the text, which
  narrows the framework norm).
* **Framework st. 3, three readings.** `.transitional` (BIH-0347): staff in post in 2007. `.periodToQualify`: any period a
  cantonal law gives an employee to acquire the qualification; ZDK čl. 53 sets none (six months, then the employment ends;
  nothing requires her to qualify), so the conflict holds. `.anyToleration`: any limited time for which a cantonal law
  tolerates an unqualified employee; then čl. 53 is itself such a period and nothing collides
  (`no_collision_anyToleration`). The last is not taken: st. 3 stands among provisions running from 'Stupanjem na snagu
  ovog zakona' under a title on establishing the standards, a 'prijelazni period' passes from an old rule to a new one, and
  a general licence to hire unqualified persons would empty st. 1. ZDK čl. 53 is a standing rule on new hires outside the
  act's own transitional part (čl. 83–87).
* 'najduže na period od šest mjeseci': at most six months, encoded as fewer than six completed months.
* Binding force: framework čl. 3, čl. 51, čl. 1 st. 2. No provision in corpus ranks the framework law above cantonal law;
  whether the State could bind the cantons in preschool education is a constitutional question this module does not
  decide. No clause of either act orders the norms (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih0981

/-- The groups ZDK čl. 53 st. 1 names, and everyone else. -/
inductive Profile where
  /-- Meets the conditions for a stručni saradnik (pedagogue, psychologist, social worker, …; ZDK čl. 42 st. 3). -/
  | expertAssociate
  /-- 'apsolvent predškolskog odgoja i obrazovanja': attended all semesters, no diploma yet. -/
  | finalYearStudent
  /-- 'profesor razredne nastave'. -/
  | classTeacher
  | other
  deriving Repr, DecidableEq

/-- A person taken on for an educator's post in a preschool institution of Zeničko-dobojski kanton. -/
structure Person where
  profile : Profile
  /-- She has higher education in preschool education ('visoku stručnu spremu u oblasti predškolskog odgoja'). -/
  preschoolHigherEd : Bool
  /-- More than 20 years of service as an educator (framework st. 2). -/
  over20Years : Bool
  /-- She was employed when the framework law entered into force (2007). -/
  inPostAtEntry : Bool
  /-- A cantonal law gives her a period to acquire the required qualification. -/
  periodToQualify : Bool
  /-- Nobody meeting ZDK čl. 42 st. 2 applied to the public competition for an educator. -/
  noQualifiedApplicant : Bool
  /-- She works in a kindergarten (vrtić) group beside an educator who meets ZDK čl. 42 st. 2. -/
  besideQualified : Bool
  /-- Completed months since she was taken on. -/
  monthsEmployed : Nat
  deriving Repr

/-- The readings of framework čl. 54 st. 3. -/
inductive Reading where
  /-- The transition to the 2007 standard: staff in post when the act entered into force. -/
  | transitional
  /-- Any period a cantonal law gives an employee with unsuitable qualifications to acquire them. -/
  | periodToQualify
  /-- Any limited time for which a cantonal law tolerates an employee with unsuitable qualifications. -/
  | anyToleration
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def zdkSource (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju",
    gazette := "Službene novine Zeničko-dobojskog kantona 12/26",
    article := article }

/-- The conditions of ZDK čl. 53 st. 1–2. -/
def Person.zdkSixMonths (p : Person) : Prop :=
  p.noQualifiedApplicant = true ∧ p.profile ≠ .other ∧ p.besideQualified = true ∧ p.monthsEmployed < 6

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
  | .periodToQualify =>
      { source := frameworkSource "čl. 54 st. 3"
        holds := fun p => p.inPostAtEntry = true ∨ p.periodToQualify = true }
  | .anyToleration =>
      { source := frameworkSource "čl. 54 st. 3"
        holds := fun p => p.inPostAtEntry = true ∨ p.periodToQualify = true ∨ p.zdkSixMonths }

/-- Framework čl. 29 st. 2: programmes are carried out also by 'specijalizirani stručnjaci različitih profila (pedagozi,
specijalni pedagozi, logopedi, psiholozi, ljekari, socijalni radnici) s visokom stručnom spremom' (written for every
expert associate, which narrows the framework norm). -/
def listedSpecialist : Exception Person :=
  { source := frameworkSource "čl. 29 st. 2"
    holds := fun p => p.profile = .expertAssociate }

/-- Framework čl. 54 st. 1: 'Stupanjem na snagu ovog zakona, odgajatelji koji rade s djecom u odgojno-obrazovnom procesu
moraju imati visoku stručnu spremu u oblasti predškolskog odgoja.'

Conditions encoded: a person on an educator's post without higher education in preschool education. Exceptions: st. 2,
st. 3 on reading `r`, čl. 29 st. 2. Compliant: she does not work with the children as educator. -/
def frameworkEducator (r : Reading) : Norm Person Bool :=
  { source := frameworkSource "čl. 54 st. 1"
    scope := fun p => p.preschoolHigherEd = false
    exceptions := [longService, transitionalPeriod r, listedSpecialist]
    deontic := .duty fun _ c => c = false }

/-- ZDK čl. 53 st. 1–2: 'Ako se na javni konkurs za odgajatelja ne javi osoba koja ispunjava uvjete …, kao nestručna osoba
može se, najduže na period od šest mjeseci, na poslove odgajatelja primiti …'; 'može izvoditi odgojno-obrazovni rad s
djecom kao jedan od dvaju odgajatelja u vrtićkoj odgojnoj grupi uz odgajatelja koji ispunjava uvjete …'.

Conditions encoded: nobody qualified applied; one of the three groups; a kindergarten group beside a qualified educator;
within six months. Allowed: she works with the children as educator. -/
def zdkUnqualified : Norm Person Bool :=
  { source := zdkSource "čl. 53 st. 1"
    scope := Person.zdkSixMonths
    deontic := .permission fun _ c => c = true }

/-- Witness: nobody qualified applies to a Zavidovići kindergarten's competition for an educator; in September 2026 it takes
on for six months a final-year student of preschool education, who has attended all semesters but has no diploma and never
worked in a kindergarten. In the third month she works as one of the two educators of a kindergarten group. -/
def witness : Person :=
  { profile := .finalYearStudent, preschoolHigherEd := false, over20Years := false, inPostAtEntry := false,
    periodToQualify := false, noQualifiedApplicant := true, besideQualified := true, monthsEmployed := 2 }

/-- Both norms govern the witness, and also a class teacher in her place, on the two readings of framework st. 3 under
which čl. 53 is not itself the 'prijelazni period': the cantonal law lets her work as educator, the framework requires
higher education in preschool education. Different legal orders and no deferring clause: genuine. -/
theorem conflict_of (r : Reading) (hr : r ≠ .anyToleration) (q : Profile)
    (hq : q = .finalYearStudent ∨ q = .classTeacher) :
    GenuineConflictAt (frameworkEducator r) zdkUnqualified { witness with profile := q } := by
  refine ⟨⟨⟨rfl, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, ?_, rfl, (by decide : 2 < 6)⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by cases r <;> decide) (fun h => h) (fun h => h)⟩
  · intro e he
    simp only [frameworkEducator, List.mem_cons, List.not_mem_nil, or_false] at he
    rcases he with rfl | rfl | rfl
    · simp [longService, witness]
    · cases r <;> simp_all [transitionalPeriod, witness]
    · rcases hq with rfl | rfl <;> simp [listedSpecialist]
  · rcases hq with rfl | rfl <;> decide

/-- The conflict on the reading BIH-0347 and BIH-0561 were certified on (`.transitional`). -/
theorem conflict : GenuineConflict (frameworkEducator .transitional) zdkUnqualified :=
  ⟨_, conflict_of .transitional (by decide) .finalYearStudent (Or.inl rfl)⟩

/-- The conflict also where st. 3 covers any period to acquire the qualification: čl. 53 gives none. -/
theorem conflict_periodToQualify : GenuineConflict (frameworkEducator .periodToQualify) zdkUnqualified :=
  ⟨_, conflict_of .periodToQualify (by decide) .finalYearStudent (Or.inl rfl)⟩

/-- On the broadest reading of st. 3 the six months of čl. 53 are a period the framework leaves to the canton: wherever
the cantonal permission governs, the framework norm does not, so there is no collision anywhere. -/
theorem no_collision_anyToleration (p : Person) :
    ¬ Collide (frameworkEducator .anyToleration) zdkUnqualified p := by
  intro ⟨⟨_, hall⟩, ⟨hz, _⟩, _⟩
  exact hall (transitionalPeriod .anyToleration) (by simp [frameworkEducator]) (Or.inr (Or.inr hz))

/-- Control: a pedagogue or another listed specialist falls under framework čl. 29 st. 2. -/
theorem no_collision_expertAssociate (r : Reading) :
    ¬ Collide (frameworkEducator r) zdkUnqualified { witness with profile := .expertAssociate } :=
  not_collide_of_defeated_left ⟨listedSpecialist, by simp [frameworkEducator], rfl⟩

end BihLaw.Findings.Bih0981
