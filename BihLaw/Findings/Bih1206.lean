import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1206: parents' contribution to the compulsory preschool year in a private kindergarten in Kanton Sarajevo: programmes may be financed by parents' participation (Zakon o predškolskom odgoju i obrazovanju čl. 55 tač. a) vs parents may support the programmes except compulsory preschool education (state Okvirni zakon o predškolskom odgoju i obrazovanju čl. 41 tač. a, čl. 16 st. 1)

Formalized in MH-960, the shape of BIH-1148 (Hercegovačko-neretvanski kanton) and BIH-1186 (Zapadnohercegovački kanton).

Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini (Službeni glasnik BiH 88/07):
* čl. 16 st. 1: 'U godini pred polazak u osnovnu školu, predškolski odgoj i obrazovanje obavezno je za svu djecu predškolskog
  uzrasta.' st. 2: 'Uvjete i načine finansiranja, programe i vrijeme trajanja predškolskog odgoja i obrazovanja, reguliraju
  odgovarajućim zakonom nadležne obrazovne vlasti.'
* čl. 40 st. 1: 'Osnivač predškolske ustanove osigurava sredstva potrebna za osnivanje, rad i provođenje programa …'.
* čl. 41: 'Programi predškolskog odgoja i obrazovanja, izuzev obaveznog predškolskog odgoja, finansijski se mogu podržavati i
  na sljedeći način: a) od roditelja djece predškolske dobi zavisno od socijalnog statusa i b) donacijama.'
* čl. 42: users pay for shorter and specialised programmes and for meals.
* čl. 53 st. 2: 'Odredbe ovog zakona odnose se i na privatne predškolske ustanove.'

Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo (Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22; no
amendment touched čl. 17, 54 to 57):
* čl. 17 st. 1: the year before school is compulsory; st. 3: 'Uvjeti i načini finansiranja obaveznog predškolskog odgoja i
  obrazovanja se utvrđuju kriterijima koje donosi Vlada.'
* čl. 54 st. 1: the founder secures the funds for the programme, as framework čl. 40.
* čl. 55: 'Programi predškolskog odgoja i obrazovanja finansijski se mogu podržavati i na slijedeći način: a) participacije
  roditelja djece; b) legata, poklona, zavještanja i donacija; c) drugih izvora.'
* čl. 57 st. 1 tač. c: the Ministry 'finansira realizaciju programa obaveznog predškolskog odgoja i obrazovanja u javnim
  ustanovama'.

Modelling choices.
* Situation: a service a kindergarten gives a child, whether the institution is public, and what the Government's criteria
  say. Conduct: whether the parents are charged (`Bool`).
* The framework duty. Čl. 40 puts the funds on the founder; čl. 41 opens a further source ('i na sljedeći način'), the
  parents, and takes compulsory preschool education out of it. So parents may not be charged for it. This is a reading
  a contrario, but of an express exception: 'izuzev obaveznog predškolskog odgoja' has no other effect.
* 'Programi predškolskog odgoja i obrazovanja' in KS čl. 55 includes the compulsory programme: the act lists it among the
  programmes (čl. 26 st. 1 tač. e, čl. 31), and čl. 55 repeats framework čl. 41 without its exception.
* Public institutions: čl. 57 st. 1 tač. c has the Ministry finance the compulsory programme. It does not say that parents
  may not add to it; it is written as an `Exception` on the reading more favourable to the canton, so the finding does not
  rest on public institutions. For private ones no provision of the act does the same.
* The Government's criteria (čl. 17 st. 3) could keep parents' money out of the compulsory programme in private institutions
  too: a second `Exception`. The criteria are not in the corpus; the conflict holds only where they do not do so.
* Meals and the shorter and specialised programmes are paid by users (framework čl. 42): an `Exception` to the duty. Hours
  beyond the compulsory programme are not reached (`service`).
* A parent who chooses a private institution is not outside the rule: framework čl. 53 st. 2 applies the law to it, and
  čl. 41 knows no difference between founders.
* Čl. 16 st. 2 on two readings (`Reading`), as in BIH-1148. `.withinFramework`: the cantons regulate financing within the
  framework law's own rules (čl. 3, čl. 51). `.handsOver`: the framework law gives way to cantonal law on financing. On the
  second the cantonal norm prevails (`settled_handsOver`) and there is no defect. The first is taken, because the second
  would leave the exception in čl. 41 without effect.
* Binding force: framework čl. 3, čl. 51. No provision in corpus ranks the framework law above cantonal law; whether the State
  could bind the cantons in preschool education is a constitutional question this module does not decide.
-/

namespace BihLaw.Findings.Bih1206

/-- What the kindergarten provides and the charge would be for. -/
inductive Service where
  /-- The regular educational programme. -/
  | regularProgramme
  /-- Hours of stay beyond the compulsory programme. -/
  | extraHours
  /-- Meals (framework čl. 42). -/
  | meals
  /-- A shorter or specialised programme (framework čl. 42). -/
  | shorterOrSpecialised
  deriving Repr, DecidableEq

/-- A service given to a child in a kindergarten of Kanton Sarajevo. -/
structure ServiceToChild where
  /-- The child is in the year before starting primary school. -/
  yearBeforeSchool : Bool
  service : Service
  /-- The institution is a public one (KS čl. 19 st. 2), not a private one. -/
  publicInstitution : Bool
  /-- The Government's criteria (KS čl. 17 st. 3) keep the parents' participation out of the compulsory programme. -/
  criteriaExcludeParents : Bool
  deriving Repr

/-- The two readings of framework čl. 16 st. 2. -/
inductive Reading where
  /-- The cantons regulate financing within the framework law's own rules. -/
  | withinFramework
  /-- The framework law gives way to cantonal law on financing. -/
  | handsOver
  deriving Repr, DecidableEq

def frameworkSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o predškolskom odgoju i obrazovanju u Bosni i Hercegovini",
    gazette := "Službeni glasnik BiH 88/07",
    article := article }

def cantonSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law,
    act := "Zakon o predškolskom odgoju i obrazovanju u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 26/08, 21/09, 33/21, 31/22",
    article := article }

/-- Framework čl. 42: 'Sredstva za realizaciju kraćih i specijaliziranih programa rada i troškove ishrane djece osiguravaju
korisnici usluga.' -/
def usersPay : Exception ServiceToChild :=
  { source := frameworkSource "čl. 42"
    holds := fun s => s.service = .meals ∨ s.service = .shorterOrSpecialised }

/-- Framework čl. 41 tač. a, with čl. 16 st. 1 and čl. 40 st. 1: 'Programi predškolskog odgoja i obrazovanja, izuzev obaveznog
predškolskog odgoja, finansijski se mogu podržavati i na sljedeći način: a) od roditelja djece predškolske dobi …'.

Conditions encoded: a child in the year before school, and a service other than hours beyond the compulsory programme.
Compliant: the parents are not charged. Exception: čl. 42. `yields`: only on the reading `.handsOver` of čl. 16 st. 2
('Uvjete i načine finansiranja … reguliraju odgovarajućim zakonom nadležne obrazovne vlasti'), to cantonal laws. -/
def frameworkFree (r : Reading) : Norm ServiceToChild Bool :=
  { source := frameworkSource "čl. 41 tač. a"
    scope := fun s => s.yearBeforeSchool = true ∧ s.service ≠ .extraHours
    exceptions := [usersPay]
    yields := fun src => r = .handsOver ∧ (∃ n, src.jurisdiction = .canton n) ∧ src.rank = .law
    deontic := .duty fun _ charged => charged = false }

/-- KS čl. 57 st. 1 tač. c: the Ministry 'finansira realizaciju programa obaveznog predškolskog odgoja i obrazovanja u javnim
ustanovama'. Read as leaving no room for the parents' participation there (see "Modelling choices"). -/
def publiclyFinanced : Exception ServiceToChild :=
  { source := cantonSource "čl. 57 st. 1 tač. c"
    holds := fun s => s.publicInstitution = true ∧ s.yearBeforeSchool = true ∧ s.service = .regularProgramme }

/-- KS čl. 17 st. 3: 'Uvjeti i načini finansiranja obaveznog predškolskog odgoja i obrazovanja se utvrđuju kriterijima koje
donosi Vlada.' Criteria that keep parents' money out of the compulsory programme would take it out of čl. 55. -/
def governmentCriteria : Exception ServiceToChild :=
  { source := cantonSource "čl. 17 st. 3"
    holds := fun s => s.criteriaExcludeParents = true ∧ s.yearBeforeSchool = true ∧ s.service = .regularProgramme }

/-- KS čl. 55 tač. a: 'Programi predškolskog odgoja i obrazovanja finansijski se mogu podržavati i na slijedeći način:
a) participacije roditelja djece; …'.

Conditions encoded: a programme of preschool education, whichever it is (meals are not a programme; čl. 56 has the users pay
for them). Exceptions: `publiclyFinanced`, `governmentCriteria`. Allowed: the parents are charged. -/
def cantonFee : Norm ServiceToChild Bool :=
  { source := cantonSource "čl. 55 tač. a"
    scope := fun s => s.service ≠ .meals
    exceptions := [publiclyFinanced, governmentCriteria]
    deontic := .permission fun _ charged => charged = true }

/-- Witness: a child of five and a half, in the year before school, attends the compulsory programme in a private
kindergarten in Sarajevo, which charges the parents a part of its cost; no criteria of the Government exclude that. -/
def witness : ServiceToChild :=
  { yearBeforeSchool := true, service := .regularProgramme, publicInstitution := false, criteriaExcludeParents := false }

theorem framework_applies (r : Reading) : (frameworkFree r).applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  simp only [frameworkFree, List.mem_cons, List.mem_nil_iff, or_false] at he
  subst he
  simp [usersPay, witness]

theorem canton_applies : cantonFee.applies witness := by
  refine ⟨fun h => Service.noConfusion h, ?_⟩
  intro e he
  simp only [cantonFee, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · simp [publiclyFinanced, witness]
  · simp [governmentCriteria, witness]

/-- With čl. 16 st. 2 read within the framework law, both norms govern the witness: the cantonal law allows the charge, the
framework law keeps parents' money away from compulsory preschool education. Different legal orders and no deferring
clause: genuine. -/
theorem conflict : GenuineConflict (frameworkFree .withinFramework) cantonFee :=
  ⟨witness, ⟨framework_applies _, canton_applies, ⟨true, rfl, Bool.noConfusion⟩⟩,
    unsettled_of_order_ne (by decide) (fun h => Reading.noConfusion h.1) (fun h => h)⟩

/-- With čl. 16 st. 2 read as handing financing over, the cantonal norm prevails and there is no defect. -/
theorem settled_handsOver : Settled cantonFee (frameworkFree .handsOver) := by
  refine ⟨⟨.express, rfl, Or.inl ⟨rfl, ⟨_, rfl⟩, rfl⟩⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by simp [SameOrder, frameworkFree, cantonFee, frameworkSource, cantonSource])
  | posterior => exact absurd hp.1 (by simp [SameOrder, frameworkFree, cantonFee, frameworkSource, cantonSource])
  | superior => exact hp.2 ⟨rfl, ⟨_, rfl⟩, rfl⟩
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

/-- Control: a shorter or specialised programme is paid by its users under framework čl. 42. -/
theorem no_collision_shorter (r : Reading) :
    ¬ Collide (frameworkFree r) cantonFee { witness with service := .shorterOrSpecialised } :=
  not_collide_of_defeated_left ⟨usersPay, by simp [frameworkFree], Or.inr rfl⟩

/-- Control: in a public institution the Ministry finances the compulsory programme (KS čl. 57 st. 1 tač. c). -/
theorem no_collision_public (r : Reading) :
    ¬ Collide (frameworkFree r) cantonFee { witness with publicInstitution := true } :=
  not_collide_of_defeated_right ⟨publiclyFinanced, by simp [cantonFee], rfl, rfl, rfl⟩

/-- Control: criteria of the Government that keep the parents' money out remove the conflict. -/
theorem no_collision_criteria (r : Reading) :
    ¬ Collide (frameworkFree r) cantonFee { witness with criteriaExcludeParents := true } :=
  not_collide_of_defeated_right ⟨governmentCriteria, by simp [cantonFee], rfl, rfl, rfl⟩

end BihLaw.Findings.Bih1206
